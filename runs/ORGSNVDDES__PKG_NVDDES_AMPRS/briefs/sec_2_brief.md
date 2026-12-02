# Brief de la sección 2: ADMSISA.PKG_NVDDES_AMPRS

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

### PRC_VALIDAR_ENTRADA_BASICA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valida usuario, solicitud y modulo obligatorios, la novedad de la operacion y que sea una de las conocidas (01,02,03,04,05,06,07,09,10,15,17).
- Reglas: RN-045, RN-044, RN-NEW-28
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_MODULO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Restringe la novedad por modulo: con modulo '3' se rechazan 01,02,05,06,07,09; ingreso, retiro, cambio, cesion, modificacion, retiro de cuota, direccion y reingreso exigen modulo '2'; 04 y 10 sin restriccion.
- Reglas: RN-001, RN-NEW-25, RN-NEW-26, RN-NEW-28, RN-NEW-31
- Llama a: PRC_SET_ERROR

### PRC_CARGAR_SOLICITUD_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Verifica la clase de poliza (CLSE_PLZAS) y carga poliza, destino, tipo de inmueble, arrendatario (identificacion y nombre con PK_TERCEROS.F_NOMBRES), canon, cuota, limites y estrategia desde SLCTDES_ESTDIOS, DIRECCIONES 'E' y ARRNDTRIOS. NO_DATA_FOUND lo resuelve PRC_BUSCAR_SOLICITUD_ASEGURADA.
- Reglas: RN-NEW-04
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_BUSCAR_SOLICITUD_ASEGURADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si la solicitud no esta en SLCTDES_ESTDIOS la busca en RSGOS_VGNTES y RSGOS_RCBOS; si no esta en ninguna rechaza (no existe). TOO_MANY_ROWS rechaza (mas de un registro).
- Reglas: RN-NEW-05
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_POLIZA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Carga de PLZAS (POL_TPOPLZA = 'C') estado, tipo, tipo de riesgo, asistencia, NIT, sucursal y compania de la poliza. Sin fila: rechazo (propuesta D-01). Sucursal y compania salen de aqui, no del llamador.
- Reglas: RN-NEW-08
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_NOMBRE_POLIZA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Nombre (PK_TERCEROS.F_NOMBRES) y estado de la poliza por clase y ramo. Si no la encuentra agrega aviso.
- Reglas: RN-NEW-11
- Llama a: PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Carga ciudad, direccion, estrato, nombre de ciudad y area de DIRECCIONES 'R' con V_DIVISION_POLITICAS; si no existe usa la 'E'; si SES_DRCCION sigue nulo la lee de 'R' por SES_NMRO. Marca ctx.TIENE_DIRECCION_R.
- Reglas: RN-NEW-06
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_CARGAR_DOMINIOS_INMUEBLE(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Resuelve los significados de los dominios TIPO_INMUEBLE y DESTINO_INMUEBLE en CG_REF_CODES.
- Reglas: RN-NEW-06
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_VALIDAR_DIRECCION_EXISTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Sin direccion 'R', 'E' ni por ARRNDTRIOS: con novedad 17 y modulo '2' continua; en otro caso rechaza.
- Reglas: RN-005
- Llama a: PRC_SET_ERROR

### PRC_CARGAR_ARRENDATARIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Arrendatario vigente (RSGOS_VGNTES) o, si no hay y la novedad no es 01, el ultimo retirado (RSGOS_RCBOS con PRSNAS); con novedad 01 usa el de ARRNDTRIOS en lugar de GLOBAL.INQUILINO. TOO_MANY_ROWS: dos polizas.
- Reglas: RN-NEW-07
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_BANDERAS_SEGURO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TIENE_SEGURO si hay fila en RSGOS_VGNTES; TIENE_CUOTA si hay RSGOS_VGNTES_AVLOR concepto '02' con valor distinto de 0.
- Reglas: RN-NEW-02
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_CARGAR_CONVENIO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Indica si la solicitud ingreso por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR, estado 'V', vigencia no vencida) y agrega el aviso.
- Reglas: RN-NEW-03
- Llama a: PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_FECHA_INGRESO_CANON(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fecha de ingreso del canon: MIN de RSGOS_VGNTES_NVDDES tipo ingreso; si nula MIN de RSGOS_RCBOS_NVDAD; si nula RVI_FCHA_DSDE_ACTUAL; si no hay agrega aviso. Aplica al amparo del contexto (adicionales analogo).
- Reglas: RN-NEW-09
- Llama a: PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_FECHA_INGRESO_CUOTA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fecha de ingreso de la cuota: MAX con RSGOS_VGNTES_NVLOR concepto '02'; si nula MAX de RSGOS_RCBOS_NVDAD.
- Reglas: RN-NEW-09
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_CARGAR_FECHAS_AUMENTO_RETIRO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fecha del ultimo aumento ('04'), del retiro del canon ('02', concepto '01', con poliza y periodo de retiro) y del retiro de la cuota (MIN, concepto '02').
- Reglas: RN-NEW-10
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Atributos del amparo en AMPROS_PRDCTO (modifica valores, limitacion, tipo, tarificacion externa, estado) y significado del dominio TIPO_AMPARO.
- Reglas: RN-NEW-01
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_AMPARO_HOGAR(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Amparo con APR_TRFCION_EXTRNA = 'S' (sin filtrar por ramo) y su valor asegurado vigente > 0 (0 si no existe).
- Reglas: RN-NEW-15
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valores del amparo: vigentes (RSGOS_VGNTES_AVLOR + VLRES_PRDCTO); si no hay, ultimos historicos (RSGOS_RCBOS_AVLOR); si no, conceptos del amparo con valor 0. Fecha de novedad igual a la del periodo.
- Reglas: RN-NEW-12
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Invoca ADMSISA.NOVEDAD_JURIDICO_AMPARO y deja ctx.JURIDICO (1 = siniestrada).
- Reglas: RN-NEW-53
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_CARGAR_PARAMETROS_COMERCIALES(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con destino 'C' lee de PRMTROS tipo de aumento (21), porcentaje (22) e IVA comercial (23) con defectos 7, 20 y 'S'; otros destinos NULL.
- Reglas: RN-008
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_CARGAR_CIUDAD_PRINCIPAL(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Verifica el parametro de ciudad principal en PRMTROS (sucursal y compania de la poliza). Si falta rechaza. El valor no se usa despues.
- Reglas: RN-NEW-46, RN-NEW-48
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CALCULAR_FECHA_PERIODO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TRAER_FECHA reimplementado: certificado y estado de PLZAS; con certificado distinto de 0 compara CER_FCHA_DSDE_ACTUAL con el periodo (BUSCAR_PERIODO); revocada con novedad 06 sin accion; vigente marca ctx.CREAR_CERTIFICADO (la creacion es persistencia); otro estado rechaza. Con certificado 0 usa FCHAS_PGO: primer dia del mes actual si 'V', si no del siguiente. No escribe.
- Reglas: RN-NEW-16
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION, FUN_PRIMER_DIA_MES

### PRC_ASIGNAR_PERIODO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula la fecha del periodo y la guarda como DATE (primer dia del mes) en ctx.PERIODO.
- Reglas: RN-NEW-11
- Llama a: PRC_CALCULAR_FECHA_PERIODO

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
- D-02: RN-NEW-16: TRAER_FECHA crea el certificado (INSERTAR_CERTIFICADO) durante la consulta de fecha, y las consultas no escriben. PROPUESTA ACEPTADA: El calculo de la fecha solo marca ctx.CREAR_CERTIFICADO; el certificado se crea en la fase de persistencia de las operaciones que escriben.
- D-03: RN-001 deja 04, 10, 15 y 17 sin tocar, pero RN-NEW-28 exige modulo '2' para 15, 17, 03, 06, 07, 05, 02 y 01. Con modulo '3' quedarian solo 04 y 10. PROPUESTA ACEPTADA: Aplicar ambas: modulo '3' solo puede aumentar (04) y devolver por poliza (10).
- D-07: RN-NEW-08, RN-NEW-04, RN-NEW-07: GLOBAL.INQUILINO (arrendatario con novedad 01) no existe fuera de la pantalla. PROPUESTA ACEPTADA: Tomar la identificacion de ARRNDTRIOS (RN-NEW-04) en lugar de GLOBAL.INQUILINO.
- D-17: Unidades de la forma reimplementadas como privadas: TRAER_FECHA, BUSCAR_PERIODO, PRC_GRABA_NOVEDAD, PRC_VALIDA_ORDEN, CESION_CON, INGRESA_CUOTAS_AMPARO, DEVOLUCION, VALIDA_RETIRO, SUSPENSION y PK_LIQUIDACION_ORDEN_PAGO. PROPUESTA ACEPTADA: El generador lee su codigo en la forma. PRC_ORDEN_PAGO declara 3 sentencias por estimacion; si tiene mas, dividirlo antes de generar.
- D-23: RN-NEW-46 y RN-NEW-48 consultan la ciudad principal (PRMTROS, SCRSL) y no usan el resultado. PROPUESTA ACEPTADA: Conservar solo la verificacion de PRMTROS que puede rechazar; omitir la consulta de SCRSL.

## Reglas a implementar

### RN-001 (adaptada, seguridad, F1)
- Descripción: Con P_CODIGO_MODULO = '3' (Indemnización) se deshabilitan en el radio CONTROL.NOVEDADES las opciones INGRESO, RETIRO, CAMBIO_INMUEBLE, DEVOLUCION_PRIMAS, CESION_CONTRATOS y REINGRESO; con otro módulo se habilitan. El catálogo lista los códigos 01,02,05,06,07,09; el código usa los nombres de botón. Las opciones AUMENTO, MODIFICACION, 10, 15 y 17 no se tocan aquí.
- Regla: Si p_codigo_modulo = '3' (Indemnización) se rechaza (código de resultado + mensaje) cualquier operación de ingreso, retiro, cambio de inmueble, devolución de primas, cesión de contratos o reingreso. Quedan permitidas aumento, modificación, 10, 15 y 17. Mensaje sugerido: 'Operación no permitida desde el módulo de Indemnización.'
- Mensaje: -
- Tablas: -
- Origen: WHEN-NEW-BLOCK-INSTANCE (CONTROL) (fmt:L449-L471; doc:L427-L483)
- Nota del clasificador: Nace de deshabilitar radios, pero tiene efecto de negocio por módulo. Conflicto a decidir: R-G1-049 exige módulo '2' para 15 y 17 aunque aquí no se tocan.

### RN-005 (adaptada, precondicion, F13)
- Descripción: Si no hay dirección de riesgo ('R'), ni 'E', ni por ARRNDTRIOS: con NOVEDADES = 17 y módulo '2' se abre PAGE_8 / bloque DIR y, si DIR está vacío, se pide digitar la dirección (levanta). En cualquier otra novedad o módulo se exige haber ingresado la dirección antes (error que levanta). Cualquier otro error al consultar direcciones: 'ERROR AL CONSULTAR LA DIRECCIÓN. '||SQLERRM.
- Regla: Si la solicitud no tiene dirección de riesgo ('R'), ni 'E', ni por ARRNDTRIOS: con novedad 17 y módulo '2' se permite continuar para registrar la dirección (la API exige los datos de dirección en la entrada); en cualquier otra novedad o módulo se rechaza con 'Debe hacer el ingreso de la dirección de riesgo.'
- Mensaje: Debe digitar la dirección del riesgo. | Debe hacer el ingreso de la dirección de riesgo.
- Tablas: DIRECCIONES, V_DIVISION_POLITICAS, ARRNDTRIOS
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820; doc:L929-L959)
- Nota del clasificador: La rama de abrir PAGE_8 se adapta a entrada de datos de dirección.

### RN-008 (directa, calculo, F3)
- Descripción: Para destino Comercial ('C') al crear DATOS_CONTRATOS se leen de PRMTROS (PAR_CDGO = '2', PAR_MDLO = '2', sucursal y compañía del parámetro): PAR_VLOR1 = '21' tipo de aumento (PAR_VLOR2, por defecto 7), '22' porcentaje (PAR_VLOR2, por defecto 20) y '23' IVA comercial (PAR_RFRNCIA, por defecto 'S'). Para otros destinos los tres valores van en NULL.
- Regla: :SES_DSTNO_INMBLE = 'C' -> V_TIPO_AUMENTO := PAR_VLOR2 (PAR_VLOR1='21') o 7; V_PORCENTAJE := PAR_VLOR2 (PAR_VLOR1='22') o 20; V_IVA_COMERCIAL := PAR_RFRNCIA (PAR_VLOR1='23') o 'S'
- Mensaje: -
- Tablas: PRMTROS
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: Parámetros comerciales de PRMTROS (21, 22, 23) con valores por defecto 7, 20 y 'S'.

### RN-044 (adaptada, precondicion, F2)
- Descripción: En KEY-NEXT-ITEM de SLC.SOLICITUD, si no se escogió novedad se muestra error (levanta). Si la hay, para novedad 06 guarda GLOBAL.SOLICITUD := :SOLICITUD (Mantis 14963), pone CHK_IVA = 'N' oculto y ejecuta DESPLEGAR_DATOS.
- Regla: El tipo de novedad es obligatorio (lo determina la operación invocada o un parámetro). Si falta se rechaza con 'Ingrese la novedad que desea realizar'. Cuando la novedad es cesión (06) se conserva el número de solicitud para la operación.
- Mensaje: Ingrese la novedad que desea realizar
- Tablas: -
- Origen: KEY-NEXT-ITEM (SLC.SOLICITUD) (fmt:L3294-L3306; doc:L484-L578)
- Nota del clasificador: En la forma se elegía en un radio; GLOBAL.SOLICITUD pasa a parámetro.

### RN-045 (adaptada, precondicion, F2)
- Descripción: Al entrar al bloque SES sin número de solicitud se lleva el cursor a SOLICITUD y se muestra error que levanta FORM_TRIGGER_FAILURE.
- Regla: p_solicitud es obligatorio. Si es nulo se rechaza con 'Digite el número de la solicitud.'
- Mensaje: Digite el número de la solicitud. 
- Tablas: -
- Origen: WHEN-NEW-BLOCK-INSTANCE (SES) (fmt:L2358-L2363; doc:L1335-L1386)
- Nota del clasificador: Precondición de entrada que en la forma era mover el cursor.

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

### RN-NEW-15 (directa, estado, F9,F2)
- Descripción: Valor asegurado de hogar: AMPARO_HOGAR = el amparo con APR_TRFCION_EXTRNA = 'S' (la consulta no filtra por ramo; si hay más de uno o falla: error que levanta) y ASEGURADO_HOGAR_ANT = RVL_VLOR vigente > 0 de ese amparo para la solicitud (0 si no existe).
- Regla: SELECT APR_CDGO_AMPRO FROM AMPROS_PRDCTO WHERE APR_TRFCION_EXTRNA = 'S'; SELECT RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMPARO_HOGAR AND RVL_NMRO_ITEM = :SOLICITUD AND RVL_VLOR > 0
- Mensaje: Error en consulta del amparo..'||SQLERRM | Error al consultar el Valor Asegurado  
- Tablas: AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR
- Origen: DESPLEGAR_DATOS (fmt:L7667-L8820)
- Nota del clasificador: Amparo de hogar (APR_TRFCION_EXTRNA = 'S') sin filtrar por ramo y valor asegurado anterior.

### RN-NEW-16 (adaptada, calculo, F2,F8,F11)
- Descripción: TRAER_FECHA: obtiene certificado y estado de PLZAS (mensajes 'No se encuentra la póliza' / 'Error al consultar la póliza.', pero no corta el flujo). Con certificado != 0 lee CER_FCHA_DSDE_ACTUAL y compara con el primer día del período BUSCAR_PERIODO. Si FECHA < período: estado 'R' con novedad '06' no hace nada; estado 'V' crea certificado con INSERTAR_CERTIFICADO (póliza revocada y reactivada, 09/11/2006); otro estado devuelve 'El certificado de la póliza es de un período atrás. Consulte al administrador del sistema.'. Con certificado = 0 consulta FCHAS_PGO con marca de cierre: estado 'V' devuelve el primer día del mes actual; si no, el primero del mes siguiente. Usa :NOVEDADES (global de forma).
- Regla: Calcula la fecha del período: con certificado distinto de 0 compara con el período BUSCAR_PERIODO (póliza revocada y novedad 06: sin acción; vigente: crea certificado; otro estado: rechazo 'El certificado de la póliza es de un período atrás.'); con certificado 0, primer día del mes actual si el estado de cierre es 'V', si no el del mes siguiente. La novedad se recibe como parámetro en lugar de :NOVEDADES.
- Mensaje: No se encuentra la póliza | Error al consultar la póliza. | El certificado de la póliza es de un período atrás. Consulte al administrador del sistema. | No encontro certificado. | Error al consultar el certficado de la póliza.
- Tablas: PLZAS, CRTFCDOS, FCHAS_PGO
- Origen: TRAER_FECHA (fmt:L9384-L9470)
- Nota del clasificador: Usa :NOVEDADES de la forma. Los mensajes de póliza no encontrada no cortan el flujo en la forma; la persona decide si bloquean.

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

### RN-NEW-28 (adaptada, precondicion, F9,F8,F5,F10,F11,F13,F12,F7)
- Descripción: Despacho por novedad en HACER_COMMIT con restricción de módulo '2' (Operación): cambio de inmueble (07) abre PAGE_2 con datos de SES copiados a DRC; cesión (06) abre PAGE_4; modificación (03) abre PAGE_2/CG$PAGE_6 con datos copiados a DRC2; 15 ejecuta RETIRO_SEGURO_CUOTA; 17 abre PAGE_8; reingreso (05); y el retiro. Devolución (09) abre PAGE_5 y 10 abre PAGE_4/CG$PAGE_7 sin restricción de módulo. Si NOVEDADES no coincide con ninguna: 'No ha escogido el tipo de novedad que desea realizar. '. Al final restablece los GLOBAL de códigos de novedad.
- Regla: Cada operación valida su módulo: cambio de inmueble (07), cesión (06), modificación (03), retiro de cuota (15), dirección (17), reingreso (05), retiro (02) e ingreso (01) solo con p_codigo_modulo = '2'; devolución (09) y 10 sin restricción. Mensajes sugeridos: 'El/La <operación> debe hacerse desde el módulo de Operación.' Una novedad desconocida se rechaza con 'No ha escogido el tipo de novedad que desea realizar.'
- Mensaje: El cambio de Inmueble debe hacerse desde el módulo de Operación. | La cesión de Contratos debe hacerse desde el módulo de Operación. | La Modificación de Datos debe hacerse desde el módulo de Operación. | El retiro del seguro de la cuota debe hacerse desde el módulo de Operación. | El ingreso de la dirección de riesgo debe hacerse desde el módulo de Operación. | El reingreso al seguro debe hacerse desde el módulo de Operación. | No ha escogido el tipo de novedad que desea realizar. 
- Tablas: -
- Origen: HACER_COMMIT (fmt:L11121-L11540; doc:L1321-L1334)
- Nota del clasificador: Despacho por novedad de la pantalla; queda la restricción de módulo por operación. GLOBAL de códigos descartados.

### RN-NEW-31 (directa, precondicion, F5)
- Descripción: Modificación de datos (03): exige RAV.RVL_VLOR != 0 (solicitud asegurada) y módulo '2'. Copia a DRC2 la ciudad, nombre, dirección, estrato y área de SES y abre la ventana de modificación.
- Regla: :RAV.RVL_VLOR != 0 AND :PARAMETER.P_CODIGO_MODULO = '2'
- Mensaje: La solicitud no se encuentra asegurada. No puede hacer modifcación de datos del seguro.
- Tablas: -
- Origen: HACER_COMMIT (fmt:L11121-L11540; doc:L915-L921)
- Nota del clasificador: Modificación de datos exige solicitud asegurada (RVL_VLOR != 0) y módulo '2'.

### RN-NEW-46 (directa, persistencia, F3)
- Descripción: Obtiene la ciudad principal de PRMTROS (PAR_MDLO '6', PAR_CDGO '3', sucursal y compañía del parámetro; si falla error que levanta) y luego INSERT INTO DIRECCIONES con tipo 'R'; con DUP_VAL_ON_INDEX actualiza solo si GLOBAL.UPD_DIR = '1'. COD_CODAZZI no se usa después.
- Regla: INSERT INTO DIRECCIONES VALUES (:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,NULL,NULL,:ESTRTO,:SES.DI_AREA); DUP_VAL_ON_INDEX AND :GLOBAL.UPD_DIR = '1' -> UPDATE DIRECCIONES SET DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R'
- Mensaje: No Se Encontro el Parametro de Ciudad Principal | No insertó la dirección de riesgo
- Tablas: DIRECCIONES, PRMTROS
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: Inserción de dirección 'R'; usuario P_CODIGO_USUARIO y parámetros de PRMTROS (modulo '6', código '3') deben ser configurables.

### RN-NEW-48 (adaptada, persistencia, F3)
- Descripción: Al validar SES_DRCCION (con amparo '01' u '11' y dirección distinta de DIRECCION2) se hace DML inmediato: si existe DIRECCIONES 'R' hace UPDATE (DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA) y si no la inserta con usuario y SYSDATE. También consulta SCRSL.SUC_DIV_CDGO (ciudad principal; si falla error que levanta; el resultado no se usa). Solo se ejecuta si la dirección no falló la estandarización.
- Regla: En ingreso con amparo '01' u '11', si la dirección enviada difiere de la existente se actualiza la dirección 'R' (DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA) o se inserta si no existe, junto con las validaciones de R-G1-086 a 089. El DML ocurre en la validación de un campo en la forma; en la API ocurre al persistir.
- Mensaje: No Se Encontro el Parametro de Ciudad Principal | No actualizó la dirección de riesgo | No insertó la dirección de riesgo
- Tablas: DIRECCIONES, SCRSL
- Origen: WHEN-VALIDATE-ITEM (SES.SES_DRCCION) (fmt:L2953-L3037)
- Nota del clasificador: DML dentro de WHEN-VALIDATE-ITEM; se traslada a la fase de persistencia. Se solapa con R-G1-081. La consulta de SCRSL no se usa.

### RN-NEW-53 (adaptada, estado, F4)
- Descripción: RETIRO_SEGURO: si la novedad es sobre un amparo con novedad jurídica (NOVEDAD_JURIDICO_AMPARO = 1, solicitud siniestrada) pregunta 'La solicitud se encuentra siniestrada.  Desea Rechazar la novedad ? ' y si responde Sí sale sin hacer nada. Guarda GLOBAL.SOLICITUD := :SOLICITUD.
- Regla: Si NOVEDAD_JURIDICO_AMPARO = 1 (siniestrada) se exige el parámetro p_continua_siniestrada = 'S'; si no viene, el retiro se rechaza con 'La solicitud se encuentra siniestrada.'
- Mensaje: La solicitud se encuentra siniestrada.  Desea Rechazar la novedad ? 
- Tablas: -
- Origen: RETIRO_SEGURO (fmt:L12164-L12738; doc:L701-L719)
- Nota del clasificador: La pregunta 'Desea Rechazar la novedad?' pasa a parámetro.

## Código fuente de la forma citado por las reglas

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L449-L471 | WHEN-NEW-BLOCK-INSTANCE (CONTROL)
BEGIN
   DECLARE id_radio  ITEM;
   BEGIN
      id_radio := FIND_ITEM('CONTROL.NOVEDADES');
     
      IF :PARAMETER.P_CODIGO_MODULO = '3' THEN
        Set_Radio_Button_Property(id_radio,'INGRESO',ENABLED,PROPERTY_FALSE); 
        Set_Radio_Button_Property(id_radio,'RETIRO',ENABLED,PROPERTY_FALSE); 
        Set_Radio_Button_Property(id_radio,'CAMBIO_INMUEBLE',ENABLED,PROPERTY_FALSE); 
        Set_Radio_Button_Property(id_radio,'DEVOLUCION_PRIMAS',ENABLED,PROPERTY_FALSE);
        Set_Radio_Button_Property(id_radio,'CESION_CONTRATOS',ENABLED,PROPERTY_FALSE);  
        Set_Radio_Button_Property(id_radio,'REINGRESO',ENABLED,PROPERTY_FALSE); 
      ELSE
       Set_Radio_Button_Property(id_radio,'INGRESO',ENABLED,PROPERTY_TRUE);  
       Set_Radio_Button_Property(id_radio,'RETIRO',ENABLED,PROPERTY_TRUE); 
       Set_Radio_Button_Property(id_radio,'CAMBIO_INMUEBLE',ENABLED,PROPERTY_TRUE); 
       Set_Radio_Button_Property(id_radio,'DEVOLUCION_PRIMAS',ENABLED,PROPERTY_TRUE);
       Set_Radio_Button_Property(id_radio,'CESION_CONTRATOS',ENABLED,PROPERTY_TRUE);  
       Set_Radio_Button_Property(id_radio,'REINGRESO',ENABLED,PROPERTY_TRUE); 
      END IF;
   END;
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
-- fuente: ORGSNVDDES_CLEAN.fmt L3294-L3306 | KEY-NEXT-ITEM (SLC.SOLICITUD)
IF :NOVEDADES IS NULL THEN
	MOSTRAR_MENSAJE('Ingrese la novedad que desea realizar','E',TRUE);
ELSE
	--DAP. 09/04/2013. MANTIS 14963
  if :novedades = '06' then 
		 :GLOBAL.SOLICITUD := :SOLICITUD;
  end if;
  :SLC.CHK_IVA:='N';
  SET_ITEM_PROPERTY('SLC.CHK_IVA',VISIBLE,PROPERTY_FALSE);
	DESPLEGAR_DATOS;
END IF;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L2358-L2363 | WHEN-NEW-BLOCK-INSTANCE (SES)
IF :SOLICITUD IS NULL THEN
  GO_ITEM('SOLICITUD');
  MOSTRAR_MENSAJE('Digite el número de la solicitud. ','E',TRUE);
END IF; 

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
-- fuente: ORGSNVDDES_CLEAN.fmt L9384-L9470 | TRAER_FECHA
FUNCTION TRAER_FECHA(POLIZA IN NUMBER,
                     RAMO IN VARCHAR2,
                     CLASE IN VARCHAR2,
                     MENSAJE OUT VARCHAR2) 
  RETURN DATE IS
                     
 CERTIFICADO 	  NUMBER(10);
 FECHA 	    	  DATE;
 PERIODO 	      VARCHAR2(6);
 FECHA_PERIODO 	DATE;
 NUMERO		      NUMBER;
 ESTADO		      PLZAS.POL_ESTADO_PLZA%TYPE;
 Estado_Cierre  Varchar2(1); 

BEGIN
  BEGIN
    SELECT POL_NMRO_CRTFCDO,POL_ESTADO_PLZA
      INTO CERTIFICADO,ESTADO
      FROM PLZAS
     WHERE POL_NMRO_PLZA = POLIZA
       AND POL_CDGO_CLSE = CLASE
       AND POL_RAM_CDGO  = RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MENSAJE := 'No se encuentra la póliza';
    WHEN OTHERS THEN
      MENSAJE := 'Error al consultar la póliza.';  
  END;
--  MOSTRAR_MENSAJE('CERT: '||CERTIFICADO, 'I', FALSE);
  IF CERTIFICADO != 0 THEN
    BEGIN
      SELECT CER_FCHA_DSDE_ACTUAL 
        INTO FECHA
      FROM CRTFCDOS
      WHERE CER_NMRO_CRTFCDO = CERTIFICADO
        AND CER_NMRO_PLZA    = POLIZA
        AND CER_CLSE_PLZA    = CLASE
        AND CER_RAM_CDGO     = RAMO;

      PERIODO := BUSCAR_PERIODO(MENSAJE);
      FECHA_PERIODO := TO_DATE('01'||PERIODO,'DDMMYYYY');

    --- MOSTRAR_MENSAJE('PERIODO: '||PERIODO||' FECHA. '||FECHA||' ESTADO. '||ESTADO , 'I', TRUE);
    
     IF FECHA < FECHA_PERIODO THEN
        IF ESTADO = 'R' AND :NOVEDADES ='06' THEN
           NULL;
        ELSIF ESTADO = 'V' THEN -- SE INCLUYE PARA LAS POLIZAS QUE REVOCAN Y VUELVEN A DEJARLAS
        	-- VIGENTES. AL REVOCARLAS EL SISTEMA NO GENERA CERTIFICADO FUTURO Y CUANDO LAS VUELVEN
        	-- VIGENTES NO TIENE CERTIFICADO ACTUAL Y FALLA EL INGRESO DE LA NOVEDAD. 09/11/2006.SPPC.
		          BEGIN
		        	  INSERTAR_CERTIFICADO(POLIZA,CLASE,RAMO,PERIODO,FECHA);
		            ---   MOSTRAR_MENSAJE('POL: '||POLIZA||' PERIODO: '||PERIODO||' FECHA. '||FECHA, 'I', FALSE);
		          EXCEPTION
		          	WHEN OTHERS THEN
		          	     MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
		          END;
        ELSE
          MENSAJE := 'El certificado de la póliza es de un período atrás. Consulte al administrador del sistema.';
        END IF;
     END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MENSAJE:= 'No encontro certificado.';
      WHEN OTHERS THEN
        MENSAJE := 'Error al consultar el certficado de la póliza.';
    END;
  ELSE
  	  	
        Select t.fpg_estdo
          Into Estado_Cierre
          From fchas_pgo t
         Where t.fpg_fcha_pgo between to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy')
                                  and last_day(sysdate)        
           And t.marca_cierre_oprcion = 'S';
				 
				IF Estado_Cierre = 'V' Then 
					 FECHA := to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy');					     
				Else 
					 FECHA := add_months(to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy'), 1);					
				End If;      
    
  END IF;
  
  RETURN(FECHA);
END;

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
-- fuente: ORGSNVDDES_CLEAN.fmt L2953-L3037 | WHEN-VALIDATE-ITEM (SES.SES_DRCCION)
DECLARE
  DIREC VARCHAR2(100);
  COD_CODAZZI  NUMBER;
  
  V_DIRECCION_ESTANDAR     VARCHAR2(200);
  V_MENSAJE_SALIDA         VARCHAR2(200);
 	V_CODIGO_SALIDA         NUMBER(10);
 	V_VALIDA BOOLEAN := TRUE;

BEGIN

   V_DIRECCION_ESTANDAR := NULL;
   V_MENSAJE_SALIDA    := null;
 		V_CODIGO_SALIDA := null; 
   
  	IF :NOVEDADES IN ('01') AND :SES.SES_DRCCION IS NOT NULL THEN
  		V_DIRECCION_ESTANDAR := NULL;
      V_MENSAJE_SALIDA     := null;
 	    V_CODIGO_SALIDA      := null; 
  	  Pk_Terceros.PRC_VALIDAR_DIRECCION(:SES.SES_DRCCION, V_DIRECCION_ESTANDAR,V_MENSAJE_SALIDA,V_CODIGO_SALIDA);
	    :SES.SES_DRCCION := V_DIRECCION_ESTANDAR;
	 
      IF :SES.SES_DRCCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL THEN
    	  MOSTRAR_MENSAJE(V_MENSAJE_SALIDA,'E',TRUE);	
    	  V_VALIDA := FALSE;  	 
      END IF;
   END IF;
 
/*IF :SES_DRCCION IS NULL AND :SES_NMRO_PLZA IS NOT NULL THEN
	 MOSTRAR_MENSAJE('Debe registrar la dirección para realizar la novedad','E',TRUE);
END IF;*/

IF V_VALIDA THEN 
	IF :DIRECCION2 != :SES_DRCCION AND :AMP.APR_CDGO_AMPRO  IN ('01','11') THEN
		   BEGIN
			  SELECT SUC_DIV_CDGO 
			    INTO COD_CODAZZI
			    FROM SCRSL
		     WHERE SUC_CDGO       = :PARAMETER.P_CODIGO_SUCURSAL
		       AND SUC_CIA_CDGO   = :PARAMETER.P_CODIGO_COMPAñIA;
		   EXCEPTION WHEN OTHERS THEN
		       MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
		   END;
		      
			 BEGIN
			   SELECT DI_DIRECCION INTO DIREC
			     FROM DIRECCIONES
			    WHERE DI_SOLICITUD = :SOLICITUD
			      AND DI_TPO_DRCCION = 'R';
			   BEGIN
			  	UPDATE DIRECCIONES
  				   SET DI_DIRECCION = :SES_DRCCION,
			           DI_DIVPOL_CODIGO = :SES.DIV_PLTCA,
			           DI_ESTRTO  = :SES.ESTRTO,
			           DI_AREA = :SES.DI_AREA
			         WHERE DI_SOLICITUD = :SOLICITUD
			           AND DI_TPO_DRCCION = 'R';
			        IF SQL%NOTFOUND THEN
			          MOSTRAR_MENSAJE('No actualizó la dirección de riesgo','E',TRUE);
			        END IF;
			   EXCEPTION
			     WHEN OTHERS THEN
			        MOSTRAR_MENSAJE('No actualizó la dirección de riesgo','E',TRUE);
			   END;
			 EXCEPTION
			   WHEN NO_DATA_FOUND THEN
			    BEGIN
			     INSERT INTO DIRECCIONES
			     VALUES(:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,
			            :PARAMETER.P_CODIGO_USUARIO,SYSDATE,
			            NULL,NULL,:ESTRTO,:SES.DI_AREA);
			     IF SQL%NOTFOUND THEN
			        MOSTRAR_MENSAJE('No insertó la dirección de riesgo'||sqlerrm,'E',TRUE);
			     END IF;
			   EXCEPTION
			     WHEN OTHERS THEN
			       MOSTRAR_MENSAJE('No insertó la dirección de riesgo'||sqlerrm,'E',TRUE);
			    END;
			   when others then
			   mostrar_mensaje('error '||sqlerrm,'e',TRue);
			 END;
		END IF;
	END IF;			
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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CLSE_PLZAS: CPZ_CDGO!, CPZ_RAM_CDGO!, CPZ_DSCRPCION!, CPZ_SLCTUD_PLZA!, CPZ_SEC_SLCTUD!, CPZ_SEC_PLZA!, CPZ_SEC_CRTFCDO!, CPZ_USRIO!, CPZ_FCHA_MDFCCION!, CPZ_PLZO_DIAS_PGO
- CNSCTVOS_EXTRCTOS: CSE_NMRO_EXTRCTO, CSE_SUC_CDGO!, CSE_CIA_CDGO!, CSE_USRIO!, CSE_FCHA_MDFCCION!
- CNV_RADICACIONES: POLIZA!, CLASE!, RAMO!, SOLICITUD!, FECHA!, TIPO_SOLICITUD!, CODIGO_CONVENIO!
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DATOS_CONTRATOS: SECUENCIA_CONTRATO!, SOLICITUD!, POLIZA!, CLASE!, RAMO!, FECHA_INICIO_CONTRATO!, PERIODO_INICIAL!, PERIODO_PORROGA!, CANON_INICIAL!, TIPO_AUMENTO_CANON!, MONTO_AUMENTO_CANON!, USUARIO_CREACION!, FECHA_CREACION!, CUOTA_INICIAL, TIPO_AUMENTO_CUOTA, MONTO_AUMENTO_CUOTA, FECHA_INICIO_CUOTA, USUARIO_MODIFICACION, FECHA_MODIFICACION, INCLUYE_IVA_COMERCIAL, DATOS_REALES
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- FCHAS_PGO: FPG_FCHA_PGO!, FPG_ESTDO!, FPG_USRIO!, FPG_FCHA_MDFCCION!, FPG_LMTE_EXTRCTO, FPG_NMRO_ANLCNES, FPG_ORDEN_FCHA, MARCA_CIERRE_OPRCION, TIPO_CIERRE, FECHA_LIMITE_SINIESTROS, FECHA_LIMITE_DESISTIDOS, FORMA_GIRO_GENERAL
- NVDDES_CTA: NVC_CDGO_AMPRO!, NVC_NMRO_ITEM!, NVC_NMRO_PLZA!, NVC_CLSE_PLZA!, NVC_RAM_CDGO!, NVC_TPO_NVDAD!, NVC_FCHA_NVDAD!, NVC_NMRO_CRTFCDO!, NVC_USRIO!, NVC_FCHA_ACTLZCION!
- PD_NOVEDADES_SEGURO: SECUENCIA, SOLICITUD!, POLIZA, NOVEDAD, CONCEPTO, VALOR_ANTERIOR, VALOR_NUEVO, FECHA_NOVEDAD, ESTADO, FECHA_CREACION, USUARIO_CREACION, CARGUE_SIMON, FECHA_ENVIO_SIMON, ERROR_CARGUE_SIMON
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
- RETIROS_SEGURO_COBERTURA: SECUENCIA!, SOLICITUD!, POLIZA!, FECHA_RETIRO!, FECHA_INGRESO, LIMITE, USUARIO, FECHA_CREACION
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR: RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NVDAD: REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_RCBOS_NVLOR: RNV_FCHA_NVDAD!, RNV_CDGO_AMPRO!, RNV_NMRO_ITEM!, RNV_NMRO_CRTFCDO!, RNV_NMRO_PLZA!, RNV_CLSE_PLZA!, RNV_RAM_CDGO!, RNV_CNCPTO_VLOR!, RNV_VLOR!, RNV_USRIO!, RNV_FCHA_MDFCCION!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- RSGOS_VGNTES_NVLOR: RVNV_FCHA_NVDAD!, RVNV_CDGO_AMPRO!, RVNV_RAM_CDGO!, RVNV_NMRO_ITEM!, RVNV_NMRO_PLZA!, RVNV_CLSE_PLZA!, RVNV_CNCPTO_VLOR!, RVNV_VLOR!, RVNV_USRIO!, RVNV_FCH_MDFCCION!
- SCRSL: SUC_CDGO!, SUC_CIA_CDGO!, SUC_TPO_MNDA!, SUC_NMBRE!, SUC_USRIO!, SUC_FCHA_ACTLZCION!, SUC_PRFJO, SUC_TRFA_AE, SUC_ATVDAD_ECNMCA, SUC_RSLCION, SUC_DRCCION, SUC_CRGO_CBRNZA, SUC_FNCNRIO, SUC_ARCHVO_FRMA, SUC_TELEFONO, SUC_DIV_CDGO!, SUC_NMRO_DRCTOR, SUC_TPO_DRCTOR, SUC_CMRA_CMRCIO, SUC_SGNDA_CPIA, SUC_ESTDO!, SUC_CENTRALIZADA, SUC_TELEFONO_JUR
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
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
