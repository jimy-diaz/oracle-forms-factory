# Brief de la sección 1: ADMSISA.PKG_NVDDES_SLCTDES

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

### PRC_SET_OK(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER, P_ESTADO IN VARCHAR2, P_REGLA IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llena T_RESULTADO como exito (codigo, estado, categoria OK, mensaje saneado y regla) sin borrar los campos de liquidacion ya calculados.
- Reglas: RN-NEW-68
- Llama a: FUN_CATEGORIA, FUN_MENSAJE_CODIGO

### PRC_SET_ERROR(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER, P_REGLA IN VARCHAR2, P_TIPO_NOVEDAD IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llena T_RESULTADO con un rechazo, aplazamiento o notificacion; deriva estado (ERROR o APLAZADO para 1020/1021/1025), categoria y mensaje saneado; deja NULL los campos de liquidacion.
- Reglas: RN-NEW-68, RN-NEW-58
- Llama a: FUN_CATEGORIA, FUN_MENSAJE_CODIGO, PRC_LOG

### PRC_LOG(P_CORRELACION_ID IN VARCHAR2, P_ETAPA IN VARCHAR2, P_DETALLE IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Registra la traza tecnica con DBMS_APPLICATION_INFO.SET_CLIENT_INFO (correlacion, regla, detalle) sin PII y sin exponer SQLERRM al consumidor; nunca lanza excepcion.
- Reglas: RN-NEW-58
- Llama a: -

### FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Deriva la categoria (OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO) a partir del codigo de resultado; 1024 y 1031 son OK.
- Reglas: RN-NEW-69
- Llama a: -

### FUN_MENSAJE_CODIGO(P_CODIGO IN PLS_INTEGER, P_TIPO_NOVEDAD IN VARCHAR2)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Devuelve el mensaje saneado del codigo, ajustando el texto a la novedad (ampliacion de canon o traslado) donde aplica (1018).
- Reglas: -
- Llama a: -

## Firmas de procedimientos de secciones anteriores y de esta (para llamarlos)

- [sección 1] PRC_SET_OK(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER, P_ESTADO IN VARCHAR2, P_REGLA IN VARCHAR2)
- [sección 1] PRC_SET_ERROR(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER, P_REGLA IN VARCHAR2, P_TIPO_NOVEDAD IN VARCHAR2)
- [sección 1] PRC_LOG(P_CORRELACION_ID IN VARCHAR2, P_ETAPA IN VARCHAR2, P_DETALLE IN VARCHAR2)
- [sección 1] FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- [sección 1] FUN_MENSAJE_CODIGO(P_CODIGO IN PLS_INTEGER, P_TIPO_NOVEDAD IN VARCHAR2)

## Procedimientos de las demás secciones (para decidir los campos de T_CONTEXTO)

Declara en T_CONTEXTO todos los campos que estos procedimientos necesitan leer o escribir:
- [sección 2] PRC_APLICAR_DEFAULTS_FIJOS: Paso 0 parte A: valida tipo de novedad, solicitud, indicador de grupo (NULL->'N', solo S/N, AC fuerza 'N') y DIVPOL con DIRECCION; aplica los defaults fijos de sucursal, punto de atencion, cia, cia INVESA, ramo, clase y actividad.
- [sección 2] PRC_DERIVAR_CONVERSION_TRONADOR: Paso 0 parte B: si CIA_TRO o AGENCIA_TRO llegan NULL los obtiene de CNVRSION_TRNDOR (cia INVESA, sucursal, tipo RAR); sin fila => 1012.
- [sección 2] PRC_DERIVAR_OFICINA_CIUDAD_TESO: Paso 0 parte C: deriva OFICINA y CIUDAD de PRMTROS (modulo 6, codigos 2 y 3, PAR_RFRNCIA, filtrando por sucursal y compania) y CON_TESO de CG_REF_CODES (CONCEP_TESORERIA, RV_LOW_VALUE=cia INVESA, RV_MEANING); no encontrado => NULL sin bloquear; nunca MAX.
- [sección 2] PRC_RESOLVER_PARAMETROS_AMBIENTE: Paso 0 del orquestador: encadena defaults fijos y derivaciones de ambiente; corta en el primer error.
- [sección 2] PRC_CARGAR_SOLICITUD: Paso 1: lee la solicitud (canon, cuota, poliza, tipo, estudio y descuento acumulados, fecha de ingreso, LMI SES_LMTE_INDMNZCON, deuda, pagado, analista) en T_CONTEXTO e inicializa las variables de trabajo (concepto DES, estudio 0, descuento 0, canon y cuota de referencia redondeados).
- [sección 2] PRC_VALIDAR_ASEGURABILIDAD: Paso 1-asg: si la solicitud existe en RSGOS_VGNTES bloquea con 1027.
- [sección 2] PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN: Paso 1-pol (solo TS): poliza origen 483 => 1022 y brokers 1993/1994/1995 => 1023, como notificacion sin escribir.
- [sección 2] PRC_VALIDAR_RESULTADO_PREVIO: Paso 2: exige resultado de estudio previo en RSLTDO_ESTDIO (ultima fecha) y deja en el contexto la fecha y el tipo del resultado vigente; sin resultado => 1013.
- [sección 2] PRC_VALIDAR_POLIZA_VIGENTE: Paso 3: la poliza actual (PLZAS por numero, clase y ramo) debe estar en V, R o T; ademas deja la marca de factura mensual en el contexto; falla => 1003.
- [sección 2] PRC_VALIDAR_POLIZA_INMOBILIARIA: Consulta de inmobiliaria: poliza no nula y > 0 (1012), existente en PLZAS por numero, clase y ramo (1028) y colectiva POL_TPOPLZA='C' (1030); devuelve tipo y tomador de la poliza.
- [sección 3] PRC_APLICAR_DEFAULTS_OPERACION: Defaults de operacion con la solicitud cargada: canon completo sin x1000 (TS con canon 0/NULL conserva el vigente), cuota NULL->0, cuota negativa conserva la vigente, 0 valido.
- [sección 3] PRC_CALCULAR_INCREMENTO: Calcula el porcentaje de incremento de (canon+cuota) nuevos contra los vigentes y marca en el contexto si supera 20%; en TS solo marca para evaluarlo al final.
- [sección 3] PRC_CALCULAR_BASE_ESTUDIO: Base del estudio: canon + cuota si cuota/canon >= 0.5, si no canon (protegiendo canon 0); si el tipo de solicitud es IN/IP/PR/AJ marca estudio de la novedad en 0 y omite el calculo.
- [sección 3] PRC_CARGAR_TARIFA_ESTUDIO: Lee indicador y valor/porcentaje en VLRES_ESTDIO_INVSA por sucursal, compania y rango de la base (tarifas en datos, no en codigo); sin rango => 1011.
- [sección 3] PRC_CARGAR_IVA_ESTUDIO: Lee la tasa de IVA del estudio como IMP_TASA/IMP_CADA de IMPSTOS unido por CNI_CDGO='PSE' a CNCPTOS_IMPSTOS y CNCPTOS_RCDOS (cia INVESA), region '0000' o la sucursal (prevalece la regional), una sola fila; no se llama IMPUESTOS.*; sin IVA => 9999 RN-39.
- [sección 3] PRC_CALCULAR_ESTUDIO_TOTAL: Estudio total: indicador 'S' => ROUND(base*valor/100) + ROUND(base*valor/100*IVA); si no, valor fijo.
- [sección 3] PRC_CALCULAR_ESTUDIO_NOVEDAD: Cadena de calculo del estudio: base, tarifa, IVA, total y estudio de la novedad = total - SES_VLR_ESTDIO acumulado (diferencia 1..10 => 0, <=0 => 0).
- [sección 3] PRC_RESOLVER_DESCUENTO: Con C_DESCONTAR_LIQUIDACION='S' fija concepto DES y descuento = estudio de la novedad (ignora lo enviado); con 'N' normaliza descuento NULL/<=0 a 0 y concepto NULL; descuento efectivo solo si el concepto es DES.
- [sección 3] PRC_CALCULAR_LIQUIDACION: Liquidacion segun concepto (VPM estudio-descuento, MPV estudio+descuento, otro estudio) y rechazo de liquidacion negativa con 1009.
- [sección 3] PRC_VALIDAR_ARRENDATARIOS: Exige arrendatarios vigentes en ARRNDTRIOS con tipo de arrendatario no nulo para generar el resultado; si no => 1010.
- [sección 3] PRC_REASIGNAR_ANALISTA: Obtiene el analista con ASIGNAR_ANALISTA_UNIDAD(solicitud, unidad, canon nuevo, sucursal, cia) y lo deja en el contexto si difiere del actual; cualquier fallo no bloquea.
- [sección 3] PRC_CALCULAR_CAMPOS_SOLICITUD: Calcula en el contexto los valores a persistir: SES_VLOR_FCTRA=0 si estudio-descuento>0, historial de SES_DEUDA con prefijo RPAD(tipo,4) y 'N' si estudio-descuento-pagado=0, SES_UAR nulo->'N' y SES_USRIO_DESC si concepto DES y descuento>1.
- [sección 3] PRC_CALCULAR_CONCEPTOS_RECIBO: Solo con cobro: arma texto 'Pago estudio de solicitud No.', codigo de cobro 70, referencia, IVA con PKG_OPERACION.FUN_VALOR_IVA, base PSE = ROUND(valor/(1+IVA/100)) e IVAS = valor-base; las retenciones no se calculan (D-21).
- [sección 3] PRC_CARGAR_RESULTADO_ANTERIOR: Antes de eliminar el resultado anterior carga en el contexto, por arrendatario, todos los subcodigos del ultimo resultado con su observacion, separando los 02 permitidos (18, 59, 121, 122) de los demas, para copiar en AC (01) y en 1031 (todo).
- [sección 3] PRC_OBTENER_NOMBRE_INMOBILIARIA: Consulta de inmobiliaria: nombre del tomador por V_JURIDICOS.RAZON_SOCIAL; si no esta, PK_TERCEROS.F_NOMBRES; sin nombre => 1029; excepcion (incluye ORA-01456) => 9999 con mensaje saneado.
- [sección 4] PRC_VALIDAR_AC_APROBADO: AC: el ultimo resultado de estudio debe ser tipo '01' estricto (leido por PRC_VALIDAR_RESULTADO_PREVIO); si no => 1026.
- [sección 4] PRC_VALIDAR_RADICACION: AC y TS: SES_FCHA_INGRSO no debe superar 3 meses (ADD_MONTHS); si no => 1018 con mensaje segun la novedad.
- [sección 4] PRC_VALIDAR_AC_POLIZA_CANON: AC: POLIZA_DESTINO distinta de la poliza actual => 1004; canon nulo o <=0 => 1005 (sin autocorreccion en miles).
- [sección 4] PRC_VALIDAR_TS_APROBACION: TS: toma MAX(RET_FCHA_RSLTDO) de RSLTDO_ESTDIO, cruza los subcodigos de esa fecha con CDGOS_RSLTDS (sucursal 2501) y permite si hay algun '01' o algun '02' en {18,59,121,122}; si no (o no clasificado) => 1017.
- [sección 4] PRC_VALIDAR_TS_TRASLADOS: TS: cuenta filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud excluyendo la poliza 999; >= 2 => 1019 (supuesto D-07).
- [sección 4] PRC_VALIDAR_TS_POLIZA_DESTINO: TS: poliza destino obligatoria y existente en PLZAS (numero, clase y ramo) => 1007; estado V o T => 1008; deja en el contexto tomador, estado y factura mensual del destino.
- [sección 4] PRC_VALIDAR_TS_DIRECCION: TS con DIRECCION: estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estandar NULL => 1014) y valida la ciudad por CODIGO_CODAZZI en DIVISION_POLITICAS (inexistente => 1015); deja la direccion estandarizada en el contexto; sin DIRECCION no valida ni modifica.
- [sección 4] PRC_CONSOLIDAR_APLAZAMIENTO: Paso 4-apl/4-ter: con rechazos ya descartados decide aplazamiento por incremento > 20% (AC: 1020; TS: 1020), solo LMI > 0 (1021, TS) o ambos (1025, TS) y deja en el contexto codigo y subcodigos 190/191 mas los permitidos; prevalecen aunque el indicador sea 'S' u origen 999.
- [sección 4] PRC_DETERMINAR_RESULTADO_TS: Paso 4-quater: si TS paso todo, decide conservar el resultado vigente (indicador 'S' o poliza origen 999 => 1031, estado APROBADO si 01 / APLAZADO si 02) o resultado 02-189 (1024, estado APLAZADO, categoria OK) y lo deja en el contexto.
- [sección 5] PRC_ACTUALIZAR_SOLICITUD: Un UPDATE de SLCTDES_ESTDIOS con canon, cuota, poliza destino (solo TS), analista, tipo de solicitud (salvo PR/IN/IP/AJ), SES_VLR_ESTDIO + estudio, SES_VLOR_DESCTO + descuento si concepto DES, SES_VLOR_FCTRA, SES_DEUDA, SES_UAR, SES_USRIO_DESC, SES_USRIO y SES_FCHA_ACTLZCION; sin COMMIT; no inserta auditoria (la hacen los triggers).
- [sección 5] PRC_ACTUALIZAR_DIRECCION: TS con direccion valida: MERGE en DIRECCIONES con direccion estandarizada, DIVPOL_CODIGO y TELEFONO; el trigger de DIRECCIONES graba el historial.
- [sección 5] PRC_REGISTRAR_REESTUDIO: Reestudio por arrendatario vigente: marca SES_TPO_SLCTUD='RE' e inserta el resultado provisional 'P' en RSLTDOS_ARRNDTRIOS con tipo de estudio de la novedad y punto de atencion; fallo o 0 filas => 9999 sin exponer SQLERRM.
- [sección 5] PRC_MARCAR_RESULTADO_DEFINITIVO: Marca el resultado provisional de cada arrendatario como 'D' con analista '999', cerrando la solicitud.
- [sección 5] PRC_ELIMINAR_RESULTADO_ANTERIOR: DELETE del resultado anterior en RSLTDO_ESTDIO de los arrendatarios vigentes, despues de cargar el resultado anterior al contexto.
- [sección 5] PRC_INSERTAR_RESULTADO_NUEVO: Inserta por arrendatario el resultado definitivo y sus subcodigos: AC 01 con subcodigos 01 previos; aplazamientos 02 + 190/191; 1024 02-189; 1031 copia exacta; mas los permitidos sin duplicar; el tipo se toma del arrendatario principal.
- [sección 5] PRC_VALIDAR_TRONADOR: Solo con cobro: valida la conexion Tronador (VALIDA_CONTRON via DB link); ORA-03114 o falla => 2001.
- [sección 5] PRC_OBTENER_NUMERACION_RECIBO: Solo con cobro: lee RV_MEANING de CG_REF_CODES (SECUENCIA, RV_LOW_VALUE = sucursal || cia, RV_HIGH_VALUE nulo), borra RCBOS_CJA_NRCION del usuario y sucursal y llama NUMERACIONR.TRAE_SECUENCIA('Recibo Caja'); sin secuencia o fallo => 3001; sin SQL dinamico ni NEXTVAL.
- [sección 5] PRC_INSERTAR_ENCABEZADO_RECIBO: Obtiene la identificacion del arrendatario principal (ARRNDTRIOS) y la division politica (DIRECCIONES, tipo R o E) e inserta el encabezado en RCBOS_CJA (tipo R, estado T, cia 42).
- [sección 5] PRC_REGISTRAR_DOCUMENTO_TRONADOR: Arma la descripcion 'Solicitud : n' + direccion + 'ADMINISTRADO POR : ' + nombre del tomador (F_NOMBRES; falla => NULL), truncada a 200, y llama pk_inter_teso_sai_int.nuevo_docu.
- [sección 5] PRC_INSERTAR_DETALLE_RECIBO: Inserta el detalle en DTLLES_RCBOS_CJA (origen R, tipo referencia 01, codigo de cobro 70, valor pagado = liquidacion).
- [sección 5] PRC_INSERTAR_CONCEPTOS_RECIBO: Lee la descripcion del concepto en CNCPTOS_RCDOS, inserta en CNCPTOS_DTLLE_RCBOS el concepto base PSE y el IVAS (si el IVA es 0 => 3001) e informa a tesoreria con total_concepto y det_concepto.
- [sección 5] PRC_RELACIONAR_RECIBO: Inserta la relacion en RLCION_RCBOS_CJA (cia 40, estado P) y cierra la liquidacion en Tronador con pk_inter_teso_sai_int.cerrar_liquidacion.
- [sección 5] PRC_REGISTRAR_NOTA_CREDITO: Concepto MPV con descuento > 0 y >= umbral de PRMTRS_FCTRCN (0 si falla la lectura): inserta en NOTAS_CREDITO_CREAR con estado 'P' (secuencia SEQ_NC_IND); solo con cobro.
- [sección 5] PRC_REGISTRAR_FACTURACION_MENSUAL: Reconsulta PLZAS de la poliza efectiva (destino en TS); si es de factura mensual inserta en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS, con valores base+IVA si hay recibo o en cero si no lo hay.
- [sección 5] PRC_VERIFICAR_FACTURACION_MENSUAL: Con poliza efectiva de factura mensual y recibo, cuenta filas reales del recibo en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si falta alguna => 9999.
- [sección 5] PRC_VERIFICAR_RECIBO: Verifica con COUNT que el recibo exista en RCBOS_CJA y tenga detalle en DTLLES_RCBOS_CJA y conceptos en CNCPTOS_DTLLE_RCBOS; si falta alguno => 3001.
- [sección 6] PRC_VALIDAR_AC: Validacion especifica de AC en orden: estudio aprobado (1026), radicacion (1018), poliza y canon (1004/1005), defaults de operacion, incremento, estudio de la novedad (1011/9999), descuento y liquidacion (1009).
- [sección 6] PRC_VALIDAR_TS: Validacion especifica de TS en orden: aprobacion (1017), radicacion (1018), traslados (1019), poliza destino (1007/1008), defaults, incremento marcado, estudio (1011/9999), descuento, liquidacion (1009) y direccion (1014/1015); el primer rechazo corta.
- [sección 6] PRC_GENERAR_RECIBO: Orquesta la ruta de cobro solo si la novedad se ejecuta, liquidacion >= 1 y tipo distinto de IN: Tronador, numeracion, encabezado, documento, detalle, conceptos, relacion, nota credito y verificacion; deja numero de liquidacion y recibo iguales en el resultado; sin COMMIT.
- [sección 6] PRC_REGISTRAR_RESULTADO: Patron de resultado definitivo por arrendatario: carga subcodigos previos, reestudio, marcar 'D', eliminar el anterior e insertar el nuevo; sin COMMIT.
- [sección 6] PRC_EJECUTAR_AC: Persistencia de AC: reasigna analista, calcula campos, registra resultado 01, actualiza la solicitud, genera recibo si hay cobro y registra facturacion mensual; sin COMMIT.
- [sección 6] PRC_EJECUTAR_TS: Persistencia de TS (1024 o 1031): reasigna analista, calcula campos, registra resultado, actualiza solicitud con la poliza destino, genera recibo si hay cobro, facturacion mensual y direccion; sin COMMIT.
- [sección 6] PRC_EJECUTAR_APLAZAMIENTO: Aplazamiento 1020/1021/1025: no ejecuta la novedad; registra el resultado definitivo 02 con 190/191 y permitidos, hace COMMIT interno del resultado y devuelve el codigo con liquidacion en NULL.
- [sección 6] PRC_PROCESAR_NOVEDAD: Orquestador: ambiente, solicitud, asegurabilidad, poliza especial (TS), resultado previo, poliza vigente, validacion especifica, arrendatarios, aplazamientos, decision 1031/1024 y ejecucion con un unico COMMIT al final; los triggers de BD generan auditoria, deuda y sincronizacion.
- [sección 6] PRC_EJECUTAR_BLINDADO: Blindaje transaccional comun: fija el tipo de novedad, invoca PRC_PROCESAR_NOVEDAD y ante cualquier excepcion hace ROLLBACK y devuelve 9999 (o 2001 si -3114) con mensaje saneado y traza interna.
- [sección 7] PRC_AMPLIACION_CANON: API publica AC: fuerza TIPO_NOVEDAD='AC' y devuelve T_RESULTADO; nunca propaga excepciones.
- [sección 7] PRC_TRASLADO: API publica TS: fuerza TIPO_NOVEDAD='TS' y devuelve T_RESULTADO; nunca propaga excepciones.
- [sección 7] PRC_EJECUTAR_NOVEDAD: API publica REST: enruta a AC o TS segun P_ENTRADA.TIPO_NOVEDAD (otro valor => 1012) y desarma T_RESULTADO en 11 parametros escalares OUT (contrato JSON de salida).
- [sección 7] PRC_CONSULTAR_INMOBILIARIA: API publica de solo lectura: valida la poliza, obtiene el nombre de la inmobiliaria (tomador de poliza colectiva) y devuelve codigo, estado, categoria, mensaje e inmobiliaria; sin COMMIT/ROLLBACK ni excepciones al consumidor.
Las demás secciones se generan EN PARALELO con la tuya y no pueden agregar campos: no omitas ninguno.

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

- D-15: Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene categoria OK. La forma no distingue estados; el contrato exige enrutar por CATEGORIA. PROPUESTA ACEPTADA: Mantener FUN_CATEGORIA devolviendo OK para 1024 y 1031 y documentar que 1022/1023 salen con estado ERROR y categoria NOTIFICACION.

## Reglas a implementar

### RN-NEW-58 (adaptada, estado, AC,TS)
- Descripción: Excepciones generales del bloque de guardado: un error en la rama de estado de la póliza se muestra como 'Error - <SQLERRM>'; errores en la liquidación y en el cierre se muestran como SQLERRM con severidad de error; el error general NO_CONEXION sale con rollback (R-001).
- Regla: Cualquier excepción no controlada hace ROLLBACK y devuelve 9999 (INTERNO) con mensaje saneado; nunca se propaga ni se expone SQLERRM.
- Mensaje: Error - <SQLERRM>
- Tablas: -
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: mensajes de error de pantalla convertidos al blindaje de la API

### RN-NEW-68 (directa, integracion, AC,TS)
- Descripción: Estructura de salida T_RESULTADO: CODIGO PLS_INTEGER (0 OK, >0 catálogo); ESTADO VARCHAR2(10) OK|ERROR|APLAZADO|APROBADO (APROBADO solo en TS con 1031); CATEGORIA VARCHAR2(20) OK|VALIDACION|NO_ENCONTRADO|CONFLICTO|NOTIFICACION|DEPENDENCIA|INTERNO; MENSAJE VARCHAR2(500) saneado; REGLA VARCHAR2(12); NUMERO_LIQUIDACION y NUMERO_RECIBO NUMBER (mismo valor, solo si hay recibo); VALOR_LIQUIDACION, VALOR_ESTUDIO, VALOR_DESCUENTO NUMBER; TIPO_CONCEPTO VARCHAR2(3) DES|VPM|MPV|NULL. Los campos de liquidación solo se llenan cuando la novedad se ejecuta (0 en AC; 1024 o 1031 en TS); en rechazos, aplazamientos y notificaciones vienen NULL.
- Regla: novedad ejecutada (AC 0; TS 1024/1031) => campos de liquidación poblados; rechazo/aplazamiento/notificación => NULL
- Mensaje: -
- Tablas: -
- Origen: REQ 2 (req:requerimiento.md:L96)
- Nota del clasificador: estructura de salida T_RESULTADO

### RN-NEW-69 (directa, integracion, AC,TS)
- Descripción: Mapeo categoría -> HTTP sugerido y enrutamiento: OK 200, VALIDACION 400 (1009 -> 422), NO_ENCONTRADO 404, CONFLICTO 409, NOTIFICACION 409, DEPENDENCIA 503, INTERNO 500. El consumidor debe enrutar por CATEGORIA y no solo por ESTADO: las notificaciones 1022/1023 salen con ESTADO='ERROR' pero son 'notificar'; 1024 y 1031 son éxitos (OK, 200) aunque el estado sea APLAZADO/APROBADO; 1020/1021/1025 son CONFLICTO con estado APLAZADO (la novedad no se ejecutó).
- Regla: categoria OK => 200; VALIDACION => 400 (1009 => 422); NO_ENCONTRADO => 404; CONFLICTO/NOTIFICACION => 409; DEPENDENCIA => 503; INTERNO => 500
- Mensaje: -
- Tablas: -
- Origen: REQ 9.4 / 12 (req:requerimiento.md:L962)
- Nota del clasificador: mapeo categoría a HTTP y enrutamiento por categoría

## Código fuente de la forma citado por las reglas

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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- CDGOS_RSLTDS: CRE_CDGO!, CRE_SUC_CDGO!, CRE_SUC_CIA_CDGO!, CRE_DSCRPCION!, CRE_ESTDO_CDGO!, CRE_TPO_RSLTDO!, CRE_USRIO!, CRE_FCHA_ACTLZCION!, CRE_CNSLTBLE, CRE_TPO_CDGO, CRE_LIMTE, DESCRIPCION_COMERCIAL, SOLUCION_POSIBLE
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSLTDO_ESTDIO: RET_NMRO_SLCTUD!, RET_FCHA_RSLTDO!, RET_CDGO_RSLTDO!, RET_SUC_RSLTDO!, RET_SUC_CIA_CDGO!, RET_OBSRVCION!, RET_USRIO!, RET_FCHA_ACTLZCION!
- AUDTRIAS_SLCTDES: SLC_NMRO_SLCTUD!, SLC_NMRO_PLZA!, SLC_NVDAD!, SLC_VLOR_CNON, SLC_VLOR_ESTDIO, SLC_VLOR_DESCTO, SLC_USER, SLC_FECHA, SLC_USER_DESC, SLC_MOTIVO, SLC_SOLICITUD_P, SLC_CTA_ADMNSTRCION, SLC_UAR, SLC_ESTRATEGIA
- V_JURIDICOS: SECUENCIA!, NUMERO_DOCUMENTO!, TIPO_DOCUMENTO!, DESCRIPCION_DOCUMENTO!, RAZON_SOCIAL!
- DIVISION_POLITICAS: CODIGO, NOMBRE, ABREVIATURA, NIV_CODIGO, DIVPOL_CODIGO, INDICATIVO_TELEFONICO, USUARIO_CREACION, FECHA_CREACION, USUARIO_MODIFICACION, FECHA_MODIFICACION, CODIGO_CODAZZI, NACIONALIDAD, CODIGO_TRONADOR, VALOR_RIESGO, CODIGO_SEGMENTO
- CNCPTOS_DTLLE_RCBOS: CDR_RFRNCIA!, CDR_NMRO_RCBO!, CDR_CDGO_CIA!, CDR_TPO_RCBO!, CDR_ORGEN_RCDO!, CDR_CDGO_RCDO!, CDR_CDGO_CNCPTO!, CDR_TPO_RCDO!, CDR_VLOR!, CDR_USRIO!, CDR_FCHA_MDFCCION!, CDR_FCHA_DSDE, CDR_FCHA_HSTA, CDR_CDGO_RCDO_SCNDRIO
- DTLLES_RCBOS_CJA: DRC_RFRNCIA!, DRC_NMRO_RCBO!, DRC_CDGO_CIA!, DRC_TPO_RCBO!, DRC_ORGEN_RCDO!, DRC_TPO_RFRNCIA!, DRC_CDGO_RCDO!, DRC_VLOR_PGDO!, DRC_USRIO!, DRC_FCHA_MDFCCION!, DRC_CDGO_RCDO_SCNDRIO
- FCTRCION_SLCTDES: FCS_SLCTUD!, FCS_PLZA!, FCS_LQDCION!, FCS_NMRO_FCTRA, FCS_SUC_FCTRA, FCS_VLOR_FCTRDO, FCS_FCHA_FCTRCION, FCS_PGDO, FCS_VLOR_PGDO, FCS_FCHA_PGO, FCS_RCBO, FCS_VLOR_ESTDIO, FCS_VLOR_IVA, FCS_USRIO, FCS_FCHA_MDFCCION
- NOTAS_CREDITO_CREAR: SECUENCIA!, SOLICITUD!, LIQUIDACION!, VALOR_ESTUDIO!, MAYOR_VALOR_PAGADO!, FECHA_RADICACION!, USUARIO_CREACION!, FECHA_CREACION!, ESTADO!, DESCRIPCION_ESTADO, FACTURA_DIAN, FACTURA_SAI, SUCURSAL, ID_NOTA_CREDITO, NOTA_CREDITO_CREADA, FECHA_CREACION_NOTA
- RCBOS_CJA: RCC_NMRO_RCBO!, RCC_CIA_CDGO!, RCC_TPO_RCBO!, RCC_OFI_CDGO!, RCC_NMRO_IDNTFCCION!, RCC_TPO_IDNTFCCION!, RCC_ESTDO_RCBO!, RCC_FCHA_RCBO!, RCC_VLOR_RCBO!, RCC_USRIO!, RCC_FCHA_MDFCCION!, RCC_TXTO, RCC_SUC_CDGO!, RCC_NMRO_LQDC, RCC_CIA_CDGO_TES, RCC_NMRO_MNAL, RCC_DIV_CDGO!, RCC_FCHA_LMTE_PGO, RCC_TXTO_CSION, RCC_TPO_LQDCION
- RCBOS_CJA_NRCION: RCN_NMRO_RCBO!, RCN_CIA_CDGO!, RCN_SUC_CDGO!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_RCBO, RCN_FCHA_CREA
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
- VLRES_ESTDIO_INVSA: VEI_CODIGO!, VEI_SUC_CDGO!, VEI_SUC_CIA_CDGO!, VEI_RNGO_DSDE!, VEI_RNGO_HSTA!, VEI_INDCDOR_VLOR_PRCNTJE!, VEI_VLOR_PRCNTJE_ESTDIO!, VEI_PRCNTJE_IVA!, VEI_USRIO!, VEI_FCHA_ACTLZCION!
- NUMERACIONR.TRAE_SECUENCIA(COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO IN VARCHAR2, SECUENCIA IN VARCHAR2, VALOR OUT NUMBER) [sobrecarga 2 agrega NRECIBO IN NUMBER]
- PKG_OPERACION.FUN_VALOR_IVA() RETURN NUMBER
- PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION(V_NUM_LIQUIDACION IN NUMBER, V_COD_CIA IN NUMBER, V_SUB_TIPO_ORD IN VARCHAR2, V_FECHA_SATELITE IN VARCHAR2)
- PK_INTER_TESO_SAI_INT.DET_CONCEPTO(V_NUM_LIQUIDACION IN NUMBER, V_COD_CPTO_COB_PAG IN VARCHAR2, V_CONCEPTO_IMPUESTO IN VARCHAR2, V_DESC_IMPTO IN VARCHAR2, V_VALOR_MOVIMIENTO IN NUMBER)
- PK_INTER_TESO_SAI_INT.NUEVO_DOCU(V_NUM_LIQUIDACION IN VARCHAR2, V_COD_CIA IN NUMBER, V_SUB_TIPO_ORD IN VARCHAR2, V_COD_BENEF IN NUMBER, V_TDOC_TERCERO IN VARCHAR2, V_COD_ACT_BENEF IN NUMBER, V_VALOR_TOTAL_LIQUIDACION IN NUMBER, V_CPTO_TESO IN VARCHAR2, V_COD_OFIC_CONTAB IN NUMBER, V_DESCRIPCION113 IN VARCHAR2, V_TEXTO113 IN VARCHAR2, V_NUMERO_POLIZA IN VARCHAR2, V_COBRADOR IN VARCHAR2)
- PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO(V_NUM_LIQUIDACION IN NUMBER, V_COD_CPTO_COB_PAG IN VARCHAR2, V_DESC_CPTO IN VARCHAR2, V_VALOR_TOTAL_CONCEPTO IN NUMBER)
- PK_TERCEROS.F_NOMBRES(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2
- PK_TERCEROS.PRC_VALIDAR_DIRECCION(P_DIRECCION IN VARCHAR2, P_DIRECCION_ESTANDAR OUT VARCHAR2, P_MENSAJE_SALIDA OUT VARCHAR2, P_CODIGO_SALIDA OUT NUMBER)
- ASIGNAR_ANALISTA_UNIDAD(NMRO_SOLICITUD IN NUMBER, UNIDAD IN VARCHAR2, CANON IN NUMBER, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2) RETURN VARCHAR2
- Secuencias: SEQ_NC_IND, SEQ_REL_FCTRAS_RCBOS
