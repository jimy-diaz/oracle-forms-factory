# Brief de la sección 3: ADMSISA.PKG_NVDDES_SLCTDES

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

### PRC_APLICAR_DEFAULTS_OPERACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Defaults de operacion con la solicitud cargada: canon completo sin x1000 (TS con canon 0/NULL conserva el vigente), cuota NULL->0, cuota negativa conserva la vigente, 0 valido.
- Reglas: RN-NEW-05, RN-006, RN-008, RN-009
- Llama a: -

### PRC_CALCULAR_INCREMENTO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula el porcentaje de incremento de (canon+cuota) nuevos contra los vigentes y marca en el contexto si supera 20%; en TS solo marca para evaluarlo al final.
- Reglas: RN-20-TS
- Llama a: -

### PRC_CALCULAR_BASE_ESTUDIO(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Base del estudio: canon + cuota si cuota/canon >= 0.5, si no canon (protegiendo canon 0); si el tipo de solicitud es IN/IP/PR/AJ marca estudio de la novedad en 0 y omite el calculo.
- Reglas: RN-038, RN-NEW-13
- Llama a: -

### PRC_CARGAR_TARIFA_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Lee indicador y valor/porcentaje en VLRES_ESTDIO_INVSA por sucursal, compania y rango de la base (tarifas en datos, no en codigo); sin rango => 1011.
- Reglas: RN-39-TAR, RN-NEW-14, RN-NEW-64
- Llama a: PRC_SET_ERROR

### PRC_CARGAR_IVA_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Lee la tasa de IVA del estudio como IMP_TASA/IMP_CADA de IMPSTOS unido por CNI_CDGO='PSE' a CNCPTOS_IMPSTOS y CNCPTOS_RCDOS (cia INVESA), region '0000' o la sucursal (prevalece la regional), una sola fila; no se llama IMPUESTOS.*; sin IVA => 9999 RN-39.
- Reglas: RN-39-IVA, RN-NEW-60
- Llama a: PRC_SET_ERROR

### PRC_CALCULAR_ESTUDIO_TOTAL(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Estudio total: indicador 'S' => ROUND(base*valor/100) + ROUND(base*valor/100*IVA); si no, valor fijo.
- Reglas: RN-039
- Llama a: -

### PRC_CALCULAR_ESTUDIO_NOVEDAD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cadena de calculo del estudio: base, tarifa, IVA, total y estudio de la novedad = total - SES_VLR_ESTDIO acumulado (diferencia 1..10 => 0, <=0 => 0).
- Reglas: RN-40, RN-NEW-15
- Llama a: PRC_CALCULAR_BASE_ESTUDIO, PRC_CARGAR_TARIFA_ESTUDIO, PRC_CARGAR_IVA_ESTUDIO, PRC_CALCULAR_ESTUDIO_TOTAL

### PRC_RESOLVER_DESCUENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con C_DESCONTAR_LIQUIDACION='S' fija concepto DES y descuento = estudio de la novedad (ignora lo enviado); con 'N' normaliza descuento NULL/<=0 a 0 y concepto NULL; descuento efectivo solo si el concepto es DES.
- Reglas: RN-NEW-06, RN-NEW-17, RN-NEW-18, RN-NEW-61, RN-NEW-63
- Llama a: -

### PRC_CALCULAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Liquidacion segun concepto (VPM estudio-descuento, MPV estudio+descuento, otro estudio) y rechazo de liquidacion negativa con 1009.
- Reglas: RN-041-VPM, RN-041-MPV, RN-041-OTRO, RN-41
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_ARRENDATARIOS(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Exige arrendatarios vigentes en ARRNDTRIOS con tipo de arrendatario no nulo para generar el resultado; si no => 1010.
- Reglas: RN-NEW-20, RN-NEW-34
- Llama a: PRC_SET_ERROR

### PRC_REASIGNAR_ANALISTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Obtiene el analista con ASIGNAR_ANALISTA_UNIDAD(solicitud, unidad, canon nuevo, sucursal, cia) y lo deja en el contexto si difiere del actual; cualquier fallo no bloquea.
- Reglas: RN-NEW-16, RN-NEW-77
- Llama a: PRC_LOG

### PRC_CALCULAR_CAMPOS_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula en el contexto los valores a persistir: SES_VLOR_FCTRA=0 si estudio-descuento>0, historial de SES_DEUDA con prefijo RPAD(tipo,4) y 'N' si estudio-descuento-pagado=0, SES_UAR nulo->'N' y SES_USRIO_DESC si concepto DES y descuento>1.
- Reglas: RN-NEW-26, RN-NEW-27, RN-045, RN-NEW-28, RN-NEW-29
- Llama a: -

### PRC_CALCULAR_CONCEPTOS_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo con cobro: arma texto 'Pago estudio de solicitud No.', codigo de cobro 70, referencia, IVA con PKG_OPERACION.FUN_VALOR_IVA, base PSE = ROUND(valor/(1+IVA/100)) e IVAS = valor-base; las retenciones no se calculan (D-21).
- Reglas: RN-NEW-19, RN-NEW-42, RN-NEW-47, RN-NEW-48, RN-NEW-60
- Llama a: -

### PRC_CARGAR_RESULTADO_ANTERIOR(P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Antes de eliminar el resultado anterior carga en el contexto, por arrendatario, todos los subcodigos del ultimo resultado con su observacion, separando los 02 permitidos (18, 59, 121, 122) de los demas, para copiar en AC (01) y en 1031 (todo).
- Reglas: RN-NEW-37, RN-NEW-36, RN-TS-GRP
- Llama a: -

### PRC_OBTENER_NOMBRE_INMOBILIARIA(P_TOMADOR IN T_TOMADOR, P_INMOBILIARIA OUT VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Consulta de inmobiliaria: nombre del tomador por V_JURIDICOS.RAZON_SOCIAL; si no esta, PK_TERCEROS.F_NOMBRES; sin nombre => 1029; excepcion (incluye ORA-01456) => 9999 con mensaje saneado.
- Reglas: RN-NEW-75, RN-NEW-76
- Llama a: PRC_SET_ERROR, PRC_SET_OK, PRC_LOG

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

- D-03: Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES), TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de historial de DIRECCIONES. Ademas, el UPDATE a SES_TPO_SLCTUD='RE' del reestudio dispara auditoria con el tipo 'RE' antes del UPDATE final de la novedad. PROPUESTA ACEPTADA: Confirmar que existen y estan habilitados, y que la fila de auditoria con tipo 'RE' es el comportamiento esperado (el paquete no inserta en AUDTRIAS_SLCTDES).
- D-04: Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, observacion, marca D/P, analista) y el tipo del arrendatario principal que decide 01/02. PROPUESTA ACEPTADA: Verificar contra la base y el pack_index antes de generar el cuerpo; el diseno asume una fila por subcodigo en RSLTDO_ESTDIO y una fila por arrendatario en RSLTDOS_ARRNDTRIOS.
- D-05: Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al estudio rechaza (1009) o deja saldo a favor, y si VPM/MPV validan rangos. La ruta de cobro no esta probada. PROPUESTA ACEPTADA: Rechazar con 1009, no validar rangos de VPM/MPV y que el consumidor decida el descuento; dejar el interruptor en 'S' hasta definirlo.
- D-08: ASIGNAR_ANALISTA_UNIDAD necesita el codigo de unidad (GLOBAL.CODIGO_UNIDAD), que no es un dato de la entrada. PROPUESTA ACEPTADA: Derivar la unidad del analista actual de la solicitud con ANLSTAS/UNDDES; si falla o no hay unidad, conservar el analista actual sin bloquear.
- D-12: NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACION.FUN_VALOR_IVA se asumen objetos de base de datos sin confirmar contra la base; NUMERACIONR consume la secuencia aunque haya ROLLBACK (huecos). PROPUESTA ACEPTADA: Confirmar existencia, firmas y permisos; aceptar los huecos de numeracion.
- D-13: Las dos fuentes de IVA (IMPSTOS para el estudio y PRMTROS modulo 6 codigo 4 via FUN_VALOR_IVA para el recibo) pueden divergir. PROPUESTA ACEPTADA: No validar igualdad en el paquete; control de configuracion fuera del codigo.
- D-15: Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene categoria OK. La forma no distingue estados; el contrato exige enrutar por CATEGORIA. PROPUESTA ACEPTADA: Mantener FUN_CATEGORIA devolviendo OK para 1024 y 1031 y documentar que 1022/1023 salen con estado ERROR y categoria NOTIFICACION.
- D-16: Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0 para IN/IP/PR/AJ. PROPUESTA ACEPTADA: Mantener la condicion de PRC_GENERAR_RECIBO sobre SES_TPO_SLCTUD <> 'IN' como en la forma.
- D-21: Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el paquete no las calcula (DA-01). Negocio debe confirmar si un recibo de estudio las lleva. PROPUESTA ACEPTADA: No calcularlas; el recibo solo separa base PSE e IVA IVAS.

## Reglas a implementar

### RN-006 (adaptada, validacion_campo, AC,TS)
- Descripción: Canon de arrendamiento: si el valor digitado está entre 1 y 20000 se asume que se digitó en miles y se multiplica por 1000 (autocorrección).
- Regla: El canon se recibe como valor completo (no en miles); la API NO multiplica por 1000. En AC el canon es obligatorio y > 0; en caso contrario rechaza con 1005 (VALIDACION). En TS un canon nulo o 0 conserva el canon vigente. Mensaje sugerido: 'El canon es obligatorio y debe ser mayor a cero.'
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) (fmt:L2471-L2502)
- Nota del clasificador: autocorrección por digitación (x1000) de la pantalla; equivalente de negocio: canon obligatorio y mayor que 0

### RN-008 (adaptada, validacion_campo, AC,TS)
- Descripción: Cuota de administración: si el valor digitado está entre 1 y 5000 se multiplica por 1000 (autocorrección).
- Regla: La cuota de administración se recibe completa (no en miles); la API NO multiplica por 1000. Si CUOTA_ADMON llega nula se toma 0; si llega negativa se conserva la cuota anterior de la solicitud; 0 es válido.
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION) (fmt:L2538-L2546)
- Nota del clasificador: autocorrección x1000 de la pantalla; equivalente según Q-006

### RN-009 (adaptada, validacion_campo, AC,TS)
- Descripción: Cuota de administración: si el valor es menor a 0 se restaura el valor original (TMP_VLR_CUOTA). El valor 0 se acepta (no es < 0) y los valores entre 0 y 1 quedan sin corregir.
- Regla: Si CUOTA_ADMON es negativa se conserva la cuota vigente de la solicitud (sin error); el valor 0 se acepta como válido.
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION) (fmt:L2538-L2546)
- Nota del clasificador: restaurar valor anterior de la pantalla; mismo efecto de negocio que Q-006

### RN-038 (directa, calculo, AC,TS)
- Descripción: Base del estudio: si la cuota de administración es al menos 50% del canon, base = cuota + canon; si no, base = canon. Ojo: con canon 0 la división produce ZERO_DIVIDE (el código no lo protege; el canon < 1 se restaura antes en R-010, pero un canon original 0 lo provocaría).
- Regla: IF NVL(:SES.SES_CTA_ADMNSTRCION,0) / NVL(:SES.SES_CNON_ARRNDMNTO,0) >= (50/100) THEN Base := NVL(cuota,0) + NVL(canon,0) ELSE Base := :SES.SES_CNON_ARRNDMNTO
- Mensaje: -
- Tablas: -
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: base del estudio; proteger la división cuando el canon es 0 (TS con canon 0 conserva el vigente)

### RN-039 (directa, calculo, AC,TS)
- Descripción: Valor del estudio: si el indicador es 'S' el valor es porcentaje sobre la base más IVA; si no, es un valor fijo.
- Regla: IF INDICADOR = 'S' THEN Estudio := ROUND(Base * (VALOR/100), 0) + ROUND((Base * (VALOR/100)) * IVA, 0) ELSE Estudio := VALOR
- Mensaje: -
- Tablas: VLRES_ESTDIO_INVSA
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: fórmula del estudio total por indicador S/N (Q-021 duplicada)

### RN-041-MPV (directa, calculo, AC,TS)
- Descripción: SUMATOTAL, concepto MPV (mayor valor pagado): liquidación = estudio de la novedad más descuento.
- Regla: :TIPO = 'MPV' -> :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS + NVL(:TMP_VLOR_DESCTO,0)
- Mensaje: -
- Tablas: -
- Origen: SUMATOTAL (fmt:L9797-L9834)
- Nota del clasificador: liquidación con concepto MPV: estudio + valor (sección 10.4)

### RN-041-OTRO (directa, calculo, AC,TS)
- Descripción: SUMATOTAL, otro concepto: liquidación = estudio de la novedad. Después de cualquier cálculo ejecuta Impuestos.CalcPgoSol(NVL(VALOR_LIQUIDACION,0), 1) y deja :LISTINSR := '' (se recalcula en KEY-COMMIT).
- Regla: ELSE :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS; Impuestos.CalcPgoSol(NVL(:VALOR_LIQUIDACION,0),1); :LISTINSR := ''
- Mensaje: -
- Tablas: -
- Origen: SUMATOTAL (fmt:L9797-L9834)
- Nota del clasificador: concepto nulo: liquidación = estudio; LISTINSR solo se usa para el recibo

### RN-041-VPM (directa, calculo, AC,TS)
- Descripción: SUMATOTAL, concepto VPM (menor valor pagado): liquidación = estudio de la novedad menos descuento.
- Regla: :TIPO = 'VPM' -> :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO,0)
- Mensaje: -
- Tablas: -
- Origen: SUMATOTAL (fmt:L9797-L9834)
- Nota del clasificador: liquidación con concepto VPM: estudio - valor (sección 10.4)

### RN-045 (directa, estado, AC,TS)
- Descripción: Marca de deuda: si estudio acumulado - descuento acumulado - pago pagado = 0, SES_DEUDA := 'N' (sin deuda). Esta asignación sobrescribe el historial de R-040.
- Regla: :SES_VLR_ESTDIO - :SES.SES_VLOR_DESCTO - :SES.SES_PGO_PGDO = 0 -> :SES_DEUDA := 'N'
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: marca de deuda 'N' si estudio - descuento - pagado = 0 (también la recalcula el trigger ACTUALIZA_PGO)

### RN-20-TS (directa, calculo, TS)
- Descripción: En TS un incremento (canon+cuota) mayor al 20% no rechaza de inmediato: se marca y se evalúa al final (paso 4-ter) junto con el límite de indemnización. Si solo supera el 20%, no se ejecuta el traslado y se aplaza con 02-190 más los subcódigos 02 permitidos conservados, aunque el indicador sea 'S' u origen 999.
- Regla: TS y solo incremento > 20% => codigo 1020 (APLAZADO, CONFLICTO, RN-20) con resultado 02 + 190 + permitidos
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.3 (11, 14) / 4.5.4 (req:requerimiento.md:L438)
- Nota del clasificador: TS con incremento > 20% se aplaza con 02-190 más permitidos => 1020

### RN-39-IVA (directa, calculo, AC,TS)
- Descripción: IVA del estudio: tasa IMP_TASA / IMP_CADA del impuesto 'IVA' asociado al concepto de estudio 'PSE' (C_CONCEPTO_ESTUDIO), compañía CIA_INVSA, región '0000' o la sucursal (la regional prevalece). Tablas IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS. Equivale a GenControl('PSE','42') de la forma. Cambiar el IVA = actualizar IMPSTOS, sin cambiar el paquete. Sin IVA configurado se devuelve error interno.
- Regla: no existe IVA configurado en IMPSTOS para concepto 'PSE' => codigo 9999, regla RN-39
- Mensaje: -
- Tablas: IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS
- Origen: REQ 4.2 (10b) / 10.2 (req:requerimiento.md:L419)
- Nota del clasificador: IVA del estudio desde IMPSTOS para el concepto PSE; sin IVA => 9999 RN-39

### RN-39-TAR (directa, calculo, AC,TS)
- Descripción: Tarifas de estudio vigentes en DEV (sucursal 2501, compañía 40) por rango de la base: 1–26 valor fijo 15.000; 200.001–500.000 fijo 31.000; 500.001–700.000 fijo 41.000; 700.001–999.999 fijo 51.200; 1.000.000–12.000.000 porcentaje 5% + IVA; desde 12.000.001 fijo 714.000. Sin tarifa entre 27 y 200.000.
- Regla: base 1-26 => N 15000; 200001-500000 => N 31000; 500001-700000 => N 41000; 700001-999999 => N 51200; 1000000-12000000 => S 5%+IVA; >=12000001 => N 714000; 27-200000 => codigo 1011
- Mensaje: -
- Tablas: VLRES_ESTDIO_INVSA
- Origen: REQ 10.2 (req:requerimiento.md:L1056)
- Nota del clasificador: tarifas de estudio vigentes en DEV; son datos de VLRES_ESTDIO_INVSA, no se codifican en el paquete

### RN-40 (directa, calculo, AC,TS)
- Descripción: Estudio de la novedad (VALOR_ESTUDIO) = estudio total con el canon nuevo menos SES_VLR_ESTDIO ya acumulado. Diferencias entre 1 y 10 se tratan como 0; mayor a 10 es el estudio de la novedad; menor o igual a 0 es 0. Si el canon baja o se mantiene en el mismo rango de valor fijo, el estudio de la novedad es 0.
- Regla: diferencia = estudio_total - SES_VLR_ESTDIO; diferencia BETWEEN 1 AND 10 => 0; diferencia > 10 => diferencia; diferencia <= 0 => 0
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 10.3 (req:requerimiento.md:L1072)
- Nota del clasificador: estudio de la novedad = diferencia contra el acumulado; 1..10 => 0; <= 0 => 0 (reemplaza R-021 y R-022)

### RN-41 (directa, validacion_campo, AC,TS)
- Descripción: REEMPLAZA R-025. La liquidación negativa se rechaza (solo alcanzable con el interruptor en 'N', p.ej. descuento DES mayor al estudio). La forma acepta el valor, no genera recibo, acumula el descuento completo y deja saldo negativo a favor con SES_DEUDA='N'; la sección 13.2 deja pendiente definir cuál comportamiento aplica.
- Regla: liquidación (estudio - descuento) < 0 => codigo 1009, categoria VALIDACION (HTTP 422)
- Mensaje: -
- Tablas: -
- Origen: REQ 4.2 (11) / 13.2 (req:requerimiento.md:L601)
- Nota del clasificador: reemplaza R-025: liquidación negativa => 1009; pendiente de definir si se acepta como saldo a favor (Q-055)

### RN-NEW-05 (directa, validacion_campo, AC,TS)
- Descripción: Defaults de operación: CUOTA_ADMON NULL se toma como 0 y negativa conserva la cuota anterior; DIRECCION de TS ausente no valida ni modifica la dirección existente; en TS CANON 0/NULL conserva el canon vigente. El canon se recibe como valor completo (no en miles).
- Regla: CUOTA_ADMON IS NULL => 0; CUOTA_ADMON < 0 => conserva cuota anterior; TS y CANON 0/NULL => conserva canon vigente
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 3.1.1 C (req:requerimiento.md:L188)
- Nota del clasificador: defaults de operación de cuota, canon en TS y dirección

### RN-NEW-06 (directa, validacion_campo, AC,TS)
- Descripción: Defaults de VALOR_DESCUENTO y TIPO_CONCEPTO según el interruptor C_DESCONTAR_LIQUIDACION. Con 'S' el valor enviado se ignora (descuento = estudio de la novedad, concepto 'DES'); con 'N' un descuento nulo es 0, <=0 se normaliza a 0 y el concepto NULL deja liquidación = estudio.
- Regla: C_DESCONTAR_LIQUIDACION='S' => VALOR_DESCUENTO := estudio de la novedad AND TIPO_CONCEPTO := 'DES'; ='N' => VALOR_DESCUENTO NULL o <=0 := 0; TIPO_CONCEPTO NULL => liquidación = estudio
- Mensaje: -
- Tablas: -
- Origen: REQ 3.1 / 3.1.1 C (req:requerimiento.md:L190)
- Nota del clasificador: defaults de descuento y concepto según el interruptor de cobro

### RN-NEW-13 (directa, precondicion, AC,TS)
- Descripción: CALCULAR_ESTUDIOS solo calcula si el tipo de solicitud actual no es IN, IP, PR ni AJ y la novedad no es GP, IC, MV, GL. Si la novedad no es GP/IC/MV/GL pero la solicitud es IN/IP/PR/AJ, el valor del estudio de la novedad queda en 0 y GLOBAL.VALOR_ESTUDIO := 0.
- Regla: :SES.SES_TPO_SLCTUD NOT IN ('IN','IP','PR','AJ') AND :TMP_TPO_SLCTUD NOT IN ('GP','IC','MV','GL'); ELSE :SES.TMP_VLR_ESTDIOS := 0; :GLOBAL.VALOR_ESTUDIO := 0
- Mensaje: -
- Tablas: -
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: no se calcula estudio si la solicitud es IN/IP/PR/AJ (estudio de la novedad = 0); ver Q-023 duplicada

### RN-NEW-14 (adaptada, calculo, AC,TS)
- Descripción: Tarifa del estudio: se consulta VLRES_ESTDIO_INVSA por sucursal y compañía donde la base esté en el rango [VEI_RNGO_DSDE, VEI_RNGO_HSTA], obteniendo indicador y valor/porcentaje. Si no hay rango se muestra error pero el cálculo continúa (INDICADOR y VALOR quedan nulos y el estudio resultante será nulo/0).
- Regla: Consultar VLRES_ESTDIO_INVSA por sucursal, compañía y rango de la base. Si no existe rango, rechazar con 1011 (CONFLICTO, RN-39) en lugar de continuar con estudio 0 como hacía la forma. Mensaje sugerido: 'No existe un valor estipulado para el estudio de las solicitudes.'
- Mensaje: No existe un valor estipulado para el estudio de las solicitudes. El valor asignado en la solicitud como valor de estudio será 0.
- Tablas: VLRES_ESTDIO_INVSA
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: la forma continuaba con valor 0; el requerimiento (Q-019) rechaza con 1011; conflicto resuelto a favor del requerimiento

### RN-NEW-15 (directa, calculo, AC,TS)
- Descripción: Tras validar el canon se recalcula el valor del estudio (CALCULAR_ESTUDIOS con liquida='S', siempre recalcula) y luego el total de la liquidación (SUMATOTAL).
- Regla: CALCULAR_ESTUDIOS('S'); SUMATOTAL
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) (fmt:L2471-L2502)
- Nota del clasificador: cadena de cálculo: recalcular el estudio y luego el total de la liquidación

### RN-NEW-16 (directa, calculo, AC,TS)
- Descripción: Al validar el canon se reasigna el analista de la solicitud con la función ASIGNAR_ANALISTA_UNIDAD (parámetros: SES_NMRO, GLOBAL.CODIGO_UNIDAD, canon, sucursal, compañía). Si el código devuelto difiere del actual, se actualiza SES_CDGO_ANLSTA (se persiste al guardar el bloque SES). El código de la función no está en el paquete.
- Regla: codigo_analista := ASIGNAR_ANALISTA_UNIDAD(:SES.SES_NMRO, :global.codigo_unidad, :ses_cnon_arrndmnto, :PARAMETER.P_CODIGO_SUCURSAL, :PARAMETER.P_CODIGO_COMPAÑIA); IF :ses.ses_cdgo_anlsta <> codigo_analista THEN :ses.ses_cdgo_anlsta := codigo_analista
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) (fmt:L2471-L2502)
- Nota del clasificador: reasignación del analista con ASIGNAR_ANALISTA_UNIDAD según unidad y canon nuevo; si falla no bloquea (Q-070)

### RN-NEW-17 (directa, calculo, AC,TS)
- Descripción: REEMPLAZA R-028. Con el interruptor C_DESCONTAR_LIQUIDACION='S' el paquete fija concepto 'DES' y descuento = estudio de la novedad, replicando lo que el usuario digita en la forma para no cobrar. Resultado: liquidación 0, sin recibo ni Tronador, sin deuda. El concepto y descuento enviados por el consumidor no se usan. VALOR_DESCUENTO y TIPO_CONCEPTO de salida son siempre los efectivos persistidos.
- Regla: C_DESCONTAR_LIQUIDACION = 'S' => TIPO_CONCEPTO := 'DES'; VALOR_DESCUENTO := estudio de la novedad; liquidación := 0
- Mensaje: -
- Tablas: -
- Origen: REQ 10.4 / 9.2 (req:requerimiento.md:L1086)
- Nota del clasificador: reemplaza R-028: con interruptor 'S' concepto DES y descuento = estudio de la novedad

### RN-NEW-18 (adaptada, estado, AC,TS)
- Descripción: KEY-COMMIT, bloque de estudio y descuento: Estudio := NVL(:TMP_VLR_ESTDIOS,0) y Descuento := NVL(DECODE(:TIPO,'DES',:SES.TMP_VLOR_DESCTO,0),0) (solo cuenta el descuento si TIPO es DES). Primero se ejecuta VERRECBAN (validación del recibo que aplica a GL).
- Regla: El descuento efectivo es VALOR_DESCUENTO solo si el concepto efectivo es 'DES'; en otro caso es 0. Con el interruptor C_DESCONTAR_LIQUIDACION='S' el descuento es igual al estudio de la novedad. El estudio de la novedad es el calculado por el paquete.
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: cálculo previo a la liquidación en KEY-COMMIT, ahora con los valores efectivos de la API

### RN-NEW-19 (directa, calculo, AC,TS)
- Descripción: Impuestos.CalcPgoSol: separa el IVA del valor total. Para el impuesto IVA con indicador 'S': tasa = tasa + 1; base = ROUND(valor / tasa, 0); IVA = ROUND(valor - base, 0). Para otros impuestos (RET, RIVA, ICA): si la base supera el mínimo, impuesto = base * tasa; si no y la base es > 0, se cobra el valor mínimo de cobro; si no, 0. Arma LISTINSR con ',TOT <total>,PSE <base>,<IVAS...>,'.
- Regla: IVA: vValorImp := vValorBases / (Tasa+1); vValorTmp := ROUND(vValorImp,0); vValorImp := ROUND(vValorBases - vValorTmp,0); vValorBases := vValorTmp. Otros: IF vValorBases > vValorMin THEN vValorBases*Tasa ELSIF vValorBases > 0 THEN vValorCob ELSE 0. LISTINSR := ',TOT '||(VpagoTot + vValorBases)||',PSE '||vValorBases||impuestos
- Mensaje: -
- Tablas: IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS
- Origen: IMPUESTOS.CalcPgoSol (fmt:L8996-L9236)
- Nota del clasificador: separación de IVA y armado de LISTINSR; solo se ejecuta cuando hay cobro

### RN-NEW-20 (directa, precondicion, AC,TS)
- Descripción: Si la solicitud no tiene arrendatarios vigentes para generar el resultado por arrendatario, la novedad se rechaza.
- Regla: solicitud sin arrendatarios vigentes => codigo 1010, categoria CONFLICTO
- Mensaje: -
- Tablas: ARRNDTRIOS
- Origen: REQ 5.3.1 escenario 9 (req:requerimiento.md:L602)
- Nota del clasificador: solicitud sin arrendatarios vigentes => 1010

### RN-NEW-26 (directa, persistencia, AC,TS)
- Descripción: Al actualizar la solicitud, si el estudio neto de la novedad es positivo (TMP_VLR_ESTDIOS - descuento > 0) se pone SES_VLOR_FCTRA := 0 (la solicitud queda sin valor facturado). La segunda parte de la condición (IC/MV/GL) no aplica a AC/TS.
- Regla: ((NVL(:TMP_VLR_ESTDIOS,0) - NVL(:SES.TMP_VLOR_DESCTO,0)) > 0) OR (NVL(:SES.SES_VLOR_DESCTO,0) > 0 AND :TMP_TPO_SLCTUD IN ('IC','MV','GL')) -> :SES.SES_VLOR_FCTRA := 0
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: SES_VLOR_FCTRA := 0 solo si estudio - descuento > 0 (sección 10.5)

### RN-NEW-27 (directa, persistencia, AC,TS)
- Descripción: Historial de novedades en SES_DEUDA: si SES_DEUDA es 'N' o 'S' se reemplaza por el tipo de novedad rellenado a 4 caracteres; si no, se antepone el tipo de novedad (RPAD a 4) al valor existente.
- Regla: IF :SES_DEUDA IN ('N','S') THEN :SES_DEUDA := RPAD(:TMP_TPO_SLCTUD,4,' ') ELSE :SES_DEUDA := RPAD(:TMP_TPO_SLCTUD,4,' ') || :SES_DEUDA
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: historial de novedades en SES_DEUDA (prefijo con el tipo de novedad); luego ACTUALIZA_PGO recalcula (Q-029)

### RN-NEW-28 (directa, persistencia, AC,TS)
- Descripción: Req. 17094: si SES_UAR es nulo se guarda 'N' en la actualización.
- Regla: :ses.ses_uar IS NULL -> :ses.ses_uar := 'N'
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: SES_UAR := 'N' si es nulo

### RN-NEW-29 (directa, persistencia, AC,TS)
- Descripción: SES_USRIO_DESC: cuando el concepto es DES y el descuento > 1 se registra el usuario que ejecuta la novedad (la forma registra NVL(:global.logon_user, :SES_USRIO), que en la práctica guarda el último usuario que modificó la solicitud). Además SES_VLOR_FCTRA se pone en 0 solo si estudio - descuento > 0.
- Regla: TIPO_CONCEPTO = 'DES' AND VALOR_DESCUENTO > 1 => SES_USRIO_DESC := usuario de la novedad
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 10.5 (req:requerimiento.md:L1104)
- Nota del clasificador: SES_USRIO_DESC con el usuario de la novedad si concepto DES y descuento > 1

### RN-NEW-34 (adaptada, validacion_campo, AC,TS)
- Descripción: Si algún arrendatario del bloque ARR no tiene tipo de arrendatario (ARR_TPO_ARRNDTRIO nulo), se aborta la generación del resultado provisional y GLOBAL.TERMINA_BIEN := 'N'.
- Regla: Si la solicitud no tiene arrendatarios vigentes, o alguno no tiene tipo de arrendatario, no se genera el resultado: rechazar con 1010 (CONFLICTO) y ROLLBACK. Mensaje sugerido: 'La solicitud no tiene arrendatarios vigentes para generar el resultado.'
- Mensaje: -
- Tablas: RSLTDOS_ARRNDTRIOS
- Origen: DAR_RESULTADO_PROVISIONAL (fmt:L7412-L7448)
- Nota del clasificador: la forma abortaba con una bandera de pantalla; equivalente: código 1010

### RN-NEW-36 (directa, persistencia, AC)
- Descripción: AC exitosa: actualiza canon/cuota en SLCTDES_ESTDIOS, suma estudio y descuento acumulados, y registra resultado DEFINITIVO '01' por arrendatario conservando todos los subcódigos '01' previos (copia las filas del último resultado; no inventa uno nuevo). Marca 'D' y cierra la solicitud; no cambia la póliza. La forma dejaba el resultado provisional. Estado de salida OK.
- Regla: AC pasa todas las validaciones => resultado definitivo '01' + subcódigos previos; marca 'D' (analista '999') => codigo 0, estado OK, categoria OK
- Mensaje: Operacion ejecutada correctamente.
- Tablas: SLCTDES_ESTDIOS, RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS
- Origen: REQ 3.3.1 / 4.2 / 9.7 (req:requerimiento.md:L421)
- Nota del clasificador: AC exitosa: resultado definitivo 01 conservando subcódigos; cierra la solicitud; código 0

### RN-NEW-37 (directa, persistencia, TS)
- Descripción: Persistencia de subcódigos 02 permitidos: si el último resultado del arrendatario es 02 y contiene subcódigos de la lista 18, 59, 121, 122, se conservan con su observación original en el resultado nuevo de 1020, 1021, 1025 y 1024, agregándose a 190/191/190+191/189 sin duplicar. No se arrastran subcódigos 01 a un resultado 02 ni subcódigos 02 fuera de la lista (p.ej. 190, 61, 64). Se leen del último resultado ANTES de eliminar el anterior. Solo TS; la AC no los arrastra.
- Regla: último resultado = 02 AND subcódigo IN (18,59,121,122) => se agrega al resultado nuevo (sin duplicar); subcódigos 01 y 02 no permitidos => no se arrastran
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.5.1 (req:requerimiento.md:L507)
- Nota del clasificador: persistencia de subcódigos 02 permitidos en TS; se leen antes de eliminar el resultado anterior

### RN-NEW-42 (directa, calculo, AC,TS)
- Descripción: ABR_INSERTA_RCBO: para AC y TS el recibo es de estudio de solicitud: texto 'Pago estudio de solicitud No. <SES_NMRO>' y código de cobro '70' (MV=73, IC=74, GP=72 no aplican). Referencia = SES_NMRO (rpad 10) || SES_FCHA_INGRSO (DD/MM/YYYY) || SES_NMRO_PLZA. IVA actual con PKG_OPERACION.FUN_VALOR_IVA.
- Regla: ELSE vTexto := 'Pago estudio de solicitud No. ' || to_char(:SES_NMRO); vcobro := '70'; Referencia := rpad(to_char(:SES_NMRO),10,' ') || to_char(:SES_FCHA_INGRSO,'DD/MM/YYYY') || to_char(:SES_NMRO_PLZA); V_IVA := PKG_OPERACION.FUN_VALOR_IVA
- Mensaje: -
- Tablas: -
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: texto, código de cobro 70 y referencia del recibo de estudio (solo con cobro)

### RN-NEW-47 (directa, calculo, AC,TS)
- Descripción: Concepto base del recibo (PSE): el concepto sale de LISTINSR (segundo ítem tras TOT) y su descripción de RETDESCCONCPTO. El valor base es v_valor_e = ROUND(VALOR_LIQUIDACION / (1 + V_IVA/100), 0). Se inserta en CNCPTOS_DTLLE_RCBOS (tipo 'P') y se reporta a tesorería con pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, v_valor_e). Error: 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .<SQLERRM>'.
- Regla: v_valor_e := round(:valor_liquidacion / (1 + (V_IVA/100)),0); INSERT INTO CNCPTOS_DTLLE_RCBOS ... VALUES (Referencia,Numero,'42','R','R',vCobro,ConceptoETS,'P',NVL(V_Valor_e,0),:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL); pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, NVL(V_Valor_e,0))
- Mensaje: Error al insertar <<CNCPTO_DTLLE_RCBOS>> .<SQLERRM>
- Tablas: CNCPTOS_DTLLE_RCBOS, CNCPTOS_RCDOS
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: concepto base del recibo (PSE) con IVA de PKG_OPERACION.FUN_VALOR_IVA (Q-054)

### RN-NEW-48 (directa, calculo, AC,TS)
- Descripción: Concepto de IVA del recibo: valor = VALOR_LIQUIDACION - v_valor_e. Si es distinto de 0 se inserta en CNCPTOS_DTLLE_RCBOS con el concepto de LISTINSR (normalmente IVAS) y se informa a tesorería con det_concepto. Si el IVA calculado es 0 se muestra error y se detiene (MOSTRAR_MENSAJE con TRUE).
- Regla: v_valor := :VALOR_LIQUIDACION - NVL(V_Valor_e,0); IF NVL(v_Valor,0) <> 0 THEN INSERT INTO CNCPTOS_DTLLE_RCBOS ... Concepto, NVL(V_Valor,0); IF Concepto = 'IVAS' THEN v_VALOR_IVA := v_Valor; pk_inter_teso_sai_int.det_concepto(Numero, ConceptoEts, Concepto, DescConce, v_valor_iva) ELSE error
- Mensaje: No hay concepto de IVA de estudios, no se puede generar la liquidación.
- Tablas: CNCPTOS_DTLLE_RCBOS
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: concepto IVA del recibo (IVAS); si falta, error y ROLLBACK (3001)

### RN-NEW-60 (directa, calculo, AC,TS)
- Descripción: Dos fuentes de IVA que deben mantenerse iguales: el estudio toma el IVA de IMPSTOS (concepto PSE, hoy 19/100) y el recibo separa base e IVA con PKG_OPERACION.FUN_VALOR_IVA (PRMTROS módulo 6, código 4, hoy 19). Si cambia el IVA deben actualizarse ambas. Con cobro, NUMERACIONR.TRAE_SECUENCIA consume la secuencia aunque haya ROLLBACK (huecos).
- Regla: IVA estudio (IMPSTOS 'PSE') = IVA recibo (PRMTROS modulo 6 codigo 4) = 19
- Mensaje: -
- Tablas: IMPSTOS, PRMTROS
- Origen: REQ 13.4 / 13.5 (req:requerimiento.md:L1385)
- Nota del clasificador: dos fuentes de IVA (IMPSTOS y PRMTROS) deben coincidir; control de configuración

### RN-NEW-61 (directa, estado, AC,TS)
- Descripción: Interruptor de cobro C_DESCONTAR_LIQUIDACION: constante del .pks, hoy 'S' (sin cobro). Cambiarlo a 'N' exige recompilar el paquete y definir/probar la ruta de cobro (sección 13); con 'N' se usan el concepto y el descuento enviados por el consumidor y se activa la dependencia de Tronador. Decisión de producción pendiente.
- Regla: C_DESCONTAR_LIQUIDACION = 'S' => sin cobro, descuento automático; ='N' => cobro con concepto/descuento del consumidor y Tronador
- Mensaje: -
- Tablas: -
- Origen: REQ 9.2 / 13.1 (req:requerimiento.md:L950)
- Nota del clasificador: interruptor de cobro C_DESCONTAR_LIQUIDACION: constante del paquete hoy 'S'; valor de producción pendiente de decisión

### RN-NEW-63 (adaptada, validacion_campo, AC,TS)
- Descripción: Pendientes de definición con el interruptor en 'N': quién calcula el descuento (el consumidor no conoce el estudio de la novedad antes de llamar), si un descuento DES mayor al estudio rechaza (1009) o deja saldo a favor como la forma, y si el paquete debe validar rangos de monto para VPM/MPV (en la forma esas validaciones están deshabilitadas). El documento no resuelve estas decisiones.
- Regla: Solo aplica con el interruptor en 'N' (hoy no aplica). Propuesta por defecto a confirmar en Gate 1: un descuento DES mayor al estudio se rechaza con 1009; los conceptos VPM y MPV no validan rangos de monto; el consumidor decide el descuento.
- Mensaje: -
- Tablas: -
- Origen: REQ 13.2 (req:requerimiento.md:L1355)
- Nota del clasificador: el requerimiento deja el comportamiento sin definir; se propone un valor por defecto para que la persona decida

### RN-NEW-64 (directa, validacion_campo, AC,TS)
- Descripción: La parametrización de CDGOS_RSLTDS y la tarifa de estudio está poblada para la sucursal 2501; en otra sucursal debe existir su parametrización o las reglas de tarifa y aprobación no encontrarán datos. Los subcódigos 189, 190 y 191 deben existir como tipo '02' en CDGOS_RSLTDS suc 2501.
- Regla: sucursal <> 2501 sin parametrización en CDGOS_RSLTDS / VLRES_ESTDIO_INVSA => reglas de tarifa/aprobación sin datos
- Mensaje: -
- Tablas: CDGOS_RSLTDS, VLRES_ESTDIO_INVSA
- Origen: REQ 9.6 / 9.7 (req:requerimiento.md:L976)
- Nota del clasificador: parametrización de CDGOS_RSLTDS y tarifa en sucursal 2501; subcódigos 189/190/191 deben existir

### RN-NEW-75 (directa, calculo, AC,TS)
- Descripción: Consulta de inmobiliaria: la inmobiliaria es el tomador de la póliza colectiva (POL_PRS_TPO_IDNTFCCION / POL_PRS_NMRO_IDNTFCCION). El nombre sale de V_JURIDICOS.RAZON_SOCIAL; si el tomador no está ahí (persona natural) sale de PK_TERCEROS.F_NOMBRES (apellidos y nombres). Misma lógica de las vistas V_DATOS_POLIZA y VIEW_NVDDES_WEB_PLIZAS_NVDDES. Solo devuelve el nombre, no el documento del tomador. Sin nombre => no encontrado; con nombre => éxito con P_INMOBILIARIA.
- Regla: nombre := V_JURIDICOS.RAZON_SOCIAL del tomador; si no está => PK_TERCEROS.F_NOMBRES; nombre nulo => codigo 1029 (NO_ENCONTRADO, 404); nombre presente => codigo 0 (OK, 200)
- Mensaje: La poliza no tiene una inmobiliaria con nombre registrado.
- Tablas: PLZAS, V_JURIDICOS
- Origen: REQ 11 (req:requerimiento.md:L1170)
- Nota del clasificador: consulta de inmobiliaria: nombre del tomador; sin nombre => 1029

### RN-NEW-76 (directa, integracion, AC,TS)
- Descripción: Consulta de inmobiliaria, éxito y error interno: éxito devuelve código 0 con mensaje 'Consulta ejecutada correctamente.'; cualquier excepción devuelve 9999 con 'Error interno consultando la inmobiliaria.'. PK_TERCEROS.F_NOMBRES usa PKG_API.PRC_RETORNA_NOMBRES que escribe en BD: en una sesión de solo lectura falla (ORA-01456) y los tomadores que no están en V_JURIDICOS devuelven 9999.
- Regla: éxito => codigo 0 (OK, 200); excepción (incl. ORA-01456 en sesión de solo lectura) => codigo 9999 (INTERNO, 500)
- Mensaje: Error interno consultando la inmobiliaria.
- Tablas: V_JURIDICOS
- Origen: REQ 8.2 / 11 (req:requerimiento.md:L1174)
- Nota del clasificador: consulta de inmobiliaria: éxito 0 y excepción 9999

### RN-NEW-77 (directa, integracion, AC,TS)
- Descripción: Dependencias de datos y objetos externos del paquete: Tronador vía DB Link (PK_INTER_TESO_SAI_INT, VALIDA_CONTRON) solo con cobro; PK_TERCEROS.F_NOMBRES (nombre del tomador para 'ADMINISTRADO POR' del recibo; falla controlada => NULL, no bloquea) y PRC_VALIDAR_DIRECCION; NUMERACIONR.TRAE_SECUENCIA; ASIGNAR_ANALISTA_UNIDAD con ANLSTAS/UNDDES (reasigna analista según unidad y canon nuevo; no bloquea si falla); PRMTRS_FCTRCN/NOTAS_CREDITO_CREAR/SEQ_NC_IND (nota crédito MPV, solo con cobro). El paquete referencia 35 objetos del esquema ADMSISA más el sinónimo público DIVISION_POLITICAS.
- Regla: ASIGNAR_ANALISTA_UNIDAD falla => no bloquea; PK_TERCEROS.F_NOMBRES falla => NULL sin bloquear
- Mensaje: -
- Tablas: ANLSTAS, UNDDES, PRMTRS_FCTRCN, NOTAS_CREDITO_CREAR, SEQ_NC_IND, DIVISION_POLITICAS
- Origen: REQ 8.2 / 8.3 (req:requerimiento.md:L903)
- Nota del clasificador: dependencias externas y fallos que no bloquean (analista, nombre del tomador)

### RN-TS-GRP (directa, estado, TS)
- Descripción: Conservación del resultado vigente: si el traslado pasa TODAS las validaciones (aprobación, radicación, traslados, póliza destino, tarifa, dirección, 20% y LMI) y MISMO_GRUPO_EMPRESARIAL='S' o la póliza origen es 999 (C_POLIZA_DEFAULT, aunque el indicador sea 'N'), el traslado se ejecuta y el nuevo resultado definitivo es una copia exacta de todos los códigos y subcódigos (con observaciones) del último resultado de cada arrendatario. El tipo 01/02 se determina con el arrendatario principal. Estado APROBADO si el vigente es 01, APLAZADO si es 02 (APROBADO solo se emite en este código). Sin subcódigo 189.
- Regla: TS pasa todo AND (MISMO_GRUPO_EMPRESARIAL='S' OR póliza origen = 999) => codigo 1031, categoria OK, regla RN-TS-GRP, estado APROBADO si resultado vigente 01 / APLAZADO si 02
- Mensaje: Traslado exitoso, se conserva el resultado vigente
- Tablas: RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS
- Origen: REQ 4.5.2 / 5.2 (req:requerimiento.md:L523)
- Nota del clasificador: TS exitoso con indicador 'S' u origen 999 conserva el resultado vigente => 1031

## Código fuente de la forma citado por las reglas

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2471-L2502 | WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO)
DECLARE
   codigo_analista   varchar2(3);
BEGIN
--	mostrar_mensaje('en validate '||:TMP_TPO_SLCTUD,'i',false);
	
   IF :SES.SES_CNON_ARRNDMNTO BETWEEN 1 AND 20000 THEN
      :SES_CNON_ARRNDMNTO :=NVL(:SES_CNON_ARRNDMNTO,0)*1000;
   ELSIF :SES.SES_CNON_ARRNDMNTO < 1 THEN
      :SES.SES_CNON_ARRNDMNTO := NVL(:TMP_VLR_CNON,0); 
   END IF;
   
--mostrar_mensaje('1 '||:global.codigo_unidad,'e',false);
   CODIGO_ANALISTA := ASIGNAR_ANALISTA_UNIDAD(:SES.SES_NMRO,:global.codigo_unidad,:ses_cnon_arrndmnto,
                     :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA);

   if :ses.ses_cdgo_anlsta  <> codigo_analista  then
      :ses.ses_cdgo_anlsta  := codigo_analista; 
   end if;
--mostrar_mensaje('2','e',false);
/*   IF (NVL(:SES.SES_CNON_ARRNDMNTO,0) - NVL(:TMP_VLR_CNON,0)) < 101 THEN
      :SES.SES_CNON_ARRNDMNTO := NVL(:TMP_VLR_CNON,0); 
   END IF;*/
   --mostrar_mensaje('3','e',false);
   CALCULAR_ESTUDIOS('S');
   
--   mostrar_mensaje('4','e',false);
   SUMATOTAL;
--   mostrar_mensaje('5','e',false);
END;

```

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2538-L2546 | WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION)
IF :SES.SES_CTA_ADMNSTRCION BETWEEN 1 AND 5000 THEN
   :SES_CTA_ADMNSTRCION :=NVL(:SES_CTA_ADMNSTRCION,0)*1000;
ELSIF :SES.SES_CTA_ADMNSTRCION < 0 THEN
   :SES.SES_CTA_ADMNSTRCION := NVL(:TMP_VLR_CUOTA,0);
END IF;
CALCULAR_ESTUDIOS('S');
SUMATOTAL;

```

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L9393-L9528 | CALCULAR_ESTUDIOS
PROCEDURE CALCULAR_ESTUDIOS(liquida Varchar2) IS
   INDICADOR  VARCHAR2(1);
   VALOR      NUMBER;
   IVA        NUMBER(5,2);
   Posc       NUMBER := 1;
   EstudioOld NUMBER;
   Base       NUMBER; --para el calculo del estudio
   Estudio    NUMBER;
BEGIN

   IF :SES.SES_TPO_SLCTUD NOT IN ('IN','IP','PR','AJ') AND 
      :TMP_TPO_SLCTUD NOT IN('GP','IC','MV','GL') THEN
    -- mostrar_mensaje('entro en calculo de estudios','I',false);
      IF NVL(:SES.SES_CTA_ADMNSTRCION,0)/NVL(:SES.SES_CNON_ARRNDMNTO,0) >= (50/100) THEN
         Base := NVL(:SES.SES_CTA_ADMNSTRCION,0) + NVL(:SES.SES_CNON_ARRNDMNTO,0);
      ELSE
         Base := :SES.SES_CNON_ARRNDMNTO;
      END IF;
   BEGIN
      SELECT VEI_INDCDOR_VLOR_PRCNTJE,VEI_VLOR_PRCNTJE_ESTDIO /*,VEI_PRCNTJE_IVA*/
         INTO INDICADOR, VALOR
         FROM VLRES_ESTDIO_INVSA
         WHERE VEI_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
           AND VEI_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA
           AND Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA;
/*           AND VEI_RNGO_DSDE <= Base
           AND VEI_RNGO_HSTA >= Base;*/
   EXCEPTION 
   WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('No existe un valor estipulado para el estudio de las solicitudes. El valor asignado en la solicitud como valor de estudio será 0.','E',FALSE);
   END;

--MOSTRAR_MENSAJE('VALOR '||VALOR||' '||INDICADOR ,'I',FALSE);

      Posc := NVL(INSTR(:PARAMETER.P_IMPUESTOS,'IVA',Posc),0);
      IVA :=  TO_NUMBER(RTRIM(SUBSTR(:PARAMETER.P_IMPUESTOS,Posc + 48,7)));

      IF IVA IS NULL THEN
         mostrar_mensaje('No existe impuesto IVA para el concepto de Estudio de Solicitudes <<PSE>>','I',TRUE);
      END IF;
      IF INDICADOR = 'S' THEN
         Estudio := ROUND((Base * (VALOR / 100)),0) + ROUND(((Base * (VALOR / 100))*IVA),0);
      ELSE
         Estudio := VALOR;         
      END IF;

/*      IF NVL(:SES.TMP_VLR_CUOTA,0)/NVL(:SES.TMP_VLR_CNON,0) >= (50/100) THEN
         Base := NVL(:SES.TMP_VLR_CUOTA,0) + NVL(:SES.TMP_VLR_CNON,0);
      ELSE
         Base := NVL(:SES.TMP_VLR_CNON,0);
      END IF;

   BEGIN
      SELECT VEI_INDCDOR_VLOR_PRCNTJE,VEI_VLOR_PRCNTJE_ESTDIO ,VEI_PRCNTJE_IVA
         INTO INDICADOR, VALOR
         FROM VLRES_ESTDIO_INVSA
         WHERE VEI_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
           AND VEI_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA
           AND Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA;

           AND VEI_RNGO_DSDE <= Base
           AND VEI_RNGO_HSTA >= Base;
   EXCEPTION 
   WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('No existe un valor estipulado para el estudio de las solicitudes. El valor asignado en la solicitud como valor de estudio será 0.','E',FALSE);
   END;


      IF INDICADOR = 'S' THEN
         EstudioOld := ROUND((Base * (VALOR / 100)),0) + ROUND(((Base * (VALOR / 100))*IVA),0);
      ELSE
         EstudioOld := VALOR;         
      END IF;
*/

      EstudioOld := :SES.SES_VLR_ESTDIO;

    -- mostrar_mensaje('en poner valor '||estudio,'I',false);
      IF  (Estudio - EstudioOld) > (NVL(:SES.TMP_VLR_ESTDIOS,0)) AND 
          NVL(:SES.SES_VLR_ESTDIO,0) < Estudio THEN
         -- mostrar_mensaje('entro a primer if '||estudio,'I',false);
            IF (Estudio - EstudioOld) BETWEEN 1 AND 10 THEN
               :SES.TMP_VLR_ESTDIOS := 0;
              --  mostrar_mensaje('1 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            ELSE
            --	MOSTRAR_MENSAJE('REVISANDO TIPO','I',FALSE);
            	 IF :TIPO = 'VPM' THEN
            	 	  :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO ;
            	 ELSIF :TIPO = 'MVP' THEN
            	 	  :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld ;
            	 ELSIF :TIPO = 'DES' THEN
            	  	:SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO ;
            	 END IF;
            	 	
               --:SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld ;
              --  mostrar_mensaje('2 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            END IF;
      ELSIF  ((NVL(:SES.TMP_VLR_ESTDIOS,0)) < (Estudio - EstudioOld) OR Liquida = 'S')  THEN
--         AND NVL(:SES.SES_VLR_ESTDIO,0) < Estudio THEN
 --mostrar_mensaje('3 '||:SES.TMP_VLR_ESTDIOS,'I',false);
         IF NVL(:SES.SES_VLR_ESTDIO,0) < NVL(Estudio,0) AND 
            :TMP_TPO_SLCTUD NOT IN('GP','IC','MV','GL') THEN
            IF (Estudio - EstudioOld) BETWEEN 1 AND 10 THEN
            	-- mostrar_mensaje('4 '||:SES.TMP_VLR_ESTDIOS,'I',false);
               :SES.TMP_VLR_ESTDIOS := 0;
            ELSE
               :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld;
           --     mostrar_mensaje('5 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            END IF;
            ELSIF  NVL(:SES.SES_VLR_ESTDIO,0) >= (Estudio) AND Liquida = 'S' THEN
            --	 mostrar_mensaje('6 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            :SES.TMP_VLR_ESTDIOS := 0;
            ELSIF  :SES.TMP_VLR_ESTDIOS < 0 THEN
            	-- mostrar_mensaje('7 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            :SES.TMP_VLR_ESTDIOS := 0;
         END IF;
         :GLOBAL.VALOR_ESTUDIO := :SES.TMP_VLR_ESTDIOS;
      END IF;
   ELSIF :TMP_TPO_SLCTUD NOT IN('GP','IC','MV','GL') THEN
      :SES.TMP_VLR_ESTDIOS := 0;
      :GLOBAL.VALOR_ESTUDIO := :SES.TMP_VLR_ESTDIOS;
      -- mostrar_mensaje('8 '||:SES.TMP_VLR_ESTDIOS,'I',false);
   END IF;

--   :SES_VLR_ESTDIO := :SES_VLR_ESTDIO + :SES.TMP_VLR_ESTDIOS;
   

/*   IF (NVL(:SES.SES_VLR_ESTDIO,0) < :TMP_VLR_ESTDIO)  THEN
      :SES.SES_VLR_ESTDIO := :TMP_VLR_ESTDIO;
   END IF;
   :diferencias := (NVL(:SES.SES_VLR_ESTDIO,0) - NVL(:TMP_VLR_ESTDIO,0));  */


END;  

```

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L9797-L9834 | SUMATOTAL
PROCEDURE SUMATOTAL IS
BEGIN
--   IF (NVL(:TMP_VLR_ESTDIOS,0) - NVL(:TMP_VLOR_DESCTO,0)) > 0 THEN
    /*  IF NVL(:TMP_VLOR_DESCTO,0) > 100 THEN
         Impuestos.CalcPgoSol( (NVL(:TMP_VLR_ESTDIOS,0) - NVL(:TMP_VLOR_DESCTO,0)),1);
      ELSE
         Impuestos.CalcPgoSol(NVL(:TMP_VLR_ESTDIOS,0) ,1);
      END IF;

      IF NVL(:TMP_VLOR_DESCTO,0) BETWEEN 1 AND 100 THEN
         IF :TIPO = 'VPM' THEN
            :VALOR_LIQUIDACION  := :VALOR_LIQUIDACION - NVL(:TMP_VLOR_DESCTO,0);
         ELSIF :TIPO = 'MPV' THEN
            :VALOR_LIQUIDACION  := :VALOR_LIQUIDACION + NVL(:TMP_VLOR_DESCTO,0);
----      ELSIF :System.Record_Status <> 'INSERT' AND (SYSDATE - :SES_FCHA_ACTLZCION) < 0.004 THEN
         ELSE 
            :VALOR_LIQUIDACION  := :VALOR_LIQUIDACION - NVL(:TMP_VLOR_DESCTO,0);
         END IF;
      END IF;*/
      
      IF :TIPO = 'VPM' THEN
            :VALOR_LIQUIDACION  := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO,0);
      ELSIF :TIPO = 'MPV' THEN
            :VALOR_LIQUIDACION  := :TMP_VLR_ESTDIOS + NVL(:TMP_VLOR_DESCTO,0);
      ELSIF :TIPO = 'DES' THEN
         	  :VALOR_LIQUIDACION  := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO,0);
      ELSE
         	  :VALOR_LIQUIDACION  := :TMP_VLR_ESTDIOS;
      END IF;
         Impuestos.CalcPgoSol(NVL(:VALOR_LIQUIDACION,0),1);
         
      --:SES_VLR_ESTDIO := :SES_VLR_ESTDIO + :VALOR_LIQUIDACION;
/*   ELSE
      :VALOR_LIQUIDACION  := 0;
   END IF;*/
   :LISTINSR := '';
END;

```

```plsql
-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1493-L1540 | PRE-UPDATE (SES)
DECLARE
   Descuento NUMBER := NVL(:SES.TMP_VLOR_DESCTO,0);
--   Estudio   NUMBER := (NVL(:SES.SES_VLR_ESTDIO,0) - NVL(:TMP_VLR_ESTDIO,0));
   Estudio   NUMBER := NVL(:TMP_VLR_ESTDIOS,0);
BEGIN

   IF :SES.SES_TPO_SLCTUD NOT IN('PR','IN','IP','AJ') THEN
      IF :TMP_TPO_SLCTUD NOT IN ('IC','MV','GL','GP','CTI','CDT') THEN
         :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
      END IF;
   END IF;

   IF ((Estudio - Descuento) > 0) OR 
      (NVL(:SES.SES_VLOR_DESCTO,0) > 0 AND :TMP_TPO_SLCTUD IN ('IC','MV','GL'))  THEN
      :SES.SES_VLOR_FCTRA := 0;
   END IF;

   IF :SES_DEUDA IN('N','S') THEN
      :SES_DEUDA := RPAD(:TMP_TPO_SLCTUD,4,' ');
   ELSE
      :SES_DEUDA := RPAD(:TMP_TPO_SLCTUD,4,' ') ||:SES_DEUDA;
   END IF;
   
--   :SES.SES_DEUDA      := :TMP_TPO_SLCTUD;
   :SES.SES_USRIO      := :PARAMETER.P_CODIGO_USUARIO;
   :SES.SES_FCHA_ACTLZCION := SYSDATE;

   :SES_VLR_ESTDIO := :SES_VLR_ESTDIO + :SES.TMP_VLR_ESTDIOS;

   IF :TIPO = 'DES'  THEN
      :SES.SES_VLOR_DESCTO := (NVL(:SES.SES_VLOR_DESCTO,0) + NVL(:TMP_VLOR_DESCTO,0));  
   END IF;
   
   IF :SES_VLR_ESTDIO - :SES.SES_VLOR_DESCTO - :SES.SES_PGO_PGDO = 0 THEN
   	  :SES_DEUDA := 'N';
   END IF;

--   :SES.SES_VLR_ESTDIO := (NVL(:SES.SES_VLR_ESTDIO,0) - NVL(:TMP_VLR_ESTDIOS,0));
--   :SES.TMP_VLOR_DESCTO := (NVL(:SES.SES_VLOR_DESCTO,0) - NVL(:TMP_VLOR_DESCTO,0));

  /* Req. 17094 */
  -- INICIO
  IF :ses.ses_uar IS NULL THEN
    :ses.ses_uar := 'N';
  END IF;
  -- FIN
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
- ANLSTAS: ANA_CDGO!, ANA_SUC_CDGO!, ANA_SUC_CIA_CDGO!, ANA_TPO_ANLSTA!, ANA_NMRO_IDNTFCCION!, ANA_TPO_IDNTFCCION!, ANA_RNGO_RSLTDO_DSDE!, ANA_RNGO_RSLTDO_HSTA!, ANA_TPO_PRSONA!, ANA_CDGO_ROL!, ANA_CDGO_USRIO!, ANA_USRIO!, ANA_FCHA_ACTLZCION, ANA_RSLTDO_APRBTRIO, ANA_RSLTDO_NGDOS, ANA_RSLTDO_APLZDOS, ANA_ESTDO_ANLSTA, ANA_INDCCION, ANA_CRDNDOR, ANA_CDGO_UNDAD!
- UNDDES: UNI_CDGO!, UNI_SUC_CDGO!, UNI_SUC_CIA_CDGO!, UNI_DSCRPCION
- V_JURIDICOS: SECUENCIA!, NUMERO_DOCUMENTO!, TIPO_DOCUMENTO!, DESCRIPCION_DOCUMENTO!, RAZON_SOCIAL!
- DIVISION_POLITICAS: CODIGO, NOMBRE, ABREVIATURA, NIV_CODIGO, DIVPOL_CODIGO, INDICATIVO_TELEFONICO, USUARIO_CREACION, FECHA_CREACION, USUARIO_MODIFICACION, FECHA_MODIFICACION, CODIGO_CODAZZI, NACIONALIDAD, CODIGO_TRONADOR, VALOR_RIESGO, CODIGO_SEGMENTO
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
