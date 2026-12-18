# Brief de la sección 1: ADMSISA.PKG_LQDCN_SNSTROS

## Decisiones del aprobador (PREVALECEN sobre el catálogo y las propuestas)

Estas decisiones prevalecen sobre el catálogo y sobre las propuestas del diseño cuando se contradicen. Origen: revisión
del Gate 1 (2026-11-17).

### DA-01: este paquete es dueño de la lógica de liquidación y aumentos
- `PKG_LQDCN_SNSTROS` (nombre provisional) es dueño de `PR_ENVIA_LIQUIDACION`, `PR_CAMBIA_LIQUIDACION`, `FU_BORRA_LIQ`,
  `FU_BORRA_AMNTOS`, `PR_BORRA_VALOR`, `VALIDAR_CUOTA` y `VALIDA_CNCPTO_SIN`. Sus reglas son R-G1-034 a R-G1-048 y
  R-G1-069 a R-G1-074.
- El paquete de registro (`PKG_RGSTRO_SNSTROS`) los invoca; por eso deben ser procedimientos públicos con firma estable.
  El paquete de registro no reimplementa esta lógica.
- Las reglas que decidían cuándo invocarlos en la forma original (R-G1-040, R-G1-041, R-G1-036 y R-G1-069) siguen aquí
  como reglas de este paquete; registro conserva solo la invocación.

### DA-05: el cambio de seguro devuelve su resultado (corrección de `PR_CAMBIO_SEGURO`)
- En la forma `PR_CAMBIO_SEGURO` nunca asigna su parámetro `MENSAJE1`; el llamador recibe siempre NULL e iguala el valor
  constituido y el asegurado al avisado aunque el cambio se haya rechazado con tipo 'E'.
- En este paquete el cambio de seguro devuelve éxito o error con mensaje. La igualación (R-G1-006) solo ocurre si termina sin
  error; con error se devuelve el rechazo (R-G1-021) y no se iguala nada. Reglas ajustadas: R-G1-027, R-G1-006 y R-G1-021.

### DA-06: `VALIDA_CNCPTO_SIN` no se implementa (H-06)
- Se replica lo que hace hoy la forma: nunca inserta el concepto '01' de relleno (R-G1-035 descartada; R-G1-036 solo invoca
  `VALIDAR_CUOTA`). Evidencia: 5.947 de 198.637 aumentos '02' de los últimos 24 meses (3,0%) no tienen '01' el mismo día.

### DA-08: usuario de entrada (H-23)
- El usuario que se guarda es el de entrada y no `USER` de la base (R-G1-068).

### H-13 y deducibles
- `VPR_VLOR_BSE` (recuperación mensual) y `VPR_VLOR_BASE` son columnas distintas. Deducibles: pendiente de decisión (ver la
  revisión de Gate 1, sección 6). Afecta R-G1-053, R-G1-054, R-G1-067 y R-G1-068.

### DA-13: los deducibles no se implementan (H-13)
- `DEDUCIBLES` devuelve 0 para todos los amparos que la forma admite y la consulta de `INSERTA_CONCEPTO_DEDUCIBLE` de la forma no
  coincide con ningún concepto, así que hoy no producen nada. Quedan descartadas R-G1-053, R-G1-067 y R-G1-068.
- El valor a liquidar es `MENOR_VLOR` sin deducible. R-G1-054 se conserva: al generar la liquidación se rechaza si `MENOR_VLOR <= 0`
  con el mensaje original; al cambiarla no se rechaza.
- No hay que cargar `DEDUCIBLES` ni `INSERTA_CONCEPTO_DEDUCIBLE` en el diccionario de la base.
- Riesgo aceptado: si negocio activa un deducible en un amparo adicional vigente, este paquete no lo calcula.

### DA-16: modificar el valor avisado de un concepto ya registrado (H-02)
- El aprobador no conoce la regla. Se adopta el comportamiento efectivo de hoy: se rechaza (R-G1-013, `RN-NEW-06`) con el mensaje
  propuesto 'El valor avisado de un concepto ya registrado no se puede modificar'. Los cambios de valor se hacen por aumento.
- Evidencia: las modificaciones de conceptos de recuperación en `HSTRCO_VLRES_SNSTROS` bajan de 205 (2021) a 39, 22, 12 y 4 entre 2022 y
  2025; las de los conceptos '01' y '02' vienen del flujo de aumentos. Provisional: confirmar con negocio.

### DA-18: operaciones públicas de este paquete (sección 7)
La sección 7 tiene exactamente estas operaciones (los nombres son una propuesta; el diseño puede ajustarlos). Todas devuelven
`T_RESULTADO` por parámetro OUT y llevan `P_CONFIRMAR IN BOOLEAN DEFAULT TRUE`: el paquete de registro las invoca con `FALSE`
para que todo ocurra en su única transacción; con `TRUE` hacen su propio `COMMIT` o `ROLLBACK`.
1. `PRC_GENERAR_LIQUIDACION`: genera la liquidación de un concepto '01' o '02' (`PR_ENVIA_LIQUIDACION`, R-G1-040 a R-G1-054).
2. `PRC_CAMBIAR_LIQUIDACION`: cambia la liquidación al cambiar el avisado (`PR_CAMBIA_LIQUIDACION`).
3. `PRC_BORRAR_LIQUIDACION_CONCEPTO`: borra aumentos y liquidaciones de un concepto (`FU_BORRA_AMNTOS`, `FU_BORRA_LIQ`, `PR_BORRA_VALOR`;
   R-G1-069 a R-G1-074).
4. `PRC_VALIDAR_CUOTA`: valida la cuota (`VALIDAR_CUOTA`, R-G1-034 y R-G1-036).
5. `PRC_CAMBIAR_SEGURO`: cambio de seguro por aumento del valor asegurado (`PR_CAMBIO_SEGURO`, `PR_CORREGIR_LIQ_AUMENTOS`; reglas de F13,
   incluida la corrección DA-05). Se agregó a la lista acordada porque el catálogo de este paquete incluye F13 y de otro modo
   esas reglas no tendrían operación pública. Confirmar en el Gate 2.

### DA-19: decisiones del Gate 2 (revisión del diseño 1)
- `PRC_CAMBIAR_SEGURO` se mantiene como operación pública 5.
- El rechazo de la modificación del valor avisado (RN-094 y RN-NEW-06, DA-16) aplica solo a la **edición directa** de un concepto ya
  registrado. NO aplica al cambio de seguro por aumento: `PRC_CAMBIAR_SEGURO` no debe invocar esa validación. Para que el paquete de
  registro pueda aplicar el rechazo sin reimplementarlo, este paquete expone una sexta operación pública de solo lectura,
  `PRC_VALIDAR_EDICION_CONCEPTO` (sin `COMMIT` ni `ROLLBACK`), que ejecuta RN-094 y RN-NEW-06 sobre un concepto ya registrado:
  recibe el concepto y el valor avisado nuevo y devuelve el rechazo o OK. Las reglas RN-094 y RN-NEW-06 se implementan solo ahí.
- `PRC_BORRAR_LIQUIDACION_CONCEPTO` NO depende de que la fila del concepto exista en `VLRES_SNSTROS`: el paquete de registro la invoca
  después de borrar esa fila. No leas la fila del concepto en esa operación; el concepto base de recuperación se obtiene de
  `VLRES_PRDCTO` por código de concepto y ramo.
- Solo se invoca liquidación para los conceptos '01' y '02'; el campo de concepto de `T_ENTRADA` no necesita ampliarse.
- El paquete de registro envía el valor avisado previo (`P_VLOR_AVSDO_PREVIO`) cuando invoca generar o cambiar liquidación.
- Las constantes `C_CNF_*` quedan como constantes con su valor actual (D-11 de este diseño).

## Rediseño con el diccionario completo (aprobado por jidiaz, 2026-11-21)

Origen: `PROPUESTA_DECISIONES_REDISENO.md`. DA-L4 (congelar la API pública) no se aprobó.

### DA-20: `SNA_PRDO` y `SNA_FCHA_PGO` no son columnas de `AVSOS_SNSTROS`
- `PRC_CARGAR_AVISO` no debe leer ni nombrar `SNA_PRDO` ni `SNA_FCHA_PGO`. `AVSOS_SNSTROS` tiene `SNA_FCHA_ULTMO_PGO`, `SNA_DSCRPCION_ESTDO`, `SNA_NMRO_PLZA`, `SNA_CLSE_PLZA`, `SNA_RAM_CDGO`, `SNA_NMRO_CRTFCDO` y `SNA_NMRO_ITEM`.
- El periodo y la fecha de pago los entrega `PKG_SINIESTROS.FUN_FCHA_PAGO(P_POLIZA, P_CLASE, P_RAMO, P_PERIODO OUT)`, que ya usa `PRC_CARGAR_FECHA_PAGO`. La descripción de `PRC_CARGAR_AVISO` no debe prometer esas columnas.
- **Pregunta para negocio:** ¿`SNA_FCHA_ULTMO_PGO` es la fecha de pago que usa la forma o solo el último pago efectuado? Mientras no se confirme, no se usa.

### DA-21: el `COMMIT` de `PRC_FINALIZAR_TRANSACCION` (sección 1) se mantiene
- Es la única unidad que hace COMMIT/ROLLBACK, y solo con `P_CONFIRMAR` TRUE. Registro invoca con FALSE y decide él (ya está en la descripción de la transacción del diseño).
- El aviso de `verify` sobre ese COMMIT se acepta con motivo; no cambia el diseño.

### DA-22: columnas que antes eran `-- PENDIENTE`
- Fecha de desocupación: `DDAS_VGNTES_ARRNDMNTOS.DVA_FCHA_DSCPCION` (solicitud = `DVA_NMRO_SLCTUD`).
- Tipo de amparo: `AMPROS_PRDCTO.APR_TPO_AMPRO` (no está en `AMPROS_SNSTROS`; hay que unir por producto/amparo, y el diseño debe decir con qué llave).
- Tarifa por amparo: `TAP_TPO_TSA` es una columna de `TRFA_AMPROS_PRDCTO` (no una tabla). Llave: `TAP_RAM_CDGO`, `TAP_CDGO_AMPRO`, `TAP_SUC_CDGO`, `TAP_CIA_CDGO`, `TAP_TPO_PLZA`. Los valores `'M'` y `'U'` no están confirmados en el diccionario. `PRC_CARGAR_TARIFA` la lee de la base; **no se agrega ningún campo de tarifa a `T_ENTRADA`**. Si algún componente de la llave no está disponible en el contexto ya cargado, queda como decisión abierta (no se inventa).
- Descripción del concepto: `VLRES_PRDCTO.VPR_DSCRPCION` (llave `VPR_RAM_CDGO`, `VPR_CDGO`). `DSCRPCION_CNCPTO` es solo un campo de contexto de la forma.
- Lista de columnas de `AMNTOS_SNSTROS` para el INSERT de RN-211 (cierra D-15): `AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION`.

### DA-23: cerrar D-02 (`SNA_NMRO_ITEM` es el número de solicitud)
- Consulta agregada a la base: los 1.709.356 avisos de `AVSOS_SNSTROS` tienen `SNA_NMRO_ITEM` igual a un `DVA_NMRO_SLCTUD`. `AVSOS_SNSTROS` no tiene columna de solicitud.
- Las operaciones de liquidación usan `SNA_NMRO_ITEM` como número de solicitud, como la forma. Para localizar el aviso por solicitud se filtra `WHERE SNA_NMRO_ITEM = P_NMRO_SLCTUD AND SNA_NMRO_SNSTRO = P_NMRO_SNSTRO`.

### DA-24: cerrar D-08 (borrado por concepto de deuda)
- `FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO, CDGO_AMPRO, NMRO_SNSTRO, NMRO_SLCTUD, CNCPTO_VLOR) RETURN BOOLEAN` existe en la base; registro la evalúa y solo invoca `PRC_BORRAR_LIQUIDACION_CONCEPTO` si devuelve TRUE (propuesta del diseño actual, sin cambio).
- `FU_BORRA_AMNTOS` y `FU_BORRA_LIQ` no existen en la base: se reimplementan en este paquete (ya cubierto por DA-01).

### DA-25: largo del concepto de valor en la entrada (D-10)
- Aprobado por `jidiaz` el 2026-12-02 en la conversación del caso de éxito controlado de `PKG_RGSTRO_SNSTROS`.
- `T_ENTRADA.P_CNCPTO_VLOR` pasa de `VARCHAR2(2)` a `VARCHAR2(4)`, el largo de `VLRES_SNSTROS.VSN_CNCPTO_VLOR` y `VLRES_PRDCTO.VPR_CDGO`. Con 2 caracteres, registro fallaba con `ORA-06502` al enviar conceptos de recuperación (`RE01`, `RE02`) en el alta de solicitudes retiradas (1305 RN-NEW-102 en 11648823, 7309894 y 10427617).
- Solo cambia la especificación. El cuerpo no declara variables de concepto de 2 caracteres. Los dependientes (`PKG_RGSTRO_SNSTROS`, `PKG_RGSTRO_SNSTROS_API`) quedan inválidos hasta recompilarse.
### DA-26: destino del inmueble y división política con las funciones de `PKG_OPERACION` (D-38 y D-39)
- Aprobado por `jidiaz` el 2026-12-16 ("apruebo la opción A, aplica la receta"; `PROPUESTA_D38_D39_destino_division_2026-12-15.md`).
- **D-38 y D-39:** `PRC_CARGAR_DESTINO_DIVISION` deja de reimplementar las consultas y llama `PKG_OPERACION.FUN_DESTINO_SOLICITUD` (destino del estudio del arrendatario, Mantis 37877) y `PKG_OPERACION.FUN_DIVISION_DIRECCION` (dirección del inmueble, tipo `R`), las mismas que la forma en `PR_CAMBIO_SEGURO`. Antes, la división política se leía sin filtro de tipo y daba `ORA-01422` con dos direcciones (9999), y el destino se buscaba por `SES_NMRO = solicitud`, que es nulo para una solicitud sin estudio propio (`ORA-01407` en `RSGOS_VGNTES` dentro de Operación).
- Un `-20501` de cualquiera de las dos funciones rechaza con `C_ERR_VALIDA_MANUAL_NO_DISPONIBLE` (2003) antes de llamar a Operación, como fallaba la forma. Cierra el pendiente D-25 del diseño (las funciones sí existen en la base).
- Se aplicó sobre el `.pkb` (fuente vigente, con correcciones manuales desde el 2026-11-25) y `design.json`. Las partes de `output/parts` son anteriores a esas correcciones y no se reensamblan.
### DA-27: valor anterior de la novedad de aumento = constituido mensual previo (D-40)
- Aprobado por `jidiaz` el 2026-12-16 ("apruebo la propuesta con el usuario jidiaz"; `PROPUESTA_D40_valor_anterior_novedad_2026-12-16.md`).
- **D-40 (RN-209):** en `PRC_REGISTRAR_NOVEDAD_AUMENTO`, sin aviso de aumento, el valor que se manda a `PKG_OPERACION.PRC_NOVEDADES` como `VALOR_ANT` es `SVE_VLOR_CNSTTDO / NULLIF(SVE_PRDOS, 0)`: el constituido mensual anterior del concepto, `DRV_VLOR_CNSTTDO` de la forma (`PR_CAMBIO_SEGURO`). Antes se mandaba `CNSTTDO_TOTAL`, que en ese punto es nulo (lo calcula `PRC_APLICAR_IGUALACION` después) y además es el total nuevo; `PRC_INGRESOS` dejaba `RSGOS_VGNTES.RVI_VLOR_ASGRDO_BIEN` nulo y la operación terminaba en 9999 (`ORA-01407`). Con aviso de aumento no cambia (se manda el asegurado vigente).
- Se aplicó sobre el `.pkb` sin traza (fuente vigente) y `design.json`, como DA-26; las partes no se reensamblan. Después se vuelve a instrumentar con traza para la campaña.
### DA-28: la liquidación guarda el valor diario del periodo (D-41)
- Aprobado por `jidiaz` el 2026-12-17 ("please proceed D-41 is aprobed by the user jidiaz"; `PROPUESTA_D41_valor_liquidacion_mensual_2026-12-17.md`).
- **D-41 (RN-219-A, RN-225):** en `PRC_INSERTAR_LIQUIDACION` el valor que se manda a `INSERTA_CONCEPTO_LIQUIDACION` como `VLOR` y `VLOR_ORGNAL` es `NVL(VLOR_DIARIOn, MENOR_VLORn)`: el valor diario que deja `PRC_APLICAR_TARIFA_PERIODO` (`MENOR_VLOR / 30` con tarifa `M`, `MENOR_VLOR` con tarifa `U`) y, si la tarifa no lo calcula, `MENOR_VLOR` sin dividir. Es lo que inserta la forma en `PR_ENVIA_LIQUIDACION` y `PR_CAMBIA_LIQUIDACION` (`MENOR_VLOR := MENOR_VLOR / 30` antes de insertar). Antes se mandaba `MENOR_VLOR`, el valor mensual: las liquidaciones de los siniestros propios 2026101517 a 2026101529 quedaron 30 veces mayores que las de la forma con la misma tarifa, y la corrección por aumento (RN-214-A, `nuevo / 30 - VLQ_VLOR_ORGNAL`) habría liquidado diferencias negativas enormes.
- Se aplicó sobre el `.pkb` sin traza (fuente vigente) y `design.json`, como DA-26 y DA-27; las partes no se reensamblan. Después se vuelve a instrumentar con traza.
- Los datos de DEV ya escritos no se corrigen desde la fábrica.
### DA-41: estado "Verificado por código" para los casos de falla de base que no se pueden provocar en DEV
- Aprobado por `jidiaz` el 2026-12-17 (punto 1 de `PEDIDOS_DESBLOQUEO/03_DECISIONES_aprobador.md`). El texto completo está en `decisiones_aprobador.md` de `IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` (misma numeración DA para la forma).
- En esta corrida aplica a 13 casos (`verificaciones_codigo.json`). No cuenta como ejecutado y no cambia el diseño ni el código: los gates no se tocan. El caso `TC-RN-210-B-1` no lo cubre (punto 2 del pedido).
### DA-42: resultado esperado de casos de falla de base (registro)
- Aprobado por `jidiaz` el 2026-12-17. La decisión aplica a `PKG_RGSTRO_SNSTROS` (texto en su `decisiones_aprobador.md`). En esta corrida no cambia ningún esperado: `TC-RN-210-B-1` conserva 1010 porque `PRC_CORREGIR_LIQUIDACIONES` ya lo asigna ante una falla de base; el verificador ahora sigue las rutinas llamadas y lo deja como "Verificado por código" (14 casos en total).
### DA-43: `TC-RN-208-B-1` se acepta con 1101 y queda ejecutado
- Aprobado por `jidiaz` el 2026-12-17 (punto 3 de `PEDIDOS_DESBLOQUEO/03_DECISIONES_aprobador.md`, opción a).
- **Qué se decidió:** con un aumento, el rechazo 14 de Operación (tipo I) no bloquea; `PRC_NOVEDADES` aplica el aumento y el paquete responde 1101 (RN-097: todo aumento notifica). El catálogo esperaba 0, que un aumento no puede dar. El esperado de `TC-RN-208-B-1` pasa a 1101 (`C_NTF_VALOR_MAYOR_ASEGURADO`, notificación, 200).
- **Evidencia:** campaña CS-41 con COMMIT sobre un siniestro propio (2026-12-17, `campana_cambiar_seguro_resultados.json`, asegurado de 700.000 a 1.000.000, con Flashback). Quedó en `evidencias_exito.json` con vía `commit`, y el caso cuenta como ejecutado. Copia previa del archivo: `evidencias_exito.json.bak_20261217_DA43`.
- **Cómo se aplicó:** `ajustes_catalogo.json` de esta corrida (lo lee la fase `pruebas`) y ajuste en el sitio de `casos_prueba.json`. No cambia el diseño ni el código.
### DA-45: el cambio de liquidación y el de seguro comparan el avisado total con el total previo (D-37, opción A)
- Aprobado por `jidiaz` el 2026-12-17 ("apruebo D-42 y D-37 con el usuario jidiaz"; "confirmo la opción A para D-37"; `PROPUESTA_D37_avisado_mensual_vs_total_2026-12-14.md`). Numeración compartida con registro desde DA-41.
- **D-37 (RN-NEW-18, RN-NEW-02):** `PRC_ORQ_CAMBIAR_LIQUIDACION` y `PRC_ORQ_CAMBIAR_SEGURO` llaman a `PRC_CARGAR_VALORES_PREVIOS` antes de decidir y comparan `P_VLOR_AVSDO * SVE_PRDOS` (avisado mensual por los periodos del concepto) con `P_VLOR_AVSDO_PREVIO` (total previo), como la forma y como el diseño aprobado. Antes comparaban el mensual con el total: con 2 periodos el paquete rehacía la liquidación sin cambio real o ignoraba un cambio real. Si el concepto no tiene fila en `VLRES_SNSTROS` (`SVE_PRDOS` nulo) se compara con un periodo, que es el comportamiento anterior.
- No cambia la firma ni la API entre paquetes. `PRC_EVALUAR_PRECONDICIONES_CAMBIO` ya comparaba el total y no se toca.
- Efecto en pruebas: `TC-HALLAZGO-D37-1` deja de dar 1011 (total igual: termina OK sin hacer nada) y se retira del escenario; RN-228-A y RN-228-B quedan inalcanzables (`PROPUESTA_D37`, "Efecto secundario").
- Se aplicó sobre el `.pkb` sin traza (fuente vigente, `respaldos_bd/20261217_antes_DA-28/PKG_LQDCN_SNSTROS.DA-28_sin_traza.pkb`) y `design.json`, como DA-26 a DA-28; las partes no se reensamblan. Después se vuelve a instrumentar con traza.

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


## Procedimientos a generar en esta sección

### PRC_SET_OK(P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Deja T_RESULTADO en OK (codigo 0, estado OK, categoria OK, mensaje y regla nulos).
- Reglas: -
- Llama a: -

### FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Deriva la categoria (OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO) a partir del codigo de resultado. Retorna VARCHAR2.
- Reglas: -
- Llama a: -

### FUN_ES_ERROR(P_CODIGO IN PLS_INTEGER)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Retorna TRUE si el codigo es un error (distinto de 0 y de los C_NTF_*). Los orquestadores la usan para decidir si siguen.
- Reglas: -
- Llama a: -

### PRC_LOG(P_TEXTO IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Traza con DBMS_APPLICATION_INFO.SET_CLIENT_INFO el detalle tecnico (nunca DBMS_OUTPUT). El detalle no llega al consumidor.
- Reglas: -
- Llama a: -

### PRC_SET_ERROR(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Llena T_RESULTADO con un error: codigo, estado ERROR, categoria por FUN_CATEGORIA, mensaje saneado de 500 caracteres y regla RN-xx.
- Reglas: -
- Llama a: FUN_CATEGORIA

### PRC_INICIAR_CONTEXTO(P_ENTRADA IN T_ENTRADA, P_OPERACION IN VARCHAR2, P_CTX OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Crea T_CONTEXTO (tipo privado) copiando T_ENTRADA, el identificador de la operacion (C_OP_*), la lista de notificaciones vacia y los datos cargados en nulo. Todos los procedimientos posteriores reciben solo el contexto.
- Reglas: -
- Llama a: -

### PRC_AGREGAR_NOTIFICACION(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Agrega una notificacion C_NTF_* al contexto (codigo, mensaje, regla) sin detener la operacion.
- Reglas: -
- Llama a: -

### PRC_CERRAR_RESULTADO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Arma el resultado final de una operacion exitosa: OK si no hay notificaciones; si las hay, estado OK con el codigo de la primera notificacion y los mensajes concatenados.
- Reglas: -
- Llama a: PRC_SET_OK

### PRC_MAPEAR_EXCEPCION(P_SQLCODE IN PLS_INTEGER, P_SQLERRM IN VARCHAR2, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Traduce una excepcion capturada por nombre (SQLCODE y SQLERRM recibidos) a un codigo: -3114 a C_ERR_CONEXION, errores de triggers de base (-20500 a -20506, -20020, -20021) a C_ERR_TRIGGER_BD, el resto a C_ERR_INTERNO. El detalle va solo al log y el mensaje al consumidor es generico.
- Reglas: -
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR IN BOOLEAN, P_RES IN T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Unica unidad que hace COMMIT o ROLLBACK (DA-21). Solo actua con P_CONFIRMAR TRUE: COMMIT si el resultado no es error, ROLLBACK si lo es. Con FALSE no hace nada y decide el paquete de registro.
- Reglas: -
- Llama a: FUN_ES_ERROR

## Firmas de procedimientos de secciones anteriores y de esta (para llamarlos)

- [sección 1] PRC_SET_OK(P_RES OUT T_RESULTADO)
- [sección 1] FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- [sección 1] FUN_ES_ERROR(P_CODIGO IN PLS_INTEGER)
- [sección 1] PRC_LOG(P_TEXTO IN VARCHAR2)
- [sección 1] PRC_SET_ERROR(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2, P_RES OUT T_RESULTADO)
- [sección 1] PRC_INICIAR_CONTEXTO(P_ENTRADA IN T_ENTRADA, P_OPERACION IN VARCHAR2, P_CTX OUT T_CONTEXTO)
- [sección 1] PRC_AGREGAR_NOTIFICACION(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 1] PRC_CERRAR_RESULTADO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 1] PRC_MAPEAR_EXCEPCION(P_SQLCODE IN PLS_INTEGER, P_SQLERRM IN VARCHAR2, P_RES OUT T_RESULTADO)
- [sección 1] PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR IN BOOLEAN, P_RES IN T_RESULTADO)

## Procedimientos de las demás secciones (para decidir los campos de T_CONTEXTO)

Declara en T_CONTEXTO todos los campos que estos procedimientos necesitan leer o escribir:
- [sección 2] PRC_VALIDAR_ENTRADA: Valida la entrada segun la operacion del contexto: obligatorios (usuario, solicitud, siniestro, ramo, mora; amparo y concepto salvo en validar cuota; avisado, previo y adicionales segun operacion), numeros positivos, indicadores en S o N, concepto en rango. En generar liquidacion exige al menos un periodo completo (desde, hasta, valor, dias). Normaliza con TRIM. Rechaza con C_ERR_ENTRADA_INVALIDA sin tocar la base.
- [sección 2] PRC_CARGAR_AVISO: Lee el aviso en AVSOS_SNSTROS (SNA_NMRO_PLZA, SNA_CLSE_PLZA, SNA_RAM_CDGO, SNA_NMRO_CRTFCDO, SNA_DSCRPCION_ESTDO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO) con WHERE SNA_NMRO_ITEM = solicitud AND SNA_NMRO_SNSTRO = siniestro AND SNA_RAM_CDGO = ramo (DA-23). No lee SNA_PRDO ni SNA_FCHA_PGO (DA-20). NO_DATA_FOUND da C_ERR_AVISO_NO_ENCONTRADO; TOO_MANY_ROWS y la excepcion de conexion -3114 se mapean con PRC_MAPEAR_EXCEPCION.
- [sección 2] PRC_CARGAR_TIPO_CONCEPTO: Lee VPR_TPO_VLOR, VPR_DSCRPCION y VPR_VLOR_BSE de VLRES_PRDCTO con VPR_RAM_CDGO = ramo del aviso y VPR_CDGO = concepto. VPR_VLOR_BSE es el concepto base de recuperacion mensual, columna distinta de VPR_VLOR_BASE (H-13). No lee VLRES_SNSTROS. Si no existe deja el tipo en nulo y no se aplican las reglas por tipo (confirmar en Gate 1). Si la entrada no trae concepto no consulta.
- [sección 2] PRC_CARGAR_VALORES_PREVIOS: Lee de la base los valores previos al cambio. Primer SELECT en VLRES_SNSTROS por VSN_NMRO_SNSTRO, VSN_RAM_CDGO, VSN_CDGO_AMPRO, VSN_CNCPTO_VLOR: VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO. Segundo SELECT en AMPROS_SNSTROS por AMS_NMRO_SNSTRO, AMS_CDGO_AMPRO, AMS_RAM_CDGO, AMS_NMRO_ITEM = solicitud: AMS_VLOR_AVSDO y AMS_VLOR_CNSTTDO. Estos son los SVE_* de la forma. El valor avisado previo del concepto lo envia registro (P_VLOR_AVSDO_PREVIO).
- [sección 2] PRC_CARGAR_ASEGURADO_VIGENTE: Lee RVL_VLOR de RSGOS_VGNTES_AVLOR con RVL_CDGO_AMPRO = amparo, RVL_NMRO_ITEM = solicitud, RVL_NMRO_PLZA y RVL_CLSE_PLZA del aviso, RVL_RAM_CDGO = ramo y RVL_CNCPTO_VLOR = concepto. Si no hay fila el asegurado vale 0.
- [sección 2] PRC_CARGAR_DESOCUPACION: Lee DVA_FCHA_DSCPCION de DDAS_VGNTES_ARRNDMNTOS con DVA_NMRO_SLCTUD = solicitud y DVA_FCHA_MRA = mora (DA-22). Puede ser nula; entonces no se recorta la fecha hasta.
- [sección 2] PRC_CARGAR_DATOS_POLIZA: Lee de PLZAS (POL_NMRO_PLZA, POL_CDGO_CLSE, POL_RAM_CDGO del aviso) POL_SUC_CDGO, POL_SUC_CIA_CDGO y POL_TPOPLZA. Son compania, sucursal y tipo de poliza para PRC_VALIDA_MANUAL, PRC_NOVEDADES y la tarifa (D-24).
- [sección 2] PRC_CARGAR_TARIFA: Lee TAP_TPO_TSA de TRFA_AMPROS_PRDCTO con TAP_RAM_CDGO = ramo, TAP_CDGO_AMPRO = amparo, TAP_SUC_CDGO = POL_SUC_CDGO, TAP_CIA_CDGO = POL_SUC_CIA_CDGO y TAP_TPO_PLZA = POL_TPOPLZA, tomados de PRC_CARGAR_DATOS_POLIZA (DA-22, no se agrega campo de tarifa a la entrada). Si no hay fila deja la tarifa nula y no se calcula valor diario ni dias (como la forma cuando no es M ni U).
- [sección 2] PRC_CARGAR_TIPO_AMPARO: Lee APR_TPO_AMPRO de AMPROS_PRDCTO con APR_RAM_CDGO = ramo y APR_CDGO_AMPRO = amparo (DA-22). Es el tipo de amparo que recibe PRC_VALIDA_MANUAL.
- [sección 2] PRC_CARGAR_DESTINO_DIVISION: Llama PKG_OPERACION.FUN_DESTINO_SOLICITUD (destino del estudio del arrendatario) y PKG_OPERACION.FUN_DIVISION_DIRECCION (direccion tipo R), las mismas que la forma (DA-26, D-38 y D-39). Un -20501 de cualquiera rechaza con C_ERR_VALIDA_MANUAL_NO_DISPONIBLE.
- [sección 2] PRC_CARGAR_FECHA_PAGO: Obtiene fecha de pago y periodo con PKG_SINIESTROS.FUN_FCHA_PAGO(poliza, clase, ramo del aviso, periodo OUT) y los deja en el contexto como fecha de pago y SNA_PRDO. Una excepcion da C_ERR_FECHA_PAGO_NO_DISPONIBLE; una fecha nula da C_ERR_FECHA_PAGO_NO_ENCONTRADA (DA-20, D-26).
- [sección 3] PRC_VALIDAR_RECUPERACION_CERO: Rechaza con C_ERR_RECUPERACION_EN_CERO si hay concepto, el tipo es R y el avisado es nulo o 0. La misma validacion de VERIFICAR_SIN_ANTERIOR queda fuera.
- [sección 3] PRC_EVALUAR_PRECONDICIONES_CAMBIO: Marca en el contexto si el cambio de seguro y los acumulados deben ejecutarse: solo con P_GENERA = N y avisado total (mensual por periodos) distinto del avisado previo (RN-NEW-02). Marca ademas si hace falta el aumento al seguro: avisado menor al asegurado vigente y P_ADICIONALES = N; en ese caso agrega la notificacion C_NTF_ACTUALIZA_VALOR_MENOR y no pregunta al usuario (RN-095). Con P_ADICIONALES distinto de N no se hace nada.
- [sección 3] PRC_EVALUAR_AVISADO_VS_ASEGURADO: Si el avisado es mayor o igual al asegurado vigente agrega la notificacion C_NTF_VALOR_MAYOR_ASEGURADO (RN-097) y, si ademas supera el constituido, el concepto es de siniestro (S) y VPR_VLOR_BSE es nulo, rechaza con C_ERR_SIN_CONCEPTO_RECUPERACION incluyendo la descripcion del concepto (RN-098; D-27 por la condicion de SNA_DSCRPCION_ESTDO).
- [sección 3] PRC_RECHAZAR_EDICION_CONCEPTO: Solo lo invoca la operacion PRC_VALIDAR_EDICION_CONCEPTO (DA-19); PRC_CAMBIAR_SEGURO no lo invoca. Sobre un concepto ya registrado en VLRES_SNSTROS compara el avisado nuevo (por periodos) con el guardado. Si el concepto es de siniestro (S) y difiere rechaza con C_ERR_CAMBIO_VLOR_SINIESTRO (RN-094); si no, y difiere, rechaza con C_ERR_EDICION_CONCEPTO_REGISTRADO (RN-NEW-06). Si no difiere o no existe la fila devuelve OK.
- [sección 3] PRC_VALIDAR_AVISADO_NO_CERO: Rechaza con C_ERR_AVISADO_CERO si el avisado es 0 antes de solicitar el aumento al seguro.
- [sección 3] PRC_CALCULAR_TOTALES_AVISADO: Calcula en el contexto el avisado total del concepto (mensual por VSN_PRDOS) y los acumulados de avisado del amparo y del siniestro: acumulado menos el previo mas el nuevo (RN-NEW-03). Con SNA_DSCRPCION_ESTDO = A recalcula igual los acumulados de constituido (RN-NEW-04; detalle en D-28). El acumulado de la deuda (DVA.SUM_*) es un total de pantalla y solo se calcula, no se escribe (D-29).
- [sección 3] PRC_CALCULAR_FECHAS_PRIMER_MES: Si el avisado cambio, la fecha desde del periodo 1 es RVI_FCHA_DSDE_ACTUAL de RSGOS_VGNTES (RVI_NMRO_ITEM = solicitud, RVI_NMRO_PLZA, RVI_CLSE_PLZA, RVI_RAM_CDGO del aviso); si queda anterior a la mora se usa la mora. La fecha hasta es desde mas VSN_PRDOS meses menos 1 dia. Sin riesgo vigente agrega la notificacion C_NTF_RIESGO_NO_VIGENTE y continua.
- [sección 3] PRC_PREPARAR_NOVEDAD_AUMENTO: Calcula la fecha de la novedad de aumento como la fecha de mora a las 12:01:06 (C_HORA_NOVEDAD, C_FORMATO_FECHA_NOVEDAD) y fija el codigo de novedad C_CNF_NOVEDAD_AUMENTO ('04') en el contexto.
- [sección 3] PRC_CONSULTAR_PERIODO_SEGURO: Consulta el periodo con PKG_SINIESTROS.FUN_CONSULTA_PERIODO(poliza, clase, ramo del aviso) y lo guarda en el contexto. Cualquier excepcion rechaza con C_ERR_PERIODO_NO_DISPONIBLE (el detalle va al log).
- [sección 3] PRC_VALIDAR_AUMENTO_OPERACION: Invoca PKG_OPERACION.PRC_VALIDA_MANUAL con sus 28 parametros por nombre: automatico C_CNF_VM_AUTOMATICO, novedad C_CNF_NOVEDAD_AUMENTO, solicitud, poliza, clase, ramo, amparo, fecha de aumento, certificado IN/OUT (SNA_NMRO_CRTFCDO), concepto, avisado, compania y sucursal de PLZAS, tipo de amparo, resultado de rechazo OUT, mensajes IN/OUT, C_CNF_MODULO, usuario, total asegurado C_CNF_VM_TTAL_ASGRADO, novedad web, destino del inmueble y division de politica cargados, sin prima C_CNF_VM_SIN_PRIMA, IVA y excepciones nulos. Deja el codigo de rechazo y mensajes en el contexto. Una excepcion da C_ERR_VALIDA_MANUAL_NO_DISPONIBLE.
- [sección 3] PRC_EVALUAR_RECHAZO_AUMENTO: Si el codigo de rechazo no es nulo lo consulta en RCHZOS_NVDDES (RCN_CDGO = rechazo, RCN_RAM_CDGO = ramo) y lee RCN_TPO_CDGO y RCN_DSCRPCION; si no existe rechaza con C_ERR_RECHAZO_NO_CATALOGADO (RN-207). Si el tipo es E marca el cambio de seguro como fallido y devuelve C_ERR_AUMENTO_RECHAZADO con 'No se puede realizar el aumento al seguro. ' mas la descripcion; no se llama a PRC_NOVEDADES (RN-208-A, DA-05). Con otro tipo deja el rechazo como no bloqueante en el contexto.
- [sección 3] PRC_APLICAR_IGUALACION: Solo si el cambio de seguro termino sin error iguala en el contexto el constituido y el asegurado al avisado, recalcula el constituido total (por periodos) y los acumulados de constituido del amparo y del siniestro (RN-096). Si termino con error no iguala nada y conserva el error (RN-NEW-11, DA-05; en la forma se igualaba siempre).
- [sección 3] PRC_VALIDAR_FECHA_DESDE_MORA: Rechaza con C_ERR_FECHA_DESDE_MENOR_MORA ('La fecha desde de la liquidacion es menor a la fecha mora.', sin la indicacion de dar Enter) si la fecha desde evaluada es menor a la mora. Se usa con la fecha desde del periodo 1 y del periodo 2 al cambiar liquidacion con neto positivo (RN-228-A, RN-228-B) y con la fecha desde de cada liquidacion al corregir por aumento (RN-213). En generar liquidacion esta validacion no se aplica.
- [sección 3] PRC_UNIFICAR_PERIODOS: Decide que periodos se liquidan: el periodo 1 con fecha desde y valor mayor que 0, el 2 igual (RN-NEW-21). Si ambos valores son iguales los unifica: VLOR1 = VLOR1 + VLOR2, VLOR2 = 0, DIAS1 = DIAS1 + DIAS2 (RN-216-A; en modo cambiar solo se cumple con avisado 0 y desde2 y hasta2 pasan a nulos con HSTA1 := HSTA2). Solo en modo generar y con P_VLDO = N reubica fechas segun RN-216-B.
- [sección 3] PRC_AJUSTAR_FRACCIONADO: Siniestros fraccionados: si DIAS1 = 30, DIAS2 = 0, el rango real hasta1 - desde1 supera 30 dias y la mora es dia 01, resta un dia a hasta1.
- [sección 3] PRC_CALCULAR_VALOR_BASE_PERIODO: Calcula MENOR_VLOR de cada periodo: con un solo periodo es el menor entre VLOR1 y el avisado (RN-218-A); con valores distintos aplica las reglas de fraccionados (RN-218-B). En modo generar el periodo 2 con ambos valores distintos de 0 toma el mayor de los dos; en modo cambiar toma VLOR1 (diferencia conservada, D-30).
- [sección 3] PRC_AJUSTAR_BISIESTO: Solo modo generar. Con F_ESBISIESTO(hasta) = S y hasta en febrero: periodo 1, mora dia 29 suma un dia a hasta1 y dia 30 suma un dia a DIAS1; periodo 2, mora dia 29 resta un dia a DIAS2.
- [sección 3] PRC_VALIDAR_LIMITES_LIQUIDACION: En modo generar rechaza con C_ERR_VALOR_LIQUIDAR_NO_POSITIVO si MENOR_VLOR (sin deducible, DA-13) es menor o igual a 0 (RN-222) y con C_ERR_MAXIMO_DIAS_LIQUIDACION si DIAS1 supera 60; en el periodo 2 la forma compara tambien DIAS1 (RN-223, D-31). En modo cambiar no rechaza: con MENOR_VLOR <= 0 marca que no se genera liquidacion ni mensaje y no valida los 60 dias.
- [sección 3] PRC_FORZAR_PERIODO_CAMBIO: Solo modo cambiar. Fuerza el periodo 1 al total del avisado: VLOR1 = avisado por VSN_PRDOS, VLOR2 = 0, DIAS1 = VSN_PRDOS por 30. Descarta lo calculado antes y debe correr antes de los calculos de periodo.
- [sección 4] PRC_RESOLVER_RETIRO_PERIODO2: Solo solicitudes retiradas (P_RETIRO = S) y fraccionadas. Si no hay periodo 2 y la mora no es dia 01: desde2 = mora y hasta2 = FECHA_RETIRO_SEG(solicitud, poliza, clase, ramo, amparo C_CNF_AMPARO_CANON) menos 1 dia. Un error rechaza con C_ERR_FECHA_RETIRO.
- [sección 4] PRC_APLICAR_TARIFA_PERIODO: Segun la tarifa cargada. M: MENOR_VLOR/30 y hasta1 limitada a la fecha de desocupacion; en modo cambiar recalcula los dias con FU_RESTA_MES30 al recortar, y en los demas casos los dias quedan en VSN_PRDOS por 30 (RN-219-A). U: hasta1 = desde1 y valor igual al menor entre VLOR1 y el avisado, sin dividir (RN-219-B; hallazgos del desde nulo y del periodo 2 con datos del periodo 1 en D-32). Otra tarifa no calcula dias ni desde.
- [sección 4] PRC_CALCULAR_DIAS_PERIODO: Dias con base de mes de 30 usando FU_RESTA_MES30(hasta, desde). Con VSN_PRDOS = 2 el desde es desde1 (RN-220-A). Con P_CAMBIO_FECHA = N y P_RETIRO = S el desde es desde1 (RN-220-B). En esas dos rutas un mensaje de FU_RESTA_MES30 rechaza con C_ERR_CALCULO_DIAS y el llamador revierte la transaccion. Con N y sin retiro, el desde se adelanta un mes si hasta1 < desde1 + 1 mes y el aviso no es A; con P_CAMBIO_FECHA distinto de N el desde es desde1; en esas rutas no se evalua el mensaje (RN-220-C).
- [sección 4] PRC_REGISTRAR_NOVEDAD_AUMENTO: Registra la novedad con PKG_OPERACION.PRC_NOVEDADES. Con aviso A envia el valor asegurado, en otro caso el constituido mensual anterior (SVE_VLOR_CNSTTDO / SVE_PRDOS, DRV_VLOR_CNSTTDO de la forma, DA-27); el avisado es siempre DRV_VLOR_AVSDO (RN-209). Compania, sucursal y modulo vienen de PLZAS y C_CNF_MODULO; cesion, cobrar y periodo en los literales C_CNF_NV_*. Con rechazo no bloqueante el mensaje se anula antes de la llamada y el resultado no se evalua (RN-NEW-10, D-33). Sin rechazo una excepcion se registra en el log y continua, y luego un mensaje no nulo rechaza con C_ERR_NOVEDAD_AUMENTO (RN-210-A). Deja ENTRO en el contexto. PRC_NOVEDADES hace COMMIT y ROLLBACK propios (D-16).
- [sección 4] PRC_CALCULAR_VALORES_PERSISTIR: Calcula los valores que se guardan en VLRES_SNSTROS. Con aviso A, avisado y constituido son DRV_VLOR_AVSDO por VSN_PRDOS; si el concepto es de recuperacion (R) el constituido es avisado/VSN_PRDOS. Sin aviso A conserva los calculados en el contexto (RN-NEW-17, parte de calculo).
- [sección 5] PRC_BORRAR_VALORES_LIQ_PENDIENTES: DELETE de VLRES_LQDCION con VLQ_NMRO_SLCTUD = solicitud, VLQ_PRDO = periodo de FUN_FCHA_PAGO, VLQ_RAM_CDGO, VLQ_CDGO_AMPRO, VLQ_CNCPTO_VLOR y EXISTS en LQDCNES_DTLLE del siniestro con LQT_ESTDO_LQDCION = C_CNF_ESTDO_LQDCION_PNDTE (todos los tipos). Es el mismo borrado de PR_CAMBIA_LIQUIDACION, FU_BORRA_LIQ y PR_BORRA_VALOR (filtros identicos), por eso se ejecuta una sola vez. Error: C_ERR_BORRAR_LIQUIDACION.
- [sección 5] PRC_BORRAR_DETALLE_CABECERA_CAMBIO: Dos DELETE de PR_CAMBIA_LIQUIDACION: detalle LQDCNES_DTLLE por solicitud, periodo y siniestro sin filtrar estado ni tipo, y cabecera LQDCNES tipo C_CNF_TPO_LQDCION por solicitud y periodo. La forma ignoraba los errores; aqui el error del trigger AUD_BRRDO (-20500) se registra en el log y se continua, cualquier otro error rechaza con C_ERR_BORRAR_DETALLE_LIQUIDACION (D-22).
- [sección 5] PRC_BORRAR_DETALLE_CABECERA_CONCEPTO: Dos DELETE de FU_BORRA_LIQ: LQDCNES_DTLLE tipo C_CNF_TPO_LQDCION por solicitud, periodo, siniestro y ramo sin filtrar estado, y luego LQDCNES tipo C_CNF_TPO_LQDCION por solicitud y periodo. Mismo tratamiento de errores que PRC_BORRAR_DETALLE_CABECERA_CAMBIO (D-22).
- [sección 5] PRC_BORRAR_AUMENTOS_CONCEPTO: Reimplementa FU_BORRA_AMNTOS (DA-24): DELETE de AMNTOS_SNSTROS con AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_SLCTUD y AMN_CNCPTO iguales a la entrada. Error: C_ERR_BORRAR_AUMENTOS. Los triggers AUD_AMNTOS_SNSTROS y TRG_AMNTOS_SNSTROS_CRM escriben respaldo y migracion.
- [sección 5] PRC_BORRAR_VALOR_BASE: Reimplementa PR_BORRA_VALOR: DELETE de VLRES_SNSTROS con VSN_NMRO_SNSTRO, VSN_CNCPTO_VLOR = VPR_VLOR_BSE (leido de VLRES_PRDCTO por codigo de concepto y ramo, DA-19), VSN_CDGO_AMPRO, VSN_RAM_CDGO y VSN_LQDCION = C_CNF_LQDCION_BASE_RCPRCION. Si VPR_VLOR_BSE es nulo no borra nada. No lee la fila del concepto. Error: C_ERR_BORRAR_VALOR_BASE. El trigger TRG_HSTRCO_VLRES respalda la fila.
- [sección 5] PRC_INSERTAR_LIQUIDACION: Registra cada periodo con valor neto positivo y marcado para liquidar con INSERTA_CONCEPTO_LIQUIDACION por nombre de parametro: solicitud, periodo de FUN_FCHA_PAGO, siniestro, desde, hasta, tipo C_CNF_TPO_LQDCION (RN-215), usuario de la entrada (DA-08), dias, mora, ramo, amparo, concepto, el valor diario del periodo como VLOR y VLOR_ORGNAL (VLOR_DIARIO: MENOR_VLOR / 30 con tarifa M, RN-219-A; MENOR_VLOR si la tarifa no lo calcula, DA-28), origen C_CNF_ORGEN_GENERADA y fecha de pago. Un mensaje no nulo o una excepcion rechaza con C_ERR_LIQUIDACION_NO_REALIZADA (RN-225). Los triggers de LQDCNES, LQDCNES_DTLLE y VLRES_LQDCION validan fechas y generan la deuda.
- [sección 5] PRC_INSERTAR_LIQUIDACION_ADICIONAL: Inserta la liquidacion adicional por la diferencia diaria con INSERTA_CONCEPTO_LIQUIDACION (solicitud, periodo, siniestro, desde, hasta, tipo de la liquidacion original, usuario de la entrada, dias, mora de la liquidacion, ramo, amparo, concepto, diferencia, 0, origen C_CNF_ORGEN_ADICIONAL, fecha de pago). Solo el MENSAJE decide el error (D-34, SQL%NOTFOUND no es confiable). Un mensaje o una excepcion rechaza con C_ERR_CORRECCION_LIQUIDACIONES ('Error cambiando la liquidacion actual.').
- [sección 5] PRC_ACTUALIZAR_VALOR_ORIGINAL: UPDATE de VLRES_LQDCION que suma la diferencia a VLQ_VLOR_ORGNAL de la liquidacion anterior (VLQ_NMRO_SLCTUD, VLQ_TPO_LQDCION, VLQ_PRDO, VLQ_SERIE, VLQ_RAM_CDGO, VLQ_CDGO_AMPRO, VLQ_CNCPTO_VLOR). Si no actualiza ninguna fila rechaza con C_ERR_ACTUALIZAR_VALOR_ORIGINAL y termina el bucle de correccion.
- [sección 5] PRC_CORREGIR_LIQUIDACIONES: Reimplementa PR_CORREGIR_LIQ_AUMENTOS. Cursor FOR sobre LQDCNES_DTLLE y VLRES_LQDCION de la solicitud con LQT_FCHA_HSTA >= mora, amparo C_CNF_AMPARO_CANON, concepto C_CNF_CNCPTO_CANON y VLQ_ORGEN distinto de C_CNF_ORGEN_ADICIONAL (RN-NEW-13). Por cada liquidacion valida la fecha desde contra la mora (RN-213), calcula nuevo valor diario = avisado/30, diferencia con VLQ_VLOR_ORGNAL y, si es distinta de 0, los dias con FU_RESTA_MES30 (RN-214-A), inserta la adicional y actualiza el valor original. Se detiene en el primer error.
- [sección 5] PRC_ASEGURAR_AUMENTO_CUOTA: Reimplementa VALIDAR_CUOTA. Cursor sobre AMNTOS_SNSTROS con AMN_NMRO_SNSTRO, AMN_SLCTUD, AMN_FCHA_MRA y AMN_CNCPTO = C_CNF_CNCPTO_CANON. Por cada aumento busca el C_CNF_CNCPTO_CUOTA del mismo dia (TRUNC(AMN_FCHA_AMNTO)); en NO_DATA_FOUND inserta con la lista de columnas de DA-22 (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION) con valores 0, usuario de la entrada y observacion nula. TOO_MANY_ROWS (dos 02 el mismo dia) y cualquier otro error rechazan con C_ERR_CUOTA_AUMENTO. No inserta el 01 de relleno (DA-06).
- [sección 5] PRC_ACTUALIZAR_VALORES_CONCEPTO: UPDATE de VLRES_SNSTROS que guarda VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO calculados, con WHERE por VSN_NMRO_SNSTRO, VSN_RAM_CDGO, VSN_CDGO_AMPRO y VSN_CNCPTO_VLOR (RN-NEW-17). Los triggers TR_VLDAR_VLRES, TRG_HSTRCO_VLRES y TRG_VLRES_SNSTROS_CRM se ejecutan solos; sus errores -20500 se mapean a C_ERR_TRIGGER_BD (D-35).
- [sección 5] PRC_ACTUALIZAR_ACUMULADOS: Guarda los acumulados calculados: UPDATE de AMPROS_SNSTROS (AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO) por AMS_NMRO_SNSTRO, AMS_CDGO_AMPRO, AMS_RAM_CDGO y AMS_NMRO_ITEM, y UPDATE de AVSOS_SNSTROS (SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO) por SNA_NMRO_ITEM, SNA_NMRO_SNSTRO y SNA_RAM_CDGO (D-29). Con aviso A y constituido tambien se guardan los de constituido (RN-NEW-04, RN-096).
- [sección 5] PRC_AUDITAR_LIMITE_NOVEDAD: Solo en la rama de rechazo no bloqueante y con ENTRO = 0 tras PRC_NOVEDADES: llama a INSERTAR_AUDITORIA para RSGOS_VGNTES_NVDDES con llaves fecha, amparo, ramo, solicitud, poliza y novedad, campo RIVN_VLOR_DFRNCIA, valor anterior = constituido, valor = avisado, modulo C_CNF_MODULO, usuario de la entrada (DA-08) y razon C_MSG_PASA_LIMITE. Un mensaje de error de la rutina rechaza con C_ERR_INTERNO.
- [sección 6] PRC_ORQ_CARGAR_BASE: Orquesta la carga comun: valida la entrada, lee el aviso y el tipo de concepto. Se detiene en el primer error.
- [sección 6] PRC_ORQ_PREPARAR_LIQUIDACION: Orquesta la carga de datos de la liquidacion: valores previos, fecha de pago y periodo, fecha de desocupacion, datos de poliza y tarifa. Todo sin escribir.
- [sección 6] PRC_ORQ_CALCULAR_GENERAR: Modo generar: calcula y valida sin escribir, en este orden: periodo 2 por retiro, unificar periodos, ajuste de fraccionado, valor base, tarifa, dias, ajuste bisiesto y limites (valor a liquidar y 60 dias).
- [sección 6] PRC_ORQ_CALCULAR_CAMBIO: Modo cambiar: calcula y valida sin escribir, en este orden: fechas del primer mes, forzar periodo 1 al total avisado, unificar periodos, valor base, tarifa, dias, limites (sin rechazo) y, con valor neto positivo, fecha desde de cada periodo contra la mora.
- [sección 6] PRC_ORQ_PERSISTIR_LIQUIDACION: Persistencia de la liquidacion, solo si todo lo anterior fue OK. En modo cambiar borra primero valores pendientes, detalle y cabecera; en ambos modos inserta los periodos con valor neto positivo.
- [sección 6] PRC_ORQ_LIQUIDAR_GENERAR: Con el contexto base ya cargado ejecuta la generacion: preparar datos, calcular y validar, persistir. Fija el modo del contexto en generar.
- [sección 6] PRC_ORQ_LIQUIDAR_CAMBIO: Con el contexto base ya cargado ejecuta el cambio de liquidacion: preparar datos, calcular y validar, persistir (borrar y reinsertar). Fija el modo del contexto en cambiar.
- [sección 6] PRC_ORQ_GENERAR_LIQUIDACION: Operacion 1. Carga base y, solo si el concepto es 01 o 02, genera la liquidacion con la rama de PR_ENVIA_LIQUIDACION; en el alta no se evalua SNA_DSCRPCION_ESTDO (RN-NEW-19). Con otro concepto termina OK sin hacer nada.
- [sección 6] PRC_ORQ_CAMBIAR_LIQUIDACION: Operacion 2. Carga base y los valores previos y, solo si el concepto es 01 o 02 y el avisado total (P_VLOR_AVSDO mensual por SVE_PRDOS; un periodo si el concepto no tiene fila) difiere de P_VLOR_AVSDO_PREVIO, cambia la liquidacion: con aviso A usa la rama de PR_CAMBIA_LIQUIDACION; con otro estado genera con la rama de PR_ENVIA_LIQUIDACION (RN-NEW-18, D-36, DA-45). En otro caso termina OK sin hacer nada.
- [sección 6] PRC_ORQ_BORRAR_CONCEPTO: Operacion 3. Carga base y la fecha de pago (para el periodo), y borra en este orden: aumentos del concepto, valores de liquidacion pendientes, detalle y cabecera, concepto base de recuperacion. No lee la fila del concepto en VLRES_SNSTROS (DA-19). La condicion FU_BORRA_CONCEPTO_DEUDA = TRUE la evalua registro antes de invocar (RN-229-A, DA-24).
- [sección 6] PRC_ORQ_VALIDAR_CUOTA: Operacion 4. Carga base (sin concepto) y asegura el aumento 02 de cada 01. Registro la invoca antes de FU_ACTUALIZA_DEUDA y solo si VALIDAR_DVA devuelve N (RN-NEW-14); corre antes de cualquier otra persistencia. VALIDA_CNCPTO_SIN no se invoca (DA-06).
- [sección 6] PRC_ORQ_VALIDAR_EDICION: Operacion 6 (solo lectura). Carga base y valores del concepto registrado y ejecuta el rechazo de la edicion directa (RN-094, RN-NEW-06). No escribe.
- [sección 6] PRC_ORQ_CARGAR_DATOS_AUMENTO: Orquesta la carga de los datos que necesita el aumento: datos de poliza, tipo de amparo, destino del inmueble y division de la direccion.
- [sección 6] PRC_ORQ_CORREGIR_LIQ_AUMENTO: Solo con aviso A y sin mensaje de PRC_NOVEDADES: consulta la fecha de pago y corrige las liquidaciones por aumento. Un mensaje no nulo rechaza (RN-210-B).
- [sección 6] PRC_ORQ_APLICAR_AUMENTO: Cambio de seguro por aumento (PR_CAMBIO_SEGURO). Valida todo lo posible antes de escribir: avisado no cero, fecha y novedad, periodo, datos del aumento, PRC_VALIDA_MANUAL y rechazo. Luego registra la novedad, audita el limite si el rechazo es no bloqueante y ENTRO = 0, y corrige liquidaciones. No invoca PRC_RECHAZAR_EDICION_CONCEPTO (DA-19).
- [sección 6] PRC_ORQ_VALIDAR_CAMBIO_SEGURO: Fase sin escritura propia de la operacion 5: carga base, valores previos y asegurado vigente; valida recuperacion en cero; evalua precondiciones, avisado contra asegurado y calcula los totales del avisado.
- [sección 6] PRC_ORQ_PERSISTIR_CAMBIO_SEGURO: Fase de persistencia de la operacion 5: ejecuta el aumento al seguro si hace falta, aplica la igualacion solo si termino sin error, calcula los valores finales y los guarda junto con los acumulados.
- [sección 6] PRC_ORQ_CAMBIAR_SEGURO: Operacion 5. Si las precondiciones (P_GENERA = N y avisado total distinto del previo: P_VLOR_AVSDO mensual por SVE_PRDOS, un periodo si el concepto no tiene fila, como RN-NEW-02; DA-45) no se cumplen termina OK sin hacer nada. Carga los valores previos antes de decidir. En otro caso ejecuta la fase de validacion y despues la de persistencia.
- [sección 7] PRC_GENERAR_LIQUIDACION: Operacion publica 1 (PR_ENVIA_LIQUIDACION). Genera la liquidacion de un concepto 01 o 02. Nunca propaga excepciones: las captura por nombre, las mapea y devuelve T_RESULTADO. Con P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; con FALSE solo devuelve el resultado.
- [sección 7] PRC_CAMBIAR_LIQUIDACION: Operacion publica 2 (PR_CAMBIA_LIQUIDACION). Cambia la liquidacion al cambiar el avisado. Misma politica de excepciones y de P_CONFIRMAR.
- [sección 7] PRC_BORRAR_LIQUIDACION_CONCEPTO: Operacion publica 3 (FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR). Borra aumentos y liquidaciones de un concepto. Registro la invoca despues de borrar la fila del concepto. Misma politica de excepciones y de P_CONFIRMAR.
- [sección 7] PRC_VALIDAR_CUOTA: Operacion publica 4 (VALIDAR_CUOTA). Asegura el aumento 02 de cada aumento 01 de la solicitud, siniestro y mora. Misma politica de excepciones y de P_CONFIRMAR.
- [sección 7] PRC_CAMBIAR_SEGURO: Operacion publica 5 (PR_CAMBIO_SEGURO y PR_CORREGIR_LIQ_AUMENTOS, con la correccion DA-05: devuelve exito o error). No aplica el rechazo de edicion de concepto registrado (DA-19). Misma politica de excepciones y de P_CONFIRMAR.
- [sección 7] PRC_VALIDAR_EDICION_CONCEPTO: Operacion publica 6, solo lectura, sin COMMIT ni ROLLBACK (DA-19). Recibe el concepto y el avisado nuevo, y devuelve el rechazo de RN-094 o RN-NEW-06, o OK. Registro la usa en la edicion directa de un concepto ya registrado.
Las demás secciones se generan EN PARALELO con la tuya y no pueden agregar campos: no omitas ninguno.

## Constantes y códigos disponibles (ya declarados en la especificación)

- C_CNF_CNCPTO_CANON VARCHAR2(2) := '01'
- C_CNF_CNCPTO_CUOTA VARCHAR2(2) := '02'
- C_CNF_AMPARO_CANON VARCHAR2(2) := '01'
- C_CNF_TPO_LQDCION VARCHAR2(2) := '04'
- C_CNF_NOVEDAD_AUMENTO VARCHAR2(2) := '04'
- C_CNF_ESTDO_LQDCION_PNDTE VARCHAR2(2) := '01'
- C_CNF_ORGEN_GENERADA VARCHAR2(1) := 'G'
- C_CNF_ORGEN_ADICIONAL VARCHAR2(1) := 'A'
- C_CNF_LQDCION_BASE_RCPRCION VARCHAR2(2) := '02'
- C_CNF_MODULO VARCHAR2(10) := 'SNSTROS'
- C_CNF_VM_AUTOMATICO VARCHAR2(1) := 'N'
- C_CNF_VM_TTAL_ASGRADO NUMBER := 0
- C_CNF_VM_NOVEDAD_WEB VARCHAR2(1) := 'N'
- C_CNF_VM_SIN_PRIMA VARCHAR2(1) := 'S'
- C_CNF_NV_CESION VARCHAR2(2) := 'NO'
- C_CNF_NV_COBRAR VARCHAR2(2) := 'SI'
- C_CNF_NV_NOVEDAD_WEB VARCHAR2(1) := 'N'
- C_DIAS_MES_COMERCIAL NUMBER := 30
- C_MAX_DIAS_LIQUIDACION NUMBER := 60
- C_PRDOS_DOS NUMBER := 2
- C_TPO_TSA_MENSUAL VARCHAR2(1) := 'M'
- C_TPO_TSA_UNICA VARCHAR2(1) := 'U'
- C_TPO_VLOR_SINIESTRO VARCHAR2(1) := 'S'
- C_TPO_VLOR_RECUPERACION VARCHAR2(1) := 'R'
- C_RECHAZO_ERROR VARCHAR2(1) := 'E'
- C_AVISO_CON_AUMENTO VARCHAR2(1) := 'A'
- C_SI VARCHAR2(1) := 'S'
- C_NO VARCHAR2(1) := 'N'
- C_DIA_PRIMERO VARCHAR2(2) := '01'
- C_DIA_29 VARCHAR2(2) := '29'
- C_DIA_30 VARCHAR2(2) := '30'
- C_MES_FEBRERO VARCHAR2(2) := '02'
- C_FORMATO_FECHA_NOVEDAD VARCHAR2(30) := 'DD/MM/YYYY HH24:MI:SS'
- C_HORA_NOVEDAD VARCHAR2(10) := ' 12:01:06'
- C_MSG_PASA_LIMITE VARCHAR2(40) := 'Pasa el limite permitido'
- C_ESTADO_OK VARCHAR2(10) := 'OK'
- C_ESTADO_ERROR VARCHAR2(10) := 'ERROR'
- C_OP_GENERAR_LIQUIDACION VARCHAR2(30) := 'GENERAR_LIQUIDACION'
- C_OP_CAMBIAR_LIQUIDACION VARCHAR2(30) := 'CAMBIAR_LIQUIDACION'
- C_OP_BORRAR_LIQUIDACION VARCHAR2(30) := 'BORRAR_LIQUIDACION'
- C_OP_VALIDAR_CUOTA VARCHAR2(30) := 'VALIDAR_CUOTA'
- C_OP_CAMBIAR_SEGURO VARCHAR2(30) := 'CAMBIAR_SEGURO'
- C_OP_VALIDAR_EDICION VARCHAR2(30) := 'VALIDAR_EDICION'
- C_ORA_CONEXION PLS_INTEGER := -3114
- C_ORA_TRIGGER_BRRDO PLS_INTEGER := -20500
- C_OK := 0 (OK)
- C_ERR_ENTRADA_INVALIDA := 1001 (VALIDACION)
- C_ERR_AVISO_NO_ENCONTRADO := 1002 (NO_ENCONTRADO)
- C_ERR_RECUPERACION_EN_CERO := 1003 (VALIDACION)
- C_ERR_CAMBIO_VLOR_SINIESTRO := 1004 (CONFLICTO)
- C_ERR_EDICION_CONCEPTO_REGISTRADO := 1005 (CONFLICTO)
- C_ERR_SIN_CONCEPTO_RECUPERACION := 1006 (VALIDACION)
- C_ERR_AVISADO_CERO := 1007 (VALIDACION)
- C_ERR_AUMENTO_RECHAZADO := 1008 (VALIDACION)
- C_ERR_NOVEDAD_AUMENTO := 1009 (VALIDACION)
- C_ERR_CORRECCION_LIQUIDACIONES := 1010 (VALIDACION)
- C_ERR_FECHA_DESDE_MENOR_MORA := 1011 (VALIDACION)
- C_ERR_CUOTA_AUMENTO := 1012 (VALIDACION)
- C_ERR_ACTUALIZAR_VALOR_ORIGINAL := 1013 (VALIDACION)
- C_ERR_FECHA_RETIRO := 1014 (VALIDACION)
- C_ERR_VALOR_LIQUIDAR_NO_POSITIVO := 1015 (VALIDACION)
- C_ERR_MAXIMO_DIAS_LIQUIDACION := 1016 (VALIDACION)
- C_ERR_LIQUIDACION_NO_REALIZADA := 1017 (VALIDACION)
- C_ERR_CALCULO_DIAS := 1018 (VALIDACION)
- C_ERR_BORRAR_LIQUIDACION := 1019 (VALIDACION)
- C_ERR_BORRAR_AUMENTOS := 1020 (VALIDACION)
- C_ERR_FECHA_PAGO_NO_ENCONTRADA := 1021 (NO_ENCONTRADO)
- C_ERR_BORRAR_DETALLE_LIQUIDACION := 1022 (VALIDACION)
- C_NTF_VALOR_MAYOR_ASEGURADO := 1101 (NOTIFICACION)
- C_NTF_RIESGO_NO_VIGENTE := 1102 (NOTIFICACION)
- C_NTF_ACTUALIZA_VALOR_MENOR := 1103 (NOTIFICACION)
- C_ERR_CONEXION := 2000 (DEPENDENCIA)
- C_ERR_PERIODO_NO_DISPONIBLE := 2001 (DEPENDENCIA)
- C_ERR_FECHA_PAGO_NO_DISPONIBLE := 2002 (DEPENDENCIA)
- C_ERR_VALIDA_MANUAL_NO_DISPONIBLE := 2003 (DEPENDENCIA)
- C_ERR_RECHAZO_NO_CATALOGADO := 3001 (INTERNO)
- C_ERR_BORRAR_VALOR_BASE := 3002 (INTERNO)
- C_ERR_TRIGGER_BD := 3003 (INTERNO)
- C_ERR_INTERNO := 9999 (INTERNO)

## Campos de T_ENTRADA (ya declarados en la especificación)

- P_USUARIO VARCHAR2(30)
- P_NMRO_SLCTUD NUMBER
- P_NMRO_SNSTRO NUMBER
- P_RAM_CDGO VARCHAR2(2)
- P_FCHA_MRA DATE
- P_CDGO_AMPRO VARCHAR2(2)
- P_CNCPTO_VLOR VARCHAR2(4)
- P_VLOR_AVSDO NUMBER
- P_VLOR_AVSDO_PREVIO NUMBER
- P_GENERA VARCHAR2(1)
- P_ADICIONALES VARCHAR2(1)
- P_RETIRO VARCHAR2(1)
- P_CAMBIO_FECHA VARCHAR2(1)
- P_VLDO VARCHAR2(1)
- P_FCHA_DSDE1 DATE
- P_FCHA_HSTA1 DATE
- P_VLOR1 NUMBER
- P_DIAS1 NUMBER
- P_FCHA_DSDE2 DATE
- P_FCHA_HSTA2 DATE
- P_VLOR2 NUMBER
- P_DIAS2 NUMBER

## Decisiones aceptadas que afectan a esta sección


## Reglas a implementar

## Código fuente de la forma citado por las reglas

(ninguno)

## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- LQDCNES: LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER!, LQD_FCHA_MDFCCION!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
- VLRES_LQDCION: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- HSTRCO_VLRES_SNSTROS: HVS_CNCPTO_VLOR!, HVS_NMRO_SNSTRO!, HVS_CDGO_AMPRO!, HVS_RAM_CDGO!, HVS_LQDCION!, HVS_VLOR_AVSDO!, HVS_VLOR_CNSTTDO!, HVS_FCHA_RPRTE!, HVS_ESTDO!, HVS_USRIO!, HVS_FCHA_MDFCCION!, HVS_PRDOS!, HVS_USRIO_HSTRCO!, HVS_FCHA_HSTRCO, HVS_OPRCION
- PKG_OPERACION.PRC_NOVEDADES(SOLICITUD IN NUMBER, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN/OUT DATE, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, VALOR_ANT IN NUMBER, CERTIFICADO IN NUMBER, VALOR IN NUMBER, NOVEDAD IN VARCHAR2, ENTRO IN/OUT NUMBER, MODULO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, CESION IN VARCHAR2, COBRAR IN VARCHAR2, PERIODO IN VARCHAR2, TIPO_TASA_P IN VARCHAR2, TASA_P IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2)
- PKG_OPERACION.PRC_VALIDA_MANUAL(AUTOMATICO IN VARCHAR2, TIPO_NOVEDAD IN VARCHAR2, NMRO_SLCTUD IN NUMBER, NMRO_POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, AMPARO IN VARCHAR2, FECHA_NOVEDAD IN DATE, CERTIFICADO IN/OUT NUMBER, CONCEPTO IN VARCHAR2, VALOR IN NUMBER, COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO_AMPARO IN VARCHAR2, RESULTADO OUT NUMBER, MENSAJE IN/OUT VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, MENSAJE_INF IN/OUT VARCHAR2, TTAL_ASGRADO IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2, P_DESTINO_INMUEBLE IN VARCHAR2, P_DVSION_POLITICA IN NUMBER, P_SINPRIMA IN VARCHAR2, P_IVA IN VARCHAR2, P_TA_EXCEPCIONES IN VARRAY)
- PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2) RETURN VARCHAR2
- PKG_SINIESTROS.FUN_FCHA_PAGO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FECHA_RETIRO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- FU_RESTA_MES30(FECHAFF IN DATE, FECHAII IN DATE, MENSAJE OUT VARCHAR2) RETURN NUMBER
- F_ESBISIESTO(FECHA IN DATE) RETURN VARCHAR2
- INSERTAR_AUDITORIA(TABLA IN VARCHAR2, LLAVE1 IN VARCHAR2, LLAVE2 IN VARCHAR2, LLAVE3 IN VARCHAR2, LLAVE4 IN VARCHAR2, LLAVE5 IN VARCHAR2, LLAVE6 IN VARCHAR2, LLAVE7 IN VARCHAR2, LLAVE8 IN VARCHAR2, LLAVE9 IN VARCHAR2, LLAVE10 IN VARCHAR2, CAMPO IN VARCHAR2, VALOR_ANT IN VARCHAR2, VALOR IN VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, FECHA IN DATE, RAZON IN VARCHAR2, MENSAJE OUT VARCHAR2)
- INSERTA_CONCEPTO_LIQUIDACION(NMRO_SLCTUD IN NUMBER, PRDO IN VARCHAR2, SNSTRO IN NUMBER, DSDE IN DATE, HSTA IN DATE, TPO_LQDCION IN/OUT VARCHAR2, USUARIO IN VARCHAR2, DIAS IN NUMBER, FCHA_MRA IN DATE, RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, CNCPTO_VLOR IN VARCHAR2, VLOR IN NUMBER, VLOR_ORGNAL IN NUMBER, ORGEN IN VARCHAR2, FCHA_PGO IN DATE, MENSAJE OUT VARCHAR2)
