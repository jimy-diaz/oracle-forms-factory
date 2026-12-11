"""Perfila la salida de PRC_CONSULTAR_SOLICITUD para solicitudes que ya dieron código 0 en el barrido.

Sirve para armar casos de comportamiento (resultado 0) con una comprobación que salga de un SELECT: antes de elegir el valor
esperado hay que ver qué devuelve la consulta para cada solicitud (tamaño de listas, orígenes, póliza, fechas, períodos).
Solo lectura, `ROLLBACK` en cada llamada. No imprime identificaciones ni nombres de personas.

Uso: python -X utf8 tools/perfilar_consulta.py [--corrida NOMBRE] [--solicitudes 123,456] [--limite N] [--grupo NOMBRE]
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from factory.compile_phase import connect, connection_settings  # noqa: E402
from factory.test_scenario import build_block, is_read_only, parse_output, records_with_warnings, spec_types  # noqa: E402

DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
PACKAGE = "PKG_RGSTRO_SNSTROS"
OPERATION = "PRC_CONSULTAR_SOLICITUD"
PATHS = ["PRS_TPO_IDNTFCCION", "NMRO_PLZA", "CLSE_PLZA", "RAM_CDGO", "POLIZA_SIMON", "TIPO_POLIZA", "FCHA_MRA", "FCHA_DSDE_COBRO",
         "FCHA_HSTA_COBRO", "FCHA_PGO", "PERIODOS", "REQUIERE_DIRECCION", "SUM_VLOR_AVSDO", "SUM_VLOR_CNSTTDO", "AVISOS", "RIESGOS",
         "CONCEPTOS", "ARRENDATARIOS", "ADVERTENCIAS", "RIESGOS(1).ORIGEN", "CONCEPTOS(1).ORIGEN", "CONCEPTOS(1).CNCPTO_VLOR",
         "CONCEPTOS(1).PRDOS", "CONCEPTOS(1).VLOR_AVSDO", "CONCEPTOS(1).VLOR_AVSDO_MENSUAL", "ARRENDATARIOS(1).ORIGEN",
         "AVISOS(1).NMRO_SNSTRO"]


def candidates(run_dir: Path, only: list[int] | None, group: str | None, limit: int) -> list[dict]:
    """Entradas del barrido con código 0 y fecha de aviso, una por solicitud."""
    rows = [json.loads(line) for line in (run_dir / "barrido_consulta.jsonl").read_text(encoding="utf-8").splitlines() if line.strip()]
    seen, out = set(), []
    for row in rows:
        if row["obtenido"] != 0 or "P_FCHA_AVISO" not in row["entrada"] or row["variante"] != "base":
            continue
        if (only and row["solicitud"] not in only) or (group and row["grupo"] != group) or row["solicitud"] in seen:
            continue
        seen.add(row["solicitud"])
        out.append(row)
    return out[:limit]


class Consulta:
    """Ejecuta PRC_CONSULTAR_SOLICITUD con la misma conexión y devuelve código, advertencias y valores de PATHS."""

    def __init__(self, run: str, cursor) -> None:
        """Prepara el bloque con el diseño y la especificación de la corrida (la operación debe ser de solo lectura)."""
        run_dir = ROOT / "runs" / run
        design = json.loads((run_dir / "design.json").read_text(encoding="utf-8"))
        self.operation = next(p for p in design["procedimientos"] if p["nombre"] == OPERATION and p["visibilidad"] != "privado")
        if not is_read_only(self.operation):
            raise SystemExit(f"{OPERATION} no está declarada de solo lectura")
        types = {field["nombre"]: str(field["tipo"]).upper() for field in design["entrada"]}
        spec = (run_dir / "output" / f"{PACKAGE}.pks").read_text(encoding="utf-8")
        self.warning_records, self.spec_kinds = records_with_warnings(spec), spec_types(spec)
        self.scenario = {"entrada": {"P_USUARIO": "UTPLSQL"}, "_tipos": types}
        self.cursor = cursor

    def run(self, entry: dict, paths: list[str] | None = None) -> tuple[int, list[int], dict[str, str]]:
        """(código, advertencias, valores por ruta); no confirma nada."""
        case = {"id": "PERFIL", "operacion": OPERATION, "entrada": entry, "esperado": {"codigo": 0}, "conceptos": [],
                "comprobar": [{"campo": path, "no_nulo": True} for path in (paths or PATHS)]}
        outputs = {name: self.cursor.var(str, 4000) for name in ("mensaje", "regla", "avisos", "traza", "salida", "hoy")}
        code = self.cursor.var(int)
        self.cursor.execute(build_block(PACKAGE, self.operation, self.scenario, case, self.warning_records, self.spec_kinds),
                            codigo=code, **outputs)
        self.cursor.connection.rollback()
        warnings = [int(item) for item in (outputs["avisos"].getvalue() or "").split(",") if item]
        values = {key: value for key, value in parse_output(outputs["salida"].getvalue()).items() if value not in (None, "")}
        return code.getvalue(), warnings, values


def profile(run: str, only: list[int] | None, group: str | None, limit: int) -> None:
    """Imprime una línea por solicitud con los valores de PATHS."""
    with connect(connection_settings()) as connection:
        consulta = Consulta(run, connection.cursor())
        for row in candidates(ROOT / "runs" / run, only, group, limit):
            code, warnings, values = consulta.run(row["entrada"])
            print(row["grupo"], row["solicitud"], row["entrada"]["P_CDGO_SUCURSAL"], code, warnings, json.dumps(values, ensure_ascii=False))


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--solicitudes", help="lista separada por comas")
    parser.add_argument("--grupo")
    parser.add_argument("--limite", type=int, default=15)
    args = parser.parse_args()
    only = [int(item) for item in args.solicitudes.split(",")] if args.solicitudes else None
    profile(args.corrida, only, args.grupo, args.limite)


if __name__ == "__main__":
    main()
