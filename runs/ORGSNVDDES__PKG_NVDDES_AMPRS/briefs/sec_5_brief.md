# Brief de la sección 5: ADMSISA.PKG_NVDDES_AMPRS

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

### PRC_OBTENER_NUMERACION_EXTRACTO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Obtiene CER_SEQ.NEXTVAL y la numeracion de CNSCTVOS_EXTRCTOS; sin numeracion rechaza.
- Reglas: RN-NEW-41
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_INSERTAR_CERTIFICADO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Inserta en CRTFCDOS una fila copiada de PLZAS (30 dias, '1', 'I', '00', 100 y 100, primer a ultimo dia del periodo) y actualiza PLZAS.POL_NMRO_CRTFCDO.
- Reglas: RN-NEW-41, RN-NEW-16
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CREAR_CERTIFICADO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Crea el certificado del periodo: numeracion mas insercion.
- Reglas: RN-NEW-41, RN-NEW-16
- Llama a: PRC_OBTENER_NUMERACION_EXTRACTO, PRC_INSERTAR_CERTIFICADO

### PRC_BUSCAR_CERTIFICADO(P_CREAR IN BOOLEAN, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llama ADMSISA.BUSCAR_CERTIFICADO. Si es nulo o 0: con P_CREAR crea el certificado; sin P_CREAR rechaza.
- Reglas: RN-NEW-41, RN-NEW-54, RN-NEW-65
- Llama a: PRC_CREAR_CERTIFICADO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_REGISTRAR_RECHAZO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Registra el rechazo con ADMSISA.INSERTA_RECHAZO(certificado, poliza, clase, ramo, rechazo, 0, '0', solicitud, usuario), creando el certificado si no existe. Solo con fecha desde SYSDATE menos 12 meses. Resultado: notificacion de rechazo registrado.
- Reglas: RN-NEW-40
- Llama a: PRC_BUSCAR_CERTIFICADO, PRC_SET_ERROR, PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION

### PRC_AUDITAR_NOVEDAD(P_CONCEPTO IN T_VALOR_CONCEPTO, P_MOTIVO IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llama ADMSISA.INSERTAR_AUDITORIA('RSGOS_VGNTES_NVDDES', ..., 'RIVN_VLOR_DFRNCIA', valor anterior, nuevo, modulo, usuario, SYSDATE, motivo, mensaje) con el tipo de novedad real de la operacion (propuesta D-11). Motivos 'Pasa el limite permitido' y 'Pasa el porcentaje permitido'.
- Reglas: RN-NEW-43, RN-NEW-68, RN-011, RN-NEW-69
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_LLAMAR_PRC_NOVEDADES(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llama PKG_OPERACION.PRC_NOVEDADES con los parametros preparados en el contexto (novedad, fecha con hora, valor anterior y nuevo, tasa especial, ENTRO) y evalua el mensaje. Una respuesta de error es transaccion abortada: PRC_NOVEDADES ya hizo ROLLBACK de la sesion (DA-20).
- Reglas: RN-NEW-42
- Llama a: PRC_EVALUAR_MENSAJE_NOVEDADES, PRC_TRATAR_EXCEPCION

### PRC_GUARDAR_RASTRO_CUOTA_INGRESO(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Concepto '02': borra NVDDES_CTA tipo '01' de la misma fecha, inserta el rastro (tipo = novedad enviada, puede ser '04'); con DUP_VAL_ON_INDEX actualiza NVC_FCHA_ACTLZCION y NVC_USRIO.
- Reglas: RN-NEW-44
- Llama a: PRC_BUSCAR_CERTIFICADO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ACTUALIZAR_DESTINO_TIPO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si el destino o el tipo enviados difieren de los actuales actualiza SLCTDES_ESTDIOS; si no actualiza fila, rechaza.
- Reglas: RN-NEW-45
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ACTUALIZAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de DIRECCIONES tipo 'R' (DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_EXTNSION) por solicitud.
- Reglas: RN-NEW-92, RN-NEW-46, RN-NEW-48, RN-NEW-49
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT con lista de columnas en DIRECCIONES tipo 'R' con DI_USRIO = P_USUARIO y DI_FCHA_MDFCCION = SYSDATE. DUP_VAL_ON_INDEX lo trata el llamador.
- Reglas: RN-NEW-90, RN-NEW-91, RN-NEW-46, RN-NEW-48
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_UPSERT_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ingreso con amparo '01' u '11': inserta la direccion 'R' si no existe; si existe y cambio la actualiza; ante DUP_VAL_ON_INDEX actualiza solo si cambio.
- Reglas: RN-NEW-46, RN-NEW-48, RN-NEW-49
- Llama a: PRC_INSERTAR_DIRECCION_RIESGO, PRC_ACTUALIZAR_DIRECCION_RIESGO

### PRC_CREAR_DATOS_CONTRATO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Amparo '01' sin fila en DATOS_CONTRATOS: por cada concepto de RSGOS_VGNTES_AVLOR llama PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO con los parametros comerciales. No hace COMMIT (DA-20).
- Reglas: RN-NEW-47, RN-008
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_GUARDAR_IVA_CLAUSULA_PENAL(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Amparo 13 sin mensaje: PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(solicitud, amparo, P_CHK_IVA).
- Reglas: RN-009
- Llama a: PRC_TRATAR_EXCEPCION

### PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Novedades 01 y 05: una fila en PD_NOVEDADES_SEGURO por concepto con NUEVO_VALOR > 0 (SEQ_NVDDES_SEGURO.NEXTVAL, estado 'A').
- Reglas: RN-NEW-50
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_GRABAR_NOVEDAD_CAMBIO_VALOR(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Novedades 02, 04, 06 y 07: fila por concepto con RVL_VLOR distinto de NUEVO_VALOR (poliza actual) y, en 06, 02 y 07, fila adicional con la poliza destino (06) o actual y el valor segun la regla.
- Reglas: RN-NEW-51
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_GRABAR_NOVEDAD_UNICA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Novedades 03, 09, 10, 15 y 17: una fila con concepto '01' y valor 0 (03, 15, 17) o el valor de la devolucion (09, 10). La 15 tambien graba (DA-14).
- Reglas: RN-NEW-52
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_GRABAR_NOVEDAD(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: PRC_GRABA_NOVEDAD reimplementado: despacha segun la novedad del contexto a la grabacion por concepto o a la fila unica.
- Reglas: RN-NEW-50, RN-NEW-51, RN-NEW-52
- Llama a: PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO, PRC_GRABAR_NOVEDAD_CAMBIO_VALOR, PRC_GRABAR_NOVEDAD_UNICA

### PRC_ELIMINAR_VIGENTES_DETALLE(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Borra de la solicitud RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR y RSGOS_VGNTES_NVDDES.
- Reglas: RN-NEW-59
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ELIMINAR_VIGENTES_VALORES(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Borra de la solicitud RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR y RSGOS_VGNTES_AMPRO.
- Reglas: RN-NEW-59
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ELIMINAR_VIGENTES_SOLICITUD(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Borra SLCTDES_VGNTES y RSGOS_VGNTES de la solicitud.
- Reglas: RN-NEW-59
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ELIMINAR_VIGENTES(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: VALIDA_RETIRO: si tras el retiro la solicitud quedo sin amparo basico borra todos los vigentes, hijos primero. Sin COMMIT interno (D-15).
- Reglas: RN-NEW-26, RN-NEW-59
- Llama a: PRC_VERIFICAR_SIN_BASICO, PRC_ELIMINAR_VIGENTES_DETALLE, PRC_ELIMINAR_VIGENTES_VALORES, PRC_ELIMINAR_VIGENTES_SOLICITUD

### PRC_TRASLADAR_DEVOLUCIONES(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: DEVOLUCION: si hay devolucion '09' del periodo en RSGOS_RCBOS_NVDAD copia las filas de RSGOS_VGNTES_NVDDES tipo '09' a NVDDES con el certificado y borra las de RSGOS_RCBOS_NVDAD.
- Reglas: RN-NEW-58
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_PERSISTIR_RETIRO_BASICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Retiro del basico: recorre amparos del ramo en orden descendente y sus conceptos vigentes; PRC_NOVEDADES de retiro con nuevo valor 0 (PRC_VALIDA_MANUAL ya se ejecuto) y traslada devoluciones tras cada amparo.
- Reglas: RN-NEW-54, RN-NEW-58
- Llama a: PRC_BUSCAR_CERTIFICADO, PRC_LLAMAR_PRC_NOVEDADES, PRC_TRASLADAR_DEVOLUCIONES, PRC_TRATAR_EXCEPCION

### PRC_SUSPENDER_PAGOS(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llama SUSPENSION_PAGOS_RETIRO(ramo, solicitud, amparo, mensaje, modulo, usuario). Mensaje que empieza por ' Ad' es advertencia (aviso, el retiro se mantiene); otro mensaje rechaza; sin COMMIT interno.
- Reglas: RN-NEW-57
- Llama a: PRC_AGREGAR_AVISO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CERRAR_RETIRO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cierre del retiro: si no queda fila en RSGOS_VGNTES suspende pagos; graba la novedad 02 en retiro del basico, en retiro parcial de adicional y tambien en retiro total del adicional (DA-25). Amparo '01' con riesgos vigentes restantes rechaza.
- Reglas: RN-NEW-56
- Llama a: PRC_SUSPENDER_PAGOS, PRC_GRABAR_NOVEDAD, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_RETIRAR_CUOTA_ADMIN(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Amparo '01', concepto '02' vigente: PRC_NOVEDADES con novedad '04' y nuevo valor 0 (aumento a 0, igual que la forma, D-16).
- Reglas: RN-NEW-60
- Llama a: PRC_BUSCAR_CERTIFICADO, PRC_LLAMAR_PRC_NOVEDADES, PRC_TRATAR_EXCEPCION

### PRC_GUARDAR_RASTRO_CUOTA_RETIRO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Borra NVDDES_CTA tipo '01' de la fecha e inserta el rastro con tipo '04'; con DUP_VAL_ON_INDEX actualiza buscando el tipo insertado '04' (DA-15).
- Reglas: RN-NEW-61
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_AUMENTAR_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Por concepto: PRC_NOVEDADES de aumento (fecha con hora); amparo '01' y concepto '01' llama PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP; auditoria si hubo rechazo no bloqueante.
- Reglas: RN-NEW-66, RN-NEW-68
- Llama a: PRC_LLAMAR_PRC_NOVEDADES, PRC_AUDITAR_NOVEDAD, PRC_TRATAR_EXCEPCION

### PRC_AJUSTAR_SINIESTRO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Modulo '3': ejecuta PR_CORREGIR_LIQUIDACION; UPDATE AJSTES_SNSTROS por fecha, ramo y siniestro; si no actualiza fila INSERT con ajustador = usuario y honorarios 0. Cualquier error: aumento no permitido desde indemnizaciones (detalle al log).
- Reglas: RN-NEW-67, RN-013
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_NOTIFICAR_AUMENTO_HOGAR(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Tras el aumento, si el valor asegurado vigente del hogar cambio frente al cargado agrega aviso.
- Reglas: RN-012
- Llama a: PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION

### PRC_CERRAR_AUMENTO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cierre del aumento: graba la novedad 04 cuando hubo cambios.
- Reglas: RN-012
- Llama a: PRC_NOTIFICAR_AUMENTO_HOGAR, PRC_GRABAR_NOVEDAD

### PRC_CORREGIR_LIQUIDACION_CANON(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de inmueble con siniestro y canon que disminuye: ADMSISA.PR_CORREGIR_LIQUIDACION.
- Reglas: RN-010
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_PERSISTIR_VALORES_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Por concepto con RVL_VLOR distinto de NUEVO_VALOR: PRC_NOVEDADES con novedad de aumento (no cambio, igual que la forma, D-12) y auditoria 'Pasa el porcentaje permitido' si hubo reestudio aceptado.
- Reglas: RN-NEW-69, RN-011
- Llama a: PRC_LLAMAR_PRC_NOVEDADES, PRC_AUDITAR_NOVEDAD, PRC_CORREGIR_LIQUIDACION_CANON

### PRC_RETIRAR_ANEXO_HOGAR(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de inmueble: siempre retira el anexo de hogar con PRC_NOVEDADES de retiro por cada concepto vigente.
- Reglas: RN-026-CI
- Llama a: PRC_LLAMAR_PRC_NOVEDADES, PRC_TRATAR_EXCEPCION

### PRC_RETIRAR_ADICIONALES_CAMBIO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de inmueble: retira los adicionales del ramo (tipo 'A', sin tarificacion externa) por concepto vigente con PRC_NOVEDADES de retiro.
- Reglas: RN-NEW-70
- Llama a: PRC_LLAMAR_PRC_NOVEDADES, PRC_TRATAR_EXCEPCION

### PRC_REGISTRAR_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llama ADMSISA.INMUEBLE(solicitud, fecha con hora, ciudad, direccion, telefono, estrato, mensaje, usuario, amparo, ramo, poliza, clase, novedad 07 o 03, asegurado, area). Un mensaje es rechazo de la rutina.
- Reglas: RN-NEW-71, RN-NEW-63
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_DEVOLVER_PRIMAS_RUTINA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llama PKG_OPERACION.PRC_DEV_PRIMAS(solicitud, poliza, sucursal, compania, fecha, clase, ramo, valor, mensaje, usuario, novedad 09, amparo, modulo, razon, tarificacion externa). Un mensaje es transaccion abortada (DA-20.3).
- Reglas: RN-NEW-88
- Llama a: PRC_EVALUAR_MENSAJE_NOVEDADES, PRC_TRATAR_EXCEPCION

### PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llama PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(poliza, sucursal, compania, fecha, clase, ramo, valor, mensaje, usuario, novedad 09, '01', modulo, razon). Un mensaje es transaccion abortada.
- Reglas: RN-NEW-89
- Llama a: PRC_EVALUAR_MENSAJE_NOVEDADES, PRC_TRATAR_EXCEPCION

### PRC_INVOCAR_REINGRESO_SEGURO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ultima escritura del reingreso: PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(amparo, solicitud, poliza, clase, ramo, compania, sucursal, destino, ciudad, novedad 05, modulo, usuario, periodo). Hace COMMIT interno si no hay mensaje (DA-20). Sin depuracion 'ENTRA INVOKE'.
- Reglas: RN-NEW-30
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_INVOCAR_ACTUALIZAR_TASA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: ACTUALIZAR_TASA(amparo, ramo, sucursal, compania, tasa, solicitud, clase, poliza, usuario, mensaje). Hace COMMIT o ROLLBACK interno (DA-20). Con mensaje, rechazo de la rutina.
- Reglas: RN-NEW-17
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ACTUALIZAR_CONTRATOS_CESION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cuenta contratos y documentos de siniestro; con un contrato actualiza RVC_NMRO_PLZA y DDS_NMRO_PLZA; con mas de uno rechaza.
- Reglas: RN-NEW-74
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_COPIAR_LIMITES_CESION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Lee los ultimos limites 'I' y 'C' de HIST_LIMITES_COB_INDEM (0 si no hay) y los inserta con la poliza destino.
- Reglas: RN-NEW-75
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ACTUALIZAR_DEUDAS_CESION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Siniestrada: por cada deuda en estado '01' o '03' audita, calcula el estado de pago y actualiza SNA_NMRO_PLZA y DAR_NMRO_PLZA.
- Reglas: RN-NEW-76
- Llama a: FUN_NUEVO_ESTADO_PAGO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_LEVANTAR_SUSPENSION_CESION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Levanta la suspension '21' (SSN_FCHA_LVNTE_SSPNSION = SYSDATE).
- Reglas: RN-NEW-76
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_PAUSAR_PAGO_SUSPENDIDO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con otra suspension deja SNA_ESTDO_PGO = '02' y agrega aviso de que no se activan pagos.
- Reglas: RN-NEW-77
- Llama a: PRC_AGREGAR_AVISO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ORDEN_PAGO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Reimplementa PK_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO a partir del codigo de la forma ('Se genera liquidacion por cesion de contrato para reactivar el pago'). Sentencias por confirmar al leer la forma (D-18).
- Reglas: RN-NEW-78
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_GENERAR_LIQUIDACION_CESION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con rango calculado genera la liquidacion con PRC_ORDEN_PAGO y deja SNA_ESTDO_PGO = '01'.
- Reglas: RN-NEW-78
- Llama a: PRC_ORDEN_PAGO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_REACTIVAR_LIQUIDACIONES(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE LQDCNES_DTLLE de '02' a '01' con LQT_FCHA_MDFCCION >= fecha de suspension.
- Reglas: RN-NEW-78
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ACTUALIZAR_LIMITE_POLIZA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Actualiza LIR_NMRO_PLZA a la poliza destino en LMTES_IND_RSGOS por fecha de mora.
- Reglas: RN-NEW-79
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ELIMINAR_FACTURA_NEGATIVA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si VERIFICAR_FACTURA_N devuelve 'S' llama BORRAR_LIQUIDACION_NEG para no cobrar a la poliza nueva.
- Reglas: RN-NEW-79
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_CALCULAR_RETROACTIVIDAD_CESION(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: CESION_CON: llama PKG_OPERACION.PRC_LIQUIDACION y PRC_CALCULAR_RETROACTIVIDAD con la fecha de retiro y deja RETRO_NETA y RETRO_NETA_ANT en el contexto.
- Reglas: RN-NEW-81
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_REGISTRAR_NOVEDAD_CESION_VALOR(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de RSGOS_VGNTES_NVDDES sumando RETRO_NETA (tipo cesion, fecha 01/periodo 05:01:00); si no actualiza fila, INSERT.
- Reglas: RN-NEW-82
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_REGISTRAR_RETROACTIVIDAD_CESION(P_CONCEPTO IN T_VALOR_CONCEPTO, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT de la retroactividad tipo '12' (01/periodo 02:01:00) por RETRO_NETA menos RETRO_NETA_ANT (omite RETRO_NETA = 0 con concepto '01') y UPDATE de CRTFCDOS (prima neta, total, IVA).
- Reglas: RN-NEW-82
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_INGRESAR_BASICO_CESION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ingreso del basico en la poliza destino: fecha de ingreso del riesgo con hora fija 01:09:00; certificados(...) del periodo; por concepto PRC_NOVEDADES de ingreso (tasa especial 'SI', valor anterior 0), calculo de retroactividad y registro de novedad de cesion.
- Reglas: RN-NEW-80
- Llama a: PRC_LLAMAR_PRC_NOVEDADES, PRC_CALCULAR_RETROACTIVIDAD_CESION, PRC_REGISTRAR_NOVEDAD_CESION_VALOR, PRC_REGISTRAR_RETROACTIVIDAD_CESION, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_COPIAR_CUOTAS_AMPARO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INGRESA_CUOTAS_AMPARO: copia a la nueva poliza las cuotas tipo '11' cuya fecha de cuota o de modificacion es mayor o igual al periodo, comparando fechas (DA-16); ignora duplicados.
- Reglas: RN-NEW-85
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_INGRESAR_ADICIONALES_CESION(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ingresa en la poliza destino los adicionales vigentes (excepto '02' y '03') con los ultimos valores historicos y su fecha de ingreso original (hogar: primer dia del periodo, no si esta siniestrada); PRC_NOVEDADES por valor y copia de cuotas.
- Reglas: RN-NEW-84
- Llama a: PRC_LLAMAR_PRC_NOVEDADES, PRC_COPIAR_CUOTAS_AMPARO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ACTUALIZAR_ESTRATEGIA(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con poliza actual tipo 'C' y estrategia '3' la pasa a '5' en SLCTDES_ESTDIOS (antes de cambiar la poliza).
- Reglas: RN-022
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

### PRC_ACTUALIZAR_POLIZA_SOLICITUD(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de SLCTDES_ESTDIOS.SES_NMRO_PLZA a la poliza destino; si no hay fila, por ARRNDTRIOS.ARR_SES_NMRO.
- Reglas: RN-NEW-86
- Llama a: PRC_SET_ERROR, PRC_TRATAR_EXCEPCION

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
- D-10: RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONTINUAR_2 y P_RECHAZAR_NOVEDAD. PROPUESTA ACEPTADA: Confirmar con el equipo de la API que estos tres campos reemplazan las alertas, y que P_RECHAZAR_NOVEDAD = 'S' registra el rechazo y devuelve la notificacion C_NTF_RECHAZO_REGISTRADO sin ejecutar la novedad.
- D-11: RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 con NOVEDAD_AUMENTO en cambio de inmueble. PROPUESTA ACEPTADA: Auditar con la novedad real de la operacion (01, 04, 07). Es un cambio de una constante si el equipo prefiere conservar el comportamiento de la forma.
- D-12: RN-NEW-69: en cambio de inmueble la forma ejecuta PRC_NOVEDADES con novedad de aumento (04), no con la de cambio (07). PROPUESTA ACEPTADA: Replicar (novedad 04 hacia PRC_NOVEDADES) porque el efecto depende de esa rutina; la novedad grabada en PD_NOVEDADES_SEGURO sigue siendo 07.
- D-13: RN-NEW-57: con mensaje ' Ad' la forma hace COMMIT y luego levanta error. PROPUESTA ACEPTADA: Tratarlo como notificacion C_NTF_SUSPENSION_ADVERTENCIA con el retiro conservado y la confirmacion segun P_CONFIRMAR.
- D-14: RN-NEW-59 (VALIDA_RETIRO) y otras rutinas de la forma hacen COMMIT intermedio. PROPUESTA ACEPTADA: Sin COMMIT en procedimientos privados; un solo COMMIT al final segun P_CONFIRMAR.
- D-15: RN-NEW-60: el retiro de cuota se ejecuta como aumento a 0 (GLOBAL.NOVEDAD_RETIRO := '04'); el aviso de siniestro usa AMPARO sin asignar. PROPUESTA ACEPTADA: Replicar novedad '04' hacia PRC_NOVEDADES y usar el amparo '01' en el aviso.
- D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL, PKG_OPERACION.PRC_LIQUIDACION, PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP, INSERTAR_REGISTRO, certificados, PKG_SINIESTROS.FUN_FECHA_PAGO. PROPUESTA ACEPTADA: Verificar en el esquema ADMSISA antes de generar el codigo; si alguno no existe, reimplementarlo desde la forma.
- D-17: Unidades de la forma reimplementadas como privadas: TRAER_FECHA, BUSCAR_PERIODO, PRC_GRABA_NOVEDAD, PRC_VALIDA_ORDEN, CESION_CON, INGRESA_CUOTAS_AMPARO, DEVOLUCION, VALIDA_RETIRO, SUSPENSION y PK_LIQUIDACION_ORDEN_PAGO. PROPUESTA ACEPTADA: El generador lee su codigo en la forma. PRC_ORDEN_PAGO declara 3 sentencias por estimacion; si tiene mas, dividirlo antes de generar.
- D-18: Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametros de PRMTROS, horas fijas, valores del certificado) estan escritas en la especificacion. PROPUESTA ACEPTADA: Leerlas de una tabla de parametros en una iteracion posterior; hoy el unico lugar es la especificacion.
- D-19: DA-14 y DA-25: PD_NOVEDADES_SEGURO recibira filas de la novedad 15 y del retiro total de un adicional. PROPUESTA ACEPTADA: Confirmar con los consumidores de esa tabla (sincronizacion con sistemas externos).
- D-21: RN-NEW-67 oculta cualquier error como falta de permiso para aumentos desde indemnizaciones. PROPUESTA ACEPTADA: Mantener el mensaje (C_ERR_AUMENTO_INDEMNIZACION) y registrar el error real solo en el log.
- D-22: RN-013 ejecuta PR_CORREGIR_LIQUIDACION antes de buscar el siniestro; es una escritura dentro de la validacion. PROPUESTA ACEPTADA: Buscar y validar el siniestro sin escribir y ejecutar PR_CORREGIR_LIQUIDACION en la persistencia (PRC_AJUSTAR_SINIESTRO). Confirmar que la correccion no cambia el resultado de la busqueda.
- D-23: RN-NEW-46 y RN-NEW-48 consultan la ciudad principal (PRMTROS, SCRSL) y no usan el resultado. PROPUESTA ACEPTADA: Conservar solo la verificacion de PRMTROS que puede rechazar; omitir la consulta de SCRSL.
- D-24: RN-022 tambien actualiza destino, tipo y direccion en la cesion cuando GLOBAL.DIRECCION != SES_DRCCION, pero la cesion no recibe esos datos. PROPUESTA ACEPTADA: Omitir esas tres actualizaciones; solo se aplica el cambio de estrategia '3' a '5'.
- D-25: RN-NEW-83 (COBRO) y la instruccion break de RN-NEW-78 no se trasladan (DA-09). PROPUESTA ACEPTADA: Omitir ambas; RN-NEW-83 queda documentada en PRC_VALIDAR_TASA_IVA_CESION.
- D-26: RN-NEW-42/54/60: el mensaje de la rutina que contiene 'restringido' es informativo. PROPUESTA ACEPTADA: Se devuelve como aviso C_NTF_MENSAJE_RESTRINGIDO y la operacion continua.
- D-27: RN-NEW-92 tiene confianza baja: la forma no tiene trigger de UPDATE de direcciones. PROPUESTA ACEPTADA: Usar el UPDATE solo desde PRC_UPSERT_DIRECCION_RIESGO cuando la direccion 'R' existe y cambio (ingreso).

## Reglas a implementar

### RN-008 (directa, calculo, F3)
- Descripción: Para destino Comercial ('C') al crear DATOS_CONTRATOS se leen de PRMTROS (PAR_CDGO = '2', PAR_MDLO = '2', sucursal y compañía del parámetro): PAR_VLOR1 = '21' tipo de aumento (PAR_VLOR2, por defecto 7), '22' porcentaje (PAR_VLOR2, por defecto 20) y '23' IVA comercial (PAR_RFRNCIA, por defecto 'S'). Para otros destinos los tres valores van en NULL.
- Regla: :SES_DSTNO_INMBLE = 'C' -> V_TIPO_AUMENTO := PAR_VLOR2 (PAR_VLOR1='21') o 7; V_PORCENTAJE := PAR_VLOR2 (PAR_VLOR1='22') o 20; V_IVA_COMERCIAL := PAR_RFRNCIA (PAR_VLOR1='23') o 'S'
- Mensaje: -
- Tablas: PRMTROS
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: Parámetros comerciales de PRMTROS (21, 22, 23) con valores por defecto 7, 20 y 'S'.

### RN-009 (directa, precondicion, F3)
- Descripción: Si PRC_NOVEDADES no devolvió mensaje y el amparo es 13 (Cláusula Penal) se guarda el IVA elegido con PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(solicitud, amparo, SLC.CHK_IVA). Se hace en las dos ramas (con y sin rechazo previo).
- Regla: MENSAJE IS NULL AND :AMP.APR_CDGO_AMPRO = 13
- Mensaje: -
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: Guarda el IVA de cláusula penal (amparo 13) con PRC_GUARDA_IVA_CLSLA_PENL.

### RN-010 (directa, estado, F9)
- Descripción: En CAMBIO_INMUEBLE, para cada registro con RVL_VLOR != NUEVO_VALOR (desde el segundo): si NOVEDAD_JURIDICO_AMPARO = 1 y concepto '01', el canon no puede aumentar; si disminuye ejecuta PR_CORREGIR_LIQUIDACION (error del procedimiento levanta). El catálogo la ubica también en F6, pero AUMENTO_SEGURO no la contiene; solo está en CAMBIO_INMUEBLE.
- Regla: Juridico := NOVEDAD_JURIDICO_AMPARO(...) = 1 AND :RVL_CNCPTO_VLOR = '01' AND :NUEVO_VALOR > :RVL_VLOR
- Mensaje: La solicitud está siniestrada. El canon no puede ser mayor al actual.
- Tablas: -
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: El catálogo la ubicaba también en F6, solo existe en CAMBIO_INMUEBLE.

### RN-011 (adaptada, precondicion, F9)
- Descripción: Sin novedad jurídica y concepto '01': si NUEVO_VALOR > RVL_VLOR + RVL_VLOR*40/100 pregunta si continúa por necesitar reestudio. Si acepta, registra insertar_auditoria con motivo 'Pasa el porcentaje permitido' y tipo GLOBAL.NOVEDAD_CAMBIO; si no, RETURN. No se aplica en AUMENTO_SEGURO. La constante 40 está embebida.
- Regla: Sin novedad jurídica y concepto '01': si NUEVO_VALOR > RVL_VLOR * 1.40 se exige p_acepta_reestudio = 'S'; si no, se rechaza con 'El canon puede aumentar sólo un 40% más del actual...'. Con aceptación se audita 'Pasa el porcentaje permitido'. El 40 debe ser parámetro configurable.
- Mensaje: El canon puede aumentar sólo un 40% más del actual. Para realizar este aumento la solicitud necesita Reestudio. Desea continuar? 
- Tablas: RSGOS_VGNTES_NVDDES
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: Pregunta de confirmación pasa a parámetro; constante embebida.

### RN-012 (directa, precondicion, F6)
- Descripción: Al terminar el bucle sin mensaje: si V_AUMENTO = 'S' registra PRC_GRABA_NOVEDAD(04), COMMIT e informa 'Aumento de Valor Asegurado Realizado.' (antes avisa si cambió el valor asegurado de hogar: 'Por aumento en el canon de arrendamiento se efectua aumento en el amparo de Hogar'); si V_AUMENTO = 'N' hace ROLLBACK y solo informa. El catálogo la ubica en AUMENTO_VALOR; la unidad real es AUMENTO_SEGURO.
- Regla: V_AUMENTO = 'N' -> ROLLBACK
- Mensaje: No se realiza la novedad de Aumento de Valor Asegurado. Porque no se registraron cambios en los valores de los conceptos.
- Tablas: PD_NOVEDADES_SEGURO
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: Cierre del aumento; si V_AUMENTO = 'N' no se registra nada (equivale a ROLLBACK).

### RN-013 (directa, estado, F6)
- Descripción: En módulo '3' (Indemnización) tras PR_CORREGIR_LIQUIDACION busca el último siniestro (MAX(SNA_NMRO_SNSTRO), SNA_ESTDO_PGO, SNA_ESTDO_SNSTRO de AVSOS_SNSTROS). Sin siniestro: error que levanta. Si el estado de pago es '02' o '03' y el estado del siniestro no es '03' (objetado o suspendido) se rechaza el aumento con error que levanta.
- Regla: :PARAMETER.P_CODIGO_MODULO = '3' AND ESTADO IN ('02','03') AND ESTADO_SINIESTRO != '03'
- Mensaje: El siniestro se encuentra objetado o suspendido por lo tanto no se pueden realizar aumentos | No encontro el siniestro asociado a la solicitud
- Tablas: AVSOS_SNSTROS
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: Módulo '3': siniestro objetado o suspendido bloquea aumentos.

### RN-022 (directa, calculo, F8)
- Descripción: Req. 17094: al cerrar la cesión sin mensaje, si la póliza actual (SES_NMRO_PLZA, antes de actualizarla) es tipo 'C' y SES_ESTRATEGIA = '3', la estrategia pasa a '5' (UPDATE SLCTDES_ESTDIOS). También actualiza destino, tipo y dirección (si GLOBAL.DIRECCION != SES_DRCCION).
- Regla: V_TPOPLZA = 'C' AND :SES_ESTRATEGIA = '3' -> UPDATE SLCTDES_ESTDIOS SET SES_ESTRATEGIA = '5' WHERE SES_NMRO = :SOLICITUD
- Mensaje: Error en la actualización de la estrategia. | Error en la consulta del tipo de poliza.
- Tablas: SLCTDES_ESTDIOS, PLZAS
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Estrategia '3' pasa a '5' en póliza tipo 'C' (Req. 17094).

### RN-026-CI (directa, integracion, F9)
- Descripción: Si el riesgo tiene anexo de hogar (amparo con APR_TRFCION_EXTRNA = 'S' en RSGOS_VGNTES_AMPRO) el cambio de inmueble ejecuta PRC_VALIDA_MANUAL con concepto '26' y luego retira SIEMPRE el anexo de hogar con PRC_NOVEDADES de retiro por cada concepto vigente (GGM 26/08/2016: según optimización siempre debe retirarse). No consulta FUN_SERVICIO_ASISTENCIA como indica el catálogo; el rechazo devuelto se ignora. Los mensajes de PRC_NOVEDADES con 'restringido' son informativos.
- Regla: SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A WHERE R.RVA_NMRO_ITEM = :SOLICITUD AND A.APR_TRFCION_EXTRNA = 'S' -> PRC_NOVEDADES(..., V_AMPARO_HOGAR, CONCEPTO, VALOR, CERTIFICADO, 0, :GLOBAL.NOVEDAD_RETIRO, ...)
- Mensaje: Error consultando validaciones para el anexo de hogar. | Error consultando anexo de hogar 
- Tablas: RSGOS_VGNTES_AMPRO, AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: Retiro siempre del anexo de hogar (GGM 26/08/2016). No consulta FUN_SERVICIO_ASISTENCIA; el rechazo devuelto se ignora. Confianza media.

### RN-NEW-16 (adaptada, calculo, F2,F8,F11)
- Descripción: TRAER_FECHA: obtiene certificado y estado de PLZAS (mensajes 'No se encuentra la póliza' / 'Error al consultar la póliza.', pero no corta el flujo). Con certificado != 0 lee CER_FCHA_DSDE_ACTUAL y compara con el primer día del período BUSCAR_PERIODO. Si FECHA < período: estado 'R' con novedad '06' no hace nada; estado 'V' crea certificado con INSERTAR_CERTIFICADO (póliza revocada y reactivada, 09/11/2006); otro estado devuelve 'El certificado de la póliza es de un período atrás. Consulte al administrador del sistema.'. Con certificado = 0 consulta FCHAS_PGO con marca de cierre: estado 'V' devuelve el primer día del mes actual; si no, el primero del mes siguiente. Usa :NOVEDADES (global de forma).
- Regla: Calcula la fecha del período: con certificado distinto de 0 compara con el período BUSCAR_PERIODO (póliza revocada y novedad 06: sin acción; vigente: crea certificado; otro estado: rechazo 'El certificado de la póliza es de un período atrás.'); con certificado 0, primer día del mes actual si el estado de cierre es 'V', si no el del mes siguiente. La novedad se recibe como parámetro en lugar de :NOVEDADES.
- Mensaje: No se encuentra la póliza | Error al consultar la póliza. | El certificado de la póliza es de un período atrás. Consulte al administrador del sistema. | No encontro certificado. | Error al consultar el certficado de la póliza.
- Tablas: PLZAS, CRTFCDOS, FCHAS_PGO
- Origen: TRAER_FECHA (fmt:L9384-L9470)
- Nota del clasificador: Usa :NOVEDADES de la forma. Los mensajes de póliza no encontrada no cortan el flujo en la forma; la persona decide si bloquean.

### RN-NEW-17 (adaptada, integracion, F14)
- Descripción: TASAS.APLICAR: con CDGO_AMPRO y DSCRPCION_AMPRO no nulos llama ACTUALIZAR_TASA(amparo, ramo, sucursal, compañía, tasa, solicitud, clase, póliza, usuario, mensaje); si devuelve mensaje lo muestra como error (sin levantar), si no informa 'El riesgo ha sido reliquidado con la nueva tasa.'. Luego oculta PAGE_3. Si faltan datos informa que el código o la descripción del amparo es nulo. TASAS.CANCELAR cierra la ventana.
- Regla: Reliquidación con nueva tasa (F14): el amparo y su descripción/código son obligatorios; si faltan se rechaza con 'El código o descripcion del amparo es nulo.'. Si vienen, se ejecuta ACTUALIZAR_TASA y se devuelve 'El riesgo ha sido reliquidado con la nueva tasa.' o el mensaje de error devuelto.
- Mensaje: El riesgo ha sido reliquidado con la nueva tasa. | El código o descripcion del amparo es nulo. Favor ingrese los datos 
- Tablas: -
- Origen: WHEN-BUTTON-PRESSED (TASAS.APLICAR) (fmt:L1438-L1457; fmt:L1468-L1473; doc:L1405-L1458)
- Nota del clasificador: Nace de botones APLICAR/CANCELAR; el cierre de la ventana se descarta.

### RN-NEW-26 (directa, precondicion, F4)
- Descripción: Retiro (02) solo desde módulo '2'. Ejecuta RETIRO_SEGURO y después cuenta si la solicitud quedó en RSGOS_VGNTES sin amparo básico '01' en RSGOS_VGNTES_AMPRO (Mantis 66956, GGM 29/08/2018); si es así ejecuta VALIDA_RETIRO para borrar los vigentes. La validación PERTENECE_SEGUNDA_FECHA está comentada. Cualquier excepción se muestra con SQLERRM y levanta.
- Regla: :PARAMETER.P_CODIGO_MODULO = '2'; SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD AND NOT EXISTS (SELECT * FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_ITEM = RVI_NMRO_ITEM AND RVA_CDGO_AMPRO = '01') > 0
- Mensaje: El retiro del seguro debe hacerse desde el módulo de Operación.
- Tablas: RSGOS_VGNTES, RSGOS_VGNTES_AMPRO
- Origen: HACER_COMMIT (fmt:L11121-L11540; doc:L701-L719)
- Nota del clasificador: Retiro solo desde módulo '2'; si queda la solicitud sin amparo básico '01' se borran vigentes (R-G1-101). PERTENECE_SEGUNDA_FECHA comentada.

### RN-NEW-30 (directa, integracion, F7)
- Descripción: Si pasa las validaciones llama PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(amparo, solicitud, póliza, clase, ramo, compañía, sucursal, destino, ciudad, NOVEDAD_REINGRESO, módulo, usuario, período), luego PRC_GRABA_NOVEDAD(05), COMMIT y 'Reingreso al seguro realizado.'. Antes muestra un mensaje de depuración 'ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO' como error sin levantar. Excepciones: SQLERRM (llamada) o 'Error grabando la novedad.  '||sqlerrm.
- Regla: PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(...); PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_REINGRESO); COMMIT
- Mensaje: ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO | Reingreso al seguro realizado. | Error grabando la novedad.  
- Tablas: PD_NOVEDADES_SEGURO
- Origen: HACER_COMMIT (fmt:L11121-L11540; doc:L764-L789)
- Nota del clasificador: Integración PRC_REINGRESO_SEGURO y PRC_GRABA_NOVEDAD(05). El mensaje de depuración 'ENTRA INVOKE...' se omite (H-01/H-02).

### RN-NEW-40 (adaptada, integracion, F3,F15)
- Descripción: Tras el rechazo no bloqueante pregunta 'Desea Rechazar la novedad? ' (solo si FECHA_NVDAD >= SYSDATE - 12 meses; si no la respuesta N queda con el valor anterior). Si responde Sí busca el certificado con BUSCAR_CERTIFICADO, lo crea si es nulo o 0 y registra el rechazo con INSERTA_RECHAZO(certificado, póliza, clase, ramo, rechazo, 0, '0', solicitud, usuario); si falla, error que levanta. Si responde No y el tipo no es 'E' continúa con PRC_NOVEDADES.
- Regla: Si hay rechazo no bloqueante y el parámetro p_rechazar_novedad = 'S' (solo con fecha >= SYSDATE - 12 meses) se registra el rechazo con INSERTA_RECHAZO (creando el certificado si no existe) y se devuelve 'RECHAZO'. Si es 'N' y el tipo no es 'E' se ejecuta PRC_NOVEDADES.
- Mensaje: Desea Rechazar la novedad? | Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809)
- Nota del clasificador: Pregunta 'Desea Rechazar la novedad?' pasa a parámetro.

### RN-NEW-41 (directa, calculo, F3)
- Descripción: Certificado de la póliza en ingreso: si BUSCAR_CERTIFICADO devuelve nulo o 0 toma CER_SEQ.NEXTVAL, exige que exista numeración en CNSCTVOS_EXTRCTOS (CSE_NMRO_EXTRCTO; si no, MENSAJE de error y RETURN), inserta en CRTFCDOS una fila copiada de PLZAS y actualiza PLZAS.POL_NMRO_CRTFCDO. Patrón repetido tres veces (apéndice C.3). Valores fijos: 30 días, '1', 'I', '00', porcentajes 100 y 100, fecha desde el primer día del GLOBAL.PERIODO y hasta el último.
- Regla: CERTIFICADO IS NULL OR CERTIFICADO = 0 -> CER_SEQ.NEXTVAL; SELECT CSE_NMRO_EXTRCTO FROM CNSCTVOS_EXTRCTOS; INSERT INTO CRTFCDOS SELECT ... FROM PLZAS; UPDATE PLZAS SET POL_NMRO_CRTFCDO = CERTIFICADO
- Mensaje: NO EXISTE NUMERACION PARA LOS EXTRACTOS | ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS | Error al insertar el certificado de la póliza 
- Tablas: CRTFCDOS, PLZAS, CNSCTVOS_EXTRCTOS
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L2422-L2493)
- Nota del clasificador: Creación del certificado (patrón repetido 3 veces). Valores fijos (30 días, '1', 'I', '00', 100 y 100) deben ser configurables.

### RN-NEW-42 (directa, integracion, F3)
- Descripción: Ejecuta PKG_OPERACION.PRC_NOVEDADES(solicitud, póliza, clase, ramo, sucursal, compañía, FECHA con hora, amparo, concepto, 0, certificado, NUEVO_VALOR, GLOBAL.NOVEDAD_INGRESO, ENTRO, módulo, MENSAJE, usuario, 'NO', 'SI', GLOBAL.PERIODO, NULL, NULL, 'N'). Si GLOBAL.CONTADOR = 1 antes pone GLOBAL.NOVEDAD_INGRESO := '04' (cuota sola como aumento). Un MENSAJE que contenga 'restringido' se trata como informativo y se limpia (apéndice C.7); cualquier otro mensaje es error que levanta. ENTRO = 0 en el primer registro y 1 en los siguientes.
- Regla: PKG_OPERACION.PRC_NOVEDADES(...); IF :GLOBAL.CONTADOR = 1 THEN :GLOBAL.NOVEDAD_INGRESO := '04'; MENSAJE LIKE '%restringido%' -> informativo
- Mensaje: -
- Tablas: -
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L1459-L1499; doc:L2422-L2493)
- Nota del clasificador: Integración PKG_OPERACION.PRC_NOVEDADES; GLOBAL.CONTADOR = 1 cambia la novedad a '04'; mensajes con 'restringido' son informativos.

### RN-NEW-43 (directa, auditoria, F3)
- Descripción: Con ENTRO = 0 después de PRC_NOVEDADES llama insertar_auditoria('RSGOS_VGNTES_NVDDES', fecha, amparo, ramo, solicitud, póliza, GLOBAL.NOVEDAD_INGRESO, ..., 'RIVN_VLOR_DFRNCIA', RVL_VLOR, NUEVO_VALOR, módulo, usuario, SYSDATE, 'Pasa el límite permitido', MENSAJE). Solo ocurre en la rama donde hubo rechazo no bloqueante.
- Regla: ENTRO = 0 AND (rama con RECHAZO tipo distinto de 'E')
- Mensaje: -
- Tablas: RSGOS_VGNTES_NVDDES
- Origen: INGRESO_SEGURO (fmt:L4073-L4809)
- Nota del clasificador: H: la auditoría registra el tipo de novedad de ingreso; solo en la rama con rechazo no bloqueante.

### RN-NEW-44 (directa, persistencia, F3)
- Descripción: Para el concepto '02' (cuota de administración) sin mensaje: busca el certificado, hace DELETE de NVDDES_CTA del amparo/solicitud/póliza/clase/ramo con tipo '01' y misma fecha (Mantis 76421, GGM 20/08/2019) e inserta el rastro. Si el INSERT da DUP_VAL_ON_INDEX actualiza NVC_FCHA_ACTLZCION y NVC_USRIO (MABO 03/01/2019). El tipo guardado es GLOBAL.NOVEDAD_INGRESO (puede ser '04').
- Regla: DELETE NVDDES_CTA WHERE NVC_TPO_NVDAD = '01' AND NVC_FCHA_NVDAD = :FECHA_NVDAD ...; INSERT INTO NVDDES_CTA (NVC_CDGO_AMPRO, NVC_NMRO_ITEM, NVC_NMRO_PLZA, NVC_CLSE_PLZA, NVC_RAM_CDGO, NVC_TPO_NVDAD, NVC_FCHA_NVDAD, NVC_NMRO_CRTFCDO, NVC_USRIO, NVC_FCHA_ACTLZCION)
- Mensaje: Error actualizando la novedad de ingreso de cuota. 
- Tablas: NVDDES_CTA
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L2422-L2493)
- Nota del clasificador: Rastro de la cuota en NVDDES_CTA con borrado y reinserción (Mantis 76421).

### RN-NEW-45 (directa, persistencia, F3)
- Descripción: Sin mensaje, después del bucle: si GLOBAL.DESTINO != SES_DSTNO_INMBLE actualiza SLCTDES_ESTDIOS.SES_DSTNO_INMBLE; si GLOBAL.TIPO != SES_TPO_INMBLE actualiza SES_TPO_INMBLE (WHERE SES_NMRO = :SOLICITUD). Si no actualiza fila, error que levanta.
- Regla: UPDATE SLCTDES_ESTDIOS SET SES_DSTNO_INMBLE = :SES_DSTNO_INMBLE WHERE SES_NMRO = :SOLICITUD (si :GLOBAL.DESTINO != :SES_DSTNO_INMBLE); UPDATE SLCTDES_ESTDIOS SET SES_TPO_INMBLE = :SES_TPO_INMBLE WHERE SES_NMRO = :SOLICITUD (si :GLOBAL.TIPO != :SES_TPO_INMBLE)
- Mensaje: Error en la actualización del destino del inmueble. | Error en la actualización del tipo del inmueble.
- Tablas: SLCTDES_ESTDIOS
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: Actualiza destino y tipo de inmueble en SLCTDES_ESTDIOS; GLOBAL.DESTINO/TIPO pasan a valores calculados.

### RN-NEW-46 (directa, persistencia, F3)
- Descripción: Obtiene la ciudad principal de PRMTROS (PAR_MDLO '6', PAR_CDGO '3', sucursal y compañía del parámetro; si falla error que levanta) y luego INSERT INTO DIRECCIONES con tipo 'R'; con DUP_VAL_ON_INDEX actualiza solo si GLOBAL.UPD_DIR = '1'. COD_CODAZZI no se usa después.
- Regla: INSERT INTO DIRECCIONES VALUES (:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,NULL,NULL,:ESTRTO,:SES.DI_AREA); DUP_VAL_ON_INDEX AND :GLOBAL.UPD_DIR = '1' -> UPDATE DIRECCIONES SET DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R'
- Mensaje: No Se Encontro el Parametro de Ciudad Principal | No insertó la dirección de riesgo
- Tablas: DIRECCIONES, PRMTROS
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: Inserción de dirección 'R'; usuario P_CODIGO_USUARIO y parámetros de PRMTROS (modulo '6', código '3') deben ser configurables.

### RN-NEW-47 (directa, persistencia, F3)
- Descripción: Registra la novedad ejecutando PRC_GRABA_NOVEDAD(GLOBAL.NOVEDAD_INGRESO) y, para el amparo '01', si no existe fila en DATOS_CONTRATOS para la solicitud, crea los datos del contrato por cada concepto de RSGOS_VGNTES_AVLOR del amparo '01' con PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO (hace COMMIT por concepto). Informa 'La solicitud fue ingresada con exito' (amparo 13) o 'Amparo ingresado al Seguro.' al procesar el concepto '01'. Cualquier error: 'Error grabando la novedad.  '||sqlerrm.
- Regla: PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_INGRESO); :AMP.APR_CDGO_AMPRO = '01' AND (SELECT COUNT(8) FROM DATOS_CONTRATOS WHERE SOLICITUD = :SOLICITUD) = 0 -> PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO(...)
- Mensaje: La solicitud fue ingresada con exito | Amparo ingresado al Seguro. | ERROR INSERTANDO LOS DATOS DEL CONTRATO..
- Tablas: DATOS_CONTRATOS, PD_NOVEDADES_SEGURO
- Origen: INGRESO_SEGURO (fmt:L4073-L4809; doc:L628-L700)
- Nota del clasificador: PRC_GRABA_NOVEDAD y creación de DATOS_CONTRATOS por concepto con CREAR_DATOS_CONTRATO.

### RN-NEW-48 (adaptada, persistencia, F3)
- Descripción: Al validar SES_DRCCION (con amparo '01' u '11' y dirección distinta de DIRECCION2) se hace DML inmediato: si existe DIRECCIONES 'R' hace UPDATE (DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA) y si no la inserta con usuario y SYSDATE. También consulta SCRSL.SUC_DIV_CDGO (ciudad principal; si falla error que levanta; el resultado no se usa). Solo se ejecuta si la dirección no falló la estandarización.
- Regla: En ingreso con amparo '01' u '11', si la dirección enviada difiere de la existente se actualiza la dirección 'R' (DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA) o se inserta si no existe, junto con las validaciones de R-G1-086 a 089. El DML ocurre en la validación de un campo en la forma; en la API ocurre al persistir.
- Mensaje: No Se Encontro el Parametro de Ciudad Principal | No actualizó la dirección de riesgo | No insertó la dirección de riesgo
- Tablas: DIRECCIONES, SCRSL
- Origen: WHEN-VALIDATE-ITEM (SES.SES_DRCCION) (fmt:L2953-L3037)
- Nota del clasificador: DML dentro de WHEN-VALIDATE-ITEM; se traslada a la fase de persistencia. Se solapa con R-G1-081. La consulta de SCRSL no se usa.

### RN-NEW-49 (adaptada, estado, F3,F5,F9)
- Descripción: POST-CHANGE de SES.DIV_PLTCA, SES_DRCCION, ESTRTO y DI_AREA marcan GLOBAL.UPD_DIR := '1', que indica a INGRESO_SEGURO que debe actualizar la dirección si ya existe (DUP_VAL_ON_INDEX). PRE-TEXT-ITEM de SES_DRCCION guarda la dirección original en DIRECCION2 para comparar. WHEN-VALIDATE-ITEM de SES_DSTNO_INMBLE y SES_TPO_INMBLE resuelve el significado del dominio.
- Regla: Si algún dato de dirección (ciudad, dirección, estrato, área) cambia respecto al registro existente, se actualiza la dirección 'R' ya existente; si no cambió, no se actualiza. Sustituye a GLOBAL.UPD_DIR y DIRECCION2.
- Mensaje: -
- Tablas: -
- Origen: POST-CHANGE (SES.DIV_PLTCA) | POST-CHANGE (SES.SES_DRCCION) | POST-CHANGE (SES.ESTRTO) | POST-CHANGE (SES.DI_AREA) | PRE-TEXT-ITEM (SES.SES_DRCCION) | WHEN-VALIDATE-ITEM (SES.SES_DSTNO_INMBLE) | WHEN-VALIDATE-ITEM (SES.SES_TPO_INMBLE) (fmt:L2917-L2924; fmt:L3070-L3076; fmt:L3097-L3103; fmt:L3121-L3127; fmt:L2947-L2949; fmt:L2768-L2785; fmt:L2838-L2856)
- Nota del clasificador: Estado de pantalla (banderas) pasa a comparación calculada.

### RN-NEW-50 (directa, persistencia, F3)
- Descripción: PRC_GRABA_NOVEDAD con novedad '01' o '05': recorre RAV desde el primer registro e inserta en PD_NOVEDADES_SEGURO una fila por cada registro con NUEVO_VALOR > 0, con SECUENCIA = SEQ_NVDDES_SEGURO.NEXTVAL, póliza = SES_NMRO_PLZA, ESTADO = 'A'. Al terminar navega a SLC y ejecuta NEXT_ITEM.
- Regla: INSERT INTO PD_NOVEDADES_SEGURO (SECUENCIA, SOLICITUD, POLIZA, NOVEDAD, CONCEPTO, VALOR_NUEVO, FECHA_NOVEDAD, FECHA_CREACION, USUARIO_CREACION, ESTADO) VALUES (SEQ_NVDDES_SEGURO.NEXTVAL, :SOLICITUD, :SES_NMRO_PLZA, P_NOVEDAD, :RVL_CNCPTO_VLOR, :NUEVO_VALOR, :FECHA_NVDAD, SYSDATE, :PARAMETER.P_CODIGO_USUARIO, 'A') para :NUEVO_VALOR > 0
- Mensaje: (SQLERRM como error que levanta)
- Tablas: PD_NOVEDADES_SEGURO
- Origen: PRC_GRABA_NOVEDAD (fmt:L13723-L13826; doc:L1553-L1582)
- Nota del clasificador: PRC_GRABA_NOVEDAD para 01 y 05 (una fila por concepto con NUEVO_VALOR > 0).

### RN-NEW-51 (directa, persistencia, F4,F6,F8,F9)
- Descripción: PRC_GRABA_NOVEDAD con novedad '02','04','06' o '07': por cada registro RAV donde RVL_VLOR != NUEVO_VALOR inserta una fila en PD_NOVEDADES_SEGURO (póliza SES_NMRO_PLZA, valor NUEVO_VALOR). Para '06','02','07' inserta además una fila por registro con póliza = NUEVA_AGENCIA (cesión) o SES_NMRO_PLZA, y valor = NUEVO_VALOR si cambió; si no cambió, NUEVO_VALOR en retiro ('02') y 0 en los demás.
- Regla: P_NOVEDAD IN ('02','04','06','07'): :RVL_VLOR != :NUEVO_VALOR -> INSERT ... :NUEVO_VALOR; P_NOVEDAD IN ('06','02','07') -> V_POLIZA := :NUEVA_AGENCIA (si '06') ELSE :SES_NMRO_PLZA; V_VALOR := :NUEVO_VALOR si cambió, si no :NUEVO_VALOR para '02' o 0
- Mensaje: (SQLERRM como error que levanta)
- Tablas: PD_NOVEDADES_SEGURO
- Origen: PRC_GRABA_NOVEDAD (fmt:L13723-L13826; doc:L1553-L1582)
- Nota del clasificador: PRC_GRABA_NOVEDAD para 02, 04, 06 y 07.

### RN-NEW-52 (directa, persistencia, F5,F10,F11,F13)
- Descripción: PRC_GRABA_NOVEDAD con novedad '03','09','10' o '17': inserta una sola fila en PD_NOVEDADES_SEGURO con CONCEPTO '01' y valor 0 (03 y 17), :DEVOLUCION (09) o :DEVOLUCION_POL (10). La novedad '15' (retiro de cuota) llama el procedimiento pero no coincide con ninguna rama, por lo que no inserta nada.
- Regla: P_NOVEDAD IN ('03','17') -> V_VALOR := 0; '09' -> :DEVOLUCION; '10' -> :DEVOLUCION_POL; INSERT INTO PD_NOVEDADES_SEGURO (...) VALUES (SEQ_NVDDES_SEGURO.NEXTVAL, :SOLICITUD, :SES_NMRO_PLZA, P_NOVEDAD, '01', V_VALOR, :FECHA_NVDAD, SYSDATE, :PARAMETER.P_CODIGO_USUARIO, 'A')
- Mensaje: (SQLERRM como error que levanta)
- Tablas: PD_NOVEDADES_SEGURO
- Origen: PRC_GRABA_NOVEDAD (fmt:L13723-L13826; doc:L1553-L1582)
- Nota del clasificador: PRC_GRABA_NOVEDAD para 03, 09, 10 y 17. H: la novedad 15 no inserta nada; decisión pendiente de la persona.

### RN-NEW-54 (directa, integracion, F4)
- Descripción: Retiro del amparo básico ('01'): recorre TODOS los amparos del ramo en orden descendente (AMPAROS_PRDCTO, ORDER BY APR_CDGO_AMPRO DESC) y, por cada concepto vigente (RSGOS_VGNTES_AVLOR), llama PRC_VALIDA_MANUAL (solo con ENTRO = 0) y PRC_NOVEDADES con novedad de retiro y NUEVO_VALOR 0 (la fecha lleva la hora actual). Tras cada amparo ejecuta DEVOLUCION. Rechazo tipo 'E': error sin levantar; para tipo de amparo 'B' pregunta si rechaza la novedad; para los demás se continúa sin preguntar. Un mensaje con 'restringido' es informativo; otro mensaje es error que levanta.
- Regla: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,...); PKG_OPERACION.PRC_NOVEDADES(..., 0, ..., NOVEDAD_RETIRO, ...)
- Mensaje: No se puede realizar el retiro de cuota al seguro. '||DESCRIPCION||' Desea Rechazar la novedad ? | El código arrojado como error no existe. Consulte al administrador del sistema. | Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.
- Tablas: AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR, RCHZOS_NVDDES
- Origen: RETIRO_SEGURO (fmt:L12164-L12738; doc:L701-L719)
- Nota del clasificador: Retiro del amparo básico '01' sobre todos los amparos del ramo en orden descendente.

### RN-NEW-56 (directa, estado, F4)
- Descripción: Cierre del retiro: si ya no queda ninguna fila en RSGOS_VGNTES para la solicitud (retiro total) llama SUSPENSION(ramo, solicitud, amparo) para suspender el siniestro (Mantis 75820, GGM 16/08/2019). Con amparo '01' registra PRC_GRABA_NOVEDAD(02), COMMIT y 'Retiro del Seguro Realizado.'. Para un amparo adicional: si quedan riesgos y el amparo es '01' error 'Se presento error en el retiro del seguro. RSGOS_VGNTES ' (Mantis 3535); si no, PRC_GRABA_NOVEDAD(02) + 'Retiro del Amparo Realizado.'. En el retiro total del adicional hace COMMIT y 'Retiro del Seguro Realizado.' sin PRC_GRABA_NOVEDAD.
- Regla: SELECT COUNT(8) FROM rsgos_vgntes R WHERE R.RVI_NMRO_ITEM = :SOLICITUD = 0 -> SUSPENSION(:PARAMETER.P_CODIGO_RAMO,:SOLICITUD,:AMP.APR_CDGO_AMPRO)
- Mensaje: Retiro del Seguro Realizado. | Retiro del Amparo Realizado. | Se presento error en el retiro del seguro. RSGOS_VGNTES  | Error grabando la novedad.  
- Tablas: RSGOS_VGNTES, PD_NOVEDADES_SEGURO
- Origen: RETIRO_SEGURO (fmt:L12164-L12738)
- Nota del clasificador: Cierre del retiro con SUSPENSION y PRC_GRABA_NOVEDAD(02). H: el retiro total del adicional no llama PRC_GRABA_NOVEDAD.

### RN-NEW-57 (directa, integracion, F4)
- Descripción: SUSPENSION llama SUSPENSION_PAGOS_RETIRO(ramo, solicitud, amparo, MENSAJE, módulo, usuario). Si hay mensaje que empieza por ' Ad' lo muestra como error que levanta y hace COMMIT antes de levantar; cualquier otro mensaje es error que levanta sin commit; sin mensaje hace COMMIT.
- Regla: SUBSTR(MENSAJE,1,3) = ' Ad' -> MOSTRAR_MENSAJE(...,'E',TRUE) y COMMIT; MENSAJE IS NULL -> COMMIT
- Mensaje: (mensaje devuelto por SUSPENSION_PAGOS_RETIRO)
- Tablas: -
- Origen: SUSPENSION (fmt:L8825-L8847)
- Nota del clasificador: SUSPENSION_PAGOS_RETIRO con tratamiento de mensajes ' Ad'.

### RN-NEW-58 (directa, persistencia, F4)
- Descripción: DEVOLUCION (se invoca en RETIRO_SEGURO tras cada amparo con GLOBAL.PERIODO y certificado): si existe en RSGOS_RCBOS_NVDAD una novedad de devolución '09' del período para amparo/solicitud/póliza (clase '00', ramo '12' fijos) copia las filas de RSGOS_VGNTES_NVDDES tipo '09' del período a NVDDES (con el certificado) y borra las de RSGOS_RCBOS_NVDAD tipo '09'. Constantes '00', '12', '09' embebidas.
- Regla: SELECT COUNT(REN_NMRO_ITEM) FROM RSGOS_RCBOS_NVDAD WHERE REN_CLSE_PLZA = '00' AND REN_RAM_CDGO = '12' AND REN_TPO_NVDAD = '09' AND TRUNC(REN_FCHA_NVDAD) = TO_DATE('01'||PERIODO,'DDMMYYYY') > 0 -> INSERT INTO NVDDES SELECT ... FROM RSGOS_VGNTES_NVDDES ...; DELETE RSGOS_RCBOS_NVDAD ...
- Mensaje: Error pasando las novedades de devolución.  | Error trasladando la devolución.  | Error consultando las novedades de devolución. 
- Tablas: RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES, NVDDES
- Origen: DEVOLUCION (fmt:L12025-L12082)
- Nota del clasificador: Constantes '00', '12' y '09' embebidas deben ser parámetros configurables.

### RN-NEW-59 (directa, persistencia, F4)
- Descripción: VALIDA_RETIRO (cuando el retiro dejó la solicitud sin amparo básico) borra todos los vigentes de la solicitud: RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR, RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_AMPRO, SLCTDES_VGNTES y RSGOS_VGNTES, y hace COMMIT. Error: mensaje con SQLERRM que levanta.
- Regla: DELETE de RSGOS_VGNTES_NITS (RVN_NMRO_ITEM), RSGOS_VGNTES_NVLOR (RVNV_NMRO_ITEM), RSGOS_VGNTES_NVDDES (RIVN_NMRO_ITEM), RSGOS_VGNTES_VLRES (RVV_NMRO_ITEM), RSGOS_VGNTES_AVLOR (RVL_NMRO_ITEM), RSGOS_VGNTES_AMPRO (RVA_NMRO_ITEM), SLCTDES_VGNTES (SVI_NMRO_ITEM), RSGOS_VGNTES (RVI_NMRO_ITEM) = :SOLICITUD; COMMIT
- Mensaje: Error en el borrado de los amparos. Valida_retiro..
- Tablas: RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR, RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_AMPRO, SLCTDES_VGNTES, RSGOS_VGNTES
- Origen: VALIDA_RETIRO (fmt:L13897-L13931; doc:L701-L719)
- Nota del clasificador: Borrado de vigentes en retiro total sin amparo básico (Mantis 66956).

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

### RN-NEW-65 (adaptada, integracion, F6)
- Descripción: Para cada registro RAV llama PKG_OPERACION.PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO. Si FECHA_NVDAD < SES_FCHA_INGRSO fuerza RECHAZO := 5. Con rechazo consulta RCHZOS_NVDDES: tipo 'E' muestra 'No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION (sin levantar) y termina; otro tipo pregunta 'Desea Continuar ?' y luego 'Desea Rechazar la novedad ? ' (Sí: BUSCAR_CERTIFICADO + INSERTA_RECHAZO; No: ejecuta PRC_NOVEDADES). Con certificado nulo: 'Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.'
- Regla: En aumento, por cada concepto se ejecuta PRC_VALIDA_MANUAL; con fecha < SES_FCHA_INGRSO el rechazo es 5. Rechazo tipo 'E': se rechaza con 'No se puede realizar el Aumento de Valor Asegurado. <descripción>'. Otro tipo: continúa solo con parámetro de confirmación 'S'; con p_rechazar_novedad = 'S' se registra el rechazo (INSERTA_RECHAZO); si no, PRC_NOVEDADES.
- Mensaje: No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION | No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION||' Desea Continuar ?' | Desea Rechazar la novedad ? 
- Tablas: RCHZOS_NVDDES
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763; doc:L1500-L1552)
- Nota del clasificador: Alertas Sí/No pasan a parámetros.

### RN-NEW-66 (directa, integracion, F6)
- Descripción: Ejecuta PKG_OPERACION.PRC_NOVEDADES con NOVEDAD_AUMENTO (valor anterior RVL_VLOR, nuevo NUEVO_VALOR, GLOBAL.PERIODO, 'NO','SI') por cada registro. GD527-263 (10/02/2023): si amparo '01' y concepto '01' (canon) llama PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP con los mismos parámetros más V_RLZO_AMNTO_CP, para aumentar automáticamente la cláusula penal. Un mensaje con 'restringido' se muestra informativo; un mensaje en la rama sin rechazo es error que levanta.
- Regla: :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '01' -> PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(...)
- Mensaje: -
- Tablas: -
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: PRC_NOVEDADES de aumento y PRC_RLZAR_AMNTO_CP para canon del amparo '01' (GD527-263).

### RN-NEW-67 (directa, persistencia, F6)
- Descripción: En módulo '3' tras validar el siniestro: FECHA = primer día del GLOBAL.PERIODO; UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - RVL_VLOR + NUEVO_VALOR por fecha, ramo y siniestro; si no actualiza filas inserta en AJSTES_SNSTROS (ajustador = usuario, honorarios 0, valor = NUEVO_VALOR - RVL_VLOR). Cualquier error se reporta como falta de permiso para aumentos desde indemnizaciones.
- Regla: UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - :RVL_VLOR + :NUEVO_VALOR WHERE AJS_FCHA_AJSTE = FECHA AND AJS_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND AJS_NMRO_SNSTRO = SINIESTRO; SQL%NOTFOUND -> INSERT INTO AJSTES_SNSTROS (AJS_FCHA_AJSTE, AJS_CDGO_AJSTDOR, AJS_RAM_CDGO, AJS_NMRO_SNSTRO, AJS_VLOR_AJSTE, AJS_VLOR_HNRRIOS, AJS_USRIO, AJS_FCHA_MDFCCION)
- Mensaje: El usuario no tiene permiso para realizar aumentos desde indemnizaciones.
- Tablas: AJSTES_SNSTROS
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662; doc:L720-L763)
- Nota del clasificador: Ajuste de siniestro en AJSTES_SNSTROS (módulo '3'). El mensaje de permiso oculta cualquier error.

### RN-NEW-68 (directa, auditoria, F6)
- Descripción: En el aumento, cuando hubo rechazo no bloqueante y ENTRO = 0, se llama insertar_auditoria('RSGOS_VGNTES_NVDDES', ..., GLOBAL.NOVEDAD_INGRESO, ..., 'RIVN_VLOR_DFRNCIA', RVL_VLOR, NUEVO_VALOR, ..., 'Pasa el límite permitido', MENSAJE). Registra el tipo de novedad de ingreso en lugar de aumento.
- Regla: ENTRO = 0 -> insertar_auditoria('RSGOS_VGNTES_NVDDES', to_char(sysdate), :AMP.APR_CDGO_AMPRO, ..., :GLOBAL.NOVEDAD_INGRESO, ..., 'Pasa el límite permitido', MENSAJE)
- Mensaje: -
- Tablas: RSGOS_VGNTES_NVDDES
- Origen: AUMENTO_SEGURO (fmt:L7210-L7662)
- Nota del clasificador: H: la auditoría registra NOVEDAD_INGRESO en lugar de aumento; decisión pendiente de la persona.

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

### RN-NEW-71 (directa, persistencia, F9)
- Descripción: Al final llama INMUEBLE(solicitud, fecha con hora, ciudad, dirección, teléfono, estrato, mensaje, usuario, amparo, ramo, póliza, clase, NOVEDAD_CAMBIO, ASEGURADO, área) con los datos de DRC y, sin mensaje, PRC_GRABA_NOVEDAD(07) + COMMIT, 'Cambio de Inmueble Realizado.' y cierra PAGE_2 (DRC.APLICAR cierra PAGE_3). Con mensaje: error que levanta. Cierra con NEXT_ITEM y limpia GLOBAL.DIRECCION.
- Regla: INMUEBLE(:SOLICITUD,FECHA_NOVEDAD,:DRC.DIV_PLTCA_INMBLE,:DRC.DIRECCION,:DRC.TELEFONO,:DRC.ESTRATO_INMBLE,MENSAJE,...,:GLOBAL.NOVEDAD_CAMBIO,ASEGURADO,:DRC.DI_AREA); MENSAJE IS NULL -> PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CAMBIO); COMMIT
- Mensaje: Cambio de Inmueble Realizado. | Error grabando la novedad.  
- Tablas: PD_NOVEDADES_SEGURO
- Origen: CAMBIO_INMUEBLE (fmt:L4814-L5521; doc:L857-L883)
- Nota del clasificador: INMUEBLE con novedad 07 y PRC_GRABA_NOVEDAD(07).

### RN-NEW-74 (directa, persistencia, F8)
- Descripción: Mantis 52546 (GGM 10/02/2017): cuenta registros en RSGOS_VGNTES_CNTRTOS y DTLLE_DCMNTOS_SNSTRO de la solicitud. Con exactamente un contrato actualiza RVC_NMRO_PLZA y, si hay documentos de siniestro, DDS_NMRO_PLZA a la nueva póliza. Con más de uno: error que levanta. Con cero no hace nada.
- Regla: EXISTE_CNTRTO = 1 -> UPDATE RSGOS_VGNTES_CNTRTOS SET RVC_NMRO_PLZA = :NUEVA_AGENCIA WHERE RVC_NMRO_ITEM = :SOLICITUD; UPDATE DTLLE_DCMNTOS_SNSTRO SET DDS_NMRO_PLZA = :NUEVA_AGENCIA (si EXISTE_DCMNTOS > 0); EXISTE_CNTRTO > 1 -> error
- Mensaje: Error. Existe más de un registro en la información del contrato. | Error al actualizar rsgos_vgntes_cntrtos para 
- Tablas: RSGOS_VGNTES_CNTRTOS, DTLLE_DCMNTOS_SNSTRO
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Actualiza contratos y documentos de siniestro a la nueva póliza (Mantis 52546).

### RN-NEW-75 (directa, persistencia, F8)
- Descripción: GD-514 (SPPC 23/09/2021): copia los últimos límites de indemnización ('I') y de cobertura ('C') en meses de HIST_LIMITES_COB_INDEM (último HST_FCHA_ACT; 0 si no existe) y los inserta con la nueva póliza y SYSDATE.
- Regla: INSERT INTO HIST_LIMITES_COB_INDEM VALUES (:SOLICITUD, :NUEVA_AGENCIA, 'I', V_LIMITE, NULL, NULL, SYSDATE); ... 'C', V_COBER ...
- Mensaje: Error actualizando el límite de la póliza2.
- Tablas: HIST_LIMITES_COB_INDEM
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Copia de límites históricos a la nueva póliza (GD-514).

### RN-NEW-76 (directa, estado, F8)
- Descripción: Si la solicitud tiene novedad jurídica (siniestrada) informa que se actualizará siniestros con la nueva póliza y por cada deuda de arrendamiento en estado '01' o '03' (DDAS_VGNTES_ARRNDMNTOS): registra auditoría con INSERTAR_REGISTRO, calcula el nuevo estado de pago (siniestro '02' con pago '04' pasa a '01'; '05' con '02' pasa a '04'; '01' con '02' pasa a '00'), actualiza SNA_NMRO_PLZA en AVSOS_SNSTROS y DAR_NMRO_PLZA en DDAS_ARRNDTRIOS, y levanta la suspensión '21' (SSN_FCHA_LVNTE_SSPNSION := SYSDATE).
- Regla: Juridico = 1 -> FOR cada DVA_FCHA_MRA de DDAS_VGNTES_ARRNDMNTOS con DVA_ESTDO IN ('01','03'): UPDATE AVSOS_SNSTROS SET SNA_NMRO_PLZA = :NUEVA_AGENCIA; UPDATE DDAS_ARRNDTRIOS SET DAR_NMRO_PLZA = :NUEVA_AGENCIA; UPDATE SSPNSNES_SNSTROS SET SSN_FCHA_LVNTE_SSPNSION = SYSDATE WHERE SSN_CDGO_SSPNSION = '21'
- Mensaje: La solicitud se encuentra siniestrada. El sistema actualizará en siniestros con la póliza a la cual están haciendo la cesión. | Error actualizando la póliza en avsos_snstros. | Error actualizando la póliza en ddas_arrndtrios. | Error actualizando el levante de la suspensión. | Error consultando el estado de pago del siniestro 
- Tablas: DDAS_VGNTES_ARRNDMNTOS, AVSOS_SNSTROS, DDAS_ARRNDTRIOS, SSPNSNES_SNSTROS
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Solicitud siniestrada: actualiza siniestros y deudas con la nueva póliza y levanta suspensión '21'. El aviso inicial pasa al resultado.

### RN-NEW-77 (directa, calculo, F8)
- Descripción: PRC_VALIDA_ORDEN(siniestro) determina si existe otra suspensión no levantada distinta de la del retiro: recorre SSPNSNES_SNSTROS (código distinto de '21' y sin fecha de levante, Mantis 56370) por fecha y compara con VLQ_FCHA_MDFCCION de las liquidaciones de origen 'O'; devuelve RESULTADO 'S' o 'N' y la última fecha de suspensión. Si no hay suspensiones devuelve 'N'. En CESION_CONTRATO, con 'S' deja el pago en '02' y avisa que el siniestro está suspendido por otra causal y no se activarán los pagos.
- Regla: PRC_VALIDA_ORDEN(V_SNSTRO,EXISTE,FECHA_SUSPENSO); EXISTE = 'S' -> UPDATE AVSOS_SNSTROS SET SNA_ESTDO_PGO = '02'
- Mensaje: El siniestro se encuentra suspendido por otra causal que no es el retiro del seguro, no se activaran los pagos.
- Tablas: SSPNSNES_SNSTROS, AVSOS_SNSTROS, VLRES_LQDCION, LQDCNES_DTLLE
- Origen: PRC_VALIDA_ORDEN | CESION_CONTRATO (fmt:L13594-L13661; fmt:L5526-L6528)
- Nota del clasificador: Detecta suspensión distinta al retiro (Mantis 56370). Confianza media.

### RN-NEW-78 (directa, integracion, F8)
- Descripción: Si no hay otra suspensión (EXISTE != 'S') y el mes del retiro del básico no es el del período de pago (PKG_SINIESTROS.FUN_FECHA_PAGO / FECHA_RETIRO_SEG): para siniestros en estado '01' o '02' con pago distinto de '03' calcula el rango FECHA_DESDE..FECHA_HASTA (desde el último LQT_FCHA_HSTA de liquidación en estado '03' más un día) y, si hay rango, genera liquidación con PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO ('Se genera liquidación por cesión de contrato para reactivar el pago') y pone SNA_ESTDO_PGO = '01'. Después reactiva liquidaciones '02' a '01' con LQT_FCHA_MDFCCION >= FECHA_SUSPENSO. Hay una instrucción break sin comentar en la rama ELSE (depuración).
- Regla: EXISTE != 'S' AND TO_CHAR(V_FECHA_RETIRO,'MMYYYY') != V_PERIODO AND V_ESTADO_SIN IN ('01','02') AND V_ESTADO_PAGO != '03' AND FECHA_DESDE <= FECHA_HASTA -> PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO(...); UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION = '01' WHERE LQT_ESTDO_LQDCION = '02' AND LQT_FCHA_MDFCCION >= FECHA_SUSPENSO
- Mensaje: Error consultando fecha de pago  | Error actualizando el estado de la liquidación a vigente.
- Tablas: LQDCNES_DTLLE, VLRES_LQDCION, LQDCNES, AVSOS_SNSTROS
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Generación de liquidación por cesión. H: queda una instrucción break de depuración sin comentar en la rama ELSE (se omite). Confianza media.

### RN-NEW-79 (directa, validacion_campo, F8)
- Descripción: Tras reactivar el pago consulta LMTES_IND_RSGOS (LIR_LMTE_INDMNZCION) por solicitud y fecha de mora; si es 0 error que levanta; si no, actualiza LIR_NMRO_PLZA a la nueva póliza. También verifica factura negativa con VERIFICAR_FACTURA_N y, si existe ('S'), borra su liquidación con BORRAR_LIQUIDACION_NEG para que no se cobre a la nueva póliza.
- Regla: SELECT L.LIR_LMTE_INDMNZCION INTO V_LIMITE FROM LMTES_IND_RSGOS L WHERE LIR_NMRO_ITEM = :SOLICITUD AND LIR_FCHA_MRA = FECHA_MORA; V_LIMITE = 0 | V_TIENE = 'S' -> BORRAR_LIQUIDACION_NEG
- Mensaje: No existe límite de pagos para la solicitud y fecha de Mora | Error actualizando el límite de la póliza. | Error registrando factura negativa. 
- Tablas: LMTES_IND_RSGOS
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Límite de indemnización y factura negativa tras reactivar el pago.

### RN-NEW-80 (directa, integracion, F8)
- Descripción: Ingreso del básico en la nueva póliza: la fecha es la de ingreso del riesgo (fecha_ingreso_seg) con hora fija 01:09:00; prepara certificado con certificados(...) para el período de GLOBAL.PERIODO (error de certificados es mensaje que levanta) y por cada registro RAV llama PRC_NOVEDADES con novedad de ingreso, tasa especial 'SI' y valor anterior 0, seguido de CESION_CON. Mensaje con 'restringido' es informativo; otro mensaje es error que levanta. Si falla fecha_ingreso_seg: 'No se encuentra la fecha de ingreso de la solicitud al riesgo. No se puede realizar la Cesión de Contrato.'
- Regla: FECHA_NOVEDAD := TO_DATE(DIA||'/'||MES||'/'||AÑO||' 01:09:00','DD/MM/YYYY HH:MI:SS'); PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD, POLIZA, ..., FECHA_NOVEDAD, :AMP.APR_CDGO_AMPRO, :RVL_CNCPTO_VLOR, 0, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDAD_INGRESO, ENTRO, ..., 'SI','SI', :GLOBAL.PERIODO, ...); CESION_CON(...)
- Mensaje: No se encuentra la fecha de ingreso de la solicitud al riesgo. No se puede realizar la Cesión de Contrato.
- Tablas: CRTFCDOS
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Ingreso del básico en la nueva póliza. Hora fija 01:09:00 y tasa especial 'SI' deben ser configurables.

### RN-NEW-81 (directa, calculo, F8)
- Descripción: CESION_CON: obtiene el IVA vigente de PRMTROS (PAR_CDGO '4', PAR_MDLO '6', PAR_VLOR1 '01', última PAR_FCHA_CREACION) y la tasa del amparo en TRFA_AMPROS_PRDCTO (tipo de póliza 'C'); sin ellos devuelve mensaje y ROLLBACK. Si el tipo de porcentaje de la tarifa es 'V' (asistencia) y la póliza destino (:NUEVA_AGENCIA) tiene POL_ASSTNCIA nulo o 'N', rechaza. Llama PKG_OPERACION.PRC_LIQUIDACION y PRC_CALCULAR_RETROACTIVIDAD con la fecha de retiro.
- Regla: V_TIPO_PORC = 'V' AND (V_ASISTENCIA IS NULL OR V_ASISTENCIA = 'N') | TASAS%NOTFOUND | NO_DATA_FOUND IVA
- Mensaje: Debe retirar el amparo de asistencia. La póliza a la cual va a cesionar no tiene convenio de asistencia para emergencias domiciliarias. | ERROR EN LA BUSQUEDA DEL IVA -1 | ERROR EN LA BUSQUEDA DEL IVA -2 | ERROR EN LA TASA DEL AMPARO 
- Tablas: PRMTROS, TRFA_AMPROS_PRDCTO, PLZAS
- Origen: CESION_CON (fmt:L8885-L9217; doc:L790-L856)
- Nota del clasificador: IVA y tasa del amparo; amparo de asistencia exige convenio en la póliza destino. Constantes de PRMTROS ('4','6','01') configurables.

### RN-NEW-82 (directa, persistencia, F8)
- Descripción: CESION_CON registra la novedad de cesión: UPDATE RSGOS_VGNTES_NVDDES sumando RETRO_NETA al valor (tipo = novedad de cesión, fecha = FECHA_NOVEDAD, con fecha de modificación 01/período 05:01:00) y si no hay fila la inserta con RETRO_NETA. Luego guarda la prima retroactiva con tipo '12' (fecha 01/período 02:01:00) por RETRO_NETA - RETRO_NETA_ANT (omite el caso RETRO_NETA = 0 con concepto '01') y suma esa diferencia en CRTFCDOS (prima neta, total e IVA). Los errores hacen ROLLBACK y devuelven mensaje.
- Regla: UPDATE RSGOS_VGNTES_NVDDES SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + RETRO_NETA ... RIVN_TPO_NVDAD = NOVEDAD AND RIVN_FCHA_NVDAD = FECHA_NOVEDAD; SQL%NOTFOUND -> INSERT INTO RSGOS_VGNTES_NVDDES (...); RIVN_TPO_NVDAD = '12'; UPDATE CRTFCDOS SET CER_VLOR_PRMA_NTA = CER_VLOR_PRMA_NTA - RETRO_NETA_ANT + RETRO_NETA, CER_VLOR_PRMA_TTAL, CER_VLOR_IVA
- Mensaje: ERROR ACTUALIZANDO RSGOS VGNTES NVDDES | NO INSERTO | ERROR INSERTANDO RETROACTIVIDAD DEL AMPARO. | ERROR EN LA ACTUALIZACION DE CERTIFICADOS | ERROR INSERTANDO CUOTAS DEL AMPARO.
- Tablas: RSGOS_VGNTES_NVDDES, CRTFCDOS
- Origen: CESION_CON (fmt:L8885-L9217; doc:L790-L856)
- Nota del clasificador: Novedad de cesión y retroactividad en RSGOS_VGNTES_NVDDES y CRTFCDOS.

### RN-NEW-84 (directa, integracion, F8)
- Descripción: Ingreso de amparos adicionales vigentes (APR_ESTDO_AMPRO = 'V', tipo 'A') en la nueva póliza con los últimos valores históricos (excepto '02' y '03') y la fecha de ingreso original del amparo (REN_TPO_NVDAD = '01'; si falta: error). Para el anexo con tarificación externa (hogar): la fecha es el primer día del período, no se ingresa si la solicitud está siniestrada y se valida con PRC_VALIDA_MANUAL (rechazo 73 se ignora, Mantis 43578; otro rechazo detiene el amparo); luego se conserva la fecha de ingreso del básico. Cada valor se ingresa con PRC_NOVEDADES y se copian las cuotas con INGRESA_CUOTAS_AMPARO.
- Regla: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND APR_ESTDO_AMPRO = 'V'; TARIFACION = 'S' AND Juridico = 1 -> EXIT; RECHAZO = 73 -> RECHAZO := NULL
- Mensaje: NO se encontro fecha de ingreso del amparo 
- Tablas: AMPROS_PRDCTO, RSGOS_RCBOS_AVLOR, RSGOS_RCBOS_NVDAD
- Origen: CESION_CONTRATO (fmt:L5526-L6528; doc:L790-L856)
- Nota del clasificador: Ingreso de adicionales vigentes en la nueva póliza; rechazo 73 ignorado (Mantis 43578). Confianza media.

### RN-NEW-85 (directa, persistencia, F8)
- Descripción: INGRESA_CUOTAS_AMPARO copia a la nueva póliza las cuotas (REN_TPO_NVDAD = '11') de la póliza anterior cuando la fecha de la cuota o de modificación es posterior o igual al período (comparación de texto MMYYYY); inserta en RSGOS_VGNTES_NVDDES con tipo '11' y USER. Ignora duplicados. La comparación MMYYYY como texto no respeta el orden cronológico entre años.
- Regla: TO_CHAR(PRIMERA_CUOTA,'MMYYYY') >= P_PERIODO OR TO_CHAR(SEGUNDA_CUOTA,'MMYYYY') >= P_PERIODO -> INSERT INTO RSGOS_VGNTES_NVDDES VALUES (PRIMERA_CUOTA,P_AMPARO,P_RAM_CDGO,P_SOLICITUD,P_POLIZA,P_CLSE_PLZA,'11',CUOTA,SEGUNDA_CUOTA,USER)
- Mensaje: Error insertando la cuota de amparos adicionales para la nueva póliza 
- Tablas: RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES
- Origen: INGRESA_CUOTAS_AMPARO (fmt:L12087-L12133; doc:L790-L856)
- Nota del clasificador: H: compara MMYYYY como texto, sin orden cronológico entre años; decisión pendiente de la persona.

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

### RN-NEW-90 (directa, auditoria, F17,F13)
- Descripción: PRE-INSERT de DIR asigna DI_USRIO = P_CODIGO_USUARIO y DI_FCHA_MDFCCION = SYSDATE antes de insertar.
- Regla: :DIR.DI_USRIO := :PARAMETER.P_CODIGO_USUARIO; :DIR.DI_FCHA_MDFCCION := SYSDATE
- Mensaje: -
- Tablas: DIRECCIONES
- Origen: PRE-INSERT (DIR) (fmt:L1881-L1911; doc:L1021-L1109)
- Nota del clasificador: Usuario y fecha de modificación de la dirección. El usuario pasa a parámetro.

### RN-NEW-91 (directa, persistencia, F17,F13)
- Descripción: Commit implícito del bloque DIR (tabla base DIRECCIONES filtrada por DI_TPO_DRCCION = 'R'; permiso INSERT = Sí): inserta una dirección de riesgo con los campos del bloque.
- Regla: INSERT INTO DIRECCIONES (DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_USRIO, DI_SOLICITUD, DI_TPO_DRCCION, DI_FCHA_MDFCCION, DI_EXTNSION)
- Mensaje: -
- Tablas: DIRECCIONES
- Origen: Commit implicito del bloque DIR (doc:L1021; fmt:L1881-L1911)
- Nota del clasificador: Inserción de la dirección de riesgo (DIRECCIONES tipo 'R').

### RN-NEW-92 (directa, persistencia, F17,F13)
- Descripción: Commit implícito del bloque DIR: el permiso UPDATE está habilitado sobre DIRECCIONES (tipo 'R'). No hay trigger de UPDATE; DELETE y QUERY no están permitidos.
- Regla: UPDATE DIRECCIONES SET DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_EXTNSION WHERE DI_SOLICITUD = :DIR.DI_SOLICITUD AND DI_TPO_DRCCION = 'R'
- Mensaje: -
- Tablas: DIRECCIONES
- Origen: Commit implicito del bloque DIR (doc:L1021)
- Nota del clasificador: Actualización de la dirección de riesgo por permiso del bloque. Confianza baja: la forma no tiene trigger de UPDATE.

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
-- fuente: ORGSNVDDES_CLEAN.fmt L2917-L2924 | POST-CHANGE (SES.DIV_PLTCA)
BEGIN
:GLOBAL.UPD_DIR := '1';
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('2. '||SQLERRM,'E',TRUE);
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L3070-L3076 | POST-CHANGE (SES.SES_DRCCION)
BEGIN
  :GLOBAL.UPD_DIR := '1';
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('1. '||SQLERRM,'E',TRUE);
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L3097-L3103 | POST-CHANGE (SES.ESTRTO)
BEGIN
:GLOBAL.UPD_DIR := '1';
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('3. '||SQLERRM,'E',TRUE);
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L3121-L3127 | POST-CHANGE (SES.DI_AREA)
BEGIN
  :GLOBAL.UPD_DIR := '1';
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('4  '||SQLERRM,'E',TRUE);
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L2947-L2949 | PRE-TEXT-ITEM (SES.SES_DRCCION)
:DIRECCION2 := :SES_DRCCION;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L2768-L2785 | WHEN-VALIDATE-ITEM (SES.SES_DSTNO_INMBLE)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SES_DSTNO_INMBLE;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value            /* MOD: Value to be validated              */
     ,:MEAN_DSTNO_INMBLE    /* MOD: Domain meaning                     */
     ,'DESTINO_INMUEBLE'         );  /* IN : Reference codes domain             */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :MEAN_DSTNO_INMBLE := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L2838-L2856 | WHEN-VALIDATE-ITEM (SES.SES_TPO_INMBLE)
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SES_TPO_INMBLE;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value            /* MOD: Value to be validated              */
     ,:MEAN_TPO_INMBLE    /* MOD: Domain meaning                     */
     ,'TIPO_INMUEBLE'         );  /* IN : Reference codes domain             */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :MEAN_TPO_INMBLE := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L13723-L13826 | PRC_GRABA_NOVEDAD
PROCEDURE PRC_GRABA_NOVEDAD(P_NOVEDAD   VARCHAR2) IS
      
V_VALOR        NUMBER;
V_POLIZA       NUMBER;

BEGIN
	IF P_NOVEDAD = '01' OR P_NOVEDAD = '05' THEN
	  GO_BLOCK('RAV');
    GO_RECORD('1'); 
    LOOP
      IF :NUEVO_VALOR > 0 THEN			
	      BEGIN
		      INSERT INTO PD_NOVEDADES_SEGURO
	           (SECUENCIA,SOLICITUD,POLIZA,NOVEDAD,CONCEPTO,VALOR_NUEVO,FECHA_NOVEDAD,FECHA_CREACION,USUARIO_CREACION, ESTADO)
	          VALUES(SEQ_NVDDES_SEGURO.NEXTVAL,:SOLICITUD,:SES_NMRO_PLZA,P_NOVEDAD,:RVL_CNCPTO_VLOR,:NUEVO_VALOR,:FECHA_NVDAD,SYSDATE,:PARAMETER.P_CODIGO_USUARIO,'A');
	      EXCEPTION
	  	    WHEN OTHERS THEN
	  	      MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
	      END;
      END IF;
    		    
      IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
        EXIT;
      ELSE
        NEXT_RECORD;
      END IF; 
      
  	END LOOP;
    GO_BLOCK('SLC');
    DO_KEY('NEXT_ITEM');
    GO_BLOCK('SLC');
	ELSIF P_NOVEDAD IN ('02','04','06','07') THEN
    GO_BLOCK('RAV');
    GO_RECORD('1'); 
    LOOP
      IF :RVL_VLOR != :NUEVO_VALOR THEN			
	      BEGIN
		      INSERT INTO PD_NOVEDADES_SEGURO
	           (SECUENCIA,SOLICITUD,POLIZA,NOVEDAD,CONCEPTO,VALOR_NUEVO,FECHA_NOVEDAD,FECHA_CREACION,USUARIO_CREACION, ESTADO)
	          VALUES(SEQ_NVDDES_SEGURO.NEXTVAL,:SOLICITUD,:SES_NMRO_PLZA,P_NOVEDAD,:RVL_CNCPTO_VLOR,:NUEVO_VALOR,:FECHA_NVDAD,SYSDATE,:PARAMETER.P_CODIGO_USUARIO,'A');
	      EXCEPTION
	  	    WHEN OTHERS THEN
	  	      MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
	      END;
	    END IF;
    	
    	IF P_NOVEDAD IN ('06','02','07')  THEN
    		IF P_NOVEDAD = '06' THEN
    			V_POLIZA := :NUEVA_AGENCIA;
    		ELSE
    			V_POLIZA := :SES_NMRO_PLZA;
    		END IF;
    		
    		IF :RVL_VLOR != :NUEVO_VALOR THEN	
    			V_VALOR := :NUEVO_VALOR;
    		ELSE
    			IF P_NOVEDAD = '02' THEN
    			  V_VALOR := :NUEVO_VALOR;
    			ELSE
    				V_VALOR := 0;
    		  END IF;
    		END IF;
    		
    	  BEGIN
		      INSERT INTO PD_NOVEDADES_SEGURO
	           (SECUENCIA,SOLICITUD,POLIZA,NOVEDAD,CONCEPTO,VALOR_NUEVO,FECHA_NOVEDAD,FECHA_CREACION,USUARIO_CREACION, ESTADO)
	          VALUES(SEQ_NVDDES_SEGURO.NEXTVAL,:SOLICITUD,V_POLIZA,P_NOVEDAD,:RVL_CNCPTO_VLOR,V_VALOR,:FECHA_NVDAD,SYSDATE,:PARAMETER.P_CODIGO_USUARIO,'A');
	      EXCEPTION
	  	    WHEN OTHERS THEN
	  	      MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
	      END;
      END IF;
	    
      IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
        EXIT;
      ELSE
        NEXT_RECORD;
      END IF; 
      
  	END LOOP;
    GO_BLOCK('SLC');
    DO_KEY('NEXT_ITEM');
    GO_BLOCK('SLC');
  ELSIF P_NOVEDAD = '03' OR P_NOVEDAD = '09' OR P_NOVEDAD = '10' OR P_NOVEDAD = '17' THEN
  	IF P_NOVEDAD = '03' OR P_NOVEDAD = '17' THEN
  		V_VALOR := 0;
  	ELSIF P_NOVEDAD = '09' THEN
  		V_VALOR := :DEVOLUCION;
  	ELSE
  		V_VALOR := :DEVOLUCION_POL;
  	END IF;
  	
  	BEGIN
		  INSERT INTO PD_NOVEDADES_SEGURO
	        (SECUENCIA,SOLICITUD,POLIZA,NOVEDAD,CONCEPTO,VALOR_NUEVO,FECHA_NOVEDAD,FECHA_CREACION,USUARIO_CREACION, ESTADO)
	      VALUES(SEQ_NVDDES_SEGURO.NEXTVAL,:SOLICITUD,:SES_NMRO_PLZA,P_NOVEDAD,'01',V_VALOR,:FECHA_NVDAD,SYSDATE,:PARAMETER.P_CODIGO_USUARIO,'A');
	  EXCEPTION
	    WHEN OTHERS THEN
	      MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
	  END;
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

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L8825-L8847 | SUSPENSION
PROCEDURE SUSPENSION (RAMO IN VARCHAR2,
                      SOLICITUD IN NUMBER,
                      AMPARO IN VARCHAR2) IS
                      
 MENSAJE     VARCHAR2(1000):=NULL;
 SUBCADENA   VARCHAR2(30);

BEGIN
  SUSPENSION_PAGOS_RETIRO(RAMO,SOLICITUD,AMPARO,MENSAJE,:PARAMETER.P_CODIGO_MODULO,
                          :PARAMETER.P_CODIGO_USUARIO);
  IF MENSAJE IS NOT NULL THEN
    SUBCADENA := SUBSTR(MENSAJE,1,3);
    IF  SUBCADENA = ' Ad' THEN
      MOSTRAR_MENSAJE (MENSAJE,'E',TRUE);
      COMMIT;
    ELSE
      MOSTRAR_MENSAJE (MENSAJE,'E',TRUE);
    END IF;
  ELSE
    COMMIT;
  END IF;
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L12025-L12082 | DEVOLUCION
PROCEDURE DEVOLUCION (SOLICITUD   NUMBER,
                      POLIZA      NUMBER, 
                      RAMO        VARCHAR2, 
                      AMPARO      VARCHAR2,
                      PERIODO     VARCHAR2,
                      CERTIFICADO NUMBER) IS
DEVOLUCION   NUMBER;
AMPAROS      VARCHAR2(100);

BEGIN
  SELECT COUNT(REN_NMRO_ITEM)
    INTO DEVOLUCION
     FROM RSGOS_RCBOS_NVDAD
   WHERE REN_CDGO_AMPRO = AMPARO
     AND REN_NMRO_ITEM  = SOLICITUD
     AND REN_NMRO_PLZA  = POLIZA
     AND REN_CLSE_PLZA  = '00'
     AND REN_RAM_CDGO   = '12'
     AND REN_TPO_NVDAD  = '09'
     AND TRUNC(REN_FCHA_NVDAD) = TO_DATE('01'||PERIODO,'DDMMYYYY');
  IF NVL(DEVOLUCION,0) > 0 THEN
    BEGIN
      INSERT INTO NVDDES
      SELECT RIVN_FCHA_NVDAD,RIVN_CDGO_AMPRO,RIVN_RAM_CDGO,RIVN_NMRO_ITEM,
             RIVN_NMRO_PLZA,RIVN_CLSE_PLZA,RIVN_TPO_NVDAD,RIVN_VLOR_DFRNCIA,
             RIVN_FCHA_MDFCCION,RIVN_USRIO,CERTIFICADO
        FROM RSGOS_VGNTES_NVDDES
       WHERE RIVN_NMRO_ITEM  = SOLICITUD
         AND RIVN_NMRO_PLZA  = POLIZA
         AND RIVN_CLSE_PLZA  = '00'
         AND RIVN_TPO_NVDAD  = '09'
         AND RIVN_CDGO_AMPRO = AMPARO
         AND TRUNC(RIVN_FCHA_NVDAD) = TO_DATE('01'||PERIODO,'DDMMYYYY');
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        NULL;
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('Error pasando las novedades de devolución. '||sqlerrm,'E',TRUE);
    END;
    BEGIN
      DELETE RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = AMPARO
         AND REN_NMRO_ITEM = SOLICITUD
         AND REN_NMRO_PLZA = POLIZA
         AND REN_CLSE_PLZA = '00'
         AND REN_RAM_CDGO  = '12'
         AND REN_TPO_NVDAD = '09'
         AND TRUNC(REN_FCHA_NVDAD) = TO_DATE('01'||PERIODO,'DDMMYYYY');
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('Error trasladando la devolución. '||sqlerrm,'E',TRUE);    
    END;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error consultando las novedades de devolución. '||sqlerrm,'E',TRUE);
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L13897-L13931 | VALIDA_RETIRO
-- VALIDA QUE HAYA RETIRADO TODOS LOS AMPAROS
PROCEDURE VALIDA_RETIRO IS
	
 
BEGIN 	 
  	DELETE RSGOS_VGNTES_NITS
  	 WHERE RVN_NMRO_ITEM = :SOLICITUD;
  	 
  	DELETE RSGOS_VGNTES_NVLOR
  	 WHERE RVNV_NMRO_ITEM = :SOLICITUD;

  	DELETE RSGOS_VGNTES_NVDDES
  	 WHERE RIVN_NMRO_ITEM = :SOLICITUD;
  	 
  	DELETE RSGOS_VGNTES_VLRES
  	 WHERE RVV_NMRO_ITEM = :SOLICITUD;  	 

  	DELETE RSGOS_VGNTES_AVLOR
  	 WHERE RVL_NMRO_ITEM = :SOLICITUD;

  	DELETE RSGOS_VGNTES_AMPRO
  	 WHERE RVA_NMRO_ITEM = :SOLICITUD;
  	 
    DELETE SLCTDES_VGNTES 
     WHERE SVI_NMRO_ITEM =  :SOLICITUD; 	 
  	 
  	DELETE RSGOS_VGNTES
  	 WHERE RVI_NMRO_ITEM = :SOLICITUD;  	 
    
    COMMIT;
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('Error en el borrado de los amparos. Valida_retiro..'||sqlerrm,'E',TRUE);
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
-- fuente: ORGSNVDDES_CLEAN.fmt L13594-L13661 | PRC_VALIDA_ORDEN
PROCEDURE PRC_VALIDA_ORDEN(P_SNSTRO  NUMBER, RESULTADO OUT VARCHAR2, P_FECHA OUT DATE)  IS


 CURSOR C_DATOS IS
   SELECT SSN.*, SNA_NMRO_ITEM FROM SSPNSNES_SNSTROS SSN, AVSOS_SNSTROS
     WHERE SSN.SSN_NMRO_SNSTRO =  P_SNSTRO
       AND SNA_NMRO_SNSTRO = SSN.SSN_NMRO_SNSTRO
       AND SSN.SSN_CDGO_SSPNSION <> '21'
       AND SSN.SSN_FCHA_LVNTE_SSPNSION IS NULL  -- MANTIS 56370 GGM 01/08/2017
   ORDER BY SSN.SSN_FCHA_SSPNSION;

 CURSOR C_SEGURO(P_SOLICITUD  NUMBER,P_SNSTRO NUMBER) IS 
  SELECT * FROM VLRES_LQDCION, LQDCNES_DTLLE
   WHERE VLQ_NMRO_SLCTUD = P_SOLICITUD
     AND VLQ_ORGEN = 'O'
     AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
     AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
     AND LQT_PRDO = VLQ_PRDO
     AND LQT_SERIE = VLQ_SERIE
     AND LQT_NMRO_SNSTRO = P_SNSTRO
     ORDER BY VLQ_FCHA_MDFCCION;
     
               
R_DATOS     C_DATOS%ROWTYPE; 
R_SEGURO    C_SEGURO%ROWTYPE;   
FECHA       DATE;         
               
BEGIN
  FECHA := TO_DATE('01/01/1990','DD/MM/YYYY');
  OPEN C_DATOS;
  LOOP
    FETCH C_DATOS INTO R_DATOS;               
    IF C_DATOS%NOTFOUND THEN
      IF C_DATOS%ROWCOUNT = 0 THEN
        RESULTADO := 'N';
      END IF;
      EXIT;
    END IF;
       
    IF FECHA != TRUNC(R_DATOS.SSN_FCHA_SSPNSION) THEN
    
    OPEN C_SEGURO(R_DATOS.SNA_NMRO_ITEM,R_DATOS.SSN_NMRO_SNSTRO);
    LOOP
      FETCH C_SEGURO INTO R_SEGURO;               
      IF C_SEGURO%NOTFOUND THEN
        IF C_SEGURO%ROWCOUNT = 0 THEN
          RESULTADO := 'S';
        END IF;
        EXIT;
      END IF;
      
      IF R_SEGURO.VLQ_FCHA_MDFCCION >= R_DATOS.SSN_FCHA_SSPNSION THEN
        RESULTADO := 'S';
      ELSE
        RESULTADO := 'N';
      END IF;
      
    
    END LOOP;
    CLOSE C_SEGURO;
    FECHA    := R_DATOS.SSN_FCHA_SSPNSION;
    P_FECHA  := FECHA;
   END IF;
  END LOOP;
  CLOSE C_DATOS;

END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L8885-L9217 | CESION_CON
PROCEDURE CESION_CON(SOLICITUD     IN NUMBER,
                     POLIZA        IN NUMBER,
                     CLASE_POLIZA  IN VARCHAR2,
                     RAMO          IN VARCHAR2,
                     SUCURSAL      IN VARCHAR2,
                     COMPANIA      IN VARCHAR2,
                     FECHA_NOVEDAD IN OUT DATE,
                     AMPARO        IN VARCHAR2,
                     CONCEPTO      IN VARCHAR2,
                     VALOR_ANT     IN NUMBER,
                     CERTIFICADO   IN NUMBER,
                     VALOR         IN NUMBER,
                     NOVEDAD       IN VARCHAR2,
                     ENTRO         IN NUMBER,
                     MENSAJE       IN OUT VARCHAR2,
                     USUARIO       IN VARCHAR2,
                     PERIODO       IN VARCHAR2,
                     MODULO        IN VARCHAR2) IS

  TASA                NUMBER := 0;
  DESCUENTO           NUMBER := 0;
  VALOR_DESCUENTO     NUMBER(18, 2) := 0;
  VALOR_DESCUENTO_ANT NUMBER(18, 2) := 0;
  FECHA_HORAS         VARCHAR2(1);
  FECHA               DATE;
  TIPO_TASA           VARCHAR2(2);
  CUOTAS              NUMBER := 0;
  MENSAJE2            VARCHAR2(200);
  PRIMA_NETA          NUMBER(18, 2) := 0;
  PRIMA_NETA_ANT      NUMBER(18, 2) := 0;
  PRIMA_TOTAL_ANT     NUMBER(18, 2) := 0;
  PRIMA_TOTAL         NUMBER(18, 2) := 0;
  PRIMA_ANUAL         NUMBER(18, 2) := 0;
  PRIMA_ANUAL_ANT     NUMBER(18, 2) := 0;
  IVA_PRIMA_ANT       NUMBER(18, 2) := 0;
  IVA_PRIMA           NUMBER(18, 2) := 0;
  RETRO_NETA          NUMBER(18, 2) := 0;
  RETRO_ANUAL         NUMBER(18, 2) := 0;
  RETRO_TOTAL         NUMBER(18, 2) := 0;
  IVA_RETRO           NUMBER(18, 2) := 0;
  RETRO_NETA_ANT      NUMBER(18, 2) := 0;
  RETRO_ANUAL_ANT     NUMBER(18, 2) := 0;
  RETRO_TOTAL_ANT     NUMBER(18, 2) := 0;
  IVA_RETRO_ANT       NUMBER(18, 2) := 0;
  IVA                 NUMBER := 0;
  V_TIPO_PORC					VARCHAR2(1);
  V_ASISTENCIA				PLZAS.POL_ASSTNCIA%TYPE;

  
  
  CURSOR TASAS(AMPARO VARCHAR2) IS
    SELECT TAP_TSA_BSCA, TAP_TPO_TSA, TAP_DSCNTO_TMDOR, TAP_NMRO_CUOTAS,TAP_TPO_PRCNTJE_TSA
      FROM TRFA_AMPROS_PRDCTO
     WHERE TAP_CDGO_AMPRO = AMPARO AND TAP_RAM_CDGO = RAMO AND
           TAP_SUC_CDGO = SUCURSAL AND TAP_CIA_CDGO = COMPANIA AND
           TAP_TPO_PLZA = 'C';
BEGIN
  BEGIN
    SELECT PAR_VLOR2
      INTO IVA
      FROM PRMTROS
     WHERE PAR_CDGO = '4' AND PAR_MDLO = '6' AND PAR_VLOR1 = '01' AND
           PAR_FCHA_CREACION =
           (SELECT MAX(PAR_FCHA_CREACION)
              FROM PRMTROS
             WHERE PAR_VLOR1 = '01' AND PAR_MDLO = '6' AND PAR_CDGO = '4');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA -1';
      ROLLBACK;
      RETURN;
    WHEN OTHERS THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA -2';
      ROLLBACK;
      RETURN;
  END;
  OPEN TASAS(AMPARO);
  FETCH TASAS
    INTO TASA, TIPO_TASA, DESCUENTO, CUOTAS,V_TIPO_PORC;
  IF TASAS%NOTFOUND THEN
    MENSAJE := 'ERROR EN LA TASA DEL AMPARO ' || AMPARO || sqlerrm;
    ROLLBACK;
    RETURN;
  END IF;
  CLOSE TASAS;
  
  -- VERIFICA SI EL AMPARO ES DE ASISTENCIA Y SI LA POLIZA NUEVA TIENE CONVENIO
  IF V_TIPO_PORC = 'V' THEN
  	
    BEGIN
  	  SELECT POL_ASSTNCIA
  	    INTO V_ASISTENCIA
  	    FROM PLZAS
  	   WHERE POL_NMRO_PLZA = :NUEVA_AGENCIA;
  	  IF V_ASISTENCIA IS NULL OR V_ASISTENCIA = 'N' THEN
    	   MENSAJE := 'Debe retirar el amparo de asistencia. La póliza a la cual va a cesionar no tiene convenio de asistencia para emergencias domiciliarias.';
    	   ROLLBACK;
    	   RETURN;  	  	
  	  END IF;   
    EXCEPTION
    	 WHEN NO_DATA_FOUND THEN
    	   NULL;
    	 WHEN OTHERS THEN
    	   MENSAJE := 'ERROR CONSULTANDO SI LA POLIZA TIENE ASISTENCIA ';
    	   ROLLBACK;
    	   RETURN;
    END;
  END IF;
  /* EFECTUA LA LIQUIDACION*/
  PKG_OPERACION.PRC_LIQUIDACION(SOLICITUD,
              RAMO,
              POLIZA,
              FECHA_NOVEDAD,
              CLASE_POLIZA,
              AMPARO,
              CONCEPTO,
              0,
              VALOR,
              IVA,
              PERIODO,
              USUARIO,
              PRIMA_NETA_ANT,
              PRIMA_NETA,
              PRIMA_TOTAL_ANT,
              PRIMA_TOTAL,
              PRIMA_ANUAL_ANT,
              PRIMA_ANUAL,
              IVA_PRIMA_ANT,
              IVA_PRIMA,
              DESCUENTO,
              CUOTAS,
              MENSAJE2,
              TASA,
              TIPO_TASA,
              NULL,
              NULL,
              SUCURSAL,
              COMPANIA,
              NOVEDAD);
  IF MENSAJE2 IS NOT NULL THEN
    MENSAJE := MENSAJE2;
    ROLLBACK;
    RETURN;
  END IF;
  --MOSTRAR_MENSAJE('SALE DE LIQUIDACION ','E',FALSE);
  --MOSTRAR_MENSAJE('PRIMA NETA ANT '||TO_CHAR(PRIMA_NETA_ANT),'E',FALSE);
  --MOSTRAR_MENSAJE('PRIMA NETA '||TO_CHAR(PRIMA_NETA),'E',FALSE);
  -- verificar si la fecha de la novedad es anterior  a la del periodo actual, para calcular
  -- la prima retroactiva.
  
  -- MANTIS 60827 COMO SE ADICIONO LA VALIDACION DE NO CEDER UN RIESGO A UNA POLIZA NUEVA SIEMPRES Y CUANDO SE RETIRE EN EL MISMO MES DE LA CESION
  -- NO HAY NECESIDAD DE CAMBIAR LA FECHA QUE SE ENVIA EN EL CALCULO DE LA RETROACTIVIDAD SIEMPRES E EENVIA LA FECHA DE RETIRO.
  -- GGM 04/01/2018	
  
  PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD(FECHA_NOVEDAD,
                          PERIODO,
                          PRIMA_NETA,
                          PRIMA_ANUAL,
                          PRIMA_TOTAL,
                          IVA_PRIMA,
                          PRIMA_NETA_ANT,
                          PRIMA_ANUAL_ANT,
                          PRIMA_TOTAL_ANT,
                          IVA_PRIMA_ANT,
                          VALOR_DESCUENTO,
                          VALOR_DESCUENTO_ANT,
                          RETRO_NETA,
                          RETRO_ANUAL,
                          RETRO_TOTAL,
                          IVA_RETRO,
                          RETRO_NETA_ANT,
                          RETRO_ANUAL_ANT,
                          RETRO_TOTAL_ANT,
                          IVA_RETRO_ANT,
                          MODULO,
                          'NO',
                          TIPO_TASA,
                          MENSAJE2);
  IF MENSAJE2 IS NOT NULL THEN
    MENSAJE := MENSAJE2;
    ROLLBACK;
    RETURN;
  END IF;
  --MOSTRAR_MENSAJE('SALE DE CALCULAR RETRO ','E',FALSE);
  --MOSTRAR_MENSAJE('RETRO NETA ANT '||TO_CHAR(RETRO_NETA_ANT),'E',FALSE);
  --MOSTRAR_MENSAJE('RETRO NETA '||TO_CHAR(RETRO_NETA),'E',FALSE);

  /* INSERTA LA NOVEDAD DE CESION*/
  BEGIN
    FECHA := TO_DATE('01' || '/' || SUBSTR(PERIODO, 1, 2) || '/' ||
                     SUBSTR(PERIODO, 3, 4) || ' ' || '05:01:00',
                     'DD/MM/YYYY HH:MI:SS');
    UPDATE RSGOS_VGNTES_NVDDES
       SET RIVN_VLOR_DFRNCIA  = RIVN_VLOR_DFRNCIA + RETRO_NETA,
           RIVN_FCHA_MDFCCION = FECHA,
           RIVN_USRIO         = USUARIO
     WHERE RIVN_NMRO_ITEM = SOLICITUD AND RIVN_NMRO_PLZA = POLIZA AND
           RIVN_CLSE_PLZA = CLASE_POLIZA AND RIVN_RAM_CDGO = RAMO AND
           RIVN_CDGO_AMPRO = AMPARO AND RIVN_TPO_NVDAD = NOVEDAD AND
           RIVN_FCHA_NVDAD = FECHA_NOVEDAD;
  EXCEPTION
    WHEN OTHERS THEN
      MENSAJE := 'ERROR ACTUALIZANDO RSGOS VGNTES NVDDES ' || SQLERRM;
      ROLLBACK;
      RETURN;
  END;
  IF SQL%NOTFOUND THEN
    BEGIN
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
        (FECHA_NOVEDAD,
         AMPARO,
         RAMO,
         SOLICITUD,
         POLIZA,
         CLASE_POLIZA,
         NOVEDAD,
         RETRO_NETA,
         FECHA,
         USUARIO);
      IF SQL%NOTFOUND THEN
        MENSAJE := 'NO INSERTO';
      END IF;
    EXCEPTION
      WHEN no_data_found THEN
        MENSAJE := 'No datos';
        ROLLBACK;
        RETURN;
      WHEN TOO_MANY_ROWS THEN
        MENSAJE := 'Error varias filas';
        ROLLBACK;
        RETURN;
      WHEN value_error THEN
        MENSAJE := 'Error en datos';
        ROLLBACK;
        RETURN;
        --      WHEN dup_val_on_index THEN
      --           MENSAJE:='Error Valor Duplicado.';
      --           ROLLBACK;
      --           RETURN;
      WHEN cursor_already_open THEN
        MENSAJE := 'Error cursor ya existe';
        ROLLBACK;
        RETURN;
        --      WHEN OTHERS THEN
      --           MENSAJE:='Solamente se puede ingresar una novedad por periodo1';
      --           ROLLBACK;
      --           RETURN;
    END;
  END IF;
  /*                   GUARDA LA PRIMA RETROACTIVA                    */
  IF RETRO_NETA = 0 AND CONCEPTO = '01' THEN
    NULL;
  ELSE
    BEGIN
      FECHA := TO_DATE('01' || '/' || SUBSTR(PERIODO, 1, 2) || '/' ||
                       SUBSTR(PERIODO, 3, 4) || ' ' || '02:01:00',
                       'DD/MM/YYYY HH:MI:SS');
      UPDATE RSGOS_VGNTES_NVDDES
         SET RIVN_VLOR_DFRNCIA  = RIVN_VLOR_DFRNCIA - RETRO_NETA_ANT +
                                  RETRO_NETA,
             RIVN_FCHA_MDFCCION = FECHA
       WHERE RIVN_NMRO_ITEM = SOLICITUD AND RIVN_NMRO_PLZA = POLIZA AND
             RIVN_CLSE_PLZA = CLASE_POLIZA AND RIVN_RAM_CDGO = RAMO AND
             RIVN_CDGO_AMPRO = AMPARO AND RIVN_TPO_NVDAD = '12' AND
             TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA);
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
           AMPARO,
           RAMO,
           SOLICITUD,
           POLIZA,
           CLASE_POLIZA,
           '12',
           RETRO_NETA - RETRO_NETA_ANT,
           FECHA,
           USUARIO);
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        MENSAJE := 'ERROR INSERTANDO RETROACTIVIDAD DEL AMPARO.' || ' ' ||SQLERRM;
        ROLLBACK;
        RETURN;
    END;
  END IF;
  /*          SUMA EN CERTIFICADO LA PRIMA RETROACTIVA               */
  BEGIN
    UPDATE CRTFCDOS
       SET CER_VLOR_PRMA_NTA  = CER_VLOR_PRMA_NTA - RETRO_NETA_ANT +
                                RETRO_NETA,
           CER_VLOR_PRMA_TTAL = CER_VLOR_PRMA_TTAL - RETRO_TOTAL_ANT +
                                RETRO_TOTAL,
           CER_VLOR_IVA       = CER_VLOR_IVA - IVA_RETRO_ANT + IVA_RETRO
     WHERE CER_NMRO_CRTFCDO = CERTIFICADO AND CER_NMRO_PLZA = POLIZA AND
           CER_CLSE_PLZA = CLASE_POLIZA AND CER_RAM_CDGO = RAMO;
    IF SQL%NOTFOUND THEN
      MENSAJE := 'ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      MENSAJE := 'ERROR INSERTANDO CUOTAS DEL AMPARO.' || ' ' || SQLERRM;
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
  END;
exception
  WHEN OTHERS THEN
    MENSAJE := 'ERROR cesion con .' || ' ' || SQLERRM;
    ROLLBACK;
    RETURN;
END;

```

```plsql
-- fuente: ORGSNVDDES_CLEAN.fmt L12087-L12133 | INGRESA_CUOTAS_AMPARO
PROCEDURE INGRESA_CUOTAS_AMPARO(P_SOLICITUD  SLCTDES_ESTDIOS.SES_NMRO%TYPE,
                                P_POLIZA_ANT PLZAS.POL_NMRO_PLZA%TYPE,
                                P_POLIZA     PLZAS.POL_NMRO_PLZA%TYPE,
                                P_AMPARO     AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE,
                                P_CLSE_PLZA  PLZAS.POL_CDGO_CLSE%TYPE,
                                P_RAM_CDGO   PLZAS.POL_RAM_CDGO%TYPE,
                                P_PERIODO    VARCHAR2) IS

  CURSOR C_CUOTAS IS
    SELECT REN_FCHA_NVDAD,REN_FCHA_MDFCCION,REN_VLOR_DFRNCIA 
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO   = P_AMPARO
       AND REN_NMRO_ITEM    = P_SOLICITUD
       AND REN_NMRO_PLZA    = P_POLIZA_ANT
       AND REN_CLSE_PLZA    = P_CLSE_PLZA
       AND REN_RAM_CDGO     = P_RAM_CDGO
       AND REN_TPO_NVDAD    = '11';


PRIMERA_CUOTA 	DATE;
SEGUNDA_CUOTA	DATE;
CUOTA		RSGOS_VGNTES_NVDDES.RIVN_VLOR_DFRNCIA%TYPE;

BEGIN
	OPEN C_CUOTAS;
	LOOP 
    FETCH C_CUOTAS INTO PRIMERA_CUOTA,SEGUNDA_CUOTA,CUOTA;
    IF C_CUOTAS%NOTFOUND THEN
    	EXIT;
    END IF;  
    IF TO_CHAR(PRIMERA_CUOTA,'MMYYYY') >= P_PERIODO OR TO_CHAR(SEGUNDA_CUOTA,'MMYYYY') >= P_PERIODO THEN
      BEGIN
        INSERT INTO RSGOS_VGNTES_NVDDES
         VALUES(PRIMERA_CUOTA,P_AMPARO,P_RAM_CDGO,P_SOLICITUD,P_POLIZA,P_CLSE_PLZA,'11',
                CUOTA,SEGUNDA_CUOTA,USER);
      EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
          NULL;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error insertando la cuota de amparos adicionales para la nueva póliza '||P_AMPARO||' '||SQLERRM,'E',TRUE);   
      END;   
    END IF;
	END LOOP;
	CLOSE C_CUOTAS;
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
- FCHAS_PGO: FPG_FCHA_PGO!, FPG_ESTDO!, FPG_USRIO!, FPG_FCHA_MDFCCION!, FPG_LMTE_EXTRCTO, FPG_NMRO_ANLCNES, FPG_ORDEN_FCHA, MARCA_CIERRE_OPRCION, TIPO_CIERRE, FECHA_LIMITE_SINIESTROS, FECHA_LIMITE_DESISTIDOS, FORMA_GIRO_GENERAL
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LMTES_IND_RSGOS: LIR_NMRO_ITEM!, LIR_FCHA_MRA!, LIR_NMRO_PLZA!, LIR_CLSE_PLZA!, LIR_RAM_CDGO!, LIR_LMTE_INDMNZCION!, LIR_USRIO!, LIR_FCHA_MDFCCION!, LIR_FCHA_RTRO, LIR_FCHA_INGRSO, LIR_FCHA_AMNTO, LIR_CNTDAD_PGOS, LIR_ULTMA_FCHA_HSTA, LIR_OBSRVCNES, LIR_CNTDAD_AUMNTO
- LQDCNES: LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER!, LQD_FCHA_MDFCCION!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!, RIVN_NMRO_CRTFCDO!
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
- RSGOS_VGNTES_NITS: RVN_PRS_NMRO_IDNTFCCION!, RVN_PRS_TPO_IDNTFCCION!, RVN_NMRO_ITEM!, RVN_NMRO_PLZA!, RVN_CLSE_PLZA!, RVN_RAM_CDGO!, RVN_TPO_NIT!, RVN_USRIO!, RVN_FCHA_MDFCCION!
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- RSGOS_VGNTES_NVLOR: RVNV_FCHA_NVDAD!, RVNV_CDGO_AMPRO!, RVNV_RAM_CDGO!, RVNV_NMRO_ITEM!, RVNV_NMRO_PLZA!, RVNV_CLSE_PLZA!, RVNV_CNCPTO_VLOR!, RVNV_VLOR!, RVNV_USRIO!, RVNV_FCH_MDFCCION!
- RSGOS_VGNTES_VLRES: RVV_NMRO_ITEM!, RVV_NMRO_PLZA!, RVV_CLSE_PLZA!, RVV_RAM_CDGO!, RVV_CNCPTO_VLOR!, RVV_VLOR!, RVV_USRIO!, RVV_FCHA_MDFCCION!
- SCRSL: SUC_CDGO!, SUC_CIA_CDGO!, SUC_TPO_MNDA!, SUC_NMBRE!, SUC_USRIO!, SUC_FCHA_ACTLZCION!, SUC_PRFJO, SUC_TRFA_AE, SUC_ATVDAD_ECNMCA, SUC_RSLCION, SUC_DRCCION, SUC_CRGO_CBRNZA, SUC_FNCNRIO, SUC_ARCHVO_FRMA, SUC_TELEFONO, SUC_DIV_CDGO!, SUC_NMRO_DRCTOR, SUC_TPO_DRCTOR, SUC_CMRA_CMRCIO, SUC_SGNDA_CPIA, SUC_ESTDO!, SUC_CENTRALIZADA, SUC_TELEFONO_JUR
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SLCTDES_VGNTES: SVI_NMRO_IDNTFCCION!, SVI_TPO_IDNTFCCION!, SVI_NMRO_ITEM!, SVI_NMRO_PLZA!, SVI_CLSE_PLZA!, SVI_RAM_CDGO!, SVI_USRIO!, SVI_FCHA_MDFCCION
- SSPNSNES_SNSTROS: SSN_NMRO_SNSTRO!, SSN_RAM_CDGO!, SSN_CDGO_AMPRO!, SSN_CDGO_SSPNSION!, SSN_FCHA_SSPNSION!, SSN_TXTO, SSN_USRIO!, SSN_FCHA_ACTLZCION!, SSN_FCHA_LVNTE_SSPNSION, SSN_CDGO_MDLO
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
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
- Secuencias: CER_SEQ, SEQ_NVDDES_SEGURO
