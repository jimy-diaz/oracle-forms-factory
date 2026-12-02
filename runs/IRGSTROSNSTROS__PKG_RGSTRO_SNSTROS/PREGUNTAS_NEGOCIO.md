# Preguntas abiertas: IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS

**Generado por la fábrica de reglas:** 2026-12-01  
**Preguntas abiertas:** 32. Reglas implícitas de triggers por confirmar: 0 (ver el tablero).

> Responsable y prioridad son una sugerencia por palabras clave; se corrigen en el tablero.

## Negocio (14)

- **D-02** [alta] RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NEW-25, RN-235, RN-268, RN-NEW-33.
  - Propuesta: RN-021 se rechaza (C_ERR_FECHA_AVISO_FUTURA). RN-NEW-25, RN-235 y RN-NEW-33 solo advierten, como la forma. Confirmar con negocio.
  - Origen: design.json. Reglas: RN-021, RN-NEW-25, RN-235-A, RN-NEW-33.  
  - Respuesta: ______________________

- **D-03** [alta] RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo.
  - Propuesta: Se rechaza (C_ERR_CAUSA_NO_EXISTE). En la consulta solo advierte (RN-NEW-03).
  - Origen: design.json. Reglas: RN-262-A, RN-262-B, RN-NEW-03.  
  - Respuesta: ______________________

- **D-04** [alta] Mora en amparos adicionales: RN-NEW-23 y RN-NEW-24 piden mora = fecha de aviso, pero DA-19 prohibe cambiar mora y deuda del aviso al agregar un amparo.
  - Propuesta: Se conserva la mora del aviso existente y la fecha de aviso del amparo adicional se informa en P_FCHA_AVISO sin tocar la deuda. Pendiente de verificar con datos.
  - Origen: design.json. Reglas: RN-NEW-23, RN-NEW-24.  
  - Respuesta: ______________________

- **D-15** [alta] Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38.
  - Propuesta: El UPDATE ubica la fila por la mora anterior leida del aviso (RN-NEW-30). Los VLRES_DDAS y las tablas hijas con la mora como clave deben revisarse con el DBA.
  - Origen: design.json. Reglas: RN-NEW-38, RN-NEW-30.  
  - Respuesta: ______________________

- **(cabecera):6413** [media] En (cabecera): el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA; asignarlos cuando se publique su especificacion.
  - Origen: PKG_RGSTRO_SNSTROS.pkb / (cabecera).  
  - Respuesta: ______________________

- **(cabecera):6452** [media] En (cabecera): el brief no declara los demas campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
  - Origen: PKG_RGSTRO_SNSTROS.pkb / (cabecera).  
  - Respuesta: ______________________

- **(cabecera):6503** [media] En (cabecera): el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
  - Origen: PKG_RGSTRO_SNSTROS.pkb / (cabecera).  
  - Respuesta: ______________________

- **D-11** [media] RN-232 filtra por poliza, que no se pide al llamador.
  - Propuesta: El aviso se ubica por SNA_PK (siniestro y ramo) y se verifica que la solicitud coincida; la poliza se toma del aviso.
  - Origen: design.json. Reglas: RN-232.  
  - Respuesta: ______________________

- **D-12** [media] Modo de carga de conceptos en el amparo basico.
  - Propuesta: Lista P_CONCEPTOS vacia = carga automatica (RN-110 a RN-NEW-66); lista informada = modo manual con PR_VALIDA_CONCEPTO (RN-NEW-88). Amparos adicionales siempre manual (DA-19).
  - Origen: design.json. Reglas: RN-110, RN-NEW-88.  
  - Respuesta: ______________________

- **D-14** [media] RN-202: el UPDATE de RE01 usa ROUND(DIAS/30) y el INSERT DIAS/30 sin redondeo.
  - Propuesta: Se usa DIAS/30 sin redondeo en ambos (como RN-079-A y RN-078-B).
  - Origen: design.json. Reglas: RN-202, RN-078-B.  
  - Respuesta: ______________________

- **PRC_CALCULAR_RANGO_COBRO:1868** [media] En PRC_CALCULAR_RANGO_COBRO: RN-NEW-23/24 piden mora = aviso; DA-19 prohibe cambiar la mora del aviso existente (D-04)
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_CALCULAR_RANGO_COBRO.  
  - Respuesta: ______________________

- **PRC_CALCULAR_TOTALES_CONCEPTO:2611** [media] En PRC_CALCULAR_TOTALES_CONCEPTO: el total del canon 01 en aviso normal lo provee la carga (secciones 2 y 6)
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_CALCULAR_TOTALES_CONCEPTO.  
  - Respuesta: ______________________

- **PRC_CARGAR_DATOS_POLIZA:633** [media] En PRC_CARGAR_DATOS_POLIZA: T_CONTEXTO no tiene campo para POL_FCHA_HSTA_ACTUAL (vigencia actual hasta de PLZAS)
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_CARGAR_DATOS_POLIZA.  
  - Respuesta: ______________________

- **PRC_VALIDAR_CONCEPTO_PRODUCTO:2405** [media] En PRC_VALIDAR_CONCEPTO_PRODUCTO: RN-122 el constituido de conceptos S lo provee la carga del seguro (secciones 2 y 6)
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_VALIDAR_CONCEPTO_PRODUCTO.  
  - Respuesta: ______________________

## Arquitectura (18)

- **D-06** [alta] RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION por enlace PSAI_PSAIJ.WORLD) dentro de la misma transaccion.
  - Propuesta: Un DBA debe confirmar que la escritura remota en CARPETA_UBICACION es aceptable y como queda el COMMIT distribuido. Tambien POLIZAS_SIMON se lee por otro enlace (RN-NEW-82).
  - Origen: design.json. Reglas: RN-155-A, RN-155-B, RN-NEW-82.  
  - Respuesta: ______________________

- **D-07** [alta] PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA y PKG_OPERACION.PRC_NOVEDADES hacen COMMIT o ROLLBACK sin bandera.
  - Propuesta: La reserva se invoca como ultimo paso. Si rechaza, ya se hizo ROLLBACK de todo lo pendiente y el resultado es C_ERR_RESERVA. Confirmar con el dueno del paquete.
  - Origen: design.json. Reglas: RN-167.  
  - Respuesta: ______________________

- **D-13** [alta] RN-NEW-91 en aviso con aumento: la lista de dependencias incluye PRC_CAMBIAR_SEGURO ademas de PRC_CAMBIAR_LIQUIDACION.
  - Propuesta: Se invoca PRC_CAMBIAR_SEGURO tras PRC_CAMBIAR_LIQUIDACION cuando cambia el avisado de 01 o 02 con aviso A. Confirmar con el equipo de liquidacion.
  - Origen: design.json. Reglas: RN-NEW-91.  
  - Respuesta: ______________________

- **(cabecera):6153** [media] En (cabecera): las columnas de las tablas remotas salen solo del codigo de la forma; un DBA debe confirmarlas.
  - Origen: PKG_RGSTRO_SNSTROS.pkb / (cabecera).  
  - Respuesta: ______________________

- **D-01** [media] Origen de las constantes C_CNF_*.
  - Propuesta: Quedan como constantes de la especificacion con su valor actual. Proponer leerlas de una tabla de parametros (PRMTROS u otra) en una version posterior.
  - Origen: design.json. Reglas: RN-NEW-17, RN-020-B, RN-129, RN-148, RN-163.  
  - Respuesta: ______________________

- **D-05** [media] La anulacion no consulta permiso del usuario (RN-048) y confirma sin pedir confirmacion (RN-NEW-49).
  - Propuesta: Se replica; la autorizacion queda a cargo de la capa que invoca la API. Decision de seguridad pendiente de la persona.
  - Origen: design.json. Reglas: RN-048, RN-NEW-49.  
  - Respuesta: ______________________

- **D-08** [media] Triggers de la base que el diseno da por ciertos: AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIESTRO, TRG_ACTUALIZA_ESTADO, TRG_HSTRCO_VLRES, TRG_LIMITE_SNSTRO, TR_VLDAR_VLRES, TRG_VALDA_VLD, TR_DEUDAS_CLIENTES, TRG_DEUDOR_DEUDAS.
  - Propuesta: No se duplica su trabajo. Sus errores ORA-20xxx se traducen con PRC_MAPEAR_ERROR_USUARIO_BD. Una persona debe confirmar que ANULA_SINIESTRO y TRG_ACTUALIZA_ESTADO aceptan los UPDATE de la anulacion en el orden diseno.
  - Origen: design.json. Reglas: RN-234-A, RN-NEW-51, RN-NEW-93.  
  - Respuesta: ______________________

- **D-09** [media] VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-93 no confirma que se escriban.
  - Propuesta: Se validan como entrada (RN-088 a RN-091) y se usan para los periodos; el INSERT las escribe solo si el aprobador confirma. Por defecto no se escriben.
  - Origen: design.json. Reglas: RN-NEW-93, RN-088, RN-090.  
  - Respuesta: ______________________

- **D-10** [media] Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA), SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR, CGDV$ y CGFK$ (de la forma).
  - Propuesta: F_POLIZA_PROVISORIA es unidad interna de la forma: reimplementar con la rutina SIM_* solo si existe en la base; confirmar nombre y firma antes de generar.
  - Origen: design.json. Reglas: RN-028-A, RN-028-B, RN-NEW-82.  
  - Respuesta: ______________________

- **D-16** [media] Operaciones publicas con 4 parametros.
  - Propuesta: PRC_REGISTRAR_SINIESTRO lleva P_ENTRADA, P_CONFIRMAR, P_SALIDA y P_RESULTADO para devolver el numero de siniestro y las advertencias.
  - Origen: design.json.  
  - Respuesta: ______________________

- **D-17** [media] Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-NEW-36, RN-NEW-101 (TOO_MANY_ROWS), RN-NEW-97 (VSN_CDGO_AMPRO <> 01), RN-NEW-99 (WHERE sin mora y VLD_NMRO_PGOS = 1), RN-NEW-100 (cuenta con items).
  - Propuesta: Se replican salvo lo que fijan DA-05 a DA-09, DA-11 y DA-17. RN-NEW-100 y RN-152 cuentan con los parametros de la operacion.
  - Origen: design.json. Reglas: RN-022, RN-NEW-101, RN-NEW-97, RN-NEW-99, RN-NEW-100.  
  - Respuesta: ______________________

- **D-18** [media] Tipos de P_CDGO_SUCURSAL, P_CDGO_COMPANIA, P_DIRECCION_INMUEBLE y VSN_CNCPTO_VLOR no figuran en el diccionario entregado.
  - Propuesta: Se declaran NUMBER, NUMBER, VARCHAR2(200) y VARCHAR2(4). Confirmar contra la base antes de generar.
  - Origen: design.json. Reglas: RN-015, RN-NEW-53.  
  - Respuesta: ______________________

- **PRC_ARMAR_ENTRADA_LIQUIDACION:3294** [media] En PRC_ARMAR_ENTRADA_LIQUIDACION: nombres de campos de PKG_LQDCN_SNSTROS.T_ENTRADA y banderas (aviso con aumento) por confirmar
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_ARMAR_ENTRADA_LIQUIDACION.  
  - Respuesta: ______________________

- **PRC_RECARGAR_POR_CAMBIO_MORA:4480** [media] En PRC_RECARGAR_POR_CAMBIO_MORA: confirmar que PRC_CARGAR_PERIODO_CONTABLE (seccion 2) toma P_CTX.FCHA_MRA como fecha base
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_RECARGAR_POR_CAMBIO_MORA.  
  - Respuesta: ______________________

- **PRC_RESOLVER_CARGA_RETIRO:4157** [media] En PRC_RESOLVER_CARGA_RETIRO: confirmar que PRC_CARGAR_PERIODO_CONTABLE (seccion 2) toma P_CTX.FCHA_MRA como fecha base
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_RESOLVER_CARGA_RETIRO.  
  - Respuesta: ______________________

- **PRC_VALIDAR_POLIZA_NO_PROVISORIA:1794** [media] En PRC_VALIDAR_POLIZA_NO_PROVISORIA: confirmar nombre y firma de SIM_PCK_NOVEDADES_LIBERTADOR (D-10) y mover 3/37/486 a la especificacion
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_VALIDAR_POLIZA_NO_PROVISORIA.  
  - Respuesta: ______________________

- **PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL:4242** [media] En PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL: D-10, confirmar nombre y firma de SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL.  
  - Respuesta: ______________________

- **PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE:4967** [media] En PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE: el codigo de modulo (P_CODIGO_MODULO de la forma) no esta en T_ENTRADA ni en las constantes
  - Origen: PKG_RGSTRO_SNSTROS.pkb / PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE.  
  - Respuesta: ______________________

