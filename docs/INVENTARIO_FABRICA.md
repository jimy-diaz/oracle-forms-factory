# Inventario de la fábrica

> Generado por `python -X utf8 tools/inventario_fabrica.py`. No se edita a mano: la prueba `tests/test_inventario_fabrica.py` falla si queda desactualizado.

Fases: 26 · Agentes: 9 · Skills: 15 · Steering: 5 · Hooks: 1 · Scripts en tools/: 53 (10 con prueba, 25 con una corrida o paquete escrito en el código).

## Fases (`python orchestrator.py --fase <fase>`)

Agente vacío = fase determinista (solo código). "Base" = se conecta a Oracle.

| Fase | Tipo | Función | Agentes | Base | Qué hace |
|---|---|---|---|---|---|
| `locate` | secuencia | `context_builder.run_locate` | - | no | Ejecuta la fase 0: indexa la forma y escribe el paquete de contexto. |
| `extract` | secuencia | `phases.run_extract` | factory-extract, factory-extract-func, factory-extract-req | no | Fase 1: extrae reglas de la forma y, si hay requerimiento, de él; deja la unión en rules_raw.json. |
| `classify` | secuencia | `phases.run_classify` | factory-classify | no | Fase 2: el agente consolida y clasifica; el código genera rules.md. |
| `recall` | secuencia | `recall_check.run_recall` | - | no | Ejecuta la comparación y escribe recall.md en la carpeta de la corrida. |
| `design` | suelta | `design_phase.run_design` | factory-design, factory-design-func | no | Fase 3: diseña el paquete. |
| `generate` | suelta | `generate_phase.run_generate` | factory-generate | no | Fase 4: genera .pks y .pkb. |
| `verify` | suelta | `verify_phase.run_verify` | - | no | Fase 5: verifica trazabilidad, estructura y estilo y escribe report.md. |
| `sondeo` | suelta | `db_probe.run_probe_export` | - | no | Fase sondeo: escribe probes.json con la consulta combinada y el hash del cuerpo. |
| `documentar` | suelta | `document_phase.run_document` | - | no | Escribe DOCUMENTACION.md en la carpeta de la corrida. |
| `diccionario` | suelta | `db_dictionary.run_dictionary` | - | no | Fase diccionario: escribe las consultas; si ya están los resultados, arma db_dictionary.json. |
| `inventario` | suelta | `inventory_phase.run_inventory` | - | no | Escribe INVENTARIO_TABLAS_TRIGGERS.md, OPERACIONES_BD.md e inventario.json en la carpeta de la corrida. |
| `reglas` | suelta | `rules_doc.run_rules_doc` | - | no | Escribe REGLAS_CONSOLIDADAS.md (resumen) y DETALLE_REGLAS.md (fichas) con las reglas clasificadas de la corrida. |
| `objetos_bd` | suelta | `objects_phase.run_objetos_bd` | - | no | Escribe objetos_bd.json, OBJETOS_BD.md, y los archivos de pendientes y consultas de la corrida. |
| `objetos_resumen` | suelta | `objects_summary_phase.run_objetos_resumen` | factory-objects | no | Genera el resumen funcional de los objetos de objetos_bd.json y vuelve a escribir OBJETOS_BD.md con él. |
| `titulos` | suelta | `titles_phase.run_titulos` | factory-titles | no | Escribe `reglas_titulos.json` y vuelve a generar los documentos de reglas y de objetos con esos títulos. |
| `preguntas` | suelta | `questions_registry.run_questions` | - | no | Fase preguntas: escribe preguntas_negocio.json y PREGUNTAS_NEGOCIO.md en la carpeta de la corrida. |
| `pruebas` | suelta | `test_cases.run_tests_phase` | - | no | Fase pruebas: escribe casos_prueba.json, CASOS_PRUEBA.md y el esqueleto utPLSQL en output/pruebas/. |
| `ejecutar_pruebas` | suelta | `test_scenario.run_scenario_phase` | - | sí | Fase ejecutar_pruebas: corre en dev los casos habilitados por el escenario y compara el código esperado. |
| `compilar` | suelta | `compile_phase.run_compile` | - | sí | Fase compilar: verifica o crea el paquete generado y escribe compilacion.json. |
| `tamanos` | suelta | `field_sizes.run_sizes` | - | sí | Fase tamanos: lee tipo y longitud de las columnas de las tablas del diccionario y escribe db_tamanos.json. |
| `trazabilidad` | suelta | `traceability_phase.run_traceability` | - | no | Fase trazabilidad: escribe trazabilidad.json y TRAZABILIDAD.md en la corrida. |
| `tablero` | suelta | `dashboard_phase.run_dashboard` | - | no | Fase tablero con los parámetros de una corrida; solo se usa para ubicar la carpeta `runs/`. |
| `resumen` | suelta | `dashboard_phase.run_summary` | - | no | Fase resumen: escribe RESUMEN_CORRIDA.md (y PREGUNTAS_NEGOCIO.md) de la corrida. |
| `hojas` | suelta | `sheets_export.run_sheets_export` | - | no | Fase hojas: escribe el .xlsx con las pestañas Resumen y Completo. |
| `aprobar` | gate | `gates.approve_gate` | - | no | Aprobación humana de gate1, atada al hash del artefacto. |
| `aprobar-diseno` | gate | `gates.approve_gate` | - | no | Aprobación humana de gate2, atada al hash del artefacto. |

## Agentes de Kiro (`.kiro/agents/`)

Se invocan con `kiro-cli chat --no-interactive --agent <nombre>` desde `factory/agent_runner.py`. No se comunican entre sí: cada uno lee y escribe archivos de `runs/<corrida>/` y Python valida la salida antes de la fase siguiente.

| Agente | Prompt | Líneas | Herramientas | Hooks | Descripción |
|---|---|---|---|---|---|
| `factory-classify` | `agents/classify.md` | 56 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase 2 de la fábrica: consolida y clasifica las reglas extraídas. |
| `factory-design-func` | `agents/design_funcionalidades.md` | 83 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase 3 de la fábrica (perfil funcionalidades): diseña el paquete PL/SQL a partir del catálogo de reglas aprobado. |
| `factory-design` | `agents/design.md` | 66 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase 3 de la fábrica: diseña el paquete PL/SQL a partir del catálogo de reglas aprobado. |
| `factory-extract-func` | `agents/extract_func.md` | 85 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase 1 de la fábrica (perfil funcionalidades): extrae reglas de negocio de un grupo de funcionalidades de una forma Oracle Forms. |
| `factory-extract-req` | `agents/extract_req.md` | 72 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase 1b de la fábrica: extrae reglas de negocio de un requerimiento (documento de especificación). |
| `factory-extract` | `agents/extract.md` | 92 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase 1 de la fábrica: extrae reglas de negocio de una forma Oracle Forms. |
| `factory-generate` | `agents/generate.md` | 54 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase 4 de la fábrica: genera el código PL/SQL del paquete a partir del diseño aprobado. |
| `factory-objects` | `agents/objects.md` | 56 | glob, grep, read, write | PreToolUse:proteger-codigo-ajeno | Fase objetos_resumen de la fábrica: explica en lenguaje de negocio qué hacen los triggers y rutinas de la base de datos que la forma dispara o invoca. |
| `factory-titles` | `agents/titles.md` | 32 | read, write | PreToolUse:proteger-codigo-ajeno | Fase titulos de la fábrica: escribe títulos cortos en lenguaje de negocio para las reglas, las reglas implícitas y los objetos de base de datos. |

## Skills (`.kiro/skills/`)

Las usa una persona en una sesión interactiva de Kiro; los agentes de la fábrica no las necesitan para su fase.

| Skill | Para qué | Disparadores |
|---|---|---|
| `estilo-bolivar-html` | Aplica el estilo corporativo Grupo Bolívar (sistema de diseño sb-ui, el mismo de td-libertador-consulta-frontend-sai) a HTML de un solo archivo, como tableros, reportes y páginas de resultados que genera la fábrica. | estilo bolivar, estilo corporativo, sb-ui, grupo bolivar, tablero html, reporte html, tema corporativo |
| `factory-adapter-wrapper` | Diseña la capa escalar que permite consumir con el adapter SAI (comunes-adapter-sai-ms, ejecutor genérico de procedimientos) los paquetes que genera la fábrica Oracle Forms a PL/SQL, cuyas operaciones usan RECORD, colecciones, BOOLEAN y DATE. | adapter, comunes-adapter-sai-ms, postman, colección postman, envoltorio escalar, PRC_*_API, ejecutor genérico, consumir procedimiento |
| `factory-barrido-casos` | Completa de forma masiva los casos de prueba de un paquete de la fábrica Oracle Forms a PL/SQL que están como plantilla, para que pasen a "Ejecutado" en la guía QA. | completar la suite, casos de prueba masivos, automatizar casos, barrido, plantilla, con datos y ejecutada, barrer_consulta, armar_escenario_consulta, cobertura de pruebas |
| `factory-campana-commit` | Prepara, ensaya y verifica una campaña de pruebas con COMMIT en desarrollo para un paquete de la fábrica Oracle Forms a PL/SQL, con al menos 10 casos de al menos 3 ramas y cadenas alta, borrar concepto y anular sobre el mismo siniestro. | campaña, campana, newman, commit controlado, pruebas con commit, colección postman masiva, 10 datos, ensayo contra commit, invariantes, buscar bugs |
| `factory-decisiones-catalogo` | Aplica las decisiones de la persona aprobadora que cambian qué se espera de un caso del catálogo de pruebas de un paquete de la fábrica Oracle Forms a PL/SQL, sin tocar design.json ni los gates. |  |
| `factory-exito-controlado` | Prepara y ejecuta el caso de éxito controlado de un paquete de la fábrica Oracle Forms a PL/SQL en desarrollo (alta, cambio y anulación que sí escriben). | caso de exito, exito controlado, ensayo con rollback, candidatos, trazabilidad de tablas, alta real, p_confirmar S, sesion observadora, bitacora autonoma, limpieza DBA |
| `factory-gate-review` | Prepara la revisión de un gate de la fábrica Oracle Forms a PL/SQL (Gate 1, catálogo de reglas; Gate 2, diseño del paquete). | revisar gate, gate 1, gate 2, aprobar reglas, aprobar diseño, guía del aprobador, decisiones del aprobador, preparar revisión |
| `factory-guia-pruebas-pdf` | Redacta y genera el PDF "Guía de pruebas QA" de una forma de la fábrica Oracle Forms a PL/SQL (IRGSTROSNSTROS = registro + liquidación), con el estilo corporativo Bolívar. | PDF de pruebas, guía de pruebas QA, documentación QA, cómo probar los paquetes, GUIA_PRUEBAS_QA, generar_pdf_pruebas_qa |
| `factory-guia-qa` | Genera, revisa en local y publica la guía QA de la fábrica Oracle Forms a PL/SQL (tools/generar_guia_qa.py). | guía QA, guia_qa, GUIA_QA, guias_qa, avance de la forma, actualizar datos de prueba, Apps Script, bloques PL/SQL de ejemplo, tablero QA, compartir con QA, generar_guia_qa, http.server |
| `factory-referencia-calculo` | Da un resultado esperado independiente a los casos de cálculo (periodos, fechas, valores mensuales, recortes, desfases) de un paquete de la fábrica Oracle Forms a PL/SQL, tomando como referencia lo que la forma original calculó. | casos de calculo, resultado esperado, referencia historica, datos historicos, comparar con la forma, metodo B, periodos, recortes, valores mensuales, desfase, referencia_historica |
| `factory-rule-tests` | Arma y ejecuta pruebas por regla de un paquete generado por la fábrica Oracle Forms a PL/SQL, desde Python y contra desarrollo, sin utPLSQL. | pruebas por regla, ejecutar_pruebas, escenario_pruebas, casos de prueba, pruebas_ejecutadas, PRUEBAS_EJECUTADAS, utPLSQL, probar reglas, test del paquete |
| `factory-run-doctor` | Diagnostica una corrida de la fábrica Oracle Forms a PL/SQL que falló, está lenta o parece desactualizada. | corrida falló, fase en error, fábrica lenta, gate no vigente, diagnosticar corrida, run doctor, agente excedió, sesión vencida |
| `factory-semillas-dba` | Diseña, comprueba y aprovecha semillas de datos de prueba que ejecuta una persona con rol de DBA en DEV para un paquete de la fábrica Oracle Forms a PL/SQL, cuando un caso no tiene dato en DEV (sin_dato). |  |
| `oracle-dictionary-runner` | Ejecuta los pasos manuales de diccionario de la fábrica Oracle Forms a PL/SQL (pasos 2 a 4 de la receta del README). | diccionario, db_dictionary, diccionario_consultas, diccionario_resultados, tablas pendientes, columnas de la base, objetos_bd_pendientes |
| `sai-negocio-contexto` | Explica el negocio de SAI (Sistema de Arrendamiento e Indemnizaciones, El Libertador y Seguros Bolívar) a quien no lo conoce: qué es el seguro de arrendamiento, el ciclo de vida de una solicitud, qué es un amparo, un concepto y un siniestro, qué dispara el flujo de registro de siniestros y qué hace cada procedimiento de PKG_RGSTRO_SNSTROS. | negocio, qué hace la compañía, amparo, siniestro, ciclo de vida, glosario, El Libertador, seguro de arrendamiento, onboarding, explicar el negocio |

## Steering (`.kiro/steering/`)

| Archivo | Inclusión | Para qué |
|---|---|---|
| `alcance-oracle.md` | always |  |
| `compilacion-solo-objetos-nuevos.md` | always | Regla de seguridad para escribir en la base Oracle de desarrollo desde oracle-forms-factory. |
| `documentacion-al-dia.md` | always | Mantiene al día la documentación de oracle-forms-factory. |
| `guia-qa-forma.md` | always |  |
| `modificar-solo-lo-que-se-compila.md` | always | Limita qué paquetes PL/SQL puede modificar el agente en oracle-forms-factory. |

## Hooks registrados (`.kiro/hooks/*.json` y campo `hooks` de cada agente)

| Archivo | Hook | Disparador | Matcher | Comando |
|---|---|---|---|---|
| `proteger-codigo-ajeno.json` | proteger-codigo-ajeno | PreToolUse | (todas) | `python -X utf8 "c:/Proyectos/Bolivar-SAI-apis/PoC_Factory/.kiro/hooks/proteger_codigo_ajeno.py"` |

## Herramientas (`tools/`)

"Corrida fija" = el script nombra una corrida o un paquete concreto: candidato a recibirlo por argumento o a archivarse.

| Script | Argumentos | Base | Prueba | Corrida fija | Uso |
|---|---|---|---|---|---|
| `ab_brief.py` | no | no | no | - | Prueba A/B del recorte de briefs: genera una sección en una copia de la corrida y la evalúa sin tocar la corrida real. |
| `ab_comparar.py` | no | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS | Compara por procedimiento las variantes de la prueba A/B de briefs (A = sección existente, A2 = brief completo de nuevo, B = brief compacto). |
| `ab_ver_procedimiento.py` | no | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS | Muestra un procedimiento en las tres variantes A/B y las reglas que el diseño le asigna (revisión manual). |
| `agregar_casos_escenario.py` | sí | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS | Agrega un lote de casos (JSON) a escenario_pruebas.json de una corrida, con copia previa y sin duplicar. |
| `aplicar_reemplazos.py` | sí | no | no | - | Aplica reemplazos exactos a varios archivos de una corrida (correcciones aprobadas DA-xx). |
| `armar_comportamiento_consulta.py` | sí | no | sí | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS | Arma casos de comportamiento (resultado 0) de PRC_CONSULTAR_SOLICITUD con un valor esperado que sale de un SELECT. |
| `armar_escenario_consulta.py` | sí | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS | Arma casos de escenario_pruebas.json para PRC_CONSULTAR_SOLICITUD a partir del barrido (`barrido_consulta.jsonl`). |
| `barrer_consulta.py` | sí | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS, PKG_RGSTRO_SNSTROS | Barrido de PRC_CONSULTAR_SOLICITUD en desarrollo para encontrar datos de prueba por código de resultado. |
| `buscar_escenario.py` | no | no | no | - | Busca en desarrollo una entrada que dé el resultado esperado en una operación de solo lectura. |
| `cache_generate_estado.py` | no | no | no | - | Dice qué pasos de `generate` (spec y sec_N) y `design` reutilizarían la caché y cuáles llamarían al agente. |
| `campana.py` | sí | sí | sí | - | Campaña de pruebas con COMMIT en desarrollo: ensayo con ROLLBACK, colección newman y verificación contra la base. |
| `campana_cambiar_seguro.py` | sí | sí | no | IRGSTROSNSTROS__PKG_LQDCN_SNSTROS | Campana con COMMIT de PRC_CAMBIAR_SEGURO de PKG_LQDCN_SNSTROS en desarrollo, sobre siniestros propios de prueba. |
| `clasificar_complejidad.py` | sí | no | no | - | Clasifica los casos en plantilla de un paquete por complejidad de ejecución (de menor a mayor). |
| `clasificar_no_ejecutables.py` | sí | no | sí | PKG_LQDCN_SNSTROS, PKG_RGSTRO_SNSTROS | Clasifica los casos en plantilla de una corrida y escribe `motivos_no_ejecutables.json`. |
| `clasificar_olas.py` | sí | no | no | PKG_LQDCN_SNSTROS, PKG_RGSTRO_SNSTROS | Reparte los casos en plantilla de la forma en olas de esfuerzo (de menor a mayor). |
| `cobertura_reglas_alta.py` | no | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS | Cobertura de reglas de PKG_RGSTRO_SNSTROS: que reglas alcanza el alta y cuales tienen caso de prueba. |
| `comparar_fuente_bd.py` | no | no | no | - | Compara el cuerpo de un paquete en la base con una copia en disco (solo lectura), y la copia con otra. |
| `consistencia_consulta_rgstro.py` | sí | no | no | - | Prueba de consistencia sin riesgo de la consulta de PKG_RGSTRO_SNSTROS (opción 3). |
| `dependencias_forma.py` | no | no | no | - | Dependencias de una forma Oracle Forms con otras formas y con el proceso de novedades (sin LLM, solo lectura). |
| `diagnostico_manuales.py` | no | no | no | ORGSNVDDES__PKG_NVDDES_AMPRS, PKG_NVDDES_AMPRS | Diagnóstico puntual: qué dice el diseño de AMPRS sobre CLIENTE_RESTRINGIDO y AMPROS_SNSTROS, y qué detecta verify sobre el cuerpo original generado (ensamblado de output/parts) frente al cuerpo corregido a mano. |
| `ejecutar_bloque_traza.py` | sí | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS | Ejecuta un bloque de PRUEBAS_SQL_TRAZA.sql contra DEV y muestra la salida de DBMS_OUTPUT. |
| `ejecutar_consultas_sql.py` | sí | no | no | - | Ejecuta un archivo de consultas de SOLO LECTURA contra desarrollo y muestra o guarda los resultados. |
| `ensayar_liquidacion.py` | sí | no | no | IRGSTROSNSTROS__PKG_LQDCN_SNSTROS, PKG_LQDCN_SNSTROS | Ensayo con ROLLBACK de operaciones de PKG_LQDCN_SNSTROS que esperan exito (solo desarrollo). |
| `ensayar_operacion_api.py` | sí | no | no | - | Ensaya con ROLLBACK una operación de la API delgada sobre un siniestro existente (solo desarrollo). |
| `estado_cambio_seguro.py` | sí | no | no | - | Foto de solo lectura de un siniestro propio antes y despues de un caso de cambiar seguro (oraculo de las reglas). |
| `generar_guia_qa.py` | sí | no | sí | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS, PKG_LQDCN_SNSTROS | Genera la guia QA de una corrida: un HTML autonomo y los archivos para publicarla en Google Apps Script. |
| `generar_pdf_pruebas_qa.py` | sí | no | sí | - | Genera el PDF "Guía de pruebas QA" de una forma, con el estilo corporativo Bolívar. |
| `generar_postman_api.py` | sí | no | sí | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS, PKG_NVDDES_SLCTDES | Genera la coleccion de Postman de `PKG_RGSTRO_SNSTROS_API` (capa escalar para el adapter SAI) a partir de las pruebas. |
| `instrumentar_traza.py` | sí | no | no | PKG_LQDCN_SNSTROS, PKG_RGSTRO_SNSTROS | Instrumenta el cuerpo de un paquete de la fabrica con trazas DBMS_OUTPUT para depurar reglas en DEV. |
| `inventario_fabrica.py` | sí | sí | sí | PKG_LQDCN_SNSTROS, PKG_RGSTRO_SNSTROS | Inventario de la fábrica: fases, agentes de Kiro, skills, steering, hooks y herramientas de tools/. |
| `leer_rutina_bd.py` | no | no | no | - | Lee de ALL_SOURCE (solo lectura) el codigo de una rutina dentro de un paquete de la base. |
| `marcar_no_aplica_api.py` | sí | no | no | - | Marca como "No aplica a la API" los casos en plantilla que no tienen un resultado observable en la API por diseño. |
| `medir_alta_vigente.py` | sí | no | no | - | Mide, con ROLLBACK, lo que escribe el alta de una solicitud con riesgo vigente y lo compara con el oráculo de cada regla. |
| `medir_briefs.py` | no | no | no | - | Compara, sin escribir nada ni llamar agentes, el código de la forma en los briefs de sección completos y compactos. |
| `medir_logica.py` | no | no | no | - | Mide cuánta lógica tiene cada procedimiento de un .pkb, sin comentarios ni líneas vacías. |
| `medir_modificar_desfase.py` | sí | no | no | - | Mide con ROLLBACK la modificación de los días de desfase de un siniestro propio con riesgo vigente (solo desarrollo). |
| `perfilar_consulta.py` | sí | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS, PKG_RGSTRO_SNSTROS | Perfila la salida de PRC_CONSULTAR_SOLICITUD para solicitudes que ya dieron código 0 en el barrido. |
| `probar_ajuste_tamanos.py` | no | no | no | - | Ensaya, sin escribir nada, el ajuste de tamaños que hace `generate` sobre las partes ya generadas de cada corrida. |
| `probar_altas_lote.py` | sí | no | no | - | Ensayo en lote de altas de PKG_RGSTRO_SNSTROS_API (solo desarrollo, siempre con ROLLBACK). |
| `probar_api_delgada.py` | sí | sí | sí | PKG_RGSTRO_SNSTROS | Prueba en desarrollo la capa delgada `PKG_RGSTRO_SNSTROS_API` con los mismos casos de las pruebas por regla. |
| `probar_borrador_api_lqdcn.py` | no | no | no | IRGSTROSNSTROS__PKG_LQDCN_SNSTROS, PKG_LQDCN_SNSTROS | Prueba el borrador de PKG_LQDCN_SNSTROS_API sin crearlo en la base (solo desarrollo, con ROLLBACK). |
| `probar_consulta.py` | no | no | no | - | Prueba de solo lectura de PRC_CONSULTAR_SOLICITUD sobre solicitudes reales de desarrollo. |
| `probar_consulta_rgstro.py` | no | no | no | PKG_RGSTRO_SNSTROS | Prueba de solo lectura de PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD sobre solicitudes reales de desarrollo. |
| `referencia_historica.py` | sí | no | sí | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS, PKG_RGSTRO_SNSTROS | Referencia histórica para los casos de cálculo de PKG_RGSTRO_SNSTROS: lo que la forma guardó contra lo que calcula el paquete. |
| `resumen_tamanos.py` | no | no | no | - | Imprime, por corrida, el control "Tamaño de campos" del último report.md y cuántos avisos numéricos tiene. |
| `sembrar_salida_agente.py` | sí | no | no | - | Siembra output/agente/ de una corrida vieja con una versión de git de sus partes, para medir la corrección manual. |
| `simulador_adapter.py` | sí | no | sí | - | Simulador local del adapter SAI para validar la coleccion de Postman con newman, sin tocar la base. |
| `trazabilidad_reglas_alta.py` | no | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS, PKG_RGSTRO_SNSTROS | Trazabilidad de reglas del alta de PKG_RGSTRO_SNSTROS: de la entrada al siniestro generado. |
| `trazar_caso.py` | sí | no | no | IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS, PKG_RGSTRO_SNSTROS | Ejecuta un caso de escenario_pruebas.json con la traza [TRZ] del paquete y muestra las líneas que importan. |
| `trazar_ensayo_api.py` | sí | no | no | - | Traza un ítem de lote de altas/modificaciones por la API delgada (solo desarrollo, siempre con ROLLBACK). |
| `trazar_exito_controlado.py` | sí | no | no | PKG_LQDCN_SNSTROS, PKG_RGSTRO_SNSTROS | Trazabilidad del caso de exito controlado de PKG_RGSTRO_SNSTROS_API (solo desarrollo). |
| `ver_sin_cubrir.py` | no | no | no | - | Lista las tablas y unidades "Sin cubrir" de trazabilidad.json en cada corrida (revisión rápida). |
| `verificar_por_codigo.py` | sí | no | no | - | Verifica por lectura del código los casos que esperan una falla de base y que no se pueden provocar en DEV. |
