"""Orquestador de la fábrica de reglas: el orden de las fases vive aquí, no en un agente.

Uso:
    python orchestrator.py --forma ARGSTROADCNAL_M --novedades AC,TS --paquete PKG_NVDDES_SLCTDES --fase locate
    python orchestrator.py ... --requerimiento hu.md   # requerimiento (HU) opcional que agrega o cambia reglas
    python orchestrator.py ... --fase todas            # locate -> extract -> classify -> recall (se detiene en el Gate 1)
    python orchestrator.py ... --fase aprobar --aprobador "nombre"          # Gate 1: aprueba rules.json
    python orchestrator.py ... --fase design                                # fase 3 (exige Gate 1)
    python orchestrator.py ... --fase aprobar-diseno --aprobador "nombre"   # Gate 2: aprueba design.json
    python orchestrator.py ... --fase generate                              # fase 4 (exige Gates 1 y 2)
    python orchestrator.py ... --fase verify                                # fase 5: comprobaciones sin LLM
    python orchestrator.py ... --fase objetos_bd [--profundidad 2]          # triggers y paquetes de la base (sin LLM)
    python orchestrator.py ... --fase objetos_resumen                       # agente: explica esos objetos (exige objetos_bd)
    python orchestrator.py ... --fase titulos                              # agente: títulos cortos de reglas, reglas implícitas y objetos (incremental)
python orchestrator.py ... --fase preguntas                             # registro unificado de preguntas abiertas (sin LLM)
    python orchestrator.py ... --fase pruebas                               # casos de prueba derivados de las reglas + esqueleto utPLSQL (sin LLM)
    python orchestrator.py ... --fase ejecutar_pruebas                      # corre en dev los casos por regla de escenario_pruebas.json, ROLLBACK por caso y vigilancia de escritura
    python orchestrator.py ... --fase compilar [--confirmar-compilar HOST] [--reemplazar]  # verifica (o compila) en el esquema de desarrollo
    python orchestrator.py ... --fase trazabilidad                          # TRAZABILIDAD.md: objetos de la forma usados, descartados y sin cubrir en el paquete (sin LLM)
    python orchestrator.py ... --fase tamanos                               # tipo y longitud de las columnas del diccionario (solo SELECT), para verify
    python orchestrator.py ... --fase tablero                               # runs/TABLERO.html con las medidas de todas las corridas (puede ir sin --forma, --alcance ni --paquete)
    python orchestrator.py ... --fase resumen                               # RESUMEN_CORRIDA.md: el detalle de la corrida en markdown
    python orchestrator.py ... --fase hojas                                 # runs/<corrida>/exportacion/REGLAS_<paquete>_<fecha>.xlsx: pestañas Resumen y Completo para Google Sheets (sin LLM); con --publicar-sheets además crea la hoja en Google Sheets (OAuth)
"""
import argparse
import sys
from pathlib import Path

from factory.agent_runner import AgentError
from factory.compile_phase import CompileError, run_compile
from factory.field_sizes import run_sizes
from factory.traceability_phase import run_traceability
from factory.config import NOVEDADES_VALIDAS, PERFIL_FUNCIONALIDADES, RunParams
from factory.context_builder import run_locate
from factory.dashboard_phase import run_dashboard, run_dashboard_all, run_summary
from factory.db_dictionary import run_dictionary
from factory.db_probe import run_probe_export
from factory.design_check import check_design
from factory.design_phase import run_design
from factory.design_schema import load_json_object
from factory.document_phase import run_document
from factory.generate_phase import run_generate
from factory.metrics import measure_phase
from factory.objects_phase import run_objetos_bd
from factory.objects_summary_phase import run_objetos_resumen
from factory.gates import approve_gate
from factory.inventory_phase import run_inventory
from factory.perfil_funcionalidades import valid_functionalities
from factory.phases import run_classify, run_extract
from factory.questions_registry import run_questions
from factory.recall_check import run_recall
from factory.rules_doc import run_rules_doc
from factory.sheets_export import run_sheets_export
from factory.sheets_publish import SheetsError
from factory.test_cases import run_tests_phase
from factory.test_scenario import run_scenario_phase
from factory.titles_phase import run_titulos
from factory.verify_phase import run_verify

FASES_SECUENCIA = ("locate", "extract", "classify", "recall")
FASES_APROBACION = {"aprobar": "gate1", "aprobar-diseno": "gate2"}
FASES_SUELTAS = ("design", "generate", "verify", "sondeo", "documentar", "diccionario", "inventario", "reglas", "objetos_bd", "objetos_resumen", "titulos", "preguntas", "pruebas", "ejecutar_pruebas", "compilar", "tamanos", "trazabilidad", "tablero", "resumen", "hojas")
ACCIONES = {
    "locate": run_locate,
    "extract": run_extract,
    "classify": run_classify,
    "recall": run_recall,
    "design": run_design,
    "generate": run_generate,
    "verify": run_verify,
    "sondeo": run_probe_export,
    "documentar": run_document,
    "diccionario": run_dictionary,
    "inventario": run_inventory,
    "reglas": run_rules_doc,
    "objetos_bd": run_objetos_bd,
    "objetos_resumen": run_objetos_resumen,
    "titulos": run_titulos,
    "preguntas": run_questions,
    "pruebas": run_tests_phase,
    "ejecutar_pruebas": run_scenario_phase,
    "compilar": run_compile,
    "tamanos": run_sizes,
    "trazabilidad": run_traceability,
    "tablero": run_dashboard,
    "resumen": run_summary,
    "hojas": run_sheets_export,
}


def parse_args(argv: list[str]) -> argparse.Namespace:
    """Define y lee los argumentos de línea de comandos."""
    parser = argparse.ArgumentParser(description="Fábrica de reglas: Oracle Forms -> paquete PL/SQL")
    parser.add_argument("--forma", help="Nombre del módulo, p.ej. ARGSTROADCNAL_M")
    parser.add_argument(
        "--alcance", "--novedades", dest="alcance",
        help="Lista separada por comas: novedades (AC,TS) o funcionalidades del documento (F9,F10)",
    )
    parser.add_argument("--paquete", help="Paquete objetivo, p.ej. PKG_NVDDES_SLCTDES")
    parser.add_argument("--requerimiento", help="Archivo de texto con el requerimiento (HU), opcional")
    fases = (*FASES_SECUENCIA, *FASES_SUELTAS, *FASES_APROBACION, "todas")
    parser.add_argument("--fase", default="todas", choices=fases)
    parser.add_argument("--aprobador", default="", help="Quién aprueba el gate (fases aprobar*)")
    parser.add_argument("--profundidad", type=int, default=2, choices=range(1, 5), help="Saltos de la cascada en objetos_bd (1 a 4)")
    parser.add_argument("--forzar", action="store_true", help="Ignora la caché y regenera todo")
    parser.add_argument("--sin-bd", action="store_true", help="Permite la fase design sin db_dictionary.json ni objetos_bd.json")
    parser.add_argument("--reusar-diccionario", default="", metavar="CORRIDA", help="Fase diccionario: toma de esta corrida (mismo esquema) las filas de las tablas que faltan")
    parser.add_argument("--sobrescribir-manual", action="store_true", help="Fase generate: sobrescribe correcciones hechas a mano en output/ (se respaldan antes)")
    parser.add_argument("--confirmar-compilar", default="", metavar="HOST", help="Fase compilar: escribe en la base; debe coincidir con SAI_ORACLE_HOST. Sin esto solo verifica")
    parser.add_argument("--reemplazar", action="store_true", help="Fase compilar: reemplaza un paquete que ya existe (se respalda antes)")
    parser.add_argument("--publicar-sheets", action="store_true", help="Fase hojas: además del .xlsx, crea una hoja nueva en Google Sheets con tu usuario (OAuth; ver README)")
    parser.add_argument("--aceptar-hallazgos", default="", metavar="MOTIVO", help="Aprueba el Gate 2 pese a columnas inexistentes en el diseño, o compila (--confirmar-compilar) pese a hallazgos de verify; el motivo queda en el registro")
    args = parser.parse_args(argv)
    missing = [f"--{name}" for name in ("forma", "alcance", "paquete") if not getattr(args, name)]
    if missing and not (args.fase == "tablero" and len(missing) == 3):  # el tablero es de todas las corridas: no necesita ninguna
        parser.error(f"faltan argumentos: {', '.join(missing)}")
    return args


def build_params(args: argparse.Namespace) -> RunParams:
    """Construye y valida los parámetros de la corrida."""
    scope = tuple(code.strip().upper() for code in args.alcance.split(",") if code.strip())
    params = RunParams(
        forma=args.forma.upper(),
        alcance=scope,
        paquete=args.paquete.upper(),
        requerimiento=_resolve_requirement(args.requerimiento),
        forzar=args.forzar,
        profundidad=args.profundidad,
        sin_bd=args.sin_bd,
        reusar_diccionario=args.reusar_diccionario,
        sobrescribir_manual=args.sobrescribir_manual,
        compilar_en=args.confirmar_compilar,
        reemplazar=args.reemplazar,
        publicar_sheets=args.publicar_sheets,
        aceptar_hallazgos=args.aceptar_hallazgos,
    )
    if args.publicar_sheets and args.fase != "hojas":
        raise SystemExit("--publicar-sheets solo se usa con --fase hojas")
    invalid = _invalid_scope(params)
    if not scope or invalid:
        raise SystemExit(f"Alcance inválido para el perfil {params.perfil}: {sorted(invalid) or 'vacío'}")
    return params


def _invalid_scope(params: RunParams) -> set[str]:
    """Elementos del alcance que el perfil no reconoce (novedades fijas; funcionalidades según el documento)."""
    if params.perfil == PERFIL_FUNCIONALIDADES:
        if not params.doc_path.is_file():
            raise SystemExit(f"No existe la documentación de la forma: {params.doc_path}")
        return set(params.alcance) - valid_functionalities(params.doc_path.read_text(encoding="utf-8"))
    return set(params.alcance) - NOVEDADES_VALIDAS


def _resolve_requirement(value: str | None) -> Path | None:
    """Valida que el archivo del requerimiento exista."""
    if not value:
        return None
    path = Path(value).resolve()
    if not path.is_file():
        raise SystemExit(f"No existe el requerimiento: {path}")
    return path


def main(argv: list[str]) -> int:
    """Punto de entrada; devuelve el código de salida del proceso."""
    args = parse_args(argv)
    if args.fase == "tablero" and not args.forma:
        print(f"[tablero] -> {run_dashboard_all()}")
        return 0
    params = build_params(args)
    if args.fase in FASES_APROBACION:
        return _approve(params, FASES_APROBACION[args.fase], args.aprobador, args.aceptar_hallazgos)
    phases = FASES_SECUENCIA if args.fase == "todas" else (args.fase,)
    try:
        for phase in phases:
            result = measure_phase(params.run_dir, phase, lambda phase=phase: ACCIONES[phase](params))
            print(f"[{phase}] -> {result}")
    except (AgentError, CompileError, SheetsError, ValueError, FileNotFoundError) as error:
        print(f"[ERROR] {error}", file=sys.stderr)
        return 1
    if args.fase == "todas":
        print(f"Gate 1 pendiente: revisa {params.run_dir / 'rules.md'} y ejecuta --fase aprobar")
    return 0


def _approve(params: RunParams, gate: str, approver: str, exceptions: str) -> int:
    """Registra la aprobación humana de un gate; el Gate 2 exige resolver o aceptar los hallazgos de la verificación previa."""
    if not approver:
        raise SystemExit("Las fases aprobar* requieren --aprobador")
    try:
        if gate == "gate2" and not exceptions and _has_design_findings(params):
            return 1
        print(f"{gate} aprobado: {approve_gate(params.run_dir, gate, approver, exceptions)}")
    except FileNotFoundError as error:
        print(f"[ERROR] {error}", file=sys.stderr)
        return 1
    return 0


def _has_design_findings(params: RunParams) -> bool:
    """Muestra los hallazgos de la verificación previa del diseño; True si hay y bloquean la aprobación."""
    design_path = params.run_dir / "design.json"
    if not design_path.exists():
        return False
    findings = check_design(load_json_object(design_path), params.run_dir).findings
    if findings:
        print(f"[ERROR] El diseño menciona {len(findings)} columnas que no existen en el diccionario:", file=sys.stderr)
        print("\n".join(f"  - {item}" for item in findings), file=sys.stderr)
        print('Corrígelo (--fase design --forzar) o apruébalo con --aceptar-hallazgos "motivo"', file=sys.stderr)
    return bool(findings)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

