# Arquitectura de la fábrica (Kiro CLI)

Cómo fluye una forma Oracle Forms hasta un paquete PL/SQL probado en desarrollo, quién hace cada paso (código, agente
de Kiro o persona) y cómo se comunican las piezas. El detalle de cada fase está en el [README](../README.md#fases-y-artefactos).
La lista completa de fases, agentes, skills, steering, hooks y scripts está en [INVENTARIO_FABRICA.md](INVENTARIO_FABRICA.md),
que se genera del código.

## Plataforma destino

Todo es Oracle. El producto es un paquete PL/SQL en el esquema `ADMSISA` de la base SAI, la misma donde viven hoy las
tablas, los triggers y las rutinas que usa la forma. Los servicios lo consumen por el adapter SAI
(`comunes-adapter-sai-ms`), con una capa delgada `PKG_<X>_API` cuando las firmas usan RECORD, colecciones o BOOLEAN.
No hay cambio de motor ni migración de datos, y no se usa PostgreSQL ni otra base, tampoco para pruebas o resultados.
Python, Kiro CLI y newman son herramientas de apoyo que leen la base, generan código y lo prueban
(regla: [alcance-oracle](../.kiro/steering/alcance-oracle.md)).

## Flujo completo

```mermaid
flowchart TD
    subgraph Entradas
      FMT[".fmt de la forma"]
      DOC["documentación funcional"]
      HU["requerimiento (opcional)"]
    end
    FMT & DOC & HU --> L["locate · código"]
    L --> E["extract · agente factory-extract / -func / -req"]
    E --> C["classify · agente factory-classify"]
    C --> R["recall · código"]
    R --> G1{{"Gate 1 · persona<br/>rules.json (hash)"}}
    G1 --> DIC["diccionario · código escribe consultas<br/>persona o skill oracle-dictionary-runner las corre con MCP (solo SELECT)"]
    DIC --> OBJ["objetos_bd · código"] --> OR["objetos_resumen · agente factory-objects"]
    DIC --> TAM["tamanos · código (SELECT)"]
    OBJ --> D["design · agente factory-design / -func"]
    D --> G2{{"Gate 2 · persona<br/>design.json (hash)"}}
    G2 --> GEN["generate · agente factory-generate<br/>(hasta 6 secciones en paralelo)"]
    GEN --> V["verify · código<br/>report.md + verify.json"]
    V -->|"0 hallazgos o --aceptar-hallazgos"| CMP["compilar · código<br/>solo objetos nuevos en DEV"]
    CMP --> PR["pruebas · código (casos por regla)"]
    PR --> EP["ejecutar_pruebas · código<br/>ROLLBACK por caso"]
    EP --> CAMP["campaña con COMMIT · tools/campana.py<br/>ensayo ROLLBACK → newman COMMIT (persona) → verificar"]
    CAMP --> EX["éxito controlado · tools/ + skills<br/>(diagnóstico manual, con persona)"]
    EX -->|"correcciones a mano"| FIX["output/*.pkb editado"]
    FIX --> V
    V -. "correcciones_manuales.diff" .-> M["métricas de calidad<br/>RESUMEN_CORRIDA.md / tablero"]
```

Leyenda: **código** = Python determinista (`factory/`); **agente** = `kiro-cli chat --no-interactive --agent <nombre>`;
**persona** = aprobación o paso manual. Las fases de documentación (`reglas`, `titulos`, `preguntas`, `inventario`,
`trazabilidad`, `resumen`, `tablero`, `hojas`) leen artefactos y no cambian el flujo.

## Quién manda

1. **El orden lo decide `orchestrator.py`, no un agente.** Cada fase es una función de `factory/`.
2. **Un agente es una llamada sin estado.** `factory/agent_runner.py` lo invoca con un prompt corto que apunta a
   archivos; el agente lee con `read`/`grep`/`glob` y escribe un archivo. No tiene shell: no puede compilar ni correr SQL.
3. **Python valida cada salida** (`run_with_validation`): si no cumple el esquema, reintenta con la lista de errores
   (hasta `MAX_REINTENTOS_AGENTE`). Los fallos del servicio se reintentan aparte con espera creciente.
4. **La persona aprueba** en los gates. La aprobación queda atada al SHA-256 del artefacto: si cambia, deja de valer.
5. **Compilar exige verify**: `verify.json` debe corresponder al mismo `.pks`/`.pkb` y no tener hallazgos, salvo que la
   persona dé `--aceptar-hallazgos "motivo"`, que queda en `compilacion.json`.

## ¿Los agentes se comunican entre sí?

No, a propósito. Se comunican **por archivos** en `runs/<FORMA>__<PAQUETE>/` (patrón pizarra): `rules_raw.json` →
`rules.json` → `design.json` → `briefs/` → `output/parts/`. Cada archivo lo valida el código antes de que lo lea el
siguiente agente. Así cada paso es auditable, se puede repetir solo (caché por hash en `.cache.json`) y un agente no
puede "convencer" a otro de saltarse una regla. Los briefs existen para que un agente no dependa del contexto de otro.

## Piezas de Kiro y para qué sirve cada una

| Pieza | Dónde | Quién la usa | Para qué |
|---|---|---|---|
| Agentes | `.kiro/agents/*.json` + prompts en `agents/*.md` | `agent_runner.py` (no interactivo) | Razonar dentro de una fase: extraer, clasificar, diseñar, generar, titular, resumir |
| Hook `proteger-codigo-ajeno` | `.kiro/hooks/proteger_codigo_ajeno.py`, registrado en cada agente (`hooks`) y en `.kiro/hooks/proteger-codigo-ajeno.json` | Kiro, antes de cada herramienta (`PreToolUse`) | Bloquear escritura sobre proyectos protegidos o sobre el paquete de una corrida no registrada |
| Steering | `.kiro/steering/*.md` | Kiro, en todas las sesiones (`inclusion: always`) | Reglas de seguridad y de documentación que el agente debe seguir |
| Skills | `.kiro/skills/*/SKILL.md` | Una persona en una sesión interactiva de Kiro | Procedimientos guiados: revisar un gate, diagnosticar una corrida, armar pruebas, campaña con COMMIT, éxito controlado, guía QA |
| Scripts | `tools/*.py` | Persona o skill | Pasos fuera de las fases (pruebas dirigidas, trazas, colecciones Postman) |

Los agentes de la fábrica heredan por defecto las skills y el steering del espacio de trabajo (comportamiento de Kiro
CLI V3); no los necesitan para su fase y su salida la valida el código igual.

## Qué es determinista y qué no

| Determinista (se prueba con `pytest`) | Con LLM (se controla con validación, gates y métricas) |
|---|---|
| locate, recall, verify, compilar, pruebas, ejecutar_pruebas, objetos_bd, diccionario, trazabilidad, documentos | extract, classify, design, generate, titulos, objetos_resumen |

Para lo que hace el LLM, el control es: esquema y reglas en `validate()` → gate humano → `verify` → compilación →
pruebas en DEV → **tasa de corrección manual** (`factory/quality_metrics.py`). Cada corrección manual que se repita
debería volverse una comprobación de `verify` o una regla de `validate()`.

## Métricas

`RESUMEN_CORRIDA.md` (fase `resumen`) y el tablero muestran por corrida, en "Calidad y costo":

- **Corrección manual**: % del cuerpo final con código que no escribió el agente, comparado por tokens (no cuentan la
  traza `PRC_TRZ`, los comentarios ni el formato) y procedimientos más corregidos. Suma la salida original del agente
  (`output/agente/`, que guarda `generate`) contra las partes, donde caen las correcciones aprobadas DA-xx, y las partes
  contra el `.pkb` (`output/correcciones_manuales.diff`, que escribe `verify`).
- **Costo de agentes**: invocaciones por agente, fallidas (transitorias o error) y minutos, de `logs/calls.jsonl`.
- **Pruebas en DEV**: casos ejecutados y % OK, de `pruebas_ejecutadas.json`.

`metrics.json` guarda además la duración y las llamadas a herramientas de cada ejecución de fase; `tests/baseline.py`
detecta pérdidas de capacidad (reglas, procedimientos, hallazgos de verify) contra `tests/baselines/`.

## Comprobaciones automáticas

`.github/workflows/checks.yml` corre en cada push y pull request: la suite (`pytest`), la línea base
(`tests/baseline.py check`) y el inventario (`tools/inventario_fabrica.py --check`). `tests/docs_check.py` compara fechas
de modificación de archivos y por eso no corre en CI (en un clon todas las fechas son la del checkout).
