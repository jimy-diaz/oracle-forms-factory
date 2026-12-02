# Brief de la sección 4: ADMSISA.PKG_NVDDES_AMPRS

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

### PRC_VALIDAR_VENTANA_INGRESO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ingreso: fecha desde SYSDATE menos 12 meses y amparo distinto de '02' y '03'; concepto '02' con nuevo valor 0 se omite (no genera novedad).
- Reglas: RN-NEW-36, RN-NEW-37
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_REINGRESO_RETIRADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ingreso con retiro previo: misma poliza y periodo (fechas) rechaza; otro periodo exige P_CONFIRMA_REINGRESO_RETIRADA = 'S'.
- Reglas: RN-NEW-25
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_AMPARO_YA_ASEGURADO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ingreso con concepto distinto de '02': si RSGOS_VGNTES_AMPRO ya tiene el amparo para la solicitud rechaza.
- Reglas: RN-015
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_VALIDAR_CUOTA_ASEGURADA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con seguro, amparo '01', concepto '02' y cuota asegurada rechaza.
- Reglas: RN-007
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_SINIESTRO_INDEMNIZACION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Modulo '3': ultimo siniestro (MAX SNA_NMRO_SNSTRO) obligatorio; pago '02' o '03' con siniestro distinto de '03' rechaza aumentos. No ejecuta PR_CORREGIR_LIQUIDACION (se mueve a persistencia, D-30).
- Reglas: RN-013
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Segun la novedad aplica estrato, area, ciudad y estandarizacion de direccion a los datos enviados (variante SES en ingreso con novedad 01, DRC en cambio de inmueble, DRC2 en modificacion, DIR en direccion de riesgo).
- Reglas: -
- Llama a: PRC_VALIDAR_ESTRATO, PRC_VALIDAR_AREA, PRC_VALIDAR_CIUDAD, PRC_ESTANDARIZAR_DIRECCION

### PRC_DECIDIR_RECHAZO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Decide con el rechazo cargado: tipo 'E' rechaza con la descripcion; otro tipo continua solo con P_CONFIRMA_CONTINUAR = 'S' (amparo 13 con 108 o 109 exige tambien P_CONFIRMA_CONTINUAR_2; retiro del basico solo pregunta con tipo de amparo 'B'); con P_RECHAZAR_NOVEDAD = 'S' marca registrar rechazo.
- Reglas: RN-NEW-39, RN-NEW-65, RN-NEW-54, RN-NEW-69, RN-NEW-70
- Llama a: PRC_SET_ERROR, FUN_PREFIJO_RECHAZO

### PRC_VALIDAR_MANUAL_INGRESO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ingreso: PRC_VALIDA_MANUAL una sola vez (primer concepto) y decision sobre el rechazo.
- Reglas: RN-NEW-38, RN-NEW-39
- Llama a: PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO

### PRC_VALIDAR_MANUAL_AUMENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Aumento: por cada concepto PRC_VALIDA_MANUAL con novedad 04 (fecha menor al ingreso fuerza rechazo 5) y decision; tipo 'E' rechaza con 'No se puede realizar el Aumento de Valor Asegurado.'.
- Reglas: RN-NEW-65
- Llama a: PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO

### PRC_VALIDAR_ANEXO_HOGAR_CAMBIO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de inmueble con anexo de hogar (RSGOS_VGNTES_AMPRO + AMPROS_PRDCTO tarificacion externa): PRC_VALIDA_MANUAL con concepto '26'; el rechazo devuelto se ignora.
- Reglas: RN-026-CI
- Llama a: PRC_EJECUTAR_VALIDACION_MANUAL, PRC_TRATAR_EXCEPCION

### PRC_VALIDAR_MANUAL_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de inmueble: por concepto PRC_VALIDA_MANUAL con novedad 07 y decision (mensaje 'No se puede realizar el cambio de inmueble.').
- Reglas: RN-NEW-69
- Llama a: PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO

### PRC_VALIDAR_MANUAL_ADICIONALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de inmueble: amparos adicionales del ramo (APR_TPO_AMPRO = 'A', sin tarificacion externa) con PRC_VALIDA_MANUAL de retiro y decision.
- Reglas: RN-NEW-70
- Llama a: PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO, PRC_TRATAR_EXCEPCION

### PRC_VALIDAR_MANUAL_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Retiro del basico: PRC_VALIDA_MANUAL una vez (primer amparo del ramo en orden descendente, primer concepto vigente) y decision.
- Reglas: RN-NEW-54
- Llama a: PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO, PRC_TRATAR_EXCEPCION

### PRC_VALIDAR_MANUAL_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Retiro de cuota: PRC_VALIDA_MANUAL sobre el concepto '02' vigente y decision (mensaje 'No se puede realizar el retiro al seguro.').
- Reglas: RN-NEW-60
- Llama a: PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO, PRC_TRATAR_EXCEPCION

### PRC_VALIDAR_ADICIONALES_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cesion: por cada adicional vigente (tipo 'A', estado 'V') exige fecha de ingreso original (REN_TPO_NVDAD '01'); en el hogar con solicitud siniestrada lo omite y si no valida con PRC_VALIDA_MANUAL (rechazo 73 se ignora).
- Reglas: RN-NEW-84
- Llama a: PRC_SET_ERROR, PRC_EJECUTAR_VALIDACION_MANUAL, PRC_TRATAR_EXCEPCION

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

- D-10: RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONTINUAR_2 y P_RECHAZAR_NOVEDAD. PROPUESTA ACEPTADA: Confirmar con el equipo de la API que estos tres campos reemplazan las alertas, y que P_RECHAZAR_NOVEDAD = 'S' registra el rechazo y devuelve la notificacion C_NTF_RECHAZO_REGISTRADO sin ejecutar la novedad.
- D-11: RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 con NOVEDAD_AUMENTO en cambio de inmueble. PROPUESTA ACEPTADA: Auditar con la novedad real de la operacion (01, 04, 07). Es un cambio de una constante si el equipo prefiere conservar el comportamiento de la forma.
- D-12: RN-NEW-69: en cambio de inmueble la forma ejecuta PRC_NOVEDADES con novedad de aumento (04), no con la de cambio (07). PROPUESTA ACEPTADA: Replicar (novedad 04 hacia PRC_NOVEDADES) porque el efecto depende de esa rutina; la novedad grabada en PD_NOVEDADES_SEGURO sigue siendo 07.
- D-15: RN-NEW-60: el retiro de cuota se ejecuta como aumento a 0 (GLOBAL.NOVEDAD_RETIRO := '04'); el aviso de siniestro usa AMPARO sin asignar. PROPUESTA ACEPTADA: Replicar novedad '04' hacia PRC_NOVEDADES y usar el amparo '01' en el aviso.
- D-22: RN-013 ejecuta PR_CORREGIR_LIQUIDACION antes de buscar el siniestro; es una escritura dentro de la validacion. PROPUESTA ACEPTADA: Buscar y validar el siniestro sin escribir y ejecutar PR_CORREGIR_LIQUIDACION en la persistencia (PRC_AJUSTAR_SINIESTRO). Confirmar que la correccion no cambia el resultado de la busqueda.

## Reglas a implementar

### RN-007 (directa, precondicion, F3)
- Descripción: PRC_VALIDA_FECHA (Mantis 55289): si la solicitud ya tiene seguro (TIENE_SEGURO = 'S'), amparo '01' y se está ingresando concepto '02' con TIENE_CUOTA = 'S', se bloquea con error que levanta. El bucle solo avanza por registros de concepto '02' del amparo '01'.
- Regla: :TIENE_SEGURO = 'S' AND :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '02' AND :TIENE_CUOTA = 'S'
- Mensaje: La cuota de Admon esta asegurada en la Solicitud. Por favor verifique  
- Tablas: -
- Origen: PRC_VALIDA_FECHA (fmt:L13693-L13718; doc:L628-L700)
- Nota del clasificador: Cuota de administración ya asegurada (Mantis 55289).

### RN-013 (directa, estado, F6)
- Descripción: En módulo '3' (Indemnización) tras PR_CORREGIR_LIQUIDACION busca el último siniestro (MAX(SNA_NMRO_SNSTRO), SNA_ESTDO_PGO, SNA_ESTDO_SNSTRO de AVSOS_SNSTROS). Sin siniestro: error que levanta. Si el estado de pago es '02' o '03' y el estado del siniestro no es '03' (objetado o suspendido) se rechaza el aumento con error que levanta.
- Regla: :PARAMETER.P_CODIGO_MODULO = '3' AND ESTADO IN ('02','03') AND ESTADO_SINIESTRO != '03'
- Mensaje: El siniestro se encuentra objetado o suspendido por lo tanto no se pueden realizar aumentos | No encontro el siniestro asociado a la solicitud
- Tablas: AVSOS_SNSTROS
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: Módulo '3': siniestro objetado o suspendido bloquea aumentos.

### RN-015 (directa, precondicion, F3)
- Descripción: VALIDAR_SEGURO consulta RSGOS_VGNTES_AMPRO por solicitud y amparo; si ya existe muestra error que levanta (solicitud ya asegurada por ese amparo). En el código solo se invoca desde INGRESO_SEGURO (si el concepto no es '02'), no desde el reingreso: valida lo contrario de lo que indica el catálogo ('debe estar retirado').
- Regla: SELECT RVA_NMRO_ITEM FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_ITEM = SOLICITUD AND RVA_CDGO_AMPRO = CONCEPTO -> encontrado
- Mensaje: LA SOLICITUD SE ENCUENTRA ASEGURADA POR EL AMPÁRO : '||CONCEPTO ||'  VERIFIQUE LA NOVEDAD
- Tablas: RSGOS_VGNTES_AMPRO
- Origen: VALIDAR_SEGURO (fmt:L11934-L11952; doc:L764-L789)
- Nota del clasificador: H: valida que ya esté asegurado solo en el ingreso, no en el reingreso como decía el catálogo.

### RN-026-CI (directa, integracion, F9)
- Descripción: Si el riesgo tiene anexo de hogar (amparo con APR_TRFCION_EXTRNA = 'S' en RSGOS_VGNTES_AMPRO) el cambio de inmueble ejecuta PRC_VALIDA_MANUAL con concepto '26' y luego retira SIEMPRE el anexo de hogar con PRC_NOVEDADES de retiro por cada concepto vigente (GGM 26/08/2016: según optimización siempre debe retirarse). No consulta FUN_SERVICIO_ASISTENCIA como indica el catálogo; el rechazo devuelto se ignora. Los mensajes de PRC_NOVEDADES con 'restringido' son informativos.
- Regla: SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A WHERE R.RVA_NMRO_ITEM = :SOLICITUD AND A.APR_TRFCION_EXTRNA = 'S' -> PRC_NOVEDADES(..., V_AMPARO_HOGAR, CONCEPTO, VALOR, CERTIFICADO, 0, :GLOBAL.NOVEDAD_RETIRO, ...)
- Mensaje: Error consultando validaciones para el anexo de hogar. | Error consultando anexo de hogar 
- Tablas: RSGOS_VGNTES_AMPRO, AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: Retiro siempre del anexo de hogar (GGM 26/08/2016). No consulta FUN_SERVICIO_ASISTENCIA; el rechazo devuelto se ignora. Confianza media.

### RN-NEW-25 (adaptada, precondicion, F3)
- Descripción: Ingreso (01) solo desde el módulo '2' (Operación). Si existe retiro previo (:REN_FCHA_NVDAD no nulo): en la misma póliza y mismo período (MMYYYY de PERIODO_RETIRO = GLOBAL.PERIODO) se rechaza con error que levanta; en otro caso se pregunta si desea continuar. Con 'Sí' (o sin retiro previo) ejecuta PRC_VALIDA_FECHA e INGRESO_SEGURO.
- Regla: Ingreso solo desde módulo '2'. Si hay retiro previo en la misma póliza y período se rechaza ('Esta ingresando de nuevo una solicitud ya retirada...'); si es otro período se exige el parámetro p_confirma_reingreso_retirada = 'S'; si no, se rechaza.
- Mensaje: El ingreso al seguro debe hacerse desde el módulo de Operación. | Esta ingresando de nuevo una solicitud ya retirada. Borre la novedad de retiro y proceda a ingresarla al seguro | Está intentando ingresar una solicitud ya retirada. Desea Continuar ?
- Tablas: -
- Origen: HACER_COMMIT (fmt:L11121-L11540)
- Nota del clasificador: La pregunta Sí/No pasa a parámetro de confirmación.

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

### RN-NEW-38 (directa, integracion, F3)
- Descripción: Para cada registro RAV llama PKG_OPERACION.PRC_VALIDA_MANUAL('N', NOVEDAD_INGRESO, solicitud, póliza, clase, ramo, amparo, fecha, certificado, concepto, valor nuevo, compañía, sucursal, tipo de amparo, RECHAZO, MENSAJE, módulo, usuario, MENSAJE_INF, V_ASEGURADO, 'N', destino, ciudad, 'S', null, null) solo cuando ENTRO = 0 (primer registro). Cualquier excepción se muestra con MENSAJE (que puede estar nulo).
- Regla: ENTRO = 0 -> PKG_OPERACION.PRC_VALIDA_MANUAL(...); RECHAZO IS NOT NULL
- Mensaje: -
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L1500-L1552)
- Nota del clasificador: Llamada a PKG_OPERACION.PRC_VALIDA_MANUAL solo con ENTRO = 0.

### RN-NEW-39 (adaptada, validacion_campo, F3,F15)
- Descripción: Manejo del rechazo: se consulta RCHZOS_NVDDES (RCN_TPO_CDGO, RCN_DSCRPCION) por código y ramo; si no existe, error que levanta. Tipo 'E': se muestra error (sin levantar) y MENSAJE := 'ERROR'. Otro tipo: para amparo 13 con rechazo '108' o '109' pide doble confirmación (descripción y '¿Esta seguro que desea continuar?'), MENSAJE := 'CP' si acepta o 'ERROR' y sale; otros rechazos del amparo 13 se muestran como error y salen; para los demás amparos pregunta 'Desea Continuar?' y sale con 'NO DESEA CONTINUAR' si responde no.
- Regla: Rechazo devuelto por validación manual: se consulta RCHZOS_NVDDES; si no existe el código, se rechaza ('El código arrojado como error no existe.'). Tipo 'E': rechazo con la descripción. Otro tipo: la operación continúa solo si el parámetro de confirmación viene en 'S' (amparo 13 con rechazos 108 y 109 exige doble confirmación); si no, se rechaza con la descripción.
- Mensaje: El código arrojado como error no existe. Consulte al administrador del sistema. | No se puede realizar el ingreso al seguro. '||DESCRIPCION | ¿Esta seguro que desea continuar? | No se puede realizar el ingreso al seguro. '||DESCRIPCION||' Desea Continuar?
- Tablas: RCHZOS_NVDDES
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L1500-L1552)
- Nota del clasificador: Alertas Sí/No pasan a parámetros de confirmación.

### RN-NEW-54 (directa, integracion, F4)
- Descripción: Retiro del amparo básico ('01'): recorre TODOS los amparos del ramo en orden descendente (AMPAROS_PRDCTO, ORDER BY APR_CDGO_AMPRO DESC) y, por cada concepto vigente (RSGOS_VGNTES_AVLOR), llama PRC_VALIDA_MANUAL (solo con ENTRO = 0) y PRC_NOVEDADES con novedad de retiro y NUEVO_VALOR 0 (la fecha lleva la hora actual). Tras cada amparo ejecuta DEVOLUCION. Rechazo tipo 'E': error sin levantar; para tipo de amparo 'B' pregunta si rechaza la novedad; para los demás se continúa sin preguntar. Un mensaje con 'restringido' es informativo; otro mensaje es error que levanta.
- Regla: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,...); PKG_OPERACION.PRC_NOVEDADES(..., 0, ..., NOVEDAD_RETIRO, ...)
- Mensaje: No se puede realizar el retiro de cuota al seguro. '||DESCRIPCION||' Desea Rechazar la novedad ? | El código arrojado como error no existe. Consulte al administrador del sistema. | Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.
- Tablas: AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR, RCHZOS_NVDDES
- Origen: RETIRO_SEGURO (fmt:L12164-L12738; doc:L701-L719)
- Nota del clasificador: Retiro del amparo básico '01' sobre todos los amparos del ramo en orden descendente.

### RN-NEW-60 (directa, precondicion, F12)
- Descripción: RETIRO_SEGURO_CUOTA solo actúa con amparo '01' (con otro amparo solo navega). Recorre todos los amparos del ramo pero únicamente el concepto '02' (cuota de administración) de RSGOS_VGNTES_AVLOR. Si hay novedad jurídica muestra 'La solicitud se encuentra siniestrada.' como error sin levantar (usa la variable AMPARO aún sin asignar). Fuerza GLOBAL.NOVEDAD_RETIRO := '04' antes de PRC_NOVEDADES (MABO), es decir, el retiro de cuota se ejecuta como aumento a 0; el global se restablece a '02' al final de HACER_COMMIT.
- Regla: :AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :GLOBAL.NOVEDAD_RETIRO, ...)
- Mensaje: La solicitud se encuentra siniestrada. | No se puede realizar el retiro al seguro. '||DESCRIPCION||' Desea Continuar ?
- Tablas: AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR, RCHZOS_NVDDES
- Origen: RETIRO_SEGURO_CUOTA (fmt:L11586-L11929; doc:L922-L928)
- Nota del clasificador: Retiro de cuota (F12). H: fuerza GLOBAL.NOVEDAD_RETIRO = '04'; usa AMPARO sin asignar en el mensaje de siniestro.

### RN-NEW-65 (adaptada, integracion, F6)
- Descripción: Para cada registro RAV llama PKG_OPERACION.PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO. Si FECHA_NVDAD < SES_FCHA_INGRSO fuerza RECHAZO := 5. Con rechazo consulta RCHZOS_NVDDES: tipo 'E' muestra 'No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION (sin levantar) y termina; otro tipo pregunta 'Desea Continuar ?' y luego 'Desea Rechazar la novedad ? ' (Sí: BUSCAR_CERTIFICADO + INSERTA_RECHAZO; No: ejecuta PRC_NOVEDADES). Con certificado nulo: 'Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.'
- Regla: En aumento, por cada concepto se ejecuta PRC_VALIDA_MANUAL; con fecha < SES_FCHA_INGRSO el rechazo es 5. Rechazo tipo 'E': se rechaza con 'No se puede realizar el Aumento de Valor Asegurado. <descripción>'. Otro tipo: continúa solo con parámetro de confirmación 'S'; con p_rechazar_novedad = 'S' se registra el rechazo (INSERTA_RECHAZO); si no, PRC_NOVEDADES.
- Mensaje: No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION | No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION||' Desea Continuar ?' | Desea Rechazar la novedad ? 
- Tablas: RCHZOS_NVDDES
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763; doc:L1500-L1552)
- Nota del clasificador: Alertas Sí/No pasan a parámetros.

### RN-NEW-69 (adaptada, integracion, F9)
- Descripción: Por cada registro RAV (cambio de inmueble) llama PRC_VALIDA_MANUAL con NOVEDAD_CAMBIO (ENTRO = 0). Con rechazo muestra 'No se puede realizar el cambio de inmueble. '||DESCRIPCION y pregunta 'Desea Rechazar la novedad ? '. Si no se rechaza, ejecuta PRC_NOVEDADES con NOVEDAD_AUMENTO (no con NOVEDAD_CAMBIO) cuando RVL_VLOR != NUEVO_VALOR. Registra auditoría con GLOBAL.NOVEDAD_AUMENTO.
- Regla: En cambio de inmueble, por cada concepto se ejecuta PRC_VALIDA_MANUAL con novedad 07. Con rechazo se devuelve 'No se puede realizar el cambio de inmueble. <descripción>' y la operación se rechaza o se registra el rechazo según el parámetro p_rechazar_novedad. Si no se rechaza, PRC_NOVEDADES con novedad de aumento cuando RVL_VLOR != NUEVO_VALOR.
- Mensaje: No se puede realizar el cambio de inmueble. '||DESCRIPCION | Desea Rechazar la novedad ? 
- Tablas: RCHZOS_NVDDES
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: H: usa NOVEDAD_AUMENTO en PRC_NOVEDADES y en la auditoría; pregunta pasa a parámetro; decisión pendiente de la persona.

### RN-NEW-70 (adaptada, integracion, F9)
- Descripción: Tras los valores, retira los amparos adicionales del ramo (APR_TPO_AMPRO = 'A' y NVL(APR_TRFCION_EXTRNA,'N') = 'N'; el hogar queda fuera) con PRC_VALIDA_MANUAL y PRC_NOVEDADES de retiro por cada concepto vigente. Tipo de rechazo 'E' error; otros preguntan 'Desea Continuar ?' y luego rechazo. Actualiza GLOBAL.PERIODO con TRAER_FECHA. Mensajes con 'restringido' son informativos; otros errores levantan.
- Regla: Tras los valores, se retiran los amparos adicionales del ramo (APR_TPO_AMPRO = 'A' y sin tarificación externa) por concepto con PRC_NOVEDADES de retiro. Rechazo tipo 'E': se rechaza; otro tipo: continúa solo con confirmación 'S'.
- Mensaje: No se puede realizar el retiro al seguro. '||DESCRIPCION||' Desea Continuar ?
- Tablas: AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: Pregunta 'Desea Continuar?' pasa a parámetro.

### RN-NEW-84 (directa, integracion, F8)
- Descripción: Ingreso de amparos adicionales vigentes (APR_ESTDO_AMPRO = 'V', tipo 'A') en la nueva póliza con los últimos valores históricos (excepto '02' y '03') y la fecha de ingreso original del amparo (REN_TPO_NVDAD = '01'; si falta: error). Para el anexo con tarificación externa (hogar): la fecha es el primer día del período, no se ingresa si la solicitud está siniestrada y se valida con PRC_VALIDA_MANUAL (rechazo 73 se ignora, Mantis 43578; otro rechazo detiene el amparo); luego se conserva la fecha de ingreso del básico. Cada valor se ingresa con PRC_NOVEDADES y se copian las cuotas con INGRESA_CUOTAS_AMPARO.
- Regla: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND APR_ESTDO_AMPRO = 'V'; TARIFACION = 'S' AND Juridico = 1 -> EXIT; RECHAZO = 73 -> RECHAZO := NULL
- Mensaje: NO se encontro fecha de ingreso del amparo 
- Tablas: AMPROS_PRDCTO, RSGOS_RCBOS_AVLOR, RSGOS_RCBOS_NVDAD
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Ingreso de adicionales vigentes en la nueva póliza; rechazo 73 ignorado (Mantis 43578). Confianza media.

## Código fuente de la forma citado por las reglas

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L13693-L13718 | PRC_VALIDA_FECHA
PROCEDURE PRC_VALIDA_FECHA  IS

BEGIN
	-- MANTIS 55289 GGM 13/06/2017 

  IF :TIENE_SEGURO = 'S' THEN
    GO_BLOCK('RAV'); 
    LOOP
      IF :AMP.APR_CDGO_AMPRO = '01' THEN
     	  IF :RVL_CNCPTO_VLOR = '02' THEN  
     	    IF :TIENE_CUOTA = 'S' THEN
     		    MOSTRAR_MENSAJE('La cuota de Admon esta asegurada en la Solicitud. Por favor verifique  ' ,'E',TRUE);
     	    ELSE
     	   	  EXIT;
     	    END IF;
          NEXT_RECORD;
        ELSE
         EXIT;
       END IF;
      ELSE
     	  EXIT;  	
      END IF;
    END LOOP;
  END IF;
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

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L11934-L11952 | VALIDAR_SEGURO
PROCEDURE VALIDAR_SEGURO (SOLICITUD NUMBER,
                          CONCEPTO VARCHAR2) IS
  SOL 	NUMBER;
  BEGIN
      BEGIN
        SELECT RVA_NMRO_ITEM
          INTO SOL
          FROM RSGOS_VGNTES_AMPRO
         WHERE RVA_NMRO_ITEM = SOLICITUD
           AND RVA_CDGO_AMPRO = CONCEPTO;
      MOSTRAR_MENSAJE ('LA SOLICITUD SE ENCUENTRA ASEGURADA POR EL AMPÁRO : '||CONCEPTO ||'  VERIFIQUE LA NOVEDAD','E',TRUE);
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          NULL;
      END;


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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AJSTES_SNSTROS: AJS_FCHA_AJSTE!, AJS_CDGO_AJSTDOR!, AJS_RAM_CDGO!, AJS_NMRO_SNSTRO!, AJS_VLOR_AJSTE!, AJS_VLOR_HNRRIOS!, AJS_USRIO!, AJS_FCHA_MDFCCION!
- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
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
- RSGOS_RCBOS_AVLOR: RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NVDAD: REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_CNTRTOS: RVC_NMRO_ITEM!, RVC_NMRO_PLZA!, RVC_CLSE_PLZA!, RVC_RAM_CDGO!, RVC_FCHA_INCCION_CNTRTO, RVC_PRDO_INCIAL, RVC_PRDO_PRRGA, RVC_TPO_AMNTO, RVC_MNTO_AMNTO, RVC_LGLZCION_FSCAL_SN, RVC_FRMA_ARRNDTRIOS_SN, RVC_FRMA_ARRNDDOR_SN, RVC_DSTNO_INMBLE, RVC_RNNCIA_RQRMNTOS_SN, RVC_SLDRDAD_SN, RVC_ARRNDTRIOS_CRRCTOS_SN, RVC_TPO_CLSLA, RVC_VLOR_CLSLA, RVC_ESTDO_INFRMCION, RVC_FCHA_ESTDO, RVC_USRIO_ESTDO, RVC_USRIO, RVC_FCHA_MDFCCION, RVC_NBMRO_CLSLA, RVC_CNON_INCIAL, RVC_AGENCIA_SN, RVC_DIRECCION_SN, RVC_CESIONES_SN, RVC_CER_PAGO_IMP_SN, RVC_CTA_ADMON_INICIAL, RVC_PRCNTJE_AMNTO_CTA, RVC_NTFCCION_CSION, RVC_TPO_AMNTO_CTA, RC_FCHA_INCIO_CTA, MARCA_ENVIO_CARTERA, FECHA_ENVIO_CARTERA, OBSERVACION, RVC_FCHA_FINAL_CNTRTO, RVC_CLSULA_PNAL
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SSPNSNES_SNSTROS: SSN_NMRO_SNSTRO!, SSN_RAM_CDGO!, SSN_CDGO_AMPRO!, SSN_CDGO_SSPNSION!, SSN_FCHA_SSPNSION!, SSN_TXTO, SSN_USRIO!, SSN_FCHA_ACTLZCION!, SSN_FCHA_LVNTE_SSPNSION, SSN_CDGO_MDLO
- VLRES_LQDCION: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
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
