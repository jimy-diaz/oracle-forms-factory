# Brief de la sección 6: ADMSISA.PKG_NVDDES_SLCTDES

## Decisiones del aprobador (PREVALECEN sobre el catálogo y las propuestas)

Estas decisiones reemplazan las propuestas D-07 y D-20 del diseño anterior (aceptadas por error de criterio) y
prevalecen sobre el catálogo cuando se contradicen. Origen: comparación del paquete generado (v1) contra la forma.

### DA-01 (reemplaza D-07): origen del IVA y uso de IMPUESTOS
- `IMPUESTOS` es un program unit interno de la forma (PACKAGE dentro del .fmt); NO existe como objeto de base de
  datos. El paquete NO debe llamar a `IMPUESTOS.*` (ni `CalcPgoSol`, `GenControl`, `CambAutom`).
- IVA del cálculo del estudio (CALCULAR_ESTUDIOS): se toma de la configuración de impuestos que la forma carga con
  `GenControl('PSE','42')`: tablas `IMPSTOS` / `CNCPTOS_IMPSTOS`, concepto de recaudo `PSE`, compañía INVESA `42`,
  impuesto `IVA`. Es una tasa en fracción (p.ej. 0.19) tal como la usa la forma:
  `ROUND(base*valor/100) + ROUND(base*valor/100*IVA)`. Si no existe el IVA, se rechaza como en la forma.
- División del valor del recibo en conceptos (ABR_INSERTA_RCBO): base `PSE` = `ROUND(valor/(1+IVA/100))` e IVA
  `IVAS` = valor - base, con el IVA de `PKG_OPERACION.FUN_VALOR_IVA` (porcentaje), como lo hace la forma en
  ese procedimiento.
- Retenciones (RET, RIVA, ICA) que calcula `CalcPgoSol` según el tipo de tercero: NO se calculan en el paquete.
  Regístralo en `decisiones_abiertas` (id D-21) para que negocio confirme si un recibo de estudio las lleva.

### DA-02 (reemplaza D-20): datos de ambiente se derivan, no se piden al llamador
- `T_ENTRADA` NO incluye oficina, agencia, concepto de tesorería, tipo/número de identificación ni compañía/agencia
  de Tronador. El paquete los obtiene por consulta, igual que la forma en PRE-FORM / PRE99FORM y ABR_INSERTA_RCBO:
  - oficina y ciudad: `PRMTROS` (módulo 6, código 2 oficina, código 3 ciudad);
  - compañía y agencia de Tronador: `CNVRSION_TRNDOR`;
  - concepto de tesorería: `CG_REF_CODES`, dominio `CONCEP_TESORERIA`;
  - identificación del tercero del recibo: el arrendatario principal de la solicitud (`ARRNDTRIOS` con
    `ARR_NMRO_SLCTUD = SES_NMRO`);
  - secuencia de numeración: dominio `SECUENCIA` de `CG_REF_CODES`.
- Se conservan como entrada solo: solicitud, tipo de novedad, punto de atención, canon, cuota, descuento, tipo de
  concepto, póliza destino (TS), usuario, sucursal, compañía y actividad (opcionales con valor por defecto).

### DA-03: trazabilidad
- Usar `DBMS_APPLICATION_INFO.SET_CLIENT_INFO` para trazabilidad; nunca `DBMS_OUTPUT`.

### DA-04: numeración del recibo y SQL dinámico
- La numeración del recibo se obtiene con `NUMERACIONR.TRAE_SECUENCIA(compañía, sucursal, 'Recibo Caja', secuencia, numero OUT)`,
  igual que la forma (PRE-FORM/POST-QUERY de SES y ABR_INSERTA_RCBO). `secuencia` sale de `CG_REF_CODES`, dominio `SECUENCIA`.
  No se arma SQL dinámico (`EXECUTE IMMEDIATE`) ni se usa `NEXTVAL` directo. `NUMERACIONR` no está definido dentro de la forma,
  por lo que se asume un objeto de la base de datos (sin confirmar contra la base por falta de conexión).

### DA-05: sin procedimientos fuera del diseño
- Cada sección define exactamente los procedimientos que el diseño lista, ni más ni menos. La lógica auxiliar que
  hoy necesitaría un procedimiento nuevo (lecturas de parámetros o dominios, inserciones repetidas) va dentro de los
  procedimientos del diseño que la usan. Si hace falta un procedimiento, se registra como decisión abierta.

### DA-06: oficina y ciudad (PRMTROS)
- Verificado en la forma (PRE-FORM) y en la base: PRMTROS tiene una fila por sucursal. Oficina: `PAR_MDLO = '6' AND PAR_CDGO = '2'`;
  ciudad: `PAR_MDLO = '6' AND PAR_CDGO = '3'`. El valor está en `PAR_RFRNCIA` (no en `PAR_VLOR1`) y la consulta SIEMPRE filtra
  por `PAR_SUC_CDGO = <sucursal de la entrada>` y `PAR_SUC_CIA_CDGO = <compañía de la entrada>`. Nunca usar MAX ni agregados
  para escoger entre sucursales.

### DA-07: secuencia de numeración del recibo (CG_REF_CODES, dominio SECUENCIA)
- Verificado en la forma y en la base: el dominio tiene una fila por sucursal y compañía. La llave es `RV_LOW_VALUE = <sucursal> || <compañía>`
  de la entrada (p. ej. '2501' || '40' = '250140') con `RV_HIGH_VALUE IS NULL`, y el nombre de la secuencia es `RV_MEANING`
  (p. ej. 'SEQ_BOLBOG_RCBOS'). Ese nombre es el parámetro SECUENCIA de `NUMERACIONR.TRAE_SECUENCIA`. Si no hay fila, error de parámetro de ambiente.

### DA-08: concepto de tesorería (CG_REF_CODES, dominio CONCEP_TESORERIA)
- Verificado en la forma y en la base: `RV_LOW_VALUE = '42'` (compañía INVESA) y el concepto es `RV_MEANING` (valor '408').
  El dominio tiene dos filas (compañías 40 y 42); filtrar siempre por `RV_LOW_VALUE`.

### DA-09: clase y ramo de la póliza (PLZAS)
- Los parámetros de la forma (documentación, sección 1.3) son clase = '00' y ramo = '12'. Se definen como constantes del paquete
  (`C_CLASE_POLIZA := '00'`, `C_RAMO_POLIZA := '12'`) y TODA consulta a PLZAS filtra por `POL_NMRO_PLZA`, `POL_CDGO_CLSE` y `POL_RAM_CDGO`.
  Esto resuelve la decisión D-01 del diseño. No dejar esas constantes en NULL.

### DA-10: consulta exacta del IVA del estudio (corrige y reemplaza el detalle de DA-01)
- Verificado en la base real: la tasa NO está en la columna directamente como fracción. `IMPSTOS.IMP_TASA = 19` e `IMP_CADA = 100`;
  la fracción es `IMP_TASA / IMP_CADA` = 0.19. El concepto de recaudo se une por `CNCPTOS_IMPSTOS.CNI_CDGO` (el concepto del estudio, 'PSE'),
  NO por `CNI_CDGO_CNP` (que vale 'IVAS'). La consulta correcta devuelve exactamente una fila:
  `SELECT I.IMP_TASA / I.IMP_CADA FROM IMPSTOS I JOIN CNCPTOS_IMPSTOS CI ON CI.CNI_CDGO_IMP = I.IMP_CDGO
   JOIN CNCPTOS_RCDOS CR ON CR.CNR_CDGO = CI.CNI_CDGO
   WHERE CI.CNI_CDGO = 'PSE' AND CI.CNI_CDGO_IMP = 'IVA' AND CR.CNR_CDGO_CIA = '42'
   AND I.IMP_REGION IN ('0000', <sucursal>)` con la región de la sucursal por encima de la '0000', y una sola fila al final (FETCH FIRST 1 ROW ONLY
   o ROWNUM = 1). Usar siempre la fracción (0.19) en `ROUND(base * valor/100 * IVA)`.

### DA-11: sucursal por defecto
- El parámetro de la forma P_CODIGO_SUCURSAL es '2501' (documentación, sección 1.3) y existe en PRMTROS, CNVRSION_TRNDOR y CG_REF_CODES.
  `C_SUCURSAL_DEFAULT := '2501'`. No dejarla en NULL: las consultas de ambiente filtran por sucursal y devolverían 0 filas.

### DA-12: IVA del recibo
- Se mantiene `PKG_OPERACION.FUN_VALOR_IVA` (devuelve el porcentaje, hoy 19, leído de PRMTROS modulo 6 codigo 4), como la forma.
  Nota de ambiente: en la base de pruebas ese cuerpo de paquete estaba inválido el 2026-11-13 por una dependencia ajena (PKG_CARTERA);
  es un problema transitorio del ambiente, no del paquete generado.

### DA-13: el requerimiento prevalece
- Con el documento `DOCUMENTACION-FINAL` como requerimiento, en cualquier contradicción con una decisión anterior (DA-02 y las
  decisiones aceptadas del diseño previo), GANA EL REQUERIMIENTO. En particular, DA-02 queda sustituida: `T_ENTRADA` SÍ incluye
  los campos de ambiente (CIA, CIA_INVSA, CIA_TRO, AGENCIA_TRO, RAMO, CLASE, CIUDAD, OFICINA, CON_TESO) como OPCIONALES: se respetan
  si llegan y se derivan de la base si llegan NULL (requerimiento, secciones 3.1 y 3.1.1). Las derivaciones verificadas en la base
  son DA-06, DA-07, DA-08 y DA-09. Las constantes por defecto son las del requerimiento (3.1.1.A).

### DA-14: API pública (requerimiento, secciones 2 y 11)
- Cuatro puntos de entrada: `PRC_AMPLIACION_CANON(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO)` (fuerza AC),
  `PRC_TRASLADO(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO)` (fuerza TS),
  `PRC_EJECUTAR_NOVEDAD` (variante de parámetros escalares OUT: P_CODIGO, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA,
  P_NUMERO_LIQUIDACION, P_NUMERO_RECIBO, P_VALOR_LIQUIDACION, P_VALOR_ESTUDIO, P_VALOR_DESCUENTO, P_TIPO_CONCEPTO) y
  `PRC_CONSULTAR_INMOBILIARIA(P_POLIZA IN NUMBER, P_CODIGO OUT NUMBER, P_ESTADO OUT VARCHAR2, P_CATEGORIA OUT VARCHAR2,
  P_MENSAJE OUT VARCHAR2, P_INMOBILIARIA OUT VARCHAR2)`. `T_RESULTADO` lleva CODIGO, ESTADO, CATEGORIA, MENSAJE, REGLA,
  NUMERO_LIQUIDACION, NUMERO_RECIBO, VALOR_LIQUIDACION, VALOR_ESTUDIO, VALOR_DESCUENTO y TIPO_CONCEPTO.

### DA-15: fuente del límite de indemnización (LMI)
- El requerimiento habla de "LMI > 0" sin nombrar la columna. Se usa `SLCTDES_ESTDIOS.SES_LMTE_INDMNZCON` ("limite indemnizacion meses",
  documentación de la forma, sección 1.2.1). Verificado en la base: 30.024 de 3.030.428 solicitudes tienen valor mayor que 0. El subcódigo
  191 del catálogo describe "pendiente aceptación por parte de la inmobiliaria del LMI".

### DA-16: conteo de traslados completados
- El requerimiento dice "no más de 2 traslados completados (los que vienen de póliza 999 no cuentan)" sin definir el conteo. Se cuentan
  las filas de `AUDTRIAS_SLCTDES` con `SLC_NMRO_SLCTUD = <solicitud>` y `TRIM(SLC_NVDAD) = 'TS'`, excluyendo las filas cuya póliza
  `SLC_NMRO_PLZA` sea la póliza por defecto 999. **SUPUESTO por confirmar con negocio** (verificado solo que existen 140.168 filas 'TS').

### DA-17: catálogo de resultados y subcódigos
- El tipo de un subcódigo sale de `CDGOS_RSLTDS` (clave `CRE_CDGO`, sucursal `CRE_SUC_CDGO = '2501'`, compañía `CRE_SUC_CIA_CDGO`, tipo en
  `CRE_TPO_RSLTDO`: '01' aprobado, '02' aplazado). Los subcódigos 189, 190 y 191 existen en el catálogo (tipo '02'), igual que
  18, 59, 121 y 122. El resultado de un estudio vive en `RSLTDO_ESTDIO` (`RET_NMRO_SLCTUD` es el número de solicitud del ARRENDATARIO).

## Convenciones del equipo

# Convenciones de paquetes PL/SQL de novedades (estándar del equipo)

Estas convenciones describen la forma de los paquetes de novedades que consume una API. No contienen reglas de
negocio: las reglas vienen del catálogo aprobado.

## Contrato público
- La capa pública NUNCA propaga excepciones. Siempre retorna un record `T_RESULTADO` con:
  `CODIGO` (PLS_INTEGER), `ESTADO` (VARCHAR2), `CATEGORIA` (VARCHAR2), `MENSAJE` (VARCHAR2 500), `REGLA` (VARCHAR2).
- La entrada es un record `T_ENTRADA` con un campo por dato que antes el usuario digitaba en la pantalla. Los
  campos opcionales tienen un valor por defecto declarado como constante `C_..._DEFAULT`, aplicado cuando llega NULL.
- Tres operaciones públicas por paquete: validar (sin escribir), ejecutar (valida y persiste) y, si aplica,
  consultas auxiliares de lectura. Cada una recibe `T_ENTRADA` y retorna `T_RESULTADO` por parámetro OUT.
- Toda entrada se valida primero (tipo de novedad, obligatorios, rangos) y se rechaza con un código de validación.

## Catálogo de códigos de resultado
- `0` = OK. Todo código `>0` es un resultado distinto de OK.
- Rangos: `1xxx` negocio (validación 400, no encontrado 404, conflicto de estado 409, no procesable 422),
  `2xxx` dependencia externa no disponible (503), `3xxx` y `9999` error interno (500).
- Cada código es una constante `C_ERR_*`, `C_NTF_*` (notificación) o `C_APLZ_*` (aplazamiento) con un comentario
  que indica el HTTP sugerido y la regla `RN-xx` que lo origina.
- Categorías: OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO. Una función
  `FUN_CATEGORIA(codigo)` deriva la categoría; el mensaje al consumidor es saneado y el detalle técnico solo va al log.

## Transacción
- Primero se validan TODAS las reglas sin escribir; solo si el resultado es OK se ejecuta la persistencia.
- La persistencia ocurre en una transacción única y atómica: `COMMIT` al final y `ROLLBACK` ante cualquier error.
- Los procedimientos privados de persistencia no hacen `COMMIT`.

## Organización del cuerpo (de privado a público)
1. Tipo de contexto (`T_CONTEXTO`) y utilidades de resultado y log (`PRC_SET_OK`, `PRC_SET_ERROR`, `PRC_LOG`).
2. Carga de datos y validaciones comunes (precondiciones).
3. Validaciones de campo y cálculos.
4. Validaciones específicas por novedad.
5. Ejecución y persistencia.
6. Orquestación por novedad.
7. API pública.
Un procedimiento solo puede llamar a otros de su misma sección o de secciones anteriores (número menor).

## Estilo
- Nombres en MAYÚSCULAS. `PRC_` para procedimientos, `FUN_` para funciones, `P_` para parámetros, `V_` para variables,
  `C_` para constantes, `T_` para tipos.
- Una regla (o un grupo pequeño de reglas relacionadas) por procedimiento. Máximo ~60 líneas por procedimiento.
- Cada procedimiento lleva un comentario de bloque `/* ... */` con: la etiqueta `RN-xx` de las reglas que implementa,
  qué hace, `Origen:` (trigger o procedimiento de la forma, o el requerimiento) y `@param` por parámetro.
- Comentarios en español sin tildes. Sin código comentado.
- SQL siempre con variables enlazadas (sin concatenar valores). Nunca `SELECT *`. Sin `WHEN OTHERS THEN NULL`
  fuera de la trazabilidad.
- Cada excepción esperada se captura con su nombre (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, excepción de conexión `-3114`).
- Los números mágicos del negocio (tasas, límites, sucursal, ramo, compañía) son constantes nombradas en la
  especificación.
- No duplicar lo que ya hacen los triggers de base de datos; si el diseño depende de un trigger, decláralo en
  `decisiones_abiertas` para que una persona lo confirme.

## Datos de ambiente y dependencias
- Los datos de ambiente que la pantalla leía de tablas de parámetros o variables globales (oficina, ciudad, agencia o
  compañía en otros sistemas, concepto de tesorería, identificación del titular) se CONSULTAN en el paquete a partir
  de la solicitud y de las tablas de parámetros. No se piden al llamador de la API; la entrada solo contiene lo que
  decide el usuario o el consumidor.
- Solo se invocan objetos que existan en la base de datos. Los program units internos de la forma (paquetes o
  procedimientos definidos dentro del .fmt) no existen fuera de ella: su lógica se reimplementa en el paquete.
- La trazabilidad usa `DBMS_APPLICATION_INFO.SET_CLIENT_INFO`; nunca `DBMS_OUTPUT`.


## Procedimientos a generar en esta sección

### PRC_VALIDAR_AC(P_ENTRADA IN OUT T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Validacion especifica de AC en orden: estudio aprobado (1026), radicacion (1018), poliza y canon (1004/1005), defaults de operacion, incremento, estudio de la novedad (1011/9999), descuento y liquidacion (1009).
- Reglas: RN-NEW-01
- Llama a: PRC_VALIDAR_AC_APROBADO, PRC_VALIDAR_RADICACION, PRC_VALIDAR_AC_POLIZA_CANON, PRC_APLICAR_DEFAULTS_OPERACION, PRC_CALCULAR_INCREMENTO, PRC_CALCULAR_ESTUDIO_NOVEDAD, PRC_RESOLVER_DESCUENTO, PRC_CALCULAR_LIQUIDACION

### PRC_VALIDAR_TS(P_ENTRADA IN OUT T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Validacion especifica de TS en orden: aprobacion (1017), radicacion (1018), traslados (1019), poliza destino (1007/1008), defaults, incremento marcado, estudio (1011/9999), descuento, liquidacion (1009) y direccion (1014/1015); el primer rechazo corta.
- Reglas: RN-NEW-01, RN-NEW-22
- Llama a: PRC_VALIDAR_TS_APROBACION, PRC_VALIDAR_RADICACION, PRC_VALIDAR_TS_TRASLADOS, PRC_VALIDAR_TS_POLIZA_DESTINO, PRC_APLICAR_DEFAULTS_OPERACION, PRC_CALCULAR_INCREMENTO, PRC_CALCULAR_ESTUDIO_NOVEDAD, PRC_RESOLVER_DESCUENTO, PRC_CALCULAR_LIQUIDACION, PRC_VALIDAR_TS_DIRECCION

### PRC_GENERAR_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Orquesta la ruta de cobro solo si la novedad se ejecuta, liquidacion >= 1 y tipo distinto de IN: Tronador, numeracion, encabezado, documento, detalle, conceptos, relacion, nota credito y verificacion; deja numero de liquidacion y recibo iguales en el resultado; sin COMMIT.
- Reglas: RN-NEW-39, RN-NEW-43, RN-NEW-55, RN-NEW-50
- Llama a: PRC_VALIDAR_TRONADOR, PRC_CALCULAR_CONCEPTOS_RECIBO, PRC_OBTENER_NUMERACION_RECIBO, PRC_INSERTAR_ENCABEZADO_RECIBO, PRC_REGISTRAR_DOCUMENTO_TRONADOR, PRC_INSERTAR_DETALLE_RECIBO, PRC_INSERTAR_CONCEPTOS_RECIBO, PRC_RELACIONAR_RECIBO, PRC_REGISTRAR_NOTA_CREDITO, PRC_VERIFICAR_RECIBO

### PRC_REGISTRAR_RESULTADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Patron de resultado definitivo por arrendatario: carga subcodigos previos, reestudio, marcar 'D', eliminar el anterior e insertar el nuevo; sin COMMIT.
- Reglas: RN-NEW-32, RN-NEW-33, RN-NEW-36, RN-NEW-38
- Llama a: PRC_CARGAR_RESULTADO_ANTERIOR, PRC_REGISTRAR_REESTUDIO, PRC_MARCAR_RESULTADO_DEFINITIVO, PRC_ELIMINAR_RESULTADO_ANTERIOR, PRC_INSERTAR_RESULTADO_NUEVO

### PRC_EJECUTAR_AC(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Persistencia de AC: reasigna analista, calcula campos, registra resultado 01, actualiza la solicitud, genera recibo si hay cobro y registra facturacion mensual; sin COMMIT.
- Reglas: RN-NEW-36, RN-NEW-56
- Llama a: PRC_REASIGNAR_ANALISTA, PRC_CALCULAR_CAMPOS_SOLICITUD, PRC_REGISTRAR_RESULTADO, PRC_ACTUALIZAR_SOLICITUD, PRC_GENERAR_RECIBO, PRC_REGISTRAR_FACTURACION_MENSUAL, PRC_VERIFICAR_FACTURACION_MENSUAL, PRC_SET_OK

### PRC_EJECUTAR_TS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Persistencia de TS (1024 o 1031): reasigna analista, calcula campos, registra resultado, actualiza solicitud con la poliza destino, genera recibo si hay cobro, facturacion mensual y direccion; sin COMMIT.
- Reglas: RN-TS-OK, RN-TS-GRP, RN-NEW-56
- Llama a: PRC_REASIGNAR_ANALISTA, PRC_CALCULAR_CAMPOS_SOLICITUD, PRC_REGISTRAR_RESULTADO, PRC_ACTUALIZAR_SOLICITUD, PRC_GENERAR_RECIBO, PRC_REGISTRAR_FACTURACION_MENSUAL, PRC_VERIFICAR_FACTURACION_MENSUAL, PRC_ACTUALIZAR_DIRECCION, PRC_SET_OK

### PRC_EJECUTAR_APLAZAMIENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Aplazamiento 1020/1021/1025: no ejecuta la novedad; registra el resultado definitivo 02 con 190/191 y permitidos, hace COMMIT interno del resultado y devuelve el codigo con liquidacion en NULL.
- Reglas: RN-20-AC, RN-20-TS, RN-LMI, RN-20-LMI, RN-NEW-56
- Llama a: PRC_REGISTRAR_RESULTADO, PRC_SET_ERROR

### PRC_PROCESAR_NOVEDAD(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Orquestador: ambiente, solicitud, asegurabilidad, poliza especial (TS), resultado previo, poliza vigente, validacion especifica, arrendatarios, aplazamientos, decision 1031/1024 y ejecucion con un unico COMMIT al final; los triggers de BD generan auditoria, deuda y sincronizacion.
- Reglas: RN-NEW-01, RN-NEW-22, RN-NEW-56, RN-NEW-57, RN-NEW-62
- Llama a: PRC_RESOLVER_PARAMETROS_AMBIENTE, PRC_CARGAR_SOLICITUD, PRC_VALIDAR_ASEGURABILIDAD, PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN, PRC_VALIDAR_RESULTADO_PREVIO, PRC_VALIDAR_POLIZA_VIGENTE, PRC_VALIDAR_AC, PRC_VALIDAR_TS, PRC_VALIDAR_ARRENDATARIOS, PRC_CONSOLIDAR_APLAZAMIENTO, PRC_DETERMINAR_RESULTADO_TS, PRC_EJECUTAR_APLAZAMIENTO, PRC_EJECUTAR_AC, PRC_EJECUTAR_TS

### PRC_EJECUTAR_BLINDADO(P_ENTRADA IN T_ENTRADA, P_TIPO_FORZADO IN VARCHAR2, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Blindaje transaccional comun: fija el tipo de novedad, invoca PRC_PROCESAR_NOVEDAD y ante cualquier excepcion hace ROLLBACK y devuelve 9999 (o 2001 si -3114) con mensaje saneado y traza interna.
- Reglas: RN-NEW-56, RN-NEW-58, RN-NEW-59, RN-01
- Llama a: PRC_PROCESAR_NOVEDAD, PRC_SET_ERROR, PRC_LOG

## Firmas de procedimientos de secciones anteriores y de esta (para llamarlos)

- [sección 1] PRC_SET_OK(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER, P_ESTADO IN VARCHAR2, P_REGLA IN VARCHAR2)
- [sección 1] PRC_SET_ERROR(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER, P_REGLA IN VARCHAR2, P_TIPO_NOVEDAD IN VARCHAR2)
- [sección 1] PRC_LOG(P_CORRELACION_ID IN VARCHAR2, P_ETAPA IN VARCHAR2, P_DETALLE IN VARCHAR2)
- [sección 1] FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- [sección 1] FUN_MENSAJE_CODIGO(P_CODIGO IN PLS_INTEGER, P_TIPO_NOVEDAD IN VARCHAR2)
- [sección 2] PRC_APLICAR_DEFAULTS_FIJOS(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_DERIVAR_CONVERSION_TRONADOR(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_DERIVAR_OFICINA_CIUDAD_TESO(P_ENTRADA IN OUT T_ENTRADA)
- [sección 2] PRC_RESOLVER_PARAMETROS_AMBIENTE(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_VALIDAR_ASEGURABILIDAD(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_VALIDAR_RESULTADO_PREVIO(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_VALIDAR_POLIZA_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_VALIDAR_POLIZA_INMOBILIARIA(P_POLIZA IN NUMBER, P_TOMADOR OUT T_TOMADOR, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_APLICAR_DEFAULTS_OPERACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_INCREMENTO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_BASE_ESTUDIO(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CARGAR_TARIFA_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CARGAR_IVA_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_ESTUDIO_TOTAL(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_ESTUDIO_NOVEDAD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_RESOLVER_DESCUENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_ARRENDATARIOS(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_REASIGNAR_ANALISTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_CAMPOS_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CALCULAR_CONCEPTOS_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_CARGAR_RESULTADO_ANTERIOR(P_CTX IN OUT T_CONTEXTO)
- [sección 3] PRC_OBTENER_NOMBRE_INMOBILIARIA(P_TOMADOR IN T_TOMADOR, P_INMOBILIARIA OUT VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_AC_APROBADO(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_RADICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_AC_POLIZA_CANON(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_TS_APROBACION(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_TS_TRASLADOS(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_TS_POLIZA_DESTINO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_TS_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_CONSOLIDAR_APLAZAMIENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_DETERMINAR_RESULTADO_TS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO)
- [sección 5] PRC_ACTUALIZAR_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO)
- [sección 5] PRC_REGISTRAR_REESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_MARCAR_RESULTADO_DEFINITIVO(P_CTX IN T_CONTEXTO, P_ENTRADA IN T_ENTRADA)
- [sección 5] PRC_ELIMINAR_RESULTADO_ANTERIOR(P_CTX IN T_CONTEXTO)
- [sección 5] PRC_INSERTAR_RESULTADO_NUEVO(P_CTX IN T_CONTEXTO, P_ENTRADA IN T_ENTRADA, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_VALIDAR_TRONADOR(P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_OBTENER_NUMERACION_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_ENCABEZADO_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_REGISTRAR_DOCUMENTO_TRONADOR(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_DETALLE_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_CONCEPTOS_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_RELACIONAR_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_REGISTRAR_NOTA_CREDITO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_REGISTRAR_FACTURACION_MENSUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_VERIFICAR_FACTURACION_MENSUAL(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_VERIFICAR_RECIBO(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_VALIDAR_AC(P_ENTRADA IN OUT T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_VALIDAR_TS(P_ENTRADA IN OUT T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_GENERAR_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_REGISTRAR_RESULTADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_EJECUTAR_AC(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_EJECUTAR_TS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_EJECUTAR_APLAZAMIENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_PROCESAR_NOVEDAD(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_EJECUTAR_BLINDADO(P_ENTRADA IN T_ENTRADA, P_TIPO_FORZADO IN VARCHAR2, P_RES OUT T_RESULTADO)

## Constantes y códigos disponibles (ya declarados en la especificación)

- C_NOVEDAD_AC VARCHAR2(2) := 'AC'
- C_NOVEDAD_TS VARCHAR2(2) := 'TS'
- C_SUCURSAL_DEFAULT VARCHAR2(5) := '2501'
- C_PUNTO_ATENCION_DEFAULT VARCHAR2(3) := '01'
- C_CIA_DEFAULT VARCHAR2(2) := '40'
- C_CIA_INVSA_DEFAULT VARCHAR2(2) := '42'
- C_RAMO_DEFAULT VARCHAR2(2) := '12'
- C_CLASE_DEFAULT VARCHAR2(2) := '00'
- C_ACTIVIDAD_DEFAULT NUMBER := 1
- C_POLIZA_DEFAULT NUMBER := 999
- C_POLIZA_INMOBILIARIA_483 NUMBER := 483
- C_POLIZA_BROKER_1993 NUMBER := 1993
- C_POLIZA_BROKER_1994 NUMBER := 1994
- C_POLIZA_BROKER_1995 NUMBER := 1995
- C_DESCONTAR_LIQUIDACION VARCHAR2(1) := 'S'
- C_CONCEPTO_DESCUENTO VARCHAR2(3) := 'DES'
- C_CONCEPTO_VPM VARCHAR2(3) := 'VPM'
- C_CONCEPTO_MPV VARCHAR2(3) := 'MPV'
- C_CONCEPTO_ESTUDIO VARCHAR2(3) := 'PSE'
- C_CONCEPTO_IVA_RECIBO VARCHAR2(4) := 'IVAS'
- C_IMPUESTO_IVA VARCHAR2(3) := 'IVA'
- C_REGION_NACIONAL VARCHAR2(4) := '0000'
- C_PORC_MAX_INCREMENTO NUMBER := 20
- C_RELACION_CUOTA_CANON NUMBER := 0.5
- C_MESES_MAX_RADICACION NUMBER := 3
- C_MAX_TRASLADOS NUMBER := 2
- C_TOLERANCIA_ESTUDIO NUMBER := 10
- C_TIPO_RESULTADO_APROBADO VARCHAR2(2) := '01'
- C_TIPO_RESULTADO_APLAZADO VARCHAR2(2) := '02'
- C_SUBCDGO_TRASLADO_OK NUMBER := 189
- C_SUBCDGO_INCREMENTO NUMBER := 190
- C_SUBCDGO_LMI NUMBER := 191
- C_SUBCDGS_APLAZ_TS T_LISTA_SUBCODIGOS := T_LISTA_SUBCODIGOS(18, 59, 121, 122)
- C_SUCURSAL_CODIGOS_RESULTADO VARCHAR2(5) := '2501'
- C_MARCA_DEFINITIVO VARCHAR2(1) := 'D'
- C_MARCA_PROVISIONAL VARCHAR2(1) := 'P'
- C_ANALISTA_DEFINITIVO VARCHAR2(3) := '999'
- C_TIPO_SOLICITUD_REESTUDIO VARCHAR2(2) := 'RE'
- C_TIPOS_SIN_ESTUDIO T_LISTA_TIPOS := T_LISTA_TIPOS('IN','IP','PR','AJ')
- C_TIPO_SOLICITUD_INDUCCION VARCHAR2(2) := 'IN'
- C_MODULO_PRMTROS VARCHAR2(1) := '6'
- C_CODIGO_PRMTROS_OFICINA VARCHAR2(1) := '2'
- C_CODIGO_PRMTROS_CIUDAD VARCHAR2(1) := '3'
- C_TIPO_CONVERSION_TRONADOR VARCHAR2(3) := 'RAR'
- C_DOMINIO_SECUENCIA VARCHAR2(10) := 'SECUENCIA'
- C_DOMINIO_CONCEP_TESORERIA VARCHAR2(20) := 'CONCEP_TESORERIA'
- C_DOCUMENTO_RECIBO_CAJA VARCHAR2(20) := 'Recibo Caja'
- C_CODIGO_COBRO_ESTUDIO VARCHAR2(2) := '70'
- C_TIPO_RECIBO VARCHAR2(1) := 'R'
- C_ESTADO_RECIBO_TRAMITADO VARCHAR2(1) := 'T'
- C_TIPO_DOCUMENTO_TRONADOR VARCHAR2(1) := 'E'
- C_MAX_LONG_DESCRIPCION NUMBER := 200
- C_PARAM_FCTRCN_CIA NUMBER := 7
- C_PARAM_FCTRCN_CODIGO NUMBER := 1
- C_TIPO_POLIZA_COLECTIVA VARCHAR2(1) := 'C'
- C_ESTADOS_POLIZA_ACTUAL T_LISTA_TIPOS := T_LISTA_TIPOS('V','R','T')
- C_ESTADOS_POLIZA_DESTINO T_LISTA_TIPOS := T_LISTA_TIPOS('V','T')
- C_OK := 0 (OK)
- C_ERR_SOLICITUD_NO_EXISTE := 1001 (NO_ENCONTRADO)
- C_ERR_PUNTO_ATENCION_NULO := 1002 (VALIDACION)
- C_ERR_POLIZA_NO_VIGENTE := 1003 (CONFLICTO)
- C_ERR_AC_CAMBIO_POLIZA := 1004 (VALIDACION)
- C_ERR_CANON_OBLIGATORIO := 1005 (VALIDACION)
- C_ERR_POLIZA_DESTINO := 1007 (VALIDACION)
- C_ERR_POLIZA_DESTINO_NO_VIGENTE := 1008 (CONFLICTO)
- C_ERR_LIQUIDACION_NEGATIVA := 1009 (VALIDACION)
- C_ERR_SIN_ARRENDATARIOS := 1010 (CONFLICTO)
- C_ERR_SIN_TARIFA_ESTUDIO := 1011 (CONFLICTO)
- C_ERR_PARAMETRO_INVALIDO := 1012 (VALIDACION)
- C_ERR_SIN_RESULTADO_PREVIO := 1013 (CONFLICTO)
- C_ERR_DIRECCION_FORMATO := 1014 (VALIDACION)
- C_ERR_DIVPOL_INVALIDO := 1015 (VALIDACION)
- C_ERR_TS_NO_APROBADA := 1017 (CONFLICTO)
- C_ERR_RADICACION_VENCIDA := 1018 (CONFLICTO)
- C_ERR_MAX_TRASLADOS := 1019 (CONFLICTO)
- C_APLZ_INCREMENTO_20 := 1020 (CONFLICTO)
- C_APLZ_LMI := 1021 (CONFLICTO)
- C_NTF_POLIZA_INMOBILIARIA := 1022 (NOTIFICACION)
- C_NTF_POLIZA_BROKER := 1023 (NOTIFICACION)
- C_APLZ_TRASLADO_EJECUTADO := 1024 (OK)
- C_APLZ_INCREMENTO_LMI := 1025 (CONFLICTO)
- C_ERR_AC_NO_APROBADA := 1026 (CONFLICTO)
- C_ERR_SOLICITUD_ASEGURADA := 1027 (CONFLICTO)
- C_ERR_POLIZA_CONSULTA_NO_EXISTE := 1028 (NO_ENCONTRADO)
- C_ERR_SIN_INMOBILIARIA := 1029 (NO_ENCONTRADO)
- C_ERR_POLIZA_NO_COLECTIVA := 1030 (VALIDACION)
- C_OK_TRASLADO_CONSERVA := 1031 (OK)
- C_ERR_TRONADOR_NO_DISPONIBLE := 2001 (DEPENDENCIA)
- C_ERR_RECIBO_INCONSISTENTE := 3001 (INTERNO)
- C_ERR_INTERNO := 9999 (INTERNO)

## Campos de T_ENTRADA (ya declarados en la especificación)

- SOLICITUD NUMBER
- TIPO_NOVEDAD VARCHAR2(3)
- USUARIO VARCHAR2(30)
- CANON NUMBER
- CUOTA_ADMON NUMBER
- POLIZA_DESTINO NUMBER
- MISMO_GRUPO_EMPRESARIAL VARCHAR2(1)
- SUCURSAL VARCHAR2(5)
- PUNTO_ATENCION VARCHAR2(3)
- VALOR_DESCUENTO NUMBER
- TIPO_CONCEPTO VARCHAR2(3)
- CORRELACION_ID VARCHAR2(60)
- DIRECCION VARCHAR2(200)
- DIVPOL_CODIGO NUMBER
- TELEFONO NUMBER
- ACTIVIDAD NUMBER
- CIA VARCHAR2(2)
- CIA_INVSA VARCHAR2(2)
- CIA_TRO NUMBER
- AGENCIA_TRO NUMBER
- RAMO VARCHAR2(2)
- CLASE VARCHAR2(2)
- CIUDAD NUMBER
- OFICINA VARCHAR2(2)
- CON_TESO VARCHAR2(10)

## Decisiones aceptadas que afectan a esta sección

- D-01: Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (9999) y liquidacion negativa (1009). La tabla 4.2 pone el 20% antes, pero el orquestador (RN-NEW-01) lo evalua despues de la validacion especifica. PROPUESTA ACEPTADA: Marcar el incremento al validar y resolver el aplazamiento tras la validacion completa, como en TS (RN-NEW-22): un rechazo prevalece sobre el aplazamiento.
- D-03: Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES), TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de historial de DIRECCIONES. Ademas, el UPDATE a SES_TPO_SLCTUD='RE' del reestudio dispara auditoria con el tipo 'RE' antes del UPDATE final de la novedad. PROPUESTA ACEPTADA: Confirmar que existen y estan habilitados, y que la fila de auditoria con tipo 'RE' es el comportamiento esperado (el paquete no inserta en AUDTRIAS_SLCTDES).
- D-04: Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, observacion, marca D/P, analista) y el tipo del arrendatario principal que decide 01/02. PROPUESTA ACEPTADA: Verificar contra la base y el pack_index antes de generar el cuerpo; el diseno asume una fila por subcodigo en RSLTDO_ESTDIO y una fila por arrendatario en RSLTDOS_ARRNDTRIOS.
- D-06: Fuente del limite de indemnizacion (LMI > 0) del requerimiento (DA-15). PROPUESTA ACEPTADA: Usar SLCTDES_ESTDIOS.SES_LMTE_INDMNZCON leida en PRC_CARGAR_SOLICITUD; negocio debe confirmar la columna.
- D-12: NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACION.FUN_VALOR_IVA se asumen objetos de base de datos sin confirmar contra la base; NUMERACIONR consume la secuencia aunque haya ROLLBACK (huecos). PROPUESTA ACEPTADA: Confirmar existencia, firmas y permisos; aceptar los huecos de numeracion.
- D-15: Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene categoria OK. La forma no distingue estados; el contrato exige enrutar por CATEGORIA. PROPUESTA ACEPTADA: Mantener FUN_CATEGORIA devolviendo OK para 1024 y 1031 y documentar que 1022/1023 salen con estado ERROR y categoria NOTIFICACION.
- D-16: Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0 para IN/IP/PR/AJ. PROPUESTA ACEPTADA: Mantener la condicion de PRC_GENERAR_RECIBO sobre SES_TPO_SLCTUD <> 'IN' como en la forma.

## Reglas a implementar

### RN-01 (directa, integracion, AC,TS)
- Descripción: REEMPLAZA R-001. La conexión con Tronador (PRC_VALIDAR_CONEXION_TRONADOR / VALIDA_CONTRON vía DB Link) se valida solo cuando hay cobro (liquidación > 0), dentro de PRC_GENERAR_RECIBO, no al inicio. ORA-03114 se mapea a 2001; la transacción hace ROLLBACK. Con el interruptor en 'S' no se invoca Tronador.
- Regla: liquidación >= 1 AND conexión Tronador caída (ORA-03114 / VALIDA_CONTRON falla) => codigo 2001, categoria DEPENDENCIA (HTTP 503), ROLLBACK
- Mensaje: -
- Tablas: VALIDA_CONTRON
- Origen: REQ 8.1 / 5.1 (req:requerimiento.md:L623)
- Nota del clasificador: reemplaza R-001: Tronador se valida solo con cobro (liquidación > 0) => 2001

### RN-20-AC (directa, calculo, AC)
- Descripción: Incremento (canon + cuota) mayor al 20% en AC: la novedad no se ejecuta; se aplaza con resultado definitivo 02-190, se hace COMMIT interno del aplazamiento y se cierra la solicitud (marca 'D'). La forma rechazaba el incremento. El mensaje incluye el porcentaje calculado.
- Regla: incremento (canon+cuota) > 20% => codigo 1020 (estado APLAZADO, categoria CONFLICTO, regla RN-20, resultado 02-190)
- Mensaje: El incremento de canon + administracion supera el 20% (30,43%). La solicitud queda aplazada para reestudio por el area de analisis.
- Tablas: RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS
- Origen: REQ 4.2 (9) / 5.1 (req:requerimiento.md:L417)
- Nota del clasificador: AC con incremento > 20% se aplaza con 02-190 => 1020

### RN-20-LMI (directa, calculo, TS)
- Descripción: Aplazamiento combinado en TS: incremento > 20% y límite de indemnización > 0 a la vez; no se ejecuta el traslado y se graba 02-190 + 02-191 más los permitidos conservados.
- Regla: TS y incremento > 20% AND LMI > 0 => codigo 1025 (APLAZADO, CONFLICTO, RN-20-LMI) con resultado 02 + 190 + 191 + permitidos
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.3 (14c) (req:requerimiento.md:L444)
- Nota del clasificador: TS con 20% y LMI a la vez => 1025

### RN-20-TS (directa, calculo, TS)
- Descripción: En TS un incremento (canon+cuota) mayor al 20% no rechaza de inmediato: se marca y se evalúa al final (paso 4-ter) junto con el límite de indemnización. Si solo supera el 20%, no se ejecuta el traslado y se aplaza con 02-190 más los subcódigos 02 permitidos conservados, aunque el indicador sea 'S' u origen 999.
- Regla: TS y solo incremento > 20% => codigo 1020 (APLAZADO, CONFLICTO, RN-20) con resultado 02 + 190 + permitidos
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.3 (11, 14) / 4.5.4 (req:requerimiento.md:L438)
- Nota del clasificador: TS con incremento > 20% se aplaza con 02-190 más permitidos => 1020

### RN-LMI (directa, calculo, TS)
- Descripción: Límite de indemnización (LMI) > 0 en TS: no se ejecuta el traslado; se aplaza con resultado 02-191 más los permitidos conservados, aunque el indicador sea 'S' u origen 999. No dice de qué columna ni tabla sale el valor de LMI.
- Regla: TS y LMI > 0 (sin superar 20%) => codigo 1021 (APLAZADO, CONFLICTO, RN-LMI) con resultado 02 + 191 + permitidos
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.3 (14b) (req:requerimiento.md:L443)
- Nota del clasificador: TS con límite de indemnización > 0 => 1021; el requerimiento no indica de dónde sale el valor del LMI: definir en Gate 1

### RN-NEW-01 (directa, estado, AC,TS)
- Descripción: Orden de evaluación del orquestador PRC_PROCESAR_NOVEDAD: 0 resolver ambiente (y validar indicador en TS); 1 cargar solicitud (1001); 1-asg asegurabilidad (1027); 1-pol póliza especial de origen solo TS (1022/1023); 2 resultado previo (1013); 3 precondiciones comunes (1003); 4 validación específica AC o TS; 4-apl aplazamiento 20% en AC (1020); 4-bis dirección TS (1014/1015); 4-ter consolidación de aplazamiento TS (1020/1021/1025); 4-quater conservación del resultado TS (1031); 5-10 ejecución (actualizar solicitud, resultado, recibo, verificación, facturación, dirección) y COMMIT. En TS la primera regla que falla es la que se devuelve.
- Regla: orden: ambiente -> 1001 -> 1027 -> 1022/1023 -> 1013 -> 1003 -> específica -> aplazamientos -> 1031/1024/0 -> COMMIT
- Mensaje: -
- Tablas: -
- Origen: REQ 4.1 / 5.3.3 (req:requerimiento.md:L383)
- Nota del clasificador: orden de evaluación del orquestador PRC_PROCESAR_NOVEDAD; primera regla que falla es la devuelta

### RN-NEW-22 (directa, estado, TS)
- Descripción: Prevalencia de validaciones en TS (orden de decisión fijo): 1) cualquier rechazo (1007, 1008, 1011, 1014, 1017, 1018, 1019...) termina sin ejecutar nada aunque el indicador sea 'S'; 2) si no hay rechazo pero se supera 20% y/o hay LMI, no se ejecuta y se aplaza con 1020/1021/1025 (conservan los permitidos pero no el resultado 01 ni se convierten en 1031); 3) solo si pasó todo, se decide entre 1031 e 1024.
- Regla: rechazo => termina; ELSIF 20% o LMI => 1020/1021/1025; ELSE indicador 'S' u origen 999 => 1031 ELSE 1024
- Mensaje: -
- Tablas: -
- Origen: REQ 4.5.3 (req:requerimiento.md:L544)
- Nota del clasificador: prevalencia de validaciones en TS: rechazo, luego aplazamientos, luego 1031/1024

### RN-NEW-32 (directa, persistencia, AC,TS)
- Descripción: Patrón de resultado definitivo por arrendatario vigente (replica ANALISIS_WEB), común a aplazamientos y éxitos: (1) reestudio: auditoría + SES_TPO_SLCTUD='RE' + resultado provisional 'P'; (2) marcar el provisional como 'D' con analista '999'; (3) DELETE del resultado anterior en RSLTDO_ESTDIO; (4) INSERT de la cabecera (02 o 01) con sus subcódigos; (5) COMMIT. Marcar 'D' cierra la solicitud. El reestudio agrega una fila de auditoría con el tipo de la novedad.
- Regla: por cada arrendatario vigente: reestudio ('RE' + 'P') -> marcar 'D' analista '999' -> DELETE RSLTDO_ESTDIO anterior -> INSERT nuevo + subcódigos -> COMMIT
- Mensaje: -
- Tablas: RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS, ARRNDTRIOS, AUDTRIAS_SLCTDES, SLCTDES_ESTDIOS
- Origen: REQ 5.2 / 7.3 (req:requerimiento.md:L655)
- Nota del clasificador: patrón de resultado definitivo por arrendatario vigente (reestudio, marcar D, delete, insert)

### RN-NEW-33 (adaptada, persistencia, AC,TS)
- Descripción: DAR_RESULTADO_PROVISIONAL recorre todos los registros del bloque ARR e inserta un resultado provisional ('P') por arrendatario en RSLTDOS_ARRNDTRIOS: rea_nmro_slctud = ARR_NMRO_SLCTUD, rea_fcha_rsltdo = :FECHA (SYSDATE del POST-QUERY), rea_tpo_estdio = TMP_TPO_SLCTUD (AC o TS), rea_tpo_rsltdo = 'P', rea_fcha_entrga = SYSDATE, rea_cdgo_anlsta = SES_CDGO_ANLSTA, rea_usrio = usuario, rea_fcha_actlzcion = SYSDATE, rea_punto_atencion = REA_PUNTO_ATENCION.
- Regla: Por cada arrendatario vigente de la solicitud se registra primero el resultado provisional 'P' (reestudio) como paso del patrón de resultado definitivo (Q-045); luego se marca 'D' con analista '999', se elimina el resultado anterior y se inserta el nuevo. Se usa el punto de atención de la entrada (default '01').
- Mensaje: -
- Tablas: RSLTDOS_ARRNDTRIOS
- Origen: DAR_RESULTADO_PROVISIONAL (fmt:L7412-L7448)
- Nota del clasificador: la forma dejaba el provisional; el requerimiento lo convierte en definitivo

### RN-NEW-36 (directa, persistencia, AC)
- Descripción: AC exitosa: actualiza canon/cuota en SLCTDES_ESTDIOS, suma estudio y descuento acumulados, y registra resultado DEFINITIVO '01' por arrendatario conservando todos los subcódigos '01' previos (copia las filas del último resultado; no inventa uno nuevo). Marca 'D' y cierra la solicitud; no cambia la póliza. La forma dejaba el resultado provisional. Estado de salida OK.
- Regla: AC pasa todas las validaciones => resultado definitivo '01' + subcódigos previos; marca 'D' (analista '999') => codigo 0, estado OK, categoria OK
- Mensaje: Operacion ejecutada correctamente.
- Tablas: SLCTDES_ESTDIOS, RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS
- Origen: REQ 3.3.1 / 4.2 / 9.7 (req:requerimiento.md:L421)
- Nota del clasificador: AC exitosa: resultado definitivo 01 conservando subcódigos; cierra la solicitud; código 0

### RN-NEW-38 (directa, persistencia, AC,TS)
- Descripción: Cierre de solicitud: AC exitosa, TS exitoso (1024/1031) y los aplazamientos (1020/1021/1025) cierran la solicitud marcando el resultado del arrendatario como 'D'. En la forma la AC dejaba el resultado provisional.
- Regla: AC exitosa OR TS exitoso OR aplazamiento => resultado del arrendatario marcado 'D' (definitivo, analista '999')
- Mensaje: -
- Tablas: RSLTDOS_ARRNDTRIOS
- Origen: REQ 9.3 / 5.2 (req:requerimiento.md:L956)
- Nota del clasificador: cierre de la solicitud marcando el resultado como 'D' en éxitos y aplazamientos

### RN-NEW-39 (directa, calculo, AC,TS)
- Descripción: Liquidación en KEY-COMMIT: se hace COMMIT; si VALOR_LIQUIDACION > 0 se calculan impuestos con Impuestos.CalcPgoSol(Estudio - Descuento, 1) y, si el tipo de solicitud no es IN (Inducción, Mantis 65705), se genera el recibo con ABR_INSERTA_RCBO(ciudad, oficina, Mensaje). Si ABR_INSERTA_RCBO devuelve mensaje, se muestra como error y se detiene. Nota: ABR_INSERTA_RCBO usa :VALOR_LIQUIDACION y no el valor de CalcPgoSol; esa llamada solo reconstruye LISTINSR.
- Regla: :VALOR_LIQUIDACION > 0 -> Impuestos.CalcPgoSol((Estudio - Descuento),1); IF :SES.SES_TPO_SLCTUD != 'IN' THEN ABR_INSERTA_RCBO(:PARAMETER.P_Ciudad, :PARAMETER.P_Oficina, Mensaje); IF Mensaje IS NOT NULL -> MOSTRAR_MENSAJE(Mensaje,'E',TRUE)
- Mensaje: -
- Tablas: RCBOS_CJA
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: si la liquidación es >= 1 y la solicitud no es IN, se genera el recibo; con interruptor 'S' la liquidación es 0 (Q-051)

### RN-NEW-43 (directa, precondicion, AC,TS)
- Descripción: ABR_INSERTA_RCBO no crea recibo si el valor de la liquidación es menor a 1: retorna silenciosamente sin mensaje.
- Regla: Valor := :valor_liquidacion; IF NVL(Valor,0) < 1 THEN RETURN
- Mensaje: -
- Tablas: -
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: no se crea recibo si la liquidación es menor a 1

### RN-NEW-50 (adaptada, auditoria, AC,TS)
- Descripción: Al terminar el recibo se informa 'Se Creo la Liquidacion No. <Numero>' (mensaje informativo y Message). Luego se vuelve a consultar PLZAS para saber si la póliza (en TS la nueva, Mantis 76080) es de factura mensual y se refresca :POLIZA_MENSUAL (si no existe, conserva el valor previo).
- Regla: Al terminar el recibo se devuelve el número en NUMERO_LIQUIDACION y NUMERO_RECIBO (mismo valor); el mensaje informativo de pantalla no aplica. Se vuelve a consultar PLZAS para saber si la póliza efectiva (destino en TS) es de factura mensual.
- Mensaje: Se Creo la Liquidacion No. <Numero>
- Tablas: PLZAS
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: el mensaje 'Se creó la liquidación' pasa a ser un campo de salida

### RN-NEW-55 (directa, persistencia, AC,TS)
- Descripción: REEMPLAZA R-052. Condiciones para generar recibo y poblar NUMERO_LIQUIDACION/NUMERO_RECIBO (mismas del KEY-COMMIT): la novedad se ejecuta (0 en AC; 1024 o 1031 en TS), la liquidación es >= 1 (con interruptor 'S' siempre 0, no se llenan), la solicitud no es de tipo IN, y el recibo se genera bien: conexión Tronador (2001), secuencia de numeración en CG_REF_CODES dominio SECUENCIA por sucursal y cia INVESA (3001) y verificación de integridad del recibo (3001). Cualquier falla hace ROLLBACK de toda la novedad. Ambos campos traen el mismo número (NUMERACIONR.TRAE_SECUENCIA). Ruta de cobro no probada en DEV.
- Regla: novedad ejecutada AND liquidación >= 1 AND SES_TPO_SLCTUD <> 'IN' => generar recibo; falla secuencia/numeración/verificación => codigo 3001 y ROLLBACK
- Mensaje: -
- Tablas: RCBOS_CJA, DTLLES_RCBOS_CJA, CNCPTOS_DTLLE_RCBOS, RLCION_RCBOS_CJA, CG_REF_CODES
- Origen: REQ 10.6 / 13.3 (req:requerimiento.md:L1126)
- Nota del clasificador: reemplaza R-052: condiciones para generar recibo y poblar NUMERO_LIQUIDACION/NUMERO_RECIBO; ruta de cobro no probada

### RN-NEW-56 (directa, persistencia, AC,TS)
- Descripción: REEMPLAZA R-047. Transaccionalidad: la ejecución exitosa (AC, 1024, 1031) consolida novedad, resultado definitivo, recibo, facturación y dirección con un único COMMIT final; ROLLBACK ante error. Los aplazamientos (1020/1021/1025) hacen COMMIT interno del resultado definitivo aplazado y un ROLLBACK posterior del consumidor no lo revierte. PK_INTER_TESO_SAI_INT no hace COMMIT propio.
- Regla: validaciones OK => ejecutar y COMMIT único; error => ROLLBACK; aplazamiento => COMMIT interno del resultado
- Mensaje: -
- Tablas: -
- Origen: REQ 1 / 9.1 (req:requerimiento.md:L941)
- Nota del clasificador: reemplaza R-047: transacción única con COMMIT final; los aplazamientos hacen COMMIT interno

### RN-NEW-57 (adaptada, estado, AC,TS)
- Descripción: Cierre del guardado: si el estado de la forma no es 'QUERY' muestra error con SQLERRM; si no, cuando no hay Mensaje y la novedad no es GL se ejecuta COMMIT_FORM (que dispara PRE-UPDATE y el commit implícito del bloque SES, R-046). Luego ACTIVAR_CONTROLES('N') bloquea la edición de campos y se vuelve a SES.SES_NMRO.
- Regla: El cierre es un único COMMIT al final de la ejecución exitosa y ROLLBACK ante cualquier error; no hay COMMIT_FORM ni ACTIVAR_CONTROLES. Ver Q-048.
- Mensaje: Error - <SQLERRM>
- Tablas: SLCTDES_ESTDIOS
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: cierre de guardado de la pantalla convertido a transacción única

### RN-NEW-58 (adaptada, estado, AC,TS)
- Descripción: Excepciones generales del bloque de guardado: un error en la rama de estado de la póliza se muestra como 'Error - <SQLERRM>'; errores en la liquidación y en el cierre se muestran como SQLERRM con severidad de error; el error general NO_CONEXION sale con rollback (R-001).
- Regla: Cualquier excepción no controlada hace ROLLBACK y devuelve 9999 (INTERNO) con mensaje saneado; nunca se propaga ni se expone SQLERRM.
- Mensaje: Error - <SQLERRM>
- Tablas: -
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: mensajes de error de pantalla convertidos al blindaje de la API

### RN-NEW-59 (directa, integracion, AC,TS)
- Descripción: Error interno no controlado: la capa pública nunca propaga excepciones; ante cualquier excepción no controlada hace ROLLBACK y devuelve el resultado con código 9999 (estado ERROR, categoría INTERNO, HTTP 500).
- Regla: cualquier excepción no controlada => ROLLBACK y codigo 9999
- Mensaje: -
- Tablas: -
- Origen: REQ 1 / 5.3.1 escenario 12 (req:requerimiento.md:L625)
- Nota del clasificador: excepción no controlada => ROLLBACK y 9999

### RN-NEW-62 (adaptada, auditoria, AC,TS)
- Descripción: Auditoría y triggers de BD: el paquete no los duplica. ACTUALIZA_PGO recalcula SES_DEUDA con el saldo (SES_VLR_ESTDIO - SES_VLOR_DESCTO - SES_PGO_PGDO: 0 o negativo 'N', positivo 'S') y registra deltas de canon, estudio, descuento y SES_USRIO_DESC en AUDTRIAS_SLCTDES; TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI sincroniza a Análisis Web; un trigger de DIRECCIONES graba el historial. Con el saldo en 0 la fila de auditoría sale con novedad 'N' (igual que la forma).
- Regla: El paquete NO inserta en AUDTRIAS_SLCTDES, no recalcula SES_DEUDA por su cuenta ni sincroniza a Análisis Web: esos efectos los producen los triggers de BD (ACTUALIZA_PGO, TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de DIRECCIONES) al ejecutar el UPDATE. Debe verificarse que existan y estén habilitados.
- Mensaje: -
- Tablas: AUDTRIAS_SLCTDES, SLCTDES_ESTDIOS, DIRECCIONES
- Origen: REQ 1 / 8.4 / 10.5 (req:requerimiento.md:L928)
- Nota del clasificador: efecto de negocio que delega en triggers existentes; la API solo debe no duplicarlo

### RN-TS-GRP (directa, estado, TS)
- Descripción: Conservación del resultado vigente: si el traslado pasa TODAS las validaciones (aprobación, radicación, traslados, póliza destino, tarifa, dirección, 20% y LMI) y MISMO_GRUPO_EMPRESARIAL='S' o la póliza origen es 999 (C_POLIZA_DEFAULT, aunque el indicador sea 'N'), el traslado se ejecuta y el nuevo resultado definitivo es una copia exacta de todos los códigos y subcódigos (con observaciones) del último resultado de cada arrendatario. El tipo 01/02 se determina con el arrendatario principal. Estado APROBADO si el vigente es 01, APLAZADO si es 02 (APROBADO solo se emite en este código). Sin subcódigo 189.
- Regla: TS pasa todo AND (MISMO_GRUPO_EMPRESARIAL='S' OR póliza origen = 999) => codigo 1031, categoria OK, regla RN-TS-GRP, estado APROBADO si resultado vigente 01 / APLAZADO si 02
- Mensaje: Traslado exitoso, se conserva el resultado vigente
- Tablas: RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS
- Origen: REQ 4.5.2 / 5.2 (req:requerimiento.md:L523)
- Nota del clasificador: TS exitoso con indicador 'S' u origen 999 conserva el resultado vigente => 1031

### RN-TS-OK (directa, estado, TS)
- Descripción: Traslado exitoso (indicador 'N' y póliza origen distinta de 999): el traslado SE EJECUTA (póliza, estudio, descuento, recibo si aplica, dirección) y se graba resultado DEFINITIVO 02-189 más los subcódigos 02 permitidos conservados; marca 'D' y cierra la solicitud. Estado APLAZADO pero categoría OK (HTTP 200): es un éxito. Efecto en BD: cambia SES_NMRO_PLZA a la destino y reasigna analista.
- Regla: TS pasa todas las validaciones AND MISMO_GRUPO_EMPRESARIAL='N' AND póliza origen <> 999 => codigo 1024, estado APLAZADO, categoria OK, regla RN-TS-OK; resultado 02 + 189 + permitidos
- Mensaje: Traslado ejecutado correctamente; queda con resultado aplazado (02-189), viable pero pendiente de validar la informacion del solicitante.
- Tablas: SLCTDES_ESTDIOS, RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS
- Origen: REQ 3.3.2 / 4.3 / 4.5.4 (req:requerimiento.md:L445)
- Nota del clasificador: TS exitoso con indicador 'N' y origen distinto de 999 => 1024 con 02-189

## Código fuente de la forma citado por las reglas

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L7412-L7448 | DAR_RESULTADO_PROVISIONAL
PROCEDURE DAR_RESULTADO_PROVISIONAL(Fecha Date) IS
BEGIN
	
	--mostrar_mensaje('en dar resultado provisional ' ||:GLOBAL.TERMINA_BIEN ,'i',false);
  GO_BLOCK('ARR');
  GO_RECORD('1');
  LOOP
  IF :ARR_TPO_ARRNDTRIO IS NULL THEN
    :GLOBAL.TERMINA_BIEN := 'N';
    EXIT;
  ELSE
   BEGIN
     
        Insert into Rsltdos_Arrndtrios(rea_nmro_slctud,rea_fcha_rsltdo,rea_tpo_estdio,rea_tpo_rsltdo,
                                   rea_fcha_entrga,rea_cdgo_anlsta,rea_usrio,rea_fcha_actlzcion,rea_punto_atencion)
        Values(:ARR_NMRO_SLCTUD,Fecha,:TMP_TPO_SLCTUD,'P',sysdate,:ses_cdgo_anlsta,:parameter.p_codigo_usuario,sysdate,
               :rea_punto_atencion);
   EXCEPTION WHEN OTHERS THEN
      MOSTRAR_MENSAJE(SQLERRM || 'ERROR INSERTANDO','E',FALSE);
   END;
      IF SQL%NOTFOUND THEN
         MOSTRAR_MENSAJE('La Solicitud no se Asigno para Reestudio, Intente de Nuevo','E',FALSE);
         EXIT_FORM(NO_COMMIT);
      END IF;
   
     IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
       EXIT;
     ELSE
       NEXT_RECORD;
     END IF;
   END IF;
  END LOOP;
  IF :GLOBAL.TERMINA_BIEN = 'S' THEN
    MOSTRAR_MENSAJE('La Solicitud fue Enviada a Reestudio','I',FALSE);
  END IF; 
END;

```

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L361-L829 | KEY-COMMIT
DECLARE
  Mensaje   VARCHAR2(450);
  Descuento NUMBER;
  Estudio   NUMBER;
  Numero    NUMBER;
  POL_M     VARCHAR2(1);
  RESUL     BOOLEAN;
  DEF_WHERE VARCHAR2(50);
  FECHA     DATE;
  EXISTE    NUMBER;
  NO_CONEXION Exception;
  PRAGMA Exception_init(NO_CONEXION, -3114);
  RECIBO      NUMBER(15);
  RECIBO_DET  NUMBER(15);
  RECIBO_CONC NUMBER(15);
  V_SOLICITUD NUMBER;
  EXISTE_FCTRA NUMBER;
  existe_recibo NUMBER;
  V_MENSUAL VARCHAR2(1);
   
BEGIN
BREAK;
--MOSTRAR_MENSAJE('ENTRO A COMMIT Y VALOR DE LA LIQUIDACION ES: '||:VALOR_LIQUIDACION,'I',FALSE);

   -- ACTUALIZACION CORREO ELECTRONICO FACT ELECT ENTREGABLE 40419 23/11/2020 JRIO
   --MOSTRAR_MENSAJE('ENTRA COMMIT '||:ARR.EMAIL||' | '||NVL(:ARR.EMAIL_ARRA,'0'),'I',FALSE);
   --se pasa de aquí al post insert del bloque de arrendatarios porque sólo actualizaría el correo del primer arrendatario.
   -- SPPC. 08/02/2021.
   /*IF :ARR.EMAIL <> NVL(:ARR.EMAIL_ARRA,'0') THEN
       DECLARE
        
         T_MODLOC       PKG_API1.T_MODIFICA_MEDIO;
         R_TERCEROS     PKG_API.T_GENERICO_TERCEROS;
         T_MEDIOS       PKG_API1.T_CREA_MEDIOS_COMUNICACION;
         
       BEGIN
         T_MODLOC.P_NUMERO_DOCUMENTO        := :ARR.ARR_NMRO_IDNTFCCION;
         T_MODLOC.P_TIPO_DOCUMENTO          := :ARR.ARR_TPO_IDNTFCCION;
         T_MODLOC.P_DESC_MEDIO_COMUNICACION := :ARR.EMAIL;
         T_MODLOC.P_TIPO_MEDIO              := 6;
         T_MODLOC.P_USUARIO_MODIFICACION    := :PARAMETER.P_CODIGO_USUARIO;
          
         PKG_API1.PRC_MODIFICA_MEDIO(T_MODLOC);
           
          R_TERCEROS.P_NUMERO_DOCUMENTO := :ARR.ARR_NMRO_IDNTFCCION;
          R_TERCEROS.P_TIPO_DOCUMENTO   := :ARR.ARR_TPO_IDNTFCCION;
  
         PKG_API.PRC_GENERICO_TERCEROS(R_TERCEROS);
      
				 --MOSTRAR_MENSAJE('ANTES GRABAR CORREO '||R_TERCEROS.P_EMAIL||' | '||R_TERCEROS.P_SECUENCIA_TERCERO,'I',FALSE);
				 --SE DEBE GRABAR EL CORREO SI VIENE NULO QUIERE DECIR QUE NO EXISTE.
				 IF R_TERCEROS.P_EMAIL IS NULL THEN
	          T_MEDIOS.P_SECUENCIA_TERCERO  := R_TERCEROS.P_SECUENCIA_TERCERO;
			   	  T_MEDIOS.P_NUMERO_DOCUMENTO   := R_TERCEROS.P_NUMERO_DOCUMENTO;
					  T_MEDIOS.P_TIPO_DOCUMENTO     := R_TERCEROS.P_TIPO_DOCUMENTO;
					  T_MEDIOS.P_TIPMEDCOM_CODIGO   := 6;
				    T_MEDIOS.P_JUR_SECUENCIA      := R_TERCEROS.P_SECUENCIA_TERCERO;
					  T_MEDIOS.P_USUARIO_CREACION   := :PARAMETER.P_CODIGO_USUARIO;
					  T_MEDIOS.P_MARCA_ACTIVO       := 'A';
					  T_MEDIOS.P_DESCRIPCION        := :ARR.EMAIL;

	          PKG_API1.PRC_CREA_MEDIOS(T_MEDIOS);
				   
				   IF t_medios.p_sqlerr <> 0 THEN
				 	    MOSTRAR_MENSAJE('HUBO PROBLEMAS GRABANDO EL CORREO '||t_medios.p_sqlerrm,'E',TRUE);
				 	    RETURN;
				   END IF;
				 END IF;
       EXCEPTION WHEN OTHERS THEN 
	        MOSTRAR_MENSAJE('HUBO PROBLEMAS GRABANDO EL CORREO EN JURIDICOS '||t_medios.p_sqlerrm,'E',TRUE);
	        RETURN;
       END;
        
    END IF;*/
    
  IF :TMP_TPO_SLCTUD NOT IN ('CTI', 'CDT') THEN
    BEGIN
      /*Valida la conneccion con tronador*/
      SALIDA;
      SELECT 'X' INTO Mensaje FROM DUAL;
      Mensaje := null;
      BEGIN
        VERRECBAN;
        GO_ITEM('SES.SES_NMRO');
      
        SELECT NVL(DECODE(:TIPO, 'DES', :SES.TMP_VLOR_DESCTO, 0), 0)
          INTO Descuento
          FROM DUAL;
      
        Estudio := NVL(:TMP_VLR_ESTDIOS, 0);
      
      EXCEPTION
        WHEN others THEN
          MOSTRAR_MENSAJE(Mensaje || SQLERRM, 'I', TRUE);
      END;
      
      IF :REA_PUNTO_ATENCION IS NULL THEN
        MOSTRAR_MENSAJE('debe digitar el punto de atención.','E',TRUE); 
      END IF;
    
      BEGIN
        IF :ESTADO IN ('V', 'R', 'T') THEN
          IF NVL(:TMP_TPO_SLCTUD, '999') NOT IN ('GP', 'MV', 'IC', 'GL') THEN
            IF :TMP_TPO_SLCTUD = 'RI' THEN
             -- Se cambia el post por el commit, por los bloqueos. SPPC. 09/02/2021
             -- POST;
             commit;
              CAMBIO_INQUILINO;             
              PRC_EXISTE_DRCCION; 
                
              --mostrar_mensaje(' termina bien '||:GLOBAL.TERMINA_BIEN ,'I',false);    
              IF :GLOBAL.TERMINA_BIEN = 'N' OR
                 :GLOBAL.NO_HACER_COMMIT = 'N' THEN
                DO_KEY('EXIT');
              END IF;
              /* EJECUTA LA CONSULTA CON LOS NUEVOS CAMBIOS*/
              COMMIT;
              GO_BLOCK('SES');
              DEF_WHERE := 'SES_NMRO= ' || :GLOBAL.ARRENDATARIO;
              SET_BLOCK_PROPERTY('SES', DEFAULT_WHERE, DEF_WHERE);
              --EXECUTE_QUERY;
              SET_BLOCK_PROPERTY('SES', DEFAULT_WHERE, DEF_WHERE);
            END IF;
            
            -- MANTIS 44321 25/04/2016 GGM
            IF :ARR_TPO_ARRNDTRIO = 'C' THEN
              IF :TMP_TPO_SLCTUD = 'AD' THEN
               :GLOBAL.TERMINA_BIEN := 'S';
              END IF;
            END IF;
            
            IF :TMP_TPO_SLCTUD = 'AV' THEN
            	--mostrar_mensaje('entra a cambio estado','i',false);
              CAMBIO_ESTADO;
            END IF;
            
            IF :TMP_TPO_SLCTUD = 'AD' OR :TMP_TPO_SLCTUD = 'RC' THEN
              :SYSTEM.MESSAGE_LEVEL := '25';
              IF :SES.SES_TPO_SLCTUD != 'PR' THEN
                IF :SES.SES_TPO_SLCTUD != 'IN' THEN
                  IF :SES.SES_TPO_SLCTUD != 'IP' THEN
                    IF :SES.SES_TPO_SLCTUD != 'AJ' THEN
                      :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
                    END IF;
                  END IF;
                END IF;
              END IF;
            END IF;
            IF :TMP_TPO_SLCTUD = 'RE' THEN
              IF :SES.SES_TPO_SLCTUD != 'PR' THEN
                IF :SES.SES_TPO_SLCTUD != 'IN' THEN
                  IF :SES.SES_TPO_SLCTUD != 'IP' THEN
                    IF :SES.SES_TPO_SLCTUD != 'AJ' THEN
                      :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
                    END IF;
                  END IF;
                END IF;
              END IF;
            END IF;
            
            IF NVL(:TMP_TPO_SLCTUD, '999') NOT IN ('GP', 'MV', 'IC', 'GL') AND
               :GLOBAL.SIN_RESULTADO = 'N' AND :GLOBAL.TERMINA_BIEN = 'S' THEN
             -- Se cambia el post por el commit, por los bloqueos. SPPC. 09/02/2021
             -- POST;
             --mostrar_mensaje('antes de commit','i',false);
             commit;
              DAR_RESULTADO_PROVISIONAL(:FECHA);
            END IF;
            
            :GLOBAL.TERMINA_BIEN := 'S';
          END IF;
        ELSE
          MOSTRAR_MENSAJE('No puede efectuar ninguna modificación a la solicitud. La póliza no se encuentra vigente','E',TRUE);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error - ' || SQLERRM, 'E', TRUE);
      END;

      IF :GLOBAL.SES_NMRO_PLZA = 0 THEN
        :GLOBAL.SES_NMRO_PLZA := :SES.SES_NMRO_PLZA;
      END IF;
      
      IF :REA_PUNTO_ATENCION IS NULL THEN
        MOSTRAR_MENSAJE('debe digitar el punto de atención.','E',TRUE); 
      END IF;

      BEGIN
      	-- Se cambia el post por el commit, por los bloqueos. SPPC. 09/02/2021
        --POST;
        commit;
        IF :VALOR_LIQUIDACION > 0  THEN
        --	MOSTRAR_MENSAJE('ANTES DE CALCPGOSOL '||:VALOR_LIQUIDACION,'I',FALSE);
          Impuestos.CalcPgoSol((Estudio - Descuento), 1);
          -- MANTIS 65705 GGM. 18/06/2018 NO DEBE GENERAR RECIBO PARA TIPO INDUCCION. 
          IF :SES.SES_TPO_SLCTUD != 'IN' THEN
          --	MOSTRAR_MENSAJE('INGRESO A HACER LIQUIDACION '||:VALOR_LIQUIDACION,'I',FALSE);
            ABR_INSERTA_RCBO(:PARAMETER.P_Ciudad,
                             :PARAMETER.P_Oficina,
                             Mensaje);
          END IF;
          IF Mensaje IS NOT NULL THEN
            MOSTRAR_MENSAJE(Mensaje, 'E', TRUE);
          ELSE -- MANTIS 0058553 TRASLADO POLIZAS JRIO
            --MANTIS 76080 
            BEGIN
              SELECT NVL(POL_FCTRA_MNSUAL,'N')
                INTO V_MENSUAL
                FROM PLZAS
               WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
                 AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
                 AND POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO;      
            EXCEPTION 
              WHEN NO_DATA_FOUND THEN
                V_MENSUAL := :POLIZA_MENSUAL;         
            END;
            :POLIZA_MENSUAL :=  V_MENSUAL;  
            IF :POLIZA_MENSUAL = 'S' AND :POLIZA_MENSUAL_TS = 'S' THEN 
              IF :Numero_recibo IS NOT NULL THEN        
                SELECT COUNT(8)
                 INTO EXISTE_FCTRA
                 FROM FCTRCION_SLCTDES
                WHERE FCS_LQDCION = :Numero_recibo; 
              
                SELECT count(8)
                  INTO existe_recibo
                  FROM RELACION_FACTURAS_RCBOS
                 WHERE RFR_NRO_RECIBO = :Numero_recibo;
                IF nvl(existe_recibo,0) > 0 AND nvl(EXISTE_FCTRA,0) > 0 then 
                  COMMIT_FORM;
                ELSE
                  mostrar_mensaje('Error en la Radiciación. No insertó la solicitud en Factura mensual','e',true);
                END IF;
              END IF;
          END IF;
         END IF;
        --SE PONE EN COMENTARIO POR PROYECTO DE FACTURACION ELECTRONICA
        -- SE CONTROLA DESDE EL TIPO. SPPC. 28/11/2020.
      /*  ELSIF ((Estudio - Descuento) = 0) AND (Descuento <> 0) THEN
            -- MANTIS 65705 GGM. 18/06/2018 NO DEBE GENERAR RECIBO PARA TIPO INDUCCION. 
          --  IF :SES.SES_TPO_SLCTUD != 'IN' THEN
            	-- SE PONE EN COMENTARIO ESTA PARTE NO DEBE GENERAR LIQUIDACION Y FACCTURA
            	-- POR PROYECTO DE FACTURACION ELECTRONICA. SPPC. 24/11/2020
              --PRC_INSERTA_RCBO_DSCNTO(:PARAMETER.P_Ciudad,:PARAMETER.P_Oficina,Mensaje);
          --    NULL;
         --   END IF;
           -- IF Mensaje IS NOT NULL THEN
          --    MOSTRAR_MENSAJE(Mensaje, 'E', TRUE);
         --   ELSE
         --     COMMIT_FORM;
         --   END IF;
        ELSIF ((Estudio - Descuento) <> 0) OR (Descuento <> 0) THEN
          IF :TMP_TPO_SLCTUD = 'GL' THEN
            Estudio := RECUPERARESTDIO(Mensaje);
          END IF;
          Estudio := Estudio - Descuento;
        
          IF (Estudio BETWEEN 1 AND 100) THEN
            MOSTRAR_MENSAJE('ERROR El descuento intenta generar un liquidación por ' ||to_char(Estudio, 'L999G999'),'E',FALSE);
            CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
            PRESENTACION;
          ELSIF (Estudio > 100) THEN
            Impuestos.CalcPgoSol(Estudio, 1);
            IF :SES.SES_TPO_SLCTUD != 'IN' THEN
            --	MOSTRAR_MENSAJE('VOLVIO A INGRESAR A HACER LIQUIDACION','I',FALSE);
              ABR_INSERTA_RCBO(:PARAMETER.P_Ciudad,
                               :PARAMETER.P_Oficina,
                               Mensaje);
            END IF;
            IF Mensaje IS NOT NULL THEN
              MOSTRAR_MENSAJE(Mensaje, 'I', TRUE);
            ELSE -- MANTIS 0058553 TRASLADO POLIZAS JRIO
            --MANTIS 76080 
            BEGIN
              SELECT NVL(POL_FCTRA_MNSUAL,'N')
                INTO V_MENSUAL
                FROM PLZAS
               WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
                 AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
                 AND POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO;      
            EXCEPTION 
              WHEN NO_DATA_FOUND THEN
                V_MENSUAL := :POLIZA_MENSUAL;         
            END;
            :POLIZA_MENSUAL :=  V_MENSUAL;  
              IF :POLIZA_MENSUAL = 'S' AND :POLIZA_MENSUAL_TS = 'S' THEN 
                IF :Numero_recibo IS NOT NULL THEN        
                  SELECT COUNT(8)
                   INTO EXISTE_FCTRA
                   FROM FCTRCION_SLCTDES
                  WHERE FCS_LQDCION = :Numero_recibo; 
                
                  SELECT count(8)
                    INTO existe_recibo
                    FROM RELACION_FACTURAS_RCBOS
                   WHERE RFR_NRO_RECIBO = :Numero_recibo;
                  IF nvl(existe_recibo,0) > 0 AND nvl(EXISTE_FCTRA,0) > 0 then 
                    COMMIT_FORM;
                  ELSE
                    mostrar_mensaje('Error en la Radiciación. No insertó la solicitud en Factura mensual','e',true);
                  END IF;
                ELSE
                  COMMIT_FORM;  
                END IF;
               COMMIT_FORM;
              END IF;                   
            END IF;
          ELSIF (Estudio = 0) THEN
               COMMIT_FORM;
          ELSIF Descuento <= 0 THEN
            MOSTRAR_MENSAJE('El descuento debe ser mayor al descuento anterior.','E',TRUE);
          ELSE
            MOSTRAR_MENSAJE('Esta solicitud no tiene una liquidación valida para generar este tipo de novedad.' ||SQLERRM, 'E',TRUE);
          END IF;
        ELSIF (Estudio = 0) THEN
               COMMIT_FORM;*/
               
        ELSE
        	-- ES CERO EL VALOR A LIQUIDAR, PERO SI ES FACTURA MENSUAL DEBE PONER EN LAS TABLAS.
        	-- PARA EL CIERRE MENSUAL. SPPC. 28/11/2020.
        	BEGIN
			       SELECT NVL(POL_FCTRA_MNSUAL,'N')
			         INTO V_MENSUAL
			         FROM PLZAS
			        WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
			          AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
			          and POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO; 			
			     EXCEPTION 
			       WHEN NO_DATA_FOUND THEN
			           V_MENSUAL := :POLIZA_MENSUAL;					
			   END;
			   :POLIZA_MENSUAL := 	V_MENSUAL;		

         IF :POLIZA_MENSUAL = 'S' THEN
		        BEGIN
		          INSERT INTO FCTRCION_SLCTDES 
		            VALUES(:SES_NMRO,:SES_NMRO_PLZA,0,0,NULL,0,null,'S',0,null,0,
		                   0,0,:PARAMETER.P_CODIGO_USUARIO,sysdate);     
		                   
		           -- Mantis # 49353 se inserta en la tabla para que al recaudar se pueda actualizar la factura mensual GGM 06/10/2016       
		          BEGIN
		            INSERT INTO RELACION_FACTURAS_RCBOS
		            (RFR_SECUENCIA,
								 RFR_NRO_FACTURA,
								 RFR_CODIGO_CIA,
								 RFR_SUCURSAL,
								 RFR_NRO_RECIBO,
								 RFR_NRO_POLIZA,
								 RFR_FECHA_COBRO,
								 RFR_VALOR_FACTURA,
								 RFR_USUARIO,
								 RFR_FCHA_MODIFICACION)
					      VALUES(SEQ_REL_FCTRAS_RCBOS.NEXTVAL,0,'42',:PARAMETER.P_CODIGO_SUCURSAL,0,
					           :SES_NMRO_PLZA,SYSDATE,0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE);     
					      COMMIT_FORM;       
		          EXCEPTION
		            WHEN Others THEN
		              mensaje := 'Error al insertar en RELACION_FACTURAS_RCBOS '|| SQLERRM; 
		              RETURN;        
		          END;              
		        EXCEPTION
		          WHEN Others THEN
		            mensaje := 'Error al insertar en FCTRAS_SLCTDES '|| SQLERRM;
		            RETURN;         
		        END;
		      END IF;
        END IF;

        IF :System.Form_Status <> 'QUERY' THEN
          MOSTRAR_MENSAJE('Error - ' || SQLERRM, 'E', TRUE);
        ELSIF Mensaje IS NULL AND :TMP_TPO_SLCTUD <> 'GL' THEN
          COMMIT_FORM;
        END IF;

        ACTIVAR_CONTROLES('N');
      EXCEPTION
        WHEN others THEN
          MOSTRAR_MENSAJE(SQLERRM, 'E', TRUE);
      END;
    
      GO_ITEM('SES.SES_NMRO');
    EXCEPTION
      WHEN NO_CONEXION THEN
        MOSTRAR_MENSAJE('En el momento no hay conexión con Tronador. Por favor intente más tarde.','E',FALSE);
        EXIT_FORM(NO_VALIDATE, FULL_ROLLBACK);
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE(SQLERRM, 'E', FALSE);
    END;
  ELSE
    insert into AUDTRIAS_SLCTDES
     (SLC_NMRO_SLCTUD,    
      SLC_NMRO_PLZA,      
      SLC_NVDAD,          
      SLC_VLOR_CNON,      
      SLC_VLOR_ESTDIO,    
      SLC_VLOR_DESCTO,    
      SLC_USER,           
      SLC_FECHA,          
      SLC_USER_DESC,      
      SLC_MOTIVO,         
      SLC_SOLICITUD_P,    
      SLC_CTA_ADMNSTRCION)
    values
      (:ses_nmro,
       :ses_nmro_plza,
       :tmp_tpo_slctud,
       :ses_cnon_arrndmnto,
       0,
       0,
       user,
       sysdate,
       null,
       null,
       :arr_ses_nmro,
       :ses_cta_admnstrcion);
    COMMIT;
  END IF;

  --DAP. 10/09/2013. MANTIS INTERNO 18025
  IF :global.recibo <> '0' THEN
  
    BEGIN
      SELECT RCC_NMRO_RCBO
        INTO RECIBO
        FROM RCBOS_CJA
       WHERE RCC_NMRO_RCBO = TO_NUMBER(:global.recibo);
    EXCEPTION
      WHEN OTHERS THEN
        mostrar_mensaje('Error: no quedo grabada la liquidación.' ||sqlerrm,'E',TRUE);
        EXIT_FORM(NO_COMMIT, FULL_ROLLBACK);
      
    END;
    BEGIN
      SELECT max(DRC_NMRO_RCBO)
        INTO RECIBO_DET
        FROM DTLLES_RCBOS_CJA
       WHERE DRC_NMRO_RCBO = RECIBO;
    EXCEPTION
      WHEN OTHERS THEN
        BEGIN
          UPDATE RCBOS_CJA
             SET RCC_ESTDO_RCBO = 'V'
           WHERE RCC_NMRO_RCBO = RECIBO;
        END;
        COMMIT;
    END;
    BEGIN
      SELECT max(CDR_NMRO_RCBO)
        INTO RECIBO_CONC
        FROM CNCPTOS_DTLLE_RCBOS
       WHERE CDR_NMRO_RCBO = RECIBO;
    EXCEPTION
      WHEN OTHERS THEN
        BEGIN
          UPDATE RCBOS_CJA
             SET RCC_ESTDO_RCBO = 'V'
           WHERE RCC_NMRO_RCBO = RECIBO;
        END;
        COMMIT;
      
    END;
    :global.recibo := '0';
  ELSE
    :global.recibo := '0';
  END IF; 
      
  PRC_EXISTE_DRCCION;
END;

```

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L8441-L8962 | ABR_INSERTA_RCBO
PROCEDURE ABR_INSERTA_RCBO(
    Ciudad NUMBER, Oficina VARCHAR2, Mensaje out varchar2) IS

    ConcepT        VARCHAR2(3) := 'T42';
    Fecha          DATE;
    Factura        NUMBER := 0;
    Numero         NUMBER := :Numero_recibo;
    Referencia     VARCHAR2(50);
    Valor          NUMBER;
    V_VLOR_ESTDIO  SLCTDES_ESTDIOS.SES_VLR_ESTDIO%TYPE;
    V_VLOR_IVA     SLCTDES_ESTDIOS.SES_VLR_ESTDIO%TYPE;
    VALOR_IVA      SLCTDES_ESTDIOS.SES_VLR_ESTDIO%TYPE:=0;
    vTpoActvidad   NUMBER:= NVL(:PARAMETER.ACTIVIDAD,1);
    POS_V          NUMBER := 1;
    POS_C          NUMBER := 1;
    TAMANO         NUMBER := 1;
    Concepto       VARCHAR2(4);
    ConceptoEts    VARCHAR2(4);
    DescConce      VARCHAR2(160);
    Estudio        NUMBER := NVL(:TMP_VLR_ESTDIOS,0);
    NumeroR        NUMBER := 0;
    vAgencia       NUMBER := :PARAMETER.P_AGCIA_TRON42;
    vDescripcion   VARCHAR2(200) := :DESCRIPCION;
    vTexto         VARCHAR2(300);
    vCobro         VARCHAR2(5);
    V_IVA          NUMBER;
    V_VALOR        NUMBER;
    V_MENSUAL      varchar2(1);
    v_valor_e			 NUMBER;
    v_valor_iva	   number;
    V_DIVISION_POL	NUMBER;
    V_VALOR_PAR	   NUMBER;
    
BEGIN
	
   V_IVA := PKG_OPERACION.FUN_VALOR_IVA;
   IF :TMP_TPO_SLCTUD = 'MV' THEN 
      vTexto := 'Pagos estudio por garantia.';
      vcobro := '73';

   ELSIF :TMP_TPO_SLCTUD = 'IC' THEN 
      vTexto := 'Pagos por visita de inspección.';
      vcobro := '74';

   ELSIF :TMP_TPO_SLCTUD = 'GP' THEN 
      vTexto := 'Pagos por estudio de asignacion de cupo.';
      vcobro := '72';

   ELSE

      vTexto := 'Pago estudio de solicitud No. '  || to_char(:SES_NMRO);
      vcobro := '70';
   END IF;

   Referencia := rpad(to_char(:SES_NMRO),10,' ')        || 
                 to_char(:SES_FCHA_INGRSO,'DD/MM/YYYY') || 
                 to_char(:SES_NMRO_PLZA);

   SELECT sysdate INTO Fecha FROM DUAL;

   POS_V  := 1;
   POS_V  := NVL(INSTR(:LISTINSR,',',POS_V),0);
   POS_C  := NVL(INSTR(:LISTINSR,'TOT',POS_V),0);
   TAMANO := NVL(INSTR(:LISTINSR,',',POS_C),0);
   Valor  := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4,Tamano - POS_C - 4)));

 /*  IF NVL(:TMP_VLOR_DESCTO,0) BETWEEN 1 AND 100 THEN
      IF :TIPO = 'VPM' THEN
         Valor  := Valor - NVL(:TMP_VLOR_DESCTO,0);
      ELSIF :TIPO = 'MPV' THEN
         Valor  := Valor + NVL(:TMP_VLOR_DESCTO,0);
      END IF;
      
    
   END IF;*/
   
   Valor := :valor_liquidacion;
  -- MOSTRAR_MENSAJE('VALOR DE LA LIQUIDACION '||:VALOR_LIQUIDACION,'I',FALSE);
   IF NVL(Valor,0) < 1 THEN
      /*Retorna si no hay que elborar una liquidacion*/
      RETURN;
   END IF;
   
   ---DAP. MNTIS 8836 Y 9031. se incluyen bloques begin end en las inserciones.
   BEGIN
--mostrar_mensaje('la división es '|| :DIR.DI_DIVPOL_CODIGO,'I',false);

-- SE INCLUYE EN ALGUNOS CASOS VIENE NULA. SPPC. 23/11/2020.
IF  :DIR.DI_DIVPOL_CODIGO IS NULL THEN
	BEGIN
	   SELECT D.DI_DIVPOL_CODIGO
	     INTO V_DIVISION_POL
	     FROM DIRECCIONES D
	    WHERE D.DI_SOLICITUD = :SES_NMRO
	      AND D.DI_TPO_DRCCION ='R';
	EXCEPTION
		  WHEN OTHERS THEN
      	BEGIN
		     SELECT D.DI_DIVPOL_CODIGO
	         INTO V_DIVISION_POL
	         FROM DIRECCIONES D
	        WHERE D.DI_SOLICITUD = :SES_NMRO
	          AND D.DI_TPO_DRCCION ='E';
      	EXCEPTION
      		 WHEN OTHERS THEN
      		   NULL;
	     END;
   END;
ELSE
	
	V_DIVISION_POL:= :DIR.DI_DIVPOL_CODIGO;
	 
END IF;
	    
      INSERT INTO RCBOS_CJA (RCC_NMRO_RCBO,RCC_CIA_CDGO,RCC_TPO_RCBO,RCC_OFI_CDGO,RCC_NMRO_IDNTFCCION,
          RCC_TPO_IDNTFCCION,RCC_ESTDO_RCBO,RCC_FCHA_RCBO,RCC_VLOR_RCBO,
          RCC_USRIO,RCC_FCHA_MDFCCION,RCC_TXTO,RCC_SUC_CDGO,
          RCC_CIA_CDGO_TES,RCC_DIV_CDGO)
          VALUES(Numero,'42','R',Oficina,:PARAMETER.NMR_IDENTIFICACION,
          :PARAMETER.TPO_IDENTIFICACION,
          'T',Fecha,Valor,:PARAMETER.P_CODIGO_USUARIO,sysdate,vTexto,
         :PARAMETER.P_CODIGO_SUCURSAL,'42',
         V_DIVISION_POL);

      IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
         MENSAJE := 'Error al insertar recibo <<rcbos_cja>>. ' || SQLERRM;
         Return;
      END IF;
   EXCEPTION 
     WHEN OTHERS THEN 
       MENSAJE := 'Error al insertar recibo <<rcbos_cja>>. ' || SQLERRM;
       RETURN;
   END; 
   :global.recibo := Numero;   

   BEGIN
      ConcepT  :=  :PARAMETER.P_CON_TESO;
      vDescripcion := vDescripcion || CHR(10) || CHR(10) || 'DIRECCION INMUEBLE : ' || 
           :DIR.DI_DIRECCION || CHR(10) || CHR(10) || 'ADMINISTRADO POR : ' ||  :DSP_PLZA;
      vDescripcion := 	SUBSTR(vDescripcion,1,200);

      pk_inter_teso_sai_int.nuevo_docu(TO_CHAR(Numero),:PARAMETER.P_CIA_TRO42,'E',
          :PARAMETER.NMR_IDENTIFICACION,:PARAMETER.TPO_IDENTIFICACION, 
          vTpoActvidad,(:VALOR_LIQUIDACION), ConcepT,vAgencia, vDescripcion, vTexto, TO_CHAR(:SES_NMRO_PLZA), Lower(user));
          
         -- MOSTRAR_MENSAJE('SALIO DE NUEVO DOCU '||VALOR,'I',FALSE);

   EXCEPTION
   WHEN OTHERS THEN
      Mensaje := SQLERRM;
      Return;
   END;
    BEGIN
  	
     INSERT INTO DTLLES_RCBOS_CJA 
       (DRC_RFRNCIA,          
				DRC_NMRO_RCBO,        
				DRC_CDGO_CIA,         
				DRC_TPO_RCBO,         
				DRC_ORGEN_RCDO,       
				DRC_TPO_RFRNCIA,      
				DRC_CDGO_RCDO,        
				DRC_VLOR_PGDO,        
				DRC_USRIO,            
				DRC_FCHA_MDFCCION)
        VALUES(Referencia,Numero,'42','R','R','01',vCobro,Valor,
         :PARAMETER.P_CODIGO_USUARIO,sysdate);

       IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
          MENSAJE := 'Error al insertar <<DTLLE_RCBOS_CJA>> .' || SQLERRM;
          Return;
       END IF;
      EXCEPTION WHEN OTHERS THEN
      	 MENSAJE := 'Error al insertar <<DTLLE_RCBOS_CJA>> .' || SQLERRM;
      	 RETURN;
    END;


   POS_V       := POS_C;
   POS_V       := NVL(INSTR(:LISTINSR,',',POS_V),0);
   ConceptoETS := RTRIM(SUBSTR(:LISTINSR,POS_V + 1,4));
   POS_C       := NVL(INSTR(:LISTINSR,ConceptoETS,POS_V),0);
   TAMANO     := NVL(INSTR(:LISTINSR,',',POS_C),0);
   Valor       := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4, Tamano - POS_C - 4)));

   DescConce  := RETDESCCONCPTO (ConceptoEts);
   /*IF :TIPO = 'DES' AND NVL(:TMP_VLOR_DESCTO,0) != 0 THEN
     V_VALOR := VALOR + ROUND(:TMP_VLOR_DESCTO / (1 + (V_IVA/100)),0);
   ELSE
  	 V_VALOR := VALOR;
   END IF;
  	*/
  v_valor_e := round(:valor_liquidacion  / (1 + (V_IVA/100)),0);
  	
   BEGIN
        INSERT INTO CNCPTOS_DTLLE_RCBOS 
           (CDR_RFRNCIA,           
						CDR_NMRO_RCBO,         
						CDR_CDGO_CIA,          
						CDR_TPO_RCBO,          
						CDR_ORGEN_RCDO,        
						CDR_CDGO_RCDO,         
						CDR_CDGO_CNCPTO,       
						CDR_TPO_RCDO,          
						CDR_VLOR,              
						CDR_USRIO,             
						CDR_FCHA_MDFCCION,     
						CDR_FCHA_DSDE,         
						CDR_FCHA_HSTA)
           VALUES(Referencia,Numero,'42','R','R',vCobro, ConceptoETS,
                                     'P',NVL(V_Valor_e,0),:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL);
                                     
        IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
           MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
           Return;
        END IF;
   EXCEPTION WHEN OTHERS THEN
      	 MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
      	 RETURN;
   END;
   
   v_vlor_estdio := :valor_LIQUIDACION;
   
   pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, NVL(V_Valor_e,0));    

--MOSTRAR_MENSAJE('TOTAL CONCEPTO '||V_VALOR_E,'I',FALSE);
     -- LOOP
         POS_V       := POS_C;
         POS_V       := NVL(INSTR(:LISTINSR,',',POS_V),0);
         Concepto := RTRIM(SUBSTR(:LISTINSR,POS_V + 1,4));
         POS_C       := NVL(INSTR(:LISTINSR,Concepto,POS_V),0);    
         /*IF POS_C = 0 THEN
            Exit;   
         END IF;*/
         TAMANO     := NVL(INSTR(:LISTINSR,',',POS_C),0);
         Valor       := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4, Tamano - POS_C - 4)));
         DescConce  := RETDESCCONCPTO (Concepto);
         /*IF Concepto = 'IVAS' THEN
           IF :TIPO = 'DES' AND NVL(:TMP_VLOR_DESCTO,0) != 0 THEN
  	         V_VALOR := VALOR + (:TMP_VLOR_DESCTO - ROUND(:TMP_VLOR_DESCTO / (1 + (V_IVA/100)),0));
           ELSE
  	         V_VALOR := VALOR;
           END IF;
         ELSE
           V_VALOR := VALOR;	
         END IF;  */
         
         v_valor := :VALOR_LIQUIDACION -  NVL(V_Valor_e,0);   
         
         IF NVL(v_Valor,0) <> 0 THEN           	
         	  BEGIN
               INSERT INTO CNCPTOS_DTLLE_RCBOS 
                 (CDR_RFRNCIA,           
									CDR_NMRO_RCBO,         
									CDR_CDGO_CIA,          
									CDR_TPO_RCBO,          
									CDR_ORGEN_RCDO,        
									CDR_CDGO_RCDO,         
									CDR_CDGO_CNCPTO,       
									CDR_TPO_RCDO,          
									CDR_VLOR,              
									CDR_USRIO,             
									CDR_FCHA_MDFCCION,     
									CDR_FCHA_DSDE,         
									CDR_FCHA_HSTA)
                  VALUES(Referencia,Numero,'42','R','R',vCobro,Concepto,
                   'P',NVL(V_Valor,0),:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL);
               IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
                  MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
                  Return;
               END IF;
               EXCEPTION WHEN OTHERS THEN
      	          MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
      	          RETURN;
            END;
            IF Concepto = 'IVAS' THEN
            	v_VALOR_IVA  := v_Valor;
            END IF;
          --	V_VLOR_IVA     := Valor;
            pk_inter_teso_sai_int.det_concepto(Numero, ConceptoEts, Concepto, DescConce, v_valor_iva);
           -- MOSTRAR_MENSAJE('DET CONCEPTO '||V_VALOR_IVA,'I',FALSE);
         ELSE
           MOSTRAR_MENSAJE('No hay concepto de IVA de estudios, no se puede generar la liquidación.','E',TRUE); 	
         END IF;
    --  END LOOP;

  /* IF NVL(:TMP_VLOR_DESCTO,0) BETWEEN 1 AND 100 THEN

      IF :TIPO = 'VPM' THEN
         Valor  := NVL(:TMP_VLOR_DESCTO,0) * -1;
         Concepto := 'VPM';
      ELSIF :TIPO = 'MPV' THEN
         Valor  := NVL(:TMP_VLOR_DESCTO,0);
         Concepto := 'MPV';
      END IF;
      IF NVL(Valor,0) <> 0 THEN
      	 BEGIN
           DescConce  := RETDESCCONCPTO (Concepto);            
           INSERT INTO CNCPTOS_DTLLE_RCBOS 
              (CDR_RFRNCIA,
							CDR_NMRO_RCBO,         
							CDR_CDGO_CIA,          
							CDR_TPO_RCBO,          
							CDR_ORGEN_RCDO,        
							CDR_CDGO_RCDO,         
							CDR_CDGO_CNCPTO,       
							CDR_TPO_RCDO,          
							CDR_VLOR,              
							CDR_USRIO,             
							CDR_FCHA_MDFCCION,     
							CDR_FCHA_DSDE,        
							CDR_FCHA_HSTA)
              VALUES(Referencia,Numero,'42','R','R',vCobro, Concepto,
              'P',Valor,:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL);
           IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
              MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
              Return;
           END IF;
           pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, Valor);
         EXCEPTION WHEN OTHERS THEN
      	    MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>>.' || SQLERRM;
      	    RETURN;
         END;

      END IF;
   ELSE 
     IF :TIPO = 'DES' AND NVL(:TMP_VLOR_DESCTO,0) != 0 THEN
    	VALOR := ROUND(:TMP_VLOR_DESCTO / (1 + (V_IVA/100)),0);
    	INSERT INTO CNCPTOS_DTLLE_RCBOS
	   	 (CDR_RFRNCIA,          
				CDR_NMRO_RCBO,        
				CDR_CDGO_CIA,         
				CDR_TPO_RCBO,         
				CDR_ORGEN_RCDO,       
				CDR_CDGO_RCDO,        
				CDR_CDGO_CNCPTO,      
				CDR_TPO_RCDO,         
				CDR_VLOR,             
				CDR_USRIO,            
				CDR_FCHA_MDFCCION,    
				CDR_FCHA_DSDE,        
				CDR_FCHA_HSTA)
      VALUES
        (Referencia,
         Numero,
         '42',
         'R',
         'R',
         vCobro,
         'DES',
         'P',
         VALOR*(-1),
         :PARAMETER.P_CODIGO_USUARIO,
         sysdate,
         NULL,
         NULL);
    
      IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
        MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
        Return;
      END IF; 	
     
     VALOR :=  ROUND(:TMP_VLOR_DESCTO - VALOR,0);
     INSERT INTO CNCPTOS_DTLLE_RCBOS
	     (CDR_RFRNCIA,          
				CDR_NMRO_RCBO,        
				CDR_CDGO_CIA,         
				CDR_TPO_RCBO,         
				CDR_ORGEN_RCDO,       
				CDR_CDGO_RCDO,        
				CDR_CDGO_CNCPTO,      
				CDR_TPO_RCDO,         
				CDR_VLOR,             
				CDR_USRIO,            
				CDR_FCHA_MDFCCION,    
				CDR_FCHA_DSDE,        
				CDR_FCHA_HSTA)
      VALUES
        (Referencia,
         Numero,
         '42',
         'R',
         'R',
         vCobro,
         'IVAD',
         'P',
         VALOR*(-1),
         :PARAMETER.P_CODIGO_USUARIO,
         sysdate,
         NULL,
         NULL);
    
      IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
        MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
        Return;
      END IF; 	
    END IF;
   END IF;
*/
      POS_V  := 1;
      POS_V  := NVL(INSTR(:LISTINSR,',',POS_V),0);
      POS_C  := NVL(INSTR(:LISTINSR,'TOT',POS_V),0);
      TAMANO := NVL(INSTR(:LISTINSR,',',POS_C),0);
      Valor  := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4,Tamano - POS_C - 4))) + Valor;
      BEGIN
         INSERT INTO RLCION_RCBOS_CJA VALUES('40',Numero,0,Fecha,0,:VALOR_LIQUIDACION,0,Factura,
            :PARAMETER.P_CODIGO_USUARIO,sysdate,'P', :PARAMETER.NMR_IDENTIFICACION,
           :PARAMETER.TPO_IDENTIFICACION);
    
          IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
            MENSAJE := 'Error al insertar <<RLCION_RCBOS_CJA>> .' || SQLERRM;
            Return;
          END IF;
      EXCEPTION WHEN OTHERS THEN 
            MENSAJE := 'Error al insertar <<RLCION_RCBOS_CJA>> .' || SQLERRM;
            Return;             	 
      END;
      BEGIN
        pk_inter_teso_sai_int.cerrar_liquidacion(Numero, :PARAMETER.P_CIA_TRO42,'E',
            TO_CHAR(Fecha,'YYYYMMDD HH24:MI:SS'));
      EXCEPTION WHEN OTHERS THEN 
            MENSAJE := 'Error al llamar procedimiento cerrar_liquidacion.' || SQLERRM;   
            RETURN;       	       	  
      END;

      Message('Se creo la liquidacion No. ' || TO_CHAR(Numero));  
      MOSTRAR_MENSAJE('Se Creo la Liquidacion No. '||Numero, 'I', FALSE);
      -- MANTIS 58553 TRASLADO POLIZAS JRIO 
      -- MANTIS 76080 SE DEBE CONSULTAR NUEVAMENTE SI LA NUEVA POLIZA ES DE POLIZA MENSUAL GGM 04/07/2019   
      BEGIN
			  SELECT NVL(POL_FCTRA_MNSUAL,'N')
			    INTO V_MENSUAL
			    FROM PLZAS
			   WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
			     AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
			     and POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO; 			
			  EXCEPTION 
			   WHEN NO_DATA_FOUND THEN
			      V_MENSUAL := :POLIZA_MENSUAL;					
			END;
			:POLIZA_MENSUAL := 	V_MENSUAL;		


      -- NOTAS CREDITO ESTUDIO INDIVIDUAL. SPPC. 23/03/2021.
      -- SE INSERTA EN LA TABLA DE NOTAS CREDITO A GENERAR SI ES UN MAYOR VALOR DE ESTUDIO
    --  IF :POLIZA_MENSUAL = 'N' THEN

        IF :TIPO = 'MPV' AND :TMP_VLOR_DESCTO > 0 THEN
    	
    	
	    	BEGIN
			     SELECT DAT_NUM
			       INTO V_VALOR_PAR
			       FROM PRMTRS_FCTRCN P
			       WHERE P.COD_CIA = 7
			         AND P.CODIGO  = 1;
			    EXCEPTION
			      WHEN OTHERS THEN
			        V_VALOR_PAR := 0;
			  END;
			    
			  -- SOLO DEBE DEJAR HACER NOTA CRÉDITO SI SOBREPASA EL VALOR DEL PARAMETRO DADO POR EL NEGOCIO.
			  -- SPPC. 11/06/2021.
			  IF :TMP_VLOR_DESCTO >=  V_VALOR_PAR THEN 
		    	  BEGIN
		          INSERT INTO NOTAS_CREDITO_CREAR
		          (SECUENCIA,SOLICITUD,LIQUIDACION,VALOR_ESTUDIO,MAYOR_VALOR_PAGADO,FECHA_RADICACION,USUARIO_CREACION,FECHA_CREACION,ESTADO,FACTURA_DIAN,FACTURA_SAI,
		           SUCURSAL,NOTA_CREDITO_CREADA,FECHA_CREACION_NOTA)
		           VALUES(SEQ_NC_IND.NEXTVAL,:SES_NMRO,Numero,:SES_VLR_ESTDIO,:TMP_VLOR_DESCTO,:SES_FCHA_INGRSO,USER,SYSDATE,'P',NULL,NULL,
		          :PARAMETER.P_CODIGO_SUCURSAL,NULL,NULL);
		     
		    	  EXCEPTION
		    	  	
		        WHEN OTHERS THEN
		            mensaje := 'Error al insertar en NOTAS_CREDITO_CREAR '|| SQLERRM;
		            RETURN;  
		    	  END;
		    	  
		   END IF;
    	  
    END IF;
    
 --END IF;

      IF :POLIZA_MENSUAL = 'S' THEN
        BEGIN
          INSERT INTO FCTRCION_SLCTDES 
            VALUES(:SES_NMRO,:SES_NMRO_PLZA,Numero,0,NULL,NVL(V_VALOR_E,0)+ NVL(v_VALOR_IVA,0),null,'N',0,NULL,0,
                   NVL(V_VALOR_E,0),NVL(v_VALOR_IVA,0),:PARAMETER.P_CODIGO_USUARIO,sysdate);     
                   
           -- Mantis # 49353 se inserta en la tabla para que al recaudar se pueda actualizar la factura mensual GGM 06/10/2016       
          BEGIN
            INSERT INTO RELACION_FACTURAS_RCBOS
            (RFR_SECUENCIA,
						 RFR_NRO_FACTURA,
						 RFR_CODIGO_CIA,
						 RFR_SUCURSAL,
						 RFR_NRO_RECIBO,
						 RFR_NRO_POLIZA,
						 RFR_FECHA_COBRO,
						 RFR_VALOR_FACTURA,
						 RFR_USUARIO,
						 RFR_FCHA_MODIFICACION)
			      VALUES(SEQ_REL_FCTRAS_RCBOS.NEXTVAL,0,'42',:PARAMETER.P_CODIGO_SUCURSAL,Numero,
			           :SES_NMRO_PLZA,SYSDATE,NVL(V_VALOR_E,0)+NVL(v_VALOR_IVA,0),:PARAMETER.P_CODIGO_USUARIO,SYSDATE);            
          EXCEPTION
            WHEN Others THEN
              mensaje := 'Error al insertar en RELACION_FACTURAS_RCBOS '|| SQLERRM; 
              RETURN;        
          END;              
        EXCEPTION
          WHEN Others THEN
            mensaje := 'Error al insertar en FCTRAS_SLCTDES '|| SQLERRM;
            RETURN;         
        END;
      END IF;
EXCEPTION
  WHEN others THEN
    Mensaje := SQLERRM;
    Mostrar_Mensaje(SQLERRM, 'I', TRUE);
END;              

```


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- CDGOS_RSLTDS: CRE_CDGO!, CRE_SUC_CDGO!, CRE_SUC_CIA_CDGO!, CRE_DSCRPCION!, CRE_ESTDO_CDGO!, CRE_TPO_RSLTDO!, CRE_USRIO!, CRE_FCHA_ACTLZCION!, CRE_CNSLTBLE, CRE_TPO_CDGO, CRE_LIMTE, DESCRIPCION_COMERCIAL, SOLUCION_POSIBLE
- RSLTDO_ESTDIO: RET_NMRO_SLCTUD!, RET_FCHA_RSLTDO!, RET_CDGO_RSLTDO!, RET_SUC_RSLTDO!, RET_SUC_CIA_CDGO!, RET_OBSRVCION!, RET_USRIO!, RET_FCHA_ACTLZCION!
- AUDTRIAS_SLCTDES: SLC_NMRO_SLCTUD!, SLC_NMRO_PLZA!, SLC_NVDAD!, SLC_VLOR_CNON, SLC_VLOR_ESTDIO, SLC_VLOR_DESCTO, SLC_USER, SLC_FECHA, SLC_USER_DESC, SLC_MOTIVO, SLC_SOLICITUD_P, SLC_CTA_ADMNSTRCION, SLC_UAR, SLC_ESTRATEGIA
- CNCPTOS_DTLLE_RCBOS: CDR_RFRNCIA!, CDR_NMRO_RCBO!, CDR_CDGO_CIA!, CDR_TPO_RCBO!, CDR_ORGEN_RCDO!, CDR_CDGO_RCDO!, CDR_CDGO_CNCPTO!, CDR_TPO_RCDO!, CDR_VLOR!, CDR_USRIO!, CDR_FCHA_MDFCCION!, CDR_FCHA_DSDE, CDR_FCHA_HSTA, CDR_CDGO_RCDO_SCNDRIO
- DTLLES_RCBOS_CJA: DRC_RFRNCIA!, DRC_NMRO_RCBO!, DRC_CDGO_CIA!, DRC_TPO_RCBO!, DRC_ORGEN_RCDO!, DRC_TPO_RFRNCIA!, DRC_CDGO_RCDO!, DRC_VLOR_PGDO!, DRC_USRIO!, DRC_FCHA_MDFCCION!, DRC_CDGO_RCDO_SCNDRIO
- FCTRCION_SLCTDES: FCS_SLCTUD!, FCS_PLZA!, FCS_LQDCION!, FCS_NMRO_FCTRA, FCS_SUC_FCTRA, FCS_VLOR_FCTRDO, FCS_FCHA_FCTRCION, FCS_PGDO, FCS_VLOR_PGDO, FCS_FCHA_PGO, FCS_RCBO, FCS_VLOR_ESTDIO, FCS_VLOR_IVA, FCS_USRIO, FCS_FCHA_MDFCCION
- NOTAS_CREDITO_CREAR: SECUENCIA!, SOLICITUD!, LIQUIDACION!, VALOR_ESTUDIO!, MAYOR_VALOR_PAGADO!, FECHA_RADICACION!, USUARIO_CREACION!, FECHA_CREACION!, ESTADO!, DESCRIPCION_ESTADO, FACTURA_DIAN, FACTURA_SAI, SUCURSAL, ID_NOTA_CREDITO, NOTA_CREDITO_CREADA, FECHA_CREACION_NOTA
- RCBOS_CJA: RCC_NMRO_RCBO!, RCC_CIA_CDGO!, RCC_TPO_RCBO!, RCC_OFI_CDGO!, RCC_NMRO_IDNTFCCION!, RCC_TPO_IDNTFCCION!, RCC_ESTDO_RCBO!, RCC_FCHA_RCBO!, RCC_VLOR_RCBO!, RCC_USRIO!, RCC_FCHA_MDFCCION!, RCC_TXTO, RCC_SUC_CDGO!, RCC_NMRO_LQDC, RCC_CIA_CDGO_TES, RCC_NMRO_MNAL, RCC_DIV_CDGO!, RCC_FCHA_LMTE_PGO, RCC_TXTO_CSION, RCC_TPO_LQDCION
- RELACION_FACTURAS_RCBOS: RFR_SECUENCIA!, RFR_NRO_FACTURA, RFR_CODIGO_CIA, RFR_SUCURSAL, RFR_NRO_RECIBO!, RFR_NRO_POLIZA, RFR_FECHA_COBRO, RFR_VALOR_FACTURA, RFR_USUARIO, RFR_FCHA_MODIFICACION
- RLCION_RCBOS_CJA: RLR_CDGO_CIA!, RLR_NMRO_RCBO_INVESA!, RLR_NMRO_RCBO!, RLR_FCHA_RCBOS!, RLR_VLOR_RCBO!, RLR_VLOR_RCBO_INVESA!, RLR_PRCTJE_HNRRIOS!, RLR_NMRO_FCTRA, RLR_USRIO, RLR_FCHA_ACTLZCION, RLR_DDA_HON, RLR_NMRO_IDNTFCCION, RLR_TPO_IDNTFCCION
- RSLTDOS_ARRNDTRIOS: REA_NMRO_SLCTUD!, REA_FCHA_RSLTDO!, REA_TPO_ESTDIO!, REA_TPO_RSLTDO!, REA_FCHA_ENTRGA!, REA_CDGO_ANLSTA!, REA_USRIO!, REA_FCHA_ACTLZCION!, REA_CLFCCION, REA_PUNTO_ATENCION
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CNCPTOS_IMPSTOS: CNI_CDGO!, CNI_CDGO_IMP!, CNI_CDGO_CNP!, CNT_VIGNTE!, IMP_USRIO!, IMP_FCHA_MDFCCION!
- CNCPTOS_RCDOS: CNR_CDGO!, CNR_DSCRPCION!, CNR_CTA_CNTBLE!, CNR_TPO_CNCPTO!, CNR_USRIO!, CNR_FCHA_MDFCCION!, CNR_CDGO_CIA!, CNR_CDGO_TNT, CNR_RPO_SUMA, CNR_ACTIVO, CNR_BSE_CSTAS, CNR_BSE_CMSNES, CNR_MRCA_AREA
- CNVRSION_TRNDOR: CNT_CMPNIA!, CNT_SCRSAL!, CNT_CLSE_ASNTO!, CNT_CMPRBNTE!, CNT_CMPNIA_TRNDOR!, CNT_AGNCIA_TRNDOR!, CNT_OFIC_CNTBLE
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- IMPSTOS: IMP_CDGO!, IMP_REGION!, IMP_BASE_IMPN!, IMP_COBR_MINM!, IMP_TASA!, IMP_CADA!, IMP_ABREV!, IMP_CAL_COBRO!, IMP_DESCPSION!, IMP_USRIO!, IMP_FCHA_MDFCCION!, IMP_FCHA_VGNCIA
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- PRMTRS_FCTRCN: COD_TAB!, CODIGO, CODIGO1, CODIGO2, DAT_OBS, DAT_CAR, DAT_NUM, COD_CAMPO, COD_RAMO!, COD_SECC!, COD_CIA!, FECHA_ACT!, RANGO1, RANGO2, RANGO3, USUARIO, FECHA_BAJA, FECHA_ALTA, DAT_OBS2, RANGO4, COD_AGENCIA, DAT_CAR2, DAT_CAR3, DAT_CAR4, SECUENCIA!, PROCESO
- VALIDA_CONTRON: SALIDA
- NUMERACIONR.TRAE_SECUENCIA(COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO IN VARCHAR2, SECUENCIA IN VARCHAR2, VALOR OUT NUMBER) [sobrecarga 2 agrega NRECIBO IN NUMBER]
- PKG_OPERACION.FUN_VALOR_IVA() RETURN NUMBER
- PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION(V_NUM_LIQUIDACION IN NUMBER, V_COD_CIA IN NUMBER, V_SUB_TIPO_ORD IN VARCHAR2, V_FECHA_SATELITE IN VARCHAR2)
- PK_INTER_TESO_SAI_INT.DET_CONCEPTO(V_NUM_LIQUIDACION IN NUMBER, V_COD_CPTO_COB_PAG IN VARCHAR2, V_CONCEPTO_IMPUESTO IN VARCHAR2, V_DESC_IMPTO IN VARCHAR2, V_VALOR_MOVIMIENTO IN NUMBER)
- PK_INTER_TESO_SAI_INT.NUEVO_DOCU(V_NUM_LIQUIDACION IN VARCHAR2, V_COD_CIA IN NUMBER, V_SUB_TIPO_ORD IN VARCHAR2, V_COD_BENEF IN NUMBER, V_TDOC_TERCERO IN VARCHAR2, V_COD_ACT_BENEF IN NUMBER, V_VALOR_TOTAL_LIQUIDACION IN NUMBER, V_CPTO_TESO IN VARCHAR2, V_COD_OFIC_CONTAB IN NUMBER, V_DESCRIPCION113 IN VARCHAR2, V_TEXTO113 IN VARCHAR2, V_NUMERO_POLIZA IN VARCHAR2, V_COBRADOR IN VARCHAR2)
- PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO(V_NUM_LIQUIDACION IN NUMBER, V_COD_CPTO_COB_PAG IN VARCHAR2, V_DESC_CPTO IN VARCHAR2, V_VALOR_TOTAL_CONCEPTO IN NUMBER)
- ASIGNAR_ANALISTA_UNIDAD(NMRO_SOLICITUD IN NUMBER, UNIDAD IN VARCHAR2, CANON IN NUMBER, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2) RETURN VARCHAR2
- Secuencias: SEQ_NC_IND, SEQ_REL_FCTRAS_RCBOS
