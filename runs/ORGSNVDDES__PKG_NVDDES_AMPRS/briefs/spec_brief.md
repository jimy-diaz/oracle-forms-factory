# Brief de especificación: ADMSISA.PKG_NVDDES_AMPRS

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

## Campos de T_ENTRADA

- P_USUARIO VARCHAR2(30) obligatorio=True default=None: Todas las operaciones. Usuario de auditoria (nunca USER de la base).
- P_SOLICITUD NUMBER obligatorio=True default=None: Todas las operaciones. Numero de la solicitud (RN-045).
- P_CODIGO_MODULO VARCHAR2(1) obligatorio=True default=None: Todas las operaciones. Modulo del consumidor: '2' Operacion, '3' Indemnizacion (RN-001, RN-NEW-28).
- P_NOVEDAD VARCHAR2(2) obligatorio=False default=None: Solo PRC_CONSULTAR_SOLICITUD y PRC_CONSULTAR_VALORES_AMPARO, donde es obligatorio (RN-044). En las demas operaciones la novedad la fija la operacion.
- P_AMPARO VARCHAR2(2) obligatorio=False default=None: Obligatorio en consultar valores, ingresar, retirar, aumentar, reingresar, cambiar inmueble, devolver primas y reliquidar tasa. En ceder contrato y retirar cuota debe ser '01'.
- P_VALORES T_LISTA_VALORES obligatorio=False default=None: Obligatorio en ingresar, aumentar, cambiar inmueble y reingresar. Conceptos del amparo con valor actual, nuevo valor y fecha de novedad.
- P_CANON NUMBER obligatorio=False default=None: Solo consultar valores, amparo '01' sin datos previos (RN-NEW-12).
- P_CUOTA NUMBER obligatorio=False default=None: Solo consultar valores, amparo '01' sin datos previos (RN-NEW-12).
- P_CHK_IVA VARCHAR2(1) obligatorio=False default='N': Ingresar y consultar valores con amparo '13' (IVA de clausula penal, RN-009, RN-NEW-14).
- P_DESTINO_INMUEBLE VARCHAR2(1) obligatorio=False default=None: Ingresar. Si difiere del actual se actualiza (RN-NEW-45).
- P_TIPO_INMUEBLE VARCHAR2(2) obligatorio=False default=None: Ingresar. Si difiere del actual se actualiza (RN-NEW-45).
- P_DIRECCION VARCHAR2(200) obligatorio=False default=None: Ingresar (opcional), modificar datos, cambiar inmueble e ingresar direccion de riesgo (obligatoria en las tres ultimas).
- P_CIUDAD VARCHAR2(8) obligatorio=False default=None: Codigo de ciudad (DIV_PLTCA). Obligatorio en ingresar direccion de riesgo; opcional en ingresar; obligatorio en modificar y cambiar inmueble.
- P_ESTRATO NUMBER obligatorio=False default=None: Estrato 1..7. Ingresar, modificar datos, cambiar inmueble, ingresar direccion de riesgo.
- P_AREA NUMBER obligatorio=False default=None: Area en m2, 1..400. Obligatoria con amparo '11' y destino 'C' (RN-NEW-20). Ingresar, modificar, cambiar inmueble, direccion de riesgo.
- P_TELEFONO VARCHAR2(20) obligatorio=False default=None: Modificar datos, cambiar inmueble, ingresar direccion de riesgo.
- P_EXTENSION VARCHAR2(10) obligatorio=False default=None: Solo ingresar direccion de riesgo (DI_EXTNSION).
- P_POLIZA_DESTINO NUMBER obligatorio=False default=None: Solo ceder contrato, obligatorio (RN-NEW-72).
- P_POLIZA_DEVOLUCION NUMBER obligatorio=False default=None: Solo devolver primas por poliza, obligatorio (RN-049).
- P_VALOR_DEVOLUCION NUMBER obligatorio=False default=None: Devolver primas y devolver primas por poliza, obligatorio.
- P_RAZON_DEVOLUCION VARCHAR2(200) obligatorio=False default=None: Devolver primas y por poliza, obligatorio (RN-NEW-88, RN-NEW-89).
- P_TASA NUMBER obligatorio=False default=None: Solo reliquidar tasa, obligatorio.
- P_CONFIRMA_REINGRESO_RETIRADA VARCHAR2(1) obligatorio=False default='N': Ingresar. 'S' confirma ingresar una solicitud retirada en otro periodo (RN-NEW-25).
- P_CONTINUA_SINIESTRADA VARCHAR2(1) obligatorio=False default='N': Retirar. 'S' continua si la solicitud esta siniestrada (RN-NEW-53).
- P_CONFIRMA_CONTINUAR VARCHAR2(1) obligatorio=False default='N': Ingresar, aumentar, cambiar inmueble, retirar, retirar cuota. 'S' continua ante un rechazo no bloqueante (RN-NEW-39, 54, 60, 65, 69, 70).
- P_CONFIRMA_CONTINUAR_2 VARCHAR2(1) obligatorio=False default='N': Ingresar con amparo '13' y rechazo 108 o 109: segunda confirmacion (RN-NEW-39).
- P_RECHAZAR_NOVEDAD VARCHAR2(1) obligatorio=False default='N': Ingresar, aumentar, cambiar inmueble, retirar. 'S' registra el rechazo y no ejecuta la novedad (RN-NEW-40, 65, 69).
- P_ACEPTA_REESTUDIO VARCHAR2(1) obligatorio=False default='N': Cambiar inmueble. 'S' acepta aumentar el canon mas de C_CNF_PORC_AUMENTO_CANON (RN-011).
- P_CONFIRMA_DEVOLUCION_ALTA VARCHAR2(1) obligatorio=False default='N': Devolver primas y por poliza. 'S' confirma una devolucion mayor a C_CNF_LIMITE_DEVOLUCION (RN-NEW-87).

## Constantes

- C_CNF_RAMO VARCHAR2(2) := '12'  -- Ramo (P_CODIGO_RAMO de la forma).
- C_CNF_CLASE_POLIZA VARCHAR2(2) := '00'  -- Clase de poliza (P_CODIGO_CLASE).
- C_CNF_NIT_BLOQUEADO NUMBER := 860005412  -- NIT sin novedades (RN-004).
- C_CNF_PORC_AUMENTO_CANON NUMBER := 40  -- Porcentaje maximo de aumento del canon sin reestudio (RN-011).
- C_CNF_LIMITE_DEVOLUCION NUMBER := 200000  -- Devolucion que exige confirmacion (RN-NEW-87).
- C_CNF_MESES_VENTANA PLS_INTEGER := 12  -- Meses hacia atras permitidos para la novedad (RN-038, RN-NEW-36).
- C_CNF_DIAS_REINGRESO PLS_INTEGER := 365  -- Dias maximos entre retiro y reingreso (RN-NEW-29).
- C_CNF_MESES_DEV_CP PLS_INTEGER := 12  -- Meses tras el ingreso del amparo 13 sin devolucion (RN-029).
- C_CNF_DEVOLUCION_MINIMA_CP NUMBER := 1  -- Devolucion minima amparo 13 (RN-027).
- C_CNF_AREA_MINIMA NUMBER := 1  -- Area minima en m2 (RN-041-*).
- C_CNF_AREA_MAXIMA NUMBER := 400  -- Area maxima en m2 (RN-041-*).
- C_CNF_ESTRATO_MINIMO NUMBER := 1  -- Estrato minimo (RN-040-*).
- C_CNF_ESTRATO_MAXIMO NUMBER := 7  -- Estrato maximo (RN-040-*).
- C_CNF_TIPO_RIESGO_GARANTIA VARCHAR2(3) := 'CUM'  -- Tipo de riesgo Garantia 820 (RN-003).
- C_CNF_MODULO_OPERACION VARCHAR2(1) := '2'  -- Modulo Operacion.
- C_CNF_MODULO_INDEMNIZACION VARCHAR2(1) := '3'  -- Modulo Indemnizacion.
- C_CNF_AMPARO_BASICO VARCHAR2(2) := '01'  -- Amparo basico (canon).
- C_CNF_AMPARO_SIN_NOVEDAD_1 VARCHAR2(2) := '02'  -- Amparo sin novedades (RN-NEW-24).
- C_CNF_AMPARO_SIN_NOVEDAD_2 VARCHAR2(2) := '03'  -- Amparo sin novedades (RN-NEW-24).
- C_CNF_AMPARO_DANOS VARCHAR2(2) := '05'  -- Danos y faltantes (RN-NEW-55).
- C_CNF_AMPARO_INTEGRAL VARCHAR2(2) := '08'  -- Amparo integral (RN-NEW-21).
- C_CNF_AMPARO_METRAJE VARCHAR2(2) := '11'  -- Amparo con metraje obligatorio (RN-NEW-20).
- C_CNF_AMPARO_CLAUSULA_PENAL VARCHAR2(2) := '13'  -- Clausula penal.
- C_CNF_CONCEPTO_CANON VARCHAR2(2) := '01'  -- Concepto canon.
- C_CNF_CONCEPTO_CUOTA VARCHAR2(2) := '02'  -- Concepto cuota de administracion.
- C_CNF_CONCEPTO_RYR VARCHAR2(2) := '04'  -- Concepto que toma el valor RYR (RN-NEW-33).
- C_CNF_CONCEPTO_RYR_ORIGEN VARCHAR2(2) := '03'  -- Concepto origen del valor RYR (RN-NEW-34).
- C_CNF_CONCEPTO_NOVEDAD_UNICA VARCHAR2(2) := '01'  -- Concepto de la novedad unica (RN-NEW-52).
- C_CNF_CONCEPTO_ANEXO_HOGAR VARCHAR2(2) := '26'  -- Concepto de validacion del anexo de hogar (RN-026-CI).
- C_CNF_ESTADO_VIGENTE VARCHAR2(1) := 'V'  -- Estado vigente de poliza o amparo.
- C_CNF_TIPO_POLIZA_COLECTIVA VARCHAR2(1) := 'C'  -- Tipo de poliza colectiva (RN-NEW-08, RN-022).
- C_CNF_ESTADO_NOVEDAD VARCHAR2(1) := 'A'  -- Estado de la novedad en PD_NOVEDADES_SEGURO (RN-NEW-50).
- C_CNF_RECHAZO_FECHA_ANTERIOR PLS_INTEGER := 5  -- Rechazo por fecha anterior al ingreso (RN-NEW-65).
- C_CNF_RECHAZO_YA_ASEGURADO PLS_INTEGER := 21  -- Rechazo forzado en ingreso (RN-NEW-37).
- C_CNF_RECHAZO_HOGAR_IGNORADO PLS_INTEGER := 73  -- Rechazo ignorado en cesion del hogar (RN-NEW-84).
- C_CNF_RECHAZO_CP_1 PLS_INTEGER := 108  -- Rechazo clausula penal con doble confirmacion (RN-NEW-39).
- C_CNF_RECHAZO_CP_2 PLS_INTEGER := 109  -- Rechazo clausula penal con doble confirmacion (RN-NEW-39).
- C_CNF_SUSPENSION_RETIRO VARCHAR2(2) := '21'  -- Codigo de suspension por retiro (RN-NEW-77, RN-NEW-76).
- C_CNF_PARAM_IVA_CODIGO VARCHAR2(1) := '4'  -- PRMTROS.PAR_CDGO del IVA (RN-NEW-81).
- C_CNF_PARAM_IVA_MODULO VARCHAR2(1) := '6'  -- PRMTROS.PAR_MDLO del IVA (RN-NEW-81).
- C_CNF_PARAM_IVA_VALOR1 VARCHAR2(2) := '01'  -- PRMTROS.PAR_VLOR1 del IVA (RN-NEW-81).
- C_CNF_PARAM_CIUDAD_CODIGO VARCHAR2(1) := '3'  -- PRMTROS.PAR_CDGO ciudad principal (RN-NEW-46).
- C_CNF_PARAM_CIUDAD_MODULO VARCHAR2(1) := '6'  -- PRMTROS.PAR_MDLO ciudad principal (RN-NEW-46).
- C_CNF_PARAM_COMERCIAL_CODIGO VARCHAR2(1) := '2'  -- PRMTROS.PAR_CDGO y PAR_MDLO de parametros comerciales (RN-008).
- C_CNF_TIPO_AUMENTO_DEFECTO NUMBER := 7  -- Tipo de aumento por defecto (RN-008).
- C_CNF_PORCENTAJE_DEFECTO NUMBER := 20  -- Porcentaje por defecto (RN-008).
- C_CNF_IVA_COMERCIAL_DEFECTO VARCHAR2(1) := 'S'  -- IVA comercial por defecto (RN-008).
- C_CNF_CERT_DIAS PLS_INTEGER := 30  -- Dias del certificado nuevo (RN-NEW-41).
- C_CNF_CERT_PORC NUMBER := 100  -- Porcentajes del certificado nuevo (RN-NEW-41).
- C_CNF_HORA_INGRESO_CESION VARCHAR2(8) := '01:09:00'  -- Hora fija del ingreso en cesion (RN-NEW-80).
- C_CNF_HORA_NOVEDAD_CESION VARCHAR2(8) := '05:01:00'  -- Hora de la novedad de cesion (RN-NEW-82).
- C_CNF_HORA_RETROACTIVIDAD VARCHAR2(8) := '02:01:00'  -- Hora de la retroactividad (RN-NEW-82).
- C_CNF_TIPO_NVD_CUOTA VARCHAR2(2) := '11'  -- Tipo de novedad de cuota (RN-028, RN-NEW-85).
- C_CNF_TIPO_NVD_RETRO VARCHAR2(2) := '12'  -- Tipo de novedad de retroactividad (RN-NEW-82).
- C_NOV_INGRESO VARCHAR2(2) := '01'  -- Novedad ingreso.
- C_NOV_RETIRO VARCHAR2(2) := '02'  -- Novedad retiro.
- C_NOV_MODIFICACION VARCHAR2(2) := '03'  -- Novedad modificacion de datos.
- C_NOV_AUMENTO VARCHAR2(2) := '04'  -- Novedad aumento.
- C_NOV_REINGRESO VARCHAR2(2) := '05'  -- Novedad reingreso.
- C_NOV_CESION VARCHAR2(2) := '06'  -- Novedad cesion.
- C_NOV_CAMBIO_INMUEBLE VARCHAR2(2) := '07'  -- Novedad cambio de inmueble.
- C_NOV_DEVOLUCION VARCHAR2(2) := '09'  -- Novedad devolucion de primas.
- C_NOV_DEVOLUCION_POLIZA VARCHAR2(2) := '10'  -- Novedad devolucion por poliza.
- C_NOV_RETIRO_CUOTA VARCHAR2(2) := '15'  -- Novedad retiro de cuota.
- C_NOV_DIRECCION VARCHAR2(2) := '17'  -- Novedad ingreso de direccion de riesgo.

## Códigos de resultado (PLS_INTEGER)

- C_OK := 0  -- OK, HTTP 200: Operacion exitosa.
- C_ERR_SOLICITUD_NULA := 1001  -- VALIDACION, HTTP 400: Digite el numero de la solicitud.
- C_ERR_NOVEDAD_NULA := 1002  -- VALIDACION, HTTP 400: Ingrese la novedad que desea realizar.
- C_ERR_NOVEDAD_DESCONOCIDA := 1003  -- VALIDACION, HTTP 400: No ha escogido el tipo de novedad que desea realizar.
- C_ERR_MODULO_NO_PERMITIDO := 1004  -- VALIDACION, HTTP 422: Operacion no permitida desde el modulo indicado.
- C_ERR_ENTRADA_INVALIDA := 1005  -- VALIDACION, HTTP 400: Campo de entrada obligatorio ausente o con tipo o rango invalido.
- C_ERR_FECHA_NOVEDAD_NULA := 1010  -- VALIDACION, HTTP 400: Ingrese la fecha de la novedad.
- C_ERR_FECHA_MENOR_INGRESO_CANON := 1011  -- VALIDACION, HTTP 400: La fecha de la novedad no puede ser menor a la del canon.
- C_ERR_FECHA_MENOR_ANCLA_CANON := 1012  -- VALIDACION, HTTP 400: La fecha de la novedad no debe ser menor a la del canon (ancla o periodo).
- C_ERR_DIA_FECHA_NOVEDAD := 1013  -- VALIDACION, HTTP 400: El dia de la fecha de la novedad debe ser 01.
- C_ERR_ANIO_FECHA_MENOR := 1014  -- VALIDACION, HTTP 400: La fecha de la novedad es menor a la permitida para el periodo.
- C_ERR_PERIODO_FECHA_MAYOR := 1015  -- VALIDACION, HTTP 400: La fecha de la novedad es mayor a la permitida para el periodo.
- C_ERR_FECHA_MENOR_12_MESES := 1016  -- VALIDACION, HTTP 400: La fecha de la novedad no puede ser menor a doce meses (incluye amparo y concepto).
- C_ERR_FECHA_DIFERENTE_PERIODO := 1017  -- VALIDACION, HTTP 400: La fecha de novedad de la cuota no puede ser diferente al primer dia del periodo.
- C_ERR_FECHAS_DIFERENTES := 1018  -- VALIDACION, HTTP 400: Las fechas de las novedades no pueden ser diferentes.
- C_ERR_ESTRATO_INVALIDO := 1019  -- VALIDACION, HTTP 400: El codigo del estrato no esta dentro de los valores definidos.
- C_ERR_AREA_INVALIDA := 1020  -- VALIDACION, HTTP 400: El area debe estar entre 1 y 400 m2.
- C_ERR_DIRECCION_ESTANDAR := 1021  -- VALIDACION, HTTP 400: La direccion no pudo estandarizarse (mensaje de PRC_VALIDAR_DIRECCION en el complemento).
- C_ERR_CIUDAD_SIN_COBERTURA := 1022  -- VALIDACION, HTTP 422: Inmueble ubicado fuera de las zonas de cobertura.
- C_ERR_CIUDAD_NO_ENCONTRADA := 1023  -- VALIDACION, HTTP 400: No se encontro la ciudad asociada a la direccion.
- C_ERR_VALOR_CERO := 1024  -- VALIDACION, HTTP 400: El valor asegurado no puede ser cero.
- C_ERR_AUMENTO_A_CERO := 1025  -- VALIDACION, HTTP 400: No puede hacer aumento bajando el valor asegurado a 0.
- C_ERR_VALOR_NO_MODIFICABLE := 1026  -- VALIDACION, HTTP 422: El amparo no permite modificar el valor asegurado.
- C_ERR_METRAJE_REQUERIDO := 1027  -- VALIDACION, HTTP 400: El ingreso de este amparo debe contener un metraje.
- C_ERR_TIPO_INMUEBLE_DESTINO := 1028  -- VALIDACION, HTTP 422: El tipo de inmueble no pertenece al destino del inmueble.
- C_ERR_DIRECCION_NUEVA_NULA := 1029  -- VALIDACION, HTTP 400: Debe digitar la direccion del nuevo inmueble.
- C_ERR_DIRECCION_RIESGO_NULA := 1030  -- VALIDACION, HTTP 400: Debe digitar la direccion y la ciudad del riesgo.
- C_ERR_DIRECCION_RIESGO_REQUERIDA := 1031  -- VALIDACION, HTTP 422: Debe hacer el ingreso de la direccion de riesgo.
- C_ERR_POLIZA_DESTINO_NULA := 1032  -- VALIDACION, HTTP 400: Debe digitar la poliza a la cual se desea pasar el inmueble.
- C_ERR_POLIZA_DESTINO_IGUAL := 1033  -- VALIDACION, HTTP 422: No puede realizar la cesion a la misma poliza.
- C_ERR_POLIZA_DEVOLUCION_NULA := 1034  -- VALIDACION, HTTP 400: Por favor ingrese la poliza.
- C_ERR_VALOR_DEVOLUCION_NULO := 1035  -- VALIDACION, HTTP 400: Debe digitar el valor de la devolucion.
- C_ERR_RAZON_DEVOLUCION_NULA := 1036  -- VALIDACION, HTTP 400: No ha incluido la razon de la devolucion de la prima.
- C_ERR_DEVOLUCION_MENOR_PESO := 1037  -- VALIDACION, HTTP 422: La devolucion es menor a 1 peso.
- C_ERR_DEVOLUCION_SUPERA_PRIMA := 1038  -- VALIDACION, HTTP 422: La devolucion supera el valor de la prima.
- C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA := 1039  -- VALIDACION, HTTP 422: La devolucion supera el valor permitido y no fue confirmada.
- C_ERR_AMPARO_TASA_NULO := 1040  -- VALIDACION, HTTP 400: El codigo del amparo o la tasa es nulo.
- C_ERR_SOLICITUD_NO_EXISTE := 1101  -- NO_ENCONTRADO, HTTP 404: La solicitud digitada no existe.
- C_ERR_POLIZA_NO_ENCONTRADA := 1102  -- NO_ENCONTRADO, HTTP 404: La poliza de la solicitud no se encuentra o pertenece a otra sucursal.
- C_ERR_POLIZA_DESTINO_NO_EXISTE := 1103  -- NO_ENCONTRADO, HTTP 404: La poliza digitada no existe.
- C_ERR_CONCEPTO_NO_EXISTE := 1104  -- NO_ENCONTRADO, HTTP 404: El concepto ingresado no se encuentra creado.
- C_ERR_POLIZA_DEVOLUCION_NO_EXISTE := 1105  -- NO_ENCONTRADO, HTTP 404: La poliza de la devolucion no existe para la sucursal y compania.
- C_ERR_RETIRO_NO_REGISTRADO := 1106  -- NO_ENCONTRADO, HTTP 404: El retiro de la solicitud en la poliza actual no esta registrado.
- C_ERR_SINIESTRO_NO_ENCONTRADO := 1107  -- NO_ENCONTRADO, HTTP 404: No se encontro el siniestro asociado a la solicitud.
- C_ERR_RIESGO_NO_ASEGURADO_AMPARO := 1108  -- NO_ENCONTRADO, HTTP 404: El riesgo no esta asegurado por este amparo.
- C_ERR_CODIGO_RECHAZO_NO_EXISTE := 1109  -- NO_ENCONTRADO, HTTP 404: El codigo de rechazo arrojado no existe.
- C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA := 1110  -- NO_ENCONTRADO, HTTP 404: No se encuentra la fecha de ingreso de la solicitud al riesgo.
- C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA := 1111  -- NO_ENCONTRADO, HTTP 404: No se encontro fecha de ingreso del amparo.
- C_ERR_CERTIFICADO_NO_ENCONTRADO := 1112  -- NO_ENCONTRADO, HTTP 404: No se pudo encontrar el certificado de la poliza.
- C_ERR_IVA_NO_ENCONTRADO := 1113  -- NO_ENCONTRADO, HTTP 404: Error en la busqueda del IVA.
- C_ERR_TASA_AMPARO_NO_ENCONTRADA := 1114  -- NO_ENCONTRADO, HTTP 404: Error en la tasa del amparo.
- C_ERR_LIMITE_PAGOS_NO_EXISTE := 1115  -- NO_ENCONTRADO, HTTP 404: No existe limite de pagos para la solicitud y fecha de mora.
- C_ERR_NUMERACION_EXTRACTOS := 1116  -- NO_ENCONTRADO, HTTP 404: No existe numeracion para los extractos.
- C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA := 1117  -- NO_ENCONTRADO, HTTP 404: No se encontro el parametro de ciudad principal.
- C_ERR_AMPARO_NO_EXISTE := 1118  -- NO_ENCONTRADO, HTTP 404: El amparo indicado no existe.
- C_ERR_CONVENIO_AUMENTO_INTEGRAL := 1201  -- CONFLICTO, HTTP 409: Solicitud ingreso por convenio, no puede aumentar el amparo integral.
- C_ERR_POLIZA_NIT_BLOQUEADO := 1202  -- CONFLICTO, HTTP 409: La poliza no admite novedades.
- C_ERR_POLIZA_INDIVIDUAL := 1203  -- CONFLICTO, HTTP 409: La poliza es individual, no puede grabar la novedad.
- C_ERR_POLIZA_GARANTIA_820 := 1204  -- CONFLICTO, HTTP 409: La poliza es de Garantia 820, no puede grabar la novedad.
- C_ERR_POLIZA_NO_VIGENTE := 1205  -- CONFLICTO, HTTP 409: La poliza no esta vigente, solo se permite la cesion.
- C_ERR_AMPARO_SIN_NOVEDADES := 1206  -- CONFLICTO, HTTP 409: Opcion no habilitada para el amparo. Contactar a Gerencia Tecnica.
- C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO := 1207  -- CONFLICTO, HTTP 409: Este tipo de novedad no esta permitido para el amparo.
- C_ERR_REINGRESO_MISMO_PERIODO := 1208  -- CONFLICTO, HTTP 409: Ingresa de nuevo una solicitud ya retirada en el mismo periodo.
- C_ERR_REINGRESO_NO_CONFIRMADO := 1209  -- CONFLICTO, HTTP 409: Solicitud retirada en otro periodo sin confirmacion.
- C_ERR_AMPARO_YA_ASEGURADO := 1210  -- CONFLICTO, HTTP 409: La solicitud ya esta asegurada por el amparo.
- C_ERR_CUOTA_YA_ASEGURADA := 1211  -- CONFLICTO, HTTP 409: La cuota de administracion ya esta asegurada.
- C_ERR_INGRESO_FUERA_VENTANA := 1212  -- CONFLICTO, HTTP 409: No se puede ingresar este amparo.
- C_ERR_SINIESTRADA_NO_CONFIRMADA := 1213  -- CONFLICTO, HTTP 409: La solicitud se encuentra siniestrada.
- C_ERR_AMPARO_DANOS_FALTANTES := 1214  -- CONFLICTO, HTTP 409: Debe retirar primero el amparo de danos y faltantes.
- C_ERR_SINIESTRO_OBJETADO := 1215  -- CONFLICTO, HTTP 409: Siniestro objetado o suspendido, no se pueden hacer aumentos.
- C_ERR_CAMBIO_SOLO_BASICO := 1216  -- CONFLICTO, HTTP 409: El cambio de inmueble solo aplica al amparo basico.
- C_ERR_POLIZA_DESTINO_NO_VIGENTE := 1217  -- CONFLICTO, HTTP 409: La poliza destino de la cesion no esta vigente.
- C_ERR_CESION_ANTES_EXPEDICION := 1218  -- CONFLICTO, HTTP 409: No se puede ceder con anterioridad al mes de expedicion de la poliza nueva o del periodo.
- C_ERR_CESION_SOLO_BASICO := 1219  -- CONFLICTO, HTTP 409: La cesion solo aplica al amparo basico.
- C_ERR_SOLICITUD_VIGENTE_CESION := 1220  -- CONFLICTO, HTTP 409: La solicitud sigue vigente, no se puede ceder.
- C_ERR_CP_NO_RETIRADA := 1221  -- CONFLICTO, HTTP 409: El amparo de clausula penal no esta retirado.
- C_ERR_TASA_RIESGO_CERO := 1222  -- CONFLICTO, HTTP 409: La tasa del riesgo es cero, no puede devolver.
- C_ERR_DIRECCION_RIESGO_EXISTE := 1223  -- CONFLICTO, HTTP 409: La direccion de riesgo ya existe; use modificacion de datos.
- C_ERR_HOGAR_SIN_ASISTENCIA := 1224  -- CONFLICTO, HTTP 409: Riesgo con amparo de hogar y ciudad sin convenio de asistencia.
- C_ERR_SOLICITUD_NO_ASEGURADA := 1225  -- CONFLICTO, HTTP 409: La solicitud no se encuentra asegurada.
- C_ERR_CANON_SINIESTRADA := 1226  -- CONFLICTO, HTTP 409: Solicitud siniestrada, el canon no puede ser mayor al actual.
- C_ERR_CANON_REESTUDIO := 1227  -- CONFLICTO, HTTP 409: El canon solo puede aumentar un 40% sin reestudio.
- C_ERR_CP_MAS_DE_UN_ANIO := 1228  -- CONFLICTO, HTTP 409: Amparo 13 ingresado hace mas de un ano, sin devolucion.
- C_ERR_CP_CON_SINIESTRO := 1229  -- CONFLICTO, HTTP 409: La solicitud presenta siniestro, sin devolucion.
- C_ERR_REINGRESO_NO_ASEGURADA := 1230  -- CONFLICTO, HTTP 409: La solicitud no estuvo asegurada por este amparo.
- C_ERR_REINGRESO_MAS_DE_UN_ANIO := 1231  -- CONFLICTO, HTTP 409: El reingreso no puede ser despues de mas de un ano del retiro.
- C_ERR_REINGRESO_RETIRO_AUTOMATICO := 1232  -- CONFLICTO, HTTP 409: Retirada automaticamente por limite de cobertura, sin reingreso.
- C_ERR_CLIENTE_RESTRINGIDO := 1233  -- CONFLICTO, HTTP 409: Cliente restringido (mensaje de CLIENTE_RESTRINGIDO en el complemento).
- C_ERR_CESION_SIN_ASISTENCIA := 1234  -- CONFLICTO, HTTP 409: Debe retirar el amparo de asistencia: la poliza destino no tiene convenio.
- C_ERR_CERTIFICADO_PERIODO_ANTERIOR := 1235  -- CONFLICTO, HTTP 409: El certificado de la poliza es de un periodo atras.
- C_ERR_DOS_POLIZAS := 1236  -- CONFLICTO, HTTP 409: La solicitud esta asegurada con dos polizas diferentes.
- C_ERR_REGISTROS_DUPLICADOS := 1237  -- CONFLICTO, HTTP 409: Existe mas de un registro donde se esperaba uno.
- C_ERR_AUMENTO_INDEMNIZACION := 1238  -- CONFLICTO, HTTP 409: El usuario no tiene permiso para aumentos desde indemnizaciones.
- C_ERR_RECHAZO_VALIDACION := 1401  -- VALIDACION, HTTP 422: Rechazo de la validacion manual (descripcion del rechazo en el complemento).
- C_ERR_RECHAZO_NO_CONFIRMADO := 1402  -- VALIDACION, HTTP 422: Rechazo no bloqueante sin confirmacion para continuar.
- C_ERR_TRANSACCION_ABORTADA := 1403  -- VALIDACION, HTTP 422: La rutina de base de datos rechazo la novedad y ya hizo ROLLBACK de la sesion (DA-20.3). No se debe seguir escribiendo.
- C_ERR_RUTINA_RECHAZA := 1404  -- VALIDACION, HTTP 422: Una rutina de base de datos devolvio un mensaje de rechazo (en el complemento).
- C_NTF_CONVENIO := 1301  -- NOTIFICACION, HTTP 200: Solicitud ingreso por convenio.
- C_NTF_CESION_SIN_TASAS_CONVENIO := 1302  -- NOTIFICACION, HTTP 200: La cesion a una nueva poliza no tomara las tasas del convenio.
- C_NTF_AMPARO_NO_ASEGURADO := 1303  -- NOTIFICACION, HTTP 200: El amparo no se encuentra asegurado.
- C_NTF_SIN_FECHA_INGRESO := 1304  -- NOTIFICACION, HTTP 200: No se encontro fecha de ingreso del canon.
- C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO := 1305  -- NOTIFICACION, HTTP 200: No se encontro el nombre de la poliza de la solicitud.
- C_NTF_ACTUALIZA_SINIESTROS := 1306  -- NOTIFICACION, HTTP 200: Solicitud siniestrada: se actualizaran los siniestros con la poliza destino.
- C_NTF_AUMENTO_SIN_CAMBIOS := 1307  -- NOTIFICACION, HTTP 200: No se realiza el aumento porque no hubo cambios en los valores.
- C_NTF_RECHAZO_REGISTRADO := 1308  -- NOTIFICACION, HTTP 200: La novedad fue rechazada y el rechazo quedo registrado.
- C_NTF_AUMENTO_HOGAR := 1309  -- NOTIFICACION, HTTP 200: Por aumento del canon se efectua aumento en el amparo de hogar.
- C_NTF_SUSPENDIDO_OTRA_CAUSAL := 1310  -- NOTIFICACION, HTTP 200: Siniestro suspendido por otra causal; no se activaran los pagos.
- C_NTF_SUSPENSION_ADVERTENCIA := 1311  -- NOTIFICACION, HTTP 200: SUSPENSION_PAGOS_RETIRO devolvio una advertencia (mensaje ' Ad'); el retiro se mantiene.
- C_NTF_SOLICITUD_SINIESTRADA := 1312  -- NOTIFICACION, HTTP 200: La solicitud se encuentra siniestrada.
- C_NTF_MENSAJE_RESTRINGIDO := 1313  -- NOTIFICACION, HTTP 200: La rutina devolvio un mensaje 'restringido' informativo.
- C_ERR_RUTINA_NO_DISPONIBLE := 2001  -- DEPENDENCIA, HTTP 503: Rutina o conexion de base de datos no disponible (-3114, -3113, -4068, -6508).
- C_ERR_VALOR_PRIMA_NO_DISPONIBLE := 2002  -- DEPENDENCIA, HTTP 503: No se pudo calcular el valor con PKG_INTERFACE_TRONADOR.
- C_ERR_CONSULTA := 3001  -- INTERNO, HTTP 500: Error al consultar datos (detalle en el log).
- C_ERR_PERSISTENCIA := 3002  -- INTERNO, HTTP 500: Error al insertar, actualizar o borrar (detalle en el log).
- C_ERR_REGISTRAR_RECHAZO := 3003  -- INTERNO, HTTP 500: No se pudo registrar el rechazo de la novedad.
- C_ERR_CREAR_CERTIFICADO := 3004  -- INTERNO, HTTP 500: Error al insertar el certificado de la poliza.
- C_ERR_BORRAR_VIGENTES := 3005  -- INTERNO, HTTP 500: Error en el borrado de los amparos vigentes.
- C_ERR_GRABAR_NOVEDAD := 3006  -- INTERNO, HTTP 500: Error grabando la novedad.
- C_ERR_CREAR_DATOS_CONTRATO := 3007  -- INTERNO, HTTP 500: Error insertando los datos del contrato.
- C_ERR_AMPARO_HOGAR := 3008  -- INTERNO, HTTP 500: Error en la consulta del amparo de hogar (varios amparos con tarificacion externa).
- C_ERR_INESPERADO := 9999  -- INTERNO, HTTP 500: Error inesperado (detalle solo en el log).

## Operaciones públicas (firmas)

- PRC_CONSULTAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_SOLICITUD OUT T_SOLICITUD_INFO, P_RESULTADO OUT T_RESULTADO): Consulta de la solicitud (DESPLEGAR_DATOS). No escribe ni hace COMMIT. Nunca propaga excepciones.
- PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA IN T_ENTRADA, P_VALORES OUT T_LISTA_VALORES, P_RESULTADO OUT T_RESULTADO): Valores de un amparo (bloque RAV). No escribe.
- PRC_INGRESAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Ingreso al seguro (novedad 01). COMMIT con P_CONFIRMAR, ROLLBACK ante error.
- PRC_RETIRAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Retiro del seguro o de un amparo adicional (novedad 02).
- PRC_MODIFICAR_DATOS(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Modificacion de datos del inmueble (novedad 03).
- PRC_AUMENTAR_VALOR(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Aumento de valor asegurado (novedad 04).
- PRC_REINGRESAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Reingreso al seguro (novedad 05). Operacion con COMMIT interno de PRC_REINGRESO_SEGURO: P_CONFIRMAR se ignora y el resultado indica que quedo confirmada (DA-20).
- PRC_CEDER_CONTRATO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Cesion de contrato a otra poliza (novedad 06).
- PRC_CAMBIAR_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Cambio de inmueble (novedad 07).
- PRC_DEVOLVER_PRIMAS(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Devolucion de primas de un amparo (novedad 09).
- PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Devolucion de primas por poliza (novedad 10).
- PRC_RETIRAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Retiro de la cuota de administracion (novedad 15).
- PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Ingreso de la direccion de riesgo (novedad 17).
- PRC_RELIQUIDAR_TASA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Reliquidacion con nueva tasa. Operacion con COMMIT o ROLLBACK interno de ACTUALIZAR_TASA: P_CONFIRMAR se ignora (DA-20).

## Transacción
La validacion (secciones 2 a 4 y las funciones PRC_VALIDAR_* de las orquestaciones) corre completa sin escribir y termina en el primer error. La persistencia (seccion 5) empieza solo con resultado OK y ninguna rutina privada hace COMMIT. Las operaciones de escritura reciben P_CONFIRMAR (defecto TRUE): PRC_FINALIZAR_TRANSACCION hace COMMIT si el resultado no es error y ROLLBACK si lo es; con FALSE no hace ni COMMIT ni ROLLBACK y el llamador decide. Las consultas no escriben. Excepciones: PRC_REINGRESAR_SEGURO y PRC_RELIQUIDAR_TASA ignoran P_CONFIRMAR porque PRC_REINGRESO_SEGURO (COMMIT al final sin mensaje) y ACTUALIZAR_TASA (COMMIT o ROLLBACK) confirman por su cuenta; en el reingreso la novedad 05 se graba antes de esa llamada para quedar en la misma confirmacion, y el resultado indica que la operacion quedo confirmada. Una respuesta de error de PRC_NOVEDADES, PRC_DEV_PRIMAS o PRC_DEV_PRIMAS_POLIZA es C_ERR_TRANSACCION_ABORTADA: esas rutinas ya hicieron ROLLBACK de la sesion incluso con P_CONFIRMAR = FALSE y el llamador no debe seguir escribiendo. Los avisos (C_NTF_*) no detienen la operacion; si hay avisos el resultado exitoso lleva el codigo del ultimo aviso, categoria NOTIFICACION y estado OK.
