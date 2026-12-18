# PKG_NVDDES_AMPRS

**Forma:** `ORGSNVDDES`  
**Corrida:** `ORGSNVDDES__PKG_NVDDES_AMPRS`  
**Generado por la fábrica de reglas:** 2026-12-18

- **Gate 1:** vigente (jidiaz, 2026-11-18)
- **Gate 2:** vigente (jidiaz, 2026-11-19)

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
| Resumen de objetos | OK | - |
| Títulos de reglas | OK | - |
| Compilar en Oracle | pendiente | sin esquema de desarrollo |

## Reglas de negocio

Extraídas del código y la documentación de la forma, ya clasificadas. Lista con un título por regla: [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md). Fichas completas: [DETALLE_REGLAS.md](DETALLE_REGLAS.md).

| Medida | Valor |
|---|---|
| Reglas en total | 175 |
| Aplican al paquete | 154 |
| Adaptadas a la API | 25 |
| Descartadas | 21 |
| Catálogo RN del documento cubierto | 48 de 49 (98%) |
| Vienen del requerimiento | 0 |

### Por tipo

| Tipo | Reglas |
|---|---|
| validacion_campo | 41 |
| precondicion | 39 |
| persistencia | 21 |
| integracion | 17 |
| estado | 16 |
| calculo | 15 |
| auditoria | 3 |
| seguridad | 2 |

### Por confianza

| Confianza | Reglas |
|---|---|
| alta | 138 |
| media | 14 |
| baja | 2 |

### Por modo de aplicación

| Modo | Reglas |
|---|---|
| directa | 129 |
| adaptada | 25 |
| descartada | 21 |

### Por funcionalidad o novedad

| Alcance | Reglas | Aplican | Descartadas |
|---|---|---|---|
| F1 | 8 | 1 | 7 |
| F2 | 20 | 16 | 4 |
| F3 | 36 | 32 | 4 |
| F4 | 10 | 10 | 0 |
| F5 | 4 | 4 | 0 |
| F6 | 10 | 9 | 1 |
| F7 | 4 | 3 | 1 |
| F8 | 22 | 21 | 1 |
| F9 | 12 | 11 | 1 |
| F10 | 9 | 9 | 0 |
| F11 | 3 | 3 | 0 |
| F12 | 2 | 2 | 0 |
| F13 | 3 | 3 | 0 |
| F14 | 2 | 1 | 1 |
| F17 | 4 | 4 | 0 |
| F19 | 9 | 9 | 0 |
| F20 | 13 | 12 | 1 |
| F21 | 4 | 4 | 0 |

### Tablas con más reglas

| Tabla | Reglas |
|---|---|
| PLZAS | 14 |
| PD_NOVEDADES_SEGURO | 13 |
| DIRECCIONES | 10 |
| RSGOS_VGNTES_NVDDES | 10 |
| RSGOS_RCBOS_NVDAD | 10 |
| AMPROS_PRDCTO | 9 |
| RSGOS_VGNTES | 9 |
| RSGOS_VGNTES_AVLOR | 9 |
| RSGOS_VGNTES_AMPRO | 7 |
| V_DIVISION_POLITICAS | 6 |

## Reglas de triggers y rutinas de la base de datos

Lo que hacen por dentro los triggers y rutinas que la forma dispara o invoca.

| Medida | Valor |
|---|---|
| Objetos analizados | 181 de 204 (89%) |
| Triggers | 79 |
| Rutinas | 99 |
| Con COMMIT o ROLLBACK | 18 |
| Registran USER | 27 |
| Transacción autónoma | 1 |
| Sin analizar (deshabilitados) | 23 |
| Con resumen de negocio | 118 (65%) |

### Reglas implícitas propuestas

| Estado | Reglas |
|---|---|
| Por confirmar | 538 |
| Ya cubiertas por el catálogo | 9 |
| Confirmadas | 0 |
| Descartadas | 0 |
| Total | 547 |

### Objetos con más reglas implícitas

| Objeto | Reglas |
|---|---|
| PKG_OPERACION.PRC_VALIDA_MANUAL | 31 |
| ACTUALIZAR_TASA | 16 |
| PKG_OPERACION.PRC_NOVEDADES | 12 |
| PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO | 11 |
| PKG_SINIESTROS.FUN_FECHA_PAGO | 11 |
| TR_CNV_ASEGURADOS | 11 |
| PK_TERCEROS.CLIENTE_RESTRINGIDO | 9 |
| TRG_CNTRTOS_DEUDAS | 9 |
| TRG_RGOS_RBO_NVDAD_AUX_POL_IND | 9 |
| TRI_ACT_DDAS | 9 |

## Inventario de la forma

Análisis estático del `.fmt` y diccionario de la base de datos.

| Medida | Valor |
|---|---|
| Tablas referenciadas | 56 |
| Tablas que escribe el código | 30 |
| Tablas solo de lectura | 26 |
| Triggers de la forma | 88 |
| Program units | 49 |
| Bloques con tabla base | 3 |
| Listas de valores | 4 |
| Unidades con COMMIT o ROLLBACK | 19 |
| Rutinas de paquetes que invoca | 25 |
| Triggers de base de datos habilitados | 111 de 149 |
| Tablas con columnas en el diccionario | 117 |

### Sentencias SQL en el código de la forma

| Sentencia | Cantidad |
|---|---|
| INSERT | 38 |
| UPDATE | 51 |
| DELETE o MERGE | 25 |
| SELECT | 220 |

### Tablas que escribe el código (30)

| Tabla | INSERT | UPDATE | DELETE | SELECT | Bloque base | Triggers de BD habilitados |
|---|---|---|---|---|---|---|
| RSGOS_VGNTES_NVDDES | 12 | 10 | 2 | 5 | - | 3 de 4 |
| CRTFCDOS | 3 | 5 | - | 1 | - | 3 de 4 |
| SLCTDES_ESTDIOS | - | 7 | - | 1 | - | 4 de 4 |
| NVDDES_CTA | 2 | 2 | 2 | - | - | - |
| AVSOS_SNSTROS | - | 5 | - | 5 | - | 8 de 9 |
| DIRECCIONES | 2 | 3 | - | 6 | DIR | 2 de 3 |
| LQDCNES_DTLLE | 1 | 3 | 1 | 8 | - | 5 de 7 |
| RSGOS_VGNTES_NITS | 3 | - | 2 | 1 | - | 0 de 1 |
| LQDCNES | 2 | 1 | 1 | 2 | - | 2 de 3 |
| ORDNES_PGO | 1 | 3 | - | - | - | - |
| PD_NOVEDADES_SEGURO | 4 | - | - | - | - | - |
| RSGOS_VGNTES_VLRES | - | - | 4 | - | - | 0 de 1 |
| PLZAS | - | 3 | - | 15 | - | 3 de 4 |
| RSGOS_VGNTES_AVLOR | - | - | 3 | 12 | - | 6 de 6 |
| RSGOS_VGNTES_NVLOR | 1 | - | 2 | 1 | - | - |
| VLRES_LQDCION | 1 | 1 | 1 | 1 | - | 4 de 5 |
| AJSTES_SNSTROS | 1 | 1 | - | - | - | 0 de 1 |
| HIST_LIMITES_COB_INDEM | 2 | - | - | 4 | - | - |
| RSGOS_VGNTES | - | - | 2 | 11 | - | 1 de 2 |
| RSGOS_VGNTES_AMPRO | - | - | 2 | 8 | - | 3 de 4 |
| SLCTDES_VGNTES | - | - | 2 | - | - | 0 de 1 |
| SSPNSNES_SNSTROS | - | 2 | - | 4 | - | 2 de 2 |
| VLRES_DDAS | 1 | 1 | - | 3 | - | 3 de 4 |
| DDAS_ARRNDTRIOS | - | 1 | - | - | - | 3 de 4 |
| DTLLE_DCMNTOS_SNSTRO | - | 1 | - | 1 | - | 2 de 2 |
| LMTES_IND_RSGOS | - | 1 | - | 3 | - | 4 de 4 |
| NVDDES | 1 | - | - | - | - | 0 de 1 |
| RSGOS_RCBOS_NITS | 1 | - | - | 2 | - | 1 de 1 |
| RSGOS_RCBOS_NVDAD | - | - | 1 | 29 | - | 2 de 2 |
| RSGOS_VGNTES_CNTRTOS | - | 1 | - | 1 | - | 3 de 3 |

## Diseño y paquete generado

| Medida | Valor |
|---|---|
| Procedimientos | 202 |
| Operaciones públicas | 14 |
| Códigos de resultado | 121 |
| Decisiones abiertas del diseño | 27 |
| Cuerpo del paquete | 326 KB |
| Hallazgos de verify | 1 |
| Comentarios PENDIENTE en el código | 13 |

### Operaciones públicas

- `PRC_CONSULTAR_SOLICITUD`
- `PRC_CONSULTAR_VALORES_AMPARO`
- `PRC_INGRESAR_SEGURO`
- `PRC_RETIRAR_SEGURO`
- `PRC_MODIFICAR_DATOS`
- `PRC_AUMENTAR_VALOR`
- `PRC_REINGRESAR_SEGURO`
- `PRC_CEDER_CONTRATO`
- `PRC_CAMBIAR_INMUEBLE`
- `PRC_DEVOLVER_PRIMAS`
- `PRC_DEVOLVER_PRIMAS_POLIZA`
- `PRC_RETIRAR_CUOTA`
- `PRC_INGRESAR_DIRECCION_RIESGO`
- `PRC_RELIQUIDAR_TASA`

## Calidad y costo

| Medida | Valor |
|---|---|
| Código corregido a mano (sin traza ni formato) | 0.2 % (14 de 7204 líneas) |
| En las partes / solo en el .pkb | 0 / 14 |
| Base de comparación | git 7f7d4f8 (2026-12-01): cota inferior, no incluye correcciones anteriores a ese commit |
| Procedimientos corregidos a mano | 5 de 202 |
| Líneas de traza agregadas (no cuentan) | 0 |
| Invocaciones a agentes (fallidas) | 26 (0, 0%) |
| Minutos de agente | 20.1 |
| Pruebas ejecutadas en DEV (OK) | 2 (2, 100%) |

### Procedimientos con más corrección manual

| Unidad | Líneas corregidas |
|---|---|
| PRC_VALIDAR_ORDEN_SUSPENSION | 7 |
| PRC_VALIDAR_CIUDAD | 2 |
| PRC_VALIDAR_FECHA_INGRESO_CESION | 2 |
| PRC_CALCULAR_RANGO_LIQUIDACION | 2 |
| PRC_VALIDAR_MES_EXPEDICION | 1 |

## Preguntas abiertas

40 abiertas de 40 (sin contar las reglas implícitas). Responsable y prioridad son una sugerencia por palabras clave.

| Responsable | Alta | Media | Baja | Total |
|---|---|---|---|---|
| negocio | 4 | 15 | 0 | 19 |
| arquitectura | 4 | 7 | 0 | 11 |
| dba | 2 | 8 | 0 | 10 |
| otros | 0 | 0 | 0 | 0 |
| Total | 10 | 30 | 0 | 40 |

### Prioridad alta

| Ref | Responsable | Pregunta | Propuesta |
|---|---|---|---|
| D-01 | negocio | RN-NEW-08 (poliza de otra sucursal): la forma solo informa. Sin la poliza no se pueden derivar sucursal y compania. | Rechazar con C_ERR_POLIZA_NO_ENCONTRADA. Igual para los mensajes de TRAER_FECHA 'No se encuentra la poliza' y 'Error al consultar la poliza' (RN-NEW-16), que en la forma no cortan el flujo. |
| D-05 | negocio | RN-014: el catalogo dice exigir amparo '01' en reingreso pero el codigo solo rechaza 02 y 03. | Gana el codigo: solo se rechazan 02 y 03. |
| D-06 | negocio | RN-NEW-55: 'el amparo no se encuentra asegurado' solo informa en la forma. | Mantenerlo como notificacion (C_NTF_AMPARO_NO_ASEGURADO) y dejar que PRC_NOVEDADES decida; evaluar si debe rechazar. |
| D-10 | arquitectura | RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONTINUAR_2 y P_RECHAZAR_NOVEDAD. | Confirmar con el equipo de la API que estos tres campos reemplazan las alertas, y que P_RECHAZAR_NOVEDAD = 'S' registra el rechazo y devuelve la notificacion C_NTF_RECHAZO_REGISTRADO sin ejecutar la novedad. |
| D-13 | arquitectura | RN-NEW-57: con mensaje ' Ad' la forma hace COMMIT y luego levanta error. | Tratarlo como notificacion C_NTF_SUSPENSION_ADVERTENCIA con el retiro conservado y la confirmacion segun P_CONFIRMAR. |
| D-14 | arquitectura | RN-NEW-59 (VALIDA_RETIRO) y otras rutinas de la forma hacen COMMIT intermedio. | Sin COMMIT en procedimientos privados; un solo COMMIT al final segun P_CONFIRMAR. |
| D-20 | dba | Triggers (DA-21): TRG_ACTUALIZA_ESTADO, TRG_CLASIFICACION_SINIESTRO, TRG_PLZAS_FAC y TR_AUD_ACTLZCION guardan USER como usuario de auditoria. | Riesgo aceptado en DA-21: el usuario sera el tecnico del servicio. El diseno no duplica la logica de los triggers. |
| D-21 | dba | RN-NEW-67 oculta cualquier error como falta de permiso para aumentos desde indemnizaciones. | Mantener el mensaje (C_ERR_AUMENTO_INDEMNIZACION) y registrar el error real solo en el log. |
| D-22 | arquitectura | RN-013 ejecuta PR_CORREGIR_LIQUIDACION antes de buscar el siniestro; es una escritura dentro de la validacion. | Buscar y validar el siniestro sin escribir y ejecutar PR_CORREGIR_LIQUIDACION en la persistencia (PRC_AJUSTAR_SINIESTRO). Confirmar que la correccion no cambia el resultado de la busqueda. |
| D-23 | negocio | RN-NEW-46 y RN-NEW-48 consultan la ciudad principal (PRMTROS, SCRSL) y no usan el resultado. | Conservar solo la verificacion de PRMTROS que puede rechazar; omitir la consulta de SCRSL. |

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
- [Código: PKG_NVDDES_AMPRS.pkb](output/PKG_NVDDES_AMPRS.pkb)
- [Código: PKG_NVDDES_AMPRS.pks](output/PKG_NVDDES_AMPRS.pks)
