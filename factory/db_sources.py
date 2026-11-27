"""Acceso al código fuente de la base de datos: repositorio local primero y, si falta, resultados del MCP.

El repositorio (`DB_REPO_ROOT`) tiene una carpeta por tipo de objeto: Triggers (.trg), Packages (.pks y .pkb),
Procedimientos (.prc) y Funciones (.fnc). El nombre del archivo es el nombre del objeto.
"""
import json
import subprocess
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

from factory.plsql_units import TriggerInfo, parse_trigger

RESULTS_FILE = "objetos_bd_resultados.json"
ORIGIN_LOCAL = "local"
ORIGIN_MCP = "mcp"


@dataclass(frozen=True)
class SourceText:
    """Texto fuente de un objeto y de dónde salió.

    Attributes:
        text: código fuente.
        origin: `local` (repositorio) o `mcp` (resultados guardados de `oracle-sai`).
        file: ruta relativa al repositorio si es local, o la clave del resultado si viene del MCP.
        modified: fecha de modificación (ISO) del archivo local; vacío si viene del MCP.
    """

    text: str
    origin: str
    file: str
    modified: str = ""


def _index(folder: Path, suffixes: tuple[str, ...]) -> dict[str, Path]:
    """Nombre de objeto (mayúsculas) → archivo, para las extensiones dadas."""
    if not folder.is_dir():
        return {}
    return {path.stem.upper(): path for path in folder.iterdir() if path.suffix.lower() in suffixes}


class DbSources:
    """Índice del repositorio de código de la base y lectura de fuentes.

    Args:
        root: raíz del repositorio (carpeta que contiene Triggers, Packages, Procedimientos y Funciones).
        extra: fuentes obtenidas con el MCP, con claves `TRIGGER:NOMBRE`, `PACKAGE_BODY:NOMBRE`,
            `PACKAGE_SPEC:NOMBRE` o `ROUTINE:NOMBRE`.
    """

    def __init__(self, root: Path, extra: dict[str, str] | None = None) -> None:
        self.root = root
        self._extra = {key.upper(): value for key, value in (extra or {}).items()}
        self.triggers = _index(root / "Triggers", (".trg",))
        self.package_bodies = _index(root / "Packages", (".pkb",))
        self.package_specs = _index(root / "Packages", (".pks",))
        self.routines = {**_index(root / "Procedimientos", (".prc",)), **_index(root / "Funciones", (".fnc",))}
        self._trigger_cache: dict[str, TriggerInfo | None] = {}
        self._commit_dates: dict[str, str] | None = None
        self.relations = (
            set(_index(root / "Tablas" / "DDL", (".sql",))) | set(_index(root / "Vistas", (".vw",)))
            | set(_index(root / "Sinonimos", (".sql",)))
        )

    @classmethod
    def from_run(cls, root: Path, run_dir: Path) -> "DbSources":
        """Crea el índice y carga las fuentes del MCP guardadas en la carpeta de la corrida, si existen."""
        path = run_dir / RESULTS_FILE
        extra = json.loads(path.read_text(encoding="utf-8")).get("fuentes", {}) if path.exists() else {}
        return cls(root, extra)

    def _read(self, kind: str, name: str, path: Path | None) -> SourceText | None:
        """Lee el archivo local o, si no existe, el resultado del MCP."""
        if path is not None:
            stat = path.stat()
            return SourceText(
                path.read_text(encoding="utf-8", errors="replace"), ORIGIN_LOCAL,
                str(path.relative_to(self.root)).replace("\\", "/"),
                self._modified(path, stat.st_mtime),
            )
        key = f"{kind}:{name.upper()}"
        return SourceText(self._extra[key], ORIGIN_MCP, key) if key in self._extra else None

    def _modified(self, path: Path, fallback: float) -> str:
        """Fecha del último commit que tocó el archivo (ISO) o, si el repositorio no es git, su fecha de modificación.

        La fecha del archivo en disco es la del checkout y no dice cuándo cambió el código; la del commit sí.
        """
        if self._commit_dates is None:
            self._commit_dates = _commit_dates(self.root)
        key = str(path.resolve()).lower()
        return self._commit_dates.get(key) or _iso(fallback)

    def trigger_source(self, name: str) -> SourceText | None:
        """Fuente de un trigger por su nombre."""
        return self._read("TRIGGER", name, self.triggers.get(name.upper()))

    def package_body(self, name: str) -> SourceText | None:
        """Cuerpo de un paquete."""
        return self._read("PACKAGE_BODY", name, self.package_bodies.get(name.upper()))

    def package_spec(self, name: str) -> SourceText | None:
        """Especificación de un paquete."""
        return self._read("PACKAGE_SPEC", name, self.package_specs.get(name.upper()))

    def routine_source(self, name: str) -> SourceText | None:
        """Fuente de un procedimiento o función suelto."""
        return self._read("ROUTINE", name, self.routines.get(name.upper()))

    def trigger_info(self, name: str) -> TriggerInfo | None:
        """Encabezado y cuerpo analizados de un trigger (con caché)."""
        key = name.upper()
        if key not in self._trigger_cache:
            source = self.trigger_source(key)
            self._trigger_cache[key] = parse_trigger(source.text) if source else None
        return self._trigger_cache[key]

    def triggers_by_table(self) -> dict[str, list[str]]:
        """Triggers del repositorio agrupados por tabla (lee el encabezado de todos los archivos)."""
        grouped: dict[str, list[str]] = {}
        for name in sorted(self.triggers):
            info = self.trigger_info(name)
            if info and info.table:
                grouped.setdefault(info.table, []).append(name)
        return grouped


def _iso(timestamp: float) -> str:
    """Fecha ISO (UTC, hasta segundos) de una marca de tiempo."""
    return datetime.fromtimestamp(timestamp, timezone.utc).isoformat(timespec="seconds")


def _commit_dates(root: Path) -> dict[str, str]:
    """Fecha ISO del último commit de cada archivo del repositorio git que contiene a `root` (una sola consulta a git).

    Returns:
        {ruta absoluta en minúsculas: fecha}; vacío si `root` no está en un repositorio git.
    """
    try:
        top = subprocess.run(["git", "-C", str(root), "rev-parse", "--show-toplevel"], capture_output=True, text=True, timeout=15, check=False)
        if top.returncode != 0:
            return {}
        log = subprocess.run(
            ["git", "-C", str(root), "-c", "core.quotepath=off", "log", "--format=@%cI", "--name-only"],
            capture_output=True, text=True, encoding="utf-8", timeout=120, check=False,
        )
    except (OSError, subprocess.SubprocessError):
        return {}
    base = Path(top.stdout.strip())
    dates: dict[str, str] = {}
    current = ""
    for line in log.stdout.splitlines():
        if line.startswith("@"):
            current = line[1:]
        elif line.strip() and current:
            dates.setdefault(str((base / line.strip()).resolve()).lower(), current)
    return dates
