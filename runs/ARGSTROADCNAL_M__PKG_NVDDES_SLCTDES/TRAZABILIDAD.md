# Trazabilidad de objetos: ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES

Generado el 2026-11-30 por la fase `trazabilidad` (sin LLM). Cruza el inventario de la forma, las reglas, el diseño, los objetos de la base y el `.pkb` generado. Es léxico: orienta la revisión.

## Resumen

- Tablas (48): Solo pantalla: 2, Fuera del alcance: 15, Usada por el paquete: 31
- Unidades de la forma (119): Implementada: 69, Descartada: 15, Sin reglas en esta corrida: 35
- Rutinas y triggers de la base que usa la forma (45): El paquete no la invoca: 18, La invoca el paquete: 9, La dispara también el paquete: 10, El paquete no la dispara: 8
- Paquetes hermanos considerados: ninguno

Categorías de tablas: *Usada por el paquete*; *Cubierta por la base* (la toca una rutina que el paquete invoca); *La usa el paquete hermano*; *Descartada* (solo la usan reglas descartadas o unidades en alcance sin reglas que apliquen); *Fuera del alcance* (la tocan unidades sin reglas en esta corrida); *Solo pantalla* (bloques o listas de valores); *Regla implementada sin usar la tabla*; *Sin cubrir* (la escribe una unidad con reglas que aplican, o la menciona una regla sin procedimiento, y nadie la cubre).

## Lo que hay que revisar

No hay tablas sin cubrir ni unidades con reglas que aplican sin procedimiento.

## Tablas

| Tabla | Categoría | Forma | Paquete | Cubierta por | Reglas que aplican | Reglas descartadas |
|---|---|---|---|---|---|---|
| A1000100 | Solo pantalla | - | - | - | - | - |
| AEW_DEUDORES | Fuera del alcance | UPDATE | - | - | - | - |
| AEW_ESTUDIOS | Fuera del alcance | DELETE, INSERT, SELECT, UPDATE | - | - | - | - |
| ANLSTAS | Usada por el paquete | SELECT | SELECT | - | RN-NEW-77 | - |
| ARRNDTRIOS | Usada por el paquete | DELETE, SELECT, UPDATE | SELECT | - | RN-NEW-20, RN-NEW-32 | - |
| AUDTRIAS_SLCTDES | Usada por el paquete | INSERT | SELECT | - | RN-NEW-32, RN-NEW-62, RN-TRA | - |
| CDGOS_RSLTDS | Usada por el paquete | - | SELECT | - | RN-APR, RN-NEW-64 | - |
| CG_REF_CODES | Usada por el paquete | SELECT | SELECT | NUMERACIONR.TRAE_SECUENCIA | RN-NEW-04, RN-NEW-41, RN-NEW-55, RN-NEW-74 | - |
| CNCPTOS_DTLLE_RCBOS | Usada por el paquete | INSERT, SELECT | INSERT, SELECT | - | RN-NEW-47, RN-NEW-48, RN-NEW-54, RN-NEW-55 | - |
| CNCPTOS_IMPSTOS | Usada por el paquete | - | SELECT | - | RN-39-IVA, RN-NEW-19 | - |
| CNCPTOS_RCDOS | Usada por el paquete | SELECT | SELECT | - | RN-39-IVA, RN-NEW-19, RN-NEW-47 | - |
| CNSCTVOS_SLCTUD | Fuera del alcance | SELECT, UPDATE | - | - | - | - |
| CNVRSION_TRNDOR | Usada por el paquete | SELECT | SELECT | - | RN-NEW-03 | - |
| DIRECCIONES | Usada por el paquete | INSERT, SELECT, UPDATE | MERGE, SELECT | - | RN-NEW-21, RN-NEW-31, RN-NEW-44, RN-NEW-62 | - |
| DIVISION_POLITICAS | Usada por el paquete | SELECT | SELECT | - | RN-NEW-21, RN-NEW-77 | - |
| DTLLES_RCBOS_CJA | Usada por el paquete | INSERT, SELECT, UPDATE | INSERT, SELECT | - | RN-NEW-46, RN-NEW-54, RN-NEW-55 | - |
| ESTADO_CTA_RCBOS | Fuera del alcance | SELECT | - | - | - | - |
| FCTRCION_SLCTDES | Usada por el paquete | INSERT, SELECT, UPDATE | INSERT, SELECT | - | RN-NEW-51, RN-NEW-52, RN-NEW-53 | RN-NEW-91 |
| HIST_LIMITES_COB_INDEM | Fuera del alcance | SELECT | - | - | - | - |
| IMPSTOS | Usada por el paquete | SELECT | SELECT | - | RN-39-IVA, RN-NEW-19, RN-NEW-60 | - |
| JURIDICOS | Fuera del alcance | SELECT | - | - | - | - |
| LOCALIDADES | Fuera del alcance | SELECT | - | - | - | - |
| LQD_HNRRIOS | Fuera del alcance | UPDATE | - | - | - | - |
| NOTAS_CREDITO_CREAR | Usada por el paquete | INSERT, UPDATE | INSERT | - | RN-044, RN-NEW-77 | - |
| PLZAS | Usada por el paquete | SELECT | SELECT | - | RN-003, RN-016, RN-017, RN-NEW-50, RN-NEW-52, RN-NEW-53 y 4 más | RN-03, RN-16, RN-17, RN-NEW-84, RN-NEW-85, RN-NEW-91 |
| PRMTROS | Usada por el paquete | SELECT | SELECT | - | RN-NEW-04, RN-NEW-60 | - |
| PRMTRS_FCTRCN | Usada por el paquete | SELECT | SELECT | - | RN-044, RN-NEW-77 | - |
| PRSNAS | Fuera del alcance | INSERT | - | - | - | - |
| PUNTOS_ATENCION_RADICACION | Solo pantalla | - | - | - | - | - |
| RCBOS_CJA | Usada por el paquete | INSERT, SELECT, UPDATE | INSERT, SELECT | - | RN-NEW-39, RN-NEW-41, RN-NEW-44, RN-NEW-54, RN-NEW-55 | - |
| RCBOS_CJA_NRCION | Usada por el paquete | DELETE | DELETE | - | RN-NEW-40 | - |
| RELACION_FACTURAS_RCBOS | Usada por el paquete | INSERT, SELECT | INSERT, SELECT | - | RN-NEW-51, RN-NEW-52, RN-NEW-53 | RN-NEW-91 |
| RLCION_RCBOS_CJA | Usada por el paquete | INSERT | INSERT | - | RN-NEW-49, RN-NEW-55 | - |
| ROLES_USRIOS | Fuera del alcance | SELECT | - | - | - | - |
| RSGOS_VGNTES | Usada por el paquete | SELECT | SELECT | - | RN-ASG | - |
| RSLTDOS_ARRNDTRIOS | Usada por el paquete | INSERT, SELECT | INSERT, SELECT, UPDATE | - | RN-20-AC, RN-NEW-32, RN-NEW-33, RN-NEW-34, RN-NEW-35, RN-NEW-36 y 3 más | RN-NEW-88 |
| RSLTDO_ESTDIO | Usada por el paquete | SELECT | DELETE, INSERT, SELECT | - | RN-20-AC, RN-20-LMI, RN-20-TS, RN-AC-APR, RN-APR, RN-LMI y 6 más | - |
| SEQ_NC_IND | Usada por el paquete | - | - | - | RN-NEW-77 | - |
| SLCTDES_ESTDIOS | Usada por el paquete | DELETE, INSERT, SELECT | SELECT, UPDATE | ASIGNAR_ANALISTA_UNIDAD | RN-005, RN-006, RN-008, RN-009, RN-045, RN-40 y 19 más | RN-007, RN-011, RN-38, RN-NEW-92 |
| SLCTDES_PRMTOR | Fuera del alcance | UPDATE | - | - | - | - |
| TIPOS_DOCUMENTO | Fuera del alcance | SELECT | - | - | - | - |
| UNDDES | Usada por el paquete | - | SELECT | - | RN-NEW-77 | - |
| VALIDA_CONTRON | Usada por el paquete | SELECT | SELECT | - | RN-01 | RN-001 |
| VLRES_ESTDIO_INVSA | Usada por el paquete | SELECT | SELECT | - | RN-039, RN-39-TAR, RN-NEW-14, RN-NEW-64 | RN-39 |
| V_DIVISION_POLITICAS | Fuera del alcance | SELECT | - | - | - | - |
| V_JURIDICOS | Usada por el paquete | - | SELECT | - | RN-NEW-71, RN-NEW-75, RN-NEW-76 | - |
| V_TIPOS_DOCUMENTO | Fuera del alcance | SELECT | - | - | - | - |
| V_TIPO_INMUEBLE | Fuera del alcance | SELECT | - | - | - | - |

## Unidades de la forma

| Unidad | Categoría | Procedimientos | Reglas que aplican | Descartadas: motivo |
|---|---|---|---|---|
| ABR_INSERTA_RCBO | Implementada | PRC_CALCULAR_CONCEPTOS_RECIBO, PRC_GENERAR_RECIBO, PRC_INSERTAR_CONCEPTOS_RECIBO, PRC_INSERTAR_DETALLE_RECIBO y 5 más | RN-044, RN-NEW-42, RN-NEW-43, RN-NEW-44, RN-NEW-45, RN-NEW-46 y 5 más | - |
| ACTIVAR_CONTROLES | Descartada | - | - | habilitar o deshabilitar campos de pantalla; en la API los campos aplicables están en la tabla de parámetros |
| ACTIVAR_CONTROLES | WHEN-VALIDATE-ITEM (SES.TMP_VLR_ESTDIOS) | Descartada | - | - | campo deshabilitado de pantalla; el estudio de la novedad lo calcula el paquete |
| CALCULAR_ESTUDIOS | Implementada | PRC_CALCULAR_BASE_ESTUDIO, PRC_CALCULAR_ESTUDIO_TOTAL, PRC_CARGAR_TARIFA_ESTUDIO | RN-038, RN-039, RN-NEW-13, RN-NEW-14 | duplicada de Q-020 (el IVA del estudio se lee de IMPSTOS, no de la cadena P_IMPUESTOS; sin IVA => 9999 RN-39) y 2 más |
| CAMBIO_ESTADO | Sin reglas en esta corrida | - | - | - |
| CAMBIO_INQUILINO | Sin reglas en esta corrida | - | - | - |
| CGDV$CHK_CHAR_REF_CODES | Sin reglas en esta corrida | - | - | - |
| CGTE$CHECK_CONSTRAINT_VIO | Sin reglas en esta corrida | - | - | - |
| CHECK_PACKAGE_FAILURE | Sin reglas en esta corrida | - | - | - |
| Commit implicito del bloque SES | Implementada | PRC_ACTUALIZAR_SOLICITUD | RN-NEW-30 | - |
| DAR_RESULTADO_PROVISIONAL | Implementada | PRC_REGISTRAR_REESTUDIO, PRC_REGISTRAR_RESULTADO, PRC_VALIDAR_ARRENDATARIOS | RN-NEW-33, RN-NEW-34, RN-NEW-35 | - |
| IMPUESTOS | Sin reglas en esta corrida | - | - | - |
| IMPUESTOS.CalcPgoSol | Implementada | PRC_CALCULAR_CONCEPTOS_RECIBO | RN-NEW-19 | - |
| KEY-COMMIT | Implementada | PRC_EJECUTAR_BLINDADO, PRC_GENERAR_RECIBO, PRC_LOG, PRC_PROCESAR_NOVEDAD y 6 más | RN-003, RN-NEW-18, RN-NEW-39, RN-NEW-52, RN-NEW-53, RN-NEW-54 y 2 más | describe ramas de otras novedades (RI, AV, AD, RC, RE) en las que AC/TS no entran; sin efecto de negocio y 2 más |
| KEY-COMMIT / SALIDA | Descartada | - | - | reemplazada por Q-050 (la conexión con Tronador se valida solo cuando hay cobro, código 2001) |
| KEY-COMMIT | WHEN-VALIDATE-ITEM (DATOS.REA_PUNTO_ATENCION) | Descartada | - | - | reemplazada por Q-002 (punto de atención con default '01'; 1002 solo como salvaguarda) |
| KEY-NEXT-ITEM (SES.LIQ_NO) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (SES.SES_ESTRATEGIA) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (SES.SES_NMRO_PLZA) | Sin reglas en esta corrida | - | - | - |
| MENSAJE_ERRORES | Sin reglas en esta corrida | - | - | - |
| MENSAJE_INFORMATIVOS | Sin reglas en esta corrida | - | - | - |
| ON-CHECK-DELETE-MASTER (SES) | Sin reglas en esta corrida | - | - | - |
| ON-ERROR (SES) | Sin reglas en esta corrida | - | - | - |
| ON-POPULATE-DETAILS (SES) | Sin reglas en esta corrida | - | - | - |
| POST-QUERY (SES) | Implementada | PRC_CARGAR_SOLICITUD, PRC_OBTENER_NUMERACION_RECIBO | RN-NEW-12, RN-NEW-40 | - |
| POST-UPDATE (SES) | Sin reglas en esta corrida | - | - | - |
| PRC_EXISTE_DRCCION | Sin reglas en esta corrida | - | - | - |
| PRE-BLOCK (SES) | Sin reglas en esta corrida | - | - | - |
| PRE-DELETE (SES) | Sin reglas en esta corrida | - | - | - |
| PRE-FORM | Sin reglas en esta corrida | - | - | - |
| PRE-INSERT (SES) | Sin reglas en esta corrida | - | - | - |
| PRE-QUERY (SES) | Sin reglas en esta corrida | - | - | - |
| PRE-UPDATE (SES) | Implementada | PRC_ACTUALIZAR_SOLICITUD, PRC_CALCULAR_CAMPOS_SOLICITUD | RN-005, RN-045, RN-NEW-23, RN-NEW-24, RN-NEW-25, RN-NEW-26 y 2 más | - |
| PRE99FORM | Sin reglas en esta corrida | - | - | - |
| QUERY_MASTER_DETAILS | Sin reglas en esta corrida | - | - | - |
| REQ 1 / 5.3.1 escenario 12 | Implementada | PRC_AMPLIACION_CANON, PRC_EJECUTAR_BLINDADO, PRC_EJECUTAR_NOVEDAD, PRC_TRASLADO | RN-NEW-59 | - |
| REQ 1 / 8.4 / 10.5 | Implementada | PRC_PROCESAR_NOVEDAD | RN-NEW-62 | - |
| REQ 1 / 9.1 | Implementada | PRC_EJECUTAR_AC, PRC_EJECUTAR_APLAZAMIENTO, PRC_EJECUTAR_BLINDADO, PRC_EJECUTAR_TS y 1 más | RN-NEW-56 | - |
| REQ 10.1 | Descartada | - | - | duplicada de R-016 |
| REQ 10.2 | Implementada | PRC_CARGAR_TARIFA_ESTUDIO | RN-39-TAR | duplicada de R-020 (misma fórmula; tasa de IVA como fracción 0,19 en NUMBER(5,2)) |
| REQ 10.3 | Implementada | PRC_CALCULAR_ESTUDIO_NOVEDAD | RN-40 | - |
| REQ 10.4 / 9.2 | Implementada | PRC_RESOLVER_DESCUENTO | RN-NEW-17 | - |
| REQ 10.5 | Implementada | PRC_CALCULAR_CAMPOS_SOLICITUD | RN-NEW-29 | - |
| REQ 10.5 / 10.7 | Descartada | - | - | duplicada de R-046 (y de R-038, R-041, R-042, R-043, R-045 que detallan las columnas persistidas) |
| REQ 10.6 / 13.3 | Implementada | PRC_GENERAR_RECIBO | RN-NEW-55 | duplicada de R-063 (y R-065 para el caso con liquidación en cero) |
| REQ 11 | Implementada | PRC_OBTENER_NOMBRE_INMOBILIARIA, PRC_VALIDAR_POLIZA_INMOBILIARIA | RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-NEW-75 | - |
| REQ 12 | Implementada | PRC_EJECUTAR_NOVEDAD | RN-NEW-70 | - |
| REQ 13.2 | Implementada | PRC_RESOLVER_DESCUENTO | RN-NEW-63 | - |
| REQ 13.4 / 13.5 | Implementada | PRC_CALCULAR_CONCEPTOS_RECIBO, PRC_CARGAR_IVA_ESTUDIO | RN-NEW-60 | - |
| REQ 2 | Implementada | PRC_AMPLIACION_CANON, PRC_EJECUTAR_NOVEDAD, PRC_SET_ERROR, PRC_SET_OK y 1 más | RN-NEW-65, RN-NEW-66, RN-NEW-67, RN-NEW-68 | - |
| REQ 2 / 11 | Implementada | PRC_CONSULTAR_INMOBILIARIA | RN-NEW-71 | - |
| REQ 3.1 / 3.1.1 C | Implementada | PRC_RESOLVER_DESCUENTO | RN-NEW-06 | - |
| REQ 3.1 / 3.3.2 | Implementada | PRC_ACTUALIZAR_DIRECCION | RN-NEW-31 | - |
| REQ 3.1.1 / 3.3 | Implementada | PRC_APLICAR_DEFAULTS_FIJOS, PRC_VALIDAR_AC_POLIZA_CANON, PRC_VALIDAR_TS_POLIZA_DESTINO | RN-NEW-07 | - |
| REQ 3.1.1 / 5.1 | Implementada | PRC_APLICAR_DEFAULTS_FIJOS | RN-02 | - |
| REQ 3.1.1 A | Implementada | PRC_APLICAR_DEFAULTS_FIJOS | RN-NEW-02 | - |
| REQ 3.1.1 B | Implementada | PRC_DERIVAR_OFICINA_CIUDAD_TESO | RN-NEW-04 | - |
| REQ 3.1.1 B / 5.1 | Implementada | PRC_DERIVAR_CONVERSION_TRONADOR | RN-NEW-03 | - |
| REQ 3.1.1 C | Implementada | PRC_APLICAR_DEFAULTS_OPERACION | RN-NEW-05 | - |
| REQ 3.1.2 | Implementada | PRC_APLICAR_DEFAULTS_FIJOS | RN-GRP | - |
| REQ 3.3.1 / 4.2 / 9.7 | Implementada | PRC_CARGAR_RESULTADO_ANTERIOR, PRC_EJECUTAR_AC, PRC_INSERTAR_RESULTADO_NUEVO, PRC_REGISTRAR_RESULTADO | RN-NEW-36 | - |
| REQ 3.3.2 / 4.3 / 4.5.4 | Implementada | PRC_DETERMINAR_RESULTADO_TS, PRC_EJECUTAR_TS, PRC_INSERTAR_RESULTADO_NUEVO | RN-TS-OK | - |
| REQ 4.1 / 5.1 | Implementada | PRC_CARGAR_SOLICITUD | RN-NEW-09 | - |
| REQ 4.1 / 5.3.3 | Implementada | PRC_PROCESAR_NOVEDAD, PRC_VALIDAR_AC, PRC_VALIDAR_TS | RN-NEW-01 | - |
| REQ 4.2 (10) / 10.2 | Descartada | - | - | duplicada de R-018 (R-018 adaptada ya rechaza con 1011 cuando no hay tarifa) |
| REQ 4.2 (10b) / 10.2 | Implementada | PRC_CARGAR_IVA_ESTUDIO | RN-39-IVA | - |
| REQ 4.2 (11) / 13.2 | Implementada | PRC_CALCULAR_LIQUIDACION | RN-41 | - |
| REQ 4.2 (6) | Implementada | PRC_VALIDAR_AC_APROBADO | RN-AC-APR | - |
| REQ 4.2 (6-bis) / 4.3 (7) | Implementada | PRC_VALIDAR_RADICACION | RN-RAD | - |
| REQ 4.2 (7) | Implementada | PRC_VALIDAR_AC_POLIZA_CANON | RN-NEW-11 | - |
| REQ 4.2 (8) / 5.1 | Implementada | PRC_VALIDAR_AC_POLIZA_CANON | RN-06 | - |
| REQ 4.2 (9) / 5.1 | Implementada | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO | RN-20-AC | - |
| REQ 4.2 / 4.3 | Implementada | PRC_VALIDAR_RESULTADO_PREVIO | RN-NEW-10 | - |
| REQ 4.2 / 4.3 / 6 | Implementada | PRC_VALIDAR_ASEGURABILIDAD | RN-ASG | - |
| REQ 4.3 (10) | Descartada | - | - | duplicada de R-032 (el código 1008 se aplica al implementar R-032) |
| REQ 4.3 (11, 14) / 4.5.4 | Implementada | PRC_CALCULAR_INCREMENTO, PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO | RN-20-TS | - |
| REQ 4.3 (13) / 8.2 | Implementada | PRC_VALIDAR_TS_DIRECCION | RN-NEW-21 | - |
| REQ 4.3 (14b) | Implementada | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO | RN-LMI | - |
| REQ 4.3 (14c) | Implementada | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO | RN-20-LMI | - |
| REQ 4.3 (3) / 12 | Implementada | PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN | RN-BRK, RN-INM | - |
| REQ 4.3 (6) / 4.4 | Implementada | PRC_VALIDAR_TS_APROBACION | RN-APR | - |
| REQ 4.3 (8) | Implementada | PRC_VALIDAR_TS_TRASLADOS | RN-TRA | - |
| REQ 4.3 (9) | Descartada | - | - | duplicada de R-031 (el código 1007 se aplica al implementar R-031) |
| REQ 4.5.1 | Implementada | PRC_CARGAR_RESULTADO_ANTERIOR, PRC_INSERTAR_RESULTADO_NUEVO | RN-NEW-37 | - |
| REQ 4.5.2 / 5.2 | Implementada | PRC_CARGAR_RESULTADO_ANTERIOR, PRC_DETERMINAR_RESULTADO_TS, PRC_EJECUTAR_TS, PRC_INSERTAR_RESULTADO_NUEVO | RN-TS-GRP | - |
| REQ 4.5.3 | Implementada | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_DETERMINAR_RESULTADO_TS, PRC_PROCESAR_NOVEDAD, PRC_VALIDAR_TS | RN-NEW-22 | - |
| REQ 5.1 | Descartada | - | - | duplicada de R-003 (el código de resultado 1003 se aplica al implementar R-003) |
| REQ 5.1 / 13.3 | Implementada | PRC_OBTENER_NUMERACION_RECIBO | RN-NEW-41 | - |
| REQ 5.2 / 7.3 | Implementada | PRC_ELIMINAR_RESULTADO_ANTERIOR, PRC_INSERTAR_RESULTADO_NUEVO, PRC_MARCAR_RESULTADO_DEFINITIVO, PRC_REGISTRAR_REESTUDIO y 1 más | RN-NEW-32 | - |
| REQ 5.3.1 escenario 2 | Implementada | PRC_APLICAR_DEFAULTS_FIJOS, PRC_EJECUTAR_NOVEDAD | RN-NEW-08 | - |
| REQ 5.3.1 escenario 9 | Implementada | PRC_VALIDAR_ARRENDATARIOS | RN-NEW-20 | - |
| REQ 8.1 / 5.1 | Implementada | PRC_EJECUTAR_BLINDADO, PRC_VALIDAR_TRONADOR | RN-01 | - |
| REQ 8.2 / 11 | Implementada | PRC_CONSULTAR_INMOBILIARIA, PRC_OBTENER_NOMBRE_INMOBILIARIA | RN-NEW-76 | - |
| REQ 8.2 / 8.3 | Implementada | PRC_REASIGNAR_ANALISTA, PRC_REGISTRAR_DOCUMENTO_TRONADOR | RN-NEW-77 | - |
| REQ 9.2 / 13.1 | Implementada | PRC_RESOLVER_DESCUENTO | RN-NEW-61 | - |
| REQ 9.3 / 5.2 | Implementada | PRC_MARCAR_RESULTADO_DEFINITIVO, PRC_REGISTRAR_RESULTADO | RN-NEW-38 | - |
| REQ 9.4 / 12 | Implementada | FUN_CATEGORIA, PRC_EJECUTAR_NOVEDAD | RN-NEW-69 | - |
| REQ 9.6 / 9.7 | Implementada | PRC_CARGAR_TARIFA_ESTUDIO | RN-NEW-64 | - |
| RETDESCCONCPTO | Sin reglas en esta corrida | - | - | - |
| SALIDA | Sin reglas en esta corrida | - | - | - |
| SUMATOTAL | Implementada | PRC_CALCULAR_LIQUIDACION | RN-041-MPV, RN-041-OTRO, RN-041-VPM | reemplazada por Q-025 (liquidación negativa se rechaza con 1009) |
| VALIDAR_ESTADO | Sin reglas en esta corrida | - | - | - |
| VERRECBAN | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (SES.DIR_ESTUDIO) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (SES.HIST_LIM) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (SES.L_POLIZA) | Descartada | - | - | botón y LOV de pantalla |
| WHEN-BUTTON-PRESSED (SES.REGRESAR) | Sin reglas en esta corrida | - | - | - |
| WHEN-LIST-CHANGED (SES.TMP_TPO_SLCTUD) | Sin reglas en esta corrida | - | - | - |
| WHEN-LIST-CHANGED (SES.TMP_TPO_SLCTUD) | ACTIVAR_CONTROLES | WHEN-NEW-BLOCK-INSTANCE (SES) | KEY-COMMIT | Descartada | - | - | bandera GLOBAL.TERMINA_BIEN de pantalla; en la API el flujo de éxito/error lo da el código de resultado |
| WHEN-VALIDATE-ITEM (DATOS.REA_PUNTO_ATENCION) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (SES.LIQ_NO) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) | Implementada | PRC_APLICAR_DEFAULTS_OPERACION, PRC_CALCULAR_ESTUDIO_NOVEDAD, PRC_REASIGNAR_ANALISTA | RN-006, RN-NEW-15, RN-NEW-16 | reemplazada por Q-017 (en AC el canon <= 0 se rechaza con 1005; ya no se restaura el valor anterior) |
| WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION) | Implementada | PRC_APLICAR_DEFAULTS_OPERACION | RN-008, RN-009 | duplicada de R-012 (el recálculo del estudio y total se ejecuta una sola vez en la API) |
| WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) | Implementada | PRC_VALIDAR_TS_POLIZA_DESTINO | RN-016, RN-017 | - |
| WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) | KEY-COMMIT | Descartada | - | - | efecto colateral de la variable :ESTADO de pantalla; conflicto: la forma evalúa R-003 con la póliza destino, el requerimiento evalúa 1003 so |
| WHEN-VALIDATE-ITEM (SES.TIPO) | Descartada | - | - | evento de pantalla al cambiar el concepto; en la API el concepto lo fija Q-026 o lo envía el consumidor |
| WHEN-VALIDATE-ITEM (SES.TMP_VLOR_DESCTO) | Descartada | - | - | duplicada de Q-007 (descuento nulo o <= 0 se normaliza a 0) y 1 más |
| WHEN-VALIDATE-ITEM (SES.TMP_VLR_ESTDIOS) | Sin reglas en esta corrida | - | - | - |
| WHEN9NEW9BLOCK9INSTANCE (SES) | Sin reglas en esta corrida | - | - | - |

## Rutinas y triggers de la base que usa la forma

| Objeto | Tipo | Estado | Categoría | Detalle |
|---|---|---|---|---|
| NUMERACIONR.BORRAR_RELACION | rutina_paquete | DESCONOCIDO | El paquete no la invoca | POST-QUERY (SES) |
| NUMERACIONR.INSERTA_NUMERO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | POST-QUERY (SES) |
| NUMERACIONR.TRAE_NUMERO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | POST-QUERY (SES) |
| NUMERACIONR.TRAE_SECUENCIA | rutina_paquete | DESCONOCIDO | La invoca el paquete | POST-QUERY (SES) |
| NUMERACIONR.TRAE_SECUENCIA | rutina_paquete | DESCONOCIDO | La invoca el paquete | POST-QUERY (SES) |
| PKG_TERCEROS_WRAPPER.CREA_TERCERO_JURIDICO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | INSERTAR_TERCERO |
| PKG_TERCEROS_WRAPPER.CREA_TERCERO_NATURAL | rutina_paquete | DESCONOCIDO | El paquete no la invoca | INSERTAR_TERCERO |
| PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION | rutina_paquete | DESCONOCIDO | La invoca el paquete | ABR_INSERTA_RCBO |
| PK_INTER_TESO_SAI_INT.DET_CONCEPTO | rutina_paquete | DESCONOCIDO | La invoca el paquete | ABR_INSERTA_RCBO |
| PK_INTER_TESO_SAI_INT.NUEVO_DOCU | rutina_paquete | DESCONOCIDO | La invoca el paquete | ABR_INSERTA_RCBO |
| PK_INTER_TESO_SAI_INT.PROCESADO_SAI | rutina_paquete | DESCONOCIDO | El paquete no la invoca | VALIDAR_ESTADO |
| PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO | rutina_paquete | DESCONOCIDO | La invoca el paquete | ABR_INSERTA_RCBO |
| PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | VALIDAR_ESTADO |
| PK_TERCEROS.CLIENTE_RESTRINGIDO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (ARR.ARR_NMRO_IDNTFCCION) |
| PK_TERCEROS.F_DIRECCION_D | rutina_paquete | DESCONOCIDO | El paquete no la invoca | CONSULTAR_TERCERO_ANT |
| PK_TERCEROS.F_DIRECCION_TERCERO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | CONSULTAR_TERCERO_ANT |
| PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (DIR.DI_DIRECCION) |
| PK_TERCEROS.F_NOMBRES | rutina_paquete | DESCONOCIDO | La invoca el paquete | POST-QUERY (SES) |
| PK_TERCEROS.PRC_DIRECCIONES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | CONSULTAR_TERCERO_ANT |
| PK_TERCEROS.PRC_VALIDAR_DIRECCION | rutina_paquete | DESCONOCIDO | La invoca el paquete | WHEN-VALIDATE-ITEM (DIR.DI_DIRECCION) |
| ASIGNAR_ANALISTA_UNIDAD | rutina_suelta | DESCONOCIDO | La invoca el paquete | WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) |
| BUSCAR_ANTERIOR | rutina_suelta | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (ARR.ARR_NMRO_IDNTFCCION) |
| DIGITO_CHEQUEO | rutina_suelta | DESCONOCIDO | El paquete no la invoca | CREAR_PERSONA |
| INSERTA_LOG_AUDITORIA | rutina_suelta | DESCONOCIDO | El paquete no la invoca | INSERTAR_TERCERO |
| JURIDICO_ANALISIS | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PRE-INSERT (ARR) |
| VERIFICAR_ASEGURABILIDAD | rutina_suelta | DESCONOCIDO | El paquete no la invoca | POST-TEXT-ITEM (ARR.ARR_NMRO_IDNTFCCION) |
| VERIFICAR_ESPECIAL | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PRE-INSERT (ARR) |
| ACTUALIZA_PGO | trigger | ENABLED | La dispara también el paquete | SLCTDES_ESTDIOS (UPDATE, INSERT, DELETE) |
| ADTRIA_BRRDO_SLCTDES | trigger | ENABLED | El paquete no la dispara | ARRNDTRIOS (UPDATE, DELETE) |
| CP_ESTADOCTARCBOS | trigger | ENABLED | La dispara también el paquete | CNCPTOS_DTLLE_RCBOS (INSERT, DELETE, UPDATE) |
| TRG_ACTUALIZA_SCRSL | trigger | ENABLED | La dispara también el paquete | DTLLES_RCBOS_CJA (INSERT) |
| TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI | trigger | ENABLED | La dispara también el paquete | SLCTDES_ESTDIOS (INSERT, UPDATE) |
| TRG_CNCPTOS_DTLLE_RCBOS_CRM | trigger | ENABLED | La dispara también el paquete | CNCPTOS_DTLLE_RCBOS (INSERT, UPDATE, DELETE) |
| TRG_DESTINO_TIPO | trigger | ENABLED | La dispara también el paquete | SLCTDES_ESTDIOS (UPDATE) |
| TRG_DIRECCIONES | trigger | ENABLED | El paquete no la dispara | DIRECCIONES (UPDATE, DELETE) |
| TRG_DRCCNES_SNSTROS_RN | trigger | ENABLED | El paquete no la dispara | DIRECCIONES (UPDATE) |
| TRG_DTLLES_RCBOS_CJA_CRM | trigger | ENABLED | La dispara también el paquete | DTLLES_RCBOS_CJA (INSERT, UPDATE, DELETE) |
| TRG_PGOS_CNCRSO | trigger | ENABLED | El paquete no la dispara | RCBOS_CJA (UPDATE) |
| TRG_PRSNAS_CRM | trigger | ENABLED | El paquete no la dispara | PRSNAS (INSERT) |
| TRG_RCBOS_CJA_CRM | trigger | ENABLED | La dispara también el paquete | RCBOS_CJA (INSERT, UPDATE, DELETE) |
| TRG_RECUADO_EMP | trigger | ENABLED | El paquete no la dispara | RCBOS_CJA (UPDATE) |
| TRI_ESTDO_PGO | trigger | ENABLED | La dispara también el paquete | FCTRCION_SLCTDES (INSERT, UPDATE) |
| TR_CNV_SOLICITUDES | trigger | ENABLED | El paquete no la dispara | SLCTDES_ESTDIOS (INSERT) |
| TR_NUEVA | trigger | ENABLED | El paquete no la dispara | ARRNDTRIOS (INSERT) |
| UPD_ESTADOCTARCBOS | trigger | ENABLED | La dispara también el paquete | RCBOS_CJA (INSERT, UPDATE) |
