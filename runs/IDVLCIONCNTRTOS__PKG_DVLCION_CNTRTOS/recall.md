# Cobertura del catálogo RN del documento

- RN del documento en el alcance: 16
- Con al menos una regla que aplica al paquete: 16 (100%)
- Solo con reglas descartadas: 0
- Sin ninguna regla: 0
- Reglas del código que aplican y no están en el catálogo: 41

> El catálogo lo generó un modelo a partir del .fmt; un RN sin regla puede ser un error del documento.

## Solo descartadas (revisar en el Gate 1)

| RN | Descripción del documento | Reglas | Motivo |
|---|---|---|---|

## Sin ninguna regla

| RN | Descripción del documento |
|---|---|

## Reglas del código que el catálogo no lista

| Regla | Descripción |
|---|---|
| R-G1-003 | PRE-QUERY: si GLOBAL.SOLICITUD es distinto de '0', el número de solicitud de consulta se toma de la global (NVL a 0). |
| R-G1-008 | Obtiene la identificación del tomador de la póliza (V_IDENTIFICACION) para comparar con el usuario que ingresó el siniestro. Ante cualquier error queda NULL. |
| R-G1-009 | Decodifica el estado del siniestro con el dominio ESTADO_SINIESTRO de CG_REF_CODES; si no existe, la descripción queda NULL. |
| R-G1-010 | Decodifica el estado de pago con el dominio ESTADO_SINIESPAGO de CG_REF_CODES; si no existe, la descripción queda NULL. |
| R-G1-012 | Canon de arrendamiento vigente: valor del concepto '01' en RSGOS_VGNTES_VLRES para la solicitud, póliza, clase (P_CODIGO_CLASE) y ramo (P_CODIGO_RAMO). |
| R-G1-013 | Si no hay canon vigente, toma el último canon (concepto '01', máxima RHV_FCHA_MDFCCION) de RSGOS_RCBO_VLOR. Si tampoco hay dato, el canon es 0; ante otro error informa sin detener. |
| R-G1-014 | Cuota de administración vigente: valor del concepto '02' en RSGOS_VGNTES_VLRES. |
| R-G1-015 | Si no hay cuota vigente, toma la última (concepto '02', máxima RHV_FCHA_MDFCCION) de RSGOS_RCBO_VLOR; si no hay dato, la cuota es 0; ante otro error informa sin detener. |
| R-G1-016 | Fecha de ingreso de la solicitud: se lee de SLCTDES_ESTDIOS por SES_NMRO = número de solicitud. |
| R-G1-017 | Si la solicitud no está en SLCTDES_ESTDIOS, busca ARR_SES_NMRO en ARRNDTRIOS por ARR_NMRO_SLCTUD y toma la fecha de ingreso de esa solicitud. |
| R-G1-018 | Si tampoco se encuentra en ARRNDTRIOS, error y se detiene la consulta; con otros errores solo informa. Nota: el bloque anidado atrapa NO_DATA_FOUND de la segunda consulta también. |
| R-G1-019 | Inquilino vigente: identificación, tipo y nombre (PK_TERCEROS.F_NOMBRES) desde RSGOS_VGNTES por solicitud, póliza, clase y ramo. |
| R-G1-020 | Primer respaldo del inquilino: último registro (máxima RIR_FCHA_MDFCCION) de RSGOS_RCBOS. Otro error informa sin detener. |
| R-G1-021 | Segundo respaldo del inquilino: arrendatario principal (ARR_TPO_ARRNDTRIO = 'P') de ARRNDTRIOS por ARR_SES_NMRO. |
| R-G1-022 | Tercer respaldo del inquilino: arrendatario con tipo 'I' de ARRNDTRIOS; si no existe, los datos quedan sin asignar (NULL). |
| R-G1-023 | Dirección de riesgo: DI_DIRECCION de DIRECCIONES con tipo 'R' para la solicitud. |
| R-G1-024 | Si no hay dirección de riesgo, solo informa (FALSE, no detiene). Otros errores también solo informan. |
| R-G1-027 | Determina la clase de siniestro (recuperatorio o no) con VALIDA_SIN_RECUP sobre el número de siniestro. |
| R-G1-028 | Calcula la deuda redondeada a 0 decimales con CONSULTAR_DEUDA_DEV (librería LIQUIDADEUDAS), con NVL a 0. |
| R-G1-029 | Si falla el cálculo de la deuda, error que detiene la consulta. |
| R-G1-030 | Texto de la deuda: si es 0, no hay valores para descontar; si es menor a 0, valor a girar (deuda * -1); si es mayor a 0, valor a descontar. Formato '999,999,999'. |
| R-G1-031 | Amparo del siniestro: código, descripción y usuario (AMS_USRIO) uniendo AMPROS_SNSTROS con AMPROS_PRDCTO por ramo y código de amparo. |
| R-G1-032 | Si no hay amparo del siniestro, error que detiene la consulta. |
| R-G1-033 | Cualquier otro error al consultar el amparo detiene la consulta. |
| R-G1-036 | Usuario que ingresó el siniestro: si el usuario del amparo coincide con la identificación del tomador se muestra 'SIOS'; si no, el código del usuario. |
| R-G1-037 | La fecha de devolución se inicializa con SYSDATE en el POST-QUERY. |
| R-G1-038 | Devolución previa: lee causal, fecha, texto, descripción, usuario y fecha de modificación de CNTRTOS_DVLVER unido a DVLCION_CNTRTOS por el número de siniestro. |
| R-G1-039 | Sin devolución previa se limpian causal, texto, descripción, usuario, fecha de modificación y nombre de usuario, y la fecha de devolución queda en SYSDATE (cambio de Mantis 6409, 23/04/2012). |
| R-G1-040 | Otro error al consultar la devolución previa detiene el flujo. |
| R-G1-041 | Si la devolución previa tiene usuario, busca su nombre en USRIOS (comparación en mayúsculas, ROWNUM = 1) y marca ES_USRIO_SAI = 'SI'. |
| R-G1-042 | Si el usuario no está en USRIOS, ES_USRIO_SAI = 'NO' y el nombre se busca en PK_TERCEROS.F_NOMBRES con tipo 'CC' y, si es NULL, con tipo 'NT'. Cualquier error deja el nombre NULL (ESTCORE-10289, 15/05/2024; Mantis 65961). |
| R-G1-043 | Sin usuario de devolución, el nombre de usuario queda NULL. |
| R-G1-044 | Cualquier excepción no controlada del POST-QUERY detiene el flujo con mensaje. |
| R-G1-048 | PRE-DELETE del bloque SNA borra la devolución previa del siniestro en CNTRTOS_DVLVER. Con KEY-DELREC bloqueado (RN-019) y Delete Allowed = No en el bloque, la ruta es prácticamente inalcanzable. Un error solo informa (FALSE). |
| R-G1-049 | Commit implícito del bloque CND. TABLE USAGES lista como base SSPNSNES_SNSTROS (SEL INS), copiada del generador; el bloque tiene Insert Allowed = Yes, Update/Delete = No y DML Data Target Type = None, y KEY-COMMIT solo ejecuta GRABAR (sin COMMIT_FORM). La grabación real de la devolución la hace PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION. |
| R-G1-050 | WHEN-VALIDATE-ITEM de CND_CDGO_DVLCION: busca la descripción de la causal en DVLCION_CNTRTOS; si falla, la descripción queda NULL. |
| R-G1-066 | Ejecuta la devolución con PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION (solicitud, fecha de siniestro, fecha de devolución, usuario P_CODIGO_USUARIO, estado '03'/'04', módulo P_CODIGO_MODULO, observaciones, causal) y hace COMMIT. Cambia el estado del siniestro y liquida según la documentación. |
| R-G1-067 | Éxito de la devolución: mensaje con tipo 'E' y FALSE (solo informa). Si PRC_DEVOLUCION falla, muestra SQLERRM y levanta FORM_TRIGGER_FAILURE. |
| R-G1-068 | Ante cualquier excepción en GRABAR (incluida FORM_TRIGGER_FAILURE de las validaciones, ya que el handler envuelve todo el cuerpo), informa SQLERRM como 'I', hace CLEAR_FORM(NO_VALIDATE, FULL_ROLLBACK) y reinicia la presentación. Por esto los errores de las reglas de GRABAR terminan limpiando la forma. |
| R-G1-069 | Datos que se registran en la devolución por PRC_DEVOLUCION/CNTRTOS_DVLVER según los campos del bloque CND: causal, fecha, observaciones, ramo, siniestro, usuario P_CODIGO_USUARIO (CND_USRIO), fecha de modificación y módulo P_CODIGO_MODULO (CND_MDLO_RLZA). La forma no hace este INSERT directo; se deduce de los ítems con columna CND_* y el PRE-DELETE. |
| R-G1-070 | Valores iniciales de la devolución: CND_USRIO = P_CODIGO_USUARIO, CND_MDLO_RLZA = P_CODIGO_MODULO, CND_FCHA_MDFCCION = fecha de base de datos, CND_FCHA_DVLCION = fecha de base de datos; el radio ESTADO inicia en 'N' (opciones Desistido '04', Terminado '03'). |
