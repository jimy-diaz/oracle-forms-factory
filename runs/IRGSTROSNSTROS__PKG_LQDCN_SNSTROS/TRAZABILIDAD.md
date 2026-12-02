# Trazabilidad de objetos: IRGSTROSNSTROS__PKG_LQDCN_SNSTROS

Generado el 2026-11-30 por la fase `trazabilidad` (sin LLM). Cruza el inventario de la forma, las reglas, el diseño, los objetos de la base y el `.pkb` generado. Es léxico: orienta la revisión.

## Resumen

- Tablas (50): Fuera del alcance: 6, Usada por el paquete: 17, La usa el paquete hermano: 20, Cubierta por la base: 7
- Unidades de la forma (132): Reglas en el paquete hermano: 63, Sin reglas en esta corrida: 47, Implementada: 19, Descartada: 3
- Rutinas y triggers de la base que usa la forma (104): El paquete no la invoca: 60, La invoca el paquete: 9, La dispara también el paquete: 22, El paquete no la dispara: 13
- Paquetes hermanos considerados: IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS

Categorías de tablas: *Usada por el paquete*; *Cubierta por la base* (la toca una rutina que el paquete invoca); *La usa el paquete hermano*; *Descartada* (solo la usan reglas descartadas o unidades en alcance sin reglas que apliquen); *Fuera del alcance* (la tocan unidades sin reglas en esta corrida); *Solo pantalla* (bloques o listas de valores); *Regla implementada sin usar la tabla*; *Sin cubrir* (la escribe una unidad con reglas que aplican, o la menciona una regla sin procedimiento, y nadie la cubre).

## Lo que hay que revisar

No hay tablas sin cubrir ni unidades con reglas que aplican sin procedimiento.

## Tablas

| Tabla | Categoría | Forma | Paquete | Cubierta por | Reglas que aplican | Reglas descartadas |
|---|---|---|---|---|---|---|
| AJSTES_SNSTROS | Fuera del alcance | SELECT | - | - | - | - |
| AMNTOS_SNSTROS | Usada por el paquete | DELETE, INSERT, SELECT, UPDATE | DELETE, INSERT, SELECT | - | RN-211, RN-229-D | RN-212, RN-NEW-16 |
| AMPROS_PRDCTO | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_NOVEDADES | - | - |
| AMPROS_SNSTROS | Usada por el paquete | - | SELECT, UPDATE | - | - | - |
| ARRENDATARIOS_APROBADOS | La usa el paquete hermano | SELECT | - | - | - | - |
| ARRNDTRIOS | Cubierta por la base | SELECT | - | PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| AVSOS_SNSTROS | Usada por el paquete | SELECT, UPDATE | SELECT, UPDATE | PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| CARPETA_UBICACION | La usa el paquete hermano | UPDATE | - | - | - | - |
| CASOS_CBRNZA | La usa el paquete hermano | INSERT, SELECT, UPDATE | - | - | - | - |
| CAUSAS_SNSTRO | La usa el paquete hermano | SELECT | - | - | - | - |
| CBRDRES | Fuera del alcance | SELECT | - | - | - | - |
| CDGOS_RCDO_RTGRO | Fuera del alcance | SELECT | - | - | - | - |
| CG_REF_CODES | La usa el paquete hermano | SELECT | - | - | - | - |
| COLAS_MRCCINES | Fuera del alcance | INSERT, SELECT | - | - | - | - |
| DDAS_ARRNDTRIOS | La usa el paquete hermano | INSERT, SELECT | - | - | - | - |
| DDAS_VGNTES_ARRNDMNTOS | Usada por el paquete | DELETE, SELECT, UPDATE | SELECT | - | - | - |
| DIRECCIONES | Usada por el paquete | INSERT, SELECT | SELECT | - | - | - |
| DTLLE_DCMNTOS_SNSTRO | La usa el paquete hermano | SELECT | - | - | - | - |
| ESTADO_CTA_RCBOS | La usa el paquete hermano | SELECT | - | - | - | - |
| HIST_LIMITES_COB_INDEM | La usa el paquete hermano | SELECT | - | - | - | - |
| LQDCNES | Usada por el paquete | DELETE | DELETE | INSERTA_CONCEPTO_LIQUIDACION | RN-214-B, RN-225, RN-227-C, RN-229-F | - |
| LQDCNES_DTLLE | Usada por el paquete | DELETE, SELECT, UPDATE | DELETE, SELECT | INSERTA_CONCEPTO_LIQUIDACION | RN-214-B, RN-225, RN-227-A, RN-227-B, RN-229-C, RN-229-E y 2 más | - |
| PLZAS | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| PLZAS_CBRDRES | Fuera del alcance | SELECT, UPDATE | - | - | - | - |
| POLIZAS_SIMON | La usa el paquete hermano | SELECT | - | - | - | - |
| PRMTROS | Cubierta por la base | SELECT | - | PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| PRMTROS_DLGCION | Fuera del alcance | SELECT | - | - | - | - |
| RCHZOS_NVDDES | Usada por el paquete | SELECT | SELECT | - | RN-207 | - |
| ROLES_USRIOS | Cubierta por la base | SELECT | - | PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| RSGOS_RCBOS | Cubierta por la base | SELECT | - | PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| RSGOS_RCBOS_AMPRO | La usa el paquete hermano | SELECT | - | - | - | - |
| RSGOS_RCBOS_AVLOR | La usa el paquete hermano | SELECT | - | - | - | - |
| RSGOS_RCBOS_NITS | La usa el paquete hermano | SELECT | - | - | - | - |
| RSGOS_RCBOS_NVDAD | Cubierta por la base | SELECT | - | FECHA_RETIRO_SEG, PKG_OPERACION.PRC_VALIDA_MANUAL | - | RN-NEW-16 |
| RSGOS_SGMNTO | La usa el paquete hermano | SELECT | - | - | - | - |
| RSGOS_VGNTES | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_VALIDA_MANUAL | RN-NEW-05 | - |
| RSGOS_VGNTES_AMPRO | Cubierta por la base | SELECT | - | FECHA_RETIRO_SEG, PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| RSGOS_VGNTES_AVLOR | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_VALIDA_MANUAL | RN-NEW-15 | - |
| RSGOS_VGNTES_NITS | La usa el paquete hermano | SELECT | - | - | - | - |
| RSGOS_VGNTES_NVDDES | Cubierta por la base | - | - | PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL | RN-208-B | - |
| SLCTDES_ENVIAR_AREAS | La usa el paquete hermano | INSERT | - | - | - | - |
| SLCTDES_ESTDIOS | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| SNSTROS_NUEVOS | La usa el paquete hermano | INSERT, UPDATE | - | - | - | - |
| TRFA_AMPROS_PRDCTO | Usada por el paquete | SELECT | SELECT | PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL | - | - |
| VLRES_AMPRO_PRDCTO | La usa el paquete hermano | - | - | - | - | - |
| VLRES_DDAS | La usa el paquete hermano | DELETE, INSERT, SELECT, UPDATE | - | - | - | RN-226 |
| VLRES_LQDCION | Usada por el paquete | DELETE, UPDATE | DELETE, SELECT, UPDATE | INSERTA_CONCEPTO_LIQUIDACION | RN-214-A, RN-214-B, RN-214-C, RN-225, RN-227-A, RN-229-C y 2 más | - |
| VLRES_PRDCTO | Usada por el paquete | SELECT | SELECT | INSERTA_CONCEPTO_LIQUIDACION, PKG_OPERACION.PRC_NOVEDADES | RN-093 | RN-226 |
| VLRES_SNSTROS | Usada por el paquete | DELETE, INSERT, SELECT, UPDATE | DELETE, SELECT, UPDATE | - | RN-229-B, RN-NEW-17 | - |
| V_ABRESTDCUENTASTT | La usa el paquete hermano | SELECT | - | - | - | - |

## Unidades de la forma

| Unidad | Categoría | Procedimientos | Reglas que aplican | Descartadas: motivo |
|---|---|---|---|---|
| ACT_CONSEC | Reglas en el paquete hermano | - | - | - |
| ANULAR_SINIESTRO | Reglas en el paquete hermano | - | - | - |
| BORRAR_DVA | Sin reglas en esta corrida | - | - | - |
| BOTON_BARRA | Sin reglas en esta corrida | - | - | - |
| BUSCAR_ASEGURADO | Implementada | PRC_CARGAR_ASEGURADO_VIGENTE | RN-NEW-15 | - |
| CALCULAR_DESFASE | Reglas en el paquete hermano | - | - | - |
| CGDV$CHK_CHAR_REF_CODES | Sin reglas en esta corrida | - | - | - |
| CGFK$CHK_AMS_AMS_APR_FK | Reglas en el paquete hermano | - | - | - |
| CGFK$CHK_SNA_SNA_CAS_FK | Reglas en el paquete hermano | - | - | - |
| CGRI$CHK_AVSOS_SNSTROS | Sin reglas en esta corrida | - | - | - |
| CGRI$CHK_DDAS_VGNTES_ARRNDMNTO | Sin reglas en esta corrida | - | - | - |
| CGTE$CHECK_CONSTRAINT_VIO | Reglas en el paquete hermano | - | - | - |
| Commit implicito del bloque VSN | Implementada | PRC_ACTUALIZAR_VALORES_CONCEPTO, PRC_CALCULAR_VALORES_PERSISTIR | RN-NEW-17 | - |
| FU_ACTUALIZA_DEUDA | Reglas en el paquete hermano | - | - | - |
| FU_BORRA_AMNTOS | Implementada | PRC_BORRAR_AUMENTOS_CONCEPTO | RN-229-D | - |
| FU_BORRA_LIQ | Implementada | PRC_BORRAR_DETALLE_CABECERA_CONCEPTO, PRC_BORRAR_VALORES_LIQ_PENDIENTES | RN-229-E, RN-229-F | - |
| FU_VALIDA_SOLICITUD | Reglas en el paquete hermano | - | - | - |
| F_POLIZA_PROVISORIA | Reglas en el paquete hermano | - | - | - |
| GUARDAR_ARRENDATARIOS | Reglas en el paquete hermano | - | - | - |
| INSERTAR_RECUPERACION | Reglas en el paquete hermano | - | - | - |
| INSERTA_CONCEPTO_DEDUCIBLE | Descartada | - | - | DA-13 (H-13): los deducibles no se implementan. Si algún día se implementan, el usuario que se guarda es el de entrada (DA-08). y 1 más |
| KEY-CLRBLK (AMS) | Sin reglas en esta corrida | - | - | - |
| KEY-CLRBLK (SNA) | Sin reglas en esta corrida | - | - | - |
| KEY-CLRBLK (VSN) | Sin reglas en esta corrida | - | - | - |
| KEY-CLRREC (SNA) | Sin reglas en esta corrida | - | - | - |
| KEY-CLRREC (VSN) | Sin reglas en esta corrida | - | - | - |
| KEY-COMMIT | Implementada | PRC_ORQ_VALIDAR_CUOTA | RN-NEW-14 | - |
| KEY-DELREC (DVA) | Reglas en el paquete hermano | - | - | - |
| KEY-DELREC (SNA) | Reglas en el paquete hermano | - | - | - |
| KEY-DELREC (VSN) | Reglas en el paquete hermano | - | - | - |
| KEY-DELREC (VSN) | POST-DELETE (VSN) | Implementada | PRC_ORQ_BORRAR_CONCEPTO | RN-229-A | - |
| KEY-DUP-ITEM (AMS) | Sin reglas en esta corrida | - | - | - |
| KEY-DUP-ITEM (VSN) | Sin reglas en esta corrida | - | - | - |
| KEY-DUPREC (AMS) | Sin reglas en esta corrida | - | - | - |
| KEY-DUPREC (SNA) | Sin reglas en esta corrida | - | - | - |
| KEY-DUPREC (VSN) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) | Reglas en el paquete hermano | - | - | - |
| KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) | Reglas en el paquete hermano | - | - | - |
| KEY-NEXT-ITEM (VSN.VSN_CNCPTO_VLOR) | Sin reglas en esta corrida | - | - | - |
| MENSAJE_ERRORES | Sin reglas en esta corrida | - | - | - |
| MENSAJE_INFORMATIVOS | Sin reglas en esta corrida | - | - | - |
| NRO_SOL | Reglas en el paquete hermano | - | - | - |
| ON-CHECK-DELETE-MASTER (AMS) | Reglas en el paquete hermano | - | - | - |
| ON-CHECK-DELETE-MASTER (DVA) | Reglas en el paquete hermano | - | - | - |
| ON-CHECK-DELETE-MASTER (SNA) | Reglas en el paquete hermano | - | - | - |
| ON-DELETE (SNA) | Reglas en el paquete hermano | - | - | - |
| ON-ERROR (AMS) | Reglas en el paquete hermano | - | - | - |
| ON-ERROR (SNA) | Reglas en el paquete hermano | - | - | - |
| ON-ERROR (VSN) | Sin reglas en esta corrida | - | - | - |
| POST-DELETE (VSN) | Sin reglas en esta corrida | - | - | - |
| POST-FORM | Sin reglas en esta corrida | - | - | - |
| POST-INSERT (AMS) | Reglas en el paquete hermano | - | - | - |
| POST-INSERT (SNA) | Reglas en el paquete hermano | - | - | - |
| POST-INSERT (VSN) | Implementada | PRC_ORQ_GENERAR_LIQUIDACION | RN-NEW-19 | - |
| POST-QUERY (AMS) | Sin reglas en esta corrida | - | - | - |
| POST-QUERY (ARR_RET) | Sin reglas en esta corrida | - | - | - |
| POST-QUERY (ARR_VIG) | Sin reglas en esta corrida | - | - | - |
| POST-QUERY (DVA) | Reglas en el paquete hermano | - | - | - |
| POST-QUERY (SNA) | Reglas en el paquete hermano | - | - | - |
| POST-QUERY (VSN) | Reglas en el paquete hermano | - | - | - |
| POST-UPDATE (DVA) | Reglas en el paquete hermano | - | - | - |
| POST-UPDATE (VSN) | Implementada | PRC_ORQ_CAMBIAR_LIQUIDACION | RN-NEW-18 | - |
| PRE-DELETE (DVA) | Sin reglas en esta corrida | - | - | - |
| PRE-DELETE (SNA) | Sin reglas en esta corrida | - | - | - |
| PRE-INSERT (AMS) | Reglas en el paquete hermano | - | - | - |
| PRE-INSERT (DVA) | Reglas en el paquete hermano | - | - | - |
| PRE-INSERT (SNA) | Reglas en el paquete hermano | - | - | - |
| PRE-INSERT (VSN) | Reglas en el paquete hermano | - | - | - |
| PRE-QUERY (DVA) | Reglas en el paquete hermano | - | - | - |
| PRE-QUERY (SNA) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (DVA.DVA_DIAS_DSFSE) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA) | Reglas en el paquete hermano | - | - | - |
| PRE-TEXT-ITEM (DVA.DVA_VLOR_DSFSE) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (SNA.SNA_POLIZA_SIMON) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_DIAS1) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_DIAS2) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_VLOR1) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_VLOR2) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_VLOR_AVSDO) | Implementada | PRC_CARGAR_VALORES_PREVIOS | RN-NEW-01 | - |
| PRE-TEXT-ITEM (VSN.VSN_PRDOS) | Sin reglas en esta corrida | - | - | - |
| PRE-UPDATE (VSN) | Reglas en el paquete hermano | - | - | - |
| PRESENTACION | Sin reglas en esta corrida | - | - | - |
| PR_BORRA_VALOR | Implementada | PRC_BORRAR_VALORES_LIQ_PENDIENTES, PRC_BORRAR_VALOR_BASE | RN-229-B, RN-229-C | - |
| PR_BUSCAR_RSGOS_VGNTES | Reglas en el paquete hermano | - | - | - |
| PR_BUSCAR_RSGOS_VGNTES_DIF_MRA | Reglas en el paquete hermano | - | - | - |
| PR_BUSCA_CONCEPTO_SNSTRO | Reglas en el paquete hermano | - | - | - |
| PR_CAMBIA_LIQUIDACION | Implementada | PRC_BORRAR_DETALLE_CABECERA_CAMBIO, PRC_BORRAR_VALORES_LIQ_PENDIENTES, PRC_FORZAR_PERIODO_CAMBIO, PRC_VALIDAR_FECHA_DESDE_MORA | RN-227-A, RN-227-B, RN-227-C, RN-227-D, RN-228-A, RN-228-B | - |
| PR_CAMBIO_SEGURO | Implementada | PRC_AUDITAR_LIMITE_NOVEDAD, PRC_CONSULTAR_PERIODO_SEGURO, PRC_EVALUAR_RECHAZO_AUMENTO, PRC_ORQ_CORREGIR_LIQ_AUMENTO y 4 más | RN-205, RN-206, RN-207, RN-208-A, RN-208-B, RN-209 y 5 más | - |
| PR_CAMBIO_SEGURO | WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) | Implementada | PRC_APLICAR_IGUALACION | RN-NEW-11 | - |
| PR_COMMIT | Sin reglas en esta corrida | - | - | - |
| PR_CONSULTA_RSGOS_SGMNTO | Reglas en el paquete hermano | - | - | - |
| PR_CORREGIR_LIQ_AUMENTOS | Implementada | PRC_ACTUALIZAR_VALOR_ORIGINAL, PRC_CARGAR_FECHA_PAGO, PRC_CORREGIR_LIQUIDACIONES, PRC_INSERTAR_LIQUIDACION_ADICIONAL y 1 más | RN-213, RN-214-A, RN-214-B, RN-214-C, RN-NEW-12, RN-NEW-13 | - |
| PR_DESCRIBE_CONCEPTO | Reglas en el paquete hermano | - | - | - |
| PR_ENVIA_LIQUIDACION | Implementada | PRC_AJUSTAR_BISIESTO, PRC_AJUSTAR_FRACCIONADO, PRC_CALCULAR_DIAS_PERIODO, PRC_RESOLVER_RETIRO_PERIODO2 y 2 más | RN-216-B, RN-217, RN-220-A, RN-220-B, RN-220-C, RN-222 y 3 más | vigente=false: validación comentada en PR_ENVIA_LIQUIDACION ('se espera respuesta para saber si se quita'). Conflicto potencial con R-G1-060 |
| PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION | Implementada | PRC_APLICAR_TARIFA_PERIODO, PRC_CALCULAR_VALOR_BASE_PERIODO, PRC_INSERTAR_LIQUIDACION, PRC_UNIFICAR_PERIODOS | RN-215, RN-216-A, RN-218-A, RN-218-B, RN-219-A, RN-219-B y 2 más | DA-13 (H-13): los deducibles no se implementan. DEDUCIBLES devuelve 0 para todos los amparos que la forma admite (los vigentes tienen porcen |
| PR_TIPO_DE_PRIMA | Sin reglas en esta corrida | - | - | - |
| PR_VALIDA_CONCEPTO | Reglas en el paquete hermano | - | - | - |
| PR_VALIDA_PAGO_ANTERIOR | Reglas en el paquete hermano | - | - | - |
| TRAER_PERIODOS | Reglas en el paquete hermano | - | - | - |
| TRAER_ULTIMO_AUMENTO | Descartada | - | - | vigente=false: TRAER_ULTIMO_AUMENTO sin invocadores activos (H-04). |
| UP_VLDAR_RGSTRO_SNSTRO | Reglas en el paquete hermano | - | - | - |
| VALIDAR_CUOTA | Implementada | PRC_ASEGURAR_AUMENTO_CUOTA | RN-211 | - |
| VALIDAR_DEUDA | Reglas en el paquete hermano | - | - | - |
| VALIDAR_DVA | Sin reglas en esta corrida | - | - | - |
| VALIDA_CNCPTO_SIN | Descartada | - | - | DA-06 (H-06): se replica lo que hace hoy la forma. VALIDA_CNCPTO_SIN usa SELECT SUM, que nunca lanza NO_DATA_FOUND, así que nunca inserta el |
| VALIDA_SEGURO_INDEMNIZA | Reglas en el paquete hermano | - | - | - |
| VERIFICAR_SIN_ANTERIOR | Reglas en el paquete hermano | - | - | - |
| WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) | Reglas en el paquete hermano | - | - | - |
| WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS) | Reglas en el paquete hermano | - | - | - |
| WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) | Reglas en el paquete hermano | - | - | - |
| WHEN-CREATE-RECORD (DVA) | Sin reglas en esta corrida | - | - | - |
| WHEN-CREATE-RECORD (SNA) | Sin reglas en esta corrida | - | - | - |
| WHEN-NEW-FORM-INSTANCE | Implementada | PRC_PREPARAR_NOVEDAD_AUMENTO | RN-NEW-09 | - |
| WHEN-NEW-RECORD-INSTANCE (VSN.VSN_PRDOS) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (SNA.SNA_CAUSA_SNSTRO) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (SNA.SNA_POLIZA_SIMON) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_DIAS1) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_DIAS2) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_VLOR1) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_VLOR2) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) | Implementada | PRC_ACTUALIZAR_ACUMULADOS, PRC_APLICAR_IGUALACION, PRC_CALCULAR_FECHAS_PRIMER_MES, PRC_CALCULAR_TOTALES_AVISADO y 5 más | RN-093, RN-094, RN-095, RN-096, RN-097, RN-098 y 6 más | vigente=false: ramas inalcanzables (ALERT_BUTTON2 y ELSE con lógica invertida). |
| WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) | Reglas en el paquete hermano | - | - | - |

## Rutinas y triggers de la base que usa la forma

| Objeto | Tipo | Estado | Categoría | Detalle |
|---|---|---|---|---|
| PKG_CNTROL_RESERVA.PRC_GENERA_LOG | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_CNTROL_RESERVA.PRC_REF_CODES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_CNTROL_RESERVA.REGISTRO_CONTABLE_RSV | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.FUN_CDGO_RECUP | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_CONCEPTOS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_ESTDO_SNSTRO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_INSERT_VLRES_DDAS_TMP | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_OBJETAR | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OPERACION.FUN_ANEXO_HOGAR | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_DESTINO_SOLICITUD | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_DIVISION_DIRECCION | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_MESES_HOGAR | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_REQUIERE_AMPARO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_REQUIERE_BASICO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_SERVICIO_ASISTENCIA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_TIENE_RETIRO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_VALIDA_PAGO_PLZA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | FU_VALIDA_SOLICITUD |
| PKG_OPERACION.FUN_VALIDA_SEGURO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_VALIDA_SEGURO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_VALIDA_VALOR | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_VALOR_CONCEPTO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_ACTUALIZA_AMPAROS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_ACTUALIZA_VALOR | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_ACTUALIZA_VALORES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_AMPAROS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_ARRENDATARIOS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_BORRAR_REGISTROS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_INGRESOS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_INSERTA_NOVEDAD | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_LIQUIDACION | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_LIQUIDACION_T | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_NOVEDADES | rutina_paquete | DESCONOCIDO | La invoca el paquete | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALIDAR_ANULADO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALIDA_MANUAL | rutina_paquete | DESCONOCIDO | La invoca el paquete | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALORES_PRIMAS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALOR_BASE | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PKG_SINIESTROS.FUN_CONSULTA_PERIODO | rutina_paquete | DESCONOCIDO | La invoca el paquete | PR_CAMBIO_SEGURO |
| PKG_SINIESTROS.FUN_FCHA_PAGO | rutina_paquete | DESCONOCIDO | La invoca el paquete | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.FUN_TPO_SNSTRO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.FUN_VALIDA_ORDEN | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.VALIDA_ORDEN_FECHA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PRE-INSERT (SNA) |
| PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE | rutina_paquete | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PKG_SINIESTRO_DESEMPLEO.PRC_INS_ERRORES_INTERFAZ | rutina_paquete | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PK_TERCEROS.CLIENTE_RESTRINGIDO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | GUARDAR_ARRENDATARIOS |
| PK_TERCEROS.F_NOMBRES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | POST-QUERY (ARR_RET) |
| BUSCAR_CERTIFICADO | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PRE-INSERT (SNA) |
| DEDUCIBLES | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PR_ENVIA_LIQUIDACION |
| ENVIAR_CORREO | rutina_suelta | DESCONOCIDO | El paquete no la invoca | ENVIAR_CORREO_ELEC |
| FECHA_INGRESO_SEG | rutina_suelta | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| FECHA_RETIRO_SEG | rutina_suelta | DESCONOCIDO | La invoca el paquete | PR_ENVIA_LIQUIDACION |
| FUN_FCHA_INGRSO | rutina_suelta | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) |
| FUN_PERMISO_USUARIO | rutina_suelta | DESCONOCIDO | El paquete no la invoca | WHEN-BUTTON-PRESSED (TOOLBAR.DEVOLUCION) |
| FU_BORRA_CONCEPTO_DEUDA | rutina_suelta | DESCONOCIDO | El paquete no la invoca | KEY-DELREC (VSN) |
| FU_RESTA_MES30 | rutina_suelta | DESCONOCIDO | La invoca el paquete | PR_ENVIA_LIQUIDACION |
| F_ESBISIESTO | rutina_suelta | DESCONOCIDO | La invoca el paquete | PR_ENVIA_LIQUIDACION |
| F_NMRCION_SNSTROS | rutina_suelta | DESCONOCIDO | El paquete no la invoca | ACT_CONSEC |
| F_VALORES_ASEGURADOS | rutina_suelta | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) |
| IBUSCA_ARRENDATARIO | rutina_suelta | DESCONOCIDO | El paquete no la invoca | POST-QUERY (DVA) |
| IBUSCA_POLIZA | rutina_suelta | DESCONOCIDO | El paquete no la invoca | POST-QUERY (DVA) |
| INSERTAR_AUDITORIA | rutina_suelta | DESCONOCIDO | La invoca el paquete | PR_CAMBIO_SEGURO |
| INSERTA_CONCEPTO_LIQUIDACION | rutina_suelta | DESCONOCIDO | La invoca el paquete | PR_ENVIA_LIQUIDACION |
| ANULA_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| AUD_AMNTOS_SNSTROS | trigger | ENABLED | La dispara también el paquete | AMNTOS_SNSTROS (DELETE, UPDATE) |
| AUD_BRRDO | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (DELETE) |
| AUT_ESTDOS | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (INSERT, UPDATE) |
| AUT_ESTDOS_DVA | trigger | ENABLED | El paquete no la dispara | DDAS_VGNTES_ARRNDMNTOS (INSERT, UPDATE) |
| B_VLRES_DDAS | trigger | ENABLED | El paquete no la dispara | VLRES_DDAS (DELETE, UPDATE) |
| CO532_TR_INSERTA_SINIESTRO | trigger | ENABLED | El paquete no la dispara | AMPROS_SNSTROS (INSERT) |
| CO532_TR_SINCRONIZA_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_ACTLZA_AVSOS | trigger | ENABLED | El paquete no la dispara | CASOS_CBRNZA (INSERT, UPDATE, DELETE) |
| TRG_ACTUALIZA_ESTADO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_AMNTOS_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | AMNTOS_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_AMPROS_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | AMPROS_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_AVSOS_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_CLASIFICACION_SINIESTRO | trigger | ENABLED | El paquete no la dispara | AVSOS_SNSTROS (INSERT) |
| TRG_DEUDOR_DEUDAS | trigger | ENABLED | El paquete no la dispara | DDAS_ARRNDTRIOS (INSERT, UPDATE) |
| TRG_HSTRCO_VLRES | trigger | ENABLED | La dispara también el paquete | VLRES_SNSTROS (UPDATE, DELETE) |
| TRG_INDUCCIONES_DDAS | trigger | ENABLED | El paquete no la dispara | DDAS_ARRNDTRIOS (INSERT, UPDATE) |
| TRG_LIMITE_SNSTRO | trigger | ENABLED | El paquete no la dispara | VLRES_SNSTROS (INSERT) |
| TRG_LQDCNES_CRM | trigger | ENABLED | La dispara también el paquete | LQDCNES (UPDATE, INSERT, DELETE) |
| TRG_LQDCNES_DTLLE_CRM | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT, DELETE) |
| TRG_LQDCNES_DTLLE_SNSTROS_RN | trigger | ENABLED | El paquete no la dispara | LQDCNES_DTLLE (UPDATE) |
| TRG_NVDES_MVNTOS_RESERVA | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_VALDA_VLD | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_VALIDA_FECHA | trigger | ENABLED | El paquete no la dispara | LQDCNES_DTLLE (UPDATE, INSERT) |
| TRG_VLRES_DDAS | trigger | ENABLED | El paquete no la dispara | VLRES_DDAS (DELETE) |
| TRG_VLRES_DDAS_CRM | trigger | ENABLED | El paquete no la dispara | VLRES_DDAS (INSERT, UPDATE, DELETE) |
| TRG_VLRES_LQDCION_CRM | trigger | ENABLED | La dispara también el paquete | VLRES_LQDCION (UPDATE, INSERT, DELETE) |
| TRG_VLRES_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | VLRES_SNSTROS (INSERT, UPDATE, DELETE) |
| TRI_ACT_DDAS | trigger | ENABLED | La dispara también el paquete | VLRES_LQDCION (UPDATE, INSERT) |
| TRI_ACT_LIQUI | trigger | ENABLED | La dispara también el paquete | VLRES_LQDCION (UPDATE, INSERT, DELETE) |
| TRI_DDCNES_ATMTCAS | trigger | ENABLED | La dispara también el paquete | VLRES_LQDCION (UPDATE) |
| TR_AUD_ACTLZCION | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT, DELETE) |
| TR_DEUDAS_CLIENTES | trigger | ENABLED | El paquete no la dispara | AMPROS_SNSTROS (INSERT) |
| TR_LQD_FCHA | trigger | ENABLED | La dispara también el paquete | LQDCNES (UPDATE, INSERT, DELETE) |
| TR_VLDAR_VLRES | trigger | ENABLED | La dispara también el paquete | VLRES_SNSTROS (INSERT, UPDATE) |
