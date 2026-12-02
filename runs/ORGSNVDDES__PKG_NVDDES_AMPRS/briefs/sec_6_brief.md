# Brief de la sección 6: ADMSISA.PKG_NVDDES_AMPRS

## Decisiones del aprobador (PREVALECEN sobre el catálogo y las propuestas)

Estas decisiones prevalecen sobre el catálogo y sobre las propuestas del diseño cuando se contradicen. Origen: revisión del
diseño 1 (Gate 2, 2026-11-18). Cada decisión cita el id de decisión abierta del diseño 1 (D-nn). El nombre del paquete es
`PKG_NVDDES_AMPRS` (definitivo).

### DA-01: operaciones públicas del paquete (D-01)
Se aprueba la propuesta del diseño 1. Las operaciones públicas son exactamente estas 14:
`PRC_CONSULTAR_SOLICITUD`, `PRC_CONSULTAR_VALORES_AMPARO`, `PRC_INGRESAR_SEGURO`, `PRC_RETIRAR_SEGURO`, `PRC_MODIFICAR_DATOS`,
`PRC_AUMENTAR_VALOR`, `PRC_REINGRESAR_SEGURO`, `PRC_CEDER_CONTRATO`, `PRC_CAMBIAR_INMUEBLE`, `PRC_DEVOLVER_PRIMAS`,
`PRC_DEVOLVER_PRIMAS_POLIZA`, `PRC_RETIRAR_CUOTA`, `PRC_INGRESAR_DIRECCION_RIESGO` y `PRC_RELIQUIDAR_TASA`.
Las demás rutinas son privadas.

### DA-08: cliente restringido (D-08)
- `CLIENTE_RESTRINGIDO` devuelve '1' o '2'. Se rechazan los dos resultados con `C_ERR_CLIENTE_RESTRINGIDO`. La forma dejaba pasar
  el '2' (no levantaba): se corrige y queda como mejora aprobada (RN-NEW-22).

### DA-09: cobro en la cesión (D-09)
- Se omite el cobro de la cesión (RN-NEW-83). En la forma `COBRO` no hace nada porque sus parámetros nunca se asignan. El paquete
  no ejecuta escrituras por ese concepto.

### DA-10: fecha de la novedad de ingreso de cuota (D-10)
- RN-039 se corrige: la validación compara contra el primer día del período calculado por el paquete y no contra
  `GLOBAL.FECHA_PERIODO`, que casi nunca se asigna en la forma y por eso la regla no se disparaba.

### DA-12: validación por concepto (D-12)
- RN-NEW-27 y RN-NEW-64 validan TODOS los conceptos enviados en `P_VALORES`. La forma solo validaba el registro actual de la
  pantalla.

### DA-15: tipo de novedad buscado ante `DUP_VAL_ON_INDEX` (D-15)
- RN-NEW-61: ante `DUP_VAL_ON_INDEX` se busca el tipo de novedad que se insertó ('04') y no el tipo de ingreso.

### DA-16: comparación de períodos (D-16)
- RN-NEW-85: los períodos se comparan como fechas (primer día del mes) y no como texto `MMYYYY`.

### DA-14: la novedad 15 graba en `PD_NOVEDADES_SEGURO` (D-14)
- Mejora aprobada: el retiro de cuota de administración (novedad 15) SÍ inserta su fila en `PD_NOVEDADES_SEGURO`, igual que las
  novedades 03, 09, 10 y 17 (un registro con concepto '01' y valor 0). `PRC_GRABAR_NOVEDAD_UNICA` ya no la excluye (RN-NEW-52).
- Efecto a confirmar con los consumidores de esa tabla (sincronización con sistemas externos): empezarán a recibir registros de la
  novedad 15.

### DA-25: el retiro total de un adicional graba la novedad (D-25)
- Mejora aprobada: el retiro total de un amparo adicional también graba la novedad de retiro (RN-NEW-56), como el resto de retiros.
- Mismo efecto que DA-14 sobre los consumidores de `PD_NOVEDADES_SEGURO`.

### DA-19: rutinas de la base de datos (D-19, verificado en la base)
Existen, están VALID en el esquema `ADMSISA` y se invocan (no se reimplementan): `BUSCAR_CERTIFICADO`, `INSERTA_RECHAZO`,
`INSERTAR_AUDITORIA`, `INMUEBLE`, `ACTUALIZAR_TASA`, `NOVEDAD_JURIDICO_AMPARO`, `FECHA_RETIRO_SEG`, `FECHA_INGRESO_SEG`,
`FUN_CIUDADES_AUTORIZADAS`, `SUSPENSION_PAGOS_RETIRO`, `VERIFICAR_FACTURA_N`, `BORRAR_LIQUIDACION_NEG`, `PR_CORREGIR_LIQUIDACION`.
También existen `CLIENTE_RESTRINGIDO` y `PK_TERCEROS`. Sus sinónimos públicos de `CLIENTE_RESTRINGIDO`, `NOVEDAD_JURIDICO_AMPARO` y
`PK_TERCEROS` están INVALID: se llaman calificados con `ADMSISA.` Paquetes: `PKG_OPERACION` (`PRC_NOVEDADES`, `PRC_VALIDA_MANUAL`,
`PRC_DEV_PRIMAS`, `PRC_GUARDA_IVA_CLSLA_PENL`, `PRC_CALCULAR_RETROACTIVIDAD`, `FUN_SERVICIO_ASISTENCIA`), `PKG_DETALLE_OPERACION`
(`CREAR_DATOS_CONTRATO`, `PRC_REINGRESO_SEGURO`) y `PK_TERCEROS` (`F_NOMBRES`, `PRC_VALIDAR_DIRECCION`), todos VALID.
- No existen en la base y por tanto se implementan como privados dentro del paquete a partir del código de la forma:
  `VALIDA_RETIRO`, `SUSPENSION`, `PK_LIQUIDACION_ORDEN_PAGO` y `PRC_VALIDA_FECHA` (son unidades de programa de la forma).
  `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` también existe y es público.

### DA-20: control de transacción de las rutinas que se invocan (D-20, verificado en el código de la base)
Resultado del análisis del código fuente:
- `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` (y `METODO_AUMENTOS_CONTRATO` / `METODO_AUMENTOS_SIN`, que llama) NO hacen COMMIT, ROLLBACK
  ni SQL dinámico. El COMMIT por concepto que se veía era el de la propia forma. No hace falta ninguna bandera: respeta `P_CONFIRMAR`.
- `PKG_OPERACION.PRC_NOVEDADES`, `PRC_DEV_PRIMAS`, `PRC_DEV_PRIMAS_POLIZA` y `PRC_VALIDA_MANUAL` no hacen COMMIT ni llaman a los
  procedimientos del paquete que lo hacen. `PRC_NOVEDADES`, `PRC_DEV_PRIMAS` y `PRC_DEV_PRIMAS_POLIZA` sí hacen ROLLBACK (de toda la
  sesión) en sus ramas de error. `PRC_VALIDA_MANUAL` no.
- `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` hace COMMIT al final cuando su mensaje es nulo, sin ninguna bandera.
- `ACTUALIZAR_TASA` hace COMMIT o ROLLBACK en cada invocación (por solicitud), sin bandera.
- Las demás rutinas verificadas (`SUSPENSION_PAGOS_RETIRO`, `INSERTA_CONCEPTO_LIQUIDACION`, `PR_CORREGIR_LIQUIDACION`,
  `VERIFICAR_FACTURA_N`, `BORRAR_LIQUIDACION_NEG`, `INSERTA_RECHAZO`, `INSERTAR_AUDITORIA`, `NOVEDAD_JURIDICO_AMPARO`,
  `BUSCAR_CERTIFICADO`, `CLIENTE_RESTRINGIDO`, `INMUEBLE`, `ENVIAR_CORREO`) no hacen COMMIT.
Decisiones:
1. Ninguna de esas rutinas tiene bandera para evitar el COMMIT; cambiarlas exige modificar objetos de la base (fuera de este
   alcance). No se intenta evitarlo con transacciones autónomas: no verían los datos sin confirmar.
2. `PRC_REINGRESAR_SEGURO` y `PRC_RELIQUIDAR_TASA` son operaciones con COMMIT interno. Hacen todas las validaciones primero. La
   llamada a la rutina que confirma es la ÚLTIMA escritura de la operación, y cualquier otra escritura de la operación (por ejemplo
   `PRC_GRABA_NOVEDAD`) se hace ANTES de esa llamada para que quede dentro de la misma confirmación. `P_CONFIRMAR` no aplica a
   estas dos: se documenta y el resultado indica que la operación quedó confirmada.
3. Toda respuesta de error de `PRC_NOVEDADES`, `PRC_DEV_PRIMAS` o `PRC_DEV_PRIMAS_POLIZA` se trata como transacción abortada: esas
   rutinas ya hicieron ROLLBACK de la sesión, incluso con `P_CONFIRMAR = FALSE`. El resultado lo informa con un código propio y
   quien invoca no debe seguir escribiendo.

### DA-21: triggers de base de datos sobre las tablas que escribe el paquete (D-21, verificado en la base)
- Las 30 tablas que escribe la forma tienen 64 triggers habilitados. Ninguno hace COMMIT ni usa transacción autónoma, salvo el
  procedimiento `PRC_INSERTA_INCONSISTENCIAS_D` que llama `TRG_ACTUALIZA_ESTADO` (autónomo: deja su registro aunque la operación
  haga ROLLBACK, igual que hoy).
- El paquete ejecuta las mismas sentencias que la forma sobre las mismas tablas, así que dispara los mismos triggers. No se
  detectaron conflictos nuevos. Los triggers de CRM (`TRG_*_CRM`) y de auditoría escriben en tablas auxiliares dentro de la misma
  transacción, y se confirman o deshacen con la operación.
- Riesgo aceptado: `TRG_ACTUALIZA_ESTADO`, `TRG_CLASIFICACION_SINIESTRO`, `TRG_PLZAS_FAC` y `TR_AUD_ACTLZCION` guardan `USER` de la
  base como usuario de auditoría. Con el paquete invocado desde un servicio, `USER` será el usuario técnico y no la persona. No se
  modifican los triggers. `TR_AUD_ACTLZCION` envía un correo (`ENVIAR_CORREO`) ante un error de liquidación suspendida.
- El diseño no duplica la lógica de los triggers.

### DA-26: objetos de la base que el diseño 2 dejó sin verificar (verificado en la base)
Existen y están VALID en `ADMSISA`: `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA`, `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL`,
`PKG_OPERACION.PRC_LIQUIDACION`, `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP`, `INSERTAR_REGISTRO`, `CERTIFICADOS`,
`INSERTAR_CERTIFICADO` y `PKG_SINIESTROS.FUN_FECHA_PAGO` (sobrecargada: dos firmas, elegir por parámetros). Se invocan, no se
reimplementan. Falta cargar sus firmas en el diccionario de la base antes de `generate`.

### DA-27: usuario de auditoría y registro autónomo (D-20 del diseño 2, DA-21)
- Requisito del aprobador: el usuario de auditoría debe ser la persona (`P_CODIGO_USUARIO`) y no el usuario técnico de la base.
- El paquete escribe `P_CODIGO_USUARIO` en todas las columnas de usuario que controla, sin usar `USER`.
- `TRG_ACTUALIZA_ESTADO`, `TRG_CLASIFICACION_SINIESTRO`, `TRG_PLZAS_FAC` y `TR_AUD_ACTLZCION` toman `USER` de la sesión. El paquete NO
  puede cambiar eso y NO intenta reemplazar `USER`, reescribir filas de auditoría ni modificar los triggers. Para cumplir el requisito
  hace falta un cambio fuera del paquete: que el servicio se conecte con el usuario de base de la persona (autenticación por proxy), o
  que un DBA cambie esos triggers para leer un contexto de aplicación. Queda pendiente y no bloquea la generación.
- Se mantiene el registro autónomo de `PRC_INSERTA_INCONSISTENCIAS_D` (persiste aunque la operación haga ROLLBACK).

## Convenciones del equipo

# Convenciones de paquetes PL/SQL por funcionalidades (estándar del equipo)

Estas convenciones describen la forma de los paquetes que consume una API cuando la forma de origen no se organiza por
novedades sino por funcionalidades. No contienen reglas de negocio: las reglas vienen del catálogo aprobado y las
operaciones públicas vienen de las decisiones del aprobador.

## Contrato público
- La capa pública NUNCA propaga excepciones. Toda operación retorna un record `T_RESULTADO` por parámetro OUT con:
  `CODIGO` (PLS_INTEGER), `ESTADO` (VARCHAR2), `CATEGORIA` (VARCHAR2), `MENSAJE` (VARCHAR2 500), `REGLA` (VARCHAR2).
- Las operaciones públicas son las que listan las decisiones del aprobador. No agregues ni quites operaciones.
- La entrada es un único record `T_ENTRADA` con un campo por cada dato que antes digitaba el usuario en la pantalla. Cada
  operación usa solo una parte de sus campos: la descripción de cada campo dice en qué operaciones se usa y cuáles son
  obligatorias en cada una. Los listados de la pantalla (amparos, conceptos de valor) se reciben como colecciones declaradas
  como tipos públicos adicionales (`tipos` del diseño), antes de `T_ENTRADA`.
- Las operaciones que consultan devuelven sus datos en colecciones o records OUT declarados como tipos públicos.
- El usuario que se guarda en las columnas de auditoría es siempre el de la entrada (`P_USUARIO`), nunca `USER` de la base.
- Toda entrada se valida primero (obligatorios, tipos, rangos) y se rechaza con un código de validación.

## Catálogo de códigos de resultado
- `0` = OK. Todo código `>0` es un resultado distinto de OK.
- Rangos: `1xxx` negocio (validación 400, no encontrado 404, conflicto de estado 409, no procesable 422),
  `2xxx` dependencia externa no disponible (503), `3xxx` y `9999` error interno (500).
- Cada código es una constante `C_ERR_*` o `C_NTF_*` (notificación) con un comentario que indica el HTTP sugerido y la
  regla `RN-xx` que lo origina.
- Categorías: OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO. Una función
  `FUN_CATEGORIA(codigo)` deriva la categoría; el mensaje al consumidor es saneado y el detalle técnico solo va al log.
- Donde la pantalla mostraba un mensaje con `raise` (rechazo) el resultado es un código de error; donde solo informaba
  (sin `raise`) el resultado es una notificación y la operación continúa.

## Transacción
- Primero se validan TODAS las reglas sin escribir; solo si el resultado es OK se ejecuta la persistencia. La forma
  original escribía antes de validar: aquí no.
- Las operaciones que escriben hacen `COMMIT` al final y `ROLLBACK` ante cualquier error, y reciben
  `P_CONFIRMAR IN BOOLEAN DEFAULT TRUE`. Con `FALSE` (cuando otro paquete las invoca dentro de su propia transacción) no
  hacen `COMMIT` ni `ROLLBACK`: solo devuelven el resultado y el llamador decide.
- Las operaciones de consulta no escriben ni hacen `COMMIT`.
- Los procedimientos privados de persistencia no hacen `COMMIT`.

## Organización del cuerpo (de privado a público)
1. Tipo de contexto (`T_CONTEXTO`) y utilidades de resultado y log (`PRC_SET_OK`, `PRC_SET_ERROR`, `PRC_LOG`).
2. Carga de datos y precondiciones comunes.
3. Validaciones de campo y cálculos.
4. Reglas que dependen de un discriminador (tipo de póliza, amparo, aviso con aumento, tipo de concepto).
5. Persistencia.
6. Orquestación por operación.
7. API pública (las operaciones de las decisiones del aprobador).
Un procedimiento solo puede llamar a otros de su misma sección o de secciones anteriores (número menor).

## Configuración
- Las constantes de negocio que las decisiones llaman `CNF_*` (ramo, clase de póliza, rol, rangos, datos de desempleo) se
  declaran en la especificación como constantes `C_CNF_*` con su valor actual. Es el único lugar donde se escribe ese valor.
  Propón en `decisiones_abiertas` leerlas de una tabla de parámetros.

## Estilo
- Nombres en MAYÚSCULAS. `PRC_` para procedimientos, `FUN_` para funciones, `P_` para parámetros, `V_` para variables,
  `C_` para constantes, `T_` para tipos.
- Una regla (o un grupo pequeño de reglas relacionadas) por procedimiento. Máximo ~60 líneas por procedimiento.
- Cada procedimiento lleva un comentario de bloque `/* ... */` con: la etiqueta `RN-xx` de las reglas que implementa,
  qué hace, `Origen:` (trigger o procedimiento de la forma) y `@param` por parámetro.
- Comentarios en español sin tildes. Sin código comentado.
- SQL siempre con variables enlazadas (sin concatenar valores). Nunca `SELECT *`. Los `INSERT` siempre con lista de
  columnas, nunca posicionales. Sin `WHEN OTHERS THEN NULL` fuera de la trazabilidad.
- Cada excepción esperada se captura con su nombre (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, excepción de conexión `-3114`).
- Los números mágicos del negocio son constantes nombradas en la especificación.
- Las tablas del siniestro tienen triggers de base de datos (por ejemplo `AUT_ESTDOS_DVA`, `AUT_ESTDOS`, `ANULA_SINIESTRO`,
  `TRG_ACTUALIZA_ESTADO`, `TRG_HSTRCO_VLRES`, `TRG_LIMITE_SNSTRO`). No dupliques lo que hacen; si el diseño depende de uno,
  decláralo en `decisiones_abiertas` para que una persona lo confirme.

## Datos de ambiente y dependencias
- Los datos de ambiente que la pantalla leía de tablas de parámetros o variables globales se CONSULTAN en el paquete a
  partir de la solicitud y de las tablas de parámetros. No se piden al llamador de la API; la entrada solo contiene lo que
  decide el usuario o el consumidor.
- Solo se invocan objetos que existan en la base de datos. Los program units internos de la forma (definidos dentro del
  .fmt) no existen fuera de ella: su lógica se reimplementa en el paquete.
- Las operaciones de un paquete hermano (generado por otra corrida de la misma forma) se invocan con su nombre completo
  `PAQUETE.PROCEDIMIENTO`, sin reimplementarlas, y se declaran en `dependencias_externas` del diseño.
- La trazabilidad usa `DBMS_APPLICATION_INFO.SET_CLIENT_INFO`; nunca `DBMS_OUTPUT`.


## Tipos públicos adicionales (declarar en la especificación, antes de T_ENTRADA, en este orden)

- T_VALOR_CONCEPTO RECORD(CONCEPTO VARCHAR2(2), DESCRIPCION VARCHAR2(100), VALOR_ACTUAL NUMBER, NUEVO_VALOR NUMBER, FECHA_NOVEDAD DATE, EDITABLE VARCHAR2(1)): Un concepto de valor de un amparo (canon, cuota, etc.). Entrada: CONCEPTO, VALOR_ACTUAL, NUEVO_VALOR y FECHA_NOVEDAD. Salida de consulta: todos los campos.
- T_LISTA_VALORES TABLE OF T_VALOR_CONCEPTO INDEX BY PLS_INTEGER: Conceptos de valor del amparo (bloque RAV de la pantalla). Se validan todos los conceptos enviados (DA-12).
- T_SOLICITUD_INFO RECORD(SOLICITUD NUMBER, POLIZA NUMBER, NOMBRE_POLIZA VARCHAR2(200), ESTADO_POLIZA VARCHAR2(2), DESTINO_INMUEBLE VARCHAR2(1), DESCRIPCION_DESTINO VARCHAR2(100), TIPO_INMUEBLE VARCHAR2(2), DESCRIPCION_TIPO VARCHAR2(100), TIPO_IDENTIFICACION_ARRENDATARIO VARCHAR2(2), NUMERO_IDENTIFICACION_ARRENDATARIO VARCHAR2(20), NOMBRE_ARRENDATARIO VARCHAR2(200), CANON NUMBER, CUOTA_ADMINISTRACION NUMBER, DIRECCION VARCHAR2(200), CIUDAD VARCHAR2(8), NOMBRE_CIUDAD VARCHAR2(100), ESTRATO NUMBER, AREA NUMBER, LIMITE_COBERTURA NUMBER, LIMITE_INDEMNIZACION NUMBER, ESTRATEGIA VARCHAR2(2), TIENE_SEGURO VARCHAR2(1), TIENE_CUOTA VARCHAR2(1), INGRESO_POR_CONVENIO VARCHAR2(1), FECHA_INGRESO DATE, FECHA_INGRESO_CUOTA DATE, FECHA_AUMENTO DATE, FECHA_RETIRO DATE, FECHA_RETIRO_CUOTA DATE, FECHA_PERIODO DATE, AVISOS VARCHAR2(1000)): Datos de la solicitud devueltos por PRC_CONSULTAR_SOLICITUD (equivale a DESPLEGAR_DATOS).

## Procedimientos a generar en esta sección

### PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida entrada y modulo y carga en orden: solicitud (estudio, asegurada), poliza, nombre, direccion de riesgo y dominios, direccion requerida, arrendatario, banderas, convenio, periodo, fechas de ingreso, aumento y retiro. Se detiene en el primer error.
- Reglas: RN-NEW-02, RN-NEW-03, RN-NEW-04, RN-NEW-05, RN-NEW-06, RN-NEW-07, RN-NEW-08, RN-NEW-09, RN-NEW-10, RN-NEW-11
- Llama a: PRC_VALIDAR_ENTRADA_BASICA, PRC_VALIDAR_MODULO, PRC_CARGAR_SOLICITUD_ESTUDIO, PRC_BUSCAR_SOLICITUD_ASEGURADA, PRC_CARGAR_POLIZA, PRC_CARGAR_NOMBRE_POLIZA, PRC_CARGAR_DIRECCION_RIESGO, PRC_CARGAR_DOMINIOS_INMUEBLE, PRC_VALIDAR_DIRECCION_EXISTE, PRC_CARGAR_ARRENDATARIO, PRC_CARGAR_BANDERAS_SEGURO, PRC_CARGAR_CONVENIO, PRC_ASIGNAR_PERIODO, PRC_CARGAR_FECHA_INGRESO_CANON, PRC_CARGAR_FECHA_INGRESO_CUOTA, PRC_CARGAR_FECHAS_AUMENTO_RETIRO, PRC_CARGAR_NOVEDAD_JURIDICA

### PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Carga el amparo y aplica poliza, convenio, amparo y cliente restringido.
- Reglas: -
- Llama a: PRC_CARGAR_AMPARO, PRC_VALIDAR_POLIZA_NOVEDAD, PRC_VALIDAR_CONVENIO_NOVEDAD, PRC_VALIDAR_AMPARO_NOVEDAD, PRC_VALIDAR_CLIENTE_RESTRINGIDO

### PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida los conceptos enviados: existencia, valor RYR, fechas, tipo de inmueble y metraje.
- Reglas: -
- Llama a: PRC_VALIDAR_CONCEPTOS, PRC_ASIGNAR_VALOR_RYR, PRC_VALIDAR_FECHAS_NOVEDAD, PRC_VALIDAR_TIPO_INMUEBLE, PRC_VALIDAR_METRAJE_AMPARO_11

### PRC_FINALIZAR_TRANSACCION(P_CTX IN OUT T_CONTEXTO, P_CONFIRMAR IN BOOLEAN)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con P_CONFIRMAR: COMMIT si el resultado no es error, ROLLBACK si lo es. Sin P_CONFIRMAR no hace COMMIT ni ROLLBACK. Un error de transaccion abortada ya implica ROLLBACK de la rutina.
- Reglas: -
- Llama a: FUN_HAY_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ORQUESTAR_CONSULTA_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_SOLICITUD OUT T_SOLICITUD_INFO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Carga el contexto, valida poliza y arma T_SOLICITUD_INFO. No escribe; el certificado del periodo no se crea.
- Reglas: RN-NEW-03
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_POLIZA_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_CONSULTA_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_VALORES OUT T_LISTA_VALORES)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Carga contexto y amparo, valores vigentes, canon y cuota por defecto, valor calculado (PRC_VALOR_PRIMA o clausula penal) para amparos que no modifican valores y marca EDITABLE.
- Reglas: RN-NEW-12, RN-NEW-13, RN-NEW-14, RN-NEW-01, RN-NEW-15
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_CARGAR_AMPARO, PRC_CARGAR_AMPARO_HOGAR, PRC_CARGAR_VALORES_VIGENTES, PRC_ASIGNAR_CANON_CUOTA, PRC_CALCULAR_VALOR_PRIMA, PRC_CALCULAR_VALOR_CLAUSULA_PENAL, PRC_SET_OK

### PRC_VALIDAR_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Validaciones del ingreso sin escribir: contexto, precondiciones, valores, ventana, retiro previo, amparo asegurado, cuota, fechas iguales, cuota sola, campos de direccion si vienen, parametros comerciales, ciudad principal, validacion manual.
- Reglas: RN-NEW-25, RN-NEW-36, RN-NEW-37
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_VENTANA_INGRESO, PRC_VALIDAR_REINGRESO_RETIRADA, PRC_VALIDAR_AMPARO_YA_ASEGURADO, PRC_VALIDAR_CUOTA_ASEGURADA, PRC_VALIDAR_FECHAS_IGUALES, PRC_DETERMINAR_CUOTA_SOLA, PRC_DETECTAR_CAMBIO_DIRECCION, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_CARGAR_PARAMETROS_COMERCIALES, PRC_CARGAR_CIUDAD_PRINCIPAL, PRC_VALIDAR_MANUAL_INGRESO

### PRC_PERSISTIR_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Escribe: con rechazo a registrar solo registra el rechazo; si no certificado del periodo, PRC_NOVEDADES por concepto (omitiendo '02' en 0), auditoria con rechazo, rastro de cuota, IVA clausula penal, destino y tipo, direccion, datos de contrato y grabar novedad 01.
- Reglas: RN-NEW-47, RN-NEW-43
- Llama a: PRC_REGISTRAR_RECHAZO, PRC_BUSCAR_CERTIFICADO, PRC_LLAMAR_PRC_NOVEDADES, PRC_AUDITAR_NOVEDAD, PRC_GUARDAR_RASTRO_CUOTA_INGRESO, PRC_GUARDAR_IVA_CLAUSULA_PENAL, PRC_ACTUALIZAR_DESTINO_TIPO, PRC_UPSERT_DIRECCION_RIESGO, PRC_CREAR_DATOS_CONTRATO, PRC_GRABAR_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Validar todo; si no hay error persistir. Mensaje de exito 'Amparo ingresado al Seguro.' o 'La solicitud fue ingresada con exito' (amparo 13).
- Reglas: -
- Llama a: PRC_VALIDAR_INGRESO, PRC_PERSISTIR_INGRESO, FUN_HAY_ERROR

### PRC_ORQUESTAR_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, siniestrada, retiro de adicional y validacion manual del basico; persiste el retiro (basico recorre el ramo, adicional un amparo), cierra el retiro con suspension y novedad 02 y borra vigentes si quedo sin basico. Exito: 'Retiro del Seguro Realizado.' o 'Retiro del Amparo Realizado.'.
- Reglas: RN-NEW-53, RN-NEW-55, RN-NEW-56, RN-NEW-26
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_NOVEDAD_JURIDICA, PRC_VALIDAR_SINIESTRADA_RETIRO, PRC_VALIDAR_RETIRO_ADICIONAL, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_MANUAL_RETIRO, PRC_PERSISTIR_RETIRO_BASICO, PRC_LLAMAR_PRC_NOVEDADES, PRC_ELIMINAR_VIGENTES, PRC_CERRAR_RETIRO, PRC_SET_OK

### PRC_ORQUESTAR_MODIFICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, solicitud asegurada, direccion requerida y campos (DRC2); persiste INMUEBLE con novedad 03 y grabar novedad 03. Exito: 'La modificacion de datos ha sido realizada.'.
- Reglas: RN-NEW-63, RN-NEW-31
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_SOLICITUD_ASEGURADA, PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_VALIDAR_TIPO_INMUEBLE, PRC_REGISTRAR_INMUEBLE, PRC_GRABAR_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_AUMENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, valores, valor editable, siniestro (modulo 3), validacion manual por concepto; sin cambios termina con aviso y sin escribir. Persiste: ajuste de siniestro (modulo 3), aumento por concepto, cierre con novedad 04. Exito: 'Aumento de Valor Asegurado Realizado.'.
- Reglas: RN-012, RN-NEW-67
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_AMPARO_HOGAR, PRC_CARGAR_VALORES_VIGENTES, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_VALORES_AUMENTO, PRC_VALIDAR_VALOR_EDITABLE, PRC_VALIDAR_SINIESTRO_INDEMNIZACION, PRC_VALIDAR_MANUAL_AUMENTO, PRC_BUSCAR_CERTIFICADO, PRC_REGISTRAR_RECHAZO, PRC_AJUSTAR_SINIESTRO, PRC_AUMENTAR_VALORES, PRC_CERRAR_AUMENTO, PRC_AGREGAR_AVISO, PRC_SET_OK

### PRC_ORQUESTAR_REINGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, valores y reingreso (amparo 13, 365 dias, retiro automatico). Persiste: primero grabar novedad 05; la ultima escritura es PRC_REINGRESO_SEGURO que confirma (DA-20). Exito: 'Reingreso al seguro realizado.'.
- Reglas: RN-NEW-30, RN-NEW-29
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_REINGRESO, PRC_GRABAR_NOVEDAD, PRC_INVOCAR_REINGRESO_SEGURO, PRC_SET_OK

### PRC_VALIDAR_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Validaciones de la cesion sin escribir: contexto, precondiciones, poliza destino, retiro, mes de expedicion, tasa e IVA, fecha de ingreso, adicionales, orden de suspension, rango de liquidacion, limites, tipo de inmueble y metraje.
- Reglas: RN-NEW-83
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_NOVEDAD_JURIDICA, PRC_VALIDAR_POLIZA_DESTINO, PRC_VALIDAR_RETIRO_CESION, PRC_VALIDAR_MES_EXPEDICION, PRC_VALIDAR_TASA_IVA_CESION, PRC_VALIDAR_FECHA_INGRESO_CESION, PRC_VALIDAR_ADICIONALES_CESION, PRC_VALIDAR_ORDEN_SUSPENSION, PRC_CALCULAR_RANGO_LIQUIDACION, PRC_VALIDAR_LIMITES_DEUDAS, PRC_VALIDAR_TIPO_INMUEBLE, PRC_VALIDAR_METRAJE_AMPARO_11

### PRC_PERSISTIR_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Escribe: contratos, limites, deudas y suspension (siniestrada), pausa de pago o liquidacion, reactivacion, limite de poliza, factura negativa, ingreso del basico, adicionales, estrategia, poliza de la solicitud y novedad 06. Sin cobro (DA-09).
- Reglas: RN-NEW-86
- Llama a: PRC_ACTUALIZAR_CONTRATOS_CESION, PRC_COPIAR_LIMITES_CESION, PRC_ACTUALIZAR_DEUDAS_CESION, PRC_LEVANTAR_SUSPENSION_CESION, PRC_PAUSAR_PAGO_SUSPENDIDO, PRC_GENERAR_LIQUIDACION_CESION, PRC_REACTIVAR_LIQUIDACIONES, PRC_ACTUALIZAR_LIMITE_POLIZA, PRC_ELIMINAR_FACTURA_NEGATIVA, PRC_INGRESAR_BASICO_CESION, PRC_INGRESAR_ADICIONALES_CESION, PRC_ACTUALIZAR_ESTRATEGIA, PRC_ACTUALIZAR_POLIZA_SOLICITUD, PRC_GRABAR_NOVEDAD, PRC_AGREGAR_AVISO, PRC_SET_OK

### PRC_ORQUESTAR_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Validar todo; si no hay error persistir. Exito: 'Cesion de Contrato Realizada.'.
- Reglas: -
- Llama a: PRC_VALIDAR_CESION, PRC_PERSISTIR_CESION, FUN_HAY_ERROR

### PRC_ORQUESTAR_CAMBIO_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, amparo basico, valores, direccion nueva y campos (DRC), anexo de hogar, validacion manual y adicionales. Persiste: valores con PRC_NOVEDADES de aumento, retiro del anexo y adicionales, INMUEBLE novedad 07, novedad 07. Exito: 'Cambio de Inmueble Realizado.'.
- Reglas: RN-NEW-71
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_AMPARO_BASICO, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_VALORES_CAMBIO, PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_VALIDAR_ANEXO_HOGAR_CAMBIO, PRC_VALIDAR_MANUAL_CAMBIO, PRC_VALIDAR_MANUAL_ADICIONALES, PRC_BUSCAR_CERTIFICADO, PRC_REGISTRAR_RECHAZO, PRC_PERSISTIR_VALORES_CAMBIO, PRC_RETIRAR_ANEXO_HOGAR, PRC_RETIRAR_ADICIONALES_CAMBIO, PRC_REGISTRAR_INMUEBLE, PRC_GRABAR_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_DEVOLUCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, datos de la devolucion, tasa y, con amparo 13, retirada, valor, antiguedad y siniestros. Persiste PRC_DEV_PRIMAS y grabar novedad 09. Exito: 'Devolucion de Primas Realizada.'.
- Reglas: RN-NEW-88
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_DATOS_DEVOLUCION, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_TASA_DEVOLUCION, PRC_VALIDAR_CP_RETIRADA, PRC_VALIDAR_CP_VALOR, PRC_VALIDAR_CP_ANTIGUEDAD, PRC_VALIDAR_CP_SINIESTROS, PRC_DEVOLVER_PRIMAS_RUTINA, PRC_GRABAR_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_DEVOLUCION_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, poliza y datos de la devolucion; persiste PRC_DEV_PRIMAS_POLIZA y grabar novedad 10. Exito: 'Devolucion de Primas Realizada.'.
- Reglas: RN-NEW-89
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_POLIZA_DEVOLUCION, PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA, PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA, PRC_GRABAR_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_RETIRO_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, amparo '01' con concepto '02' y validacion manual. Persiste retiro de cuota, rastro y novedad 15 (DA-14). Exito: 'Retiro del Seguro Realizado.'.
- Reglas: RN-NEW-60, RN-NEW-61
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_NOVEDAD_JURIDICA, PRC_VALIDAR_RETIRO_CUOTA, PRC_VALIDAR_MANUAL_CUOTA, PRC_RETIRAR_CUOTA_ADMIN, PRC_GUARDAR_RASTRO_CUOTA_RETIRO, PRC_GRABAR_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, precondiciones, direccion requerida, inexistencia de 'R', campos (DIR) y hogar sin asistencia; persiste la direccion y la novedad 17. Exito: 'El ingreso de la direccion fue realizada.'.
- Reglas: RN-NEW-93, RN-NEW-91
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE, PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_VALIDAR_ANEXO_HOGAR_DIRECCION, PRC_INSERTAR_DIRECCION_RIESGO, PRC_GRABAR_NOVEDAD, PRC_SET_OK

### PRC_ORQUESTAR_RELIQUIDAR_TASA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida contexto, amparo y datos; la llamada a ACTUALIZAR_TASA es la unica y ultima escritura. Exito: 'El riesgo ha sido reliquidado con la nueva tasa.'.
- Reglas: RN-NEW-17
- Llama a: PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_CARGAR_AMPARO, PRC_VALIDAR_DATOS_TASA, PRC_INVOCAR_ACTUALIZAR_TASA, PRC_SET_OK

## Firmas de procedimientos de secciones anteriores y de esta (para llamarlos)

- [sección 1] PRC_LOG(P_REGLA IN VARCHAR2, P_DETALLE IN VARCHAR2)
- [sección 1] FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- [sección 1] FUN_MENSAJE(P_CODIGO IN PLS_INTEGER)
- [sección 1] FUN_PREFIJO_RECHAZO(P_NOVEDAD IN VARCHAR2)
- [sección 1] FUN_ES_MENSAJE_RESTRINGIDO(P_MENSAJE IN VARCHAR2)
- [sección 1] FUN_PRIMER_DIA_MES(P_FECHA IN DATE)
- [sección 1] FUN_FECHA_CON_HORA_ACTUAL(P_FECHA IN DATE)
- [sección 1] FUN_HAY_ERROR(P_CTX IN T_CONTEXTO)
- [sección 1] PRC_INICIAR_CONTEXTO(P_ENTRADA IN T_ENTRADA, P_NOVEDAD IN VARCHAR2, P_CTX OUT T_CONTEXTO)
- [sección 1] PRC_SET_OK(P_CTX IN OUT T_CONTEXTO, P_MENSAJE IN VARCHAR2)
- [sección 1] PRC_SET_ERROR(P_CTX IN OUT T_CONTEXTO, P_CODIGO IN PLS_INTEGER, P_REGLA IN VARCHAR2)
- [sección 1] PRC_AGREGAR_AVISO(P_CTX IN OUT T_CONTEXTO, P_CODIGO IN PLS_INTEGER, P_REGLA IN VARCHAR2)
- [sección 1] PRC_TRATAR_EXCEPCION(P_CTX IN OUT T_CONTEXTO, P_REGLA IN VARCHAR2, P_SQLCODE IN PLS_INTEGER)
- [sección 2] PRC_VALIDAR_ENTRADA_BASICA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_VALIDAR_MODULO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_SOLICITUD_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_BUSCAR_SOLICITUD_ASEGURADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_POLIZA(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_NOMBRE_POLIZA(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_DOMINIOS_INMUEBLE(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_VALIDAR_DIRECCION_EXISTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_ARRENDATARIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_BANDERAS_SEGURO(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_CONVENIO(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_FECHA_INGRESO_CANON(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_FECHA_INGRESO_CUOTA(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_FECHAS_AUMENTO_RETIRO(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_AMPARO_HOGAR(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_PARAMETROS_COMERCIALES(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CARGAR_CIUDAD_PRINCIPAL(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_CALCULAR_FECHA_PERIODO(P_CTX IN OUT T_CONTEXTO)
- [sección 2] PRC_ASIGNAR_PERIODO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_POLIZA_NOVEDAD(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_CONVENIO_NOVEDAD(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_AMPARO_NOVEDAD(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_CLIENTE_RESTRINGIDO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_TIPO_INMUEBLE(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_METRAJE_AMPARO_11(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_ESTRATO(P_ESTRATO IN NUMBER, P_REGLA IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_AREA(P_AREA IN NUMBER, P_REGLA IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_CIUDAD(P_CIUDAD IN VARCHAR2, P_REGLA IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_ESTANDARIZAR_DIRECCION(P_DIRECCION IN OUT VARCHAR2, P_REGLA IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_FECHA_NOVEDAD(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_VENTANA_FECHA(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_ANCLAS_CANON(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_FECHAS_NOVEDAD(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_FECHAS_IGUALES(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_CONCEPTOS(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_ASIGNAR_VALOR_RYR(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_VALOR_PRIMA(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO, P_VALOR OUT NUMBER)
- [sección 3] PRC_CALCULAR_VALOR_CLAUSULA_PENAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_VALOR OUT NUMBER)
- [sección 3] PRC_ASIGNAR_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_VALOR_EDITABLE(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VERIFICAR_SIN_BASICO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CONSULTAR_RECHAZO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_EVALUAR_MENSAJE_NOVEDADES(P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_EJECUTAR_VALIDACION_MANUAL(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_DETERMINAR_CUOTA_SOLA(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_DETECTAR_CAMBIO_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_SOLICITUD_ASEGURADA(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_ANEXO_HOGAR_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_POLIZA_DESTINO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_RETIRO_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_MES_EXPEDICION(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_TASA_IVA_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_FECHA_INGRESO_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_ORDEN_SUSPENSION(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_RANGO_LIQUIDACION(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_LIMITES_DEUDAS(P_CTX IN OUT T_CONTEXTO)
- [sección 3] FUN_NUEVO_ESTADO_PAGO(P_ESTADO_SINIESTRO IN VARCHAR2, P_ESTADO_PAGO IN VARCHAR2)
- [sección 3] PRC_VALIDAR_CP_RETIRADA(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_CP_VALOR(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_CP_ANTIGUEDAD(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_CP_SINIESTROS(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_TASA_DEVOLUCION(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_DATOS_DEVOLUCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_POLIZA_DEVOLUCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_REINGRESO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_DATOS_TASA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_SINIESTRADA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_RETIRO_ADICIONAL(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_VALORES_AUMENTO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_VALORES_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_AMPARO_BASICO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_VALIDAR_RETIRO_CUOTA(P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_VENTANA_INGRESO(P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_REINGRESO_RETIRADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_AMPARO_YA_ASEGURADO(P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_CUOTA_ASEGURADA(P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_SINIESTRO_INDEMNIZACION(P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_DECIDIR_RECHAZO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_MANUAL_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_MANUAL_AUMENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_ANEXO_HOGAR_CAMBIO(P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_MANUAL_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_MANUAL_ADICIONALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_MANUAL_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_MANUAL_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 4] PRC_VALIDAR_ADICIONALES_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_OBTENER_NUMERACION_EXTRACTO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_INSERTAR_CERTIFICADO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_CREAR_CERTIFICADO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_BUSCAR_CERTIFICADO(P_CREAR IN BOOLEAN, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_REGISTRAR_RECHAZO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_AUDITAR_NOVEDAD(P_CONCEPTO IN T_VALOR_CONCEPTO, P_MOTIVO IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_LLAMAR_PRC_NOVEDADES(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GUARDAR_RASTRO_CUOTA_INGRESO(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_DESTINO_TIPO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_UPSERT_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_CREAR_DATOS_CONTRATO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GUARDAR_IVA_CLAUSULA_PENAL(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GRABAR_NOVEDAD_CAMBIO_VALOR(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GRABAR_NOVEDAD_UNICA(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GRABAR_NOVEDAD(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ELIMINAR_VIGENTES_DETALLE(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ELIMINAR_VIGENTES_VALORES(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ELIMINAR_VIGENTES_SOLICITUD(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ELIMINAR_VIGENTES(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_TRASLADAR_DEVOLUCIONES(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_PERSISTIR_RETIRO_BASICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_SUSPENDER_PAGOS(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_CERRAR_RETIRO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_RETIRAR_CUOTA_ADMIN(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GUARDAR_RASTRO_CUOTA_RETIRO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_AUMENTAR_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_AJUSTAR_SINIESTRO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_NOTIFICAR_AUMENTO_HOGAR(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_CERRAR_AUMENTO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_CORREGIR_LIQUIDACION_CANON(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_PERSISTIR_VALORES_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_RETIRAR_ANEXO_HOGAR(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_RETIRAR_ADICIONALES_CAMBIO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_REGISTRAR_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_DEVOLVER_PRIMAS_RUTINA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_INVOCAR_REINGRESO_SEGURO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_INVOCAR_ACTUALIZAR_TASA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_CONTRATOS_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_COPIAR_LIMITES_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_DEUDAS_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_LEVANTAR_SUSPENSION_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_PAUSAR_PAGO_SUSPENDIDO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ORDEN_PAGO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_GENERAR_LIQUIDACION_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_REACTIVAR_LIQUIDACIONES(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_LIMITE_POLIZA(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ELIMINAR_FACTURA_NEGATIVA(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_CALCULAR_RETROACTIVIDAD_CESION(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_REGISTRAR_NOVEDAD_CESION_VALOR(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_REGISTRAR_RETROACTIVIDAD_CESION(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_INGRESAR_BASICO_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_COPIAR_CUOTAS_AMPARO(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_INGRESAR_ADICIONALES_CESION(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_ESTRATEGIA(P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_POLIZA_SOLICITUD(P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_FINALIZAR_TRANSACCION(P_CTX IN OUT T_CONTEXTO, P_CONFIRMAR IN BOOLEAN)
- [sección 6] PRC_ORQUESTAR_CONSULTA_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_SOLICITUD OUT T_SOLICITUD_INFO)
- [sección 6] PRC_ORQUESTAR_CONSULTA_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_VALORES OUT T_LISTA_VALORES)
- [sección 6] PRC_VALIDAR_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_PERSISTIR_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_MODIFICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_AUMENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_REINGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_VALIDAR_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_PERSISTIR_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_CAMBIO_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_DEVOLUCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_DEVOLUCION_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_RETIRO_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 6] PRC_ORQUESTAR_RELIQUIDAR_TASA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)

## Constantes y códigos disponibles (ya declarados en la especificación)

- C_CNF_RAMO VARCHAR2(2) := '12'
- C_CNF_CLASE_POLIZA VARCHAR2(2) := '00'
- C_CNF_NIT_BLOQUEADO NUMBER := 860005412
- C_CNF_PORC_AUMENTO_CANON NUMBER := 40
- C_CNF_LIMITE_DEVOLUCION NUMBER := 200000
- C_CNF_MESES_VENTANA PLS_INTEGER := 12
- C_CNF_DIAS_REINGRESO PLS_INTEGER := 365
- C_CNF_MESES_DEV_CP PLS_INTEGER := 12
- C_CNF_DEVOLUCION_MINIMA_CP NUMBER := 1
- C_CNF_AREA_MINIMA NUMBER := 1
- C_CNF_AREA_MAXIMA NUMBER := 400
- C_CNF_ESTRATO_MINIMO NUMBER := 1
- C_CNF_ESTRATO_MAXIMO NUMBER := 7
- C_CNF_TIPO_RIESGO_GARANTIA VARCHAR2(3) := 'CUM'
- C_CNF_MODULO_OPERACION VARCHAR2(1) := '2'
- C_CNF_MODULO_INDEMNIZACION VARCHAR2(1) := '3'
- C_CNF_AMPARO_BASICO VARCHAR2(2) := '01'
- C_CNF_AMPARO_SIN_NOVEDAD_1 VARCHAR2(2) := '02'
- C_CNF_AMPARO_SIN_NOVEDAD_2 VARCHAR2(2) := '03'
- C_CNF_AMPARO_DANOS VARCHAR2(2) := '05'
- C_CNF_AMPARO_INTEGRAL VARCHAR2(2) := '08'
- C_CNF_AMPARO_METRAJE VARCHAR2(2) := '11'
- C_CNF_AMPARO_CLAUSULA_PENAL VARCHAR2(2) := '13'
- C_CNF_CONCEPTO_CANON VARCHAR2(2) := '01'
- C_CNF_CONCEPTO_CUOTA VARCHAR2(2) := '02'
- C_CNF_CONCEPTO_RYR VARCHAR2(2) := '04'
- C_CNF_CONCEPTO_RYR_ORIGEN VARCHAR2(2) := '03'
- C_CNF_CONCEPTO_NOVEDAD_UNICA VARCHAR2(2) := '01'
- C_CNF_CONCEPTO_ANEXO_HOGAR VARCHAR2(2) := '26'
- C_CNF_ESTADO_VIGENTE VARCHAR2(1) := 'V'
- C_CNF_TIPO_POLIZA_COLECTIVA VARCHAR2(1) := 'C'
- C_CNF_ESTADO_NOVEDAD VARCHAR2(1) := 'A'
- C_CNF_RECHAZO_FECHA_ANTERIOR PLS_INTEGER := 5
- C_CNF_RECHAZO_YA_ASEGURADO PLS_INTEGER := 21
- C_CNF_RECHAZO_HOGAR_IGNORADO PLS_INTEGER := 73
- C_CNF_RECHAZO_CP_1 PLS_INTEGER := 108
- C_CNF_RECHAZO_CP_2 PLS_INTEGER := 109
- C_CNF_SUSPENSION_RETIRO VARCHAR2(2) := '21'
- C_CNF_PARAM_IVA_CODIGO VARCHAR2(1) := '4'
- C_CNF_PARAM_IVA_MODULO VARCHAR2(1) := '6'
- C_CNF_PARAM_IVA_VALOR1 VARCHAR2(2) := '01'
- C_CNF_PARAM_CIUDAD_CODIGO VARCHAR2(1) := '3'
- C_CNF_PARAM_CIUDAD_MODULO VARCHAR2(1) := '6'
- C_CNF_PARAM_COMERCIAL_CODIGO VARCHAR2(1) := '2'
- C_CNF_TIPO_AUMENTO_DEFECTO NUMBER := 7
- C_CNF_PORCENTAJE_DEFECTO NUMBER := 20
- C_CNF_IVA_COMERCIAL_DEFECTO VARCHAR2(1) := 'S'
- C_CNF_CERT_DIAS PLS_INTEGER := 30
- C_CNF_CERT_PORC NUMBER := 100
- C_CNF_HORA_INGRESO_CESION VARCHAR2(8) := '01:09:00'
- C_CNF_HORA_NOVEDAD_CESION VARCHAR2(8) := '05:01:00'
- C_CNF_HORA_RETROACTIVIDAD VARCHAR2(8) := '02:01:00'
- C_CNF_TIPO_NVD_CUOTA VARCHAR2(2) := '11'
- C_CNF_TIPO_NVD_RETRO VARCHAR2(2) := '12'
- C_NOV_INGRESO VARCHAR2(2) := '01'
- C_NOV_RETIRO VARCHAR2(2) := '02'
- C_NOV_MODIFICACION VARCHAR2(2) := '03'
- C_NOV_AUMENTO VARCHAR2(2) := '04'
- C_NOV_REINGRESO VARCHAR2(2) := '05'
- C_NOV_CESION VARCHAR2(2) := '06'
- C_NOV_CAMBIO_INMUEBLE VARCHAR2(2) := '07'
- C_NOV_DEVOLUCION VARCHAR2(2) := '09'
- C_NOV_DEVOLUCION_POLIZA VARCHAR2(2) := '10'
- C_NOV_RETIRO_CUOTA VARCHAR2(2) := '15'
- C_NOV_DIRECCION VARCHAR2(2) := '17'
- C_OK := 0 (OK)
- C_ERR_SOLICITUD_NULA := 1001 (VALIDACION)
- C_ERR_NOVEDAD_NULA := 1002 (VALIDACION)
- C_ERR_NOVEDAD_DESCONOCIDA := 1003 (VALIDACION)
- C_ERR_MODULO_NO_PERMITIDO := 1004 (VALIDACION)
- C_ERR_ENTRADA_INVALIDA := 1005 (VALIDACION)
- C_ERR_FECHA_NOVEDAD_NULA := 1010 (VALIDACION)
- C_ERR_FECHA_MENOR_INGRESO_CANON := 1011 (VALIDACION)
- C_ERR_FECHA_MENOR_ANCLA_CANON := 1012 (VALIDACION)
- C_ERR_DIA_FECHA_NOVEDAD := 1013 (VALIDACION)
- C_ERR_ANIO_FECHA_MENOR := 1014 (VALIDACION)
- C_ERR_PERIODO_FECHA_MAYOR := 1015 (VALIDACION)
- C_ERR_FECHA_MENOR_12_MESES := 1016 (VALIDACION)
- C_ERR_FECHA_DIFERENTE_PERIODO := 1017 (VALIDACION)
- C_ERR_FECHAS_DIFERENTES := 1018 (VALIDACION)
- C_ERR_ESTRATO_INVALIDO := 1019 (VALIDACION)
- C_ERR_AREA_INVALIDA := 1020 (VALIDACION)
- C_ERR_DIRECCION_ESTANDAR := 1021 (VALIDACION)
- C_ERR_CIUDAD_SIN_COBERTURA := 1022 (VALIDACION)
- C_ERR_CIUDAD_NO_ENCONTRADA := 1023 (VALIDACION)
- C_ERR_VALOR_CERO := 1024 (VALIDACION)
- C_ERR_AUMENTO_A_CERO := 1025 (VALIDACION)
- C_ERR_VALOR_NO_MODIFICABLE := 1026 (VALIDACION)
- C_ERR_METRAJE_REQUERIDO := 1027 (VALIDACION)
- C_ERR_TIPO_INMUEBLE_DESTINO := 1028 (VALIDACION)
- C_ERR_DIRECCION_NUEVA_NULA := 1029 (VALIDACION)
- C_ERR_DIRECCION_RIESGO_NULA := 1030 (VALIDACION)
- C_ERR_DIRECCION_RIESGO_REQUERIDA := 1031 (VALIDACION)
- C_ERR_POLIZA_DESTINO_NULA := 1032 (VALIDACION)
- C_ERR_POLIZA_DESTINO_IGUAL := 1033 (VALIDACION)
- C_ERR_POLIZA_DEVOLUCION_NULA := 1034 (VALIDACION)
- C_ERR_VALOR_DEVOLUCION_NULO := 1035 (VALIDACION)
- C_ERR_RAZON_DEVOLUCION_NULA := 1036 (VALIDACION)
- C_ERR_DEVOLUCION_MENOR_PESO := 1037 (VALIDACION)
- C_ERR_DEVOLUCION_SUPERA_PRIMA := 1038 (VALIDACION)
- C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA := 1039 (VALIDACION)
- C_ERR_AMPARO_TASA_NULO := 1040 (VALIDACION)
- C_ERR_SOLICITUD_NO_EXISTE := 1101 (NO_ENCONTRADO)
- C_ERR_POLIZA_NO_ENCONTRADA := 1102 (NO_ENCONTRADO)
- C_ERR_POLIZA_DESTINO_NO_EXISTE := 1103 (NO_ENCONTRADO)
- C_ERR_CONCEPTO_NO_EXISTE := 1104 (NO_ENCONTRADO)
- C_ERR_POLIZA_DEVOLUCION_NO_EXISTE := 1105 (NO_ENCONTRADO)
- C_ERR_RETIRO_NO_REGISTRADO := 1106 (NO_ENCONTRADO)
- C_ERR_SINIESTRO_NO_ENCONTRADO := 1107 (NO_ENCONTRADO)
- C_ERR_RIESGO_NO_ASEGURADO_AMPARO := 1108 (NO_ENCONTRADO)
- C_ERR_CODIGO_RECHAZO_NO_EXISTE := 1109 (NO_ENCONTRADO)
- C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA := 1110 (NO_ENCONTRADO)
- C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA := 1111 (NO_ENCONTRADO)
- C_ERR_CERTIFICADO_NO_ENCONTRADO := 1112 (NO_ENCONTRADO)
- C_ERR_IVA_NO_ENCONTRADO := 1113 (NO_ENCONTRADO)
- C_ERR_TASA_AMPARO_NO_ENCONTRADA := 1114 (NO_ENCONTRADO)
- C_ERR_LIMITE_PAGOS_NO_EXISTE := 1115 (NO_ENCONTRADO)
- C_ERR_NUMERACION_EXTRACTOS := 1116 (NO_ENCONTRADO)
- C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA := 1117 (NO_ENCONTRADO)
- C_ERR_AMPARO_NO_EXISTE := 1118 (NO_ENCONTRADO)
- C_ERR_CONVENIO_AUMENTO_INTEGRAL := 1201 (CONFLICTO)
- C_ERR_POLIZA_NIT_BLOQUEADO := 1202 (CONFLICTO)
- C_ERR_POLIZA_INDIVIDUAL := 1203 (CONFLICTO)
- C_ERR_POLIZA_GARANTIA_820 := 1204 (CONFLICTO)
- C_ERR_POLIZA_NO_VIGENTE := 1205 (CONFLICTO)
- C_ERR_AMPARO_SIN_NOVEDADES := 1206 (CONFLICTO)
- C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO := 1207 (CONFLICTO)
- C_ERR_REINGRESO_MISMO_PERIODO := 1208 (CONFLICTO)
- C_ERR_REINGRESO_NO_CONFIRMADO := 1209 (CONFLICTO)
- C_ERR_AMPARO_YA_ASEGURADO := 1210 (CONFLICTO)
- C_ERR_CUOTA_YA_ASEGURADA := 1211 (CONFLICTO)
- C_ERR_INGRESO_FUERA_VENTANA := 1212 (CONFLICTO)
- C_ERR_SINIESTRADA_NO_CONFIRMADA := 1213 (CONFLICTO)
- C_ERR_AMPARO_DANOS_FALTANTES := 1214 (CONFLICTO)
- C_ERR_SINIESTRO_OBJETADO := 1215 (CONFLICTO)
- C_ERR_CAMBIO_SOLO_BASICO := 1216 (CONFLICTO)
- C_ERR_POLIZA_DESTINO_NO_VIGENTE := 1217 (CONFLICTO)
- C_ERR_CESION_ANTES_EXPEDICION := 1218 (CONFLICTO)
- C_ERR_CESION_SOLO_BASICO := 1219 (CONFLICTO)
- C_ERR_SOLICITUD_VIGENTE_CESION := 1220 (CONFLICTO)
- C_ERR_CP_NO_RETIRADA := 1221 (CONFLICTO)
- C_ERR_TASA_RIESGO_CERO := 1222 (CONFLICTO)
- C_ERR_DIRECCION_RIESGO_EXISTE := 1223 (CONFLICTO)
- C_ERR_HOGAR_SIN_ASISTENCIA := 1224 (CONFLICTO)
- C_ERR_SOLICITUD_NO_ASEGURADA := 1225 (CONFLICTO)
- C_ERR_CANON_SINIESTRADA := 1226 (CONFLICTO)
- C_ERR_CANON_REESTUDIO := 1227 (CONFLICTO)
- C_ERR_CP_MAS_DE_UN_ANIO := 1228 (CONFLICTO)
- C_ERR_CP_CON_SINIESTRO := 1229 (CONFLICTO)
- C_ERR_REINGRESO_NO_ASEGURADA := 1230 (CONFLICTO)
- C_ERR_REINGRESO_MAS_DE_UN_ANIO := 1231 (CONFLICTO)
- C_ERR_REINGRESO_RETIRO_AUTOMATICO := 1232 (CONFLICTO)
- C_ERR_CLIENTE_RESTRINGIDO := 1233 (CONFLICTO)
- C_ERR_CESION_SIN_ASISTENCIA := 1234 (CONFLICTO)
- C_ERR_CERTIFICADO_PERIODO_ANTERIOR := 1235 (CONFLICTO)
- C_ERR_DOS_POLIZAS := 1236 (CONFLICTO)
- C_ERR_REGISTROS_DUPLICADOS := 1237 (CONFLICTO)
- C_ERR_AUMENTO_INDEMNIZACION := 1238 (CONFLICTO)
- C_ERR_RECHAZO_VALIDACION := 1401 (VALIDACION)
- C_ERR_RECHAZO_NO_CONFIRMADO := 1402 (VALIDACION)
- C_ERR_TRANSACCION_ABORTADA := 1403 (VALIDACION)
- C_ERR_RUTINA_RECHAZA := 1404 (VALIDACION)
- C_NTF_CONVENIO := 1301 (NOTIFICACION)
- C_NTF_CESION_SIN_TASAS_CONVENIO := 1302 (NOTIFICACION)
- C_NTF_AMPARO_NO_ASEGURADO := 1303 (NOTIFICACION)
- C_NTF_SIN_FECHA_INGRESO := 1304 (NOTIFICACION)
- C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO := 1305 (NOTIFICACION)
- C_NTF_ACTUALIZA_SINIESTROS := 1306 (NOTIFICACION)
- C_NTF_AUMENTO_SIN_CAMBIOS := 1307 (NOTIFICACION)
- C_NTF_RECHAZO_REGISTRADO := 1308 (NOTIFICACION)
- C_NTF_AUMENTO_HOGAR := 1309 (NOTIFICACION)
- C_NTF_SUSPENDIDO_OTRA_CAUSAL := 1310 (NOTIFICACION)
- C_NTF_SUSPENSION_ADVERTENCIA := 1311 (NOTIFICACION)
- C_NTF_SOLICITUD_SINIESTRADA := 1312 (NOTIFICACION)
- C_NTF_MENSAJE_RESTRINGIDO := 1313 (NOTIFICACION)
- C_ERR_RUTINA_NO_DISPONIBLE := 2001 (DEPENDENCIA)
- C_ERR_VALOR_PRIMA_NO_DISPONIBLE := 2002 (DEPENDENCIA)
- C_ERR_CONSULTA := 3001 (INTERNO)
- C_ERR_PERSISTENCIA := 3002 (INTERNO)
- C_ERR_REGISTRAR_RECHAZO := 3003 (INTERNO)
- C_ERR_CREAR_CERTIFICADO := 3004 (INTERNO)
- C_ERR_BORRAR_VIGENTES := 3005 (INTERNO)
- C_ERR_GRABAR_NOVEDAD := 3006 (INTERNO)
- C_ERR_CREAR_DATOS_CONTRATO := 3007 (INTERNO)
- C_ERR_AMPARO_HOGAR := 3008 (INTERNO)
- C_ERR_INESPERADO := 9999 (INTERNO)

## Campos de T_ENTRADA (ya declarados en la especificación)

- P_USUARIO VARCHAR2(30)
- P_SOLICITUD NUMBER
- P_CODIGO_MODULO VARCHAR2(1)
- P_NOVEDAD VARCHAR2(2)
- P_AMPARO VARCHAR2(2)
- P_VALORES T_LISTA_VALORES
- P_CANON NUMBER
- P_CUOTA NUMBER
- P_CHK_IVA VARCHAR2(1)
- P_DESTINO_INMUEBLE VARCHAR2(1)
- P_TIPO_INMUEBLE VARCHAR2(2)
- P_DIRECCION VARCHAR2(200)
- P_CIUDAD VARCHAR2(8)
- P_ESTRATO NUMBER
- P_AREA NUMBER
- P_TELEFONO VARCHAR2(20)
- P_EXTENSION VARCHAR2(10)
- P_POLIZA_DESTINO NUMBER
- P_POLIZA_DEVOLUCION NUMBER
- P_VALOR_DEVOLUCION NUMBER
- P_RAZON_DEVOLUCION VARCHAR2(200)
- P_TASA NUMBER
- P_CONFIRMA_REINGRESO_RETIRADA VARCHAR2(1)
- P_CONTINUA_SINIESTRADA VARCHAR2(1)
- P_CONFIRMA_CONTINUAR VARCHAR2(1)
- P_CONFIRMA_CONTINUAR_2 VARCHAR2(1)
- P_RECHAZAR_NOVEDAD VARCHAR2(1)
- P_ACEPTA_REESTUDIO VARCHAR2(1)
- P_CONFIRMA_DEVOLUCION_ALTA VARCHAR2(1)

## Decisiones aceptadas que afectan a esta sección

- D-01: RN-NEW-08 (poliza de otra sucursal): la forma solo informa. Sin la poliza no se pueden derivar sucursal y compania. PROPUESTA ACEPTADA: Rechazar con C_ERR_POLIZA_NO_ENCONTRADA. Igual para los mensajes de TRAER_FECHA 'No se encuentra la poliza' y 'Error al consultar la poliza' (RN-NEW-16), que en la forma no cortan el flujo.
- D-06: RN-NEW-55: 'el amparo no se encuentra asegurado' solo informa en la forma. PROPUESTA ACEPTADA: Mantenerlo como notificacion (C_NTF_AMPARO_NO_ASEGURADO) y dejar que PRC_NOVEDADES decida; evaluar si debe rechazar.
- D-07: RN-NEW-08, RN-NEW-04, RN-NEW-07: GLOBAL.INQUILINO (arrendatario con novedad 01) no existe fuera de la pantalla. PROPUESTA ACEPTADA: Tomar la identificacion de ARRNDTRIOS (RN-NEW-04) en lugar de GLOBAL.INQUILINO.
- D-11: RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 con NOVEDAD_AUMENTO en cambio de inmueble. PROPUESTA ACEPTADA: Auditar con la novedad real de la operacion (01, 04, 07). Es un cambio de una constante si el equipo prefiere conservar el comportamiento de la forma.
- D-14: RN-NEW-59 (VALIDA_RETIRO) y otras rutinas de la forma hacen COMMIT intermedio. PROPUESTA ACEPTADA: Sin COMMIT en procedimientos privados; un solo COMMIT al final segun P_CONFIRMAR.
- D-15: RN-NEW-60: el retiro de cuota se ejecuta como aumento a 0 (GLOBAL.NOVEDAD_RETIRO := '04'); el aviso de siniestro usa AMPARO sin asignar. PROPUESTA ACEPTADA: Replicar novedad '04' hacia PRC_NOVEDADES y usar el amparo '01' en el aviso.
- D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL, PKG_OPERACION.PRC_LIQUIDACION, PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP, INSERTAR_REGISTRO, certificados, PKG_SINIESTROS.FUN_FECHA_PAGO. PROPUESTA ACEPTADA: Verificar en el esquema ADMSISA antes de generar el codigo; si alguno no existe, reimplementarlo desde la forma.
- D-19: DA-14 y DA-25: PD_NOVEDADES_SEGURO recibira filas de la novedad 15 y del retiro total de un adicional. PROPUESTA ACEPTADA: Confirmar con los consumidores de esa tabla (sincronizacion con sistemas externos).
- D-21: RN-NEW-67 oculta cualquier error como falta de permiso para aumentos desde indemnizaciones. PROPUESTA ACEPTADA: Mantener el mensaje (C_ERR_AUMENTO_INDEMNIZACION) y registrar el error real solo en el log.
- D-25: RN-NEW-83 (COBRO) y la instruccion break de RN-NEW-78 no se trasladan (DA-09). PROPUESTA ACEPTADA: Omitir ambas; RN-NEW-83 queda documentada en PRC_VALIDAR_TASA_IVA_CESION.

## Reglas a implementar

### RN-012 (directa, precondicion, F6)
- Descripción: Al terminar el bucle sin mensaje: si V_AUMENTO = 'S' registra PRC_GRABA_NOVEDAD(04), COMMIT e informa 'Aumento de Valor Asegurado Realizado.' (antes avisa si cambió el valor asegurado de hogar: 'Por aumento en el canon de arrendamiento se efectua aumento en el amparo de Hogar'); si V_AUMENTO = 'N' hace ROLLBACK y solo informa. El catálogo la ubica en AUMENTO_VALOR; la unidad real es AUMENTO_SEGURO.
- Regla: V_AUMENTO = 'N' -> ROLLBACK
- Mensaje: No se realiza la novedad de Aumento de Valor Asegurado. Porque no se registraron cambios en los valores de los conceptos.
- Tablas: PD_NOVEDADES_SEGURO
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: Cierre del aumento; si V_AUMENTO = 'N' no se registra nada (equivale a ROLLBACK).

### RN-NEW-01 (adaptada, estado, F6)
- Descripción: Tras consultar cada amparo, RVL_VLOR se habilita solo si el amparo tiene APR_MDFCA_VLRES = 'S' (SPPC 28/09/2012: amparo parametrizado para no cambiar valores asegurados). También se resuelve el significado del dominio TIPO_AMPARO con CGDV$CHK_CHAR_REF_CODES.
- Regla: En aumento (F6) el valor asegurado enviado solo se acepta si el amparo tiene APR_MDFCA_VLRES = 'S'. Si no, el valor se calcula con PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA (R-G1-030) y un valor enviado distinto se rechaza: 'El amparo no permite modificar el valor asegurado.'
- Mensaje: -
- Tablas: AMPROS_PRDCTO, CG_REF_CODES
- Origen: POST-QUERY (AMP) (fmt:L632-L657; doc:L720-L763)
- Nota del clasificador: Nace de habilitar RVL_VLOR/NUEVO_VALOR, pero define cuándo el valor es editable por el usuario.

### RN-NEW-02 (directa, estado, F2)
- Descripción: En WHEN-VALIDATE-ITEM de SLC.SOLICITUD se calculan las banderas: TIENE_SEGURO = 'S' si existe fila en RSGOS_VGNTES para la solicitud (Mantis 55289), TIENE_CUOTA = 'S' si existe RSGOS_VGNTES_AVLOR con concepto '02' y RVL_VLOR != 0. Si GLOBAL.SOLICITUD <> '0' fuerza SLC.SOLICITUD := GLOBAL.SOLICITUD.
- Regla: SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM=:SOLICITUD > 0 -> TIENE_SEGURO='S'; SELECT COUNT(8) FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM=:SOLICITUD AND RVL_CNCPTO_VLOR='02' AND RVL_VLOR != 0 > 0 -> TIENE_CUOTA='S'
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_VGNTES_AVLOR
- Origen: WHEN-VALIDATE-ITEM (SLC.SOLICITUD) (fmt:L3253-L3290)
- Nota del clasificador: Calcula TIENE_SEGURO y TIENE_CUOTA, que usa R-G1-069 (Mantis 55289).

### RN-NEW-03 (adaptada, precondicion, F2)
- Descripción: DESPLEGAR_DATOS informa si la solicitud ingresó por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR con Estado = 'V' y Vigencia_Fin no vencida). Es solo informativo.
- Regla: Si la solicitud ingresó por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR con Estado 'V' y Vigencia_Fin no vencida) se devuelve el indicador 'ingresó por convenio' y el aviso 'Solicitud Ingresó por Convenio.'. Lo usa R-G1-042.
- Mensaje: Solicitud Ingresó por Convenio.
- Tablas: CNV_RADICACIONES, CNV_CONVENIO_PARTICULAR
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820; doc:L484-L578)
- Nota del clasificador: Mensaje informativo en la forma; pasa a indicador y aviso del resultado.

### RN-NEW-04 (directa, estado, F2)
- Descripción: DESPLEGAR_DATOS consulta CLSE_PLZAS, limpia los bloques RAV y SES y busca la solicitud en SLCTDES_ESTDIOS + DIRECCIONES (tipo 'E') + ARRNDTRIOS (clase de póliza del parámetro, SES_TPO_SLCTUD != 'PR'). Carga póliza, destino y tipo de inmueble, nombre del arrendatario (PK_TERCEROS.F_NOMBRES), canon, cuota, identificación, límites de cobertura e indemnización y estrategia.
- Regla: SELECT SES_NMRO_PLZA, SES_DSTNO_INMBLE, SES_TPO_INMBLE, PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION), SES_CNON_ARRNDMNTO, SES_CTA_ADMNSTRCION, ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_ESTRATEGIA FROM SLCTDES_ESTDIOS, DIRECCIONES, ARRNDTRIOS WHERE SES_NMRO = ARR_SES_NMRO AND SES_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND SES_TPO_SLCTUD != 'PR' AND ARR_NMRO_SLCTUD = :SOLICITUD AND DI_SOLICITUD = SES_NMRO AND DI_TPO_DRCCION = 'E'
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS, DIRECCIONES, ARRNDTRIOS, CLSE_PLZAS
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820; doc:L484-L578)
- Nota del clasificador: Carga de datos de la solicitud (póliza, destino, tipo, arrendatario, canon, cuota, límites).

### RN-NEW-05 (directa, validacion_campo, F2)
- Descripción: Si no hay datos en SLCTDES_ESTDIOS se busca la solicitud en RSGOS_VGNTES y luego en RSGOS_RCBOS. Si no está en ninguna, MARCA_EXISTE = 'N', se limpia GLOBAL.INQUILINO y se informa (sin levantar). Si la consulta devuelve más de una fila se muestra error que levanta.
- Regla: NO_DATA_FOUND en SLCTDES_ESTDIOS y NO_DATA_FOUND en RSGOS_VGNTES (rvi_nmro_item = :SOLICITUD) y en RSGOS_RCBOS (rir_nmro_item = :SOLICITUD AND rownum = 1) | TOO_MANY_ROWS
- Mensaje: La solicitud digitada no existe | existe más de un registro para desplegar
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820; doc:L484-L578)
- Nota del clasificador: Rechazo si la solicitud no existe en ninguna tabla; error si hay más de una fila.

### RN-NEW-06 (directa, estado, F2)
- Descripción: Se carga la dirección de riesgo (DIV_PLTCA, SES_DRCCION, ESTRTO, NOM_CDAD, DI_AREA) desde DIRECCIONES tipo 'R' con V_DIVISION_POLITICAS; si no existe, la 'E'. Guarda GLOBAL.DIRECCION y DIRECCION2 con la dirección. Resuelve significados de dominios TIPO_INMUEBLE y DESTINO_INMUEBLE con CGDV$CHK_CHAR_REF_CODES. Si SES_DRCCION sigue nulo al final, la lee de DIRECCIONES 'R' por SES_NMRO.
- Regla: SELECT DI_DIVPOL_CODIGO, DI_DIRECCION, DI_ESTRTO, NOM_CIU, DI_AREA FROM DIRECCIONES, V_DIVISION_POLITICAS WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R' AND CODAZZI_CIU = DI_DIVPOL_CODIGO
- Mensaje: -
- Tablas: DIRECCIONES, V_DIVISION_POLITICAS, CG_REF_CODES
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Carga de dirección de riesgo con respaldo en la 'E'. GLOBAL.DIRECCION es solo estado de pantalla.

### RN-NEW-07 (directa, estado, F2)
- Descripción: Arrendatario vigente: si NOVEDADES = '01' toma GLOBAL.INQUILINO; luego consulta RSGOS_VGNTES (identificación, nombre, póliza, fecha de ingreso RVI_FCHA_DSDE_ACTUAL) y la dirección 'R'. Si no hay vigente y NOVEDADES != '01' lo busca en RSGOS_RCBOS (último RIR_FCHA_MDFCCION) con PRSNAS; si no, usa GLOBAL.INQUILINO. Otro error (más de una fila) es 'La solicitud se encuentra asegurada con dos pólizas diferentes ' que levanta.
- Regla: SELECT RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), RVI_NMRO_PLZA, RVI_FCHA_DSDE_ACTUAL FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD AND RVI_NMRO_PLZA = :SES_NMRO_PLZA AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
- Mensaje: La solicitud se encuentra asegurada con dos pólizas diferentes 
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS, PRSNAS, DIRECCIONES
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Carga del arrendatario vigente o último retirado. GLOBAL.INQUILINO pasa a valor calculado o parámetro.

### RN-NEW-08 (adaptada, precondicion, F2)
- Descripción: Se consulta la póliza (estado, tipo, tipo de riesgo, asistencia) restringida a la sucursal y compañía del parámetro y POL_TPOPLZA = 'C'. Si no la encuentra solo informa (con raise = TRUE) que pertenece a otra sucursal.
- Regla: Si la póliza no se encuentra para la sucursal y compañía del parámetro (POL_TPOPLZA = 'C'), se devuelve el mensaje 'La póliza de la solicitud pertenece a otra sucursal.'
- Mensaje: La póliza de la solicitud pertenece a otra sucursal.
- Tablas: PLZAS
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: La descripción dice que solo informa pero con raise = TRUE; ambigüedad para la persona (aviso o bloqueo). Sucursal y compañía deben ser parámetros.

### RN-NEW-09 (directa, calculo, F2)
- Descripción: Fecha de ingreso del canon (amparo '01'): MIN(RIVN_FCHA_NVDAD) de RSGOS_VGNTES_NVDDES con novedad de ingreso; si es nula, MIN(REN_FCHA_NVDAD) de RSGOS_RCBOS_NVDAD; si tampoco, RVI_FCHA_DSDE_ACTUAL de RSGOS_VGNTES, y si no hay, informa 'No ENCONTRO NADA' (sin levantar) y deja nulo. Fecha de ingreso de la cuota: MAX(RIVN_FCHA_NVDAD) con RSGOS_VGNTES_NVLOR concepto '02'; si no, MAX de RSGOS_RCBOS_NVDAD. Para amparos adicionales calcula FECHA_INGRESO_ADICIONAL de forma análoga.
- Regla: :AMP.APR_CDGO_AMPRO = '01' -> :SES_FCHA_INGRSO := MIN(RIVN_FCHA_NVDAD) ... RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO; :SES_FCHA_INGRSO_CUOTA := MAX(RIVN_FCHA_NVDAD) con RVNV_CNCPTO_VLOR = '02'
- Mensaje: No ENCONTRO NADA
- Tablas: RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_NVLOR, RSGOS_RCBOS_NVDAD, RSGOS_VGNTES
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Fechas de ingreso de canon y cuota (y adicionales). Constantes '01' y '02' deben ser configurables.

### RN-NEW-10 (directa, calculo, F2)
- Descripción: Fechas de aumento (último REN_TPO_NVDAD = '04') y de retiro del canon (último '02' con RSGOS_RCBOS_NVLOR concepto '01'), guardadas en FCHA_AUMENTO, REN_FCHA_NVDAD, POLIZA_RETIRO, PERIODO_RETIRO y GLOBAL.FECHA_RETIRO_BASICO. Fecha de retiro de la cuota (MIN, concepto '02'). Para amparos adicionales: FECHA_AUMENTO_ADICIONAL y FECHA_RETIRO_ADICIONAL. Errores distintos de NO_DATA_FOUND: 'Error al extraer la fecha de retiro de la solicitud.'
- Regla: SELECT MAX(REN_FCHA_NVDAD), REN_NMRO_PLZA, REN_FCHA_MDFCCION FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR WHERE ... REN_TPO_NVDAD = '02' ... RNV_CNCPTO_VLOR = '01' ... GROUP BY REN_NMRO_PLZA, REN_FCHA_MDFCCION
- Mensaje: Error al extraer la fecha de retiro de la solicitud.
- Tablas: RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Fechas de aumento y retiro; GLOBAL.FECHA_RETIRO_BASICO se vuelve valor calculado.

### RN-NEW-11 (directa, estado, F2)
- Descripción: Nombre y estado de la póliza (ESTADO_POLIZA, NOMBRE_POLIZA con PK_TERCEROS.F_NOMBRES) por clase y ramo. Si no la encuentra: 'No encuentra el nombre de la póliza de la solicitud.' (no levanta). Luego FECHA := TRAER_FECHA(...) y GLOBAL.PERIODO := MMYYYY de esa fecha; si TRAER_FECHA devuelve mensaje, error que levanta.
- Regla: SELECT POL_PRS_NMRO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), POL_ESTADO_PLZA FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE AND POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; :GLOBAL.PERIODO := to_char(fecha,'MMYYYY')
- Mensaje: No encuentra el nombre de la póliza de la solicitud. | Error consultando el nombre de la póliza de la solicitud.
- Tablas: PLZAS
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Nombre y estado de la póliza y cálculo del período (GLOBAL.PERIODO) con TRAER_FECHA.

### RN-NEW-12 (adaptada, calculo, F3,F6,F9)
- Descripción: Carga del bloque RAV: lee los valores vigentes (RSGOS_VGNTES_AVLOR + VLRES_PRDCTO) del amparo; si no hay, los últimos históricos (RSGOS_RCBOS_AVLOR por MAX(RAV_FCHA_MDFCCION)); si no hay, los conceptos del amparo (VLRES_AMPRO_PRDCTO con VPR_TPO_VLOR = 'S' y VPR_VLOR_BASE != VPR_CDGO). En vigentes RVL_VLOR = valor y FECHA_NVDAD = fecha de TRAER_FECHA; en el resto RVL_VLOR = 0. Con amparo '01' sin datos: primer registro NUEVO_VALOR = GLOBAL.CANON y el siguiente GLOBAL.CUOTA.
- Regla: Para cada concepto de valor del amparo: valor vigente (RSGOS_VGNTES_AVLOR); si no hay, el último histórico (RSGOS_RCBOS_AVLOR); si no, los conceptos del amparo con valor 0. Con amparo '01' sin datos, el nuevo valor del primer concepto es el canon y el del segundo la cuota, recibidos como parámetros en lugar de GLOBAL.CANON/CUOTA.
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR, RSGOS_RCBOS_AVLOR, VLRES_PRDCTO, VLRES_AMPRO_PRDCTO
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820; doc:L484-L578)
- Nota del clasificador: GLOBAL.CANON y GLOBAL.CUOTA pasan a parámetros de entrada.

### RN-NEW-13 (directa, calculo, F3)
- Descripción: Para amparos que no son '01' sin valores previos: si APR_MDFCA_VLRES = 'S' NUEVO_VALOR := 0 y queda editable; si no, el valor se calcula con PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(ramo, amparo, identificación de la póliza, solicitud, concepto) y NUEVO_VALOR queda deshabilitado (error de la llamada: SQLERRM que levanta).
- Regla: NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' -> :NUEVO_VALOR := 0 ELSE PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO,V_IDENTIFICACION,:SOLICITUD,:RVL_CNCPTO_VLOR,V_VALOR_ASEGURADO,V_PRIMA); :NUEVO_VALOR := V_VALOR_ASEGURADO; SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE)
- Mensaje: -
- Tablas: -
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Valor calculado con PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA cuando el amparo no modifica valores.

### RN-NEW-14 (directa, calculo, F3)
- Descripción: GD527-2 Cláusula Penal (amparo 13): recorre RAV; si SES_DSTNO_INMBLE = 'C' y novedad 01 muestra y habilita CHK_IVA; calcula NUEVO_VALOR con PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(amparo, destino, CHK_IVA, solicitud, ramo) y lo deshabilita. V_MENSAJE de la llamada no se usa.
- Regla: :AMP.APR_CDGO_AMPRO = '13' -> PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(...); :NUEVO_VALOR := V_VALOR_ASEGURADO; SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE); IF :SES_DSTNO_INMBLE = 'C' AND :NOVEDADES = '01' THEN CHK_IVA VISIBLE/ENABLED TRUE
- Mensaje: -
- Tablas: -
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820; doc:L628-L700)
- Nota del clasificador: Cláusula penal (amparo 13): CHK_IVA es parámetro de entrada; el resultado de PRC_CALC_VLOR_ASGDO_CLSLA_PENL es el valor asegurado.

### RN-NEW-15 (directa, estado, F9,F2)
- Descripción: Valor asegurado de hogar: AMPARO_HOGAR = el amparo con APR_TRFCION_EXTRNA = 'S' (la consulta no filtra por ramo; si hay más de uno o falla: error que levanta) y ASEGURADO_HOGAR_ANT = RVL_VLOR vigente > 0 de ese amparo para la solicitud (0 si no existe).
- Regla: SELECT APR_CDGO_AMPRO FROM AMPROS_PRDCTO WHERE APR_TRFCION_EXTRNA = 'S'; SELECT RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMPARO_HOGAR AND RVL_NMRO_ITEM = :SOLICITUD AND RVL_VLOR > 0
- Mensaje: Error en consulta del amparo..'||SQLERRM | Error al consultar el Valor Asegurado  
- Tablas: AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Amparo de hogar (APR_TRFCION_EXTRNA = 'S') sin filtrar por ramo y valor asegurado anterior.

### RN-NEW-17 (adaptada, integracion, F14)
- Descripción: TASAS.APLICAR: con CDGO_AMPRO y DSCRPCION_AMPRO no nulos llama ACTUALIZAR_TASA(amparo, ramo, sucursal, compañía, tasa, solicitud, clase, póliza, usuario, mensaje); si devuelve mensaje lo muestra como error (sin levantar), si no informa 'El riesgo ha sido reliquidado con la nueva tasa.'. Luego oculta PAGE_3. Si faltan datos informa que el código o la descripción del amparo es nulo. TASAS.CANCELAR cierra la ventana.
- Regla: Reliquidación con nueva tasa (F14): el amparo y su descripción/código son obligatorios; si faltan se rechaza con 'El código o descripcion del amparo es nulo.'. Si vienen, se ejecuta ACTUALIZAR_TASA y se devuelve 'El riesgo ha sido reliquidado con la nueva tasa.' o el mensaje de error devuelto.
- Mensaje: El riesgo ha sido reliquidado con la nueva tasa. | El código o descripcion del amparo es nulo. Favor ingrese los datos 
- Tablas: -
- Origen: WHEN-BUTTON-PRESSED (TASAS.APLICAR) (fmt:L1438-L1457; fmt:L1468-L1473; doc:L1405-L1458)
- Nota del clasificador: Nace de botones APLICAR/CANCELAR; el cierre de la ventana se descarta.

### RN-NEW-25 (adaptada, precondicion, F3)
- Descripción: Ingreso (01) solo desde el módulo '2' (Operación). Si existe retiro previo (:REN_FCHA_NVDAD no nulo): en la misma póliza y mismo período (MMYYYY de PERIODO_RETIRO = GLOBAL.PERIODO) se rechaza con error que levanta; en otro caso se pregunta si desea continuar. Con 'Sí' (o sin retiro previo) ejecuta PRC_VALIDA_FECHA e INGRESO_SEGURO.
- Regla: Ingreso solo desde módulo '2'. Si hay retiro previo en la misma póliza y período se rechaza ('Esta ingresando de nuevo una solicitud ya retirada...'); si es otro período se exige el parámetro p_confirma_reingreso_retirada = 'S'; si no, se rechaza.
- Mensaje: El ingreso al seguro debe hacerse desde el módulo de Operación. | Esta ingresando de nuevo una solicitud ya retirada. Borre la novedad de retiro y proceda a ingresarla al seguro | Está intentando ingresar una solicitud ya retirada. Desea Continuar ?
- Tablas: -
- Origen: HACER_COMMIT (fmt:L11121-L11540)
- Nota del clasificador: La pregunta Sí/No pasa a parámetro de confirmación.

### RN-NEW-26 (directa, precondicion, F4)
- Descripción: Retiro (02) solo desde módulo '2'. Ejecuta RETIRO_SEGURO y después cuenta si la solicitud quedó en RSGOS_VGNTES sin amparo básico '01' en RSGOS_VGNTES_AMPRO (Mantis 66956, GGM 29/08/2018); si es así ejecuta VALIDA_RETIRO para borrar los vigentes. La validación PERTENECE_SEGUNDA_FECHA está comentada. Cualquier excepción se muestra con SQLERRM y levanta.
- Regla: :PARAMETER.P_CODIGO_MODULO = '2'; SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD AND NOT EXISTS (SELECT * FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_ITEM = RVI_NMRO_ITEM AND RVA_CDGO_AMPRO = '01') > 0
- Mensaje: El retiro del seguro debe hacerse desde el módulo de Operación.
- Tablas: RSGOS_VGNTES, RSGOS_VGNTES_AMPRO
- Origen: HACER_COMMIT (fmt:L11121-L11540; doc:L701-L719)
- Nota del clasificador: Retiro solo desde módulo '2'; si queda la solicitud sin amparo básico '01' se borran vigentes (R-G1-101). PERTENECE_SEGUNDA_FECHA comentada.

### RN-NEW-29 (directa, precondicion, F7)
- Descripción: Reingreso (05): con amparo '13' exige que haya estado asegurado (existe retiro '02' del amparo 13 en RSGOS_RCBOS_NVDAD). Luego Reingreso_Menor_Doce_Meses devuelve 1 si (SYSDATE - MAX(REN_FCHA_MDFCCION) del retiro '02' del amparo) < 365 días; si no, error. Si la solicitud existe en RETIROS_SEGURO_COBERTURA (retiro automático por límite de cobertura, SPPC 23/09/2021) no se puede reingresar.
- Regla: VALIDA_ESTUVO_ASEGURADA = 0 AND :AMP.APR_CDGO_AMPRO = '13' | Reingreso_Menor_Doce_Meses(:AMP.APR_CDGO_AMPRO) <> 1 | SELECT 'S' FROM RETIROS_SEGURO_COBERTURA WHERE SOLICITUD = :SOLICITUD encontrado
- Mensaje: La solicitud no estuvo asegurada por este amparo. | El Reingreso No Puede Ser Después de más de Un Año del Retiro. | No se puede realizar el reingreso al seguro, la solicitud fue retirada automáticamente por cumplir límite de cobertura
- Tablas: RSGOS_RCBOS_NVDAD, RETIROS_SEGURO_COBERTURA
- Origen: HACER_COMMIT | VALIDA_ESTUVO_ASEGURADA | REINGRESO_MENOR_DOCE_MESES (fmt:L11121-L11540; fmt:L13936-L13959; fmt:L13666-L13688)
- Nota del clasificador: Reingreso: amparo 13 debe haber estado asegurado, menos de 365 días desde el retiro, y no retirado por límite de cobertura.

### RN-NEW-30 (directa, integracion, F7)
- Descripción: Si pasa las validaciones llama PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(amparo, solicitud, póliza, clase, ramo, compañía, sucursal, destino, ciudad, NOVEDAD_REINGRESO, módulo, usuario, período), luego PRC_GRABA_NOVEDAD(05), COMMIT y 'Reingreso al seguro realizado.'. Antes muestra un mensaje de depuración 'ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO' como error sin levantar. Excepciones: SQLERRM (llamada) o 'Error grabando la novedad.  '||sqlerrm.
- Regla: PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(...); PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_REINGRESO); COMMIT
- Mensaje: ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO | Reingreso al seguro realizado. | Error grabando la novedad.  
- Tablas: PD_NOVEDADES_SEGURO
- Origen: HACER_COMMIT (fmt:L11121-L11540; doc:L764-L789)
- Nota del clasificador: Integración PRC_REINGRESO_SEGURO y PRC_GRABA_NOVEDAD(05). El mensaje de depuración 'ENTRA INVOKE...' se omite (H-01/H-02).

### RN-NEW-31 (directa, precondicion, F5)
- Descripción: Modificación de datos (03): exige RAV.RVL_VLOR != 0 (solicitud asegurada) y módulo '2'. Copia a DRC2 la ciudad, nombre, dirección, estrato y área de SES y abre la ventana de modificación.
- Regla: :RAV.RVL_VLOR != 0 AND :PARAMETER.P_CODIGO_MODULO = '2'
- Mensaje: La solicitud no se encuentra asegurada. No puede hacer modifcación de datos del seguro.
- Tablas: -
- Origen: HACER_COMMIT (fmt:L11121-L11540; doc:L915-L921)
- Nota del clasificador: Modificación de datos exige solicitud asegurada (RVL_VLOR != 0) y módulo '2'.

### RN-NEW-36 (directa, precondicion, F3)
- Descripción: INGRESO_SEGURO solo procesa si FECHA_NVDAD >= SYSDATE - 12 meses y el amparo no es '02' ni '03'; si la fecha es más antigua no entra al bloque y termina con 'No se puede ingresar este amparo.'. Primero llama VALIDAR_SEGURO si el concepto del primer registro no es '02'. La fecha de la novedad se guarda con la hora actual: TRUNC(FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE)) (MABO 01/2019).
- Regla: :FECHA_NVDAD >= ADD_MONTHS(SYSDATE,-12) AND :AMP.APR_CDGO_AMPRO NOT IN ('02','03')
- Mensaje: No se puede ingresar este amparo.
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700; doc:L2422-L2493)
- Nota del clasificador: Ingreso: fecha >= SYSDATE - 12 meses, amparo distinto de 02 y 03; la fecha se guarda con la hora actual.

### RN-NEW-37 (directa, precondicion, F3)
- Descripción: En el ingreso, el registro de concepto '02' con NUEVO_VALOR = 0 se omite (no genera novedad). Para amparos distintos de '01' con RVL_VLOR != 0 (ya asegurado en el concepto) se fuerza RECHAZO := 21 antes de validar.
- Regla: :RVL_CNCPTO_VLOR = '02' AND :NUEVO_VALOR = 0 -> NULL | :AMP.APR_CDGO_AMPRO != '01' AND :RVL_VLOR != 0 -> rechazo := 21
- Mensaje: -
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809)
- Nota del clasificador: Omite concepto '02' con valor 0; fuerza rechazo 21 para amparos distintos de '01' ya asegurados.

### RN-NEW-43 (directa, auditoria, F3)
- Descripción: Con ENTRO = 0 después de PRC_NOVEDADES llama insertar_auditoria('RSGOS_VGNTES_NVDDES', fecha, amparo, ramo, solicitud, póliza, GLOBAL.NOVEDAD_INGRESO, ..., 'RIVN_VLOR_DFRNCIA', RVL_VLOR, NUEVO_VALOR, módulo, usuario, SYSDATE, 'Pasa el límite permitido', MENSAJE). Solo ocurre en la rama donde hubo rechazo no bloqueante.
- Regla: ENTRO = 0 AND (rama con RECHAZO tipo distinto de 'E')
- Mensaje: -
- Tablas: RSGOS_VGNTES_NVDDES
- Origen: INGRESO_SEGURO (fmt:L4073-L4809)
- Nota del clasificador: H: la auditoría registra el tipo de novedad de ingreso; solo en la rama con rechazo no bloqueante.

### RN-NEW-47 (directa, persistencia, F3)
- Descripción: Registra la novedad ejecutando PRC_GRABA_NOVEDAD(GLOBAL.NOVEDAD_INGRESO) y, para el amparo '01', si no existe fila en DATOS_CONTRATOS para la solicitud, crea los datos del contrato por cada concepto de RSGOS_VGNTES_AVLOR del amparo '01' con PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO (hace COMMIT por concepto). Informa 'La solicitud fue ingresada con exito' (amparo 13) o 'Amparo ingresado al Seguro.' al procesar el concepto '01'. Cualquier error: 'Error grabando la novedad.  '||sqlerrm.
- Regla: PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_INGRESO); :AMP.APR_CDGO_AMPRO = '01' AND (SELECT COUNT(8) FROM DATOS_CONTRATOS WHERE SOLICITUD = :SOLICITUD) = 0 -> PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO(...)
- Mensaje: La solicitud fue ingresada con exito | Amparo ingresado al Seguro. | ERROR INSERTANDO LOS DATOS DEL CONTRATO..
- Tablas: DATOS_CONTRATOS, PD_NOVEDADES_SEGURO
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: PRC_GRABA_NOVEDAD y creación de DATOS_CONTRATOS por concepto con CREAR_DATOS_CONTRATO.

### RN-NEW-53 (adaptada, estado, F4)
- Descripción: RETIRO_SEGURO: si la novedad es sobre un amparo con novedad jurídica (NOVEDAD_JURIDICO_AMPARO = 1, solicitud siniestrada) pregunta 'La solicitud se encuentra siniestrada.  Desea Rechazar la novedad ? ' y si responde Sí sale sin hacer nada. Guarda GLOBAL.SOLICITUD := :SOLICITUD.
- Regla: Si NOVEDAD_JURIDICO_AMPARO = 1 (siniestrada) se exige el parámetro p_continua_siniestrada = 'S'; si no viene, el retiro se rechaza con 'La solicitud se encuentra siniestrada.'
- Mensaje: La solicitud se encuentra siniestrada.  Desea Rechazar la novedad ? 
- Tablas: -
- Origen: RETIRO_SEGURO (fmt:L12164-L12738; doc:L701-L719)
- Nota del clasificador: La pregunta 'Desea Rechazar la novedad?' pasa a parámetro.

### RN-NEW-55 (directa, precondicion, F4)
- Descripción: Retiro de un amparo que no es el básico: para los amparos '02','03','04' no se puede retirar si el riesgo tiene vigente el amparo '05' (Daños y Faltantes); se debe retirar primero ese. Además, si el primer registro RAV tiene RVL_VLOR = 0 y el amparo no es '01' ni '11', informa que no está asegurado.
- Regla: :AMP.APR_CDGO_AMPRO IN ('02','03','04') AND EXISTE RSGOS_VGNTES_AMPRO RVA_CDGO_AMPRO = '05' | :RAV.RVL_VLOR = 0 AND :AMP.APR_CDGO_AMPRO not in ('01','11')
- Mensaje: No se puede retirar el amparo porque tiene amparo de Daños y Faltantes. Debe ser retirado primero Daños. | El amparo no se encuentra asegurado.
- Tablas: RSGOS_VGNTES_AMPRO
- Origen: RETIRO_SEGURO (fmt:L12164-L12738)
- Nota del clasificador: No se retiran 02, 03 y 04 con amparo '05' vigente; amparo no asegurado se informa.

### RN-NEW-56 (directa, estado, F4)
- Descripción: Cierre del retiro: si ya no queda ninguna fila en RSGOS_VGNTES para la solicitud (retiro total) llama SUSPENSION(ramo, solicitud, amparo) para suspender el siniestro (Mantis 75820, GGM 16/08/2019). Con amparo '01' registra PRC_GRABA_NOVEDAD(02), COMMIT y 'Retiro del Seguro Realizado.'. Para un amparo adicional: si quedan riesgos y el amparo es '01' error 'Se presento error en el retiro del seguro. RSGOS_VGNTES ' (Mantis 3535); si no, PRC_GRABA_NOVEDAD(02) + 'Retiro del Amparo Realizado.'. En el retiro total del adicional hace COMMIT y 'Retiro del Seguro Realizado.' sin PRC_GRABA_NOVEDAD.
- Regla: SELECT COUNT(8) FROM rsgos_vgntes R WHERE R.RVI_NMRO_ITEM = :SOLICITUD = 0 -> SUSPENSION(:PARAMETER.P_CODIGO_RAMO,:SOLICITUD,:AMP.APR_CDGO_AMPRO)
- Mensaje: Retiro del Seguro Realizado. | Retiro del Amparo Realizado. | Se presento error en el retiro del seguro. RSGOS_VGNTES  | Error grabando la novedad.  
- Tablas: RSGOS_VGNTES, PD_NOVEDADES_SEGURO
- Origen: RETIRO_SEGURO (fmt:L12164-L12738)
- Nota del clasificador: Cierre del retiro con SUSPENSION y PRC_GRABA_NOVEDAD(02). H: el retiro total del adicional no llama PRC_GRABA_NOVEDAD.

### RN-NEW-60 (directa, precondicion, F12)
- Descripción: RETIRO_SEGURO_CUOTA solo actúa con amparo '01' (con otro amparo solo navega). Recorre todos los amparos del ramo pero únicamente el concepto '02' (cuota de administración) de RSGOS_VGNTES_AVLOR. Si hay novedad jurídica muestra 'La solicitud se encuentra siniestrada.' como error sin levantar (usa la variable AMPARO aún sin asignar). Fuerza GLOBAL.NOVEDAD_RETIRO := '04' antes de PRC_NOVEDADES (MABO), es decir, el retiro de cuota se ejecuta como aumento a 0; el global se restablece a '02' al final de HACER_COMMIT.
- Regla: :AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :GLOBAL.NOVEDAD_RETIRO, ...)
- Mensaje: La solicitud se encuentra siniestrada. | No se puede realizar el retiro al seguro. '||DESCRIPCION||' Desea Continuar ?
- Tablas: AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR, RCHZOS_NVDDES
- Origen: RETIRO_SEGURO_CUOTA (fmt:L11586-L11929; doc:L922-L928)
- Nota del clasificador: Retiro de cuota (F12). H: fuerza GLOBAL.NOVEDAD_RETIRO = '04'; usa AMPARO sin asignar en el mensaje de siniestro.

### RN-NEW-61 (directa, persistencia, F12)
- Descripción: En el retiro de cuota, tras PRC_NOVEDADES borra y reinserta el rastro en NVDDES_CTA (borra tipo '01' de la fecha; inserta con tipo GLOBAL.NOVEDAD_RETIRO = '04'). Si hay DUP_VAL_ON_INDEX actualiza buscando tipo GLOBAL.NOVEDAD_INGRESO, que no coincide con el insertado. Al final PRC_GRABA_NOVEDAD('15'), COMMIT y 'Retiro del Seguro Realizado.'.
- Regla: DELETE NVDDES_CTA WHERE NVC_TPO_NVDAD = '01' AND NVC_FCHA_NVDAD = :FECHA_NVDAD; INSERT INTO NVDDES_CTA (...) VALUES (..., :GLOBAL.NOVEDAD_RETIRO, :FECHA_NVDAD, CERTIFICADO, :PARAMETER.P_CODIGO_USUARIO, SYSDATE)
- Mensaje: Error guardando rastro del retiro de la cuota de administración. | Retiro del Seguro Realizado.
- Tablas: NVDDES_CTA
- Origen: RETIRO_SEGURO_CUOTA (fmt:L11586-L11929; doc:L922-L928)
- Nota del clasificador: H: en DUP_VAL_ON_INDEX busca tipo de ingreso, no el insertado ('04'); decisión pendiente de la persona.

### RN-NEW-63 (directa, persistencia, F5)
- Descripción: CAMBIO_DIRECCION: fecha = TRUNC(FECHA_NVDAD) + hora actual; llama INMUEBLE(solicitud, fecha, ciudad, dirección, teléfono, estrato, mensaje, usuario, amparo, ramo, póliza, clase, NOVEDAD_MODIFICACION, 0, área) del DRC2. Sin mensaje: PRC_GRABA_NOVEDAD(03), COMMIT e informa 'La modificación de datos ha sido realizada.'. Con mensaje: error que levanta.
- Regla: INMUEBLE(:SOLICITUD,FECHA,:DRC2.DIV_POLITICA,:DRC2.DIRECCION,:DRC2.TELEFONO,:DRC2.ESTRATO,MENSAJE,...,:GLOBAL.NOVEDAD_MODIFICACION,0,:DRC2.DI_AREA); MENSAJE IS NULL -> PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_MODIFICACION); COMMIT
- Mensaje: La modificación de datos ha sido realizada. | Se presento un error en cambio de dirección | Error grabando la novedad.  
- Tablas: PD_NOVEDADES_SEGURO
- Origen: CAMBIO_DIRECCION (fmt:L8852-L8880; doc:L915-L921)
- Nota del clasificador: CAMBIO_DIRECCION: INMUEBLE y PRC_GRABA_NOVEDAD(03).

### RN-NEW-67 (directa, persistencia, F6)
- Descripción: En módulo '3' tras validar el siniestro: FECHA = primer día del GLOBAL.PERIODO; UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - RVL_VLOR + NUEVO_VALOR por fecha, ramo y siniestro; si no actualiza filas inserta en AJSTES_SNSTROS (ajustador = usuario, honorarios 0, valor = NUEVO_VALOR - RVL_VLOR). Cualquier error se reporta como falta de permiso para aumentos desde indemnizaciones.
- Regla: UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - :RVL_VLOR + :NUEVO_VALOR WHERE AJS_FCHA_AJSTE = FECHA AND AJS_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND AJS_NMRO_SNSTRO = SINIESTRO; SQL%NOTFOUND -> INSERT INTO AJSTES_SNSTROS (AJS_FCHA_AJSTE, AJS_CDGO_AJSTDOR, AJS_RAM_CDGO, AJS_NMRO_SNSTRO, AJS_VLOR_AJSTE, AJS_VLOR_HNRRIOS, AJS_USRIO, AJS_FCHA_MDFCCION)
- Mensaje: El usuario no tiene permiso para realizar aumentos desde indemnizaciones.
- Tablas: AJSTES_SNSTROS
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: Ajuste de siniestro en AJSTES_SNSTROS (módulo '3'). El mensaje de permiso oculta cualquier error.

### RN-NEW-71 (directa, persistencia, F9)
- Descripción: Al final llama INMUEBLE(solicitud, fecha con hora, ciudad, dirección, teléfono, estrato, mensaje, usuario, amparo, ramo, póliza, clase, NOVEDAD_CAMBIO, ASEGURADO, área) con los datos de DRC y, sin mensaje, PRC_GRABA_NOVEDAD(07) + COMMIT, 'Cambio de Inmueble Realizado.' y cierra PAGE_2 (DRC.APLICAR cierra PAGE_3). Con mensaje: error que levanta. Cierra con NEXT_ITEM y limpia GLOBAL.DIRECCION.
- Regla: INMUEBLE(:SOLICITUD,FECHA_NOVEDAD,:DRC.DIV_PLTCA_INMBLE,:DRC.DIRECCION,:DRC.TELEFONO,:DRC.ESTRATO_INMBLE,MENSAJE,...,:GLOBAL.NOVEDAD_CAMBIO,ASEGURADO,:DRC.DI_AREA); MENSAJE IS NULL -> PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CAMBIO); COMMIT
- Mensaje: Cambio de Inmueble Realizado. | Error grabando la novedad.  
- Tablas: PD_NOVEDADES_SEGURO
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: INMUEBLE con novedad 07 y PRC_GRABA_NOVEDAD(07).

### RN-NEW-83 (directa, calculo, F8)
- Descripción: COBRO (cobra primas desde el retiro hasta el mes anterior al siguiente cobro) solo actúa si TIPO_TASA no está en ('M','U'). En CESION_CONTRATO se llama con TIPO_TASA, TASA, VALOR_ASEGURADO, INCLUYE_IVA y PORC_DESCUENTO sin asignar (BUSCAR_TASA está comentado por el correo 28269283 del 20/09/2006: la cesión toma tasas de la nueva póliza), por lo que NULL NOT IN ('M','U') no es verdadero y COBRO no hace nada en la práctica. Si actuara, registra tipos '13' y '14' en RSGOS_VGNTES_NVDDES y suma en CRTFCDOS.
- Regla: TIPO_TASA NOT IN ('M','U') (parámetros sin inicializar en la llamada de CESION_CONTRATO)
- Mensaje: ERROR EN LA BUSQUEDA DEL IVA | ERROR INSERTANDO COBRO PARA EL TIPO DE TASA. | ERROR EN LA ACTUALIZACION DE CERTIFICADOS | ERROR INSERTANDO COBRO SIGUIENTE PARA EL TIPO DE TASA.
- Tablas: RSGOS_VGNTES_NVDDES, CRTFCDOS, PRMTROS, RSGOS_RCBOS_NVDAD
- Origen: COBRO (fmt:L10262-L10734; doc:L790-L856)
- Nota del clasificador: H: en la cesión los parámetros llegan sin asignar y COBRO no hace nada en la práctica; la persona decide si se replica, se corrige o se omite. Confianza media.

### RN-NEW-86 (directa, persistencia, F8)
- Descripción: Cierre de la cesión: actualiza SLCTDES_ESTDIOS.SES_NMRO_PLZA a la nueva póliza (Estcore-4126 / ESTCORE-9216, 15/10/2021); si no encuentra fila por SES_NMRO la busca por ARRNDTRIOS.ARR_SES_NMRO. Luego PRC_GRABA_NOVEDAD(06), COMMIT e informa 'Cesión de Contrato Realizada.'.
- Regla: UPDATE SLCTDES_ESTDIOS SET SES_NMRO_PLZA = POLIZA WHERE SES_NMRO = :SOLICITUD; SQL%NOTFOUND -> ... WHERE SES_NMRO = (SELECT ARR_SES_NMRO FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = :SOLICITUD); PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CESION)
- Mensaje: Cesión de Contrato Realizada. | Error en la actualización de la póliza. | Error grabando la novedad.  
- Tablas: SLCTDES_ESTDIOS, ARRNDTRIOS, PD_NOVEDADES_SEGURO
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Cierre de la cesión: actualiza la póliza de la solicitud y PRC_GRABA_NOVEDAD(06).

### RN-NEW-88 (directa, integracion, F10)
- Descripción: DEVOLUCION_PRIMAS (si VALIDAR_DEVOLUCION = 'S'): la razón de la devolución (:RAZON) es obligatoria; llama PKG_OPERACION.PRC_DEV_PRIMAS(solicitud, póliza, sucursal, compañía, FECHA_NVDAD, clase, ramo, valor, mensaje, usuario, NOVEDAD_DEVOLUCION, amparo, módulo, razón, APR_TRFCION_EXTRNA). Con mensaje: error que levanta; sin mensaje: PRC_GRABA_NOVEDAD(09), COMMIT y 'Devolución de Primas Realizada.' (con tipo 'E', raise FALSE). Comentario: positivo descuenta de la póliza y negativo reintegra.
- Regla: :RAZON IS NULL | PKG_OPERACION.PRC_DEV_PRIMAS(...) MENSAJE IS NOT NULL
- Mensaje: No ha incluido la razón por la cual hace la devolución de la prima | Devolución de Primas Realizada. | No se pudo realizar la devolución de primas. 
- Tablas: PD_NOVEDADES_SEGURO
- Origen: DEVOLUCION_PRIMAS (fmt:L7167-L7205; doc:L884-L900)
- Nota del clasificador: Razón obligatoria, PKG_OPERACION.PRC_DEV_PRIMAS y PRC_GRABA_NOVEDAD(09).

### RN-NEW-89 (directa, integracion, F11)
- Descripción: DEVOLUCION_PRIMAS_POLIZA (si VALIDAR_DEVOLUCION(:DEVOLUCION_POL) = 'S'): exige :RAZON_POL; calcula FECHA con TRAER_FECHA y llama PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(póliza, sucursal, compañía, fecha, clase, ramo, valor, mensaje, usuario, NOVEDAD_DEVOLUCION, '01', módulo, razón). Con mensaje: error que levanta; sin mensaje: PRC_GRABA_NOVEDAD(10), COMMIT y 'Devolución de Primas Realizada.'.
- Regla: :RAZON_POL IS NULL | MENSAJE IS NOT NULL tras PRC_DEV_PRIMAS_POLIZA
- Mensaje: No ha incluido la razón por la cual hace la devolución de la prima | Devolución de Primas Realizada. | No se pudo realizar la devolución de primas. Consulte al administrador del sistema. 
- Tablas: PD_NOVEDADES_SEGURO
- Origen: DEVOLUCION_PRIMAS_POLIZA (fmt:L11545-L11581; doc:L901-L914)
- Nota del clasificador: Razón obligatoria, PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA y PRC_GRABA_NOVEDAD(10). Concepto '01' embebido.

### RN-NEW-91 (directa, persistencia, F17,F13)
- Descripción: Commit implícito del bloque DIR (tabla base DIRECCIONES filtrada por DI_TPO_DRCCION = 'R'; permiso INSERT = Sí): inserta una dirección de riesgo con los campos del bloque.
- Regla: INSERT INTO DIRECCIONES (DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_USRIO, DI_SOLICITUD, DI_TPO_DRCCION, DI_FCHA_MDFCCION, DI_EXTNSION)
- Mensaje: -
- Tablas: DIRECCIONES
- Origen: Commit implicito del bloque DIR (doc:L1021; fmt:L1881-L1911)
- Nota del clasificador: Inserción de la dirección de riesgo (DIRECCIONES tipo 'R').

### RN-NEW-93 (directa, precondicion, F13,F17)
- Descripción: DIR.SALIR_DIR: con dirección y ciudad no nulas ejecuta PRC_GRABA_NOVEDAD(17), COMMIT e informa 'El ingreso de la dirección fue realizada.' (con tipo 'E', raise FALSE); un error es 'Error grabando la novedad.  '||sqlerrm. Cierra PAGE_8 y vuelve a SLC. Si falta dirección o ciudad regresa a DIR.DI_DIVPOL_CODIGO y muestra error que levanta (el trigger no cierra la ventana).
- Regla: :DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL
- Mensaje: El ingreso de la dirección fue realizada. | Debe digitar la dirección del riesgo. | Error grabando la novedad.  
- Tablas: PD_NOVEDADES_SEGURO
- Origen: WHEN-BUTTON-PRESSED (DIR.SALIR_DIR) (fmt:L2178-L2195; doc:L929-L959)
- Nota del clasificador: Dirección y ciudad obligatorias; luego PRC_GRABA_NOVEDAD(17).

## Código fuente de la forma citado por las reglas

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L7210-L7662 | AUMENTO_SEGURO
PROCEDURE AUMENTO_SEGURO IS

  RECHAZO          VARCHAR2(3);
  TIPO             VARCHAR2(2);
  DESCRIPCION      VARCHAR2(1000);
  MENSAJE          VARCHAR2(2000) := NULL;
  CERTIFICADO      NUMBER(10);
  N                NUMBER;
  ENTRO            NUMBER;
  SINIESTRO        NUMBER(10);
  FECHA            DATE;
  ESTADO           VARCHAR2(2);
  ESTADO_SINIESTRO VARCHAR2(2);
  FECHA_NOVEDAD    DATE;
  V_AUMENTO		 	   VARCHAR2(1):= 'N';
  MENSAJE_INF			 VARCHAR2(500);
  ASEGURADO_HOGAR  NUMBER;
  V_ASEGURADO			 NUMBER:=0;
  V_RLZO_AMNTO_CP  VARCHAR2(5);

BEGIN
	--BREAK;
  FECHA_NOVEDAD := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
  --FECHA_NOVEDAD := TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD/MM/YYYY')||'02:02:02','DD/MM/YYYY HH:MI:SS');

  IF :NUEVO_VALOR = 0 AND :RVL_CNCPTO_VLOR != '02' THEN
    MOSTRAR_MENSAJE('El Valor Asegurado no puede ser cero.', 'E', TRUE);
  ELSE
    ENTRO := 0;
    GO_BLOCK('RAV');
    GO_RECORD('1');
    SYNCHRONIZE;
  
    LOOP
     -- LLEVA EL CONTROL SI SE REALIZO CAMBIOS DE VALOR ASEGURADO PARA PERMITIR GRABAR LA NOVEDAD. SPPC. 28/05/2012.
      IF :RVL_VLOR != :NUEVO_VALOR THEN
      	V_AUMENTO := 'S';
      END IF;
--MOSTRAR_MENSAJE('ANTES DE VALIDA  MANUAL','E',FALSE);
      PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                    :GLOBAL.NOVEDAD_AUMENTO,
                    :SOLICITUD,
                    :SES.SES_NMRO_PLZA,
                    :PARAMETER.P_CODIGO_CLASE,
                    :PARAMETER.P_CODIGO_RAMO,
                    :AMP.APR_CDGO_AMPRO,
                    FECHA_NOVEDAD,
                    CERTIFICADO,
                    :RVL_CNCPTO_VLOR,
                    :NUEVO_VALOR,
                    :PARAMETER.P_CODIGO_COMPAÑIA,
                    :PARAMETER.P_CODIGO_SUCURSAL,
                    :AMP.APR_TPO_AMPRO,
                    RECHAZO,
                    MENSAJE,
                    :PARAMETER.P_CODIGO_MODULO,
                    :PARAMETER.P_CODIGO_USUARIO,
                    MENSAJE_INF,
                    V_ASEGURADO,
                    'N',
                    :SES_DSTNO_INMBLE,
                    :DIV_PLTCA,'S',null,null);
      IF :FECHA_NVDAD < :SES_FCHA_INGRSO THEN
        RECHAZO := 5;
      END IF;
      IF RECHAZO IS NOT NULL THEN
        BEGIN
          SELECT RCN_TPO_CDGO, RCN_DSCRPCION
            INTO TIPO, DESCRIPCION
            FROM RCHZOS_NVDDES
           WHERE RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                 RCN_CDGO = RECHAZO;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
        END;
        IF TIPO = 'E' THEN
          MOSTRAR_MENSAJE('No se puede realizar el Aumento de Valor Asegurado. ' || DESCRIPCION,'E',FALSE);
          return;
        ELSE
          SET_ALERT_PROPERTY('MSG_PREGUNTA',
                             ALERT_MESSAGE_TEXT,
                             'No se puede realizar el Aumento de Valor Asegurado. ' ||
                             DESCRIPCION || ' Desea Continuar ?');
          N := SHOW_ALERT('MSG_PREGUNTA');
          IF N = ALERT_BUTTON2 THEN
            MENSAJE := 'NO DESEA CONTINUAR';
            EXIT;
          END IF;
        END IF;
        MENSAJE := 'NO';
        SET_ALERT_PROPERTY('MSG_PREGUNTA',
                           ALERT_MESSAGE_TEXT,
                           'Desea Rechazar la novedad ? ');
        N := SHOW_ALERT('MSG_PREGUNTA');
        IF N = ALERT_BUTTON1 THEN
          MENSAJE := NULL;
          --mostrar_mensaje('antes de buscar_certi','e',false);
          BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                             :PARAMETER.P_CODIGO_CLASE,
                             :PARAMETER.P_CODIGO_RAMO,
                             CERTIFICADO);
          --mostrar_mensaje('despues de buscar certi','e',false);
          IF CERTIFICADO IS NULL THEN
            MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
            MENSAJE := 'ERROR';
            EXIT;
          END IF;
          INSERTA_RECHAZO(CERTIFICADO,
                          :SES.SES_NMRO_PLZA,
                          :PARAMETER.P_CODIGO_CLASE,
                          :PARAMETER.P_CODIGO_RAMO,
                          RECHAZO,
                          0,
                          '0',
                          :SOLICITUD,
                          :PARAMETER.P_CODIGO_USUARIO,
                          MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MENSAJE := 'ERROR';
            MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
            EXIT;
          ELSE
            MENSAJE := 'RECHAZO';
          END IF;
          EXIT;
        ELSE
          IF TIPO != 'E' THEN
            MENSAJE := NULL;
            --mostrar_mensaje('antes de novedades','e',false);
            PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                      :SES.SES_NMRO_PLZA,
                      :PARAMETER.P_CODIGO_CLASE,
                      :PARAMETER.P_CODIGO_RAMO,
                      :PARAMETER.P_CODIGO_SUCURSAL,
                      :PARAMETER.P_CODIGO_COMPAÑIA,
                      FECHA_NOVEDAD,
                      :AMP.APR_CDGO_AMPRO,
                      :RVL_CNCPTO_VLOR,
                      :RVL_VLOR,
                      CERTIFICADO,
                      :NUEVO_VALOR,
                      :GLOBAL.NOVEDAD_AUMENTO,
                      ENTRO,
                      :PARAMETER.P_CODIGO_MODULO,
                      MENSAJE,
                      :PARAMETER.P_CODIGO_USUARIO,
                      'NO',
                      'SI',
                      :GLOBAL.PERIODO,
                      NULL,
                      NULL,
                      'N');
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  -- Proyecto GD527 - Clausula Penal
  -- Historia de Usuario GD527-263 - AUMENTOS SAI
  -- %author Ing. Darwin Serrano - dserrano@asesoftware.com
  --
  -- Fecha      - Autor                       - Rev.  - Cambios
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- 10/02/2023 - Darwin Serrano (Asesoftware) - 1.0   - Se inlcuye logica para aumentar el valor del amparo de clausula penal automaticamente cuando la novedad sea AUMENTO DE VALOR ASEGURADO
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
                
                      
               IF :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '01' THEN
                	PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(:SOLICITUD,
																			                      :SES.SES_NMRO_PLZA,
																			                      :PARAMETER.P_CODIGO_CLASE,
																			                      :PARAMETER.P_CODIGO_RAMO,
																			                      :PARAMETER.P_CODIGO_SUCURSAL,
																			                      :PARAMETER.P_CODIGO_COMPAÑIA,
																			                      FECHA_NOVEDAD,
																			                      :AMP.APR_CDGO_AMPRO,
																			                      :RVL_CNCPTO_VLOR,
																			                      :RVL_VLOR,
																			                      CERTIFICADO,
																			                      :NUEVO_VALOR,
																			                      :GLOBAL.NOVEDAD_AUMENTO,
																			                      ENTRO,
																			                      :PARAMETER.P_CODIGO_MODULO,
																			                      MENSAJE,
																			                      :PARAMETER.P_CODIGO_USUARIO,
																			                      'NO',
																			                      'SI',
																			                      :GLOBAL.PERIODO,
																			                      NULL,
																			                      NULL,
																			                      'N',
												                                    V_RLZO_AMNTO_CP);  
              END IF;  
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
  
              IF MENSAJE LIKE '%restringido%' THEN
              	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
              END IF;
                      
            --mostrar_mensaje('despues de novedades','e',false);
            IF ENTRO = 0 THEN
              insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                 to_char(sysdate),
                                 :AMP.APR_CDGO_AMPRO,
                                 :PARAMETER.P_CODIGO_RAMO,
                                 TO_CHAR(:SOLICITUD),
                                 TO_CHAR(:SES.SES_NMRO_PLZA),
                                 :GLOBAL.NOVEDAD_INGRESO,
                                 NULL,
                                 NULL,
                                 NULL,
                                 NULL,
                                 'RIVN_VLOR_DFRNCIA',
                                 TO_CHAR(:RVL_VLOR),
                                 TO_CHAR(:NUEVO_VALOR),
                                 :PARAMETER.P_CODIGO_MODULO,
                                 :PARAMETER.P_CODIGO_USUARIO,
                                 SYSDATE,
                                 'Pasa el límite permitido',
                                 MENSAJE);
            END IF;
            ENTRO   := 1;
            RECHAZO := NULL;
          ELSE
            EXIT;
          END IF;
        END IF;
     ELSE
      IF MENSAJE IS NULL THEN   
        BEGIN
          --mostrar_mensaje('antes de novedades 1','e',false); 
          PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                    :SES.SES_NMRO_PLZA,
                    :PARAMETER.P_CODIGO_CLASE,
                    :PARAMETER.P_CODIGO_RAMO,
                    :PARAMETER.P_CODIGO_SUCURSAL,
                    :PARAMETER.P_CODIGO_COMPAÑIA,
                    FECHA_NOVEDAD,
                    :AMP.APR_CDGO_AMPRO,
                    :RVL_CNCPTO_VLOR,
                    :RVL_VLOR,
                    CERTIFICADO,
                    :NUEVO_VALOR,
                    :GLOBAL.NOVEDAD_AUMENTO,
                    ENTRO,
                    :PARAMETER.P_CODIGO_MODULO,
                    MENSAJE,
                    :PARAMETER.P_CODIGO_USUARIO,
                    'NO',
                    'SI',
                    :GLOBAL.PERIODO,
                    NULL,
                    NULL,
                    'N');
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  -- Proyecto GD527 - Clausula Penal
  -- Historia de Usuario GD527-263 - AUMENTOS SAI
  -- %author Ing. Darwin Serrano - dserrano@asesoftware.com
  --
  -- Fecha      - Autor                       - Rev.  - Cambios
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- 10/02/2023 - Darwin Serrano (Asesoftware) - 1.0   - Se inlcuye logica para aumentar el valor del amparo de clausula penal automaticamente cuando la novedad sea AUMENTO DE VALOR ASEGURADO
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
    
               IF :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '01' THEN
                	PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(:SOLICITUD,
																			                      :SES.SES_NMRO_PLZA,
																			                      :PARAMETER.P_CODIGO_CLASE,
																			                      :PARAMETER.P_CODIGO_RAMO,
																			                      :PARAMETER.P_CODIGO_SUCURSAL,
																			                      :PARAMETER.P_CODIGO_COMPAÑIA,
																			                      FECHA_NOVEDAD,
																			                      :AMP.APR_CDGO_AMPRO,
																			                      :RVL_CNCPTO_VLOR,
																			                      :RVL_VLOR,
																			                      CERTIFICADO,
																			                      :NUEVO_VALOR,
																			                      :GLOBAL.NOVEDAD_AUMENTO,
																			                      ENTRO,
																			                      :PARAMETER.P_CODIGO_MODULO,
																			                      MENSAJE,
																			                      :PARAMETER.P_CODIGO_USUARIO,
																			                      'NO',
																			                      'SI',
																			                      :GLOBAL.PERIODO,
																			                      NULL,
																			                      NULL,
																			                      'N',
												                                    V_RLZO_AMNTO_CP);  
              END IF;                     
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
                     
              IF MENSAJE LIKE '%restringido%' THEN
              	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
              END IF;
                    
          --mostrar_mensaje('depues de novedades 1','e',false);
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
        END;
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
          EXIT;
        ELSE
          IF :PARAMETER.P_CODIGO_MODULO = '3' THEN
            /* INDEMNIZACION */
            PR_CORREGIR_LIQUIDACION(:SOLICITUD,
                                    :PARAMETER.P_CODIGO_RAMO,
                                    :SES.SES_NMRO_PLZA,
                                    :PARAMETER.P_CODIGO_CLASE,
                                    :AMP.APR_CDGO_AMPRO,
                                    :RVL_CNCPTO_VLOR,
                                    :NUEVO_VALOR,
                                    FECHA_NOVEDAD,
                                    :PARAMETER.P_CODIGO_USUARIO,
                                    MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
            ELSE
              BEGIN
                SELECT MAX(SNA_NMRO_SNSTRO),
                       SNA_ESTDO_PGO,
                       SNA_ESTDO_SNSTRO
                  INTO SINIESTRO, ESTADO, ESTADO_SINIESTRO
                  FROM AVSOS_SNSTROS
                 WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                       SNA_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                       SNA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                       SNA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                 GROUP BY SNA_NMRO_SNSTRO, SNA_ESTDO_PGO;
                IF SINIESTRO IS NULL THEN
                  MENSAJE := 'No encontro el siniestro asociado a la solicitud';
                  MOSTRAR_MENSAJE('No encontro el siniestro asociado a la solicitud','E',TRUE);
                ELSE
                  IF ESTADO IN ('02', '03') AND ESTADO_SINIESTRO != '03' THEN
                    MENSAJE := 'El siniestro se encuentra objetado o suspendido por lo tanto no se pueden realizar aumentos';
                    MOSTRAR_MENSAJE('El siniestro se encuentra objetado o suspendido por lo tanto no se pueden realizar aumentos','E',TRUE);
                  END IF;
                END IF;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  MENSAJE := 'No encontro el siniestro asociado a la solicitud';
                  MOSTRAR_MENSAJE('No encontro el siniestro asociado a la solicitud','E',TRUE);
                when others then
                  mostrar_mensaje('error en sele snstro ' || sqlerrm,'e',false);
              END;
              FECHA := TO_DATE('01' || :GLOBAL.PERIODO, 'DDMMYYYY');
              BEGIN
                UPDATE AJSTES_SNSTROS
                   SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - :RVL_VLOR +
                                        :NUEVO_VALOR
                 WHERE AJS_FCHA_AJSTE = FECHA AND
                       AJS_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                       AJS_NMRO_SNSTRO = SINIESTRO;
              EXCEPTION
                WHEN OTHERS THEN
                  MENSAJE := 'El usuario no tiene permiso para realizar aumentos desde indemnizaciones.';
                  MOSTRAR_MENSAJE('El usuario no tiene permiso para realizar aumentos desde indemnizaciones.','E',TRUE);
              END;
              IF SQL%NOTFOUND THEN
                BEGIN
                  INSERT INTO AJSTES_SNSTROS
                    (AJS_FCHA_AJSTE,
                     AJS_CDGO_AJSTDOR,
                     AJS_RAM_CDGO,
                     AJS_NMRO_SNSTRO,
                     AJS_VLOR_AJSTE,
                     AJS_VLOR_HNRRIOS,
                     AJS_USRIO,
                     AJS_FCHA_MDFCCION)
                  VALUES
                    (FECHA,
                     :PARAMETER.P_CODIGO_USUARIO,
                     :PARAMETER.P_CODIGO_RAMO,
                     SINIESTRO,
                     :NUEVO_VALOR - :RVL_VLOR,
                     0,
                     :PARAMETER.P_CODIGO_USUARIO,
                     SYSDATE);
                  IF SQL%NOTFOUND THEN
                    MENSAJE := 'El usuario no tiene permiso para realizar aumentos desde indemnizaciones.';
                    MOSTRAR_MENSAJE('El usuario no tiene permiso para realizar aumentos desde indemnizaciones.' ||sqlerrm,'E',TRUE);
                  END IF;
                EXCEPTION
                  WHEN OTHERS THEN
                    MENSAJE := 'El usuario no tiene permiso para realizar aumentos desde indemnizaciones.';
                    MOSTRAR_MENSAJE('El usuario no tiene permiso para realizar aumentos desde indemnizaciones.' ||sqlerrm,'E',TRUE);
                END;
              END IF;
            END IF;
          END IF;
        END IF;
       ELSE 
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
       END IF;
      END IF;
      IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
        EXIT;
      ELSE
        ENTRO   := 1;
        RECHAZO := NULL;
        NEXT_RECORD;
      END IF;
    END LOOP;
    IF MENSAJE IS NULL THEN
    	-- SE INCLUYE ESTA VALIDACION PARA QUE NO PERMITA HACER AUMENTOS DE VALOR ASEGURADO SINO HAN REALIZADO
    	-- CAMBIOS EN LOS VALORES ASEGURADOS. SPPC. 28/05/2012.
    	IF V_AUMENTO = 'S' THEN
    		-- Según pruebas de Hogar los usuarios solicitan el mensaje di hubo aumento de Hogar. GGM. 01/12/2012
    		IF NVL(:ASEGURADO_HOGAR_ANT,0) > 0 THEN
          BEGIN
            SELECT NVL(RVL_VLOR,0)
              INTO ASEGURADO_HOGAR
              FROM RSGOS_VGNTES_AVLOR
             WHERE RVL_CDGO_AMPRO  = :AMPARO_HOGAR
               AND RVL_RAM_CDGO    = :PARAMETER.P_CODIGO_RAMO
               AND RVL_NMRO_ITEM   = :SOLICITUD
               AND RVL_CLSE_PLZA   = :PARAMETER.P_CODIGO_CLASE
               AND RVL_VLOR > 0;
            IF NVL(:ASEGURADO_HOGAR_ANT,0) != NVL(ASEGURADO_HOGAR,0) THEN
              MOSTRAR_MENSAJE('Por aumento en el canon de arrendamiento se efectua aumento en el amparo de Hogar','I',FALSE);
            END IF;       
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              ASEGURADO_HOGAR := 0;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al consultar el Valor Asegurado  ' ||SQLERRM,'E',TRUE);
          END;
    	  END IF;

        BEGIN
          PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_AUMENTO);
          COMMIT;
          MOSTRAR_MENSAJE('Aumento de Valor Asegurado Realizado.', 'I', FALSE);
        EXCEPTION
        	WHEN OTHERS THEN
        	  MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
        END;
    	ELSE
    		ROLLBACK;
    		MOSTRAR_MENSAJE('No se realiza la novedad de Aumento de Valor Asegurado. Porque no se registraron cambios en los valores de los conceptos.', 'I', FALSE);
    	END IF;	
    END IF;
  END IF;
  GO_BLOCK('SLC');
  DO_KEY('NEXT_ITEM');
  GO_BLOCK('SLC');
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L632-L657 | POST-QUERY (AMP)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :APR_TPO_AMPRO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value            /* MOD: Value to be validated              */
     ,:MEAN_TPO_AMPRO    /* MOD: Domain meaning                     */
     ,'TIPO_AMPARO'         );  /* IN : Reference codes domain             */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :MEAN_TPO_AMPRO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

-- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
IF NVL(:AMP.APR_MDFCA_VLRES,'N')  = 'S' THEN
  SET_ITEM_PROPERTY('RVL_VLOR',ENABLED,PROPERTY_TRUE);
ELSE
	SET_ITEM_PROPERTY('RVL_VLOR',ENABLED,PROPERTY_FALSE);
END IF;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L3253-L3290 | WHEN-VALIDATE-ITEM (SLC.SOLICITUD)
DECLARE
	
	EXISTE       NUMBER;
	EXISTE_ASEG  NUMBER;
	
BEGIN	
	:TIENE_CUOTA  := 'N';
	:TIENE_SEGURO := 'N';
  IF :GLOBAL.SOLICITUD <> '0'  THEN
    IF :SLC.SOLICITUD <>  :GLOBAL.SOLICITUD THEN
      :SLC.SOLICITUD :=  :GLOBAL.SOLICITUD; 
    END IF;
  END IF;
  
  -- MANTIS 55289 GGM 13/06/2017 PARA QUE NO PUEDAN INGRESAR LA CUOTA NUEVAMENTE
  SELECT COUNT(8)
    INTO EXISTE_ASEG
    FROM RSGOS_VGNTES
   WHERE RVI_NMRO_ITEM = :SOLICITUD;
     
  IF NVL(EXISTE_ASEG,0) > 0 THEN
    :TIENE_SEGURO := 'S';
  END IF;
  
  SELECT COUNT(8)
    INTO EXISTE
    FROM RSGOS_VGNTES_AVLOR
   WHERE RVL_NMRO_ITEM = :SOLICITUD
     AND RVL_CNCPTO_VLOR = '02'
     AND RVL_VLOR != 0;
     
  IF NVL(EXISTE,0) > 0 THEN
    :TIENE_CUOTA := 'S';
  END IF;

END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L7667-L8820 | DESPLEGAR_DATOS
PROCEDURE desplegar_datos IS

  MENSAJE           VARCHAR2(100);
  EXISTE_SOL_VIG    NUMBER;
  TIPO_DIR          VARCHAR2(1);
  MARCA_EXISTE      VARCHAR2(1):= 'S';
  V_VALOR_ASEGURADO	NUMBER;
  V_PRIMA					  NUMBER;
  V_IDENTIFICACION	PLZAS.POL_PRS_NMRO_IDNTFCCION%TYPE;
  V_VLOR_ASGRADO_CLSULA_PENAL NUMBER; 
  V_MENSAJE           VARCHAR2(100);


BEGIN
 :SES_DRCCION := null;
  DECLARE
    CURSOR VALORES IS
      SELECT RVL_CNCPTO_VLOR, VPR_DSCRPCION, RVL_VLOR
        FROM RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
       WHERE RVL_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
             RVL_NMRO_ITEM = :SOLICITUD AND
             RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
             RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
             RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             RVL_CNCPTO_VLOR = VPR_CDGO
       ORDER BY RVL_CNCPTO_VLOR;
  
    CURSOR CONCEPTOS IS
      SELECT VAR_CNCPTO_VLOR, VPR_DSCRPCION
        FROM VLRES_PRDCTO, VLRES_AMPRO_PRDCTO
       WHERE VAR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VAR_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
             VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VPR_CDGO = VAR_CNCPTO_VLOR AND VPR_VLOR_BASE != VPR_CDGO AND
             VPR_TPO_VLOR = 'S'
       ORDER BY VPR_CDGO;
  
    CURSOR VALORES_ANTERIORES IS
      SELECT RAV_CNCPTO_VLOR, VPR_DSCRPCION, RAV_VLOR
        FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
       WHERE RAV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
             RAV_NMRO_ITEM = :SOLICITUD
            --    AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
             AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
             RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             RAV_CNCPTO_VLOR = VPR_CDGO AND
             RAV_FCHA_MDFCCION =
             (SELECT MAX(RAV_FCHA_MDFCCION)
                FROM RSGOS_RCBOS_AVLOR
               WHERE RAV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                     RAV_NMRO_ITEM = :SOLICITUD
                    --               AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
                     AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                     RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                     RAV_CNCPTO_VLOR = VPR_CDGO)
       ORDER BY RAV_CNCPTO_VLOR;
  
    ENTRO       NUMBER;
    CONCEPTO    VARCHAR2(4);
    VALOR       NUMBER(18, 2);
    DESCRIPCION VARCHAR2(50);
    REGISTRO    NUMBER;
    FECHA       DATE;
    SOL_I       NUMBER;
    existe      NUMBER(10);
    EXISTE_SOL  NUMBER(10);
    TIPO_POLIZA VARCHAR2(2);
    TIPO_RIESGO	PLZAS.POL_TPORSGO%TYPE;
    V_LMTE_CBRTRA     NUMBER(5);
    V_LMTE_INDMNZCON  NUMBER(5);
    Si_Convenios      Number := 0;
    EXISTE_POL        number;
    
  
  BEGIN


     Select Count (1)
      Into Si_Convenios
      From Cnv_Radicaciones R, Cnv_Convenio_Particular Cp
     Where R.Solicitud        = :Slc.Solicitud
       And R.Codigo_Convenio  = Cp.Codigo_Convenio
       And Trunc(Nvl(Cp.Vigencia_Fin, Sysdate)) >= Trunc(Sysdate)
       And Cp.Estado   = 'V';
  	 
  	 
  	If Si_Convenios >= 1
  		 Then
  		   Mostrar_Mensaje ('Solicitud Ingresó por Convenio.', 'I', FALSE);
    End If; 
  	 
    BEGIN
      GO_BLOCK('CLSE_PLZAS');
      EXECUTE_QUERY;
      GO_BLOCK('RAV');
      CLEAR_BLOCK;
      GO_BLOCK('SES');
      CLEAR_BLOCK;
      GO_ITEM('SOLICITUD');
      :SES_DRCCION      := NULL;
      :GLOBAL.DIRECCION := NULL;


   
    
      BEGIN
        SELECT SES_NMRO_PLZA,
               SES_DSTNO_INMBLE,
               SES_TPO_INMBLE,
               PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION)ARR_NMBRE,
               SES_CNON_ARRNDMNTO,
               SES_CTA_ADMNSTRCION,
               ARR_NMRO_IDNTFCCION,
               ARR_TPO_IDNTFCCION,
               SES_LMTE_CBRTRA,    -- ACTUALIZACION LIMITES DE COBERTURA E INDEMNIZACION 
               SES_LMTE_INDMNZCON,  -- JRIO 16/11/2017		
               /* Req. 17094 */
               -- INICIO
               SES_ESTRATEGIA
               -- FIN
          INTO :SES_NMRO_PLZA,
               :SES_DSTNO_INMBLE,
               :SES_TPO_INMBLE,
               :GLOBAL.INQUILINO,
               :GLOBAL.CANON,
               :GLOBAL.CUOTA,
               :NMRO_IDEN,
               :TIPO_IDEN,
               :LMTE_CBRTRA,
               :LMTE_INDMNZCON,
               /* Req. 17094 */
               -- INICIO
               :SES_ESTRATEGIA
               -- FIN
          FROM SLCTDES_ESTDIOS, DIRECCIONES, ARRNDTRIOS
         WHERE SES_NMRO = ARR_SES_NMRO
           AND SES_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE 
           AND SES_TPO_SLCTUD != 'PR' 
           AND ARR_NMRO_SLCTUD = :SOLICITUD 
           AND DI_SOLICITUD = SES_NMRO 
           AND DI_TPO_DRCCION = 'E';
      
        :GLOBAL.TIPO      := :SES_TPO_INMBLE;
        :GLOBAL.DESTINO   := :SES_DSTNO_INMBLE;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          BEGIN
            SELECT 1
              INTO EXISTE_SOL
              FROM rsgos_vgntes
             WHERE rvi_nmro_item = :SOLICITUD;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              BEGIN
                SELECT 1
                  INTO EXISTE_SOL
                  FROM rsgos_rcbos
                 WHERE rir_nmro_item = :SOLICITUD and rownum = 1;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  :GLOBAL.INQUILINO := NULL;
                  MARCA_EXISTE := 'N';
                  MOSTRAR_MENSAJE('La solicitud digitada no existe','I',FALSE);
              END;
          END;
        WHEN TOO_MANY_ROWS THEN
          MOSTRAR_MENSAJE('existe más de un registro para desplegar','e',true);
      END;
      
      -- MANTIS 75660 GGM 11/06/2019 SE VALIDA QUE LA POLIZA NO SEA DE LAS QUE TIENE NIT DE LA ASEGURADORA EL LIBERTADOR
      SELECT COUNT(8)
        INTO EXISTE_POL
        FROM PLZAS
       WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA
         AND POL_PRS_NMRO_IDNTFCCION = 860005412;
         
      IF NVL(EXISTE_POL,0) > 0 THEN
      	MOSTRAR_MENSAJE('No puede registrar ninguna novedad, la póliza '||:SES_NMRO_PLZA||'  no se puede utilizar, Verifique.','e',true);
      END IF;
      
      /* MAOR MANUEL ORJUELA ABRIL 13
         INCLUYE LIMITE DE COBERTURA Y LIMITE DE INDEMNIZACION 
      */
      

      
     -- Set_Item_Property('TXT_PRUEBA',VISIBLE,PROPERTY_TRUE);
      
      V_LMTE_CBRTRA     := 0;
      V_LMTE_INDMNZCON  := 0;
      
      /*BEGIN
        BEGIN
        pkg_operacion1.prc_retorna_limites(:SOLICITUD,
                                           V_LMTE_CBRTRA,
                                           V_LMTE_INDMNZCON);   
        EXCEPTION
      	WHEN OTHERS THEN
          V_LMTE_CBRTRA     := 0;
          V_LMTE_INDMNZCON  := 0;
        END; 
        IF NVL(V_LMTE_CBRTRA,0) != 0 THEN
        	 :LMTE_CBRTRA := 'LIMITE COBERTURA : ' || TO_CHAR(V_LMTE_CBRTRA) || ' MESES';
        	 Set_Item_Property('LMTE_CBRTRA',VISIBLE,PROPERTY_TRUE);
        END IF;
        IF NVL(V_LMTE_INDMNZCON,0) != 0 THEN
        	 Set_Item_Property('LMTE_INDMNZCON',VISIBLE,PROPERTY_TRUE);        	
        	 :LMTE_INDMNZCON := 'LIMITE INDEMNIZACION : ' || TO_CHAR(V_LMTE_INDMNZCON) || ' MESES';
        END IF; 
      END; */
      /* FIN MAOR */
      
      

      
      
       
    IF NVL(MARCA_EXISTE,'N') = 'S' THEN 
      BEGIN
      	
    	  SELECT DI_DIVPOL_CODIGO,
   	           DI_DIRECCION,                 
               DI_ESTRTO,                           
               NOM_CIU,
               DI_AREA                
     	    INTO :DIV_PLTCA,
     	         :SES_DRCCION,
     	         :ESTRTO,
               :NOM_CDAD,
               :SES.DI_AREA
          FROM DIRECCIONES,V_DIVISION_POLITICAS
         WHERE DI_SOLICITUD = :SOLICITUD
           AND DI_TPO_DRCCION = 'R'
           AND CODAZZI_CIU = DI_DIVPOL_CODIGO;           
      EXCEPTION
      	WHEN NO_DATA_FOUND THEN
          BEGIN
    	     SELECT DI_DIVPOL_CODIGO,
   	             DI_DIRECCION,                 
                 DI_ESTRTO,                           
                 NOM_CIU,
                 DI_AREA                
     	      INTO :DIV_PLTCA,
     	           :SES_DRCCION,
     	           :ESTRTO,
                 :NOM_CDAD,
                 :SES.DI_AREA
            FROM DIRECCIONES,V_DIVISION_POLITICAS
           WHERE DI_SOLICITUD = :SOLICITUD
             AND DI_TPO_DRCCION = 'E'
             AND CODAZZI_CIU = DI_DIVPOL_CODIGO;
        EXCEPTION
         WHEN NO_DATA_FOUND THEN
			          BEGIN 
			              SELECT D.DI_DIVPOL_CODIGO,D.DI_DIRECCION,D.DI_ESTRTO,C.NOM_CIU,D.DI_AREA
			      	      INTO :DIV_PLTCA,
			                   :SES_DRCCION,
			     	             :ESTRTO,
			                   :NOM_CDAD,
			                   :SES.DI_AREA
			              FROM  ARRNDTRIOS A, DIRECCIONES D, V_DIVISION_POLITICAS C
										WHERE A.ARR_NMRO_SLCTUD = :SOLICITUD
										AND   A.ARR_SES_NMRO    = D.DI_SOLICITUD
										AND   C.CODAZZI_CIU     = D.DI_DIVPOL_CODIGO
										AND   ROWNUM = 1
										ORDER BY D.DI_TPO_DRCCION DESC;
			         EXCEPTION
			         WHEN NO_DATA_FOUND THEN
					           IF :NOVEDADES = 17 AND :PARAMETER.P_CODIGO_MODULO = '2' THEN
						             SHOW_WINDOW('PAGE_8');
						             SHOW_VIEW('CG$PAGE_8');
						             GO_BLOCK('DIR');
						             GO_ITEM('DIR.DI_DIVPOL_CODIGO');
						             IF :DIR.DI_DIRECCION IS NULL AND :DIR.DI_DIVPOL_CODIGO IS NULL THEN
							             	 GO_BLOCK('DIR');
							               GO_ITEM('DIR.DI_DIVPOL_CODIGO');	
							               MOSTRAR_MENSAJE('Debe digitar la dirección del riesgo.','E',true);
						             END IF;
					           ELSE
					             MOSTRAR_MENSAJE('Debe hacer el ingreso de la dirección de riesgo.','E',TRUE);
					           END IF;
			 	        END;   
         WHEN OTHERS THEN
          MOSTRAR_MENSAJE('ERROR AL CONSULTAR LA DIRECCIÓN. '|| SQLERRM,'E',TRUE);
        END;
        	
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('ERROR AL CONSULTAR LA DIRECCIÓN. '|| SQLERRM,'E',TRUE);
      END;
    END IF;  
      
      :GLOBAL.DIRECCION := :SES_DRCCION;
      :DIRECCION2       := :SES_DRCCION;
      
      /* Populate non-base table field to display domain meaning */
      BEGIN
        DECLARE
          curr_value VARCHAR2(2) := :SES_TPO_INMBLE;
        BEGIN
          CGDV$CHK_CHAR_REF_CODES(curr_value /* MOD: Value to be validated              */,
                                  :MEAN_TPO_INMBLE /* MOD: Domain meaning                     */,
                                  'TIPO_INMUEBLE'); /* IN : Reference codes domain             */
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            :MEAN_TPO_INMBLE := NULL;
          WHEN OTHERS THEN
            CGTE$OTHER_EXCEPTIONS;
        END;
      END;
    
      /* CGDV$POPULATE_MEANING */
      /* Populate non-base table field to display domain meaning */
      BEGIN
        DECLARE
          curr_value VARCHAR2(2) := :SES_DSTNO_INMBLE;
        BEGIN
          CGDV$CHK_CHAR_REF_CODES(curr_value /* MOD: Value to be validated              */,
                                  :MEAN_DSTNO_INMBLE /* MOD: Domain meaning                     */,
                                  'DESTINO_INMUEBLE'); /* IN : Reference codes domain             */
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            :MEAN_DSTNO_INMBLE := NULL;
          WHEN OTHERS THEN
            CGTE$OTHER_EXCEPTIONS;
        END;
      END;
    
      /* TRAER EL INQUILINO VIGENTE*/
      BEGIN
        IF :NOVEDADES = '01' THEN
          :SES_INQUILINO := :global.inquilino;
        END IF;
        SELECT RVI_PRS_NMRO_IDNTFCCION,
               RVI_PRS_TPO_IDNTFCCION,
               PK_TERCEROS.F_NOMBRES(RVI_PRS_NMRO_IDNTFCCION,RVI_PRS_TPO_IDNTFCCION)PRS_NMBRE,
               RVI_NMRO_PLZA,
               RVI_FCHA_DSDE_ACTUAL
          INTO :NMRO_IDEN,
               :TIPO_IDEN,
               :SES_INQUILINO,
               :SES_NMRO_PLZA,
               :SES_FCHA_INGRSO
          FROM RSGOS_VGNTES
         WHERE RVI_NMRO_ITEM = :SOLICITUD
                AND RVI_NMRO_PLZA           = :SES_NMRO_PLZA
               AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        BEGIN
          SELECT DI_DIRECCION,
                 DI_AREA
            INTO :SES_DRCCION,
                 :SES.DI_AREA
            FROM DIRECCIONES
           WHERE DI_SOLICITUD = :SOLICITUD
             AND DI_TPO_DRCCION = 'R';
          :DIRECCION2 := :SES_DRCCION;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            null;
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('ERROR EN DIRECION' || SQLERRM, 'E', FALSE);
        END;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          IF :NOVEDADES != '01' THEN
            --     MOSTRAR_MENSAJE('entra a novedades <> 01'||SQLERRM,'E',FALSE);
            BEGIN
              SELECT RIR_NMRO_PLZA,
                     RIR_NMRO_IDNTFCCION,
                     RIR_TPO_IDNTFCCION,
                     PK_TERCEROS.F_NOMBRES(RIR_NMRO_IDNTFCCION,RIR_TPO_IDNTFCCION)PRS_NMBRE,
                     RIR_FCHA_DSDE_ACTUAL
                INTO :SES_NMRO_PLZA,
                     :NMRO_IDEN,
                     :TIPO_IDEN,
                     :SES_INQUILINO,
                     :SES_FCHA_INGRSO
                FROM RSGOS_RCBOS, PRSNAS
               WHERE RIR_NMRO_ITEM = :SOLICITUD AND
                     RIR_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                     RIR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                     RIR_NMRO_IDNTFCCION = PRS_NMRO_IDNTFCCION AND
                     RIR_TPO_IDNTFCCION = PRS_TPO_IDNTFCCION AND
                     RIR_FCHA_MDFCCION =
                     (SELECT MAX(RIR_FCHA_MDFCCION)
                        FROM RSGOS_RCBOS
                       WHERE RIR_NMRO_ITEM = :SOLICITUD AND
                             RIR_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                             RIR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                :SES_INQUILINO := :GLOBAL.INQUILINO;
            END;
          ELSE
            :SES_INQUILINO := :global.inquilino;
          END IF;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('La solicitud se encuentra asegurada con dos pólizas diferentes ' ||SQLERRM,'E',TRUE);
      END;

      IF :SES_NMRO_PLZA IS NOT NULL THEN
        BEGIN
          SELECT POL_ESTADO_PLZA, POL_TPOPLZA,POL_TPORSGO,POL_ASSTNCIA
            INTO :ESTADO_POLIZA, TIPO_POLIZA,TIPO_RIESGO,:ASISTENCIA
            FROM PLZAS
           WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND
                 POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                 POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA AND
                 POL_TPOPLZA = 'C';
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            MOSTRAR_MENSAJE('La póliza de la solicitud pertenece a otra sucursal.','I',true);
        END;
      END IF;
      IF TIPO_POLIZA = 'I' THEN
        MOSTRAR_MENSAJE('La póliza de la solicitud dada es Individual no puede grabar la novedad.','E',TRUE);
      END IF;
      
      IF TIPO_RIESGO = 'CUM' THEN
      	MOSTRAR_MENSAJE('La póliza de la solicitud dada es de Garantía 820 no puede grabar la novedad.','E',TRUE);
      END IF;
    
     IF :AMP.APR_CDGO_AMPRO = '01' THEN
      /* TRAE LA FECHA DE INGRESO DEL AMPARO - CANON */
      BEGIN
        --     MOSTRAR_MENSAJE('entra al select de rsgos_vgntes'||SQLERRM,'E',FALSE);
        -- se quita de la consulta la tabla de RSGOS_VGNTES_NVLOR porque todos los registros no estan en esta tabla  G.G.M. 08/06/2011
        SELECT min(RIVN_FCHA_NVDAD)
          INTO :SES_FCHA_INGRSO
          FROM RSGOS_VGNTES_NVDDES  --, RSGOS_VGNTES_NVLOR
         WHERE RIVN_NMRO_ITEM = :SOLICITUD AND
               RIVN_NMRO_PLZA = :SES_NMRO_PLZA AND
               RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO;
              /* RVNV_NMRO_ITEM = :SOLICITUD AND
               RVNV_NMRO_PLZA = :SES_NMRO_PLZA AND
               RVNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RVNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RVNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RVNV_CNCPTO_VLOR = '01' AND
               RVNV_FCHA_NVDAD = RIVN_FCHA_NVDAD;*/
      
        --EXCEPTION
        --   WHEN NO_DATA_FOUND THEN
        IF :SES_FCHA_INGRSO IS NULL THEN
          BEGIN
            --         MOSTRAR_MENSAJE('ENTRA AL SELECT DE RSGOS_RCBOS'||SQLERRM,'E',FALSE);
            SELECT MIN(REN_FCHA_NVDAD)
              INTO :SES_FCHA_INGRSO
              FROM RSGOS_RCBOS_NVDAD  --, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN_NMRO_ITEM = :SOLICITUD AND
                   REN_NMRO_PLZA = :SES_NMRO_PLZA AND
                   REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO;
                  /* RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   RNV_NMRO_ITEM = :SOLICITUD AND
                   RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   RNV_CNCPTO_VLOR = '01'
                  --  AND RNV_FCHA_NVDAD     = REN_FCHA_NVDAD
                   AND RNV_NMRO_CRTFCDO = REN_NMRO_CRTFCDO;*/
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              BEGIN
                SELECT RVI_FCHA_DSDE_ACTUAL
                  INTO :SES_FCHA_INGRSO
                  FROM RSGOS_VGNTES
                 WHERE RVI_NMRO_ITEM = :SOLICITUD AND
                       RVI_NMRO_PLZA = :SES_NMRO_PLZA AND
                       RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                       RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  MOSTRAR_MENSAJE('No ENCONTRO NADA' || SQLERRM,'E',FALSE);
                  :SES_FCHA_INGRSO := null;
              END;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon1. ' ||SQLERRM,'E',TRUE);
          END;
          --    WHEN OTHERS THEN
          --    MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon2. '||SQLERRM,'E',TRUE);
        end if;
      END;
    
      /* TRAE LA FECHA DE INGRESO DEL AMPARO - CUOTA */
      BEGIN
        SELECT max(RIVN_FCHA_NVDAD)
          INTO :SES_FCHA_INGRSO_CUOTA
          FROM RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_NVLOR
         WHERE RIVN_NMRO_ITEM = :SOLICITUD AND
               RIVN_NMRO_PLZA = :SES_NMRO_PLZA AND
               RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO AND
               RVNV_NMRO_ITEM = :SOLICITUD AND
               RVNV_NMRO_PLZA = :SES_NMRO_PLZA AND
               RVNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RVNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RVNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RVNV_CNCPTO_VLOR = '02' AND
               RVNV_FCHA_NVDAD = RIVN_FCHA_NVDAD;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          BEGIN
            SELECT MAX(REN_FCHA_NVDAD)
              INTO :SES_FCHA_INGRSO_CUOTA
              FROM RSGOS_RCBOS_NVDAD
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN_NMRO_ITEM = :SOLICITUD AND
                   REN_NMRO_PLZA = :SES_NMRO_PLZA AND
                   REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO;
            --            AND RNV_CDGO_AMPRO     = :AMP.APR_CDGO_AMPRO        
            --            AND RNV_NMRO_ITEM      = :SOLICITUD
            --            AND RNV_NMRO_PLZA      = :SES.SES_NMRO_PLZA
            --            AND RNV_CLSE_PLZA      = ::PARAMETER.P_CODIGO_CLASE
            --            AND RNV_RAM_CDGO       = :PARAMETER.P_CODIGO_RAMO
            --            AND RNV_CNCPTO_VLOR    = '02'
            --            AND TRUNC(RNV_FCHA_NVDAD)     = TRUNC(REN_FCHA_NVDAD);
            --            AND RNV_NMRO_CRTFCDO   = REN_NMRO_CRTFCDO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              :SES_FCHA_INGRSO_CUOTA := null;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso cuota...... ','E',TRUE);
          END;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error1 al extraer la fecha de ingreso cuota. ' ||sqlerrm,'E',TRUE);
      END;
    
      -- Trae la fecha de Aumento
      BEGIN
        DECLARE
          CURSOR FECHAS IS
            SELECT REN_FCHA_NVDAD
              FROM RSGOS_RCBOS_NVDAD REN
             WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN.REN_NMRO_ITEM = :SOLICITUD AND
                   REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   REN.REN_NMRO_PLZA > 0 AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN.REN_FCHA_NVDAD =
                   (SELECT MAX(REN_FCHA_NVDAD)
                      FROM RSGOS_RCBOS_NVDAD
                     WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                           REN_NMRO_ITEM = :SOLICITUD AND
                           REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                           REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                           REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                           REN_TPO_NVDAD = '04') AND
                   REN.REN_TPO_NVDAD = '04';
        BEGIN
          OPEN FECHAS;
          FETCH FECHAS
            INTO :FCHA_AUMENTO;
          CLOSE FECHAS;
        END;
      END;
    
      -- fin de la fecha de Aumento
    
      -- Trae la fecha de retiro Canon
      BEGIN
        SELECT MAX(REN_FCHA_NVDAD), REN_NMRO_PLZA, REN_FCHA_MDFCCION
          INTO :REN_FCHA_NVDAD, :POLIZA_RETIRO, :PERIODO_RETIRO
          FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
         WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND REN.REN_NMRO_ITEM = :SOLICITUD
           AND REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
           AND REN.REN_NMRO_PLZA > 0
           AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RNV_NMRO_ITEM = :SOLICITUD
           AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
           AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RNV_CNCPTO_VLOR = '01'
           AND TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD)
           AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO
           AND REN.REN_FCHA_NVDAD =
               (SELECT MAX(REN_FCHA_NVDAD)
                  FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
                 WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                   AND REN_NMRO_ITEM = :SOLICITUD
                   AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND REN.REN_NMRO_PLZA > 0
                   AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                   AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                   AND REN_TPO_NVDAD = '02'
                   AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                   AND RNV_NMRO_ITEM = :SOLICITUD
                   AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                   AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                   AND RNV_CNCPTO_VLOR = '01'
                   AND TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD)
                   AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO)
           AND REN.REN_TPO_NVDAD = '02'
         GROUP BY REN_NMRO_PLZA, REN_FCHA_MDFCCION;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          :REN_FCHA_NVDAD := NULL;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm,'E',TRUE);
      END;
      
    
    	  :GLOBAL.FECHA_RETIRO_BASICO :=  :REN_FCHA_NVDAD;
    	  
  
  -- Trae la fecha de retiro Cuota
  BEGIN
    --mostrar_mensaje(:AMP.APR_CDGO_AMPRO,'e',false);
    SELECT MIN(REN_FCHA_NVDAD)
      INTO :REN_FCHA_NVDAD_CUOTA
      FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
     WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND REN.REN_NMRO_ITEM = :SOLICITUD
       AND REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND RNV_NMRO_ITEM = :SOLICITUD
       AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CNCPTO_VLOR = '02'
       AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
       AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO
       AND REN.REN_FCHA_NVDAD =
           (SELECT MIN(REN_FCHA_NVDAD)
              FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND REN_NMRO_ITEM = :SOLICITUD
               AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND REN.REN_NMRO_PLZA > 0
               AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND REN_TPO_NVDAD = '02'
               AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND RNV_NMRO_ITEM = :SOLICITUD
               AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND RNV_CNCPTO_VLOR = '02'
               AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
               AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO)
       AND REN.REN_TPO_NVDAD = '02';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :REN_FCHA_NVDAD := NULL;
    WHEN OTHERS THEN
      MENSAJE := 'Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm;
      NULL;
  END;
   else
      --:SES_FCHA_INGRSO := NULL;
      /* TRAE LA FECHA DE INGRESO DEL AMPARO ADICIONAL */
      BEGIN
        --     MOSTRAR_MENSAJE('entra al select de rsgos_vgntes'||SQLERRM,'E',FALSE);
        SELECT MIN(RIVN_FCHA_NVDAD)
          INTO :FECHA_INGRESO_ADICIONAL
          FROM RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_NVLOR
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :SES_NMRO_PLZA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO
           AND RVNV_NMRO_ITEM = :SOLICITUD
           AND RVNV_NMRO_PLZA = :SES_NMRO_PLZA
           AND RVNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RVNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RVNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           --RVNV_CNCPTO_VLOR = '01' 
           AND RVNV_FCHA_NVDAD = RIVN_FCHA_NVDAD;
      
        --EXCEPTION
        --   WHEN NO_DATA_FOUND THEN
        IF :FECHA_INGRESO_ADICIONAL IS NULL THEN
          BEGIN
            --         MOSTRAR_MENSAJE('ENTRA AL SELECT DE RSGOS_RCBOS'||SQLERRM,'E',FALSE);
            SELECT MIN(REN_FCHA_NVDAD)
              INTO :FECHA_INGRESO_ADICIONAL
              FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND REN_NMRO_ITEM = :SOLICITUD
               AND REN_NMRO_PLZA = :SES_NMRO_PLZA
               AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND REN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO
               AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND RNV_NMRO_ITEM = :SOLICITUD
               AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               -- AND RNV_CNCPTO_VLOR = '01'
               -- AND RNV_FCHA_NVDAD  = REN_FCHA_NVDAD
               AND RNV_NMRO_CRTFCDO = REN_NMRO_CRTFCDO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              BEGIN
                SELECT RVI_FCHA_DSDE_ACTUAL
                  INTO :SES_FCHA_INGRSO
                  FROM RSGOS_VGNTES
                 WHERE RVI_NMRO_ITEM = :SOLICITUD 
                   AND RVI_NMRO_PLZA = :SES_NMRO_PLZA 
                   AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE 
                   AND RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  MOSTRAR_MENSAJE('No ENCONTRO NADA' || SQLERRM,'E',FALSE);
                  :SES_FCHA_INGRSO := null;
              END;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon1. ' ||SQLERRM,'E',TRUE);
          END;
          --    WHEN OTHERS THEN
          --    MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon2. '||SQLERRM,'E',TRUE);
        end if;
      END;
    
      
      -- Trae la fecha de Aumento
      BEGIN
        DECLARE
          CURSOR FECHAS IS
            SELECT REN_FCHA_NVDAD
              FROM RSGOS_RCBOS_NVDAD REN
             WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN.REN_NMRO_ITEM = :SOLICITUD AND
                   REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   REN.REN_NMRO_PLZA > 0 AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN.REN_FCHA_NVDAD =
                   (SELECT MAX(REN_FCHA_NVDAD)
                      FROM RSGOS_RCBOS_NVDAD
                     WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                           REN_NMRO_ITEM = :SOLICITUD AND
                           REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                           REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                           REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                           REN_TPO_NVDAD = '04') AND
                   REN.REN_TPO_NVDAD = '04';
        BEGIN
          OPEN FECHAS;
          FETCH FECHAS
            INTO :FECHA_AUMENTO_ADICIONAL;
          CLOSE FECHAS;
        END;
      END;
    
      -- fin de la fecha de Aumento
    
      -- Trae la fecha de retiro AMPARO ADICIONAL
      BEGIN
        SELECT MAX(REN_FCHA_NVDAD), REN_NMRO_PLZA, REN_FCHA_MDFCCION
          INTO :FECHA_RETIRO_ADICIONAL, :POLIZA_RETIRO, :PERIODO_RETIRO
          FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
         WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               REN.REN_NMRO_ITEM = :SOLICITUD AND
               REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
               REN.REN_NMRO_PLZA > 0 AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RNV_NMRO_ITEM = :SOLICITUD AND
               RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
               RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               --RNV_CNCPTO_VLOR = '01' AND
               TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD) AND
               RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO AND
               REN.REN_FCHA_NVDAD =
               (SELECT MAX(REN_FCHA_NVDAD)
                  FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
                 WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                       REN_NMRO_ITEM = :SOLICITUD AND
                       REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                       REN.REN_NMRO_PLZA > 0 AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                       REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                       REN_TPO_NVDAD = '02' AND
                       RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                       RNV_NMRO_ITEM = :SOLICITUD AND
                       RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                       RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                       RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                       --RNV_CNCPTO_VLOR = '01' AND
                       TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD) AND
                       RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO) AND
               REN.REN_TPO_NVDAD = '02'
         GROUP BY REN_NMRO_PLZA, REN_FCHA_MDFCCION;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          :REN_FCHA_NVDAD := NULL;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm,'E',TRUE);
      END;   	
   end if;
         
      IF :SES_NMRO_PLZA IS NOT NULL THEN
        BEGIN
          SELECT POL_PRS_NMRO_IDNTFCCION,PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION)POL_PRS_NMBRE, POL_ESTADO_PLZA
            INTO V_IDENTIFICACION,:NOMBRE_POLIZA, :ESTADO_POLIZA
            FROM PLZAS
           WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND
                 POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE AND
                 POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            MOSTRAR_MENSAJE('No encuentra el nombre de la póliza de la solicitud.','E',FALSE);
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error consultando el nombre de la póliza de la solicitud.' ||sqlerrm,'E',FALSE);
        END;
      END IF;
      FECHA           := TRAER_FECHA(:SES_NMRO_PLZA,
                                     :PARAMETER.P_CODIGO_RAMO,
                                     :PARAMETER.P_CODIGO_CLASE,
                                     MENSAJE);
      :GLOBAL.PERIODO := to_char(fecha, 'MMYYYY');
      --mostrar_mensaje(to_char(fecha),'e',false);
    
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
      END IF;
      IF :SES_NMRO_PLZA IS NOT NULL THEN
        OPEN VALORES;
        ENTRO := 0;
        LOOP
          FETCH VALORES
            INTO CONCEPTO, DESCRIPCION, VALOR;
          IF VALORES%NOTFOUND THEN
            IF ENTRO = 0 THEN
              GO_BLOCK('RAV');
              OPEN VALORES_ANTERIORES;
              LOOP
                FETCH VALORES_ANTERIORES
                  INTO CONCEPTO, DESCRIPCION, VALOR;
                IF VALORES_ANTERIORES%NOTFOUND THEN
                     CLEAR_RECORD;
                  IF ENTRO = 0 THEN
                    GO_BLOCK('RAV');
                    OPEN CONCEPTOS;
                    REGISTRO := 1;
                    LOOP
                      FETCH CONCEPTOS
                        INTO :RVL_CNCPTO_VLOR, :MEAN_DSP_CNCPTO;                       
                      IF CONCEPTOS%NOTFOUND THEN
                        CLEAR_RECORD;

                        IF ENTRO = 0 THEN
                          IF :AMP.APR_CDGO_AMPRO = '01' THEN
                            GO_BLOCK('RAV');
                            GO_RECORD('1');
                            :RVL_VLOR    := 0;
                            :NUEVO_VALOR := :GLOBAL.CANON;
                            :FECHA_NVDAD := FECHA;
                            NEXT_RECORD;
                            :RVL_VLOR    := 0;
                            :NUEVO_VALOR := :GLOBAL.CUOTA;
                            :FECHA_NVDAD := FECHA;
                          	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                                 -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                              SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                          	ELSE
                          		SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                           END IF;
                          ELSE

                          	:RVL_VLOR    := 0;
                          	-- SE VERIFICA SI EL AMPARO PERMITE O NO MODIFICAR VALORES. 
                          	-- SI EL AMPARO NO LO PERMITE DEBE TRAER LOS VALORES DE LAS FUNCIONES 
                          	-- DADAS. SPPC. 26/09/2012.
                          	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                              :NUEVO_VALOR := 0;
                                 -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                              SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                          	ELSE
                          		
                          		
                          		BEGIN
                          		  PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO,V_IDENTIFICACION,:SOLICITUD,:RVL_CNCPTO_VLOR,V_VALOR_ASEGURADO,V_PRIMA);                          		                          		  
                          		  :NUEVO_VALOR    := V_VALOR_ASEGURADO;
                          		  SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE);
                          		EXCEPTION
                          			 WHEN OTHERS THEN
                          			   MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
                          		END;                        		                 		
                          		
                          	END IF;
                            :FECHA_NVDAD := FECHA;
                          END IF; -- AMPARO = 01                                            	
                      	
                        END IF;-- ENTRO := 0;
                        EXIT;
                      ELSE
                          	:RVL_VLOR    := 0;
                          	-- SE VERIFICA SI EL AMPARO PERMITE O NO MODIFICAR VALORES. 
                          	--- SI EL AMPARO NO LO PERMITE DEBE TRAER LOS VALORES DE LAS FUNCIONES 
                          	-- DADAS. SPPC. 26/09/2012.
                          	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                              :NUEVO_VALOR := 0;
                              SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                          	ELSE
                          		BEGIN
                          		  PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO,V_IDENTIFICACION,:SOLICITUD,:RVL_CNCPTO_VLOR,V_VALOR_ASEGURADO,V_PRIMA);                          		
                          		  :NUEVO_VALOR    := V_VALOR_ASEGURADO;
                          		  SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE);
                          		EXCEPTION
                          			 WHEN OTHERS THEN
                          			   MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
                          		END;
                          	END IF;                      	
                        :FECHA_NVDAD := FECHA;
                        NEXT_RECORD;
                        REGISTRO := REGISTRO + 1;
                      END IF;
                	END LOOP;
                	--CLOSE CONCEPTOS;
                /*ELSE
                    EXIT;*/
              	END IF;
              	EXIT;
              ELSE
                  GO_BLOCK('RAV');
                  LOOP
                    IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                      :RVL_CNCPTO_VLOR := CONCEPTO;
                      :MEAN_DSP_CNCPTO := DESCRIPCION;
                      :RVL_VLOR        := 0;
                      :NUEVO_VALOR     := VALOR;
                      :FECHA_NVDAD     := FECHA;
                     	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                         -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                         SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                     	ELSE
                      		SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                      END IF;                 
                      EXIT;
                    END IF;
                    :FECHA_NVDAD := FECHA;
                    NEXT_RECORD;
                  END LOOP;
                  ENTRO        := 1;
                  :FECHA_NVDAD := FECHA;
                  NEXT_RECORD;
                END IF;
              END LOOP;
              --CLOSE VALORES_ANTERIORES;
              GO_ITEM('SOLICITUD');
            --ELSE
              --EXIT;
            END IF;
            EXIT;
          ELSE
            GO_BLOCK('RAV');
            LOOP
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                :RVL_CNCPTO_VLOR := CONCEPTO;
                :MEAN_DSP_CNCPTO := DESCRIPCION;
                :RVL_VLOR        := VALOR;
                :FECHA_NVDAD     := FECHA;
                IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                  -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                  SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                ELSE
                	SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                END IF;                                 
                EXIT;
              END IF;
              :FECHA_NVDAD := FECHA;
              NEXT_RECORD;
            END LOOP;
            ENTRO        := 1;
            :FECHA_NVDAD := FECHA;
            NEXT_RECORD;
          END IF;
        END LOOP;
        CLOSE VALORES;
      END IF;
    END;
  END;
  --CLEAR_RECORD;
  GO_BLOCK('RAV');
  GO_RECORD('1');
  
      -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  -- Proyecto GD527 - Clausula Penal
  -- Historia de Usuario GD527-2 - INGRESO DE CLAUSULA PENAL SAI
  -- %author Ing. Luis Felipe Santander - lsantander@asesoftware.com
  --
  -- Fecha      - Autor                       - Rev.  - Cambios
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- 09/09/2022 - Felipe Santander (Asesoftware) - 1.0   - Calculo del valor asegurado para el Amparo 13 - Clausula Penal
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
  GO_BLOCK('RAV');
  FIRST_RECORD;
	
	LOOP
			IF :AMP.APR_CDGO_AMPRO = '13' THEN
				V_VLOR_ASGRADO_CLSULA_PENAL := 0;
			
			  IF :SES_DSTNO_INMBLE = 'C' AND :AMP.APR_CDGO_AMPRO = 13 AND :NOVEDADES = '01' THEN
			   SET_ITEM_PROPERTY('SLC.CHK_IVA',VISIBLE,PROPERTY_TRUE);
			   SET_ITEM_PROPERTY('SLC.CHK_IVA',ENABLED,PROPERTY_TRUE);
				END IF; 
				
				PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(:AMP.APR_CDGO_AMPRO,
				                                             :SES_DSTNO_INMBLE,
				                                             :SLC.CHK_IVA,
				                                             :SOLICITUD,
				                                             :PARAMETER.P_CODIGO_RAMO,
				                                             V_VALOR_ASEGURADO,
				                                             V_MENSAJE);       
			                               
					
				  :NUEVO_VALOR := V_VALOR_ASEGURADO;
					V_VLOR_ASGRADO_CLSULA_PENAL := V_VALOR_ASEGURADO;
					SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE);
		
			END IF;
			
	EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
	  NEXT_RECORD;   		  			
	END LOOP;	
	
	GO_BLOCK('RAV');
	FIRST_RECORD;
    -- ================================================================================================================================================================
  -- ================================================================================================================================================================


  -- Trae la fecha de retiro Cuota
  BEGIN
    --mostrar_mensaje(:AMP.APR_CDGO_AMPRO,'e',false);
    SELECT MIN(REN_FCHA_NVDAD)
      INTO :REN_FCHA_NVDAD_CUOTA
      FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
     WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND REN.REN_NMRO_ITEM = :SOLICITUD
       AND REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND RNV_NMRO_ITEM = :SOLICITUD
       AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CNCPTO_VLOR = '02'
       AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
       AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO
       AND REN.REN_FCHA_NVDAD =
           (SELECT MIN(REN_FCHA_NVDAD)
              FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND REN_NMRO_ITEM = :SOLICITUD
               AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND REN.REN_NMRO_PLZA > 0
               AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND REN_TPO_NVDAD = '02'
               AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND RNV_NMRO_ITEM = :SOLICITUD
               AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND RNV_CNCPTO_VLOR = '02'
               AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
               AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO)
       AND REN.REN_TPO_NVDAD = '02';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :REN_FCHA_NVDAD := NULL;
    WHEN OTHERS THEN
      MENSAJE := 'Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm;
      NULL;
  END;
   	 if :ses_drccion is null then 
 	 BEGIN
 	 	   SELECT DI_DIRECCION,
              DI_AREA
 	 	     INTO :SES_DRCCION,
              :SES.DI_AREA 
 	 	   FROM DIRECCIONES
 	 	   WHERE DI_SOLICITUD = :SES_NMRO
 	 	     AND DI_TPO_DRCCION = 'R';
 	 EXCEPTION WHEN OTHERS THEN 
 	 	:SES_DRCCION := NULL;
     END;
   END IF;
   
   -- VALOR ASEGURADO DE HOGAR
   BEGIN
     SELECT APR_CDGO_AMPRO
       INTO :AMPARO_HOGAR
       FROM AMPROS_PRDCTO
      WHERE APR_TRFCION_EXTRNA = 'S';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error en consulta del amparo..'||SQLERRM,'E', TRUE);
   END;
   
   BEGIN
     SELECT RVL_VLOR
       INTO :ASEGURADO_HOGAR_ANT
       FROM RSGOS_VGNTES_AVLOR
      WHERE RVL_CDGO_AMPRO  = :AMPARO_HOGAR
        AND RVL_RAM_CDGO    = :PARAMETER.P_CODIGO_RAMO
        AND RVL_NMRO_ITEM   = :SOLICITUD
        AND RVL_CLSE_PLZA   = :PARAMETER.P_CODIGO_CLASE
        AND RVL_VLOR > 0;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :ASEGURADO_HOGAR_ANT := 0;
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error al consultar el Valor Asegurado  ' ||SQLERRM,'E',TRUE);
  END;
  
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  -- Proyecto GD527 - Clausula Penal
  -- Historia de Usuario GD527-263 - AUMENTOS SAI
  -- %author Ing. Darwin Serrano - dserrano@asesoftware.com
  --
  -- Fecha      - Autor                       - Rev.  - Cambios
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- 10/02/2023 - Darwin Serrano (Asesoftware) - 1.0   - Inhabilitar los campos Limite de cobertura y Limite de indemnización cuando la novedad sea AUMENTO DE VALOR ASEGURADO
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
 
  
  IF :GLOBAL.NOVEDAD_AUMENTO = '04' THEN
   SET_ITEM_PROPERTY('SES.LMTE_CBRTRA',ENABLED,PROPERTY_FALSE);
   SET_ITEM_PROPERTY('SES.LMTE_INDMNZCON',ENABLED,PROPERTY_FALSE);
  ELSE
   SET_ITEM_PROPERTY('SES.LMTE_CBRTRA',ENABLED,PROPERTY_TRUE);
   SET_ITEM_PROPERTY('SES.LMTE_INDMNZCON',ENABLED,PROPERTY_TRUE);
  END IF; 
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
 
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L1438-L1457 | WHEN-BUTTON-PRESSED (TASAS.APLICAR)
DECLARE
 MENSAJE VARCHAR2(100);
BEGIN
	IF :TASAS.CDGO_AMPRO IS NOT NULL AND :TASAS.DSCRPCION_AMPRO IS NOT NULL THEN
		 ACTUALIZAR_TASA(:CDGO_AMPRO,:PARAMETER.P_CODIGO_RAMO,:PARAMETER.P_CODIGO_SUCURSAL,
		 :PARAMETER.P_CODIGO_COMPAÑIA,:TASA,:SOLICITUD,:PARAMETER.P_CODIGO_CLASE,:SES_NMRO_PLZA,
		 :PARAMETER.P_CODIGO_USUARIO,MENSAJE);
				 IF MENSAJE IS NOT NULL THEN
				   MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
				 ELSE
				   MOSTRAR_MENSAJE('El riesgo ha sido reliquidado con la nueva tasa.','I',FALSE);
				 END IF;
		 HIDE_WINDOW('PAGE_3');
		 GO_BLOCK('SLC');
	ELSE
		 MOSTRAR_MENSAJE('El código o descripcion del amparo es nulo. Favor ingrese los datos ','I',FALSE);	
	END IF;
				 	
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L1468-L1473 | WHEN-BUTTON-PRESSED (TASAS.CANCELAR)
:TASA := 0;
HIDE_WINDOW('PAGE_3');
GO_BLOCK('SLC');

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L11121-L11540 | HACER_COMMIT
PROCEDURE hacer_commit IS
  
  N              NUMBER;
  ESTA           VARCHAR2(1);
  MENSAJE        VARCHAR2(1000);   ---Dap 08/06/2009 se amplia para evitar el error.
  TIPO_RES       NUMBER;
  V_DIRECCION	   DIRECCIONES.DI_DIRECCION%TYPE;
  Si_Convenios   Number := 0;
	V_VALTPINM     NUMBER;
	EXISTE         NUMBER;
	 V_RETIRO_AUTOMATICO  VARCHAR2(1);
  
BEGIN

   BEGIN
	-- MANTIS 70747 GGM SE CAMBIA LA CONSULTA DE LOS TIPOS DE INUEBLE POR DESTINO POR UNA VISTA QUE SE GENERO PARA ANALISIS  14/12/2018
		/*	SELECT COUNT(9)
			  INTO V_VALTPINM
			FROM CG_REF_CODES
		   WHERE RV_DOMAIN = 'TIPO_INMUEBLE'
		   AND NVL(RV_TYPE,0) = DECODE(:SES_DSTNO_INMBLE,'V','CG',NVL(RV_TYPE,0))
		   AND RV_HIGH_VALUE = :SES_DSTNO_INMBLE
		   AND RV_LOW_VALUE = :SES_TPO_INMBLE;*/
     
     	SELECT COUNT(9)
		    INTO V_VALTPINM
        FROM V_TIPO_INMUEBLE
       WHERE VALOR = :SES_DSTNO_INMBLE;
					
		   IF V_VALTPINM = 0 THEN
		   	  MOSTRAR_MENSAJE('Error: El Tipo de Inmueble No Pertenece al Destino del Inmueble.','E',TRUE);	
		   END IF;
		END;
		
		IF :AMP.APR_CDGO_AMPRO = '11' AND :SES.SES_DSTNO_INMBLE = 'C'  
			      AND NVL(:SES.DI_AREA,0) = 0 AND NVL(:DRC.DI_AREA,0) = 0 
			      AND NVL(:DRC2.DI_AREA,0) = 0 AND :NOVEDADES <> '02' THEN
			  MOSTRAR_MENSAJE('Error: El Ingreso de este Amparo debe contener un Metraje.','E',TRUE);
		END IF;	

     Select Count (1)
      Into Si_Convenios
      From Cnv_Radicaciones R, Cnv_Convenio_Particular Cp
     Where R.Solicitud        = :Slc.Solicitud
       And R.Codigo_Convenio  = Cp.Codigo_Convenio
       And Trunc(Nvl(Cp.Vigencia_Fin, Sysdate)) >= Trunc(Sysdate)
       And Cp.Estado   = 'V';
  	 
  	 
  	If Si_Convenios >= 1 And :Amp.APR_CDGO_AMPRO = '08' And :Control.Novedades = '04'
  		 Then
  		   Mostrar_Mensaje ('Solicitud Ingresó por Convenio y No Puede Realizar Aumentos de Amparo Integral.', 'E', TRUE);
    End If; 	
	
	
  	If Si_Convenios >= 1 And :Control.Novedades = '06'
  		 Then
  		   Mostrar_Mensaje ('Solicitud Ingresó por Convenio.  La Cesión a una Nueva Póliza no tomará las Tasas del Convenio.', 'I', FALSE);
    End If; 	
	
	
  IF :ESTADO_POLIZA = 'V' THEN
/*VERIFICAR SI EL ARRENDATARIO ES CLIENTE RESTRINGIDO */
  
 BEGIN
   ESTA:='0';
   MENSAJE := NULL;
   IF :NOVEDADES != :GLOBAL.NOVEDAD_RETIRO THEN
      PK_TERCEROS.CLIENTE_RESTRINGIDO(:SES.TIPO_IDEN,:SES.NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,:NOVEDADES,'S');
   
     -- mabo 20/02/2019 se coloca en comentarios
              -- inicio
              /*IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF; */
              -- final
              -- MABO COI 15006 inicio 20/02/2019   
              -- Se adicionan lineas   
              IF ESTA = '1' THEN
   	             MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
   	          ELSIF ESTA = '2' THEN
    	           MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
   	          END IF;
              -- MABO COI 15006 fin
   END IF;
 EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
 END;  	
--break;
    
/*    MOSTRAR_MENSAJE('NOV: '||:NOVEDADES||
                    ' CDGO AMP: '||:AMP.APR_CDGO_AMPRO||
                    ' LIMITACION: '||:AMP.APR_LMTCION_TPO
                    ,'I',FALSE);*/

    IF :NOVEDADES = :GLOBAL.NOVEDAD_INGRESO THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          IF :REN_FCHA_NVDAD IS NOT NULL AND
             :POLIZA_RETIRO = :SES_NMRO_PLZA AND
             TO_CHAR(:PERIODO_RETIRO, 'MMYYYY') = :GLOBAL.PERIODO THEN
            MOSTRAR_MENSAJE('Esta ingresando de nuevo una solicitud ya retirada. Borre la novedad de retiro y proceda a ingresarla al seguro','E',TRUE);
          ELSIF :REN_FCHA_NVDAD IS NOT NULL THEN
            SET_ALERT_PROPERTY('MSG_PREGUNTA',
                               ALERT_MESSAGE_TEXT,
                               'Está intentando ingresar una solicitud ya retirada.' ||
                               ' Desea Continuar ?');
            N := SHOW_ALERT('MSG_PREGUNTA');
            IF N = ALERT_BUTTON1 THEN
            	-- verificar fecha de novedad mantis 55289 GGM. 13/06/2017 CUANDO INGRESAN CUOTA DE ADMON
                PRC_VALIDA_FECHA; 
                INGRESO_SEGURO;
            END IF;
          ELSE
            	-- verificar fecha de novedad mantis 55289 GGM. 13/06/2017 CUANDO INGRESAN CUOTA DE ADMON
              PRC_VALIDA_FECHA;
              INGRESO_SEGURO;
          END IF;
        ELSE
          MOSTRAR_MENSAJE('El ingreso al seguro debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_RETIRO THEN
    -- Se quita esta validación ya se solo se deben mirar los que entan siniestrados y 
    -- queda pendiente verificar si se presenta de nuevo el caso para hacer el ajuste en la función.
      IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        BEGIN
          /*IF PERTENECE_SEGUNDA_FECHA(:SES_NMRO_PLZA,
                                     :PARAMETER.P_CODIGO_CLASE,
                                     :PARAMETER.P_CODIGO_RAMO) = 'N' THEN*/
            RETIRO_SEGURO;
            -- mantis 66956  29/08/2018 GGM. se valida si retiro todos los amparos si se retira el amparo básico.
            SELECT COUNT(8)
              INTO EXISTE
              FROM RSGOS_VGNTES
             WHERE RVI_NMRO_ITEM = :SOLICITUD
               AND NOT EXISTS (SELECT * FROM RSGOS_VGNTES_AMPRO
                               WHERE RVA_NMRO_ITEM = RVI_NMRO_ITEM
                                 AND RVA_CDGO_AMPRO = '01');                                
            IF NVL(EXISTE,0) > 0 THEN
              VALIDA_RETIRO;
            END IF;
         /* ELSE
            MOSTRAR_MENSAJE('La póliza a la cual pertenece la solicitud está parametrizada para la segunda fecha de pago. No puede realizar el retiro hasta tanto no se haya generado el cierre de indemnizaciones de la segunda fecha de pago','E',TRUE);
          END IF;*/
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE(SQLERRM, 'E', TRUE);
        END;
      ELSE
        MOSTRAR_MENSAJE('El retiro del seguro debe hacerse desde el módulo de Operación.','E',TRUE);
      END IF;
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_AUMENTO THEN
    	
    	IF :AMP.APR_LMTCION_TPO = 'S' THEN
    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;
    	
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
      	 --DAP. 11/06/2009  se debe incluir la validacion para el valor del aumento. Esta dejando bajar a 0.
      	IF :RAV.NUEVO_VALOR = 0 AND :rav.rvl_cncpto_vlor <> '02' THEN 
      	   MOSTRAR_MENSAJE('No puede hacer Aumento Bajando el valor asegurado a 0.','E',TRUE);	
      	   RETURN;
       	END IF;
      	---Hasta Aqui DAP- 11/06/2009.
        IF :RAV.RVL_VLOR != 0 or
           (:RAV.RVL_VLOR = 0 and :rav.rvl_cncpto_vlor = '02') THEN
          AUMENTO_SEGURO;
        ELSE
        	MOSTRAR_MENSAJE('La solicitud no se encuentra asegurada11. No puede hacer Aumento de Valor Asegurado.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_CAMBIO THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          SHOW_WINDOW('PAGE_2');
          SHOW_VIEW('CG$PAGE_2');
          :DRC.DIV_PLTCA_INMBLE := :SES.DIV_PLTCA;
          :DRC.NOMBRE_CIUDAD := :SES.NOM_CDAD;
          :DRC.DIRECCION := :SES.SES_DRCCION;
          :DRC.ESTRATO_INMBLE := :SES.ESTRTO;
          :DRC.DI_AREA := :SES.DI_AREA;
          GO_ITEM('DRC.DIV_PLTCA_INMBLE');
        ELSE
          MOSTRAR_MENSAJE('El cambio de Inmueble debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
      ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_DEVOLUCION THEN
      	
 	    /*	IF :AMP.APR_LMTCION_TPO = 'S' THEN
      		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
      	END IF;*/

        IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
          SHOW_WINDOW('PAGE_5');
          SHOW_VIEW('CG$PAGE_5');
          GO_ITEM('DEV.DEVOLUCION');
        ELSE
          MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
        END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_CESION THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        	
        	-- inicia cambio 
        	
          SHOW_WINDOW('PAGE_4');
          SHOW_VIEW('CG$PAGE_4');
          :ANT_AGENCIA      := :SES_NMRO_PLZA;
          :DSP_AGNCIA_ANT   := :NOMBRE_POLIZA;
          :NUEVA_AGENCIA    := NULL;
          :DSP_AGNCIA_NUEVA := NULL;
          GO_ITEM('POL.NUEVA_AGENCIA');
        ELSE
          MOSTRAR_MENSAJE('La cesión de Contratos debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_REINGRESO THEN
    	IF :AMP.APR_LMTCION_TPO = 'S' THEN
    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;

      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        BEGIN
        	/*
        	
        	Se debe verificar que el reingreso no sea mayor de un año después del retiro del seguro.
        	F Rey R.  Enero 8 /2015.        	
        	
        	  */
        	  
        	  If VALIDA_ESTUVO_ASEGURADA = 0 and :AMP.APR_CDGO_AMPRO = '13' then
        	  	 Mostrar_Mensaje ('La solicitud no estuvo asegurada por este amparo.','E',TRUE);
        	  end if;	
        	   	
        	   If Reingreso_Menor_Doce_Meses (:AMP.APR_CDGO_AMPRO) = 1
        	   	  Then
        	   	   -- VERIFICA SI SE RETIRO AUTOMATICAMENTE POR CUMPLIR LIMITE DE COBERTURA. POR REGLA DE NEGOCIO NO SE PUEDE REINGRESAR.
        	   	    -- SPPC. 23/09/2021
        	        BEGIN
                     SELECT 'S'
                       INTO V_RETIRO_AUTOMATICO
                       FROM RETIROS_SEGURO_COBERTURA
                      WHERE SOLICITUD =  :SOLICITUD	;
                      
                      
                      MOSTRAR_MENSAJE('No se puede realizar el reingreso al seguro, la solicitud fue retirada automáticamente por cumplir límite de cobertura','E',TRUE);
        	        EXCEPTION
        	        	 WHEN NO_DATA_FOUND THEN
        	        Begin
        	        				MOSTRAR_MENSAJE('ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO','E',FALSE);	
							             PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(:AMP.APR_CDGO_AMPRO,:SOLICITUD,:SES_NMRO_PLZA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,
							          																					 :PARAMETER.P_CODIGO_COMPAÑIA, :PARAMETER.P_CODIGO_SUCURSAL,:SES.SES_DSTNO_INMBLE, :DIV_PLTCA,
							          																					 :GLOBAL.NOVEDAD_REINGRESO,:PARAMETER.P_CODIGO_MODULO,:PARAMETER.P_CODIGO_USUARIO,:GLOBAL.PERIODO);
							               BEGIN 
			                         PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_REINGRESO);
			                         COMMIT;
							                 GO_BLOCK('AMP');
							                 GO_RECORD('1');
							                 GO_BLOCK('SLC');
							                 DO_KEY('NEXT_ITEM');
							                 GO_BLOCK('SLC');          																					 
							          	     mostrar_mensaje('Reingreso al seguro realizado.','I',false);
							          	   EXCEPTION
			                	       WHEN OTHERS THEN
			                  	       mostrar_mensaje('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
			                       END; 
							        	EXCEPTION
							        		WHEN OTHERS THEN
							        		  MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
							        	END;
							      WHEN OTHERS THEN
							           MOSTRAR_MENSAJE('No se puede realizar el reingreso al seguro, la solicitud fue retirada automáticamente por cumplir límite de cobertura','E',TRUE);
							    END;
        	   Else 
                Mostrar_Mensaje ('El Reingreso No Puede Ser Después de más de Un Año del Retiro.','E',TRUE);        	   	
        	   End If;
        END;   
        ELSE
          MOSTRAR_MENSAJE('El reingreso al seguro debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_MODIFICACION THEN

      	IF :AMP.APR_LMTCION_TPO = 'S' THEN
      		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
      	END IF;
      	
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :RAV.RVL_VLOR != 0 THEN
          IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          	 :DRC2.DIV_POLITICA := :SES.DIV_PLTCA;
          	 :DRC2.NOM_CIUDAD   := :SES.NOM_CDAD;
          	 :DRC2.DIRECCION    := :SES.SES_DRCCION;
          	 :DRC2.ESTRATO      := :SES.ESTRTO;
          	 :DRC2.DI_AREA      := :SES.DI_AREA;
          	 SHOW_WINDOW('PAGE_2');
             SHOW_VIEW('CG$PAGE_6');
             GO_ITEM('DRC2.DIV_POLITICA');
          ELSE
            MOSTRAR_MENSAJE('La Modificación de Datos debe hacerse desde el módulo de Operación.','E',TRUE);
          END IF;
        ELSE
          MOSTRAR_MENSAJE('La solicitud no se encuentra asegurada. No puede hacer modifcación de datos del seguro.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSIF :NOVEDADES = 10 THEN
      	
     	IF :AMP.APR_LMTCION_TPO = 'S' THEN
     		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;
   	
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        SHOW_WINDOW('PAGE_4');
        SHOW_VIEW('CG$PAGE_7');
        GO_ITEM('DEVO.AGENCIA');
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
	    ELSIF :NOVEDADES = 15 THEN
	      	
	    	IF :AMP.APR_LMTCION_TPO = 'S' THEN
	    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
	    	END IF;
	
	      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
	        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
	          RETIRO_SEGURO_CUOTA;
	        ELSE
	          MOSTRAR_MENSAJE('El retiro del seguro de la cuota debe hacerse desde el módulo de Operación.','E',TRUE);
	        END IF;
	      ELSE
	        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
	      END IF;
    ELSIF :NOVEDADES = 17 THEN
     	IF :AMP.APR_LMTCION_TPO = 'S' THEN
    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;

      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        	 	 begin
          	 	   select di_direccion 
          	 	     into V_DIRECCION
 	 	               from direcciones
 	 	              where di_solicitud = :ses_nmro
 	 	                and di_tpo_drccion = 'R';
 	 	           mostrar_mensaje('La dirección de riesgo existe. Si requiere actualizarla ingrese por la novedad de modificación de datos.','E',FALSE);
 	           exception when no_data_found then 
                 SHOW_WINDOW('PAGE_8');
                 SHOW_VIEW('CG$PAGE_8');
                 GO_ITEM('DIR.DI_DIVPOL_CODIGO');
                 IF :DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL THEN
      	           COMMIT;
      	           MOSTRAR_MENSAJE('El ingreso de la dirección fue realizada.','E',false);
                 ELSE
                   GO_ITEM('DIR.DI_DIVPOL_CODIGO');	
                 END IF;
             end;

        ELSE
          MOSTRAR_MENSAJE('El ingreso de la dirección de riesgo debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSE
      MOSTRAR_MENSAJE('No ha escogido el tipo de novedad que desea realizar. ','E',TRUE);
    END IF;
  ELSE
    IF :NOVEDADES = :GLOBAL.NOVEDAD_CESION THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          SHOW_WINDOW('PAGE_4');
          SHOW_VIEW('CG$PAGE_4');
          :ANT_AGENCIA      := :SES_NMRO_PLZA;
          :DSP_AGNCIA_ANT   := :NOMBRE_POLIZA;
          :NUEVA_AGENCIA    := NULL;
          :DSP_AGNCIA_NUEVA := NULL;
          GO_ITEM('POL.NUEVA_AGENCIA');
        ELSE
          MOSTRAR_MENSAJE('La cesión de Contratos debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSE
      MOSTRAR_MENSAJE('La póliza de la solicitud no está vigente, no se permite hacer ninguna novedad','E',TRUE);
    END IF;
  END IF;
  :GLOBAL.SOLICITUD := NULL;
  :GLOBAL.NOVEDAD_INGRESO      := '01';
  :GLOBAL.NOVEDAD_RETIRO       := '02';
  :GLOBAL.NOVEDAD_AUMENTO      := '04';
  :GLOBAL.NOVEDAD_REINGRESO    := '05';
  :GLOBAL.NOVEDAD_DEVOLUCION   := '09';
  :GLOBAL.NOVEDAD_CAMBIO       := '07';
  :GLOBAL.NOVEDAD_MODIFICACION := '03';
  :GLOBAL.NOVEDAD_CESION       := '06';
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L13936-L13959 | VALIDA_ESTUVO_ASEGURADA
FUNCTION VALIDA_ESTUVO_ASEGURADA RETURN number IS

existe number;

BEGIN
	
		select count(*)
		into existe
		from Rsgos_Rcbos_Nvdad
		where REN_NMRO_ITEM = :Slc.Solicitud 
		and REN_TPO_NVDAD = '02' -- retiro
		and REN_CDGO_AMPRO = '13'; -- amparo CP
	
	If existe > 0
  	 Then Return (1);
     Else Return (0);
     End If;
     
	exception when others then
		
   Mostrar_Mensaje ('Error en funcion VALIDA_ESTUVO_ASEGURADA, por favor validar','E',TRUE);
  
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L13666-L13688 | REINGRESO_MENOR_DOCE_MESES
FUNCTION Reingreso_Menor_Doce_Meses (amparo varchar2) RETURN Number IS

  Fecha_Retiro    Date;
  Dias            Number;
BEGIN
  
  Select  Max(Rrn.Ren_Fcha_Mdfccion)
    Into  Fecha_Retiro
    From  Rsgos_Rcbos_Nvdad Rrn
   Where  Rrn.Ren_Cdgo_Ampro  = amparo
     And  Rrn.Ren_Nmro_Item   = :Slc.Solicitud     
     And  Rrn.Ren_Tpo_Nvdad   = '02'; -- Retiro   
    
    
  Dias := Sysdate - Fecha_Retiro;
  
  If Dias < 365
  	 Then Return (1);
     Else Return (0);
  End If;  	  
  
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L4073-L4809 | INGRESO_SEGURO
PROCEDURE INGRESO_SEGURO IS

  CURSOR C_CONCEPTOS IS
    SELECT *
      FROM RSGOS_VGNTES_AVLOR 
     WHERE RVL_NMRO_ITEM = :SOLICITUD
       AND RVL_CDGO_AMPRO = '01';

  R_CONCEPTOS C_CONCEPTOS%ROWTYPE;
  RECHAZO     VARCHAR2(3);
  DESCRIPCION VARCHAR2(1000);
  MENSAJE     VARCHAR2(2000) := NULL;
  CERTIFICADO NUMBER(10);
  N           NUMBER;
  ENTRO       NUMBER;
  TIPO        VARCHAR2(1);
  DIREC       VARCHAR2(20);
  FECHA       DATE;
  CIUDAD      VARCHAR2(30);
  COD_CODAZZI NUMBER;
  ING_CUOTA   VARCHAR2(1);
  MENSAJE_INF	VARCHAR2(500);
  V_ASEGURADO NUMBER;
  EXTRACTO	  NUMBER;
  Estado_Cierre Date;
  V_TIPO_AUMENTO  VARCHAR2(4);
  V_PORCENTAJE    NUMBER;
  V_IVA_COMERCIAL VARCHAR2(10);
  EXISTE      NUMBER;
  
BEGIN
  ENTRO := 0;
  GO_BLOCK('RAV');
  GO_RECORD('1');
  
  --VALIDAR_SEGURO(:SOLICITUD, :RVL_CNCPTO_VLOR);  DAP-04/08/2009 SE ESTABA PRESENTANDO DOBLE INGRESO EN ADICIONALES.
  IF :RVL_CNCPTO_VLOR <> '02' THEN 
     VALIDAR_SEGURO(:SOLICITUD, :AMP.APR_CDGO_AMPRO);
  END IF;
  SYNCHRONIZE;
  RECHAZO := NULL;

  -- 01/2019 Se actualiza la fecha, para que tome minutos y segundos
  --INICIO MABO
  FECHA   := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
  -- FIN MABO
  IF :FECHA_NVDAD >= ADD_MONTHS(SYSDATE,-12) THEN
  --	 MOSTRAR_MENSAJE('I. La fecha de la novedad no puede ser menor a doce meses ','E',TRUE);  		
  --END IF;
  IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN  
    LOOP
      IF :RVL_CNCPTO_VLOR = '02' AND :NUEVO_VALOR = 0 THEN
        NULL;
      ELSE
        IF :AMP.APR_CDGO_AMPRO != '01' and :RVL_VLOR != 0 THEN
          rechazo := 21;
        end if;
                
        IF ENTRO = 0 THEN

          BEGIN
          PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                        :GLOBAL.NOVEDAD_INGRESO,
                        :SOLICITUD,
                        :SES.SES_NMRO_PLZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :AMP.APR_CDGO_AMPRO,
                        :FECHA_NVDAD,
                        CERTIFICADO,
                        :RVL_CNCPTO_VLOR,
                        :NUEVO_VALOR,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :AMP.APR_TPO_AMPRO,
                        RECHAZO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_MODULO,
                        :PARAMETER.P_CODIGO_USUARIO,
                        MENSAJE_INF,
                        V_ASEGURADO,
                        'N',
                        :SES_DSTNO_INMBLE,
                        :DIV_PLTCA,'S',null,null);
          EXCEPTION
          	WHEN OTHERS THEN
          	   MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
          END;

      END IF;

        IF RECHAZO IS NOT NULL THEN
          BEGIN
            SELECT RCN_TPO_CDGO, RCN_DSCRPCION
              INTO TIPO, DESCRIPCION
              FROM RCHZOS_NVDDES
             WHERE RCN_CDGO = RECHAZO AND
                   RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
          END;

						         IF TIPO = 'E' THEN
						          	
							          	 MOSTRAR_MENSAJE('No se puede realizar el ingreso al seguro. ' ||
                            DESCRIPCION,
                            'E',
                            FALSE);
            								MENSAJE := 'ERROR';			
						          ELSE
								  
								  
														    IF :AMP.APR_CDGO_AMPRO = 13 THEN
													          											IF RECHAZO = '108' OR RECHAZO = '109' THEN
																		          												    SET_ALERT_PROPERTY('MSG_PREGUNTA',
																                                					ALERT_MESSAGE_TEXT,
																                                					DESCRIPCION);
																              														N := SHOW_ALERT('MSG_PREGUNTA');
																              														IF N = ALERT_BUTTON1 THEN
																              																  SET_ALERT_PROPERTY('MSG_PREGUNTA',
																													                      ALERT_MESSAGE_TEXT,
																													                      '¿Esta seguro que desea continuar?');
																													                      N := SHOW_ALERT('MSG_PREGUNTA');
																													                      				IF N = ALERT_BUTTON1 THEN
																													                      					MENSAJE := 'CP';
																													                      				ELSE
																													                      					MENSAJE := 'ERROR';
																													                      					EXIT;
																													                      				END IF;
																													                      
																              														ELSE
																              															MENSAJE := 'ERROR';
																              															EXIT;
																              														END IF;	
													          											ELSE
																					          											MOSTRAR_MENSAJE(
																							                            DESCRIPCION,
																							                            'E',
																							                            FALSE);
																							                            MENSAJE := 'ERROR';
																							            								EXIT;	
																  END IF;			
							          				ELSE	
								  
									            SET_ALERT_PROPERTY('MSG_PREGUNTA',
									                               ALERT_MESSAGE_TEXT,
									                               'No se puede realizar el ingreso al seguro. ' ||
									                               DESCRIPCION || ' Desea Continuar?');
									            N := SHOW_ALERT('MSG_PREGUNTA');
									            IF N = ALERT_BUTTON2 THEN
									              MENSAJE := 'NO DESEA CONTINUAR';
									              EXIT;
									            END IF;
 												END IF;
						          END IF;
						          
						          
						          
          MENSAJE := 'NO';
          IF :FECHA_NVDAD >= (ADD_MONTHS(SYSDATE,-12))  THEN
            SET_ALERT_PROPERTY('MSG_PREGUNTA',
                               ALERT_MESSAGE_TEXT,
                               'Desea Rechazar la novedad? ');
            N := SHOW_ALERT('MSG_PREGUNTA');
          END IF;
          IF N = ALERT_BUTTON1 THEN
            MENSAJE := NULL;
            BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                               :PARAMETER.P_CODIGO_CLASE,
                               :PARAMETER.P_CODIGO_RAMO,
                               CERTIFICADO);
                               
            IF CERTIFICADO IS NULL OR CERTIFICADO = 0 THEN
            	
            	 BEGIN
                 SELECT CER_SEQ.NEXTVAL INTO CERTIFICADO
                   FROM DUAL;
               /*TRAE EL NUMERO QUE DEBE SALIR EN EL EXTRACTO DE CUENTA*/
                 BEGIN
                   SELECT CSE_NMRO_EXTRCTO INTO EXTRACTO
                     FROM CNSCTVOS_EXTRCTOS;
                 EXCEPTION
                   WHEN NO_DATA_FOUND THEN
                      MENSAJE := 'NO EXISTE NUMERACION PARA LOS EXTRACTOS';
                      RETURN;  
                   WHEN OTHERS THEN
                      MENSAJE := 'ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS';
                      RETURN;
                 END;
              END;
          
              BEGIN
            	  
                INSERT INTO CRTFCDOS
                 SELECT CERTIFICADO, POL_NMRO_PLZA,POL_CDGO_CLSE,POL_RAM_CDGO,POL_CLSE_CRTFCDO,
                 POL_CDGO_CIASGRO,POL_CDGO_MNDA,'1',POL_PRS_NMRO_IDNTFCCION,
                 POL_PRS_TPO_IDNTFCCION,30,LAST_DAY(TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY')),
                 SYSDATE,TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY'),POL_TPO_PRDCCION,'00',
                 POL_CMBIO,100,100,POL_PRCNTJE_IVA,POL_PRCNTJE_CMSION,'I',
                 POL_GSTOS_EXPDCION,POL_VLOR_CMSION,POL_VLOR_PRMA_NTA,
                 POL_VLOR_PRMA_TTAL,0,POL_VLO_ASEGRBLE,POL_VLOR_IVA,:PARAMETER.P_CODIGO_USUARIO,
                 0,0,SYSDATE,0,0,NULL,TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY'),POL_VLOR_PRMA_TTAL
                 FROM PLZAS 
                 WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE
                   AND POL_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO;
                   
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                   null;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error al insertar el certificado de la póliza '||sqlerrm,'E',TRUE);
              END;

              UPDATE PLZAS 
                 SET POL_NMRO_CRTFCDO = CERTIFICADO
               WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA
                 AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE
                 AND POL_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO;
                 
            END IF;

            INSERTA_RECHAZO(CERTIFICADO,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            RECHAZO,
                            0,
                            '0',
                            :SOLICITUD,
                            :PARAMETER.P_CODIGO_USUARIO,
                            MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MENSAJE := 'ERROR';
              MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
              EXIT;
            ELSE
              MENSAJE := 'RECHAZO';
            END IF;
            EXIT;
          ELSE
            IF TIPO != 'E' THEN
              MENSAJE := NULL;
               IF CERTIFICADO IS NULL OR CERTIFICADO = 0 THEN
		            	 BEGIN
		                 SELECT CER_SEQ.NEXTVAL INTO CERTIFICADO
		                   FROM DUAL;
		               /*TRAE EL NUMERO QUE DEBE SALIR EN EL EXTRACTO DE CUENTA*/
		                 BEGIN
		                   SELECT CSE_NMRO_EXTRCTO INTO EXTRACTO
		                     FROM CNSCTVOS_EXTRCTOS;
		                 EXCEPTION
		                   WHEN NO_DATA_FOUND THEN
		                      MENSAJE := 'NO EXISTE NUMERACION PARA LOS EXTRACTOS';
		                      RETURN;  
		                   WHEN OTHERS THEN
		                      MENSAJE := 'ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS';
		                      RETURN;
		                 END;
		              END;
		          
		              BEGIN
		            	  
		                INSERT INTO CRTFCDOS
		                 SELECT CERTIFICADO, POL_NMRO_PLZA,POL_CDGO_CLSE,POL_RAM_CDGO,POL_CLSE_CRTFCDO,
		                 POL_CDGO_CIASGRO,POL_CDGO_MNDA,'1',POL_PRS_NMRO_IDNTFCCION,
		                 POL_PRS_TPO_IDNTFCCION,30,LAST_DAY(TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY')),
		                 SYSDATE,TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY'),POL_TPO_PRDCCION,'00',
		                 POL_CMBIO,100,100,POL_PRCNTJE_IVA,POL_PRCNTJE_CMSION,'I',
		                 POL_GSTOS_EXPDCION,POL_VLOR_CMSION,POL_VLOR_PRMA_NTA,
		                 POL_VLOR_PRMA_TTAL,0,POL_VLO_ASEGRBLE,POL_VLOR_IVA,:PARAMETER.P_CODIGO_USUARIO,
		                 0,0,SYSDATE,0,0,NULL,TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY'),POL_VLOR_PRMA_TTAL
		                 FROM PLZAS 
		                 WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA
		                   AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE
		                   AND POL_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO;
		                   
		              EXCEPTION
		                WHEN DUP_VAL_ON_INDEX THEN
		                   null;
		                WHEN OTHERS THEN
		                  MOSTRAR_MENSAJE('Error al insertar el certificado de la póliza '||sqlerrm,'E',TRUE);
		              END;
		
		              UPDATE PLZAS 
		                 SET POL_NMRO_CRTFCDO = CERTIFICADO
		               WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA
		                 AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE
		                 AND POL_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO;
	
               END IF;

					 		 -- MABO 01/2019 se coloca una variable global que nos indica    
							 -- si la cuota, se adiciona sola, para tenerla encuenta
							 -- como aumento
						   --INICIO MABO           
						   IF :GLOBAL.CONTADOR = 1 THEN
						      :GLOBAL.NOVEDAD_INGRESO := '04';
						   END IF;
						   --FIN MABO
					              
               PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                        :SES.SES_NMRO_PLZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                         FECHA,--:FECHA_NVDAD,  MABO /01/2019 se cambia para que guarde los minutos segundos
                        :AMP.APR_CDGO_AMPRO,
                        :RVL_CNCPTO_VLOR,
                        0,
                        CERTIFICADO,
                        :NUEVO_VALOR,
                        :GLOBAL.NOVEDAD_INGRESO,
                        ENTRO,
                        :PARAMETER.P_CODIGO_MODULO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_USUARIO,
                        'NO',
                        'SI',
                        :GLOBAL.PERIODO,
                        NULL,
                        NULL,
                        'N');
                        
           	  IF MENSAJE IS NULL AND :AMP.APR_CDGO_AMPRO = 13 THEN
								PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(:SOLICITUD,
																												:AMP.APR_CDGO_AMPRO,
																												:SLC.CHK_IVA);
							END IF;         
                        
                        
              IF MENSAJE LIKE '%restringido%' THEN
              	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
              	 MENSAJE := NULL;
              END IF;
              IF ENTRO = 0 THEN
                insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                   to_char(sysdate),
                                   :AMP.APR_CDGO_AMPRO,
                                   :PARAMETER.P_CODIGO_RAMO,
                                   TO_CHAR(:SOLICITUD),
                                   TO_CHAR(:SES.SES_NMRO_PLZA),
                                   :GLOBAL.NOVEDAD_INGRESO,
                                   NULL,
                                   NULL,
                                   NULL,
                                   NULL,
                                   'RIVN_VLOR_DFRNCIA',
                                   TO_CHAR(:RVL_VLOR),
                                   TO_CHAR(:NUEVO_VALOR),
                                   :PARAMETER.P_CODIGO_MODULO,
                                   :PARAMETER.P_CODIGO_USUARIO,
                                   SYSDATE,
                                   'Pasa el límite permitido',
                                   MENSAJE);
              END IF;
              ENTRO   := 1;
              RECHAZO := NULL;
            ELSE
              EXIT;
            END IF;
          END IF;
        ELSE
          :SYSTEM.MESSAGE_LEVEL := 0;
            IF CERTIFICADO IS NULL OR CERTIFICADO = 0 THEN
            	
            	 BEGIN
                 SELECT CER_SEQ.NEXTVAL INTO CERTIFICADO
                   FROM DUAL;
               /*TRAE EL NUMERO QUE DEBE SALIR EN EL EXTRACTO DE CUENTA*/
                 BEGIN
                   SELECT CSE_NMRO_EXTRCTO INTO EXTRACTO
                     FROM CNSCTVOS_EXTRCTOS;
                 EXCEPTION
                   WHEN NO_DATA_FOUND THEN
                      MENSAJE := 'NO EXISTE NUMERACION PARA LOS EXTRACTOS';
                      RETURN;  
                   WHEN OTHERS THEN
                      MENSAJE := 'ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS';
                      RETURN;
                 END;
              END;
          
              BEGIN
            	  
                INSERT INTO CRTFCDOS
                 SELECT CERTIFICADO, POL_NMRO_PLZA,POL_CDGO_CLSE,POL_RAM_CDGO,POL_CLSE_CRTFCDO,
                 POL_CDGO_CIASGRO,POL_CDGO_MNDA,'1',POL_PRS_NMRO_IDNTFCCION,
                 POL_PRS_TPO_IDNTFCCION,30,LAST_DAY(TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY')),
                 SYSDATE,TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY'),POL_TPO_PRDCCION,'00',
                 POL_CMBIO,100,100,POL_PRCNTJE_IVA,POL_PRCNTJE_CMSION,'I',
                 POL_GSTOS_EXPDCION,POL_VLOR_CMSION,POL_VLOR_PRMA_NTA,
                 POL_VLOR_PRMA_TTAL,0,POL_VLO_ASEGRBLE,POL_VLOR_IVA,:PARAMETER.P_CODIGO_USUARIO,
                 0,0,SYSDATE,0,0,NULL,TO_DATE('01'||:GLOBAL.PERIODO,'DDMMYYYY'),POL_VLOR_PRMA_TTAL
                 FROM PLZAS 
                 WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE
                   AND POL_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO;
                   
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                   null;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error al insertar el certificado de la póliza '||sqlerrm,'E',TRUE);
              END;

              UPDATE PLZAS 
                 SET POL_NMRO_CRTFCDO = CERTIFICADO
               WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA
                 AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE
                 AND POL_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO;


            END IF;
          
          BEGIN
            -- MABO 01/2019 se coloca una variable global que nos indica    
            -- si la cuota, se adiciona sola, para tenerla encuenta
            -- como aumento
            --INICIO MABO 
             IF :GLOBAL.CONTADOR = 1 THEN
   	           :GLOBAL.NOVEDAD_INGRESO := '04';
             END IF;
             --FIN MABO
             PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                      :SES.SES_NMRO_PLZA,
                      :PARAMETER.P_CODIGO_CLASE,
                      :PARAMETER.P_CODIGO_RAMO,
                      :PARAMETER.P_CODIGO_SUCURSAL,
                      :PARAMETER.P_CODIGO_COMPAÑIA,
                       FECHA,--:FECHA_NVDAD,  MABO 01/2019 se cambio fecha, para que tome, minutos y segundos
                      :AMP.APR_CDGO_AMPRO,
                      :RVL_CNCPTO_VLOR,
                      0,
                      CERTIFICADO,
                      :NUEVO_VALOR,
                      :GLOBAL.NOVEDAD_INGRESO,
                      ENTRO,
                      :PARAMETER.P_CODIGO_MODULO,
                      MENSAJE,
                      :PARAMETER.P_CODIGO_USUARIO,
                      'NO',
                      'SI',
                      :GLOBAL.PERIODO,
                      NULL,
                      NULL,
                      'N');
                      
              IF MENSAJE IS NULL AND :AMP.APR_CDGO_AMPRO = 13 THEN
								PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(:SOLICITUD,
																												:AMP.APR_CDGO_AMPRO,
																												:SLC.CHK_IVA);
							END IF;         
                      
              IF MENSAJE LIKE '%restringido%' THEN
              	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
              	 MENSAJE := NULL;
              END IF;                      
 
          EXCEPTION
            WHEN OTHERS THEN
              message('Sali de Novedades' || SQLERRM);
              MENSAJE := 'Error';
          END;
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
            EXIT;
          END IF;
        END IF;
      END IF;

      IF MENSAJE IS NULL THEN
        IF :RVL_CNCPTO_VLOR = '02' THEN
          BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                             :PARAMETER.P_CODIGO_CLASE,
                             :PARAMETER.P_CODIGO_RAMO,
                             CERTIFICADO);
          
          -- MANTIS 76421 GGM 20/08/2019 
          DELETE NVDDES_CTA
           WHERE NVC_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
             AND NVC_NMRO_ITEM = :SOLICITUD
             AND NVC_NMRO_PLZA = :SES.SES_NMRO_PLZA
             AND NVC_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
             AND NVC_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
             AND NVC_TPO_NVDAD  = '01'
             AND NVC_FCHA_NVDAD = :FECHA_NVDAD;
             
          BEGIN
            INSERT INTO NVDDES_CTA
                   (NVC_CDGO_AMPRO,
                    NVC_NMRO_ITEM,
                    NVC_NMRO_PLZA,
                    NVC_CLSE_PLZA,
                    NVC_RAM_CDGO,
                    NVC_TPO_NVDAD,
                    NVC_FCHA_NVDAD,
                    NVC_NMRO_CRTFCDO,
                    NVC_USRIO,
                    NVC_FCHA_ACTLZCION)
              VALUES
                   (:AMP.APR_CDGO_AMPRO,
                    :SOLICITUD,
                    :SES.SES_NMRO_PLZA,
                    :PARAMETER.P_CODIGO_CLASE,
                    :PARAMETER.P_CODIGO_RAMO,
                    :GLOBAL.NOVEDAD_INGRESO,
                    :FECHA_NVDAD,
                    CERTIFICADO,
                    :PARAMETER.P_CODIGO_USUARIO,
                    SYSDATE);
          EXCEPTION
          	-- MABO 03/01/2019 VALORES REPORTE NOVEDADES
            -- VALIDAR CONCEPTO SOLO DE CUOTA DE UN SOLO REGISTRO
            -- ADICIONAR DUP_VAL_ON_INDEX
          	WHEN DUP_VAL_ON_INDEX THEN
          	 UPDATE NVDDES_CTA SET  NVC_FCHA_ACTLZCION = SYSDATE,
          	                        NVC_USRIO = :PARAMETER.P_CODIGO_USUARIO 
          	  WHERE NVC_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                    NVC_NMRO_ITEM =:SOLICITUD AND
                    NVC_NMRO_PLZA =:SES.SES_NMRO_PLZA AND
                    NVC_CLSE_PLZA =:PARAMETER.P_CODIGO_CLASE AND
                    NVC_RAM_CDGO =:PARAMETER.P_CODIGO_RAMO AND
                    NVC_TPO_NVDAD =:GLOBAL.NOVEDAD_INGRESO AND
                    NVC_FCHA_NVDAD =:FECHA_NVDAD AND
                    NVC_NMRO_CRTFCDO =CERTIFICADO;
          	  -- FIN MABO
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error actualizando la novedad de ingreso de cuota. ' ||SQLERRM,'E',TRUE);
          END;
        END IF;
      END IF;

      IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
        EXIT;
      ELSE
        ENTRO   := 1;
        RECHAZO := NULL;
        NEXT_RECORD;
      END IF;
    END LOOP;
    
    IF MENSAJE IS NULL THEN
    
      IF :GLOBAL.DESTINO != :SES_DSTNO_INMBLE THEN
        UPDATE SLCTDES_ESTDIOS
           SET SES_DSTNO_INMBLE = :SES_DSTNO_INMBLE
         WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización del destino del inmueble.','E',TRUE);
        END IF;
      END IF;
      
      IF :GLOBAL.TIPO != :SES_TPO_INMBLE THEN
        UPDATE SLCTDES_ESTDIOS
           SET SES_TPO_INMBLE = :SES_TPO_INMBLE
         WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización del tipo del inmueble.','E',TRUE);
        END IF;
      END IF;
      
      --IF :DIRECCION2 = :SES_DRCCION AND :AMP.APR_CDGO_AMPRO = '01' THEN
        BEGIN
          SELECT RTRIM(SUBSTR(PAR_RFRNCIA,1,6))
            INTO COD_CODAZZI
            FROM PRMTROS
           WHERE PAR_MDLO = '6' AND PAR_CDGO = '3'
             AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
             AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA;
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
          
        END;
        
        BEGIN
          INSERT INTO DIRECCIONES
          VALUES
            (:SOLICITUD,
             'R',
             :SES_DRCCION,
             :DIV_PLTCA,
             :PARAMETER.P_CODIGO_USUARIO,
             SYSDATE,
             NULL,NULL,:ESTRTO,
             :SES.DI_AREA);
          IF SQL%NOTFOUND THEN
            MOSTRAR_MENSAJE('No insertó la dirección de riesgo', 'E', TRUE);
          END IF;
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
             IF :GLOBAL.UPD_DIR = '1' THEN
             	   UPDATE DIRECCIONES D
								    SET D.DI_DIRECCION  = :SES_DRCCION,
								        DI_DIVPOL_CODIGO = :SES.DIV_PLTCA,
								        D.DI_ESTRTO     = :SES.ESTRTO,
								        D.DI_AREA       = :SES.DI_AREA
								 WHERE D.DI_SOLICITUD   = :SOLICITUD
								   AND D.DI_TPO_DRCCION = 'R';
						 END IF;
            NULL;
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('No insertó la dirección de riesgo ' ||sqlerrm,'E',TRUE);
        END;
       
        BEGIN
          PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_INGRESO);
          
          IF :AMP.APR_CDGO_AMPRO  = '01' THEN
	          SELECT COUNT(8)
	            INTO EXISTE
	            FROM DATOS_CONTRATOS
	           WHERE SOLICITUD = :SOLICITUD;
	          
		        IF NVL(EXISTE,0) = 0 THEN
		          IF :SES_DSTNO_INMBLE = 'C' THEN	
		          	BEGIN
		          	  SELECT PAR_VLOR2
		          	    INTO V_TIPO_AUMENTO 
		          	    FROM PRMTROS P
		               WHERE PAR_CDGO = '2' 
		                 AND PAR_MDLO = '2' 
		                 AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
		                 AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA
		                 AND PAR_VLOR1 = '21';
		          	EXCEPTION
		          		WHEN NO_DATA_FOUND THEN
		          		  V_TIPO_AUMENTO := 7;
		          	END;
		          	
		          	BEGIN
		              SELECT PAR_VLOR2
		          	    INTO V_PORCENTAJE 
		          	    FROM PRMTROS P
		               WHERE PAR_CDGO = '2' 
		                 AND PAR_MDLO = '2' 
		                 AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
		                 AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA
		                 AND PAR_VLOR1 = '22';
		            EXCEPTION
		          		WHEN NO_DATA_FOUND THEN
		          		  V_PORCENTAJE := 20;
		            END;
		            	
		            BEGIN
		              SELECT PAR_RFRNCIA
		          	    INTO V_IVA_COMERCIAL 
		          	    FROM PRMTROS P
		               WHERE PAR_CDGO = '2' 
		                 AND PAR_MDLO = '2' 
		                 AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
		                 AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA
		                 AND PAR_VLOR1 = '23';
		            EXCEPTION
		          		WHEN NO_DATA_FOUND THEN
		          		  V_IVA_COMERCIAL := 'S';
		            END; 
		          ELSE
		          	V_TIPO_AUMENTO  := NULL;
		            V_PORCENTAJE    := NULL;
		            V_IVA_COMERCIAL := NULL;
		          END IF;
		          
		          OPEN C_CONCEPTOS;
		          LOOP
		            FETCH C_CONCEPTOS INTO R_CONCEPTOS;
		            IF C_CONCEPTOS%NOTFOUND THEN
		              EXIT;
		            END IF;
		
		            BEGIN
		              PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO(:SOLICITUD,
		                                                         :SES.SES_NMRO_PLZA,
		                                                         :PARAMETER.P_CODIGO_CLASE,
		                                                         :PARAMETER.P_CODIGO_RAMO,
		                                                         R_CONCEPTOS.RVL_CNCPTO_VLOR, 
		                                                         :SES_DSTNO_INMBLE,
		                                                         NULL,
		                                                         V_TIPO_AUMENTO,
		                                                         V_PORCENTAJE,  
		                                                         V_IVA_COMERCIAL);  
 	   	            COMMIT;
 	   	            IF R_CONCEPTOS.RVL_CNCPTO_VLOR = '01' THEN
 	   	            	
 	   	            	IF :AMP.APR_CDGO_AMPRO = 13 THEN
	                   MOSTRAR_MENSAJE('La solicitud fue ingresada con exito', 'I', FALSE);
 	   	            	ELSE
 	   	            	 MOSTRAR_MENSAJE('Amparo ingresado al Seguro.', 'I', FALSE);
 	   	            	END IF;	
 	   	            	
	                END IF;
		            EXCEPTION
		              WHEN OTHERS THEN
		                MOSTRAR_MENSAJE('ERROR INSERTANDO LOS DATOS DEL CONTRATO..'||SQLERRM,'E',TRUE);
		            END; 
		          END LOOP;
		          CLOSE C_CONCEPTOS;
		        ELSE
		          COMMIT;
		          IF :AMP.APR_CDGO_AMPRO = 13 THEN
	                   MOSTRAR_MENSAJE('La solicitud fue ingresada con exito', 'I', FALSE);
 	   	        ELSE
 	   	            	 MOSTRAR_MENSAJE('Amparo ingresado al Seguro.', 'I', FALSE);
 	   	        END IF;	
		        END IF;   
		      ELSE
		      	COMMIT;
		        IF :AMP.APR_CDGO_AMPRO = 13 THEN
	           MOSTRAR_MENSAJE('La solicitud fue ingresada con exito', 'I', FALSE);
 	   	      ELSE
 	   	       MOSTRAR_MENSAJE('Amparo ingresado al Seguro.', 'I', FALSE);
 	   	    	END IF;	 
		      END IF;
        EXCEPTION
        	WHEN OTHERS THEN
        	  MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
        END;
    END IF;

    GO_BLOCK('SLC');
    DO_KEY('NEXT_ITEM');
    GO_BLOCK('SLC');
    ENTRO := 0;
  ELSE
    MOSTRAR_MENSAJE('No se puede ingresar este amparo.', 'E', TRUE);
  END IF;
  END IF;
  :GLOBAL.DIRECCION := NULL;
    GO_BLOCK('SLC');
    DO_KEY('NEXT_ITEM');
    GO_BLOCK('SLC');
  
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L12164-L12738 | RETIRO_SEGURO
PROCEDURE RETIRO_SEGURO IS

  SOL         NUMBER(10);
  SOL2        NUMBER(10);
  RECHAZO     VARCHAR2(3);
  RECHAZO2    VARCHAR2(3);
  DESCRIPCION VARCHAR2(1000);
  MENSAJE     VARCHAR2(2000) := NULL;
  FECHA       DATE;
  CERTIFICADO NUMBER(10);
  N           NUMBER := 0;
  ENTRO       NUMBER;
  PRIMERA     NUMBER;
  TIPO        VARCHAR2(1);
  AMPARO      VARCHAR2(2);
  AMPARO_ANT  VARCHAR2(2);
  CONCEPTO    VARCHAR2(4);
  VALOR       NUMBER(18, 2);
  JURIDICO    NUMBER(2);
  TIPO_A			VARCHAR2(2);
  V_SOLICITUD NUMBER;
  EXISTE_RIESGOS  NUMBER;
  MENSAJE_INF			 VARCHAR2(500);
  V_ASEGURADO	NUMBER:=0;

  CURSOR AMPAROS IS
    SELECT APR_CDGO_AMPRO,APR_TPO_AMPRO
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
     ORDER BY APR_CDGO_AMPRO DESC;

  CURSOR VALORES(AMPARO VARCHAR2) IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR
      FROM RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
     WHERE RVL_CDGO_AMPRO = AMPARO AND RVL_NMRO_ITEM = :SOLICITUD AND
           RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RVL_CNCPTO_VLOR = VPR_CDGO
     ORDER BY RVL_CNCPTO_VLOR;

  CURSOR AMPAROS_AD IS
    SELECT APR_CDGO_AMPRO
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND APR_TPO_AMPRO = 'A';

  CURSOR VALORES_ANTERIORES(AMPARO VARCHAR2) IS
    SELECT RAV_CNCPTO_VLOR, RAV_VLOR
      FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
     WHERE RAV_CDGO_AMPRO = AMPARO AND
           RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_NMRO_ITEM = :SOLICITUD AND
           RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_CNCPTO_VLOR = VPR_CDGO AND
           trunc(RAV_FCHA_MDFCCION) =
           (SELECT trunc(MAX(RAV_FCHA_MDFCCION))
              FROM RSGOS_RCBOS_AVLOR
             WHERE RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   RAV_NMRO_ITEM = :SOLICITUD AND
                   RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND RAV_CDGO_AMPRO = AMPARO);

BEGIN

  Juridico := NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,
                                      :PARAMETER.P_CODIGO_RAMO,
                                      :AMP.APR_CDGO_AMPRO);
  If Juridico = 1 Then
     SET_ALERT_PROPERTY('MSG_PREGUNTA',ALERT_MESSAGE_TEXT,
                                   'La solicitud se encuentra siniestrada.  Desea Rechazar la novedad ? ');
     N := SHOW_ALERT('MSG_PREGUNTA');
     IF N = ALERT_BUTTON1 THEN
     	 RETURN;
     END IF;
  End if;

  :GLOBAL.SOLICITUD := :SOLICITUD;
  IF :AMP.APR_CDGO_AMPRO = '01' THEN
    OPEN AMPAROS;
    LOOP
      FETCH AMPAROS
        INTO AMPARO,TIPO_A;
      IF AMPAROS%NOTFOUND THEN
        EXIT;
      ELSE
        OPEN VALORES(AMPARO);
        ENTRO := 0;
        LOOP
          FETCH VALORES
            INTO CONCEPTO, VALOR;
          IF VALORES%NOTFOUND THEN
            EXIT;
          ELSE
            IF ENTRO = 0 THEN
              PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                            :GLOBAL.NOVEDAD_RETIRO,
                            :SOLICITUD,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            AMPARO,
                            :FECHA_NVDAD,
                            CERTIFICADO,
                            CONCEPTO,
                            VALOR,
                            :PARAMETER.P_CODIGO_COMPAÑIA,
                            :PARAMETER.P_CODIGO_SUCURSAL,
                            :AMP.APR_TPO_AMPRO,
                            RECHAZO,
                            MENSAJE,
                            :PARAMETER.P_CODIGO_MODULO,
                            :PARAMETER.P_CODIGO_USUARIO,
                            MENSAJE_INF,
                            V_ASEGURADO,
                            'N',
                            :SES_DSTNO_INMBLE,
                            :DIV_PLTCA,'S',null,null);
            END IF;
            IF RECHAZO IS NOT NULL THEN
              BEGIN
                SELECT RCN_TPO_CDGO, RCN_DSCRPCION
                  INTO TIPO, DESCRIPCION
                  FROM RCHZOS_NVDDES
                 WHERE RCN_CDGO = RECHAZO AND
                       RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
              END;
              IF TIPO = 'E' THEN
                MOSTRAR_MENSAJE('No se puede realizar el retiro de cuota al seguro. ' ||DESCRIPCION,'E',FALSE);
                MENSAJE := 'ERROR';
              END IF;
              IF TIPO_A = 'B' THEN
                MENSAJE := 'NO';
                SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                   ALERT_MESSAGE_TEXT,
                                   'No se puede realizar el retiro de cuota al seguro. ' ||DESCRIPCION||' Desea Rechazar la novedad ? ');
                N := SHOW_ALERT('MSG_PREGUNTA');
              ELSE
              	N := ALERT_BUTTON2;
              END IF;
              IF N = ALERT_BUTTON1 THEN
                MENSAJE := NULL;
                BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                                   :PARAMETER.P_CODIGO_CLASE,
                                   :PARAMETER.P_CODIGO_RAMO,
                                   CERTIFICADO);
                IF CERTIFICADO IS NULL THEN
                  MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
                  MENSAJE := 'ERROR';
                  EXIT;
                END IF;
                INSERTA_RECHAZO(CERTIFICADO,
                                :SES.SES_NMRO_PLZA,
                                :PARAMETER.P_CODIGO_CLASE,
                                :PARAMETER.P_CODIGO_RAMO,
                                RECHAZO,
                                0,
                                '0',
                                :SOLICITUD,
                                :PARAMETER.P_CODIGO_USUARIO,
                                MENSAJE);
                IF MENSAJE IS NOT NULL THEN
                  MENSAJE := 'ERROR';
                  MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
                  EXIT;
                ELSE
                  MENSAJE := 'RECHAZO';
                END IF;
                EXIT;
              ELSE
                IF TIPO != 'E' THEN
                  MENSAJE := NULL;
                  FECHA   := TRUNC(:FECHA_NVDAD) +
                             (SYSDATE - TRUNC(SYSDATE));
                  --FECHA:= TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
                  PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            :PARAMETER.P_CODIGO_SUCURSAL,
                            :PARAMETER.P_CODIGO_COMPAÑIA,
                            FECHA,
                            AMPARO,
                            CONCEPTO,
                            VALOR,
                            CERTIFICADO,
                            0,
                            :GLOBAL.NOVEDAD_RETIRO,
                            ENTRO,
                            :PARAMETER.P_CODIGO_MODULO,
                            MENSAJE,
                            :PARAMETER.P_CODIGO_USUARIO,
                            'NO',
                            'SI',
                            :GLOBAL.PERIODO,
                            NULL,
                            NULL,
                            'N');
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;
                            
                  IF ENTRO = 0 THEN
                    insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                       to_char(sysdate),
                                       :AMP.APR_CDGO_AMPRO,
                                       :PARAMETER.P_CODIGO_RAMO,
                                       TO_CHAR(:SOLICITUD),
                                       TO_CHAR(:SES.SES_NMRO_PLZA),
                                       :GLOBAL.NOVEDAD_RETIRO,
                                       NULL,
                                       NULL,
                                       NULL,
                                       NULL,
                                       'RIVN_VLOR_DFRNCIA',
                                       TO_CHAR(VALOR),
                                       TO_CHAR(0),
                                       :PARAMETER.P_CODIGO_MODULO,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       SYSDATE,
                                       'Pasa el límite permitido',
                                       MENSAJE);
                  END IF;
                  ENTRO   := 1;
                  RECHAZO := NULL;
                ELSE
                  EXIT;
                END IF;
              END IF;
            ELSE
              BEGIN
                FECHA := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
                --FECHA:= TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
                PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                          :SES.SES_NMRO_PLZA,
                          :PARAMETER.P_CODIGO_CLASE,
                          :PARAMETER.P_CODIGO_RAMO,
                          :PARAMETER.P_CODIGO_SUCURSAL,
                          :PARAMETER.P_CODIGO_COMPAÑIA,
                          FECHA,
                          AMPARO,
                          CONCEPTO,
                          VALOR,
                          CERTIFICADO,
                          0,
                          :GLOBAL.NOVEDAD_RETIRO,
                          ENTRO,
                          :PARAMETER.P_CODIGO_MODULO,
                          MENSAJE,
                          :PARAMETER.P_CODIGO_USUARIO,
                          'NO',
                          'SI',
                          :GLOBAL.PERIODO,
                          NULL,
                          NULL,
                          'N');

              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
              END;
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;
            END IF;
          END IF;
        END LOOP;
        CLOSE VALORES;
        DEVOLUCION(:SOLICITUD,
                   :SES.SES_NMRO_PLZA,
                   :PARAMETER.P_CODIGO_RAMO,
                   :AMP.APR_CDGO_AMPRO,
                   :GLOBAL.PERIODO,
                   CERTIFICADO);
      END IF;
    END LOOP;
    CLOSE AMPAROS;
    IF MENSAJE IS NULL THEN
    	 SELECT COUNT(8)
        INTO EXISTE_RIESGOS
        FROM rsgos_vgntes R
       WHERE R.RVI_NMRO_ITEM = :SOLICITUD;

      IF EXISTE_RIESGOS = 0 THEN
      	-- MANTIS 75820 GGM 16/08/2019 SI SE RETIRA TOTALMENTE DEL SEGURO DEBE SUSPENDER EL SINIESTRO.    
        SUSPENSION(:PARAMETER.P_CODIGO_RAMO, :SOLICITUD, :AMP.APR_CDGO_AMPRO);
      END IF;
      BEGIN
        PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_RETIRO);
        COMMIT;
        MOSTRAR_MENSAJE('Retiro del Seguro Realizado.', 'I', FALSE);
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
      END;
    END IF;
  ELSE
    SOL := 0;
    /* HACE EL RETIRO PARA EL AMPARO DIFERENTE AL BASICO Y SERVICIOS PUBLICOS*/
    IF :AMP.APR_CDGO_AMPRO  IN ('02','03','04') THEN
      BEGIN
        SELECT RVA_NMRO_ITEM
          INTO SOL
          FROM RSGOS_VGNTES_AMPRO
         WHERE RVA_CDGO_AMPRO = '05' AND
               RVA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RVA_NMRO_ITEM = :SOLICITUD AND
               RVA_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
               RVA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE;
        MOSTRAR_MENSAJE('No se puede retirar el amparo porque tiene amparo de Daños y Faltantes. Debe ser retirado primero Daños.','E',TRUE);
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          SOL := 0;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error consultando el amparo de Daños y Faltantes.','E',TRUE);
      END;
    END IF;
    IF SOL = 0 THEN
      ENTRO := 0;
      GO_BLOCK('RAV');
      GO_RECORD('1');
      SYNCHRONIZE;
      IF :RAV.RVL_VLOR = 0 AND :AMP.APR_CDGO_AMPRO not in ('01','11') THEN
        MOSTRAR_MENSAJE('El amparo no se encuentra asegurado.', 'E', FALSE);
      ELSE
        LOOP
          IF ENTRO = 0 THEN
            PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                          :GLOBAL.NOVEDAD_RETIRO,
                          :SOLICITUD,
                          :SES.SES_NMRO_PLZA,
                          :PARAMETER.P_CODIGO_CLASE,
                          :PARAMETER.P_CODIGO_RAMO,
                          :AMP.APR_CDGO_AMPRO,
                          :FECHA_NVDAD,
                          CERTIFICADO,
                          :RVL_CNCPTO_VLOR,
                          :RVL_VLOR,
                          :PARAMETER.P_CODIGO_COMPAÑIA,
                          :PARAMETER.P_CODIGO_SUCURSAL,
                          :AMP.APR_TPO_AMPRO,
                          RECHAZO,
                          MENSAJE,
                          :PARAMETER.P_CODIGO_MODULO,
                          :PARAMETER.P_CODIGO_USUARIO,
                          MENSAJE_INF,
                          V_ASEGURADO,
                          'N',
                         :SES_DSTNO_INMBLE,
                         :DIV_PLTCA,'S',null,null);
          END IF;
          IF RECHAZO IS NOT NULL THEN
            BEGIN
              SELECT RCN_TPO_CDGO, RCN_DSCRPCION
                INTO TIPO, DESCRIPCION
                FROM RCHZOS_NVDDES
               WHERE RCN_CDGO = RECHAZO AND
                     RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
            END;
            IF TIPO = 'E' THEN
              MOSTRAR_MENSAJE('No se puede realizar el retiro al seguro. ' ||DESCRIPCION,'E',FALSE);
              MENSAJE := 'ERROR';
            ELSE
              SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                 ALERT_MESSAGE_TEXT,
                                 'No se puede realizar el reingreso al seguro. ' ||
                                 DESCRIPCION || ' Desea Continuar ?');
              N := SHOW_ALERT('MSG_PREGUNTA');
              IF N = ALERT_BUTTON2 THEN
                MENSAJE := 'NO DESEA CONTINUAR';
                EXIT;
              END IF;
            END IF;
            MENSAJE := 'NO';
            SET_ALERT_PROPERTY('MSG_PREGUNTA',
                               ALERT_MESSAGE_TEXT,
                               'Desea Rechazar la novedad ? ');
            N := SHOW_ALERT('MSG_PREGUNTA');
            IF N = ALERT_BUTTON1 THEN
              MENSAJE := NULL;
              BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                                 :PARAMETER.P_CODIGO_CLASE,
                                 :PARAMETER.P_CODIGO_RAMO,
                                 CERTIFICADO);
              IF CERTIFICADO IS NULL THEN
                MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
                MENSAJE := 'ERROR';
                EXIT;
              END IF;
              INSERTA_RECHAZO(CERTIFICADO,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              RECHAZO,
                              0,
                              '0',
                              :SOLICITUD,
                              :PARAMETER.P_CODIGO_USUARIO,
                              MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MENSAJE := 'ERROR';
                MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
                EXIT;
              ELSE
                MENSAJE := 'RECHAZO';
              END IF;
              EXIT;
            ELSE
              IF TIPO != 'E' THEN
                MENSAJE := NULL;
                FECHA   := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
                PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                          :SES.SES_NMRO_PLZA,
                          :PARAMETER.P_CODIGO_CLASE,
                          :PARAMETER.P_CODIGO_RAMO,
                          :PARAMETER.P_CODIGO_SUCURSAL,
                          :PARAMETER.P_CODIGO_COMPAÑIA,
                          FECHA,
                          :AMP.APR_CDGO_AMPRO,
                          :RVL_CNCPTO_VLOR,
                          :RVL_VLOR,
                          CERTIFICADO,
                          0,
                          :GLOBAL.NOVEDAD_RETIRO,
                          ENTRO,
                          :PARAMETER.P_CODIGO_MODULO,
                          MENSAJE,
                          :PARAMETER.P_CODIGO_USUARIO,
                          'NO',
                          'SI',
                          :GLOBAL.PERIODO,
                          NULL,
                          NULL,
                          'N');
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;
                          
                IF ENTRO = 0 THEN
                  insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                     to_char(sysdate),
                                     :AMP.APR_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_RAMO,
                                     TO_CHAR(:SOLICITUD),
                                     TO_CHAR(:SES.SES_NMRO_PLZA),
                                     :GLOBAL.NOVEDAD_INGRESO,
                                     NULL,
                                     NULL,
                                     NULL,
                                     NULL,
                                     'RIVN_VLOR_DFRNCIA',
                                     TO_CHAR(:RVL_VLOR),
                                     TO_CHAR(:NUEVO_VALOR),
                                     :PARAMETER.P_CODIGO_MODULO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     SYSDATE,
                                     'Pasa el límite permitido',
                                     MENSAJE);
                END IF;
                ENTRO   := 1;
                RECHAZO := NULL;
              ELSE
                EXIT;
              END IF;
            END IF;
          ELSE
            BEGIN
              FECHA := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
              PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                        :SES.SES_NMRO_PLZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        FECHA,
                        :AMP.APR_CDGO_AMPRO,
                        :RVL_CNCPTO_VLOR,
                        :RVL_VLOR,
                        CERTIFICADO,
                        0,
                        :GLOBAL.NOVEDAD_RETIRO,
                        ENTRO,
                        :PARAMETER.P_CODIGO_MODULO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_USUARIO,
                        'NO',
                        'SI',
                        :GLOBAL.PERIODO,
                        NULL,
                        NULL,
                        'N');
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
            END;
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
              EXIT;
            END IF;
          END IF;
        
          IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
            EXIT;
          ELSE
            NEXT_RECORD;
            ENTRO   := 1;
            RECHAZO := NULL;
          END IF;
        END LOOP;
        devolucion(:SOLICITUD,
                   :SES.SES_NMRO_PLZA,
                   :PARAMETER.P_CODIGO_RAMO,
                   :AMP.APR_CDGO_AMPRO,
                   :GLOBAL.PERIODO,
                   CERTIFICADO);
        IF MENSAJE IS NULL THEN
        	SELECT COUNT(8)
            INTO EXISTE_RIESGOS
            FROM rsgos_vgntes R
           WHERE R.RVI_NMRO_ITEM = :SOLICITUD;

          IF EXISTE_RIESGOS = 0 THEN
      	    -- MANTIS 75820 GGM 16/08/2019 SI SE RETIRA TOTALMENTE DEL SEGURO DEBE SUSPENDER EL SINIESTRO.   
            SUSPENSION(:PARAMETER.P_CODIGO_RAMO,:SOLICITUD,:AMP.APR_CDGO_AMPRO);
            COMMIT;
            MOSTRAR_MENSAJE('Retiro del Seguro Realizado.', 'I', FALSE);
          ELSE
          	--DAP. 16/11/2011 SE INCLUYE SEGUN MANTIS 3535.
          	IF :AMP.APR_CDGO_AMPRO = '01' THEN 
        	     MOSTRAR_MENSAJE('Se presento error en el retiro del seguro. RSGOS_VGNTES ','E',TRUE);
          	ELSE 
              BEGIN
                PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_RETIRO);
                COMMIT;
                MOSTRAR_MENSAJE('Retiro del Amparo Realizado.', 'I', FALSE);
              EXCEPTION
        	      WHEN OTHERS THEN
        	        MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
              END;
          	END IF;
          	--Hasta aquí. Mantis 3535
          END IF;           
        END IF;
      END IF;
    END IF;
  
  END IF;
  GO_BLOCK('AMP');
  GO_RECORD('1');
  GO_BLOCK('SLC');
  DO_KEY('NEXT_ITEM');
  GO_BLOCK('SLC');
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L11586-L11929 | RETIRO_SEGURO_CUOTA
PROCEDURE RETIRO_SEGURO_CUOTA IS

  RECHAZO     VARCHAR2(3);
  RECHAZO2    VARCHAR2(3);
  DESCRIPCION VARCHAR2(1000);
  MENSAJE     VARCHAR2(2000) := NULL;
  FECHA       DATE;
  CERTIFICADO NUMBER(10);
  N           NUMBER := 0;
  ENTRO       NUMBER;
  PRIMERA     NUMBER;
  TIPO        VARCHAR2(1);
  AMPARO      VARCHAR2(2);
  AMPARO_ANT  VARCHAR2(2);
  CONCEPTO    VARCHAR2(4);
  VALOR       NUMBER(18, 2);
  JURIDICO    NUMBER(2);
  MENSAJE_INF			 VARCHAR2(500);
  V_ASEGURADO	NUMBER:=0;

  CURSOR AMPAROS IS
    SELECT APR_CDGO_AMPRO
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;

  CURSOR VALORES(AMPARO VARCHAR2) IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR
      FROM RSGOS_VGNTES_AVLOR
     WHERE RVL_CDGO_AMPRO = AMPARO AND RVL_NMRO_ITEM = :SOLICITUD AND
           RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RVL_CNCPTO_VLOR IN ('02')
     ORDER BY RVL_CNCPTO_VLOR;

  CURSOR VALORES_ANTERIORES(AMPARO VARCHAR2) IS
    SELECT RAV_CNCPTO_VLOR, RAV_VLOR
      FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
     WHERE RAV_CDGO_AMPRO = AMPARO AND
           RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_NMRO_ITEM = :SOLICITUD AND
           RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_CNCPTO_VLOR = VPR_CDGO AND
           trunc(RAV_FCHA_MDFCCION) =
           (SELECT trunc(MAX(RAV_FCHA_MDFCCION))
              FROM RSGOS_RCBOS_AVLOR
             WHERE RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   RAV_NMRO_ITEM = :SOLICITUD AND
                   RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND RAV_CDGO_AMPRO = AMPARO);

BEGIN
  Juridico := NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,
                                      :PARAMETER.P_CODIGO_RAMO,
                                      AMPARO);
  If Juridico = 1 Then
    mostrar_mensaje('La solicitud se encuentra siniestrada.', 'e', false);
  End if;

  :GLOBAL.SOLICITUD := :SOLICITUD;
  IF :AMP.APR_CDGO_AMPRO = '01' THEN
    OPEN AMPAROS;
    LOOP
      FETCH AMPAROS
        INTO AMPARO;
      IF AMPAROS%NOTFOUND THEN
        EXIT;
      ELSE
        OPEN VALORES(AMPARO);
        ENTRO := 0;
        LOOP
          FETCH VALORES
            INTO CONCEPTO, VALOR;
          IF VALORES%NOTFOUND THEN
            EXIT;
          ELSE
            IF ENTRO = 0 THEN
              PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                            :GLOBAL.NOVEDAD_RETIRO,
                            :SOLICITUD,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            AMPARO,
                            :FECHA_NVDAD,
                            CERTIFICADO,
                            CONCEPTO,
                            VALOR,
                            :PARAMETER.P_CODIGO_COMPAÑIA,
                            :PARAMETER.P_CODIGO_SUCURSAL,
                            :AMP.APR_TPO_AMPRO,
                            RECHAZO,
                            MENSAJE,
                            :PARAMETER.P_CODIGO_MODULO,
                            :PARAMETER.P_CODIGO_USUARIO,
                            MENSAJE_INF,
                            V_ASEGURADO,
                            'N',
                            :SES_DSTNO_INMBLE,
                            :DIV_PLTCA,'S',null,null);
            END IF;
            
            IF RECHAZO IS NOT NULL THEN
              BEGIN
                SELECT RCN_TPO_CDGO, RCN_DSCRPCION
                  INTO TIPO, DESCRIPCION
                  FROM RCHZOS_NVDDES
                 WHERE RCN_CDGO = RECHAZO AND
                       RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
              END;
              IF TIPO = 'E' THEN
                MOSTRAR_MENSAJE('No se puede realizar el retiro al seguro. ' ||DESCRIPCION,'E',FALSE);
                MENSAJE := 'ERROR';
              ELSE
                SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                   ALERT_MESSAGE_TEXT,
                                   'No se puede realizar el retiro al seguro. ' ||DESCRIPCION || ' Desea Continuar ?');
                N := SHOW_ALERT('MSG_PREGUNTA');
                IF N = ALERT_BUTTON2 THEN
                  MENSAJE := 'NO DESEA CONTINUAR';
                  EXIT;
                END IF;
              END IF;
              MENSAJE := 'NO';
              SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                 ALERT_MESSAGE_TEXT,
                                 'Desea Rechazar la novedad ? ');
              N := SHOW_ALERT('MSG_PREGUNTA');
              IF N = ALERT_BUTTON1 THEN
                MENSAJE := NULL;
                BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                                   :PARAMETER.P_CODIGO_CLASE,
                                   :PARAMETER.P_CODIGO_RAMO,
                                   CERTIFICADO);
                IF CERTIFICADO IS NULL THEN
                  MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
                  MENSAJE := 'ERROR';
                  EXIT;
                END IF;
                INSERTA_RECHAZO(CERTIFICADO,
                                :SES.SES_NMRO_PLZA,
                                :PARAMETER.P_CODIGO_CLASE,
                                :PARAMETER.P_CODIGO_RAMO,
                                RECHAZO,
                                0,
                                '0',
                                :SOLICITUD,
                                :PARAMETER.P_CODIGO_USUARIO,
                                MENSAJE);
                IF MENSAJE IS NOT NULL THEN
                  MENSAJE := 'ERROR';
                  MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
                  EXIT;
                ELSE
                  MENSAJE := 'RECHAZO';
                END IF;
                EXIT;
              ELSE
                IF TIPO != 'E' THEN
                  MENSAJE := NULL;
                  FECHA   := TRUNC(:FECHA_NVDAD) +
                             (SYSDATE - TRUNC(SYSDATE));
                  --FECHA:= TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
                  
                  :GLOBAL.NOVEDAD_RETIRO := '04'; --MABO
                  
                  PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            :PARAMETER.P_CODIGO_SUCURSAL,
                            :PARAMETER.P_CODIGO_COMPAÑIA,
                            FECHA,
                            AMPARO,
                            CONCEPTO,
                            VALOR,
                            CERTIFICADO,
                            0,
                            :GLOBAL.NOVEDAD_RETIRO,
                            ENTRO,
                            :PARAMETER.P_CODIGO_MODULO,
                            MENSAJE,
                            :PARAMETER.P_CODIGO_USUARIO,
                            'NO',
                            'SI',
                            :GLOBAL.PERIODO,
                            NULL,
                            NULL,
                            'N');
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;
                            
                  IF ENTRO = 0 THEN
                    insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                       to_char(sysdate),
                                       :AMP.APR_CDGO_AMPRO,
                                       :PARAMETER.P_CODIGO_RAMO,
                                       TO_CHAR(:SOLICITUD),
                                       TO_CHAR(:SES.SES_NMRO_PLZA),
                                       :GLOBAL.NOVEDAD_RETIRO,
                                       NULL,
                                       NULL,
                                       NULL,
                                       NULL,
                                       'RIVN_VLOR_DFRNCIA',
                                       TO_CHAR(VALOR),
                                       TO_CHAR(0),
                                       :PARAMETER.P_CODIGO_MODULO,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       SYSDATE,
                                       'Pasa el límite permitido',
                                       MENSAJE);
                  END IF;
                  ENTRO   := 1;
                  RECHAZO := NULL;
                ELSE
                  EXIT;
                END IF;
              END IF;
            ELSE
              BEGIN
                FECHA := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE)); -- MABO NOVEDADES
                --FECHA:= TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS'); -- MABO NOVEDADES
                --MOSTRAR_MENSAJE('novedad_retiro :' || :CONTROL.NOVEDADES,'E',FALSE); --MABO NOVEDADES
                :GLOBAL.NOVEDAD_RETIRO := '04'; --MABO 
                PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                          :SES.SES_NMRO_PLZA,
                          :PARAMETER.P_CODIGO_CLASE,
                          :PARAMETER.P_CODIGO_RAMO,
                          :PARAMETER.P_CODIGO_SUCURSAL,
                          :PARAMETER.P_CODIGO_COMPAÑIA,
                          FECHA,
                          AMPARO,
                          CONCEPTO,
                          VALOR,
                          CERTIFICADO,
                          0,
                          :GLOBAL.NOVEDAD_RETIRO,
                          ENTRO,
                          :PARAMETER.P_CODIGO_MODULO,
                          MENSAJE,
                          :PARAMETER.P_CODIGO_USUARIO,
                          'NO',
                          'SI',
                          :GLOBAL.PERIODO,
                          NULL,
                          NULL,
                          'N');
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
              END;
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;

              -- MANTIS 76421 GGM 20/08/2019 
                DELETE NVDDES_CTA
                 WHERE NVC_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                   AND NVC_NMRO_ITEM = :SOLICITUD
                   AND NVC_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND NVC_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                   AND NVC_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                   AND NVC_TPO_NVDAD  = '01'
                   AND NVC_FCHA_NVDAD = :FECHA_NVDAD;
                   
              BEGIN
                INSERT INTO NVDDES_CTA
                  (NVC_CDGO_AMPRO,
                   NVC_NMRO_ITEM,
                   NVC_NMRO_PLZA,
                   NVC_CLSE_PLZA,
                   NVC_RAM_CDGO,
                   NVC_TPO_NVDAD,
                   NVC_FCHA_NVDAD,
                   NVC_NMRO_CRTFCDO,
                   NVC_USRIO,
                   NVC_FCHA_ACTLZCION)
                VALUES
                  (:AMP.APR_CDGO_AMPRO,
                   :SOLICITUD,
                   :SES.SES_NMRO_PLZA,
                   :PARAMETER.P_CODIGO_CLASE,
                   :PARAMETER.P_CODIGO_RAMO,
                   :GLOBAL.NOVEDAD_RETIRO,
                   :FECHA_NVDAD,
                   CERTIFICADO,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE);
              EXCEPTION
            	  WHEN DUP_VAL_ON_INDEX THEN
            	    UPDATE NVDDES_CTA 
			          	   SET  NVC_FCHA_ACTLZCION = SYSDATE,
			          	        NVC_USRIO = :PARAMETER.P_CODIGO_USUARIO 
			          	  WHERE NVC_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
			                    NVC_NMRO_ITEM =:SOLICITUD AND
			                    NVC_NMRO_PLZA =:SES.SES_NMRO_PLZA AND
			                    NVC_CLSE_PLZA =:PARAMETER.P_CODIGO_CLASE AND
			                    NVC_RAM_CDGO =:PARAMETER.P_CODIGO_RAMO AND
			                    NVC_TPO_NVDAD =:GLOBAL.NOVEDAD_INGRESO AND
			                    NVC_FCHA_NVDAD =:FECHA_NVDAD AND
			                    NVC_NMRO_CRTFCDO =CERTIFICADO;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error guardando rastro del retiro de la cuota de administración. ' ||SQLERRM,'E',TRUE);
              END;
            END IF;
          END IF;
        END LOOP;
        CLOSE VALORES;
      END IF;
    END LOOP;
    CLOSE AMPAROS;
    IF MENSAJE IS NULL THEN
      BEGIN
        PRC_GRABA_NOVEDAD('15');
        COMMIT;
        MOSTRAR_MENSAJE('Retiro del Seguro Realizado.', 'I', FALSE);
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
      END;
    END IF;
  END IF;
  GO_BLOCK('AMP');
  GO_RECORD('1');
  GO_BLOCK('SLC');
  DO_KEY('NEXT_ITEM');
  GO_BLOCK('SLC');
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L8852-L8880 | CAMBIO_DIRECCION
PROCEDURE CAMBIO_DIRECCION IS
  MENSAJE       VARCHAR2(100);
  FECHA         DATE;
  FECHA_NOVEDAD DATE;

BEGIN
	FECHA := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
  INMUEBLE(:SOLICITUD,FECHA,:DRC2.DIV_POLITICA,:DRC2.DIRECCION,:DRC2.TELEFONO,:DRC2.ESTRATO,MENSAJE,
           :PARAMETER.P_CODIGO_USUARIO,:AMP.APR_CDGO_AMPRO,
           :PARAMETER.P_CODIGO_RAMO,:SES.SES_NMRO_PLZA,
           :PARAMETER.P_CODIGO_CLASE,:GLOBAL.NOVEDAD_MODIFICACION,0,
           :DRC2.DI_AREA);
  IF MENSAJE IS NULL THEN
      BEGIN
        PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_MODIFICACION);
        commit;
        MOSTRAR_MENSAJE('La modificación de datos ha sido realizada.','I',FALSE);
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
      END;
  ELSE
    MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
  END IF;
EXCEPTION
 	WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Se presento un error en cambio de dirección'||sqlerrm,'e',true);
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L4814-L5521 | CAMBIO_INMUEBLE
PROCEDURE CAMBIO_INMUEBLE IS

  RECHAZO       VARCHAR2(3);
  MENSAJE       VARCHAR2(2000) := NULL;
  CERTIFICADO   NUMBER(10);
  N             NUMBER;
  ENTRO         NUMBER;
  ASEGURADO     NUMBER;
  TIPO          VARCHAR2(2);
  FECHA         VARCHAR2(30);
  JURIDICO      NUMBER(1);
  CORREGIR_LQ   NUMBER(1) := 0;
  PORCENTAJE    NUMBER(18, 2);
  FECHA_NOVEDAD DATE;
  DIA           VARCHAR2(2);
  MES           VARCHAR2(2);
  AÑO           VARCHAR2(4);
  CONCEPTO      VARCHAR2(4);
  DESCRIPCION   VARCHAR2(1000);
  VALOR         NUMBER(18, 2);
  FECHA_PERIODO DATE;
  AMPARO        VARCHAR2(2);
  MENSAJE_INF			 VARCHAR2(500);
  V_ASEGURADO	  NUMBER:=0;
  TARIFACION	  AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE;
  V_VALOR				NUMBER;
  V_AMPARO_HOGAR	AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE;

  CURSOR AMPAROS IS
    SELECT APR_CDGO_AMPRO,APR_TRFCION_EXTRNA
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO 
       AND APR_TPO_AMPRO = 'A'
       AND NVL(APR_TRFCION_EXTRNA,'N') = 'N';
     --SPPC. 04/10/2012. DEBE RETIRAR LOS QUE TENGA EL RIESGO. SE PODRÍAN QUEDAR ASEGURADOS AMPAROS QUE SE LES CAMBIO 
     -- EL ESTADO Y ESTAN ASEGURADOS.
       --AND APR_ESTDO_AMPRO = 'V';

  CURSOR VALORES(AMPARO varchar2) IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR
      FROM RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
     WHERE RVL_CDGO_AMPRO = AMPARO AND
           RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RVL_NMRO_ITEM = :SOLICITUD AND
           RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RVL_CNCPTO_VLOR = VPR_CDGO
     ORDER BY RVL_CNCPTO_VLOR;

  CURSOR VALORES_ANTERIORES(AMPARO VARCHAR2) IS
    SELECT RAV_CNCPTO_VLOR, RAV_VLOR
      FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
     WHERE RAV_CDGO_AMPRO = AMPARO AND
           RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_NMRO_ITEM = :SOLICITUD AND
           RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_CNCPTO_VLOR = VPR_CDGO AND
           RAV_FCHA_MDFCCION =
           (SELECT MAX(RAV_FCHA_MDFCCION)
              FROM RSGOS_RCBOS_AVLOR
             WHERE RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   RAV_NMRO_ITEM = :SOLICITUD AND
                   RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND RAV_CDGO_AMPRO = AMPARO);

BEGIN


  
  
  IF :AMP.APR_CDGO_AMPRO != '01' THEN
    MOSTRAR_MENSAJE('El Cambio de Inmueble sólo puede realizarse para el Amparo Básico.','E',TRUE);
  ELSE
  	
    -- verifica si el riesgo tiene anexo de hogar para ver si la nueva ciudad tiene asistencia. 07/12/2012 SPPC
    BEGIN
      SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO
        INTO V_VALOR, V_AMPARO_HOGAR
        FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A
       WHERE R.RVA_NMRO_ITEM = :SOLICITUD
         AND R.RVA_CDGO_AMPRO = A.APR_CDGO_AMPRO
         AND A.APR_TRFCION_EXTRNA = 'S';
       
        BEGIN
          PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                              :GLOBAL.NOVEDAD_INGRESO,
                              :SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              V_AMPARO_HOGAR,
                              :FECHA_NVDAD,
                              CERTIFICADO,
                              '26',
                              V_VALOR,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              'A',
                              RECHAZO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_MODULO,
                              :PARAMETER.P_CODIGO_USUARIO,
                              MENSAJE_INF,
                              V_ASEGURADO,
                              'N',
                             :SES_DSTNO_INMBLE,
                             :DRC.DIV_PLTCA_INMBLE,'S',null,null);
       -- SEGUN OPTIMIACION SIEMPRE DEBE RETIRAR EL ANEXO DE HOGAR  PARA CAMBIO DE INMUEBLE  GGM 26/08/2016                          
       -- IF RECHAZO IN ( 70,71,69,73) THEN                     
       -- DEBE RETIRAR ANEXO DE HOGAR PORQUE EL NUEVO INMUEBLE NO CUMPLE CON LAS CONDICIONES.
       --	MOSTRAR_MENSAJE('Se debe retirar el anexo de hogar porque el nuevo inmueble no cumple con las condiciones.','I',FALSE);
          OPEN VALORES(V_AMPARO_HOGAR);
          ENTRO := 0;
          LOOP
            FETCH VALORES
              INTO CONCEPTO, VALOR;
            IF VALORES%NOTFOUND THEN
              EXIT;
            ELSE
                    PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :FECHA_NVDAD,
                              V_AMPARO_HOGAR,
                              CONCEPTO,
                              VALOR,
                              CERTIFICADO,
                              0,
                              :GLOBAL.NOVEDAD_RETIRO,
                              ENTRO,
                              :PARAMETER.P_CODIGO_MODULO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_USUARIO,
                              'NO',
                              'SI',
                              :GLOBAL.PERIODO,
                              NULL,
                              NULL,
                              'N');
                    IF MENSAJE LIKE '%restringido%' THEN
                   	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                    ELSE
                              
                     IF MENSAJE IS NOT NULL THEN
                     	 MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
                     END IF;
                    END IF; 
                    --MOSTRAR_MENSAJE('despu DE nov 22','E',FALSE);
                    IF ENTRO = 0 THEN
                      insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                         to_char(sysdate),
                                         V_AMPARO_HOGAR,
                                         :PARAMETER.P_CODIGO_RAMO,
                                         TO_CHAR(:SOLICITUD),
                                         TO_CHAR(:SES.SES_NMRO_PLZA),
                                         :GLOBAL.NOVEDAD_INGRESO,
                                         NULL,
                                         NULL,
                                         NULL,
                                         NULL,
                                         'RIVN_VLOR_DFRNCIA',
                                         TO_CHAR(:RVL_VLOR),
                                         TO_CHAR(:NUEVO_VALOR),
                                         :PARAMETER.P_CODIGO_MODULO,
                                         :PARAMETER.P_CODIGO_USUARIO,
                                         SYSDATE,
                                         'Pasa el límite permitido',
                                         MENSAJE);
                         IF MENSAJE IS NOT NULL THEN
                        	 MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
                         END IF;
                                         
                          END IF;
            END IF;
          END LOOP;
          CLOSE VALORES;


        --END IF;
      EXCEPTION
       	WHEN OTHERS THEN
    	     MOSTRAR_MENSAJE('Error consultando validaciones para el anexo de hogar. '||sqlerrm,'E',TRUE);
      END;  	
                             
    EXCEPTION
  	  WHEN NO_DATA_FOUND THEN
  	     NULL;
     	WHEN OTHERS THEN
  	     MOSTRAR_MENSAJE('Error consultando anexo de hogar '||sqlerrm,'E',TRUE);
    END;  	
  	--MOSTRAR_MENSAJE('SALE DE VALIDAR HOGAR','E',FALSE);
  	
    IF :NUEVO_VALOR = 0 THEN
      MOSTRAR_MENSAJE('El Valor Asegurado no puede ser cero.', 'E', TRUE);
    ELSE
      ASEGURADO := 0;
      ENTRO     := 0;
      GO_BLOCK('RAV');
      GO_RECORD('1');
      SYNCHRONIZE;
      LOOP
        IF ENTRO = 0 THEN
          --MOSTRAR_MENSAJE('ANTES DE VAL MANUAL','E',FALSE);
          PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                        :GLOBAL.NOVEDAD_CAMBIO,
                        :SOLICITUD,
                        :SES.SES_NMRO_PLZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :AMP.APR_CDGO_AMPRO,
                        :FECHA_NVDAD,
                        CERTIFICADO,
                        :RVL_CNCPTO_VLOR,
                        :NUEVO_VALOR,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :AMP.APR_TPO_AMPRO,
                        RECHAZO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_MODULO,
                        :PARAMETER.P_CODIGO_USUARIO,
                        MENSAJE_INF,
                        V_ASEGURADO,
                        'N',
                        :SES_DSTNO_INMBLE,
                        :DIV_PLTCA,'S',null,null);
          --MOSTRAR_MENSAJE('DESPUES DE VAL MANUAL','E',FALSE);
        END IF;
        ASEGURADO := ASEGURADO + :NUEVO_VALOR - :RVL_VLOR;
        IF RECHAZO IS NOT NULL THEN
          BEGIN
            SELECT RCN_DSCRPCION
              INTO DESCRIPCION
              FROM RCHZOS_NVDDES
             WHERE RCN_CDGO = RECHAZO AND
                   RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
          END;
          MOSTRAR_MENSAJE('No se puede realizar el cambio de inmueble. ' ||DESCRIPCION,'E',FALSE);
          --MENSAJE := 'NO';
          SET_ALERT_PROPERTY('MSG_PREGUNTA',
                             ALERT_MESSAGE_TEXT,
                             'Desea Rechazar la novedad ? ');
          N := SHOW_ALERT('MSG_PREGUNTA');
          IF N = ALERT_BUTTON1 THEN
            MENSAJE := NULL;
            BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                               :PARAMETER.P_CODIGO_CLASE,
                               :PARAMETER.P_CODIGO_RAMO,
                               CERTIFICADO);
            IF CERTIFICADO IS NULL THEN
              MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
              MENSAJE := 'ERROR';
              EXIT;
            END IF;
            INSERTA_RECHAZO(CERTIFICADO,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            RECHAZO,
                            0,
                            '0',
                            :SOLICITUD,
                            :PARAMETER.P_CODIGO_USUARIO,
                            MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MENSAJE := 'ERROR';
              MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
              EXIT;
            ELSE
              MENSAJE := 'RECHAZO';
            END IF;
            EXIT;
          ELSE
            IF :RVL_VLOR != :NUEVO_VALOR THEN
              MENSAJE := NULL;
              --MOSTRAR_MENSAJE('ANTES DE noved','E',FALSE);
               PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                        :SES.SES_NMRO_PLZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        :FECHA_NVDAD,
                        :AMP.APR_CDGO_AMPRO,
                        :RVL_CNCPTO_VLOR,
                        :RVL_VLOR,
                        CERTIFICADO,
                        :NUEVO_VALOR,
                        :GLOBAL.NOVEDAD_AUMENTO,
                        ENTRO,
                        :PARAMETER.P_CODIGO_MODULO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_USUARIO,
                        'NO',
                        'SI',
                        :GLOBAL.PERIODO,
                        NULL,
                        NULL,
                        'N');
              IF MENSAJE LIKE '%restringido%' THEN
              	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
              END IF;
                        
              --MOSTRAR_MENSAJE('desp de nov','E',FALSE);
              IF ENTRO = 0 THEN
                insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                   to_char(sysdate),
                                   :AMP.APR_CDGO_AMPRO,
                                   :PARAMETER.P_CODIGO_RAMO,
                                   TO_CHAR(:SOLICITUD),
                                   TO_CHAR(:SES.SES_NMRO_PLZA),
                                   :GLOBAL.NOVEDAD_AUMENTO,
                                   NULL,
                                   NULL,
                                   NULL,
                                   NULL,
                                   'RIVN_VLOR_DFRNCIA',
                                   TO_CHAR(:RVL_VLOR),
                                   TO_CHAR(:NUEVO_VALOR),
                                   :PARAMETER.P_CODIGO_MODULO,
                                   :PARAMETER.P_CODIGO_USUARIO,
                                   SYSDATE,
                                   'Pasa el límite permitido',
                                   MENSAJE);
              END IF;
              ENTRO   := 1;
              RECHAZO := NULL;
            END IF;
          END IF;
        ELSE
          IF :RVL_VLOR != :NUEVO_VALOR THEN
            Juridico := NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,
                                                :PARAMETER.P_CODIGO_RAMO,
                                                :AMP.APR_CDGO_AMPRO);
            IF juridico = 1 then
              IF :RVL_CNCPTO_VLOR = '01' THEN
                IF :NUEVO_VALOR > :RVL_VLOR THEN
                  MOSTRAR_MENSAJE('La solicitud está siniestrada. El canon no puede ser mayor al actual.','E',TRUE);
                  RETURN;
                ELSE
                  PR_CORREGIR_LIQUIDACION(:SOLICITUD,
                                          :PARAMETER.P_CODIGO_RAMO,
                                          :SES.SES_NMRO_PLZA,
                                          :PARAMETER.P_CODIGO_CLASE,
                                          :AMP.APR_CDGO_AMPRO,
                                          :RVL_CNCPTO_VLOR,
                                          :NUEVO_VALOR,
                                          :FECHA_NVDAD,
                                          :PARAMETER.P_CODIGO_USUARIO,
                                          MENSAJE);
                  IF MENSAJE IS NOT NULL THEN
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;
                  END IF;
                END IF;
              END IF;
            ELSE
              IF :RVL_CNCPTO_VLOR = '01' THEN
                PORCENTAJE := :RVL_VLOR + (:RVL_VLOR * 40 / 100);
                IF :NUEVO_VALOR > PORCENTAJE THEN
                  SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                     ALERT_MESSAGE_TEXT,
                                     'El canon puede aumentar sólo un 40% más del actual. Para realizar este aumento la solicitud necesita Reestudio. Desea continuar? ');
                  N := SHOW_ALERT('MSG_PREGUNTA');
                  IF N = ALERT_BUTTON1 THEN
                    insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                       to_char(sysdate),
                                       :AMP.APR_CDGO_AMPRO,
                                       :PARAMETER.P_CODIGO_RAMO,
                                       TO_CHAR(:SOLICITUD),
                                       TO_CHAR(:SES.SES_NMRO_PLZA),
                                       :GLOBAL.NOVEDAD_CAMBIO,
                                       NULL,
                                       NULL,
                                       NULL,
                                       NULL,
                                       'RIVN_VLOR_DFRNCIA',
                                       TO_CHAR(:RVL_VLOR),
                                       TO_CHAR(:NUEVO_VALOR),
                                       :PARAMETER.P_CODIGO_MODULO,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       SYSDATE,
                                       'Pasa el porcentaje permitido',
                                       MENSAJE);
                  ELSE
                    RETURN;
                  END IF;
                END IF;
              END IF;
            END IF;
            --MOSTRAR_MENSAJE('ANTES DE nov 11','E',FALSE);
             PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                      :SES.SES_NMRO_PLZA,
                      :PARAMETER.P_CODIGO_CLASE,
                      :PARAMETER.P_CODIGO_RAMO,
                      :PARAMETER.P_CODIGO_SUCURSAL,
                      :PARAMETER.P_CODIGO_COMPAÑIA,
                      :FECHA_NVDAD,
                      :AMP.APR_CDGO_AMPRO,
                      :RVL_CNCPTO_VLOR,
                      :RVL_VLOR,
                      CERTIFICADO,
                      :NUEVO_VALOR,
                      :GLOBAL.NOVEDAD_AUMENTO,
                      ENTRO,
                      :PARAMETER.P_CODIGO_MODULO,
                      MENSAJE,
                      :PARAMETER.P_CODIGO_USUARIO,
                      'NO',
                      'SI',
                      :GLOBAL.PERIODO,
                      NULL,
                      NULL,
                      'N');
            --MOSTRAR_MENSAJE('despues DE nov 11','E',FALSE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
              EXIT;
            END IF;
          END IF;
        END IF;
        IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
          EXIT;
        ELSE
          ENTRO   := 1;
          RECHAZO := NULL;
          NEXT_RECORD;
        END IF;
      END LOOP;
    
   -- MOSTRAR_MENSAJE('RETIRA LOS ADICIONALES','E',FALSE);
      /*RETIRA LOS ADICIONALES*/
      :GLOBAL.SOLICITUD := :SOLICITUD;
      fecha_periodo     := TRAER_FECHA(:SES_NMRO_PLZA,
                                       :PARAMETER.P_CODIGO_RAMO,
                                       :PARAMETER.P_CODIGO_CLASE,
                                       MENSAJE);
      :GLOBAL.PERIODO   := to_char(fecha_periodo, 'MMYYYY');
      OPEN AMPAROS;
      LOOP
        FETCH AMPAROS
          INTO AMPARO,TARIFACION;
        IF AMPAROS%NOTFOUND THEN
          EXIT;
        ELSE
          OPEN VALORES(AMPARO);
          ENTRO := 0;
          LOOP
            FETCH VALORES
              INTO CONCEPTO, VALOR;
            IF VALORES%NOTFOUND THEN
              EXIT;
            ELSE
              IF ENTRO = 0 THEN
               -- MOSTRAR_MENSAJE('ANTES DE VAL MANUAL 11','E',FALSE);
                PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                              :GLOBAL.NOVEDAD_RETIRO,
                              :SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              AMPARO,
                              :FECHA_NVDAD,
                              CERTIFICADO,
                              CONCEPTO,
                              VALOR,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              :AMP.APR_TPO_AMPRO,
                              RECHAZO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_MODULO,
                              :PARAMETER.P_CODIGO_USUARIO,
                              MENSAJE_INF,
                              V_ASEGURADO,
                              'N',
                             :SES_DSTNO_INMBLE,
                             :DRC.DIV_PLTCA_INMBLE,'S',null,null);
                --MOSTRAR_MENSAJE('desp DE VAL MANUAL 11','E',FALSE);
              END IF;
              -- SE INCLUYE ESTA VALIDACION PARA EL MANEJO DE HOGAR.
              -- EL ANEXO DE HOGAR NO SE DEBE RETIRAR SI HAY CAMBIO DE INMUEBLE.
              -- SI LA POLIZA NO TIENE CONVENIO DE ASISTENCIA, LA CIUDAD DE LA DIRECCION NO TIENE 
              -- SE RETIRA EL AMPARO DE HOGAR. SPPC. 03/10/2012
              /*IF RECHAZO IS NOT NULL AND TARIFACION = 'S' THEN
              	EXIT;
              END IF;*/
              IF RECHAZO IS NOT NULL THEN
                BEGIN
                  SELECT RCN_TPO_CDGO, RCN_DSCRPCION
                    INTO TIPO, DESCRIPCION
                    FROM RCHZOS_NVDDES
                   WHERE RCN_CDGO = RECHAZO AND
                         RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
                EXCEPTION
                  WHEN NO_DATA_FOUND THEN
                    MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
                END;
                IF TIPO = 'E' THEN
                  MOSTRAR_MENSAJE('No se puede realizar el retiro al seguro. ' ||DESCRIPCION,'E',FALSE);
                  MENSAJE := 'ERROR';
                ELSE
                  SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                     ALERT_MESSAGE_TEXT,
                                     'No se puede realizar el retiro al seguro. ' ||
                                     DESCRIPCION || ' Desea Continuar ?');
                  N := SHOW_ALERT('MSG_PREGUNTA');
                  IF N = ALERT_BUTTON2 THEN
                    MENSAJE := 'NO DESEA CONTINUAR';
                    EXIT;
                  END IF;
                END IF;
                MENSAJE := 'NO';
                SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                   ALERT_MESSAGE_TEXT,
                                   'Desea Rechazar la novedad ? ');
                N := SHOW_ALERT('MSG_PREGUNTA');
                IF N = ALERT_BUTTON1 THEN
                  MENSAJE := NULL;
                  BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                                     :PARAMETER.P_CODIGO_CLASE,
                                     :PARAMETER.P_CODIGO_RAMO,
                                     CERTIFICADO);
                  IF CERTIFICADO IS NULL THEN
                    MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
                    MENSAJE := 'ERROR';
                    EXIT;
                  END IF;
                  INSERTA_RECHAZO(CERTIFICADO,
                                  :SES.SES_NMRO_PLZA,
                                  :PARAMETER.P_CODIGO_CLASE,
                                  :PARAMETER.P_CODIGO_RAMO,
                                  RECHAZO,
                                  0,
                                  '0',
                                  :SOLICITUD,
                                  :PARAMETER.P_CODIGO_USUARIO,
                                  MENSAJE);
                  IF MENSAJE IS NOT NULL THEN
                    MENSAJE := 'ERROR';
                    MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
                    EXIT;
                  ELSE
                    MENSAJE := 'RECHAZO';
                  END IF;
                  EXIT;
                ELSE
                  IF TIPO != 'E' THEN
                    MENSAJE := NULL;
                   -- MOSTRAR_MENSAJE('ANTES DE nov 22','E',FALSE);
                    PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :FECHA_NVDAD,
                              AMPARO,
                              CONCEPTO,
                              VALOR,
                              CERTIFICADO,
                              0,
                              :GLOBAL.NOVEDAD_RETIRO,
                              ENTRO,
                              :PARAMETER.P_CODIGO_MODULO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_USUARIO,
                              'NO',
                              'SI',
                              :GLOBAL.PERIODO,
                              NULL,
                              NULL,
                              'N');
                   -- MOSTRAR_MENSAJE('despu DE nov 22','E',FALSE);
                    IF ENTRO = 0 THEN
                      insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                         to_char(sysdate),
                                         :AMP.APR_CDGO_AMPRO,
                                         :PARAMETER.P_CODIGO_RAMO,
                                         TO_CHAR(:SOLICITUD),
                                         TO_CHAR(:SES.SES_NMRO_PLZA),
                                         :GLOBAL.NOVEDAD_INGRESO,
                                         NULL,
                                         NULL,
                                         NULL,
                                         NULL,
                                         'RIVN_VLOR_DFRNCIA',
                                         TO_CHAR(:RVL_VLOR),
                                         TO_CHAR(:NUEVO_VALOR),
                                         :PARAMETER.P_CODIGO_MODULO,
                                         :PARAMETER.P_CODIGO_USUARIO,
                                         SYSDATE,
                                         'Pasa el límite permitido',
                                         MENSAJE);
                    END IF;
                    ENTRO   := 1;
                    RECHAZO := NULL;
                  ELSE
                    EXIT;
                  END IF;
                END IF;
              ELSE
                BEGIN
                  --MOSTRAR_MENSAJE('ANTES DE noved 33','E',FALSE);
                  PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            :PARAMETER.P_CODIGO_SUCURSAL,
                            :PARAMETER.P_CODIGO_COMPAÑIA,
                            :FECHA_NVDAD,
                            AMPARO,
                            CONCEPTO,
                            VALOR,
                            CERTIFICADO,
                            0,
                            :GLOBAL.NOVEDAD_RETIRO,
                            ENTRO,
                            :PARAMETER.P_CODIGO_MODULO,
                            MENSAJE,
                            :PARAMETER.P_CODIGO_USUARIO,
                            'NO',
                            'SI',
                            :GLOBAL.PERIODO,
                            NULL,
                            NULL,
                            'N');
                  --MOSTRAR_MENSAJE('desp DE nov 33','E',FALSE);
                EXCEPTION
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
                END;
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;
              END IF;
            END IF;
          END LOOP;
          CLOSE VALORES;
        END IF;
      END LOOP;
      CLOSE AMPAROS;
    --MOSTRAR_MENSAJE('SALE DE RETIRAR ADICIONALES ','E',FALSE);
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
      ELSE
        GO_BLOCK('AMP');
        GO_RECORD('1');
        FECHA_NOVEDAD := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
        /*FECHA_NOVEDAD := TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD')||'/'
               ||TO_CHAR(:FECHA_NVDAD,'MM')||'/'
               ||TO_CHAR(:FECHA_NVDAD,'YYYY')
        ||' 11:01:10','DD/MM/YYYY HH:MI:SS');*/
        INMUEBLE(:SOLICITUD,
                  FECHA_NOVEDAD,
                 :DRC.DIV_PLTCA_INMBLE,
                 :DRC.DIRECCION,
                 :DRC.TELEFONO,
                 :DRC.ESTRATO_INMBLE,
                  MENSAJE,
                 :PARAMETER.P_CODIGO_USUARIO,
                 :AMP.APR_CDGO_AMPRO,
                 :PARAMETER.P_CODIGO_RAMO,
                 :SES.SES_NMRO_PLZA,
                 :PARAMETER.P_CODIGO_CLASE,
                 :GLOBAL.NOVEDAD_CAMBIO,
                  ASEGURADO,
                 :DRC.DI_AREA);
        IF MENSAJE IS NULL THEN 
           BEGIN
        	   PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CAMBIO);
             COMMIT;
           EXCEPTION
        	   WHEN OTHERS THEN
        	     MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
           END;
        ELSE
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
      END IF;
      IF MENSAJE IS NULL THEN
        MOSTRAR_MENSAJE('Cambio de Inmueble Realizado.', 'I', FALSE);
        HIDE_WINDOW('PAGE_2');
        GO_BLOCK('SLC');
      END IF;
    END IF;
  END IF;
  GO_BLOCK('SLC');
  :SOLICITUD := :GLOBAL.SOLICITUD;
  DO_KEY('NEXT_ITEM');
  :GLOBAL.SOLICITUD := NULL;
  DO_KEY('NEXT_ITEM');
  GO_BLOCK('SLC');
  :global.direccion := null;
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L10262-L10734 | COBRO
PROCEDURE COBRO(TIPO_TASA         VARCHAR2,
                TASA              NUMBER,
                VALOR_ASEGURADO   NUMBER,
                INCLUYE_IVA       VARCHAR2,
                PORC_DESCUENTO    NUMBER,
                FECHA_LIQUIDACION DATE,
                CERTIFICADO       NUMBER,
                PERIODO           VARCHAR2,
                MENSAJE           OUT VARCHAR2) IS
  PRORRATA              NUMBER := 1;
  PRIMA_RETRO_NETA      NUMBER(18, 2) := 0;
  PRIMA_RETRO_ANUAL     NUMBER(18, 2) := 0;
  PRIMA_RETRO_TOTAL     NUMBER(18, 2) := 0;
  IVA_RETRO             NUMBER(18, 2) := 0;
  PRIMA_RETRO_NETA_ANT  NUMBER(18, 2) := 0;
  PRIMA_RETRO_ANUAL_ANT NUMBER(18, 2) := 0;
  PRIMA_RETRO_TOTAL_ANT NUMBER(18, 2) := 0;
  IVA_RETRO_ANT         NUMBER(18, 2) := 0;
  DESCUENTO             NUMBER(18, 2) := 0;
  DESCUENTO_ANT         NUMBER(18, 2) := 0;
  IVA                   NUMBER(18, 2);
  FECHA_ACTUAL          DATE;
  FECHA_S               DATE;
  FECHA_N               DATE;
  CUOTAS                NUMBER(4, 2);
  PRIMA_NETA            NUMBER := 0;
  MNMO_DEDUCIBLE        NUMBER := 0;
  PRIMA_NETA_ANUAL      NUMBER := 0;
  PRIMA_ANUAL           NUMBER := 0;
  PRIMA_ANUAL_ANT       NUMBER := 0;
  PRIMA_NETA_ANT        NUMBER := 0;
  PRIMA_TOTAL           NUMBER := 0;
  PRIMA_TOTAL_ANT       NUMBER := 0;
  PRIMA_TTAL_ANT        NUMBER := 0;
  IVA_PRIMA             NUMBER := 0;
  IVA_PRIMA_ANT         NUMBER := 0;
  RETRO_NETA            NUMBER := 0;
  RETRO_ANUAL           NUMBER := 0;
  RETRO_TOTAL           NUMBER := 0;
  IVA_RETRO             NUMBER := 0;
  RETRO_NETA_ANT        NUMBER := 0;
  RETRO_ANUAL_ANT       NUMBER := 0;
  RETRO_TOTAL_ANT       NUMBER := 0;
  RETRO_DESCUENTO       NUMBER := 0;
  RETRO_DESCUENTO_ANT   NUMBER := 0;
  IVA_RETRO_ANT         NUMBER := 0;
  VALOR_ASEGURADO_ANT   NUMBER := 0;
  VALOR_DESCUENTO       NUMBER := 0;
  VALOR_DESCUENTO_ANT   NUMBER := 0;
  FECHA_COBRO           DATE;
  VALOR_COBRAR          NUMBER(18, 2);
  ANTICIPADO            NUMBER(1) := 0;

  CURSOR TASAS(AMPARO VARCHAR2) IS
    SELECT TAP_TSA_BSCA,
		       TAP_TPO_TSA,
		       TAP_DSCNTO_TMDOR,
		       TAP_NMRO_CUOTAS,
		       TAP_INCLYE_IVA
		  FROM TRFA_AMPROS_PRDCTO
		 WHERE TAP_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		   AND TAP_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
		   AND TAP_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
		   AND TAP_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA
		   AND TAP_TPO_PLZA = 'C';
		CURSOR TASAS_POLIZAS(AMPARO VARCHAR2) IS
		  SELECT RRA_TSA_AMPRO, RRA_TPO_TSA
		    FROM RSGOS_RCBOS_AMPRO
		   WHERE RRA_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		     AND RRA_NMRO_ITEM = 0
		     AND RRA_NMRO_PLZA = :ANT_AGENCIA
		     AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		     AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
		     AND RRA_FCHA_MDFCCION =
		         (SELECT TRUNC(MAX(RRA_FCHA_MDFCCION))
		            FROM RSGOS_RCBOS_AMPRO
		           WHERE RRA_CDGO_AMPRO = AMPARO
		             AND RRA_NMRO_ITEM = :SOLICITUD
		             AND RRA_NMRO_PLZA = :ANT_AGENCIA
		             AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		             AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);
		CURSOR TASAS_RIESGO(AMPARO VARCHAR2) IS
		  SELECT RRA_TSA_AMPRO,
		         RRA_PRCNTJE_DDCBLE,
		         RRA_TPO_TSA,
		         RRA_VLOR_ASGRDO_FLTNTE
		    FROM RSGOS_RCBOS_AMPRO
		   WHERE RRA_CDGO_AMPRO = AMPARO
		     AND RRA_NMRO_ITEM = :SOLICITUD
		     AND RRA_NMRO_PLZA = :ANT_AGENCIA
		     AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		     AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
		     AND RRA_FCHA_MDFCCION =
		         (SELECT TRUNC(MAX(RRA_FCHA_MDFCCION))
		            FROM RSGOS_RCBOS_AMPRO
		           WHERE RRA_CDGO_AMPRO = AMPARO
		             AND RRA_NMRO_ITEM = :SOLICITUD
		             AND RRA_NMRO_PLZA = :ANT_AGENCIA
		             AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		             AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);
		

  CONTADOR      NUMBER := 1;
  PERIODOS      NUMBER(4) := 0;
  PERIODO_TASA  NUMBER(4);
  MESES         NUMBER(4);
  DIAS_VIGENCIA NUMBER := 1;
  DIAS_PERIODO  NUMBER := 1;
  DEDUCIBLE     NUMBER(4, 2) := 0;
  TASA_POLIZA   NUMBER(8, 5) := 0;
  TASA_RIESGO   NUMBER(8, 5) := 0;
  TIPO_POLIZA   VARCHAR2(1);
  TIPO_RIESGO   VARCHAR2(1);
  IVA_ANT       NUMBER(4, 2) := 0;
  FECHA         DATE;
  PRIMA         NUMBER;
  PRIMA_ANT     NUMBER;
BEGIN

  -- Trae el porcentaje de IVA definido
  BEGIN
    SELECT PAR_VLOR2
      INTO IVA
      FROM PRMTROS
     WHERE PAR_CDGO = '4' 
       AND PAR_MDLO = '6' 
       AND PAR_VLOR1 = '01' 
       AND PAR_FCHA_CREACION = (SELECT MAX(PAR_FCHA_CREACION)
									              FROM PRMTROS
									              WHERE PAR_VLOR1 = '01'
									                AND PAR_MDLO = '6' 
									                AND PAR_CDGO = '4');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
      ROLLBACK;
      RETURN;
    WHEN OTHERS THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
      ROLLBACK;
      RETURN;
  END;

  IF TIPO_TASA NOT IN ('M', 'U') THEN
    IF IVA_ANT = 0 THEN
      IVA_ANT := IVA;
    END IF;
  
    /*******************************************************************************
    **************/
    /* CALCULO DE LAS PRIMAS PARA CADA UNO DE LOS AMPAROS BASICOS        */
    /*******************************************************************************
    **************/
  
    IF TIPO_TASA = 'U' THEN
      PRIMA := (VALOR_ASEGURADO * TASA) / 100;
    ELSE
    
      PRIMA := ((VALOR_ASEGURADO * TASA) / 100) * PRORRATA;
    END IF;
    DESCUENTO     := (PRIMA * PORC_DESCUENTO) / 100;
    DESCUENTO_ANT := (PRIMA_ANT * PORC_DESCUENTO) / 100;
  
    /* VERIFICAR SI LA TARIFA DEL AMPARO INCLUYE IVA O NO */
  
    IF INCLUYE_IVA = 'N' THEN
      PRIMA           := PRIMA - DESCUENTO;
      PRIMA_NETA      := PRIMA;
      IVA_PRIMA       := (PRIMA * IVA) / 100;
      PRIMA_TOTAL     := PRIMA + IVA_PRIMA;
      PRIMA_ANUAL     := PRIMA * 12 * PRORRATA;
      PRIMA_ANT       := PRIMA_ANT - DESCUENTO_ANT;
      PRIMA_NETA_ANT  := PRIMA_ANT;
      IVA_PRIMA_ANT   := (PRIMA_ANT * IVA_ANT) / 100;
      PRIMA_TOTAL_ANT := PRIMA_ANT + IVA_PRIMA_ANT;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 12 * PRORRATA;
    ELSE
      PRIMA           := PRIMA - DESCUENTO;
      PRIMA_NETA      := PRIMA * (100 / (IVA + 100));
      IVA_PRIMA       := (PRIMA_NETA * (IVA / 100));
      PRIMA_TOTAL     := PRIMA;
      PRIMA_ANUAL     := PRIMA * 12 * PRORRATA;
      PRIMA_ANT       := PRIMA_ANT - DESCUENTO_ANT;
      PRIMA_NETA_ANT  := PRIMA_ANT * (100 / (IVA_ANT + 100));
      IVA_PRIMA_ANT   := (PRIMA_NETA_ANT * (IVA_ANT / 100));
      PRIMA_TOTAL_ANT := PRIMA_ANT;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 12 * PRORRATA;
    END IF;
  
    FECHA_N := TO_DATE(TO_CHAR(FECHA_LIQUIDACION, 'DD/MM/YYYY') || ' ' ||
                       '02:18:00',
                       'DD/MM/YYYY HH:MI:SS');
  
    IF TIPO_TASA = 'U' THEN
      PRIMA_ANUAL     := 0;
      PRIMA_ANUAL_ANT := 0;
      PERIODO_TASA    := 1;
    ELSIF TIPO_TASA = 'A' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 12);
      PRIMA_ANUAL     := PRIMA;
      PRIMA_ANUAL_ANT := PRIMA_ANT;
      PERIODO_TASA    := 12;
    ELSIF TIPO_TASA = 'S' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 6);
      PRIMA_ANUAL     := PRIMA * 2;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 2;
      PERIODO_TASA    := 6;
    ELSIF TIPO_TASA = 'T' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 3);
      PRIMA_ANUAL     := PRIMA * 4;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 4;
      PERIODO_TASA    := 3;
    ELSIF TIPO_TASA = 'B' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 2);
      PRIMA_ANUAL     := PRIMA * 6;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 6;
      PERIODO_TASA    := 2;
    END IF;
  
    IF :GLOBAL.CAMBIO_TIPO_TASA = '0' THEN
    
      BEGIN
        SELECT MAX(REN_FCHA_NVDAD), REN_VLOR_DFRNCIA
          INTO FECHA_COBRO, VALOR_COBRAR
          FROM RSGOS_RCBOS_NVDAD
         WHERE REN_NMRO_ITEM = :SOLICITUD
           AND REN_NMRO_PLZA = :ANT_AGENCIA
           AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND REN_CDGO_AMPRO = '01'
           AND REN_TPO_NVDAD = '14'
         GROUP BY REN_VLOR_DFRNCIA;
        MESES           := MONTHS_BETWEEN(FECHA_COBRO, FECHA_LIQUIDACION);
        PRIMA_NETA_ANT  := PRIMA_NETA_ANT * MESES / PERIODO_TASA;
        PRIMA_NETA      := PRIMA_NETA * MESES / PERIODO_TASA;
        IVA_PRIMA_ANT   := IVA_PRIMA_ANT * MESES / PERIODO_TASA;
        IVA_PRIMA       := IVA_PRIMA * MESES / PERIODO_TASA;
        PRIMA_TOTAL_ANT := PRIMA_ANT;
        PRIMA_TOTAL     := PRIMA;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          ANTICIPADO := 1;
        WHEN OTHERS THEN
          MENSAJE := 'Error al encontrar el cobro anticipado de la prima.';
          ROLLBACK;
          RETURN;
        
      END;
    ELSE
      ANTICIPADO := 1;
    END IF;
  
    FECHA := TO_DATE('01' || '/' || SUBSTR(PERIODO, 1, 2) || '/' ||
                     SUBSTR(PERIODO, 3, 4) || ' ' || '01:07:00',
                     'DD/MM/YYYY HH:MI:SS');
  
    IF ANTICIPADO = 0 THEN
      /*COBRA LA DIFERENCIA ENTRE EL MES DE LA NOVEDAD Y EL MES ANTERIOR A LA SIGUIENTE FECHA DE COBRO DEL RIESGO*/
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + PRIMA_NETA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '13'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA);
      
        IF SQL%NOTFOUND THEN
          INSERT INTO RSGOS_VGNTES_NVDDES
            (RIVN_FCHA_NVDAD,
             RIVN_CDGO_AMPRO,
             RIVN_RAM_CDGO,
             RIVN_NMRO_ITEM,
             RIVN_NMRO_PLZA,
             RIVN_CLSE_PLZA,
             RIVN_TPO_NVDAD,
             RIVN_VLOR_DFRNCIA,
             RIVN_FCHA_MDFCCION,
             RIVN_USRIO)
          VALUES
            (FECHA,
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '13',
             PRIMA_NETA,
             FECHA,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    
      /* ACTUALIZA EL CERTFICADO CON LA DIFERENCIA POR COBRAR*/
      BEGIN
        UPDATE CRTFCDOS
           SET CER_VLOR_PRMA_NTA   = CER_VLOR_PRMA_NTA + PRIMA_NETA,
               CER_VLOR_PRMA_TTAL  = CER_VLOR_PRMA_TTAL + PRIMA_TOTAL,
               CER_VLOR_SMA_ASGRDA = CER_VLOR_SMA_ASGRDA + VALOR_ASEGURADO,
               CER_VLOR_IVA        = CER_VLOR_IVA + IVA_PRIMA
         WHERE CER_NMRO_CRTFCDO = CERTIFICADO
           AND CER_NMRO_PLZA = :NUEVA_AGENCIA
           AND CER_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND CER_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        IF SQL%NOTFOUND THEN
          MENSAJE := 'ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
          ROLLBACK;
          RETURN;
        END IF;
      END;
    
      /* REGISTRA EL SIGUIENTE COBRO QUE DEBE TENER EL RIESGO*/
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_NMRO_PLZA = :NUEVA_AGENCIA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '14'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA_COBRO);
        IF SQL%NOTFOUND THEN
          INSERT INTO RSGOS_VGNTES_NVDDES
            (RIVN_FCHA_NVDAD,
             RIVN_CDGO_AMPRO,
             RIVN_RAM_CDGO,
             RIVN_NMRO_ITEM,
             RIVN_NMRO_PLZA,
             RIVN_CLSE_PLZA,
             RIVN_TPO_NVDAD,
             RIVN_VLOR_DFRNCIA,
             RIVN_FCHA_MDFCCION,
             RIVN_USRIO)
          VALUES
            (FECHA_COBRO,
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '14',
             VALOR_COBRAR,
             FECHA_COBRO,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO SIGUIENTE PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    ELSE
    
      /* REALIZA EL COBRO INICIAL PUES EL RIESGO VIENE DE UNA TASA DIFERENTE*/
    
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + PRIMA_NETA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '13'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA);
      
        IF SQL%NOTFOUND THEN
          INSERT INTO RSGOS_VGNTES_NVDDES
            (RIVN_FCHA_NVDAD,
             RIVN_CDGO_AMPRO,
             RIVN_RAM_CDGO,
             RIVN_NMRO_ITEM,
             RIVN_NMRO_PLZA,
             RIVN_CLSE_PLZA,
             RIVN_TPO_NVDAD,
             RIVN_VLOR_DFRNCIA,
             RIVN_FCHA_MDFCCION,
             RIVN_USRIO)
          VALUES
            (FECHA,
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '13',
             PRIMA_NETA,
             FECHA,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    
      /* ACTUALIZA EL CERTFICADO CON EL COBRO INICIAL*/
      BEGIN
        UPDATE CRTFCDOS
           SET CER_VLOR_PRMA_NTA   = CER_VLOR_PRMA_NTA + PRIMA_NETA,
               CER_VLOR_PRMA_TTAL  = CER_VLOR_PRMA_TTAL + PRIMA_TOTAL,
               CER_VLOR_SMA_ASGRDA = CER_VLOR_SMA_ASGRDA + VALOR_ASEGURADO,
               CER_VLOR_IVA        = CER_VLOR_IVA + IVA_PRIMA
         WHERE CER_NMRO_CRTFCDO = CERTIFICADO
           AND CER_NMRO_PLZA = :NUEVA_AGENCIA
           AND CER_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND CER_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        IF SQL%NOTFOUND THEN
          MENSAJE := 'ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
          ROLLBACK;
          RETURN;
        END IF;
      END;
    
      /* REGISTRA EL SIGUIENTE COBRO QUE DEBE TENER EL RIESGO*/
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_NMRO_PLZA = :NUEVA_AGENCIA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '14'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA_S);
        IF SQL%NOTFOUND THEN
          INSERT INTO RSGOS_VGNTES_NVDDES
            (RIVN_FCHA_NVDAD,
             RIVN_CDGO_AMPRO,
             RIVN_RAM_CDGO,
             RIVN_NMRO_ITEM,
             RIVN_NMRO_PLZA,
             RIVN_CLSE_PLZA,
             RIVN_TPO_NVDAD,
             RIVN_VLOR_DFRNCIA,
             RIVN_FCHA_MDFCCION,
             RIVN_USRIO)
          VALUES
            (FECHA_S,
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '14',
             PRIMA_NETA,
             FECHA_S,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO SIGUIENTE PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    END IF;
  
  END IF;
END COBRO;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L5526-L6528 | CESION_CONTRATO
PROCEDURE CESION_CONTRATO IS

  RECHAZO         VARCHAR2(3);
  TIPO            VARCHAR2(2);
  AMPARO          VARCHAR(2);
  FECHA_MORA      DATE;
  ENTRO           NUMBER;
  V_ENTRO         NUMBER:=0;
  MENSAJE         VARCHAR2(2000);
  CERTIFICADO     NUMBER;
  N               NUMBER;
  DIA             VARCHAR2(2);
  MES             VARCHAR2(2);
  AÑO             VARCHAR2(4);
  FECHA_NOVEDAD   DATE;
  POLIZA          NUMBER(10);
  FECHA           DATE;
  FECHA_INGRESO   DATE;
  PRIMER          VARCHAR2(8);
  EXISTE_ASEG     NUMBER;
  PRIMER_DIA      DATE;
  EXISTE_DCMNTOS  NUMBER;
  ULTIMO_DIA      DATE;
  DIAS_MES        NUMBER(3);
  MENSAJES        VARCHAR2(100);
  juridico        NUMBER(1);
  CONCEPTO        VARCHAR2(4);
  DESCRIPCION     VARCHAR2(100);
  VALOR           NUMBER(18, 2);
  CRTFCDO         NUMBER(10);
  FECHA_RETIRO    DATE;
  FECHA_DESOCUPACION DATE;
  TASA            NUMBER(5, 2);
  TIPO_TASA       VARCHAR2(1);
  VALOR_ASEGURADO NUMBER(18, 2);
  INCLUYE_IVA     VARCHAR2(1);
  ENTRO_H         VARCHAR2(1):= 'N'; 
  CUOTAS          NUMBER(4);
  PORC_DESCUENTO  NUMBER(5, 2);
  V_TIENE	 				VARCHAR2(1);
  V_ESTADO_SIN	  AVSOS_SNSTROS.SNA_ESTDO_SNSTRO%TYPE;
  V_ESTADO_PAGO   AVSOS_SNSTROS.SNA_ESTDO_PGO%TYPE;
  EXISTE_LIMITE   NUMBER;
  V_SNSTRO        NUMBER;
  EXISTE          VARCHAR2(1);
  FECHA_SUSPENSO  DATE;
  TARIFACION			AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE;
  TIPO_AMPARO 		AMPROS_PRDCTO.APR_TPO_AMPRO%TYPE;
  MENSAJE_INF			VARCHAR2(500);
  V_ASEGURADO			NUMBER;
  EXISTE_CNTRTO   NUMBER;
  FECHA_MAXIMA    DATE;
  FECHA_DESDE     DATE;
  EXISTE_LIQ      NUMBER;
  V_POLIZA        NUMBER;
  V_PERIODO       VARCHAR2(6);
  FECHA_PAGO      DATE;
  V_MENSAJE       VARCHAR2(1000);
  S_MENSAJE       VARCHAR2(1000);
  FECHA_HASTA     DATE;
  TIPO_LIQ        VARCHAR2(2);
  DIAS            NUMBER;
  V_FECHA_RETIRO    DATE;
  /* Req. 17094 */
  -- INICIO
  V_TPOPLZA				PLZAS.POL_TPOPLZA%TYPE;
  V_COBER					NUMBER;
  V_LIMITE			      NUMBER;
  
  -- FIN  

  CURSOR AMPAROS IS
    SELECT APR_CDGO_AMPRO, APR_TRFCION_EXTRNA,APR_TPO_AMPRO
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO 
       AND APR_TPO_AMPRO = 'A'
       AND APR_ESTDO_AMPRO = 'V';

  CURSOR VALORES IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR
      FROM RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
     WHERE RVL_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND RVL_NMRO_ITEM = :SOLICITUD
       AND RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RVL_CNCPTO_VLOR = VPR_CDGO
     ORDER BY RVL_CNCPTO_VLOR;
     
   CURSOR C_VALORES(P_SNSTRO   NUMBER) IS
    SELECT AMN_CNCPTO, SUM(AMN_VLOR) VALOR 
      FROM AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = P_SNSTRO
       AND AMN_VLOR > 0
       GROUP BY AMN_CNCPTO;

  CURSOR VALORES_ANTERIORES(AMPARO VARCHAR2) IS
    SELECT RAV_CNCPTO_VLOR, RAV_VLOR
      FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
     WHERE RAV_CDGO_AMPRO = AMPARO
       AND RAV_CDGO_AMPRO NOT IN ('02', '03')
       AND RAV_NMRO_ITEM = :SOLICITUD
       AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RAV_CNCPTO_VLOR = VPR_CDGO
       AND TRUNC(RAV_FCHA_MDFCCION) =
           (SELECT TRUNC(MAX(RAV_FCHA_MDFCCION))
              FROM RSGOS_RCBOS_AVLOR
             WHERE RAV_CDGO_AMPRO = AMPARO
               AND RAV_CDGO_AMPRO NOT IN ('02', '03')
               AND RAV_NMRO_ITEM = :SOLICITUD
               AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);

  CURSOR DEUDAS(P_SOLICITUD NUMBER) IS
    SELECT DVA_FCHA_MRA
      FROM DDAS_VGNTES_ARRNDMNTOS
     WHERE DVA_NMRO_SLCTUD = P_SOLICITUD AND
           (DVA_ESTDO = '01' OR DVA_ESTDO = '03');

 FECHA_ING_AMPARO DATE;
 R_VALORES        C_VALORES%ROWTYPE;
 
BEGIN
	
  IF :AMP.APR_CDGO_AMPRO != '01' THEN
    MOSTRAR_MENSAJE('La Cesión de Contrato sólo puede realizarse para el Amparo Básico.','E',TRUE);
  ELSE
    -- mantis 52546 GGM. 10/02/2017 se debe actualizar el registro si existe en la tabla de RSGOS_VGNTES_CNTRTOS Y DTLLE_DCMNTOS_SNSTRO así no este siniestrada actualmente, 
    -- porque si se ingresa el siniestro despues queda diferente el # de la póliza en este tabla y en avsos_snstros. Por eso las cartas toman la póliza anterior
    --
    SELECT COUNT(8)
      INTO EXISTE_CNTRTO
      FROM RSGOS_VGNTES_CNTRTOS
     WHERE RVC_NMRO_ITEM = :SOLICITUD;
     
     SELECT COUNT(8)
      INTO EXISTE_DCMNTOS
      FROM DTLLE_DCMNTOS_SNSTRO
     WHERE DDS_NMRO_ITEM = :SOLICITUD;
    	
    IF NVL(EXISTE_CNTRTO,0) = 0 THEN
    	NULL;
    ELSIF NVL(EXISTE_CNTRTO,0) = 1 THEN
      BEGIN
        UPDATE RSGOS_VGNTES_CNTRTOS
           SET RVC_NMRO_PLZA = :NUEVA_AGENCIA
         WHERE RVC_NMRO_ITEM = :SOLICITUD; 
            /* AND RVC_NMRO_PLZA = :SES.SES_NMRO_PLZA
             AND RVC_FCHA_MDFCCION = (SELECT MAX(RVC_FCHA_MDFCCION)  FROM RSGOS_VGNTES_CNTRTOS 
                                       WHERE  RVC_NMRO_ITEM = :SOLICITUD 
                                         AND RVC_NMRO_PLZA = :SES.SES_NMRO_PLZA );*/  ---DAP 14/10/2011 SE incluye para que no falle cuando tiene mas de un reg.
                                         
         IF NVL(EXISTE_DCMNTOS,0) > 0 THEN                                         
           UPDATE DTLLE_DCMNTOS_SNSTRO
              SET DDS_NMRO_PLZA = :NUEVA_AGENCIA
            WHERE DDS_NMRO_ITEM = :SOLICITUD;    
         END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al actualizar rsgos_vgntes_cntrtos para ' ||to_char(:solicitud),'e',true);
          RETURN;
      END;
    ELSIF NVL(EXISTE_CNTRTO,0) > 1 THEN
    	MOSTRAR_MENSAJE('Error. Existe más de un registro en la información del contrato.','e',true);
      RETURN;
    END IF;
    

         	 BEGIN
			          SELECT HL.HST_LIMITE_MESES
			            INTO V_LIMITE
			            FROM HIST_LIMITES_COB_INDEM HL
			           WHERE HL.HST_SOLICITUD   = :SOLICITUD
			             AND   HL.HST_TIPO_LIMITE = 'I'
			             AND     HL.HST_FCHA_ACT    =
			              (
			                  SELECT
			                          MAX(HL1.HST_FCHA_ACT)
			                  FROM
			                          HIST_LIMITES_COB_INDEM HL1
			                  WHERE   HL1.HST_TIPO_LIMITE = 'I'
			                  AND     HL1.HST_SOLICITUD   = :SOLICITUD
			                  AND     HL1.HST_SOLICITUD   = HL.HST_SOLICITUD
			                  AND     HL1.HST_NMRO_PLZA   = HL.HST_NMRO_PLZA);	
            EXCEPTION 
  	          WHEN OTHERS THEN
  	            V_LIMITE  := 0;
            END;   
--    
    --MOSTRAR_MENSAJE('LIMITE DE IND '||V_LIMITE||' '||:NUEVA_AGENCIA,'I',FALSE);


          -- SPPC. 23/09/2021 ajuste optimizacion límite de indemnización.GD-514
          BEGIN
          	 INSERT INTO HIST_LIMITES_COB_INDEM
          	 VALUES(:SOLICITUD,:NUEVA_AGENCIA,'I',V_LIMITE,NULL,NULL,SYSDATE);
           EXCEPTION
          WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error actualizando el límite de la póliza2.','E',TRUE);
           END;
          
          
          	 BEGIN
			          SELECT HL.HST_LIMITE_MESES
			            INTO V_COBER
			            FROM HIST_LIMITES_COB_INDEM HL
			           WHERE HL.HST_SOLICITUD   = :SOLICITUD
			             AND   HL.HST_TIPO_LIMITE = 'C'
			             AND     HL.HST_FCHA_ACT    =
			              (
			                  SELECT
			                          MAX(HL1.HST_FCHA_ACT)
			                  FROM
			                          HIST_LIMITES_COB_INDEM HL1
			                  WHERE   HL1.HST_TIPO_LIMITE = 'C'
			                  AND     HL1.HST_SOLICITUD   = :SOLICITUD
			                  AND     HL1.HST_SOLICITUD   = HL.HST_SOLICITUD
			                  AND     HL1.HST_NMRO_PLZA   = HL.HST_NMRO_PLZA);	
            EXCEPTION 
  	          WHEN OTHERS THEN
  	            V_COBER  := 0;
            END;   
--		  
--MOSTRAR_MENSAJE('LIMITE DE COB '||V_COBER||' '||:NUEVA_AGENCIA,'I',FALSE);

           BEGIN
          	 INSERT INTO HIST_LIMITES_COB_INDEM
          	 VALUES(:SOLICITUD,:NUEVA_AGENCIA,'C',V_COBER,NULL,NULL,SYSDATE);
           EXCEPTION
          WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error actualizando el límite de la póliza2.','E',TRUE);
           END;
           
          


  	
    /* VERIFICA SI LA SOLICITUD SE ENCUENTRA SINIESTRADA */
    Juridico := NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,
                                        :PARAMETER.P_CODIGO_RAMO,
                                        :AMP.APR_CDGO_AMPRO);
    If Juridico = 1 Then
      mostrar_mensaje('La solicitud se encuentra siniestrada. El sistema actualizará en siniestros con la póliza a la cual están haciendo la cesión.','I', FALSE);
    
      OPEN DEUDAS(:SOLICITUD);
      LOOP
        FETCH DEUDAS
          INTO FECHA_MORA;
        IF DEUDAS%NOTFOUND THEN
          EXIT;
        ELSE
        	
        
        BEGIN
           -- INSERTA EL REGISTRO DE AUDITORIA DE LA CESION QUE SE REALIZA SOBRE EL SINIESTRO
           INSERTAR_REGISTRO(:SOLICITUD,FECHA_MORA,:NUEVA_AGENCIA,:SES.SES_NMRO_PLZA);
          EXCEPTION
           WHEN OTHERS THEN
             MOSTRAR_MENSAJE('Error registrando factura negativa. '||sqlerrm,'E',TRUE);
          END;
          
        	-- VERIFICA SI EL SINIESTRO ESTA SUSPENDIDO POR EL RETIRO DE LA POLIZA
        	-- ANTERIOR PARA REACTIVAR EL PAGO CON LA NUEVA PÓLIZA.
          BEGIN
        	  SELECT SNA_ESTDO_PGO,SNA_ESTDO_SNSTRO, SNA_NMRO_SNSTRO,SNA_NMRO_PLZA
        	    INTO V_ESTADO_PAGO,V_ESTADO_SIN, V_SNSTRO, V_POLIZA
        	    FROM AVSOS_SNSTROS
        	   WHERE SNA_NMRO_ITEM = :SOLICITUD
        	     AND SNA_FCHA_SNSTRO = FECHA_MORA;
        	     
        	  IF V_ESTADO_SIN = '02' AND V_ESTADO_PAGO = '04' THEN
        	  	 V_ESTADO_PAGO := '01';
        	  ELSIF V_ESTADO_SIN = '05' AND V_ESTADO_PAGO = '02' THEN
        	  	 V_ESTADO_PAGO := '04';
        	  ELSIF V_ESTADO_SIN = '01' AND V_ESTADO_PAGO = '02' THEN
        	  	 V_ESTADO_PAGO := '00';
        	  END IF;	
        	  
          EXCEPTION
          	WHEN OTHERS THEN
          	  MOSTRAR_MENSAJE('Error consultando el estado de pago del siniestro '||to_char(fecha_mora,'dd/mm/yyyy'),'E',TRUE);
          END;

          /*ACTUALIZAR EL NUMERO DE LA POLIZA EN LAS TABLAS DE SINIESTROS*/
          BEGIN
            UPDATE AVSOS_SNSTROS
               SET SNA_NMRO_PLZA = :NUEVA_AGENCIA
                --   SNA_ESTDO_PGO = V_ESTADO_PAGO
             WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                   SNA_FCHA_SNSTRO = FECHA_MORA;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
          END;
        
          BEGIN
            UPDATE DDAS_ARRNDTRIOS
               SET DAR_NMRO_PLZA = :NUEVA_AGENCIA
             WHERE DAR_NMRO_SLCTUD = :SOLICITUD AND
                   DAR_FCHA_MRA = FECHA_MORA;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error actualizando la póliza en ddas_arrndtrios.','E',TRUE);
          END;
          
          -- Mantis #11699 para el caso hubo cesión de contrato y no se levanto la suspensión por lo cual hay que adicionar el código. GGM. 26/11/2012
          BEGIN
            UPDATE SSPNSNES_SNSTROS SSN
               SET SSN.SSN_FCHA_LVNTE_SSPNSION = SYSDATE
             WHERE SSN.SSN_NMRO_SNSTRO =  V_SNSTRO
               AND SSN.SSN_CDGO_SSPNSION = '21'
               AND SSN.SSN_FCHA_ACTLZCION = (SELECT MAX(SS.SSN_FCHA_ACTLZCION)
                                               FROM SSPNSNES_SNSTROS SS
                                              WHERE SSN.SSN_NMRO_SNSTRO =  SS.SSN_NMRO_SNSTRO 
                                                AND SSN.SSN_CDGO_SSPNSION = SS.SSN_CDGO_SSPNSION); 
          EXCEPTION
          	WHEN OTHERS THEN
          	  MOSTRAR_MENSAJE('Error actualizando el levante de la suspensión.','E',TRUE);
          END;
          
          -- SE VALIDA PRIMERO SI SE LEVANTO EL SUSPENSO PARA LA ULTIMA SUSPENSION SI LA HAY , SOLUCION DEL MANTIS No. 4210 GGM. 30/01/2012
          -- Y SABER SI SIGUE SUSPENDIDO O NO
          PRC_VALIDA_ORDEN(V_SNSTRO,EXISTE,FECHA_SUSPENSO); 
          IF EXISTE = 'S' THEN
          -- SI ENCUENTRA OTRA SUSPENSION DIFERENTE A LA DEL RETIRO QUE NO HAYA SIDO LEVANTADA ACTUALIZA EL ESTADO DE SNSTRO A SUSPENDIDO PORQUE EL SINIESTRO LA DEJA EN 04
          -- Y EL ESTADO DE LA LIQUIDACION A VIGENTE(01) PARA ACTIVAR EL PAGO .
          
            BEGIN
              UPDATE AVSOS_SNSTROS
                 SET SNA_ESTDO_PGO = '02'
               WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                     SNA_FCHA_SNSTRO = FECHA_MORA;
            EXCEPTION
              WHEN OTHERS THEN
               MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
            END; 
            MOSTRAR_MENSAJE('El siniestro se encuentra suspendido por otra causal que no es el retiro del seguro, no se activaran los pagos.','I',FALSE);
          ELSE 
  break;        	
          	
            -- validar si existe una liquidacion vigente para el periodo actual mantis 89335 GGM 23/09/2020
            -- Valida el valor de la liquidacion mayor a cero origen G
            V_ENTRO := 0;     
            FECHA_PAGO     := PKG_SINIESTROS.FUN_FECHA_PAGO(:SOLICITUD,FECHA_MORA,V_POLIZA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,V_PERIODO);
            V_FECHA_RETIRO := FECHA_RETIRO_SEG(:SOLICITUD,V_POLIZA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,'01'); 
            IF TO_CHAR(V_FECHA_RETIRO,'MMYYYY') != V_PERIODO THEN
              IF V_ESTADO_SIN IN ('01','02') THEN  
              	IF V_ESTADO_PAGO = '03' THEN  -- validar objetado y suspendido
              		NULL;
                ELSE
	                BEGIN
		                SELECT MAX(LQT_FCHA_HSTA)
		                  INTO FECHA_MAXIMA
		                  FROM LQDCNES_DTLLE, VLRES_LQDCION
		                 WHERE LQT_NMRO_SLCTUD = :SOLICITUD
		                   AND LQT_NMRO_SNSTRO = V_SNSTRO
		                   AND LQT_ESTDO_LQDCION = '03'
		                   AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
		                   AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
		                   AND LQT_PRDO = VLQ_PRDO
		                   AND LQT_SERIE = VLQ_SERIE
		                   AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		                   AND VLQ_ORGEN IN ('G','O','C');

	                  FECHA_DESDE := FECHA_MAXIMA + 1;
		                IF TO_CHAR(SYSDATE,'MMYYYY') = TO_CHAR(FECHA_PAGO,'mmyyyy') THEN
	    	              IF TO_CHAR(FECHA_MORA,'DD') != '01' THEN 
	    		              IF TO_CHAR(SYSDATE,'MM') = '02' AND TO_NUMBER(TO_CHAR(FECHA_MORA,'DD')) > TO_NUMBER(TO_CHAR(LAST_DAY(SYSDATE),'DD')) THEN
	               			    FECHA_HASTA := TO_DATE(TO_CHAR(LAST_DAY(SYSDATE),'DD')||to_char(SYSDATE,'MMYYYY'),'DDMMYYYY');
	    		              ELSE
	    		                IF TO_CHAR(FECHA_MORA,'DD') = 31 and to_char(FECHA_PAGO,'MM') in ('04','06','09') THEN  
	    			                FECHA_HASTA := TO_DATE('30'||to_char(SYSDATE,'MMYYYY'),'DDMMYYYY');
	    		                ELSE
	    		                  FECHA_HASTA := TO_DATE(TO_CHAR(FECHA_MORA,'DD')||to_char(SYSDATE,'MMYYYY'),'DDMMYYYY')-1;	
	    		                END IF;
	               	      END IF;
	                    ELSE
	                      FECHA_HASTA  := LAST_DAY(sysdate);
	                    END IF;
	                  ELSE
	    	              IF TO_CHAR(FECHA_MORA,'DD') != '01' THEN 
	    		              IF TO_CHAR(FECHA_MORA,'DD') = 31 and to_char(FECHA_PAGO,'MM') in ('04','06','09') THEN  
	    	                  FECHA_HASTA := TO_DATE('30'||to_char(FECHA_PAGO,'MMYYYY'),'DDMMYYYY');
	    		              ELSE 
	    		                FECHA_HASTA := TO_DATE(TO_CHAR(FECHA_MORA,'DD')||to_char(FECHA_PAGO,'MMYYYY'),'DDMMYYYY')-1;
	    		              END IF;	
	                    ELSE
	    	                FECHA_HASTA  := LAST_DAY(FECHA_PAGO);
	    	              END IF;
	                  END IF;  

	                  SELECT NVL(COUNT(8),0)
		                  INTO EXISTE_LIQ
		                  FROM LQDCNES_DTLLE, VLRES_LQDCION
		                 WHERE LQT_NMRO_SLCTUD = :SOLICITUD
		                   AND LQT_NMRO_SNSTRO = V_SNSTRO
		                   AND LQT_ESTDO_LQDCION = '01'
		                   AND (LQT_FCHA_DSDE BETWEEN FECHA_DESDE AND FECHA_HASTA
		                    OR LQT_FCHA_HSTA BETWEEN FECHA_DESDE AND FECHA_HASTA)
		                   AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
		                   AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
		                   AND LQT_PRDO = VLQ_PRDO
		                   AND LQT_SERIE = VLQ_SERIE
		                   AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		                   AND VLQ_ORGEN IN ('G','O','C');

		                IF NVL(EXISTE_LIQ,0) > 0 THEN
	                    SELECT LQT_FCHA_HSTA + 1
		                    INTO FECHA_DESDE
		                    FROM LQDCNES_DTLLE, VLRES_LQDCION
		                   WHERE LQT_NMRO_SLCTUD = :SOLICITUD
		                     AND LQT_NMRO_SNSTRO = V_SNSTRO
		                     AND LQT_ESTDO_LQDCION = '01'
		                     AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
		                     AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
		                     AND LQT_PRDO = VLQ_PRDO
		                     AND LQT_SERIE = VLQ_SERIE
		                     AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		                     AND VLQ_ORGEN IN ('G','O','C');

		                  UPDATE LQDCNES
		                     SET LQD_FCHA_PGO = FECHA_PAGO
		                   WHERE LQD_NMRO_SLCTUD = :SOLICITUD
		                    AND EXISTS (SELECT * FROM LQDCNES_DTLLE, VLRES_LQDCION
		                                 WHERE LQT_NMRO_SLCTUD = LQD_NMRO_SLCTUD
		                                   AND LQT_TPO_LQDCION = LQD_TPO_LQDCION
		                                   AND LQT_PRDO = LQD_PRDO
								                       AND LQT_NMRO_SNSTRO = V_SNSTRO
								                       AND LQT_ESTDO_LQDCION = '01'
								                       AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
								                       AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
								                       AND LQT_PRDO = VLQ_PRDO
								                       AND LQT_SERIE = VLQ_SERIE
								                       AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
								                       AND VLQ_ORGEN IN ('G','O','C'));
		                   	              	
		                END IF;
	              	
	              	  IF FECHA_DESDE <= FECHA_HASTA THEN
		              	  V_MENSAJE := NULL;
		              	  V_ENTRO := 1;
	              	  BEGIN
		                    PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO(:SOLICITUD,
		                                                              FECHA_MORA,
		                                                              :PARAMETER.P_CODIGO_RAMO,
		                                                              V_SNSTRO,
		                                                              :PARAMETER.P_CODIGO_SUCURSAL,
		                                                              :PARAMETER.P_CODIGO_COMPAÑIA,
		                                                              :NUEVA_AGENCIA,
		                                                              :PARAMETER.P_CODIGO_CLASE,
		                                                              :PARAMETER.P_CODIGO_USUARIO,
		                                                              FECHA_DESDE,
		                                                              FECHA_HASTA,
		                                                              'Se genera liquidación por cesión de contrato para reactivar el pago');
		                    
	                      BEGIN
                          UPDATE AVSOS_SNSTROS
                             SET SNA_ESTDO_PGO = '01'
                           WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                                 SNA_FCHA_SNSTRO = FECHA_MORA;
                        EXCEPTION
                          WHEN OTHERS THEN
                            MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
                        END;                                       
		              	  EXCEPTION
		                    WHEN OTHERS THEN
		                      MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
		                  END;
		                END IF;
  		            EXCEPTION
	                  WHEN OTHERS THEN
	                    MOSTRAR_MENSAJE('Error consultando fecha de pago  ' || SQLERRM,'E',TRUE);
		              END;
	              END IF;
	            END IF;
	          END IF;
            
	          -- SI NO ENCUENTRA OTRA SUSPENSION ACTUALIZA EL ESTADO DE SNSTRO A VIGENTE 
            -- Y EL ESTADO DE LA LIQUIDACION A VIGENTE(01) PARA ACTIVAR EL PAGO .

            BEGIN
              UPDATE LQDCNES_DTLLE
                 SET LQT_ESTDO_LQDCION = '01'
               WHERE LQT_NMRO_SLCTUD = :SOLICITUD
                 AND LQT_NMRO_SNSTRO = V_SNSTRO
                 AND LQT_ESTDO_LQDCION = '02'
                 AND LQT_FCHA_MDFCCION >= FECHA_SUSPENSO;
            EXCEPTION
            	WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error actualizando el estado de la liquidación a vigente.'||sqlerrm,'E',TRUE);
            END;
    
            IF V_ENTRO = 0 THEN
            	BEGIN
              UPDATE AVSOS_SNSTROS
                 SET SNA_ESTDO_PGO = V_ESTADO_PAGO
               WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                     SNA_FCHA_SNSTRO = FECHA_MORA;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
              END; 
            END IF;
          END IF;
          
          SELECT L.LIR_LMTE_INDMNZCION
            INTO V_LIMITE
            FROM LMTES_IND_RSGOS L
           WHERE LIR_NMRO_ITEM = :SOLICITUD
             AND LIR_FCHA_MRA  = FECHA_MORA;
           
          IF V_LIMITE = 0 THEN
            MOSTRAR_MENSAJE('No existe límite de pagos para la solicitud y fecha de Mora','E',TRUE);
          ELSE
            BEGIN
              UPDATE LMTES_IND_RSGOS
                 SET LIR_NMRO_PLZA = :NUEVA_AGENCIA
               WHERE LIR_NMRO_ITEM = :SOLICITUD AND
                     LIR_FCHA_MRA  = FECHA_MORA;
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error actualizando el límite de la póliza.','E',TRUE);
            END;
          END IF;


          BEGIN
            -- VERIFICA SI EL SINIESTRO TIENE FACTURA NEGATIVA CON LA PÓLIZA ANTERIOR
            -- Y REGISTRA EN UNA TABLA DE DEUDAS POR POLIZA ESTE VALOR PARA QUE LE SEA COBRADO
            -- A LA POLIZA ANTERIOR
            VERIFICAR_FACTURA_N(:SOLICITUD,FECHA_MORA,:NUEVA_AGENCIA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,V_TIENE);

            IF V_TIENE = 'S' THEN
              -- BORRAR LA LIQUIDACION DE LA FACTURA NEGATIVA PARA QUE NO SEA COBRADA A 
              -- LA NUEVA POLIZA
              BORRAR_LIQUIDACION_NEG(:SOLICITUD,FECHA_MORA);
            END IF;

          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error registrando factura negativa. '||sqlerrm,'E',TRUE);
          END;
        
        END IF;
      END LOOP;
      CLOSE DEUDAS;
    End if;
    
    /* VERIFICA SI EL RETIRO DE LA POLIZA ACTUAL HA SIDO EFECTUADO */
    BEGIN
      SELECT REN_FCHA_NVDAD, REN_NMRO_CRTFCDO
        INTO FECHA_RETIRO, CRTFCDO
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
         AND REN_NMRO_ITEM = :SOLICITUD
         AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
         AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
         AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
         AND REN_TPO_NVDAD = :GLOBAL.NOVEDAD_RETIRO
         AND REN_FCHA_NVDAD =
             (SELECT MAX(REN_FCHA_NVDAD)
                FROM RSGOS_RCBOS_NVDAD REN
               WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                 AND REN_NMRO_ITEM = :SOLICITUD
                 AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
                 AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                 AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                 AND REN_TPO_NVDAD = :GLOBAL.NOVEDAD_RETIRO
                 AND REN_NMRO_ITEM = REN_NMRO_ITEM);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MOSTRAR_MENSAJE('El retiro de la solicitud para la póliza actual no se encuentra registrado. No se puede realizar la Cesión de Contrato.','E',TRUE);
    END;
    
    -- VERIFICA QUE NO ESTE ASEGURADA MANTIS 42469 GGM. 27/01/2016 PORQUE ASI ENCUENTRE LE RETIRO CON LA ANTERIOR POLIZA DEBE CONSULTAR QUE NO ESTE ASEGURADA
    SELECT COUNT(8)
      INTO EXISTE_ASEG
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = :SOLICITUD;
     
    IF NVL(EXISTE_ASEG,0) > 0 THEN
    	 MOSTRAR_MENSAJE('El retiro de la solicitud NO se encuentra registrado. No se puede realizar la Cesión de Contrato.','E',TRUE);
    END IF;

    
    /*TRAE LA FECHA DE INGRESO DEL RIESGO */
    BEGIN
    	
    	FECHA_INGRESO := fecha_ingreso_seg(:SOLICITUD,:SES.SES_NMRO_PLZA,:PARAMETER.P_CODIGO_CLASE, :PARAMETER.P_CODIGO_RAMO,'01');
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('No se encuentra la fecha de ingreso de la solicitud al riesgo. No se puede realizar la Cesión de Contrato.','E',TRUE);
    END;

    	-- SE ELIMINA ESTE CASO YA QUE LUZ MARINA EN CORREO #28269283 DE 20/09/2006 CONFIRMA QUE LA CESION 
    	-- DEBE TOMAR LAS TASAS DE LA NUEVA POLIZA SI ESTA TIENE TASA ESPECIAL O LA DEL AMPARO ACTUAL.    
    /* TRAE LA TASA Y EL TIPO DE TASA DEL RIESGO RETIRADO */
    /*BUSCAR_TASA(TASA,
                TIPO_TASA,
                PORC_DESCUENTO,
                VALOR_ASEGURADO,
                CUOTAS,
                INCLUYE_IVA,
                :NUEVA_AGENCIA,
                MENSAJE);*/                
    ---             
    IF MENSAJE IS NOT NULL THEN
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
    
    /* REALIZA EL INGRESO DEL BASICO A LA NUEVA POLIZA */
    DIA           := TO_CHAR(FECHA_INGRESO, 'DD'); ---  01
    MES           := TO_CHAR(FECHA_INGRESO, 'MM'); ---  03
    AÑO           := TO_CHAR(FECHA_INGRESO, 'YYYY'); ---  2001
    FECHA_NOVEDAD := TO_DATE(DIA || '/' || MES || '/' || AÑO || ' ' ||
                             '01:09:00',
                             'DD/MM/YYYY HH:MI:SS'); --- 01/03/2001 01:09:00
    POLIZA        := :POL.NUEVA_AGENCIA; --- 557
    ENTRO         := 0;
    GO_BLOCK('RAV');
    GO_RECORD('1');
    SYNCHRONIZE;
   
    RECHAZO    := NULL;
    PRIMER     := '01' || :GLOBAL.PERIODO; ---  01032001
    PRIMER_DIA := TO_DATE(PRIMER, 'DDMMYYYY'); ---  01032001
    ULTIMO_DIA := LAST_DAY(PRIMER_DIA); ---  31032001
    DIAS_MES   := TO_NUMBER(TO_CHAR(ULTIMO_DIA, 'DD')); ---  31
    
--    MOSTRAR_MENSAJE('POL: '||POLIZA||' FECHA PD: '||PRIMER_DIA||' FECHA UD: '||ULTIMO_DIA, 'I', FALSE);
    
    certificados(POLIZA,
                 :PARAMETER.P_CODIGO_RAMO,
                 :PARAMETER.P_CODIGO_CLASE,
                 CERTIFICADO,
                 DIAS_MES,
                 PRIMER_DIA,
                 ULTIMO_DIA,
                 MENSAJES,
                 :PARAMETER.P_CODIGO_USUARIO);

    IF MENSAJES IS NOT NULL THEN
      MOSTRAR_MENSAJE(MENSAJES, 'E', TRUE);
    END IF;
    LOOP
      BEGIN	
        PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                  POLIZA,
                  :PARAMETER.P_CODIGO_CLASE,
                  :PARAMETER.P_CODIGO_RAMO,
                  :PARAMETER.P_CODIGO_SUCURSAL,
                  :PARAMETER.P_CODIGO_COMPAÑIA,
                  FECHA_NOVEDAD,
                  :AMP.APR_CDGO_AMPRO,
                  :RVL_CNCPTO_VLOR,
                  0,
                  CERTIFICADO,
                  :NUEVO_VALOR,
                  :GLOBAL.NOVEDAD_INGRESO,
                  ENTRO,
                  :PARAMETER.P_CODIGO_MODULO,
                  MENSAJE,
                  :PARAMETER.P_CODIGO_USUARIO,
                  'SI',
                  'SI',
                  :GLOBAL.PERIODO,
                  null,
                  null,
                  'N');
                  -- SE ELIMINA ESTE CASO YA QUE LUZ MARINA EN CORREO #28269283 DE 20/09/2006 CONFIRMA QUE LA CESION 
    	            -- DEBE TOMAR LAS TASAS DE LA NUEVA POLIZA SI ESTA TIENE TASA ESPECIAL O LA DEL AMPARO ACTUAL.
                  --TIPO_TASA,
                  --TASA);
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;

      EXCEPTION
        WHEN OTHERS THEN
          message('Sale de Novedades' || TO_CHAR(SQLCODE));
      END;
      BEGIN
        CESION_CON(:SOLICITUD,
                   POLIZA,
                   :PARAMETER.P_CODIGO_CLASE,
                   :PARAMETER.P_CODIGO_RAMO,
                   :PARAMETER.P_CODIGO_SUCURSAL,
                   :PARAMETER.P_CODIGO_COMPAÑIA,
                   FECHA_RETIRO,
                   :AMP.APR_CDGO_AMPRO,
                   :RVL_CNCPTO_VLOR,
                   0,
                   CERTIFICADO,
                   :NUEVO_VALOR,
                   :GLOBAL.NOVEDAD_CESION,
                   ENTRO,
                   MENSAJE,
                   :PARAMETER.P_CODIGO_USUARIO,
                   :GLOBAL.PERIODO,
                   :PARAMETER.P_CODIGO_MODULO);
      EXCEPTION
        WHEN OTHERS THEN
          message('Sali de Cesión' || sqlerrm);
      END;
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        EXIT;
      END IF;
      IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
        EXIT;
      ELSE
        ENTRO   := 1;
        RECHAZO := NULL;
        NEXT_RECORD;
      END IF;
    END LOOP;
    :GLOBAL.SOLICITUD := :SOLICITUD;
    /* COBRA LAS PRIMAS DESDE LA FECHA DE RETIRO HASTA EL MES ANTERIOR DEL SIGUIENTE COBRO.*/
    /* ESTE CASO SOLAMENTE PARA LOS RIESGOS CUYO TIPO DE TASA SEA DIFERENTE A LA MENSUAL   */
    COBRO(TIPO_TASA,
          TASA,
          VALOR_ASEGURADO,
          INCLUYE_IVA,
          PORC_DESCUENTO,
          FECHA_RETIRO,
          CERTIFICADO,
          :GLOBAL.PERIODO,
          MENSAJE);
    IF MENSAJE IS NOT NULL THEN
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
    
    
    /* ingresar los amparos adicionales si los tiene */
    FECHA           := TRAER_FECHA(:SES_NMRO_PLZA,
                                   :PARAMETER.P_CODIGO_RAMO,
                                   :PARAMETER.P_CODIGO_CLASE,
                                   MENSAJE);
                                   
--    MOSTRAR_MENSAJE('POL: '||:SES_NMRO_PLZA||' FECHA: '||FECHA, 'I', FALSE);
                                       
    :GLOBAL.PERIODO := to_char(fecha, 'MMYYYY');
    OPEN AMPAROS;
    LOOP
      FETCH AMPAROS
        INTO AMPARO, TARIFACION,TIPO_AMPARO;
      IF AMPAROS%NOTFOUND THEN
        EXIT;
      ELSE      
        OPEN VALORES_ANTERIORES(AMPARO);
        ENTRO := 0;
        LOOP
          FETCH VALORES_ANTERIORES
            INTO CONCEPTO, VALOR;
          IF VALORES_ANTERIORES%NOTFOUND THEN
            EXIT;
          ELSE
          	  	-- TOMA LA FECHA DE INGRESO DEL AMPARO
             BEGIN
      	      SELECT REN_FCHA_NVDAD
      	        INTO FECHA_ING_AMPARO
      	        FROM RSGOS_RCBOS_NVDAD
      	       WHERE REN_NMRO_ITEM  = :SOLICITUD
      	         AND REN_CDGO_AMPRO = AMPARO
      	         AND REN_NMRO_PLZA  = :SES_NMRO_PLZA
      	         AND ROWNUM   = 1       --DAP. 11-OCT-2007 Puede tener mas de un registro en historico.
      	         AND REN_TPO_NVDAD  = '01';
             EXCEPTION
        	    WHEN NO_DATA_FOUND THEN
                MOSTRAR_MENSAJE('NO se encontro fecha de ingreso del amparo '||amparo,'e',TRUE);
             END;
    
             IF TARIFACION = 'S' THEN
             	 -- LA FECHA DE INGRESO DEL ANEXO NO PUEDE SER RETROACTIVA
             	 FECHA_ING_AMPARO := PRIMER_DIA;             
             	 
             	 -- SI LA SOLICITUD ESTA SINIESTRADA NO DEBE PERMITIR EL INGRESO DEL ANEXO DE HOGAR. SPPC. 04/10/2012.
             	 If Juridico = 1 THEN
             	 	EXIT;
             	 END IF;
             	 
               IF ENTRO = 0 THEN
                 --MOSTRAR_MENSAJE('2','E',FALSE);
                 -- VALIDA SI LA POLIZA TIENE LA MARCA, SI LA CIUDAD TIENE ASISTENCIA O SI EL DESTINO 
                 -- ES EL VALIDO PARA HOGAR. SI LA VALIDACION SALE CON ERROR NO SE PUEDE INGRESAR
                 -- EL AMPARO DE HOGAR .SPPC. 04/10/2012.
                                 
                 PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                             :GLOBAL.NOVEDAD_INGRESO,
                             :SOLICITUD,
                             POLIZA,
                             :PARAMETER.P_CODIGO_CLASE,
                             :PARAMETER.P_CODIGO_RAMO,
                             AMPARO,
                             FECHA_ING_AMPARO,
                             CERTIFICADO,
                             CONCEPTO,
                             VALOR,
                             :PARAMETER.P_CODIGO_COMPAÑIA,
                             :PARAMETER.P_CODIGO_SUCURSAL,
                             TIPO_AMPARO,
                             RECHAZO,
                             MENSAJE,
                             :PARAMETER.P_CODIGO_MODULO,
                             :PARAMETER.P_CODIGO_USUARIO,
                             MENSAJE_INF,
                             V_ASEGURADO,
                             'N',
                             :SES_DSTNO_INMBLE,
                             :DIV_PLTCA,
                             'S',
                             null,null); 
                  -- MANTIS 43578  GGM 17/05/2016 SI ES EL CODIGO 73 DONDE LA FECHA DE INGRESO DE HOGAR ES DIFERENTE AL PERIOSO ACTUAL DEBE INFORMAR AL USUARIO PERO SE DEBE HACER LA CESIÓN
                  IF RECHAZO = 73 THEN
                  	RECHAZO := NULL;
                  END IF;                               
                  IF RECHAZO IS NOT NULL THEN
                  	EXIT;
                  END IF;
               END IF;
             	              	             
             END IF;
             -- MANTIS 43578 GGM 17/05/2016 CONFIRMA DIANA MALDONADO QUE EN LA CESION DEBE CONSERVAR LA FECHA DE INGRESO DEL AMPARO DE HOGAR Y SE DEBE INFORMAR AL USUARIO 
             IF TARIFACION = 'S' AND FECHA_INGRESO != FECHA_ING_AMPARO THEN  
             	 IF ENTRO_H = 'N' THEN  
             	   ENTRO_H := 'S'; 
    	           --MOSTRAR_MENSAJE('La fecha de Ingreso del amparo de Hogar es diferente a la fecha del periodo actual  '||FECHA_INGRESO||'  -  '||FECHA_ING_AMPARO,'I',FALSE);
    	           null;
    	           -- se quita el mensaje informativo, según nota del mantis 43578 25/07/2016 GGM. 
    	         END IF;
    	         FECHA_ING_AMPARO := FECHA_INGRESO;
             END IF;      
             
          	 BEGIN
              PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                        POLIZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        FECHA_ING_AMPARO,
                        AMPARO,
                        CONCEPTO,
                        0,
                        CERTIFICADO,
                        VALOR,
                        :GLOBAL.NOVEDAD_INGRESO,
                        ENTRO,
                        :PARAMETER.P_CODIGO_MODULO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_USUARIO,
                        'SI',
                        'SI',
                        :GLOBAL.PERIODO,
                        NULL,
                        NULL,
                        'N');
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
            END;
            
            BEGIN
              INGRESA_CUOTAS_AMPARO(:SOLICITUD,
                                    :ANT_AGENCIA,
                                    POLIZA,
                                    AMPARO,
                                    :PARAMETER.P_CODIGO_CLASE,
                                    :PARAMETER.P_CODIGO_RAMO,
                                    :GLOBAL.PERIODO);
            EXCEPTION
              WHEN OTHERS THEN
                MENSAJE := SQLERRM;
            END;
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;

          END IF;
        
        END LOOP;
        CLOSE VALORES_ANTERIORES;
      END IF;
    END LOOP;
    CLOSE AMPAROS;
    /* 
        begin
          select rvi_nmro_plza 
            into poliza 
            from rsgos_vgntes
           where rvi_nmro_item=:solicitud;
                 --mostrar_mensaje(to_char(poliza),'e',false);
        exception
          when no_data_found then
               mostrar_mensaje('no encontro en vigentes s','e',false);
         end;
    */
    GO_BLOCK('AMP');
    GO_RECORD('1');
    GO_BLOCK('SLC');
    :SOLICITUD := :GLOBAL.SOLICITUD;
    DO_KEY('NEXT_ITEM');
    IF MENSAJE IS NULL THEN
      IF :GLOBAL.DESTINO != :SES_DSTNO_INMBLE THEN
        UPDATE SLCTDES_ESTDIOS
           SET SES_DSTNO_INMBLE = :SES_DSTNO_INMBLE
         WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización del destino del inmueble.','E',TRUE);
        END IF;
      END IF;
      IF :GLOBAL.TIPO != :SES_TPO_INMBLE THEN
        UPDATE SLCTDES_ESTDIOS
           SET SES_TPO_INMBLE = :SES_TPO_INMBLE
         WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización del tipo del inmueble.','E',TRUE);
        END IF;
      END IF;
      IF :GLOBAL.DIRECCION != :SES_DRCCION THEN
        UPDATE DIRECCIONES
           SET DI_DIRECCION = :SES_DRCCION,
               DI_DIVPOL_CODIGO = :DIV_PLTCA,
               DI_ESTRTO  = :ESTRTO,
               DI_AREA    = :SES.DI_AREA
         WHERE DI_SOLICITUD = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización de la dirección.','E',TRUE);
        END IF;
      END IF;

      /* Req. 17094 */
      -- INICIO
      SELECT POL_TPOPLZA
        INTO V_TPOPLZA
        FROM PLZAS
       WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA;
      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE('Error en la consulta del tipo de poliza.','E',TRUE);
      END IF;
      IF V_TPOPLZA = 'C' AND :SES_ESTRATEGIA = '3' THEN
      	UPDATE SLCTDES_ESTDIOS
      	   SET SES_ESTRATEGIA = '5'
      	 WHERE SES_NMRO = :SOLICITUD;
      	IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización de la estrategia.','E',TRUE);
        END IF;
      END IF;
      -- FIN
      
        --15/10/2021 Luis Felipe Santander Rivero - lsantander@asesoftware.com  - Estcore-4126
		    --Se quintan comentarios debido a que la no actualización de la tabla SLCTDES_ESTDIOS genero errores en SIOS, luego de realizar una cesión de Póliza.
        --Se agrega el manejo de NOTFOUND para ESTCORE-9216
      BEGIN
      	UPDATE SLCTDES_ESTDIOS
          SET SES_NMRO_PLZA = POLIZA
        WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
        	UPDATE SLCTDES_ESTDIOS
            SET SES_NMRO_PLZA = POLIZA
          WHERE SES_NMRO = (SELECT ARR_SES_NMRO
                            FROM ARRNDTRIOS
                            WHERE ARR_NMRO_SLCTUD = :SOLICITUD);
          END IF;
      EXCEPTION
        WHEN OTHERS THEN 
          MOSTRAR_MENSAJE('Error en la actualización de la póliza.','E',TRUE);
      END;
     

      BEGIN
        PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CESION);
        COMMIT;
        MOSTRAR_MENSAJE('Cesión de Contrato Realizada.', 'I', FALSE);
      EXCEPTION
      	WHEN OTHERS THEN
       	  MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
      END;
    ELSE
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
    ENTRO := 0;
  END IF;
    GO_BLOCK('SLC');
    DO_KEY('NEXT_ITEM');
    GO_BLOCK('SLC');
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L7167-L7205 | DEVOLUCION_PRIMAS
PROCEDURE DEVOLUCION_PRIMAS(SOLICITUD    IN NUMBER,
                            POLIZA       IN NUMBER,
                            CLASE_POLIZA IN VARCHAR2,
                            RAMO         IN VARCHAR2,
                            DEVOLUCION   IN NUMBER) IS

MENSAJE     VARCHAR2(2000);
CERTIFICADO NUMBER:=0;

BEGIN
	-- CUANDO LA DEVOLUCIÓN ES POSITIVA SE HACE DESCUENTO A LA POLIZA
	-- CUANDO LA DEVOLUCIÓN ES NEGATIVO SE REINTEGRA A LA POLIZA
	IF VALIDAR_DEVOLUCION(:DEVOLUCION) = 'S' THEN
		IF :RAZON IS NULL THEN
			 MOSTRAR_MENSAJE('No ha incluido la razón por la cual hace la devolución de la prima','E',TRUE);
		ELSE			
      PKG_OPERACION.PRC_DEV_PRIMAS(:SOLICITUD,POLIZA,:PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,
                 :FECHA_NVDAD,CLASE_POLIZA,RAMO,DEVOLUCION,MENSAJE,:PARAMETER.P_CODIGO_USUARIO,
                 :GLOBAL.NOVEDAD_DEVOLUCION,:AMP.APR_CDGO_AMPRO,:PARAMETER.P_CODIGO_MODULO,
                 :RAZON, :AMP.APR_TRFCION_EXTRNA);
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      ELSE
        BEGIN
      	  PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_DEVOLUCION);
          COMMIT;
          MOSTRAR_MENSAJE('Devolución de Primas Realizada.','E',FALSE);
        EXCEPTION
        	WHEN OTHERS THEN
        	  MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
        END;
      END IF;
   END IF;
  END IF;  
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('No se pudo realizar la devolución de primas. '||SQLERRM,'E',TRUE);
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L11545-L11581 | DEVOLUCION_PRIMAS_POLIZA
PROCEDURE DEVOLUCION_PRIMAS_POLIZA(POLIZA       IN NUMBER,
                                   CLASE_POLIZA IN VARCHAR2,
                                   RAMO         IN VARCHAR2,
                                   DEVOLUCION   IN NUMBER) IS

MENSAJE     VARCHAR2(2000);
CERTIFICADO NUMBER:=0;
FECHA       DATE;

BEGIN
	IF VALIDAR_DEVOLUCION(:DEVOLUCION_POL)= 'S' THEN
		IF :RAZON_POL IS NULL THEN
			 MOSTRAR_MENSAJE('No ha incluido la razón por la cual hace la devolución de la prima','E',TRUE);
		ELSE					
      FECHA := TRAER_FECHA(POLIZA,:PARAMETER.P_CODIGO_RAMO,:PARAMETER.P_CODIGO_CLASE,MENSAJE);  
      PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(POLIZA,:PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,
                        FECHA,CLASE_POLIZA,RAMO,DEVOLUCION,MENSAJE,:PARAMETER.P_CODIGO_USUARIO,
                        :GLOBAL.NOVEDAD_DEVOLUCION,'01',:PARAMETER.P_CODIGO_MODULO,:RAZON_POL);
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      ELSE
        BEGIN
      	  PRC_GRABA_NOVEDAD(10);
          COMMIT;
          MOSTRAR_MENSAJE('Devolución de Primas Realizada.','I',FALSE);
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
        END;
      END IF;
    END IF;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('No se pudo realizar la devolución de primas. Consulte al administrador del sistema. '||sqlerrm,'E',TRUE); 
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L1881-L1911 | PRE-INSERT (DIR)
:DIR.DI_USRIO := :PARAMETER.P_CODIGO_USUARIO;
:DIR.DI_FCHA_MDFCCION := SYSDATE;

-- DEBE VALIDAR SI EL RIESGO TIENE COBERTURA DE HOGAR PARA VER
-- SI ES VALIDO EL CAMBIO. SPPC. 04/10/2012.
BEGIN
	DECLARE
		V_ASEGURADO	NUMBER;
		
  BEGIN
    SELECT 1 --'S'
      INTO V_ASEGURADO
      FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A
     WHERE R.RVA_NMRO_ITEM = :DIR.DI_SOLICITUD
       AND R.RVA_CDGO_AMPRO = A.APR_CDGO_AMPRO
       AND A.APR_TRFCION_EXTRNA = 'S';
     
     -- VALIDA SI LA NUEVA CIUDA TIENE COBERTURA DE HOGAR. 
     IF PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(:DIR.DI_DIVPOL_CODIGO) = 'N' THEN
   	    MOSTRAR_MENSAJE('No puede realizar el ingreso de esta dirección. El riesgo tiene amparo de hogar y esta ciudad no tiene convenio de asistencia.','E',TRUE);
     END IF;
   
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
  END;
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L2178-L2195 | WHEN-BUTTON-PRESSED (DIR.SALIR_DIR)
IF :DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL THEN
     BEGIN
	  PRC_GRABA_NOVEDAD(17);
    COMMIT;
    MOSTRAR_MENSAJE('El ingreso de la dirección fue realizada.','E',false);
  EXCEPTION
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
  END;
  HIDE_WINDOW('PAGE_8');
  GO_BLOCK('SLC');
ELSE
  GO_BLOCK('DIR');
  GO_ITEM('DIR.DI_DIVPOL_CODIGO');	
  MOSTRAR_MENSAJE('Debe digitar la dirección del riesgo.','E',true);
END IF;

```


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AJSTES_SNSTROS: AJS_FCHA_AJSTE!, AJS_CDGO_AJSTDOR!, AJS_RAM_CDGO!, AJS_NMRO_SNSTRO!, AJS_VLOR_AJSTE!, AJS_VLOR_HNRRIOS!, AJS_USRIO!, AJS_FCHA_MDFCCION!
- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CLSE_PLZAS: CPZ_CDGO!, CPZ_RAM_CDGO!, CPZ_DSCRPCION!, CPZ_SLCTUD_PLZA!, CPZ_SEC_SLCTUD!, CPZ_SEC_PLZA!, CPZ_SEC_CRTFCDO!, CPZ_USRIO!, CPZ_FCHA_MDFCCION!, CPZ_PLZO_DIAS_PGO
- CNSCTVOS_EXTRCTOS: CSE_NMRO_EXTRCTO, CSE_SUC_CDGO!, CSE_CIA_CDGO!, CSE_USRIO!, CSE_FCHA_MDFCCION!
- CNV_RADICACIONES: POLIZA!, CLASE!, RAMO!, SOLICITUD!, FECHA!, TIPO_SOLICITUD!, CODIGO_CONVENIO!
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DATOS_CONTRATOS: SECUENCIA_CONTRATO!, SOLICITUD!, POLIZA!, CLASE!, RAMO!, FECHA_INICIO_CONTRATO!, PERIODO_INICIAL!, PERIODO_PORROGA!, CANON_INICIAL!, TIPO_AUMENTO_CANON!, MONTO_AUMENTO_CANON!, USUARIO_CREACION!, FECHA_CREACION!, CUOTA_INICIAL, TIPO_AUMENTO_CUOTA, MONTO_AUMENTO_CUOTA, FECHA_INICIO_CUOTA, USUARIO_MODIFICACION, FECHA_MODIFICACION, INCLUYE_IVA_COMERCIAL, DATOS_REALES
- DDAS_ARRNDTRIOS: DAR_NMRO_SLCTUD!, DAR_FCHA_MRA!, DAR_TPO_ARRNDTRIO!, DAR_TPO_IDNTFCCION!, DAR_NMRO_IDNTFCCION!, DAR_NMRO_PLZA!, DAR_CLSE_PLZA!, DAR_RAM_CDGO!
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- DTLLE_DCMNTOS_SNSTRO: DDS_NMRO_ITEM!, DDS_CODIGO_DOCUMENTO!, DDS_NMRO_PLZA!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LMTES_IND_RSGOS: LIR_NMRO_ITEM!, LIR_FCHA_MRA!, LIR_NMRO_PLZA!, LIR_CLSE_PLZA!, LIR_RAM_CDGO!, LIR_LMTE_INDMNZCION!, LIR_USRIO!, LIR_FCHA_MDFCCION!, LIR_FCHA_RTRO, LIR_FCHA_INGRSO, LIR_FCHA_AMNTO, LIR_CNTDAD_PGOS, LIR_ULTMA_FCHA_HSTA, LIR_OBSRVCNES, LIR_CNTDAD_AUMNTO
- LQDCNES: LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER!, LQD_FCHA_MDFCCION!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- NVDDES_CTA: NVC_CDGO_AMPRO!, NVC_NMRO_ITEM!, NVC_NMRO_PLZA!, NVC_CLSE_PLZA!, NVC_RAM_CDGO!, NVC_TPO_NVDAD!, NVC_FCHA_NVDAD!, NVC_NMRO_CRTFCDO!, NVC_USRIO!, NVC_FCHA_ACTLZCION!
- PD_NOVEDADES_SEGURO: SECUENCIA, SOLICITUD!, POLIZA, NOVEDAD, CONCEPTO, VALOR_ANTERIOR, VALOR_NUEVO, FECHA_NOVEDAD, ESTADO, FECHA_CREACION, USUARIO_CREACION, CARGUE_SIMON, FECHA_ENVIO_SIMON, ERROR_CARGUE_SIMON
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
- RETIROS_SEGURO_COBERTURA: SECUENCIA!, SOLICITUD!, POLIZA!, FECHA_RETIRO!, FECHA_INGRESO, LIMITE, USUARIO, FECHA_CREACION
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AMPRO: RRA_CDGO_AMPRO!, RRA_NMRO_CRTFCDO!, RRA_NMRO_ITEM!, RRA_NMRO_PLZA!, RRA_CLSE_PLZA!, RRA_RAM_CDGO!, RRA_NMRO_IDNTFCCION!, RRA_TPO_IDNTFCCION!, RRA_VLOR_ASGRDO_TTAL!, RRA_VLOR_ASGRDO_FLTNTE!, RRA_VLOR_PRMA_NTA!, RRA_VLOR_PRMA_ANUAL!, RRA_FCHA_DSDE_ACTUAL!, RRA_FCHA_HSTA_ACTUAL!, RRA_DIAS_VGNCIA_ACTUAL!, RRA_TPO_TSA!, RRA_TSA_AMPRO!, RRA_PRCNTJE_DDCBLE!, RRA_TPO_DDCBLE!, RRA_MNMO_DDCBLE!, RRA_PRCNTJE_INDCE!, RRA_VLOR_BSE_INDCE!, RRA_USRIO!, RRA_FCHA_MDFCCION!, RRA_PRCNTJE_DSCNTO, RRA_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR: RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NVDAD: REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_RCBOS_NVLOR: RNV_FCHA_NVDAD!, RNV_CDGO_AMPRO!, RNV_NMRO_ITEM!, RNV_NMRO_CRTFCDO!, RNV_NMRO_PLZA!, RNV_CLSE_PLZA!, RNV_RAM_CDGO!, RNV_CNCPTO_VLOR!, RNV_VLOR!, RNV_USRIO!, RNV_FCHA_MDFCCION!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_CNTRTOS: RVC_NMRO_ITEM!, RVC_NMRO_PLZA!, RVC_CLSE_PLZA!, RVC_RAM_CDGO!, RVC_FCHA_INCCION_CNTRTO, RVC_PRDO_INCIAL, RVC_PRDO_PRRGA, RVC_TPO_AMNTO, RVC_MNTO_AMNTO, RVC_LGLZCION_FSCAL_SN, RVC_FRMA_ARRNDTRIOS_SN, RVC_FRMA_ARRNDDOR_SN, RVC_DSTNO_INMBLE, RVC_RNNCIA_RQRMNTOS_SN, RVC_SLDRDAD_SN, RVC_ARRNDTRIOS_CRRCTOS_SN, RVC_TPO_CLSLA, RVC_VLOR_CLSLA, RVC_ESTDO_INFRMCION, RVC_FCHA_ESTDO, RVC_USRIO_ESTDO, RVC_USRIO, RVC_FCHA_MDFCCION, RVC_NBMRO_CLSLA, RVC_CNON_INCIAL, RVC_AGENCIA_SN, RVC_DIRECCION_SN, RVC_CESIONES_SN, RVC_CER_PAGO_IMP_SN, RVC_CTA_ADMON_INICIAL, RVC_PRCNTJE_AMNTO_CTA, RVC_NTFCCION_CSION, RVC_TPO_AMNTO_CTA, RC_FCHA_INCIO_CTA, MARCA_ENVIO_CARTERA, FECHA_ENVIO_CARTERA, OBSERVACION, RVC_FCHA_FINAL_CNTRTO, RVC_CLSULA_PNAL
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- RSGOS_VGNTES_NVLOR: RVNV_FCHA_NVDAD!, RVNV_CDGO_AMPRO!, RVNV_RAM_CDGO!, RVNV_NMRO_ITEM!, RVNV_NMRO_PLZA!, RVNV_CLSE_PLZA!, RVNV_CNCPTO_VLOR!, RVNV_VLOR!, RVNV_USRIO!, RVNV_FCH_MDFCCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SSPNSNES_SNSTROS: SSN_NMRO_SNSTRO!, SSN_RAM_CDGO!, SSN_CDGO_AMPRO!, SSN_CDGO_SSPNSION!, SSN_FCHA_SSPNSION!, SSN_TXTO, SSN_USRIO!, SSN_FCHA_ACTLZCION!, SSN_FCHA_LVNTE_SSPNSION, SSN_CDGO_MDLO
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
- VLRES_LQDCION: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- V_DIVISION_POLITICAS: COD_PAIS!, NOM_PAIS!, NIV_PAIS!, CODAZZI_PAIS, COD_DPTO!, NOM_DPTO!, NIV_DPTO!, CODAZZI_DPTO, COD_CIU!, NOM_CIU!, NIV_CIU!, CODAZZI_CIU, CODIGO_CIU!
- V_TIPO_INMUEBLE: CODIGO, DESCRIPCION, VALOR
- PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_DESTINO IN VARCHAR2, P_FECHA_INICIO IN DATE, P_TIPO_AUMENTO IN VARCHAR2, P_PORCENTAJE IN NUMBER, P_IVA_COMERCIAL IN VARCHAR2)
- PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(P_AMPARO IN VARCHAR2, P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_COMPANIA IN VARCHAR2, P_SUCURSAL IN VARCHAR2, P_DESTINO IN VARCHAR2, P_CIUDAD IN NUMBER, P_NOVEDAD_REINGRESO IN VARCHAR2, P_MODULO IN VARCHAR2, P_USUARIO IN VARCHAR2, P_PERIODO IN VARCHAR2)
- PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2, P_IDENTIFICACION IN NUMBER, P_SOLICITUD IN NUMBER, P_CONCEPTO IN VARCHAR2, P_VALOR_ASEGURADO OUT NUMBER, P_VALOR_PRIMA OUT NUMBER)
- PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE_POLIZA IN VARCHAR2, P_RAMO IN VARCHAR2, P_SUCURSAL IN VARCHAR2, P_COMPANIA IN VARCHAR2, P_FECHA_NOVEDAD IN/OUT DATE, P_AMPARO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_VALOR_ANT IN NUMBER, P_CERTIFICADO IN NUMBER, P_VALOR IN NUMBER, P_NOVEDAD IN VARCHAR2, P_ENTRO IN/OUT NUMBER, P_MODULO IN VARCHAR2, P_MENSAJE IN/OUT VARCHAR2, P_USUARIO IN VARCHAR2, P_CESION IN VARCHAR2, P_COBRAR IN VARCHAR2, P_PERIODO IN VARCHAR2, P_TIPO_TASA_P IN VARCHAR2, P_TASA_P IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2, P_RLZO_AMNTO_CP OUT VARCHAR2)
- PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(DIVISION_POLITICA IN NUMBER) RETURN VARCHAR2
- PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD(FECHA_LIQUIDACION IN/OUT DATE, PERIODO IN VARCHAR2, PRIMA_NETA IN NUMBER, PRIMA_ANUAL IN NUMBER, PRIMA_TOTAL IN NUMBER, IVA_PRIMA IN NUMBER, PRIMA_NETA_ANT IN NUMBER, PRIMA_ANUAL_ANT IN NUMBER, PRIMA_TOTAL_ANT IN NUMBER, IVA_PRIMA_ANT IN NUMBER, DESCUENTO IN NUMBER, DESCUENTO_ANT IN NUMBER, PRIMA_RETRO_NETA IN/OUT NUMBER, PRIMA_RETRO_ANUAL IN/OUT NUMBER, PRIMA_RETRO_TOTAL IN/OUT NUMBER, IVA_RETRO IN/OUT NUMBER, PRIMA_RETRO_NETA_ANT IN/OUT NUMBER, PRIMA_RETRO_ANUAL_ANT IN/OUT NUMBER, PRIMA_RETRO_TOTAL_ANT IN/OUT NUMBER, IVA_RETRO_ANT IN/OUT NUMBER, MODULO IN VARCHAR2, CESION IN VARCHAR2, TIPO_TASA IN VARCHAR2, MENSAJE IN/OUT VARCHAR2)
- PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(L_AMPARO IN VARCHAR2, L_DSTNO_INMBLE IN VARCHAR2, L_PARAMETRO_IVA IN VARCHAR2, L_SOLICITUD IN NUMBER, L_RAMO IN VARCHAR2, L_VLOR_ASEGURADO OUT NUMBER, L_MENSAJE OUT VARCHAR2)
- PKG_OPERACION.PRC_DEV_PRIMAS(SOLICITUD IN NUMBER, POLIZA IN NUMBER, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN DATE, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, DEVOLUCION IN NUMBER, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, NOVEDAD IN VARCHAR2, AMPARO IN VARCHAR2, MODULO IN VARCHAR2, RAZON IN VARCHAR2, TARIFACION IN VARCHAR2)
- PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(POLIZA IN NUMBER, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN DATE, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, DEVOLUCION IN NUMBER, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, NOVEDAD IN VARCHAR2, AMPARO IN VARCHAR2, MODULO IN VARCHAR2, RAZON IN VARCHAR2)
- PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(L_SOLICITUD IN NUMBER, L_AMPARO IN VARCHAR2, L_PARAMETRO_IVA IN VARCHAR2)
- PKG_OPERACION.PRC_LIQUIDACION(SOLICITUD IN NUMBER, RAMO IN VARCHAR2, POLIZA IN NUMBER, FECHA_LIQUIDACION IN DATE, CLASE IN VARCHAR2, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, VALOR_ANT IN NUMBER, VALOR IN NUMBER, IVA IN NUMBER, PERIODO IN VARCHAR2, USUARIO IN VARCHAR2, PRIMA_NETA_ANT IN/OUT NUMBER, PRIMA_NETA IN/OUT NUMBER, PRIMA_TOTAL_ANT IN/OUT NUMBER, PRIMA_TOTAL IN/OUT NUMBER, PRIMA_ANUAL_ANT IN/OUT NUMBER, PRIMA_ANUAL IN/OUT NUMBER, IVA_PRIMA_ANT IN/OUT NUMBER, IVA_PRIMA IN/OUT NUMBER, PORC_DESCUENTO IN/OUT NUMBER, CUOTAS OUT NUMBER, MENSAJE IN/OUT VARCHAR2, TASA IN/OUT NUMBER, TIPO_TASA IN/OUT VARCHAR2, TIPO_TASA_P IN VARCHAR2, TASA_P IN NUMBER, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, NOVEDAD IN VARCHAR2)
- PKG_OPERACION.PRC_NOVEDADES(SOLICITUD IN NUMBER, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN/OUT DATE, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, VALOR_ANT IN NUMBER, CERTIFICADO IN NUMBER, VALOR IN NUMBER, NOVEDAD IN VARCHAR2, ENTRO IN/OUT NUMBER, MODULO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, CESION IN VARCHAR2, COBRAR IN VARCHAR2, PERIODO IN VARCHAR2, TIPO_TASA_P IN VARCHAR2, TASA_P IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2)
- PKG_OPERACION.PRC_VALIDA_MANUAL(AUTOMATICO IN VARCHAR2, TIPO_NOVEDAD IN VARCHAR2, NMRO_SLCTUD IN NUMBER, NMRO_POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, AMPARO IN VARCHAR2, FECHA_NOVEDAD IN DATE, CERTIFICADO IN/OUT NUMBER, CONCEPTO IN VARCHAR2, VALOR IN NUMBER, COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO_AMPARO IN VARCHAR2, RESULTADO OUT NUMBER, MENSAJE IN/OUT VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, MENSAJE_INF IN/OUT VARCHAR2, TTAL_ASGRADO IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2, P_DESTINO_INMUEBLE IN VARCHAR2, P_DVSION_POLITICA IN NUMBER, P_SINPRIMA IN VARCHAR2, P_IVA IN VARCHAR2, P_TA_EXCEPCIONES IN VARRAY)
- PKG_SINIESTROS.FUN_FECHA_PAGO(P_SOLICITUD IN NUMBER, P_FECHA_MORA IN DATE, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE | (P_SINIESTRO IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE
- PK_TERCEROS.F_NOMBRES(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2
- PK_TERCEROS.PRC_VALIDAR_DIRECCION(P_DIRECCION IN VARCHAR2, P_DIRECCION_ESTANDAR OUT VARCHAR2, P_MENSAJE_SALIDA OUT VARCHAR2, P_CODIGO_SALIDA OUT NUMBER)
- ACTUALIZAR_TASA(CDGO_AMPRO IN VARCHAR2, CODIGO_RAMO IN VARCHAR2, CODIGO_SUCURSAL IN VARCHAR2, CODIGO_COMPANIA IN VARCHAR2, TASA IN NUMBER, SLCTUD IN NUMBER, CLASE IN VARCHAR2, POLIZA IN NUMBER, CODIGO_USUARIO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2)
- BORRAR_LIQUIDACION_NEG(P_SOLICITUD IN NUMBER, P_FECHA_MORA IN DATE)
- BUSCAR_CERTIFICADO(POLIZA IN NUMBER, CLASE_POLIZA IN NUMBER, RAMO IN NUMBER, CERTIFICADO IN/OUT NUMBER)
- CERTIFICADOS(POLIZA IN NUMBER, RAMO IN VARCHAR2, CLASE_POLIZA IN VARCHAR2, CERTIFICADO IN/OUT NUMBER, DIAS_MES IN NUMBER, PRIMER_DIA IN DATE, ULTIMO_DIA IN DATE, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2)
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- ENVIAR_CORREO(PP_FUENTE IN VARCHAR2, PP_DESTINO IN VARCHAR2, PP_TOPIC IN VARCHAR2, PP_TEXTO IN VARCHAR2)
- FECHA_INGRESO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FECHA_RETIRO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FUN_CIUDADES_AUTORIZADAS(P_CODIGO IN NUMBER, P_SUCURSAL IN VARCHAR2) RETURN VARCHAR2
- INMUEBLE(SOLICITUD IN NUMBER, FECHA_NOVEDAD IN DATE, DIV_POLITICA IN NUMBER, DIRECCION IN VARCHAR2, TELEFONO IN VARCHAR2, ESTRATO IN NUMBER, MENSAJE OUT VARCHAR2, USUARIO IN VARCHAR2, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, NOVEDAD IN VARCHAR2, VALOR_ASEGURADO IN NUMBER, P_METRAJE IN NUMBER)
- INSERTAR_AUDITORIA(TABLA IN VARCHAR2, LLAVE1 IN VARCHAR2, LLAVE2 IN VARCHAR2, LLAVE3 IN VARCHAR2, LLAVE4 IN VARCHAR2, LLAVE5 IN VARCHAR2, LLAVE6 IN VARCHAR2, LLAVE7 IN VARCHAR2, LLAVE8 IN VARCHAR2, LLAVE9 IN VARCHAR2, LLAVE10 IN VARCHAR2, CAMPO IN VARCHAR2, VALOR_ANT IN VARCHAR2, VALOR IN VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, FECHA IN DATE, RAZON IN VARCHAR2, MENSAJE OUT VARCHAR2)
- INSERTAR_CERTIFICADO(POLIZA IN NUMBER, CLASE IN VARCHAR2, RAMO IN VARCHAR2, PERIODO IN VARCHAR2, FECHA_INICIAL IN/OUT DATE)
- INSERTAR_REGISTRO(P_SOLICITUD IN NUMBER, P_FECHA_MORA IN DATE, P_N_POLIZA IN NUMBER, P_O_POLIZA IN NUMBER)
- INSERTA_CONCEPTO_LIQUIDACION(NMRO_SLCTUD IN NUMBER, PRDO IN VARCHAR2, SNSTRO IN NUMBER, DSDE IN DATE, HSTA IN DATE, TPO_LQDCION IN/OUT VARCHAR2, USUARIO IN VARCHAR2, DIAS IN NUMBER, FCHA_MRA IN DATE, RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, CNCPTO_VLOR IN VARCHAR2, VLOR IN NUMBER, VLOR_ORGNAL IN NUMBER, ORGEN IN VARCHAR2, FCHA_PGO IN DATE, MENSAJE OUT VARCHAR2)
- INSERTA_RECHAZO(CERTIFICADO IN NUMBER, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, CODIGO_RECHAZO IN VARCHAR2, REGISTRO IN NUMBER, LINEA IN VARCHAR2, SOLICITUD IN NUMBER, USUARIO IN VARCHAR2, MENSAJE OUT VARCHAR2)
- NOVEDAD_JURIDICO_AMPARO(NMRO_SOLICITUD IN NUMBER, RAMO IN VARCHAR2, AMPARO IN VARCHAR2) RETURN NUMBER
- PR_CORREGIR_LIQUIDACION(SOLICITUD IN NUMBER, RAMO IN VARCHAR2, POLIZA IN NUMBER, CLASE IN VARCHAR2, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, NUEVO_VALOR IN NUMBER, FCHA_DSDE IN DATE, USUARIO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2)
- SUSPENSION_PAGOS_RETIRO(RAMO IN VARCHAR2, SOLICITUD IN NUMBER, AMPARO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2)
- VERIFICAR_FACTURA_N(P_SOLICITUD IN NUMBER, P_FECHA_MORA IN DATE, P_NMRO_PLZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_TIENE OUT VARCHAR2)
- Secuencias: CER_SEQ
