# Brief de especificación: ADMSISA.PKG_NVDDES_SLCTDES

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


## Campos de T_ENTRADA

- SOLICITUD NUMBER obligatorio=True default=None: Numero de solicitud (SES_NMRO). Nula => 1001.
- TIPO_NOVEDAD VARCHAR2(3) obligatorio=True default=None: AC o TS. Lo fuerzan las fachadas PRC_AMPLIACION_CANON y PRC_TRASLADO; en PRC_EJECUTAR_NOVEDAD viene del consumidor. Otro valor => 1012.
- USUARIO VARCHAR2(30) obligatorio=True default=None: Usuario autenticado; alimenta SES_USRIO, SES_USRIO_DESC, usuario del recibo y de las filas de resultado.
- CANON NUMBER obligatorio=False default=None: Canon completo (no en miles). AC: obligatorio y > 0 (1005). TS: 0/NULL conserva el canon vigente.
- CUOTA_ADMON NUMBER obligatorio=False default=0: Cuota de administracion completa. NULL => 0; negativa => conserva la cuota vigente.
- POLIZA_DESTINO NUMBER obligatorio=False default=None: Obligatoria en TS (1007). En AC, si difiere de la poliza actual => 1004.
- MISMO_GRUPO_EMPRESARIAL VARCHAR2(1) obligatorio=False default='N': Solo TS. NULL => 'N'; solo 'S' o 'N'; otro valor => 1012 RN-GRP. En AC se fuerza a 'N'.
- SUCURSAL VARCHAR2(5) obligatorio=False default=C_SUCURSAL_DEFAULT: Sucursal base para derivar ambiente. Default '2501'.
- PUNTO_ATENCION VARCHAR2(3) obligatorio=False default=C_PUNTO_ATENCION_DEFAULT: Punto de atencion. Default '01'; 1002 solo como salvaguarda.
- VALOR_DESCUENTO NUMBER obligatorio=False default=0: Descuento del consumidor. Con C_DESCONTAR_LIQUIDACION='S' se ignora (descuento = estudio de la novedad); con 'N' NULL o <=0 se toma 0.
- TIPO_CONCEPTO VARCHAR2(3) obligatorio=False default=None: DES, VPM, MPV o NULL. Con interruptor 'S' se ignora y se aplica 'DES'.
- CORRELACION_ID VARCHAR2(60) obligatorio=False default=None: Id de correlacion para trazabilidad (PRC_LOG).
- DIRECCION VARCHAR2(200) obligatorio=False default=None: Solo TS. Si llega se valida/estandariza y se persiste en DIRECCIONES.
- DIVPOL_CODIGO NUMBER obligatorio=False default=None: Codigo Codazzi de la ciudad. Obligatorio solo si llega DIRECCION.
- TELEFONO NUMBER obligatorio=False default=None: Telefono del inmueble (solo TS).
- ACTIVIDAD NUMBER obligatorio=False default=C_ACTIVIDAD_DEFAULT: Actividad del documento de liquidacion en Tronador (NVL(ACTIVIDAD,1)).
- CIA VARCHAR2(2) obligatorio=False default=C_CIA_DEFAULT: Compania. Default '40'.
- CIA_INVSA VARCHAR2(2) obligatorio=False default=C_CIA_INVSA_DEFAULT: Compania INVESA. Default '42'.
- CIA_TRO NUMBER obligatorio=False default=None: Compania Tronador; si NULL se deriva de CNVRSION_TRNDOR.
- AGENCIA_TRO NUMBER obligatorio=False default=None: Agencia Tronador; si NULL se deriva de CNVRSION_TRNDOR.
- RAMO VARCHAR2(2) obligatorio=False default=C_RAMO_DEFAULT: Ramo de PLZAS. Default '12'.
- CLASE VARCHAR2(2) obligatorio=False default=C_CLASE_DEFAULT: Clase de PLZAS. Default '00'.
- CIUDAD NUMBER obligatorio=False default=None: Ciudad; si NULL se deriva de PRMTROS (modulo 6, codigo 3) filtrando por sucursal y compania.
- OFICINA VARCHAR2(2) obligatorio=False default=None: Oficina; si NULL se deriva de PRMTROS (modulo 6, codigo 2) filtrando por sucursal y compania.
- CON_TESO VARCHAR2(10) obligatorio=False default=None: Concepto de tesoreria; si NULL se deriva de CG_REF_CODES dominio CONCEP_TESORERIA (RV_LOW_VALUE = CIA_INVSA, concepto en RV_MEANING).

## Constantes

- C_NOVEDAD_AC VARCHAR2(2) := 'AC'  -- Tipo de novedad ampliacion de canon.
- C_NOVEDAD_TS VARCHAR2(2) := 'TS'  -- Tipo de novedad traslado.
- C_SUCURSAL_DEFAULT VARCHAR2(5) := '2501'  -- Sucursal por defecto (DA-11, requerimiento 3.1.1 A).
- C_PUNTO_ATENCION_DEFAULT VARCHAR2(3) := '01'  -- Punto de atencion por defecto.
- C_CIA_DEFAULT VARCHAR2(2) := '40'  -- Compania por defecto; tambien compania de RLCION_RCBOS_CJA.
- C_CIA_INVSA_DEFAULT VARCHAR2(2) := '42'  -- Compania INVESA por defecto; compania del recibo y de tesoreria.
- C_RAMO_DEFAULT VARCHAR2(2) := '12'  -- Ramo por defecto; filtro de PLZAS (resuelve DA-09).
- C_CLASE_DEFAULT VARCHAR2(2) := '00'  -- Clase por defecto; filtro de PLZAS (resuelve DA-09).
- C_ACTIVIDAD_DEFAULT NUMBER := 1  -- Actividad por defecto del documento Tronador.
- C_POLIZA_DEFAULT NUMBER := 999  -- Poliza origen 999: conserva resultado y no cuenta como traslado.
- C_POLIZA_INMOBILIARIA_483 NUMBER := 483  -- Poliza origen inmobiliaria que se notifica (1022).
- C_POLIZA_BROKER_1993 NUMBER := 1993  -- Poliza origen de broker (1023).
- C_POLIZA_BROKER_1994 NUMBER := 1994  -- Poliza origen de broker (1023).
- C_POLIZA_BROKER_1995 NUMBER := 1995  -- Poliza origen de broker (1023).
- C_DESCONTAR_LIQUIDACION VARCHAR2(1) := 'S'  -- Interruptor de cobro: 'S' sin cobro (descuento = estudio, concepto DES); 'N' cobro.
- C_CONCEPTO_DESCUENTO VARCHAR2(3) := 'DES'  -- Concepto de descuento por defecto.
- C_CONCEPTO_VPM VARCHAR2(3) := 'VPM'  -- Menor valor pagado: liquidacion = estudio - descuento.
- C_CONCEPTO_MPV VARCHAR2(3) := 'MPV'  -- Mayor valor pagado: liquidacion = estudio + descuento.
- C_CONCEPTO_ESTUDIO VARCHAR2(3) := 'PSE'  -- Concepto de recaudo del estudio (IVA y division del recibo).
- C_CONCEPTO_IVA_RECIBO VARCHAR2(4) := 'IVAS'  -- Concepto de IVA del recibo.
- C_IMPUESTO_IVA VARCHAR2(3) := 'IVA'  -- Codigo del impuesto IVA en IMPSTOS.
- C_REGION_NACIONAL VARCHAR2(4) := '0000'  -- Region nacional de IMPSTOS; la region de la sucursal prevalece.
- C_PORC_MAX_INCREMENTO NUMBER := 20  -- Incremento maximo de canon+cuota sin aplazar (%).
- C_RELACION_CUOTA_CANON NUMBER := 0.5  -- Si cuota/canon >= 0.5 la base del estudio es canon + cuota.
- C_MESES_MAX_RADICACION NUMBER := 3  -- Antiguedad maxima de la radicacion en meses.
- C_MAX_TRASLADOS NUMBER := 2  -- Maximo de traslados completados por solicitud.
- C_TOLERANCIA_ESTUDIO NUMBER := 10  -- Diferencias de estudio entre 1 y 10 se tratan como 0.
- C_TIPO_RESULTADO_APROBADO VARCHAR2(2) := '01'  -- Tipo de resultado aprobado.
- C_TIPO_RESULTADO_APLAZADO VARCHAR2(2) := '02'  -- Tipo de resultado aplazado.
- C_SUBCDGO_TRASLADO_OK NUMBER := 189  -- Subcodigo 02-189 del traslado ejecutado (1024).
- C_SUBCDGO_INCREMENTO NUMBER := 190  -- Subcodigo 02-190 aplazamiento por incremento > 20%.
- C_SUBCDGO_LMI NUMBER := 191  -- Subcodigo 02-191 aplazamiento por limite de indemnizacion.
- C_SUBCDGS_APLAZ_TS T_LISTA_SUBCODIGOS := T_LISTA_SUBCODIGOS(18, 59, 121, 122)  -- Subcodigos 02 que permiten el traslado y que se conservan (RN-APR, RN-NEW-37).
- C_SUCURSAL_CODIGOS_RESULTADO VARCHAR2(5) := '2501'  -- Sucursal del catalogo CDGOS_RSLTDS (CRE_SUC_CDGO).
- C_MARCA_DEFINITIVO VARCHAR2(1) := 'D'  -- Marca de resultado definitivo (cierra la solicitud).
- C_MARCA_PROVISIONAL VARCHAR2(1) := 'P'  -- Marca de resultado provisional del reestudio.
- C_ANALISTA_DEFINITIVO VARCHAR2(3) := '999'  -- Analista asignado al resultado definitivo.
- C_TIPO_SOLICITUD_REESTUDIO VARCHAR2(2) := 'RE'  -- SES_TPO_SLCTUD durante el reestudio.
- C_TIPOS_SIN_ESTUDIO T_LISTA_TIPOS := T_LISTA_TIPOS('IN','IP','PR','AJ')  -- Tipos de solicitud para los que el estudio es 0 y SES_TPO_SLCTUD no cambia.
- C_TIPO_SOLICITUD_INDUCCION VARCHAR2(2) := 'IN'  -- Con tipo IN no se genera recibo.
- C_MODULO_PRMTROS VARCHAR2(1) := '6'  -- Modulo de PRMTROS (PAR_MDLO).
- C_CODIGO_PRMTROS_OFICINA VARCHAR2(1) := '2'  -- Codigo PRMTROS de oficina (PAR_CDGO); valor en PAR_RFRNCIA.
- C_CODIGO_PRMTROS_CIUDAD VARCHAR2(1) := '3'  -- Codigo PRMTROS de ciudad (PAR_CDGO); valor en PAR_RFRNCIA.
- C_TIPO_CONVERSION_TRONADOR VARCHAR2(3) := 'RAR'  -- Tipo de conversion en CNVRSION_TRNDOR.
- C_DOMINIO_SECUENCIA VARCHAR2(10) := 'SECUENCIA'  -- Dominio de CG_REF_CODES con la secuencia de numeracion (RV_LOW_VALUE = sucursal || compania).
- C_DOMINIO_CONCEP_TESORERIA VARCHAR2(20) := 'CONCEP_TESORERIA'  -- Dominio de CG_REF_CODES del concepto de tesoreria.
- C_DOCUMENTO_RECIBO_CAJA VARCHAR2(20) := 'Recibo Caja'  -- Documento para NUMERACIONR.TRAE_SECUENCIA.
- C_CODIGO_COBRO_ESTUDIO VARCHAR2(2) := '70'  -- Codigo de cobro del recibo de estudio de solicitud.
- C_TIPO_RECIBO VARCHAR2(1) := 'R'  -- Tipo de recibo de caja.
- C_ESTADO_RECIBO_TRAMITADO VARCHAR2(1) := 'T'  -- Estado inicial del recibo.
- C_TIPO_DOCUMENTO_TRONADOR VARCHAR2(1) := 'E'  -- Tipo de documento enviado a Tronador.
- C_MAX_LONG_DESCRIPCION NUMBER := 200  -- Longitud maxima de la descripcion del documento Tronador.
- C_PARAM_FCTRCN_CIA NUMBER := 7  -- COD_CIA de PRMTRS_FCTRCN para el umbral de nota credito.
- C_PARAM_FCTRCN_CODIGO NUMBER := 1  -- CODIGO de PRMTRS_FCTRCN para el umbral de nota credito.
- C_TIPO_POLIZA_COLECTIVA VARCHAR2(1) := 'C'  -- POL_TPOPLZA de polizas colectivas.
- C_ESTADOS_POLIZA_ACTUAL T_LISTA_TIPOS := T_LISTA_TIPOS('V','R','T')  -- Estados vigentes de la poliza actual.
- C_ESTADOS_POLIZA_DESTINO T_LISTA_TIPOS := T_LISTA_TIPOS('V','T')  -- Estados vigentes de la poliza destino.

## Códigos de resultado (PLS_INTEGER)

- C_OK := 0  -- OK, HTTP 200: Operacion ejecutada correctamente.
- C_ERR_SOLICITUD_NO_EXISTE := 1001  -- NO_ENCONTRADO, HTTP 404: Solicitud nula o inexistente en SLCTDES_ESTDIOS.
- C_ERR_PUNTO_ATENCION_NULO := 1002  -- VALIDACION, HTTP 400: Salvaguarda: punto de atencion nulo tras el paso 0; no se emite en uso normal.
- C_ERR_POLIZA_NO_VIGENTE := 1003  -- CONFLICTO, HTTP 409: La poliza actual no esta vigente (V, R, T).
- C_ERR_AC_CAMBIO_POLIZA := 1004  -- VALIDACION, HTTP 400: AC no permite cambiar de poliza.
- C_ERR_CANON_OBLIGATORIO := 1005  -- VALIDACION, HTTP 400: En AC el canon es obligatorio y mayor a cero.
- C_ERR_POLIZA_DESTINO := 1007  -- VALIDACION, HTTP 400: Poliza destino nula o inexistente (TS).
- C_ERR_POLIZA_DESTINO_NO_VIGENTE := 1008  -- CONFLICTO, HTTP 409: La poliza destino no esta vigente (V, T).
- C_ERR_LIQUIDACION_NEGATIVA := 1009  -- VALIDACION, HTTP 422: Liquidacion (estudio - descuento) negativa; solo alcanzable con interruptor 'N'.
- C_ERR_SIN_ARRENDATARIOS := 1010  -- CONFLICTO, HTTP 409: La solicitud no tiene arrendatarios vigentes o alguno sin tipo de arrendatario.
- C_ERR_SIN_TARIFA_ESTUDIO := 1011  -- CONFLICTO, HTTP 409: No existe valor estipulado de estudio para la base (RN-39).
- C_ERR_PARAMETRO_INVALIDO := 1012  -- VALIDACION, HTTP 400: Tipo de novedad no soportado, indicador de grupo invalido, sin conversion Tronador o poliza de consulta invalida.
- C_ERR_SIN_RESULTADO_PREVIO := 1013  -- CONFLICTO, HTTP 409: La solicitud no tiene resultado de estudio previo.
- C_ERR_DIRECCION_FORMATO := 1014  -- VALIDACION, HTTP 400: Direccion urbana no cumple estandarizacion (TS).
- C_ERR_DIVPOL_INVALIDO := 1015  -- VALIDACION, HTTP 400: Ciudad (DIVPOL_CODIGO) inexistente o ausente cuando llega DIRECCION (TS).
- C_ERR_TS_NO_APROBADA := 1017  -- CONFLICTO, HTTP 409: El resultado del estudio no permite el traslado (RN-APR).
- C_ERR_RADICACION_VENCIDA := 1018  -- CONFLICTO, HTTP 409: La radicacion supera 3 meses.
- C_ERR_MAX_TRASLADOS := 1019  -- CONFLICTO, HTTP 409: La solicitud ya tiene 2 traslados completados.
- C_APLZ_INCREMENTO_20 := 1020  -- CONFLICTO, HTTP 409: Incremento mayor al 20%: no se ejecuta, se aplaza 02-190 (estado APLAZADO).
- C_APLZ_LMI := 1021  -- CONFLICTO, HTTP 409: Limite de indemnizacion > 0 en TS: se aplaza 02-191 (estado APLAZADO).
- C_NTF_POLIZA_INMOBILIARIA := 1022  -- NOTIFICACION, HTTP 409: Poliza origen 483: notificar a la inmobiliaria; sin escritura (estado ERROR).
- C_NTF_POLIZA_BROKER := 1023  -- NOTIFICACION, HTTP 409: Poliza origen de broker: notificar al broker; sin escritura (estado ERROR).
- C_APLZ_TRASLADO_EJECUTADO := 1024  -- OK, HTTP 200: Traslado ejecutado con resultado 02-189 (estado APLAZADO, categoria OK).
- C_APLZ_INCREMENTO_LMI := 1025  -- CONFLICTO, HTTP 409: Incremento > 20% y LMI > 0: se aplaza 02-190 + 02-191.
- C_ERR_AC_NO_APROBADA := 1026  -- CONFLICTO, HTTP 409: AC exige ultimo resultado aprobado tipo 01.
- C_ERR_SOLICITUD_ASEGURADA := 1027  -- CONFLICTO, HTTP 409: La solicitud ya esta asegurada como riesgo vigente.
- C_ERR_POLIZA_CONSULTA_NO_EXISTE := 1028  -- NO_ENCONTRADO, HTTP 404: Consulta de inmobiliaria: la poliza no existe.
- C_ERR_SIN_INMOBILIARIA := 1029  -- NO_ENCONTRADO, HTTP 404: La poliza no tiene inmobiliaria con nombre registrado.
- C_ERR_POLIZA_NO_COLECTIVA := 1030  -- VALIDACION, HTTP 400: Consulta de inmobiliaria: la poliza no es colectiva.
- C_OK_TRASLADO_CONSERVA := 1031  -- OK, HTTP 200: Traslado ejecutado conservando el resultado vigente (estado APROBADO si 01, APLAZADO si 02).
- C_ERR_TRONADOR_NO_DISPONIBLE := 2001  -- DEPENDENCIA, HTTP 503: Conexion con Tronador caida (ORA-03114 / VALIDA_CONTRON) con cobro.
- C_ERR_RECIBO_INCONSISTENTE := 3001  -- INTERNO, HTTP 500: Fallo de numeracion/secuencia, concepto IVA ausente o recibo sin detalle o conceptos.
- C_ERR_INTERNO := 9999  -- INTERNO, HTTP 500: Excepcion no controlada, IVA de estudio no configurado, fallo de insercion de resultado, facturacion mensual incompleta.

## Operaciones públicas (firmas)

- PRC_AMPLIACION_CANON(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): API publica AC: fuerza TIPO_NOVEDAD='AC' y devuelve T_RESULTADO; nunca propaga excepciones.
- PRC_TRASLADO(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): API publica TS: fuerza TIPO_NOVEDAD='TS' y devuelve T_RESULTADO; nunca propaga excepciones.
- PRC_EJECUTAR_NOVEDAD(P_ENTRADA IN T_ENTRADA, P_CODIGO OUT PLS_INTEGER, P_ESTADO OUT VARCHAR2, P_CATEGORIA OUT VARCHAR2, P_MENSAJE OUT VARCHAR2, P_REGLA OUT VARCHAR2, P_NUMERO_LIQUIDACION OUT NUMBER, P_NUMERO_RECIBO OUT NUMBER, P_VALOR_LIQUIDACION OUT NUMBER, P_VALOR_ESTUDIO OUT NUMBER, P_VALOR_DESCUENTO OUT NUMBER, P_TIPO_CONCEPTO OUT VARCHAR2): API publica REST: enruta a AC o TS segun P_ENTRADA.TIPO_NOVEDAD (otro valor => 1012) y desarma T_RESULTADO en 11 parametros escalares OUT (contrato JSON de salida).
- PRC_CONSULTAR_INMOBILIARIA(P_POLIZA IN NUMBER, P_CODIGO OUT NUMBER, P_ESTADO OUT VARCHAR2, P_CATEGORIA OUT VARCHAR2, P_MENSAJE OUT VARCHAR2, P_INMOBILIARIA OUT VARCHAR2): API publica de solo lectura: valida la poliza, obtiene el nombre de la inmobiliaria (tomador de poliza colectiva) y devuelve codigo, estado, categoria, mensaje e inmobiliaria; sin COMMIT/ROLLBACK ni excepciones al consumidor.

## Transacción
La validacion de todas las reglas (secciones 2 a 4, orquestadas por PRC_PROCESAR_NOVEDAD con PRC_VALIDAR_AC o PRC_VALIDAR_TS) no escribe en BD. La persistencia (seccion 5, orquestada por PRC_EJECUTAR_AC o PRC_EJECUTAR_TS) empieza solo si el resultado es OK: reestudio, resultado definitivo, UPDATE de la solicitud, recibo con Tronador si hay cobro, facturacion mensual y direccion, todo sin COMMIT en los procedimientos privados. PRC_PROCESAR_NOVEDAD hace un unico COMMIT al final de la ejecucion exitosa (AC 0, TS 1024 o 1031). Los aplazamientos 1020/1021/1025 hacen un COMMIT interno en PRC_EJECUTAR_APLAZAMIENTO tras registrar el resultado definitivo 02. Los rechazos y notificaciones no escriben. PRC_EJECUTAR_BLINDADO hace ROLLBACK ante cualquier excepcion o falla de persistencia y devuelve 9999 (2001 si ORA-03114). PRC_CONSULTAR_INMOBILIARIA es de solo lectura y no hace COMMIT ni ROLLBACK.
