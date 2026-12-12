"""Configuración central de la fábrica de reglas (rutas y parámetros de una corrida)."""
import os
import re
from dataclasses import dataclass
from pathlib import Path

FACTORY_ROOT = Path(__file__).resolve().parent.parent
RUNS_ROOT = FACTORY_ROOT / "runs"
# Rutas de los insumos; se pueden cambiar con SAI_FORMS_ROOT y SAI_PACKAGES_ROOT para correr la fábrica en otra máquina.
FORMS_ROOT = Path(os.environ.get("SAI_FORMS_ROOT") or r"C:\Proyectos\Bolivar-SAI\DocumentacionSAI\OracleForms")
PACKAGES_ROOT = Path(
    os.environ.get("SAI_PACKAGES_ROOT") or r"C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\Base Datos\Packages"
)

# Repositorio con el código fuente de la base (carpetas Triggers, Packages, Procedimientos, Funciones...).
# Se puede cambiar con la variable de entorno SAI_DB_REPO.
DB_REPO_ROOT = Path(os.environ.get("SAI_DB_REPO") or PACKAGES_ROOT.parent)

SCHEMA = "ADMSISA"

NOVEDADES_VALIDAS = frozenset(
    {"AC", "AD", "RC", "RI", "RE", "TS", "AV", "GL", "MV", "IC", "GP", "CTI", "CDT"}
)

PERFIL_NOVEDADES = "novedades"
PERFIL_FUNCIONALIDADES = "funcionalidades"
FUNCIONALIDAD_RE = re.compile(r"^F\d+$")


@dataclass(frozen=True)
class SemillasContexto:
    """Unidades de la forma desde las que se arma el paquete de contexto de un perfil.

    Attributes:
        bloques: bloques cuyos triggers se incluyen siempre.
        triggers_forma: triggers de nivel forma que se incluyen siempre.
        items: pares (bloque, item) cuyos triggers se incluyen siempre (p.ej. botones con lógica de negocio).
    """

    bloques: frozenset[str]
    triggers_forma: frozenset[str]
    items: frozenset[tuple[str, str]] = frozenset()


SEMILLAS_POR_PERFIL = {
    PERFIL_NOVEDADES: SemillasContexto(
        bloques=frozenset({"SES", "DATOS"}),
        triggers_forma=frozenset({"KEY-COMMIT", "PRE-FORM", "PRE99FORM"}),
    ),
    PERFIL_FUNCIONALIDADES: SemillasContexto(
        bloques=frozenset({"DVA", "SNA", "AMS", "VSN", "ARR_RET", "ARR_VIG"}),
        triggers_forma=frozenset({"KEY-COMMIT", "POST-FORM"}),
        items=frozenset({("TOOLBAR", "ANULAR"), ("TOOLBAR", "ARRENDATARIOS"), ("TOOLBAR", "DESOCUPA")}),
    ),
}

# Semillas propias de una forma; tienen prioridad sobre las del perfil (los bloques de negocio cambian de una forma a otra).
SEMILLAS_POR_FORMA = {
    "ORGSNVDDES": SemillasContexto(
        bloques=frozenset({"CONTROL", "SES", "RAV", "DRC", "DRC2", "POL", "DEVO", "DEV", "DIR", "SLC", "SLC2", "TASAS", "AMP"}),
        triggers_forma=frozenset({"KEY-COMMIT", "WHEN-NEW-FORM-INSTANCE", "POST-FORM"}),
    ),
}

AGENT_TIMEOUT_SECONDS = 1800
MAX_REINTENTOS_AGENTE = 1
# Llamadas a agentes que se ejecutan a la vez en la fase de generación. SAI_MAX_PARALELO lo baja cuando el servicio
# corta conexiones o responde 403 con muchas llamadas simultáneas (pasó el 2026-11-25 generando registro).
MAX_PARALELO = max(1, int(os.environ.get("SAI_MAX_PARALELO") or 6))


@dataclass(frozen=True)
class RunParams:
    """Parámetros de una corrida de la fábrica.

    Attributes:
        forma: nombre del módulo Oracle Forms (p.ej. ARGSTROADCNAL_M).
        alcance: partes de la forma que entran al paquete. Perfil novedades: tipos de novedad (p.ej. ("AC", "TS")).
            Perfil funcionalidades: ids de funcionalidad del documento (p.ej. ("F9", "F10")).
        paquete: nombre del paquete PL/SQL objetivo (p.ej. PKG_NVDDES_SLCTDES).
        requerimiento: archivo de texto con el requerimiento (HU) que agrega o cambia reglas
            respecto a la forma; opcional.
        forzar: ignora la caché y regenera aunque las entradas no hayan cambiado.
        profundidad: saltos de la cascada que sigue la fase objetos_bd (forma -> trigger -> tabla -> trigger...).
        sin_bd: permite diseñar sin db_dictionary.json ni objetos_bd.json (por defecto la fase design los exige).
        reusar_diccionario: corrida del mismo esquema de la que la fase diccionario toma las filas de las tablas que faltan.
        sobrescribir_manual: permite que generate sobrescriba correcciones hechas a mano en output/ (se respaldan antes).
        compilar_en: host que la persona confirma para que la fase compilar escriba en la base; vacío = solo verificar.
        reemplazar: permite que la fase compilar reemplace un paquete que ya existe (se respalda antes).
        aceptar_hallazgos: motivo por el que se compila pese a hallazgos de verify; queda en compilacion.json.
        publicar_sheets: la fase hojas, además del .xlsx, crea una hoja nueva en Google Sheets con la cuenta de quien ejecuta.
    """

    forma: str
    alcance: tuple[str, ...]
    paquete: str
    requerimiento: Path | None = None
    forzar: bool = False
    profundidad: int = 2
    sin_bd: bool = False
    reusar_diccionario: str = ""
    sobrescribir_manual: bool = False
    compilar_en: str = ""
    reemplazar: bool = False
    publicar_sheets: bool = False
    aceptar_hallazgos: str = ""

    @property
    def perfil(self) -> str:
        """Perfil de la corrida: 'funcionalidades' si el alcance son ids F<n>, 'novedades' en otro caso."""
        if self.alcance and all(FUNCIONALIDAD_RE.match(item) for item in self.alcance):
            return PERFIL_FUNCIONALIDADES
        return PERFIL_NOVEDADES

    @property
    def semillas(self) -> SemillasContexto:
        """Semillas del paquete de contexto: las de la forma si las tiene, y si no las del perfil."""
        return SEMILLAS_POR_FORMA.get(self.forma) or SEMILLAS_POR_PERFIL[self.perfil]

    @property
    def decisions_path(self) -> Path:
        """Decisiones de la persona aprobadora que prevalecen sobre el catálogo y las propuestas."""
        return self.run_dir / "decisiones_aprobador.md"

    @property
    def briefs_dir(self) -> Path:
        """Carpeta con los resúmenes autocontenidos que leen los agentes."""
        return self.run_dir / "briefs"

    @property
    def requerimiento_copy(self) -> Path:
        """Copia del requerimiento dentro de la corrida (la que leen los agentes)."""
        return self.run_dir / "sources" / "requerimiento.md"

    @property
    def run_dir(self) -> Path:
        """Carpeta de la corrida; se reutiliza entre ejecuciones para poder reanudar."""
        return FACTORY_ROOT / "runs" / f"{self.forma}__{self.paquete}"

    @property
    def fmt_path(self) -> Path:
        """Ruta del .fmt limpio de la forma."""
        return FORMS_ROOT / "fmt" / f"{self.forma}_CLEAN.fmt"

    @property
    def doc_path(self) -> Path:
        """Ruta de la documentación funcional de la forma."""
        return FORMS_ROOT / "docs" / f"{self.forma}_DOC.md"

    @property
    def reference_pkb_path(self) -> Path:
        """Cuerpo del paquete existente, usado solo para medir recall en la PoC."""
        return PACKAGES_ROOT / f"{self.paquete}.pkb"
