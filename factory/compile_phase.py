"""Fase compilar: crea el paquete generado en el esquema de desarrollo y lee sus errores de compilación.

Regla: la fábrica solo CREA objetos nuevos; nunca modifica un objeto que ya existía (ver
`.kiro/steering/compilacion-solo-objetos-nuevos.md`). Por eso:

- Con `--confirmar-compilar`, antes de conectar exige `verify.json` (fase verify) del mismo .pks y .pkb y sin hallazgos;
  con hallazgos solo compila si la persona da `--aceptar-hallazgos "motivo"`, que queda en `compilacion.json`.
- Sin `--confirmar-compilar`: solo verifica. Conecta, informa usuario, base y host, si el paquete ya existe y su
  estado. No escribe nada en la base.
- Con `--confirmar-compilar <HOST>`: el host debe coincidir con el de la conexión. Los archivos deben contener solo
  `CREATE OR REPLACE PACKAGE` y `PACKAGE BODY` del paquete de la corrida: ninguna otra sentencia DDL.
- Si el paquete no existe, lo crea y lo anota en `objetos_creados_bd.json`.
- Si ya existe, solo se puede recompilar con `--reemplazar` cuando la propia fábrica lo creó (figura en
  `objetos_creados_bd.json`) y nadie lo cambió después (la fecha DDL de la base coincide con la anotada). Cualquier otro
  objeto existente, o un objeto de otro tipo con el mismo nombre, se rechaza sin tocar la base.

Credenciales: variables SAI_ORACLE_HOST, SAI_ORACLE_PORT, SAI_ORACLE_SID, SAI_ORACLE_USER y SAI_ORACLE_PASSWORD (las
mismas del MCP oracle-sai). Nunca se imprimen ni se guardan. Resultado en `compilacion.json`.
"""
from __future__ import annotations

import json
import os
import re
from datetime import datetime, timezone
from pathlib import Path
from typing import TYPE_CHECKING

from factory.config import RunParams
from factory.gates import file_sha256

if TYPE_CHECKING:  # el driver solo se necesita al conectar; importarlo aqui obligaria a instalarlo para cualquier fase
    import oracledb

RESULT_FILE = "compilacion.json"
VERIFY_FILE = "verify.json"  # lo escribe factory/verify_phase.py
CREATED_FILE = "objetos_creados_bd.json"
BACKUP_DIR = "respaldos_bd"
TRAILING_SLASH_RE = re.compile(r"\n/\s*$")
DDL_STATEMENT_RE = re.compile(r"^\s*(CREATE|ALTER|DROP|GRANT|REVOKE|TRUNCATE|RENAME|COMMENT)\b", re.IGNORECASE | re.MULTILINE)
PACKAGE_DDL_RE = re.compile(r"^\s*CREATE\s+OR\s+REPLACE\s+PACKAGE(\s+BODY)?\s+(?:(\w+)\.)?(\w+)\s+(?:AS|IS)\b", re.IGNORECASE | re.MULTILINE)
PACKAGE_TYPES = ("PACKAGE", "PACKAGE BODY")


class CompileError(RuntimeError):
    """Falla controlada de la fase compilar (configuración, conexión, confirmación o regla de objetos nuevos)."""


def connection_settings() -> dict[str, str]:
    """Lee la conexión de las variables de entorno SAI_ORACLE_*.

    Raises:
        CompileError: si falta usuario, clave o host.
    """
    settings = {
        "host": os.environ.get("SAI_ORACLE_HOST", ""), "port": os.environ.get("SAI_ORACLE_PORT", "1521"),
        "sid": os.environ.get("SAI_ORACLE_SID", ""), "user": os.environ.get("SAI_ORACLE_USER", ""),
        "password": os.environ.get("SAI_ORACLE_PASSWORD", ""),
    }
    missing = [name for name in ("host", "sid", "user", "password") if not settings[name]]
    if missing:
        raise CompileError(f"Faltan variables SAI_ORACLE_*: {', '.join(missing)}")
    return settings


def load_driver():
    """Importa `oracledb` solo cuando hace falta conectar.

    Raises:
        CompileError: si el driver no esta instalado, indicando como instalarlo.
    """
    try:
        import oracledb as driver
    except ImportError as error:
        raise CompileError("Falta el driver de Oracle: instala `pip install -r requirements-oracle.txt` (lo usan las fases compilar y tamanos).") from error
    return driver


def connect(settings: dict[str, str]) -> oracledb.Connection:
    """Abre la conexión (modo thick si hay Instant Client configurado en ORACLE_CLIENT_DIR)."""
    oracledb = load_driver()
    client_dir = os.environ.get("ORACLE_CLIENT_DIR", "")
    if client_dir and Path(client_dir).is_dir():
        try:
            oracledb.init_oracle_client(lib_dir=client_dir)
        except oracledb.ProgrammingError:
            pass  # el cliente ya estaba inicializado en este proceso
    dsn = oracledb.makedsn(settings["host"], int(settings["port"]), sid=settings["sid"])
    return oracledb.connect(user=settings["user"], password=settings["password"], dsn=dsn, tcp_connect_timeout=15)


def read_source(path: Path) -> str:
    """Código de un .pks o .pkb sin la barra final de SQL*Plus, que el driver no entiende."""
    text = path.read_text(encoding="utf-8").replace("\r\n", "\n").rstrip()
    return TRAILING_SLASH_RE.sub("", text)


def check_only_package_ddl(source: str, owner: str, name: str, body: bool) -> None:
    """Exige que el archivo tenga una sola sentencia DDL: CREATE OR REPLACE del paquete (o su cuerpo) de la corrida.

    Args:
        source: texto del archivo, sin la barra final.
        owner: esquema esperado.
        name: nombre del paquete.
        body: True si es el cuerpo.

    Raises:
        CompileError: si hay otra sentencia DDL o el objeto no es el de la corrida.
    """
    statements = [m.group(0).strip() for m in DDL_STATEMENT_RE.finditer(source)]
    heads = list(PACKAGE_DDL_RE.finditer(source))
    if len(statements) != 1 or len(heads) != 1:
        raise CompileError(f"El archivo debe tener una sola sentencia CREATE OR REPLACE PACKAGE; encontré {len(statements)} DDL")
    head = heads[0]
    if bool(head.group(1)) != body or (head.group(2) or owner).upper() != owner.upper() or head.group(3).upper() != name.upper():
        raise CompileError(f"El archivo crea {head.group(0).strip()!r}, no {owner}.{name}{' (cuerpo)' if body else ''}")


def object_states(cursor: oracledb.Cursor, owner: str, name: str) -> dict[str, dict[str, str]]:
    """Estado y fecha DDL de la especificación y del cuerpo; vacío si no existen."""
    cursor.execute(
        "SELECT object_type, status, TO_CHAR(last_ddl_time, 'YYYY-MM-DD HH24:MI:SS') FROM all_objects "
        "WHERE owner = :owner AND object_name = :name AND object_type IN ('PACKAGE', 'PACKAGE BODY')", owner=owner, name=name)
    return {row[0]: {"estado": row[1], "ddl": row[2]} for row in cursor.fetchall()}


def other_objects_with_name(cursor: oracledb.Cursor, owner: str, name: str) -> list[str]:
    """Tipos de otros objetos (tabla, sinónimo, procedimiento...) del esquema que ya usan el nombre."""
    cursor.execute(
        "SELECT object_type FROM all_objects WHERE owner = :owner AND object_name = :name "
        "AND object_type NOT IN ('PACKAGE', 'PACKAGE BODY')", owner=owner, name=name)
    return [row[0] for row in cursor.fetchall()]


def load_created(run_dir: Path) -> dict:
    """Objetos que esta corrida creó en la base (vacío si no hay archivo)."""
    path = run_dir / CREATED_FILE
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def check_may_write(owner: str, name: str, states: dict, others: list[str], created: dict, replace: bool) -> None:
    """Aplica la regla de objetos nuevos antes de escribir.

    Args:
        owner: esquema.
        name: nombre del paquete.
        states: estado actual en la base (vacío si no existe).
        others: otros objetos con el mismo nombre.
        created: registro de lo que creó la fábrica.
        replace: el usuario pidió `--reemplazar`.

    Raises:
        CompileError: si compilar modificaría un objeto que no es una creación propia sin cambios.
    """
    if others:
        raise CompileError(f"{owner}.{name} ya existe como {', '.join(others)}: no se toca")
    if not states:
        return
    key = f"{owner}.{name}"
    if key not in created:
        raise CompileError(f"{key} ya existe y no lo creó la fábrica: no se modifica (solo se crean objetos nuevos)")
    if not replace:
        raise CompileError(f"{key} ya existe (lo creó la fábrica); para recompilarlo usa --reemplazar")
    recorded = created[key].get("ddl", {})
    changed = [t for t in PACKAGE_TYPES if t in states and recorded.get(t) and recorded[t] != states[t]["ddl"]]
    if changed:
        raise CompileError(f"{key} cambió en la base desde que lo creó la fábrica ({', '.join(changed)}): alguien más lo modificó")


def read_errors(cursor: oracledb.Cursor, owner: str, name: str) -> list[dict]:
    """Errores de compilación del paquete, con la línea de código que los provoca."""
    cursor.execute(
        "SELECT type, line, position, text FROM all_errors WHERE owner = :owner AND name = :name "
        "AND attribute = 'ERROR' ORDER BY type, sequence", owner=owner, name=name)
    errors = [{"tipo": r[0], "linea": r[1], "posicion": r[2], "texto": r[3].strip()} for r in cursor.fetchall()]
    for error in errors:
        cursor.execute(
            "SELECT text FROM all_source WHERE owner = :owner AND name = :name AND type = :type AND line = :line",
            owner=owner, name=name, type=error["tipo"], line=error["linea"])
        row = cursor.fetchone()
        error["codigo"] = row[0].strip() if row else ""
    return errors


def backup_existing(cursor: oracledb.Cursor, owner: str, name: str, run_dir: Path) -> list[Path]:
    """Guarda el código actual del paquete en respaldos_bd/ antes de recompilarlo."""
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    target = run_dir / BACKUP_DIR / stamp
    target.mkdir(parents=True, exist_ok=True)
    saved = []
    for object_type, extension in (("PACKAGE", "pks"), ("PACKAGE BODY", "pkb")):
        cursor.execute(
            "SELECT text FROM all_source WHERE owner = :owner AND name = :name AND type = :type ORDER BY line",
            owner=owner, name=name, type=object_type)
        text = "".join(row[0] for row in cursor.fetchall())
        if text:
            path = target / f"{name}.{extension}"
            path.write_text(text, encoding="utf-8")
            saved.append(path)
    return saved


def _output_files(params: RunParams) -> tuple[Path, Path]:
    """Rutas del .pks y el .pkb generados.

    Raises:
        CompileError: si la corrida no generó el paquete.
    """
    output = params.run_dir / "output"
    spec, body = output / f"{params.paquete}.pks", output / f"{params.paquete}.pkb"
    if not spec.is_file() or not body.is_file():
        raise CompileError(f"No existen {spec.name} y {body.name} en {output}: ejecuta la fase generate")
    return spec, body


def _check(params: RunParams, owner: str, settings: dict[str, str], cursor: oracledb.Cursor) -> dict:
    """Modo verificar: datos de la conexión y estado actual del paquete, sin escribir."""
    cursor.execute("SELECT SYS_CONTEXT('USERENV','SESSION_USER'), SYS_CONTEXT('USERENV','DB_NAME') FROM dual")
    session_user, db_name = cursor.fetchone()
    return {
        "modo": "verificar", "host": settings["host"], "base": db_name, "usuario": session_user,
        "esquema": owner, "paquete": params.paquete, "estado_actual": object_states(cursor, owner, params.paquete),
    }


def _register_created(params: RunParams, owner: str, states: dict) -> None:
    """Anota el paquete como creado por la fábrica, con las fechas DDL que dejó su compilación."""
    created = load_created(params.run_dir)
    key = f"{owner}.{params.paquete}"
    created[key] = {
        "creado": created.get(key, {}).get("creado", datetime.now(timezone.utc).isoformat(timespec="seconds")),
        "ddl": {kind: info["ddl"] for kind, info in states.items()},
    }
    (params.run_dir / CREATED_FILE).write_text(json.dumps(created, indent=1, ensure_ascii=False), encoding="utf-8")


def _compile(params: RunParams, owner: str, cursor: oracledb.Cursor, report: dict) -> dict:
    """Modo compilar: valida la regla de objetos nuevos, respalda si recompila, ejecuta spec y body y lee los errores."""
    spec, body = _output_files(params)
    sources = {"especificacion": (spec, False), "cuerpo": (body, True)}
    for path, is_body in sources.values():
        check_only_package_ddl(read_source(path), owner, params.paquete, is_body)
    check_may_write(owner, params.paquete, report["estado_actual"], other_objects_with_name(cursor, owner, params.paquete),
                    load_created(params.run_dir), params.reemplazar)
    if report["estado_actual"]:
        report["respaldo"] = [str(p) for p in backup_existing(cursor, owner, params.paquete, params.run_dir)]
    for label, (path, _) in sources.items():
        cursor.execute(read_source(path))
        report[f"ejecutado_{label}"] = path.name
    report["errores"] = read_errors(cursor, owner, params.paquete)
    report["estado_final"] = object_states(cursor, owner, params.paquete)
    report["modo"] = "compilar"
    valid = {info["estado"] for info in report["estado_final"].values()}
    report["compila"] = not report["errores"] and valid == {"VALID"} and len(report["estado_final"]) == 2
    _register_created(params, owner, report["estado_final"])
    return report


def check_verified(run_dir: Path, spec: Path, body: Path, accepted: str) -> dict:
    """Comprueba que el paquete a compilar es el que pasó verify y que verify no dejó hallazgos.

    Args:
        run_dir: carpeta de la corrida.
        spec, body: .pks y .pkb que se van a compilar.
        accepted: motivo de la persona para compilar pese a hallazgos (vacío = no se aceptan).
    Returns:
        Resumen para compilacion.json (hallazgos y, si los hubo, el motivo aceptado).
    Raises:
        CompileError: sin verify.json, con archivos cambiados después de verificar, o con hallazgos no aceptados.
    """
    path = run_dir / VERIFY_FILE
    if not path.is_file():
        raise CompileError(f"Falta {VERIFY_FILE}: ejecuta --fase verify antes de compilar")
    record = json.loads(path.read_text(encoding="utf-8"))
    if record.get("pks_sha256") != file_sha256(spec) or record.get("pkb_sha256") != file_sha256(body):
        raise CompileError(f"{spec.name} o {body.name} cambiaron después de verify: ejecuta --fase verify otra vez")
    findings = int(record.get("hallazgos", 0))
    if findings and not accepted:
        raise CompileError(f'verify dejó {findings} hallazgos (ver report.md): corrígelos o compila con --aceptar-hallazgos "motivo"')
    summary = {"hallazgos_verify": findings, "fecha_verify": record.get("fecha_utc", "")}
    if findings:
        summary["hallazgos_aceptados"] = accepted
    return summary


def run_compile(params: RunParams) -> Path:
    """Fase compilar: verifica o crea el paquete generado y escribe compilacion.json.

    Raises:
        CompileError: confirmación de host incorrecta, credenciales ausentes, paquete sin generar o regla de objetos nuevos.
    """
    settings = connection_settings()
    if params.compilar_en and params.compilar_en != settings["host"]:
        raise CompileError(f"--confirmar-compilar {params.compilar_en} no coincide con el host de la conexión ({settings['host']})")
    owner = settings["user"].upper()
    verified = check_verified(params.run_dir, *_output_files(params), params.aceptar_hallazgos) if params.compilar_en else {}
    with connect(settings) as connection:
        cursor = connection.cursor()
        report = _check(params, owner, settings, cursor)
        if params.compilar_en:
            report = _compile(params, owner, cursor, report) | verified
    report["fecha"] = datetime.now(timezone.utc).isoformat(timespec="seconds")
    target = params.run_dir / RESULT_FILE
    if params.compilar_en:  # una verificación no pisa el resultado de la última compilación
        target.write_text(json.dumps(report, indent=1, ensure_ascii=False), encoding="utf-8")
    print(json.dumps({k: v for k, v in report.items() if k != "errores"}, ensure_ascii=False))
    for error in report.get("errores", []):
        print(f"  {error['tipo']} línea {error['linea']}: {error['texto']} | {error['codigo']}")
    return target
