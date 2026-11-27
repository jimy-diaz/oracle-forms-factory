"""Registro unificado de preguntas abiertas de una corrida (sin LLM).

Reúne en `preguntas_negocio.json` lo que hoy está disperso: las decisiones abiertas del diseño, los comentarios
`-- PENDIENTE` del código generado y las reglas implícitas que propone `objetos_resumen`. Cada pregunta lleva un
responsable (negocio, arquitectura, dba u otros) y una prioridad. Los dos son una heurística por palabras clave que
la persona puede cambiar en el tablero; las respuestas viven en `preguntas_respuestas.json` y se reaplican en cada corrida.
"""
import hashlib
import json
import re
import unicodedata
from datetime import date
from pathlib import Path

from factory.config import RunParams
from factory.implicit_priority import load_context, priority_of, render_priority_doc, score_rule
from factory.plsql_scan import find_definitions
from factory.questions_doc import render_questions_doc

QUESTIONS_FILE = "preguntas_negocio.json"
ANSWERS_FILE = "preguntas_respuestas.json"
RESPONSABLES = ("negocio", "arquitectura", "dba", "otros")
ESTADOS = ("abierta", "respondida", "descartada", "cubierta")
PRIORIDADES = ("alta", "media", "baja")
EDITABLE_FIELDS = ("estado", "responsable", "prioridad", "respuesta", "responde", "fecha")
TIPO_DECISION, TIPO_PENDIENTE, TIPO_IMPLICITA = "decision_diseno", "pendiente_codigo", "regla_implicita"
PENDING_RE = re.compile(r"--\s*PENDIENTE:\s*(.+)")
TOKEN_RE = re.compile(r"[A-Z][A-Z0-9_]{3,}")
COVERAGE_MIN_SHARED = 3
COVERAGE_MIN_RATIO = 0.6
# Palabra -> peso. Cada palabra cuenta una vez por pregunta, para que los nombres de rutinas no inflen el puntaje.
KEYWORDS: dict[str, dict[str, int]] = {
    "dba": {"trigger": 3, "columna": 3, "secuencia": 3, "autonom": 3, "existencia": 2, "objetos de base": 2, " user": 2,
            "indice": 2, "invalid": 2, "diccionario": 2, "esquema": 2, "permiso": 2, "sinonimo": 2, "tabla ": 1,
            "auditoria": 1, "base de datos": 1},
    "arquitectura": {"commit": 3, "rollback": 3, "transaccion": 3, "firma": 3, "p_confirmar": 3, "atomicidad": 3,
                     "global.": 2, "parametro": 2, "constante": 2, "c_cnf": 2, "reimplement": 2, "privad": 2,
                     "contrato": 2, "operacion publica": 2, "orquest": 2, "codigo de resultado": 2, "configur": 1,
                     "pantalla": 1, "sobrecarga": 1, " api": 1},
    "negocio": {"rechaz": 2, "informa": 1, "mensaje": 1, "regla": 1, "siniestro": 1, "poliza": 1, "novedad": 1, "aviso": 1,
                "pago": 1, "canon": 1, "permite": 1, "obligatori": 1, "cobro": 1, "liquidacion": 1, "devolucion": 1, "cesion": 1},
}
HIGH_PRIORITY = ("commit", "rollback", " user", "corrig", "rechaz", "no corta", "no levanta", "ignora", "oculta", "cambia")


def _plain(text: str) -> str:
    """Minúsculas y sin acentos, para comparar palabras clave."""
    decomposed = unicodedata.normalize("NFD", text.lower())
    return "".join(char for char in decomposed if unicodedata.category(char) != "Mn")


def classify_owner(text: str) -> str:
    """Responsable sugerido por palabras clave; sin coincidencias, negocio.

    Args:
        text: pregunta y propuesta juntas.
    Returns:
        negocio, arquitectura o dba. En empate gana el orden negocio, arquitectura, dba.
    """
    plain = f" {_plain(text)} "
    scores = {owner: sum(weight for word, weight in words.items() if word in plain) for owner, words in KEYWORDS.items()}
    best = max(scores.values())
    return next((owner for owner in ("negocio", "arquitectura", "dba") if scores[owner] == best), "negocio") if best else "negocio"


def classify_priority(kind: str, text: str) -> str:
    """Prioridad: las reglas implícitas son bajas; las que cambian comportamiento o transacción, altas."""
    if kind == TIPO_IMPLICITA:
        return "baja"
    plain = f" {_plain(text)} "
    return "alta" if kind == TIPO_DECISION and any(word in plain for word in HIGH_PRIORITY) else "media"


def question_id(kind: str, origin: str, text: str) -> str:
    """Identificador estable: depende del tipo, el origen y el texto normalizado, no de la numeración del diseño."""
    base = f"{kind}|{origin}|{re.sub(r'[^a-z0-9]+', ' ', _plain(text)).strip()[:240]}"
    return "Q-" + hashlib.sha1(base.encode("utf-8")).hexdigest()[:10]


def _question(kind: str, ref: str, origin: str, title: str, question: str, proposal: str, rules: list[str]) -> dict:
    """Pregunta con sus valores por defecto."""
    text = f"{question} {proposal}"
    return {
        "id": question_id(kind, origin, title), "ref": ref, "tipo": kind, "origen": origin, "titulo": title,
        "pregunta": question, "propuesta": proposal, "reglas": rules,
        "responsable": classify_owner(text) if kind != TIPO_IMPLICITA else "dba",
        "prioridad": classify_priority(kind, text), "estado": "abierta",
        "respuesta": "", "responde": "", "fecha": "",
    }


def collect_design_questions(run_dir: Path) -> list[dict]:
    """Decisiones abiertas del diseño vigente."""
    path = run_dir / "design.json"
    if not path.exists():
        return []
    design = json.loads(path.read_text(encoding="utf-8"))
    return [
        _question(TIPO_DECISION, item["id"], "design.json", item["pregunta"][:160], item["pregunta"],
                  str(item.get("propuesta") or ""), list(item.get("reglas") or []))
        for item in design.get("decisiones_abiertas", [])
    ]


def collect_code_pendings(run_dir: Path) -> list[dict]:
    """Comentarios `-- PENDIENTE:` del cuerpo generado, con el procedimiento que los contiene."""
    bodies = sorted((run_dir / "output").glob("*.pkb"))
    if not bodies:
        return []
    body = bodies[0].read_text(encoding="utf-8", errors="replace")
    definitions = find_definitions(body)
    questions = []
    for match in PENDING_RE.finditer(body):
        owner = next((d.name for d in definitions if d.start <= match.start() <= (d.end if d.end != -1 else len(body))), "(cabecera)")
        line = body.count("\n", 0, match.start()) + 1
        text = match.group(1).strip()
        questions.append(_question(TIPO_PENDIENTE, f"{owner}:{line}", f"{bodies[0].name} / {owner}", f"{owner}: {text}",
                                   f"En {owner}: {text}", "", []))
    return questions


def _tokens(text: str) -> set[str]:
    """Identificadores y palabras largas de un texto, en mayúsculas."""
    return set(TOKEN_RE.findall(text.upper()))


def is_covered(proposal: dict, rule_tokens: list[set[str]]) -> bool:
    """True si alguna regla del catálogo comparte suficientes identificadores con la propuesta."""
    mine = _tokens(f"{proposal.get('condicion') or ''} {proposal.get('descripcion') or ''}")
    if len(mine) < COVERAGE_MIN_SHARED:
        return False
    return any(
        len(mine & other) >= COVERAGE_MIN_SHARED and len(mine & other) / min(len(mine), len(other) or 1) >= COVERAGE_MIN_RATIO
        for other in rule_tokens
    )


def collect_implicit_rules(run_dir: Path) -> list[dict]:
    """Reglas implícitas de triggers y rutinas; las que el catálogo ya cubre quedan en estado `cubierta`."""
    path = run_dir / "objetos_bd_reglas_propuestas.json"
    if not path.exists():
        return []
    rules_path = run_dir / "rules.json"
    rules = json.loads(rules_path.read_text(encoding="utf-8")) if rules_path.exists() else []
    rule_tokens = [_tokens(f"{r.get('condicion') or ''} {r.get('descripcion') or ''}") for r in rules if r.get("aplica_a_paquete")]
    context = load_context(run_dir)
    questions = []
    for item in json.loads(path.read_text(encoding="utf-8")):
        text = str(item.get("descripcion") or "")
        question = _question(
            TIPO_IMPLICITA, item.get("id", ""), str(item.get("objeto") or ""), f"{item.get('objeto')}: {text}",
            f"{item.get('objeto')} aplica esta regla implícita: {text}",
            "Confirmar que el paquete debe respetarla o que no afecta la operación.", [],
        )
        question["detalle"] = {"condicion": item.get("condicion"), "tablas": item.get("tablas") or [], "fuente": item.get("fuente")}
        if is_covered(item, rule_tokens):
            question["estado"] = "cubierta"
        elif context:
            score, reasons = score_rule(item, context)
            question["prioridad"] = priority_of(score)
            question["detalle"].update({"puntaje": score, "motivos": reasons})
        questions.append(question)
    return questions


def write_priority_doc(run_dir: Path, questions: list[dict]) -> None:
    """PRIORIZACION_REGLAS_IMPLICITAS.md con las reglas implícitas abiertas, de mayor a menor puntaje."""
    rows = [
        {"id": q["ref"], "objeto": q["origen"], "puntaje": q["detalle"]["puntaje"], "prioridad": q["prioridad"], "motivos": q["detalle"]["motivos"]}
        for q in questions if q["tipo"] == TIPO_IMPLICITA and q["estado"] == "abierta" and "puntaje" in q.get("detalle", {})
    ]
    if rows:
        rows.sort(key=lambda row: (-row["puntaje"], row["id"]))
        (run_dir / "PRIORIZACION_REGLAS_IMPLICITAS.md").write_text(render_priority_doc(run_dir.name, rows), encoding="utf-8")


def load_answers(run_dir: Path) -> dict[str, dict]:
    """Respuestas guardadas (id -> campos editables); vacío si no hay archivo."""
    path = run_dir / ANSWERS_FILE
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def apply_answers(questions: list[dict], answers: dict[str, dict]) -> list[dict]:
    """Aplica sobre cada pregunta los campos editables válidos de su respuesta.

    Raises:
        ValueError: si una respuesta trae un responsable, estado o prioridad fuera de los permitidos.
    """
    allowed = {"responsable": RESPONSABLES, "estado": ESTADOS, "prioridad": PRIORIDADES}
    for question in questions:
        for field, value in answers.get(question["id"], {}).items():
            if field not in EDITABLE_FIELDS:
                continue
            if field in allowed and value not in allowed[field]:
                raise ValueError(f"{question['id']}: valor inválido para {field}: {value!r}")
            question[field] = value
    return questions


def build_registry(run_dir: Path) -> list[dict]:
    """Preguntas de la corrida con las respuestas ya aplicadas; ids repetidos se descartan (queda el primero)."""
    raw = collect_design_questions(run_dir) + collect_code_pendings(run_dir) + collect_implicit_rules(run_dir)
    unique = list({question["id"]: question for question in reversed(raw)}.values())[::-1]
    return apply_answers(unique, load_answers(run_dir))


def run_questions(params: RunParams) -> Path:
    """Fase preguntas: escribe preguntas_negocio.json y PREGUNTAS_NEGOCIO.md en la carpeta de la corrida."""
    questions = build_registry(params.run_dir)
    payload = {"generado": date.today().isoformat(), "corrida": params.run_dir.name, "preguntas": questions}
    target = params.run_dir / QUESTIONS_FILE
    target.write_text(json.dumps(payload, indent=1, ensure_ascii=False), encoding="utf-8")
    (params.run_dir / "PREGUNTAS_NEGOCIO.md").write_text(render_questions_doc(params.run_dir.name, questions), encoding="utf-8")
    write_priority_doc(params.run_dir, questions)
    return target
