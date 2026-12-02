# Preguntas abiertas: ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES

**Generado por la fábrica de reglas:** 2026-12-01  
**Preguntas abiertas:** 20. Reglas implícitas de triggers por confirmar: 0 (ver el tablero).

> Responsable y prioridad son una sugerencia por palabras clave; se corrigen en el tablero.

## Negocio (8)

- **D-01** [alta] Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (9999) y liquidacion negativa (1009). La tabla 4.2 pone el 20% antes, pero el orquestador (RN-NEW-01) lo evalua despues de la validacion especifica.
  - Propuesta: Marcar el incremento al validar y resolver el aplazamiento tras la validacion completa, como en TS (RN-NEW-22): un rechazo prevalece sobre el aplazamiento.
  - Origen: design.json. Reglas: RN-20-AC, RN-NEW-01, RN-NEW-22.  
  - Respuesta: ______________________

- **D-05** [alta] Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al estudio rechaza (1009) o deja saldo a favor, y si VPM/MPV validan rangos. La ruta de cobro no esta probada.
  - Propuesta: Rechazar con 1009, no validar rangos de VPM/MPV y que el consumidor decida el descuento; dejar el interruptor en 'S' hasta definirlo.
  - Origen: design.json. Reglas: RN-NEW-61, RN-NEW-63, RN-41.  
  - Respuesta: ______________________

- **D-09** [alta] USUARIO nulo: el requerimiento lo marca obligatorio pero sin codigo de rechazo.
  - Propuesta: Rechazar con 1012 en PRC_APLICAR_DEFAULTS_FIJOS porque alimenta auditoria y recibo.
  - Origen: design.json. Reglas: RN-NEW-07.  
  - Respuesta: ______________________

- **D-02** [media] Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018, 1019, 1026, 1027, 1014 y 1015.
  - Propuesta: 1007, 1014, 1015 VALIDACION 400; 1013, 1018, 1019, 1026, 1027 CONFLICTO 409, segun el catalogo de codigos de este diseno.
  - Origen: design.json. Reglas: RN-016, RN-NEW-10, RN-RAD, RN-TRA, RN-AC-APR, RN-ASG, RN-NEW-21.  
  - Respuesta: ______________________

- **D-04** [media] Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, observacion, marca D/P, analista) y el tipo del arrendatario principal que decide 01/02.
  - Propuesta: Verificar contra la base y el pack_index antes de generar el cuerpo; el diseno asume una fila por subcodigo en RSLTDO_ESTDIO y una fila por arrendatario en RSLTDOS_ARRNDTRIOS.
  - Origen: design.json. Reglas: RN-NEW-32, RN-NEW-36, RN-NEW-37, RN-TS-GRP.  
  - Respuesta: ______________________

- **D-11** [media] Codigo para DIVPOL_CODIGO ausente cuando llega DIRECCION (confianza media del catalogo).
  - Propuesta: Usar 1015 (VALIDACION).
  - Origen: design.json. Reglas: RN-NEW-07, RN-NEW-21.  
  - Respuesta: ______________________

- **D-16** [media] Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0 para IN/IP/PR/AJ.
  - Propuesta: Mantener la condicion de PRC_GENERAR_RECIBO sobre SES_TPO_SLCTUD <> 'IN' como en la forma.
  - Origen: design.json. Reglas: RN-NEW-39, RN-NEW-55, RN-NEW-13.  
  - Respuesta: ______________________

- **PRC_OBTENER_NOMBRE_INMOBILIARIA:1061** [media] En PRC_OBTENER_NOMBRE_INMOBILIARIA: T_TOMADOR debe declarar TIPO_IDENTIFICACION (VARCHAR2) y NUMERO_IDENTIFICACION (NUMBER)
  - Origen: PKG_NVDDES_SLCTDES.pkb / PRC_OBTENER_NOMBRE_INMOBILIARIA.  
  - Respuesta: ______________________

## Arquitectura (10)

- **D-07** [alta] Conteo de traslados completados (DA-16): supuesto sin confirmar.
  - Propuesta: Contar filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud, excluyendo SLC_NMRO_PLZA = 999, y rechazar con 1019 si son >= 2.
  - Origen: design.json. Reglas: RN-TRA.  
  - Respuesta: ______________________

- **D-14** [alta] Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_DEFAULT del requerimiento; el valor de ENTRADA CLASE/RAMO podria cambiar el filtro de PLZAS.
  - Propuesta: Usar CLASE y RAMO de la entrada (ya con default) como filtro de PLZAS, sin constantes duplicadas.
  - Origen: design.json. Reglas: RN-NEW-02, RN-003, RN-016.  
  - Respuesta: ______________________

- **D-06** [media] Fuente del limite de indemnizacion (LMI > 0) del requerimiento (DA-15).
  - Propuesta: Usar SLCTDES_ESTDIOS.SES_LMTE_INDMNZCON leida en PRC_CARGAR_SOLICITUD; negocio debe confirmar la columna.
  - Origen: design.json. Reglas: RN-LMI, RN-20-LMI.  
  - Respuesta: ______________________

- **D-08** [media] ASIGNAR_ANALISTA_UNIDAD necesita el codigo de unidad (GLOBAL.CODIGO_UNIDAD), que no es un dato de la entrada.
  - Propuesta: Derivar la unidad del analista actual de la solicitud con ANLSTAS/UNDDES; si falla o no hay unidad, conservar el analista actual sin bloquear.
  - Origen: design.json. Reglas: RN-NEW-16, RN-NEW-77.  
  - Respuesta: ______________________

- **D-10** [media] Las convenciones piden una operacion publica de solo validar; DA-13/DA-14 fijan cuatro puntos de entrada sin ella.
  - Propuesta: Prevalece el requerimiento: no se expone operacion de solo validar; la validacion previa a escribir ocurre dentro de PRC_PROCESAR_NOVEDAD.
  - Origen: design.json. Reglas: RN-NEW-65, RN-NEW-66, RN-NEW-67, RN-NEW-71.  
  - Respuesta: ______________________

- **D-13** [media] Las dos fuentes de IVA (IMPSTOS para el estudio y PRMTROS modulo 6 codigo 4 via FUN_VALOR_IVA para el recibo) pueden divergir.
  - Propuesta: No validar igualdad en el paquete; control de configuracion fuera del codigo.
  - Origen: design.json. Reglas: RN-NEW-60, RN-39-IVA.  
  - Respuesta: ______________________

- **D-15** [media] Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene categoria OK. La forma no distingue estados; el contrato exige enrutar por CATEGORIA.
  - Propuesta: Mantener FUN_CATEGORIA devolviendo OK para 1024 y 1031 y documentar que 1022/1023 salen con estado ERROR y categoria NOTIFICACION.
  - Origen: design.json. Reglas: RN-NEW-69, RN-TS-GRP, RN-TS-OK.  
  - Respuesta: ______________________

- **D-21** [media] Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el paquete no las calcula (DA-01). Negocio debe confirmar si un recibo de estudio las lleva.
  - Propuesta: No calcularlas; el recibo solo separa base PSE e IVA IVAS.
  - Origen: design.json. Reglas: RN-NEW-19, RN-041-OTRO, RN-NEW-47, RN-NEW-48.  
  - Respuesta: ______________________

- **PRC_GENERAR_RECIBO:2349** [media] En PRC_GENERAR_RECIBO: confirmar el nombre de la columna de factura mensual de PLZAS; el refresco de
  - Origen: PKG_NVDDES_SLCTDES.pkb / PRC_GENERAR_RECIBO.  
  - Respuesta: ______________________

- **PRC_VALIDAR_ARRENDATARIOS:872** [media] En PRC_VALIDAR_ARRENDATARIOS: confirmar con negocio el valor de ARR_ESTDO que identifica a un arrendatario vigente
  - Origen: PKG_NVDDES_SLCTDES.pkb / PRC_VALIDAR_ARRENDATARIOS.  
  - Respuesta: ______________________

## DBA (2)

- **D-12** [alta] NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACION.FUN_VALOR_IVA se asumen objetos de base de datos sin confirmar contra la base; NUMERACIONR consume la secuencia aunque haya ROLLBACK (huecos).
  - Propuesta: Confirmar existencia, firmas y permisos; aceptar los huecos de numeracion.
  - Origen: design.json. Reglas: RN-NEW-40, RN-NEW-45, RN-01, RN-NEW-16, RN-NEW-60.  
  - Respuesta: ______________________

- **D-03** [media] Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES), TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de historial de DIRECCIONES. Ademas, el UPDATE a SES_TPO_SLCTUD='RE' del reestudio dispara auditoria con el tipo 'RE' antes del UPDATE final de la novedad.
  - Propuesta: Confirmar que existen y estan habilitados, y que la fila de auditoria con tipo 'RE' es el comportamiento esperado (el paquete no inserta en AUDTRIAS_SLCTDES).
  - Origen: design.json. Reglas: RN-NEW-62, RN-NEW-32, RN-045, RN-NEW-31.  
  - Respuesta: ______________________

