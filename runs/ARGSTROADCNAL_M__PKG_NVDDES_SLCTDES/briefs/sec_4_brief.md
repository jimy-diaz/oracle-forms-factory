# Brief de la sección 4: ADMSISA.PKG_NVDDES_SLCTDES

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

### PRC_VALIDAR_AC_APROBADO(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: AC: el ultimo resultado de estudio debe ser tipo '01' estricto (leido por PRC_VALIDAR_RESULTADO_PREVIO); si no => 1026.
- Reglas: RN-AC-APR
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_RADICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: AC y TS: SES_FCHA_INGRSO no debe superar 3 meses (ADD_MONTHS); si no => 1018 con mensaje segun la novedad.
- Reglas: RN-RAD
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_AC_POLIZA_CANON(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: AC: POLIZA_DESTINO distinta de la poliza actual => 1004; canon nulo o <=0 => 1005 (sin autocorreccion en miles).
- Reglas: RN-NEW-11, RN-06, RN-NEW-07
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_TS_APROBACION(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TS: toma MAX(RET_FCHA_RSLTDO) de RSLTDO_ESTDIO, cruza los subcodigos de esa fecha con CDGOS_RSLTDS (sucursal 2501) y permite si hay algun '01' o algun '02' en {18,59,121,122}; si no (o no clasificado) => 1017.
- Reglas: RN-APR
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_TS_TRASLADOS(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TS: cuenta filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud excluyendo la poliza 999; >= 2 => 1019 (supuesto D-07).
- Reglas: RN-TRA
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_TS_POLIZA_DESTINO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TS: poliza destino obligatoria y existente en PLZAS (numero, clase y ramo) => 1007; estado V o T => 1008; deja en el contexto tomador, estado y factura mensual del destino.
- Reglas: RN-016, RN-017, RN-NEW-07
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_TS_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TS con DIRECCION: estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estandar NULL => 1014) y valida la ciudad por CODIGO_CODAZZI en DIVISION_POLITICAS (inexistente => 1015); deja la direccion estandarizada en el contexto; sin DIRECCION no valida ni modifica.
- Reglas: RN-NEW-21
- Llama a: PRC_SET_ERROR

### PRC_CONSOLIDAR_APLAZAMIENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Paso 4-apl/4-ter: con rechazos ya descartados decide aplazamiento por incremento > 20% (AC: 1020; TS: 1020), solo LMI > 0 (1021, TS) o ambos (1025, TS) y deja en el contexto codigo y subcodigos 190/191 mas los permitidos; prevalecen aunque el indicador sea 'S' u origen 999.
- Reglas: RN-20-AC, RN-20-TS, RN-LMI, RN-20-LMI, RN-NEW-22
- Llama a: PRC_SET_ERROR

### PRC_DETERMINAR_RESULTADO_TS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Paso 4-quater: si TS paso todo, decide conservar el resultado vigente (indicador 'S' o poliza origen 999 => 1031, estado APROBADO si 01 / APLAZADO si 02) o resultado 02-189 (1024, estado APLAZADO, categoria OK) y lo deja en el contexto.
- Reglas: RN-TS-GRP, RN-TS-OK, RN-NEW-22
- Llama a: -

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
- D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018, 1019, 1026, 1027, 1014 y 1015. PROPUESTA ACEPTADA: 1007, 1014, 1015 VALIDACION 400; 1013, 1018, 1019, 1026, 1027 CONFLICTO 409, segun el catalogo de codigos de este diseno.
- D-04: Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, observacion, marca D/P, analista) y el tipo del arrendatario principal que decide 01/02. PROPUESTA ACEPTADA: Verificar contra la base y el pack_index antes de generar el cuerpo; el diseno asume una fila por subcodigo en RSLTDO_ESTDIO y una fila por arrendatario en RSLTDOS_ARRNDTRIOS.
- D-06: Fuente del limite de indemnizacion (LMI > 0) del requerimiento (DA-15). PROPUESTA ACEPTADA: Usar SLCTDES_ESTDIOS.SES_LMTE_INDMNZCON leida en PRC_CARGAR_SOLICITUD; negocio debe confirmar la columna.
- D-07: Conteo de traslados completados (DA-16): supuesto sin confirmar. PROPUESTA ACEPTADA: Contar filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud, excluyendo SLC_NMRO_PLZA = 999, y rechazar con 1019 si son >= 2.
- D-09: USUARIO nulo: el requerimiento lo marca obligatorio pero sin codigo de rechazo. PROPUESTA ACEPTADA: Rechazar con 1012 en PRC_APLICAR_DEFAULTS_FIJOS porque alimenta auditoria y recibo.
- D-11: Codigo para DIVPOL_CODIGO ausente cuando llega DIRECCION (confianza media del catalogo). PROPUESTA ACEPTADA: Usar 1015 (VALIDACION).
- D-14: Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_DEFAULT del requerimiento; el valor de ENTRADA CLASE/RAMO podria cambiar el filtro de PLZAS. PROPUESTA ACEPTADA: Usar CLASE y RAMO de la entrada (ya con default) como filtro de PLZAS, sin constantes duplicadas.
- D-15: Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene categoria OK. La forma no distingue estados; el contrato exige enrutar por CATEGORIA. PROPUESTA ACEPTADA: Mantener FUN_CATEGORIA devolviendo OK para 1024 y 1031 y documentar que 1022/1023 salen con estado ERROR y categoria NOTIFICACION.

## Reglas a implementar

### RN-016 (directa, estado, TS)
- Descripción: Traslado: la póliza destino digitada debe existir en PLZAS (por número, clase y ramo del parámetro). Al validar carga el nombre del tomador (DSP_PLZA vía PK_TERCEROS.F_NOMBRES), el estado (:ESTADO) y si es de factura mensual (POLIZA_MENSUAL_TS). POST-QUERY aplica la misma verificación de existencia para la póliza actual.
- Regla: SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION), POL_ESTADO_PLZA, NVL(POL_FCTRA_MNSUAL,'N') INTO :DSP_PLZA, :ESTADO, :POLIZA_MENSUAL_TS FROM PLZAS WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE AND POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; NO_DATA_FOUND
- Mensaje: La póliza digitada no existe.
- Tablas: PLZAS
- Origen: WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) (fmt:L2102-L2125)
- Nota del clasificador: póliza destino debe indicarse y existir; falla => 1007 (Q-035 duplicada)

### RN-017 (directa, estado, TS)
- Descripción: Traslado: la póliza destino debe estar vigente (estado V o T; a diferencia de R-003, aquí R no es aceptada).
- Regla: :ESTADO <> 'V' AND :ESTADO <> 'T'
- Mensaje: La póliza digitada no se encuentra vigente. No puede realizar la operación.
- Tablas: PLZAS
- Origen: WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) (fmt:L2102-L2125)
- Nota del clasificador: póliza destino vigente (V/T); falla => 1008 CONFLICTO (Q-036 duplicada)

### RN-06 (directa, validacion_campo, AC)
- Descripción: REEMPLAZA R-010 (para AC). En AC el canon es obligatorio y debe ser > 0; no se restaura el valor anterior sino que se rechaza. El canon se recibe completo (sin autocorrección en miles). En TS un canon 0/nulo conserva el vigente.
- Regla: AC y (CANON IS NULL OR CANON <= 0) => codigo 1005
- Mensaje: -
- Tablas: -
- Origen: REQ 4.2 (8) / 5.1 (req:requerimiento.md:L416)
- Nota del clasificador: reemplaza R-010: en AC el canon es obligatorio y > 0 => 1005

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

### RN-AC-APR (directa, precondicion, AC)
- Descripción: La Ampliación de Canon exige estudio APROBADO: el último resultado debe ser tipo '01' estricto. Es más estricta que la regla de TS. La forma no valida el tipo de resultado en AC.
- Regla: último resultado de estudio no es tipo '01' => codigo 1026
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.2 (6) (req:requerimiento.md:L413)
- Nota del clasificador: AC exige estudio aprobado (último resultado tipo '01') => 1026

### RN-APR (directa, precondicion, TS)
- Descripción: Regla de aprobación para TS (PRC_VALIDAR_APROBADA): toma la última fecha de resultado (MAX(RET_FCHA_RSLTDO)) en RSLTDO_ESTDIO, lee todos los subcódigos de esa fecha, los cruza con CDGOS_RSLTDS de la sucursal 2501 y permite el traslado si hay al menos un subcódigo tipo '01' o al menos uno tipo '02' dentro de la lista C_SUBCDGS_APLAZ_TS = 18, 59, 121, 122. Es de todo o nada sobre la existencia; un 190 no invalida. El 61 ya no está en la lista. Si no hay resultado no duplica error (lo cubre 1013); si el catálogo no clasifica el subcódigo, rechaza.
- Regla: NOT (count(subcódigos tipo '01') > 0 OR count(subcódigos tipo '02' IN (18,59,121,122)) > 0) => codigo 1017, regla RN-APR, categoria CONFLICTO
- Mensaje: -
- Tablas: RSLTDO_ESTDIO, CDGOS_RSLTDS
- Origen: REQ 4.3 (6) / 4.4 (req:requerimiento.md:L451)
- Nota del clasificador: regla de aprobación para TS (01 o 02 con 18/59/121/122) => 1017

### RN-LMI (directa, calculo, TS)
- Descripción: Límite de indemnización (LMI) > 0 en TS: no se ejecuta el traslado; se aplaza con resultado 02-191 más los permitidos conservados, aunque el indicador sea 'S' u origen 999. No dice de qué columna ni tabla sale el valor de LMI.
- Regla: TS y LMI > 0 (sin superar 20%) => codigo 1021 (APLAZADO, CONFLICTO, RN-LMI) con resultado 02 + 191 + permitidos
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.3 (14b) (req:requerimiento.md:L443)
- Nota del clasificador: TS con límite de indemnización > 0 => 1021; el requerimiento no indica de dónde sale el valor del LMI: definir en Gate 1

### RN-NEW-07 (directa, validacion_campo, AC,TS)
- Descripción: Parámetros obligatorios sin default: SOLICITUD, USUARIO, CANON (AC), POLIZA_DESTINO (TS) y TIPO_NOVEDAD cuando se usa PRC_EJECUTAR_NOVEDAD. DIVPOL_CODIGO es obligatorio solo si llega DIRECCION. SOLICITUD nula se reporta 1001.
- Regla: SOLICITUD nula => codigo 1001; CANON 0/nulo (AC) => codigo 1005; POLIZA_DESTINO nula (TS) => codigo 1007; DIRECCION informada sin DIVPOL_CODIGO => rechazo
- Mensaje: -
- Tablas: -
- Origen: REQ 3.1.1 / 3.3 (req:requerimiento.md:L198)
- Nota del clasificador: parámetros obligatorios sin default; confianza media: DIVPOL_CODIGO sin DIRECCION y rechazo por DIVPOL ausente no tienen código definido (proponer 1015)

### RN-NEW-11 (directa, validacion_campo, AC)
- Descripción: AC no permite cambiar de póliza: si se envía POLIZA_DESTINO distinta de la póliza actual se rechaza.
- Regla: POLIZA_DESTINO <> SES_NMRO_PLZA actual => codigo 1004
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 4.2 (7) (req:requerimiento.md:L415)
- Nota del clasificador: AC no permite cambiar de póliza => 1004

### RN-NEW-21 (directa, validacion_campo, TS)
- Descripción: Dirección del inmueble (solo TS, si llega DIRECCION): se valida/estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estándar NULL => formato inválido) y se valida que la ciudad exista por CODIGO_CODAZZI en DIVISION_POLITICAS (DIVPOL_CODIGO). En AC la dirección, DIVPOL_CODIGO y TELEFONO no se procesan.
- Regla: estándar de dirección NULL => codigo 1014; DIVPOL_CODIGO sin ciudad en DIVISION_POLITICAS => codigo 1015
- Mensaje: Dirección Urbana No Cumple Estandarización
- Tablas: DIVISION_POLITICAS, DIRECCIONES
- Origen: REQ 4.3 (13) / 8.2 (req:requerimiento.md:L441)
- Nota del clasificador: dirección del inmueble en TS: formato inválido => 1014, ciudad inexistente => 1015

### RN-NEW-22 (directa, estado, TS)
- Descripción: Prevalencia de validaciones en TS (orden de decisión fijo): 1) cualquier rechazo (1007, 1008, 1011, 1014, 1017, 1018, 1019...) termina sin ejecutar nada aunque el indicador sea 'S'; 2) si no hay rechazo pero se supera 20% y/o hay LMI, no se ejecuta y se aplaza con 1020/1021/1025 (conservan los permitidos pero no el resultado 01 ni se convierten en 1031); 3) solo si pasó todo, se decide entre 1031 e 1024.
- Regla: rechazo => termina; ELSIF 20% o LMI => 1020/1021/1025; ELSE indicador 'S' u origen 999 => 1031 ELSE 1024
- Mensaje: -
- Tablas: -
- Origen: REQ 4.5.3 (req:requerimiento.md:L544)
- Nota del clasificador: prevalencia de validaciones en TS: rechazo, luego aplazamientos, luego 1031/1024

### RN-RAD (directa, precondicion, AC,TS)
- Descripción: La radicación de la solicitud no debe superar 3 meses (SES_FCHA_INGRSO). En AC se evalúa tras la regla de estudio aprobado; en TS tras la regla de aprobación (1017). El mensaje nombra «la ampliacion de canon» o «el traslado» según la novedad. Regla nueva, no existe en la forma.
- Regla: radicación (SES_FCHA_INGRSO) mayor a 3 meses => codigo 1018
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 4.2 (6-bis) / 4.3 (7) (req:requerimiento.md:L414)
- Nota del clasificador: radicación mayor a 3 meses => 1018

### RN-TRA (directa, precondicion, TS)
- Descripción: Un traslado no puede superar 2 traslados completados de la solicitud (conteo vía AUDTRIAS_SLCTDES); los que vienen de póliza 999 (C_POLIZA_DEFAULT) no cuentan.
- Regla: traslados completados (excluye origen 999) >= 2 => codigo 1019
- Mensaje: -
- Tablas: AUDTRIAS_SLCTDES
- Origen: REQ 4.3 (8) (req:requerimiento.md:L610)
- Nota del clasificador: máximo 2 traslados (excluye origen 999) => 1019; el conteo por AUDTRIAS_SLCTDES tiene confianza media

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
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2102-L2125 | WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA)
IF :SES.SES_NMRO_PLZA IS NOT NULL THEN
 BEGIN
  SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION),
         POL_ESTADO_PLZA,NVL(POL_FCTRA_MNSUAL,'N')
    INTO :DSP_PLZA,:ESTADO,:POLIZA_MENSUAL_TS
    FROM PLZAS
   WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
     AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
     and POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO;


  IF :ESTADO <> 'V' AND :ESTADO <> 'T' THEN
    MOSTRAR_MENSAJE('La póliza digitada no se encuentra vigente. No puede realizar la operación.','E',TRUE);
  END IF;

  EXCEPTION 
   WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('La póliza digitada no existe.','E',TRUE);

 END;

END IF;

```


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- CDGOS_RSLTDS: CRE_CDGO!, CRE_SUC_CDGO!, CRE_SUC_CIA_CDGO!, CRE_DSCRPCION!, CRE_ESTDO_CDGO!, CRE_TPO_RSLTDO!, CRE_USRIO!, CRE_FCHA_ACTLZCION!, CRE_CNSLTBLE, CRE_TPO_CDGO, CRE_LIMTE, DESCRIPCION_COMERCIAL, SOLUCION_POSIBLE
- RSLTDO_ESTDIO: RET_NMRO_SLCTUD!, RET_FCHA_RSLTDO!, RET_CDGO_RSLTDO!, RET_SUC_RSLTDO!, RET_SUC_CIA_CDGO!, RET_OBSRVCION!, RET_USRIO!, RET_FCHA_ACTLZCION!
- AUDTRIAS_SLCTDES: SLC_NMRO_SLCTUD!, SLC_NMRO_PLZA!, SLC_NVDAD!, SLC_VLOR_CNON, SLC_VLOR_ESTDIO, SLC_VLOR_DESCTO, SLC_USER, SLC_FECHA, SLC_USER_DESC, SLC_MOTIVO, SLC_SOLICITUD_P, SLC_CTA_ADMNSTRCION, SLC_UAR, SLC_ESTRATEGIA
- DIVISION_POLITICAS: CODIGO, NOMBRE, ABREVIATURA, NIV_CODIGO, DIVPOL_CODIGO, INDICATIVO_TELEFONICO, USUARIO_CREACION, FECHA_CREACION, USUARIO_MODIFICACION, FECHA_MODIFICACION, CODIGO_CODAZZI, NACIONALIDAD, CODIGO_TRONADOR, VALOR_RIESGO, CODIGO_SEGMENTO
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
- NUMERACIONR.TRAE_SECUENCIA(COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO IN VARCHAR2, SECUENCIA IN VARCHAR2, VALOR OUT NUMBER) [sobrecarga 2 agrega NRECIBO IN NUMBER]
- PKG_OPERACION.FUN_VALOR_IVA() RETURN NUMBER
- PK_TERCEROS.F_NOMBRES(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2
- PK_TERCEROS.PRC_VALIDAR_DIRECCION(P_DIRECCION IN VARCHAR2, P_DIRECCION_ESTANDAR OUT VARCHAR2, P_MENSAJE_SALIDA OUT VARCHAR2, P_CODIGO_SALIDA OUT NUMBER)
