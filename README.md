# Fábrica de reglas: Oracle Forms → paquete PL/SQL

Prueba de concepto que convierte una forma Oracle Forms del sistema SAI en tres productos:

1. **Catálogo de reglas de negocio** aprobado por una persona.
2. **Documentación de la lógica de base de datos** que usa la forma: tablas, columnas, triggers, program units, operaciones DML y transacciones.
3. **Paquete PL/SQL** (`.pks` y `.pkb`) diseñado y generado a partir de ese catálogo.

El código Python decide el orden de las fases. Los agentes de Kiro CLI trabajan dentro de cada fase. Las personas aprueban en dos puntos de control (gates).

**Todo es Oracle.** La migración extrae la lógica de la forma y la implementa como paquete PL/SQL en la misma base Oracle (esquema `ADMSISA`), que consumen los servicios por el adapter SAI. No hay cambio de motor, no se crean esquemas nuevos y no se usa PostgreSQL ni otra base. Regla: [.kiro/steering/alcance-oracle.md](.kiro/steering/alcance-oracle.md).

> Cómo se compila en desarrollo y qué se puede tocar: [docs/COMPILAR_EN_DEV.md](docs/COMPILAR_EN_DEV.md). Estado de las corridas: [ESTADO.md](ESTADO.md). Cómo revisar y aprobar: [docs/GUIA_APROBADOR.md](docs/GUIA_APROBADOR.md). Diseño de la fase que documenta triggers y paquetes de la base: [docs/DISENO_FASE_OBJETOS_BD.md](docs/DISENO_FASE_OBJETOS_BD.md).

## Contenido

- [Cómo funciona](#cómo-funciona) (flujo completo, piezas de Kiro y métricas: [docs/ARQUITECTURA.md](docs/ARQUITECTURA.md); inventario generado: [docs/INVENTARIO_FABRICA.md](docs/INVENTARIO_FABRICA.md))
- [Requisitos](#requisitos)
- [Receta: forma nueva de principio a fin](#receta-forma-nueva-de-principio-a-fin)
- [Fases y artefactos](#fases-y-artefactos)
- [Perfiles](#perfiles)
- [Documentación de base de datos (sin agentes)](#documentación-de-base-de-datos-sin-agentes)
- [Quién hace qué](#quién-hace-qué)
- [Estructura del repositorio](#estructura-del-repositorio)
- [Configuración](#configuración)
- [Glosario](#glosario)
- [Limitaciones conocidas](#limitaciones-conocidas)

## Cómo funciona

```mermaid
flowchart LR
    FMT[".fmt de la forma<br/>+ documentación funcional<br/>+ requerimiento opcional"] --> L[locate<br/>código]
    L --> E[extract<br/>agente]
    E --> C[classify<br/>agente]
    C --> R[recall<br/>código]
    R --> G1{{Gate 1<br/>persona}}
    G1 --> D[design<br/>agente]
    D --> G2{{Gate 2<br/>persona}}
    G2 --> G[generate<br/>agente]
    G --> V[verify<br/>código]
    V --> P[PKG_*.pks / .pkb]

    FMT --> I[inventario<br/>código]
    DB[(Oracle SAI<br/>MCP solo lectura)] --> DIC[diccionario]
    DIC --> I
    DIC -. columnas y firmas .-> D
    DIC -. columnas y firmas .-> V
    I --> O[objetos_bd<br/>código]
    REPO[(Repositorio<br/>de la base)] --> O
    O -. efectos de la base .-> D
    O -. controles OBJ .-> V
    O --> OR[objetos_resumen<br/>agente]
```

Tres principios:

- **El código ordena, el agente razona, la persona decide.** Ningún agente aprueba su propio trabajo.
- **Cada aprobación queda atada al hash SHA-256 del artefacto aprobado.** Si `rules.json` o `design.json` cambian, el gate deja de ser vigente y hay que aprobar de nuevo.
- **Las fases se pueden repetir.** Cada paso guarda una caché de sus entradas; solo se regenera lo que cambió, salvo que uses `--forzar`.

## Requisitos

- Python 3.12 o superior. El pipeline usa solo la biblioteca estándar. Solo la fase `hojas` necesita paquetes externos (`openpyxl` para el `.xlsx`; las librerías de Google solo con `--publicar-sheets`), con versión fija en `requirements-sheets.txt`. Las fases que se conectan a Oracle (`compilar`, `tamanos`) necesitan `oracledb`: `pip install -r requirements-oracle.txt`; el resto, incluida la suite de pruebas, corre sin él.
- `kiro-cli` con sesión iniciada (`kiro-cli login`). Los agentes locales están en `.kiro/agents/` y solo tienen `fs_read`, `fs_write`, `grep` y `glob`.
- Acceso de lectura a:
  - el `.fmt` limpio y la documentación funcional de la forma (`FORMS_ROOT` en `factory/config.py`);
  - el repositorio de la base `psai-admsisa-oracle-db` (`DB_REPO_ROOT`, o la variable de entorno `SAI_DB_REPO`): carpetas `Triggers`, `Packages`, `Procedimientos`, `Funciones`, `Tablas\DDL`, `Vistas` y `Sinonimos`. Lo usan `objetos_bd` y el recall;
  - el MCP `oracle-sai` (solo lectura) para el diccionario y el sondeo de consultas.
- Pruebas del pipeline: `python -m unittest discover -s tests -p "test_*.py"` (solo biblioteca estándar; las pruebas `test_sheets_*` además necesitan `pip install -r requirements-sheets.txt`). Incluyen un agente simulado y la comparación contra la línea base de las corridas. Después de cambiar el pipeline, ejecuta `python tests/baseline.py check`: falla si se pierde una regla, un procedimiento o una operación pública, o si aumentan los hallazgos de `verify`. Si `design.json` cambió desde la línea base (un rediseño), no compara nombres de procedimientos ni de operaciones públicas y lo avisa; sigue fallando si se pierden reglas, RN o referencias de regla. Para congelar una línea base nueva (por ejemplo tras aprobar un rediseño), usa `python tests/baseline.py snapshot --run <FORMA>__<PAQUETE>`.
- Correcciones manuales: `generate` no sobrescribe un `.pkb` editado a mano. Compara el archivo con los hashes de `output/generado.json` (o, en una corrida anterior al registro de hashes, con el ensamblado de `output/parts`). Si hay diferencias se niega y escribe `output/correcciones_manuales.diff`. Con `--sobrescribir-manual` hace un respaldo en `output/respaldo_manual_<UTC>/` y regenera.
- Documentación al día: `python tests/docs_check.py check` informa los documentos generados más viejos que sus entradas (con el comando que los regenera), fases o módulos que el README no menciona, un CHANGELOG más viejo que el código y el bloque de cifras de `ESTADO.md`. `python tests/docs_check.py update` reescribe ese bloque con lo que miden los artefactos. La regla para agentes está en `.kiro/steering/documentacion-al-dia.md`.

## Receta: forma nueva de principio a fin

Define las variables una vez y reutilízalas en cada comando:

```powershell
$p = "--forma ARGSTROADCNAL_M --alcance AC,TS --paquete PKG_NVDDES_SLCTDES".Split(" ")
```

| Paso | Comando | Quién | Resultado |
|---|---|---|---|
| 1 | `python orchestrator.py @p --fase inventario` | Código | Tablas, triggers y operaciones de la forma, sin columnas de BD todavía |
| 2 | `python orchestrator.py @p --fase diccionario` | Código | `diccionario_consultas.json` (consultas de solo lectura) |
| 3 | Ejecutar las consultas con `oracle-sai::query` y guardar las filas en `diccionario_resultados.json` | Persona o agente con MCP (skill `oracle-dictionary-runner`) | Resultados crudos |
| 4 | `python orchestrator.py @p --fase diccionario` | Código | `db_dictionary.json`. Es incremental: si aún faltan tablas (las que `objetos_bd` deja en `objetos_bd_pendientes.json`, las del `inventario` o las que mencionan las reglas), escribe `diccionario_consultas_extra.json` solo con ellas; guarda sus filas en `diccionario_resultados_extra.json` y repite esta fase (la fusión no duplica filas). Con `--reusar-diccionario <corrida>` toma las filas de otra corrida del mismo esquema que ya las consultó y no las vuelve a pedir (queda registrado en `diccionario_reutilizado.json`). Una corrida con diccionario pero sin resultados crudos parte de ese diccionario y conserva sus entradas |
| 5 | `python orchestrator.py @p --fase objetos_bd` | Código | `OBJETOS_BD.md`, `DETALLE_OBJETOS_BD.md`, `objetos_bd.json`, `objetos_bd_pendientes.json`. Si hay tablas pendientes, repite los pasos 2 a 4 y vuelve a ejecutar este paso |
| 6 | `python orchestrator.py @p --fase objetos_resumen` (opcional) | Agente | Resumen funcional de cada trigger y rutina, y `objetos_bd_reglas_propuestas.json` |
| 7 | `python orchestrator.py @p --fase todas` | Código y agentes | `locate`, `extract`, `classify` y `recall`; se detiene en el Gate 1 |
| 8 | Revisar `rules.md`, `recall.md` y `OBJETOS_BD.md` con la [guía del aprobador](docs/GUIA_APROBADOR.md) | Persona | Decisiones y ajustes |
| 9 | `python orchestrator.py @p --fase aprobar --aprobador "tu.usuario"` | Persona | `gate1.approved.json` |
| 10 | `python orchestrator.py @p --fase design` | Agente | `design.json`, `design.md`. Exige `db_dictionary.json` y `objetos_bd.json` (pasos 1 a 5); con `--sin-bd` se omite la exigencia |
| 11 | Revisar `design.md`, incluida su sección «Verificación previa al Gate 2» | Persona | Decisiones y respuestas a `decisiones_abiertas` |
| 12 | `python orchestrator.py @p --fase aprobar-diseno --aprobador "tu.usuario"` | Persona | `gate2.approved.json`. Se niega si el diseño menciona columnas que no existen en el diccionario; corrige con `--fase design --forzar` o aprueba con `--aceptar-hallazgos "motivo"` (el motivo queda en `excepciones`) |
| 13 | `python orchestrator.py @p --fase generate` | Agente | `output/<PAQUETE>.pks` y `.pkb` |
| 14 | `python orchestrator.py @p --fase objetos_bd` y `--fase verify` | Código | `OBJETOS_BD.md` con las rutinas que usa el diseño, y `report.md` con los controles `OBJ-xx` |
| 15 | `python orchestrator.py @p --fase documentar` y `--fase reglas` | Código | `DOCUMENTACION.md`, `REGLAS_CONSOLIDADAS.md` (resumen) y `DETALLE_REGLAS.md` |

Si la historia de usuario agrega o cambia reglas respecto a la forma, agrega `--requerimiento ruta\hu.md` en `locate`, `extract` y `classify`. En conflicto, prevalece el requerimiento.

`--fase todas` ejecuta solo `locate → extract → classify → recall`. Los gates, el diseño y la generación se piden de forma explícita.

## Fases y artefactos

Todos los artefactos quedan en `runs/<FORMA>__<PAQUETE>/`. Desde el 2026-12-01 se versionan, porque el repositorio es privado. Contienen datos reales de desarrollo, así que no los copies a un repositorio público. Quedan fuera de git los respaldos del paquete compilado (`respaldos_bd/`), los de `generate --sobrescribir-manual` (`output/respaldo_manual_*/`) y los `*.bak`. Se versiona `.cache.json`, porque es lo que permite que `generate` reutilice las secciones aprobadas sin llamar al agente.

| Fase | Quién | Entrada | Artefactos | Exige |
|---|---|---|---|---|
| `locate` | Código | `.fmt`, documentación, requerimiento | `sources/pack_index.md`, `sources/pack/*.pl`, `sources/semillas.json`, `sources/doc_excerpt.md`, `sources/requerimiento.md`. Se detiene si ninguna semilla de contexto coincide con la forma | — |
| `extract` | Agentes `factory-extract`, `factory-extract-func`, `factory-extract-req` | `sources/` | `rules_raw_forma.json`, `rules_raw_req.json`, `rules_raw.json` | `locate` |
| `classify` | Agente `factory-classify` (en lotes paralelos si el perfil es `funcionalidades` y hay más de 120 reglas) | `rules_raw.json`, `ajustes_aprobador.json` | `classification.json`, `rules.json`, `rules.md`; con lotes, `classification_lote_N.json` y, si aplica, `classification_avisos.md` | `extract` |
| `recall` | Código | `rules.json` | `recall.md` | `classify` |
| **Gate 1** | Persona | `rules.json` | `gate1.approved.json` | `classify` |
| `design` | Agentes `factory-design`, `factory-design-func` | `rules.json`, `decisiones_aprobador.md`, `db_dictionary.json`, `objetos_bd.json` | `design.json`, `design.md` | Gate 1 vigente, `db_dictionary.json` y `objetos_bd.json` (salvo `--sin-bd`) |
| **Gate 2** | Persona | `design.json` | `gate2.approved.json` | `design`, y sin columnas inexistentes en el diseño (salvo `--aceptar-hallazgos`) |
| `generate` | Agente `factory-generate` | `design.json`, `briefs/`, `db_tamanos.json` (si existe) | `output/*.pks`, `output/*.pkb`, `output/parts/`, `output/ajustes_tamano.json`. Al ensamblar, los campos de texto de records privados del cuerpo (`T_CONTEXTO`) más cortos que la columna que reciben se declaran con `TABLA.COLUMNA%TYPE`; los tipos públicos de la especificación no se tocan. Sin `db_tamanos.json` avisa y no ajusta. `SAI_MAX_PARALELO` baja las llamadas simultáneas. Con `SAI_BRIEF_CODIGO=compacto`, de las unidades largas de la forma (más de 80 líneas) el brief lleva la cabecera y las líneas citadas por las reglas con 15 de contexto, o las líneas con los identificadores y el mensaje de la regla si la cita abarca la unidad entera; ante cualquier duda, la unidad va completa. Por defecto `completo` (sin cambios). Medición sin agentes: `tools/medir_briefs.py` | Gates 1 y 2 vigentes |
| `verify` | Código | `output/`, `design.json`, `db_dictionary.json` | `report.md` y `verify.json` (hallazgos por comprobación atados al hash del `.pks` y el `.pkb`; `compilar` lo exige). Además de los hallazgos, trae "Ediciones manuales (no bloquean)" si el `.pkb` o el `.pks` se editaron a mano, y "No verificable" con lo que no se pudo comprobar (rutinas sin firma en el diccionario o por DB link, constantes con expresiones, `FETCH` no comparables); eso no cuenta como aprobado | `generate` |
| `objetos_bd` | Código | `.fmt`, repositorio de la base, `db_dictionary.json`, `design.json` (si existe), `objetos_bd_resultados.json` (si existe) | `objetos_bd.json`, `OBJETOS_BD.md`, `objetos_bd_pendientes.json`, `objetos_bd_consultas.json` | — |
| `objetos_resumen` | Agente `factory-objects` | `objetos_bd.json` y el código de los objetos | `objetos_bd_resumen.json`, `objetos_bd_reglas_propuestas.json`, `OBJETOS_BD.md` con el resumen y el índice de reglas implícitas (título corto de cada una), `DETALLE_OBJETOS_BD.md` con una ficha por objeto y por regla, `objetos_bd_codigo/` | `objetos_bd` |
| `titulos` | Agente `factory-titles` | `rules.json`, `objetos_bd_resumen.json` (si existe) | `reglas_titulos.json` (un título por regla, apunta a 90 caracteres y rechaza más de 100; regla implícita `OBJ-nnn` y objeto), `reglas_titulos.huellas.json`, y regenera `REGLAS_CONSOLIDADAS.md`, `DETALLE_REGLAS.md`, `OBJETOS_BD.md` y `DETALLE_OBJETOS_BD.md` | `classify`; `objetos_resumen` para objetos |
| `sondeo` | Código y MCP | `output/` | `probes.json`, `probe_results.json` | `generate` |
| `preguntas` | Código | `design.json`, `output/*.pkb`, `objetos_bd_reglas_propuestas.json`, `rules.json`, `preguntas_respuestas.json` (si existe) | `preguntas_negocio.json`, `PREGUNTAS_NEGOCIO.md` | `design` |
| `pruebas` | Código | `rules.json`, `design.json` | `casos_prueba.json`, `CASOS_PRUEBA.md` (un caso por regla y código de resultado; si la corrida tiene `ajustes_catalogo.json`, cambia el esperado de esos casos por decisión de la persona aprobadora y los marca como `reclasificado`, más un camino feliz por operación pública) y `output/pruebas/<PAQUETE>_TEST.pks/.pkb` (esqueleto utPLSQL; cada prueba nace `--%disabled` hasta que alguien arme el escenario de datos) | `design` |
| `ejecutar_pruebas` | Código y base | `casos_prueba.json`, `escenario_pruebas.json` (entrada base, `casos` por regla con cambios de entrada, `operaciones_solo_lectura`, `operaciones_con_rollback`, `vigilancia_escritura`) | `pruebas_ejecutadas.json` y `PRUEBAS_EJECUTADAS.md`. Corre en desarrollo los caminos felices de las consultas y los casos por regla del escenario, y compara el código esperado (en notificaciones, también las advertencias) y los campos de la salida que pida `comprobar`. Cada caso termina con ROLLBACK. Las operaciones que escriben se llaman con `P_CONFIRMAR => FALSE` y solo en casos que esperan un rechazo. La fase falla si la vigilancia ve filas confirmadas por el usuario de prueba. Procedimiento en el skill `factory-rule-tests` | `pruebas`, `compilar` |
| `trazabilidad` | Código | `inventario.json`, `sources/pack`, `rules.json`, `design.json`, `objetos_bd.json`, `output/<PAQUETE>.pkb` y los `.pkb` de las corridas hermanas de la misma forma | `trazabilidad.json`, `TRAZABILIDAD.md`: cada tabla, unidad de la forma y rutina o trigger de la base en una categoría (usada por el paquete, cubierta por la base, la usa el paquete hermano, descartada con su motivo, fuera del alcance, solo pantalla, regla implementada sin usar la tabla o **sin cubrir**). Abre con lo que hay que revisar. Léxico: orienta la revisión | `generate` |
| `tamanos` | Código y base (solo `SELECT`) | `db_dictionary.json`, variables `SAI_ORACLE_*` | `db_tamanos.json`: tipo y longitud de cada columna de las tablas locales del diccionario (`ALL_TAB_COLUMNS`). `verify` lo usa en el control "Tamaño de campos": empareja cada `SELECT ... INTO` y marca los destinos `VARCHAR2(n)` más cortos que su columna (ORA-06502 al llegar un dato largo); números más chicos y columnas fijadas con `=` en la consulta quedan como aviso. Los destinos `%TYPE` no se revisan | `diccionario` |
| `compilar` | Código y base | `output/<PAQUETE>.pks` y `.pkb`, variables `SAI_ORACLE_*` | `compilacion.json`. Sin `--confirmar-compilar` solo verifica (usuario, base y estado actual del paquete) y no escribe. Con `--confirmar-compilar <HOST>` ejecuta `CREATE OR REPLACE` de spec y body y lee `ALL_ERRORS`; si el paquete ya existe exige `--reemplazar` y lo respalda en `respaldos_bd/` | `generate` |
| `hojas` | Código | `rules.json`, `reglas_titulos.json` | `exportacion/REGLAS_<PAQUETE>_<AAAA-MM-DD>.xlsx` con las pestañas Resumen (reglas que aplican) y Completo (todas, con motivo de descarte). Con `--publicar-sheets` además crea una hoja nueva en Google Sheets con tu usuario | `classify` |
| `resumen` | Código | Artefactos de la corrida | `RESUMEN_CORRIDA.md`, `PREGUNTAS_NEGOCIO.md` | — |
| `tablero` | Código | Todas las corridas de `runs/` | `runs/TABLERO.html`, y de cada corrida `preguntas_negocio.json`, `PREGUNTAS_NEGOCIO.md` y `RESUMEN_CORRIDA.md` | — |

`preguntas` y `tablero` no usan agentes. `--fase tablero` se puede ejecutar sin `--forma`, `--alcance` ni `--paquete` (`python orchestrator.py --fase tablero`): usa todas las corridas de `runs/`, funciona aunque `runs/` no exista o esté vacía, y una corrida que no se pueda leer (JSON dañado) se lista en el Resumen como "Corridas que no se pudieron leer" sin impedir el resto. El tablero es un HTML sin dependencias: se abre con doble clic. Tiene barra lateral de navegación (se pliega con el botón del encabezado), un bloque de bienvenida en el Resumen con las cifras globales e iconos SVG incrustados. Reúne las decisiones abiertas del diseño, los `-- PENDIENTE` del código y las reglas implícitas de triggers, con responsable (negocio, arquitectura, dba u otros) y prioridad sugeridos por palabras clave. Los cambios se guardan en el navegador; la pestaña Exportar descarga `preguntas_respuestas.json`, que se copia a la carpeta de la corrida y se reaplica en la siguiente ejecución. En el detalle de una corrida, cada tarjeta de indicadores abre en la vista previa el documento que lo respalda, ya en la sección correspondiente (o la pestaña Objetos de BD filtrada). Las medidas se calculan de los artefactos, y la estimación usa minutos por tipo de pregunta que son un supuesto editable.

### Guía QA de una corrida (`tools/generar_guia_qa.py`)

Antes de generarla, `python -X utf8 tools/clasificar_no_ejecutables.py --run runs/<corrida>` escribe `motivos_no_ejecutables.json`; la guía lo lee para mostrar por qué cada caso en plantilla no se ejecuta (opcional: sin el archivo, el caso sale sin motivo). Después, `tools/verificar_por_codigo.py --run <corrida>` escribe `verificaciones_codigo.json` (casos "Verificado por código") y `tools/marcar_no_aplica_api.py --run <corrida>` escribe `no_aplica_api.json`. Este último marca como "No aplica a la API" los casos de pantalla, inalcanzables y de integración externa (DA-47), y la guía los saca del total de los porcentajes. Los casos verificados con COMMIT en DEV se registran a mano en `runs/<corrida>/evidencias_exito.json` (id del caso, fecha, archivo de resultado y evidencia sin números de solicitud ni siniestro): la guía los cuenta como ejecutados con la etiqueta "Con COMMIT en DEV".

No usa agentes ni toca la base. `python -X utf8 tools/generar_guia_qa.py --corrida IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` lee `design.json`, `rules.json`, `reglas_titulos.json`, `casos_prueba.json`, `escenario_pruebas.json`, `pruebas_ejecutadas.json` y los `PRUEBAS_SQL_*.sql` (`PRUEBAS_SQL_COMMIT.sql` es opcional), y escribe en `runs/<corrida>/guia_qa/`. Sirve para los paquetes con perfil en `PROFILES` del script (registro y liquidación, `--corrida IRGSTROSNSTROS__PKG_LQDCN_SNSTROS`); un paquete nuevo necesita su perfil (operaciones, salidas, campos y textos). Con `--forma IRGSTROSNSTROS` arma una sola guía con todos los paquetes de la forma en `guias_qa/<FORMA>/`: abre en "Avance de la forma" (cifras sumadas y por paquete) y un selector del menú cambia de paquete; cada paquete conserva sus vistas y sus marcas de QA. **Esa es la guía que se publica**: el procedimiento completo para actualizar los datos de prueba (pruebas, motivos, guía de la forma, revisión local con `python -m http.server 8080 --directory "guias_qa/IRGSTROSNSTROS/guia_qa"` y publicación) está en `tools/guia_qa/DESPLIEGUE.md` y en la regla `.kiro/steering/guia-qa-forma.md`. Genera:

- `GUIA_QA.html` (autónomo, se abre con doble clic) y `GUIA_QA.json` (los mismos datos).
- `appsscript/` con `Code.gs`, `Index.html`, `Datos.html` y `appsscript.json`. Para publicarla: crea un proyecto en script.google.com, copia los 4 archivos, y en *Implementar → Nueva implementación → Aplicación web* deja el acceso en el dominio de Bolívar. Antes confirma con seguridad de la información que puedes subir números de solicitud y siniestro de DEV a Google.

Para agregar a mano un lote de casos (por ejemplo rechazos del registro con la barrera `ZZ`): `python -X utf8 tools/agregar_casos_escenario.py runs/<corrida>/lotes/<lote>.json --aplicar` (valida, guarda copia; `--reemplazar` y `--quitar` para cambiar o retirar casos). Para diagnosticar un caso en FALLA con la traza del paquete: `python -X utf8 tools/trazar_caso.py <ID_CASO>`. En la guía, un caso solo cuenta como "Ejecutado" si dio lo esperado; los demás salen como "Con falla".

Para cambiar seguro con COMMIT (llega a `PRC_NOVEDADES` y `TASAS`), solo con autorización y sobre siniestros propios: `python -X utf8 tools/campana_cambiar_seguro.py correr --casos <ids> --confirmar-commit` (casos en `runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/campana_cambiar_seguro.json`). Para los éxitos de liquidación (generar, cambiar, borrar y validar cuota) con ROLLBACK: `python -X utf8 tools/ensayar_liquidacion.py --casos <ids> --confirmar-ensayo` (casos en `runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/ensayos_liquidacion.json`; compara las filas con las que pide la regla y anota `evidencias_exito.json`). Para convertir plantillas en casos con datos reales de la consulta: `python -X utf8 tools/barrer_consulta.py` (barre DEV en solo lectura y escribe `barrido_consulta.jsonl`), `python -X utf8 tools/armar_escenario_consulta.py --aplicar` (agrega los casos con dato a `escenario_pruebas.json`, con copia previa) y luego la fase `ejecutar_pruebas`. Un caso pasa a "Ejecutado" solo si se ejecutó y dio lo esperado. Los casos que no se pueden correr en DEV pueden quedar como "Verificado por código" (no cuenta como ejecutado): `python -X utf8 tools/verificar_por_codigo.py --run runs/<corrida>` lee el `.pkb` y escribe `verificaciones_codigo.json`. Antes de revisar el Gate 1 de una corrida, `python -X utf8 tools/preparar_revision_gate1.py --run runs/<FORMA>__<PAQUETE>` escribe `PREPARACION_GATE1.md` (cifras, baja confianza, hallazgos de la fábrica, estados usados, descartes con cita rota, tablas ausentes); no aprueba nada. `python -X utf8 tools/clasificar_olas.py --forma IRGSTROSNSTROS` ordena los casos en plantilla en 6 olas por esfuerzo (`PLAN_OLAS_IRGSTROSNSTROS.md`), `tools/medir_modificar_desfase.py` ensaya modificar con desfase (ROLLBACK) y `PEDIDOS_DESBLOQUEO/` documenta lo que deben hacer DBA, Indemnizaciones, el aprobador y otros equipos.

Cada caso trae un bloque PL/SQL con `P_CONFIRMAR => FALSE` y `ROLLBACK`. Los 50 casos ejecutados llevan datos reales; los demás son plantillas con `COMPLETAR`. Los procedimientos privados se prueban a través de la operación pública que los alcanza y se observan en la traza `[TRZ]`. Regenera la guía cada vez que cambien el diseño, las reglas o las pruebas ejecutadas.

### Campaña de pruebas con COMMIT (`tools/campana.py`)

Prueba diferencial en desarrollo, con al menos 10 casos de al menos 3 ramas, encadenados (alta, borrar concepto y anular sobre el mismo siniestro). El ensayo con ROLLBACK predice qué escribe cada cadena por tabla. La persona confirma con newman (`correr-campana.ps1 -Escribir`). `verificar` compara lo confirmado con el ensayo y con invariantes de datos, y escribe `HALLAZGOS.md`. La definición es un JSON por corrida (`runs/<corrida>/campanas/<nombre>/campana.json`); la de registro es `ciclo_siniestro` y solo le faltan las solicitudes y las fechas. Etapas: `validar`, `ensayo --confirmar-ensayo`, `coleccion`, `linea-base`, `verificar --reporte`. El script no confirma ni borra nada, solo conecta al host de desarrollo de la campaña y limpia de secretos los reportes de newman. Procedimiento y salvaguardas: skill `factory-campana-commit`.

### Compartir las reglas en Google Sheets (`hojas`)

La fase `hojas` no usa agentes ni invalida gates. Lee `rules.json` y los títulos de `reglas_titulos.json` y arma dos pestañas: **Resumen** (solo las reglas que aplican: RN, título, funcionalidades, tipo, modo, confianza, origen y tablas) y **Completo** (todas, con descripción, condición, regla API, motivo de descarte, vigencia, fuente y si está en el catálogo). Las celdas que empiezan con `=`, `+`, `-` o `@` se escapan con una comilla simple para que ninguna se interprete como fórmula.

1. **Archivo para importar.** `python orchestrator.py --forma <FORMA> --alcance <ALCANCE> --paquete <PAQUETE> --fase hojas` escribe `runs/<corrida>/exportacion/REGLAS_<PAQUETE>_<fecha>.xlsx`. Súbelo a Drive y ábrelo con Google Sheets, o usa *Archivo → Importar*. Cada día genera un archivo nuevo; el historial lo llevas tú. Instala antes `openpyxl` (ver `requirements-sheets.txt`).
2. **Publicación directa.** Agrega `--publicar-sheets` y la fábrica crea una hoja nueva en tu Drive y escribe la URL. No actualiza hojas anteriores ni la comparte: los permisos para el equipo los das tú desde Drive. Si la publicación falla, el `.xlsx` ya quedó escrito.

Preparación de la publicación directa (una sola vez):

- Instala las dependencias con versión fija desde el repositorio institucional: `pip install -r requirements-sheets.txt`.
- En el proyecto de Google Cloud de Bolívar, habilita la API de Google Sheets y crea un cliente OAuth de tipo **Aplicación de escritorio**; descarga su JSON.
- Guarda ese JSON **fuera de este repositorio** y define `SAI_GOOGLE_CLIENT_SECRET` con su ruta. La fábrica rechaza rutas dentro del repo.
- Opcional: `SAI_GOOGLE_TOKEN` fija dónde se guarda tu token (por defecto `~/.sai_factory/google_token.json`, también fuera del repo).
- La primera vez se abre el navegador para que autorices con tu usuario de Bolívar. El alcance pedido es `drive.file`: la fábrica solo ve las hojas que ella misma crea. Ni el secreto ni el token se imprimen.

3. **Carpeta compartida sincronizada.** Con Google Drive para escritorio abierto y la carpeta compartida disponible en tu unidad (por ejemplo `G:\Mi unidad\<carpeta>`), `tools\sincronizar_exportaciones.ps1 -Destino "<ruta local de la carpeta>"` copia los `.xlsx` de `exportacion/` a una subcarpeta por corrida, solo si son nuevos o más recientes, y no borra nada en el destino. Drive para escritorio los sube; un archivo con el mismo nombre se guarda como versión nueva. Con `-Vigilar` queda copiando cada vez que la fase `hojas` escribe un archivo. La fábrica no guarda credenciales de Google para esto.

`objetos_bd` corre antes del Gate 1 y otra vez después de `design`: la segunda incluye las rutinas que menciona el diseño. `--profundidad N` (1 a 4, por defecto 2) controla cuántos saltos sigue la cascada trigger → tabla → trigger.

`design` no rediseña si el Gate 2 está vigente. Usa `--forzar` para obligarlo; eso invalida el Gate 2.

Controles de `verify` (sin LLM): objetos de la base (`OBJ-00` a `OBJ-08`, hoy como avisos), estructura, dependencias, cobertura de escritura, campos de contexto y de entrada, trazabilidad regla → procedimiento, granularidad, orden de definición, transacción (COMMIT solo en las secciones permitidas), estilo y seguridad, existencia de objetos en la base y sondeo de consultas. **No compila en Oracle**: la compilación figura como "NO VERIFICADA" hasta que se configure un esquema de desarrollo.

## Perfiles

El perfil se deduce del alcance (`--alcance`).

| Perfil | Alcance | Ejemplo | Uso |
|---|---|---|---|
| `novedades` | Tipos de novedad (`AC`, `TS`, `RC`...) | `--alcance AC,TS` | Una forma que procesa varias novedades sobre el mismo flujo |
| `funcionalidades` | Ids `F<n>` del documento funcional | `--alcance F9,F10` | Formas grandes: la extracción se parte en grupos de funcionalidades y se exige cobertura de cada RN del documento |

En el perfil `funcionalidades` el campo `novedades` de cada regla conserva su nombre por compatibilidad, pero lleva ids de funcionalidad. Los paquetes que dependen de otros usan `paquetes_hermanos.json` para incluir las firmas públicas del paquete hermano ya diseñado.

## Documentación de base de datos (sin agentes)

Estas fases son deterministas. Se pueden correr en cualquier momento; `inventario` y `diccionario` no necesitan reglas.

| Fase | Artefactos | Contenido |
|---|---|---|
| `inventario` | `INVENTARIO_TABLAS_TRIGGERS.md`, `inventario.json` | Tablas que toca la forma (SQL, bloques base, listas de valores), columnas, triggers de la forma, program units y triggers de base de datos (con lo que escriben, sobrescriben y lanzan si ya corrió `objetos_bd`) |
| `inventario` | `OPERACIONES_BD.md` | Matriz tabla × operación; cada INSERT, UPDATE, DELETE y MERGE con unidad y línea; escrituras por trigger; COMMIT, ROLLBACK y COMMIT_FORM; DML implícito de bloques; llamadas a paquetes de la base; SQL dinámico |
| `diccionario` | `db_dictionary.json` | Columnas (`NOMBRE!` = NOT NULL), triggers de BD (`ALL_TRIGGERS`), firmas de rutinas y secuencias. Incluye las tablas pendientes de `objetos_bd`. Las tablas que el esquema ve como sinónimo por DB link (otra base de datos) quedan en `remotas` con su destino y sin columnas: el brief del diseño las marca para no inventarlas, `verify` las avisa sin bloquear y `objetos_bd` deja de listarlas como pendientes. No se consultan a través del enlace |
| `objetos_bd` | `OBJETOS_BD.md`, `objetos_bd.json` | Cuerpo de los triggers de base de datos y de las rutinas de paquetes que la forma dispara o invoca: tablas que leen y escriben, columnas que sobrescriben, errores `RAISE_APPLICATION_ERROR`, COMMIT y ROLLBACK con la ruta de llamadas, cascada de triggers y estado de los objetos |
| `reglas` | `REGLAS_CONSOLIDADAS.md` y `DETALLE_REGLAS.md` | El resumen lista cada regla con un título corto (primera frase de la descripción, hasta 110 caracteres), por funcionalidad, adaptadas, descartadas, por revisar, por tabla y por unidad de código. El detalle trae una ficha por regla: descripción, condición, origen, tablas, procedimientos que la implementan, preguntas abiertas y decisiones del aprobador. Los títulos salen de `reglas_titulos.json` de la corrida (`{"RN-001": "título"}`), que escribe la fase `titulos` (`python orchestrator.py @p --fase titulos`, incremental: solo titula lo nuevo o cambiado y respeta lo editado a mano; `--forzar` los reescribe todos). Los lotes se adaptan al trabajo pendiente (de 20 a 40 títulos, hasta 8 agentes a la vez). Sin ese archivo, el título es la primera frase de la descripción. No tocan `rules.json` ni el Gate 1. Exige `extract` y `classify` |
| `documentar` | `DOCUMENTACION.md` | Documento final del paquete generado |

`objetos_bd` lee el código fuente del repositorio de la base y no consulta la base. Para el estado de los objetos (`VALID` o `INVALID`) y para las fuentes que no estén en el repositorio, ejecuta las consultas de `objetos_bd_consultas.json` con `oracle-sai::query` y guarda las filas en `objetos_bd_resultados.json` (`{"estados": [...], "fuentes": {"TRIGGER:NOMBRE": "texto"}}`). Diseño y decisiones: [docs/DISENO_FASE_OBJETOS_BD.md](docs/DISENO_FASE_OBJETOS_BD.md).

## Quién hace qué

| Rol | Responsabilidad |
|---|---|
| Código (`orchestrator.py`, `factory/`) | Orden de fases, parsing del `.fmt`, briefs, caché, validación de JSON, gates, `verify` |
| Agentes (`.kiro/agents/*.json` con prompts en `agents/*.md`) | Extraer, clasificar, diseñar y generar. Solo leen y escriben archivos de la corrida |
| Persona aprobadora | Revisa el catálogo y el diseño, escribe `decisiones_aprobador.md` y `ajustes_aprobador.json`, y registra los gates |

Ajustes de la persona aprobadora, sin volver a llamar al agente:

- `ajustes_aprobador.json`: corrige modo, condición, motivo u orden de reglas ya clasificadas. Aplícalo con `--fase classify` y luego `--fase recall`.
- `decisiones_aprobador.md`: decisiones (`DA-xx`) que prevalecen sobre el catálogo y las propuestas del diseño.

## Estructura del repositorio

```
orchestrator.py              Orden de fases y gates (punto de entrada)
factory/
  config.py                  Rutas, perfiles, semillas de contexto, RunParams
  form_indexer.py            Parser del .fmt: triggers y program units
  context_builder.py         Fase locate: paquete de contexto
  agent_runner.py            kiro-cli chat --no-interactive, con reintento y retroalimentación
  phases.py                  extract y classify
  classify_lotes.py          classify en lotes paralelos (funcionalidades, más de 120 reglas) y unión determinista
  extract_requirement.py     Extracción desde el requerimiento
  extract_funcionalidades.py Extracción por grupos (perfil funcionalidades)
  perfil_funcionalidades.py  Grupos, documentación y catálogo RN por funcionalidad
  rules_schema.py            Validación del JSON de reglas
  recall_check.py            Recall contra un paquete existente o contra el catálogo RN
  gates.py                   Aprobación humana atada al hash
  design_phase.py            Fase design
  design_schema.py           Validación de design.json
  briefs.py                  Resúmenes autocontenidos por fase y sección
  generate_phase.py          Fase generate (paralelo, hasta 6 llamadas)
  verify_phase.py            Controles sin LLM; escribe report.md y verify.json
  quality_metrics.py         Calidad y costo de una corrida: corrección manual del cuerpo (sin la traza), costo de
                             agentes por calls.jsonl y pruebas ejecutadas; van a RESUMEN_CORRIDA.md y al tablero
  db_check.py                Comparación de columnas, rutinas y firmas (nombres y modos de parámetros) contra el diccionario
  constant_lengths.py        Control "Longitud de constantes" de verify (literales, ||, q'[...]', CHAR/BYTE)
  db_probe.py                Sondeo de consultas (probes.json)
  db_dictionary.py           Diccionario de la base
  form_db_scan.py            Escaneo determinista de operaciones DML de la forma
  inventory_phase.py         Fase inventario
  objects_phase.py           Fase objetos_bd: selección, hechos por objeto y cascada
  objects_query.py           Resolución de llamadas, cascada y efectos acumulados
  objects_doc.py             OBJETOS_BD.md (resumen) y resumen para el brief de diseño
  objects_detail_doc.py      DETALLE_OBJETOS_BD.md (una ficha por objeto, con sus reglas implícitas OBJ-nnn)
  objects_checks.py          Controles OBJ-00 a OBJ-08 de verify
  objects_summary_phase.py   Fase objetos_resumen (agente)
  titles_phase.py            Fase titulos (agente): títulos cortos, incremental y respetando los editados a mano
  objects_schema.py          Validación de la salida de factory-objects
  plsql_facts.py             Hechos DML y enmascarado de PL/SQL, compartidos con form_db_scan
  plsql_units.py             Triggers, cuerpos de paquete y rutinas sueltas
  db_sources.py              Índice y lectura del repositorio de la base
  inventory_doc.py           INVENTARIO_TABLAS_TRIGGERS.md
  operations_doc.py          OPERACIONES_BD.md
  rules_doc.py               REGLAS_CONSOLIDADAS.md (resumen)
  rules_detail_doc.py        DETALLE_REGLAS.md (una ficha por regla)
  rule_titles.py             Título corto y ancla de cada regla
  sheets_views.py            Vistas Resumen y Completo de las reglas (filas de texto, sin fórmulas)
  sheets_export.py           Fase hojas: escribe el .xlsx de la corrida
  sheets_publish.py          Publicación en Google Sheets con OAuth del usuario (--publicar-sheets)
  document_phase.py          DOCUMENTACION.md
  step_cache.py, metrics.py  Caché por paso y duración por fase
  compare_packages.py        Utilidad: compara un paquete generado con el original
  design_check.py           Verificacion previa al Gate 2: columnas y rutinas del diseño contra el diccionario
  generate_guard.py         Protege correcciones manuales del .pkb ante `generate` (generado.json, --sobrescribir-manual)
  questions_registry.py     preguntas_negocio.json: preguntas abiertas de diseño, PENDIENTE y triggers
  questions_doc.py          PREGUNTAS_NEGOCIO.md
  implicit_priority.py      Puntaje y prioridad de las reglas implícitas (PRIORIZACION_REGLAS_IMPLICITAS.md, fase preguntas)
  compile_phase.py          Fase compilar: verifica o crea el paquete en el esquema de desarrollo (solo objetos nuevos) y lee sus errores
  traceability_phase.py     Fase trazabilidad: objetos de la forma usados, descartados y sin cubrir en el paquete
  brief_snippets.py         Recorte opcional del código de la forma en los briefs de sección (SAI_BRIEF_CODIGO=compacto)
  field_sizes.py            Fase tamanos y control "Tamaño de campos" de verify (destinos de SELECT INTO y FETCH contra el tamaño real de la columna)
  body_assembly.py          Sube al inicio del cuerpo las constantes y variables que las secciones 2 a 7 declaran después de procedimientos
  test_scenario.py          Escenario de datos y fase ejecutar_pruebas (casos por regla, ROLLBACK por caso, vigilancia de escritura)
  test_cases.py             Fase pruebas: casos de prueba derivados de las reglas y esqueleto utPLSQL
  run_summary_doc.py        RESUMEN_CORRIDA.md
  dashboard_phase.py        Fases tablero y resumen (runs/TABLERO.html)
  dashboard_metrics.py, dashboard_objects.py, dashboard_detail.py
                            Medidas, objetos y detalle de cada corrida para el tablero
  dashboard_html.py, dashboard_docs.py, dashboard_docs_js.py
                            HTML del tablero, documentos incrustados y su JavaScript
  doc_sections.py, doc_tables.py, md_tables.py
                            Utilidades de markdown para los documentos generados
  plsql_scan.py             Escaneo de PL/SQL usado por los controles de verify
agents/                      Prompts de cada agente y convenciones de paquete
tools/                       Utilidades fuera de las fases. Inventario de todas: docs/INVENTARIO_FABRICA.md, que genera
                             inventario_fabrica.py (--check falla si está desactualizado). Las de corregir y probar
                             un paquete compilado:
  cache_generate_estado.py   Estado de la caché de design/generate; --registrar anota pasos ya corregidos a mano
  aplicar_reemplazos.py      Aplica una corrección aprobada (DA-xx) como reemplazos exactos en partes, .pkb/.pks y
                             design.json; no escribe nada si un texto no aparece exactamente una vez
  probar_api_delgada.py      Casos del paquete delgado del adapter (ROLLBACK por caso, solo desarrollo)
  generar_postman_api.py     Colección Postman del paquete delgado (y las de éxito controlado; --lote-commit genera
                             una alta parametrizada por solicitud del lote con COMMIT; --lote-commit-json <archivo>
                             hace lo mismo desde un JSON con parámetros propios por alta)
  validar_coleccion_lote.js  Valida una colección sin llamar a la base: JSON, sintaxis de scripts y tipos NUMBER
                             (node tools/validar_coleccion_lote.js <ruta absoluta>)
  simulador_adapter.py       Simulador local del adapter para validar la colección con newman
  trazar_exito_controlado.py Caso de éxito controlado: base, ensayo con ROLLBACK y sesión observadora, verificar con
                             Flashback y trazabilidad.sql; informa aparte las bitácoras autónomas (CO532_AUD_DIST)
  probar_altas_lote.py       Ensayo de altas en lote con ROLLBACK: parámetros y código esperado por caso, CRUD por
                             tabla, segunda sesión, CLIENT_INFO y log JSONL (EXITO_CONTROLADO/LOTE_ALTAS/)
  trazabilidad_reglas_alta.py Reglas, códigos de rechazo y DML del paquete por paso del alta (TRAZABILIDAD_REGLAS_ALTA.md)
  cobertura_reglas_alta.py   Reglas aplicables, alcanzadas por el alta y con caso OK (COBERTURA_REGLAS_ALTA.json)
  comparar_fuente_bd.py      Antes de --reemplazar: el cuerpo en la base coincide con el respaldo y qué líneas cambia
                             el archivo nuevo
  campana.py                 Campaña con COMMIT: ensayo con ROLLBACK, colección newman, línea base y verificación
                             contra el ensayo y las invariantes (lógica en factory/campaign.py); por caso admite
                             esperado_ensayo, espera_despues_de/espera_segundos, solo_commit_tablas y catalogo
  clasificar_complejidad.py  Ordena los casos en plantilla en 6 niveles de complejidad (CLASIFICACION_COMPLEJIDAD.md)
  medir_alta_vigente.py      Alta con riesgo vigente con ROLLBACK: reserva, valores, deuda, aviso y límite frente al
                             oráculo de RSGOS_VGNTES_AVLOR y PLZAS (--dias-desfase opcional)
  instrumentar_traza.py      Traza PRC_TRZ por DBMS_OUTPUT en registro o liquidación (--paquete); deja el SQLERRM
                             completo en cada manejador de excepción
  estado_cambio_seguro.py    Foto de solo lectura de un siniestro antes y después de cambiar seguro (oráculo por regla)
  campana_cambiar_seguro.py  Cambiar seguro con COMMIT sobre siniestros propios, con Flashback y la traza [TRZ]
                             si el paquete está instrumentado
  sembrar_salida_agente.py   Siembra output/agente/ de una corrida vieja desde git, para medir la corrección manual
  ejecutar_consultas_sql.py  Ejecuta un .sql de solo lectura (solo SELECT o WITH) contra DEV y guarda el resultado
                             en Markdown, con datos personales enmascarados
tests/                       Pruebas unitarias (unittest) y medición sobre el repositorio de la base
.kiro/agents/                Definición de los agentes de Kiro CLI (formato V3; cada uno registra el hook de protección)
.kiro/hooks/                 Hook PreToolUse proteger-codigo-ajeno (script, registro .json y excepciones.txt)
.github/workflows/checks.yml CI: pytest, línea base e inventario
docs/                        Guía del aprobador, diseño de fases nuevas, documentación de referencia
runs/                        Una carpeta por corrida (ignorada por git)
```

## Configuración

Las rutas viven en `factory/config.py`. Los valores por defecto son absolutos de esta máquina; en otra máquina se cambian con variables de entorno:

| Constante | Valor actual | Uso |
|---|---|---|
| `FORMS_ROOT` | `SAI_FORMS_ROOT`, o `C:\Proyectos\Bolivar-SAI\DocumentacionSAI\OracleForms` | `fmt\<FORMA>_CLEAN.fmt` y `docs\<FORMA>_DOC.md` |
| `PACKAGES_ROOT` | `SAI_PACKAGES_ROOT`, o `C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\Base Datos\Packages` | Paquete original para el recall |
| `DB_REPO_ROOT` | `SAI_DB_REPO`, o el directorio padre de `PACKAGES_ROOT` | Código fuente de la base para `objetos_bd` |
| `SCHEMA` | `ADMSISA` | Esquema de las consultas del diccionario |

Las semillas de contexto (bloques y triggers que siempre entran al paquete de contexto) están en `SEMILLAS_POR_PERFIL` y `SEMILLAS_POR_FORMA`. `locate` escribe `sources/semillas.json` con las que coincidieron y las que no, y avisa de las que no. Una forma nueva sin entrada propia usa las del perfil, que están escritas para otras formas: revisa que los bloques de negocio coincidan antes de extraer.

Los nombres de paquete son parte de la carpeta de la corrida (`forma__paquete`). Cámbialos antes de aprobar el Gate 1.

## Glosario

| Término | Significado |
|---|---|
| Forma | Módulo Oracle Forms (por ejemplo `ARGSTROADCNAL_M`), analizado desde su `.fmt` |
| `.fmt` | Exportación de texto de la forma con triggers, program units, bloques y record groups |
| RN | Regla de negocio del documento funcional (`RN-001`) o del catálogo de la fábrica (`R-001`, `R-G1-081`) |
| Modo de aplicación | `directa` (se implementa tal cual), `adaptada` (se reescribe para el API) o `descartada` |
| Gate | Punto de control humano; la aprobación se ata al hash del artefacto |
| DA-xx | Decisión del aprobador (`decisiones_aprobador.md`) |
| Brief | Resumen autocontenido que lee un agente; evita que dependa del contexto de otro |
| Recall | Proporción de reglas de un paquete de referencia que la fábrica recuperó |
| Perfil | Forma de acotar el alcance: `novedades` o `funcionalidades` |
| Sección | Parte del paquete generada por una llamada de agente (`sec_1`...`sec_7`, más la especificación) |
| Hermano | Otro paquete de la misma forma cuyas firmas públicas se invocan |

## Limitaciones conocidas

- **La compilación es manual.** La fase `compilar` existe pero no corre sola. Un `verify` sin hallazgos significa que pasó los controles estáticos. Con `--confirmar-compilar` exige `verify.json` del mismo `.pks`/`.pkb` sin hallazgos, o `--aceptar-hallazgos "motivo"`.
- **El recall cruza por número de RN.** El paquete original reutiliza números con otro significado (por ejemplo `RN-20`), por lo que cada fila se revisa a mano. La comparación contra el original no es ciega.
- **Reglas que no existen en la forma** (incremento de más del 20 %, límite de indemnización) no se pueden recuperar si solo se alimenta la forma. Pasa el requerimiento con `--requerimiento`.
- **El análisis de objetos de la base es léxico** (no resuelve alcance de variables ni condiciones) y depende de que el repositorio local esté al día. Un trigger `UPDATE OF` se considera disparado por cualquier `UPDATE`. El resumen de `objetos_resumen` lo redacta un agente: se valida contra los hechos, pero la persona decide qué reglas propuestas pasan al catálogo.
- **El diccionario es semiautomático.** Las consultas se ejecutan con el MCP (skill `oracle-dictionary-runner`) y las filas se copian al archivo de resultados a mano. Contrasta lo copiado con los DDL del repositorio: `python tests/check_dictionary_vs_ddl.py <corrida>` detecta erratas y muestra las diferencias reales entre repositorio y base. Una tabla que no existe ni como tabla ni como sinónimo seguirá apareciendo en `diccionario_consultas_extra.json`.
- **`--effort` no se puede usar en esta cuenta.** Solo hay un modelo disponible (`auto`); con él la CLI ignora el flag (`model 'auto' offers no effort levels`) y cualquier otro modelo responde `InvalidModelError`. Si un administrador habilita modelos con niveles de esfuerzo, se puede medir con `tests/compare_classification.py`, `tests/baseline.py` y `logs/calls.jsonl`.
- **El brief de `design` ya incluye columnas y firmas reales y los efectos de la base**, pero las corridas diseñadas antes de este cambio (`PKG_LQDCN_SNSTROS`, `PKG_RGSTRO_SNSTROS`, `PKG_NVDDES_AMPRS`) no lo usaron. Rediseñar con `--fase design --forzar` invalida el Gate 2.
- **Los cambios manuales al `.pkb` se pierden si se vuelve a ejecutar `generate`.** Corrígelos en `design.json` o en las decisiones del aprobador.
- **Líneas aproximadas** (±2) y llamadas entre unidades resueltas por nombre en `inventario`.
- **Rutas por defecto absolutas** en `config.py`: en otra máquina hay que definir `SAI_FORMS_ROOT`, `SAI_PACKAGES_ROOT` y `SAI_DB_REPO`.
- **Pruebas automáticas parciales:** cubren el análisis de PL/SQL, la cascada y los controles `OBJ`; el resto del pipeline no tiene pruebas.
