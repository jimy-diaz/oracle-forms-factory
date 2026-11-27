> **Documento histórico** (conservado como registro del plan del 2026-11-17). No refleja el estado actual: ver `ESTADO.md`. No se edita su contenido.

# Plan: generar el paquete de base de datos de IRGSTROSNSTROS (sin paquete de referencia)

Estado al 2026-11-17. Borrador para aprobar antes de tocar código.

## 1. Punto de partida

Entradas disponibles (`DocumentacionSAI\OracleForms\`):
- `fmt\IRGSTROSNSTROS_CLEAN.fmt` (15.493 líneas) y `xml\IRGSTROSNSTROS_fmb.xml`.
- `docs\IRGSTROSNSTROS_DOC.md` (10.302 líneas, 726 KB): 18 funcionalidades (F1 a F18), 250 reglas RN, 27 hallazgos (H-01 a H-27), 25 observaciones, catálogo de 114 triggers y 71 unidades de programa, 37 diagramas.
- `docs\IRGSTROSNSTROS_AD_DOC.md`: documento de la variante "adicionales" (otra forma, módulo `IRGSTROADCNLES`). Su sección "Diferencias frente a IRGSTROSNSTROS" sirve de contexto. No entra en el alcance.

Qué hace la forma: registra el aviso de siniestro (`AVSOS_SNSTROS`) sobre una deuda vigente de arrendamiento (`DDAS_VGNTES_ARRNDMNTOS`), con sus amparos (`AMPROS_SNSTROS`) y los valores por amparo (`VLRES_SNSTROS`). Al guardar también escribe `AMNTOS_SNSTROS`, `VLRES_DDAS`, `SNSTROS_NUEVOS` y `CASOS_CBRNZA`, y llama a `PKG_OBJETAR_SUBSANAR` y `PKG_CNTROL_RESERVA`.

Dependencias externas comprobadas en la base (PSAI, MCP de solo lectura):
- Existen y están VALID: `DEDUCIBLES`, `INSERTA_CONCEPTO_LIQUIDACION`, `FU_RESTA_MES30`, `F_ESBISIESTO`, `FECHA_INGRESO_SEG`, `FECHA_RETIRO_SEG`, `FU_BORRA_CONCEPTO_DEUDA`, `FUN_PERMISO_USUARIO`, `INSERTAR_AUDITORIA`, `ENVIAR_CORREO`, `PKG_OBJETAR_SUBSANAR`, `PKG_CNTROL_RESERVA`, `PKG_SINIESTRO_DESEMPLEO`, `PKG_POLIZA_DESEMPLEO`, `PKG_SINIESTROS`, `PK_TERCEROS`.
- `PKG_OPERACION`: especificación VALID, cuerpo INVALID (el mismo problema de ambiente de la corrida anterior).
- No están en la base: `MOSTRAR_MENSAJE`, `CLEAR_FORM`, `PRESENTACION` y similares. Son de la librería de Forms o de la interfaz y se reemplazan por códigos de resultado.
- Volumen de datos históricos: 1,7 millones de avisos, 2,3 millones de valores, 3,5 millones de aumentos, 2,5 millones de deudas.

## 2. Qué cambia frente a la corrida de novedades y qué implica

| Tema | ARGSTROADCNAL_M | IRGSTROSNSTROS | Consecuencia |
|---|---|---|---|
| Eje de partición | Novedad (AC, TS) | Funcionalidad (F1 a F18) | La fábrica debe aceptar un "alcance" en lugar de novedades |
| Discriminadores | Tipo de novedad | Varios: amparo básico o adicional, póliza `I` o `C`, aviso normal o con aumento, concepto `S`, `R` o `D` (doc 3.3) | Las reglas llevan condiciones, no una novedad |
| Tamaño | 142 reglas, 112 aplican, 69 procedimientos | 250 reglas, 10.200 líneas de PL/SQL en 185 unidades | Extracción por grupos de funcionalidad |
| Requerimiento | Documento aparte | El `DOC.md` cumple ese papel; sus hallazgos dicen qué no replicar | Las decisiones sobre hallazgos se fijan antes del diseño |
| Interfaz | Poca | Mucha: navegación, canvases, mensajes, teclas | Descarte masivo en la clasificación |
| Transacción | Un COMMIT | Un COMMIT, pero `KEY-COMMIT` inserta antes de validar (H-22) | El diseño debe validar antes de escribir |
| Referencia | Paquete original | Ninguna | Hay que construir otras formas de medir calidad (sección 5) |

## 3. Decisiones que necesito de ti

1. **Nombre del paquete o paquetes.** Hay dos opciones.
   - A. Un solo paquete con todo el alcance. Unos 180 procedimientos de reglas aplicables, y la revisión humana es más pesada.
   - B. Dos ejecuciones. (1) Registro: F2 a F6, F9 a F12, F15 a F17. (2) Liquidación y aumentos: F13 y F14, con `PR_ENVIA_LIQUIDACION`, `PR_CAMBIA_LIQUIDACION`, deducibles y cambio de seguro. El primero llama al segundo mediante una firma acordada en el diseño. Es mi recomendación: F14 concentra el cálculo más pesado y varias dependencias externas.
2. **Fuera de alcance por defecto:** F1 (inicialización y permisos), F7 (13 botones `CALL_FORM`), F18 (asignación de caso, sin invocadores activos según H-04) y todo el código muerto o de depuración (H-01, H-02, H-04, H-08, H-09, H-10, H-12, H-16). ¿Estás de acuerdo? F8 (desocupación) y F6 (arrendatarios) los incluyo porque `KEY-COMMIT` depende de ellos.
3. **Política para los hallazgos:** replicar el comportamiento salvo los que el documento marca como bug claro (H-06, H-07, H-11, H-22, H-23, H-26). Esos se corregirían, y cada uno queda como decisión de aprobador con su justificación. Los demás (por ejemplo H-17, valores fijos como sucursal `'6612'` y rol `'9'`) se externalizan a parámetros.
4. **Aprobador real** de los dos gates y alguien de negocio o DBA para las decisiones de datos durante el diseño.
5. **Esquema de desarrollo** donde compilar. Sigue pendiente desde la corrida anterior y aquí pesa más.

## 4. Fases

| Fase | Qué se hace | Salida | Criterio de salida |
|---|---|---|---|
| 0. Decisiones | Resolver la sección 3 | Alcance y nombres fijados | Respuestas tuyas |
| 1. Generalizar la fábrica (código, sin agentes) | "novedades" pasa a "alcance" en `config`, `rules_schema` y `orchestrator`. Semillas del contexto por funcionalidad, usando el "Mapa trigger o unidad a funcionalidad" del documento, en lugar de `SES` y `DATOS`. `doc_excerpt` por funcionalidad en lugar de los encabezados fijos de `DOC_SECTION_PATTERNS`. Cobertura de escritura desde `TABLE USAGES` y la sección "Operaciones de Base de Datos" de cada F. `recall_check` contra el catálogo RN del documento (campo `doc_rn`) | Fábrica con perfil `novedades` y perfil `funcionalidades` | La corrida de ARGSTROADCNAL_M da lo mismo: caché, `verify` en 0 hallazgos y los 37 sondeos, sin llamar a agentes |
| 2. Inventario de dependencias | Cargar en `db_dictionary.json` las firmas de las rutinas externas de la sección 1 y de las tablas escritas | Diccionario ampliado | Cada llamada externa del alcance tiene firma verificada |
| 3. Locate y extract | Una llamada por grupo de funcionalidades (F2 a F4, F5 y F6, F9, F10 en dos partes, F11 y F12, F13, F14 en dos partes, F15 a F17) | `rules_raw.json` | Recall contra las RN del documento y lista de reglas "extra" que están en el código y no en el documento |
| 4. Classify y Gate 1 | Clasificar con criterios de descarte de la sección 3. Pre-armar `decisiones_aprobador.md` con una decisión por hallazgo | `rules.json`, `rules.md` | Aprobación humana con nombre real |
| 5. Design y Gate 2 | Procedimientos con tope de 5 reglas y 3 sentencias. Una sola transacción, validaciones antes de escribir. La API pública la define el aprobador | `design.json`, `design.md` | Aprobación humana |
| 6. Generate, verify, sondeo | Generación en paralelo por secciones. Verificación de 11 controles y sondeo de consultas por MCP | `.pks`, `.pkb`, `report.md` | 0 hallazgos y consultas sin errores de parseo |
| 7. Validación con datos históricos | Ver sección 5, punto 4 | Informe de coincidencia | Coincidencia a acordar con negocio |
| 8. Documentar y entrega | `--fase documentar`, compilación en esquema de desarrollo, PR | `DOCUMENTACION.md`, PR | Compila sin errores |

Tiempos orientativos, extrapolados de la corrida anterior (extracción de 72 reglas en 264 s con 17 llamadas, clasificación de 142 reglas en 273 s, diseño de 180 a 260 s, generación de 240 a 480 s): con unas 2,5 veces más reglas, la parte de agentes sería del orden de una hora, más reintentos. Es una estimación, no una medición.

## 5. Cómo medir la calidad sin paquete de referencia

1. **Recall contra el catálogo RN del documento** (250 reglas). Mide qué reglas documentadas llegan al paquete. El documento lo generó un modelo, así que puede tener errores; por eso se cruza con el código.
2. **Reglas "extra":** las que la extracción encuentra en el código y no están en el documento. Son candidatas a omisiones del documento.
3. **Controles de la fábrica:** cobertura de escritura contra `TABLE USAGES`, existencia de tablas y columnas en la base, sondeo de consultas, granularidad, trazabilidad por regla.
4. **Datos históricos como oráculo** (a validar si es factible). Para las reglas de cálculo (períodos de F4, valor constituido de F11, liquidación de F14, deuda `VLRES_DDAS` de F15), recalcular sobre siniestros ya registrados y comparar con lo persistido. Con consultas de solo lectura se puede comparar el cálculo en SQL. Ejecutar el paquete sobre esos datos exige el esquema de desarrollo.
5. **Revisión humana** de cada decisión de aprobador y de los `PENDIENTE`, con negocio.

## 6. Riesgos

- Documento de 726 KB: ningún agente puede leerlo entero. La selección por funcionalidad es crítica y es el cambio de mayor riesgo de la fase 1.
- Lógica con mucho estado de pantalla (`GLOBAL.*`, `SYSTEM.*`, `CLEAR_FORM`). Hay que convertirla en parámetros y códigos de resultado sin perder el efecto.
- Columnas con dos grafías (`VPR_VLOR_BSE` y `VPR_VLOR_BASE`, H-13) e `INSERT` posicionales sin lista de columnas (Obs. B 15): el diccionario de la base debe resolverlos antes de generar.
- Sin referencia, un error de interpretación del documento llega al paquete sin que nada lo detecte; solo lo atrapan el cruce con el código y la revisión humana.
- Compilación pendiente: sin esquema de desarrollo, el paquete queda sin compilar.

## 7. Decisiones tomadas (2026-11-17)

- Dos paquetes: registro (F2 a F6, F8, F9 a F12, F15 a F17) y liquidación (F13 y F14). Nombres de trabajo, pendientes de confirmar: `PKG_RGSTRO_SNSTROS` y `PKG_LQDCN_SNSTROS`.
- Fuera de alcance: F1, F7, F18 y el código muerto o de depuración. De las 250 RN del catálogo quedan 217 en alcance (186 en registro, 32 en liquidación, una compartida) y 33 fuera (F1: 12, F7: 11, F18: 9, RN-261 transversal).
- Los hallazgos se revisan uno por uno más adelante. Mientras tanto la clasificación solo los cita en `motivo`, sin corregir ni descartar por ellos.
- Fase 1 hecha para locate, extract, classify y recall. Falta generalizar design, verify, briefs y document_phase (ver `CONTINUAR.md`).
