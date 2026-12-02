# Brief de la sección 1: ADMSISA.PKG_NVDDES_AMPRS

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

### PRC_LOG(P_REGLA IN VARCHAR2, P_DETALLE IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Escribe la traza con DBMS_APPLICATION_INFO.SET_CLIENT_INFO. Nunca DBMS_OUTPUT. El detalle tecnico solo va aqui.
- Reglas: -
- Llama a: -

### FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Deriva la categoria (OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO) del codigo de resultado.
- Reglas: -
- Llama a: -

### FUN_MENSAJE(P_CODIGO IN PLS_INTEGER)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Devuelve el mensaje saneado al consumidor para un codigo (texto del catalogo de codigos).
- Reglas: -
- Llama a: -

### FUN_PREFIJO_RECHAZO(P_NOVEDAD IN VARCHAR2)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Devuelve el prefijo del mensaje de rechazo segun la novedad ('No se puede realizar el ingreso al seguro.', 'el aumento', 'el cambio de inmueble', 'el retiro al seguro').
- Reglas: -
- Llama a: -

### FUN_ES_MENSAJE_RESTRINGIDO(P_MENSAJE IN VARCHAR2)
- Tipo: FUN. Visibilidad: privado.
- Descripción: TRUE si el mensaje de una rutina contiene 'restringido' (se trata como informativo).
- Reglas: RN-NEW-42
- Llama a: -

### FUN_PRIMER_DIA_MES(P_FECHA IN DATE)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Primer dia del mes de una fecha (TRUNC(fecha,'MM')).
- Reglas: -
- Llama a: -

### FUN_FECHA_CON_HORA_ACTUAL(P_FECHA IN DATE)
- Tipo: FUN. Visibilidad: privado.
- Descripción: TRUNC(fecha) mas la hora actual (SYSDATE - TRUNC(SYSDATE)).
- Reglas: RN-NEW-36, RN-NEW-64
- Llama a: -

### FUN_HAY_ERROR(P_CTX IN T_CONTEXTO)
- Tipo: FUN. Visibilidad: privado.
- Descripción: TRUE si el contexto ya tiene un resultado de error (codigo distinto de OK y de notificacion).
- Reglas: -
- Llama a: -

### PRC_INICIAR_CONTEXTO(P_ENTRADA IN T_ENTRADA, P_NOVEDAD IN VARCHAR2, P_CTX OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Crea T_CONTEXTO (record privado con resultado, avisos, novedad de la operacion, copia de P_VALORES, datos cargados de solicitud, poliza, amparo, direccion, periodo, parametros de PRC_NOVEDADES y banderas). Copia usuario y valores de la entrada.
- Reglas: -
- Llama a: -

### PRC_SET_OK(P_CTX IN OUT T_CONTEXTO, P_MENSAJE IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Deja el resultado en OK con el mensaje de exito. Si hay avisos acumulados, el codigo es el del ultimo aviso (NOTIFICACION) y el mensaje los incluye.
- Reglas: -
- Llama a: FUN_CATEGORIA

### PRC_SET_ERROR(P_CTX IN OUT T_CONTEXTO, P_CODIGO IN PLS_INTEGER, P_REGLA IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Deja el resultado en error con el codigo, el mensaje saneado (mas el complemento del contexto) y la regla. Conserva el primer error.
- Reglas: -
- Llama a: FUN_MENSAJE, FUN_CATEGORIA, PRC_LOG

### PRC_AGREGAR_AVISO(P_CTX IN OUT T_CONTEXTO, P_CODIGO IN PLS_INTEGER, P_REGLA IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Agrega una notificacion al contexto sin detener la operacion.
- Reglas: -
- Llama a: FUN_MENSAJE, PRC_LOG

### PRC_TRATAR_EXCEPCION(P_CTX IN OUT T_CONTEXTO, P_REGLA IN VARCHAR2, P_SQLCODE IN PLS_INTEGER)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Convierte una excepcion en resultado: -3114, -3113, -4068, -6508 a C_ERR_RUTINA_NO_DISPONIBLE; el resto a C_ERR_INESPERADO. Registra SQLERRM solo en el log.
- Reglas: -
- Llama a: PRC_SET_ERROR, PRC_LOG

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

## Procedimientos de las demás secciones (para decidir los campos de T_CONTEXTO)

Declara en T_CONTEXTO todos los campos que estos procedimientos necesitan leer o escribir:
- [sección 2] PRC_VALIDAR_ENTRADA_BASICA: Valida usuario, solicitud y modulo obligatorios, la novedad de la operacion y que sea una de las conocidas (01,02,03,04,05,06,07,09,10,15,17).
- [sección 2] PRC_VALIDAR_MODULO: Restringe la novedad por modulo: con modulo '3' se rechazan 01,02,05,06,07,09; ingreso, retiro, cambio, cesion, modificacion, retiro de cuota, direccion y reingreso exigen modulo '2'; 04 y 10 sin restriccion.
- [sección 2] PRC_CARGAR_SOLICITUD_ESTUDIO: Verifica la clase de poliza (CLSE_PLZAS) y carga poliza, destino, tipo de inmueble, arrendatario (identificacion y nombre con PK_TERCEROS.F_NOMBRES), canon, cuota, limites y estrategia desde SLCTDES_ESTDIOS, DIRECCIONES 'E' y ARRNDTRIOS. NO_DATA_FOUND lo resuelve PRC_BUSCAR_SOLICITUD_ASEGURADA.
- [sección 2] PRC_BUSCAR_SOLICITUD_ASEGURADA: Si la solicitud no esta en SLCTDES_ESTDIOS la busca en RSGOS_VGNTES y RSGOS_RCBOS; si no esta en ninguna rechaza (no existe). TOO_MANY_ROWS rechaza (mas de un registro).
- [sección 2] PRC_CARGAR_POLIZA: Carga de PLZAS (POL_TPOPLZA = 'C') estado, tipo, tipo de riesgo, asistencia, NIT, sucursal y compania de la poliza. Sin fila: rechazo (propuesta D-01). Sucursal y compania salen de aqui, no del llamador.
- [sección 2] PRC_CARGAR_NOMBRE_POLIZA: Nombre (PK_TERCEROS.F_NOMBRES) y estado de la poliza por clase y ramo. Si no la encuentra agrega aviso.
- [sección 2] PRC_CARGAR_DIRECCION_RIESGO: Carga ciudad, direccion, estrato, nombre de ciudad y area de DIRECCIONES 'R' con V_DIVISION_POLITICAS; si no existe usa la 'E'; si SES_DRCCION sigue nulo la lee de 'R' por SES_NMRO. Marca ctx.TIENE_DIRECCION_R.
- [sección 2] PRC_CARGAR_DOMINIOS_INMUEBLE: Resuelve los significados de los dominios TIPO_INMUEBLE y DESTINO_INMUEBLE en CG_REF_CODES.
- [sección 2] PRC_VALIDAR_DIRECCION_EXISTE: Sin direccion 'R', 'E' ni por ARRNDTRIOS: con novedad 17 y modulo '2' continua; en otro caso rechaza.
- [sección 2] PRC_CARGAR_ARRENDATARIO: Arrendatario vigente (RSGOS_VGNTES) o, si no hay y la novedad no es 01, el ultimo retirado (RSGOS_RCBOS con PRSNAS); con novedad 01 usa el de ARRNDTRIOS en lugar de GLOBAL.INQUILINO. TOO_MANY_ROWS: dos polizas.
- [sección 2] PRC_CARGAR_BANDERAS_SEGURO: TIENE_SEGURO si hay fila en RSGOS_VGNTES; TIENE_CUOTA si hay RSGOS_VGNTES_AVLOR concepto '02' con valor distinto de 0.
- [sección 2] PRC_CARGAR_CONVENIO: Indica si la solicitud ingreso por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR, estado 'V', vigencia no vencida) y agrega el aviso.
- [sección 2] PRC_CARGAR_FECHA_INGRESO_CANON: Fecha de ingreso del canon: MIN de RSGOS_VGNTES_NVDDES tipo ingreso; si nula MIN de RSGOS_RCBOS_NVDAD; si nula RVI_FCHA_DSDE_ACTUAL; si no hay agrega aviso. Aplica al amparo del contexto (adicionales analogo).
- [sección 2] PRC_CARGAR_FECHA_INGRESO_CUOTA: Fecha de ingreso de la cuota: MAX con RSGOS_VGNTES_NVLOR concepto '02'; si nula MAX de RSGOS_RCBOS_NVDAD.
- [sección 2] PRC_CARGAR_FECHAS_AUMENTO_RETIRO: Fecha del ultimo aumento ('04'), del retiro del canon ('02', concepto '01', con poliza y periodo de retiro) y del retiro de la cuota (MIN, concepto '02').
- [sección 2] PRC_CARGAR_AMPARO: Atributos del amparo en AMPROS_PRDCTO (modifica valores, limitacion, tipo, tarificacion externa, estado) y significado del dominio TIPO_AMPARO.
- [sección 2] PRC_CARGAR_AMPARO_HOGAR: Amparo con APR_TRFCION_EXTRNA = 'S' (sin filtrar por ramo) y su valor asegurado vigente > 0 (0 si no existe).
- [sección 2] PRC_CARGAR_VALORES_VIGENTES: Valores del amparo: vigentes (RSGOS_VGNTES_AVLOR + VLRES_PRDCTO); si no hay, ultimos historicos (RSGOS_RCBOS_AVLOR); si no, conceptos del amparo con valor 0. Fecha de novedad igual a la del periodo.
- [sección 2] PRC_CARGAR_NOVEDAD_JURIDICA: Invoca ADMSISA.NOVEDAD_JURIDICO_AMPARO y deja ctx.JURIDICO (1 = siniestrada).
- [sección 2] PRC_CARGAR_PARAMETROS_COMERCIALES: Con destino 'C' lee de PRMTROS tipo de aumento (21), porcentaje (22) e IVA comercial (23) con defectos 7, 20 y 'S'; otros destinos NULL.
- [sección 2] PRC_CARGAR_CIUDAD_PRINCIPAL: Verifica el parametro de ciudad principal en PRMTROS (sucursal y compania de la poliza). Si falta rechaza. El valor no se usa despues.
- [sección 2] PRC_CALCULAR_FECHA_PERIODO: TRAER_FECHA reimplementado: certificado y estado de PLZAS; con certificado distinto de 0 compara CER_FCHA_DSDE_ACTUAL con el periodo (BUSCAR_PERIODO); revocada con novedad 06 sin accion; vigente marca ctx.CREAR_CERTIFICADO (la creacion es persistencia); otro estado rechaza. Con certificado 0 usa FCHAS_PGO: primer dia del mes actual si 'V', si no del siguiente. No escribe.
- [sección 2] PRC_ASIGNAR_PERIODO: Calcula la fecha del periodo y la guarda como DATE (primer dia del mes) en ctx.PERIODO.
- [sección 3] PRC_VALIDAR_POLIZA_NOVEDAD: Rechaza si la poliza es del NIT C_CNF_NIT_BLOQUEADO, es individual, es de riesgo 'CUM', o no esta vigente y la novedad no es cesion.
- [sección 3] PRC_VALIDAR_CONVENIO_NOVEDAD: Con convenio vigente: amparo '08' con novedad 04 rechaza; novedad 06 agrega aviso de que la cesion no toma tasas del convenio.
- [sección 3] PRC_VALIDAR_AMPARO_NOVEDAD: Amparos '02' y '03' sin novedades; amparos con APR_LMTCION_TPO = 'S' rechazan 04,05,03,10,15,17. El reingreso solo rechaza 02 y 03 (no exige '01').
- [sección 3] PRC_VALIDAR_CLIENTE_RESTRINGIDO: Con poliza vigente y novedad distinta de retiro llama ADMSISA.CLIENTE_RESTRINGIDO; resultados '1' y '2' rechazan (DA-08). Excepcion de la rutina: dependencia.
- [sección 3] PRC_VALIDAR_TIPO_INMUEBLE: Cuenta V_TIPO_INMUEBLE con VALOR = destino; si es 0 rechaza. Solo usa el destino, igual que la forma.
- [sección 3] PRC_VALIDAR_METRAJE_AMPARO_11: Amparo '11', destino 'C' y novedad distinta de retiro: exige area mayor que cero (P_AREA o area cargada).
- [sección 3] PRC_VALIDAR_ESTRATO: Si no es nulo el estrato debe estar entre C_CNF_ESTRATO_MINIMO y C_CNF_ESTRATO_MAXIMO. P_REGLA indica la variante (SES, DRC, DRC2, DIR).
- [sección 3] PRC_VALIDAR_AREA: Si no es nula el area debe estar entre 1 y 400 m2.
- [sección 3] PRC_VALIDAR_CIUDAD: Si la ciudad no es nula: FUN_CIUDADES_AUTORIZADAS(ciudad, sucursal) = 'N' rechaza; luego verifica y carga el nombre en V_DIVISION_POLITICAS por CODAZZI_CIU.
- [sección 3] PRC_ESTANDARIZAR_DIRECCION: Estandariza con ADMSISA.PK_TERCEROS.PRC_VALIDAR_DIRECCION; la direccion queda estandarizada; nula o con mensaje de salida rechaza (mensaje en el complemento).
- [sección 3] PRC_VALIDAR_FECHA_NOVEDAD: Valida una fecha de concepto: obligatoria; no menor al ingreso del canon; sin ingreso y concepto distinto de '01' no menor al ancla del canon o al periodo; dia 01 (TO_CHAR(fecha,'DD')); anio no menor al actual menos 1. Mensaje del ancla siempre con fecha.
- [sección 3] PRC_VALIDAR_VENTANA_FECHA: Ano-mes no mayor al del mes siguiente; no menor a 12 meses atras; con seguro vigente, ingreso y concepto '02' la fecha debe ser el primer dia del periodo calculado (DA-10).
- [sección 3] PRC_CALCULAR_ANCLAS_CANON: Del mismo envio guarda en el contexto la fecha del concepto '01' (ancla de las demas fechas) y el valor del concepto '03' (valor RYR).
- [sección 3] PRC_VALIDAR_FECHAS_NOVEDAD: Recorre todos los conceptos enviados y aplica las validaciones de fecha de campo y de ventana.
- [sección 3] PRC_VALIDAR_FECHAS_IGUALES: En ingreso las fechas de los conceptos con NUEVO_VALOR > 0 deben ser iguales entre si (propuesta D-08).
- [sección 3] PRC_VALIDAR_CONCEPTOS: Cada concepto enviado debe existir en VLRES_PRDCTO (ramo y codigo); si no, rechaza.
- [sección 3] PRC_ASIGNAR_VALOR_RYR: El concepto '04' toma como NUEVO_VALOR el valor RYR (concepto '03' del mismo envio).
- [sección 3] PRC_CALCULAR_VALOR_PRIMA: Llama PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(ramo, amparo, identificacion, solicitud, concepto) y devuelve el valor asegurado. Si falla: dependencia.
- [sección 3] PRC_CALCULAR_VALOR_CLAUSULA_PENAL: Amparo '13': llama PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(amparo, destino, P_CHK_IVA, solicitud, ramo) y devuelve el valor asegurado.
- [sección 3] PRC_ASIGNAR_CANON_CUOTA: Amparo '01' sin valores previos: NUEVO_VALOR del primer concepto es P_CANON y el del segundo P_CUOTA.
- [sección 3] PRC_VALIDAR_VALOR_EDITABLE: Si el amparo no tiene APR_MDFCA_VLRES = 'S' el valor enviado debe igualar el calculado con PRC_CALCULAR_VALOR_PRIMA; si no, rechaza.
- [sección 3] PRC_VERIFICAR_SIN_BASICO: Despues de retirar cuenta si la solicitud sigue en RSGOS_VGNTES sin amparo basico '01' en RSGOS_VGNTES_AMPRO; deja ctx.SIN_BASICO.
- [sección 3] PRC_CONSULTAR_RECHAZO: Lee tipo y descripcion del rechazo en RCHZOS_NVDDES por codigo y ramo; si no existe rechaza.
- [sección 3] PRC_EVALUAR_MENSAJE_NOVEDADES: Evalua el mensaje de PRC_NOVEDADES, PRC_DEV_PRIMAS o PRC_DEV_PRIMAS_POLIZA: nulo no hace nada; con 'restringido' agrega aviso; otro mensaje rechaza como transaccion abortada (DA-20.3).
- [sección 3] PRC_EJECUTAR_VALIDACION_MANUAL: Llama PKG_OPERACION.PRC_VALIDA_MANUAL con la novedad y el concepto del contexto. Fuerza rechazo 21 (ingreso, amparo distinto de '01' ya asegurado) y 5 (aumento con fecha anterior al ingreso). Con rechazo carga su detalle.
- [sección 3] PRC_DETERMINAR_CUOTA_SOLA: En ingreso cuenta los conceptos enviados; si solo viene la cuota ('02') la novedad enviada a PRC_NOVEDADES pasa a '04' (aumento).
- [sección 3] PRC_DETECTAR_CAMBIO_DIRECCION: Compara ciudad, direccion, estrato y area enviados con la direccion 'R' cargada y deja ctx.DIRECCION_CAMBIO.
- [sección 3] PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA: Cambio de inmueble y modificacion exigen direccion; direccion de riesgo (17) exige direccion y ciudad.
- [sección 3] PRC_VALIDAR_SOLICITUD_ASEGURADA: Modificacion exige solicitud asegurada (valor vigente distinto de 0).
- [sección 3] PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE: Novedad 17: si ya existe direccion 'R' rechaza e indica usar modificacion de datos.
- [sección 3] PRC_VALIDAR_ANEXO_HOGAR_DIRECCION: Si el riesgo tiene amparo con APR_TRFCION_EXTRNA = 'S' y PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(ciudad) = 'N' rechaza.
- [sección 3] PRC_VALIDAR_POLIZA_DESTINO: Poliza destino obligatoria, distinta de la actual, existente y vigente. Carga su expedicion y asistencia.
- [sección 3] PRC_VALIDAR_RETIRO_CESION: Amparo basico; el ultimo retiro (MAX REN_FCHA_NVDAD tipo '02') debe existir en la poliza actual; la solicitud no debe seguir vigente en RSGOS_VGNTES.
- [sección 3] PRC_VALIDAR_MES_EXPEDICION: Si el mes de expedicion de la poliza destino es el del periodo, el mes del retiro tambien debe serlo; si no, rechaza.
- [sección 3] PRC_VALIDAR_TASA_IVA_CESION: Lee el IVA vigente (PRMTROS) y la tasa del amparo (TRFA_AMPROS_PRDCTO, tipo 'C'); si el tipo de porcentaje es 'V' la poliza destino debe tener asistencia. El cobro COBRO se omite (DA-09).
- [sección 3] PRC_VALIDAR_FECHA_INGRESO_CESION: Obtiene con ADMSISA.FECHA_INGRESO_SEG la fecha de ingreso del riesgo; si falla rechaza.
- [sección 3] PRC_VALIDAR_ORDEN_SUSPENSION: PRC_VALIDA_ORDEN: recorre SSPNSNES_SNSTROS (codigo distinto de '21', sin levante) y compara con VLQ_FCHA_MDFCCION de liquidaciones origen 'O'; deja ctx.EXISTE_OTRA_SUSPENSION y la ultima fecha.
- [sección 3] PRC_CALCULAR_RANGO_LIQUIDACION: Sin otra suspension y con retiro del basico fuera del periodo: para siniestros '01'/'02' con pago distinto de '03' calcula FECHA_DESDE (ultimo LQT_FCHA_HSTA en estado '03' mas un dia) y FECHA_HASTA con PKG_SINIESTROS.FUN_FECHA_PAGO; periodos comparados como fechas (DA-16).
- [sección 3] PRC_VALIDAR_LIMITES_DEUDAS: Por cada fecha de mora de las deudas a ceder, LIR_LMTE_INDMNZCION en LMTES_IND_RSGOS debe existir y ser distinto de 0.
- [sección 3] FUN_NUEVO_ESTADO_PAGO: Nuevo estado de pago: siniestro '02' con pago '04' pasa a '01'; '05' con '02' pasa a '04'; '01' con '02' pasa a '00'; otro conserva.
- [sección 3] PRC_VALIDAR_CP_RETIRADA: Amparo 13: ADMSISA.FECHA_RETIRO_SEG debe devolver fecha.
- [sección 3] PRC_VALIDAR_CP_VALOR: Amparo 13: devolucion minima 1 peso; no supera la prima neta (RSGOS_VGNTES_AVLOR o RSGOS_RCBOS_NVDAD tipo '11'), salvo prima 0.
- [sección 3] PRC_VALIDAR_CP_ANTIGUEDAD: Amparo 13: con 12 meses o mas desde el ingreso (RSGOS_VGNTES_NVDDES o RSGOS_RCBOS_NVDAD) no hay devolucion.
- [sección 3] PRC_VALIDAR_CP_SINIESTROS: Amparo 13: con siniestros en AVSOS_SNSTROS + AMPROS_SNSTROS no hay devolucion.
- [sección 3] PRC_VALIDAR_TASA_DEVOLUCION: Tasa del riesgo en RSGOS_VGNTES_AMPRO o ultima de RSGOS_RCBOS_AMPRO; sin fila no esta asegurado; tasa 0 o nula rechaza.
- [sección 3] PRC_VALIDAR_DATOS_DEVOLUCION: Devolucion de primas: valor y razon obligatorios (antes de las demas validaciones) y confirmacion si supera C_CNF_LIMITE_DEVOLUCION.
- [sección 3] PRC_VALIDAR_POLIZA_DEVOLUCION: Devolucion por poliza: poliza obligatoria y existente con la compania y sucursal de la solicitud.
- [sección 3] PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA: Devolucion por poliza: valor y razon obligatorios y confirmacion si supera el limite.
- [sección 3] PRC_VALIDAR_REINGRESO: Amparo 13 debe haber estado asegurado; el retiro debe ser de menos de 365 dias; la solicitud no debe estar en RETIROS_SEGURO_COBERTURA.
- [sección 3] PRC_VALIDAR_DATOS_TASA: Reliquidacion: amparo existente y tasa obligatorios.
- [sección 3] PRC_VALIDAR_SINIESTRADA_RETIRO: Retiro con solicitud siniestrada exige P_CONTINUA_SINIESTRADA = 'S'.
- [sección 3] PRC_VALIDAR_RETIRO_ADICIONAL: Amparos '02','03','04' no se retiran con '05' vigente; amparo sin valor vigente (distinto de '01','11') agrega aviso.
- [sección 3] PRC_VALIDAR_VALORES_AUMENTO: Todos los conceptos: nuevo valor 0 solo en concepto '02'; solo se acepta aumento si valor vigente distinto de 0 (o '02' con 0); marca ctx.HAY_AUMENTO si algun valor cambia.
- [sección 3] PRC_VALIDAR_VALORES_CAMBIO: Cambio de inmueble: nuevo valor no cero; siniestrada con canon mayor rechaza; sin siniestro y canon mayor a C_CNF_PORC_AUMENTO_CANON exige P_ACEPTA_REESTUDIO (audita al persistir).
- [sección 3] PRC_VALIDAR_AMPARO_BASICO: El cambio de inmueble solo aplica al amparo '01'.
- [sección 3] PRC_VALIDAR_RETIRO_CUOTA: Retiro de cuota solo con amparo '01' y concepto '02'; con solicitud siniestrada agrega aviso y continua.
- [sección 4] PRC_VALIDAR_VENTANA_INGRESO: Ingreso: fecha desde SYSDATE menos 12 meses y amparo distinto de '02' y '03'; concepto '02' con nuevo valor 0 se omite (no genera novedad).
- [sección 4] PRC_VALIDAR_REINGRESO_RETIRADA: Ingreso con retiro previo: misma poliza y periodo (fechas) rechaza; otro periodo exige P_CONFIRMA_REINGRESO_RETIRADA = 'S'.
- [sección 4] PRC_VALIDAR_AMPARO_YA_ASEGURADO: Ingreso con concepto distinto de '02': si RSGOS_VGNTES_AMPRO ya tiene el amparo para la solicitud rechaza.
- [sección 4] PRC_VALIDAR_CUOTA_ASEGURADA: Con seguro, amparo '01', concepto '02' y cuota asegurada rechaza.
- [sección 4] PRC_VALIDAR_SINIESTRO_INDEMNIZACION: Modulo '3': ultimo siniestro (MAX SNA_NMRO_SNSTRO) obligatorio; pago '02' o '03' con siniestro distinto de '03' rechaza aumentos. No ejecuta PR_CORREGIR_LIQUIDACION (se mueve a persistencia, D-30).
- [sección 4] PRC_VALIDAR_CAMPOS_DIRECCION: Segun la novedad aplica estrato, area, ciudad y estandarizacion de direccion a los datos enviados (variante SES en ingreso con novedad 01, DRC en cambio de inmueble, DRC2 en modificacion, DIR en direccion de riesgo).
- [sección 4] PRC_DECIDIR_RECHAZO: Decide con el rechazo cargado: tipo 'E' rechaza con la descripcion; otro tipo continua solo con P_CONFIRMA_CONTINUAR = 'S' (amparo 13 con 108 o 109 exige tambien P_CONFIRMA_CONTINUAR_2; retiro del basico solo pregunta con tipo de amparo 'B'); con P_RECHAZAR_NOVEDAD = 'S' marca registrar rechazo.
- [sección 4] PRC_VALIDAR_MANUAL_INGRESO: Ingreso: PRC_VALIDA_MANUAL una sola vez (primer concepto) y decision sobre el rechazo.
- [sección 4] PRC_VALIDAR_MANUAL_AUMENTO: Aumento: por cada concepto PRC_VALIDA_MANUAL con novedad 04 (fecha menor al ingreso fuerza rechazo 5) y decision; tipo 'E' rechaza con 'No se puede realizar el Aumento de Valor Asegurado.'.
- [sección 4] PRC_VALIDAR_ANEXO_HOGAR_CAMBIO: Cambio de inmueble con anexo de hogar (RSGOS_VGNTES_AMPRO + AMPROS_PRDCTO tarificacion externa): PRC_VALIDA_MANUAL con concepto '26'; el rechazo devuelto se ignora.
- [sección 4] PRC_VALIDAR_MANUAL_CAMBIO: Cambio de inmueble: por concepto PRC_VALIDA_MANUAL con novedad 07 y decision (mensaje 'No se puede realizar el cambio de inmueble.').
- [sección 4] PRC_VALIDAR_MANUAL_ADICIONALES: Cambio de inmueble: amparos adicionales del ramo (APR_TPO_AMPRO = 'A', sin tarificacion externa) con PRC_VALIDA_MANUAL de retiro y decision.
- [sección 4] PRC_VALIDAR_MANUAL_RETIRO: Retiro del basico: PRC_VALIDA_MANUAL una vez (primer amparo del ramo en orden descendente, primer concepto vigente) y decision.
- [sección 4] PRC_VALIDAR_MANUAL_CUOTA: Retiro de cuota: PRC_VALIDA_MANUAL sobre el concepto '02' vigente y decision (mensaje 'No se puede realizar el retiro al seguro.').
- [sección 4] PRC_VALIDAR_ADICIONALES_CESION: Cesion: por cada adicional vigente (tipo 'A', estado 'V') exige fecha de ingreso original (REN_TPO_NVDAD '01'); en el hogar con solicitud siniestrada lo omite y si no valida con PRC_VALIDA_MANUAL (rechazo 73 se ignora).
- [sección 5] PRC_OBTENER_NUMERACION_EXTRACTO: Obtiene CER_SEQ.NEXTVAL y la numeracion de CNSCTVOS_EXTRCTOS; sin numeracion rechaza.
- [sección 5] PRC_INSERTAR_CERTIFICADO: Inserta en CRTFCDOS una fila copiada de PLZAS (30 dias, '1', 'I', '00', 100 y 100, primer a ultimo dia del periodo) y actualiza PLZAS.POL_NMRO_CRTFCDO.
- [sección 5] PRC_CREAR_CERTIFICADO: Crea el certificado del periodo: numeracion mas insercion.
- [sección 5] PRC_BUSCAR_CERTIFICADO: Llama ADMSISA.BUSCAR_CERTIFICADO. Si es nulo o 0: con P_CREAR crea el certificado; sin P_CREAR rechaza.
- [sección 5] PRC_REGISTRAR_RECHAZO: Registra el rechazo con ADMSISA.INSERTA_RECHAZO(certificado, poliza, clase, ramo, rechazo, 0, '0', solicitud, usuario), creando el certificado si no existe. Solo con fecha desde SYSDATE menos 12 meses. Resultado: notificacion de rechazo registrado.
- [sección 5] PRC_AUDITAR_NOVEDAD: Llama ADMSISA.INSERTAR_AUDITORIA('RSGOS_VGNTES_NVDDES', ..., 'RIVN_VLOR_DFRNCIA', valor anterior, nuevo, modulo, usuario, SYSDATE, motivo, mensaje) con el tipo de novedad real de la operacion (propuesta D-11). Motivos 'Pasa el limite permitido' y 'Pasa el porcentaje permitido'.
- [sección 5] PRC_LLAMAR_PRC_NOVEDADES: Llama PKG_OPERACION.PRC_NOVEDADES con los parametros preparados en el contexto (novedad, fecha con hora, valor anterior y nuevo, tasa especial, ENTRO) y evalua el mensaje. Una respuesta de error es transaccion abortada: PRC_NOVEDADES ya hizo ROLLBACK de la sesion (DA-20).
- [sección 5] PRC_GUARDAR_RASTRO_CUOTA_INGRESO: Concepto '02': borra NVDDES_CTA tipo '01' de la misma fecha, inserta el rastro (tipo = novedad enviada, puede ser '04'); con DUP_VAL_ON_INDEX actualiza NVC_FCHA_ACTLZCION y NVC_USRIO.
- [sección 5] PRC_ACTUALIZAR_DESTINO_TIPO: Si el destino o el tipo enviados difieren de los actuales actualiza SLCTDES_ESTDIOS; si no actualiza fila, rechaza.
- [sección 5] PRC_ACTUALIZAR_DIRECCION_RIESGO: UPDATE de DIRECCIONES tipo 'R' (DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_EXTNSION) por solicitud.
- [sección 5] PRC_INSERTAR_DIRECCION_RIESGO: INSERT con lista de columnas en DIRECCIONES tipo 'R' con DI_USRIO = P_USUARIO y DI_FCHA_MDFCCION = SYSDATE. DUP_VAL_ON_INDEX lo trata el llamador.
- [sección 5] PRC_UPSERT_DIRECCION_RIESGO: Ingreso con amparo '01' u '11': inserta la direccion 'R' si no existe; si existe y cambio la actualiza; ante DUP_VAL_ON_INDEX actualiza solo si cambio.
- [sección 5] PRC_CREAR_DATOS_CONTRATO: Amparo '01' sin fila en DATOS_CONTRATOS: por cada concepto de RSGOS_VGNTES_AVLOR llama PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO con los parametros comerciales. No hace COMMIT (DA-20).
- [sección 5] PRC_GUARDAR_IVA_CLAUSULA_PENAL: Amparo 13 sin mensaje: PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(solicitud, amparo, P_CHK_IVA).
- [sección 5] PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO: Novedades 01 y 05: una fila en PD_NOVEDADES_SEGURO por concepto con NUEVO_VALOR > 0 (SEQ_NVDDES_SEGURO.NEXTVAL, estado 'A').
- [sección 5] PRC_GRABAR_NOVEDAD_CAMBIO_VALOR: Novedades 02, 04, 06 y 07: fila por concepto con RVL_VLOR distinto de NUEVO_VALOR (poliza actual) y, en 06, 02 y 07, fila adicional con la poliza destino (06) o actual y el valor segun la regla.
- [sección 5] PRC_GRABAR_NOVEDAD_UNICA: Novedades 03, 09, 10, 15 y 17: una fila con concepto '01' y valor 0 (03, 15, 17) o el valor de la devolucion (09, 10). La 15 tambien graba (DA-14).
- [sección 5] PRC_GRABAR_NOVEDAD: PRC_GRABA_NOVEDAD reimplementado: despacha segun la novedad del contexto a la grabacion por concepto o a la fila unica.
- [sección 5] PRC_ELIMINAR_VIGENTES_DETALLE: Borra de la solicitud RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR y RSGOS_VGNTES_NVDDES.
- [sección 5] PRC_ELIMINAR_VIGENTES_VALORES: Borra de la solicitud RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR y RSGOS_VGNTES_AMPRO.
- [sección 5] PRC_ELIMINAR_VIGENTES_SOLICITUD: Borra SLCTDES_VGNTES y RSGOS_VGNTES de la solicitud.
- [sección 5] PRC_ELIMINAR_VIGENTES: VALIDA_RETIRO: si tras el retiro la solicitud quedo sin amparo basico borra todos los vigentes, hijos primero. Sin COMMIT interno (D-15).
- [sección 5] PRC_TRASLADAR_DEVOLUCIONES: DEVOLUCION: si hay devolucion '09' del periodo en RSGOS_RCBOS_NVDAD copia las filas de RSGOS_VGNTES_NVDDES tipo '09' a NVDDES con el certificado y borra las de RSGOS_RCBOS_NVDAD.
- [sección 5] PRC_PERSISTIR_RETIRO_BASICO: Retiro del basico: recorre amparos del ramo en orden descendente y sus conceptos vigentes; PRC_NOVEDADES de retiro con nuevo valor 0 (PRC_VALIDA_MANUAL ya se ejecuto) y traslada devoluciones tras cada amparo.
- [sección 5] PRC_SUSPENDER_PAGOS: Llama SUSPENSION_PAGOS_RETIRO(ramo, solicitud, amparo, mensaje, modulo, usuario). Mensaje que empieza por ' Ad' es advertencia (aviso, el retiro se mantiene); otro mensaje rechaza; sin COMMIT interno.
- [sección 5] PRC_CERRAR_RETIRO: Cierre del retiro: si no queda fila en RSGOS_VGNTES suspende pagos; graba la novedad 02 en retiro del basico, en retiro parcial de adicional y tambien en retiro total del adicional (DA-25). Amparo '01' con riesgos vigentes restantes rechaza.
- [sección 5] PRC_RETIRAR_CUOTA_ADMIN: Amparo '01', concepto '02' vigente: PRC_NOVEDADES con novedad '04' y nuevo valor 0 (aumento a 0, igual que la forma, D-16).
- [sección 5] PRC_GUARDAR_RASTRO_CUOTA_RETIRO: Borra NVDDES_CTA tipo '01' de la fecha e inserta el rastro con tipo '04'; con DUP_VAL_ON_INDEX actualiza buscando el tipo insertado '04' (DA-15).
- [sección 5] PRC_AUMENTAR_VALORES: Por concepto: PRC_NOVEDADES de aumento (fecha con hora); amparo '01' y concepto '01' llama PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP; auditoria si hubo rechazo no bloqueante.
- [sección 5] PRC_AJUSTAR_SINIESTRO: Modulo '3': ejecuta PR_CORREGIR_LIQUIDACION; UPDATE AJSTES_SNSTROS por fecha, ramo y siniestro; si no actualiza fila INSERT con ajustador = usuario y honorarios 0. Cualquier error: aumento no permitido desde indemnizaciones (detalle al log).
- [sección 5] PRC_NOTIFICAR_AUMENTO_HOGAR: Tras el aumento, si el valor asegurado vigente del hogar cambio frente al cargado agrega aviso.
- [sección 5] PRC_CERRAR_AUMENTO: Cierre del aumento: graba la novedad 04 cuando hubo cambios.
- [sección 5] PRC_CORREGIR_LIQUIDACION_CANON: Cambio de inmueble con siniestro y canon que disminuye: ADMSISA.PR_CORREGIR_LIQUIDACION.
- [sección 5] PRC_PERSISTIR_VALORES_CAMBIO: Por concepto con RVL_VLOR distinto de NUEVO_VALOR: PRC_NOVEDADES con novedad de aumento (no cambio, igual que la forma, D-12) y auditoria 'Pasa el porcentaje permitido' si hubo reestudio aceptado.
- [sección 5] PRC_RETIRAR_ANEXO_HOGAR: Cambio de inmueble: siempre retira el anexo de hogar con PRC_NOVEDADES de retiro por cada concepto vigente.
- [sección 5] PRC_RETIRAR_ADICIONALES_CAMBIO: Cambio de inmueble: retira los adicionales del ramo (tipo 'A', sin tarificacion externa) por concepto vigente con PRC_NOVEDADES de retiro.
- [sección 5] PRC_REGISTRAR_INMUEBLE: Llama ADMSISA.INMUEBLE(solicitud, fecha con hora, ciudad, direccion, telefono, estrato, mensaje, usuario, amparo, ramo, poliza, clase, novedad 07 o 03, asegurado, area). Un mensaje es rechazo de la rutina.
- [sección 5] PRC_DEVOLVER_PRIMAS_RUTINA: Llama PKG_OPERACION.PRC_DEV_PRIMAS(solicitud, poliza, sucursal, compania, fecha, clase, ramo, valor, mensaje, usuario, novedad 09, amparo, modulo, razon, tarificacion externa). Un mensaje es transaccion abortada (DA-20.3).
- [sección 5] PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA: Llama PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(poliza, sucursal, compania, fecha, clase, ramo, valor, mensaje, usuario, novedad 09, '01', modulo, razon). Un mensaje es transaccion abortada.
- [sección 5] PRC_INVOCAR_REINGRESO_SEGURO: Ultima escritura del reingreso: PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(amparo, solicitud, poliza, clase, ramo, compania, sucursal, destino, ciudad, novedad 05, modulo, usuario, periodo). Hace COMMIT interno si no hay mensaje (DA-20). Sin depuracion 'ENTRA INVOKE'.
- [sección 5] PRC_INVOCAR_ACTUALIZAR_TASA: ACTUALIZAR_TASA(amparo, ramo, sucursal, compania, tasa, solicitud, clase, poliza, usuario, mensaje). Hace COMMIT o ROLLBACK interno (DA-20). Con mensaje, rechazo de la rutina.
- [sección 5] PRC_ACTUALIZAR_CONTRATOS_CESION: Cuenta contratos y documentos de siniestro; con un contrato actualiza RVC_NMRO_PLZA y DDS_NMRO_PLZA; con mas de uno rechaza.
- [sección 5] PRC_COPIAR_LIMITES_CESION: Lee los ultimos limites 'I' y 'C' de HIST_LIMITES_COB_INDEM (0 si no hay) y los inserta con la poliza destino.
- [sección 5] PRC_ACTUALIZAR_DEUDAS_CESION: Siniestrada: por cada deuda en estado '01' o '03' audita, calcula el estado de pago y actualiza SNA_NMRO_PLZA y DAR_NMRO_PLZA.
- [sección 5] PRC_LEVANTAR_SUSPENSION_CESION: Levanta la suspension '21' (SSN_FCHA_LVNTE_SSPNSION = SYSDATE).
- [sección 5] PRC_PAUSAR_PAGO_SUSPENDIDO: Con otra suspension deja SNA_ESTDO_PGO = '02' y agrega aviso de que no se activan pagos.
- [sección 5] PRC_ORDEN_PAGO: Reimplementa PK_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO a partir del codigo de la forma ('Se genera liquidacion por cesion de contrato para reactivar el pago'). Sentencias por confirmar al leer la forma (D-18).
- [sección 5] PRC_GENERAR_LIQUIDACION_CESION: Con rango calculado genera la liquidacion con PRC_ORDEN_PAGO y deja SNA_ESTDO_PGO = '01'.
- [sección 5] PRC_REACTIVAR_LIQUIDACIONES: UPDATE LQDCNES_DTLLE de '02' a '01' con LQT_FCHA_MDFCCION >= fecha de suspension.
- [sección 5] PRC_ACTUALIZAR_LIMITE_POLIZA: Actualiza LIR_NMRO_PLZA a la poliza destino en LMTES_IND_RSGOS por fecha de mora.
- [sección 5] PRC_ELIMINAR_FACTURA_NEGATIVA: Si VERIFICAR_FACTURA_N devuelve 'S' llama BORRAR_LIQUIDACION_NEG para no cobrar a la poliza nueva.
- [sección 5] PRC_CALCULAR_RETROACTIVIDAD_CESION: CESION_CON: llama PKG_OPERACION.PRC_LIQUIDACION y PRC_CALCULAR_RETROACTIVIDAD con la fecha de retiro y deja RETRO_NETA y RETRO_NETA_ANT en el contexto.
- [sección 5] PRC_REGISTRAR_NOVEDAD_CESION_VALOR: UPDATE de RSGOS_VGNTES_NVDDES sumando RETRO_NETA (tipo cesion, fecha 01/periodo 05:01:00); si no actualiza fila, INSERT.
- [sección 5] PRC_REGISTRAR_RETROACTIVIDAD_CESION: INSERT de la retroactividad tipo '12' (01/periodo 02:01:00) por RETRO_NETA menos RETRO_NETA_ANT (omite RETRO_NETA = 0 con concepto '01') y UPDATE de CRTFCDOS (prima neta, total, IVA).
- [sección 5] PRC_INGRESAR_BASICO_CESION: Ingreso del basico en la poliza destino: fecha de ingreso del riesgo con hora fija 01:09:00; certificados(...) del periodo; por concepto PRC_NOVEDADES de ingreso (tasa especial 'SI', valor anterior 0), calculo de retroactividad y registro de novedad de cesion.
- [sección 5] PRC_COPIAR_CUOTAS_AMPARO: INGRESA_CUOTAS_AMPARO: copia a la nueva poliza las cuotas tipo '11' cuya fecha de cuota o de modificacion es mayor o igual al periodo, comparando fechas (DA-16); ignora duplicados.
- [sección 5] PRC_INGRESAR_ADICIONALES_CESION: Ingresa en la poliza destino los adicionales vigentes (excepto '02' y '03') con los ultimos valores historicos y su fecha de ingreso original (hogar: primer dia del periodo, no si esta siniestrada); PRC_NOVEDADES por valor y copia de cuotas.
- [sección 5] PRC_ACTUALIZAR_ESTRATEGIA: Con poliza actual tipo 'C' y estrategia '3' la pasa a '5' en SLCTDES_ESTDIOS (antes de cambiar la poliza).
- [sección 5] PRC_ACTUALIZAR_POLIZA_SOLICITUD: UPDATE de SLCTDES_ESTDIOS.SES_NMRO_PLZA a la poliza destino; si no hay fila, por ARRNDTRIOS.ARR_SES_NMRO.
- [sección 6] PRC_CARGAR_CONTEXTO_SOLICITUD: Valida entrada y modulo y carga en orden: solicitud (estudio, asegurada), poliza, nombre, direccion de riesgo y dominios, direccion requerida, arrendatario, banderas, convenio, periodo, fechas de ingreso, aumento y retiro. Se detiene en el primer error.
- [sección 6] PRC_VALIDAR_PRECONDICIONES_COMUNES: Carga el amparo y aplica poliza, convenio, amparo y cliente restringido.
- [sección 6] PRC_VALIDAR_VALORES_COMUNES: Valida los conceptos enviados: existencia, valor RYR, fechas, tipo de inmueble y metraje.
- [sección 6] PRC_FINALIZAR_TRANSACCION: Con P_CONFIRMAR: COMMIT si el resultado no es error, ROLLBACK si lo es. Sin P_CONFIRMAR no hace COMMIT ni ROLLBACK. Un error de transaccion abortada ya implica ROLLBACK de la rutina.
- [sección 6] PRC_ORQUESTAR_CONSULTA_SOLICITUD: Carga el contexto, valida poliza y arma T_SOLICITUD_INFO. No escribe; el certificado del periodo no se crea.
- [sección 6] PRC_ORQUESTAR_CONSULTA_VALORES: Carga contexto y amparo, valores vigentes, canon y cuota por defecto, valor calculado (PRC_VALOR_PRIMA o clausula penal) para amparos que no modifican valores y marca EDITABLE.
- [sección 6] PRC_VALIDAR_INGRESO: Validaciones del ingreso sin escribir: contexto, precondiciones, valores, ventana, retiro previo, amparo asegurado, cuota, fechas iguales, cuota sola, campos de direccion si vienen, parametros comerciales, ciudad principal, validacion manual.
- [sección 6] PRC_PERSISTIR_INGRESO: Escribe: con rechazo a registrar solo registra el rechazo; si no certificado del periodo, PRC_NOVEDADES por concepto (omitiendo '02' en 0), auditoria con rechazo, rastro de cuota, IVA clausula penal, destino y tipo, direccion, datos de contrato y grabar novedad 01.
- [sección 6] PRC_ORQUESTAR_INGRESO: Validar todo; si no hay error persistir. Mensaje de exito 'Amparo ingresado al Seguro.' o 'La solicitud fue ingresada con exito' (amparo 13).
- [sección 6] PRC_ORQUESTAR_RETIRO: Valida contexto, precondiciones, siniestrada, retiro de adicional y validacion manual del basico; persiste el retiro (basico recorre el ramo, adicional un amparo), cierra el retiro con suspension y novedad 02 y borra vigentes si quedo sin basico. Exito: 'Retiro del Seguro Realizado.' o 'Retiro del Amparo Realizado.'.
- [sección 6] PRC_ORQUESTAR_MODIFICACION: Valida contexto, precondiciones, solicitud asegurada, direccion requerida y campos (DRC2); persiste INMUEBLE con novedad 03 y grabar novedad 03. Exito: 'La modificacion de datos ha sido realizada.'.
- [sección 6] PRC_ORQUESTAR_AUMENTO: Valida contexto, precondiciones, valores, valor editable, siniestro (modulo 3), validacion manual por concepto; sin cambios termina con aviso y sin escribir. Persiste: ajuste de siniestro (modulo 3), aumento por concepto, cierre con novedad 04. Exito: 'Aumento de Valor Asegurado Realizado.'.
- [sección 6] PRC_ORQUESTAR_REINGRESO: Valida contexto, precondiciones, valores y reingreso (amparo 13, 365 dias, retiro automatico). Persiste: primero grabar novedad 05; la ultima escritura es PRC_REINGRESO_SEGURO que confirma (DA-20). Exito: 'Reingreso al seguro realizado.'.
- [sección 6] PRC_VALIDAR_CESION: Validaciones de la cesion sin escribir: contexto, precondiciones, poliza destino, retiro, mes de expedicion, tasa e IVA, fecha de ingreso, adicionales, orden de suspension, rango de liquidacion, limites, tipo de inmueble y metraje.
- [sección 6] PRC_PERSISTIR_CESION: Escribe: contratos, limites, deudas y suspension (siniestrada), pausa de pago o liquidacion, reactivacion, limite de poliza, factura negativa, ingreso del basico, adicionales, estrategia, poliza de la solicitud y novedad 06. Sin cobro (DA-09).
- [sección 6] PRC_ORQUESTAR_CESION: Validar todo; si no hay error persistir. Exito: 'Cesion de Contrato Realizada.'.
- [sección 6] PRC_ORQUESTAR_CAMBIO_INMUEBLE: Valida contexto, precondiciones, amparo basico, valores, direccion nueva y campos (DRC), anexo de hogar, validacion manual y adicionales. Persiste: valores con PRC_NOVEDADES de aumento, retiro del anexo y adicionales, INMUEBLE novedad 07, novedad 07. Exito: 'Cambio de Inmueble Realizado.'.
- [sección 6] PRC_ORQUESTAR_DEVOLUCION: Valida contexto, precondiciones, datos de la devolucion, tasa y, con amparo 13, retirada, valor, antiguedad y siniestros. Persiste PRC_DEV_PRIMAS y grabar novedad 09. Exito: 'Devolucion de Primas Realizada.'.
- [sección 6] PRC_ORQUESTAR_DEVOLUCION_POLIZA: Valida contexto, precondiciones, poliza y datos de la devolucion; persiste PRC_DEV_PRIMAS_POLIZA y grabar novedad 10. Exito: 'Devolucion de Primas Realizada.'.
- [sección 6] PRC_ORQUESTAR_RETIRO_CUOTA: Valida contexto, precondiciones, amparo '01' con concepto '02' y validacion manual. Persiste retiro de cuota, rastro y novedad 15 (DA-14). Exito: 'Retiro del Seguro Realizado.'.
- [sección 6] PRC_ORQUESTAR_DIRECCION: Valida contexto, precondiciones, direccion requerida, inexistencia de 'R', campos (DIR) y hogar sin asistencia; persiste la direccion y la novedad 17. Exito: 'El ingreso de la direccion fue realizada.'.
- [sección 6] PRC_ORQUESTAR_RELIQUIDAR_TASA: Valida contexto, amparo y datos; la llamada a ACTUALIZAR_TASA es la unica y ultima escritura. Exito: 'El riesgo ha sido reliquidado con la nueva tasa.'.
- [sección 7] PRC_CONSULTAR_SOLICITUD: Consulta de la solicitud (DESPLEGAR_DATOS). No escribe ni hace COMMIT. Nunca propaga excepciones.
- [sección 7] PRC_CONSULTAR_VALORES_AMPARO: Valores de un amparo (bloque RAV). No escribe.
- [sección 7] PRC_INGRESAR_SEGURO: Ingreso al seguro (novedad 01). COMMIT con P_CONFIRMAR, ROLLBACK ante error.
- [sección 7] PRC_RETIRAR_SEGURO: Retiro del seguro o de un amparo adicional (novedad 02).
- [sección 7] PRC_MODIFICAR_DATOS: Modificacion de datos del inmueble (novedad 03).
- [sección 7] PRC_AUMENTAR_VALOR: Aumento de valor asegurado (novedad 04).
- [sección 7] PRC_REINGRESAR_SEGURO: Reingreso al seguro (novedad 05). Operacion con COMMIT interno de PRC_REINGRESO_SEGURO: P_CONFIRMAR se ignora y el resultado indica que quedo confirmada (DA-20).
- [sección 7] PRC_CEDER_CONTRATO: Cesion de contrato a otra poliza (novedad 06).
- [sección 7] PRC_CAMBIAR_INMUEBLE: Cambio de inmueble (novedad 07).
- [sección 7] PRC_DEVOLVER_PRIMAS: Devolucion de primas de un amparo (novedad 09).
- [sección 7] PRC_DEVOLVER_PRIMAS_POLIZA: Devolucion de primas por poliza (novedad 10).
- [sección 7] PRC_RETIRAR_CUOTA: Retiro de la cuota de administracion (novedad 15).
- [sección 7] PRC_INGRESAR_DIRECCION_RIESGO: Ingreso de la direccion de riesgo (novedad 17).
- [sección 7] PRC_RELIQUIDAR_TASA: Reliquidacion con nueva tasa. Operacion con COMMIT o ROLLBACK interno de ACTUALIZAR_TASA: P_CONFIRMAR se ignora (DA-20).
Las demás secciones se generan EN PARALELO con la tuya y no pueden agregar campos: no omitas ninguno.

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

- D-26: RN-NEW-42/54/60: el mensaje de la rutina que contiene 'restringido' es informativo. PROPUESTA ACEPTADA: Se devuelve como aviso C_NTF_MENSAJE_RESTRINGIDO y la operacion continua.

## Reglas a implementar

### RN-NEW-36 (directa, precondicion, F3)
- Descripción: INGRESO_SEGURO solo procesa si FECHA_NVDAD >= SYSDATE - 12 meses y el amparo no es '02' ni '03'; si la fecha es más antigua no entra al bloque y termina con 'No se puede ingresar este amparo.'. Primero llama VALIDAR_SEGURO si el concepto del primer registro no es '02'. La fecha de la novedad se guarda con la hora actual: TRUNC(FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE)) (MABO 01/2019).
- Regla: :FECHA_NVDAD >= ADD_MONTHS(SYSDATE,-12) AND :AMP.APR_CDGO_AMPRO NOT IN ('02','03')
- Mensaje: No se puede ingresar este amparo.
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700; doc:L2422-L2493)
- Nota del clasificador: Ingreso: fecha >= SYSDATE - 12 meses, amparo distinto de 02 y 03; la fecha se guarda con la hora actual.

### RN-NEW-42 (directa, integracion, F3)
- Descripción: Ejecuta PKG_OPERACION.PRC_NOVEDADES(solicitud, póliza, clase, ramo, sucursal, compañía, FECHA con hora, amparo, concepto, 0, certificado, NUEVO_VALOR, GLOBAL.NOVEDAD_INGRESO, ENTRO, módulo, MENSAJE, usuario, 'NO', 'SI', GLOBAL.PERIODO, NULL, NULL, 'N'). Si GLOBAL.CONTADOR = 1 antes pone GLOBAL.NOVEDAD_INGRESO := '04' (cuota sola como aumento). Un MENSAJE que contenga 'restringido' se trata como informativo y se limpia (apéndice C.7); cualquier otro mensaje es error que levanta. ENTRO = 0 en el primer registro y 1 en los siguientes.
- Regla: PKG_OPERACION.PRC_NOVEDADES(...); IF :GLOBAL.CONTADOR = 1 THEN :GLOBAL.NOVEDAD_INGRESO := '04'; MENSAJE LIKE '%restringido%' -> informativo
- Mensaje: -
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L1459-L1499; doc:L2422-L2493)
- Nota del clasificador: Integración PKG_OPERACION.PRC_NOVEDADES; GLOBAL.CONTADOR = 1 cambia la novedad a '04'; mensajes con 'restringido' son informativos.

### RN-NEW-64 (directa, validacion_campo, F6)
- Descripción: AUMENTO_SEGURO: la fecha de la novedad se guarda con la hora actual. Si el NUEVO_VALOR del registro actual es 0 y el concepto no es '02' muestra 'El Valor Asegurado no puede ser cero.' (error que levanta) y no procesa. Marca V_AUMENTO = 'S' si algún registro tiene RVL_VLOR != NUEVO_VALOR.
- Regla: :NUEVO_VALOR = 0 AND :RVL_CNCPTO_VLOR != '02' | :RVL_VLOR != :NUEVO_VALOR -> V_AUMENTO := 'S'
- Mensaje: El Valor Asegurado no puede ser cero.
- Tablas: -
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: Aumento: valor asegurado no cero salvo concepto '02'; V_AUMENTO.

## Código fuente de la forma citado por las reglas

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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AJSTES_SNSTROS: AJS_FCHA_AJSTE!, AJS_CDGO_AJSTDOR!, AJS_RAM_CDGO!, AJS_NMRO_SNSTRO!, AJS_VLOR_AJSTE!, AJS_VLOR_HNRRIOS!, AJS_USRIO!, AJS_FCHA_MDFCCION!
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CLSE_PLZAS: CPZ_CDGO!, CPZ_RAM_CDGO!, CPZ_DSCRPCION!, CPZ_SLCTUD_PLZA!, CPZ_SEC_SLCTUD!, CPZ_SEC_PLZA!, CPZ_SEC_CRTFCDO!, CPZ_USRIO!, CPZ_FCHA_MDFCCION!, CPZ_PLZO_DIAS_PGO
- CNSCTVOS_EXTRCTOS: CSE_NMRO_EXTRCTO, CSE_SUC_CDGO!, CSE_CIA_CDGO!, CSE_USRIO!, CSE_FCHA_MDFCCION!
- CNV_RADICACIONES: POLIZA!, CLASE!, RAMO!, SOLICITUD!, FECHA!, TIPO_SOLICITUD!, CODIGO_CONVENIO!
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DATOS_CONTRATOS: SECUENCIA_CONTRATO!, SOLICITUD!, POLIZA!, CLASE!, RAMO!, FECHA_INICIO_CONTRATO!, PERIODO_INICIAL!, PERIODO_PORROGA!, CANON_INICIAL!, TIPO_AUMENTO_CANON!, MONTO_AUMENTO_CANON!, USUARIO_CREACION!, FECHA_CREACION!, CUOTA_INICIAL, TIPO_AUMENTO_CUOTA, MONTO_AUMENTO_CUOTA, FECHA_INICIO_CUOTA, USUARIO_MODIFICACION, FECHA_MODIFICACION, INCLUYE_IVA_COMERCIAL, DATOS_REALES
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- FCHAS_PGO: FPG_FCHA_PGO!, FPG_ESTDO!, FPG_USRIO!, FPG_FCHA_MDFCCION!, FPG_LMTE_EXTRCTO, FPG_NMRO_ANLCNES, FPG_ORDEN_FCHA, MARCA_CIERRE_OPRCION, TIPO_CIERRE, FECHA_LIMITE_SINIESTROS, FECHA_LIMITE_DESISTIDOS, FORMA_GIRO_GENERAL
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LMTES_IND_RSGOS: LIR_NMRO_ITEM!, LIR_FCHA_MRA!, LIR_NMRO_PLZA!, LIR_CLSE_PLZA!, LIR_RAM_CDGO!, LIR_LMTE_INDMNZCION!, LIR_USRIO!, LIR_FCHA_MDFCCION!, LIR_FCHA_RTRO, LIR_FCHA_INGRSO, LIR_FCHA_AMNTO, LIR_CNTDAD_PGOS, LIR_ULTMA_FCHA_HSTA, LIR_OBSRVCNES, LIR_CNTDAD_AUMNTO
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!, RIVN_NMRO_CRTFCDO!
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
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_NITS: RVN_PRS_NMRO_IDNTFCCION!, RVN_PRS_TPO_IDNTFCCION!, RVN_NMRO_ITEM!, RVN_NMRO_PLZA!, RVN_CLSE_PLZA!, RVN_RAM_CDGO!, RVN_TPO_NIT!, RVN_USRIO!, RVN_FCHA_MDFCCION!
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- RSGOS_VGNTES_NVLOR: RVNV_FCHA_NVDAD!, RVNV_CDGO_AMPRO!, RVNV_RAM_CDGO!, RVNV_NMRO_ITEM!, RVNV_NMRO_PLZA!, RVNV_CLSE_PLZA!, RVNV_CNCPTO_VLOR!, RVNV_VLOR!, RVNV_USRIO!, RVNV_FCH_MDFCCION!
- RSGOS_VGNTES_VLRES: RVV_NMRO_ITEM!, RVV_NMRO_PLZA!, RVV_CLSE_PLZA!, RVV_RAM_CDGO!, RVV_CNCPTO_VLOR!, RVV_VLOR!, RVV_USRIO!, RVV_FCHA_MDFCCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SLCTDES_VGNTES: SVI_NMRO_IDNTFCCION!, SVI_TPO_IDNTFCCION!, SVI_NMRO_ITEM!, SVI_NMRO_PLZA!, SVI_CLSE_PLZA!, SVI_RAM_CDGO!, SVI_USRIO!, SVI_FCHA_MDFCCION
- SSPNSNES_SNSTROS: SSN_NMRO_SNSTRO!, SSN_RAM_CDGO!, SSN_CDGO_AMPRO!, SSN_CDGO_SSPNSION!, SSN_FCHA_SSPNSION!, SSN_TXTO, SSN_USRIO!, SSN_FCHA_ACTLZCION!, SSN_FCHA_LVNTE_SSPNSION, SSN_CDGO_MDLO
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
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
- Secuencias: CER_SEQ, SEQ_NVDDES_SEGURO
