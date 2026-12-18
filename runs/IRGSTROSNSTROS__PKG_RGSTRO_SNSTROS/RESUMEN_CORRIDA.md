# PKG_RGSTRO_SNSTROS

**Forma:** `IRGSTROSNSTROS`  
**Corrida:** `IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS`  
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
| Verificar | ALERTA | 5 hallazgos |
| Objetos de BD | OK | - |
| Resumen de objetos | pendiente | - |
| Títulos de reglas | OK | - |
| Compilar en Oracle | pendiente | sin esquema de desarrollo |

## Reglas de negocio

Extraídas del código y la documentación de la forma, ya clasificadas. Lista con un título por regla: [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md). Fichas completas: [DETALLE_REGLAS.md](DETALLE_REGLAS.md).

| Medida | Valor |
|---|---|
| Reglas en total | 417 |
| Aplican al paquete | 307 |
| Adaptadas a la API | 95 |
| Descartadas | 110 |
| Catálogo RN del documento cubierto | 150 de 186 (81%) |
| Vienen del requerimiento | 0 |

### Por tipo

| Tipo | Reglas |
|---|---|
| calculo | 94 |
| estado | 61 |
| validacion_campo | 48 |
| integracion | 41 |
| persistencia | 37 |
| precondicion | 14 |
| seguridad | 9 |
| auditoria | 3 |

### Por confianza

| Confianza | Reglas |
|---|---|
| alta | 280 |
| media | 27 |

### Por modo de aplicación

| Modo | Reglas |
|---|---|
| directa | 212 |
| descartada | 110 |
| adaptada | 95 |

### Por funcionalidad o novedad

| Alcance | Reglas | Aplican | Descartadas |
|---|---|---|---|
| F2 | 23 | 21 | 2 |
| F3 | 23 | 18 | 5 |
| F4 | 38 | 32 | 6 |
| F5 | 92 | 56 | 36 |
| F6 | 27 | 22 | 5 |
| F8 | 7 | 3 | 4 |
| F9 | 31 | 17 | 14 |
| F10 | 63 | 56 | 7 |
| F11 | 52 | 39 | 13 |
| F12 | 18 | 14 | 4 |
| F15 | 35 | 21 | 14 |
| F16 | 4 | 4 | 0 |
| F17 | 4 | 4 | 0 |

### Tablas con más reglas

| Tabla | Reglas |
|---|---|
| AVSOS_SNSTROS | 45 |
| VLRES_SNSTROS | 28 |
| VLRES_PRDCTO | 25 |
| DDAS_VGNTES_ARRNDMNTOS | 19 |
| PLZAS | 18 |
| AMPROS_SNSTROS | 17 |
| RSGOS_VGNTES | 16 |
| RSGOS_RCBOS_AVLOR | 15 |
| VLRES_DDAS | 14 |
| RSGOS_RCBOS | 14 |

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
| Procedimientos | 170 |
| Operaciones públicas | 4 |
| Códigos de resultado | 97 |
| Decisiones abiertas del diseño | 18 |
| Cuerpo del paquete | 494 KB |
| Hallazgos de verify | 5 |
| Comentarios PENDIENTE en el código | 14 |

### Operaciones públicas

- `PRC_CONSULTAR_SOLICITUD`
- `PRC_REGISTRAR_SINIESTRO`
- `PRC_ANULAR_SINIESTRO`
- `PRC_BORRAR_CONCEPTO`

## Calidad y costo

| Medida | Valor |
|---|---|
| Código corregido a mano (sin traza ni formato) | 1.9 % (175 de 9156 líneas) |
| En las partes / solo en el .pkb | 158 / 17 |
| Base de comparación | git 7f7d4f8 (2026-12-01): cota inferior, no incluye correcciones anteriores a ese commit |
| Procedimientos corregidos a mano | 21 de 171 |
| Líneas de traza agregadas (no cuentan) | 1195 |
| Invocaciones a agentes (fallidas) | 145 (63, 43%) |
| Minutos de agente | 303.9 |
| Pruebas ejecutadas en DEV (OK) | 104 (104, 100%) |

### Procedimientos con más corrección manual

| Unidad | Líneas corregidas |
|---|---|
| PRC_VERIFICAR_ESTUDIO_CABECERA | 36 |
| PRC_ARMAR_ENTRADA_LIQUIDACION | 24 |
| PRC_CARGAR_ESTUDIO_SOLICITUD | 11 |
| PRC_CALCULAR_TOTALES_CONCEPTO | 11 |
| PRC_VALIDAR_CONCEPTO_PRODUCTO | 10 |
| PRC_ORQ_VALIDAR_CONCEPTOS | 10 |
| PRC_ORQ_VALIDAR_MODIFICACION | 9 |
| PRC_TRZ | 9 |
| PRC_VERIFICAR_MISMA_MORA | 8 |
| PRC_CALCULAR_RANGO_COBRO | 7 |

## Preguntas abiertas

31 abiertas de 31 (sin contar las reglas implícitas). Responsable y prioridad son una sugerencia por palabras clave.

| Responsable | Alta | Media | Baja | Total |
|---|---|---|---|---|
| negocio | 4 | 10 | 0 | 14 |
| arquitectura | 3 | 14 | 0 | 17 |
| dba | 0 | 0 | 0 | 0 |
| otros | 0 | 0 | 0 | 0 |
| Total | 7 | 24 | 0 | 31 |

### Prioridad alta

| Ref | Responsable | Pregunta | Propuesta |
|---|---|---|---|
| D-02 | negocio | RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NEW-25, RN-235, RN-268, RN-NEW-33. | RN-021 se rechaza (C_ERR_FECHA_AVISO_FUTURA). RN-NEW-25, RN-235 y RN-NEW-33 solo advierten, como la forma. Confirmar con negocio. |
| D-03 | negocio | RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo. | Se rechaza (C_ERR_CAUSA_NO_EXISTE). En la consulta solo advierte (RN-NEW-03). |
| D-04 | negocio | Mora en amparos adicionales: RN-NEW-23 y RN-NEW-24 piden mora = fecha de aviso, pero DA-19 prohibe cambiar mora y deuda del aviso al agregar un amparo. | Se conserva la mora del aviso existente y la fecha de aviso del amparo adicional se informa en P_FCHA_AVISO sin tocar la deuda. Pendiente de verificar con datos. |
| D-06 | arquitectura | RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION por enlace PSAI_PSAIJ.WORLD) dentro de la misma transaccion. | Un DBA debe confirmar que la escritura remota en CARPETA_UBICACION es aceptable y como queda el COMMIT distribuido. Tambien POLIZAS_SIMON se lee por otro enlace (RN-NEW-82). |
| D-07 | arquitectura | PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA y PKG_OPERACION.PRC_NOVEDADES hacen COMMIT o ROLLBACK sin bandera. | La reserva se invoca como ultimo paso. Si rechaza, ya se hizo ROLLBACK de todo lo pendiente y el resultado es C_ERR_RESERVA. Confirmar con el dueno del paquete. |
| D-13 | arquitectura | RN-NEW-91 en aviso con aumento: la lista de dependencias incluye PRC_CAMBIAR_SEGURO ademas de PRC_CAMBIAR_LIQUIDACION. | Se invoca PRC_CAMBIAR_SEGURO tras PRC_CAMBIAR_LIQUIDACION cuando cambia el avisado de 01 o 02 con aviso A. Confirmar con el equipo de liquidacion. |
| D-15 | negocio | Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38. | El UPDATE ubica la fila por la mora anterior leida del aviso (RN-NEW-30). Los VLRES_DDAS y las tablas hijas con la mora como clave deben revisarse con el DBA. |

## Documentos

- [Reglas consolidadas (resumen)](REGLAS_CONSOLIDADAS.md)
- [Detalle de las reglas de negocio](DETALLE_REGLAS.md)
- [Catálogo de reglas](rules.md)
- [Cobertura del catálogo RN](recall.md)
- [Diseño del paquete](design.md)
- [Decisiones del aprobador](decisiones_aprobador.md)
- [Reporte de verificación](report.md)
- [Documentación del paquete](DOCUMENTACION.md)
- [Inventario de tablas y triggers](INVENTARIO_TABLAS_TRIGGERS.md)
- [Operaciones sobre base de datos](OPERACIONES_BD.md)
- [Triggers y rutinas de la base](OBJETOS_BD.md)
- [Detalle de triggers y rutinas](DETALLE_OBJETOS_BD.md)
- [Preguntas abiertas](PREGUNTAS_NEGOCIO.md)
- [Código: PKG_RGSTRO_SNSTROS.pkb](output/PKG_RGSTRO_SNSTROS.pkb)
- [Código: PKG_RGSTRO_SNSTROS.pks](output/PKG_RGSTRO_SNSTROS.pks)
