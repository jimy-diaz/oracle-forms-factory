"""Fase objetos_bd: documenta triggers de base de datos y rutinas de paquetes que la forma dispara o invoca (sin LLM).

Parte de las tablas y llamadas de la forma, lee el código fuente del repositorio de la base, extrae hechos por objeto
(DML, transacciones, errores, llamadas) y sigue la cascada (trigger -> tabla -> trigger) hasta `params.profundidad`.
"""
import json
import re
from collections import deque
from dataclasses import dataclass
from datetime import date
from pathlib import Path

from factory.config import DB_REPO_ROOT, SCHEMA, RunParams
from factory.db_dictionary import DICTIONARY_FILE
from factory.db_sources import DbSources, SourceText
from factory.form_db_scan import BlockInfo, UnitScan, scan_form
from factory.objects_detail_doc import DETAIL_DOC, render_objects_detail
from factory.objects_detail_doc import DETAIL_DOC, render_objects_detail
from factory.objects_doc import render_objects
from factory.rule_titles import load_overrides
from factory.rule_titles import load_overrides
from factory.objects_query import effective_events
from factory.plsql_facts import DYNAMIC_RE, EXTERNAL_CALL_RE, NOT_PACKAGES, DbOperation, mask_code, scan_operations
from factory.plsql_units import (
    Subprogram, TriggerInfo, declared_routines, dependencies_header, is_wrapped, split_package_body,
    standalone_routine, trigger_column_facts, unit_facts,
)
from factory.step_cache import StepCache, digest_of

OBJECTS_FILE = "objetos_bd.json"
OBJECTS_DOC = "OBJETOS_BD.md"
PENDING_FILE = "objetos_bd_pendientes.json"
QUERIES_FILE = "objetos_bd_consultas.json"
STEP = "objetos_bd"
WRITE_OPERATIONS = ("INSERT", "UPDATE", "DELETE", "MERGE")
NOT_RELATIONS = frozenset({"SYSDATE", "SYSTIMESTAMP", "CURRENT_DATE", "CURRENT_TIMESTAMP", "LOCALTIMESTAMP"})
IGNORED_DEPENDENCIES = frozenset({"STANDARD", "DBMS_STANDARD"})
BLOCK_PERMISSIONS = (("insertar", "INSERT"), ("actualizar", "UPDATE"), ("eliminar", "DELETE"))
QUERY_CHUNK = 60
STATE_UNKNOWN = "DESCONOCIDO"
STATE_UNCONFIRMED = "NO_CONFIRMADO"


@dataclass(frozen=True)
class Target:
    """Objeto pendiente de analizar.

    Attributes:
        kind: `trigger`, `routine` (rutina de paquete o suelta).
        name: nombre del trigger, o `PAQUETE.RUTINA` / `RUTINA`.
        level: salto desde la forma (0 = lo dispara o invoca la forma directamente).
        origin: de dónde viene (unidad de la forma, trigger o rutina que lo provoca).
    """

    kind: str
    name: str
    level: int
    origin: str


def run_objetos_bd(params: RunParams) -> Path:
    """Escribe objetos_bd.json, OBJETOS_BD.md, y los archivos de pendientes y consultas de la corrida.

    Args:
        params: parámetros de la corrida (usa `profundidad`).
    Returns:
        Ruta de OBJETOS_BD.md.
    Raises:
        FileNotFoundError: si no existe el .fmt de la forma o el repositorio de la base.
    """
    if not params.fmt_path.is_file():
        raise FileNotFoundError(f"No existe el .fmt de la forma: {params.fmt_path}")
    if not DB_REPO_ROOT.is_dir():
        raise FileNotFoundError(f"No existe el repositorio de la base: {DB_REPO_ROOT} (variable SAI_DB_REPO)")
    run_dir = params.run_dir
    outputs = [run_dir / OBJECTS_FILE, run_dir / OBJECTS_DOC, run_dir / DETAIL_DOC]
    digest = _digest(params)
    cache = StepCache(run_dir / ".cache.json", enabled=not params.forzar)
    if cache.is_fresh(STEP, digest, outputs):
        return outputs[1]
    data = build_objects(params)
    run_dir.mkdir(parents=True, exist_ok=True)
    outputs[0].write_text(json.dumps(data, indent=1, ensure_ascii=False), encoding="utf-8")
    write_objects_docs(run_dir, data, _load_json(run_dir / "objetos_bd_resumen.json") or None)
    _write_pending(run_dir, data)
    cache.record(STEP, digest)
    return outputs[1]


def write_objects_docs(run_dir: Path, data: dict, summaries: dict[str, dict] | None) -> None:
    """Escribe OBJETOS_BD.md (resumen) y DETALLE_OBJETOS_BD.md (una ficha por objeto) con los títulos de `reglas_titulos.json`.

    Args:
        run_dir: carpeta de la corrida.
        data: contenido de objetos_bd.json.
        summaries: resumen funcional del agente por clave de objeto, si se generó.
    """
    overrides = load_overrides(run_dir)
    (run_dir / OBJECTS_DOC).write_text(render_objects(data, summaries, overrides), encoding="utf-8")
    (run_dir / DETAIL_DOC).write_text(render_objects_detail(data, summaries, overrides), encoding="utf-8")


def _digest(params: RunParams) -> str:
    """Huella de las entradas: forma, diccionario, diseño, resultados del MCP, profundidad y estado del repositorio."""
    run_dir = params.run_dir
    optional = [run_dir / name for name in (DICTIONARY_FILE, "design.json", "objetos_bd_resultados.json", "objetos_bd_resumen.json", "reglas_titulos.json") if (run_dir / name).exists()]
    return digest_of(params.fmt_path, *optional, f"profundidad={params.profundidad}", _repository_stamp(DB_REPO_ROOT))


def _repository_stamp(root: Path) -> str:
    """Cantidad de archivos y fecha de modificación más reciente de las carpetas de código de la base."""
    count, newest = 0, 0.0
    for folder in ("Triggers", "Packages", "Procedimientos", "Funciones"):
        for path in (root / folder).glob("*") if (root / folder).is_dir() else []:
            count += 1
            newest = max(newest, path.stat().st_mtime)
    return f"{count}:{newest}"


def build_objects(params: RunParams) -> dict:
    """Análisis completo: selección de objetos, hechos por objeto y cascada. No escribe archivos."""
    sources = DbSources.from_run(DB_REPO_ROOT, params.run_dir)
    scans, blocks, _ = scan_form(params.fmt_path)
    builder = _Builder(sources, _load_json(params.run_dir / DICTIONARY_FILE), _load_statuses(params.run_dir), params.profundidad)
    builder.seed_triggers(_form_writes(scans, blocks))
    builder.seed_routines(_form_routine_calls(scans, sources), "forma")
    design_calls = _design_routine_calls(params, sources, builder.dictionary)
    builder.seed_routines(design_calls, "diseño")
    builder.design_seeds = sorted(name for name, _ in design_calls)
    builder.run()
    return builder.result(params)


class _Builder:
    """Recorre los objetos de la base a partir de las semillas y acumula sus hechos."""

    def __init__(self, sources: DbSources, dictionary: dict, statuses: dict[str, dict], depth: int) -> None:
        self.sources = sources
        self.dictionary = dictionary
        self.statuses = statuses
        self.depth = depth
        self.objects: dict[str, dict] = {}
        self.skipped: list[dict] = []
        self.form_writes: dict[str, set[str]] = {}
        self.design_seeds: list[str] = []
        self.queue: deque[Target] = deque()
        self._seen: set[str] = set()
        self._package_names: dict[str, set[str]] = {}
        self._by_table = sources.triggers_by_table()
        self._standalone_re = _names_regex(sorted(n for n in sources.routines if len(n) >= 4))

    def seed_triggers(self, writes: dict[str, set[str]]) -> None:
        """Triggers de las tablas que la forma escribe (nivel 0)."""
        self.form_writes = writes
        for table, operations in sorted(writes.items()):
            self._enqueue_triggers(table, operations, 0, "forma")

    def seed_routines(self, calls: list[tuple[str, str]], origin: str) -> None:
        """Rutinas que invoca la forma o el diseño (nivel 0)."""
        for name, where in calls:
            self.queue.append(Target("routine", name, 0, f"{origin}: {where}"))

    def run(self) -> None:
        """Procesa la cola hasta agotarla; los objetos más allá de la profundidad se registran sin analizar."""
        while self.queue:
            target = self.queue.popleft()
            key = _target_key(target)
            if key in self._seen:
                continue
            self._seen.add(key)
            if target.level > self.depth:
                self.skipped.append({"objeto": key, "motivo": "profundidad", "origen": target.origin})
                continue
            if target.kind == "trigger":
                self._analyze_trigger(target)
            else:
                self._analyze_routine(target)

    def _enqueue_triggers(self, table: str, operations: set[str], level: int, origin: str) -> None:
        """Encola los triggers de una tabla que se disparan con alguna de las operaciones."""
        for name in self._trigger_names(table):
            info = self.sources.trigger_info(name)
            if info is None or _fires(info, operations):
                self.queue.append(Target("trigger", name, level, f"{origin} -> {','.join(sorted(operations))} {table}"))

    def _trigger_names(self, table: str) -> list[str]:
        """Triggers de una tabla: los del diccionario (con su estado) y los del repositorio."""
        known = {t["nombre"] for t in self.dictionary.get("triggers_bd", {}).get(table, [])}
        return sorted(known | set(self._by_table.get(table, [])))

    def _trigger_state(self, name: str, table: str | None) -> str:
        """Estado del trigger según el diccionario de la base."""
        if "triggers_bd" not in self.dictionary or table not in self.dictionary.get("tablas", {}):
            return STATE_UNKNOWN
        for item in self.dictionary["triggers_bd"].get(table, []):
            if item["nombre"] == name:
                return item["estado"]
        return STATE_UNCONFIRMED

    def _analyze_trigger(self, target: Target) -> None:
        """Hechos de un trigger; los deshabilitados y los que no tienen fuente solo se registran."""
        key = _target_key(target)
        source = self.sources.trigger_source(target.name)
        info = self.sources.trigger_info(target.name)
        table = info.table if info else None
        state = self._trigger_state(target.name, table or _table_from_origin(target.origin))
        if state == "DISABLED":
            self.skipped.append({"objeto": key, "motivo": "DISABLED", "origen": target.origin})
            return
        if source is None or info is None:
            self.skipped.append({"objeto": key, "motivo": "sin_fuente", "origen": target.origin})
            return
        record = {
            "tipo": "trigger", "nombre": info.name, "estado": state, "nivel": target.level, "origen": target.origin,
            "fuente": _source_record(source, info.body_line, source.text.count("\n") + 1),
            "tabla": info.table, "momento": info.timing, "eventos": list(info.events),
            "columnas_de": list(info.update_columns), "por_fila": info.for_each_row, "cuando": info.when,
            "sigue_a": list(info.follows), **trigger_column_facts(info.body),
            **self._facts(info.body, info.body_line), **_dependency_facts(source.text),
        }
        record["fecha_ddl"] = self.statuses.get(info.name, {}).get("last_ddl", "")
        self.objects[key] = record
        self._follow(record, target.level)

    def _analyze_routine(self, target: Target) -> None:
        """Hechos de una rutina de paquete (y de lo que llama dentro del paquete) o de una rutina suelta."""
        package, _, routine = target.name.rpartition(".")
        subprograms = self._load_subprograms(package, routine, target)
        if not subprograms:
            return
        for sub, meta in subprograms:
            key = f"ROUTINE:{package + '.' if package else ''}{sub.name}#{sub.ordinal}"
            record = self._routine_record(sub, package, meta, target)
            record["solicitada"] = sub.name == routine.upper()
            self.objects[key] = record
            self._seen.add(key)
            self._follow(record, target.level)

    def _load_subprograms(self, package: str, routine: str, target: Target) -> list[tuple[Subprogram, dict]]:
        """Rutina pedida y su cierre de llamadas dentro del mismo paquete, con los datos de su fuente."""
        if not package:
            source = self.sources.routine_source(routine)
            sub = standalone_routine(source.text) if source else None
            if not sub:
                self.skipped.append({"objeto": f"ROUTINE:{routine}", "motivo": "sin_fuente", "origen": target.origin})
                return []
            return [(sub, {"source": source, "limits": "verificados"})]
        body = self.sources.package_body(package)
        if body is None:
            self.skipped.append({"objeto": f"ROUTINE:{target.name}", "motivo": "sin_fuente", "origen": target.origin})
            return []
        subs = split_package_body(body.text)
        meta = {"source": body, "limits": self._limits(package, subs)}
        wanted = [s for s in subs if s.name == routine.upper()]
        if not wanted:
            self.skipped.append({"objeto": f"ROUTINE:{target.name}", "motivo": "no_encontrada_en_paquete", "origen": target.origin})
            return []
        return [(s, meta) for s in _internal_closure(wanted, subs)]

    def _limits(self, package: str, subs: list[Subprogram]) -> str:
        """`verificados` si todas las rutinas de la especificación aparecen en el cuerpo con sus límites cerrados."""
        spec = self.sources.package_spec(package)
        if spec is None:
            return "sin_especificacion"
        found = {s.name for s in subs if s.bounded}
        declared = {name for name, _, _ in declared_routines(spec.text)}
        return "verificados" if declared <= found else "no_verificados"

    def _routine_record(self, sub: Subprogram, package: str, meta: dict, target: Target) -> dict:
        """Registro de una rutina con sus hechos y sus llamadas."""
        text = sub.text
        public = self._is_public(package, sub.name) if package else True
        record = {
            "tipo": "rutina_paquete" if package else "rutina_suelta", "paquete": package or None, "nombre": sub.name,
            "aridad": sub.arity, "ordinal": sub.ordinal, "estado": self._routine_state(package, sub.name),
            "visibilidad": "publica" if public else "privada", "limites": meta["limits"] if sub.bounded else "no_verificados",
            "nivel": target.level, "origen": target.origin,
            "fuente": _source_record(meta["source"], sub.line_start, sub.line_end),
            **self._facts(text, sub.line_start),
        }
        record["llamadas"] = self._calls(text, package, sub)
        if not package:
            record.update(_dependency_facts(meta["source"].text))
        record["fecha_ddl"] = self.statuses.get(package or sub.name, {}).get("last_ddl", "")
        return record

    def _is_public(self, package: str, name: str) -> bool:
        """True si la rutina aparece en la especificación del paquete."""
        spec = self.sources.package_spec(package)
        return bool(spec) and any(n == name for n, _, _ in declared_routines(spec.text))

    def _routine_state(self, package: str, name: str) -> str:
        """Estado (VALID o INVALID) del paquete o de la rutina suelta, según los resultados del MCP."""
        return self.statuses.get(package or name, {}).get("estado", STATE_UNKNOWN)

    def _facts(self, text: str, line_start: int) -> dict:
        """Operaciones DML, lecturas, transacciones, errores y otros hechos de un texto."""
        no_comments, masked = mask_code(text)
        operations = scan_operations(line_start, no_comments, masked)
        facts = unit_facts(text, line_start)
        known = self._known_relations()
        writes = [_op(op, op.table in known) for op in operations if op.operation in WRITE_OPERATIONS]
        reads = [_op(op, True) for op in operations if op.operation == "SELECT" and op.table in known and op.table not in NOT_RELATIONS]
        return {
            "escrituras": writes, "lecturas": reads,
            "transacciones": facts.transactions, "errores": facts.errors, "secuencias": facts.sequences,
            "db_links": facts.db_links, "paquetes_sistema": facts.system_packages, "autonoma": facts.autonomous,
            "sql_dinamico": [
                {"tipo": re.sub(r"\s+", " ", m.group(1).upper()), "linea": line_start + masked.count("\n", 0, m.start())}
                for m in DYNAMIC_RE.finditer(masked)
            ],
            "cifrado": is_wrapped(text),
        }

    def _known_relations(self) -> set[str]:
        """Tablas, vistas y sinónimos conocidos por el repositorio o por el diccionario."""
        return self.sources.relations | set(self.dictionary.get("tablas", {}))

    def _calls(self, text: str, package: str, sub: Subprogram) -> list[dict]:
        """Rutinas a las que llama el texto: del mismo paquete, de otros paquetes y sueltas."""
        masked = mask_code(text)[1]
        calls: list[dict] = []
        for match in EXTERNAL_CALL_RE.finditer(masked.upper()):
            pkg, routine = match.group(1), match.group(2)
            if pkg in NOT_PACKAGES or pkg not in self.sources.package_bodies:
                continue
            ambito = "interna" if pkg == package else "externa"
            calls.append({"destino": f"{pkg}.{routine}", "ambito": ambito})
        if package:
            calls += self._internal_calls(masked, package, sub)
        calls += [{"destino": n, "ambito": "suelta"} for n in find_standalone_calls(self._standalone_re, masked.upper())]
        unique = {(c["destino"], c["ambito"]): c for c in calls if c["destino"].split(".")[-1] != sub.name or c["ambito"] != "interna"}
        return list(unique.values())

    def _internal_calls(self, masked: str, package: str, sub: Subprogram) -> list[dict]:
        """Llamadas sin calificar a otras rutinas del mismo paquete."""
        names = self._package_routine_names(package)
        found = {n for n in re.findall(r"\b([A-Z][A-Z0-9_$#]*)\s*(?:\(|;)", masked.upper()) if n in names and n != sub.name}
        return [{"destino": f"{package}.{name}", "ambito": "interna"} for name in sorted(found)]

    def _package_routine_names(self, package: str) -> set[str]:
        """Nombres de las rutinas del paquete según su cuerpo (con caché por paquete)."""
        if package not in self._package_names:
            body = self.sources.package_body(package)
            self._package_names[package] = {s.name for s in split_package_body(body.text)} if body else set()
        return self._package_names[package]

    def _follow(self, record: dict, level: int) -> None:
        """Encola los triggers de las tablas que escribe el objeto y las rutinas externas que llama."""
        writes: dict[str, set[str]] = {}
        for op in record["escrituras"]:
            writes.setdefault(op["tabla"], set()).add(op["operacion"])
        for table, operations in sorted(writes.items()):
            self._enqueue_triggers(table, operations, level + 1, _record_label(record))
        for call in record.get("llamadas", []):
            if call["ambito"] in ("externa", "suelta"):
                self.queue.append(Target("routine", call["destino"], level + 1, _record_label(record)))

    def result(self, params: RunParams) -> dict:
        """Estructura final de objetos_bd.json."""
        return {
            "forma": params.forma, "paquete": params.paquete, "profundidad": self.depth, "generado": date.today().isoformat(),
            "repositorio": str(self.sources.root), "objetos": dict(sorted(self.objects.items())),
            "no_analizados": sorted(self.skipped, key=lambda item: item["objeto"]),
            "escrituras_forma": {t: sorted(ops) for t, ops in sorted(self.form_writes.items())},
            "semillas_diseno": self.design_seeds,
            "cascada": self._cascade(),
        }

    def _cascade(self) -> list[dict]:
        """Aristas escritura -> triggers que se disparan, desde la forma y desde cada objeto analizado."""
        edges: list[dict] = []
        origins = [("forma", t, ops) for t, ops in self.form_writes.items()]
        for key, record in self.objects.items():
            by_table: dict[str, set[str]] = {}
            for op in record["escrituras"]:
                by_table.setdefault(op["tabla"], set()).add(op["operacion"])
            origins += [(key, table, ops) for table, ops in by_table.items()]
        for origin, table, operations in origins:
            fired = [
                k for k, r in self.objects.items()
                if r["tipo"] == "trigger" and r["tabla"] == table and (not r["eventos"] or set(r["eventos"]) & effective_events(operations))
            ]
            if fired:
                edges.append({"origen": origin, "tabla": table, "operaciones": sorted(operations), "disparan": sorted(fired)})
        return sorted(edges, key=lambda e: (e["origen"], e["tabla"]))


def _fires(info: TriggerInfo, operations: set[str]) -> bool:
    """True si el trigger se dispara con alguna de las operaciones (sin analizar las columnas de `UPDATE OF`)."""
    return not info.events or bool(set(info.events) & effective_events(operations))


def _op(operation: DbOperation, known: bool) -> dict:
    """Operación DML o lectura como diccionario serializable."""
    return {
        "operacion": operation.operation, "tabla": operation.table, "linea": operation.line,
        "fragmento": operation.snippet, **({} if known else {"tabla_desconocida": True}),
    }


def _source_record(source: SourceText, first: int, last: int) -> dict:
    """Datos de procedencia de un objeto."""
    return {
        "origen": source.origin, "archivo": source.file, "linea_inicio": first, "linea_fin": last,
        "modificado": source.modified,
    }


def _dependency_facts(text: str) -> dict:
    """Dependencias declaradas en el encabezado del archivo (para contrastar con las detectadas)."""
    return {"dependencias_declaradas": [f"{name} ({kind})" for name, kind in dependencies_header(text) if name not in IGNORED_DEPENDENCIES]}


def _internal_closure(wanted: list[Subprogram], subs: list[Subprogram]) -> list[Subprogram]:
    """Rutinas pedidas más las del mismo paquete que alcanzan por llamadas sin calificar."""
    by_name: dict[str, list[Subprogram]] = {}
    for sub in subs:
        by_name.setdefault(sub.name, []).append(sub)
    result: dict[tuple[str, int], Subprogram] = {}
    pending = list(wanted)
    while pending:
        sub = pending.pop()
        if (sub.name, sub.ordinal) in result:
            continue
        result[(sub.name, sub.ordinal)] = sub
        masked = mask_code(sub.text)[1].upper()
        for name in {n for n in re.findall(r"\b([A-Z][A-Z0-9_$#]*)\s*(?:\(|;)", masked) if n in by_name and n != sub.name}:
            pending += by_name[name]
    return sorted(result.values(), key=lambda s: s.line_start)


SQL_CONTEXT_WORDS = frozenset({"FROM", "JOIN", "INTO", "UPDATE", "TABLE", "ON", "AS", "IN", "EXISTS", "OF", "CURSOR", "PROCEDURE", "FUNCTION", "END", "TYPE", "GOTO"})
STATEMENT_START_WORDS = frozenset({"BEGIN", "THEN", "ELSE", "LOOP", "EXCEPTION", "DECLARE"})
LAST_WORD_RE = re.compile(r"([A-Za-z_][A-Za-z0-9_$#]*)\s*$")


def find_standalone_calls(pattern: "re.Pattern[str] | None", masked_upper: str) -> list[str]:
    """Nombres de rutinas sueltas que el texto invoca como sentencia o con argumentos.

    Descarta los nombres que aparecen como tabla (`FROM x`, `INTO x`) o como variable, que no son llamadas.
    """
    if pattern is None:
        return []
    found: set[str] = set()
    for match in pattern.finditer(masked_upper):
        before = masked_upper[: match.start()].rstrip()
        word = LAST_WORD_RE.search(before)
        previous_word = word.group(1) if word else ""
        followed_by_call = masked_upper[match.end() :].lstrip()[:1] == "("
        if previous_word in SQL_CONTEXT_WORDS:
            continue
        if followed_by_call or not before or before.endswith(";") or previous_word in STATEMENT_START_WORDS:
            found.add(match.group(1))
    return sorted(found)


def _names_regex(names: list[str]) -> "re.Pattern[str] | None":
    """Expresión que reconoce llamadas a cualquiera de los nombres (seguidos de `(` o `;`)."""
    if not names:
        return None
    return re.compile(r"(?<![\w.:$])(" + "|".join(re.escape(n) for n in sorted(names, key=len, reverse=True)) + r")(?=\s*[(;])")


def _target_key(target: Target) -> str:
    """Clave de un objeto pendiente, igual que en `objetos_bd.json` salvo el ordinal de las rutinas."""
    if target.kind == "trigger":
        return f"TRIGGER:{target.name.upper()}"
    return f"ROUTINE:{target.name.upper()}"


def _record_label(record: dict) -> str:
    """Etiqueta corta de un objeto, para el campo `origen` de los que provoca."""
    if record["tipo"] == "trigger":
        return f"trigger {record['nombre']}"
    return f"rutina {record['paquete'] + '.' if record['paquete'] else ''}{record['nombre']}"


def _table_from_origin(origin: str) -> str | None:
    """Tabla que aparece al final de un origen `... -> OP TABLA`."""
    match = re.search(r"->\s*[A-Z,]+\s+(\S+)$", origin)
    return match.group(1) if match else None


def _form_writes(scans: list[UnitScan], blocks: list[BlockInfo]) -> dict[str, set[str]]:
    """Operaciones DML de la forma por tabla: sentencias en su código y DML implícito de los bloques."""
    writes: dict[str, set[str]] = {}
    for scan in scans:
        for op in scan.operations:
            if op.operation in WRITE_OPERATIONS:
                writes.setdefault(op.table, set()).add(op.operation)
    for block in blocks:
        for key, operation in BLOCK_PERMISSIONS:
            if block.table and block.properties.get(key, "").strip().lower() in ("yes", "si", "sí", "true"):
                writes.setdefault(block.table, set()).add(operation)
    return writes


def _form_routine_calls(scans: list[UnitScan], sources: DbSources) -> list[tuple[str, str]]:
    """Rutinas de paquete y sueltas que invocan las unidades de la forma, con la primera unidad que las invoca."""
    form_units = {s.unit.name.upper() for s in scans if s.unit.kind == "program_unit"}
    standalone = _names_regex(sorted(n for n in sources.routines if len(n) >= 4 and n not in form_units))
    found: dict[str, str] = {}
    for scan in scans:
        for call, _ in scan.external_calls:
            if call.split(".")[0] in sources.package_bodies:
                found.setdefault(call, scan.unit.label)
        for name in find_standalone_calls(standalone, mask_code(scan.unit.body)[1].upper()):
            found.setdefault(name, scan.unit.label)
    return sorted(found.items())


def _design_routine_calls(params: RunParams, sources: DbSources, dictionary: dict) -> list[tuple[str, str]]:
    """Rutinas externas que usa el diseño: las de las reglas que aplican (diccionario) y las de `llama_a`/`dependencias_externas`."""
    found: dict[str, str] = {}
    for name in dictionary.get("rutinas", {}):
        package = name.split(".")[0] if "." in name else ""
        if (package and package in sources.package_bodies) or (not package and name in sources.routines):
            found.setdefault(name, "reglas que aplican")
    path = params.run_dir / "design.json"
    if path.exists():
        found |= {k: v for k, v in _calls_in_design(json.loads(path.read_text(encoding="utf-8")), sources).items() if k not in found}
    return sorted(found.items())


def _calls_in_design(design: dict, sources: DbSources) -> dict[str, str]:
    """Rutinas externas mencionadas en `llama_a` y en `dependencias_externas` de un diseño."""
    own = {p["nombre"].upper() for p in design.get("procedimientos", [])}
    found: dict[str, str] = {}
    for proc in design.get("procedimientos", []):
        for call in proc.get("llama_a", []):
            name = str(call).upper()
            if "." in name and name.split(".")[0] in sources.package_bodies:
                found.setdefault(name, proc["nombre"])
            elif "." not in name and name not in own and name in sources.routines:
                found.setdefault(name, proc["nombre"])
    text = json.dumps(design.get("dependencias_externas", []), ensure_ascii=False).upper()
    for package, routine in re.findall(r"\b([A-Z][A-Z0-9_$]+)\.([A-Z][A-Z0-9_$]+)\b", text):
        if package in sources.package_bodies:
            found.setdefault(f"{package}.{routine}", "dependencias_externas")
    return found


def _load_json(path: Path) -> dict:
    """Objeto JSON de un archivo, o vacío si no existe."""
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def _load_statuses(run_dir: Path) -> dict[str, dict]:
    """Estado de los objetos según `objetos_bd_resultados.json` (filas de ALL_OBJECTS), por nombre."""
    rows = _load_json(run_dir / "objetos_bd_resultados.json").get("estados", [])
    return {
        row["OBJECT_NAME"].upper(): {"estado": row.get("STATUS", STATE_UNKNOWN), "last_ddl": row.get("LAST_DDL", "")}
        for row in rows
    }


def _write_pending(run_dir: Path, data: dict) -> None:
    """Escribe lo que falta para completar el análisis y las consultas de solo lectura que lo resuelven."""
    dictionary = _load_json(run_dir / DICTIONARY_FILE)
    known_tables = set(dictionary.get("tablas", {})) | set(dictionary.get("remotas", {}))
    written = {op["tabla"] for r in data["objetos"].values() for op in r["escrituras"] if not op.get("tabla_desconocida")}
    missing_sources = [item["objeto"] for item in data["no_analizados"] if item["motivo"] == "sin_fuente"]
    unknown_state = sorted(
        {r["nombre"] if not r["paquete"] else r["paquete"] for r in data["objetos"].values() if r["tipo"] != "trigger" and r["estado"] == STATE_UNKNOWN}
    )
    pending = {
        "tablas_sin_diccionario": sorted(written - known_tables),
        "fuentes_faltantes": sorted(missing_sources),
        "objetos_sin_estado": unknown_state,
    }
    (run_dir / PENDING_FILE).write_text(json.dumps(pending, indent=1, ensure_ascii=False), encoding="utf-8")
    (run_dir / QUERIES_FILE).write_text(json.dumps(_queries(pending), indent=1, ensure_ascii=False), encoding="utf-8")


def _queries(pending: dict) -> list[dict]:
    """Consultas de solo lectura para resolver los pendientes con `oracle-sai::query` o `get_source`."""
    queries: list[dict] = []
    for start in range(0, len(pending["objetos_sin_estado"]), QUERY_CHUNK):
        names = ", ".join(repr(n) for n in pending["objetos_sin_estado"][start : start + QUERY_CHUNK])
        queries.append({"tipo": "estados", "sql": (
            "SELECT OBJECT_NAME, OBJECT_TYPE, STATUS, TO_CHAR(LAST_DDL_TIME, 'YYYY-MM-DD\"T\"HH24:MI:SS') LAST_DDL "
            f"FROM ALL_OBJECTS WHERE OWNER = '{SCHEMA}' AND OBJECT_TYPE IN ('PACKAGE BODY', 'PROCEDURE', 'FUNCTION', 'TRIGGER') "
            f"AND OBJECT_NAME IN ({names})"
        )})
    for key in pending["fuentes_faltantes"]:
        kind, _, name = key.partition(":")
        object_type = {"TRIGGER": "TRIGGER", "ROUTINE": "PACKAGE BODY"}.get(kind, kind)
        queries.append({"tipo": "fuente", "objeto": key, "sql": (
            f"SELECT TEXT FROM ALL_SOURCE WHERE OWNER = '{SCHEMA}' AND TYPE = '{object_type}' "
            f"AND NAME = '{name.split('.')[0].split('#')[0]}' ORDER BY LINE"
        )})
    return queries
