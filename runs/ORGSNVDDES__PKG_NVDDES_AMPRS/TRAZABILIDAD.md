# Trazabilidad de objetos: ORGSNVDDES__PKG_NVDDES_AMPRS

Generado el 2026-11-30 por la fase `trazabilidad` (sin LLM). Cruza el inventario de la forma, las reglas, el diseño, los objetos de la base y el `.pkb` generado. Es léxico: orienta la revisión.

## Resumen

- Tablas (59): Usada por el paquete: 48, Fuera del alcance: 6, Cubierta por la base: 4, Regla implementada sin usar la tabla: 1
- Unidades de la forma (134): Implementada: 64, Sin reglas en esta corrida: 55, Descartada: 15
- Rutinas y triggers de la base que usa la forma (128): La invoca el paquete: 33, El paquete no la invoca: 44, La dispara también el paquete: 41, El paquete no la dispara: 10
- Paquetes hermanos considerados: ninguno

Categorías de tablas: *Usada por el paquete*; *Cubierta por la base* (la toca una rutina que el paquete invoca); *La usa el paquete hermano*; *Descartada* (solo la usan reglas descartadas o unidades en alcance sin reglas que apliquen); *Fuera del alcance* (la tocan unidades sin reglas en esta corrida); *Solo pantalla* (bloques o listas de valores); *Regla implementada sin usar la tabla*; *Sin cubrir* (la escribe una unidad con reglas que aplican, o la menciona una regla sin procedimiento, y nadie la cubre).

## Lo que hay que revisar

No hay tablas sin cubrir ni unidades con reglas que aplican sin procedimiento.

### Reglas implementadas sin usar la tabla que mencionan (revisión ligera)

La regla tiene procedimiento, pero el paquete no nombra la tabla. Suele ser correcto (por ejemplo, traducir el error de una llave foránea o una guarda que el diseño cumple por construcción); conviene confirmarlo.

| Tabla | Reglas | Operaciones en la forma |
|---|---|---|
| PRSNAS | RN-NEW-07 | - |

## Tablas

| Tabla | Categoría | Forma | Paquete | Cubierta por | Reglas que aplican | Reglas descartadas |
|---|---|---|---|---|---|---|
| AJSTES_SNSTROS | Usada por el paquete | INSERT, UPDATE | INSERT, UPDATE | - | RN-NEW-67 | - |
| AMNTOS_SNSTROS | Fuera del alcance | SELECT | - | - | - | - |
| AMPROS_PRDCTO | Usada por el paquete | SELECT | SELECT | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO, PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_OPERACION.FUN_SERVICIO_ASISTENCIA y 3 más | RN-026-CI, RN-026-DIR, RN-NEW-01, RN-NEW-15, RN-NEW-24, RN-NEW-54 y 3 más | R-G1-003 |
| AMPROS_SNSTROS | Usada por el paquete | SELECT | SELECT | - | RN-030 | - |
| ARRNDTRIOS | Usada por el paquete | SELECT | SELECT | INMUEBLE, PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL | RN-005, RN-NEW-04, RN-NEW-86 | - |
| AVSOS_SNSTROS | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | NOVEDAD_JURIDICO_AMPARO, PKG_OPERACION.PRC_VALIDA_MANUAL, SUSPENSION_PAGOS_RETIRO | RN-013, RN-030, RN-NEW-76, RN-NEW-77, RN-NEW-78 | - |
| CG_REF_CODES | Usada por el paquete | SELECT | SELECT | - | RN-NEW-01, RN-NEW-06 | R-G1-009, R-G1-091 |
| CLSE_PLZAS | Usada por el paquete | - | SELECT | - | RN-NEW-04 | R-G1-003 |
| CNSCTVOS_EXTRCTOS | Usada por el paquete | SELECT | SELECT | CERTIFICADOS, PKG_OPERACION.PRC_VALIDA_MANUAL | RN-NEW-41 | - |
| CNV_CONVENIO_PARTICULAR | Usada por el paquete | - | SELECT | - | RN-NEW-03, RN-NEW-21 | - |
| CNV_RADICACIONES | Usada por el paquete | SELECT | SELECT | - | RN-NEW-03, RN-NEW-21 | - |
| CRTFCDOS | Usada por el paquete | INSERT, SELECT, UPDATE | INSERT, SELECT, UPDATE | ACTUALIZAR_TASA, CERTIFICADOS, PKG_OPERACION.PRC_DEV_PRIMAS y 2 más | RN-NEW-16, RN-NEW-41, RN-NEW-80, RN-NEW-82, RN-NEW-83 | - |
| DATOS_CONTRATOS | Usada por el paquete | SELECT | SELECT | PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO | RN-NEW-47 | - |
| DDAS_ARRNDTRIOS | Usada por el paquete | UPDATE | UPDATE | - | RN-NEW-76 | - |
| DDAS_VGNTES_ARRNDMNTOS | Usada por el paquete | SELECT | SELECT | NOVEDAD_JURIDICO_AMPARO | RN-NEW-76 | - |
| DIRECCIONES | Usada por el paquete | INSERT, SELECT, UPDATE | INSERT, SELECT, UPDATE | INMUEBLE, PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA | RN-005, RN-NEW-04, RN-NEW-06, RN-NEW-07, RN-NEW-32, RN-NEW-46 y 4 más | - |
| DTLLE_DCMNTOS_SNSTRO | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | - | RN-NEW-74 | - |
| FCHAS_PGO | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_VALIDA_MANUAL | RN-NEW-16 | - |
| HIST_LIMITES_COB_INDEM | Usada por el paquete | INSERT, SELECT | INSERT, SELECT | - | RN-NEW-75 | - |
| LMTES_IND_RSGOS | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | - | RN-NEW-79 | - |
| LQDCNES | Cubierta por la base | DELETE, INSERT, SELECT, UPDATE | - | BORRAR_LIQUIDACION_NEG | RN-NEW-78 | - |
| LQDCNES_DTLLE | Usada por el paquete | DELETE, INSERT, SELECT, UPDATE | SELECT, UPDATE | BORRAR_LIQUIDACION_NEG, PR_CORREGIR_LIQUIDACION, VERIFICAR_FACTURA_N | RN-NEW-77, RN-NEW-78 | - |
| NVDDES | Usada por el paquete | INSERT | INSERT | PKG_OPERACION.PRC_DEV_PRIMAS, PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA | RN-NEW-58 | - |
| NVDDES_CTA | Usada por el paquete | DELETE, INSERT, UPDATE | DELETE, INSERT, UPDATE | - | RN-NEW-44, RN-NEW-61 | - |
| OBJCNES_SNSTROS | Fuera del alcance | SELECT | - | - | - | - |
| ORDNES_PGO | Fuera del alcance | INSERT, UPDATE | - | - | - | - |
| PD_NOVEDADES_SEGURO | Usada por el paquete | INSERT | INSERT | - | RN-012, RN-NEW-30, RN-NEW-47, RN-NEW-50, RN-NEW-51, RN-NEW-52 y 7 más | - |
| PLZAS | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | ACTUALIZAR_TASA, BUSCAR_CERTIFICADO, CERTIFICADOS y 2 más | RN-002, RN-003, RN-004, RN-017, RN-018, RN-020 y 8 más | R-G1-091 |
| PRMTROS | Usada por el paquete | SELECT | SELECT | ACTUALIZAR_TASA, PKG_OPERACION.PRC_DEV_PRIMAS, PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA y 2 más | RN-008, RN-NEW-46, RN-NEW-81, RN-NEW-83 | - |
| PRSNAS | Regla implementada sin usar la tabla | - | - | - | RN-NEW-07 | - |
| RCHZOS_NVDDES | Usada por el paquete | SELECT | SELECT | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO | RN-NEW-39, RN-NEW-54, RN-NEW-60, RN-NEW-65, RN-NEW-69 | - |
| RETIROS_SEGURO_COBERTURA | Usada por el paquete | SELECT | SELECT | - | RN-NEW-29 | - |
| RSGOS_RCBOS | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_VALIDA_MANUAL | RN-NEW-05, RN-NEW-07 | - |
| RSGOS_RCBOS_AMPRO | Usada por el paquete | SELECT | SELECT | - | RN-047 | R-G1-175 |
| RSGOS_RCBOS_AVLOR | Usada por el paquete | SELECT | SELECT | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO | RN-NEW-12, RN-NEW-84 | - |
| RSGOS_RCBOS_NITS | Fuera del alcance | INSERT, SELECT | - | - | - | - |
| RSGOS_RCBOS_NVDAD | Usada por el paquete | DELETE, SELECT | DELETE, SELECT | FECHA_INGRESO_SEG, FECHA_RETIRO_SEG, PKG_OPERACION.PRC_VALIDA_MANUAL | RN-019, RN-028, RN-029, RN-NEW-09, RN-NEW-10, RN-NEW-29 y 4 más | RN-019 |
| RSGOS_RCBOS_NVLOR | Usada por el paquete | SELECT | SELECT | - | RN-NEW-10 | - |
| RSGOS_VGNTES | Usada por el paquete | DELETE, SELECT | DELETE, SELECT | ACTUALIZAR_TASA, PKG_OPERACION.PRC_VALIDA_MANUAL | RN-021, RN-039, RN-NEW-02, RN-NEW-05, RN-NEW-07, RN-NEW-09 y 3 más | - |
| RSGOS_VGNTES_AMPRO | Usada por el paquete | DELETE, SELECT | DELETE, SELECT | ACTUALIZAR_TASA, FECHA_RETIRO_SEG, INMUEBLE y 4 más | RN-015, RN-026-CI, RN-026-DIR, RN-047, RN-NEW-26, RN-NEW-55 y 1 más | R-G1-175 |
| RSGOS_VGNTES_AVLOR | Usada por el paquete | DELETE, SELECT | DELETE, SELECT | PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP, PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL y 2 más | RN-026-CI, RN-028, RN-NEW-02, RN-NEW-12, RN-NEW-15, RN-NEW-54 y 3 más | R-G1-059 |
| RSGOS_VGNTES_CNTRTOS | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | - | RN-NEW-74 | - |
| RSGOS_VGNTES_NITS | Usada por el paquete | DELETE, INSERT, SELECT | DELETE | - | RN-NEW-59 | - |
| RSGOS_VGNTES_NVDDES | Usada por el paquete | DELETE, INSERT, SELECT, UPDATE | DELETE, INSERT, SELECT, UPDATE | ACTUALIZAR_TASA, FECHA_INGRESO_SEG, INMUEBLE y 3 más | RN-011, RN-029, RN-NEW-09, RN-NEW-43, RN-NEW-58, RN-NEW-59 y 4 más | - |
| RSGOS_VGNTES_NVLOR | Usada por el paquete | DELETE, INSERT, SELECT | DELETE, SELECT | - | RN-NEW-09, RN-NEW-59 | - |
| RSGOS_VGNTES_VLRES | Usada por el paquete | DELETE | DELETE | - | RN-NEW-59 | - |
| RSLTDOS_ARRNDTRIOS | Cubierta por la base | SELECT | - | PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| SCRSL | Cubierta por la base | SELECT | - | FUN_CIUDADES_AUTORIZADAS | RN-NEW-48 | - |
| SLCTDES_ESTDIOS | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | ACTUALIZAR_TASA, PKG_OPERACION.PRC_VALIDA_MANUAL | RN-022, RN-NEW-04, RN-NEW-45, RN-NEW-86 | - |
| SLCTDES_VGNTES | Usada por el paquete | DELETE | DELETE | - | RN-NEW-59 | - |
| SSPNSNES_SNSTROS | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | SUSPENSION_PAGOS_RETIRO | RN-NEW-76, RN-NEW-77 | - |
| TRFA_AMPROS_PRDCTO | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_DEV_PRIMAS, PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA, PKG_OPERACION.PRC_LIQUIDACION y 2 más | RN-NEW-81 | R-G1-175 |
| VLRES_AMPRO_PRDCTO | Usada por el paquete | - | SELECT | - | RN-NEW-12 | - |
| VLRES_DDAS | Fuera del alcance | INSERT, SELECT, UPDATE | - | - | - | - |
| VLRES_LQDCION | Cubierta por la base | DELETE, INSERT, SELECT, UPDATE | - | BORRAR_LIQUIDACION_NEG, PR_CORREGIR_LIQUIDACION | RN-NEW-77, RN-NEW-78 | - |
| VLRES_PRDCTO | Usada por el paquete | SELECT | SELECT | PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP, PKG_OPERACION.FUN_SERVICIO_ASISTENCIA y 1 más | RN-NEW-12, RN-NEW-33 | - |
| VLRES_SNSTROS | Fuera del alcance | SELECT | - | - | - | - |
| V_DIVISION_POLITICAS | Usada por el paquete | SELECT | SELECT | - | RN-005, RN-042-DIR, RN-042-DRC, RN-042-DRC2, RN-042-SES, RN-NEW-06 | - |
| V_TIPO_INMUEBLE | Usada por el paquete | SELECT | SELECT | - | RN-NEW-19 | - |

## Unidades de la forma

| Unidad | Categoría | Procedimientos | Reglas que aplican | Descartadas: motivo |
|---|---|---|---|---|
| AUMENTO_SEGURO | Implementada | FUN_FECHA_CON_HORA_ACTUAL, PRC_AJUSTAR_SINIESTRO, PRC_AUDITAR_NOVEDAD, PRC_AUMENTAR_VALORES y 9 más | RN-012, RN-013, RN-NEW-64, RN-NEW-65, RN-NEW-66, RN-NEW-67 y 1 más | - |
| BOTON_BARRA | Sin reglas en esta corrida | - | - | - |
| CAMBIO_DIRECCION | Implementada | PRC_ORQUESTAR_MODIFICACION, PRC_REGISTRAR_INMUEBLE | RN-NEW-63 | - |
| CAMBIO_INMUEBLE | Implementada | PRC_AUDITAR_NOVEDAD, PRC_CORREGIR_LIQUIDACION_CANON, PRC_DECIDIR_RECHAZO, PRC_ORQUESTAR_CAMBIO_INMUEBLE y 9 más | RN-010, RN-011, RN-023, RN-024, RN-026-CI, RN-NEW-69 y 2 más | - |
| CESION_CON | Implementada | PRC_CALCULAR_RETROACTIVIDAD_CESION, PRC_REGISTRAR_NOVEDAD_CESION_VALOR, PRC_REGISTRAR_RETROACTIVIDAD_CESION, PRC_VALIDAR_TASA_IVA_CESION | RN-NEW-81, RN-NEW-82 | - |
| CESION_CONTRATO | Implementada | FUN_NUEVO_ESTADO_PAGO, PRC_ACTUALIZAR_CONTRATOS_CESION, PRC_ACTUALIZAR_DEUDAS_CESION, PRC_ACTUALIZAR_ESTRATEGIA y 16 más | RN-021, RN-022, RN-NEW-73, RN-NEW-74, RN-NEW-75, RN-NEW-76 y 5 más | duplicada de R-G1-138 (misma verificación del retiro; FECHA_RETIRO y certificado salen de la misma consulta) y 1 más |
| CG$WHEN_NEW_FORM_INSTANCE | Sin reglas en esta corrida | - | - | - |
| CGDV$CHK_CHAR_REF_CODES | Descartada | - | - | Código del generador (CGDV$): resuelve significado de dominio para mostrar en pantalla. |
| CGTE$CHECK_CONSTRAINT_VIO | Sin reglas en esta corrida | - | - | - |
| COBRO | Implementada | PRC_VALIDAR_CESION, PRC_VALIDAR_TASA_IVA_CESION | RN-NEW-83 | - |
| Commit implicito del bloque DIR | Implementada | PRC_ACTUALIZAR_DIRECCION_RIESGO, PRC_INSERTAR_DIRECCION_RIESGO, PRC_ORQUESTAR_DIRECCION | RN-NEW-91, RN-NEW-92 | - |
| DESPLEGAR_DATOS | Implementada | PRC_ASIGNAR_CANON_CUOTA, PRC_ASIGNAR_PERIODO, PRC_BUSCAR_SOLICITUD_ASEGURADA, PRC_CALCULAR_VALOR_CLAUSULA_PENAL y 19 más | RN-002, RN-003, RN-004, RN-005, RN-NEW-03, RN-NEW-04 y 11 más | Código comentado (vigente false). y 2 más |
| DEVOLUCION | Implementada | PRC_PERSISTIR_RETIRO_BASICO, PRC_TRASLADAR_DEVOLUCIONES | RN-NEW-58 | - |
| DEVOLUCION_PRIMAS | Implementada | PRC_DEVOLVER_PRIMAS_RUTINA, PRC_ORQUESTAR_DEVOLUCION, PRC_VALIDAR_DATOS_DEVOLUCION | RN-NEW-88 | - |
| DEVOLUCION_PRIMAS_POLIZA | Implementada | PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA, PRC_ORQUESTAR_DEVOLUCION_POLIZA, PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA | RN-NEW-89 | - |
| HACER_COMMIT | Implementada | PRC_ELIMINAR_VIGENTES, PRC_INVOCAR_REINGRESO_SEGURO, PRC_ORQUESTAR_MODIFICACION, PRC_ORQUESTAR_REINGRESO y 15 más | RN-014, RN-NEW-19, RN-NEW-20, RN-NEW-21, RN-NEW-22, RN-NEW-23 y 8 más | - |
| HACER_COMMIT | VALIDA_ESTUVO_ASEGURADA | REINGRESO_MENOR_DOCE_MESES | Implementada | PRC_ORQUESTAR_REINGRESO, PRC_VALIDAR_REINGRESO | RN-NEW-29 | - |
| INGRESA_CUOTAS_AMPARO | Implementada | PRC_COPIAR_CUOTAS_AMPARO | RN-NEW-85 | - |
| INGRESO_SEGURO | Implementada | FUN_ES_MENSAJE_RESTRINGIDO, FUN_FECHA_CON_HORA_ACTUAL, PRC_ACTUALIZAR_DESTINO_TIPO, PRC_ACTUALIZAR_DIRECCION_RIESGO y 22 más | RN-008, RN-009, RN-NEW-36, RN-NEW-37, RN-NEW-38, RN-NEW-39 y 8 más | - |
| KEY-COMMIT | Implementada | PRC_VALIDAR_FECHAS_IGUALES | RN-006 | - |
| KEY-COMMIT | WHEN-BUTTON-PRESSED (CONTROL.REGISTRO) | Implementada | PRC_DETERMINAR_CUOTA_SOLA | RN-NEW-18 | - |
| KEY-DOWN (AMP) | Sin reglas en esta corrida | - | - | - |
| KEY-DOWN (DIR) | Sin reglas en esta corrida | - | - | - |
| KEY-DOWN (SES) | Sin reglas en esta corrida | - | - | - |
| KEY-DOWN (SLC) | Sin reglas en esta corrida | - | - | - |
| KEY-DOWN (SLC2) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (CONTROL.NOVEDADES) | Descartada | - | - | Navegación de cursor. |
| KEY-NEXT-ITEM (DIR.DI_DIRECCION) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (DRC.DIRECCION) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (DRC2.DIRECCION) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (SES.SES_DRCCION) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (SLC.SOLICITUD) | Implementada | PRC_VALIDAR_ENTRADA_BASICA | RN-044 | - |
| KEY-NEXT-ITEM (SLC2.SOLICITUD2) | Descartada | - | - | duplicada de R-G1-013 (sin comportamiento adicional; confianza baja) |
| KEY-UP (AMP) | Sin reglas en esta corrida | - | - | - |
| KEY-UP (DIR) | Sin reglas en esta corrida | - | - | - |
| KEY-UP (SES) | Sin reglas en esta corrida | - | - | - |
| KEY-UP (SLC) | Sin reglas en esta corrida | - | - | - |
| KEY-UP (SLC2) | Sin reglas en esta corrida | - | - | - |
| MENSAJE_ERRORES | Descartada | - | - | Traducción de errores de Forms a alertas: pantalla pura. |
| MENSAJE_INFORMATIVOS | Sin reglas en esta corrida | - | - | - |
| ON-ERROR (DIR) | Sin reglas en esta corrida | - | - | - |
| ON-ERROR (DIR) | ON-ERROR (SES) | Descartada | - | - | ON-ERROR y rutinas del generador: manejo de errores de pantalla. |
| ON-ERROR (SES) | Sin reglas en esta corrida | - | - | - |
| POST-CHANGE (SES.DIV_PLTCA) | Sin reglas en esta corrida | - | - | - |
| POST-CHANGE (SES.DIV_PLTCA) | POST-CHANGE (SES.SES_DRCCION) | POST-CHANGE (SES.ESTRTO) | POST-CHANGE (SES.DI_AREA) | PRE-TEXT-ITEM (SES.SES_DRCCION) | WHEN-VALIDATE-ITEM (SES.SES_DSTNO_INMBLE) | WHEN-VALIDATE-ITEM (SES.SES_TPO_INMBLE) | Implementada | PRC_ACTUALIZAR_DIRECCION_RIESGO, PRC_DETECTAR_CAMBIO_DIRECCION, PRC_UPSERT_DIRECCION_RIESGO | RN-NEW-49 | - |
| POST-CHANGE (SES.DI_AREA) | Sin reglas en esta corrida | - | - | - |
| POST-CHANGE (SES.ESTRTO) | Sin reglas en esta corrida | - | - | - |
| POST-CHANGE (SES.SES_DRCCION) | Sin reglas en esta corrida | - | - | - |
| POST-FORM | Descartada | - | - | POST-FORM con CALL_FORM: navegación entre formas. |
| POST-QUERY (AMP) | Implementada | PRC_CARGAR_AMPARO, PRC_ORQUESTAR_CONSULTA_VALORES, PRC_VALIDAR_VALOR_EDITABLE | RN-NEW-01 | - |
| POST-QUERY (RAV) | Sin reglas en esta corrida | - | - | - |
| POST-QUERY (RAV) | POST-TEXT-ITEM (RAV.RVL_CNCPTO_VLOR) | Implementada | PRC_ASIGNAR_VALOR_RYR, PRC_VALIDAR_CONCEPTOS | RN-NEW-33 | - |
| POST-QUERY (SES) | Descartada | - | - | POST-QUERY del bloque SES, que no se consulta con EXECUTE_QUERY y probablemente no se dispara. Nombre de póliza y fecha de ingreso de cuota  |
| POST-RECORD (RAV) | Sin reglas en esta corrida | - | - | - |
| POST-RECORD (RAV) | WHEN-CREATE-RECORD (RAV) | WHEN-VALIDATE-ITEM (RAV.RVL_VLOR) | Implementada | PRC_ASIGNAR_VALOR_RYR, PRC_CALCULAR_ANCLAS_CANON | RN-NEW-34 | - |
| POST-TEXT-ITEM (RAV.RVL_CNCPTO_VLOR) | Descartada | - | - | Código en comentario (vigente false). |
| PRC_GRABA_NOVEDAD | Implementada | PRC_GRABAR_NOVEDAD, PRC_GRABAR_NOVEDAD_CAMBIO_VALOR, PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO, PRC_GRABAR_NOVEDAD_UNICA | RN-NEW-50, RN-NEW-51, RN-NEW-52 | - |
| PRC_VALIDA_FECHA | Implementada | PRC_VALIDAR_CUOTA_ASEGURADA | RN-007 | - |
| PRC_VALIDA_ORDEN | Sin reglas en esta corrida | - | - | - |
| PRC_VALIDA_ORDEN | CESION_CONTRATO | Implementada | PRC_PAUSAR_PAGO_SUSPENDIDO, PRC_VALIDAR_ORDEN_SUSPENSION | RN-NEW-77 | - |
| PRE-INSERT (DIR) | Implementada | PRC_INSERTAR_DIRECCION_RIESGO, PRC_VALIDAR_ANEXO_HOGAR_DIRECCION | RN-026-DIR, RN-NEW-90 | - |
| PRE-TEXT-ITEM (SES.SES_DRCCION) | Sin reglas en esta corrida | - | - | - |
| PRESENTACION | Sin reglas en esta corrida | - | - | - |
| PRESENTACION | BOTON_BARRA | Descartada | - | - | Encabezado y botones de barra: pantalla pura. |
| REINGRESO_MENOR_DOCE_MESES | Sin reglas en esta corrida | - | - | - |
| RETIRO_SEGURO | Implementada | PRC_BUSCAR_CERTIFICADO, PRC_CARGAR_NOVEDAD_JURIDICA, PRC_CERRAR_RETIRO, PRC_DECIDIR_RECHAZO y 5 más | RN-NEW-53, RN-NEW-54, RN-NEW-55, RN-NEW-56 | - |
| RETIRO_SEGURO_CUOTA | Implementada | PRC_GUARDAR_RASTRO_CUOTA_RETIRO, PRC_ORQUESTAR_RETIRO_CUOTA, PRC_RETIRAR_CUOTA_ADMIN, PRC_VALIDAR_MANUAL_CUOTA y 1 más | RN-NEW-60, RN-NEW-61 | - |
| SUSPENSION | Implementada | PRC_SUSPENDER_PAGOS | RN-NEW-57 | - |
| TRAER_FECHA | Implementada | PRC_CALCULAR_FECHA_PERIODO, PRC_CREAR_CERTIFICADO, PRC_INSERTAR_CERTIFICADO | RN-NEW-16 | - |
| UP_VLDAR_DVLCION_PRMAS | Implementada | PRC_VALIDAR_CP_ANTIGUEDAD, PRC_VALIDAR_CP_RETIRADA, PRC_VALIDAR_CP_SINIESTROS, PRC_VALIDAR_CP_VALOR | RN-027, RN-028, RN-029, RN-030, RN-031 | - |
| VALIDAR_DEVOLUCION | Sin reglas en esta corrida | - | - | - |
| VALIDAR_DEVOLUCION | WHEN-VALIDATE-ITEM (DEV.DEVOLUCION) | WHEN-VALIDATE-ITEM (DEVO.DEVOLUCION_POL) | Implementada | PRC_VALIDAR_DATOS_DEVOLUCION, PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA | RN-NEW-87 | - |
| VALIDAR_SEGURO | Implementada | PRC_VALIDAR_AMPARO_YA_ASEGURADO | RN-015 | - |
| VALIDA_ESTUVO_ASEGURADA | Sin reglas en esta corrida | - | - | - |
| VALIDA_RETIRO | Implementada | PRC_ELIMINAR_VIGENTES, PRC_ELIMINAR_VIGENTES_DETALLE, PRC_ELIMINAR_VIGENTES_SOLICITUD, PRC_ELIMINAR_VIGENTES_VALORES | RN-NEW-59 | - |
| WHEN-BUTTON-PRESSED (CONTROL.REGISTRO) | Descartada | - | - | duplicada de R-G1-037 (mismo código en el botón CONTROL.REGISTRO) |
| WHEN-BUTTON-PRESSED (DEV.APLICAR_DEV) | Implementada | PRC_VALIDAR_DATOS_DEVOLUCION, PRC_VALIDAR_TASA_DEVOLUCION | RN-047, RN-048 | - |
| WHEN-BUTTON-PRESSED (DEV.CANCELAR_DEV) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (DEVO.APLICAR_DEV_POL) | Implementada | PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA, PRC_VALIDAR_POLIZA_DEVOLUCION | RN-049 | - |
| WHEN-BUTTON-PRESSED (DEVO.CANCELAR_DEV_POL) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (DIR.L_CIUDAD) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (DIR.SALIR_DIR) | Implementada | PRC_ORQUESTAR_DIRECCION, PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA | RN-NEW-93 | - |
| WHEN-BUTTON-PRESSED (DRC.APLICAR) | Implementada | PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA | RN-025 | - |
| WHEN-BUTTON-PRESSED (DRC.CANCELAR) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (DRC2.APLICAR) | Implementada | PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA | RN-NEW-62 | - |
| WHEN-BUTTON-PRESSED (DRC2.CANCELAR) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (POL.APLICAR_CESION) | Implementada | PRC_VALIDAR_MES_EXPEDICION, PRC_VALIDAR_POLIZA_DESTINO, PRC_VALIDAR_RETIRO_CESION | RN-019, RN-020, RN-NEW-72 | - |
| WHEN-BUTTON-PRESSED (POL.CANCELAR_CESION) | Sin reglas en esta corrida | - | - | - |
| WHEN-BUTTON-PRESSED (TASAS.APLICAR) | Implementada | PRC_INVOCAR_ACTUALIZAR_TASA, PRC_ORQUESTAR_RELIQUIDAR_TASA, PRC_VALIDAR_DATOS_TASA | RN-NEW-17 | - |
| WHEN-BUTTON-PRESSED (TASAS.CANCELAR) | Sin reglas en esta corrida | - | - | - |
| WHEN-CHECKBOX-CHANGED (SLC.CHK_IVA) | Descartada | - | - | Evento de checkbox y limpieza de bloques; en la API CHK_IVA es parámetro (ver R-G1-031). |
| WHEN-CREATE-RECORD (RAV) | Sin reglas en esta corrida | - | - | - |
| WHEN-NEW-BLOCK-INSTANCE (CONTROL) | Implementada | PRC_VALIDAR_MODULO | RN-001 | - |
| WHEN-NEW-BLOCK-INSTANCE (DRC) | Sin reglas en esta corrida | - | - | - |
| WHEN-NEW-BLOCK-INSTANCE (DRC) | WHEN-BUTTON-PRESSED (DRC.CANCELAR) | Descartada | - | - | Limpieza de campo y cierre de ventana. |
| WHEN-NEW-BLOCK-INSTANCE (SES) | Implementada | PRC_VALIDAR_ENTRADA_BASICA | RN-045 | - |
| WHEN-NEW-FORM-INSTANCE | Descartada | - | - | Navegación y consulta de bloques de la pantalla, más código del generador de Forms. y 1 más |
| WHEN-NEW-RECORD-INSTANCE (SLC) | Sin reglas en esta corrida | - | - | - |
| WHEN-NEW-RECORD-INSTANCE (SLC) | WHEN-VALIDATE-ITEM (SLC2.SOLICITUD2) | KEY-NEXT-ITEM (SLC2.SOLICITUD2) | Descartada | - | - | Copia de GLOBAL a ítems y navegación; TRAER_FECHA comentado. |
| WHEN-NEW-RECORD-INSTANCE (SLC2) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (CONTROL.NOVEDADES) | Descartada | - | - | Habilitar campos de pantalla. |
| WHEN-VALIDATE-ITEM (DEV.DEVOLUCION) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DEVO.AGENCIA) | Implementada | PRC_VALIDAR_POLIZA_DEVOLUCION | RN-046 | - |
| WHEN-VALIDATE-ITEM (DEVO.DEVOLUCION_POL) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DIR.DI_AREA) | Implementada | PRC_VALIDAR_AREA | RN-041-DIR | - |
| WHEN-VALIDATE-ITEM (DIR.DI_DIRECCION) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DIR.DI_DIRECCION) | KEY-NEXT-ITEM (DIR.DI_DIRECCION) | Implementada | PRC_ESTANDARIZAR_DIRECCION | RN-043-DIR | - |
| WHEN-VALIDATE-ITEM (DIR.DI_DIVPOL_CODIGO) | Implementada | PRC_VALIDAR_CIUDAD | RN-042-DIR | - |
| WHEN-VALIDATE-ITEM (DIR.DI_ESTRTO) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DIR.DI_ESTRTO) | WHEN-VALIDATE-ITEM (DIR.DI_AREA) | Implementada | PRC_VALIDAR_ESTRATO | RN-040-DIR | - |
| WHEN-VALIDATE-ITEM (DRC.DIRECCION) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DRC.DIRECCION) | KEY-NEXT-ITEM (DRC.DIRECCION) | Implementada | PRC_ESTANDARIZAR_DIRECCION | RN-043-DRC | - |
| WHEN-VALIDATE-ITEM (DRC.DIV_PLTCA_INMBLE) | Implementada | PRC_VALIDAR_CIUDAD | RN-042-DRC | - |
| WHEN-VALIDATE-ITEM (DRC.DI_AREA) | Implementada | PRC_VALIDAR_AREA | RN-041-DRC | - |
| WHEN-VALIDATE-ITEM (DRC.ESTRATO_INMBLE) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DRC.ESTRATO_INMBLE) | WHEN-VALIDATE-ITEM (DRC.DI_AREA) | Implementada | PRC_VALIDAR_ESTRATO | RN-040-DRC | - |
| WHEN-VALIDATE-ITEM (DRC2.DIRECCION) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DRC2.DIRECCION) | KEY-NEXT-ITEM (DRC2.DIRECCION) | Implementada | PRC_ESTANDARIZAR_DIRECCION | RN-043-DRC2 | - |
| WHEN-VALIDATE-ITEM (DRC2.DIV_POLITICA) | Implementada | PRC_VALIDAR_CIUDAD | RN-042-DRC2 | - |
| WHEN-VALIDATE-ITEM (DRC2.DI_AREA) | Implementada | PRC_VALIDAR_AREA | RN-041-DRC2 | - |
| WHEN-VALIDATE-ITEM (DRC2.ESTRATO) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (DRC2.ESTRATO) | WHEN-VALIDATE-ITEM (DRC2.DI_AREA) | Implementada | PRC_VALIDAR_ESTRATO | RN-040-DRC2 | - |
| WHEN-VALIDATE-ITEM (POL.NUEVA_AGENCIA) | Implementada | PRC_VALIDAR_POLIZA_DESTINO | RN-017, RN-018 | - |
| WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) | Implementada | PRC_CALCULAR_ANCLAS_CANON, PRC_VALIDAR_FECHA_NOVEDAD, PRC_VALIDAR_VENTANA_FECHA | RN-032, RN-033, RN-034, RN-035, RN-036, RN-037 y 3 más | - |
| WHEN-VALIDATE-ITEM (RAV.RVL_VLOR) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (SES.DIV_PLTCA) | Implementada | PRC_VALIDAR_CIUDAD | RN-042-SES | - |
| WHEN-VALIDATE-ITEM (SES.DI_AREA) | Implementada | PRC_VALIDAR_AREA | RN-041-SES | - |
| WHEN-VALIDATE-ITEM (SES.ESTRTO) | Implementada | PRC_VALIDAR_ESTRATO | RN-040-SES | - |
| WHEN-VALIDATE-ITEM (SES.SES_DRCCION) | Implementada | PRC_ACTUALIZAR_DIRECCION_RIESGO, PRC_CARGAR_CIUDAD_PRINCIPAL, PRC_INSERTAR_DIRECCION_RIESGO, PRC_UPSERT_DIRECCION_RIESGO | RN-NEW-48 | - |
| WHEN-VALIDATE-ITEM (SES.SES_DRCCION) | KEY-NEXT-ITEM (SES.SES_DRCCION) | Implementada | PRC_ESTANDARIZAR_DIRECCION | RN-043-SES | - |
| WHEN-VALIDATE-ITEM (SES.SES_DSTNO_INMBLE) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (SES.SES_TPO_INMBLE) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (SLC.SOLICITUD) | Implementada | PRC_CARGAR_BANDERAS_SEGURO, PRC_CARGAR_CONTEXTO_SOLICITUD | RN-NEW-02 | - |
| WHEN-VALIDATE-ITEM (SLC2.SOLICITUD2) | Sin reglas en esta corrida | - | - | - |

## Rutinas y triggers de la base que usa la forma

| Objeto | Tipo | Estado | Categoría | Detalle |
|---|---|---|---|---|
| PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO | rutina_paquete | VALID | La invoca el paquete | INGRESO_SEGURO |
| PKG_DETALLE_OPERACION.FUN_LEVANTA_SUSPENSION | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.FUN_TRAER_FECHA | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.FUN_VALOR_INGRESO | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.METODO_AUMENTOS_SIN | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.PRC_BUSCAR_TASA_REINGRESO | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.PRC_COPIAR_NOVEDADES | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.PRC_REINGRESA_CONTRATO | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO | rutina_paquete | VALID | La invoca el paquete | HACER_COMMIT |
| PKG_DETALLE_OPERACION.PRC_VALIDAR_SEGURO | rutina_paquete | VALID | El paquete no la invoca | HACER_COMMIT |
| PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA | rutina_paquete | VALID | La invoca el paquete | DESPLEGAR_DATOS |
| PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP | rutina_paquete | VALID | La invoca el paquete | AUMENTO_SEGURO |
| PKG_OPERACION.FUN_FACTURADO_AMPARO | rutina_paquete | VALID | El paquete no la invoca | DEVOLUCION_PRIMAS |
| PKG_OPERACION.FUN_MESES_HOGAR | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_REQUIERE_AMPARO | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_REQUIERE_BASICO | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_SERVICIO_ASISTENCIA | rutina_paquete | VALID | La invoca el paquete | INGRESO_SEGURO |
| PKG_OPERACION.FUN_TIENE_RETIRO | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_TRFCION_EXTERNA | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_VALIDA_SEGURO | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_VALIDA_SEGURO | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_VALIDA_VALOR | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.FUN_VALOR_CONCEPTO | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_ACTUALIZA_AMPAROS | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_ACTUALIZA_VALOR | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_ACTUALIZA_VALORES | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_AMPAROS | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_ARRENDATARIOS | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_BORRAR_REGISTROS | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD | rutina_paquete | VALID | La invoca el paquete | INGRESO_SEGURO |
| PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL | rutina_paquete | VALID | La invoca el paquete | DESPLEGAR_DATOS |
| PKG_OPERACION.PRC_DEV_PRIMAS | rutina_paquete | VALID | La invoca el paquete | DEVOLUCION_PRIMAS |
| PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA | rutina_paquete | VALID | La invoca el paquete | DEVOLUCION_PRIMAS_POLIZA |
| PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL | rutina_paquete | VALID | La invoca el paquete | INGRESO_SEGURO |
| PKG_OPERACION.PRC_INGRESOS | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_INSERTA_NOVEDAD | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_LIQUIDACION | rutina_paquete | VALID | La invoca el paquete | INGRESO_SEGURO |
| PKG_OPERACION.PRC_LIQUIDACION_T | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_NOVEDADES | rutina_paquete | VALID | La invoca el paquete | INGRESO_SEGURO |
| PKG_OPERACION.PRC_VALIDAR_ANULADO | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_VALIDA_MANUAL | rutina_paquete | VALID | La invoca el paquete | INGRESO_SEGURO |
| PKG_OPERACION.PRC_VALORES_PRIMAS | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_OPERACION.PRC_VALOR_BASE | rutina_paquete | VALID | El paquete no la invoca | INGRESO_SEGURO |
| PKG_SINIESTROS.FUN_FCHA_PAGO | rutina_paquete | VALID | El paquete no la invoca | PK_LIQUIDACION_ORDEN_PAGO |
| PKG_SINIESTROS.FUN_FECHA_PAGO | rutina_paquete | VALID | La invoca el paquete | CESION_CONTRATO |
| PKG_SINIESTROS.FUN_FECHA_PAGO | rutina_paquete | VALID | La invoca el paquete | CESION_CONTRATO |
| PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA | rutina_paquete | VALID | El paquete no la invoca | CESION_CONTRATO |
| PKG_SINIESTROS.FUN_TIPO_SINIESTRO | rutina_paquete | VALID | El paquete no la invoca | CESION_CONTRATO |
| PKG_SINIESTROS.FUN_TIPO_SINIESTRO | rutina_paquete | VALID | El paquete no la invoca | CESION_CONTRATO |
| PKG_SINIESTROS.FUN_TPO_SNSTRO | rutina_paquete | VALID | El paquete no la invoca | CESION_CONTRATO |
| PKG_SINIESTROS.FUN_VALIDA_ORDEN | rutina_paquete | VALID | El paquete no la invoca | CESION_CONTRATO |
| PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO | rutina_paquete | VALID | El paquete no la invoca | CESION_CONTRATO |
| PKG_SINIESTROS.VALIDA_ORDEN_FECHA | rutina_paquete | VALID | El paquete no la invoca | CESION_CONTRATO |
| PK_TERCEROS.CLIENTE_RESTRINGIDO | rutina_paquete | VALID | La invoca el paquete | ARRENDATARIOS |
| PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES | rutina_paquete | VALID | El paquete no la invoca | WHEN-VALIDATE-ITEM (DRC.DIRECCION) |
| PK_TERCEROS.F_NOMBRES | rutina_paquete | VALID | La invoca el paquete | WHEN-VALIDATE-ITEM (POL.NUEVA_AGENCIA) |
| PK_TERCEROS.PRC_VALIDAR_DIRECCION | rutina_paquete | VALID | La invoca el paquete | WHEN-VALIDATE-ITEM (DRC.DIRECCION) |
| ACTUALIZAR_TASA | rutina_suelta | VALID | La invoca el paquete | WHEN-BUTTON-PRESSED (TASAS.APLICAR) |
| BORRAR_LIQUIDACION_NEG | rutina_suelta | VALID | La invoca el paquete | CESION_CONTRATO |
| BUSCAR_CERTIFICADO | rutina_suelta | VALID | La invoca el paquete | INGRESO_SEGURO |
| BUSCAR_PERIODO | rutina_suelta | VALID | El paquete no la invoca | TRAER_FECHA |
| CERTIFICADOS | rutina_suelta | VALID | La invoca el paquete | CESION_CONTRATO |
| FECHA_INGRESO_SEG | rutina_suelta | VALID | La invoca el paquete | CESION_CONTRATO |
| FECHA_RETIRO_SEG | rutina_suelta | VALID | La invoca el paquete | CESION_CONTRATO |
| FUN_CIUDADES_AUTORIZADAS | rutina_suelta | VALID | La invoca el paquete | WHEN-VALIDATE-ITEM (DRC.DIV_PLTCA_INMBLE) |
| FU_RESTA_MES30 | rutina_suelta | VALID | El paquete no la invoca | PK_LIQUIDACION_ORDEN_PAGO |
| INMUEBLE | rutina_suelta | VALID | La invoca el paquete | CAMBIO_INMUEBLE |
| INSERTAR_AUDITORIA | rutina_suelta | VALID | La invoca el paquete | INGRESO_SEGURO |
| INSERTAR_CERTIFICADO | rutina_suelta | VALID | El paquete no la invoca | TRAER_FECHA |
| INSERTAR_REGISTRO | rutina_suelta | VALID | La invoca el paquete | CESION_CONTRATO |
| INSERTA_RECHAZO | rutina_suelta | VALID | La invoca el paquete | INGRESO_SEGURO |
| NOVEDAD_JURIDICO_AMPARO | rutina_suelta | VALID | La invoca el paquete | CAMBIO_INMUEBLE |
| PR_CORREGIR_LIQUIDACION | rutina_suelta | VALID | La invoca el paquete | CAMBIO_INMUEBLE |
| SUSPENSION_PAGOS_RETIRO | rutina_suelta | VALID | La invoca el paquete | SUSPENSION |
| TASAS | rutina_suelta | VALID | El paquete no la invoca | CESION_CON |
| VERIFICAR_FACTURA_N | rutina_suelta | VALID | La invoca el paquete | CESION_CONTRATO |
| ACTUALIZA_PGO | trigger | ENABLED | La dispara también el paquete | SLCTDES_ESTDIOS (UPDATE, INSERT, DELETE) |
| ANULA_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| AUD_BRRDO | trigger | ENABLED | El paquete no la dispara | LQDCNES_DTLLE (DELETE) |
| AUT_ESTDOS | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (INSERT, UPDATE) |
| B_VLRES_DDAS | trigger | ENABLED | El paquete no la dispara | VLRES_DDAS (DELETE, UPDATE) |
| CO532_TR_SINCRONIZA_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_ACTUALIZA_ESTADO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI | trigger | ENABLED | La dispara también el paquete | SLCTDES_ESTDIOS (INSERT, UPDATE) |
| TRG_AUD_LIMITES | trigger | ENABLED | La dispara también el paquete | LMTES_IND_RSGOS (UPDATE, DELETE) |
| TRG_AVSOS_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_CNTRTOS_DEUDAS | trigger | ENABLED | La dispara también el paquete | RSGOS_VGNTES_CNTRTOS (INSERT, UPDATE) |
| TRG_DDAS_ARRNDTRIOS_CRM | trigger | ENABLED | La dispara también el paquete | DDAS_ARRNDTRIOS (UPDATE, DELETE) |
| TRG_DESTINO_TIPO | trigger | ENABLED | La dispara también el paquete | SLCTDES_ESTDIOS (UPDATE) |
| TRG_DEUDA_VASGRDO | trigger | ENABLED | La dispara también el paquete | RSGOS_VGNTES_AVLOR (UPDATE, DELETE) |
| TRG_DEUDOR_DEUDAS | trigger | ENABLED | La dispara también el paquete | DDAS_ARRNDTRIOS (INSERT, UPDATE) |
| TRG_DIRECCIONES | trigger | ENABLED | La dispara también el paquete | DIRECCIONES (UPDATE, DELETE) |
| TRG_DOBLE_CRTFCDO | trigger | ENABLED | La dispara también el paquete | CRTFCDOS (INSERT) |
| TRG_DOBLE_CRTFCDO_AFT | trigger | ENABLED | La dispara también el paquete | CRTFCDOS (INSERT) |
| TRG_DRCCNES_SNSTROS_RN | trigger | ENABLED | La dispara también el paquete | DIRECCIONES (UPDATE) |
| TRG_DTLLE_DCMNTOS_SNSTRO_CRM | trigger | ENABLED | La dispara también el paquete | DTLLE_DCMNTOS_SNSTRO (INSERT, UPDATE, DELETE) |
| TRG_HSTRCO_DTLLE_DCMNTOS | trigger | ENABLED | La dispara también el paquete | DTLLE_DCMNTOS_SNSTRO (DELETE, UPDATE) |
| TRG_HSTRCO_LIMITES | trigger | ENABLED | La dispara también el paquete | LMTES_IND_RSGOS (UPDATE, DELETE) |
| TRG_HSTRCO_SSPNSNES | trigger | ENABLED | La dispara también el paquete | SSPNSNES_SNSTROS (UPDATE, DELETE) |
| TRG_INDUCCIONES_DDAS | trigger | ENABLED | La dispara también el paquete | DDAS_ARRNDTRIOS (INSERT, UPDATE) |
| TRG_LMTES_IND_RSGOS_CRM | trigger | ENABLED | La dispara también el paquete | LMTES_IND_RSGOS (INSERT, UPDATE, DELETE) |
| TRG_LQDCNES_CRM | trigger | ENABLED | El paquete no la dispara | LQDCNES (UPDATE, INSERT, DELETE) |
| TRG_LQDCNES_DTLLE_CRM | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT, DELETE) |
| TRG_LQDCNES_DTLLE_SNSTROS_RN | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE) |
| TRG_NOV_CREAREGINOVEDAD | trigger | ENABLED | La dispara también el paquete | RSGOS_RCBOS_NVDAD (INSERT, DELETE) |
| TRG_NOV_CREAREGNOVEDAD | trigger | ENABLED | La dispara también el paquete | RSGOS_VGNTES_NVDDES (INSERT, DELETE) |
| TRG_NVDES_MVNTOS_RESERVA | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_PLZAS_ANTCPDO | trigger | ENABLED | La dispara también el paquete | PLZAS (INSERT, UPDATE) |
| TRG_PLZAS_CRM | trigger | ENABLED | La dispara también el paquete | PLZAS (INSERT, UPDATE, DELETE) |
| TRG_PLZAS_FAC | trigger | ENABLED | La dispara también el paquete | PLZAS (UPDATE) |
| TRG_RGOS_RBOS_NITS_AUX_POL_IND | trigger | ENABLED | El paquete no la dispara | RSGOS_RCBOS_NITS (INSERT) |
| TRG_RSGOS_VGNTES_CNTRTOS_CRM | trigger | ENABLED | La dispara también el paquete | RSGOS_VGNTES_CNTRTOS (INSERT, UPDATE, DELETE) |
| TRG_RVC_FECHA | trigger | ENABLED | La dispara también el paquete | RSGOS_VGNTES_CNTRTOS (INSERT, UPDATE) |
| TRG_SSPNSNES_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | SSPNSNES_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_VALDA_VLD | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_VALIDA_FECHA | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT) |
| TRG_VLRES_DDAS_CRM | trigger | ENABLED | El paquete no la dispara | VLRES_DDAS (INSERT, UPDATE, DELETE) |
| TRG_VLRES_LQDCION_CRM | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE, INSERT, DELETE) |
| TRI_ACT_DDAS | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE, INSERT) |
| TRI_ACT_LIQUI | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE, INSERT, DELETE) |
| TRI_DDCNES_ATMTCAS | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE) |
| TRI_FCHA_NVDAD | trigger | ENABLED | La dispara también el paquete | RSGOS_VGNTES_NVDDES (UPDATE, INSERT) |
| TR_ACT_CER | trigger | ENABLED | La dispara también el paquete | CRTFCDOS (UPDATE) |
| TR_AUD_ACTLZCION | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT, DELETE) |
| TR_CNV_INTEGRAL | trigger | ENABLED | La dispara también el paquete | RSGOS_VGNTES_NVDDES (INSERT) |
| TR_LIMITE_DEUDAS | trigger | ENABLED | La dispara también el paquete | LMTES_IND_RSGOS (UPDATE) |
| TR_LQD_FCHA | trigger | ENABLED | El paquete no la dispara | LQDCNES (UPDATE, INSERT, DELETE) |
