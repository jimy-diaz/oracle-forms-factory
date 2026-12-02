# Preguntas abiertas: ORGSNVDDES__PKG_NVDDES_AMPRS

**Generado por la fábrica de reglas:** 2026-12-01  
**Preguntas abiertas:** 40. Reglas implícitas de triggers por confirmar: 538 (ver el tablero).

> Responsable y prioridad son una sugerencia por palabras clave; se corrigen en el tablero.

## Negocio (19)

- **D-01** [alta] RN-NEW-08 (poliza de otra sucursal): la forma solo informa. Sin la poliza no se pueden derivar sucursal y compania.
  - Propuesta: Rechazar con C_ERR_POLIZA_NO_ENCONTRADA. Igual para los mensajes de TRAER_FECHA 'No se encuentra la poliza' y 'Error al consultar la poliza' (RN-NEW-16), que en la forma no cortan el flujo.
  - Origen: design.json. Reglas: RN-NEW-08, RN-NEW-16.  
  - Respuesta: ______________________

- **D-05** [alta] RN-014: el catalogo dice exigir amparo '01' en reingreso pero el codigo solo rechaza 02 y 03.
  - Propuesta: Gana el codigo: solo se rechazan 02 y 03.
  - Origen: design.json. Reglas: RN-014.  
  - Respuesta: ______________________

- **D-06** [alta] RN-NEW-55: 'el amparo no se encuentra asegurado' solo informa en la forma.
  - Propuesta: Mantenerlo como notificacion (C_NTF_AMPARO_NO_ASEGURADO) y dejar que PRC_NOVEDADES decida; evaluar si debe rechazar.
  - Origen: design.json. Reglas: RN-NEW-55.  
  - Respuesta: ______________________

- **D-23** [alta] RN-NEW-46 y RN-NEW-48 consultan la ciudad principal (PRMTROS, SCRSL) y no usan el resultado.
  - Propuesta: Conservar solo la verificacion de PRMTROS que puede rechazar; omitir la consulta de SCRSL.
  - Origen: design.json. Reglas: RN-NEW-46, RN-NEW-48.  
  - Respuesta: ______________________

- **D-02** [media] RN-NEW-16: TRAER_FECHA crea el certificado (INSERTAR_CERTIFICADO) durante la consulta de fecha, y las consultas no escriben.
  - Propuesta: El calculo de la fecha solo marca ctx.CREAR_CERTIFICADO; el certificado se crea en la fase de persistencia de las operaciones que escriben.
  - Origen: design.json. Reglas: RN-NEW-16.  
  - Respuesta: ______________________

- **D-03** [media] RN-001 deja 04, 10, 15 y 17 sin tocar, pero RN-NEW-28 exige modulo '2' para 15, 17, 03, 06, 07, 05, 02 y 01. Con modulo '3' quedarian solo 04 y 10.
  - Propuesta: Aplicar ambas: modulo '3' solo puede aumentar (04) y devolver por poliza (10).
  - Origen: design.json. Reglas: RN-001, RN-NEW-28.  
  - Respuesta: ______________________

- **D-04** [media] RN-002 es inalcanzable en la forma (la consulta filtra tipo 'C').
  - Propuesta: Replicarla igual (costo nulo).
  - Origen: design.json. Reglas: RN-002.  
  - Respuesta: ______________________

- **D-08** [media] RN-006 compara cada fecha con la del registro anterior (no con la primera).
  - Propuesta: Exigir que todas las fechas de conceptos con NUEVO_VALOR > 0 sean iguales entre si.
  - Origen: design.json. Reglas: RN-006.  
  - Respuesta: ______________________

- **D-09** [media] RN-NEW-19 solo consulta por destino y no usa el tipo de inmueble.
  - Propuesta: Replicar la consulta por destino tal cual.
  - Origen: design.json. Reglas: RN-NEW-19.  
  - Respuesta: ______________________

- **D-12** [media] RN-NEW-69: en cambio de inmueble la forma ejecuta PRC_NOVEDADES con novedad de aumento (04), no con la de cambio (07).
  - Propuesta: Replicar (novedad 04 hacia PRC_NOVEDADES) porque el efecto depende de esa rutina; la novedad grabada en PD_NOVEDADES_SEGURO sigue siendo 07.
  - Origen: design.json. Reglas: RN-NEW-69.  
  - Respuesta: ______________________

- **D-15** [media] RN-NEW-60: el retiro de cuota se ejecuta como aumento a 0 (GLOBAL.NOVEDAD_RETIRO := '04'); el aviso de siniestro usa AMPARO sin asignar.
  - Propuesta: Replicar novedad '04' hacia PRC_NOVEDADES y usar el amparo '01' en el aviso.
  - Origen: design.json. Reglas: RN-NEW-60.  
  - Respuesta: ______________________

- **D-17** [media] Unidades de la forma reimplementadas como privadas: TRAER_FECHA, BUSCAR_PERIODO, PRC_GRABA_NOVEDAD, PRC_VALIDA_ORDEN, CESION_CON, INGRESA_CUOTAS_AMPARO, DEVOLUCION, VALIDA_RETIRO, SUSPENSION y PK_LIQUIDACION_ORDEN_PAGO.
  - Propuesta: El generador lee su codigo en la forma. PRC_ORDEN_PAGO declara 3 sentencias por estimacion; si tiene mas, dividirlo antes de generar.
  - Origen: design.json. Reglas: RN-NEW-78, RN-NEW-16, RN-NEW-58.  
  - Respuesta: ______________________

- **D-25** [media] RN-NEW-83 (COBRO) y la instruccion break de RN-NEW-78 no se trasladan (DA-09).
  - Propuesta: Omitir ambas; RN-NEW-83 queda documentada en PRC_VALIDAR_TASA_IVA_CESION.
  - Origen: design.json. Reglas: RN-NEW-83, RN-NEW-78.  
  - Respuesta: ______________________

- **D-26** [media] RN-NEW-42/54/60: el mensaje de la rutina que contiene 'restringido' es informativo.
  - Propuesta: Se devuelve como aviso C_NTF_MENSAJE_RESTRINGIDO y la operacion continua.
  - Origen: design.json. Reglas: RN-NEW-42.  
  - Respuesta: ______________________

- **PRC_CALCULAR_FECHA_PERIODO:1663** [media] En PRC_CALCULAR_FECHA_PERIODO: BUSCAR_PERIODO no existe en la base ni en el brief; se usa el periodo de FCHAS_PGO como aproximacion.
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_CALCULAR_FECHA_PERIODO.  
  - Respuesta: ______________________

- **PRC_CARGAR_FECHAS_AUMENTO_RETIRO:1234** [media] En PRC_CARGAR_FECHAS_AUMENTO_RETIRO: T_CONTEXTO no tiene campos para la poliza y el periodo del retiro (REN_NMRO_PLZA y REN_FCHA_MDFCCION); RN-NEW-25 debe consultarlos.
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_CARGAR_FECHAS_AUMENTO_RETIRO.  
  - Respuesta: ______________________

- **PRC_ORDEN_PAGO:5557** [media] En PRC_ORDEN_PAGO: el codigo de PK_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO no esta en el brief ni en las fuentes
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_ORDEN_PAGO.  
  - Respuesta: ______________________

- **PRC_PERSISTIR_CESION:6584** [media] En PRC_PERSISTIR_CESION: confirmar con la forma la condicion que separa la pausa de pago de la liquidacion
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_PERSISTIR_CESION.  
  - Respuesta: ______________________

- **PRC_VALIDAR_ORDEN_SUSPENSION:2683** [media] En PRC_VALIDAR_ORDEN_SUSPENSION: la comparacion con VLQ_FCHA_MDFCCION de las liquidaciones de origen 'O' depende del
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_VALIDAR_ORDEN_SUSPENSION.  
  - Respuesta: ______________________

## Arquitectura (11)

- **D-10** [alta] RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONTINUAR_2 y P_RECHAZAR_NOVEDAD.
  - Propuesta: Confirmar con el equipo de la API que estos tres campos reemplazan las alertas, y que P_RECHAZAR_NOVEDAD = 'S' registra el rechazo y devuelve la notificacion C_NTF_RECHAZO_REGISTRADO sin ejecutar la novedad.
  - Origen: design.json. Reglas: RN-NEW-39, RN-NEW-40, RN-NEW-65, RN-NEW-69, RN-NEW-70.  
  - Respuesta: ______________________

- **D-13** [alta] RN-NEW-57: con mensaje ' Ad' la forma hace COMMIT y luego levanta error.
  - Propuesta: Tratarlo como notificacion C_NTF_SUSPENSION_ADVERTENCIA con el retiro conservado y la confirmacion segun P_CONFIRMAR.
  - Origen: design.json. Reglas: RN-NEW-57.  
  - Respuesta: ______________________

- **D-14** [alta] RN-NEW-59 (VALIDA_RETIRO) y otras rutinas de la forma hacen COMMIT intermedio.
  - Propuesta: Sin COMMIT en procedimientos privados; un solo COMMIT al final segun P_CONFIRMAR.
  - Origen: design.json. Reglas: RN-NEW-59, RN-NEW-56.  
  - Respuesta: ______________________

- **D-22** [alta] RN-013 ejecuta PR_CORREGIR_LIQUIDACION antes de buscar el siniestro; es una escritura dentro de la validacion.
  - Propuesta: Buscar y validar el siniestro sin escribir y ejecutar PR_CORREGIR_LIQUIDACION en la persistencia (PRC_AJUSTAR_SINIESTRO). Confirmar que la correccion no cambia el resultado de la busqueda.
  - Origen: design.json. Reglas: RN-013.  
  - Respuesta: ______________________

- **D-07** [media] RN-NEW-08, RN-NEW-04, RN-NEW-07: GLOBAL.INQUILINO (arrendatario con novedad 01) no existe fuera de la pantalla.
  - Propuesta: Tomar la identificacion de ARRNDTRIOS (RN-NEW-04) en lugar de GLOBAL.INQUILINO.
  - Origen: design.json. Reglas: RN-NEW-04, RN-NEW-07.  
  - Respuesta: ______________________

- **D-11** [media] RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 con NOVEDAD_AUMENTO en cambio de inmueble.
  - Propuesta: Auditar con la novedad real de la operacion (01, 04, 07). Es un cambio de una constante si el equipo prefiere conservar el comportamiento de la forma.
  - Origen: design.json. Reglas: RN-NEW-43, RN-NEW-68, RN-NEW-69.  
  - Respuesta: ______________________

- **D-18** [media] Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametros de PRMTROS, horas fijas, valores del certificado) estan escritas en la especificacion.
  - Propuesta: Leerlas de una tabla de parametros en una iteracion posterior; hoy el unico lugar es la especificacion.
  - Origen: design.json. Reglas: RN-004, RN-011, RN-NEW-87, RN-NEW-41, RN-NEW-80.  
  - Respuesta: ______________________

- **D-19** [media] DA-14 y DA-25: PD_NOVEDADES_SEGURO recibira filas de la novedad 15 y del retiro total de un adicional.
  - Propuesta: Confirmar con los consumidores de esa tabla (sincronizacion con sistemas externos).
  - Origen: design.json. Reglas: RN-NEW-52, RN-NEW-56.  
  - Respuesta: ______________________

- **D-24** [media] RN-022 tambien actualiza destino, tipo y direccion en la cesion cuando GLOBAL.DIRECCION != SES_DRCCION, pero la cesion no recibe esos datos.
  - Propuesta: Omitir esas tres actualizaciones; solo se aplica el cambio de estrategia '3' a '5'.
  - Origen: design.json. Reglas: RN-022.  
  - Respuesta: ______________________

- **PRC_GUARDAR_IVA_CLAUSULA_PENAL:4475** [media] En PRC_GUARDAR_IVA_CLAUSULA_PENAL: P_CHK_IVA no esta en T_CONTEXTO; se toma de IVA_COMERCIAL, que la orquestacion debe cargar con P_CHK_IVA.
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_GUARDAR_IVA_CLAUSULA_PENAL.  
  - Respuesta: ______________________

- **PRC_ORQUESTAR_RETIRO:6410** [media] En PRC_ORQUESTAR_RETIRO: el retiro de un adicional necesita los conceptos vigentes del amparo; no vienen en la entrada
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_ORQUESTAR_RETIRO.  
  - Respuesta: ______________________

## DBA (10)

- **D-20** [alta] Triggers (DA-21): TRG_ACTUALIZA_ESTADO, TRG_CLASIFICACION_SINIESTRO, TRG_PLZAS_FAC y TR_AUD_ACTLZCION guardan USER como usuario de auditoria.
  - Propuesta: Riesgo aceptado en DA-21: el usuario sera el tecnico del servicio. El diseno no duplica la logica de los triggers.
  - Origen: design.json.  
  - Respuesta: ______________________

- **D-21** [alta] RN-NEW-67 oculta cualquier error como falta de permiso para aumentos desde indemnizaciones.
  - Propuesta: Mantener el mensaje (C_ERR_AUMENTO_INDEMNIZACION) y registrar el error real solo en el log.
  - Origen: design.json. Reglas: RN-NEW-67.  
  - Respuesta: ______________________

- **D-16** [media] Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL, PKG_OPERACION.PRC_LIQUIDACION, PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP, INSERTAR_REGISTRO, certificados, PKG_SINIESTROS.FUN_FECHA_PAGO.
  - Propuesta: Verificar en el esquema ADMSISA antes de generar el codigo; si alguno no existe, reimplementarlo desde la forma.
  - Origen: design.json. Reglas: RN-NEW-13, RN-NEW-14, RN-NEW-66, RN-NEW-76, RN-NEW-78, RN-NEW-80, RN-NEW-81.  
  - Respuesta: ______________________

- **D-27** [media] RN-NEW-92 tiene confianza baja: la forma no tiene trigger de UPDATE de direcciones.
  - Propuesta: Usar el UPDATE solo desde PRC_UPSERT_DIRECCION_RIESGO cuando la direccion 'R' existe y cambio (ingreso).
  - Origen: design.json. Reglas: RN-NEW-92.  
  - Respuesta: ______________________

- **PRC_CARGAR_CONVENIO:1097** [media] En PRC_CARGAR_CONVENIO: CNV_CONVENIO_PARTICULAR (CODIGO_CONVENIO, VIGENCIA_FIN, ESTADO) no aparece en el bloque de base de datos real.
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_CARGAR_CONVENIO.  
  - Respuesta: ______________________

- **PRC_CONSULTAR_RECHAZO:2293** [media] En PRC_CONSULTAR_RECHAZO: nombres de las columnas de codigo y ramo (RCN_CDGO, RCN_RAM_CDGO) no incluidos en el brief
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_CONSULTAR_RECHAZO.  
  - Respuesta: ______________________

- **PRC_INSERTAR_CERTIFICADO:4086** [media] En PRC_INSERTAR_CERTIFICADO: lista de columnas de CRTFCDOS (no esta en el brief); el INSERT conserva el orden de la forma.
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_INSERTAR_CERTIFICADO.  
  - Respuesta: ______________________

- **PRC_TRASLADAR_DEVOLUCIONES:4733** [media] En PRC_TRASLADAR_DEVOLUCIONES: lista de columnas de NVDDES (no esta en el brief); el INSERT conserva el orden de la forma.
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_TRASLADAR_DEVOLUCIONES.  
  - Respuesta: ______________________

- **PRC_VALIDAR_ORDEN_SUSPENSION:2685** [media] En PRC_VALIDAR_ORDEN_SUSPENSION: nombres de columnas SSN_NMRO_SNSTRO y SSN_FCHA_SSPNSION no incluidos en el brief
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_VALIDAR_ORDEN_SUSPENSION.  
  - Respuesta: ______________________

- **PRC_VALIDAR_TASA_DEVOLUCION:2968** [media] En PRC_VALIDAR_TASA_DEVOLUCION: nombres de columnas de RSGOS_RCBOS_AMPRO (RRA_*) no incluidos en el brief
  - Origen: PKG_NVDDES_AMPRS.pkb / PRC_VALIDAR_TASA_DEVOLUCION.  
  - Respuesta: ______________________

