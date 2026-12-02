# Preguntas abiertas: IRGSTROSNSTROS__PKG_LQDCN_SNSTROS

**Generado por la fábrica de reglas:** 2026-12-01  
**Preguntas abiertas:** 21. Reglas implícitas de triggers por confirmar: 0 (ver el tablero).

> Responsable y prioridad son una sugerencia por palabras clave; se corrigen en el tablero.

## Negocio (13)

- **D-20** [alta] Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban en la pantalla fuera de las funcionalidades F13 y F14. El catalogo solo explica el periodo 1 al cambiar (RN-NEW-05, RN-227-D). Ademas, al generar por la rama no A de PRC_CAMBIAR_LIQUIDACION tambien se necesitan.
  - Propuesta: Recibirlos en T_ENTRADA para generar liquidacion y para cambiar liquidacion cuando el aviso no es A (los valida PRC_VALIDAR_ENTRADA). Si registro no puede calcularlos, definir la regla de calculo en otra corrida.
  - Origen: design.json. Reglas: RN-NEW-21, RN-NEW-20, RN-216-A, RN-218-A.  
  - Respuesta: ______________________

- **D-22** [alta] RN-227-B, RN-227-C y RN-229-F ignoran todos los errores (WHEN OTHERS THEN NULL) y borran detalles sin filtrar estado; el trigger AUD_BRRDO lanza -20500 si la liquidacion esta pagada. Las convenciones prohiben ese patron.
  - Propuesta: Capturar -20500 por nombre, registrarlo en el log y continuar (el comportamiento visible de la forma); cualquier otro error rechaza con C_ERR_BORRAR_DETALLE_LIQUIDACION. Confirmar si borrar detalles pagados debe quedar permitido.
  - Origen: design.json. Reglas: RN-227-B, RN-227-C, RN-229-F.  
  - Respuesta: ______________________

- **D-30** [alta] RN-218-B: en el periodo 2 con ambos valores distintos de cero, generar toma el mayor de VLOR1 y VLOR2 y cambiar toma VLOR1.
  - Propuesta: Conservar cada comportamiento segun el modo del contexto. Decision pendiente de la persona.
  - Origen: design.json. Reglas: RN-218-B.  
  - Respuesta: ______________________

- **D-33** [alta] RN-NEW-10: en la rama de rechazo no bloqueante el resultado de PRC_NOVEDADES no se evalua; un error no se muestra.
  - Propuesta: Evaluar el mensaje y devolver C_ERR_NOVEDAD_AUMENTO, porque ignorarlo deja el aviso sin novedad. Si la persona decide replicar, solo se registra en el log.
  - Origen: design.json. Reglas: RN-NEW-10.  
  - Respuesta: ______________________

- **D-36** [alta] RN-NEW-18 y RN-NEW-19 decidian en la forma entre PR_CAMBIA_LIQUIDACION y PR_ENVIA_LIQUIDACION; DA-18 deja dos operaciones publicas y no dice quien las elige.
  - Propuesta: Registro invoca PRC_GENERAR_LIQUIDACION en el alta y PRC_CAMBIAR_LIQUIDACION en la actualizacion. Esta ultima aplica el criterio: con concepto 01 o 02 y avisado distinto del previo, si el aviso es A cambia la liquidacion y si no genera. Con otro concepto o sin cambio termina OK sin hacer nada.
  - Origen: design.json. Reglas: RN-NEW-18, RN-NEW-19.  
  - Respuesta: ______________________

- **(cabecera):1494** [media] En (cabecera): T_CONTEXTO no tiene un campo para el desde efectivo del periodo 2.
  - Origen: PKG_LQDCN_SNSTROS.pkb / (cabecera).  
  - Respuesta: ______________________

- **D-26** [media] Pregunta para negocio (DA-20): SNA_FCHA_ULTMO_PGO podria ser la fecha de pago que usa la forma o solo el ultimo pago efectuado.
  - Propuesta: Mientras no se confirme se usa PKG_SINIESTROS.FUN_FCHA_PAGO, como PRC_CARGAR_FECHA_PAGO.
  - Origen: design.json. Reglas: RN-NEW-12, RN-225.  
  - Respuesta: ______________________

- **D-27** [media] RN-098: el documento agrega que solo aplica con SNA_DSCRPCION_ESTDO nulo, condicion que el codigo de la forma no muestra.
  - Propuesta: Implementar el codigo de la forma (sin condicion sobre SNA_DSCRPCION_ESTDO). Decision de la persona.
  - Origen: design.json. Reglas: RN-098.  
  - Respuesta: ______________________

- **D-31** [media] RN-223: en el periodo 2 la forma compara DIAS1 en vez de DIAS2.
  - Propuesta: Comparar DIAS2 en el periodo 2. Si la persona prefiere replicar la forma, comparar DIAS1.
  - Origen: design.json. Reglas: RN-223.  
  - Respuesta: ______________________

- **D-32** [media] RN-219-B: con tarifa U, generar no asigna el desde (queda nulo, y LQT_FCHA_DSDE es NOT NULL) y el periodo 2 usa VLOR1 y fechas del periodo 1.
  - Propuesta: Usar desde1 como desde y los datos de cada periodo. Decision pendiente de la persona.
  - Origen: design.json. Reglas: RN-219-B.  
  - Respuesta: ______________________

- **D-34** [media] RN-214-B: SQL%NOTFOUND tras un procedimiento externo no es confiable.
  - Propuesta: Decidir el error solo por el MENSAJE de INSERTA_CONCEPTO_LIQUIDACION y por excepciones.
  - Origen: design.json. Reglas: RN-214-B.  
  - Respuesta: ______________________

- **PRC_CARGAR_DESTINO_DIVISION:683** [media] En PRC_CARGAR_DESTINO_DIVISION: tipo de direccion (DI_TPO_DRCCION) sin definir, ver D-25; con varias filas devuelve error
  - Origen: PKG_LQDCN_SNSTROS.pkb / PRC_CARGAR_DESTINO_DIVISION.  
  - Respuesta: ______________________

- **PRC_INSERTAR_LIQUIDACION:1876** [media] En PRC_INSERTAR_LIQUIDACION: el desde efectivo de cada periodo debe quedar en P_FCHA_DSDE1/P_FCHA_DSDE2 de la entrada (secciones 3 y 4)
  - Origen: PKG_LQDCN_SNSTROS.pkb / PRC_INSERTAR_LIQUIDACION.  
  - Respuesta: ______________________

## Arquitectura (7)

- **D-16** [alta] PKG_OPERACION.PRC_NOVEDADES hace COMMIT y ROLLBACK sin bandera. Con P_CONFIRMAR FALSE confirmaria o desharia el trabajo pendiente del paquete de registro.
  - Propuesta: Dejar la llamada lo mas tarde posible dentro de PRC_CAMBIAR_SEGURO (despues de todas las validaciones) y pedir a su dueno una bandera de no confirmar. Mientras tanto, avisar a registro de que esa operacion puede confirmar su transaccion.
  - Origen: design.json. Reglas: RN-209, RN-NEW-10, RN-210-A.  
  - Respuesta: ______________________

- **D-29** [alta] Los acumulados AMS_*, SNA_* y DVA.SUM_* eran items de pantalla. No esta definido que paquete guarda los acumulados de AMPROS_SNSTROS y AVSOS_SNSTROS, ni existe columna para el total de la deuda (DVA.SUM_*).
  - Propuesta: Este paquete guarda los de AMPROS_SNSTROS y AVSOS_SNSTROS en PRC_CAMBIAR_SEGURO; el total de deuda se calcula y no se guarda. Confirmar que registro no los actualiza tambien. Verificar que TRG_ACTUALIZA_ESTADO y TRG_LIMITE_SNSTRO no dupliquen el efecto.
  - Origen: design.json. Reglas: RN-NEW-03, RN-NEW-04, RN-096.  
  - Respuesta: ______________________

- **D-11** [media] Origen de las constantes C_CNF_*. C_CNF_MODULO ('SNSTROS') no consta en el catalogo: es el codigo de modulo de PRC_VALIDA_MANUAL, PRC_NOVEDADES e INSERTAR_AUDITORIA.
  - Propuesta: Por DA-19 quedan como constantes con su valor actual. Confirmar el valor real del modulo y, mas adelante, leer las C_CNF_* de PRMTROS (PAR_CDGO, PAR_MDLO, PAR_VLOR1).
  - Origen: design.json. Reglas: RN-NEW-08, RN-209, RN-208-B, RN-215, RN-NEW-09.  
  - Respuesta: ______________________

- **D-24** [media] TAP_TPO_PLZA de TRFA_AMPROS_PRDCTO se llena con POL_TPOPLZA, y compania y sucursal con POL_SUC_CIA_CDGO y POL_SUC_CDGO de PLZAS. Los valores M y U de TAP_TPO_TSA no estan confirmados (DA-22).
  - Propuesta: Usar esa correspondencia de columnas y pedir a una persona que confirme los nombres y los valores M y U con datos reales.
  - Origen: design.json. Reglas: RN-219-A, RN-219-B, RN-NEW-08, RN-209.  
  - Respuesta: ______________________

- **D-25** [media] FUN_DIVISION_DIRECCION no existe en la base. DIRECCIONES tiene varios tipos de direccion por solicitud (DI_TPO_DRCCION) y no se sabe cual toma la forma.
  - Propuesta: Tomar DI_DIVPOL_CODIGO del tipo de direccion del inmueble. Confirmar el tipo antes de la generacion; mientras no se confirme se envia nulo.
  - Origen: design.json. Reglas: RN-NEW-08.  
  - Respuesta: ______________________

- **D-28** [media] RN-NEW-04: el detalle del calculo de los acumulados de constituido con aviso A no esta transcrito (confianza media).
  - Propuesta: Mismo calculo que el avisado: acumulado menos constituido previo mas constituido nuevo del concepto. Confirmar con la persona.
  - Origen: design.json. Reglas: RN-NEW-04.  
  - Respuesta: ______________________

- **PRC_AUDITAR_LIMITE_NOVEDAD:2249** [media] En PRC_AUDITAR_LIMITE_NOVEDAD: confirmar que el constituido mensual previo es SVE_VLOR_CNSTTDO / SVE_PRDOS (DRV_VLOR_CNSTTDO de la forma)
  - Origen: PKG_LQDCN_SNSTROS.pkb / PRC_AUDITAR_LIMITE_NOVEDAD.  
  - Respuesta: ______________________

## DBA (1)

- **D-35** [media] Dependencia de triggers: TR_VLDAR_VLRES (-20500, valida avisado y constituido), TRI_ACT_LIQUI (-20501, concepto de liquidacion invalido), TR_LQD_FCHA (-20501 a -20503, fecha de pago vigente), TRG_VALIDA_FECHA y TR_AUD_ACTLZCION (-20500 a -20502, fechas), TRI_ACT_DDAS (-20501, -20502, -20506, genera la deuda en VLRES_DDAS y DDAS_PLZAS) y AUD_BRRDO (-20500).
  - Propuesta: No duplicar su trabajo. Confirmar que existen y que la deuda la genera TRI_ACT_DDAS; sus errores se devuelven como C_ERR_TRIGGER_BD con detalle solo en el log.
  - Origen: design.json. Reglas: RN-NEW-17, RN-225, RN-214-B, RN-214-C.  
  - Respuesta: ______________________

