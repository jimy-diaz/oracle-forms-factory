# PKG_NVDDES_SLCTDES

**Forma:** `ARGSTROADCNAL_M`  
**Corrida:** `ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES`  
**Generado por la fábrica de reglas:** 2026-12-18

- **Gate 1:** vigente (aprobador-poc, 2026-11-13)
- **Gate 2:** vigente (aprobador-poc, 2026-11-13)

## Flujo

| Etapa | Estado | Detalle |
|---|---|---|
| Extraer | OK | - |
| Clasificar | OK | - |
| Gate 1 | OK | vigente |
| Diseñar | OK | - |
| Gate 2 | OK | vigente |
| Generar | OK | - |
| Verificar | OK | 0 hallazgos |
| Objetos de BD | OK | - |
| Resumen de objetos | pendiente | - |
| Títulos de reglas | OK | - |
| Compilar en Oracle | pendiente | sin esquema de desarrollo |

## Reglas de negocio

Extraídas del código y la documentación de la forma, ya clasificadas. Lista con un título por regla: [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md). Fichas completas: [DETALLE_REGLAS.md](DETALLE_REGLAS.md).

| Medida | Valor |
|---|---|
| Reglas en total | 142 |
| Aplican al paquete | 112 |
| Adaptadas a la API | 16 |
| Descartadas | 30 |
| Catálogo RN del documento cubierto | sin datos |
| Vienen del requerimiento | 64 |

### Por tipo

| Tipo | Reglas |
|---|---|
| calculo | 24 |
| persistencia | 22 |
| validacion_campo | 17 |
| estado | 16 |
| precondicion | 15 |
| integracion | 14 |
| auditoria | 4 |

### Por confianza

| Confianza | Reglas |
|---|---|
| alta | 93 |
| media | 17 |
| baja | 2 |

### Por modo de aplicación

| Modo | Reglas |
|---|---|
| directa | 96 |
| descartada | 30 |
| adaptada | 16 |

### Por funcionalidad o novedad

| Alcance | Reglas | Aplican | Descartadas |
|---|---|---|---|
| AC | 121 | 95 | 26 |
| TS | 21 | 17 | 4 |

### Tablas con más reglas

| Tabla | Reglas |
|---|---|
| SLCTDES_ESTDIOS | 25 |
| RSLTDO_ESTDIO | 12 |
| PLZAS | 10 |
| RSLTDOS_ARRNDTRIOS | 9 |
| RCBOS_CJA | 5 |
| VLRES_ESTDIO_INVSA | 4 |
| DIRECCIONES | 4 |
| CNCPTOS_DTLLE_RCBOS | 4 |
| CG_REF_CODES | 4 |
| IMPSTOS | 3 |

## Reglas de triggers y rutinas de la base de datos

Lo que hacen por dentro los triggers y rutinas que la forma dispara o invoca.

| Medida | Valor |
|---|---|
| Objetos analizados | 46 de 56 (82%) |
| Triggers | 18 |
| Rutinas | 27 |
| Con COMMIT o ROLLBACK | 2 |
| Registran USER | 4 |
| Transacción autónoma | 2 |
| Sin analizar (deshabilitados) | 10 |
| Con resumen de negocio | sin ejecutar |

## Inventario de la forma

Análisis estático del `.fmt` y diccionario de la base de datos.

| Medida | Valor |
|---|---|
| Tablas referenciadas | 43 |
| Tablas que escribe el código | 19 |
| Tablas solo de lectura | 24 |
| Triggers de la forma | 106 |
| Program units | 60 |
| Bloques con tabla base | 5 |
| Listas de valores | 10 |
| Unidades con COMMIT o ROLLBACK | 3 |
| Rutinas de paquetes que invoca | 34 |
| Triggers de base de datos habilitados | 40 de 60 |
| Tablas con columnas en el diccionario | 59 |

### Sentencias SQL en el código de la forma

| Sentencia | Cantidad |
|---|---|
| INSERT | 24 |
| UPDATE | 16 |
| DELETE o MERGE | 4 |
| SELECT | 71 |

### Tablas que escribe el código (19)

| Tabla | INSERT | UPDATE | DELETE | SELECT | Bloque base | Triggers de BD habilitados |
|---|---|---|---|---|---|---|
| CNCPTOS_DTLLE_RCBOS | 6 | - | - | 1 | - | 2 de 3 |
| DIRECCIONES | 2 | 3 | - | 8 | DIR, DRCCNES | 2 de 3 |
| RCBOS_CJA | 2 | 3 | - | 1 | - | 4 de 6 |
| AEW_ESTUDIOS | 1 | 1 | 1 | 2 | - | - |
| ARRNDTRIOS | - | 2 | 1 | 5 | ARR | 2 de 4 |
| DTLLES_RCBOS_CJA | 2 | 1 | - | 2 | - | 2 de 3 |
| FCTRCION_SLCTDES | 2 | 1 | - | 2 | - | 1 de 1 |
| NOTAS_CREDITO_CREAR | 1 | 1 | - | - | - | - |
| RELACION_FACTURAS_RCBOS | 2 | - | - | 1 | - | - |
| RLCION_RCBOS_CJA | 2 | - | - | - | - | 0 de 1 |
| SLCTDES_ESTDIOS | 1 | - | 1 | 1 | SES | 4 de 4 |
| AEW_DEUDORES | - | 1 | - | - | - | 1 de 1 |
| AUDTRIAS_SLCTDES | 1 | - | - | - | - | - |
| CNSCTVOS_SLCTUD | - | 1 | - | 2 | - | - |
| LQD_HNRRIOS | - | 1 | - | - | - | 1 de 1 |
| PRSNAS | 1 | - | - | - | - | 1 de 1 |
| RCBOS_CJA_NRCION | - | - | 1 | - | - | - |
| RSLTDOS_ARRNDTRIOS | 1 | - | - | 2 | - | 1 de 2 |
| SLCTDES_PRMTOR | - | 1 | - | - | - | - |

## Diseño y paquete generado

| Medida | Valor |
|---|---|
| Procedimientos | 69 |
| Operaciones públicas | 4 |
| Códigos de resultado | 33 |
| Decisiones abiertas del diseño | 17 |
| Cuerpo del paquete | 125 KB |
| Hallazgos de verify | 0 |
| Comentarios PENDIENTE en el código | 3 |

### Operaciones públicas

- `PRC_AMPLIACION_CANON`
- `PRC_TRASLADO`
- `PRC_EJECUTAR_NOVEDAD`
- `PRC_CONSULTAR_INMOBILIARIA`

## Calidad y costo

| Medida | Valor |
|---|---|
| Código corregido a mano | sin datos (generate guarda output/agente/; verify escribe output/correcciones_manuales.diff) |
| Invocaciones a agentes (fallidas) | 125 (0, 0%) |
| Minutos de agente | 66.8 |

## Preguntas abiertas

20 abiertas de 20 (sin contar las reglas implícitas). Responsable y prioridad son una sugerencia por palabras clave.

| Responsable | Alta | Media | Baja | Total |
|---|---|---|---|---|
| negocio | 3 | 5 | 0 | 8 |
| arquitectura | 2 | 8 | 0 | 10 |
| dba | 1 | 1 | 0 | 2 |
| otros | 0 | 0 | 0 | 0 |
| Total | 6 | 14 | 0 | 20 |

### Prioridad alta

| Ref | Responsable | Pregunta | Propuesta |
|---|---|---|---|
| D-01 | negocio | Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (9999) y liquidacion negativa (1009). La tabla 4.2 pone el 20% antes, pero el orquestador (RN-NEW-01) lo evalua despues de la validacion especifica. | Marcar el incremento al validar y resolver el aplazamiento tras la validacion completa, como en TS (RN-NEW-22): un rechazo prevalece sobre el aplazamiento. |
| D-05 | negocio | Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al estudio rechaza (1009) o deja saldo a favor, y si VPM/MPV validan rangos. La ruta de cobro no esta probada. | Rechazar con 1009, no validar rangos de VPM/MPV y que el consumidor decida el descuento; dejar el interruptor en 'S' hasta definirlo. |
| D-07 | arquitectura | Conteo de traslados completados (DA-16): supuesto sin confirmar. | Contar filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud, excluyendo SLC_NMRO_PLZA = 999, y rechazar con 1019 si son >= 2. |
| D-09 | negocio | USUARIO nulo: el requerimiento lo marca obligatorio pero sin codigo de rechazo. | Rechazar con 1012 en PRC_APLICAR_DEFAULTS_FIJOS porque alimenta auditoria y recibo. |
| D-12 | dba | NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACION.FUN_VALOR_IVA se asumen objetos de base de datos sin confirmar contra la base; NUMERACIONR consume la secuencia aunque haya ROLLBACK (huecos). | Confirmar existencia, firmas y permisos; aceptar los huecos de numeracion. |
| D-14 | arquitectura | Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_DEFAULT del requerimiento; el valor de ENTRADA CLASE/RAMO podria cambiar el filtro de PLZAS. | Usar CLASE y RAMO de la entrada (ya con default) como filtro de PLZAS, sin constantes duplicadas. |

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
- [Comparación con el paquete original](comparison_v4.md)
- [Código: PKG_NVDDES_SLCTDES.pkb](output/PKG_NVDDES_SLCTDES.pkb)
- [Código: PKG_NVDDES_SLCTDES.pks](output/PKG_NVDDES_SLCTDES.pks)
