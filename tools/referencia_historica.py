"""Referencia histórica para los casos de cálculo de PKG_RGSTRO_SNSTROS: lo que la forma guardó contra lo que calcula el paquete.

La forma IRGSTROSNSTROS ya registró miles de avisos en DEV. Lo que guardó (periodos, valores y fechas por concepto) es un
resultado esperado que no sale del paquete. Esta herramienta tiene dos pasos:

- `muestra`: elige avisos de la forma por familia de cálculo (vigente, retirada, desfase, recorte, recuperación, mora anterior
  a la vigencia, póliza individual) y guarda lo que la forma escribió en `referencia_historica/referencias.json`.
- `comparar`: llama a PRC_CONSULTAR_SOLICITUD con la mora y la fecha de aviso de cada referencia, sobre la solicitud de
  prueba que se indique con `--par`, y compara concepto por concepto. Escribe `comparacion.json` y `COMPARACION.md`.

El paquete rechaza con 1102 (RN-012, RN-025) una solicitud que ya tiene un aviso con esa mora, aunque esté anulado. Por eso
la comparación necesita una solicitud de prueba con los mismos datos y sin ese aviso. Sin `--par` se consulta la solicitud
original y el resultado queda como "no reproducible" con su código.

Protecciones: `muestra` solo hace SELECT; `comparar` solo llama a la operación de consulta (declarada de solo lectura en el
diseño) y hace ROLLBACK después de cada llamada. No crea ni modifica objetos. No guarda identificaciones ni nombres.

Uso:
  python -X utf8 tools/referencia_historica.py muestra [--por-familia 8] [--desde 2026-11-01] [--hasta 2026-11-30]
  python -X utf8 tools/referencia_historica.py comparar [--par SINIESTRO=SOLICITUD[:SUCURSAL:COMPANIA]] ...
"""
import argparse
import json
import sys
from collections import Counter
from datetime import date, datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
OUTPUT_DIR = "referencia_historica"
RAMO = "12"
AMPARO_BASICO = "01"
TEST_USERS = ("QA_EXITO_CTRL", "UTPLSQL", "ADMSISA")
MAX_MORA_DAYS = 170  # el paquete rechaza moras de más de 180 días (RN-022); se deja margen
MAX_CONCEPTS = 8
MONEY_TOLERANCE = 1.0
PERIOD_TOLERANCE = 0.001
CONCEPT_FIELDS = ("CNCPTO_VLOR", "ORIGEN", "PRDOS", "VLOR_AVSDO", "VLOR_CNSTTDO", "FCHA_DSDE1", "FCHA_HSTA1", "FCHA_HSTA2")
HEADER_FIELDS = ("FCHA_MRA", "FCHA_AVISO", "PERIODOS", "CONCEPTOS")
FAMILY_ORDER = ("desfase", "recorte", "retirada", "mora_anterior_vigencia", "individual", "recuperacion", "vigente_2_periodos",
                "vigente_1_periodo")
DATE_SENSITIVE_FAMILIES = {"recorte"}

SAMPLE_SQL = f"""
SELECT a.SNA_NMRO_SNSTRO, a.SNA_NMRO_ITEM, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO, p.POL_TPOPLZA, a.SNA_FCHA_SNSTRO, a.SNA_FCHA_AVSO,
       (SELECT COUNT(*) FROM RSGOS_VGNTES r WHERE r.RVI_NMRO_ITEM = a.SNA_NMRO_ITEM) riesgo_vigente,
       (SELECT MIN(r.RVI_FCHA_DSDE_ACTUAL) FROM RSGOS_VGNTES r WHERE r.RVI_NMRO_ITEM = a.SNA_NMRO_ITEM) desde_vigente,
       (SELECT MAX(v.VSN_PRDOS) FROM VLRES_SNSTROS v WHERE v.VSN_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO
           AND v.VSN_RAM_CDGO = a.SNA_RAM_CDGO AND v.VSN_CDGO_AMPRO = '{AMPARO_BASICO}') max_periodos,
       (SELECT COUNT(*) FROM VLRES_SNSTROS v WHERE v.VSN_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO
           AND v.VSN_RAM_CDGO = a.SNA_RAM_CDGO AND v.VSN_CNCPTO_VLOR LIKE 'RE%') conceptos_recuperacion,
       (SELECT MAX(d.DVA_DIAS_DSFSE) FROM DDAS_VGNTES_ARRNDMNTOS d WHERE d.DVA_NMRO_SLCTUD = a.SNA_NMRO_ITEM
           AND d.DVA_FCHA_MRA = a.SNA_FCHA_SNSTRO) dias_desfase,
       (SELECT COUNT(*) FROM AVSOS_SNSTROS b WHERE b.SNA_NMRO_ITEM = a.SNA_NMRO_ITEM AND b.SNA_RAM_CDGO = a.SNA_RAM_CDGO
           AND b.SNA_FCHA_AVSO > a.SNA_FCHA_AVSO) avisos_posteriores
  FROM AVSOS_SNSTROS a
  JOIN AMPROS_SNSTROS m ON m.AMS_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO AND m.AMS_RAM_CDGO = a.SNA_RAM_CDGO
                       AND m.AMS_CDGO_AMPRO = '{AMPARO_BASICO}'
  JOIN PLZAS p ON p.POL_NMRO_PLZA = a.SNA_NMRO_PLZA AND p.POL_CDGO_CLSE = a.SNA_CLSE_PLZA AND p.POL_RAM_CDGO = a.SNA_RAM_CDGO
 WHERE a.SNA_RAM_CDGO = '{RAMO}' AND a.SNA_ESTDO_SNSTRO <> '06'
   AND a.SNA_FCHA_AVSO >= :desde AND a.SNA_FCHA_AVSO < :hasta + 1
   AND a.SNA_FCHA_SNSTRO >= TRUNC(SYSDATE) - {MAX_MORA_DAYS}
   AND m.AMS_USRIO NOT IN ({", ".join(f"'{user}'" for user in TEST_USERS)})
 ORDER BY ORA_HASH(a.SNA_NMRO_SNSTRO)
 FETCH FIRST :limite ROWS ONLY
"""
NOTICE_SQL = f"""SELECT SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_DSCRPCION_ESTDO FROM AVSOS_SNSTROS
 WHERE SNA_NMRO_SNSTRO = :sn AND SNA_RAM_CDGO = '{RAMO}'"""
COVERAGE_SQL = f"""SELECT AMS_FCHA_MRA, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO, AMS_CDGO_CAUSA, AMS_FCHA_MDFCCION FROM AMPROS_SNSTROS
 WHERE AMS_NMRO_SNSTRO = :sn AND AMS_RAM_CDGO = '{RAMO}' AND AMS_CDGO_AMPRO = '{AMPARO_BASICO}'"""
CONCEPTS_SQL = f"""SELECT VSN_CNCPTO_VLOR, VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_DSDE, VSN_FCHA_HSTA, VSN_FCHA_MDFCCION
  FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :sn AND VSN_RAM_CDGO = '{RAMO}' AND VSN_CDGO_AMPRO = '{AMPARO_BASICO}'
 ORDER BY VSN_CNCPTO_VLOR"""
DEBT_SQL = "SELECT DVA_DIAS_DSFSE, DVA_VLOR_DSFSE FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :sol AND DVA_FCHA_MRA = :mora"
SETTLEMENT_SQL = f"""SELECT LQT_FCHA_DSDE, LQT_FCHA_HSTA, LQT_NMRO_DIAS, LQT_PRDO FROM LQDCNES_DTLLE
 WHERE LQT_NMRO_SNSTRO = :sn AND LQT_RAM_CDGO = '{RAMO}' ORDER BY LQT_FCHA_DSDE"""


def _iso(value: object) -> object:
    """Fecha en AAAA-MM-DD; cualquier otro valor queda igual."""
    if isinstance(value, datetime):
        return value.date().isoformat()
    if isinstance(value, date):
        return value.isoformat()
    return value


def _number(value: object) -> float | None:
    """Número de un valor de la base o de un texto devuelto por TO_CHAR (coma o punto decimal); None si no es numérico."""
    if value is None or value == "":
        return None
    try:
        return float(str(value).replace(",", "."))
    except ValueError:
        return None


def family_of(traits: dict) -> str:
    """Familia de cálculo de un aviso según sus rasgos. El orden de FAMILY_ORDER decide cuando aplica más de una.

    Args:
        traits: `tipo_poliza`, `riesgo_vigente`, `desde_vigente`, `mora`, `max_periodos`, `conceptos_recuperacion` y
            `dias_desfase` del aviso.
    Returns:
        el nombre de la familia.
    """
    periods = _number(traits.get("max_periodos")) or 0
    candidates = {
        "desfase": (_number(traits.get("dias_desfase")) or 0) > 0,
        "recorte": periods > 2,
        "retirada": not traits.get("riesgo_vigente"),
        "mora_anterior_vigencia": bool(traits.get("desde_vigente")) and str(traits.get("mora")) < str(traits.get("desde_vigente")),
        "individual": traits.get("tipo_poliza") == "I",
        "recuperacion": (traits.get("conceptos_recuperacion") or 0) > 0,
        "vigente_2_periodos": periods >= 2,
    }
    return next((name for name in FAMILY_ORDER[:-1] if candidates[name]), "vigente_1_periodo")


def pick_by_family(rows: list[dict], per_family: int) -> list[dict]:
    """Hasta `per_family` avisos por familia, en el orden recibido, sin avisos posteriores ni conceptos del amparo básico.

    Un aviso posterior en la misma solicitud cambia los datos que lee la consulta, así que se descarta.
    """
    taken: Counter = Counter()
    picked = []
    for row in rows:
        if row.get("avisos_posteriores") or row.get("max_periodos") is None:
            continue
        family = family_of(row)
        if taken[family] < per_family:
            taken[family] += 1
            picked.append({**row, "familia": family})
    return picked


def modified_after_entry(concepts: list[dict], coverage: dict | None) -> bool:
    """True si algún concepto se modificó más de un día después del alta (posible edición posterior al registro)."""
    stamps = [item["modificado"] for item in concepts if item.get("modificado")]
    if coverage and coverage.get("modificado"):
        stamps.append(coverage["modificado"])
    if len(stamps) < 2:
        return False
    first, last = min(stamps), max(stamps)
    return (date.fromisoformat(last) - date.fromisoformat(first)).days > 1


def package_concepts(values: dict[str, str]) -> list[dict]:
    """Conceptos de la salida del paquete, a partir de las rutas CONCEPTOS(i).CAMPO."""
    count = int(_number(values.get("CONCEPTOS")) or 0)
    return [{field: values.get(f"CONCEPTOS({index}).{field}") for field in CONCEPT_FIELDS}
            for index in range(1, min(count, MAX_CONCEPTS) + 1)]


def _differs(stored: object, obtained: object, tolerance: float | None) -> bool:
    """Compara con tolerancia si es numérico; si no, como texto (None y vacío son iguales)."""
    if tolerance is not None:
        left, right = _number(stored), _number(obtained)
        if left is None or right is None:
            return left is not right
        return abs(left - right) > tolerance
    return (str(stored) if stored not in (None, "") else None) != (str(obtained) if obtained not in (None, "") else None)


def compare_reference(reference: dict, code: int | None, values: dict[str, str]) -> dict:
    """Compara lo que guardó la forma con la salida del paquete, concepto por concepto.

    Args:
        reference: una referencia de `referencias.json`.
        code: código de resultado de la consulta.
        values: valores de la salida por ruta.
    Returns:
        `estado` (coincide, difiere o no_reproducible), `codigo` y la lista de `diferencias`.
    """
    if code != 0:
        return {"estado": "no_reproducible", "codigo": code, "diferencias": []}
    obtained = package_concepts(values)
    by_code = {item["CNCPTO_VLOR"]: item for item in obtained}
    differences = []

    def note(concept: str, field: str, stored: object, got: object) -> None:
        differences.append({"concepto": concept, "campo": field, "forma": stored, "paquete": got})

    for stored in reference["conceptos"]:
        got = by_code.get(stored["concepto"])
        if got is None:
            note(stored["concepto"], "(concepto)", "presente", "ausente")
            continue
        checks = (("PRDOS", stored["periodos"], got["PRDOS"], PERIOD_TOLERANCE),
                  ("VLOR_AVSDO", stored["avisado"], got["VLOR_AVSDO"], MONEY_TOLERANCE),
                  ("VLOR_CNSTTDO", stored["constituido"], got["VLOR_CNSTTDO"], MONEY_TOLERANCE),
                  ("FCHA_DSDE", stored["desde"], got["FCHA_DSDE1"], None),
                  ("FCHA_HSTA", stored["hasta"], got["FCHA_HSTA2"] or got["FCHA_HSTA1"], None))
        for field, left, right, tolerance in checks:
            if _differs(left, right, tolerance):
                note(stored["concepto"], field, left, right)
    stored_codes = {item["concepto"] for item in reference["conceptos"]}
    for item in obtained:
        if item["CNCPTO_VLOR"] not in stored_codes:
            note(item["CNCPTO_VLOR"], "(concepto)", "ausente", "presente")
    if _differs(reference["mora"], values.get("FCHA_MRA"), None):
        note("(aviso)", "FCHA_MRA", reference["mora"], values.get("FCHA_MRA"))
    for field, key in (("SUMA_VLOR_AVSDO", "VLOR_AVSDO"), ("SUMA_VLOR_CNSTTDO", "VLOR_CNSTTDO")):
        total = sum(_number(item[key]) or 0 for item in obtained)
        stored_total = reference["aviso"]["avisado" if key == "VLOR_AVSDO" else "constituido"]
        if _differs(stored_total, total, MONEY_TOLERANCE):
            note("(aviso)", field, stored_total, total)
    result = {"estado": "difiere" if differences else "coincide", "codigo": code, "diferencias": differences}
    if int(_number(values.get("CONCEPTOS")) or 0) > MAX_CONCEPTS:
        result["nota"] = f"el paquete devolvió más de {MAX_CONCEPTS} conceptos; solo se compararon los primeros"
    return result


def render_report(comparisons: list[dict], today: str) -> str:
    """Informe en Markdown: resultado por familia, diferencias por campo y detalle de cada diferencia."""
    by_family: dict[str, Counter] = {}
    by_field: Counter = Counter()
    for item in comparisons:
        by_family.setdefault(item["familia"], Counter())[item["resultado"]["estado"]] += 1
        by_field.update(f"{diff['concepto'][:2]}·{diff['campo']}" for diff in item["resultado"]["diferencias"])
    lines = ["# Comparación con la referencia histórica (`PKG_RGSTRO_SNSTROS`)", "",
             f"Generado el {today} por `tools/referencia_historica.py comparar`. La referencia es lo que la forma guardó; "
             "el paquete se consulta con la misma mora y fecha de aviso. Una diferencia no es un defecto hasta descartar una "
             "edición del analista (columna \"Modificado\"), un cambio de datos posterior o la fecha del sistema (recortes).", "",
             "| Familia | Coincide | Difiere | No reproducible |", "|---|---|---|---|"]
    for family in FAMILY_ORDER:
        if family in by_family:
            counts = by_family[family]
            lines.append(f"| {family} | {counts['coincide']} | {counts['difiere']} | {counts['no_reproducible']} |")
    codes = Counter(item["resultado"]["codigo"] for item in comparisons if item["resultado"]["estado"] == "no_reproducible")
    if codes:
        lines += ["", "No reproducibles por código: " + ", ".join(f"{code}: {count}" for code, count in codes.most_common()) + "."]
    if by_field:
        lines += ["", "## Diferencias por concepto y campo", "", "| Concepto·campo | Avisos |", "|---|---|"]
        lines += [f"| {key} | {count} |" for key, count in by_field.most_common()]
        lines += ["", "## Detalle", "", "| Siniestro | Solicitud probada | Familia | Modificado | Concepto | Campo | Forma | Paquete |",
                  "|---|---|---|---|---|---|---|---|"]
        for item in comparisons:
            flag = "sí" if item["modificado_despues"] else "no"
            for diff in item["resultado"]["diferencias"]:
                lines.append(f"| {item['siniestro']} | {item['solicitud_probada']} | {item['familia']} | {flag} | {diff['concepto']} | "
                             f"{diff['campo']} | {diff['forma']} | {diff['paquete']} |")
    return "\n".join(lines) + "\n"


def parse_pair(text: str) -> tuple[int, dict]:
    """`SINIESTRO=SOLICITUD[:SUCURSAL:COMPANIA]` a (siniestro, {solicitud, sucursal?, compania?}).

    Raises:
        ValueError: si el formato no es válido.
    """
    claim, _, target = text.partition("=")
    parts = target.split(":")
    if not claim.isdigit() or not parts[0].isdigit() or len(parts) not in (1, 3) or not all(part.isdigit() for part in parts):
        raise ValueError(f"--par inválido: {text} (formato SINIESTRO=SOLICITUD[:SUCURSAL:COMPANIA])")
    pair = {"solicitud": int(parts[0])}
    if len(parts) == 3:
        pair.update(sucursal=int(parts[1]), compania=int(parts[2]))
    return int(claim), pair


def _rows(cursor, sql: str, **binds: object) -> list[dict]:
    """Filas como diccionarios con nombres en minúscula y fechas en AAAA-MM-DD."""
    cursor.execute(sql, **binds)
    names = [column[0].lower() for column in cursor.description]
    return [{name: _iso(value) for name, value in zip(names, row)} for row in cursor.fetchall()]


def stored_values(cursor, row: dict) -> dict:
    """Lo que la forma guardó para un aviso: totales, amparo, conceptos, deuda y liquidación."""
    claim, mora = row["sna_nmro_snstro"], date.fromisoformat(row["sna_fcha_snstro"])
    notice = _rows(cursor, NOTICE_SQL, sn=claim)[0]
    coverage = next(iter(_rows(cursor, COVERAGE_SQL, sn=claim)), None)
    concepts = [{"concepto": item["vsn_cncpto_vlor"], "periodos": item["vsn_prdos"], "avisado": item["vsn_vlor_avsdo"],
                 "constituido": item["vsn_vlor_cnsttdo"], "desde": item["vsn_fcha_dsde"], "hasta": item["vsn_fcha_hsta"],
                 "modificado": item["vsn_fcha_mdfccion"]} for item in _rows(cursor, CONCEPTS_SQL, sn=claim)]
    debt = next(iter(_rows(cursor, DEBT_SQL, sol=row["sna_nmro_item"], mora=mora)), None)
    settlement = _rows(cursor, SETTLEMENT_SQL, sn=claim)
    amparo = None if coverage is None else {"mora": coverage["ams_fcha_mra"], "avisado": coverage["ams_vlor_avsdo"],
                                            "constituido": coverage["ams_vlor_cnsttdo"], "causa": coverage["ams_cdgo_causa"],
                                            "modificado": coverage["ams_fcha_mdfccion"]}
    return {"aviso": {"avisado": notice["sna_vlor_avsdo"], "constituido": notice["sna_vlor_cnsttdo"],
                      "descripcion_estado": notice["sna_dscrpcion_estdo"]},
            "amparo": amparo, "conceptos": concepts,
            "deuda": None if debt is None else {"dias_desfase": debt["dva_dias_dsfse"], "valor_desfase": debt["dva_vlor_dsfse"]},
            "liquidacion": [{"desde": item["lqt_fcha_dsde"], "hasta": item["lqt_fcha_hsta"], "dias": item["lqt_nmro_dias"],
                             "periodo": item["lqt_prdo"]} for item in settlement],
            "modificado_despues": modified_after_entry(concepts, amparo)}


def sample(run: str, per_family: int, since: date, until: date, limit: int) -> Path:
    """Elige avisos de referencia por familia y guarda lo que la forma escribió. Solo SELECT."""
    from factory.compile_phase import connect, connection_settings

    target = ROOT / "runs" / run / OUTPUT_DIR / "referencias.json"
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        rows = _rows(cursor, SAMPLE_SQL, desde=since, hasta=until, limite=limit)
        traits = [{**row, "tipo_poliza": row["pol_tpoplza"], "mora": row["sna_fcha_snstro"]} for row in rows]
        references = []
        for row in pick_by_family(traits, per_family):
            references.append({"siniestro": int(row["sna_nmro_snstro"]), "familia": row["familia"],
                               "solicitud": int(row["sna_nmro_item"]), "sucursal": int(row["pol_suc_cdgo"]),
                               "compania": int(row["pol_suc_cia_cdgo"]), "tipo_poliza": row["pol_tpoplza"],
                               "mora": row["sna_fcha_snstro"], "fecha_aviso": row["sna_fcha_avso"], **stored_values(cursor, row)})
        connection.rollback()
    target.parent.mkdir(parents=True, exist_ok=True)
    payload = {"generado": date.today().isoformat(), "desde": since.isoformat(), "hasta": until.isoformat(),
               "candidatos": len(rows), "referencias": references}
    target.write_text(json.dumps(payload, ensure_ascii=False, indent=1), encoding="utf-8")
    counts = Counter(item["familia"] for item in references)
    print(f"[referencia] {len(rows)} avisos candidatos, {len(references)} referencias: "
          + ", ".join(f"{family} {counts[family]}" for family in FAMILY_ORDER if counts[family]))
    print(f"[referencia] -> {target}")
    return target


def compare(run: str, pairs: dict[int, dict]) -> Path:
    """Consulta el paquete para cada referencia (sobre su solicitud de prueba si hay par) y escribe el informe."""
    from factory.compile_phase import connect, connection_settings
    from perfilar_consulta import Consulta

    folder = ROOT / "runs" / run / OUTPUT_DIR
    references = json.loads((folder / "referencias.json").read_text(encoding="utf-8"))["referencias"]
    unknown = set(pairs) - {item["siniestro"] for item in references}
    if unknown:
        raise SystemExit(f"--par con siniestros que no están en referencias.json: {sorted(unknown)}")
    if pairs:
        references = [item for item in references if item["siniestro"] in pairs]
    paths = [*HEADER_FIELDS, *(f"CONCEPTOS({index}).{field}" for index in range(1, MAX_CONCEPTS + 1) for field in CONCEPT_FIELDS)]
    comparisons = []
    with connect(connection_settings()) as connection:
        consulta = Consulta(run, connection.cursor())
        for reference in references:
            target = {"solicitud": reference["solicitud"], "sucursal": reference["sucursal"], "compania": reference["compania"],
                      **pairs.get(reference["siniestro"], {})}
            entry = {"P_NMRO_SLCTUD": target["solicitud"], "P_CDGO_SUCURSAL": target["sucursal"],
                     "P_CDGO_COMPANIA": target["compania"], "P_FCHA_AVISO": reference["fecha_aviso"], "P_FCHA_MRA": reference["mora"]}
            code, warnings, values = consulta.run(entry, paths)
            connection.rollback()
            result = compare_reference(reference, code, values)
            if reference["familia"] in DATE_SENSITIVE_FAMILIES and result["estado"] == "difiere":
                result["nota"] = "el recorte depende de la fecha del sistema: confirmar antes de tomarlo como defecto"
            comparisons.append({"siniestro": reference["siniestro"], "familia": reference["familia"],
                                "solicitud_probada": target["solicitud"], "par": reference["siniestro"] in pairs,
                                "modificado_despues": reference["modificado_despues"], "advertencias": warnings, "resultado": result})
            print(f"[comparar] {reference['siniestro']} {reference['familia']}: {result['estado']} ({code})", flush=True)
    today = date.today().isoformat()
    (folder / "comparacion.json").write_text(json.dumps({"generado": today, "comparaciones": comparisons}, ensure_ascii=False, indent=1),
                                             encoding="utf-8")
    report = folder / "COMPARACION.md"
    report.write_text(render_report(comparisons, today), encoding="utf-8")
    print(f"[comparar] -> {report}")
    return report


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("accion", choices=("muestra", "comparar"))
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--por-familia", type=int, default=8, help="muestra: avisos por familia")
    parser.add_argument("--desde", type=date.fromisoformat, default=date(2026, 11, 1), help="muestra: fecha de aviso desde")
    parser.add_argument("--hasta", type=date.fromisoformat, default=date(2026, 11, 30),
                        help="muestra: fecha de aviso hasta (por defecto antes de las altas de prueba de diciembre)")
    parser.add_argument("--limite", type=int, default=4000, help="muestra: avisos candidatos que se leen")
    parser.add_argument("--par", action="append", default=[], help="comparar: SINIESTRO=SOLICITUD[:SUCURSAL:COMPANIA] (repetible)")
    args = parser.parse_args()
    if args.accion == "muestra":
        sample(args.corrida, args.por_familia, args.desde, args.hasta, args.limite)
        return
    sys.path.insert(0, str(ROOT / "tools"))
    try:
        pairs = dict(parse_pair(item) for item in args.par)
    except ValueError as error:
        raise SystemExit(str(error)) from error
    compare(args.corrida, pairs)


if __name__ == "__main__":
    main()
