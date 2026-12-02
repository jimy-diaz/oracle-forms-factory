# Brief de la sección 7: ADMSISA.PKG_NVDDES_AMPRS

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

### PRC_CONSULTAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_SOLICITUD OUT T_SOLICITUD_INFO, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Consulta de la solicitud (DESPLEGAR_DATOS). No escribe ni hace COMMIT. Nunca propaga excepciones.
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CONSULTA_SOLICITUD, PRC_TRATAR_EXCEPCION

### PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA IN T_ENTRADA, P_VALORES OUT T_LISTA_VALORES, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Valores de un amparo (bloque RAV). No escribe.
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CONSULTA_VALORES, PRC_TRATAR_EXCEPCION

### PRC_INGRESAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Ingreso al seguro (novedad 01). COMMIT con P_CONFIRMAR, ROLLBACK ante error.
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_INGRESO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_RETIRAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Retiro del seguro o de un amparo adicional (novedad 02).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_RETIRO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_MODIFICAR_DATOS(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Modificacion de datos del inmueble (novedad 03).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_MODIFICACION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_AUMENTAR_VALOR(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Aumento de valor asegurado (novedad 04).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_AUMENTO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_REINGRESAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Reingreso al seguro (novedad 05). Operacion con COMMIT interno de PRC_REINGRESO_SEGURO: P_CONFIRMAR se ignora y el resultado indica que quedo confirmada (DA-20).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_REINGRESO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_CEDER_CONTRATO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Cesion de contrato a otra poliza (novedad 06).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CESION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_CAMBIAR_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Cambio de inmueble (novedad 07).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CAMBIO_INMUEBLE, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_DEVOLVER_PRIMAS(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Devolucion de primas de un amparo (novedad 09).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_DEVOLUCION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Devolucion de primas por poliza (novedad 10).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_DEVOLUCION_POLIZA, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_RETIRAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Retiro de la cuota de administracion (novedad 15).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_RETIRO_CUOTA, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Ingreso de la direccion de riesgo (novedad 17).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_DIRECCION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

### PRC_RELIQUIDAR_TASA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Reliquidacion con nueva tasa. Operacion con COMMIT o ROLLBACK interno de ACTUALIZAR_TASA: P_CONFIRMAR se ignora (DA-20).
- Reglas: -
- Llama a: PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_RELIQUIDAR_TASA, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION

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
- [sección 7] PRC_CONSULTAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_SOLICITUD OUT T_SOLICITUD_INFO, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA IN T_ENTRADA, P_VALORES OUT T_LISTA_VALORES, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_INGRESAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_RETIRAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_MODIFICAR_DATOS(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_AUMENTAR_VALOR(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_REINGRESAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_CEDER_CONTRATO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_CAMBIAR_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_DEVOLVER_PRIMAS(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_RETIRAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_RELIQUIDAR_TASA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)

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


## Reglas a implementar

## Código fuente de la forma citado por las reglas

(ninguno)

## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- PD_NOVEDADES_SEGURO: SECUENCIA, SOLICITUD!, POLIZA, NOVEDAD, CONCEPTO, VALOR_ANTERIOR, VALOR_NUEVO, FECHA_NOVEDAD, ESTADO, FECHA_CREACION, USUARIO_CREACION, CARGUE_SIMON, FECHA_ENVIO_SIMON, ERROR_CARGUE_SIMON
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
