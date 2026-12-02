# Brief de diseño: PKG_NVDDES_SLCTDES

Novedades: AC, TS. Reglas que aplican: 112.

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


## Catálogo aprobado (orden de ejecución)

### RN-NEW-01 (directa, estado, AC,TS)
- Descripción: Orden de evaluación del orquestador PRC_PROCESAR_NOVEDAD: 0 resolver ambiente (y validar indicador en TS); 1 cargar solicitud (1001); 1-asg asegurabilidad (1027); 1-pol póliza especial de origen solo TS (1022/1023); 2 resultado previo (1013); 3 precondiciones comunes (1003); 4 validación específica AC o TS; 4-apl aplazamiento 20% en AC (1020); 4-bis dirección TS (1014/1015); 4-ter consolidación de aplazamiento TS (1020/1021/1025); 4-quater conservación del resultado TS (1031); 5-10 ejecución (actualizar solicitud, resultado, recibo, verificación, facturación, dirección) y COMMIT. En TS la primera regla que falla es la que se devuelve.
- Regla: orden: ambiente -> 1001 -> 1027 -> 1022/1023 -> 1013 -> 1003 -> específica -> aplazamientos -> 1031/1024/0 -> COMMIT
- Mensaje: -
- Tablas: -
- Origen: REQ 4.1 / 5.3.3 (req:requerimiento.md:L383)
- Nota del clasificador: orden de evaluación del orquestador PRC_PROCESAR_NOVEDAD; primera regla que falla es la devuelta

### RN-NEW-02 (directa, estado, AC,TS)
- Descripción: Paso 0 (PRC_RESOLVER_PARAMETROS_AMBIENTE): valores por defecto fijos de los campos opcionales cuando llegan NULL; el backend puede sobrescribirlos enviando el campo.
- Regla: SUCURSAL NULL => '2501' (C_SUCURSAL_DEFAULT); PUNTO_ATENCION => '01'; CIA => '40'; CIA_INVSA => '42'; RAMO => '12'; CLASE => '00'
- Mensaje: -
- Tablas: -
- Origen: REQ 3.1.1 A (req:requerimiento.md:L164)
- Nota del clasificador: paso 0: valores por defecto fijos del ambiente

### RN-02 (directa, precondicion, AC,TS)
- Descripción: REEMPLAZA R-002. El punto de atención ya no es obligatorio para el consumidor: si llega NULL el paso 0 aplica el default '01' y nunca se rechaza. El código 1002 queda como salvaguarda defensiva y no se emite en uso normal (tampoco si el backend envía el campo explícitamente en NULL).
- Regla: PUNTO_ATENCION IS NULL => PUNTO_ATENCION := '01' (continúa); salvaguarda: punto de atención nulo tras paso 0 => codigo 1002
- Mensaje: -
- Tablas: -
- Origen: REQ 3.1.1 / 5.1 (req:requerimiento.md:L595)
- Nota del clasificador: reemplaza R-002: default '01' del punto de atención; 1002 solo como salvaguarda

### RN-NEW-03 (directa, precondicion, AC,TS)
- Descripción: CIA_TRO y AGENCIA_TRO se derivan de CNVRSION_TRNDOR (cia INVESA + sucursal + 'RAR') si no llegan; si no existe la conversión Tronador para la sucursal, la novedad se bloquea.
- Regla: CIA_TRO/AGENCIA_TRO NULL y sin fila en CNVRSION_TRNDOR(cia_invsa, sucursal, 'RAR') => codigo 1012
- Mensaje: -
- Tablas: CNVRSION_TRNDOR
- Origen: REQ 3.1.1 B / 5.1 (req:requerimiento.md:L180)
- Nota del clasificador: paso 0: CIA_TRO y AGENCIA_TRO desde CNVRSION_TRNDOR; sin conversión => 1012

### RN-NEW-04 (directa, estado, AC,TS)
- Descripción: OFICINA y CIUDAD se derivan de PRMTROS módulo 6 (código 2 y 3, por sucursal y cia) y CON_TESO de CG_REF_CODES dominio CONCEP_TESORERIA (cia INVESA); si no se encuentran quedan NULL y no bloquean. Si el backend los envía, no se consulta.
- Regla: OFICINA := PRMTROS(modulo 6, codigo 2); CIUDAD := PRMTROS(modulo 6, codigo 3); CON_TESO := CG_REF_CODES(CONCEP_TESORERIA); no encontrado => NULL
- Mensaje: -
- Tablas: PRMTROS, CG_REF_CODES
- Origen: REQ 3.1.1 B (req:requerimiento.md:L181)
- Nota del clasificador: paso 0: OFICINA, CIUDAD y CON_TESO derivados; si no existen quedan NULL sin bloquear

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

### RN-NEW-07 (directa, validacion_campo, AC,TS)
- Descripción: Parámetros obligatorios sin default: SOLICITUD, USUARIO, CANON (AC), POLIZA_DESTINO (TS) y TIPO_NOVEDAD cuando se usa PRC_EJECUTAR_NOVEDAD. DIVPOL_CODIGO es obligatorio solo si llega DIRECCION. SOLICITUD nula se reporta 1001.
- Regla: SOLICITUD nula => codigo 1001; CANON 0/nulo (AC) => codigo 1005; POLIZA_DESTINO nula (TS) => codigo 1007; DIRECCION informada sin DIVPOL_CODIGO => rechazo
- Mensaje: -
- Tablas: -
- Origen: REQ 3.1.1 / 3.3 (req:requerimiento.md:L198)
- Nota del clasificador: parámetros obligatorios sin default; confianza media: DIVPOL_CODIGO sin DIRECCION y rechazo por DIVPOL ausente no tienen código definido (proponer 1015)

### RN-NEW-08 (directa, validacion_campo, AC,TS)
- Descripción: Tipo de novedad no soportado: PRC_EJECUTAR_NOVEDAD solo enruta AC o TS según P_ENTRADA.TIPO_NOVEDAD; cualquier otro valor (p.ej. 'XX') o nulo se rechaza. Las fachadas PRC_AMPLIACION_CANON y PRC_TRASLADO fuerzan 'AC' y 'TS'.
- Regla: TIPO_NOVEDAD NOT IN ('AC','TS') => codigo 1012
- Mensaje: -
- Tablas: -
- Origen: REQ 5.3.1 escenario 2 (req:requerimiento.md:L604)
- Nota del clasificador: tipo de novedad distinto de AC/TS => 1012

### RN-GRP (directa, validacion_campo, TS)
- Descripción: Indicador MISMO_GRUPO_EMPRESARIAL (solo TS): NULL se toma como 'N'; solo 'S' o 'N' son válidos; cualquier otro valor ('X','s','SI') se rechaza en el paso 0 sin escribir en BD y sin incluir el valor recibido en el mensaje. En AC el indicador se ignora (se fuerza a 'N'). Lo decide el microservicio (JSON booleano mismoGrupoEmpresarial: true->'S', false/ausente->'N').
- Regla: TS y MISMO_GRUPO_EMPRESARIAL NOT IN ('S','N') (tras NULL->'N') => codigo 1012, categoria VALIDACION, regla RN-GRP
- Mensaje: El indicador de mismo grupo empresarial debe ser S o N.
- Tablas: -
- Origen: REQ 3.1.2 (req:requerimiento.md:L206)
- Nota del clasificador: indicador MISMO_GRUPO_EMPRESARIAL solo S/N; otro valor => 1012 RN-GRP

### RN-NEW-09 (directa, precondicion, AC,TS)
- Descripción: La solicitud debe existir en SLCTDES_ESTDIOS; si no, la novedad se rechaza. Es el paso 1 del orquestador PRC_PROCESAR_NOVEDAD.
- Regla: solicitud (SES_NMRO) no existe => codigo 1001
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 4.1 / 5.1 (req:requerimiento.md:L594)
- Nota del clasificador: la solicitud debe existir; 1001 NO_ENCONTRADO

### RN-ASG (directa, precondicion, AC,TS)
- Descripción: Asegurabilidad: si la solicitud ya está asegurada como riesgo vigente (RSGOS_VGNTES) la novedad se bloquea; los cambios deben reportarse a las áreas de seguro de arrendamiento e indemnizaciones. La forma solo advertía; aquí bloquea.
- Regla: existe solicitud en RSGOS_VGNTES => codigo 1027
- Mensaje: La solicitud ya se encuentra asegurada como riesgo; no es posible procesar la novedad. Cualquier cambio debe reportarse a las areas de seguro de arrendamiento e indemnizaciones.
- Tablas: RSGOS_VGNTES
- Origen: REQ 4.2 / 4.3 / 6 (req:requerimiento.md:L618)
- Nota del clasificador: solicitud asegurada como riesgo => 1027 (bloquea; la forma solo advertía)

### RN-INM (directa, precondicion, TS)
- Descripción: Póliza origen inmobiliaria 483: se devuelve notificación (estado ERROR, categoría NOTIFICACION) para que el microservicio notifique a la inmobiliaria; no se escribe nada en SAI. Se evalúa en el paso 1-pol tras la asegurabilidad y antes del resultado previo.
- Regla: póliza origen = 483 => codigo 1022, categoria NOTIFICACION, regla RN-INM
- Mensaje: -
- Tablas: -
- Origen: REQ 4.3 (3) / 12 (req:requerimiento.md:L613)
- Nota del clasificador: TS con póliza origen 483 => 1022 NOTIFICACION

### RN-BRK (directa, precondicion, TS)
- Descripción: Póliza origen de brokers (1993, 1994, 1995): se devuelve notificación (estado ERROR, categoría NOTIFICACION) para que el microservicio notifique al broker; no se escribe nada en SAI.
- Regla: póliza origen IN (1993,1994,1995) => codigo 1023, categoria NOTIFICACION, regla RN-BRK
- Mensaje: -
- Tablas: -
- Origen: REQ 4.3 (3) / 12 (req:requerimiento.md:L614)
- Nota del clasificador: TS con póliza origen de brokers => 1023 NOTIFICACION

### RN-NEW-10 (directa, precondicion, AC,TS)
- Descripción: La solicitud debe tener un resultado de estudio previo (RSLTDO_ESTDIO); si no, se rechaza.
- Regla: solicitud sin resultado de estudio => codigo 1013
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.2 / 4.3 (req:requerimiento.md:L605)
- Nota del clasificador: solicitud sin resultado de estudio previo => 1013

### RN-003 (directa, estado, AC,TS)
- Descripción: La póliza de la solicitud debe estar vigente (V, R o T) para poder modificar la solicitud. Si no, se muestra error y no se procesa la novedad. :ESTADO se carga en POST-QUERY desde PLZAS.POL_ESTADO_PLZA.
- Regla: :ESTADO IN ('V','R','T')
- Mensaje: No puede efectuar ninguna modificación a la solicitud. La póliza no se encuentra vigente
- Tablas: PLZAS
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: póliza actual vigente (V/R/T); al fallar devuelve código 1003 CONFLICTO (ver Q-013, duplicada de esta)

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

### RN-NEW-11 (directa, validacion_campo, AC)
- Descripción: AC no permite cambiar de póliza: si se envía POLIZA_DESTINO distinta de la póliza actual se rechaza.
- Regla: POLIZA_DESTINO <> SES_NMRO_PLZA actual => codigo 1004
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 4.2 (7) (req:requerimiento.md:L415)
- Nota del clasificador: AC no permite cambiar de póliza => 1004

### RN-06 (directa, validacion_campo, AC)
- Descripción: REEMPLAZA R-010 (para AC). En AC el canon es obligatorio y debe ser > 0; no se restaura el valor anterior sino que se rechaza. El canon se recibe completo (sin autocorrección en miles). En TS un canon 0/nulo conserva el vigente.
- Regla: AC y (CANON IS NULL OR CANON <= 0) => codigo 1005
- Mensaje: -
- Tablas: -
- Origen: REQ 4.2 (8) / 5.1 (req:requerimiento.md:L416)
- Nota del clasificador: reemplaza R-010: en AC el canon es obligatorio y > 0 => 1005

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

### RN-20-AC (directa, calculo, AC)
- Descripción: Incremento (canon + cuota) mayor al 20% en AC: la novedad no se ejecuta; se aplaza con resultado definitivo 02-190, se hace COMMIT interno del aplazamiento y se cierra la solicitud (marca 'D'). La forma rechazaba el incremento. El mensaje incluye el porcentaje calculado.
- Regla: incremento (canon+cuota) > 20% => codigo 1020 (estado APLAZADO, categoria CONFLICTO, regla RN-20, resultado 02-190)
- Mensaje: El incremento de canon + administracion supera el 20% (30,43%). La solicitud queda aplazada para reestudio por el area de analisis.
- Tablas: RSLTDO_ESTDIO, RSLTDOS_ARRNDTRIOS
- Origen: REQ 4.2 (9) / 5.1 (req:requerimiento.md:L417)
- Nota del clasificador: AC con incremento > 20% se aplaza con 02-190 => 1020

### RN-NEW-12 (adaptada, estado, AC,TS)
- Descripción: Antes de calcular se inicializan las variables de trabajo de la novedad al consultar la solicitud (POST-QUERY): TIPO := 'DES' (concepto de liquidación por defecto), TMP_VLR_ESTDIOS := 0, TMP_VLOR_DESCTO := 0, TMP_VLR_CNON := ROUND(canon actual), TMP_VLR_CUOTA := ROUND(cuota actual), AUTORIZADO := 'FALSE', TMP_TPO_SLCTUD := GLOBAL.TIPO_SOLICITUD. TMP_VLR_CNON y TMP_VLR_CUOTA son los valores de referencia para restaurar y para comparar.
- Regla: Antes de calcular, inicializar los valores de trabajo: concepto por defecto 'DES', estudio de la novedad = 0, descuento = 0, y tomar como valores de referencia el canon y la cuota vigentes de la solicitud (redondeados). Sin AUTORIZADO ni variables de pantalla.
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: POST-QUERY (SES) (fmt:L1704-L1833)
- Nota del clasificador: nace de POST-QUERY de la pantalla; en la API son los valores iniciales del cálculo

### RN-NEW-13 (directa, precondicion, AC,TS)
- Descripción: CALCULAR_ESTUDIOS solo calcula si el tipo de solicitud actual no es IN, IP, PR ni AJ y la novedad no es GP, IC, MV, GL. Si la novedad no es GP/IC/MV/GL pero la solicitud es IN/IP/PR/AJ, el valor del estudio de la novedad queda en 0 y GLOBAL.VALOR_ESTUDIO := 0.
- Regla: :SES.SES_TPO_SLCTUD NOT IN ('IN','IP','PR','AJ') AND :TMP_TPO_SLCTUD NOT IN ('GP','IC','MV','GL'); ELSE :SES.TMP_VLR_ESTDIOS := 0; :GLOBAL.VALOR_ESTUDIO := 0
- Mensaje: -
- Tablas: -
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: no se calcula estudio si la solicitud es IN/IP/PR/AJ (estudio de la novedad = 0); ver Q-023 duplicada

### RN-038 (directa, calculo, AC,TS)
- Descripción: Base del estudio: si la cuota de administración es al menos 50% del canon, base = cuota + canon; si no, base = canon. Ojo: con canon 0 la división produce ZERO_DIVIDE (el código no lo protege; el canon < 1 se restaura antes en R-010, pero un canon original 0 lo provocaría).
- Regla: IF NVL(:SES.SES_CTA_ADMNSTRCION,0) / NVL(:SES.SES_CNON_ARRNDMNTO,0) >= (50/100) THEN Base := NVL(cuota,0) + NVL(canon,0) ELSE Base := :SES.SES_CNON_ARRNDMNTO
- Mensaje: -
- Tablas: -
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: base del estudio; proteger la división cuando el canon es 0 (TS con canon 0 conserva el vigente)

### RN-39-TAR (directa, calculo, AC,TS)
- Descripción: Tarifas de estudio vigentes en DEV (sucursal 2501, compañía 40) por rango de la base: 1–26 valor fijo 15.000; 200.001–500.000 fijo 31.000; 500.001–700.000 fijo 41.000; 700.001–999.999 fijo 51.200; 1.000.000–12.000.000 porcentaje 5% + IVA; desde 12.000.001 fijo 714.000. Sin tarifa entre 27 y 200.000.
- Regla: base 1-26 => N 15000; 200001-500000 => N 31000; 500001-700000 => N 41000; 700001-999999 => N 51200; 1000000-12000000 => S 5%+IVA; >=12000001 => N 714000; 27-200000 => codigo 1011
- Mensaje: -
- Tablas: VLRES_ESTDIO_INVSA
- Origen: REQ 10.2 (req:requerimiento.md:L1056)
- Nota del clasificador: tarifas de estudio vigentes en DEV; son datos de VLRES_ESTDIO_INVSA, no se codifican en el paquete

### RN-NEW-14 (adaptada, calculo, AC,TS)
- Descripción: Tarifa del estudio: se consulta VLRES_ESTDIO_INVSA por sucursal y compañía donde la base esté en el rango [VEI_RNGO_DSDE, VEI_RNGO_HSTA], obteniendo indicador y valor/porcentaje. Si no hay rango se muestra error pero el cálculo continúa (INDICADOR y VALOR quedan nulos y el estudio resultante será nulo/0).
- Regla: Consultar VLRES_ESTDIO_INVSA por sucursal, compañía y rango de la base. Si no existe rango, rechazar con 1011 (CONFLICTO, RN-39) en lugar de continuar con estudio 0 como hacía la forma. Mensaje sugerido: 'No existe un valor estipulado para el estudio de las solicitudes.'
- Mensaje: No existe un valor estipulado para el estudio de las solicitudes. El valor asignado en la solicitud como valor de estudio será 0.
- Tablas: VLRES_ESTDIO_INVSA
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: la forma continuaba con valor 0; el requerimiento (Q-019) rechaza con 1011; conflicto resuelto a favor del requerimiento

### RN-39-IVA (directa, calculo, AC,TS)
- Descripción: IVA del estudio: tasa IMP_TASA / IMP_CADA del impuesto 'IVA' asociado al concepto de estudio 'PSE' (C_CONCEPTO_ESTUDIO), compañía CIA_INVSA, región '0000' o la sucursal (la regional prevalece). Tablas IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS. Equivale a GenControl('PSE','42') de la forma. Cambiar el IVA = actualizar IMPSTOS, sin cambiar el paquete. Sin IVA configurado se devuelve error interno.
- Regla: no existe IVA configurado en IMPSTOS para concepto 'PSE' => codigo 9999, regla RN-39
- Mensaje: -
- Tablas: IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS
- Origen: REQ 4.2 (10b) / 10.2 (req:requerimiento.md:L419)
- Nota del clasificador: IVA del estudio desde IMPSTOS para el concepto PSE; sin IVA => 9999 RN-39

### RN-039 (directa, calculo, AC,TS)
- Descripción: Valor del estudio: si el indicador es 'S' el valor es porcentaje sobre la base más IVA; si no, es un valor fijo.
- Regla: IF INDICADOR = 'S' THEN Estudio := ROUND(Base * (VALOR/100), 0) + ROUND((Base * (VALOR/100)) * IVA, 0) ELSE Estudio := VALOR
- Mensaje: -
- Tablas: VLRES_ESTDIO_INVSA
- Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
- Nota del clasificador: fórmula del estudio total por indicador S/N (Q-021 duplicada)

### RN-40 (directa, calculo, AC,TS)
- Descripción: Estudio de la novedad (VALOR_ESTUDIO) = estudio total con el canon nuevo menos SES_VLR_ESTDIO ya acumulado. Diferencias entre 1 y 10 se tratan como 0; mayor a 10 es el estudio de la novedad; menor o igual a 0 es 0. Si el canon baja o se mantiene en el mismo rango de valor fijo, el estudio de la novedad es 0.
- Regla: diferencia = estudio_total - SES_VLR_ESTDIO; diferencia BETWEEN 1 AND 10 => 0; diferencia > 10 => diferencia; diferencia <= 0 => 0
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: REQ 10.3 (req:requerimiento.md:L1072)
- Nota del clasificador: estudio de la novedad = diferencia contra el acumulado; 1..10 => 0; <= 0 => 0 (reemplaza R-021 y R-022)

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

### RN-041-VPM (directa, calculo, AC,TS)
- Descripción: SUMATOTAL, concepto VPM (menor valor pagado): liquidación = estudio de la novedad menos descuento.
- Regla: :TIPO = 'VPM' -> :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO,0)
- Mensaje: -
- Tablas: -
- Origen: SUMATOTAL (fmt:L9797-L9834)
- Nota del clasificador: liquidación con concepto VPM: estudio - valor (sección 10.4)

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

### RN-41 (directa, validacion_campo, AC,TS)
- Descripción: REEMPLAZA R-025. La liquidación negativa se rechaza (solo alcanzable con el interruptor en 'N', p.ej. descuento DES mayor al estudio). La forma acepta el valor, no genera recibo, acumula el descuento completo y deja saldo negativo a favor con SES_DEUDA='N'; la sección 13.2 deja pendiente definir cuál comportamiento aplica.
- Regla: liquidación (estudio - descuento) < 0 => codigo 1009, categoria VALIDACION (HTTP 422)
- Mensaje: -
- Tablas: -
- Origen: REQ 4.2 (11) / 13.2 (req:requerimiento.md:L601)
- Nota del clasificador: reemplaza R-025: liquidación negativa => 1009; pendiente de definir si se acepta como saldo a favor (Q-055)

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

### RN-NEW-21 (directa, validacion_campo, TS)
- Descripción: Dirección del inmueble (solo TS, si llega DIRECCION): se valida/estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estándar NULL => formato inválido) y se valida que la ciudad exista por CODIGO_CODAZZI en DIVISION_POLITICAS (DIVPOL_CODIGO). En AC la dirección, DIVPOL_CODIGO y TELEFONO no se procesan.
- Regla: estándar de dirección NULL => codigo 1014; DIVPOL_CODIGO sin ciudad en DIVISION_POLITICAS => codigo 1015
- Mensaje: Dirección Urbana No Cumple Estandarización
- Tablas: DIVISION_POLITICAS, DIRECCIONES
- Origen: REQ 4.3 (13) / 8.2 (req:requerimiento.md:L441)
- Nota del clasificador: dirección del inmueble en TS: formato inválido => 1014, ciudad inexistente => 1015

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

### RN-20-LMI (directa, calculo, TS)
- Descripción: Aplazamiento combinado en TS: incremento > 20% y límite de indemnización > 0 a la vez; no se ejecuta el traslado y se graba 02-190 + 02-191 más los permitidos conservados.
- Regla: TS y incremento > 20% AND LMI > 0 => codigo 1025 (APLAZADO, CONFLICTO, RN-20-LMI) con resultado 02 + 190 + 191 + permitidos
- Mensaje: -
- Tablas: RSLTDO_ESTDIO
- Origen: REQ 4.3 (14c) (req:requerimiento.md:L444)
- Nota del clasificador: TS con 20% y LMI a la vez => 1025

### RN-NEW-22 (directa, estado, TS)
- Descripción: Prevalencia de validaciones en TS (orden de decisión fijo): 1) cualquier rechazo (1007, 1008, 1011, 1014, 1017, 1018, 1019...) termina sin ejecutar nada aunque el indicador sea 'S'; 2) si no hay rechazo pero se supera 20% y/o hay LMI, no se ejecuta y se aplaza con 1020/1021/1025 (conservan los permitidos pero no el resultado 01 ni se convierten en 1031); 3) solo si pasó todo, se decide entre 1031 e 1024.
- Regla: rechazo => termina; ELSIF 20% o LMI => 1020/1021/1025; ELSE indicador 'S' u origen 999 => 1031 ELSE 1024
- Mensaje: -
- Tablas: -
- Origen: REQ 4.5.3 (req:requerimiento.md:L544)
- Nota del clasificador: prevalencia de validaciones en TS: rechazo, luego aplazamientos, luego 1031/1024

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

### RN-NEW-23 (directa, auditoria, AC,TS)
- Descripción: Auditoría de la actualización de la solicitud: SES_USRIO := usuario del parámetro (P_CODIGO_USUARIO) y SES_FCHA_ACTLZCION := SYSDATE.
- Regla: :SES.SES_USRIO := :PARAMETER.P_CODIGO_USUARIO; :SES.SES_FCHA_ACTLZCION := SYSDATE
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: auditoría: SES_USRIO con el usuario de la novedad y SES_FCHA_ACTLZCION := SYSDATE

### RN-005 (directa, persistencia, AC,TS)
- Descripción: Al actualizar la solicitud, el tipo de solicitud SES_TPO_SLCTUD toma el valor de la novedad, salvo que la solicitud actual sea PR, IN, IP o AJ, o la novedad sea IC, MV, GL, GP, CTI o CDT. Con AC y TS la solicitud pasa a tipo AC o TS.
- Regla: :SES.SES_TPO_SLCTUD NOT IN ('PR','IN','IP','AJ') AND :TMP_TPO_SLCTUD NOT IN ('IC','MV','GL','GP','CTI','CDT') -> :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: SES_TPO_SLCTUD toma el tipo de la novedad salvo PR, IN, IP, AJ (sección 10.5)

### RN-NEW-24 (directa, persistencia, AC,TS)
- Descripción: El valor acumulado del estudio de la solicitud aumenta con el estudio de la novedad: SES_VLR_ESTDIO := SES_VLR_ESTDIO + TMP_VLR_ESTDIOS.
- Regla: :SES_VLR_ESTDIO := :SES_VLR_ESTDIO + :SES.TMP_VLR_ESTDIOS
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: SES_VLR_ESTDIO := SES_VLR_ESTDIO + estudio de la novedad

### RN-NEW-25 (directa, persistencia, AC,TS)
- Descripción: Si el concepto es DES, el descuento acumulado de la solicitud aumenta con el descuento de la novedad: SES_VLOR_DESCTO := NVL(SES_VLOR_DESCTO,0) + NVL(TMP_VLOR_DESCTO,0).
- Regla: :TIPO = 'DES' -> :SES.SES_VLOR_DESCTO := NVL(:SES.SES_VLOR_DESCTO,0) + NVL(:TMP_VLOR_DESCTO,0)
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: SES_VLOR_DESCTO acumula el descuento solo si el concepto es DES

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

### RN-045 (directa, estado, AC,TS)
- Descripción: Marca de deuda: si estudio acumulado - descuento acumulado - pago pagado = 0, SES_DEUDA := 'N' (sin deuda). Esta asignación sobrescribe el historial de R-040.
- Regla: :SES_VLR_ESTDIO - :SES.SES_VLOR_DESCTO - :SES.SES_PGO_PGDO = 0 -> :SES_DEUDA := 'N'
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: PRE-UPDATE (SES) (fmt:L1493-L1540)
- Nota del clasificador: marca de deuda 'N' si estudio - descuento - pagado = 0 (también la recalcula el trigger ACTUALIZA_PGO)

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

### RN-NEW-30 (directa, persistencia, AC,TS)
- Descripción: Commit implícito del bloque SES (tabla base SLCTDES_ESTDIOS, permisos QRY/UPD): al guardar se actualizan solos los campos editables del bloque. AC: SES_CNON_ARRNDMNTO (canon, tras R-009/R-010) y SES_CTA_ADMNSTRCION (cuota, tras R-013/R-014). TS: los mismos dos más SES_NMRO_PLZA (póliza destino del traslado). Además se persisten las columnas que asigna el código: SES_CDGO_ANLSTA (R-011), SES_TPO_SLCTUD (R-038), SES_VLOR_FCTRA (R-039), SES_DEUDA (R-040/R-044), SES_USRIO y SES_FCHA_ACTLZCION (R-041), SES_VLR_ESTDIO (R-042), SES_VLOR_DESCTO (R-043), SES_UAR (R-045) y SES_USRIO_DESC (R-028). Los campos temporales TMP_ y LIQ_ no se persisten. El descuento (TMP_VLOR_DESCTO) no es columna: solo alimenta SES_VLOR_DESCTO.
- Regla: UPDATE SLCTDES_ESTDIOS SET SES_CNON_ARRNDMNTO = :SES.SES_CNON_ARRNDMNTO [AC, TS], SES_CTA_ADMNSTRCION = :SES.SES_CTA_ADMNSTRCION [AC, TS], SES_NMRO_PLZA = :SES.SES_NMRO_PLZA [solo TS] WHERE SES_NMRO = :SES.SES_NMRO
- Mensaje: -
- Tablas: SLCTDES_ESTDIOS
- Origen: Commit implicito del bloque SES (doc:L796-L798)
- Nota del clasificador: UPDATE de SLCTDES_ESTDIOS con canon, cuota y, en TS, la póliza destino, más las columnas calculadas

### RN-NEW-31 (directa, persistencia, TS)
- Descripción: Dirección del inmueble en TS: si se envió dirección válida (y DIVPOL_CODIGO), se estandariza y se persiste en DIRECCIONES (con TELEFONO opcional) dentro de la transacción única; el trigger de DIRECCIONES graba el historial.
- Regla: TS ejecutado AND DIRECCION válida => INSERT/UPDATE DIRECCIONES (dirección estandarizada, DIVPOL_CODIGO, TELEFONO)
- Mensaje: -
- Tablas: DIRECCIONES
- Origen: REQ 3.1 / 3.3.2 (req:requerimiento.md:L145)
- Nota del clasificador: TS: persistir la dirección estandarizada y el teléfono en DIRECCIONES dentro de la transacción única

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

### RN-NEW-34 (adaptada, validacion_campo, AC,TS)
- Descripción: Si algún arrendatario del bloque ARR no tiene tipo de arrendatario (ARR_TPO_ARRNDTRIO nulo), se aborta la generación del resultado provisional y GLOBAL.TERMINA_BIEN := 'N'.
- Regla: Si la solicitud no tiene arrendatarios vigentes, o alguno no tiene tipo de arrendatario, no se genera el resultado: rechazar con 1010 (CONFLICTO) y ROLLBACK. Mensaje sugerido: 'La solicitud no tiene arrendatarios vigentes para generar el resultado.'
- Mensaje: -
- Tablas: RSLTDOS_ARRNDTRIOS
- Origen: DAR_RESULTADO_PROVISIONAL (fmt:L7412-L7448)
- Nota del clasificador: la forma abortaba con una bandera de pantalla; equivalente: código 1010

### RN-NEW-35 (adaptada, integracion, AC,TS)
- Descripción: Errores en el insert del resultado provisional: una excepción muestra el SQLERRM seguido de 'ERROR INSERTANDO'; si el insert no afecta registros (SQL%NOTFOUND) se muestra el mensaje y se sale de la forma sin commit. Al terminar con TERMINA_BIEN = 'S' se informa que la solicitud fue enviada a reestudio.
- Regla: Si falla el insert del resultado o no afecta registros, ROLLBACK y devolver 9999 (INTERNO) con mensaje saneado, sin exponer SQLERRM. El mensaje de envío a reestudio es de pantalla y no aplica.
- Mensaje: La Solicitud no se Asigno para Reestudio, Intente de Nuevo
- Tablas: RSLTDOS_ARRNDTRIOS
- Origen: DAR_RESULTADO_PROVISIONAL (fmt:L7412-L7448)
- Nota del clasificador: manejo de errores de la forma convertido al esquema de códigos de la API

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

### RN-NEW-40 (directa, calculo, AC,TS)
- Descripción: POST-QUERY obtiene el número de recibo/liquidación (Numero_recibo) con NUMERACIONR.TRAE_SECUENCIA('Recibo Caja') si aún no existe, previo borrado de RCBOS_CJA_NRCION del usuario y sucursal. Ese número se usa luego en ABR_INSERTA_RCBO. Si falla: mensaje informativo.
- Regla: NVL(:Numero_recibo,0) <= 0 -> DELETE RCBOS_CJA_NRCION WHERE RCN_SUC_CDGO = P_CODIGO_SUCURSAL AND RCN_USRIO = user; NUMERACIONR.TRAE_SECUENCIA(P_CODIGO_COMPAÑIA, P_CODIGO_SUCURSAL, 'Recibo Caja', GLOBAL.SEQ_INVESA, Numero); :Numero_recibo := Numero
- Mensaje: ERROR TOMANDO NUMERACION ASEGURADORA. <SQLERRM>
- Tablas: RCBOS_CJA_NRCION
- Origen: POST-QUERY (SES) (fmt:L1704-L1833)
- Nota del clasificador: numeración del recibo con NUMERACIONR.TRAE_SECUENCIA; solo cuando hay cobro (liquidación >= 1); falla => 3001 (Q-051)

### RN-NEW-41 (directa, integracion, AC,TS)
- Descripción: Recibo de caja inconsistente (sin detalle/conceptos) o fallo de numeración o secuencia: error interno, solo cuando hay cobro. Participan PK_INTER_TESO_SAI_INT (NUEVO_DOCU, TOTAL_CONCEPTO, DET_CONCEPTO, CERRAR_LIQUIDACION).
- Regla: recibo generado sin detalle/conceptos, o sin secuencia en CG_REF_CODES, o TRAE_SECUENCIA falla => codigo 3001, categoria INTERNO, ROLLBACK
- Mensaje: -
- Tablas: CG_REF_CODES, RCBOS_CJA
- Origen: REQ 5.1 / 13.3 (req:requerimiento.md:L624)
- Nota del clasificador: recibo inconsistente o fallo de numeración => 3001 con ROLLBACK, solo con cobro

### RN-01 (directa, integracion, AC,TS)
- Descripción: REEMPLAZA R-001. La conexión con Tronador (PRC_VALIDAR_CONEXION_TRONADOR / VALIDA_CONTRON vía DB Link) se valida solo cuando hay cobro (liquidación > 0), dentro de PRC_GENERAR_RECIBO, no al inicio. ORA-03114 se mapea a 2001; la transacción hace ROLLBACK. Con el interruptor en 'S' no se invoca Tronador.
- Regla: liquidación >= 1 AND conexión Tronador caída (ORA-03114 / VALIDA_CONTRON falla) => codigo 2001, categoria DEPENDENCIA (HTTP 503), ROLLBACK
- Mensaje: -
- Tablas: VALIDA_CONTRON
- Origen: REQ 8.1 / 5.1 (req:requerimiento.md:L623)
- Nota del clasificador: reemplaza R-001: Tronador se valida solo con cobro (liquidación > 0) => 2001

### RN-NEW-42 (directa, calculo, AC,TS)
- Descripción: ABR_INSERTA_RCBO: para AC y TS el recibo es de estudio de solicitud: texto 'Pago estudio de solicitud No. <SES_NMRO>' y código de cobro '70' (MV=73, IC=74, GP=72 no aplican). Referencia = SES_NMRO (rpad 10) || SES_FCHA_INGRSO (DD/MM/YYYY) || SES_NMRO_PLZA. IVA actual con PKG_OPERACION.FUN_VALOR_IVA.
- Regla: ELSE vTexto := 'Pago estudio de solicitud No. ' || to_char(:SES_NMRO); vcobro := '70'; Referencia := rpad(to_char(:SES_NMRO),10,' ') || to_char(:SES_FCHA_INGRSO,'DD/MM/YYYY') || to_char(:SES_NMRO_PLZA); V_IVA := PKG_OPERACION.FUN_VALOR_IVA
- Mensaje: -
- Tablas: -
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: texto, código de cobro 70 y referencia del recibo de estudio (solo con cobro)

### RN-NEW-43 (directa, precondicion, AC,TS)
- Descripción: ABR_INSERTA_RCBO no crea recibo si el valor de la liquidación es menor a 1: retorna silenciosamente sin mensaje.
- Regla: Valor := :valor_liquidacion; IF NVL(Valor,0) < 1 THEN RETURN
- Mensaje: -
- Tablas: -
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: no se crea recibo si la liquidación es menor a 1

### RN-NEW-44 (directa, persistencia, AC,TS)
- Descripción: Inserta el encabezado del recibo en RCBOS_CJA con número = Numero_recibo, compañía '42', tipo 'R', oficina, identificación del parámetro (NMR_IDENTIFICACION/TPO_IDENTIFICACION), estado 'T' (tramitado), fecha SYSDATE, valor = VALOR_LIQUIDACION, usuario, texto, sucursal, compañía de tesorería '42' y división política. División: DIR.DI_DIVPOL_CODIGO; si es nula, la dirección de la solicitud tipo 'R'; si no, tipo 'E'. Guarda GLOBAL.RECIBO := Numero. Error: 'Error al insertar recibo <<rcbos_cja>>. <SQLERRM>'.
- Regla: INSERT INTO RCBOS_CJA (RCC_NMRO_RCBO, RCC_CIA_CDGO, RCC_TPO_RCBO, RCC_OFI_CDGO, RCC_NMRO_IDNTFCCION, RCC_TPO_IDNTFCCION, RCC_ESTDO_RCBO, RCC_FCHA_RCBO, RCC_VLOR_RCBO, RCC_USRIO, RCC_FCHA_MDFCCION, RCC_TXTO, RCC_SUC_CDGO, RCC_CIA_CDGO_TES, RCC_DIV_CDGO) VALUES (Numero,'42','R',Oficina,:PARAMETER.NMR_IDENTIFICACION,:PARAMETER.TPO_IDENTIFICACION,'T',Fecha,Valor,:PARAMETER.P_CODIGO_USUARIO,sysdate,vTexto,:PARAMETER.P_CODIGO_SUCURSAL,'42',V_DIVISION_POL)
- Mensaje: Error al insertar recibo <<rcbos_cja>>. <SQLERRM>
- Tablas: RCBOS_CJA, DIRECCIONES
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: insert del encabezado del recibo en RCBOS_CJA (solo con cobro)

### RN-NEW-45 (directa, integracion, AC,TS)
- Descripción: Crea el documento de liquidación en Tronador con pk_inter_teso_sai_int.nuevo_docu(Numero, P_CIA_TRO42, 'E', NMR_IDENTIFICACION, TPO_IDENTIFICACION, actividad (NVL(PARAMETER.ACTIVIDAD,1)), VALOR_LIQUIDACION, P_CON_TESO, P_AGCIA_TRON42, descripción, texto, SES_NMRO_PLZA, lower(user)). La descripción es 'Solicitud : <n>' + dirección del inmueble + 'ADMINISTRADO POR : ' + DSP_PLZA, truncada a 200 caracteres. Si falla, Mensaje := SQLERRM y se aborta.
- Regla: pk_inter_teso_sai_int.nuevo_docu(TO_CHAR(Numero), :PARAMETER.P_CIA_TRO42, 'E', :PARAMETER.NMR_IDENTIFICACION, :PARAMETER.TPO_IDENTIFICACION, vTpoActvidad, :VALOR_LIQUIDACION, ConcepT, vAgencia, vDescripcion, vTexto, TO_CHAR(:SES_NMRO_PLZA), Lower(user)); vDescripcion := SUBSTR(vDescripcion,1,200)
- Mensaje: -
- Tablas: -
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: creación del documento de liquidación en Tronador (nuevo_docu)

### RN-NEW-46 (directa, persistencia, AC,TS)
- Descripción: Inserta el detalle del recibo en DTLLES_RCBOS_CJA (referencia, número, compañía '42', tipo 'R', origen 'R', tipo referencia '01', código de cobro vCobro ('70'), valor pagado = VALOR_LIQUIDACION, usuario, SYSDATE). Error: 'Error al insertar <<DTLLE_RCBOS_CJA>> .<SQLERRM>'.
- Regla: INSERT INTO DTLLES_RCBOS_CJA VALUES (Referencia, Numero, '42', 'R', 'R', '01', vCobro, Valor, :PARAMETER.P_CODIGO_USUARIO, sysdate)
- Mensaje: Error al insertar <<DTLLE_RCBOS_CJA>> .<SQLERRM>
- Tablas: DTLLES_RCBOS_CJA
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: insert del detalle del recibo en DTLLES_RCBOS_CJA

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

### RN-NEW-49 (directa, persistencia, AC,TS)
- Descripción: Relaciona el recibo en RLCION_RCBOS_CJA (compañía '40', número, 0, fecha, 0, VALOR_LIQUIDACION, 0, factura 0, usuario, SYSDATE, 'P', identificación y tipo de identificación del parámetro) y cierra la liquidación en Tronador con pk_inter_teso_sai_int.cerrar_liquidacion(Numero, P_CIA_TRO42, 'E', fecha 'YYYYMMDD HH24:MI:SS'). Errores: 'Error al insertar <<RLCION_RCBOS_CJA>> .<SQLERRM>' y 'Error al llamar procedimiento cerrar_liquidacion.<SQLERRM>'.
- Regla: INSERT INTO RLCION_RCBOS_CJA VALUES ('40',Numero,0,Fecha,0,:VALOR_LIQUIDACION,0,Factura,:PARAMETER.P_CODIGO_USUARIO,sysdate,'P',:PARAMETER.NMR_IDENTIFICACION,:PARAMETER.TPO_IDENTIFICACION); pk_inter_teso_sai_int.cerrar_liquidacion(Numero, :PARAMETER.P_CIA_TRO42, 'E', TO_CHAR(Fecha,'YYYYMMDD HH24:MI:SS'))
- Mensaje: Error al insertar <<RLCION_RCBOS_CJA>> .<SQLERRM>
- Tablas: RLCION_RCBOS_CJA
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: relación del recibo en RLCION_RCBOS_CJA y cierre de la liquidación en Tronador

### RN-NEW-50 (adaptada, auditoria, AC,TS)
- Descripción: Al terminar el recibo se informa 'Se Creo la Liquidacion No. <Numero>' (mensaje informativo y Message). Luego se vuelve a consultar PLZAS para saber si la póliza (en TS la nueva, Mantis 76080) es de factura mensual y se refresca :POLIZA_MENSUAL (si no existe, conserva el valor previo).
- Regla: Al terminar el recibo se devuelve el número en NUMERO_LIQUIDACION y NUMERO_RECIBO (mismo valor); el mensaje informativo de pantalla no aplica. Se vuelve a consultar PLZAS para saber si la póliza efectiva (destino en TS) es de factura mensual.
- Mensaje: Se Creo la Liquidacion No. <Numero>
- Tablas: PLZAS
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: el mensaje 'Se creó la liquidación' pasa a ser un campo de salida

### RN-044 (directa, persistencia, AC,TS)
- Descripción: Nota crédito por mayor valor pagado: si el concepto es MPV y el descuento > 0 y el descuento >= parámetro de facturación (PRMTRS_FCTRCN con COD_CIA=7 y CODIGO=1, DAT_NUM; 0 si falla la consulta), se inserta en NOTAS_CREDITO_CREAR (SECUENCIA SEQ_NC_IND.NEXTVAL, solicitud, liquidación, valor estudio SES_VLR_ESTDIO, mayor valor pagado TMP_VLOR_DESCTO, fecha radicación SES_FCHA_INGRSO, usuario, SYSDATE, estado 'P', sucursal). Error: 'Error al insertar en NOTAS_CREDITO_CREAR <SQLERRM>'. TIPO es 'DES' por defecto, así que solo aplica si el usuario cambia el concepto a MPV.
- Regla: :TIPO = 'MPV' AND :TMP_VLOR_DESCTO > 0 AND :TMP_VLOR_DESCTO >= V_VALOR_PAR (SELECT DAT_NUM FROM PRMTRS_FCTRCN WHERE COD_CIA = 7 AND CODIGO = 1) -> INSERT INTO NOTAS_CREDITO_CREAR (SECUENCIA,SOLICITUD,LIQUIDACION,VALOR_ESTUDIO,MAYOR_VALOR_PAGADO,FECHA_RADICACION,USUARIO_CREACION,FECHA_CREACION,ESTADO,FACTURA_DIAN,FACTURA_SAI,SUCURSAL,NOTA_CREDITO_CREADA,FECHA_CREACION_NOTA)
- Mensaje: Error al insertar en NOTAS_CREDITO_CREAR <SQLERRM>
- Tablas: NOTAS_CREDITO_CREAR, PRMTRS_FCTRCN
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: nota crédito por concepto MPV con descuento >= parámetro; solo con cobro

### RN-NEW-51 (directa, persistencia, AC,TS)
- Descripción: Factura mensual con recibo: si la póliza es de factura mensual (POLIZA_MENSUAL = 'S') se inserta en FCTRCION_SLCTDES (solicitud, póliza, número recibo, 0, NULL, valor = base + IVA, NULL, 'N', 0, NULL, 0, base, IVA, usuario, SYSDATE) y en RELACION_FACTURAS_RCBOS (secuencia SEQ_REL_FCTRAS_RCBOS, factura 0, compañía '42', sucursal, recibo, póliza, SYSDATE, valor base+IVA, usuario, SYSDATE). Errores: 'Error al insertar en FCTRAS_SLCTDES <SQLERRM>' y 'Error al insertar en RELACION_FACTURAS_RCBOS <SQLERRM>'.
- Regla: :POLIZA_MENSUAL = 'S' -> INSERT INTO FCTRCION_SLCTDES VALUES (:SES_NMRO,:SES_NMRO_PLZA,Numero,0,NULL,NVL(V_VALOR_E,0)+NVL(v_VALOR_IVA,0),null,'N',0,NULL,0,NVL(V_VALOR_E,0),NVL(v_VALOR_IVA,0),:PARAMETER.P_CODIGO_USUARIO,sysdate); INSERT INTO RELACION_FACTURAS_RCBOS (RFR_SECUENCIA, RFR_NRO_FACTURA, RFR_CODIGO_CIA, RFR_SUCURSAL, RFR_NRO_RECIBO, RFR_NRO_POLIZA, RFR_FECHA_COBRO, RFR_VALOR_FACTURA, RFR_USUARIO, RFR_FCHA_MODIFICACION)
- Mensaje: Error al insertar en FCTRAS_SLCTDES <SQLERRM>
- Tablas: FCTRCION_SLCTDES, RELACION_FACTURAS_RCBOS
- Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
- Nota del clasificador: factura mensual con recibo (Q-053 duplicada)

### RN-NEW-52 (directa, persistencia, AC,TS)
- Descripción: Liquidación en cero: cuando VALOR_LIQUIDACION no es > 0, no hay recibo, pero si la póliza es de factura mensual (se vuelve a consultar PLZAS para refrescar POLIZA_MENSUAL) se insertan registros en cero para el cierre mensual (SPPC 28/11/2020): FCTRCION_SLCTDES (solicitud, póliza, 0, 0, NULL, 0, null, 'S', 0, null, 0, 0, 0, usuario, SYSDATE) y RELACION_FACTURAS_RCBOS (factura 0, compañía '42', sucursal, recibo 0, póliza, SYSDATE, valor 0) seguido de COMMIT_FORM. Errores: 'Error al insertar en FCTRAS_SLCTDES <SQLERRM>' / 'Error al insertar en RELACION_FACTURAS_RCBOS <SQLERRM>' (se asigna a la variable Mensaje y se retorna).
- Regla: NOT (:VALOR_LIQUIDACION > 0) AND :POLIZA_MENSUAL = 'S' -> INSERT INTO FCTRCION_SLCTDES VALUES (:SES_NMRO,:SES_NMRO_PLZA,0,0,NULL,0,null,'S',0,null,0,0,0,:PARAMETER.P_CODIGO_USUARIO,sysdate); INSERT INTO RELACION_FACTURAS_RCBOS (...) VALUES (SEQ_REL_FCTRAS_RCBOS.NEXTVAL,0,'42',:PARAMETER.P_CODIGO_SUCURSAL,0,:SES_NMRO_PLZA,SYSDATE,0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE); COMMIT_FORM
- Mensaje: Error al insertar en FCTRAS_SLCTDES <SQLERRM>
- Tablas: FCTRCION_SLCTDES, RELACION_FACTURAS_RCBOS, PLZAS
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: factura mensual con liquidación en cero: registros en 0 para el cierre mensual (caso habitual con interruptor 'S')

### RN-NEW-53 (adaptada, estado, AC,TS)
- Descripción: Verificación de la factura mensual tras generar el recibo (Mantis 58553 traslado de pólizas / 76080): se consulta de nuevo la póliza y si POLIZA_MENSUAL = 'S' y POLIZA_MENSUAL_TS = 'S' y hay Numero_recibo, se cuenta el recibo en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si existen en ambas se hace COMMIT_FORM, si no se muestra error. POLIZA_MENSUAL_TS solo se carga al validar SES_NMRO_PLZA (TS); en AC es nulo y esta verificación no se ejecuta.
- Regla: Cuando la póliza efectiva es de factura mensual y hay recibo, verificar que existan los registros en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si falta alguno, ROLLBACK y devolver 9999 (INTERNO). Aplica en AC y en TS sin depender de variables de pantalla.
- Mensaje: Error en la Radiciación. No insertó la solicitud en Factura mensual
- Tablas: FCTRCION_SLCTDES, RELACION_FACTURAS_RCBOS, PLZAS
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: la forma solo lo verificaba en TS con variables de pantalla; el requerimiento lo aplica a la póliza efectiva

### RN-NEW-54 (adaptada, auditoria, AC,TS)
- Descripción: Verificación posterior del recibo generado (DAP 10/09/2013, Mantis interno 18025): si GLOBAL.RECIBO <> '0' se verifica que el recibo exista en RCBOS_CJA; si no existe se muestra el error y se sale de la forma con rollback total. Se busca el detalle en DTLLES_RCBOS_CJA y los conceptos en CNCPTOS_DTLLE_RCBOS con MAX(); si hay excepción se anula el recibo (RCC_ESTDO_RCBO := 'V') y COMMIT. Nota: MAX() sobre cero filas no genera excepción (devuelve NULL), por lo que en la práctica la anulación del detalle y de los conceptos no se dispara. Al final GLOBAL.RECIBO := '0'.
- Regla: Tras generar el recibo, verificar que exista en RCBOS_CJA y que tenga detalle en DTLLES_RCBOS_CJA y conceptos en CNCPTOS_DTLLE_RCBOS; si falta alguno, ROLLBACK y devolver 3001 (INTERNO). La verificación debe comprobar filas reales, no solo MAX().
- Mensaje: Error: no quedo grabada la liquidación.<SQLERRM>
- Tablas: RCBOS_CJA, DTLLES_RCBOS_CJA, CNCPTOS_DTLLE_RCBOS
- Origen: KEY-COMMIT (fmt:L361-L829)
- Nota del clasificador: la forma anulaba el recibo con un MAX() que nunca falla; en la API se rechaza con 3001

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

### RN-NEW-62 (adaptada, auditoria, AC,TS)
- Descripción: Auditoría y triggers de BD: el paquete no los duplica. ACTUALIZA_PGO recalcula SES_DEUDA con el saldo (SES_VLR_ESTDIO - SES_VLOR_DESCTO - SES_PGO_PGDO: 0 o negativo 'N', positivo 'S') y registra deltas de canon, estudio, descuento y SES_USRIO_DESC en AUDTRIAS_SLCTDES; TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI sincroniza a Análisis Web; un trigger de DIRECCIONES graba el historial. Con el saldo en 0 la fila de auditoría sale con novedad 'N' (igual que la forma).
- Regla: El paquete NO inserta en AUDTRIAS_SLCTDES, no recalcula SES_DEUDA por su cuenta ni sincroniza a Análisis Web: esos efectos los producen los triggers de BD (ACTUALIZA_PGO, TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de DIRECCIONES) al ejecutar el UPDATE. Debe verificarse que existan y estén habilitados.
- Mensaje: -
- Tablas: AUDTRIAS_SLCTDES, SLCTDES_ESTDIOS, DIRECCIONES
- Origen: REQ 1 / 8.4 / 10.5 (req:requerimiento.md:L928)
- Nota del clasificador: efecto de negocio que delega en triggers existentes; la API solo debe no duplicarlo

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

### RN-NEW-65 (directa, integracion, AC,TS)
- Descripción: API pública PRC_AMPLIACION_CANON(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): fachada AC; fuerza TIPO_NOVEDAD='AC'. Comparte el blindaje transaccional (ROLLBACK + 9999).
- Regla: PRC_AMPLIACION_CANON => P_ENTRADA.TIPO_NOVEDAD := 'AC'; retorna T_RESULTADO
- Mensaje: -
- Tablas: -
- Origen: REQ 2 (req:requerimiento.md:L64)
- Nota del clasificador: API pública PRC_AMPLIACION_CANON

### RN-NEW-66 (directa, integracion, TS)
- Descripción: API pública PRC_TRASLADO(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): fachada TS; fuerza TIPO_NOVEDAD='TS'. Comparte el blindaje transaccional (ROLLBACK + 9999).
- Regla: PRC_TRASLADO => P_ENTRADA.TIPO_NOVEDAD := 'TS'; retorna T_RESULTADO
- Mensaje: -
- Tablas: -
- Origen: REQ 2 (req:requerimiento.md:L65)
- Nota del clasificador: API pública PRC_TRASLADO

### RN-NEW-67 (directa, integracion, AC,TS)
- Descripción: API pública PRC_EJECUTAR_NOVEDAD: variante para API REST que enruta a AC o TS según P_ENTRADA.TIPO_NOVEDAD y entrega el resultado en parámetros escalares OUT en este orden: P_CODIGO PLS_INTEGER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA, P_NUMERO_LIQUIDACION, P_NUMERO_RECIBO, P_VALOR_LIQUIDACION, P_VALOR_ESTUDIO, P_VALOR_DESCUENTO, P_TIPO_CONCEPTO. Recomendada para el consumo REST. Recibe el record T_ENTRADA, por lo que un consumidor solo con tipos SQL escalares necesita una fachada que arme el record.
- Regla: PRC_EJECUTAR_NOVEDAD(P_ENTRADA IN T_ENTRADA, P_CODIGO OUT PLS_INTEGER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA OUT VARCHAR2, P_NUMERO_LIQUIDACION, P_NUMERO_RECIBO, P_VALOR_LIQUIDACION, P_VALOR_ESTUDIO, P_VALOR_DESCUENTO OUT NUMBER, P_TIPO_CONCEPTO OUT VARCHAR2)
- Mensaje: -
- Tablas: -
- Origen: REQ 2 (req:requerimiento.md:L66)
- Nota del clasificador: API pública PRC_EJECUTAR_NOVEDAD con parámetros escalares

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

### RN-NEW-70 (directa, integracion, AC,TS)
- Descripción: Contrato JSON de salida de las novedades: parámetros del paquete mapeados a codigo, estado, categoria, mensaje, regla y el objeto liquidacion (valorEstudio, valorDescuento, tipoConcepto, valorLiquidacion, numeroLiquidacion, numeroRecibo), más correlacionId. El microservicio arma el JSON y traduce mismoGrupoEmpresarial (booleano) a 'S'/'N' porque BOOLEAN de PL/SQL no se enlaza por JDBC antes de Oracle 23c.
- Regla: P_CODIGO->codigo; P_ESTADO->estado; P_CATEGORIA->categoria; P_MENSAJE->mensaje; P_REGLA->regla; P_VALOR_ESTUDIO->liquidacion.valorEstudio; P_VALOR_DESCUENTO->liquidacion.valorDescuento; P_TIPO_CONCEPTO->liquidacion.tipoConcepto; P_VALOR_LIQUIDACION->liquidacion.valorLiquidacion; P_NUMERO_LIQUIDACION->liquidacion.numeroLiquidacion; P_NUMERO_RECIBO->liquidacion.numeroRecibo
- Mensaje: -
- Tablas: -
- Origen: REQ 12 (req:requerimiento.md:L1245)
- Nota del clasificador: contrato JSON de salida; la traducción del booleano a S/N la hace el microservicio

### RN-NEW-71 (directa, integracion, AC,TS)
- Descripción: API pública PRC_CONSULTAR_INMOBILIARIA(P_POLIZA IN NUMBER, P_CODIGO OUT NUMBER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_INMOBILIARIA OUT VARCHAR2): consulta independiente de solo lectura para obtener el nombre de la inmobiliaria de una póliza colectiva. No usa el orquestador, no escribe en BD ni hace COMMIT/ROLLBACK y nunca propaga excepciones. Usa solo tipos SQL y se puede invocar directamente.
- Regla: PRC_CONSULTAR_INMOBILIARIA(P_POLIZA) => P_CODIGO, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_INMOBILIARIA; sin escritura en BD
- Mensaje: -
- Tablas: PLZAS, V_JURIDICOS
- Origen: REQ 2 / 11 (req:requerimiento.md:L67)
- Nota del clasificador: API pública PRC_CONSULTAR_INMOBILIARIA, solo lectura

### RN-NEW-72 (directa, validacion_campo, AC,TS)
- Descripción: Consulta de inmobiliaria, entrada: el número de póliza debe ser no nulo y mayor a cero.
- Regla: P_POLIZA IS NULL OR P_POLIZA <= 0 => codigo 1012, estado ERROR, categoria VALIDACION (HTTP 400)
- Mensaje: El numero de poliza es obligatorio y debe ser mayor a cero.
- Tablas: -
- Origen: REQ 11 (req:requerimiento.md:L1175)
- Nota del clasificador: consulta de inmobiliaria: póliza nula o <= 0 => 1012

### RN-NEW-73 (directa, precondicion, AC,TS)
- Descripción: Consulta de inmobiliaria: la póliza se busca en PLZAS; si no existe se devuelve no encontrado.
- Regla: póliza no existe en PLZAS => codigo 1028, estado ERROR, categoria NO_ENCONTRADO (HTTP 404)
- Mensaje: La poliza no existe.
- Tablas: PLZAS
- Origen: REQ 11 (req:requerimiento.md:L1176)
- Nota del clasificador: consulta de inmobiliaria: póliza inexistente => 1028

### RN-NEW-74 (directa, validacion_campo, AC,TS)
- Descripción: Consulta de inmobiliaria: solo se consulta la inmobiliaria de pólizas colectivas; si POL_TPOPLZA no es 'C' (p.ej. 'I' individual; dominio TIPOS_POLIZA en CG_REF_CODES: C=COLECTIVA, I=INDIVIDUAL) se rechaza.
- Regla: POL_TPOPLZA <> 'C' => codigo 1030, estado ERROR, categoria VALIDACION (HTTP 400)
- Mensaje: La poliza no es colectiva; solo se consulta la inmobiliaria de polizas colectivas.
- Tablas: PLZAS, CG_REF_CODES
- Origen: REQ 11 (req:requerimiento.md:L1178)
- Nota del clasificador: consulta de inmobiliaria: póliza no colectiva => 1030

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

Código fuente de la forma (solo para aclarar un detalle puntual): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES\sources\pack_index.md
