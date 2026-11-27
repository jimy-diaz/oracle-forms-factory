# Plan de mejora — Oracle Forms Factory

**Propósito:** reducir fallos evitables, hacer visibles las limitaciones de cada corrida y acumular evidencia reproducible antes de afirmar equivalencia funcional.

## Criterio de éxito

No se usará un porcentaje compuesto como “90 % de confiabilidad” hasta tener una métrica validada contra resultados reales. Un score que mezcle gates humanos, compilación, análisis estático y pruebas de solo lectura puede parecer preciso sin medir la corrección de las operaciones que escriben.

Cada corrida debe mostrar estados separados y verificables: aprobación humana vigente, análisis estático, compilación, pruebas ejecutadas y cobertura de reglas/operaciones. “No ejecutado” y “no verificable” no cuentan como aprobado. Una certificación futura debe apuntar a hashes de artefactos y a resultados con fecha, ambiente y versión; certifica esa evidencia, no la corrección universal del paquete.

## 1. Diagnóstico del proyecto

El repositorio contiene análisis estático, gates humanos, caché por paso, generación PL/SQL, compilación opcional en Oracle y pruebas de solo lectura. `ESTADO.md` documenta que las operaciones de escritura todavía no se ejecutan en la fase `ejecutar_pruebas`, y que existen casos utPLSQL deshabilitados por falta de escenarios. El checkout revisado no contiene `runs/`; por tanto, las cifras de corridas y resultados siguientes provienen de la documentación existente y deben refrescarse antes de usarse como medición actual.

| Hallazgo | Evidencia en código/documentación | Recomendación |
|---|---|---|
| `oracledb` se importa al importar `factory.compile_phase` | Import de nivel superior en `factory/compile_phase.py`; el módulo es importado por el orquestador | Hacer opcional la dependencia para fases que no conectan y emitir un error accionable al usar fases Oracle sin el driver |
| El hook de protección usa rutas absolutas de otro checkout | `.kiro/hooks/proteger_codigo_ajeno.py` define raíces `C:\Proyectos\...`; las pruebas usan esas rutas | Configurar raíces desde el entorno o derivarlas de la ubicación del repositorio, conservando pruebas para rutas externas protegidas |
| Baseline puede fallar si falta `runs/` | `tests/baseline.py` itera el directorio sin comprobar su existencia | Definir resultado explícito para entorno sin corridas: éxito informativo o código de salida documentado |
| Documentación depende de artefactos locales | `tests/docs_check.py` comprueba corridas, fechas y documentación | Ejecutar en CI un modo estable sin datos privados/locales y mantener una verificación local completa |
| Pruebas de escritura no se ejecutan | `factory/test_scenario.py` permite consultas de solo lectura; `ESTADO.md` registra commits, triggers y DB links | Crear una estrategia de sandbox antes de habilitar operaciones mutantes |
| Verificación de tamaños no cubre todos los destinos | `factory/field_sizes.py` indica que no revisa `FETCH INTO` ni asignaciones | Ampliar gradualmente con casos de regresión y reportar explícitamente el alcance analizado |
| Tablero vuelve a procesar las corridas y falla ante ciertos artefactos inválidos | `factory/dashboard_phase.py` recorre todas las corridas; `build_run_payload` lee y genera documentos sin aislamiento por corrida | Añadir caché incremental, manejo de errores por corrida y modo sin parámetros de corrida |

Los errores de `unittest` y los avisos de documentación descritos en versiones previas de este plan son resultados observados entonces, no una ejecución realizada durante esta revisión. Antes de cerrar tareas P0 hay que volver a ejecutar los comandos en un entorno limpio y registrar versión de Python, dependencias y salida (ver “Línea base” en la sección 2 y el anexo A).

## 2. Prioridad inmediata: entorno reproducible, verificaciones estáticas y tablero resiliente

Orden de ejecución: **P0** (entorno) → **P1-A** (verificaciones estáticas) y **P1-B** (resiliencia del tablero) en paralelo si hay capacidad → **P2** (vistas nuevas del tablero, certificación, integración Oracle). Las verificaciones estáticas previenen defectos ya observados en el código generado; por eso van al mismo nivel que el tablero y no después.

### Línea base (antes de cambiar código)

Ejecutar los comandos de la sección 7 en un entorno limpio y registrar el resultado en el anexo A: versión de Python, dependencias instaladas, número de pruebas, fallos y avisos. Medir también el tiempo de generación de `TABLERO.html` con las corridas disponibles. Sin esta línea base no se declara ninguna mejora.

### P0. Suite local y dependencias opcionales

1. Mover la importación de `oracledb` al punto de conexión o a un módulo Oracle opcional. Si falta, mostrar qué instalar y qué fases requieren el driver. El import del orquestador y las pruebas puras deben funcionar sin conexión a Oracle. `factory/compile_phase.py` es un control de seguridad: el cambio solo difiere el import y no puede alterar la validación de host, de objeto propio ni de sentencia única. Requiere confirmación de la persona y las pruebas existentes de la fase deben seguir pasando.
2. Declarar dependencias por grupos: núcleo, pruebas y Oracle/hojas cuando aplique. Formato propuesto: `pyproject.toml` con `[project.optional-dependencies]` (`test`, `oracle`, `sheets`); alternativa: `requirements.txt` más `requirements-oracle.txt`. El equipo elige el formato antes de empezar. Fijar versiones únicamente para dependencias directas con compatibilidad comprobada; evitar que una versión fija de un driver o SDK se convierta en requisito para toda instalación.
3. Corregir la resolución de rutas del hook para que funcione en distintos checkouts y sistemas operativos. Las rutas de proyectos protegidos externos deben configurarse explícitamente, no inferirse de una máquina de desarrollo concreta. El hook es un control de seguridad: el cambio pide confirmación explícita, no puede debilitar el bloqueo, y se acompaña de pruebas que demuestren que sigue bloqueando las rutas protegidas.
4. Hacer que `tests/baseline.py check` maneje la ausencia de `runs/` y de líneas base sin lanzar excepciones inesperadas.

**Salida P0:** pruebas unitarias puras importan y corren sin credenciales Oracle; pruebas que requieren dependencias externas se identifican y omiten con explicación o corren en un job separado. Los fallos no se silencian. Criterio medible: `python -m unittest discover -s tests -p "test_*.py"` termina sin errores de importación en un entorno sin `oracledb` ni credenciales, y las pruebas del hook pasan desde dos ubicaciones distintas del checkout.

### P1-A. Extender verificaciones estáticas sobre defectos observados

1. **Firmas externas:** comparar llamadas con la aridad y, cuando el diccionario lo permita, nombres/modos/tipos de parámetros. Emitir “no verificable” cuando falte firma; cubrir funciones, sobrecargas y paquetes remotos con fixtures.
2. **Tamaños:** añadir detección para `FETCH ... INTO` y cursores explícitos. Después abordar asignaciones entre variables/campos y expresiones. No generalizar una conclusión si el analizador léxico no puede resolver el tipo del destino.
3. **Constantes:** detectar literales de texto que excedan el tamaño declarado en las formas sintácticas soportadas; usar pruebas para comillas escapadas, BYTE/CHAR y concatenación. Documentar expresiones aún no evaluadas.
4. **Semillas de contexto:** en `locate`, registrar qué semillas hicieron match. Si no hay coincidencias relevantes, detener antes de invocar agentes o pedir configuración; incluir bloques y triggers detectados para orientar la corrección.
5. **Ediciones manuales:** mantener el guardado actual que evita pisar cambios; exponer en el reporte el diff y si la edición requiere llevarse al diseño.

**Salida P1-A:** cada defecto observado tiene un fixture de regresión que falla sin la mejora y pasa con ella; los límites no soportados se informan en el reporte como “no verificable”, no como aprobado.

### P1-B. Robustecer `TABLERO.html` (resiliencia y caché)

1. Permitir `--fase tablero` sin `--forma`, `--alcance` ni `--paquete`; manejar `runs/` inexistente o vacío con un tablero válido y mensaje claro.
2. Aislar errores por corrida. Un JSON inválido debe producir una tarjeta de estado de lectura fallida y permitir que el resto del tablero se genere.
3. Añadir caché incremental con huellas de los insumos reales por corrida. Incluir en la clave las entradas de documentos, preguntas, objetos, métricas y recursos incrustados; invalidarla cuando cambie cualquier entrada. No reutilizar payload comprimido si sus dependencias no coinciden.

**Salida P1-B:** tablero generable sin corrida seleccionada, tolerante a una corrida dañada y con caché que se invalida al cambiar cualquier insumo. Se mide el tiempo en un conjunto representativo antes y después de la caché, partiendo de la línea base; no se fija un objetivo como `<1 s` sin esa medición.

## 3. Vistas nuevas del tablero y certificación

### P2-A. Vistas nuevas del tablero

Dependen de que P1-B esté estable, porque reutilizan el aislamiento por corrida y la caché. Cada vista debe distinguir evidencia ausente, vieja y vigente.

1. Mostrar la compilación desde `compilacion.json`, diferenciando `VALID`, `INVALID`, no ejecutada y obsoleta; incluir fecha y ambiente disponibles, sin exponer credenciales.
2. Mostrar resultados ejecutados frente a casos definidos y habilitados: OK, fallos, no ejecutados y deshabilitados. La cobertura debe poder desglosarse por regla y operación.
3. Mostrar estado de tamaños y cantidad de destinos revisados, corregidos y pendientes. Explicar el límite actual del análisis (alimentado por P1-A).
4. Mostrar duración por fase y métricas del runner que ya estén disponibles. Añadir invocaciones, reintentos y fallos solo si existe una fuente auditable; no presentar “costo” si no se mide.
5. Indicar por qué un documento no se incrustó (no existe o supera el límite) y mostrar su ruta relativa dentro de la corrida. El HTML abierto desde disco no puede abrir arbitrariamente rutas del sistema; ofrecer descarga local incluida o una instrucción copiable.
6. Mostrar si el `.pkb` difiere de la salida generada según `generate_guard`, y enlazar el diff/revisión correspondiente.
7. Permitir importar el JSON de respuestas exportado, con validación de esquema y una vista previa antes de reemplazar respuestas locales.

**Salida P2-A:** cada vista tiene prueba con fixtures de evidencia ausente, vieja y vigente.

### P2-B. Fase `certificar`

**Prerrequisito:** el equipo acuerda por escrito la política de controles obligatorios (qué estados bloquean la entrega y qué excepciones se admiten). Sin esa decisión no se codifica el veredicto. Depende también de que existan `pruebas_ejecutadas.json` y estados de obsolescencia fiables.

Crear `certificado.json` como resumen determinista de evidencia, con hashes SHA-256, fecha UTC, versión de la fábrica y procedencia de resultados. Por artefacto, distinguir `aprobado`, `fallido`, `no ejecutado`, `obsoleto` y `no verificable`.

Controles mínimos a enlazar:

- `rules.json` y vigencia de Gate 1.
- `design.json`, vigencia de Gate 2 y resultado de `design_check`.
- `.pks`/`.pkb`, hallazgos de `verify`, tamaños y estado de ediciones manuales.
- `compilacion.json`, incluyendo ambiente y fecha; la compilación debe corresponder a los hashes certificados.
- `casos_prueba.json` y `pruebas_ejecutadas.json`, con cobertura definida, ejecutada, aprobada, fallida y deshabilitada.

La fase debe detectar resultados obsoletos cuando cambien código, diseño, casos o configuración relevante. No generar “90 % confiable” a partir de una suma arbitraria. El veredicto para entrega debe ser una política explícita de controles obligatorios acordada por el equipo, acompañada por sus excepciones y evidencia.

## 4. Estrategia recomendada de pruebas

La suite se organiza en niveles. Las pruebas de cada nivel deben poder correr de forma independiente y declarar sus dependencias.

### Nivel 1 — Unitarias, deterministas y sin servicios

- Ejecutar `python -m unittest discover -s tests -p "test_*.py"` en un entorno limpio sin credenciales ni Oracle.
- Mantener en este nivel validadores, caché, gates, generación de documentos, parsers, esquemas, clasificación, hook y lógica de tablero.
- Usar fixtures pequeños versionados; probar JSON ausente, malformado y parcial, y rutas distintas al checkout del autor.
- No hacer llamadas reales a LLM, Oracle, Google Sheets ni red.
- Separar dependencias opcionales: si un módulo solo necesita un cliente para una ruta concreta, importar el cliente en esa ruta.

### Nivel 2 — Regresión del repositorio

- `python tests/baseline.py check` en un checkout con las corridas aprobadas disponibles. Las líneas base comparan capacidad de análisis; no prueban que el resultado de negocio sea correcto.
- `python tests/docs_check.py check` en un job con artefactos y fechas controlados. Mantener otro modo para repositorios sin `runs/`.
- Verificar que los cambios en prompts y analizadores no pierdan reglas, referencias de diseño ni procedimientos sin una revisión explícita.
- Los cambios deliberados de diseño requieren actualizar baseline después de aprobación humana; nunca actualizarla automáticamente para ocultar una regresión.

### Nivel 3 — Integración Oracle de solo lectura

- Job manual o entorno protegido con credenciales de mínimo privilegio. No incluir secretos en logs ni en artefactos.
- Comprobar conexión, consulta de diccionario, compilación/verificación según permisos y escenarios de consulta aprobados.
- Guardar host/servicio lógico, versión, fecha y resultado, nunca contraseña. No confundir disponibilidad de conexión con validez funcional.
- Validar expresamente que el flujo de consulta hace `ROLLBACK` y no invoca operaciones con efectos laterales.

### Nivel 4 — Escritura en sandbox aislado

- No habilitar pruebas de escritura en desarrollo compartido basándose solo en `P_CONFIRMAR => FALSE` y `ROLLBACK`.
- Preparar esquema o base aislada, datos sintéticos/anonimizados y restauración repetible. Desactivar o controlar integraciones externas cuando sea posible.
- Inventariar `COMMIT`, transacciones autónomas, triggers, DB links, secuencias, colas, correo y llamadas externas. Un rollback local no revierte necesariamente todos esos efectos.
- Habilitar por operación solo cuando la bandera de confirmación y todas sus dependencias respeten el modo de prueba; probar tanto la ruta de éxito como errores y efectos observables.
- Verificar estado antes/después de las tablas relevantes, códigos de salida, excepciones y limpieza del sandbox. Registrar las operaciones que no pueden probarse de manera segura.

### Nivel 5 — Equivalencia funcional (golden/shadow)

- Seleccionar casos por funcionalidad con negocio y responsables de Forms; incluir caminos felices, límites y rechazos importantes.
- Ejecutar paquete de referencia y paquete generado contra estados iniciales equivalentes y datos controlados. Comparar códigos, mensajes y cambios normalizados en tablas afectadas.
- Controlar fechas, usuario, secuencias, triggers, datos remotos y otros factores no deterministas. Excluir o normalizar campos volátiles con reglas revisadas.
- Reportar denominador, casos comparables, diferencias y exclusiones. Solo después de acumular una muestra representativa se podrá establecer una meta porcentual de equivalencia.

### Nivel 6 — Evaluación de agentes y CI

- Usar corridas aprobadas como conjunto de evaluación versionado, anonimizado cuando corresponda. Asegurar que la licencia y confidencialidad permitan incorporarlas.
- Medir recall de reglas, estabilidad de clasificación, errores de esquema, hallazgos nuevos y variación entre ejecuciones. Separar cambios esperados de regresiones.
- En cada commit: pruebas unitarias y validaciones estáticas sin secretos. En cambios de prompts: evaluación de regresión. Oracle y publicación de Sheets van en jobs manuales/aprobados, no en cada commit.
- Añadir `ruff` u otro linter primero en modo informativo, corregir hallazgos y fijar versión/configuración antes de hacerlo bloqueante. Añadir `mypy` solo con alcance y anotaciones compatibles.

## 5. Otras mejoras de mediano plazo

### Pruebas de operaciones mutantes

La generación de casos por regla es útil como inventario, pero que un caso exista o esté habilitado no significa que haya sido ejecutado. Empezar con una o dos operaciones de bajo riesgo en el sandbox. Revisar compatibilidad de API antes de exigir `P_CONFIRMAR` a todo procedimiento público; conservar comportamiento por defecto y documentar operaciones externas que no admitan rollback seguro.

### Parser PL/SQL

No reemplazar todos los analizadores regex de una vez. Hacer una prueba de concepto sobre defectos reproducibles (firmas, `FETCH INTO`, bloques anidados, SQL dinámico), comparar contra fixtures y código real revisado, y medir falsos positivos/negativos, mantenimiento y compatibilidad con Oracle. Adoptar parser por interfaz solo si mejora de forma demostrable la cobertura sin degradar controles existentes.

### Diccionario directo de Oracle

Evaluar consulta directa de solo lectura como alternativa al flujo MCP. Definir permisos mínimos, fuente autoritativa, alcance de esquemas, timeout, paginación, auditoría e invalidación de caché. El caché por esquema debe registrar versión/fecha de extracción y permitir refresco explícito; no reutilizar silenciosamente metadatos vencidos.

### Clasificación por lotes

Revisar con negocio las reglas que cambiaron de clasificación antes de recomendar el modo por lotes como predeterminado. Medir tiempo, reproducibilidad y reglas perdidas en más de una corrida representativa; mantener comparación reproducible contra clasificación individual.

## 6. Hoja de ruta

Los dueños y estimaciones están por asignar: el equipo los completa al aceptar el plan. Los niveles 4 y 5 dependen de infraestructura (sandbox) y de negocio (casos golden) fuera del repositorio.

| Prioridad | Entregable | Dueño | Esfuerzo | Criterio de salida |
|---|---|---|---|---|
| **Previo** | Línea base medida (pruebas, baseline, docs_check, tiempo del tablero) | _por asignar_ | _por estimar_ | Anexo A completo con entorno y salidas |
| **P0** | Imports opcionales, dependencias separadas, hook configurable y baseline sin `runs/` | _por asignar_ | _por estimar_ | Suite unitaria sin servicios ni `oracledb`; errores externos claros; pruebas de hook pasan en dos ubicaciones del checkout; controles de seguridad intactos |
| **P1-A** | Pruebas de regresión para firmas, `FETCH INTO`, constantes y semillas | _por asignar_ | _por estimar_ | Cada defecto observado queda cubierto por un fixture; límites no soportados se informan |
| **P1-B** | Tablero sin parámetros de corrida, resiliente y con caché medida | _por asignar_ | _por estimar_ | Funciona con `runs/` ausente/vacío, una corrida corrupta y varias válidas; tiempo medido frente a la línea base |
| **P2-A** | Vistas nuevas del tablero (compilación, pruebas, tamaños, métricas, diff, importar respuestas) | _por asignar_ | _por estimar_ | Evidencia ausente, vieja y vigente distinguibles, con pruebas |
| **P2-B** | Certificación de evidencia ligada a hashes | _por asignar_ | _por estimar_ | Política de controles obligatorios aprobada; cambios en entradas invalidan resultados; sin score no validado |
| **P2** | Integración Oracle de solo lectura y caché de diccionario | _por asignar_ | _por estimar_ | Job aislado con permisos mínimos, trazabilidad y refresco explícito |
| **P3** | Piloto de escritura en sandbox | _por asignar_ | _por estimar_ | Operaciones seleccionadas verifican estado y rollback/limpieza; efectos externos controlados o excluidos |
| **P3** | Golden tests Forms vs paquete | _por asignar_ | _por estimar_ | Casos acordados, reproducibles y comparables; diferencias clasificadas por negocio |
| **P3** | Piloto de parser PL/SQL y evaluación continua de prompts | _por asignar_ | _por estimar_ | Mejora medida frente al analizador actual; regresiones bloqueantes con conjunto aprobado |

## 7. Comandos de referencia

```powershell
python -m unittest discover -s tests -p "test_*.py"
python tests/baseline.py check
python tests/docs_check.py check
```

El baseline y `docs_check` deben ejecutarse con las corridas locales disponibles para una revisión completa. Registrar entorno y resultados; no tratar una ejecución sin Oracle como validación de compilación o de comportamiento de base de datos.

## Anexo A. Línea base medida

Medida en esta máquina, sin `runs/` y sin `oracledb` instalado. Python 3.13.2 (Windows). No hay `ruff` ni `mypy`; sí `pytest` 9.1.1.

| Comando | Resultado |
|---|---|
| `python -m unittest discover -s tests -p "test_*.py"` | 252 pruebas en 3,4 s: 2 fallos, 4 errores, 1 omitida |
| `python tests/baseline.py check` | Excepción `FileNotFoundError` porque no existe `runs/` |
| `python tests/docs_check.py check` | 2 problemas: cifras de `ESTADO.md` desactualizadas y `CHANGELOG.md` más viejo que `factory/`/`orchestrator.py` |

Causas identificadas:

- Errores de importación (visible en `test_scenario`): `factory.compile_phase` hace `import oracledb` en el nivel superior y el módulo no está instalado. Los otros errores de importación no se listaron completos en esta salida; revisar al empezar P0.
- Fallos de `test_hook_proteger_codigo_ajeno`: `test_given_registered_package_when_writing_then_allowed` devuelve `deny` en lugar de `allow`, y `test_given_security_controls_when_writing_then_asks` devuelve `allow` en lugar de `ask` para `.kiro\hooks\proteger_codigo_ajeno.py`. Coincide con las raíces `C:\Proyectos\...` fijas del hook.
- Avisos `[generate] sin db_tamanos.json` durante las pruebas: ruido esperado en el entorno de prueba, no un fallo.

Pendiente: tiempo de generación de `TABLERO.html` (no hay corridas con qué medirlo).
