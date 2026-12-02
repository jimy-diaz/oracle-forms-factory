# Trazabilidad de objetos: IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS

Generado el 2026-11-30 por la fase `trazabilidad` (sin LLM). Cruza el inventario de la forma, las reglas, el diseño, los objetos de la base y el `.pkb` generado. Es léxico: orienta la revisión.

## Resumen

- Tablas (60): Regla implementada sin usar la tabla: 8, Usada por el paquete: 44, Fuera del alcance: 5, La usa el paquete hermano: 2, Cubierta por la base: 1
- Unidades de la forma (181): Implementada: 110, Descartada: 32, Sin reglas en esta corrida: 28, Reglas en el paquete hermano: 11
- Rutinas y triggers de la base que usa la forma (104): El paquete no la invoca: 47, La invoca el paquete: 22, La dispara también el paquete: 28, El paquete no la dispara: 7
- Paquetes hermanos considerados: IRGSTROSNSTROS__PKG_LQDCN_SNSTROS

Categorías de tablas: *Usada por el paquete*; *Cubierta por la base* (la toca una rutina que el paquete invoca); *La usa el paquete hermano*; *Descartada* (solo la usan reglas descartadas o unidades en alcance sin reglas que apliquen); *Fuera del alcance* (la tocan unidades sin reglas en esta corrida); *Solo pantalla* (bloques o listas de valores); *Regla implementada sin usar la tabla*; *Sin cubrir* (la escribe una unidad con reglas que aplican, o la menciona una regla sin procedimiento, y nadie la cubre).

## Lo que hay que revisar

No hay tablas sin cubrir ni unidades con reglas que aplican sin procedimiento.

### Reglas implementadas sin usar la tabla que mencionan (revisión ligera)

La regla tiene procedimiento, pero el paquete no nombra la tabla. Suele ser correcto (por ejemplo, traducir el error de una llave foránea o una guarda que el diseño cumple por construcción); conviene confirmarlo.

| Tabla | Reglas | Operaciones en la forma |
|---|---|---|
| AJSTES_SNSTROS | RN-042-A, RN-252-G | SELECT |
| CNTRTOS_DVLVER | RN-252-E | - |
| LQDCNES_SNSTROS | RN-252-D | - |
| OBJCNES_SNSTROS | RN-252-C | - |
| PGOS_EFCTDOS_SNSTROS | RN-252-B | - |
| SNSTROS_ALTRA | RN-252-A | - |
| VLRES_AJSTDOS | RN-107-D | - |
| VLRES_PGO_EFCTDOS | RN-107-B | - |

## Tablas

| Tabla | Categoría | Forma | Paquete | Cubierta por | Reglas que aplican | Reglas descartadas |
|---|---|---|---|---|---|---|
| AJSTES_SNSTROS | Regla implementada sin usar la tabla | SELECT | - | - | RN-042-A, RN-252-G | RN-042, RN-265 |
| AMNTOS_SNSTROS | Usada por el paquete | DELETE, INSERT, SELECT, UPDATE | DELETE, INSERT, SELECT, UPDATE | - | RN-148, RN-149, RN-173-A, RN-173-B, RN-174-A, RN-175 y 5 más | RN-183 |
| AMPROS_PRDCTO | Usada por el paquete | SELECT | SELECT | - | RN-081, RN-263-B, RN-NEW-07, RN-NEW-67, RN-NEW-70, RN-NEW-71 y 1 más | R-G3-028, RN-106, RN-108 |
| AMPROS_SNSTROS | Usada por el paquete | - | INSERT, SELECT, UPDATE | - | RN-012, RN-026, RN-038, RN-100, RN-101, RN-102-A y 11 más | R-G6-030, RN-026, RN-103, RN-104, RN-108 |
| ARRENDATARIOS_APROBADOS | Usada por el paquete | SELECT | SELECT | - | RN-235-C, RN-NEW-56 | - |
| ARRNDTRIOS | Usada por el paquete | SELECT | SELECT | IBUSCA_ARRENDATARIO | RN-014, RN-020-A, RN-073, RN-118, RN-239-A, RN-NEW-01 y 5 más | R-G4-017, RN-053 |
| AVSOS_SNSTROS | Usada por el paquete | SELECT, UPDATE | INSERT, SELECT, UPDATE | PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA | RN-012, RN-025, RN-026, RN-031, RN-032, RN-034 y 39 más | R-G1-023, R-G1-083, R-G1-084, R-G2-048, R-G6-030, R-G6-031 y 8 más |
| CARPETA_UBICACION | Usada por el paquete | UPDATE | - | - | RN-155-B | - |
| CASOS_CBRNZA | Usada por el paquete | INSERT, SELECT, UPDATE | UPDATE | - | RN-047, RN-234-C | - |
| CAUSAS_SNSTRO | Usada por el paquete | SELECT | SELECT | - | RN-262-A, RN-262-B, RN-NEW-03 | R-G1-023, RN-251 |
| CBRDRES | Fuera del alcance | SELECT | - | - | - | - |
| CDGOS_RCDO_RTGRO | Fuera del alcance | SELECT | - | - | - | - |
| CG_REF_CODES | Usada por el paquete | SELECT | SELECT | - | RN-075-A, RN-075-B, RN-075-C | R-G3-017 |
| CNTRTOS_DVLVER | Regla implementada sin usar la tabla | - | - | - | RN-252-E | - |
| COLAS_MRCCINES | Fuera del alcance | INSERT, SELECT | - | - | - | - |
| CRTFCDOS | Usada por el paquete | - | SELECT | - | RN-NEW-56 | R-G1-035 |
| DDAS_ARRNDTRIOS | Usada por el paquete | INSERT, SELECT | INSERT, SELECT | - | RN-239-A, RN-239-B, RN-NEW-50, RN-NEW-55 | R-G2-089, R-G2-119 |
| DDAS_VGNTES_ARRNDMNTOS | Usada por el paquete | DELETE, SELECT, UPDATE | DELETE, INSERT, SELECT, UPDATE | - | RN-012, RN-013, RN-042-C, RN-047, RN-067, RN-069 y 13 más | R-G2-092, R-G2-126, R-G6-030, R-G6-031, R-G6-032, RN-031 y 5 más |
| DEUDAS_CLIENTES | Usada por el paquete | - | SELECT | - | RN-155-A | - |
| DIRECCIONES | Usada por el paquete | INSERT, SELECT | INSERT, SELECT | - | RN-236, RN-238-A, RN-238-B, RN-NEW-53 | R-G2-119 |
| DTLLE_DCMNTOS_SNSTRO | Usada por el paquete | SELECT | SELECT | - | RN-NEW-18 | - |
| ESTADO_CTA_RCBOS | Usada por el paquete | SELECT | SELECT | - | RN-043, RN-181, RN-182, RN-NEW-47, RN-NEW-96 | RN-230 |
| HIST_LIMITES_COB_INDEM | Usada por el paquete | SELECT | SELECT | - | RN-160, RN-161 | - |
| LQDCNES | La usa el paquete hermano | DELETE | - | - | RN-174-B, RN-183-A | RN-183 |
| LQDCNES_DTLLE | Usada por el paquete | DELETE, SELECT, UPDATE | SELECT, UPDATE | - | RN-027-B, RN-047, RN-147, RN-174-B, RN-183-A, RN-229 y 2 más | R-G1-079, RN-183 |
| LQDCNES_SNSTROS | Regla implementada sin usar la tabla | - | - | - | RN-252-D | - |
| OBJCNES_SNSTROS | Regla implementada sin usar la tabla | - | - | - | RN-252-C | - |
| OBLIGACIONES_ALISTAMIENTO | Usada por el paquete | - | SELECT | - | RN-155-A | - |
| PGOS_EFCTDOS_SNSTROS | Regla implementada sin usar la tabla | - | - | - | RN-252-B | - |
| PLZAS | Usada por el paquete | SELECT | SELECT | BUSCAR_CERTIFICADO, F_VALORES_ASEGURADOS, IBUSCA_POLIZA y 1 más | RN-014, RN-015, RN-016, RN-017, RN-028-A, RN-028-B y 12 más | RN-016, RN-142 |
| PLZAS_CBRDRES | Fuera del alcance | SELECT, UPDATE | - | - | - | - |
| POLIZAS_SIMON | Usada por el paquete | SELECT | SELECT | - | RN-NEW-82, RN-NEW-83 | - |
| PRDCTO_RCDO | Usada por el paquete | - | SELECT | - | RN-181, RN-182, RN-NEW-96 | - |
| PRMTROS | Usada por el paquete | SELECT | SELECT | - | RN-237-A, RN-237-B | - |
| PRMTROS_DLGCION | Fuera del alcance | SELECT | - | - | - | - |
| RCHZOS_NVDDES | La usa el paquete hermano | SELECT | - | - | - | - |
| ROLES_USRIOS | Cubierta por la base | SELECT | - | FUN_PERMISO_USUARIO | - | - |
| RSGOS_RCBOS | Usada por el paquete | SELECT | SELECT | IBUSCA_POLIZA | RN-112, RN-113-A, RN-113-B, RN-114, RN-115, RN-125 y 8 más | - |
| RSGOS_RCBOS_AMPRO | Usada por el paquete | SELECT | SELECT | - | RN-112, RN-113-A, RN-113-B, RN-117-A, RN-117-B, RN-NEW-63 y 5 más | - |
| RSGOS_RCBOS_AVLOR | Usada por el paquete | SELECT | SELECT | F_VALORES_ASEGURADOS | RN-112, RN-113-A, RN-113-B, RN-117-A, RN-117-B, RN-120-B y 9 más | - |
| RSGOS_RCBOS_NITS | Usada por el paquete | SELECT | SELECT | - | RN-051-B, RN-052, RN-053, RN-235-A, RN-NEW-56 | RN-054 |
| RSGOS_RCBOS_NVDAD | Usada por el paquete | SELECT | SELECT | FECHA_INGRESO_SEG, FUN_FCHA_INGRSO | RN-116-A, RN-116-B | - |
| RSGOS_SGMNTO | Usada por el paquete | SELECT | SELECT | - | RN-074 | - |
| RSGOS_VGNTES | Usada por el paquete | SELECT | SELECT | IBUSCA_ARRENDATARIO, IBUSCA_POLIZA | RN-014, RN-051-A, RN-073, RN-111, RN-113-A, RN-115 y 10 más | - |
| RSGOS_VGNTES_AMPRO | Usada por el paquete | SELECT | SELECT | - | RN-111, RN-112, RN-114, RN-134, RN-NEW-67, RN-NEW-76 y 2 más | - |
| RSGOS_VGNTES_AVLOR | Usada por el paquete | SELECT | SELECT | F_VALORES_ASEGURADOS | RN-078-A, RN-079-A, RN-111, RN-114, RN-120-A, RN-126-A y 7 más | R-G5-067 |
| RSGOS_VGNTES_NITS | Usada por el paquete | SELECT | SELECT | - | RN-051-A, RN-053, RN-235-B, RN-NEW-56 | RN-054 |
| SLCTDES_ENVIAR_AREAS | Usada por el paquete | INSERT | INSERT | - | RN-240-A, RN-240-B, RN-240-C | R-G2-119 |
| SLCTDES_ESTDIOS | Usada por el paquete | SELECT | SELECT | F_VALORES_ASEGURADOS | RN-014, RN-073, RN-118, RN-NEW-01, RN-NEW-17, RN-NEW-25 y 3 más | R-G4-017 |
| SNSTROS_ALTRA | Regla implementada sin usar la tabla | - | - | - | RN-252-A | - |
| SNSTROS_NUEVOS | Usada por el paquete | INSERT, UPDATE | INSERT, UPDATE | - | RN-179, RN-180 | RN-153, RN-157 |
| TRFA_AMPROS_PRDCTO | Usada por el paquete | SELECT | SELECT | - | RN-NEW-08 | R-G3-006, R-G3-007, R-G3-018, R-G3-028 |
| VLRES_AJSTDOS | Regla implementada sin usar la tabla | - | - | - | RN-107-D | - |
| VLRES_AMPRO_PRDCTO | Usada por el paquete | - | SELECT | - | RN-NEW-90 | RN-184 |
| VLRES_DDAS | Usada por el paquete | DELETE, INSERT, SELECT, UPDATE | DELETE, INSERT, SELECT, UPDATE | FU_BORRA_CONCEPTO_DEUDA, PKG_OBJETAR_SUBSANAR.PRC_OBJETAR | RN-077, RN-080, RN-107-C, RN-151, RN-152, RN-154 y 8 más | R-G6-034, R-G6-041, R-G6-043, RN-156, RN-203 |
| VLRES_LQDCION | Usada por el paquete | DELETE, UPDATE | SELECT | - | RN-027-B, RN-174-B, RN-183-A, RN-229, RN-NEW-36 | RN-183 |
| VLRES_PGO_EFCTDOS | Regla implementada sin usar la tabla | - | - | - | RN-107-B | - |
| VLRES_PRDCTO | Usada por el paquete | SELECT | SELECT | - | RN-043, RN-083, RN-084, RN-088, RN-089, RN-090 y 19 más | RN-156, RN-230 |
| VLRES_SNSTROS | Usada por el paquete | DELETE, INSERT, SELECT, UPDATE | DELETE, INSERT, SELECT, UPDATE | - | RN-039, RN-077, RN-078-B, RN-079-A, RN-079-B, RN-105-A y 22 más | R-G2-086, R-G2-088, R-G5-014, R-G5-017, R-G5-068, R-G6-030 y 4 más |
| V_ABRESTDCUENTASTT | Usada por el paquete | SELECT | SELECT | - | RN-044, RN-NEW-48 | RN-231 |

## Unidades de la forma

| Unidad | Categoría | Procedimientos | Reglas que aplican | Descartadas: motivo |
|---|---|---|---|---|
| ACT_CONSEC | Implementada | PRC_ASIGNAR_CONSECUTIVO | RN-033 | - |
| ANULAR_SINIESTRO | Implementada | PRC_ANULAR_AVISO_Y_DEUDA, PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES, PRC_CARGAR_AVISO_EXISTENTE, PRC_VALIDAR_PAGOS_ANULACION | RN-043, RN-044, RN-045, RN-047, RN-232, RN-234-A y 5 más | duplicada de R-G2-027 (RN-230): rama TOO_MANY_ROWS inalcanzable con SUM sin GROUP BY. y 2 más |
| BORRAR_DVA | Descartada | - | - | duplicada de R-G1-027 (borrado de la cabecera DVA huérfana). |
| BOTON_BARRA | Sin reglas en esta corrida | - | - | - |
| BUSCAR_ASEGURADO | Reglas en el paquete hermano | - | - | - |
| BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES) | Implementada | PRC_CARGAR_ESTUDIO_SOLICITUD | RN-118, RN-NEW-65 | - |
| CALCULAR_DESFASE | Implementada | PRC_CALCULAR_CONCEPTOS_DESFASE, PRC_REFLEJAR_RECUPERACION_EN_DEUDA, PRC_UPSERT_RECUPERACION_CONCEPTOS | RN-079-A, RN-079-B, RN-080, RN-201, RN-NEW-85 | duplicada de R-G5-010 (RN-203: el código está en CALCULAR_DESFASE, no en INSERTAR_RECUPERACION). |
| CALCULAR_DESFASE | INSERTAR_RECUPERACION | Implementada | PRC_CALCULAR_CONCEPTOS_DESFASE | RN-200 | - |
| CGDV$CHK_CHAR_REF_CODES | Sin reglas en esta corrida | - | - | - |
| CGFK$CHK_AMS_AMS_APR_FK | Implementada | PRC_VALIDAR_AMPARO_ENTRADA | RN-263-A, RN-263-B | - |
| CGFK$CHK_SNA_SNA_CAS_FK | Implementada | PRC_VALIDAR_CAUSA | RN-262-B | - |
| CGRI$CHK_AVSOS_SNSTROS | Descartada | - | - | duplicada de R-G2-058 (aviso con ajustes AJSTES_SNSTROS no se borra); RN-265 es la rutina CGRI de la misma comprobación. |
| CGRI$CHK_DDAS_VGNTES_ARRNDMNTO | Descartada | - | - | duplicada de R-G2-024 y R-G2-020 (no borrar deuda con avisos). |
| CGTE$CHECK_CONSTRAINT_VIO | Implementada | PRC_MAPEAR_ERROR_USUARIO_BD, PRC_MAPEAR_PK_DUPLICADA | RN-254-A, RN-254-B, RN-254-C, RN-256-A, RN-256-B | Control de flujo interno del manejador de errores de la forma (RETURN FALSE); sin efecto de negocio. y 2 más |
| CONCEPTO_PERIODO_ACTUAL (PR_VALIDA_CONCEPTO) | Implementada | PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO | RN-126-A | - |
| CONCEPTO_PERIODO_ANTERIOR (PR_VALIDA_CONCEPTO) | Implementada | PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO | RN-126-B | - |
| Commit implicito de los bloques DVA, SNA, AMS y VSN (POST en KEY-COMMIT) | Descartada | - | - | duplicada de R-G1-081, R-G1-083, R-G3-029, R-G5-064 y R-G2-087 (orden de persistencia del POST; en la API las validaciones van antes de pers |
| Commit implicito del bloque AMS | Implementada | PRC_ACTUALIZAR_AMPARO, PRC_INSERTAR_AMPARO, PRC_ORQ_ANULAR | RN-NEW-59, RN-NEW-60, RN-NEW-61 | - |
| Commit implicito del bloque DVA | Implementada | PRC_ACTUALIZAR_DESFASE_DEUDA, PRC_ACTUALIZAR_DEUDA_MORA, PRC_INSERTAR_DEUDA | RN-NEW-37, RN-NEW-38, RN-NEW-87 | DA-03: la fecha de desocupación la escribe PKG_NVDDES_INDMNZCNES.PRC_DESOCUPA (UPDATE de DVA_FCHA_DSCPCION y del estado del aviso a '05'), q y 1 más |
| Commit implicito del bloque SNA | Implementada | PRC_ACTUALIZAR_AVISO, PRC_INSERTAR_AVISO | RN-NEW-51, RN-NEW-52 | DA-04: duplicada de R-G2-091. Además incluía SNA_NMRO_PLZA, SNA_CLSE_PLZA y SNA_RAM_CDGO, que en el .fmt tienen Update Allowed = No y no se  y 1 más |
| Commit implicito del bloque VSN | Implementada | PRC_ACTUALIZAR_CONCEPTO_VALOR, PRC_ELIMINAR_CONCEPTO_VALOR, PRC_INSERTAR_CONCEPTO_VALOR | RN-NEW-93, RN-NEW-94, RN-NEW-95 | - |
| FU_ACTUALIZA_DEUDA | Implementada | PRC_CALCULAR_DEUDA_POR_CONCEPTO, PRC_RECONSTRUIR_DEUDA_VALORES, PRC_VERIFICAR_DEUDA_GENERADA | RN-NEW-100, RN-NEW-96, RN-NEW-97, RN-NEW-98, RN-NEW-99 | - |
| FU_BORRA_AMNTOS | Reglas en el paquete hermano | - | - | - |
| FU_BORRA_AMNTOS | FU_BORRA_LIQ | Descartada | - | - | DA-01: duplicada de R-G1-072, R-G1-073 y R-G1-074 del paquete de liquidación, que es dueña del borrado en cascada de aumentos y liquidacione |
| FU_BORRA_LIQ | Reglas en el paquete hermano | - | - | - |
| FU_VALIDA_SOLICITUD | Implementada | PRC_CARGAR_ARRENDATARIO_PRINCIPAL, PRC_CARGAR_DATOS_POLIZA, PRC_CARGAR_POLIZA_SOLICITUD, PRC_ELIMINAR_DEUDA_HUERFANA y 2 más | RN-012, RN-013, RN-014, RN-015, RN-016, RN-017 y 4 más | vigente=false: rama con mensaje comentado que ejecuta null. y 1 más |
| F_POLIZA_PROVISORIA | Implementada | PRC_VALIDAR_POLIZA_NO_PROVISORIA | RN-NEW-29 | - |
| F_VALIDA_VLRES_DDAS | Descartada | - | - | vigente=false: F_VALIDA_VLRES_DDAS sin invocadores activos (H-04). |
| GUARDAR_ARRENDATARIOS | Implementada | PRC_ASOCIAR_ARRENDATARIOS_DEUDA, PRC_CARGAR_ARRENDATARIOS_FUENTES, PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO, PRC_VALIDAR_DIRECCION_INMUEBLE | RN-236, RN-239-B, RN-NEW-54, RN-NEW-55, RN-NEW-56 | duplicada de R-G2-116, R-G2-108 y R-G2-112 (resumen de sus INSERT). |
| GUARDAR_ARRENDATARIOS (C_ARRNDTRIOS) | Implementada | PRC_CARGAR_ARRENDATARIOS_FALLBACK | RN-239-A | - |
| GUARDAR_ARRENDATARIOS (TPO_NIT = 'I') | Implementada | PRC_INSERTAR_DIRECCION_RIESGO | RN-237-B, RN-238-B | - |
| GUARDAR_ARRENDATARIOS (TPO_NIT = 'P') | Implementada | PRC_INSERTAR_DIRECCION_RIESGO | RN-237-A, RN-238-A | - |
| GUARDAR_ARRENDATARIOS (cursor ARRENDATARIOS) | Implementada | PRC_SOLICITAR_ARCHIVO_SOLICITUD, PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE | RN-235-C, RN-240-C | - |
| GUARDAR_ARRENDATARIOS (cursor NITS) | Implementada | PRC_SOLICITAR_ARCHIVO_SOLICITUD, PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE | RN-235-B, RN-240-B | - |
| GUARDAR_ARRENDATARIOS (cursor NITS_RET) | Implementada | PRC_SOLICITAR_ARCHIVO_SOLICITUD, PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE | RN-235-A, RN-240-A | - |
| INSERTAR_RECUPERACION | Implementada | PRC_UPSERT_RE01_DESDE_DESFASE | RN-202 | duplicada de R-G5-013 (hallazgo de redondeo registrado allí). |
| INSERTAR_RECUPERACION | ACT_CONSEC | Implementada | PRC_ASIGNAR_CONSECUTIVO | RN-204 | - |
| INSERTA_CONCEPTO_DEDUCIBLE | Sin reglas en esta corrida | - | - | - |
| KEY-CLRBLK (AMS) | Sin reglas en esta corrida | - | - | - |
| KEY-CLRBLK (SNA) | Descartada | - | - | ui: limpiar bloque y recalcular sumarios de pantalla (KEY-CLRBLK). |
| KEY-CLRBLK (VSN) | Sin reglas en esta corrida | - | - | - |
| KEY-CLRBLK (VSN) | KEY-DUPREC (VSN) | KEY-DUP-ITEM (VSN) | Descartada | - | - | ui: teclas anuladas en VSN (H-10). |
| KEY-CLRBLK / KEY-DUPREC / KEY-DUP-ITEM (AMS) | Descartada | - | - | ui: teclas anuladas en AMS (H-10). |
| KEY-CLRREC (SNA) | Descartada | - | - | ui: ajuste de sumario de pantalla al limpiar registro (KEY-CLRREC). |
| KEY-CLRREC (VSN) | Descartada | - | - | ui: KEY-CLRREC de VSN ajusta acumulados de pantalla al limpiar un registro. |
| KEY-COMMIT | Implementada | PRC_AJUSTAR_DEUDA_CANON_CUOTA, PRC_COPIAR_RESPONSABLE_COBRO, PRC_INSERTAR_AJUSTE_CANON_CUOTA, PRC_INVOCAR_VALIDAR_CUOTA y 5 más | RN-140, RN-141, RN-146, RN-147, RN-148, RN-149 y 8 más | Confirmación con Enter y GLOBAL.CAMBIO_FECHA son de pantalla; el recálculo por cambio de mora lo cubre R-G1-073. y 2 más |
| KEY-COMMIT (tramo límites de cobertura) | Implementada | PRC_CALCULAR_VENCIMIENTO_LIMITE, PRC_OBJETAR_POR_LIMITE | RN-160, RN-161, RN-162, RN-163 | - |
| KEY-COMMIT (tramo reservas MABO) | Implementada | PRC_CALCULAR_RESERVA, PRC_INGRESAR_RESERVA | RN-164, RN-165, RN-166, RN-167 | - |
| KEY-DELREC (DVA) | Implementada | PRC_ORQ_ANULAR | RN-042-B | - |
| KEY-DELREC (SNA) | Implementada | PRC_ORQ_ANULAR | RN-042-A | ui: ajuste de sumario de pantalla al borrar registro (KEY-DELREC); los sumarios los calcula R-G1-022. |
| KEY-DELREC (VSN) | Implementada | PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES, PRC_VALIDAR_BORRADO_CONCEPTO | RN-181, RN-182, RN-183-A | - |
| KEY-DELREC (VSN) | POST-DELETE (VSN) | Descartada | - | - | duplicada de R-G5-055 y R-G5-057 (descripción de la secuencia de borrado). |
| KEY-DUP-ITEM (AMS) | Sin reglas en esta corrida | - | - | - |
| KEY-DUP-ITEM (VSN) | Sin reglas en esta corrida | - | - | - |
| KEY-DUPREC (AMS) | Sin reglas en esta corrida | - | - | - |
| KEY-DUPREC (SNA) | Descartada | - | - | ui: ajuste de sumario de pantalla al duplicar registro (KEY-DUPREC). |
| KEY-DUPREC (VSN) | Sin reglas en esta corrida | - | - | - |
| KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) | Implementada | PRC_CALCULAR_RANGO_COBRO, PRC_CARGAR_AVISO_OBJETADO, PRC_CARGAR_FECHA_PAGO, PRC_ORQ_CARGAR_CONCEPTOS_ALTA y 2 más | RN-029-A, RN-029-B, RN-030, RN-NEW-21, RN-NEW-22, RN-NEW-23 y 4 más | - |
| KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) / F_POLIZA_PROVISORIA | Implementada | PRC_VALIDAR_POLIZA_NO_PROVISORIA | RN-028-A, RN-028-B | - |
| KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) | Implementada | PRC_ORQ_CARGAR_CONCEPTOS_ALTA, PRC_VALIDAR_MORA_UNICA, PRC_VALIDAR_PAGO_ANTERIOR, PRC_VALIDAR_RANGO_FECHA_MORA | RN-024, RN-025, RN-026, RN-027-A, RN-NEW-31, RN-NEW-32 | duplicada de R-G1-063 (misma regla de 180 días en otro trigger). |
| KEY-NEXT-ITEM (VSN.VSN_CNCPTO_VLOR) | Sin reglas en esta corrida | - | - | - |
| LOV CGFK$VSN_CNCPTO_VLOR | Implementada | PRC_VALIDAR_CONCEPTO_PRODUCTO | RN-NEW-90 | - |
| MENSAJE_ERRORES | Descartada | - | - | Código de error de Forms 40100 (primer registro); pantalla pura. y 2 más |
| MENSAJE_INFORMATIVOS | Sin reglas en esta corrida | - | - | - |
| NRO_SOL | Implementada | PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO | RN-NEW-57 | - |
| ON-CHECK-DELETE-MASTER (AMS) | Implementada | PRC_ORQ_ANULAR | RN-039 | duplicada de R-G2-019 (amparo no se borra con conceptos hijos). |
| ON-CHECK-DELETE-MASTER (DVA) | Implementada | PRC_ORQ_ANULAR | RN-040 | - |
| ON-CHECK-DELETE-MASTER (SNA) | Implementada | PRC_ORQ_ANULAR | RN-038 | - |
| ON-DELETE (SNA) | Implementada | PRC_ANULAR_AVISO_Y_DEUDA | RN-041 | - |
| ON-ERROR (AMS) | Implementada | PRC_MAPEAR_FK_AMPARO_HIJOS | RN-107-A, RN-107-B, RN-107-C, RN-107-D | Error de Forms 41105 de navegación (buscar amparos sin aviso). y 2 más |
| ON-ERROR (SNA) | Implementada | PRC_MAPEAR_FK_AVISO_HIJOS_1, PRC_MAPEAR_FK_AVISO_HIJOS_2 | RN-250, RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E y 2 más | Error de Forms 41105 de navegación (buscar avisos sin registro de deuda); en la API deuda y aviso se registran juntos. y 2 más |
| ON-ERROR (VSN) | Descartada | - | - | Error de Forms 41105/41106 de navegación (amparo requerido para buscar o insertar valores); en la API se registran juntos. y 1 más |
| POST-DELETE (VSN) | Sin reglas en esta corrida | - | - | - |
| POST-DELETE (VSN) | PR_BORRA_VALOR | Implementada | PRC_INVOCAR_BORRADO_LIQUIDACION | RN-229 | - |
| POST-FORM | Sin reglas en esta corrida | - | - | - |
| POST-INSERT (AMS) | Implementada | PRC_ORQ_PERSISTIR_CABECERA_ALTA | RN-105-A, RN-105-B | duplicada de R-G3-014 (RN-105: INSERTAR_RECUPERACION tras insertar el amparo). |
| POST-INSERT (SNA) | Implementada | PRC_ASOCIAR_ARRENDATARIOS_DEUDA | RN-NEW-50 | vigente=false: INSERTAR_LIMITE comentado (pasó a un trigger de BD). |
| POST-INSERT (VSN) | Implementada | PRC_INSERTAR_AUMENTOS_CONCEPTO, PRC_INSERTAR_VALORES_DEUDA_FALTANTES, PRC_INVOCAR_LIQUIDACION_ALTA, PRC_ORQ_PERSISTIR_DESFASE y 2 más | RN-173-B, RN-174-A, RN-174-B, RN-175, RN-178, RN-179 y 1 más | - |
| POST-QUERY (AMS) | Descartada | - | - | duplicada de R-G1-011 (significado de AMS_ESTDO). y 2 más |
| POST-QUERY (AMS) / CGDV$CHK_CHAR_REF_CODES | Implementada | PRC_CARGAR_SIGNIFICADOS_ESTADO | RN-075-C | - |
| POST-QUERY (AMS) / CGFK$CHK_AMS_AMS_APR_FK | Implementada | PRC_VALIDAR_AMPARO_ENTRADA | RN-NEW-07 | - |
| POST-QUERY (AMS) / PR_TIPO_DE_PRIMA | Implementada | PRC_CARGAR_TIPO_TARIFA_AMPARO | RN-NEW-08 | - |
| POST-QUERY (ARR_RET) | Descartada | - | - | duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; retirados). |
| POST-QUERY (ARR_RET) | POST-QUERY (ARR_VIG) | Implementada | PRC_CARGAR_ARRENDATARIOS_CONSULTA | RN-NEW-12 | - |
| POST-QUERY (ARR_VIG) | Descartada | - | - | duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; vigentes). |
| POST-QUERY (DVA) | Implementada | PRC_CARGAR_ARRENDATARIO_PRINCIPAL, PRC_CARGAR_POLIZA_SOLICITUD | RN-073, RN-NEW-01, RN-NEW-02 | vigente=false: TRAER_ULTIMO_AUMENTO comentada por lentitud. |
| POST-QUERY (SNA) | Implementada | PRC_CARGAR_AVISOS_CONSULTA, PRC_CARGAR_FECHA_PAGO | RN-NEW-04, RN-NEW-05, RN-NEW-06 | - |
| POST-QUERY (SNA) / CGDV$CHK_CHAR_REF_CODES | Implementada | PRC_CARGAR_SIGNIFICADOS_ESTADO | RN-075-A, RN-075-B | - |
| POST-QUERY (SNA) / CGFK$CHK_SNA_SNA_CAS_FK | Implementada | PRC_VALIDAR_CAUSA | RN-NEW-03 | - |
| POST-QUERY (VSN) | Implementada | PRC_CARGAR_CONCEPTOS_CONSULTA | RN-NEW-09, RN-NEW-10, RN-NEW-11 | duplicada de R-G1-018, R-G1-019 y R-G1-020 (POST-QUERY de VSN). |
| POST-UPDATE (DVA) | Implementada | PRC_ACTUALIZAR_DEUDA_MORA | RN-268 | - |
| POST-UPDATE (VSN) | Implementada | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO, PRC_INVOCAR_LIQUIDACION_CAMBIO, PRC_REGISTRAR_SINIESTRO_NUEVO, PRC_UPSERT_RECUPERACION_MENSUAL | RN-173-A, RN-176-A, RN-176-B, RN-180, RN-NEW-91 | - |
| POST-UPDATE (VSN) | POST-INSERT (VSN) | Implementada | PRC_ACTUALIZAR_RECUPERACION_RM, PRC_VALIDAR_RECUPERACION_MENSUAL_BASE | RN-172, RN-177 | - |
| POST-UPDATE (VSN) | POST-INSERT (VSN) | PRE-UPDATE (VSN) | PRE-INSERT (VSN) | Implementada | PRC_VALIDAR_PERIODOS_CONCEPTO | RN-NEW-103 | - |
| PRE-DELETE (DVA) | Descartada | - | - | Sin efecto: verificación con P_CHECK_BOTH=FALSE; cubierta por R-G2-024. |
| PRE-DELETE (SNA) | Descartada | - | - | Sin efecto: CGRI$CHK_AVSOS_SNSTROS con P_CHECK_BOTH=FALSE no comprueba nada; cubierta por R-G2-022. |
| PRE-INSERT (AMS) | Implementada | PRC_PREPARAR_DATOS_AMPARO | RN-100, RN-101, RN-102-A, RN-102-B | duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar). |
| PRE-INSERT (DVA) | Implementada | PRC_PREPARAR_DATOS_DEUDA | RN-269-A, RN-269-B | duplicada de R-G2-001 (misma validación RN-031 en PRE-INSERT de DVA). y 2 más |
| PRE-INSERT (SNA) | Implementada | PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO, PRC_INSERTAR_AVISO, PRC_MARCAR_AVISO_AUMENTO, PRC_PREPARAR_AUDITORIA_AVISO y 4 más | RN-031, RN-032, RN-034, RN-035-A, RN-035-B, RN-036 y 8 más | duplicada de R-G2-004 (condición de invocación y doble manejo de errores del mismo consecutivo). |
| PRE-INSERT (VSN) | Implementada | PRC_CALCULAR_TOTALES_CONCEPTO, PRC_PREPARAR_DATOS_CONCEPTO | RN-092-A, RN-NEW-92 | duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar). |
| PRE-QUERY (DVA) | Implementada | PRC_CARGAR_DEUDA_CONSULTA | RN-270 | - |
| PRE-QUERY (SNA) | Descartada | - | - | ui: advertencia de sumarios en consulta restringida; duplicada de R-G1-022. |
| PRE-QUERY (SNA) / CGFK$DEFAULT_WHERE | Descartada | - | - | ui: restricción de ENTER-QUERY por descripción de causa. |
| PRE-QUERY (SNA) / CGSD$GET_SUM_ON_QUERY | Implementada | PRC_CARGAR_AVISOS_CONSULTA | RN-NEW-13 | - |
| PRE-TEXT-ITEM (DVA.DVA_DIAS_DSFSE) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (DVA.DVA_DIAS_DSFSE) | PRE-TEXT-ITEM (DVA.DVA_VLOR_DSFSE) | Descartada | - | - | ui: guarda valores previos en variables de pantalla (ANT_*); el paquete los lee de BD. |
| PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA) | Implementada | PRC_CARGAR_AVISO_EXISTENTE | RN-NEW-30 | - |
| PRE-TEXT-ITEM (DVA.DVA_VLOR_DSFSE) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (SNA.SNA_POLIZA_SIMON) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_DIAS1) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_DIAS2) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_VLOR1) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_VLOR2) | Sin reglas en esta corrida | - | - | - |
| PRE-TEXT-ITEM (VSN.DRV_VLOR_AVSDO) | Reglas en el paquete hermano | - | - | - |
| PRE-TEXT-ITEM (VSN.VSN_PRDOS) | Descartada | - | - | ui: guarda valores previos en SVE_VSN_* de pantalla. |
| PRE-UPDATE (VSN) | Implementada | PRC_CALCULAR_TOTALES_CONCEPTO | RN-092-B | duplicada de R-G5-037 (RN-170 es el mismo cálculo del PRE-UPDATE con marca 'A'). |
| PRE-UPDATE (VSN) | PRE-INSERT (VSN) | Implementada | PRC_CALCULAR_TOTALES_CONCEPTO | RN-171 | - |
| PRESENTACION | Sin reglas en esta corrida | - | - | - |
| PR_BORRA_VALOR | Reglas en el paquete hermano | - | - | - |
| PR_BUSCAR_RSGOS_VGNTES | Implementada | PRC_AJUSTAR_MORA_A_PERIODO, PRC_CARGAR_FECHA_RETIRO, PRC_CARGAR_RIESGO_VIGENTE, PRC_INICIALIZAR_CONTEXTO y 5 más | RN-110, RN-111, RN-112, RN-113-A, RN-113-B, RN-114 y 10 más | Rama inalcanzable: el IF interno 'mora < RVI_FCHA_DSDE_ACTUAL' siempre se cumple dentro del ELSE externo. y 2 más |
| PR_BUSCAR_RSGOS_VGNTES_DIF_MRA | Implementada | PRC_AJUSTAR_ACUMULADOS_RECORTE, PRC_CARGAR_FECHA_AUMENTO_RIESGO, PRC_DECIDIR_RECORTE_PERIODOS, PRC_RECARGAR_POR_CAMBIO_MORA y 3 más | RN-127, RN-128-A, RN-128-B, RN-128-C, RN-128-D, RN-128-E y 10 más | duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO al terminar la carga); el resto es restablecimiento de banderas y foco de pantalla. |
| PR_BUSCA_CONCEPTO_SNSTRO | Implementada | PRC_VALIDAR_CONCEPTO_NO_REGISTRADO | RN-123 | - |
| PR_CAMBIA_LIQUIDACION | Reglas en el paquete hermano | - | - | - |
| PR_CAMBIO_SEGURO | Reglas en el paquete hermano | - | - | - |
| PR_COMMIT | Descartada | - | - | ui: PR_COMMIT con alerta CG$ASK_COMMIT y limpieza de bloque; el cálculo de deuda lo cubre R-G6-012. |
| PR_CONSULTA_RSGOS_SGMNTO | Implementada | PRC_CARGAR_CAMBIOS_ARRENDATARIOS | RN-074 | - |
| PR_CORREGIR_LIQ_AUMENTOS | Reglas en el paquete hermano | - | - | - |
| PR_DESCRIBE_CONCEPTO | Implementada | PRC_VALIDAR_CONCEPTO_PRODUCTO | RN-121, RN-122 | - |
| PR_ENVIA_LIQUIDACION | Reglas en el paquete hermano | - | - | - |
| PR_TIPO_DE_PRIMA | Descartada | - | - | duplicada de R-G1-017 (PR_TIPO_DE_PRIMA). y 1 más |
| PR_VALIDA_AMPARO | Descartada | - | - | vigente=false: PR_VALIDA_AMPARO sin invocadores (H-04). |
| PR_VALIDA_CONCEPTO | Implementada | PRC_RECALCULAR_CONCEPTO_UNICO | RN-125, RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-NEW-75 | Rama inalcanzable: repite la condición implícita del ELSE externo (mensaje informativo). |
| PR_VALIDA_PAGO_ANTERIOR | Implementada | PRC_VALIDAR_PAGO_ANTERIOR | RN-027-B | - |
| Propiedades de bloque ARR | Descartada | - | - | El bloque ARR no se usa: ningún trigger abre WINDOW3 ni navega a él (posible resto de versión anterior). |
| Propiedades de bloque ARR_RET / ARR_VIG | Implementada | PRC_CARGAR_ARRENDATARIOS_CONSULTA | RN-053 | - |
| Propiedades de bloque DVA | Implementada | PRC_ORQ_ANULAR | RN-042-C | - |
| Query WHERE del bloque DVA | Implementada | PRC_CARGAR_DEUDA_CONSULTA | RN-071 | - |
| Query WHERE del bloque SNA | Implementada | PRC_CARGAR_AVISOS_CONSULTA | RN-072 | - |
| RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) | Implementada | PRC_CARGAR_PERIODO_VIGENTE | RN-120-A, RN-NEW-67, RN-NEW-68, RN-NEW-69 | - |
| RIESGO_PERIODO_ANTERIOR (PR_BUSCAR_RSGOS_VGNTES) | Implementada | PRC_CARGAR_PERIODO_RECIBOS | RN-120-B, RN-NEW-70 | - |
| RIESGO_PERIODO_ANTERIOR / RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES_DIF_MRA) | Implementada | PRC_RECARGAR_POR_CAMBIO_MORA | RN-NEW-79 | - |
| RIESGO_PERIODO_ANTERIOR_R (PR_BUSCAR_RSGOS_VGNTES) | Implementada | PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION | RN-NEW-71 | - |
| TRAER_PERIODOS | Implementada | PRC_CARGAR_PERIODO_CONTABLE | RN-NEW-80, RN-NEW-81 | Rama inalcanzable de TRAER_PERIODOS (resta negativa >= 5 es siempre falsa). y 1 más |
| UP_VLDAR_RGSTRO_SNSTRO | Implementada | PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL | RN-NEW-82, RN-NEW-83 | - |
| VALIDAR_CUOTA | Reglas en el paquete hermano | - | - | - |
| VALIDAR_DEUDA | Implementada | PRC_VALIDAR_CONCEPTOS_MINIMOS | RN-NEW-104 | - |
| VALIDAR_DVA | Descartada | - | - | duplicada de R-G6-011 (RN-150: existencia de cabecera y aviso). |
| VALIDA_CNCPTO_SIN | Sin reglas en esta corrida | - | - | - |
| VALIDA_SEGURO_INDEMNIZA | Implementada | PRC_CALCULAR_AJUSTE_CANON_CUOTA | RN-NEW-101 | - |
| VERIFICAR_SIN_ANTERIOR | Implementada | PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO, PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR, PRC_VERIFICAR_MISMA_MORA | RN-NEW-33, RN-NEW-34, RN-NEW-35, RN-NEW-36 | duplicada de R-G1-068 (misma validación en VERIFICAR_SIN_ANTERIOR). y 1 más |
| WHEN-BUTTON-PRESSED (DRC.SALIR) | Descartada | - | - | duplicada de R-G2-105 (dirección del inmueble obligatoria); aquí es el botón SALIR de DRC (navegación). |
| WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) | Implementada | PRC_ANULAR_SINIESTRO, PRC_ORQ_ANULAR, PRC_VALIDAR_ENTRADA_ANULACION | RN-046, RN-048, RN-NEW-49 | - |
| WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS) | Implementada | PRC_CARGAR_ARRENDATARIOS_CONSULTA | RN-051-A, RN-051-B | - |
| WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) | Implementada | PRC_VALIDAR_DESOCUPACION | RN-067, RN-068 | Navegación: PR_COMMIT y CALL_FORM('IDSCPCION'). y 1 más |
| WHEN-CREATE-RECORD (DVA) | Sin reglas en esta corrida | - | - | - |
| WHEN-CREATE-RECORD (SNA) | Descartada | - | - | duplicada de R-G2-013 (herencia de póliza, clase y ramo al aviso); GLOBAL.DIRECCION es estado de pantalla. |
| WHEN-NEW-BLOCK-INSTANCE (DRC) | Implementada | PRC_CARGAR_DIRECCION_ESTUDIO | RN-NEW-53 | - |
| WHEN-NEW-RECORD-INSTANCE (VSN.VSN_PRDOS) | Descartada | - | - | duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO); aquí es el disparo al entrar a un registro de pantalla. |
| WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) | Implementada | FUN_ES_AMPARO_ADICIONAL, PRC_VALIDAR_AMPARO_ADICIONAL, PRC_VALIDAR_AMPARO_ENTRADA | RN-069, RN-081, RN-082 | duplicada de R-G2-122 (misma condición de desocupación para amparos '02'..'05'). |
| WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO) | Implementada | PRC_ORQ_VALIDAR_FECHAS_ALTA, PRC_VALIDAR_FECHA_AVISO | RN-021, RN-NEW-20 | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) | Implementada | PRC_VALIDAR_DESFASE_MANUAL | RN-076, RN-077 | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA) | Implementada | PRC_VALIDAR_RANGO_FECHA_MORA | RN-022, RN-023 | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) | Implementada | PRC_CARGAR_CAMBIOS_ARRENDATARIOS, PRC_CARGAR_MARCAS_DESEMPLEO, PRC_ORQ_CONSULTAR_CABECERA, PRC_VALIDAR_SOLICITUD | RN-011, RN-020-A, RN-NEW-18, RN-NEW-19 | Reinicio de variables de pantalla; el paquete calcula las marcas en cada llamada. y 1 más |
| WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo | Implementada | PRC_CARGAR_MARCAS_DESEMPLEO | RN-020-B | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA | Implementada | PRC_CARGAR_MARCAS_DESEMPLEO | RN-019 | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE | Implementada | PRC_CARGAR_MARCAS_DESEMPLEO | RN-018 | - |
| WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) | Implementada | PRC_CALCULAR_ACUMULADOS_DESFASE, PRC_UPSERT_RE01_DESDE_DESFASE, PRC_VALIDAR_DESFASE_MANUAL | RN-078-A, RN-078-B, RN-NEW-84 | - |
| WHEN-VALIDATE-ITEM (SNA.SNA_CAUSA_SNSTRO) | Implementada | PRC_VALIDAR_CAUSA | RN-262-A | - |
| WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO) | Implementada | PRC_CARGAR_ESTUDIO_SOLICITUD | RN-NEW-25 | duplicada de R-G1-048 y R-G1-051 (mismo cálculo y rechazo en otro trigger). |
| WHEN-VALIDATE-ITEM (SNA.SNA_POLIZA_SIMON) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_DIAS1) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_DIAS2) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_VLOR1) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_VLOR2) | Sin reglas en esta corrida | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) | Reglas en el paquete hermano | - | - | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) | Implementada | PRC_CALCULAR_ACUMULADOS_CONCEPTOS, PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA | RN-083, RN-084, RN-NEW-89 | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) | KEY-NEXT-ITEM (VSN.VSN_CNCPTO_VLOR) | Implementada | PRC_ORQ_CARGAR_CONCEPTOS_ALTA | RN-NEW-88 | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE) | Implementada | PRC_VALIDAR_FECHAS_CONCEPTO | RN-088, RN-089 | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) | Implementada | PRC_VALIDAR_FECHAS_CONCEPTO | RN-090, RN-091-A, RN-091-B | - |
| WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) | Implementada | PRC_AJUSTAR_PRIMER_MES_FRACCIONADO, PRC_CALCULAR_TOTALES_CONCEPTO, PRC_VALIDAR_PERIODOS_CONCEPTO | RN-085, RN-086, RN-087 | vigente=false: rama comentada de RN-086. |
| WHERE / ORDER BY del bloque ARR_RET | Implementada | PRC_CARGAR_ARRENDATARIOS_CONSULTA | RN-052 | - |

## Rutinas y triggers de la base que usa la forma

| Objeto | Tipo | Estado | Categoría | Detalle |
|---|---|---|---|---|
| PKG_CNTROL_RESERVA.PRC_GENERA_LOG | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA | rutina_paquete | DESCONOCIDO | La invoca el paquete | KEY-COMMIT |
| PKG_CNTROL_RESERVA.PRC_REF_CODES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_CNTROL_RESERVA.REGISTRO_CONTABLE_RSV | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.FUN_CDGO_RECUP | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_CONCEPTOS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_ESTDO_SNSTRO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_INSERT_VLRES_DDAS_TMP | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_OBJETAR | rutina_paquete | DESCONOCIDO | La invoca el paquete | KEY-COMMIT |
| PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-COMMIT |
| PKG_OPERACION.FUN_ANEXO_HOGAR | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_DESTINO_SOLICITUD | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_DIVISION_DIRECCION | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_MESES_HOGAR | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_REQUIERE_AMPARO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_REQUIERE_BASICO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_SERVICIO_ASISTENCIA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_TIENE_RETIRO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.FUN_VALIDA_PAGO_PLZA | rutina_paquete | DESCONOCIDO | La invoca el paquete | FU_VALIDA_SOLICITUD |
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
| PKG_OPERACION.PRC_NOVEDADES | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALIDAR_ANULADO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALIDA_MANUAL | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALORES_PRIMAS | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_OPERACION.PRC_VALOR_BASE | rutina_paquete | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO | rutina_paquete | DESCONOCIDO | La invoca el paquete | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PKG_SINIESTROS.FUN_CONSULTA_PERIODO | rutina_paquete | DESCONOCIDO | La invoca el paquete | PR_CAMBIO_SEGURO |
| PKG_SINIESTROS.FUN_FCHA_PAGO | rutina_paquete | DESCONOCIDO | La invoca el paquete | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.FUN_TPO_SNSTRO | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.FUN_VALIDA_ORDEN | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTROS.VALIDA_ORDEN_FECHA | rutina_paquete | DESCONOCIDO | El paquete no la invoca | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) |
| PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES | rutina_paquete | DESCONOCIDO | La invoca el paquete | PRE-INSERT (SNA) |
| PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA | rutina_paquete | DESCONOCIDO | La invoca el paquete | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE | rutina_paquete | DESCONOCIDO | La invoca el paquete | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PKG_SINIESTRO_DESEMPLEO.PRC_INS_ERRORES_INTERFAZ | rutina_paquete | DESCONOCIDO | El paquete no la invoca | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) |
| PK_TERCEROS.CLIENTE_RESTRINGIDO | rutina_paquete | DESCONOCIDO | La invoca el paquete | GUARDAR_ARRENDATARIOS |
| PK_TERCEROS.F_NOMBRES | rutina_paquete | DESCONOCIDO | La invoca el paquete | POST-QUERY (ARR_RET) |
| BUSCAR_CERTIFICADO | rutina_suelta | DESCONOCIDO | La invoca el paquete | PRE-INSERT (SNA) |
| DEDUCIBLES | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PR_ENVIA_LIQUIDACION |
| ENVIAR_CORREO | rutina_suelta | DESCONOCIDO | El paquete no la invoca | ENVIAR_CORREO_ELEC |
| FECHA_INGRESO_SEG | rutina_suelta | DESCONOCIDO | La invoca el paquete | KEY-COMMIT |
| FECHA_RETIRO_SEG | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PR_ENVIA_LIQUIDACION |
| FUN_FCHA_INGRSO | rutina_suelta | DESCONOCIDO | La invoca el paquete | KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) |
| FUN_PERMISO_USUARIO | rutina_suelta | DESCONOCIDO | La invoca el paquete | WHEN-BUTTON-PRESSED (TOOLBAR.DEVOLUCION) |
| FU_BORRA_CONCEPTO_DEUDA | rutina_suelta | DESCONOCIDO | La invoca el paquete | KEY-DELREC (VSN) |
| FU_RESTA_MES30 | rutina_suelta | DESCONOCIDO | La invoca el paquete | PR_ENVIA_LIQUIDACION |
| F_ESBISIESTO | rutina_suelta | DESCONOCIDO | La invoca el paquete | PR_ENVIA_LIQUIDACION |
| F_NMRCION_SNSTROS | rutina_suelta | DESCONOCIDO | La invoca el paquete | ACT_CONSEC |
| F_VALORES_ASEGURADOS | rutina_suelta | DESCONOCIDO | La invoca el paquete | WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) |
| IBUSCA_ARRENDATARIO | rutina_suelta | DESCONOCIDO | La invoca el paquete | POST-QUERY (DVA) |
| IBUSCA_POLIZA | rutina_suelta | DESCONOCIDO | La invoca el paquete | POST-QUERY (DVA) |
| INSERTAR_AUDITORIA | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PR_CAMBIO_SEGURO |
| INSERTA_CONCEPTO_LIQUIDACION | rutina_suelta | DESCONOCIDO | El paquete no la invoca | PR_ENVIA_LIQUIDACION |
| ANULA_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| AUD_AMNTOS_SNSTROS | trigger | ENABLED | La dispara también el paquete | AMNTOS_SNSTROS (DELETE, UPDATE) |
| AUD_BRRDO | trigger | ENABLED | El paquete no la dispara | LQDCNES_DTLLE (DELETE) |
| AUT_ESTDOS | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (INSERT, UPDATE) |
| AUT_ESTDOS_DVA | trigger | ENABLED | La dispara también el paquete | DDAS_VGNTES_ARRNDMNTOS (INSERT, UPDATE) |
| B_VLRES_DDAS | trigger | ENABLED | La dispara también el paquete | VLRES_DDAS (DELETE, UPDATE) |
| CO532_TR_INSERTA_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AMPROS_SNSTROS (INSERT) |
| CO532_TR_SINCRONIZA_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_ACTLZA_AVSOS | trigger | ENABLED | La dispara también el paquete | CASOS_CBRNZA (INSERT, UPDATE, DELETE) |
| TRG_ACTUALIZA_ESTADO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_AMNTOS_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | AMNTOS_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_AMPROS_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | AMPROS_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_AVSOS_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (INSERT, UPDATE, DELETE) |
| TRG_CLASIFICACION_SINIESTRO | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (INSERT) |
| TRG_DEUDOR_DEUDAS | trigger | ENABLED | La dispara también el paquete | DDAS_ARRNDTRIOS (INSERT, UPDATE) |
| TRG_HSTRCO_VLRES | trigger | ENABLED | La dispara también el paquete | VLRES_SNSTROS (UPDATE, DELETE) |
| TRG_INDUCCIONES_DDAS | trigger | ENABLED | La dispara también el paquete | DDAS_ARRNDTRIOS (INSERT, UPDATE) |
| TRG_LIMITE_SNSTRO | trigger | ENABLED | La dispara también el paquete | VLRES_SNSTROS (INSERT) |
| TRG_LQDCNES_CRM | trigger | ENABLED | El paquete no la dispara | LQDCNES (UPDATE, INSERT, DELETE) |
| TRG_LQDCNES_DTLLE_CRM | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT, DELETE) |
| TRG_LQDCNES_DTLLE_SNSTROS_RN | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE) |
| TRG_NVDES_MVNTOS_RESERVA | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_VALDA_VLD | trigger | ENABLED | La dispara también el paquete | AVSOS_SNSTROS (UPDATE) |
| TRG_VALIDA_FECHA | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT) |
| TRG_VLRES_DDAS | trigger | ENABLED | La dispara también el paquete | VLRES_DDAS (DELETE) |
| TRG_VLRES_DDAS_CRM | trigger | ENABLED | La dispara también el paquete | VLRES_DDAS (INSERT, UPDATE, DELETE) |
| TRG_VLRES_LQDCION_CRM | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE, INSERT, DELETE) |
| TRG_VLRES_SNSTROS_CRM | trigger | ENABLED | La dispara también el paquete | VLRES_SNSTROS (INSERT, UPDATE, DELETE) |
| TRI_ACT_DDAS | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE, INSERT) |
| TRI_ACT_LIQUI | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE, INSERT, DELETE) |
| TRI_DDCNES_ATMTCAS | trigger | ENABLED | El paquete no la dispara | VLRES_LQDCION (UPDATE) |
| TR_AUD_ACTLZCION | trigger | ENABLED | La dispara también el paquete | LQDCNES_DTLLE (UPDATE, INSERT, DELETE) |
| TR_DEUDAS_CLIENTES | trigger | ENABLED | La dispara también el paquete | AMPROS_SNSTROS (INSERT) |
| TR_LQD_FCHA | trigger | ENABLED | El paquete no la dispara | LQDCNES (UPDATE, INSERT, DELETE) |
| TR_VLDAR_VLRES | trigger | ENABLED | La dispara también el paquete | VLRES_SNSTROS (INSERT, UPDATE) |
