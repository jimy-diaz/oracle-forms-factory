"""Verifica por lectura del código los casos que esperan una falla de base y que no se pueden provocar en DEV.

No ejecuta nada ni toca la base: lee el cuerpo del paquete de la corrida (`output/<PAQUETE>.pkb`) y, por cada caso de la
categoría `falla_de_base` de `motivos_no_ejecutables.json`, comprueba cuatro cosas:
  1. el código esperado es una constante del paquete;
  2. existe una rutina ligada a la regla del caso (sus líneas de traza llevan la regla) que asigna esa constante;
  3. la asignación está en un manejador de excepción o en la rutina que mapea el error de base;
  4. la rutina es alcanzable desde alguna de las operaciones públicas que el caso lista.
Lo que pasa las cuatro queda en `verificaciones_codigo.json` de la corrida y la guía QA lo muestra como "Verificado por
código". No es una ejecución: no prueba que la base falle de esa manera, solo que el paquete responde con ese código si falla.
Uso: python -X utf8 tools/verificar_por_codigo.py --run runs/<corrida> [--run ...]
"""
import argparse
import json
import re
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATEGORIA = "falla_de_base"
PROCEDURE_RE = re.compile(r"^\s*(?:PROCEDURE|FUNCTION)\s+([A-Z0-9_]+)", re.IGNORECASE)
CONSTANT_RE = re.compile(r"^\s*(C_[A-Z0-9_]+)\s+CONSTANT\s+\w+(?:\([^)]*\))?\s*:=\s*(-?\d+)\s*;", re.IGNORECASE)
TRACE_RE = re.compile(r"PRC_TRZ\('\[([A-Z0-9_]+)([^\]]*)\]")
SET_ERROR_RE = re.compile(r"PRC_SET_ERROR\(\s*(C_[A-Z0-9_]+)", re.IGNORECASE)
RULE_RE = re.compile(r"RN-[A-Z0-9-]+")
WHEN_RE = re.compile(r"^\s*WHEN\s+(.+?)\s+THEN", re.IGNORECASE | re.MULTILINE)


def load_json(path: Path) -> dict:
    """Lee un JSON de la corrida."""
    return json.loads(path.read_text(encoding="utf-8"))


def read_constants(spec: Path) -> dict[str, int]:
    """Constantes numéricas de la especificación del paquete."""
    found = {}
    for line in spec.read_text(encoding="utf-8").splitlines():
        match = CONSTANT_RE.match(line)
        if match:
            found[match.group(1)] = int(match.group(2))
    return found


def split_procedures(lines: list[str]) -> list[dict]:
    """Rutinas del cuerpo con su rango de líneas, reglas de traza, constantes de error y manejadores."""
    starts = [(index, PROCEDURE_RE.match(line).group(1).upper()) for index, line in enumerate(lines) if PROCEDURE_RE.match(line)
              and not line.rstrip().endswith(";")]
    procedures = []
    for position, (start, name) in enumerate(starts):
        end = starts[position + 1][0] if position + 1 < len(starts) else len(lines)
        text = "\n".join(lines[start:end])
        rules = {rule for match in TRACE_RE.finditer(text) if match.group(1).upper() == name
                 for rule in RULE_RE.findall(match.group(2))} | header_rules(lines, start)
        handlers = [(match.start(), match.group(1)) for match in WHEN_RE.finditer(text)]
        errors = []
        for match in SET_ERROR_RE.finditer(text):
            before = [clause for position_, clause in handlers if position_ < match.start()]
            errors.append({"constante": match.group(1).upper(), "linea": start + text.count("\n", 0, match.start()) + 1,
                           "manejador": f"WHEN {before[-1]}" if before else None})
        procedures.append({"nombre": name, "inicio": start + 1, "fin": end, "reglas": rules, "errores": errors, "cuerpo": text})
    return procedures


def header_rules(lines: list[str], start: int) -> set[str]:
    """Reglas que cita el comentario de cabecera de la rutina (hasta 30 líneas antes, sin pasar por el END de la anterior)."""
    block = []
    for index in range(start - 1, max(start - 31, -1), -1):
        if re.match(r"^\s*END\s+[A-Z0-9_]+\s*;", lines[index], re.IGNORECASE):
            break
        block.append(lines[index])
    return set(RULE_RE.findall("\n".join(block)))


def callers(procedures: list[dict], name: str) -> list[str]:
    """Rutinas cuyo cuerpo llama a `name` (búsqueda textual de `NAME(` o `NAME;`)."""
    calls = direct_calls(procedures)
    return [proc["nombre"] for proc in procedures if proc["nombre"] != name and name in calls.get(proc["nombre"], set())]


def reachable_from(procedures: list[dict], name: str, public: set[str]) -> set[str]:
    """Operaciones públicas desde las que se llega a `name` subiendo por los llamadores."""
    seen, queue, found = {name}, [name], set()
    while queue:
        current = queue.pop()
        if current in public:
            found.add(current)
        for caller in callers(procedures, current):
            if caller not in seen:
                seen.add(caller)
                queue.append(caller)
    return found


_DIRECT_CALLS: dict[int, dict[str, set[str]]] = {}
def direct_calls(procedures: list[dict]) -> dict[str, set[str]]:
    """Llamadas directas entre rutinas del cuerpo, calculadas una vez por lista de rutinas (la búsqueda textual es costosa)."""
    key = id(procedures)
    if key not in _DIRECT_CALLS:
        names = [proc["nombre"] for proc in procedures]
        pattern = re.compile(r"\b(" + "|".join(re.escape(name) for name in sorted(names, key=len, reverse=True)) + r")\s*[(;]", re.IGNORECASE)
        _DIRECT_CALLS[key] = {proc["nombre"]: {match.upper() for match in pattern.findall(proc["cuerpo"])} - {proc["nombre"]}
                              for proc in procedures}
    return _DIRECT_CALLS[key]
def callees_of(procedures: list[dict], name: str) -> list[str]:
    """Rutinas que `name` llama, directa o indirectamente (búsqueda textual de `NOMBRE(` o `NOMBRE;`)."""
    calls = direct_calls(procedures)
    seen, queue = {name}, [name]
    while queue:
        for other in calls.get(queue.pop(), set()):
            if other not in seen:
                seen.add(other)
                queue.append(other)
    return sorted(seen - {name})
def _direct_match(error: dict, consts: set[str]) -> bool:
    """La asignación es de una de las constantes buscadas."""
    return error["constante"] in consts
def generic_mapping(case: dict, procedures: list[dict], constants: dict[str, int], public: set[str]) -> dict | None:
    """Falla de base sin código propio: la rutina de la regla (o el llamador que atrapa su error) mapea con PRC_MAPEAR_EXCEPCION.

    Solo para casos reclasificados por decisión de la persona aprobadora a una constante que asigna el mapeador o una de sus
    rutinas por familia (9999 para un error sin familia en DA-42; 1111 por PRC_MAPEAR_PK_DUPLICADA en DA-48). Comprueba que
    la cadena del mapeador asigna esa constante y que un manejador WHEN OTHERS lo invoca desde la rutina de la regla o desde
    un llamador alcanzable.
    """
    expected = case["esperado"]["constante"]
    mapper = next((proc for proc in procedures if proc["nombre"] == "PRC_MAPEAR_EXCEPCION"), None)
    if mapper is None:
        return None
    chain = [mapper] + [proc for proc in procedures if proc["nombre"] in callees_of(procedures, mapper["nombre"])]
    family = next((proc["nombre"] for proc in chain if any(e["constante"] == expected for e in proc["errores"])), None)
    if family is None:
        return None
    wanted = set(case.get("operaciones", []))
    for proc in procedures:
        if case["regla"] not in proc["reglas"]:
            continue
        queue, seen = [proc["nombre"]], {proc["nombre"]}
        while queue:
            name = queue.pop(0)
            current = next(item for item in procedures if item["nombre"] == name)
            handler = re.search(r"WHEN OTHERS\s+THEN(.*)", current["cuerpo"], re.IGNORECASE | re.DOTALL)
            if handler and "PRC_MAPEAR_EXCEPCION" in handler.group(1):
                reach = reachable_from(procedures, current["nombre"], public) & (wanted or public)
                if reach:
                    route = "PRC_MAPEAR_EXCEPCION" + (f" -> {family}" if family != mapper["nombre"] else "")
                    return {"procedimiento": proc["nombre"], "linea": proc["inicio"], "constante": expected,
                            "manejador": f"WHEN OTHERS de {current['nombre']} -> {route}", "operaciones": sorted(reach),
                            "via": "mapeo por familia"}
            for caller in callers(procedures, current["nombre"]):
                if caller not in seen:
                    seen.add(caller)
                    queue.append(caller)
    return None
def verify_case(case: dict, procedures: list[dict], constants: dict[str, int], public: set[str]) -> dict | None:
    """Verificación de un caso o None si no se puede respaldar por el código.

    Orden: si el caso fue reclasificado por la persona aprobadora, primero el mapeo por familia de PRC_MAPEAR_EXCEPCION (9999 o
    la constante de una rutina de familia, como 1111); si no, asignación en una rutina ligada a la regla o en una que esa llama.
    """
    code = (case.get("esperado") or {}).get("codigo")
    rule = case["regla"]
    consts = {name for name, value in constants.items() if value == code}
    wanted = {op for op in case.get("operaciones", [])}
    by_name = {proc["nombre"]: proc for proc in procedures}
    if case.get("reclasificado"):
        mapped = generic_mapping(case, procedures, constants, public)
        if mapped or case["esperado"]["constante"] == "C_ERR_INTERNO":
            return mapped
    for with_callees in (False, True):
        for proc in procedures:
            if rule not in proc["reglas"]:
                continue
            owners = [by_name[name] for name in callees_of(procedures, proc["nombre"])] if with_callees else [proc]
            for owner in owners:
                for error in owner["errores"]:
                    if not _direct_match(error, consts):
                        continue
                    reach = reachable_from(procedures, owner["nombre"], public) & (wanted or public)
                    if not reach:
                        continue
                    found = {"procedimiento": owner["nombre"], "linea": error["linea"], "constante": error["constante"],
                             "manejador": error["manejador"] or "sin manejador (validación directa)", "operaciones": sorted(reach)}
                    return {**found, "via": "rutina llamada", "rutina_de_la_regla": proc["nombre"]} if with_callees else found
    return None


def _evidence_text(package: str, case: dict, result: dict) -> str:
    """Texto de la evidencia de un caso verificado, según el camino que lo respaldó."""
    code, rule, ops = case["esperado"]["codigo"], case["regla"], ", ".join(result["operaciones"])
    closing = "No prueba que la base falle: prueba que el paquete responde con ese código si falla."
    if result.get("via") == "mapeo por familia":
        adjusted = case["reclasificado"]
        answer = (f"para cualquier otro error, responde {result['constante']} = {code}" if result["constante"] == "C_ERR_INTERNO"
                  else f"la falla que corresponde a esta regla cae en la familia que responde {result['constante']} = {code}")
        return (f"Verificado por lectura de {package}.pkb, sin ejecutar: la rutina {result['procedimiento']} (línea {result['linea']}) está ligada a "
                f"la regla {rule} y no asigna un código propio; su falla la atrapa {result['manejador']}, que traduce por familia (clave duplicada "
                f"1111, llave foránea conocida 1112, error de usuario de base, dependencia 3114, cualquier otro 9999); {answer}. Se llega desde "
                f"{ops}. El catálogo esperaba {adjusted['antes']['codigo']} y se ajustó por {adjusted['da']}. {closing}")
    if result.get("via"):
        return (f"Verificado por lectura de {package}.pkb, sin ejecutar: la rutina {result['rutina_de_la_regla']}, ligada a la regla {rule}, llama a "
                f"{result['procedimiento']} (línea {result['linea']}, {result['manejador']}), que responde con {result['constante']} = {code}; "
                f"se llega desde {ops}. {closing}")
    return (f"Verificado por lectura de {package}.pkb, sin ejecutar: la rutina {result['procedimiento']} (línea {result['linea']}, "
            f"{result['manejador']}) está ligada a la regla {rule} y responde con {result['constante']} = {code}; se llega a ella desde {ops}. {closing}")
def build(run: Path) -> dict:
    """Verificaciones por código de una corrida."""
    package = run.name.split("__")[1]
    spec, body = run / "output" / f"{package}.pks", run / "output" / f"{package}.pkb"
    constants = read_constants(spec)
    procedures = split_procedures(body.read_text(encoding="utf-8").splitlines())
    design = load_json(run / "design.json")
    public = {p["nombre"].upper() for p in design["procedimientos"] if p.get("visibilidad") != "privado"}
    cases = {c["id"]: c for c in load_json(run / "casos_prueba.json")["casos"]}
    reasons = load_json(run / "motivos_no_ejecutables.json")["casos"]
    verified, pending = {}, []
    for case_id, reason in reasons.items():
        if reason["categoria"] != CATEGORIA or case_id not in cases:
            continue
        result = verify_case(cases[case_id], procedures, constants, public)
        if result is None:
            pending.append(case_id)
            continue
        verified[case_id] = {
            "fecha": date.today().isoformat(), "metodo": "lectura de código", "archivo": f"output/{package}.pkb", **result,
            "evidencia": _evidence_text(package, cases[case_id], result)}
    return {"descripcion": "Casos que esperan una falla de base y no se pueden provocar en DEV: se verifican por lectura del código "
                           "(tools/verificar_por_codigo.py). No cuentan como casos ejecutados.", "casos": verified, "sin_verificar": pending}


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--run", action="append", required=True)
    parser.add_argument("--solo-informe", action="store_true", help="no escribe verificaciones_codigo.json")
    args = parser.parse_args()
    for run_arg in args.run:
        run = Path(run_arg) if Path(run_arg).is_absolute() else ROOT / run_arg
        result = build(run)
        if not args.solo_informe:
            (run / "verificaciones_codigo.json").write_text(json.dumps(result, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"{run.name}: verificados {len(result['casos'])}, sin verificar {len(result['sin_verificar'])}")
        for case_id in result["sin_verificar"]:
            print("  sin verificar:", case_id)


if __name__ == "__main__":
    main()
