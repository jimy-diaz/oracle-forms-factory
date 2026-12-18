"""Campaña de pruebas con COMMIT en desarrollo: ensayo con ROLLBACK, colección newman y verificación contra la base.

La definición y la lógica están en factory/campaign.py; este script hace lo que toca la base o archivos. Orden:

    python -X utf8 tools/campana.py validar        --campana runs/<corrida>/campanas/<nombre>/campana.json
    python -X utf8 tools/campana.py ensayo         --campana ... --confirmar-ensayo   # ROLLBACK; deja filas autónomas
    python -X utf8 tools/campana.py coleccion      --campana ...                      # colección + correr-campana.ps1
    python -X utf8 tools/campana.py linea-base     --campana ...                      # justo antes de newman
    powershell -File runs/<corrida>/campanas/<nombre>/correr-campana.ps1 -Escribir   # la persona: COMMIT por el adapter
    python -X utf8 tools/campana.py verificar      --campana ... --reporte <reporte_newman_*.json> [--reporte ...]

Salvaguardas: solo el host de desarrollo de la campaña (por defecto 10.1.2.76); el ensayo exige --confirmar-ensayo y
termina con ROLLBACK; este script nunca confirma ni borra (los COMMIT los hace la persona con newman, y cada request
tiene guardas); la verificación solo hace SELECT; las columnas con datos personales se enmascaran; los reportes de
newman se limpian de secretos y tokens (`limpiar-reporte`, que corre solo desde correr-campana.ps1).
"""
import argparse
import json
import os
import re
import sys
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from factory.campaign import (  # noqa: E402
    BIND_RE, MissingOutput, build_collection, case_parameters, chain_binds, chains, change_counts, compare_counts,
    expectation_findings, invariant_applies, invariant_holds, kept_outputs, load_campaign, merge_reports,
    commit_only_tables, evidence_entries, prediction_case_id, referenced_outputs, rehearsal_vs_commit, render_report, validate_campaign,
)
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

DEFAULT_DEV_HOST = "10.1.2.76"
DEFAULT_MASK = ("NMBRE", "NOMBRE", "IDNTFCCION", "ID_DEUDOR", "ID_RESPONSABLE", "ID_PER", "ID_AGENTE", "DIRECCION", "TLFNO",
                "TELEFONO", "EMAIL", "CORREO")
REHEARSAL_FILE = "ensayo.json"
REHEARSAL_DETAIL_FILE = "ensayo_detalle.json"
BASE_FILE = "linea_base.json"
VERIFY_FILE = "verificacion.json"
REPORT_FILE = "HALLAZGOS.md"
COLLECTION_FILE = "campana.postman_collection.json"
STATE_FILE = "estado_coleccion.json"
RUNNER_FILE = "correr-campana.ps1"
DEFAULT_LIMIT = 60
SECRET_KEYS = ("clientsecret", "accesstoken", "authorization", "password", "token")


# ---------------------------------------------------------------- base de datos


def require_dev(campaign: dict, settings: dict) -> None:
    """Se niega a conectar si el host no es el de desarrollo de la campaña."""
    host = campaign.get("host_desarrollo", DEFAULT_DEV_HOST)
    if settings["host"] != host:
        raise CompileError(f"La campaña solo corre en desarrollo ({host}); la conexión apunta a {settings['host']}")


def _masked(column: str, words: tuple[str, ...]) -> bool:
    """True si la columna puede traer datos personales."""
    return any(word in column.upper() for word in words)


def run_select(cursor, sql: str, binds: dict, words: tuple[str, ...]) -> tuple[list[str], list[tuple]]:
    """Ejecuta un SELECT con los binds que usa; devuelve columnas y filas como texto, con datos personales enmascarados."""
    without_literals = re.sub(r"'(?:[^']|'')*'", "''", sql)
    used = {name: binds[name] for name in set(BIND_RE.findall(without_literals))}
    cursor.execute(sql, used)
    columns = [column[0] for column in cursor.description]
    rows = [tuple("***" if _masked(column, words) and value is not None else ("" if value is None else str(value))
                  for column, value in zip(columns, row)) for row in cursor.fetchall()]
    return columns, rows


def capture(cursor, campaign: dict, binds: dict) -> dict:
    """Filas de cada tabla de la campaña con los binds dados; una tabla sin todos sus binds se omite.

    No hace ROLLBACK si una consulta falla: en el ensayo eso desharía lo que la sesión escribió.
    """
    words = tuple(campaign.get("columnas_sensibles", DEFAULT_MASK))
    state = {}
    for table in campaign["tablas"]:
        missing = set(BIND_RE.findall(table["where"])) - set(binds)
        if missing:
            state[table["tabla"]] = {"omitida": f"faltan los binds {sorted(missing)}"}
            continue
        sql = f"SELECT * FROM {table['tabla']} WHERE {table['where']} FETCH FIRST {int(table.get('limite', DEFAULT_LIMIT))} ROWS ONLY"
        try:
            columns, rows = run_select(cursor, sql, binds, words)
            state[table["tabla"]] = {"columnas": columns, "filas": rows}
        except Exception as error:  # una tabla que falla no tapa a las demás: queda en el informe
            state[table["tabla"]] = {"error": str(error)[:200]}
    return state


def diff(before: dict, after: dict) -> dict:
    """Filas que aparecen solo después (nuevas o modificadas) y solo antes (borradas o modificadas), por tabla.

    Una tabla omitida antes (p.ej. sin número de siniestro) se toma como vacía.
    """
    changes = {}
    for table, data in after.items():
        previous = before.get(table, {})
        if "filas" not in data or ("filas" not in previous and "omitida" not in previous):
            changes[table] = {"estado": data.get("omitida") or data.get("error") or previous.get("error")}
            continue
        old_rows = [tuple(row) for row in previous.get("filas", [])]
        new_rows = [tuple(row) for row in data["filas"]]
        changes[table] = {"nuevas_o_modificadas": [row for row in new_rows if row not in old_rows],
                          "borradas_o_previas": [row for row in old_rows if row not in new_rows]}
    return changes


def call_api(cursor, owner: str, package: str, procedure: str, params: dict) -> dict:
    """Ejecuta `owner.package.procedure` con binds por nombre (firma de ALL_ARGUMENTS); devuelve las salidas en mayúscula."""
    import oracledb
    cursor.execute("SELECT argument_name, in_out, data_type FROM all_arguments WHERE owner = :o AND package_name = :p "
                   "AND object_name = :n AND argument_name IS NOT NULL ORDER BY position", o=owner, p=package, n=procedure)
    arguments = cursor.fetchall()
    if not arguments:
        raise CompileError(f"{owner}.{package}.{procedure} no existe o no tiene parámetros visibles")
    binds, outputs = {}, {}
    for name, in_out, data_type in arguments:
        key = name.lower()
        if in_out == "IN":
            binds[key] = params.get(key)
            continue
        variable = cursor.var(oracledb.NUMBER if data_type == "NUMBER" else oracledb.STRING, 4000)
        if in_out == "IN/OUT":
            variable.setvalue(0, params.get(key))
        outputs[name] = binds[key] = variable
    unknown = set(params) - {name.lower() for name, _, _ in arguments}
    if unknown:
        raise CompileError(f"{procedure} no tiene los parámetros {sorted(unknown)}")
    placeholders = ", ".join(f"{name.lower()} => :{name.lower()}" for name, _, _ in arguments)
    cursor.execute(f"BEGIN {owner}.{package}.{procedure}({placeholders}); END;", binds)
    result = {}
    for name, variable in outputs.items():
        value = variable.getvalue()
        result[name] = int(value) if isinstance(value, float) and value.is_integer() else value
    return result


def client_info(cursor) -> str:
    """CLIENT_INFO de la sesión: PRC_LOG deja ahí el SQLCODE y el inicio del error de un rechazo."""
    cursor.execute("SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM dual")
    return cursor.fetchone()[0] or ""


def _comparable_leaks(campaign: dict, changes: dict) -> list[str]:
    """Tablas comparables con filas nuevas vistas desde otra sesión: algo quedó confirmado."""
    skip = {t["tabla"] for t in campaign["tablas"] if t.get("autonoma") or t.get("comparar") is False}
    return [table for table, change in changes.items() if change.get("nuevas_o_modificadas") and table not in skip]


def _autonomous_rows(campaign: dict, changes: dict) -> dict[str, int]:
    """Filas nuevas de las bitácoras autónomas."""
    autonomous = {t["tabla"] for t in campaign["tablas"] if t.get("autonoma")}
    return {table: len(changes[table]["nuevas_o_modificadas"]) for table in autonomous if changes.get(table, {}).get("nuevas_o_modificadas")}


# ---------------------------------------------------------------- etapas


def _campaign_dir(campaign: dict) -> Path:
    return Path(campaign["_dir"])


def _run_dir(campaign: dict) -> Path:
    """runs/<corrida>/ (la campaña vive en runs/<corrida>/campanas/<nombre>/)."""
    return _campaign_dir(campaign).parents[1]


def _write_json(path: Path, payload: object) -> None:
    path.write_text(json.dumps(payload, indent=1, ensure_ascii=False, default=str), encoding="utf-8")


def _require_valid(campaign: dict) -> None:
    errors = validate_campaign(campaign)
    if errors:
        raise CompileError("La campaña no es válida:\n" + "\n".join(f"  - {error}" for error in errors))


def stage_validate(campaign: dict, _: argparse.Namespace) -> int:
    """Valida la definición sin conectar."""
    errors = validate_campaign(campaign)
    for error in errors:
        print(f"  - {error}")
    if not errors:
        print(f"Campaña válida: {len(campaign['casos'])} casos, {len(chains(campaign))} cadenas, "
              f"{len({c['rama'] for c in campaign['casos']})} ramas, {len(campaign['tablas'])} tablas, "
              f"{len(campaign.get('invariantes', []))} invariantes")
    return 1 if errors else 0


def stage_rehearsal(campaign: dict, args: argparse.Namespace) -> int:
    """Corre cada cadena en una sesión con la confirmación en su valor de ensayo, mide lo escrito y hace ROLLBACK."""
    _require_valid(campaign)
    if not args.confirmar_ensayo:
        raise CompileError("El ensayo escribe y deshace en desarrollo, y deja filas en las bitácoras autónomas: repite con --confirmar-ensayo")
    settings = connection_settings()
    require_dev(campaign, settings)
    references = referenced_outputs(campaign)
    owner, package = campaign["esquema"], campaign["paquete_api"]
    summary, detail, failures = [], [], 0
    for chain in chains(campaign):
        with connect(settings) as session, connect(settings) as observer:
            cursor, other = session.cursor(), observer.cursor()
            t0 = datetime.now()
            outputs: dict[str, dict] = {}
            before = capture(cursor, campaign, {**chain_binds(campaign, chain, outputs), "t0": t0})
            steps, executed = [], []
            for case in chain:
                try:
                    params = case_parameters(campaign, case, outputs, "ensayo")
                except MissingOutput as missing:
                    steps.append({"id": case["id"], "omitido": f"falta la salida {missing}"})
                    continue
                result = call_api(cursor, owner, package, case["operacion"], params)
                outputs[case["id"]] = result
                executed.append(case)
                binds = {**chain_binds(campaign, executed, outputs), "t0": t0}
                changes = diff(before, capture(cursor, campaign, binds))
                findings = expectation_findings(case, result, "ensayo")
                step = {"id": case["id"], "salidas": kept_outputs(case["id"], result, references), "conteos": change_counts(changes),
                        "hallazgos": findings}
                if findings:
                    step["client_info"] = client_info(cursor)
                steps.append(step)
                detail.append({"cadena": chain[0]["id"], "caso": case["id"], "cambios": changes})
                failures += bool(findings)
            final_binds = {**chain_binds(campaign, executed, outputs), "t0": t0}
            seen_elsewhere = _comparable_leaks(campaign, diff(before, capture(other, campaign, final_binds)))
            session.rollback()
            after_rollback = diff(before, capture(other, campaign, final_binds))
        record = {"cadena": chain[0]["id"], "t0": t0.isoformat(timespec="seconds"), "pasos": steps,
                  "confirmado_antes_del_rollback": seen_elsewhere, "quedo_despues_del_rollback": _comparable_leaks(campaign, after_rollback),
                  "autonomas": _autonomous_rows(campaign, after_rollback)}
        summary.append(record)
        print(f"Cadena {record['cadena']}: " + ", ".join(
            f"{s['id']}={s.get('salidas', {}).get('P_CODIGO', s.get('omitido'))}" for s in steps)
            + (f"; CONFIRMADO DESDE OTRA SESIÓN: {seen_elsewhere} (avisar al DBA)" if seen_elsewhere else "")
            + (f"; autónomas: {record['autonomas']}" if record["autonomas"] else ""))
    folder = _campaign_dir(campaign)
    _write_json(folder / REHEARSAL_FILE, {"fecha": datetime.now().isoformat(timespec="seconds"), "cadenas": summary})
    _write_json(folder / REHEARSAL_DETAIL_FILE, detail)
    print(f"Ensayo: {folder / REHEARSAL_FILE}. Casos que no dieron lo esperado: {failures}.")
    leaked = any(r["confirmado_antes_del_rollback"] or r["quedo_despues_del_rollback"] for r in summary)
    return 1 if failures or leaked else 0


def stage_baseline(campaign: dict, _: argparse.Namespace) -> int:
    """Estado de las tablas de cada cadena justo antes de correr newman (la verificación compara contra esto)."""
    _require_valid(campaign)
    settings = connection_settings()
    require_dev(campaign, settings)
    t0 = datetime.now()
    state = {}
    with connect(settings) as connection:
        cursor = connection.cursor()
        for chain in chains(campaign):
            state[chain[0]["id"]] = capture(cursor, campaign, {**chain_binds(campaign, chain, {}), "t0": t0})
        connection.rollback()
    target = _campaign_dir(campaign) / BASE_FILE
    if target.exists():
        target.rename(target.with_name(f"linea_base_{datetime.fromtimestamp(target.stat().st_mtime):%Y%m%dT%H%M%S}.json"))
    _write_json(target, {"t0": t0.isoformat(timespec="seconds"), "cadenas": state})
    print(f"Línea base: {target} (t0 {t0:%Y-%m-%d %H:%M:%S}). Corre ahora correr-campana.ps1 -Escribir.")
    return 0


def runner_script(environment: str) -> str:
    """correr-campana.ps1: pide el secreto, corre newman con reporte JSON y limpia secretos del reporte y del estado."""
    return f"""<#
.SYNOPSIS
    Corre con newman la campaña de esta carpeta contra DEV. Con -Escribir hace COMMIT.

.DESCRIPTION
    Antes: python -X utf8 tools/campana.py linea-base --campana <esta carpeta>/campana.json
    Sin -Escribir todas las requests se omiten (prueba la colección sin escribir).
    El estado (casos ya confirmados) queda en {STATE_FILE}: una segunda corrida no repite lo confirmado.
    El reporte JSON se limpia de secretos y tokens. Después: tools/campana.py verificar --reporte <reporte>.
#>
[CmdletBinding()]
param(
    [switch]$Escribir,
    [ValidateSet('v3', 'v2')]
    [string]$AdapterVersion = 'v3',
    [string]$ClientId,
    [System.Security.SecureString]$ClientSecret,
    [string]$BaseUrl
)
$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot
$raiz = (Resolve-Path (Join-Path $PSScriptRoot '..\\..\\..\\..')).Path
$environment = '{environment}'
$coleccion = if (Test-Path '{STATE_FILE}') {{ '{STATE_FILE}' }} else {{ '{COLLECTION_FILE}' }}

if (-not (Get-Command newman -ErrorAction SilentlyContinue)) {{ throw 'No se encontro newman. Instalelo con: npm install -g newman' }}
if (-not (Test-Path '{BASE_FILE}')) {{ throw 'Falta {BASE_FILE}: ejecute antes tools/campana.py linea-base' }}
if ($Escribir) {{
    $respuesta = Read-Host 'Esto hace COMMIT en DEV. Escriba SI para continuar'
    if ($respuesta -ne 'SI') {{ throw 'Cancelado: no se ejecuto newman.' }}
}} else {{
    Write-Warning 'Sin -Escribir todas las requests se omiten: solo se prueba la coleccion.'
}}
if ($null -eq $ClientSecret) {{ $ClientSecret = Read-Host 'client_secret de DEV' -AsSecureString }}
$plainSecret = [System.Net.NetworkCredential]::new('', $ClientSecret).Password
if ([string]::IsNullOrWhiteSpace($plainSecret) -or $plainSecret.StartsWith('<')) {{ throw 'El client_secret esta vacio o es un marcador.' }}

$reporte = 'reporte_newman_' + (Get-Date -Format 'yyyyMMddTHHmmss') + '.json'
$argumentos = @('run', $coleccion, '-e', $environment, '--env-var', "clientSecret=$plainSecret",
    '--env-var', "adapterVersion=$AdapterVersion", '--export-collection', '{STATE_FILE}',
    '--reporters', 'cli,json', '--reporter-json-export', $reporte)
if ($Escribir) {{ $argumentos += @('--env-var', 'habilitarEscritura=SI') }}
if (-not [string]::IsNullOrWhiteSpace($ClientId)) {{ $argumentos += @('--env-var', "clientId=$($ClientId.Trim())") }}
if (-not [string]::IsNullOrWhiteSpace($BaseUrl)) {{ $argumentos += @('--env-var', "baseUrl=$BaseUrl") }}

& newman @argumentos
$codigo = $LASTEXITCODE
& python -X utf8 (Join-Path $raiz 'tools\\campana.py') limpiar-reporte --campana (Join-Path $PSScriptRoot 'campana.json') --reporte $reporte
Write-Host "Reporte: $reporte"
Write-Host "Siguiente: python -X utf8 tools/campana.py verificar --campana <esta carpeta>/campana.json --reporte <esta carpeta>/$reporte"
exit $codigo
"""


def _archive_stale_state(folder: Path) -> None:
    """Renombra el estado exportado de una corrida anterior: correr-campana.ps1 lo prefiere a la colección nueva.

    Sin esto, regenerar la colección no tiene efecto (newman corre las requests viejas) y los `hecho_<id>`
    de la corrida anterior omiten casos que ahora apuntan a otros datos.
    """
    state = folder / STATE_FILE
    if state.exists():
        archived = folder / f"{state.stem}_{datetime.now():%Y%m%dT%H%M%S}{state.suffix}"
        state.rename(archived)
        print(f"Estado de la corrida anterior archivado en {archived.name}: la próxima corrida usa la colección nueva.")


def stage_collection(campaign: dict, _: argparse.Namespace) -> int:
    """Escribe la colección de newman y el script que la corre."""
    _require_valid(campaign)
    run_dir, folder = _run_dir(campaign), _campaign_dir(campaign)
    template_path = run_dir / campaign["plantilla_coleccion"]
    environment = run_dir / campaign["environment"]
    for path in (template_path, environment):
        if not path.is_file():
            raise CompileError(f"No existe {path}")
    collection = build_collection(campaign, json.loads(template_path.read_text(encoding="utf-8")))
    _archive_stale_state(folder)
    _write_json(folder / COLLECTION_FILE, collection)
    relative = os.path.relpath(environment, folder).replace("/", "\\")
    (folder / RUNNER_FILE).write_text(runner_script(relative), encoding="utf-8-sig")
    print(f"Colección: {folder / COLLECTION_FILE} ({len(collection['item'])} requests). Script: {folder / RUNNER_FILE}")
    return 0


def _scrub(value: object) -> object:
    """Quita del reporte los valores de claves con secretos o tokens (environment, cabeceras, variables)."""
    if isinstance(value, dict):
        key = str(value.get("key", "")).lower()
        if "value" in value and any(word in key for word in SECRET_KEYS):
            return {**value, "value": "***"}
        return {name: ("***" if any(word in name.lower() for word in SECRET_KEYS) and not isinstance(item, (dict, list)) else _scrub(item))
                for name, item in value.items()}
    if isinstance(value, list):
        return [_scrub(item) for item in value]
    return value


def scrub_report(report: dict) -> dict:
    """Reporte de newman sin environment ni globals y sin secretos ni tokens en lo que queda."""
    cleaned = {key: item for key, item in report.items() if key not in ("environment", "globals")}
    return _scrub(cleaned)


def stage_scrub(campaign: dict, args: argparse.Namespace) -> int:
    """Limpia de secretos un reporte de newman y el estado exportado de la colección."""
    folder = _campaign_dir(campaign)
    for name in [*args.reporte, STATE_FILE]:
        path = Path(name) if Path(name).is_absolute() else folder / name
        if path.exists():
            _write_json(path, scrub_report(json.loads(path.read_text(encoding="utf-8"))))
    return 0


def _int_value(cursor, sql: str, binds: dict) -> int:
    """Primer valor de una consulta, como entero."""
    without_literals = re.sub(r"'(?:[^']|'')*'", "''", sql)
    cursor.execute(sql, {name: binds[name] for name in set(BIND_RE.findall(without_literals))})
    row = cursor.fetchone()
    return int(row[0]) if row and row[0] is not None else 0


def stage_verify(campaign: dict, args: argparse.Namespace) -> int:
    """Compara lo confirmado por newman con el ensayo y con la línea base, y evalúa las invariantes (solo SELECT)."""
    _require_valid(campaign)
    folder = _campaign_dir(campaign)
    rehearsal = json.loads((folder / REHEARSAL_FILE).read_text(encoding="utf-8"))
    base = json.loads((folder / BASE_FILE).read_text(encoding="utf-8"))
    report_paths = [Path(p) if Path(p).is_absolute() else folder / p for p in args.reporte]
    ids = [case["id"] for case in campaign["casos"]]
    commit = merge_reports([scrub_report(json.loads(p.read_text(encoding="utf-8"))) for p in report_paths], ids)
    rehearsal_by_chain = {record["cadena"]: record for record in rehearsal["cadenas"]}
    t0 = datetime.fromisoformat(base["t0"])
    settings = connection_settings()
    require_dev(campaign, settings)
    findings, rows, autonomous = [], [], {}
    with connect(settings) as connection:
        cursor = connection.cursor()
        for chain in chains(campaign):
            root = chain[0]["id"]
            steps = {step["id"]: step for step in rehearsal_by_chain.get(root, {}).get("pasos", [])}
            outputs = {case_id: result["salidas"] for case_id, result in commit.items()}
            executed = [case for case in chain if case["id"] in commit]
            for case in chain:
                result, step = commit.get(case["id"]), steps.get(case["id"], {})
                findings += [{"severidad": "defecto", "tipo": "resultado", "detalle": text}
                             for text in expectation_findings(case, result["salidas"] if result else None, "COMMIT")]
                for text in rehearsal_vs_commit(case, step.get("salidas"), result["salidas"] if result else None):
                    findings.append({"severidad": "revisar" if "advertencias" in text else "defecto", "tipo": "ensayo contra commit", "detalle": text})
                if result and result["http"] != 200:
                    findings.append({"severidad": "defecto", "tipo": "adapter", "detalle": f"{case['id']}: HTTP {result['http']}"})
                salidas = (result or {}).get("salidas", {})
                rows.append({"id": case["id"], "rama": case["rama"], "operacion": case["operacion"], "esperado": case["esperado"]["codigo"],
                             "ensayo": step.get("salidas", {}).get("P_CODIGO", step.get("omitido", "-")),
                             "commit": salidas.get("P_CODIGO", "no se ejecutó"), "advertencias": salidas.get("P_ADVERTENCIAS", "")})
            if not executed:
                continue
            binds = {**chain_binds(campaign, executed, outputs), "t0": t0}
            observed = diff(base["cadenas"].get(root, {}), capture(cursor, campaign, binds))
            last = prediction_case_id(executed)
            predicted = steps.get(last, {}).get("conteos")
            if predicted is None:
                findings.append({"severidad": "revisar", "tipo": "escritura", "detalle": f"cadena {root}: el ensayo no llegó a {last}; no hay predicción"})
            else:
                for difference in compare_counts(predicted, change_counts(observed), campaign["tablas"], commit_only_tables(executed)):
                    findings.append({"severidad": "defecto", "tipo": "escritura", "detalle":
                                     f"cadena {root} hasta {last}: {difference['tabla']} ensayo (nuevas, borradas) {difference['ensayo']} "
                                     f"y COMMIT {difference['commit']}{' (' + difference['nota'] + ')' if difference.get('nota') else ''}"})
            for table in (t["tabla"] for t in campaign["tablas"] if t.get("autonoma")):
                # filtradas por fecha y no por cadena: la misma fila aparece en todas las cadenas, se cuenta una vez
                autonomous.setdefault(table, set()).update(tuple(row) for row in observed.get(table, {}).get("nuevas_o_modificadas", []))
            succeeded = {case["operacion"] for case in executed if str(commit[case["id"]]["salidas"].get("P_CODIGO")) == "0"}
            for invariant in campaign.get("invariantes", []):
                if not invariant_applies(invariant, succeeded):
                    continue
                missing = set(BIND_RE.findall(invariant["sql"])) - set(binds)
                if missing:
                    findings.append({"severidad": "revisar", "tipo": "invariante", "detalle": f"cadena {root}: {invariant['nombre']} sin los binds {sorted(missing)}"})
                    continue
                value = _int_value(cursor, invariant["sql"], binds)
                if not invariant_holds(invariant, value):
                    findings.append({"severidad": invariant.get("severidad", "defecto"), "tipo": "invariante", "detalle":
                                     f"cadena {root}: {invariant['nombre']} dio {value}, se esperaba {invariant['esperado']['op']} "
                                     f"{invariant['esperado']['valor']}. {invariant.get('descripcion', '')}".strip()})
        connection.rollback()
    verification = {"fecha": datetime.now().isoformat(timespec="seconds"), "fecha_ensayo": rehearsal["fecha"], "linea_base": base["t0"],
                    "reportes": [p.name for p in report_paths], "casos": rows, "hallazgos": findings,
                    "autonomas": {table: len(found) for table, found in autonomous.items() if found}}
    _write_json(folder / VERIFY_FILE, verification)
    (folder / REPORT_FILE).write_text(render_report(campaign, verification), encoding="utf-8")
    register_evidence(campaign, verification)
    defects = sum(1 for item in findings if item["severidad"] == "defecto")
    print(f"Verificación: {folder / REPORT_FILE}. Posibles defectos: {defects}; para revisar: {len(findings) - defects}.")
    return 1 if defects else 0


def register_evidence(campaign: dict, verification: dict) -> None:
    """Anota en `evidencias_exito.json` los casos de catálogo que confirmó una verificación sin hallazgos."""
    file = _run_dir(campaign) / "evidencias_exito.json"
    if not file.exists():
        return
    data = json.loads(file.read_text(encoding="utf-8"))
    entries = evidence_entries(campaign, verification, set(data["casos"]), datetime.now().strftime("%Y-%m-%d"))
    if not entries:
        print("Evidencia: no se registró ningún caso (hay hallazgos o los casos de catálogo ya estaban registrados).")
        return
    data["casos"].update(entries)
    with file.open("w", encoding="utf-8", newline="\r\n") as handle:  # mismo formato del archivo (sangría 1, CRLF) para un diff mínimo
        handle.write(json.dumps(data, ensure_ascii=False, indent=1))
    print(f"Evidencia: se registraron {len(entries)} casos en {file.name}: {', '.join(sorted(entries))}")


STAGES = {"validar": stage_validate, "ensayo": stage_rehearsal, "linea-base": stage_baseline, "coleccion": stage_collection,
          "verificar": stage_verify, "limpiar-reporte": stage_scrub}


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("etapa", choices=STAGES)
    parser.add_argument("--campana", required=True, help="Ruta de campana.json")
    parser.add_argument("--confirmar-ensayo", action="store_true", help="ensayo: autoriza escribir y deshacer en desarrollo")
    parser.add_argument("--reporte", action="append", default=[], help="verificar/limpiar-reporte: reporte JSON de newman (repetible, en orden)")
    args = parser.parse_args(argv)
    if args.etapa == "verificar" and not args.reporte:
        parser.error("verificar necesita al menos un --reporte")
    try:
        return STAGES[args.etapa](load_campaign(Path(args.campana)), args)
    except (CompileError, FileNotFoundError, json.JSONDecodeError) as error:
        print(f"[ERROR] {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
