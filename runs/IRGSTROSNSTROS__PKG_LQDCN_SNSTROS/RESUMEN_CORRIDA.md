# PKG_LQDCN_SNSTROS

**Forma:** `IRGSTROSNSTROS`  
**Corrida:** `IRGSTROSNSTROS__PKG_LQDCN_SNSTROS`  
**Generado por la fábrica de reglas:** 2026-12-18

- **Gate 1:** vigente (jidiaz, 2026-11-18)
- **Gate 2:** vigente (jidiaz, 2026-12-18)

## Flujo

| Etapa | Estado | Detalle |
|---|---|---|
| Extraer | OK | - |
| Clasificar | OK | - |
| Gate 1 | OK | vigente |
| Diseñar | OK | - |
| Gate 2 | OK | vigente |
| Generar | OK | - |
| Verificar | ALERTA | 1 hallazgos |
| Objetos de BD | OK | - |
| Resumen de objetos | pendiente | - |
| Títulos de reglas | OK | - |
| Compilar en Oracle | pendiente | sin esquema de desarrollo |

## Reglas de negocio

Extraídas del código y la documentación de la forma, ya clasificadas. Lista con un título por regla: [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md). Fichas completas: [DETALLE_REGLAS.md](DETALLE_REGLAS.md).

| Medida | Valor |
|---|---|
| Reglas en total | 74 |
| Aplican al paquete | 67 |
| Adaptadas a la API | 20 |
| Descartadas | 7 |
| Catálogo RN del documento cubierto | 29 de 32 (91%) |
| Vienen del requerimiento | 0 |

### Por tipo

| Tipo | Reglas |
|---|---|
| calculo | 21 |
| validacion_campo | 14 |
| persistencia | 13 |
| integracion | 10 |
| estado | 6 |
| precondicion | 2 |
| auditoria | 1 |

### Por confianza

| Confianza | Reglas |
|---|---|
| alta | 58 |
| media | 9 |

### Por modo de aplicación

| Modo | Reglas |
|---|---|
| directa | 47 |
| adaptada | 20 |
| descartada | 7 |

### Por funcionalidad o novedad

| Alcance | Reglas | Aplican | Descartadas |
|---|---|---|---|
| F13 | 39 | 36 | 3 |
| F14 | 35 | 31 | 4 |

### Tablas con más reglas

| Tabla | Reglas |
|---|---|
| LQDCNES_DTLLE | 8 |
| VLRES_LQDCION | 8 |
| LQDCNES | 4 |
| AMNTOS_SNSTROS | 2 |
| VLRES_SNSTROS | 2 |
| VLRES_PRDCTO | 1 |
| RSGOS_VGNTES | 1 |
| RCHZOS_NVDDES | 1 |
| RSGOS_VGNTES_NVDDES | 1 |
| RSGOS_VGNTES_AVLOR | 1 |

## Reglas de triggers y rutinas de la base de datos

Lo que hacen por dentro los triggers y rutinas que la forma dispara o invoca.

| Medida | Valor |
|---|---|
| Objetos analizados | 172 de 205 (84%) |
| Triggers | 84 |
| Rutinas | 87 |
| Con COMMIT o ROLLBACK | 18 |
| Registran USER | 32 |
| Transacción autónoma | 4 |
| Sin analizar (deshabilitados) | 33 |
| Con resumen de negocio | sin ejecutar |

## Inventario de la forma

Análisis estático del `.fmt` y diccionario de la base de datos.

| Medida | Valor |
|---|---|
| Tablas referenciadas | 49 |
| Tablas que escribe el código | 16 |
| Tablas solo de lectura | 33 |
| Triggers de la forma | 114 |
| Program units | 71 |
| Bloques con tabla base | 7 |
| Listas de valores | 3 |
| Unidades con COMMIT o ROLLBACK | 8 |
| Rutinas de paquetes que invoca | 21 |
| Triggers de base de datos habilitados | 121 de 170 |
| Tablas con columnas en el diccionario | 134 |

### Sentencias SQL en el código de la forma

| Sentencia | Cantidad |
|---|---|
| INSERT | 39 |
| UPDATE | 36 |
| DELETE o MERGE | 13 |
| SELECT | 158 |

### Tablas que escribe el código (16)

| Tabla | INSERT | UPDATE | DELETE | SELECT | Bloque base | Triggers de BD habilitados |
|---|---|---|---|---|---|---|
| AMNTOS_SNSTROS | 7 | 10 | 2 | 5 | - | 2 de 4 |
| VLRES_DDAS | 7 | 5 | 1 | 7 | - | 3 de 4 |
| VLRES_SNSTROS | 6 | 5 | 1 | 14 | VSN | 4 de 6 |
| CASOS_CBRNZA | 4 | 3 | - | 2 | - | 1 de 3 |
| DDAS_VGNTES_ARRNDMNTOS | - | 3 | 2 | 3 | DVA | 1 de 2 |
| AVSOS_SNSTROS | - | 4 | - | 18 | SNA | 8 de 9 |
| COLAS_MRCCINES | 4 | - | - | 4 | - | - |
| DDAS_ARRNDTRIOS | 4 | - | - | 1 | - | 3 de 4 |
| SNSTROS_NUEVOS | 2 | 2 | - | - | - | 0 de 1 |
| VLRES_LQDCION | - | 1 | 3 | - | - | 4 de 5 |
| LQDCNES_DTLLE | - | 1 | 2 | 7 | - | 5 de 7 |
| SLCTDES_ENVIAR_AREAS | 3 | - | - | - | - | - |
| DIRECCIONES | 2 | - | - | 1 | - | 2 de 3 |
| LQDCNES | - | - | 2 | - | - | 2 de 3 |
| CARPETA_UBICACION | - | 1 | - | - | - | - |
| PLZAS_CBRDRES | - | 1 | - | 2 | - | - |

## Diseño y paquete generado

| Medida | Valor |
|---|---|
| Procedimientos | 82 |
| Operaciones públicas | 6 |
| Códigos de resultado | 34 |
| Decisiones abiertas del diseño | 17 |
| Cuerpo del paquete | 179 KB |
| Hallazgos de verify | 1 |
| Comentarios PENDIENTE en el código | 3 |

### Operaciones públicas

- `PRC_GENERAR_LIQUIDACION`
- `PRC_CAMBIAR_LIQUIDACION`
- `PRC_BORRAR_LIQUIDACION_CONCEPTO`
- `PRC_VALIDAR_CUOTA`
- `PRC_CAMBIAR_SEGURO`
- `PRC_VALIDAR_EDICION_CONCEPTO`

## Calidad y costo

| Medida | Valor |
|---|---|
| Código corregido a mano (sin traza ni formato) | 0.9 % (34 de 3653 líneas) |
| En las partes / solo en el .pkb | 1 / 33 |
| Base de comparación | git 7f7d4f8 (2026-12-01): cota inferior, no incluye correcciones anteriores a ese commit |
| Procedimientos corregidos a mano | 6 de 83 |
| Líneas de traza agregadas (no cuentan) | 0 |
| Invocaciones a agentes (fallidas) | 19 (1, 5%) |
| Minutos de agente | 51.2 |
| Pruebas ejecutadas en DEV (OK) | 12 (12, 100%) |

### Procedimientos con más corrección manual

| Unidad | Líneas corregidas |
|---|---|
| PRC_CARGAR_DATOS_POLIZA | 14 |
| PRC_ORQ_GENERAR_LIQUIDACION | 7 |
| PRC_ORQ_CARGAR_BASE | 5 |
| (fuera de procedimientos) | 4 |
| PRC_BORRAR_VALORES_LIQ_PENDIENTES | 2 |
| PRC_APLICAR_TARIFA_PERIODO | 1 |
| PRC_ORQ_LIQUIDAR_CAMBIO | 1 |

## Preguntas abiertas

20 abiertas de 20 (sin contar las reglas implícitas). Responsable y prioridad son una sugerencia por palabras clave.

| Responsable | Alta | Media | Baja | Total |
|---|---|---|---|---|
| negocio | 5 | 7 | 0 | 12 |
| arquitectura | 2 | 5 | 0 | 7 |
| dba | 0 | 1 | 0 | 1 |
| otros | 0 | 0 | 0 | 0 |
| Total | 7 | 13 | 0 | 20 |

### Prioridad alta

| Ref | Responsable | Pregunta | Propuesta |
|---|---|---|---|
| D-16 | arquitectura | PKG_OPERACION.PRC_NOVEDADES hace COMMIT y ROLLBACK sin bandera. Con P_CONFIRMAR FALSE confirmaria o desharia el trabajo pendiente del paquete de registro. | Dejar la llamada lo mas tarde posible dentro de PRC_CAMBIAR_SEGURO (despues de todas las validaciones) y pedir a su dueno una bandera de no confirmar. Mientras tanto, avisar a registro de que esa operacion puede confirmar su transaccion. |
| D-20 | negocio | Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban en la pantalla fuera de las funcionalidades F13 y F14. El catalogo solo explica el periodo 1 al cambiar (RN-NEW-05, RN-227-D). Ademas, al generar por la rama no A de PRC_CAMBIAR_LIQUIDACION tambien se necesitan. | Recibirlos en T_ENTRADA para generar liquidacion y para cambiar liquidacion cuando el aviso no es A (los valida PRC_VALIDAR_ENTRADA). Si registro no puede calcularlos, definir la regla de calculo en otra corrida. |
| D-22 | negocio | RN-227-B, RN-227-C y RN-229-F ignoran todos los errores (WHEN OTHERS THEN NULL) y borran detalles sin filtrar estado; el trigger AUD_BRRDO lanza -20500 si la liquidacion esta pagada. Las convenciones prohiben ese patron. | Capturar -20500 por nombre, registrarlo en el log y continuar (el comportamiento visible de la forma); cualquier otro error rechaza con C_ERR_BORRAR_DETALLE_LIQUIDACION. Confirmar si borrar detalles pagados debe quedar permitido. |
| D-29 | arquitectura | Los acumulados AMS_*, SNA_* y DVA.SUM_* eran items de pantalla. No esta definido que paquete guarda los acumulados de AMPROS_SNSTROS y AVSOS_SNSTROS, ni existe columna para el total de la deuda (DVA.SUM_*). | Este paquete guarda los de AMPROS_SNSTROS y AVSOS_SNSTROS en PRC_CAMBIAR_SEGURO; el total de deuda se calcula y no se guarda. Confirmar que registro no los actualiza tambien. Verificar que TRG_ACTUALIZA_ESTADO y TRG_LIMITE_SNSTRO no dupliquen el efecto. |
| D-30 | negocio | RN-218-B: en el periodo 2 con ambos valores distintos de cero, generar toma el mayor de VLOR1 y VLOR2 y cambiar toma VLOR1. | Conservar cada comportamiento segun el modo del contexto. Decision pendiente de la persona. |
| D-33 | negocio | RN-NEW-10: en la rama de rechazo no bloqueante el resultado de PRC_NOVEDADES no se evalua; un error no se muestra. | Evaluar el mensaje y devolver C_ERR_NOVEDAD_AUMENTO, porque ignorarlo deja el aviso sin novedad. Si la persona decide replicar, solo se registra en el log. |
| D-36 | negocio | RN-NEW-18 y RN-NEW-19 decidian en la forma entre PR_CAMBIA_LIQUIDACION y PR_ENVIA_LIQUIDACION; DA-18 deja dos operaciones publicas y no dice quien las elige. | Registro invoca PRC_GENERAR_LIQUIDACION en el alta y PRC_CAMBIAR_LIQUIDACION en la actualizacion. Esta ultima aplica el criterio: con concepto 01 o 02 y avisado distinto del previo, si el aviso es A cambia la liquidacion y si no genera. Con otro concepto o sin cambio termina OK sin hacer nada. |

## Documentos

- [Reglas consolidadas (resumen)](REGLAS_CONSOLIDADAS.md)
- [Detalle de las reglas de negocio](DETALLE_REGLAS.md)
- [Catálogo de reglas](rules.md)
- [Cobertura del catálogo RN](recall.md)
- [Diseño del paquete](design.md)
- [Decisiones del aprobador](decisiones_aprobador.md)
- [Reporte de verificación](report.md)
- [Inventario de tablas y triggers](INVENTARIO_TABLAS_TRIGGERS.md)
- [Operaciones sobre base de datos](OPERACIONES_BD.md)
- [Triggers y rutinas de la base](OBJETOS_BD.md)
- [Detalle de triggers y rutinas](DETALLE_OBJETOS_BD.md)
- [Preguntas abiertas](PREGUNTAS_NEGOCIO.md)
- [Código: PKG_LQDCN_SNSTROS.pkb](output/PKG_LQDCN_SNSTROS.pkb)
- [Código: PKG_LQDCN_SNSTROS.pks](output/PKG_LQDCN_SNSTROS.pks)
