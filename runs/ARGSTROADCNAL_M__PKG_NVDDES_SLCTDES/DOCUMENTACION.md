# Documentación: PKG_NVDDES_SLCTDES

**Paquete:** `ADMSISA.PKG_NVDDES_SLCTDES`  
**Origen funcional:** forma Oracle Forms `ARGSTROADCNAL_M`  
**Novedades:** AC, TS  
**Generado por la fábrica de reglas:** 2026-11-13

> Documento generado automáticamente a partir del catálogo de reglas, el diseño, el código y el diccionario de la
> base de datos. No reemplaza la revisión de negocio: los puntos pendientes están en la sección de decisiones.

---

## 1. Visión general

El paquete valida y ejecuta las novedades AC, TS sobre solicitudes de estudio.

| Medida | Valor |
|---|---|
| Reglas que aplican | 112 |
|   de la forma | 48 |
|   del requerimiento | 64 |
| Procedimientos | 69 |
| Operaciones públicas | 4 |
| Códigos de resultado | 33 |
| Líneas del cuerpo | 2786 |
| COMMIT en el cuerpo | 2 |

---

## 2. API pública

| Procedimiento | Parámetros |
|---|---|
| `PRC_AMPLIACION_CANON` | `P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO` |
| `PRC_TRASLADO` | `P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO` |
| `PRC_EJECUTAR_NOVEDAD` | `P_ENTRADA IN T_ENTRADA, P_CODIGO OUT PLS_INTEGER, P_ESTADO OUT VARCHAR2, P_CATEGORIA OUT VARCHAR2, P_MENSAJE OUT VARCHAR2, P_REGLA OUT VARCHAR2, P_NUMERO_LIQUIDACION OUT NUMBER, P_NUMERO_RECIBO OUT NUMBER, P_VALOR_LIQUIDACION OUT NUMBER, P_VALOR_ESTUDIO OUT NUMBER, P_VALOR_DESCUENTO OUT NUMBER, P_TIPO_CONCEPTO OUT VARCHAR2` |
| `PRC_CONSULTAR_INMOBILIARIA` | `P_POLIZA IN NUMBER, P_CODIGO OUT NUMBER, P_ESTADO OUT VARCHAR2, P_CATEGORIA OUT VARCHAR2, P_MENSAJE OUT VARCHAR2, P_INMOBILIARIA OUT VARCHAR2` |

### Estructura de salida `T_RESULTADO`

| Campo | Tipo | Comentario |
|---|---|---|
| CODIGO | PLS_INTEGER | - |
| ESTADO | VARCHAR2(20) | - |
| CATEGORIA | VARCHAR2(20) | - |
| MENSAJE | VARCHAR2(500) | - |
| REGLA | VARCHAR2(30) | - |
| NUMERO_LIQUIDACION | NUMBER | - |
| NUMERO_RECIBO | NUMBER | - |
| VALOR_LIQUIDACION | NUMBER | - |
| VALOR_ESTUDIO | NUMBER | - |
| VALOR_DESCUENTO | NUMBER | - |
| TIPO_CONCEPTO | VARCHAR2(3) | - |

---

## 3. Parámetros de entrada (`T_ENTRADA`)

| Campo | Tipo | Obligatorio | Por defecto | Descripción |
|---|---|---|---|---|
| `SOLICITUD` | `NUMBER` | Sí | - | Numero de solicitud (SES_NMRO). Nula => 1001. |
| `TIPO_NOVEDAD` | `VARCHAR2(3)` | Sí | - | AC o TS. Lo fuerzan las fachadas PRC_AMPLIACION_CANON y PRC_TRASLADO; en PRC_EJECUTAR_NOVEDAD viene del consumidor. Otro valor => 1012. |
| `USUARIO` | `VARCHAR2(30)` | Sí | - | Usuario autenticado; alimenta SES_USRIO, SES_USRIO_DESC, usuario del recibo y de las filas de resultado. |
| `CANON` | `NUMBER` | No | - | Canon completo (no en miles). AC: obligatorio y > 0 (1005). TS: 0/NULL conserva el canon vigente. |
| `CUOTA_ADMON` | `NUMBER` | No | 0 | Cuota de administracion completa. NULL => 0; negativa => conserva la cuota vigente. |
| `POLIZA_DESTINO` | `NUMBER` | No | - | Obligatoria en TS (1007). En AC, si difiere de la poliza actual => 1004. |
| `MISMO_GRUPO_EMPRESARIAL` | `VARCHAR2(1)` | No | 'N' | Solo TS. NULL => 'N'; solo 'S' o 'N'; otro valor => 1012 RN-GRP. En AC se fuerza a 'N'. |
| `SUCURSAL` | `VARCHAR2(5)` | No | C_SUCURSAL_DEFAULT | Sucursal base para derivar ambiente. Default '2501'. |
| `PUNTO_ATENCION` | `VARCHAR2(3)` | No | C_PUNTO_ATENCION_DEFAULT | Punto de atencion. Default '01'; 1002 solo como salvaguarda. |
| `VALOR_DESCUENTO` | `NUMBER` | No | 0 | Descuento del consumidor. Con C_DESCONTAR_LIQUIDACION='S' se ignora (descuento = estudio de la novedad); con 'N' NULL o <=0 se toma 0. |
| `TIPO_CONCEPTO` | `VARCHAR2(3)` | No | - | DES, VPM, MPV o NULL. Con interruptor 'S' se ignora y se aplica 'DES'. |
| `CORRELACION_ID` | `VARCHAR2(60)` | No | - | Id de correlacion para trazabilidad (PRC_LOG). |
| `DIRECCION` | `VARCHAR2(200)` | No | - | Solo TS. Si llega se valida/estandariza y se persiste en DIRECCIONES. |
| `DIVPOL_CODIGO` | `NUMBER` | No | - | Codigo Codazzi de la ciudad. Obligatorio solo si llega DIRECCION. |
| `TELEFONO` | `NUMBER` | No | - | Telefono del inmueble (solo TS). |
| `ACTIVIDAD` | `NUMBER` | No | C_ACTIVIDAD_DEFAULT | Actividad del documento de liquidacion en Tronador (NVL(ACTIVIDAD,1)). |
| `CIA` | `VARCHAR2(2)` | No | C_CIA_DEFAULT | Compania. Default '40'. |
| `CIA_INVSA` | `VARCHAR2(2)` | No | C_CIA_INVSA_DEFAULT | Compania INVESA. Default '42'. |
| `CIA_TRO` | `NUMBER` | No | - | Compania Tronador; si NULL se deriva de CNVRSION_TRNDOR. |
| `AGENCIA_TRO` | `NUMBER` | No | - | Agencia Tronador; si NULL se deriva de CNVRSION_TRNDOR. |
| `RAMO` | `VARCHAR2(2)` | No | C_RAMO_DEFAULT | Ramo de PLZAS. Default '12'. |
| `CLASE` | `VARCHAR2(2)` | No | C_CLASE_DEFAULT | Clase de PLZAS. Default '00'. |
| `CIUDAD` | `NUMBER` | No | - | Ciudad; si NULL se deriva de PRMTROS (modulo 6, codigo 3) filtrando por sucursal y compania. |
| `OFICINA` | `VARCHAR2(2)` | No | - | Oficina; si NULL se deriva de PRMTROS (modulo 6, codigo 2) filtrando por sucursal y compania. |
| `CON_TESO` | `VARCHAR2(10)` | No | - | Concepto de tesoreria; si NULL se deriva de CG_REF_CODES dominio CONCEP_TESORERIA (RV_LOW_VALUE = CIA_INVSA, concepto en RV_MEANING). |

---

## 4. Inventario de reglas

Origen: **Forma** = extraída del código o la documentación de la forma; **Requerimiento** = agregada por el documento de requerimiento.

| RN | Origen | Modo | Tipo | Descripción | Implementada en |
|---|---|---|---|---|---|
| RN-NEW-01 | Requerimiento | directa | estado | Orden de evaluación del orquestador PRC_PROCESAR_NOVEDAD: 0 resolver ambiente (y validar indicador en TS); 1 cargar solicitud (1001); 1-asg asegurabilidad (1027); 1-pol póliza especial de origen solo TS (1022/1023); 2 resultado previo (1013); 3 precondiciones comunes (1003); 4 validación específica AC o TS; 4-apl aplazamiento 20% en AC (1020); 4-bis dirección TS (1014/1015); 4-ter consolidación de aplazamiento TS (1020/1021/1025); 4-quater conservación del resultado TS (1031); 5-10 ejecución (actualizar solicitud, resultado, recibo, verificación, facturación, dirección) y COMMIT. En TS la primera regla que falla es la que se devuelve. | PRC_VALIDAR_AC, PRC_VALIDAR_TS, PRC_PROCESAR_NOVEDAD |
| RN-NEW-02 | Requerimiento | directa | estado | Paso 0 (PRC_RESOLVER_PARAMETROS_AMBIENTE): valores por defecto fijos de los campos opcionales cuando llegan NULL; el backend puede sobrescribirlos enviando el campo. | PRC_APLICAR_DEFAULTS_FIJOS |
| RN-02 | Requerimiento | directa | precondicion | REEMPLAZA R-002. El punto de atención ya no es obligatorio para el consumidor: si llega NULL el paso 0 aplica el default '01' y nunca se rechaza. El código 1002 queda como salvaguarda defensiva y no se emite en uso normal (tampoco si el backend envía el campo explícitamente en NULL). | PRC_APLICAR_DEFAULTS_FIJOS |
| RN-NEW-03 | Requerimiento | directa | precondicion | CIA_TRO y AGENCIA_TRO se derivan de CNVRSION_TRNDOR (cia INVESA + sucursal + 'RAR') si no llegan; si no existe la conversión Tronador para la sucursal, la novedad se bloquea. | PRC_DERIVAR_CONVERSION_TRONADOR |
| RN-NEW-04 | Requerimiento | directa | estado | OFICINA y CIUDAD se derivan de PRMTROS módulo 6 (código 2 y 3, por sucursal y cia) y CON_TESO de CG_REF_CODES dominio CONCEP_TESORERIA (cia INVESA); si no se encuentran quedan NULL y no bloquean. Si el backend los envía, no se consulta. | PRC_DERIVAR_OFICINA_CIUDAD_TESO |
| RN-NEW-05 | Requerimiento | directa | validacion_campo | Defaults de operación: CUOTA_ADMON NULL se toma como 0 y negativa conserva la cuota anterior; DIRECCION de TS ausente no valida ni modifica la dirección existente; en TS CANON 0/NULL conserva el canon vigente. El canon se recibe como valor completo (no en miles). | PRC_APLICAR_DEFAULTS_OPERACION |
| RN-NEW-06 | Requerimiento | directa | validacion_campo | Defaults de VALOR_DESCUENTO y TIPO_CONCEPTO según el interruptor C_DESCONTAR_LIQUIDACION. Con 'S' el valor enviado se ignora (descuento = estudio de la novedad, concepto 'DES'); con 'N' un descuento nulo es 0, <=0 se normaliza a 0 y el concepto NULL deja liquidación = estudio. | PRC_RESOLVER_DESCUENTO |
| RN-NEW-07 | Requerimiento | directa | validacion_campo | Parámetros obligatorios sin default: SOLICITUD, USUARIO, CANON (AC), POLIZA_DESTINO (TS) y TIPO_NOVEDAD cuando se usa PRC_EJECUTAR_NOVEDAD. DIVPOL_CODIGO es obligatorio solo si llega DIRECCION. SOLICITUD nula se reporta 1001. | PRC_APLICAR_DEFAULTS_FIJOS, PRC_VALIDAR_AC_POLIZA_CANON, PRC_VALIDAR_TS_POLIZA_DESTINO |
| RN-NEW-08 | Requerimiento | directa | validacion_campo | Tipo de novedad no soportado: PRC_EJECUTAR_NOVEDAD solo enruta AC o TS según P_ENTRADA.TIPO_NOVEDAD; cualquier otro valor (p.ej. 'XX') o nulo se rechaza. Las fachadas PRC_AMPLIACION_CANON y PRC_TRASLADO fuerzan 'AC' y 'TS'. | PRC_APLICAR_DEFAULTS_FIJOS, PRC_EJECUTAR_NOVEDAD |
| RN-GRP | Requerimiento | directa | validacion_campo | Indicador MISMO_GRUPO_EMPRESARIAL (solo TS): NULL se toma como 'N'; solo 'S' o 'N' son válidos; cualquier otro valor ('X','s','SI') se rechaza en el paso 0 sin escribir en BD y sin incluir el valor recibido en el mensaje. En AC el indicador se ignora (se fuerza a 'N'). Lo decide el microservicio (JSON booleano mismoGrupoEmpresarial: true->'S', false/ausente->'N'). | PRC_APLICAR_DEFAULTS_FIJOS |
| RN-NEW-09 | Requerimiento | directa | precondicion | La solicitud debe existir en SLCTDES_ESTDIOS; si no, la novedad se rechaza. Es el paso 1 del orquestador PRC_PROCESAR_NOVEDAD. | PRC_CARGAR_SOLICITUD |
| RN-ASG | Requerimiento | directa | precondicion | Asegurabilidad: si la solicitud ya está asegurada como riesgo vigente (RSGOS_VGNTES) la novedad se bloquea; los cambios deben reportarse a las áreas de seguro de arrendamiento e indemnizaciones. La forma solo advertía; aquí bloquea. | PRC_VALIDAR_ASEGURABILIDAD |
| RN-INM | Requerimiento | directa | precondicion | Póliza origen inmobiliaria 483: se devuelve notificación (estado ERROR, categoría NOTIFICACION) para que el microservicio notifique a la inmobiliaria; no se escribe nada en SAI. Se evalúa en el paso 1-pol tras la asegurabilidad y antes del resultado previo. | PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN |
| RN-BRK | Requerimiento | directa | precondicion | Póliza origen de brokers (1993, 1994, 1995): se devuelve notificación (estado ERROR, categoría NOTIFICACION) para que el microservicio notifique al broker; no se escribe nada en SAI. | PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN |
| RN-NEW-10 | Requerimiento | directa | precondicion | La solicitud debe tener un resultado de estudio previo (RSLTDO_ESTDIO); si no, se rechaza. | PRC_VALIDAR_RESULTADO_PREVIO |
| RN-003 | Forma | directa | estado | La póliza de la solicitud debe estar vigente (V, R o T) para poder modificar la solicitud. Si no, se muestra error y no se procesa la novedad. :ESTADO se carga en POST-QUERY desde PLZAS.POL_ESTADO_PLZA. | PRC_VALIDAR_POLIZA_VIGENTE |
| RN-AC-APR | Requerimiento | directa | precondicion | La Ampliación de Canon exige estudio APROBADO: el último resultado debe ser tipo '01' estricto. Es más estricta que la regla de TS. La forma no valida el tipo de resultado en AC. | PRC_VALIDAR_AC_APROBADO |
| RN-APR | Requerimiento | directa | precondicion | Regla de aprobación para TS (PRC_VALIDAR_APROBADA): toma la última fecha de resultado (MAX(RET_FCHA_RSLTDO)) en RSLTDO_ESTDIO, lee todos los subcódigos de esa fecha, los cruza con CDGOS_RSLTDS de la sucursal 2501 y permite el traslado si hay al menos un subcódigo tipo '01' o al menos uno tipo '02' dentro de la lista C_SUBCDGS_APLAZ_TS = 18, 59, 121, 122. Es de todo o nada sobre la existencia; un 190 no invalida. El 61 ya no está en la lista. Si no hay resultado no duplica error (lo cubre 1013); si el catálogo no clasifica el subcódigo, rechaza. | PRC_VALIDAR_TS_APROBACION |
| RN-RAD | Requerimiento | directa | precondicion | La radicación de la solicitud no debe superar 3 meses (SES_FCHA_INGRSO). En AC se evalúa tras la regla de estudio aprobado; en TS tras la regla de aprobación (1017). El mensaje nombra «la ampliacion de canon» o «el traslado» según la novedad. Regla nueva, no existe en la forma. | PRC_VALIDAR_RADICACION |
| RN-TRA | Requerimiento | directa | precondicion | Un traslado no puede superar 2 traslados completados de la solicitud (conteo vía AUDTRIAS_SLCTDES); los que vienen de póliza 999 (C_POLIZA_DEFAULT) no cuentan. | PRC_VALIDAR_TS_TRASLADOS |
| RN-NEW-11 | Requerimiento | directa | validacion_campo | AC no permite cambiar de póliza: si se envía POLIZA_DESTINO distinta de la póliza actual se rechaza. | PRC_VALIDAR_AC_POLIZA_CANON |
| RN-06 | Requerimiento | directa | validacion_campo | REEMPLAZA R-010 (para AC). En AC el canon es obligatorio y debe ser > 0; no se restaura el valor anterior sino que se rechaza. El canon se recibe completo (sin autocorrección en miles). En TS un canon 0/nulo conserva el vigente. | PRC_VALIDAR_AC_POLIZA_CANON |
| RN-006 | Forma | adaptada | validacion_campo | El canon se recibe como valor completo (no en miles); la API NO multiplica por 1000. En AC el canon es obligatorio y > 0; en caso contrario rechaza con 1005 (VALIDACION). En TS un canon nulo o 0 conserva el canon vigente. Mensaje sugerido: 'El canon es obligatorio y debe ser mayor a cero.' | PRC_APLICAR_DEFAULTS_OPERACION |
| RN-008 | Forma | adaptada | validacion_campo | La cuota de administración se recibe completa (no en miles); la API NO multiplica por 1000. Si CUOTA_ADMON llega nula se toma 0; si llega negativa se conserva la cuota anterior de la solicitud; 0 es válido. | PRC_APLICAR_DEFAULTS_OPERACION |
| RN-009 | Forma | adaptada | validacion_campo | Si CUOTA_ADMON es negativa se conserva la cuota vigente de la solicitud (sin error); el valor 0 se acepta como válido. | PRC_APLICAR_DEFAULTS_OPERACION |
| RN-016 | Forma | directa | estado | Traslado: la póliza destino digitada debe existir en PLZAS (por número, clase y ramo del parámetro). Al validar carga el nombre del tomador (DSP_PLZA vía PK_TERCEROS.F_NOMBRES), el estado (:ESTADO) y si es de factura mensual (POLIZA_MENSUAL_TS). POST-QUERY aplica la misma verificación de existencia para la póliza actual. | PRC_VALIDAR_TS_POLIZA_DESTINO |
| RN-017 | Forma | directa | estado | Traslado: la póliza destino debe estar vigente (estado V o T; a diferencia de R-003, aquí R no es aceptada). | PRC_VALIDAR_TS_POLIZA_DESTINO |
| RN-20-AC | Requerimiento | directa | calculo | Incremento (canon + cuota) mayor al 20% en AC: la novedad no se ejecuta; se aplaza con resultado definitivo 02-190, se hace COMMIT interno del aplazamiento y se cierra la solicitud (marca 'D'). La forma rechazaba el incremento. El mensaje incluye el porcentaje calculado. | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO |
| RN-NEW-12 | Forma | adaptada | estado | Antes de calcular, inicializar los valores de trabajo: concepto por defecto 'DES', estudio de la novedad = 0, descuento = 0, y tomar como valores de referencia el canon y la cuota vigentes de la solicitud (redondeados). Sin AUTORIZADO ni variables de pantalla. | PRC_CARGAR_SOLICITUD |
| RN-NEW-13 | Forma | directa | precondicion | CALCULAR_ESTUDIOS solo calcula si el tipo de solicitud actual no es IN, IP, PR ni AJ y la novedad no es GP, IC, MV, GL. Si la novedad no es GP/IC/MV/GL pero la solicitud es IN/IP/PR/AJ, el valor del estudio de la novedad queda en 0 y GLOBAL.VALOR_ESTUDIO := 0. | PRC_CALCULAR_BASE_ESTUDIO |
| RN-038 | Forma | directa | calculo | Base del estudio: si la cuota de administración es al menos 50% del canon, base = cuota + canon; si no, base = canon. Ojo: con canon 0 la división produce ZERO_DIVIDE (el código no lo protege; el canon < 1 se restaura antes en R-010, pero un canon original 0 lo provocaría). | PRC_CALCULAR_BASE_ESTUDIO |
| RN-39-TAR | Requerimiento | directa | calculo | Tarifas de estudio vigentes en DEV (sucursal 2501, compañía 40) por rango de la base: 1–26 valor fijo 15.000; 200.001–500.000 fijo 31.000; 500.001–700.000 fijo 41.000; 700.001–999.999 fijo 51.200; 1.000.000–12.000.000 porcentaje 5% + IVA; desde 12.000.001 fijo 714.000. Sin tarifa entre 27 y 200.000. | PRC_CARGAR_TARIFA_ESTUDIO |
| RN-NEW-14 | Forma | adaptada | calculo | Consultar VLRES_ESTDIO_INVSA por sucursal, compañía y rango de la base. Si no existe rango, rechazar con 1011 (CONFLICTO, RN-39) en lugar de continuar con estudio 0 como hacía la forma. Mensaje sugerido: 'No existe un valor estipulado para el estudio de las solicitudes.' | PRC_CARGAR_TARIFA_ESTUDIO |
| RN-39-IVA | Requerimiento | directa | calculo | IVA del estudio: tasa IMP_TASA / IMP_CADA del impuesto 'IVA' asociado al concepto de estudio 'PSE' (C_CONCEPTO_ESTUDIO), compañía CIA_INVSA, región '0000' o la sucursal (la regional prevalece). Tablas IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS. Equivale a GenControl('PSE','42') de la forma. Cambiar el IVA = actualizar IMPSTOS, sin cambiar el paquete. Sin IVA configurado se devuelve error interno. | PRC_CARGAR_IVA_ESTUDIO |
| RN-039 | Forma | directa | calculo | Valor del estudio: si el indicador es 'S' el valor es porcentaje sobre la base más IVA; si no, es un valor fijo. | PRC_CALCULAR_ESTUDIO_TOTAL |
| RN-40 | Requerimiento | directa | calculo | Estudio de la novedad (VALOR_ESTUDIO) = estudio total con el canon nuevo menos SES_VLR_ESTDIO ya acumulado. Diferencias entre 1 y 10 se tratan como 0; mayor a 10 es el estudio de la novedad; menor o igual a 0 es 0. Si el canon baja o se mantiene en el mismo rango de valor fijo, el estudio de la novedad es 0. | PRC_CALCULAR_ESTUDIO_NOVEDAD |
| RN-NEW-15 | Forma | directa | calculo | Tras validar el canon se recalcula el valor del estudio (CALCULAR_ESTUDIOS con liquida='S', siempre recalcula) y luego el total de la liquidación (SUMATOTAL). | PRC_CALCULAR_ESTUDIO_NOVEDAD |
| RN-NEW-16 | Forma | directa | calculo | Al validar el canon se reasigna el analista de la solicitud con la función ASIGNAR_ANALISTA_UNIDAD (parámetros: SES_NMRO, GLOBAL.CODIGO_UNIDAD, canon, sucursal, compañía). Si el código devuelto difiere del actual, se actualiza SES_CDGO_ANLSTA (se persiste al guardar el bloque SES). El código de la función no está en el paquete. | PRC_REASIGNAR_ANALISTA |
| RN-NEW-17 | Requerimiento | directa | calculo | REEMPLAZA R-028. Con el interruptor C_DESCONTAR_LIQUIDACION='S' el paquete fija concepto 'DES' y descuento = estudio de la novedad, replicando lo que el usuario digita en la forma para no cobrar. Resultado: liquidación 0, sin recibo ni Tronador, sin deuda. El concepto y descuento enviados por el consumidor no se usan. VALOR_DESCUENTO y TIPO_CONCEPTO de salida son siempre los efectivos persistidos. | PRC_RESOLVER_DESCUENTO |
| RN-NEW-18 | Forma | adaptada | estado | El descuento efectivo es VALOR_DESCUENTO solo si el concepto efectivo es 'DES'; en otro caso es 0. Con el interruptor C_DESCONTAR_LIQUIDACION='S' el descuento es igual al estudio de la novedad. El estudio de la novedad es el calculado por el paquete. | PRC_RESOLVER_DESCUENTO |
| RN-041-VPM | Forma | directa | calculo | SUMATOTAL, concepto VPM (menor valor pagado): liquidación = estudio de la novedad menos descuento. | PRC_CALCULAR_LIQUIDACION |
| RN-041-MPV | Forma | directa | calculo | SUMATOTAL, concepto MPV (mayor valor pagado): liquidación = estudio de la novedad más descuento. | PRC_CALCULAR_LIQUIDACION |
| RN-041-OTRO | Forma | directa | calculo | SUMATOTAL, otro concepto: liquidación = estudio de la novedad. Después de cualquier cálculo ejecuta Impuestos.CalcPgoSol(NVL(VALOR_LIQUIDACION,0), 1) y deja :LISTINSR := '' (se recalcula en KEY-COMMIT). | PRC_CALCULAR_LIQUIDACION |
| RN-41 | Requerimiento | directa | validacion_campo | REEMPLAZA R-025. La liquidación negativa se rechaza (solo alcanzable con el interruptor en 'N', p.ej. descuento DES mayor al estudio). La forma acepta el valor, no genera recibo, acumula el descuento completo y deja saldo negativo a favor con SES_DEUDA='N'; la sección 13.2 deja pendiente definir cuál comportamiento aplica. | PRC_CALCULAR_LIQUIDACION |
| RN-NEW-19 | Forma | directa | calculo | Impuestos.CalcPgoSol: separa el IVA del valor total. Para el impuesto IVA con indicador 'S': tasa = tasa + 1; base = ROUND(valor / tasa, 0); IVA = ROUND(valor - base, 0). Para otros impuestos (RET, RIVA, ICA): si la base supera el mínimo, impuesto = base * tasa; si no y la base es > 0, se cobra el valor mínimo de cobro; si no, 0. Arma LISTINSR con ',TOT <total>,PSE <base>,<IVAS...>,'. | PRC_CALCULAR_CONCEPTOS_RECIBO |
| RN-NEW-20 | Requerimiento | directa | precondicion | Si la solicitud no tiene arrendatarios vigentes para generar el resultado por arrendatario, la novedad se rechaza. | PRC_VALIDAR_ARRENDATARIOS |
| RN-NEW-21 | Requerimiento | directa | validacion_campo | Dirección del inmueble (solo TS, si llega DIRECCION): se valida/estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estándar NULL => formato inválido) y se valida que la ciudad exista por CODIGO_CODAZZI en DIVISION_POLITICAS (DIVPOL_CODIGO). En AC la dirección, DIVPOL_CODIGO y TELEFONO no se procesan. | PRC_VALIDAR_TS_DIRECCION |
| RN-20-TS | Requerimiento | directa | calculo | En TS un incremento (canon+cuota) mayor al 20% no rechaza de inmediato: se marca y se evalúa al final (paso 4-ter) junto con el límite de indemnización. Si solo supera el 20%, no se ejecuta el traslado y se aplaza con 02-190 más los subcódigos 02 permitidos conservados, aunque el indicador sea 'S' u origen 999. | PRC_CALCULAR_INCREMENTO, PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO |
| RN-LMI | Requerimiento | directa | calculo | Límite de indemnización (LMI) > 0 en TS: no se ejecuta el traslado; se aplaza con resultado 02-191 más los permitidos conservados, aunque el indicador sea 'S' u origen 999. No dice de qué columna ni tabla sale el valor de LMI. | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO |
| RN-20-LMI | Requerimiento | directa | calculo | Aplazamiento combinado en TS: incremento > 20% y límite de indemnización > 0 a la vez; no se ejecuta el traslado y se graba 02-190 + 02-191 más los permitidos conservados. | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_EJECUTAR_APLAZAMIENTO |
| RN-NEW-22 | Requerimiento | directa | estado | Prevalencia de validaciones en TS (orden de decisión fijo): 1) cualquier rechazo (1007, 1008, 1011, 1014, 1017, 1018, 1019...) termina sin ejecutar nada aunque el indicador sea 'S'; 2) si no hay rechazo pero se supera 20% y/o hay LMI, no se ejecuta y se aplaza con 1020/1021/1025 (conservan los permitidos pero no el resultado 01 ni se convierten en 1031); 3) solo si pasó todo, se decide entre 1031 e 1024. | PRC_CONSOLIDAR_APLAZAMIENTO, PRC_DETERMINAR_RESULTADO_TS, PRC_VALIDAR_TS, PRC_PROCESAR_NOVEDAD |
| RN-TS-GRP | Requerimiento | directa | estado | Conservación del resultado vigente: si el traslado pasa TODAS las validaciones (aprobación, radicación, traslados, póliza destino, tarifa, dirección, 20% y LMI) y MISMO_GRUPO_EMPRESARIAL='S' o la póliza origen es 999 (C_POLIZA_DEFAULT, aunque el indicador sea 'N'), el traslado se ejecuta y el nuevo resultado definitivo es una copia exacta de todos los códigos y subcódigos (con observaciones) del último resultado de cada arrendatario. El tipo 01/02 se determina con el arrendatario principal. Estado APROBADO si el vigente es 01, APLAZADO si es 02 (APROBADO solo se emite en este código). Sin subcódigo 189. | PRC_CARGAR_RESULTADO_ANTERIOR, PRC_DETERMINAR_RESULTADO_TS, PRC_INSERTAR_RESULTADO_NUEVO, PRC_EJECUTAR_TS |
| RN-TS-OK | Requerimiento | directa | estado | Traslado exitoso (indicador 'N' y póliza origen distinta de 999): el traslado SE EJECUTA (póliza, estudio, descuento, recibo si aplica, dirección) y se graba resultado DEFINITIVO 02-189 más los subcódigos 02 permitidos conservados; marca 'D' y cierra la solicitud. Estado APLAZADO pero categoría OK (HTTP 200): es un éxito. Efecto en BD: cambia SES_NMRO_PLZA a la destino y reasigna analista. | PRC_DETERMINAR_RESULTADO_TS, PRC_INSERTAR_RESULTADO_NUEVO, PRC_EJECUTAR_TS |
| RN-NEW-23 | Forma | directa | auditoria | Auditoría de la actualización de la solicitud: SES_USRIO := usuario del parámetro (P_CODIGO_USUARIO) y SES_FCHA_ACTLZCION := SYSDATE. | PRC_ACTUALIZAR_SOLICITUD |
| RN-005 | Forma | directa | persistencia | Al actualizar la solicitud, el tipo de solicitud SES_TPO_SLCTUD toma el valor de la novedad, salvo que la solicitud actual sea PR, IN, IP o AJ, o la novedad sea IC, MV, GL, GP, CTI o CDT. Con AC y TS la solicitud pasa a tipo AC o TS. | PRC_ACTUALIZAR_SOLICITUD |
| RN-NEW-24 | Forma | directa | persistencia | El valor acumulado del estudio de la solicitud aumenta con el estudio de la novedad: SES_VLR_ESTDIO := SES_VLR_ESTDIO + TMP_VLR_ESTDIOS. | PRC_ACTUALIZAR_SOLICITUD |
| RN-NEW-25 | Forma | directa | persistencia | Si el concepto es DES, el descuento acumulado de la solicitud aumenta con el descuento de la novedad: SES_VLOR_DESCTO := NVL(SES_VLOR_DESCTO,0) + NVL(TMP_VLOR_DESCTO,0). | PRC_ACTUALIZAR_SOLICITUD |
| RN-NEW-26 | Forma | directa | persistencia | Al actualizar la solicitud, si el estudio neto de la novedad es positivo (TMP_VLR_ESTDIOS - descuento > 0) se pone SES_VLOR_FCTRA := 0 (la solicitud queda sin valor facturado). La segunda parte de la condición (IC/MV/GL) no aplica a AC/TS. | PRC_CALCULAR_CAMPOS_SOLICITUD |
| RN-NEW-27 | Forma | directa | persistencia | Historial de novedades en SES_DEUDA: si SES_DEUDA es 'N' o 'S' se reemplaza por el tipo de novedad rellenado a 4 caracteres; si no, se antepone el tipo de novedad (RPAD a 4) al valor existente. | PRC_CALCULAR_CAMPOS_SOLICITUD |
| RN-045 | Forma | directa | estado | Marca de deuda: si estudio acumulado - descuento acumulado - pago pagado = 0, SES_DEUDA := 'N' (sin deuda). Esta asignación sobrescribe el historial de R-040. | PRC_CALCULAR_CAMPOS_SOLICITUD |
| RN-NEW-28 | Forma | directa | persistencia | Req. 17094: si SES_UAR es nulo se guarda 'N' en la actualización. | PRC_CALCULAR_CAMPOS_SOLICITUD |
| RN-NEW-29 | Requerimiento | directa | persistencia | SES_USRIO_DESC: cuando el concepto es DES y el descuento > 1 se registra el usuario que ejecuta la novedad (la forma registra NVL(:global.logon_user, :SES_USRIO), que en la práctica guarda el último usuario que modificó la solicitud). Además SES_VLOR_FCTRA se pone en 0 solo si estudio - descuento > 0. | PRC_CALCULAR_CAMPOS_SOLICITUD |
| RN-NEW-30 | Forma | directa | persistencia | Commit implícito del bloque SES (tabla base SLCTDES_ESTDIOS, permisos QRY/UPD): al guardar se actualizan solos los campos editables del bloque. AC: SES_CNON_ARRNDMNTO (canon, tras R-009/R-010) y SES_CTA_ADMNSTRCION (cuota, tras R-013/R-014). TS: los mismos dos más SES_NMRO_PLZA (póliza destino del traslado). Además se persisten las columnas que asigna el código: SES_CDGO_ANLSTA (R-011), SES_TPO_SLCTUD (R-038), SES_VLOR_FCTRA (R-039), SES_DEUDA (R-040/R-044), SES_USRIO y SES_FCHA_ACTLZCION (R-041), SES_VLR_ESTDIO (R-042), SES_VLOR_DESCTO (R-043), SES_UAR (R-045) y SES_USRIO_DESC (R-028). Los campos temporales TMP_ y LIQ_ no se persisten. El descuento (TMP_VLOR_DESCTO) no es columna: solo alimenta SES_VLOR_DESCTO. | PRC_ACTUALIZAR_SOLICITUD |
| RN-NEW-31 | Requerimiento | directa | persistencia | Dirección del inmueble en TS: si se envió dirección válida (y DIVPOL_CODIGO), se estandariza y se persiste en DIRECCIONES (con TELEFONO opcional) dentro de la transacción única; el trigger de DIRECCIONES graba el historial. | PRC_ACTUALIZAR_DIRECCION |
| RN-NEW-32 | Requerimiento | directa | persistencia | Patrón de resultado definitivo por arrendatario vigente (replica ANALISIS_WEB), común a aplazamientos y éxitos: (1) reestudio: auditoría + SES_TPO_SLCTUD='RE' + resultado provisional 'P'; (2) marcar el provisional como 'D' con analista '999'; (3) DELETE del resultado anterior en RSLTDO_ESTDIO; (4) INSERT de la cabecera (02 o 01) con sus subcódigos; (5) COMMIT. Marcar 'D' cierra la solicitud. El reestudio agrega una fila de auditoría con el tipo de la novedad. | PRC_REGISTRAR_REESTUDIO, PRC_MARCAR_RESULTADO_DEFINITIVO, PRC_ELIMINAR_RESULTADO_ANTERIOR, PRC_INSERTAR_RESULTADO_NUEVO, PRC_REGISTRAR_RESULTADO |
| RN-NEW-33 | Forma | adaptada | persistencia | Por cada arrendatario vigente de la solicitud se registra primero el resultado provisional 'P' (reestudio) como paso del patrón de resultado definitivo (Q-045); luego se marca 'D' con analista '999', se elimina el resultado anterior y se inserta el nuevo. Se usa el punto de atención de la entrada (default '01'). | PRC_REGISTRAR_REESTUDIO, PRC_REGISTRAR_RESULTADO |
| RN-NEW-34 | Forma | adaptada | validacion_campo | Si la solicitud no tiene arrendatarios vigentes, o alguno no tiene tipo de arrendatario, no se genera el resultado: rechazar con 1010 (CONFLICTO) y ROLLBACK. Mensaje sugerido: 'La solicitud no tiene arrendatarios vigentes para generar el resultado.' | PRC_VALIDAR_ARRENDATARIOS |
| RN-NEW-35 | Forma | adaptada | integracion | Si falla el insert del resultado o no afecta registros, ROLLBACK y devolver 9999 (INTERNO) con mensaje saneado, sin exponer SQLERRM. El mensaje de envío a reestudio es de pantalla y no aplica. | PRC_REGISTRAR_REESTUDIO |
| RN-NEW-36 | Requerimiento | directa | persistencia | AC exitosa: actualiza canon/cuota en SLCTDES_ESTDIOS, suma estudio y descuento acumulados, y registra resultado DEFINITIVO '01' por arrendatario conservando todos los subcódigos '01' previos (copia las filas del último resultado; no inventa uno nuevo). Marca 'D' y cierra la solicitud; no cambia la póliza. La forma dejaba el resultado provisional. Estado de salida OK. | PRC_CARGAR_RESULTADO_ANTERIOR, PRC_INSERTAR_RESULTADO_NUEVO, PRC_REGISTRAR_RESULTADO, PRC_EJECUTAR_AC |
| RN-NEW-37 | Requerimiento | directa | persistencia | Persistencia de subcódigos 02 permitidos: si el último resultado del arrendatario es 02 y contiene subcódigos de la lista 18, 59, 121, 122, se conservan con su observación original en el resultado nuevo de 1020, 1021, 1025 y 1024, agregándose a 190/191/190+191/189 sin duplicar. No se arrastran subcódigos 01 a un resultado 02 ni subcódigos 02 fuera de la lista (p.ej. 190, 61, 64). Se leen del último resultado ANTES de eliminar el anterior. Solo TS; la AC no los arrastra. | PRC_CARGAR_RESULTADO_ANTERIOR, PRC_INSERTAR_RESULTADO_NUEVO |
| RN-NEW-38 | Requerimiento | directa | persistencia | Cierre de solicitud: AC exitosa, TS exitoso (1024/1031) y los aplazamientos (1020/1021/1025) cierran la solicitud marcando el resultado del arrendatario como 'D'. En la forma la AC dejaba el resultado provisional. | PRC_MARCAR_RESULTADO_DEFINITIVO, PRC_REGISTRAR_RESULTADO |
| RN-NEW-39 | Forma | directa | calculo | Liquidación en KEY-COMMIT: se hace COMMIT; si VALOR_LIQUIDACION > 0 se calculan impuestos con Impuestos.CalcPgoSol(Estudio - Descuento, 1) y, si el tipo de solicitud no es IN (Inducción, Mantis 65705), se genera el recibo con ABR_INSERTA_RCBO(ciudad, oficina, Mensaje). Si ABR_INSERTA_RCBO devuelve mensaje, se muestra como error y se detiene. Nota: ABR_INSERTA_RCBO usa :VALOR_LIQUIDACION y no el valor de CalcPgoSol; esa llamada solo reconstruye LISTINSR. | PRC_GENERAR_RECIBO |
| RN-NEW-40 | Forma | directa | calculo | POST-QUERY obtiene el número de recibo/liquidación (Numero_recibo) con NUMERACIONR.TRAE_SECUENCIA('Recibo Caja') si aún no existe, previo borrado de RCBOS_CJA_NRCION del usuario y sucursal. Ese número se usa luego en ABR_INSERTA_RCBO. Si falla: mensaje informativo. | PRC_OBTENER_NUMERACION_RECIBO |
| RN-NEW-41 | Requerimiento | directa | integracion | Recibo de caja inconsistente (sin detalle/conceptos) o fallo de numeración o secuencia: error interno, solo cuando hay cobro. Participan PK_INTER_TESO_SAI_INT (NUEVO_DOCU, TOTAL_CONCEPTO, DET_CONCEPTO, CERRAR_LIQUIDACION). | PRC_OBTENER_NUMERACION_RECIBO |
| RN-01 | Requerimiento | directa | integracion | REEMPLAZA R-001. La conexión con Tronador (PRC_VALIDAR_CONEXION_TRONADOR / VALIDA_CONTRON vía DB Link) se valida solo cuando hay cobro (liquidación > 0), dentro de PRC_GENERAR_RECIBO, no al inicio. ORA-03114 se mapea a 2001; la transacción hace ROLLBACK. Con el interruptor en 'S' no se invoca Tronador. | PRC_VALIDAR_TRONADOR, PRC_EJECUTAR_BLINDADO |
| RN-NEW-42 | Forma | directa | calculo | ABR_INSERTA_RCBO: para AC y TS el recibo es de estudio de solicitud: texto 'Pago estudio de solicitud No. <SES_NMRO>' y código de cobro '70' (MV=73, IC=74, GP=72 no aplican). Referencia = SES_NMRO (rpad 10) \|\| SES_FCHA_INGRSO (DD/MM/YYYY) \|\| SES_NMRO_PLZA. IVA actual con PKG_OPERACION.FUN_VALOR_IVA. | PRC_CALCULAR_CONCEPTOS_RECIBO |
| RN-NEW-43 | Forma | directa | precondicion | ABR_INSERTA_RCBO no crea recibo si el valor de la liquidación es menor a 1: retorna silenciosamente sin mensaje. | PRC_GENERAR_RECIBO |
| RN-NEW-44 | Forma | directa | persistencia | Inserta el encabezado del recibo en RCBOS_CJA con número = Numero_recibo, compañía '42', tipo 'R', oficina, identificación del parámetro (NMR_IDENTIFICACION/TPO_IDENTIFICACION), estado 'T' (tramitado), fecha SYSDATE, valor = VALOR_LIQUIDACION, usuario, texto, sucursal, compañía de tesorería '42' y división política. División: DIR.DI_DIVPOL_CODIGO; si es nula, la dirección de la solicitud tipo 'R'; si no, tipo 'E'. Guarda GLOBAL.RECIBO := Numero. Error: 'Error al insertar recibo <<rcbos_cja>>. <SQLERRM>'. | PRC_INSERTAR_ENCABEZADO_RECIBO |
| RN-NEW-45 | Forma | directa | integracion | Crea el documento de liquidación en Tronador con pk_inter_teso_sai_int.nuevo_docu(Numero, P_CIA_TRO42, 'E', NMR_IDENTIFICACION, TPO_IDENTIFICACION, actividad (NVL(PARAMETER.ACTIVIDAD,1)), VALOR_LIQUIDACION, P_CON_TESO, P_AGCIA_TRON42, descripción, texto, SES_NMRO_PLZA, lower(user)). La descripción es 'Solicitud : <n>' + dirección del inmueble + 'ADMINISTRADO POR : ' + DSP_PLZA, truncada a 200 caracteres. Si falla, Mensaje := SQLERRM y se aborta. | PRC_REGISTRAR_DOCUMENTO_TRONADOR |
| RN-NEW-46 | Forma | directa | persistencia | Inserta el detalle del recibo en DTLLES_RCBOS_CJA (referencia, número, compañía '42', tipo 'R', origen 'R', tipo referencia '01', código de cobro vCobro ('70'), valor pagado = VALOR_LIQUIDACION, usuario, SYSDATE). Error: 'Error al insertar <<DTLLE_RCBOS_CJA>> .<SQLERRM>'. | PRC_INSERTAR_DETALLE_RECIBO |
| RN-NEW-47 | Forma | directa | calculo | Concepto base del recibo (PSE): el concepto sale de LISTINSR (segundo ítem tras TOT) y su descripción de RETDESCCONCPTO. El valor base es v_valor_e = ROUND(VALOR_LIQUIDACION / (1 + V_IVA/100), 0). Se inserta en CNCPTOS_DTLLE_RCBOS (tipo 'P') y se reporta a tesorería con pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, v_valor_e). Error: 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .<SQLERRM>'. | PRC_CALCULAR_CONCEPTOS_RECIBO, PRC_INSERTAR_CONCEPTOS_RECIBO |
| RN-NEW-48 | Forma | directa | calculo | Concepto de IVA del recibo: valor = VALOR_LIQUIDACION - v_valor_e. Si es distinto de 0 se inserta en CNCPTOS_DTLLE_RCBOS con el concepto de LISTINSR (normalmente IVAS) y se informa a tesorería con det_concepto. Si el IVA calculado es 0 se muestra error y se detiene (MOSTRAR_MENSAJE con TRUE). | PRC_CALCULAR_CONCEPTOS_RECIBO, PRC_INSERTAR_CONCEPTOS_RECIBO |
| RN-NEW-49 | Forma | directa | persistencia | Relaciona el recibo en RLCION_RCBOS_CJA (compañía '40', número, 0, fecha, 0, VALOR_LIQUIDACION, 0, factura 0, usuario, SYSDATE, 'P', identificación y tipo de identificación del parámetro) y cierra la liquidación en Tronador con pk_inter_teso_sai_int.cerrar_liquidacion(Numero, P_CIA_TRO42, 'E', fecha 'YYYYMMDD HH24:MI:SS'). Errores: 'Error al insertar <<RLCION_RCBOS_CJA>> .<SQLERRM>' y 'Error al llamar procedimiento cerrar_liquidacion.<SQLERRM>'. | PRC_RELACIONAR_RECIBO |
| RN-NEW-50 | Forma | adaptada | auditoria | Al terminar el recibo se devuelve el número en NUMERO_LIQUIDACION y NUMERO_RECIBO (mismo valor); el mensaje informativo de pantalla no aplica. Se vuelve a consultar PLZAS para saber si la póliza efectiva (destino en TS) es de factura mensual. | PRC_REGISTRAR_FACTURACION_MENSUAL, PRC_GENERAR_RECIBO |
| RN-044 | Forma | directa | persistencia | Nota crédito por mayor valor pagado: si el concepto es MPV y el descuento > 0 y el descuento >= parámetro de facturación (PRMTRS_FCTRCN con COD_CIA=7 y CODIGO=1, DAT_NUM; 0 si falla la consulta), se inserta en NOTAS_CREDITO_CREAR (SECUENCIA SEQ_NC_IND.NEXTVAL, solicitud, liquidación, valor estudio SES_VLR_ESTDIO, mayor valor pagado TMP_VLOR_DESCTO, fecha radicación SES_FCHA_INGRSO, usuario, SYSDATE, estado 'P', sucursal). Error: 'Error al insertar en NOTAS_CREDITO_CREAR <SQLERRM>'. TIPO es 'DES' por defecto, así que solo aplica si el usuario cambia el concepto a MPV. | PRC_REGISTRAR_NOTA_CREDITO |
| RN-NEW-51 | Forma | directa | persistencia | Factura mensual con recibo: si la póliza es de factura mensual (POLIZA_MENSUAL = 'S') se inserta en FCTRCION_SLCTDES (solicitud, póliza, número recibo, 0, NULL, valor = base + IVA, NULL, 'N', 0, NULL, 0, base, IVA, usuario, SYSDATE) y en RELACION_FACTURAS_RCBOS (secuencia SEQ_REL_FCTRAS_RCBOS, factura 0, compañía '42', sucursal, recibo, póliza, SYSDATE, valor base+IVA, usuario, SYSDATE). Errores: 'Error al insertar en FCTRAS_SLCTDES <SQLERRM>' y 'Error al insertar en RELACION_FACTURAS_RCBOS <SQLERRM>'. | PRC_REGISTRAR_FACTURACION_MENSUAL |
| RN-NEW-52 | Forma | directa | persistencia | Liquidación en cero: cuando VALOR_LIQUIDACION no es > 0, no hay recibo, pero si la póliza es de factura mensual (se vuelve a consultar PLZAS para refrescar POLIZA_MENSUAL) se insertan registros en cero para el cierre mensual (SPPC 28/11/2020): FCTRCION_SLCTDES (solicitud, póliza, 0, 0, NULL, 0, null, 'S', 0, null, 0, 0, 0, usuario, SYSDATE) y RELACION_FACTURAS_RCBOS (factura 0, compañía '42', sucursal, recibo 0, póliza, SYSDATE, valor 0) seguido de COMMIT_FORM. Errores: 'Error al insertar en FCTRAS_SLCTDES <SQLERRM>' / 'Error al insertar en RELACION_FACTURAS_RCBOS <SQLERRM>' (se asigna a la variable Mensaje y se retorna). | PRC_REGISTRAR_FACTURACION_MENSUAL |
| RN-NEW-53 | Forma | adaptada | estado | Cuando la póliza efectiva es de factura mensual y hay recibo, verificar que existan los registros en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si falta alguno, ROLLBACK y devolver 9999 (INTERNO). Aplica en AC y en TS sin depender de variables de pantalla. | PRC_VERIFICAR_FACTURACION_MENSUAL |
| RN-NEW-54 | Forma | adaptada | auditoria | Tras generar el recibo, verificar que exista en RCBOS_CJA y que tenga detalle en DTLLES_RCBOS_CJA y conceptos en CNCPTOS_DTLLE_RCBOS; si falta alguno, ROLLBACK y devolver 3001 (INTERNO). La verificación debe comprobar filas reales, no solo MAX(). | PRC_VERIFICAR_RECIBO |
| RN-NEW-55 | Requerimiento | directa | persistencia | REEMPLAZA R-052. Condiciones para generar recibo y poblar NUMERO_LIQUIDACION/NUMERO_RECIBO (mismas del KEY-COMMIT): la novedad se ejecuta (0 en AC; 1024 o 1031 en TS), la liquidación es >= 1 (con interruptor 'S' siempre 0, no se llenan), la solicitud no es de tipo IN, y el recibo se genera bien: conexión Tronador (2001), secuencia de numeración en CG_REF_CODES dominio SECUENCIA por sucursal y cia INVESA (3001) y verificación de integridad del recibo (3001). Cualquier falla hace ROLLBACK de toda la novedad. Ambos campos traen el mismo número (NUMERACIONR.TRAE_SECUENCIA). Ruta de cobro no probada en DEV. | PRC_GENERAR_RECIBO |
| RN-NEW-56 | Requerimiento | directa | persistencia | REEMPLAZA R-047. Transaccionalidad: la ejecución exitosa (AC, 1024, 1031) consolida novedad, resultado definitivo, recibo, facturación y dirección con un único COMMIT final; ROLLBACK ante error. Los aplazamientos (1020/1021/1025) hacen COMMIT interno del resultado definitivo aplazado y un ROLLBACK posterior del consumidor no lo revierte. PK_INTER_TESO_SAI_INT no hace COMMIT propio. | PRC_EJECUTAR_AC, PRC_EJECUTAR_TS, PRC_EJECUTAR_APLAZAMIENTO, PRC_PROCESAR_NOVEDAD, PRC_EJECUTAR_BLINDADO |
| RN-NEW-57 | Forma | adaptada | estado | El cierre es un único COMMIT al final de la ejecución exitosa y ROLLBACK ante cualquier error; no hay COMMIT_FORM ni ACTIVAR_CONTROLES. Ver Q-048. | PRC_PROCESAR_NOVEDAD |
| RN-NEW-58 | Forma | adaptada | estado | Cualquier excepción no controlada hace ROLLBACK y devuelve 9999 (INTERNO) con mensaje saneado; nunca se propaga ni se expone SQLERRM. | PRC_SET_ERROR, PRC_LOG, PRC_EJECUTAR_BLINDADO |
| RN-NEW-59 | Requerimiento | directa | integracion | Error interno no controlado: la capa pública nunca propaga excepciones; ante cualquier excepción no controlada hace ROLLBACK y devuelve el resultado con código 9999 (estado ERROR, categoría INTERNO, HTTP 500). | PRC_EJECUTAR_BLINDADO, PRC_AMPLIACION_CANON, PRC_TRASLADO, PRC_EJECUTAR_NOVEDAD |
| RN-NEW-60 | Requerimiento | directa | calculo | Dos fuentes de IVA que deben mantenerse iguales: el estudio toma el IVA de IMPSTOS (concepto PSE, hoy 19/100) y el recibo separa base e IVA con PKG_OPERACION.FUN_VALOR_IVA (PRMTROS módulo 6, código 4, hoy 19). Si cambia el IVA deben actualizarse ambas. Con cobro, NUMERACIONR.TRAE_SECUENCIA consume la secuencia aunque haya ROLLBACK (huecos). | PRC_CARGAR_IVA_ESTUDIO, PRC_CALCULAR_CONCEPTOS_RECIBO |
| RN-NEW-61 | Requerimiento | directa | estado | Interruptor de cobro C_DESCONTAR_LIQUIDACION: constante del .pks, hoy 'S' (sin cobro). Cambiarlo a 'N' exige recompilar el paquete y definir/probar la ruta de cobro (sección 13); con 'N' se usan el concepto y el descuento enviados por el consumidor y se activa la dependencia de Tronador. Decisión de producción pendiente. | PRC_RESOLVER_DESCUENTO |
| RN-NEW-62 | Requerimiento | adaptada | auditoria | El paquete NO inserta en AUDTRIAS_SLCTDES, no recalcula SES_DEUDA por su cuenta ni sincroniza a Análisis Web: esos efectos los producen los triggers de BD (ACTUALIZA_PGO, TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de DIRECCIONES) al ejecutar el UPDATE. Debe verificarse que existan y estén habilitados. | PRC_PROCESAR_NOVEDAD |
| RN-NEW-63 | Requerimiento | adaptada | validacion_campo | Solo aplica con el interruptor en 'N' (hoy no aplica). Propuesta por defecto a confirmar en Gate 1: un descuento DES mayor al estudio se rechaza con 1009; los conceptos VPM y MPV no validan rangos de monto; el consumidor decide el descuento. | PRC_RESOLVER_DESCUENTO |
| RN-NEW-64 | Requerimiento | directa | validacion_campo | La parametrización de CDGOS_RSLTDS y la tarifa de estudio está poblada para la sucursal 2501; en otra sucursal debe existir su parametrización o las reglas de tarifa y aprobación no encontrarán datos. Los subcódigos 189, 190 y 191 deben existir como tipo '02' en CDGOS_RSLTDS suc 2501. | PRC_CARGAR_TARIFA_ESTUDIO |
| RN-NEW-65 | Requerimiento | directa | integracion | API pública PRC_AMPLIACION_CANON(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): fachada AC; fuerza TIPO_NOVEDAD='AC'. Comparte el blindaje transaccional (ROLLBACK + 9999). | PRC_AMPLIACION_CANON |
| RN-NEW-66 | Requerimiento | directa | integracion | API pública PRC_TRASLADO(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): fachada TS; fuerza TIPO_NOVEDAD='TS'. Comparte el blindaje transaccional (ROLLBACK + 9999). | PRC_TRASLADO |
| RN-NEW-67 | Requerimiento | directa | integracion | API pública PRC_EJECUTAR_NOVEDAD: variante para API REST que enruta a AC o TS según P_ENTRADA.TIPO_NOVEDAD y entrega el resultado en parámetros escalares OUT en este orden: P_CODIGO PLS_INTEGER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA, P_NUMERO_LIQUIDACION, P_NUMERO_RECIBO, P_VALOR_LIQUIDACION, P_VALOR_ESTUDIO, P_VALOR_DESCUENTO, P_TIPO_CONCEPTO. Recomendada para el consumo REST. Recibe el record T_ENTRADA, por lo que un consumidor solo con tipos SQL escalares necesita una fachada que arme el record. | PRC_EJECUTAR_NOVEDAD |
| RN-NEW-68 | Requerimiento | directa | integracion | Estructura de salida T_RESULTADO: CODIGO PLS_INTEGER (0 OK, >0 catálogo); ESTADO VARCHAR2(10) OK\|ERROR\|APLAZADO\|APROBADO (APROBADO solo en TS con 1031); CATEGORIA VARCHAR2(20) OK\|VALIDACION\|NO_ENCONTRADO\|CONFLICTO\|NOTIFICACION\|DEPENDENCIA\|INTERNO; MENSAJE VARCHAR2(500) saneado; REGLA VARCHAR2(12); NUMERO_LIQUIDACION y NUMERO_RECIBO NUMBER (mismo valor, solo si hay recibo); VALOR_LIQUIDACION, VALOR_ESTUDIO, VALOR_DESCUENTO NUMBER; TIPO_CONCEPTO VARCHAR2(3) DES\|VPM\|MPV\|NULL. Los campos de liquidación solo se llenan cuando la novedad se ejecuta (0 en AC; 1024 o 1031 en TS); en rechazos, aplazamientos y notificaciones vienen NULL. | PRC_SET_OK, PRC_SET_ERROR |
| RN-NEW-69 | Requerimiento | directa | integracion | Mapeo categoría -> HTTP sugerido y enrutamiento: OK 200, VALIDACION 400 (1009 -> 422), NO_ENCONTRADO 404, CONFLICTO 409, NOTIFICACION 409, DEPENDENCIA 503, INTERNO 500. El consumidor debe enrutar por CATEGORIA y no solo por ESTADO: las notificaciones 1022/1023 salen con ESTADO='ERROR' pero son 'notificar'; 1024 y 1031 son éxitos (OK, 200) aunque el estado sea APLAZADO/APROBADO; 1020/1021/1025 son CONFLICTO con estado APLAZADO (la novedad no se ejecutó). | FUN_CATEGORIA, PRC_EJECUTAR_NOVEDAD |
| RN-NEW-70 | Requerimiento | directa | integracion | Contrato JSON de salida de las novedades: parámetros del paquete mapeados a codigo, estado, categoria, mensaje, regla y el objeto liquidacion (valorEstudio, valorDescuento, tipoConcepto, valorLiquidacion, numeroLiquidacion, numeroRecibo), más correlacionId. El microservicio arma el JSON y traduce mismoGrupoEmpresarial (booleano) a 'S'/'N' porque BOOLEAN de PL/SQL no se enlaza por JDBC antes de Oracle 23c. | PRC_EJECUTAR_NOVEDAD |
| RN-NEW-71 | Requerimiento | directa | integracion | API pública PRC_CONSULTAR_INMOBILIARIA(P_POLIZA IN NUMBER, P_CODIGO OUT NUMBER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_INMOBILIARIA OUT VARCHAR2): consulta independiente de solo lectura para obtener el nombre de la inmobiliaria de una póliza colectiva. No usa el orquestador, no escribe en BD ni hace COMMIT/ROLLBACK y nunca propaga excepciones. Usa solo tipos SQL y se puede invocar directamente. | PRC_CONSULTAR_INMOBILIARIA |
| RN-NEW-72 | Requerimiento | directa | validacion_campo | Consulta de inmobiliaria, entrada: el número de póliza debe ser no nulo y mayor a cero. | PRC_VALIDAR_POLIZA_INMOBILIARIA |
| RN-NEW-73 | Requerimiento | directa | precondicion | Consulta de inmobiliaria: la póliza se busca en PLZAS; si no existe se devuelve no encontrado. | PRC_VALIDAR_POLIZA_INMOBILIARIA |
| RN-NEW-74 | Requerimiento | directa | validacion_campo | Consulta de inmobiliaria: solo se consulta la inmobiliaria de pólizas colectivas; si POL_TPOPLZA no es 'C' (p.ej. 'I' individual; dominio TIPOS_POLIZA en CG_REF_CODES: C=COLECTIVA, I=INDIVIDUAL) se rechaza. | PRC_VALIDAR_POLIZA_INMOBILIARIA |
| RN-NEW-75 | Requerimiento | directa | calculo | Consulta de inmobiliaria: la inmobiliaria es el tomador de la póliza colectiva (POL_PRS_TPO_IDNTFCCION / POL_PRS_NMRO_IDNTFCCION). El nombre sale de V_JURIDICOS.RAZON_SOCIAL; si el tomador no está ahí (persona natural) sale de PK_TERCEROS.F_NOMBRES (apellidos y nombres). Misma lógica de las vistas V_DATOS_POLIZA y VIEW_NVDDES_WEB_PLIZAS_NVDDES. Solo devuelve el nombre, no el documento del tomador. Sin nombre => no encontrado; con nombre => éxito con P_INMOBILIARIA. | PRC_OBTENER_NOMBRE_INMOBILIARIA |
| RN-NEW-76 | Requerimiento | directa | integracion | Consulta de inmobiliaria, éxito y error interno: éxito devuelve código 0 con mensaje 'Consulta ejecutada correctamente.'; cualquier excepción devuelve 9999 con 'Error interno consultando la inmobiliaria.'. PK_TERCEROS.F_NOMBRES usa PKG_API.PRC_RETORNA_NOMBRES que escribe en BD: en una sesión de solo lectura falla (ORA-01456) y los tomadores que no están en V_JURIDICOS devuelven 9999. | PRC_OBTENER_NOMBRE_INMOBILIARIA, PRC_CONSULTAR_INMOBILIARIA |
| RN-NEW-77 | Requerimiento | directa | integracion | Dependencias de datos y objetos externos del paquete: Tronador vía DB Link (PK_INTER_TESO_SAI_INT, VALIDA_CONTRON) solo con cobro; PK_TERCEROS.F_NOMBRES (nombre del tomador para 'ADMINISTRADO POR' del recibo; falla controlada => NULL, no bloquea) y PRC_VALIDAR_DIRECCION; NUMERACIONR.TRAE_SECUENCIA; ASIGNAR_ANALISTA_UNIDAD con ANLSTAS/UNDDES (reasigna analista según unidad y canon nuevo; no bloquea si falla); PRMTRS_FCTRCN/NOTAS_CREDITO_CREAR/SEQ_NC_IND (nota crédito MPV, solo con cobro). El paquete referencia 35 objetos del esquema ADMSISA más el sinónimo público DIVISION_POLITICAS. | PRC_REASIGNAR_ANALISTA, PRC_REGISTRAR_DOCUMENTO_TRONADOR |

### Reglas descartadas (30)

| Id | Descripción | Motivo |
|---|---|---|
| R-001 | Debe existir conexión con Tronador. SALIDA hace SELECT 'X' FROM VALIDA_CONTRON; si falla ejecuta LOGOUT. Si KEY-COMMIT recibe la excepción NO_CONEXION (ORA-03114) muestra el mensaje y sale de la forma con rollback total. | reemplazada por Q-050 (la conexión con Tronador se valida solo cuando hay cobro, código 2001) |
| R-002 | El punto de atención es obligatorio. KEY-COMMIT lo valida dos veces (antes de validar el estado de la póliza y antes de generar la liquidación) y también el WHEN-VALIDATE-ITEM de DATOS.REA_PUNTO_ATENCION. El punto de atención se usa luego como rea_punto_atencion al insertar el resultado provisional. | reemplazada por Q-002 (punto de atención con default '01'; 1002 solo como salvaguarda) |
| R-004 | AC y TS entran en la rama completa de KEY-COMMIT (conexión Tronador, punto de atención, póliza vigente, liquidación). Solo CTI y CDT toman la rama alterna que inserta en AUDTRIAS_SLCTDES. Además, las novedades GP, MV, IC y GL quedan fuera del bloque interno (estado/resultado provisional); AC y TS cumplen esa condición. | enrutamiento de ramas de KEY-COMMIT; la API ya enruta solo AC/TS (Q-009) |
| R-005 | En KEY-COMMIT AC y TS no entran en las ramas RI (CAMBIO_INQUILINO), AV (CAMBIO_ESTADO), AD/RC ni RE que asignan SES_TPO_SLCTUD; ese tipo lo asigna PRE-UPDATE (ver R-038). La documentación F3 dice 'No actualiza SES_TPO_SLCTUD', pero el código de PRE-UPDATE sí lo actualiza para AC y TS; gana el código. | describe ramas de otras novedades (RI, AV, AD, RC, RE) en las que AC/TS no entran; sin efecto de negocio |
| R-006 | Bandera GLOBAL.TERMINA_BIEN := 'S' para AC y TS: se fija al cambiar el tipo de novedad (WHEN-LIST-CHANGED), al entrar al bloque SES (WHEN-NEW-BLOCK-INSTANCE), al activar controles tras la consulta (POST-QUERY -> ACTIVAR_CONTROLES('S')) y al final de la rama de estado de KEY-COMMIT. Es la condición para generar el resultado provisional. | bandera GLOBAL.TERMINA_BIEN de pantalla; en la API el flujo de éxito/error lo da el código de resultado |
| R-010 | Canon de arrendamiento: si el valor es menor a 1 (incluye 0 y fracciones) se restaura el valor original de la consulta (TMP_VLR_CNON). Un canon entre 0 y 1 también cae aquí. | reemplazada por Q-017 (en AC el canon <= 0 se rechaza con 1005; ya no se restaura el valor anterior) |
| R-015 | Tras validar la cuota de administración se recalcula el estudio (CALCULAR_ESTUDIOS('S')) y el total (SUMATOTAL). A diferencia del canon, no reasigna analista. | duplicada de R-012 (el recálculo del estudio y total se ejecuta una sola vez en la API) |
| R-019 | La tasa de IVA se toma de la cadena :PARAMETER.P_IMPUESTOS (posición de 'IVA' + 48, 7 caracteres), cargada en PRE-FORM con IMPUESTOS.GenControl. Si no hay IVA, mensaje informativo con TRUE (detiene el flujo). | duplicada de Q-020 (el IVA del estudio se lee de IMPSTOS, no de la cadena P_IMPUESTOS; sin IVA => 9999 RN-39) |
| R-021 | Rama 1 del cálculo de la diferencia: EstudioOld = SES_VLR_ESTDIO (estudio acumulado). Cuando (Estudio - EstudioOld) supera al TMP_VLR_ESTDIOS vigente y SES_VLR_ESTDIO < Estudio: si la diferencia está entre 1 y 10 se ignora (TMP_VLR_ESTDIOS := 0). En otro caso depende de TIPO: VPM y DES restan el descuento; 'MVP' (en el código está escrito 'MVP', no 'MPV') no resta. Con TIPO = 'MPV' ninguna sub-rama aplica y TMP_VLR_ESTDIOS queda sin cambio. TIPO es 'DES' por defecto. | duplicada de Q-024 (el requerimiento define el estudio de la novedad como diferencia contra lo acumulado y el descuento se maneja aparte) |
| R-022 | Rama 2 del cálculo (cuando no aplica la rama 1): si TMP_VLR_ESTDIOS < (Estudio-EstudioOld) o liquida='S' (siempre cierto desde canon/cuota): (a) si SES_VLR_ESTDIO < Estudio: diferencia 1..10 -> 0, si no TMP_VLR_ESTDIOS := Estudio - EstudioOld (sin restar descuento); (b) si SES_VLR_ESTDIO >= Estudio y liquida='S' -> 0; (c) si TMP_VLR_ESTDIOS < 0 -> 0. Siempre termina con GLOBAL.VALOR_ESTUDIO := TMP_VLR_ESTDIOS. Cuando el canon sube pero el estudio no cambia de tarifa, no se cobra nuevo estudio. | duplicada de Q-024 (misma diferencia estudio total - acumulado, con 1..10 => 0 y nunca negativo) |
| R-025 | SUMATOTAL, concepto DES (descuento, valor por defecto de TIPO): liquidación = estudio de la novedad menos descuento. | reemplazada por Q-025 (liquidación negativa se rechaza con 1009) |
| R-028 | Descuento (TIPO='DES'): si el descuento es > 1 y no supera el estudio de la novedad (o la novedad es GL), se considera autorizado automáticamente (la llamada a AUTORIZACION está comentada y autor := true). Se registra el usuario del descuento SES_USRIO_DESC := NVL(GLOBAL.LOGON_USER, SES_USRIO), AUTORIZADO := 'TRUE' y VALOR_LIQUIDACION := -1 * descuento + TMP_VLR_ESTDIOS. La rama de 'No se encuentra autorizado' es inalcanzable. Un descuento mayor que el estudio de la novedad con TIPO DES y no GL no dispara error en este trigger (el mensaje del descuento mayor al estudio solo existe para GL). | reemplazada por Q-026 (con el interruptor en 'S' concepto DES y descuento = estudio de la novedad) |
| R-029 | Descuento no-GL: si el descuento es nulo o <= 0 se establece a 0 (autocorrección). Un descuento entre 0 y 1 (cuando el primer IF no aplica por ser <= 1) queda tal cual. Al final siempre se ejecuta SUMATOTAL. | duplicada de Q-007 (descuento nulo o <= 0 se normaliza a 0) |
| R-030 | Cambiar el concepto TIPO (WHEN-VALIDATE-ITEM de SES.TIPO) solo recalcula el total con SUMATOTAL; las validaciones previas de descuento 1..100 están comentadas (proyecto de facturación electrónica, SPPC 22/11/2020). | evento de pantalla al cambiar el concepto; en la API el concepto lo fija Q-026 o lo envía el consumidor |
| R-033 | Efecto del traslado sobre :ESTADO: al validar la póliza destino, :ESTADO se sobrescribe con el estado de la nueva póliza. KEY-COMMIT evalúa R-003 con ese :ESTADO, es decir con el de la póliza destino y no el de la original. | efecto colateral de la variable :ESTADO de pantalla; conflicto: la forma evalúa R-003 con la póliza destino, el requerimiento evalúa 1003 sobre la póliza origen (Q-013) y 1008 sobre la destino |
| R-034 | El botón L_POLIZA solo abre la LOV CGFK$SES_SES_NMRO_PLZA (pólizas de la sucursal) si la novedad es TS; si no, informa que el campo no se puede actualizar. SES_NMRO_PLZA solo es editable en TS. | botón y LOV de pantalla |
| R-035 | Campos editables por novedad (ACTIVAR_CONTROLES): AC habilita canon, cuota de administración y descuento; TS habilita además el número de póliza. TMP_VLR_ESTDIOS queda deshabilitado en ambas, el resto de campos de SES (tipo/destino inmueble, clase póliza) queda solo lectura, y el bloque ARR no permite insertar ni cambiar identificación. | habilitar o deshabilitar campos de pantalla; en la API los campos aplicables están en la tabla de parámetros |
| R-037 | Si GLOBAL.SES_NMRO_PLZA es 0, se asigna con la póliza actual de la solicitud (para TS, la póliza destino ya digitada). | variable GLOBAL de pantalla |
| R-047 | Resultado provisional: si la novedad no es GP/MV/IC/GL, GLOBAL.SIN_RESULTADO = 'N' y GLOBAL.TERMINA_BIEN = 'S', se hace COMMIT y se ejecuta DAR_RESULTADO_PROVISIONAL(:FECHA). La documentación F3 dice que siempre se genera; el código lo condiciona a GLOBAL.SIN_RESULTADO = 'N'. Esa variable no se asigna en el paquete ni en las unidades extraídas (se asume que viene de la forma que llama). | reemplazada por Q-048 (resultado definitivo y transacción única en lugar del resultado provisional con COMMIT intermedio) |
| R-052 | No se genera recibo/liquidación cuando el tipo de solicitud actual es IN (Inducción). | reemplazada por Q-051 (condiciones para generar recibo, incluida la exclusión de tipo IN) |
| R-069 | Validaciones de descuento sobre el valor del estudio y del valor de la liquidación en TMP_VLR_ESTDIOS (RN-010) y VALIDAR_ESTADO no aplican a AC/TS porque TMP_VLR_ESTDIOS está deshabilitado (ACTIVAR_CONTROLES): solo es editable para MV, IC y GP; en AC/TS lo calcula el sistema. | campo deshabilitado de pantalla; el estudio de la novedad lo calcula el paquete |
| R-070 | Bloque comentado: en KEY-COMMIT existe una rama antigua (comentada con /* */) que validaba Estudio - Descuento (descuento que generaba liquidación entre 1 y 100 con CLEAR_FORM, liquidación en 0 con descuento, etc.) y que ya no aplica; se reemplazó por el proyecto de facturación electrónica (SPPC 28/11/2020). Y el bloque comentado de actualización de correo electrónico del arrendatario en KEY-COMMIT (movido a POST-INSERT del bloque ARR, SPPC 08/02/2021) tampoco se ejecuta. | no vigente: código comentado y reemplazado por el proyecto de facturación electrónica |
| Q-013 | La póliza actual (origen) debe estar vigente (V/R/T) y existir; código de resultado para la precondición común de póliza. | duplicada de R-003 (el código de resultado 1003 se aplica al implementar R-003) |
| Q-019 | Debe existir tarifa de estudio en VLRES_ESTDIO_INVSA para la base calculada (por sucursal, compañía y rango). Con las tarifas de DEV no hay tarifa entre 27 y 200.000, por lo que una base en ese rango se rechaza. | duplicada de R-018 (R-018 adaptada ya rechaza con 1011 cuando no hay tarifa) |
| Q-021 | Fórmula del estudio total: indicador 'S' = porcentaje sobre la base más IVA; indicador 'N' = valor fijo de la tarifa. La tasa de IVA se maneja como fracción (0,19) en una variable NUMBER(5,2), igual que la forma. La columna VEI_PRCNTJE_IVA no se usa. | duplicada de R-020 (misma fórmula; tasa de IVA como fracción 0,19 en NUMBER(5,2)) |
| Q-023 | Las solicitudes de tipo IN, IP, PR y AJ no generan estudio: el estudio de la novedad es 0. | duplicada de R-016 |
| Q-035 | La póliza destino debe indicarse y existir en PLZAS. | duplicada de R-031 (el código 1007 se aplica al implementar R-031) |
| Q-036 | La póliza destino debe estar vigente (estado V o T; R no es aceptada). | duplicada de R-032 (el código 1008 se aplica al implementar R-032) |
| Q-053 | Facturación mensual: si la póliza efectiva (destino en TS, actual en AC) tiene POL_FCTRA_MNSUAL='S' se inserta en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS (secuencia SEQ_REL_FCTRAS_RCBOS): con el recibo y su valor si hubo cobro, o con valores en 0 si no lo hubo (registro para el cierre mensual). Un fallo termina en error interno. | duplicada de R-063 (y R-065 para el caso con liquidación en cero) |
| Q-071 | Efecto en BD de la novedad exitosa sobre SLCTDES_ESTDIOS (misma secuencia del PRE-UPDATE de la forma): SES_TPO_SLCTUD = tipo de la novedad salvo PR, IN, IP, AJ; SES_VLR_ESTDIO + estudio de la novedad; SES_VLOR_DESCTO + descuento solo si el concepto es DES; SES_UAR 'N' si nulo; SES_USRIO y SES_FCHA_ACTLZCION con usuario y fecha de la novedad. Con el interruptor 'S' estudio y descuento suben lo mismo, el saldo no cambia y no hay deuda. Ejemplo: estudio acumulado 151.725, canon 2.600.000, cuota 0 => base 2.600.000, estudio total 154.700, novedad 2.975, descuento 2.975, liquidación 0, sin recibo, SES_DEUDA 'N'. | duplicada de R-046 (y de R-038, R-041, R-042, R-043, R-045 que detallan las columnas persistidas) |

---

## 5. Códigos de resultado

| Código | Constante | Categoría | HTTP | Reglas | Significado |
|---|---|---|---|---|---|
| 0 | C_OK | OK | 200 | RN-NEW-36, RN-NEW-68, RN-NEW-76 | Operacion ejecutada correctamente. |
| 1001 | C_ERR_SOLICITUD_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-07, RN-NEW-09 | Solicitud nula o inexistente en SLCTDES_ESTDIOS. |
| 1002 | C_ERR_PUNTO_ATENCION_NULO | VALIDACION | 400 | RN-02 | Salvaguarda: punto de atencion nulo tras el paso 0; no se emite en uso normal. |
| 1003 | C_ERR_POLIZA_NO_VIGENTE | CONFLICTO | 409 | RN-003 | La poliza actual no esta vigente (V, R, T). |
| 1004 | C_ERR_AC_CAMBIO_POLIZA | VALIDACION | 400 | RN-NEW-11 | AC no permite cambiar de poliza. |
| 1005 | C_ERR_CANON_OBLIGATORIO | VALIDACION | 400 | RN-06, RN-006, RN-NEW-07 | En AC el canon es obligatorio y mayor a cero. |
| 1007 | C_ERR_POLIZA_DESTINO | VALIDACION | 400 | RN-016, RN-NEW-07 | Poliza destino nula o inexistente (TS). |
| 1008 | C_ERR_POLIZA_DESTINO_NO_VIGENTE | CONFLICTO | 409 | RN-017 | La poliza destino no esta vigente (V, T). |
| 1009 | C_ERR_LIQUIDACION_NEGATIVA | VALIDACION | 422 | RN-41, RN-NEW-63 | Liquidacion (estudio - descuento) negativa; solo alcanzable con interruptor 'N'. |
| 1010 | C_ERR_SIN_ARRENDATARIOS | CONFLICTO | 409 | RN-NEW-20, RN-NEW-34 | La solicitud no tiene arrendatarios vigentes o alguno sin tipo de arrendatario. |
| 1011 | C_ERR_SIN_TARIFA_ESTUDIO | CONFLICTO | 409 | RN-39-TAR, RN-NEW-14, RN-NEW-64 | No existe valor estipulado de estudio para la base (RN-39). |
| 1012 | C_ERR_PARAMETRO_INVALIDO | VALIDACION | 400 | RN-NEW-03, RN-NEW-08, RN-GRP, RN-NEW-72 | Tipo de novedad no soportado, indicador de grupo invalido, sin conversion Tronador o poliza de consulta invalida. |
| 1013 | C_ERR_SIN_RESULTADO_PREVIO | CONFLICTO | 409 | RN-NEW-10 | La solicitud no tiene resultado de estudio previo. |
| 1014 | C_ERR_DIRECCION_FORMATO | VALIDACION | 400 | RN-NEW-21 | Direccion urbana no cumple estandarizacion (TS). |
| 1015 | C_ERR_DIVPOL_INVALIDO | VALIDACION | 400 | RN-NEW-07, RN-NEW-21 | Ciudad (DIVPOL_CODIGO) inexistente o ausente cuando llega DIRECCION (TS). |
| 1017 | C_ERR_TS_NO_APROBADA | CONFLICTO | 409 | RN-APR | El resultado del estudio no permite el traslado (RN-APR). |
| 1018 | C_ERR_RADICACION_VENCIDA | CONFLICTO | 409 | RN-RAD | La radicacion supera 3 meses. |
| 1019 | C_ERR_MAX_TRASLADOS | CONFLICTO | 409 | RN-TRA | La solicitud ya tiene 2 traslados completados. |
| 1020 | C_APLZ_INCREMENTO_20 | CONFLICTO | 409 | RN-20-AC, RN-20-TS | Incremento mayor al 20%: no se ejecuta, se aplaza 02-190 (estado APLAZADO). |
| 1021 | C_APLZ_LMI | CONFLICTO | 409 | RN-LMI | Limite de indemnizacion > 0 en TS: se aplaza 02-191 (estado APLAZADO). |
| 1022 | C_NTF_POLIZA_INMOBILIARIA | NOTIFICACION | 409 | RN-INM | Poliza origen 483: notificar a la inmobiliaria; sin escritura (estado ERROR). |
| 1023 | C_NTF_POLIZA_BROKER | NOTIFICACION | 409 | RN-BRK | Poliza origen de broker: notificar al broker; sin escritura (estado ERROR). |
| 1024 | C_APLZ_TRASLADO_EJECUTADO | OK | 200 | RN-TS-OK | Traslado ejecutado con resultado 02-189 (estado APLAZADO, categoria OK). |
| 1025 | C_APLZ_INCREMENTO_LMI | CONFLICTO | 409 | RN-20-LMI | Incremento > 20% y LMI > 0: se aplaza 02-190 + 02-191. |
| 1026 | C_ERR_AC_NO_APROBADA | CONFLICTO | 409 | RN-AC-APR | AC exige ultimo resultado aprobado tipo 01. |
| 1027 | C_ERR_SOLICITUD_ASEGURADA | CONFLICTO | 409 | RN-ASG | La solicitud ya esta asegurada como riesgo vigente. |
| 1028 | C_ERR_POLIZA_CONSULTA_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-73 | Consulta de inmobiliaria: la poliza no existe. |
| 1029 | C_ERR_SIN_INMOBILIARIA | NO_ENCONTRADO | 404 | RN-NEW-75 | La poliza no tiene inmobiliaria con nombre registrado. |
| 1030 | C_ERR_POLIZA_NO_COLECTIVA | VALIDACION | 400 | RN-NEW-74 | Consulta de inmobiliaria: la poliza no es colectiva. |
| 1031 | C_OK_TRASLADO_CONSERVA | OK | 200 | RN-TS-GRP | Traslado ejecutado conservando el resultado vigente (estado APROBADO si 01, APLAZADO si 02). |
| 2001 | C_ERR_TRONADOR_NO_DISPONIBLE | DEPENDENCIA | 503 | RN-01 | Conexion con Tronador caida (ORA-03114 / VALIDA_CONTRON) con cobro. |
| 3001 | C_ERR_RECIBO_INCONSISTENTE | INTERNO | 500 | RN-NEW-40, RN-NEW-41, RN-NEW-48, RN-NEW-54, RN-NEW-55 | Fallo de numeracion/secuencia, concepto IVA ausente o recibo sin detalle o conceptos. |
| 9999 | C_ERR_INTERNO | INTERNO | 500 | RN-39-IVA, RN-NEW-35, RN-NEW-53, RN-NEW-58, RN-NEW-59, RN-NEW-76 | Excepcion no controlada, IVA de estudio no configurado, fallo de insercion de resultado, facturacion mensual incompleta. |

---

## 6. Diagramas de funcionamiento

### `PRC_AMPLIACION_CANON`

```mermaid
flowchart TD
    PRC_AMPLIACION_CANON --> PRC_EJECUTAR_BLINDADO
    PRC_EJECUTAR_BLINDADO --> PRC_PROCESAR_NOVEDAD
    PRC_EJECUTAR_BLINDADO --> PRC_SET_ERROR
    PRC_EJECUTAR_BLINDADO --> PRC_LOG
    PRC_PROCESAR_NOVEDAD --> PRC_RESOLVER_PARAMETROS_AMBIENTE
    PRC_PROCESAR_NOVEDAD --> PRC_CARGAR_SOLICITUD
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_ASEGURABILIDAD
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_RESULTADO_PREVIO
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_POLIZA_VIGENTE
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_AC
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_TS
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_ARRENDATARIOS
    PRC_PROCESAR_NOVEDAD --> PRC_CONSOLIDAR_APLAZAMIENTO
    PRC_PROCESAR_NOVEDAD --> PRC_DETERMINAR_RESULTADO_TS
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_APLAZAMIENTO
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_AC
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_TS
    PRC_SET_ERROR --> FUN_CATEGORIA
    PRC_SET_ERROR --> FUN_MENSAJE_CODIGO
    PRC_SET_ERROR --> PRC_LOG
```

### `PRC_TRASLADO`

```mermaid
flowchart TD
    PRC_TRASLADO --> PRC_EJECUTAR_BLINDADO
    PRC_EJECUTAR_BLINDADO --> PRC_PROCESAR_NOVEDAD
    PRC_EJECUTAR_BLINDADO --> PRC_SET_ERROR
    PRC_EJECUTAR_BLINDADO --> PRC_LOG
    PRC_PROCESAR_NOVEDAD --> PRC_RESOLVER_PARAMETROS_AMBIENTE
    PRC_PROCESAR_NOVEDAD --> PRC_CARGAR_SOLICITUD
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_ASEGURABILIDAD
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_RESULTADO_PREVIO
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_POLIZA_VIGENTE
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_AC
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_TS
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_ARRENDATARIOS
    PRC_PROCESAR_NOVEDAD --> PRC_CONSOLIDAR_APLAZAMIENTO
    PRC_PROCESAR_NOVEDAD --> PRC_DETERMINAR_RESULTADO_TS
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_APLAZAMIENTO
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_AC
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_TS
    PRC_SET_ERROR --> FUN_CATEGORIA
    PRC_SET_ERROR --> FUN_MENSAJE_CODIGO
    PRC_SET_ERROR --> PRC_LOG
```

### `PRC_EJECUTAR_NOVEDAD`

```mermaid
flowchart TD
    PRC_EJECUTAR_NOVEDAD --> PRC_EJECUTAR_BLINDADO
    PRC_EJECUTAR_BLINDADO --> PRC_PROCESAR_NOVEDAD
    PRC_EJECUTAR_BLINDADO --> PRC_SET_ERROR
    PRC_EJECUTAR_BLINDADO --> PRC_LOG
    PRC_PROCESAR_NOVEDAD --> PRC_RESOLVER_PARAMETROS_AMBIENTE
    PRC_PROCESAR_NOVEDAD --> PRC_CARGAR_SOLICITUD
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_ASEGURABILIDAD
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_RESULTADO_PREVIO
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_POLIZA_VIGENTE
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_AC
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_TS
    PRC_PROCESAR_NOVEDAD --> PRC_VALIDAR_ARRENDATARIOS
    PRC_PROCESAR_NOVEDAD --> PRC_CONSOLIDAR_APLAZAMIENTO
    PRC_PROCESAR_NOVEDAD --> PRC_DETERMINAR_RESULTADO_TS
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_APLAZAMIENTO
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_AC
    PRC_PROCESAR_NOVEDAD --> PRC_EJECUTAR_TS
    PRC_SET_ERROR --> FUN_CATEGORIA
    PRC_SET_ERROR --> FUN_MENSAJE_CODIGO
    PRC_SET_ERROR --> PRC_LOG
```

### `PRC_CONSULTAR_INMOBILIARIA`

```mermaid
flowchart TD
    PRC_CONSULTAR_INMOBILIARIA --> PRC_VALIDAR_POLIZA_INMOBILIARIA
    PRC_CONSULTAR_INMOBILIARIA --> PRC_OBTENER_NOMBRE_INMOBILIARIA
    PRC_CONSULTAR_INMOBILIARIA --> PRC_SET_ERROR
    PRC_CONSULTAR_INMOBILIARIA --> PRC_LOG
    PRC_VALIDAR_POLIZA_INMOBILIARIA --> PRC_SET_ERROR
    PRC_OBTENER_NOMBRE_INMOBILIARIA --> PRC_SET_ERROR
    PRC_OBTENER_NOMBRE_INMOBILIARIA --> PRC_SET_OK
    PRC_OBTENER_NOMBRE_INMOBILIARIA --> PRC_LOG
    PRC_SET_ERROR --> FUN_CATEGORIA
    PRC_SET_ERROR --> FUN_MENSAJE_CODIGO
    PRC_SET_ERROR --> PRC_LOG
    PRC_SET_OK --> FUN_CATEGORIA
    PRC_SET_OK --> FUN_MENSAJE_CODIGO
```


---

## 7. Dependencias

**Tablas que escribe:** CNCPTOS_DTLLE_RCBOS, DTLLES_RCBOS_CJA, FCTRCION_SLCTDES, NOTAS_CREDITO_CREAR, RCBOS_CJA, RCBOS_CJA_NRCION, RELACION_FACTURAS_RCBOS, RLCION_RCBOS_CJA, RSLTDOS_ARRNDTRIOS, RSLTDO_ESTDIO, SLCTDES_ESTDIOS

**Tablas que lee:** ANLSTAS, ARRNDTRIOS, AUDTRIAS_SLCTDES, CDGOS_RSLTDS, CG_REF_CODES, CNCPTOS_DTLLE_RCBOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS, CNVRSION_TRNDOR, DIRECCIONES, DIVISION_POLITICAS, DTLLES_RCBOS_CJA, FCTRCION_SLCTDES, IMPSTOS, PLZAS, PRMTROS, PRMTRS_FCTRCN, RCBOS_CJA, RCBOS_CJA_NRCION, RELACION_FACTURAS_RCBOS, RSGOS_VGNTES, RSLTDOS_ARRNDTRIOS, RSLTDO_ESTDIO, SLCTDES_ESTDIOS, UNDDES, VALIDA_CONTRON, VLRES_ESTDIO_INVSA, V_JURIDICOS

| Rutina externa | Firma |
|---|---|
| `NUMERACIONR.TRAE_SECUENCIA` | `(COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO IN VARCHAR2, SECUENCIA IN VARCHAR2, VALOR OUT NUMBER) [sobrecarga 2 agrega NRECIBO IN NUMBER]` |
| `PKG_OPERACION.FUN_VALOR_IVA` | `() RETURN NUMBER` |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | `(V_NUM_LIQUIDACION IN NUMBER, V_COD_CIA IN NUMBER, V_SUB_TIPO_ORD IN VARCHAR2, V_FECHA_SATELITE IN VARCHAR2)` |
| `PK_INTER_TESO_SAI_INT.DET_CONCEPTO` | `(V_NUM_LIQUIDACION IN NUMBER, V_COD_CPTO_COB_PAG IN VARCHAR2, V_CONCEPTO_IMPUESTO IN VARCHAR2, V_DESC_IMPTO IN VARCHAR2, V_VALOR_MOVIMIENTO IN NUMBER)` |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | `(V_NUM_LIQUIDACION IN VARCHAR2, V_COD_CIA IN NUMBER, V_SUB_TIPO_ORD IN VARCHAR2, V_COD_BENEF IN NUMBER, V_TDOC_TERCERO IN VARCHAR2, V_COD_ACT_BENEF IN NUMBER, V_VALOR_TOTAL_LIQUIDACION IN NUMBER, V_CPTO_TESO IN VARCHAR2, V_COD_OFIC_CONTAB IN NUMBER, V_DESCRIPCION113 IN VARCHAR2, V_TEXTO113 IN VARCHAR2, V_NUMERO_POLIZA IN VARCHAR2, V_COBRADOR IN VARCHAR2)` |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | `(V_NUM_LIQUIDACION IN NUMBER, V_COD_CPTO_COB_PAG IN VARCHAR2, V_DESC_CPTO IN VARCHAR2, V_VALOR_TOTAL_CONCEPTO IN NUMBER)` |
| `PK_TERCEROS.F_NOMBRES` | `(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2` |
| `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | `(P_DIRECCION IN VARCHAR2, P_DIRECCION_ESTANDAR OUT VARCHAR2, P_MENSAJE_SALIDA OUT VARCHAR2, P_CODIGO_SALIDA OUT NUMBER)` |
| `ASIGNAR_ANALISTA_UNIDAD` | `(NMRO_SOLICITUD IN NUMBER, UNIDAD IN VARCHAR2, CANON IN NUMBER, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2) RETURN VARCHAR2` |

**Secuencias:** SEQ_NC_IND, SEQ_REL_FCTRAS_RCBOS

---

## 8. Decisiones y aspectos a tener en cuenta

### Decisiones del aprobador

- DA-03: trazabilidad
- DA-04: numeración del recibo y SQL dinámico
- DA-05: sin procedimientos fuera del diseño
- DA-06: oficina y ciudad (PRMTROS)
- DA-07: secuencia de numeración del recibo (CG_REF_CODES, dominio SECUENCIA)
- DA-08: concepto de tesorería (CG_REF_CODES, dominio CONCEP_TESORERIA)
- DA-09: clase y ramo de la póliza (PLZAS)
- DA-10: consulta exacta del IVA del estudio (corrige y reemplaza el detalle de DA-01)
- DA-11: sucursal por defecto
- DA-12: IVA del recibo
- DA-13: el requerimiento prevalece
- DA-14: API pública (requerimiento, secciones 2 y 11)
- DA-15: fuente del límite de indemnización (LMI)
- DA-16: conteo de traslados completados
- DA-17: catálogo de resultados y subcódigos

### Decisiones abiertas del diseño (17)

| Id | Pregunta | Propuesta | Reglas |
|---|---|---|---|
| D-01 | Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (9999) y liquidacion negativa (1009). La tabla 4.2 pone el 20% antes, pero el orquestador (RN-NEW-01) lo evalua despues de la validacion especifica. | Marcar el incremento al validar y resolver el aplazamiento tras la validacion completa, como en TS (RN-NEW-22): un rechazo prevalece sobre el aplazamiento. | RN-20-AC, RN-NEW-01, RN-NEW-22 |
| D-02 | Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018, 1019, 1026, 1027, 1014 y 1015. | 1007, 1014, 1015 VALIDACION 400; 1013, 1018, 1019, 1026, 1027 CONFLICTO 409, segun el catalogo de codigos de este diseno. | RN-016, RN-NEW-10, RN-RAD, RN-TRA, RN-AC-APR, RN-ASG, RN-NEW-21 |
| D-03 | Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES), TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de historial de DIRECCIONES. Ademas, el UPDATE a SES_TPO_SLCTUD='RE' del reestudio dispara auditoria con el tipo 'RE' antes del UPDATE final de la novedad. | Confirmar que existen y estan habilitados, y que la fila de auditoria con tipo 'RE' es el comportamiento esperado (el paquete no inserta en AUDTRIAS_SLCTDES). | RN-NEW-62, RN-NEW-32, RN-045, RN-NEW-31 |
| D-04 | Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, observacion, marca D/P, analista) y el tipo del arrendatario principal que decide 01/02. | Verificar contra la base y el pack_index antes de generar el cuerpo; el diseno asume una fila por subcodigo en RSLTDO_ESTDIO y una fila por arrendatario en RSLTDOS_ARRNDTRIOS. | RN-NEW-32, RN-NEW-36, RN-NEW-37, RN-TS-GRP |
| D-05 | Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al estudio rechaza (1009) o deja saldo a favor, y si VPM/MPV validan rangos. La ruta de cobro no esta probada. | Rechazar con 1009, no validar rangos de VPM/MPV y que el consumidor decida el descuento; dejar el interruptor en 'S' hasta definirlo. | RN-NEW-61, RN-NEW-63, RN-41 |
| D-06 | Fuente del limite de indemnizacion (LMI > 0) del requerimiento (DA-15). | Usar SLCTDES_ESTDIOS.SES_LMTE_INDMNZCON leida en PRC_CARGAR_SOLICITUD; negocio debe confirmar la columna. | RN-LMI, RN-20-LMI |
| D-07 | Conteo de traslados completados (DA-16): supuesto sin confirmar. | Contar filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud, excluyendo SLC_NMRO_PLZA = 999, y rechazar con 1019 si son >= 2. | RN-TRA |
| D-08 | ASIGNAR_ANALISTA_UNIDAD necesita el codigo de unidad (GLOBAL.CODIGO_UNIDAD), que no es un dato de la entrada. | Derivar la unidad del analista actual de la solicitud con ANLSTAS/UNDDES; si falla o no hay unidad, conservar el analista actual sin bloquear. | RN-NEW-16, RN-NEW-77 |
| D-09 | USUARIO nulo: el requerimiento lo marca obligatorio pero sin codigo de rechazo. | Rechazar con 1012 en PRC_APLICAR_DEFAULTS_FIJOS porque alimenta auditoria y recibo. | RN-NEW-07 |
| D-10 | Las convenciones piden una operacion publica de solo validar; DA-13/DA-14 fijan cuatro puntos de entrada sin ella. | Prevalece el requerimiento: no se expone operacion de solo validar; la validacion previa a escribir ocurre dentro de PRC_PROCESAR_NOVEDAD. | RN-NEW-65, RN-NEW-66, RN-NEW-67, RN-NEW-71 |
| D-11 | Codigo para DIVPOL_CODIGO ausente cuando llega DIRECCION (confianza media del catalogo). | Usar 1015 (VALIDACION). | RN-NEW-07, RN-NEW-21 |
| D-12 | NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACION.FUN_VALOR_IVA se asumen objetos de base de datos sin confirmar contra la base; NUMERACIONR consume la secuencia aunque haya ROLLBACK (huecos). | Confirmar existencia, firmas y permisos; aceptar los huecos de numeracion. | RN-NEW-40, RN-NEW-45, RN-01, RN-NEW-16, RN-NEW-60 |
| D-13 | Las dos fuentes de IVA (IMPSTOS para el estudio y PRMTROS modulo 6 codigo 4 via FUN_VALOR_IVA para el recibo) pueden divergir. | No validar igualdad en el paquete; control de configuracion fuera del codigo. | RN-NEW-60, RN-39-IVA |
| D-14 | Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_DEFAULT del requerimiento; el valor de ENTRADA CLASE/RAMO podria cambiar el filtro de PLZAS. | Usar CLASE y RAMO de la entrada (ya con default) como filtro de PLZAS, sin constantes duplicadas. | RN-NEW-02, RN-003, RN-016 |
| D-15 | Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene categoria OK. La forma no distingue estados; el contrato exige enrutar por CATEGORIA. | Mantener FUN_CATEGORIA devolviendo OK para 1024 y 1031 y documentar que 1022/1023 salen con estado ERROR y categoria NOTIFICACION. | RN-NEW-69, RN-TS-GRP, RN-TS-OK |
| D-16 | Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0 para IN/IP/PR/AJ. | Mantener la condicion de PRC_GENERAR_RECIBO sobre SES_TPO_SLCTUD <> 'IN' como en la forma. | RN-NEW-39, RN-NEW-55, RN-NEW-13 |
| D-21 | Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el paquete no las calcula (DA-01). Negocio debe confirmar si un recibo de estudio las lleva. | No calcularlas; el recibo solo separa base PSE e IVA IVAS. | RN-NEW-19, RN-041-OTRO, RN-NEW-47, RN-NEW-48 |

---

## 9. Estado de verificación

| Comprobación | Hallazgos | Estado |
|---|---|---|
| Estructura | 0 | OK |
| Dependencias | 0 | OK |
| Cobertura de escritura | 0 | OK |
| Campos de contexto y entrada | 0 | OK |
| Trazabilidad | 0 | OK |
| Granularidad | 0 | OK |
| Orden de definición | 0 | OK |
| Transacción | 0 | OK |
| Estilo y seguridad | 0 | OK |
| Existencia en base de datos | 0 | OK |
| Sondeo de consultas en la base | 0 | OK |
| Compilación en Oracle | - | NO VERIFICADA (sin esquema de desarrollo configurado) |
