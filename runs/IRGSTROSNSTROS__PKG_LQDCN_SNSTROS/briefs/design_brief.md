# Brief de diseño: PKG_LQDCN_SNSTROS

Funcionalidades: F13, F14. Reglas que aplican: 67.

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



## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AJSTES_SNSTROS: AJS_FCHA_AJSTE!, AJS_CDGO_AJSTDOR!, AJS_RAM_CDGO!, AJS_NMRO_SNSTRO!, AJS_VLOR_AJSTE!, AJS_VLOR_HNRRIOS!, AJS_USRIO!, AJS_FCHA_MDFCCION!
- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- ARRENDATARIOS_APROBADOS: ARR_TPO_IDNTFCCION!, ARR_NMRO_IDNTFCCION!, ARR_TPO_ARRNDTRIO!, ARR_NMBRE, ARR_SES_NMRO!
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CASOS_CBRNZA: CSC_CDGO_CBRDOR!, CSC_NMRO_SLCTUD!, CSC_FCHA_MRA!, CSC_FCHA_ASGNCION!, CSC_FCHA_APRTRA!, CSC_ESTDO_CBRANZA!, CSC_TPO_CBRNZA!, CSC_USRIO!, CSC_FCHA_MDFCCION!
- CAUSAS_SNSTRO: CAS_CDGO_CAUSA!, CAS_RAM_CDGO!, CAS_DSCRPCION!, CAS_USRIO!, CAS_FCHA_MDFCCION!
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CNTRTOS_DVLVER: CND_CDGO_DVLCION!, CND_FCHA_DVLCION!, CND_NMRO_SNSTRO!, CND_RAM_CDGO!, CND_USRIO!, CND_FCHA_MDFCCION!, CND_TXTO, CND_MDLO_RLZA
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DDAS_ARRNDTRIOS: DAR_NMRO_SLCTUD!, DAR_FCHA_MRA!, DAR_TPO_ARRNDTRIO!, DAR_TPO_IDNTFCCION!, DAR_NMRO_IDNTFCCION!, DAR_NMRO_PLZA!, DAR_CLSE_PLZA!, DAR_RAM_CDGO!
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- DTLLE_DCMNTOS_SNSTRO: DDS_NMRO_ITEM!, DDS_CODIGO_DOCUMENTO!, DDS_NMRO_PLZA!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- ESTADO_CTA_RCBOS: EST_SLCTUD, EST_FCHA_MRA, EST_PLZA, EST_FCHA_MVTO, EST_TPO_RCBO, EST_VLOR_AFNZDO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_TPO_RFRNCIA, EST_ORGEN_RCDO, EST_ESTDO_RCBO, EST_CDGO_CNCPTO, EST_FCHA_DSDE, EST_FCHA_HSTA
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LQDCNES: LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER!, LQD_FCHA_MDFCCION!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- LQDCNES_SNSTROS: LQS_NMRO_SNSTRO!, LQS_RAM_CDGO!, LQS_TPO_LQDCION!, LQS_FCHA_DSDE!, LQS_FCHA_HSTA!, LQS_FCHA_PGO!, LQS_NMRO_DIAS, LQS_USRIO!, LQS_FCHA_MDFCCION!
- OBJCNES_SNSTROS: OBS_CDGO_OBJCION!, OBS_CDGO_AMPRO!, OBS_NMRO_SNSTRO!, OBS_RAM_CDGO!, OBS_USRIO!, OBS_FCHA_MDFCCION!, OBS_FCHA_OBJCION, OBS_FCHA_SBSNCION, OBS_SUBSANA!, OBS_TXTO, OBS_TPO!
- PGOS_EFCTDOS_SNSTROS: PES_FCHA_PGO!, PES_NMRO_PLZA!, PES_CLSE_PLZA!, PES_RAM_CDGO!, PES_NMRO_SNSTRO!, PES_VLOR_PGDO!, PES_VLOR_SNSTRO!, PES_VLOR_RCPRCNES!, PES_FCHA_DSDE!, PES_FCHA_HSTA!, PES_NMRO_DIAS!, PES_TPO_PAGO!, PES_USRIO!, PES_FCHA_MDFCCION!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRDCTO_RCDO: PRC_RAM_CDGO!, PRC_CNCPTO_VLOR!, PRC_CNCPTO_RCDO!
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AMPRO: RRA_CDGO_AMPRO!, RRA_NMRO_CRTFCDO!, RRA_NMRO_ITEM!, RRA_NMRO_PLZA!, RRA_CLSE_PLZA!, RRA_RAM_CDGO!, RRA_NMRO_IDNTFCCION!, RRA_TPO_IDNTFCCION!, RRA_VLOR_ASGRDO_TTAL!, RRA_VLOR_ASGRDO_FLTNTE!, RRA_VLOR_PRMA_NTA!, RRA_VLOR_PRMA_ANUAL!, RRA_FCHA_DSDE_ACTUAL!, RRA_FCHA_HSTA_ACTUAL!, RRA_DIAS_VGNCIA_ACTUAL!, RRA_TPO_TSA!, RRA_TSA_AMPRO!, RRA_PRCNTJE_DDCBLE!, RRA_TPO_DDCBLE!, RRA_MNMO_DDCBLE!, RRA_PRCNTJE_INDCE!, RRA_VLOR_BSE_INDCE!, RRA_USRIO!, RRA_FCHA_MDFCCION!, RRA_PRCNTJE_DSCNTO, RRA_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR: RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NITS: RRN_NMRO_IDNTFCCION!, RRN_TPO_IDNTFCCION!, RRN_NMRO_ITEM!, RRN_NMRO_CRTFCDO!, RRN_NMRO_PLZA!, RRN_CLSE_PLZA!, RRN_RAM_CDGO!, RRN_TPO_NIT!, RRN_USRIO!, RRN_FCHA_MDFCCION!
- RSGOS_RCBOS_NVDAD: REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_SGMNTO: RSG_CODIGO, RSG_SLCTD, RSG_NMRO_IDNTFCCION, RSG_TPO_IDNTFCCION, RSG_TPO_NIT, RSG_ESTADO, RSG_FCHA_MDFCCION, RSG_OBSERVACION
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_NITS: RVN_PRS_NMRO_IDNTFCCION!, RVN_PRS_TPO_IDNTFCCION!, RVN_NMRO_ITEM!, RVN_NMRO_PLZA!, RVN_CLSE_PLZA!, RVN_RAM_CDGO!, RVN_TPO_NIT!, RVN_USRIO!, RVN_FCHA_MDFCCION!
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- SLCTDES_ENVIAR_AREAS: SEA_CDGO_AREA!, SEA_CIA_CDGO!, SEA_NMRO_SLCTUD!, SEA_USRIO_PIDE!, SEA_USRIO!, SEA_FCHA_ACTLZCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SNSTROS_ALTRA: SAL_CDGO_AMPRO!, SAL_NMRO_SNSTRO!, SAL_NMRO_PLZA!, SAL_CLSE_PLZA!, SAL_RAM_CDGO!, SAL_PRDO_PGO!, SAL_ALTRA!, SAL_PRDO_AVSO!, SAL_VLOR_PGDO!, SAL_USRIO!, SAL_FCHA_MDFCCION!
- SNSTROS_NUEVOS: SNV_FCHA_PGO!, SNA_NMRO_PLZA!, SNV_NMRO_ITEM!, SNV_FCHA_MRA!, SNV_NMRO_SNSTRO!, SNV_RAM_CDGO!, SNV_CDGO_AMPRO!, SNV_TIPO_SNSTRO!, SNV_USRIO_CREACION!, SNV_FCHA_CREACION!
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
- VLRES_AJSTDOS: VAJ_RAM_CDGO!, VAJ_CDGO_AMPRO!, VAJ_CDGO_AJSTDOR!, VAJ_NMRO_SNSTRO!, VAJ_CNCPTO_VLOR!, VAJ_FCHA_AJSTE!, VAJ_VLOR!, VAJ_USRIO!, VAJ_FCHA_MDFCCION!
- VLRES_AMPRO_PRDCTO: VAR_RAM_CDGO!, VAR_CDGO_AMPRO!, VAR_CNCPTO_VLOR!, VAR_USRIO!, VAR_FCHA_MDFCCION!, VAR_INCLUIR_CRTLA, VAR_TXTO_LMTE_CBRTRA
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_LQDCION: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_PGO_EFCTDOS: VPE_RAM_CDGO!, VPE_CDGO_AMPRO!, VPE_NMRO_SNSTRO!, VPE_CNCPTO_VLOR!, VPE_VLOR!, VPE_FCHA_PGO!, VPE_USRIO!, VPE_FCHA_MDFCCION!
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- CNV_RADICACIONES: POLIZA!, CLASE!, RAMO!, SOLICITUD!, FECHA!, TIPO_SOLICITUD!, CODIGO_CONVENIO!
- DATOS_CONTRATOS: SECUENCIA_CONTRATO!, SOLICITUD!, POLIZA!, CLASE!, RAMO!, FECHA_INICIO_CONTRATO!, PERIODO_INICIAL!, PERIODO_PORROGA!, CANON_INICIAL!, TIPO_AUMENTO_CANON!, MONTO_AUMENTO_CANON!, USUARIO_CREACION!, FECHA_CREACION!, CUOTA_INICIAL, TIPO_AUMENTO_CUOTA, MONTO_AUMENTO_CUOTA, FECHA_INICIO_CUOTA, USUARIO_MODIFICACION, FECHA_MODIFICACION, INCLUYE_IVA_COMERCIAL, DATOS_REALES
- LMTES_IND_RSGOS: LIR_NMRO_ITEM!, LIR_FCHA_MRA!, LIR_NMRO_PLZA!, LIR_CLSE_PLZA!, LIR_RAM_CDGO!, LIR_LMTE_INDMNZCION!, LIR_USRIO!, LIR_FCHA_MDFCCION!, LIR_FCHA_RTRO, LIR_FCHA_INGRSO, LIR_FCHA_AMNTO, LIR_CNTDAD_PGOS, LIR_ULTMA_FCHA_HSTA, LIR_OBSRVCNES, LIR_CNTDAD_AUMNTO
- NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!, RIVN_NMRO_CRTFCDO!
- ORDNES_PGO: OPG_NMRO_SLCTUD, OPG_TPO_LQDCION, OPG_PRDO, OPG_SERIE, OPG_RAM_CDGO, OPG_CDGO_AMPRO, OPG_CNCPTO_VLOR, OPG_FCHA_DSDE, OPG_FCHA_HSTA, OPG_NMRO_SNSTRO, OPG_ESTDO_SNSTRO, OPG_ESTDO_PGO, OPG_FCHA_ESTDO, OPG_VLOR_CNSTTDO, OPG_NMRO_PGOS, OPG_USER, OPG_FCHA_MDFCCION, OPG_ESTDO_ORD_PGO, OPG_OBSRVCNES
- RSGOS_RCBOS_NVLOR: RNV_FCHA_NVDAD!, RNV_CDGO_AMPRO!, RNV_NMRO_ITEM!, RNV_NMRO_CRTFCDO!, RNV_NMRO_PLZA!, RNV_CLSE_PLZA!, RNV_RAM_CDGO!, RNV_CNCPTO_VLOR!, RNV_VLOR!, RNV_USRIO!, RNV_FCHA_MDFCCION!
- RSGOS_VGNTES_NVLOR: RVNV_FCHA_NVDAD!, RVNV_CDGO_AMPRO!, RVNV_RAM_CDGO!, RVNV_NMRO_ITEM!, RVNV_NMRO_PLZA!, RVNV_CLSE_PLZA!, RVNV_CNCPTO_VLOR!, RVNV_VLOR!, RVNV_USRIO!, RVNV_FCH_MDFCCION!
- RSGOS_VGNTES_VLRES: RVV_NMRO_ITEM!, RVV_NMRO_PLZA!, RVV_CLSE_PLZA!, RVV_RAM_CDGO!, RVV_CNCPTO_VLOR!, RVV_VLOR!, RVV_USRIO!, RVV_FCHA_MDFCCION!
- SLCTDES_VGNTES: SVI_NMRO_IDNTFCCION!, SVI_TPO_IDNTFCCION!, SVI_NMRO_ITEM!, SVI_NMRO_PLZA!, SVI_CLSE_PLZA!, SVI_RAM_CDGO!, SVI_USRIO!, SVI_FCHA_MDFCCION
- ACMLDOS_AMPRO: ACA_NMRO_CRTFCDO!, ACA_NMRO_PLZA!, ACA_CLSE_PLZA!, ACA_RAM_CDGO!, ACA_CDGO_AMPRO!, ACA_NMRO_RSGOS!, ACA_VLOR_ASGRDO!, ACA_PRMA_NTA!, ACA_USRIO!, ACA_FCHA_ACTLZCION!
- ADTRIAS: ADT_NMBRE_TBLA!, ADT_LLVE1!, ADT_LLVE2, ADT_LLVE3, ADT_LLVE4, ADT_LLVE5, ADT_LLVE6, ADT_LLVE7, ADT_LLVE8, ADT_LLVE9, ADT_LLVE10, ADT_CMPO, ADT_VLOR_ANTRIOR, ADT_VLOR_NVO, ADT_MDLO, ADT_USRIO!, ADT_FCHA!, ADT_RZON_ACTLZCION
- ADTRIA_CMBIO_TSA: ACT_CDGO_AMPRO!, ACT_NMRO_ITEM!, ACT_NMRO_PLZA!, ACT_NMRO_CRTFCDO!, ACT_PRMA_NTA!, ACT_VLOR_ASGRDO!, ACT_TSA_AMPRO!, ACT_USRIO!, ACT_FCHA_MDFCCION!
- ADTRIA_CNTRLES: ADC_SCNCIA!, ADC_NMRO_SLCTUD!, ADC_FCHA_MRA!, ADC_CDGO!, ADC_USRIO!, ADC_FCHA_MDFCCION!
- AUDITORIA_RESTRING: AUR_NMRO_IDNTFCCION!, AUR_TPO_IDNTFCCION!, AUR_TPO_RESTRICCION!, AUR_OPERACION!, AUR_USUARIO!, AUR_FECHA_REG!
- AUMENTOS_CONTRATOS: SECUENCIA_AUMENTO!, SECUENCIA_CONTRATO!, SOLICITUD!, CONCEPTO!, FECHA_AUMENTO!, VALOR_SIN_IVA!, VALOR_IVA!, TOTAL_VALOR!, PORCENTAJE_LIQ!, MARCA_INGRESO!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- CMPRMSOS_RNTGROS: CMR_SECUENCIA!, CMR_NMRO_SLCTUD!, CMR_FCHA_MRA!, CMR_NMRO_PLZA!, CMR_CNCPTO!, CMR_FCHA_DSDE!, CMR_FCHA_HSTA!, CMR_VLOR_DDA!, CMR_ESTDO!, CMR_OBSRVCION, CMR_USRIO!, CMR_FCHA_MDFCCION!, CMR_MRCA_RNTGRO!, CMR_MRCA_RCDO!, CMR_MRCA_IMPRMIR!, CMR_MRCA_IMPRSA!, CMR_CDGO_FCHA!, CMR_CDGO_CNCPTO!, CMR_FCHA_DE_SLCTUD, CMR_FCHA_VNCMNTO, CMR_MRCA_CMPSCION_AUTMTCA, CMR_FCHA_CMPSCION, CMR_CDGO_MNSJE
- CNV_ASEGURADOS: POLIZA!, CLASE!, RAMO!, SOLICITUD!, FECHA!, TIPO_SOLICITUD!, AMPARO!
- CO532_AUD_DIST: HIST_DISTR_COD_HIS_DIS!, SINIESTRO_COD_SIN, COD_AUD!, PASO!, FECHA!, FUNCION!, OBSERVACION!
- DATOS_CONTRATOS_HISTORICO: SECUENCIA_HISTORICO!, SECUENCIA_CONTRATO!, SOLICITUD!, POLIZA!, CLASE!, RAMO!, FECHA_INICIO_CONTRATO!, PERIODO_INICIAL!, PERIODO_PORROGA!, CANON_INICIAL!, TIPO_AUMENTO_CANON!, MONTO_AUMENTO_CANON!, USUARIO_CREACION!, FECHA_CREACION!, CUOTA_INICIAL, TIPO_AUMENTO_CUOTA, MONTO_AUMENTO_CUOTA, FECHA_INICIO_CUOTA, USUARIO_MODIFICACION, FECHA_MODIFICACION, INCLUYE_IVA_COMERCIAL, DATOS_REALES, OPERACION, USUARIO_ACTUALIZACION, FECHA_ACTUALIZACION
- DDAS_PLZAS: DDP_NMRO_PLZA!, DDP_CLSE_PLZA!, DDP_RAM_CDGO!, DDP_SERIE!, DDP_NMRO_SLCTUD!, DDP_FCHA_MRA!, DDP_FCHA_DSDE!, DDP_FCHA_HSTA!, DDP_CNCPTO!, DDP_VLOR_DDA!, DDP_VLOR_PGDO!, DDP_ORGEN!, DDP_USRIO!, DDP_FCHA_MDFCCION!, DDP_PGDO!, DDP_CAUSAL, DDP_DSCRPCION
- DDAS_PLZAS_IMG: DDP_NMRO_PLZA!, DDP_CLSE_PLZA!, DDP_RAM_CDGO!, DDP_SERIE!, DDP_NMRO_SLCTUD!, DDP_FCHA_MRA!, DDP_FCHA_DSDE!, DDP_FCHA_HSTA!, DDP_CNCPTO!, DDP_VLOR_DDA!, DDP_VLOR_PGDO!, DDP_ORGEN!, DDP_USRIO!, DDP_FCHA_MDFCCION!, DDP_PGDO!, DDP_CAUSAL, DDP_DSCRPCION, DDP_FCHA_BRRDO, DDP_USRIO_BRRDO, DDP_OPRCION!
- DETALLE_CASOS_COBRAR: SECUENCIA!, SECUENCIA_COBRADOR!, PERIODO_DISTRIBUCION, COBRADOR!, NUMERO_SINIESTRO!, RAMO!, GESTION!, TIPO_CARTERA!, ESTADO_CASO!, FECHA_ASIGNACION!, VALOR_DEUDA_INICIAL!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION, SOLICITUD!
- DTLLE_CNTRLES: DTC_SECUENCIA!, DTC_NMRO_SLCTUD!, DTC_FCHA_MRA!, DTC_CDGO!, DTC_NMBRE_TBLA!, DTC_NMBRE_CMPO!, DTC_VLOR_CMPO!, DTC_VLOR_ANT!
- ESTDOS_PLZAS: ESP_NMRO_PLZA!, ESP_CLSE_PLZA!, ESP_RAM_CDGO!, ESP_ESTDO_PLZA!, ESP_FCHA_MDFCCION!, ESP_USRIO!, ESP_CDGO_SUC!, ESP_CDGO_CIA!, ESP_OBSRVCION
- ESTDOS_SNSTROS: ESN_SCNCIA!, ESN_NMRO_SLCTUD!, ESN_FCHA_SNSTRO!, ESN_ESTDO_SNSTRO!, ESN_ESTDO_PGO!, ESN_USRIO!, ESN_FCHA_MDFCCION!
- HSTRCOS_PLZAS: HPO_RAM_CDGO!, HPO_NMRO_PLZA!, HPO_CLSE_PLZA!, HPO_NMRO_CRTFCDO!, HPO_DIAS_VGNCIA_ACTUAL!, HPO_ESTDO_PLZA!, HPO_NMRO_SLCTUD, HPO_FCHA_ESTDO!, HPO_FCHA_DSDE_INCIAL!, HPO_FCHA_EXPDCIONION!, HPO_FCHA_HSTA_INCIAL!, HPO_DIAS_VGNCIA_INCIAL!, HPO_FCHA_DSDE_ACTUAL!, HPO_FCHA_HSTA_ACTUAL!, HPO_NUM_CRTFCO!, HPO_VLOR_ASGRDO_FLTNTE!, HPO_VLOR_ASGRDO_TTAL!, HPO_FCHA_MDFCCION!, HPO_TPO_PRDCCION!, HPO_USRIO!, HPO_NMRO_RSGOS!, HPO_TPO_PLZO!, HPO_NMRO_RSGOS_VGNTES!, HPO_PRCNTJE_IVA!, HPO_VLOR_IVA!, HPO_PRCNTJE_CMSION!, HPO_VLOR_CMSION!, HPO_NMRO_APLCCION!, HPO_GSTOS_EXPDCION!, HPO_VLOR_PRMA_TTAL!, HPO_VLOR_PRMA_ANUAL!, HPO_VLOR_PRMA_NTA!, HPO_CMBIO!, HPO_NMRO_PLZA_BAS!, HPO_PRS_NMRO_IDNTFCCION!, HPO_PRS_TPO_IDNTFCCION!, HPO_TSA_PRMDIO_ANUAL!, HPO_TSA_PRMDIO_FNAL!, HPO_PRCNTJE_DSCNTO, HPO_PRCNTJE_RCRGO, HPO_PRTCPCION_AGNTE, HPO_PRTCPCION_CMPNIA, HPO_CLSE_CRTFCDO!, HPO_CLVE_AGNTE!, HPO_CDGO_CIASGRO!, HPO_CDGO_MNDA!, HPO_CDGO_TPOPLZA!, HPO_SUC_CDGO!, HPO_SUC_CIA_CDGO!, HPO_VLOR_ASGRBLE!, HPO_PLZA_BSCA!, HPO_TPO_RSGO!, HPO_SSTMA_PLZA!, HPO_SPZ_PRDO!, HPO_CDGO_ZNARSLTDO!, HPO_CDGO_CRRSPNDNCIA!, HPO_FRMA_PGO!, HPO_PLZO_DIAS_PGO, HPO_LMTE_INDMNZCION!, HPO_EMBRGO, HPO_FCHAS_PGO, HPO_FCTRA_MNSUAL, HPO_DIV_CDGO, HPO_SUC_TRCRO, HPO_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, HPO_PAGO_ANTICIPADO, HPO_FRMA_GIRO
- HSTRCO_DETALLE_CASOS: SECUENCIA_HSTRCO!, SECUENCIA!, SECUENCIA_COBRADOR!, PERIODO_DISTRIBUCION, COBRADOR!, NUMERO_SINIESTRO!, RAMO!, GESTION!, TIPO_CARTERA!, ESTADO_CASO!, FECHA_ASIGNACION!, VALOR_DEUDA_INICIAL!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION, USUARIO_HISTORICO, FECHA_HISTORICO, OPERACION
- HSTRCO_LMTES_IND: HLI_SECUENCIA!, HLI_NMRO_ITEM!, HLI_FCHA_MRA!, HLI_NMRO_PLZA!, HLI_CLSE_PLZA!, HLI_RAM_CDGO!, HLI_LMTE_INDMNZCION!, HLI_USRIO!, HLI_FCHA_MDFCCION!, HLI_FCHA_RTRO, HLI_FCHA_INGRSO, HLI_FCHA_AMNTO, HLI_CNTDAD_PGOS, HLI_ULTMA_FCHA_HSTA, HLI_OBSRVCNES, HLI_CNTDAD_AUMNTO, HLI_FCHA_HSTRCO, HLI_USUARIO, HLI_OPERACION
- INCONSISTENCIAS_DEUDAS: SECUENCIA!, SOLICITUD!, FECHA_MORA!, OBSERVACIONES, USUARIO!, FECHA_CREACION!
- LQDCNES_BK: LQD_SECUENCIA!, LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER, LQD_FCHA_MDFCCION
- LQDCNES_DTLLE_BK: LQT_SECUENCIA!, LQT_NMRO_SLCTUD!, LQT_TPO_LQDCION!, LQT_PRDO!, LQT_SERIE!, LQT_FCHA_DSDE, LQT_FCHA_HSTA, LQT_NMRO_DIAS, LQT_ESTDO_LQDCION, LQT_USER, LQT_FCHA_MDFCCION, LQT_FCHA_MRA, LQT_NMRO_SNSTRO, LQT_RAM_CDGO
- LQDCNES_DTLLE_IMG: LQT_NMRO_SLCTUD!, LQT_TPO_LQDCION!, LQT_PRDO!, LQT_SERIE!, LQT_FCHA_DSDE, LQT_FCHA_HSTA, LQT_NMRO_DIAS, LQT_ESTDO_LQDCION, LQT_USER, LQT_FCHA_MDFCCION, LQT_FCHA_MRA, LQT_NMRO_SNSTRO, LQT_RAM_CDGO, LQT_USER_ACTLZCION, LQT_FCHA_ACTLZCION, LQT_OPRCION
- MIG_AVSOS_SNSTROS: SECUENCIA!, SNA_NMRO_SNSTRO!, SNA_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_DDAS_PLZAS: SECUENCIA!, DDP_NMRO_PLZA!, DDP_CLSE_PLZA!, DDP_RAM_CDGO!, DDP_SERIE!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_LMTES_IND_RSGOS: SECUENCIA!, LIR_NMRO_ITEM!, LIR_FCHA_MRA!, LIR_NMRO_PLZA!, LIR_CLSE_PLZA!, LIR_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_LQDCNES: SECUENCIA!, LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_NMRO_SNSTRO, LQD_RAM_CDGO, COD_RIGHTNOW, FCREA!, FMOD
- MIG_LQDCNES_DTLLE: SECUENCIA!, LQT_NMRO_SLCTUD!, LQT_TPO_LQDCION!, LQT_PRDO!, LQT_SERIE!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_MOVIMIENTOS_CRM: ID_MOV!, ID_MIG!, NOMBRE_TABLA!, OPERACION!, COD_RIGHTNOW, ESTADO!, FECHA_TRANSMISION, FECHA!, FECHA_INSERT!
- MIG_PLZAS: SECUENCIA!, POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_VLRES_DDAS: SECUENCIA!, VLD_NMRO_SLCTUD!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_VLRES_LQDCION: SECUENCIA!, VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, COD_RIGHTNOW, FCREA!, FMOD
- NVDDES_DTCRDTO: NVD_NMRO_SLCTUD!, NVD_FCHA_MRA!, NVD_TPO_IDNTFCCION!, NVD_NMRO_IDNTFCCION!, NVD_NMRO_PLZA!, NVD_CLSE_PLZA!, NVD_CDGO_RMO!, NVD_TPO_NVDAD!, NVD_USRIO!, NVD_FCHA_ACTLZCION!, NVD_ESTDO_RPRTE!, NVD_OBSRVCION
- RSGOS_CON_SNSTROS: RCS_NMRO_SLCTUD!, RCS_NMRO_PLZA!, RCS_CLSE_PLZA!, RCS_RAM_CDGO!, RCS_CDGO_AMPRO!, RCS_USRIO!, RCS_FCHA_MDFCCION!
- RSGOS_RCBOS_AMPRO_AUX_POL_IND: RRA_TIP_MOVIMIENTO!, RRA_TIP_EJECUCION!, RRA_CDGO_AMPRO!, RRA_NMRO_CRTFCDO!, RRA_NMRO_ITEM!, RRA_NMRO_PLZA!, RRA_CLSE_PLZA!, RRA_RAM_CDGO!, RRA_NMRO_IDNTFCCION!, RRA_TPO_IDNTFCCION!, RRA_VLOR_ASGRDO_TTAL!, RRA_VLOR_ASGRDO_FLTNTE!, RRA_VLOR_PRMA_NTA!, RRA_VLOR_PRMA_ANUAL!, RRA_FCHA_DSDE_ACTUAL!, RRA_FCHA_HSTA_ACTUAL!, RRA_DIAS_VGNCIA_ACTUAL!, RRA_TPO_TSA!, RRA_TSA_AMPRO!, RRA_PRCNTJE_DDCBLE!, RRA_TPO_DDCBLE!, RRA_MNMO_DDCBLE!, RRA_PRCNTJE_INDCE!, RRA_VLOR_BSE_INDCE!, RRA_USRIO!, RRA_FCHA_MDFCCION!, RRA_PRCNTJE_DSCNTO, RRA_PRCNTJE_RCRGO
- RSGOS_RCBOS_AUX_POL_IND: RIR_TIP_MOVIMIENTO!, RIR_TIP_EJECUCION!, RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR_AUX_POL_IND: RAV_TIP_MOVIMIENTO!, RAV_TIP_EJECUCION!, RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NITS_AUX_POL_IND: RRN_TIP_MOVIMIENTO!, RRN_TIP_EJECUCION!, RRN_NMRO_IDNTFCCION!, RRN_TPO_IDNTFCCION!, RRN_NMRO_ITEM!, RRN_NMRO_CRTFCDO!, RRN_NMRO_PLZA!, RRN_CLSE_PLZA!, RRN_RAM_CDGO!, RRN_TPO_NIT!, RRN_USRIO!, RRN_FCHA_MDFCCION!
- RSGOS_RCBOS_NVDAD_AUX_POL_IND: REN_TIP_MOVIMIENTO!, REN_TIP_EJECUCION!, REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_RCBOS_NVLOR_AUX_POL_IND: RNV_TIP_MOVIMIENTO!, RNV_TIP_EJECUCION!, RNV_FCHA_NVDAD!, RNV_CDGO_AMPRO!, RNV_NMRO_ITEM!, RNV_NMRO_CRTFCDO!, RNV_NMRO_PLZA!, RNV_CLSE_PLZA!, RNV_RAM_CDGO!, RNV_CNCPTO_VLOR!, RNV_VLOR!, RNV_USRIO!, RNV_FCHA_MDFCCION!
- RSGOS_RCBO_VLOR: RHV_NMRO_CRTFCDO!, RHV_NMRO_ITEM!, RHV_CNCPTO_VLOR!, RHV_RAM_CDGO!, RHV_CDGO_AMPRO!, RHV_NMRO_PLZA!, RHV_CLSE_PLZA!, RHV_VLOR!, RHV_FCHA_MDFCCION!, RHV_USRIO!
- RSGOS_RCBO_VLOR_AUX_POL_IND: RHV_TIP_MOVIMIENTO!, RHV_TIP_EJECUCION!, RHV_NMRO_CRTFCDO!, RHV_NMRO_ITEM!, RHV_CNCPTO_VLOR!, RHV_RAM_CDGO!, RHV_CDGO_AMPRO!, RHV_NMRO_PLZA!, RHV_CLSE_PLZA!, RHV_VLOR!, RHV_FCHA_MDFCCION!, RHV_USRIO!
- RSMEN_NVDDES_CRTFCDO: RNC_NMRO_PLZA!, RNC_CLSE_PLZA!, RNC_RAM_CDGO!, RNC_CDGO_AMPRO!, RNC_TPO_NVDAD!, RNC_NMRO_CRTFCDO!, RNC_VLOR_PRMA!, RNC_VLOR_ASGRDO!, RNC_NMERO_NVDDES!, RNC_USRIO!, RNC_FCH_MDFCCION!
- VLRES_DDAS_IMG: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!, VLD_USRIO_BOR!, VLD_FCHA_BORRADO!, VLD_OPRCION!
- VLRES_LQDCION_BK: VLQ_SECUENCIA!, VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_LQDCION_IMG: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION, USUARIO, FECHA_BORRADO, OPERACION
- AMNTOS_SNSTROS_BK: AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, OPERACION
- CASOS_CBRNZA_BK: CSC_CDGO_CBRDOR!, CSC_NMRO_SLCTUD!, CSC_FCHA_MRA!, CSC_FCHA_ASGNCION!, CSC_FCHA_APRTRA!, CSC_ESTDO_CBRANZA!, CSC_TPO_CBRNZA!, CSC_USRIO!, CSC_FCHA_MDFCCION!, USRIO_HSTRICO, FCHA_HSTRICO
- CAUSALES_CLASIFICACION_CASO: SECUENCIA!, NUMERO_SINIESTRO!, RAMO!, SOLICITUD!, FECHA_MORA!, SECUENCIA_CAUSAL!, ESTADO!, FECHA_ASIGNACION_CAUSAL!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- CBRDRES: CBR_CDGO!, CBR_ALIAS!, CBR_ESTDO!, CBR_RNGO_DSDE, CBR_RNGO_HSTA, CBR_CDGO_GUION!, CBR_CDGO_SSION!, CBR_CDGO_USRIO!, CBR_USRIO!, CBR_FCHA_MDFCCION!, CBR_GRUPO, CBR_CIA_CDGO!, CBR_SUC_CDGO!, CBR_TPO_CBRDOR, CBR_TPO_EXTRNO!, CBR_NMRO_IDNTFCCION, CBR_TPO_IDNTFCCION, CBR_TPO_AXLIAR, CBR_TPO_AMPRO, CBR_CMSNA, CBR_FCHA_ESTDO!, CBR_TPO_CNTRTO!, CBR_TPO_CRTRA, CBR_CORREO, CBR_CDGO_EMPLDO
- CDGOS_RCDO_RTGRO: CRR_ORGEN_RCDO!, CRR_CDGO_RCDO!, CRR_RTGRO_SN!, CRR_USRIO, CRR_FCHA_CRCION
- COLAS_MRCCINES: CLM_SCNCIA!, CLM_NMRO_SLCTUD!, CLM_FCHA_MRA!, CLM_CDGO_CBRDOR!, CLM_TPO_LLMDA, CLM_USRIO!, CLM_FCHA_MDFCCION!
- DDCCNES_AUTMTCAS: DAU_NMRO_SLCTUD!, DAU_FCHA_MRA!, DAU_FCHA_DDCCION!, DAU_CDGO_AMPRO!, DAU_RAM_CDGO!, DAU_CNCPTO_VLOR!, DAU_VLOR!, DAU_DSCRPCION, DAU_USRIO!, DAU_FCHA_MDFCCION!, DAU_FCHA_DSDE, DAU_FCHA_HSTA
- DDCCNES_AUTMTCAS_IMG: DAU_SECUENCIA!, DAU_NMRO_SLCTUD!, DAU_FCHA_MRA!, DAU_FCHA_DDCCION!, DAU_CDGO_AMPRO!, DAU_RAM_CDGO!, DAU_CNCPTO_VLOR!, DAU_VLOR!, DAU_DSCRPCION, DAU_USRIO!, DAU_FCHA_MDFCCION!, DAU_FCHA_DSDE, DAU_FCHA_HSTA, DAU_USRIO_HSTRCO, DAU_FCHA_HSTRCO, DAU_OPRCION
- DETALLE_PROCESOS_BATCH: DPB_CODIGO!, DPB_EJECUCION!, DPB_PRS_PROCESO, DPB_TIPO_OBJETO!, DPB_OBJETO!, DPB_OPERACION!, DPB_FEC_INI, DPB_FEC_FIN, DPB_ESTADO, DPB_USUARIO_CREA, DPB_FECHA_CREA, DPB_USUARIO_MOD, DPB_FECHA_MOD
- DTLLE_MVNTOS_RSRVA: DMR_COD_DLLERES!, DMR_COD_RSRVA, DMR_FECHA_CIERRE, DMR_VAL_CONT_RSRVA, DMR_VAL_CONT_LBRCION, DMR_USU_CREA, DMR_FEC_CREA, DMR_USU_MOD, DMR_FEC_MOD, DMR_VAL_CONT_PAGO, DMR_TPO_OPER
- ERRORES_PROCESO_BATCH: ERP_CODIGO!, ERP_DPB_COD_PROCESO, ERP_DPB_EJECUCION, ERP_CODIGO_ERROR, ERP_ERROR, ERP_USUARIO_CREA, ERP_FECHA_CREA, ERP_USUARIO_MOD, ERP_FECHA_MOD
- ESTDOS_DDAS_VGNTES: EDV_SCNCIA!, EDV_NMRO_SLCTUD!, EDV_FCHA_MRA!, EDV_ESTDO!, EDV_USRIO!, EDV_FCHA_MDFCCION!
- HSTRCO_VLRES_SNSTROS: HVS_CNCPTO_VLOR!, HVS_NMRO_SNSTRO!, HVS_CDGO_AMPRO!, HVS_RAM_CDGO!, HVS_LQDCION!, HVS_VLOR_AVSDO!, HVS_VLOR_CNSTTDO!, HVS_FCHA_RPRTE!, HVS_ESTDO!, HVS_USRIO!, HVS_FCHA_MDFCCION!, HVS_PRDOS!, HVS_USRIO_HSTRCO!, HVS_FCHA_HSTRCO, HVS_OPRCION
- INTRFAZ_CNTBLE: INC_CMPNIA!, INC_AGNCIA!, INC_ASNTO!, INC_FCHA_CNTBLE!, INC_CNTA_CNTBLE!, INC_DCMNTO!, INC_RMO!, INC_BNFCRIO!, INC_CMPRBNTE!, INC_CNSCTVO!, INC_INFLCION!, INC_BNCOS!, INC_AGRPCION!, INC_DBTO!, INC_CRDTO!, INC_ORGEN!, INC_NIT_BNFCRIO, INC_ACTVDAD_BNFCRIO, INC_PRDCTOR, INC_FCHA_MVMNTO, INC_FCHA_MDFCCION, INC_NMRO_CPON, INC_TPO_BNFCRIO
- MIG_AMNTOS_SNSTROS: SECUENCIA!, AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_CNCPTO!, AMN_FCHA_ACTLZCION!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_AMPROS_SNSTROS: SECUENCIA!, AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_DDCCNES_AUTMTCAS: SECUENCIA!, DAU_NMRO_SLCTUD!, DAU_FCHA_MRA!, DAU_FCHA_DDCCION!, DAU_CDGO_AMPRO!, DAU_RAM_CDGO!, DAU_CNCPTO_VLOR!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_VLRES_SNSTROS: SECUENCIA!, VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, COD_RIGHTNOW, FCREA!, FMOD
- MVNTOS_RSRVA: MRE_CDGO_RSRVA!, MRE_NMRO_SNSTRO, MRE_NMRO_ITEM, MRE_RAM_CDGO, MRE_NMRO_PLZA, MRE_FCHA_MRA, MRE_MSES_RSRVA, MRE_VLOR_CNON, MRE_VLOR_ADMON, MRE_VLOR_RSRVA, MRE_SBRPSO_RSRVA, MRE_VLOR_LBRDO, MRE_ESTDO_SNSTRO, MRE_ESTDO_RSRVA, MRE_OBSRVCNES, MRE_USRIO_CREA, MRE_FCHA_CREA, MRE_USRIO_MDFCCION, MRE_FCHA_MDFCCION, MRE_MSES_LBRDOS
- NMRCION_PLZAS_IND: NPI_ULTMO_PLZA_ASGNDO!, NPI_USRIO!, NPI_FCHA_MDFCCION!
- NMRCION_SNSTROS: NMS_ULTMO_SNSTRO_ASGNDO!, NMS_RAM_CDGO!, NMS_USRIO!, NMS_FCHA_MDFCCION!
- PARAMETROS_PROCESO_BATCH: PRP_CODIGO!, PRP_DPB_COD_PROCESO, PRP_DPB_EJECUCION, PRP_NOMBRE_PARAM, PRP_VALOR, PRP_USUARIO_CREA, PRP_FECHA_CREA, PRP_USUARIO_MOD, PRP_FECHA_MOD
- PLZAS_CBRDRES: POC_CDGO_CBRDOR!, POC_CDGO_CLSE!, POC_RAM_CDGO!, POC_PRDO!, POC_NMRO_PLZA_HSTA!, POC_NMRO_PLZA_DSDE!, POC_VLOR!, POC_USRIO!, POC_FCHA_MDFCCION!
- PRMTROS_DLGCION: PRD_ROL!, PRD_VLOR_DSDE!, PRD_VLOR_HSTA!, PRD_USRIO_CREACION!, PRD_FCHA_CREACION!, PRD_USRIO_MDFCCION, PRD_FCHA_MDFCCION
- PROCESOS_BATCH_SAI: PRS_CODIGO!, PRS_NOMBRE!, PRS_DESCRIPCION, PRS_ESTADO!, PRS_PROC_ANTECESOR, PRS_FECHA_EJEC, PRS_USUARIO_CREA, PRS_FECHA_CREA, PRS_USUARIO_MOD, PRS_FECHA_MOD
- RECAUDO_FIJO_N: PERIODO_FOTO!, SCRSAL_POL!, SCRSAL!, MES_ASGNCION!, SLCTUD!, FCHA_MRA!, NOMBRE_INQ, CANON!, NRO_CANON!, COD_ABO!, ABGDO, VR_DDA, VR_RECAUDO, VR_SLDO, FECHA_DEV, ESTADO, NUM_SIN, ESTADO_PRO, ESTADO_UBI, FECHA_UBI!
- ROLES_USRIOS: RUS_CDGO_ROL!, RUS_CDGO_USRIO!, RUS_USRIO, RUS_FCHA_ACTLZCION
- VLRES_DDAS_TMP: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- V_ABRESTDCUENTASTT: ID, EST_DSCRPCION, EST_SLCTUD, EST_FCHA_MRA, EST_FCHA_MVTO, EST_FECHA_DESDE, EST_FECHA_HASTA, EST_PRDO, EST_CNCPTO_VLOR, EST_CRTRIO_CNSLTA, EST_VLOR_DDA, EST_VLOR_CIA, EST_VLOR_AFNZDO, EST_ESTADO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_CBRDOR, RCC_TPO_LQDCION
- PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)
- PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)
- PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_POLIZA_SIMON IN NUMBER) RETURN VARCHAR2
- PKG_OPERACION.PRC_NOVEDADES(SOLICITUD IN NUMBER, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN/OUT DATE, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, VALOR_ANT IN NUMBER, CERTIFICADO IN NUMBER, VALOR IN NUMBER, NOVEDAD IN VARCHAR2, ENTRO IN/OUT NUMBER, MODULO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, CESION IN VARCHAR2, COBRAR IN VARCHAR2, PERIODO IN VARCHAR2, TIPO_TASA_P IN VARCHAR2, TASA_P IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2)
- PKG_OPERACION.PRC_VALIDA_MANUAL(AUTOMATICO IN VARCHAR2, TIPO_NOVEDAD IN VARCHAR2, NMRO_SLCTUD IN NUMBER, NMRO_POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, AMPARO IN VARCHAR2, FECHA_NOVEDAD IN DATE, CERTIFICADO IN/OUT NUMBER, CONCEPTO IN VARCHAR2, VALOR IN NUMBER, COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO_AMPARO IN VARCHAR2, RESULTADO OUT NUMBER, MENSAJE IN/OUT VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, MENSAJE_INF IN/OUT VARCHAR2, TTAL_ASGRADO IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2, P_DESTINO_INMUEBLE IN VARCHAR2, P_DVSION_POLITICA IN NUMBER, P_SINPRIMA IN VARCHAR2, P_IVA IN VARCHAR2, P_TA_EXCEPCIONES IN VARRAY)
- PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO(P_CMPNIA IN NUMBER, P_SCCION IN NUMBER, P_RMO IN NUMBER, P_TPO_IDTF_TMDOR IN VARCHAR2, P_IDTFCCION_TMDOR IN NUMBER, P_MNRO_SLCTUD IN NUMBER, P_MNRO_PLZA_SMON OUT NUMBER, P_FCHA_INCIO_VGNCIA OUT DATE, P_FCHA_FNAL_VGNCIA OUT DATE, P_ESTDO_PLZA_SMON OUT VARCHAR2, P_ESTDO_CRNCIA OUT VARCHAR2, P_ESTDO_VGNTE OUT VARCHAR2, P_MNSJE OUT VARCHAR2)
- PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2) RETURN VARCHAR2
- PKG_SINIESTROS.FUN_FCHA_PAGO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(P_SOLICITUD IN NUMBER) RETURN DATE
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(P_SOLICITUD IN NUMBER) RETURN VARCHAR2
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(P_SOLICITUD IN NUMBER) RETURN VARCHAR2
- PK_TERCEROS.CLIENTE_RESTRINGIDO(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)
- PK_TERCEROS.F_NOMBRES(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2
- ACT_CONSEC(MENSAJE OUT VARCHAR2) RETURN NUMBER
- BUSCAR_CERTIFICADO(POLIZA IN NUMBER, CLASE_POLIZA IN NUMBER, RAMO IN NUMBER, CERTIFICADO IN/OUT NUMBER)
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FECHA_RETIRO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FUN_FCHA_INGRSO(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FUN_PERMISO_USUARIO(P_USUARIO IN VARCHAR2, N_ARCHIVO IN VARCHAR2) RETURN VARCHAR2
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- FU_RESTA_MES30(FECHAFF IN DATE, FECHAII IN DATE, MENSAJE OUT VARCHAR2) RETURN NUMBER
- F_ESBISIESTO(FECHA IN DATE) RETURN VARCHAR2
- F_NMRCION_SNSTROS(RAMO IN VARCHAR2) RETURN NUMBER
- F_VALORES_ASEGURADOS(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_AMPARO IN VARCHAR2, P_RAMO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_ASEG OUT VARCHAR2) RETURN NUMBER
- IBUSCA_ARRENDATARIO(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN)
- IBUSCA_POLIZA(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)
- INSERTAR_AUDITORIA(TABLA IN VARCHAR2, LLAVE1 IN VARCHAR2, LLAVE2 IN VARCHAR2, LLAVE3 IN VARCHAR2, LLAVE4 IN VARCHAR2, LLAVE5 IN VARCHAR2, LLAVE6 IN VARCHAR2, LLAVE7 IN VARCHAR2, LLAVE8 IN VARCHAR2, LLAVE9 IN VARCHAR2, LLAVE10 IN VARCHAR2, CAMPO IN VARCHAR2, VALOR_ANT IN VARCHAR2, VALOR IN VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, FECHA IN DATE, RAZON IN VARCHAR2, MENSAJE OUT VARCHAR2)
- INSERTA_CONCEPTO_LIQUIDACION(NMRO_SLCTUD IN NUMBER, PRDO IN VARCHAR2, SNSTRO IN NUMBER, DSDE IN DATE, HSTA IN DATE, TPO_LQDCION IN/OUT VARCHAR2, USUARIO IN VARCHAR2, DIAS IN NUMBER, FCHA_MRA IN DATE, RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, CNCPTO_VLOR IN VARCHAR2, VLOR IN NUMBER, VLOR_ORGNAL IN NUMBER, ORGEN IN VARCHAR2, FCHA_PGO IN DATE, MENSAJE OUT VARCHAR2)

## Lo que ya hace la base de datos (triggers y rutinas existentes)

Estos objetos se ejecutan solos o cuando los invocas. No repitas su trabajo ni escribas lo que ellos escriben; traduce a códigos de resultado los errores que lanzan.

### Triggers que se disparan con las escrituras del paquete

- AMNTOS_SNSTROS (DELETE, INSERT) -> `AUD_AMNTOS_SNSTROS` (BEFORE DELETE, UPDATE): escribe AMNTOS_SNSTROS_BK; registra USER (no la persona)
- AMNTOS_SNSTROS (DELETE, INSERT) -> `TRG_AMNTOS_SNSTROS_CRM` (BEFORE INSERT, UPDATE, DELETE): escribe MIG_AMNTOS_SNSTROS, MIG_MOVIMIENTOS_CRM
- LQDCNES (DELETE, INSERT, UPDATE) -> `TRG_LQDCNES_CRM` (BEFORE UPDATE, INSERT, DELETE): escribe MIG_LQDCNES, MIG_MOVIMIENTOS_CRM
- LQDCNES (DELETE, INSERT, UPDATE) -> `TR_LQD_FCHA` (BEFORE UPDATE, INSERT, DELETE): escribe LQDCNES_BK; lanza -20501 'La fecha de pago no se encuentra vigente '; -20502 'Error en estado de la fecha '; -20503 'Error insertando auditoria en lqdcnes_bk '; registra USER (no la persona)
- LQDCNES_DTLLE (DELETE, INSERT, UPDATE) -> `AUD_BRRDO` (BEFORE DELETE): lanza -20500 'Error en trigger AUD_BRRDO, la liquidacion esta te'
- LQDCNES_DTLLE (DELETE, INSERT, UPDATE) -> `TRG_LQDCNES_DTLLE_CRM` (BEFORE UPDATE, INSERT, DELETE): escribe MIG_LQDCNES_DTLLE, MIG_MOVIMIENTOS_CRM
- LQDCNES_DTLLE (DELETE, INSERT, UPDATE) -> `TRG_LQDCNES_DTLLE_SNSTROS_RN` (AFTER UPDATE): escribe MIG_MOVIMIENTOS_CRM
- LQDCNES_DTLLE (DELETE, INSERT, UPDATE) -> `TRG_VALIDA_FECHA` (BEFORE UPDATE, INSERT): lanza -20500 'Error en trigger TRG_VALIDA_FECHA, en la consulta '; -20501 'Error en trigger TRG_VALIDA_FECHA, en la consulta '; -20502 'Error en trigger TRG_VALIDA_FECHA, en la consulta '
- LQDCNES_DTLLE (DELETE, INSERT, UPDATE) -> `TR_AUD_ACTLZCION` (BEFORE UPDATE, INSERT, DELETE): escribe ADTRIAS, LQDCNES_DTLLE_BK, LQDCNES_DTLLE_IMG; lanza -20500 'Error en trigger TR_AUD_ACTLZCION, La fecha hasta '; -20501 'Error en trigger TR_AUD_ACTLZCION..'; -20501 'Error en trigger TR_AUD_ACTLZCION..'; registra USER (no la persona)
- VLRES_LQDCION (DELETE, INSERT, UPDATE) -> `TRG_VLRES_LQDCION_CRM` (BEFORE UPDATE, INSERT, DELETE): escribe MIG_MOVIMIENTOS_CRM, MIG_VLRES_LQDCION
- VLRES_LQDCION (DELETE, INSERT, UPDATE) -> `TRI_ACT_DDAS` (AFTER UPDATE, INSERT): escribe DDAS_PLZAS, VLRES_DDAS; lanza -20501 'Error en trigger TRI_ACT_DDA.No encontro registro '; -20506 'Error consultando el tipo del concepto... '; -20502 'Error en trigger TRI_ACT_DDA.Insertando la deuda d'
- VLRES_LQDCION (DELETE, INSERT, UPDATE) -> `TRI_ACT_LIQUI` (BEFORE UPDATE, INSERT, DELETE): escribe VLRES_LQDCION_BK, VLRES_LQDCION_IMG; lanza -20501 'El concepto para la liquidacion no es valido.'; -20020 'Error en el trigger TRI_ACT_LIQUI '; -20020 'Error en el trigger TRI_ACT_LIQUI '; registra USER (no la persona)
- VLRES_LQDCION (DELETE, INSERT, UPDATE) -> `TRI_DDCNES_ATMTCAS` (AFTER UPDATE): escribe ADTRIAS; lanza -20020 'Error en la consulta de la liquidaci�n. TRI_DDCNES'; -20021 'Error en el trigger TRI_DDCNES_ATMTCAS '; registra USER (no la persona)
- VLRES_SNSTROS (DELETE, UPDATE) -> `TRG_HSTRCO_VLRES` (AFTER UPDATE, DELETE): escribe HSTRCO_VLRES_SNSTROS; lanza -20500 'Error en trigger TRG_HSTRCO_VLRES. insertando los '; registra USER (no la persona)
- VLRES_SNSTROS (DELETE, UPDATE) -> `TRG_VLRES_SNSTROS_CRM` (BEFORE INSERT, UPDATE, DELETE): escribe MIG_MOVIMIENTOS_CRM, MIG_VLRES_SNSTROS
- VLRES_SNSTROS (DELETE, UPDATE) -> `TR_VLDAR_VLRES` (BEFORE INSERT, UPDATE): lanza -20500 'Error en trigger TR_VLDAR_VLRES. El valor avisado '; -20500 'Error en trigger TR_VLDAR_VLRES. El valor constitu'

### Rutinas externas que confirman o deshacen la transacción

- `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA`: ROLLBACK sin bandera (primera en PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA L194)
- `PKG_OPERACION.PRC_NOVEDADES`: COMMIT, ROLLBACK sin bandera (primera en PKG_OPERACION.PRC_NOVEDADES L11773)

## Catálogo aprobado (orden de ejecución)

### RN-NEW-01 (adaptada, estado, F13)
- Descripción: Guarda el valor avisado previo y los acumulados previos del concepto antes de editar DRV_VLOR_AVSDO; esos valores se usan luego para restaurar (ANT_VLOR_AVSDO) y para recalcular acumulados (SVE_*).
- Regla: El valor avisado previo, el constituido previo del concepto y los acumulados previos (SVE_*) no se guardan en variables de pantalla: la API los lee de la base de datos antes de actualizar y los usa para restaurar y recalcular acumulados.
- Mensaje: -
- Tablas: -
- Origen: PRE-TEXT-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7371-L7375)
- Nota del clasificador: Estado de pantalla (:AMS.SVE_*, ANT_VLOR_AVSDO) que pasa a ser un valor calculado por el paquete.

### RN-093 (directa, validacion_campo, F13)
- Descripción: Al validar el valor avisado se consulta el tipo del concepto (S/R/D) en VLRES_PRDCTO para el ramo del aviso; si no existe solo se muestra el error con FALSE y el trigger continúa.
- Regla: SELECT VPR_TPO_VLOR INTO :VPR_TPO_VLOR FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :SNA_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR; EXCEPTION WHEN NO_DATA_FOUND
- Mensaje: Error consultando el tipo del concepto.
- Tablas: VLRES_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Consulta del tipo de concepto (S/R/D) en VLRES_PRDCTO; base de las reglas por tipo. Si no existe, la forma solo mostraba error con FALSE y seguía; en la API se deja el tipo en nulo y no se aplican las reglas por tipo (confirmar en Gate 1).

### RN-NEW-15 (directa, calculo, F13)
- Descripción: El valor asegurado vigente (DRV_ASGRDO) de un concepto digitado se toma de RSGOS_VGNTES_AVLOR por amparo, ítem, póliza, clase, ramo y concepto; si no hay fila vale 0. La unidad se invoca desde triggers de VSN fuera de F13.
- Regla: SELECT RVL_VLOR INTO :VSN.DRV_ASGRDO FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND RVL_NMRO_ITEM = :SNA.SNA_NMRO_ITEM AND RVL_NMRO_PLZA = :DVA_NMRO_PLZA AND RVL_CLSE_PLZA = :SNA.SNA_CLSE_PLZA AND RVL_RAM_CDGO = :SNA.SNA_RAM_CDGO AND RVL_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR; EXCEPTION WHEN NO_DATA_FOUND THEN :VSN.DRV_ASGRDO := 0
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR
- Origen: BUSCAR_ASEGURADO (fmt:L13770-L13788)
- Nota del clasificador: Valor asegurado vigente (DRV_ASGRDO) desde RSGOS_VGNTES_AVLOR; 0 si no hay fila. Se necesita para R-G1-005.

### RN-NEW-02 (adaptada, precondicion, F13)
- Descripción: La lógica de cambio de seguro y de acumulados solo se ejecuta si no es carga automática (GENERA = 'N') y el valor avisado total (mensual x períodos) difiere del avisado previo del amparo (SVE_VSN_VLOR_AVSDO). Con GENERA = 'S' se omiten estas validaciones.
- Regla: La lógica de cambio de seguro y de acumulados se ejecuta solo si no es carga automática (parámetro p_genera = 'N') y el valor avisado total (mensual x períodos) difiere del avisado previo del amparo. Con p_genera = 'S' se omite.
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: GLOBAL.GENERA pasa a parámetro de entrada.

### RN-099 (directa, validacion_campo, F13)
- Descripción: Una recuperación (R) no puede ingresarse con valor avisado en cero. La misma validación existe en VERIFICAR_SIN_ANTERIOR (fuera del alcance de esta llamada).
- Regla: :VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0
- Mensaje: No puede ingresar la recuperación en cero
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Una recuperación (R) no puede tener avisado en cero.

### RN-094 (adaptada, validacion_campo, F13)
- Descripción: Un concepto de siniestro (S) en un registro consultado no se puede modificar: se restaura el valor anterior y se aborta (raise TRUE). El cambio debe hacerse por aumento de valor asegurado.
- Regla: Si el concepto es de siniestro (tipo S), el registro ya existe (SYSTEM.RECORD_STATUS='QUERY' pasa a ser 'el concepto ya está persistido') y el valor avisado nuevo difiere del anterior (no nulo), se rechaza la operación y se conserva el valor anterior. Mensaje: 'El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado'.
- Mensaje: El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Nace del estado de pantalla (RECORD_STATUS) y de ANT_VLOR_AVSDO; en la API el valor anterior se lee de la base de datos.

### RN-205 (directa, precondicion, F13)
- Descripción: El valor avisado no puede ser cero para solicitar el aumento al seguro (raise TRUE).
- Regla: IF :VSN.DRV_VLOR_AVSDO = 0
- Mensaje: El Valor Avisado no puede ser cero.
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: El valor avisado no puede ser cero para solicitar el aumento.

### RN-098 (directa, validacion_campo, F13)
- Descripción: En la rama de avisado >= asegurado, si el avisado supera el constituido y el concepto es de siniestro (S) sin concepto de recuperación mensual base (VPR_VLOR_BSE), se rechaza (raise TRUE). Incluye la descripción del concepto (:DSP_DSCRPCION).
- Regla: :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'
- Mensaje: No Existe el Concepto de Recuperacion Mensual para <:DSP_DSCRPCION>
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Rechazo si avisado > constituido, concepto S sin concepto base de recuperación (VPR_VLOR_BSE). Nota H-13: la columna se escribe VPR_VLOR_BSE y VPR_VLOR_BASE; verificar contra el esquema. El documento (3.3.2) agrega que solo aplica con SNA_DSCRPCION_ESTDO nulo, condición que el código de la regla no muestra: decisión pendiente.

### RN-097 (adaptada, validacion_campo, F13)
- Descripción: Si el valor avisado es mayor o igual al asegurado solo se informa (tipo I, sin abortar).
- Regla: Si el valor avisado es mayor o igual al asegurado se agrega la advertencia informativa 'El valor que esta ingresando es mayor al valor asegurado.' y la operación continúa.
- Mensaje: El valor que esta ingresando es mayor al valor asegurado.
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Mensaje tipo I, no bloquea.

### RN-NEW-03 (directa, calculo, F13)
- Descripción: Recalcula el valor avisado total del concepto y los acumulados de avisado del amparo, el siniestro y la deuda restando el valor previo (SVE) y sumando el nuevo.
- Regla: :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS; AMS_VLOR_AVSDO, SNA_VLOR_AVSDO, DVA.SUM_SNA_VLOR_AVSDO := NVL(acum,0) - NVL(:AMS.SVE_VSN_VLOR_AVSDO,0) + NVL(:VSN.VSN_VLOR_AVSDO,0)
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Recalcula el avisado total y los acumulados de amparo, siniestro y deuda (resta el previo y suma el nuevo).

### RN-NEW-04 (directa, calculo, F13)
- Descripción: Si el aviso es con aumento entre meses (SNA_DSCRPCION_ESTDO = 'A') también se recalculan los acumulados de constituido (AMS, SNA, DVA). El documento solo muestra el comentario del cálculo; el detalle exacto no está transcrito.
- Regla: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN recalcula AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO, SUM_SNA_VLOR_CNSTTDO
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Con aviso con aumento ('A') recalcula también acumulados de constituido. Confianza media: el detalle exacto del cálculo no está transcrito; confirmar con la persona.

### RN-NEW-05 (adaptada, calculo, F13)
- Descripción: Si el registro está CHANGED y cambió el valor avisado, la fecha desde del primer mes se toma de la fecha de inicio vigente del riesgo (RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL); si no existe vigente se informa error con FALSE. Si queda anterior a la mora, se usa la mora. La fecha hasta es DSDE1 + VSN_PRDOS meses - 1 día.
- Regla: Si el registro cambió y el valor avisado difiere del previo, la fecha desde del primer mes es RVI_FCHA_DSDE_ACTUAL del riesgo vigente (si queda anterior a la mora, se usa la mora) y la fecha hasta es desde + períodos meses - 1 día. Si no hay riesgo vigente se agrega la advertencia 'NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO' y la operación continúa.
- Mensaje: NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO
- Tablas: RSGOS_VGNTES
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: RECORD_STATUS='CHANGED' pasa a 'el valor avisado cambió'; el error con FALSE pasa a advertencia.

### RN-206 (directa, calculo, F13)
- Descripción: La fecha de la novedad de aumento es la fecha de mora a las 12:01:06. Así se permite un aumento en el mismo mes que uno hecho en Operación; Indemnizaciones lo corregirá.
- Regla: FECHA := TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 12:01:06'; FECHA_AUMENTO := TO_DATE(FECHA,'DD/MM/YYYY H24:MI:SS')
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Fecha de la novedad de aumento = fecha de mora a las 12:01:06.

### RN-NEW-09 (directa, estado, F13)
- Descripción: El código de novedad de aumento de valor asegurado es fijo '04' (GLOBAL.NOVEDAD_AUMENTO, asignado en WHEN-NEW-FORM-INSTANCE). Coincide con REN_TPO_NVDAD = '04' en TRAER_ULTIMO_AUMENTO.
- Regla: :GLOBAL.NOVEDAD_AUMENTO := '04'
- Mensaje: -
- Tablas: -
- Origen: WHEN-NEW-FORM-INSTANCE (fmt:L913)
- Nota del clasificador: Código de novedad de aumento fijo '04'; debe ser parámetro configurable.

### RN-NEW-07 (directa, integracion, F13)
- Descripción: Antes de proponer el aumento se consulta el período con PKG_SINIESTROS.FUN_CONSULTA_PERIODO; cualquier excepción aborta con el mensaje de error (raise TRUE).
- Regla: V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); EXCEPTION WHEN OTHERS
- Mensaje: Error en la consulta del periodo..||SQLERRM
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Consulta del período con PKG_SINIESTROS.FUN_CONSULTA_PERIODO; cualquier excepción rechaza con 'Error en la consulta del periodo..'||SQLERRM.

### RN-095 (adaptada, integracion, F13)
- Descripción: Si el valor avisado es menor que el valor asegurado vigente y GLOBAL.ADICIONALES = 'N', se muestra la alerta MSG_PRECAUCION y se invoca PR_CAMBIO_SEGURO (cambio de valor asegurado en Operación). Por decisión de la compañía se actualiza siempre: la respuesta del usuario a la alerta se sobrescribe con ALERT_BUTTON1 y la pregunta original está comentada. Con ADICIONALES <> 'N' no se hace nada (sin ELSE).
- Regla: Si el valor avisado es menor que el valor asegurado vigente y p_adicionales = 'N', se agrega al resultado el aviso 'Actualizará el valor asegurado a un menor valor del que estaba.' y se ejecuta siempre el cambio de seguro (decisión de la compañía: no se pregunta al usuario). Con p_adicionales <> 'N' no se hace nada.
- Mensaje: Actualizará el valor asegurado a un menor valor del que estaba.
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: La alerta se convierte en aviso; la respuesta del usuario ya estaba forzada a ALERT_BUTTON1. GLOBAL.ADICIONALES pasa a parámetro.

### RN-NEW-08 (directa, integracion, F13)
- Descripción: Valida el aumento en Operación con PKG_OPERACION.PRC_VALIDA_MANUAL (28 parámetros posicionales: 'N', novedad, solicitud, póliza, clase, ramo, amparo, fecha de aumento, certificado OUT, concepto, valor avisado, compañía, sucursal, tipo de amparo, rechazo OUT, mensaje OUT, módulo, usuario, mensaje2 OUT, 0, 'N', destino de la solicitud (FUN_DESTINO_SOLICITUD), división de dirección (FUN_DIVISION_DIRECCION), 'S', NULL, NULL). El significado de los literales no es visible en el .fmt. La novedad es GLOBAL.NOVEDAD_AUMENTO = '04'.
- Regla: PKG_OPERACION.PRC_VALIDA_MANUAL('N', :GLOBAL.NOVEDAD_AUMENTO, :DVA_NMRO_SLCTUD, :DVA_NMRO_PLZA, :DVA_CLSE_PLZA, :DVA_RAM_CDGO, :AMS.AMS_CDGO_AMPRO, FECHA_AUMENTO, CERTIFICADO, :VSN_CNCPTO_VLOR, :DRV_VLOR_AVSDO, :PARAMETER.P_CODIGO_COMPAÑIA, :PARAMETER.P_CODIGO_SUCURSAL, :AMS.TPO_AMPRO, RECHAZO, MENSAJE, :PARAMETER.P_CODIGO_MODULO, :PARAMETER.P_CODIGO_USUARIO, V_MENSAJE, 0, 'N', ..., 'S', NULL, NULL)
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Llamada a PKG_OPERACION.PRC_VALIDA_MANUAL con 28 parámetros posicionales (literales 'N','S',0 de significado no visible, H-... obs. B-11). Sucursal, compañía, módulo y usuario deben ser parámetros configurables.

### RN-207 (directa, validacion_campo, F13)
- Descripción: Si PRC_VALIDA_MANUAL devuelve un código de rechazo, este debe existir en RCHZOS_NVDDES para el ramo del aviso; si no existe se aborta (raise TRUE).
- Regla: IF RECHAZO IS NOT NULL THEN SELECT RCN_TPO_CDGO, RCN_DSCRPCION INTO TIPO, DESCRIPCION FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :SNA_RAM_CDGO; EXCEPTION WHEN NO_DATA_FOUND
- Mensaje: El código arrojado como error no existe. Consulte al administrador del sistema.
- Tablas: RCHZOS_NVDDES
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: El código de rechazo devuelto debe existir en RCHZOS_NVDDES para el ramo; si no, se rechaza.

### RN-208-A (adaptada, validacion_campo, F13)
- Descripción: Un rechazo de tipo 'E' impide el aumento: se muestra el error con FALSE (no aborta el trigger) y se marca MENSAJE := 'ERROR'; PR_CAMBIO_SEGURO termina sin llamar a PRC_NOVEDADES. Como MENSAJE queda no nulo, DRV_VLOR_AVSDO no iguala constituido y asegurado.
- Regla: Si el rechazo es de tipo 'E' se agrega al resultado el error 'No se puede realizar el aumento al seguro. '||descripción, se marca el cambio de seguro como fallido (MENSAJE='ERROR') y no se llama a PRC_NOVEDADES. No se aborta la transacción completa (la forma usaba FALSE).
- Mensaje: No se puede realizar el aumento al seguro. ||DESCRIPCION
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: DA-05: el rechazo tipo 'E' se devuelve al llamador como error del cambio de seguro, por lo que no se iguala constituido y asegurado (R-G1-006). MOSTRAR_MENSAJE con FALSE pasa a error en el resultado sin abortar toda la transacción.

### RN-096 (directa, calculo, F13)
- Descripción: Si PR_CAMBIO_SEGURO no devuelve mensaje, se iguala el valor constituido y el asegurado al valor avisado y se recalcula VSN_VLOR_CNSTTDO (x períodos) y los acumulados de constituido de AMS, SNA y DVA. Si devuelve mensaje, no se iguala nada.
- Regla: IF MENSAJE IS NULL THEN :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :VSN_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :DRV_ASGRDO := :DRV_VLOR_AVSDO; :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS; AMS/SNA/SUM_SNA_VLOR_CNSTTDO := NVL(acum,0) - NVL(SVE_VSN_VLOR_CNSTTDO,0) + NVL(VSN_VLOR_CNSTTDO,0)
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: DA-05: la igualación ocurre solo si el cambio de seguro termina sin error (R-G1-027 corregida). En la forma se igualaba siempre porque MENSAJE1 nunca se asignaba.

### RN-NEW-11 (adaptada, integracion, F13)
- Descripción: CORRECCIÓN: en la forma el parámetro OUT MENSAJE1 de PR_CAMBIO_SEGURO nunca se asignaba, así que el llamador (DRV_VLOR_AVSDO) recibía siempre NULL e igualaba constituido y asegurado al avisado incluso cuando el cambio de seguro había sido rechazado con tipo 'E'. En este paquete el cambio de seguro devuelve su resultado al llamador.
- Regla: El cambio de seguro devuelve su resultado: éxito, o error con mensaje (rechazo tipo 'E' de PRC_VALIDA_MANUAL, R-G1-021, u otro mensaje de error). Si termina con error, no se igualan el valor constituido y el asegurado al avisado (R-G1-006) y la operación devuelve ese error. Solo si termina sin error se iguala, como hace la forma en el caso feliz.
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO | WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L11818-L11948)
- Nota del clasificador: DA-05: corrección decidida por el aprobador. El resultado del cambio de seguro condiciona la igualación de constituido y asegurado; la forma igualaba siempre.

### RN-209 (directa, integracion, F13)
- Descripción: Con rechazo no bloqueante (tipo distinto de 'E') o sin rechazo, se registra la novedad con PKG_OPERACION.PRC_NOVEDADES: para aviso con aumento (SNA_DSCRPCION_ESTDO = 'A') se envía el valor asegurado (DRV_ASGRDO); en otro caso el valor constituido (DRV_VLOR_CNSTTDO). En ambos casos el valor avisado es DRV_VLOR_AVSDO; los literales 'NO','SI','N' y V_PERIODO se pasan posicionales (significado no visible).
- Regla: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PRC_NOVEDADES(... :DRV_ASGRDO, CERTIFICADO, :DRV_VLOR_AVSDO, :GLOBAL.NOVEDAD_AUMENTO, ENTRO, ..., MENSAJE, ..., 'NO','SI',V_PERIODO,NULL,NULL,'N') ELSE PRC_NOVEDADES(... :DRV_VLOR_CNSTTDO ...)
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Registro de la novedad con PRC_NOVEDADES: con aviso 'A' envía el asegurado, en otro caso el constituido. Literales 'NO','SI','N' de significado no visible.

### RN-208-B (directa, auditoria, F13)
- Descripción: En la rama de rechazo no bloqueante, si PRC_NOVEDADES deja ENTRO = 0 se registra auditoría 'Pasa el límite permitido' en RSGOS_VGNTES_NVDDES con el valor constituido y el avisado (campo RIVN_VLOR_DFRNCIA). Después se asignan ENTRO := 1 y RECHAZO := NULL (asignaciones sin efecto posterior).
- Regla: IF ENTRO = 0 THEN insertar_auditoria('RSGOS_VGNTES_NVDDES', TO_CHAR(SYSDATE), :AMS.AMS_CDGO_AMPRO, :DVA_RAM_CDGO, TO_CHAR(:DVA_NMRO_SLCTUD), TO_CHAR(:DVA_NMRO_PLZA), :GLOBAL.NOVEDAD_AUMENTO, NULL,NULL,NULL,NULL, 'RIVN_VLOR_DFRNCIA', TO_CHAR(:DRV_VLOR_CNSTTDO), TO_CHAR(:DRV_VLOR_AVSDO), :PARAMETER.P_CODIGO_MODULO, :PARAMETER.P_CODIGO_USUARIO, SYSDATE, 'Pasa el límite permitido', MENSAJE)
- Mensaje: -
- Tablas: RSGOS_VGNTES_NVDDES
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Auditoría 'Pasa el límite permitido' en RSGOS_VGNTES_NVDDES cuando ENTRO = 0. Usuario y módulo deben ser parámetros.

### RN-NEW-10 (directa, validacion_campo, F13)
- Descripción: En la rama de rechazo no bloqueante, MENSAJE se asigna a NULL antes de PRC_NOVEDADES y su resultado no se evalúa después: un error devuelto por PRC_NOVEDADES no se muestra ni detiene el proceso en esa rama (a diferencia de la rama sin rechazo, RN-210).
- Regla: ELSE (TIPO <> 'E'): MENSAJE := NULL; PRC_NOVEDADES(... MENSAJE ...); sin IF MENSAJE IS NOT NULL posterior
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Hallazgo de comportamiento: en la rama con rechazo no bloqueante el resultado de PRC_NOVEDADES no se evalúa y un error no se muestra. Se registra tal como está; la persona decide si replica o corrige.

### RN-210-A (adaptada, integracion, F13)
- Descripción: Sin rechazo, PRC_NOVEDADES se ejecuta en un bloque cuyo WHEN OTHERS solo muestra el error con FALSE (no detiene el flujo). Luego, si MENSAJE no es nulo se muestra el error y se aborta (raise TRUE).
- Regla: Sin rechazo, si PRC_NOVEDADES lanza una excepción se agrega MENSAJE||SQLERRM como error en el resultado y se continúa; luego, si MENSAJE no es nulo, se rechaza la operación con ese mensaje.
- Mensaje: MENSAJE devuelto por PRC_NOVEDADES (o MENSAJE||SQLERRM)
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: WHEN OTHERS con FALSE pasa a error no abortante; MENSAJE no nulo con TRUE pasa a rechazo.

### RN-210-B (directa, integracion, F13)
- Descripción: Sin rechazo y sin error de PRC_NOVEDADES, si el aviso es con aumento (SNA_DSCRPCION_ESTDO = 'A') se corrigen las liquidaciones con PR_CORREGIR_LIQ_AUMENTOS (solicitud, ramo, póliza, clase, amparo, concepto, nuevo valor avisado, fecha de mora, usuario); un MENSAJE no nulo aborta (raise TRUE).
- Regla: IF MENSAJE IS NULL AND :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CORREGIR_LIQ_AUMENTOS(:DVA_NMRO_SLCTUD,:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_VLOR_AVSDO,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE)
- Mensaje: MENSAJE devuelto por PR_CORREGIR_LIQ_AUMENTOS
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Con aviso 'A' y sin mensaje, se corrigen las liquidaciones con PR_CORREGIR_LIQ_AUMENTOS; un mensaje no nulo rechaza.

### RN-NEW-12 (directa, integracion, F13)
- Descripción: Corrección de liquidaciones: la fecha de pago se obtiene con PKG_SINIESTROS.FUN_FCHA_PAGO (póliza, clase y ramo del aviso, PRDO OUT); una excepción o una fecha nula abortan (raise TRUE).
- Regla: FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); EXCEPTION WHEN OTHERS; IF FCHA_PGO IS NULL
- Mensaje: Error en la  consulta de la fecha de pago.||sqlerrm / No encontro fecha de pago.||sqlerrm
- Tablas: -
- Origen: PR_CORREGIR_LIQ_AUMENTOS (fmt:L13793-L13914)
- Nota del clasificador: Fecha de pago con PKG_SINIESTROS.FUN_FCHA_PAGO; excepción o fecha nula rechaza la operación.

### RN-NEW-13 (directa, estado, F13)
- Descripción: La corrección solo aplica a canon: el cursor toma el detalle de liquidaciones de la solicitud con fecha hasta >= fecha desde recibida, amparo '01', concepto '01' y origen distinto de 'A' (las liquidaciones adicionales ya generadas no se corrigen de nuevo). Comentario del código: 'mientras lo trabajamos genérico'.
- Regla: FROM LQDCNES_DTLLE, VLRES_LQDCION WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_HSTA >= P_FCHA_DSDE AND VLQ_* = LQT_* AND VLQ_CDGO_AMPRO = '01' AND VLQ_CNCPTO_VLOR = '01' AND VLQ_ORGEN <> 'A'
- Mensaje: -
- Tablas: LQDCNES_DTLLE, VLRES_LQDCION
- Origen: PR_CORREGIR_LIQ_AUMENTOS (fmt:L13793-L13914)
- Nota del clasificador: La corrección solo aplica a amparo '01' y concepto '01' con origen distinto de 'A'. Los códigos '01' deben ser parámetros configurables; el código dice 'mientras lo trabajamos genérico'.

### RN-213 (adaptada, validacion_campo, F13)
- Descripción: Al corregir liquidaciones, la fecha desde de la liquidación no puede ser menor que la fecha de mora (raise TRUE).
- Regla: Si la fecha desde de la liquidación es menor que la fecha de mora se rechaza la operación. Mensaje sugerido: 'La fecha desde de la liquidación es menor a la fecha mora.' (se elimina la indicación de dar Enter en la pantalla).
- Mensaje: La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
- Tablas: -
- Origen: PR_CORREGIR_LIQ_AUMENTOS (fmt:L13793-L13914)
- Nota del clasificador: El mensaje original hace referencia a una acción de pantalla.

### RN-214-A (directa, calculo, F13)
- Descripción: Por cada liquidación afectada, el nuevo valor diario es NUEVO_VALOR/30 y la diferencia con el valor original anterior (VLQ_VLOR_ORGNAL) se liquida solo si es distinta de cero. Los días se calculan con FU_RESTA_MES30 (base mes de 30) entre fecha hasta y fecha desde de la liquidación.
- Regla: VALOR_NUEVO := NUEVO_VALOR/30; VALOR_ANTER := P_LQDCNES_DTLLE.VLQ_VLOR_ORGNAL; VLOR := VALOR_NUEVO - VALOR_ANTER; IF VLOR <> 0 THEN DIAS := FU_RESTA_MES30(FCHA_HSTA, P_LQDCNES_DTLLE.LQT_FCHA_DSDE, MENSAJE)
- Mensaje: -
- Tablas: VLRES_LQDCION
- Origen: PR_CORREGIR_LIQ_AUMENTOS (fmt:L13793-L13914)
- Nota del clasificador: Nuevo valor diario = nuevo valor/30; la diferencia con VLQ_VLOR_ORGNAL se liquida si es distinta de cero; días con FU_RESTA_MES30.

### RN-214-B (directa, persistencia, F13)
- Descripción: Inserta una liquidación adicional (origen 'A') por la diferencia diaria con INSERTA_CONCEPTO_LIQUIDACION (solicitud, período, siniestro, desde, hasta, tipo de liquidación de la liquidación original, usuario, días, mora, ramo, amparo, concepto, VLOR, 0, 'A', fecha de pago). Si devuelve MENSAJE no nulo sale de la unidad (RETURN); cualquier excepción asigna 'Error cambiando la liquidacion actual.' y sale. Si SQL%NOTFOUND asigna el mensaje de no inserción (SQL%NOTFOUND refleja la última sentencia SQL dentro del procedimiento externo, no un resultado confiable).
- Regla: INSERTA_CONCEPTO_LIQUIDACION(SOLICITUD,PRDO,LQT_NMRO_SNSTRO,LQT_FCHA_DSDE,LQT_FCHA_HSTA,LQT_TPO_LQDCION,USUARIO,DIAS,LQT_FCHA_MRA,RAM_CDGO,VLQ_CDGO_AMPRO,VLQ_CNCPTO_VLOR,VLOR,0,'A',FCHA_PGO,MENSAJE); IF SQL%NOTFOUND THEN MENSAJE := 'No se pudo Insertar el Valor Adicional en la Liquidacion '
- Mensaje: No se pudo Insertar el Valor Adicional en la Liquidacion  / Error cambiando la liquidacion actual.
- Tablas: VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES
- Origen: PR_CORREGIR_LIQ_AUMENTOS (fmt:L13793-L13914)
- Nota del clasificador: Inserta liquidación adicional (origen 'A') con INSERTA_CONCEPTO_LIQUIDACION. Confianza media: SQL%NOTFOUND no es confiable tras el procedimiento externo; se recomienda basarse solo en MENSAJE. Mensajes: 'Error cambiando la liquidacion actual.'.

### RN-214-C (directa, persistencia, F13)
- Descripción: Tras insertar la liquidación adicional, suma la diferencia al valor original de la liquidación anterior (mismo período, serie, ramo, amparo y concepto). Si no actualiza ninguna fila asigna el mensaje de error; el bucle termina cuando MENSAJE no es nulo.
- Regla: UPDATE VLRES_LQDCION SET VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR WHERE VLQ_NMRO_SLCTUD = P.VLQ_NMRO_SLCTUD AND VLQ_TPO_LQDCION = P.VLQ_TPO_LQDCION AND VLQ_PRDO = P.VLQ_PRDO AND VLQ_SERIE = P.VLQ_SERIE AND VLQ_RAM_CDGO = P.VLQ_RAM_CDGO AND VLQ_CDGO_AMPRO = P.VLQ_CDGO_AMPRO AND VLQ_CNCPTO_VLOR = P.VLQ_CNCPTO_VLOR; IF SQL%NOTFOUND THEN MENSAJE := 'No se pudo Actualizar el Valor Original en la Liquidacion Anterior'
- Mensaje: No se pudo Actualizar el Valor Original en la Liquidacion Anterior
- Tablas: VLRES_LQDCION
- Origen: PR_CORREGIR_LIQ_AUMENTOS (fmt:L13793-L13914)
- Nota del clasificador: Suma la diferencia a VLQ_VLOR_ORGNAL de la liquidación anterior; sin fila actualizada, error y fin del bucle.

### RN-211 (directa, persistencia, F13)
- Descripción: Antes de guardar, por cada aumento de cuota del concepto '01' de la solicitud, siniestro y mora, debe existir el aumento '02' del mismo día en AMNTOS_SNSTROS; si no existe (NO_DATA_FOUND) se inserta con valores 0. Si hay dos aumentos '02' el mismo día ocurre TOO_MANY_ROWS, que lo toma el WHEN OTHERS externo y aborta el bucle. El INSERT es posicional: (siniestro, ramo, amparo, fecha de aumento, '02', 0, 0, solicitud, mora, usuario, fecha de aumento, NULL).
- Regla: SELECT AMN_VLOR INTO VALOR FROM AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD AND AMN_FCHA_MRA = :DVA_FCHA_MRA AND AMN_CNCPTO = '02' AND TRUNC(AMN_FCHA_AMNTO) = FECHA; EXCEPTION WHEN NO_DATA_FOUND THEN INSERT INTO AMNTOS_SNSTROS VALUES(:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,FECHA,'02',0,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,NULL)
- Mensaje: Error creando registro de cuota ||SQLERRM
- Tablas: AMNTOS_SNSTROS
- Origen: VALIDAR_CUOTA (fmt:L13973-L14014)
- Nota del clasificador: Garantiza el aumento '02' para cada '01' del mismo día. Conceptos '01'/'02' deben ser parámetros configurables. Hallazgo: con dos '02' el mismo día hay TOO_MANY_ROWS que aborta. INSERT posicional sin lista de columnas.

### RN-NEW-06 (adaptada, validacion_campo, F13)
- Descripción: Modificar el valor avisado (DRV_VLOR_AVSDO) de un concepto ya registrado no está permitido. En la forma, cuando se edita el avisado de un registro guardado (RECORD_STATUS = 'CHANGED' y ANT_VLOR_AVSDO distinto), el trigger recalcula las fechas y muestra el mensaje de depuración 'cambio la fecha hasta' con tipo E y raise TRUE (H-02), que levanta FORM_TRIGGER_FAILURE: el usuario no puede salir del campo y el cambio no se guarda. Para los conceptos de siniestro (S) el cambio ya se rechaza antes (R-G1-002) y los ítems no son editables (R-G4-031).
- Regla: Si el concepto ya está registrado y el valor avisado recibido difiere del guardado, se rechaza la operación con el mensaje 'El valor avisado de un concepto ya registrado no se puede modificar' (texto propuesto; la forma mostraba el mensaje de depuración). No se ejecuta la asignación posterior de DRV_VLOR1. Los cambios de valor se hacen por aumento (R-G1-002).
- Mensaje: El valor avisado de un concepto ya registrado no se puede modificar
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: DA-16 (H-02): el aprobador no conoce la regla; se adopta el comportamiento efectivo de hoy. Evidencia: en HSTRCO_VLRES_SNSTROS las modificaciones de conceptos de recuperación bajan de 205 (2021) a 39, 22, 12 y 4 (2022 a 2025), y las de los conceptos '01' y '02' vienen del flujo de aumentos. Confirmar con negocio.

### RN-NEW-14 (adaptada, estado, F13)
- Descripción: KEY-COMMIT invoca VALIDAR_CUOTA solo si VALIDAR_DVA devuelve 'N', antes de FU_ACTUALIZA_DEUDA. VALIDA_CNCPTO_SIN ya no se invoca (H-06: era inoperante).
- Regla: Antes de actualizar la deuda se ejecuta la validación de cuota (VALIDAR_CUOTA) solo si la validación de la deuda (VALIDAR_DVA) devuelve 'N'. En la API se ejecuta antes de cualquier persistencia (H-22). No existe la validación de concepto de siniestro (VALIDA_CNCPTO_SIN): se replica lo que hace hoy la forma.
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (fmt:L359-L362)
- Nota del clasificador: Orquestación de KEY-COMMIT; el orden se ajusta por H-22 (validar antes de insertar). DA-06: sin VALIDA_CNCPTO_SIN.

### RN-NEW-17 (directa, persistencia, F13,F14)
- Descripción: Commit implícito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): al guardar un concepto modificado, el bloque actualiza sus columnas de valor. En F13 se afectan VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO (recalculados por DRV_VLOR_AVSDO). En PRE-UPDATE, con aviso con aumento ('A'), ambos se fuerzan a DRV_VLOR_AVSDO x VSN_PRDOS; si el concepto es recuperación (R), VSN_VLOR_CNSTTDO := VSN_VLOR_AVSDO / VSN_PRDOS.
- Regla: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO WHERE <clave: VSN_NMRO_SNSTRO, VSN_RAM_CDGO, VSN_CDGO_AMPRO, VSN_CNCPTO_VLOR>; PRE-UPDATE: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; IF :VPR_TPO_VLOR = 'R' THEN :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO / :VSN_PRDOS
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: Commit implicito del bloque VSN (fmt:L6376-L6385)
- Nota del clasificador: Efecto principal del bloque VSN: UPDATE de VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO; con aviso 'A' ambos = avisado x períodos y con recuperación (R) constituido = avisado/períodos. Confianza media (reglas del PRE-UPDATE).

### RN-NEW-18 (directa, integracion, F14)
- Descripción: Al actualizar un concepto cuyo valor avisado cambió respecto al previo del amparo, y el concepto es '01' o '02', se genera la liquidación: PR_CAMBIA_LIQUIDACION si el aviso es con aumento (SNA_DSCRPCION_ESTDO = 'A') y PR_ENVIA_LIQUIDACION en otro caso. Cualquier excepción se informa con tipo E y raise TRUE.
- Regla: :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') -> IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CAMBIA_LIQUIDACION ELSE PR_ENVIA_LIQUIDACION; EXCEPTION WHEN OTHERS
- Mensaje: ERROR EN PR_ENVIA_LIQUIDACION
- Tablas: -
- Origen: POST-UPDATE (VSN) (fmt:L6394-L6409)
- Nota del clasificador: Al actualizar un concepto '01' o '02' con avisado distinto del previo, genera liquidación (PR_CAMBIA_LIQUIDACION si 'A', PR_ENVIA_LIQUIDACION en otro caso). Conceptos '01'/'02' deben ser parámetros configurables.

### RN-NEW-19 (directa, integracion, F14)
- Descripción: Al insertar un concepto '01' o '02' se genera la liquidación con PR_ENVIA_LIQUIDACION (en el alta no se evalúa SNA_DSCRPCION_ESTDO).
- Regla: IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN PR_ENVIA_LIQUIDACION
- Mensaje: -
- Tablas: -
- Origen: POST-INSERT (VSN) (fmt:L6603-L6605)
- Nota del clasificador: Al insertar un concepto '01' o '02' genera la liquidación con PR_ENVIA_LIQUIDACION. Conceptos configurables.

### RN-215 (directa, calculo, F14)
- Descripción: El tipo de liquidación es fijo '04' en PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION.
- Regla: TPO_LQDCION := '04'
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Tipo de liquidación fijo '04'; debe ser parámetro configurable.

### RN-NEW-20 (adaptada, calculo, F14)
- Descripción: Solo para solicitudes retiradas y fraccionadas (marca 'RE OJO DAP'): si no hay período 2 (DSDE2 nula), la mora no es día '01' y RETIRO = 'S', el período 2 empieza en la mora y termina un día antes de la fecha de retiro del seguro (FECHA_RETIRO_SEG con ramo, solicitud, póliza, clase y '01'); un error aborta con el mensaje (raise TRUE).
- Regla: Para solicitudes retiradas (p_retiro = 'S') y fraccionadas, si no hay período 2, la mora no es día '01': desde2 := mora y hasta2 := FECHA_RETIRO_SEG(solicitud, póliza, clase, ramo, '01') - 1. Un error rechaza con 'Error al consultar la fecha de retiro del riesgo '||SQLERRM.
- Mensaje: Error al consultar la fecha de retiro del riesgo ||SQLERRM
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: GLOBAL.RETIRO pasa a parámetro; el amparo '01' debe ser parámetro configurable.

### RN-NEW-21 (directa, estado, F14)
- Descripción: Cada período se liquida solo si tiene fecha desde y valor mayor que cero: período 1 con DRV_FCHA_DSDE1 no nula y DRV_VLOR1 > 0; período 2 con DRV_FCHA_DSDE2 no nula y DRV_VLOR2 > 0.
- Regla: IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 ... IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Cada período se liquida solo con fecha desde no nula y valor > 0.

### RN-216-A (directa, calculo, F14)
- Descripción: Si ambos períodos tienen el mismo valor se unifican en un solo período: DRV_VLOR1 := VLOR1 + VLOR2, DRV_VLOR2 := 0, DRV_DIAS1 := DIAS1 + DIAS2. En PR_CAMBIA_LIQUIDACION la unificación es más simple (DSDE2/HSTA2 pasan a NULL y HSTA1 := HSTA2) y, como antes se fuerza DRV_VLOR1 := AVSDO x PRDOS y DRV_VLOR2 := 0, solo se cumple si el avisado es 0.
- Regla: IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN :VSN.DRV_VLOR1 := :VSN.DRV_VLOR1 + :VSN.DRV_VLOR2; :VSN.DRV_VLOR2 := 0; :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 + :VSN.DRV_DIAS2
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Unificación de períodos con igual valor. En PR_CAMBIA_LIQUIDACION solo se cumple con avisado 0 (diferencia entre unidades, conservar tal como está).

### RN-216-B (adaptada, calculo, F14)
- Descripción: Tras unificar períodos (PR_ENVIA_LIQUIDACION), y solo si GLOBAL.VLDO = 'N', se reubican las fechas: si la mora es día '01' DSDE1 := DSDE2; en otro caso, si DSDE1 difiere de DSDE2: si HSTA2 < DSDE1 entonces DSDE1 := DSDE2, si no HSTA1 := HSTA2. Luego DSDE2 y HSTA2 quedan NULL.
- Regla: Tras unificar períodos, si el parámetro p_vldo = 'N' se reubican las fechas: mora día '01' -> desde1 := desde2; si desde1 difiere de desde2: si hasta2 < desde1 entonces desde1 := desde2, si no hasta1 := hasta2; luego desde2 y hasta2 quedan nulos.
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: GLOBAL.VLDO pasa a parámetro de entrada.

### RN-217 (directa, calculo, F14)
- Descripción: Siniestros fraccionados (pruebas de pagos anticipados, GGM 04/02/2013): si DRV_DIAS1 = 30 y DRV_DIAS2 = 0 pero el rango real supera 30 días y la mora es día '01', se resta un día a DRV_FCHA_HSTA1.
- Regla: IF :VSN.DRV_DIAS1 = 30 AND :VSN.DRV_DIAS2 = 0 AND :VSN.DRV_FCHA_HSTA1 - :VSN.DRV_FCHA_DSDE1 > 30 THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA1 - 1
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Siniestros fraccionados (GGM 04/02/2013): resta un día a hasta1 en el caso indicado.

### RN-218-A (directa, calculo, F14)
- Descripción: Rama VLOR1 = VLOR2 (período único, VLOR1 > 0 y DSDE1 no nula): el valor base a liquidar es el menor entre DRV_VLOR1 y DRV_VLOR_AVSDO. En PR_CAMBIA_LIQUIDACION (donde DRV_VLOR1 := AVSDO x PRDOS), la misma regla se aplica con VLOR1 y VLOR_AVSDO.
- Regla: IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO ELSE MENOR_VLOR := :VSN.DRV_VLOR1
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Período único: valor base = menor entre VLOR1 y avisado.

### RN-218-B (directa, calculo, F14)
- Descripción: Rama VLOR1 <> VLOR2 (fraccionados, Mantis 1982, GGM 11/11/2011): para el período 1, si VLOR1 >= AVSDO y ambos períodos son distintos de cero se toma VLOR1, y si alguno es cero se toma el avisado; si VLOR1 < AVSDO se toma VLOR1. Para el período 2, si VLOR2 >= AVSDO con ambos períodos no nulos se toma el mayor de los dos; con alguno en cero el avisado; si VLOR2 < AVSDO se toma VLOR2. Misma regla en PR_CAMBIA_LIQUIDACION, aunque ahí el período 2 con ambos distintos de cero toma VLOR1 (no el mayor).
- Regla: IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN MENOR_VLOR := :VSN.DRV_VLOR1 ELSE MENOR_VLOR := :VSN.DRV_VLOR_AVSDO; período 2: IF :VSN.DRV_VLOR1 < :VSN.DRV_VLOR2 THEN MENOR_VLOR := :VSN.DRV_VLOR2 ELSE MENOR_VLOR := :VSN.DRV_VLOR1
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Valores distintos por período (Mantis 1982). Confianza media: PR_CAMBIA_LIQUIDACION difiere de PR_ENVIA_LIQUIDACION en el período 2 (toma VLOR1, no el mayor). Decisión pendiente de la persona.

### RN-219-A (directa, calculo, F14)
- Descripción: Tarifa mensual (TAP_TPO_TSA = 'M'): el valor diario es MENOR_VLOR / 30 y la fecha hasta no puede exceder la fecha de desocupación (DVA_FCHA_DSCPCION). En PR_CAMBIA_LIQUIDACION, al recortar HSTA se recalculan los días con FU_RESTA_MES30; en los demás casos los días quedan en VSN_PRDOS x 30.
- Regla: IF :TAP_TPO_TSA = 'M' THEN MENOR_VLOR := MENOR_VLOR/30; IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Tarifa mensual: valor/30 y hasta limitada a la fecha de desocupación.

### RN-219-B (directa, calculo, F14)
- Descripción: Tarifa única (TAP_TPO_TSA = 'U'): DRV_FCHA_HSTA1 := DRV_FCHA_DSDE1 y el valor es el menor entre VLOR1 y avisado, sin dividir entre 30. En PR_ENVIA_LIQUIDACION esta rama no asigna DESDE (queda NULL al llamar a INSERTA_CONCEPTO_LIQUIDACION). En el período 2, la rama 'U' usa DRV_VLOR1 y DRV_FCHA_DSDE1/HSTA1 del período 1 en lugar de los del período 2. Si TAP_TPO_TSA no es 'M' ni 'U' no se calcula días ni desde.
- Regla: ELSIF :TAP_TPO_TSA = 'U' THEN IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO ELSE MENOR_VLOR := :VSN.DRV_VLOR1; :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Tarifa única 'U'. Hallazgos de comportamiento: no asigna DESDE en PR_ENVIA_LIQUIDACION y el período 2 usa datos del período 1; se registran tal como están (confianza media). Decisión pendiente de la persona.

### RN-220-A (adaptada, calculo, F14)
- Descripción: Días de liquidación con base de mes de 30 (FU_RESTA_MES30 hasta/desde). Si VSN_PRDOS = 2 se usa DSDE1 como desde. Un MENSAJE devuelto por FU_RESTA_MES30 se muestra con E y FALSE, y se ejecuta CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK) y PRESENTACION sin abortar el trigger.
- Regla: Días = FU_RESTA_MES30(hasta, desde) con base de 30. Si FU_RESTA_MES30 devuelve MENSAJE se rechaza la operación con ese mensaje y se deshace la transacción (reemplaza CLEAR_FORM/FULL_ROLLBACK/PRESENTACION).
- Mensaje: MENSAJE devuelto por FU_RESTA_MES30
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: CLEAR_FORM sin abortar el trigger (Obs. B-2) pasa a excepción de negocio con rollback.

### RN-220-B (adaptada, calculo, F14)
- Descripción: Si no hubo cambio de fecha de mora (CAMBIO_FECHA = 'N') y la solicitud es retirada (RETIRO = 'S') los días se calculan desde DSDE1 con el mismo manejo de error de FU_RESTA_MES30 (clear form y rollback).
- Regla: Si no hubo cambio de fecha de mora (p_cambio_fecha = 'N') y la solicitud está retirada (p_retiro = 'S'), los días se calculan desde desde1; un MENSAJE de FU_RESTA_MES30 rechaza la operación con rollback.
- Mensaje: MENSAJE devuelto por FU_RESTA_MES30
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: GLOBAL.CAMBIO_FECHA y GLOBAL.RETIRO pasan a parámetros; CLEAR_FORM pasa a rollback.

### RN-220-C (adaptada, calculo, F14)
- Descripción: Si no hubo cambio de fecha de mora y no es retiro, el desde se adelanta un mes cuando HSTA1 es anterior a DSDE1 + 1 mes y el aviso no es con aumento ('A'); en otro caso desde = DSDE1. En esta ruta el MENSAJE de FU_RESTA_MES30 no se evalúa. Con CAMBIO_FECHA distinto de 'N', los días se calculan desde DSDE1 sin evaluar MENSAJE.
- Regla: Si no hubo cambio de fecha de mora y no es retiro, desde se adelanta un mes cuando hasta1 < desde1 + 1 mes y el aviso no es con aumento ('A'); en otro caso desde = desde1. Con p_cambio_fecha <> 'N' los días se calculan desde desde1. En estas rutas el MENSAJE de FU_RESTA_MES30 no se evalúa (comportamiento actual).
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: GLOBAL.CAMBIO_FECHA y GLOBAL.RETIRO pasan a parámetros.

### RN-224 (directa, calculo, F14)
- Descripción: Año bisiesto (Mantis 42975, GGM 26/02/2015 y 26/02/2016), solo en PR_ENVIA_LIQUIDACION. Período 1: si HSTA1 cae en febrero bisiesto y la mora es día 29 se suma un día a DRV_FCHA_HSTA1; si es día 30 se suma un día a DRV_DIAS1. Período 2: si HSTA2 cae en febrero bisiesto y la mora es día 29 se resta un día a DRV_DIAS2.
- Regla: IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S' THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') IN ('29') THEN :DRV_FCHA_HSTA1 := :DRV_FCHA_HSTA1 + 1 ELSIF TO_CHAR(:DVA_FCHA_MRA,'DD') = '30' THEN :DRV_DIAS1 := :DRV_DIAS1 + 1; período 2: ... = '29' THEN :DRV_DIAS2 := :DRV_DIAS2 - 1
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Ajustes por año bisiesto (Mantis 42975), solo PR_ENVIA_LIQUIDACION, con F_ESBISIESTO.

### RN-222 (adaptada, validacion_campo, F14)
- Descripción: En PR_ENVIA_LIQUIDACION no se liquida si el valor a liquidar (MENOR_VLOR, sin deducible) es menor o igual a cero y se rechaza con el mensaje. En PR_CAMBIA_LIQUIDACION no existe ese rechazo: si el valor es <= 0 simplemente no se genera liquidación ni mensaje.
- Regla: El valor a liquidar es MENOR_VLOR, sin deducible (DA-13). Al generar la liquidación, si MENOR_VLOR es menor o igual a cero se rechaza con el mensaje original. Al cambiar la liquidación no se rechaza: si MENOR_VLOR <= 0 no se genera liquidación ni mensaje (diferencia entre las dos operaciones, se conserva).
- Mensaje: El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: DA-13: sin deducible el valor neto es MENOR_VLOR. El mensaje conserva el texto original aunque nombre el deducible.

### RN-223 (directa, validacion_campo, F14)
- Descripción: No se pueden liquidar más de 60 días en una sola liquidación (raise TRUE). La comparación usa DRV_DIAS1 también en los bloques del período 2 (no DRV_DIAS2). PR_CAMBIA_LIQUIDACION no tiene esta validación.
- Regla: IF :DRV_DIAS1 > 60 THEN
- Mensaje: Error va una liquidación pagando más de 60 días
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Máximo 60 días por liquidación. Hallazgo: en el período 2 se compara DRV_DIAS1 en lugar de DRV_DIAS2; decisión pendiente. No existe en PR_CAMBIA_LIQUIDACION.

### RN-228-A (adaptada, validacion_campo, F14)
- Descripción: En PR_CAMBIA_LIQUIDACION, con valor neto positivo y antes de insertar la liquidación del período 1, la fecha desde no puede ser menor a la fecha de mora (G.G.M. 17/08/2011, solicitud 4878494: se cambió la mora sin dar Enter y la liquidación quedó pagando julio y agosto). La misma validación en PR_ENVIA_LIQUIDACION está comentada.
- Regla: En el cambio de liquidación, con neto positivo, si la fecha desde del período 1 es menor que la fecha de mora se rechaza. Mensaje: 'La fecha desde de la liquidación es menor a la fecha mora.' (sin la indicación de dar Enter).
- Mensaje: La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
- Tablas: -
- Origen: PR_CAMBIA_LIQUIDACION (fmt:L14214-L14495)
- Nota del clasificador: El mensaje original referencia una acción de pantalla. La validación equivalente en PR_ENVIA_LIQUIDACION está comentada (R-G1-062).

### RN-228-B (adaptada, validacion_campo, F14)
- Descripción: Igual que la regla del período 1, para el período 2 en PR_CAMBIA_LIQUIDACION: la fecha desde del período 2 no puede ser menor a la fecha de mora (raise TRUE).
- Regla: Igual a R-G1-060 para el período 2: si desde2 < fecha de mora se rechaza con el mismo mensaje.
- Mensaje: La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
- Tablas: -
- Origen: PR_CAMBIA_LIQUIDACION (fmt:L14214-L14495)
- Nota del clasificador: El mensaje original referencia una acción de pantalla.

### RN-227-A (directa, persistencia, F14)
- Descripción: PR_CAMBIA_LIQUIDACION borra primero los valores de liquidación pendientes del concepto y período: filas de VLRES_LQDCION de la solicitud, período, ramo, amparo y concepto que tengan detalle en LQDCNES_DTLLE del siniestro con estado '01' (el filtro por tipo '04' está comentado). Un error aborta con raise TRUE (Mantis 5973 y 6400, 12/04/2012).
- Regla: DELETE VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :SNA.SNA_RAM_CDGO AND VLQ_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND VLQ_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR AND EXISTS (SELECT * FROM LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION AND LQT_PRDO = VLQ_PRDO AND LQT_SERIE = VLQ_SERIE AND LQT_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO AND LQT_ESTDO_LQDCION = '01')
- Mensaje: Error borrando los valores de las liquidaciones.
- Tablas: VLRES_LQDCION, LQDCNES_DTLLE
- Origen: PR_CAMBIA_LIQUIDACION (fmt:L14214-L14495)
- Nota del clasificador: Borra VLRES_LQDCION pendientes del concepto y período; error rechaza. Estado '01' debe ser constante documentada.

### RN-227-B (directa, persistencia, F14)
- Descripción: PR_CAMBIA_LIQUIDACION borra los detalles de liquidación del siniestro y período. Contrario a lo que dice el catálogo ('pendientes'), el código no filtra por estado '01' ni por tipo (ambos comentados): puede borrar detalles ya pagados. Los errores se ignoran (WHEN OTHERS THEN NULL, mensaje comentado). Gana el código.
- Regla: DELETE LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND LQT_PRDO = :SNA_PRDO AND LQT_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO; EXCEPTION WHEN OTHERS THEN NULL
- Mensaje: -
- Tablas: LQDCNES_DTLLE
- Origen: PR_CAMBIA_LIQUIDACION (fmt:L14214-L14495)
- Nota del clasificador: Hallazgo: borra LQDCNES_DTLLE sin filtrar por estado ni tipo (puede borrar detalles pagados) y ignora errores. Gana el código sobre el catálogo; decisión pendiente de la persona.

### RN-227-C (directa, persistencia, F14)
- Descripción: PR_CAMBIA_LIQUIDACION borra la cabecera de liquidación tipo '04' de la solicitud y período, sin filtrar por estado. Los errores se ignoran.
- Regla: DELETE LQDCNES WHERE LQD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND LQD_TPO_LQDCION = '04' AND LQD_PRDO = :SNA_PRDO; EXCEPTION WHEN OTHERS THEN NULL
- Mensaje: -
- Tablas: LQDCNES
- Origen: PR_CAMBIA_LIQUIDACION (fmt:L14214-L14495)
- Nota del clasificador: Borra la cabecera LQDCNES tipo '04' del período sin filtrar por estado; errores ignorados. Tipo '04' configurable.

### RN-227-D (directa, calculo, F14)
- Descripción: Después de borrar, PR_CAMBIA_LIQUIDACION fuerza el período 1 al total del avisado: DRV_VLOR1 := DRV_VLOR_AVSDO x VSN_PRDOS, DRV_VLOR2 := 0 y DRV_DIAS1 := VSN_PRDOS x 30; descarta lo calculado por el usuario o por la carga automática.
- Regla: :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_AVSDO*:VSN_PRDOS; :VSN.DRV_VLOR2 := 0; :VSN.DRV_DIAS1 := :VSN_PRDOS*30
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIA_LIQUIDACION (fmt:L14214-L14495)
- Nota del clasificador: Fuerza el período 1 al total avisado (VLOR1 = avisado x períodos, VLOR2 = 0, días = períodos x 30), descartando lo calculado antes. Debe ejecutarse antes de los cálculos de período en PR_CAMBIA_LIQUIDACION.

### RN-225 (directa, persistencia, F14)
- Descripción: Con valor neto positivo, la liquidación se registra con INSERTA_CONCEPTO_LIQUIDACION (solicitud, período, siniestro, desde, hasta, tipo '04', usuario, días, mora, ramo, amparo, concepto, MENOR_VLOR, MENOR_VLOR, origen 'G', fecha de pago del aviso). Un MENSAJE no nulo aborta (raise TRUE). En el período 2 de PR_ENVIA_LIQUIDACION el insert va en un bloque cuyo WHEN OTHERS muestra SQLERRM con E y raise TRUE.
- Regla: INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,:SNA_PRDO,:SNA_NMRO_SNSTRO,DESDE,:DRV_FCHA_HSTA1,TPO_LQDCION,:PARAMETER.P_CODIGO_USUARIO,:DRV_DIAS1,:DVA_FCHA_MRA,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,MENOR_VLOR,MENOR_VLOR,'G',:SNA_FCHA_PGO,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE('No se Realizo la Liquidacion ','E',TRUE)
- Mensaje: No se Realizo la Liquidacion 
- Tablas: LQDCNES, LQDCNES_DTLLE, VLRES_LQDCION
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Registro de la liquidación con INSERTA_CONCEPTO_LIQUIDACION (origen 'G'). Confianza media: parámetros posicionales y diferencias del período 2.

### RN-229-A (directa, estado, F14)
- Descripción: Al borrar un concepto (KEY-DELREC de VSN), solo si FU_BORRA_CONCEPTO_DEUDA devuelve verdadero se ejecutan FU_BORRA_AMNTOS y FU_BORRA_LIQ para ramo, amparo, siniestro, solicitud y concepto. Tras el borrado de la fila (POST-DELETE) se ejecuta PR_BORRA_VALOR.
- Regla: IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN FU_BORRA_AMNTOS(...); FU_BORRA_LIQ(...); POST-DELETE (VSN): PR_BORRA_VALOR
- Mensaje: -
- Tablas: -
- Origen: KEY-DELREC (VSN) | POST-DELETE (VSN) (fmt:L6984-L6985)
- Nota del clasificador: Borrado de concepto: FU_BORRA_AMNTOS y FU_BORRA_LIQ solo si FU_BORRA_CONCEPTO_DEUDA devuelve verdadero; luego PR_BORRA_VALOR. Nota: R-G1-074 indica que los FU_* son procedimientos y no retornan valor; verificar la firma real.

### RN-229-B (directa, persistencia, F14)
- Descripción: PR_BORRA_VALOR elimina el concepto base de recuperación del siniestro (VSN_LQDCION = '02', G.G.M. 23/02/2011). No tiene manejo de excepciones: cualquier error propaga ORA-xxxx al trigger POST-DELETE de VSN.
- Regla: DELETE VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_LQDCION = '02'
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: PR_BORRA_VALOR (fmt:L10834-L10859)
- Nota del clasificador: PR_BORRA_VALOR elimina el concepto base de recuperación (VSN_LQDCION='02'); sin manejo de excepciones, el error se propaga.

### RN-229-C (directa, persistencia, F14)
- Descripción: PR_BORRA_VALOR borra las filas de VLRES_LQDCION del concepto con detalle de liquidación del siniestro en estado '01' (pendiente). El filtro por tipo '04' se quitó para borrar todos los tipos (G.G.M. 23/02/2011).
- Regla: DELETE FROM VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = :SNA_NMRO_ITEM AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :VSN_RAM_CDGO AND VLQ_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VLQ_CNCPTO_VLOR = :VSN_CNCPTO_VLOR AND EXISTS (SELECT * FROM LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION AND LQT_PRDO = VLQ_PRDO AND LQT_SERIE = VLQ_SERIE AND LQT_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND LQT_ESTDO_LQDCION = '01')
- Mensaje: -
- Tablas: VLRES_LQDCION, LQDCNES_DTLLE
- Origen: PR_BORRA_VALOR (fmt:L10834-L10859)
- Nota del clasificador: Borra VLRES_LQDCION del concepto con detalle pendiente '01', todos los tipos (GGM 23/02/2011).

### RN-229-D (directa, persistencia, F14)
- Descripción: FU_BORRA_AMNTOS borra los aumentos del concepto para ramo, siniestro y solicitud. Un error aborta con raise TRUE.
- Regla: DELETE AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = SINIESTRO AND AMN_RAM_CDGO = RAMO AND AMN_SLCTUD = SOLICITUD AND AMN_CNCPTO = CONCEPTO
- Mensaje: Error al borrar la tabla de aumentos ||sqlerrm
- Tablas: AMNTOS_SNSTROS
- Origen: FU_BORRA_AMNTOS (fmt:L14500-L14514)
- Nota del clasificador: FU_BORRA_AMNTOS borra aumentos del concepto; error rechaza.

### RN-229-E (directa, persistencia, F14)
- Descripción: FU_BORRA_LIQ borra los valores de liquidación del concepto (VLRES_LQDCION) que tengan detalle pendiente ('01') del siniestro; un error aborta con raise TRUE. El filtro por tipo '04' está comentado.
- Regla: DELETE VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = SOLICITUD AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = RAMO AND VLQ_CDGO_AMPRO = AMPARO AND VLQ_CNCPTO_VLOR = CONCEPTO AND EXISTS (SELECT * FROM LQDCNES_DTLLE WHERE ... AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_ESTDO_LQDCION = '01')
- Mensaje: Error borrando los valores de la liquidación ||sqlerrm
- Tablas: VLRES_LQDCION, LQDCNES_DTLLE
- Origen: FU_BORRA_LIQ (fmt:L14519-L14562)
- Nota del clasificador: FU_BORRA_LIQ borra VLRES_LQDCION con detalle pendiente; error rechaza. Duplica en parte a R-G1-071 (unidad distinta, se conservan ambas).

### RN-229-F (directa, persistencia, F14)
- Descripción: FU_BORRA_LIQ borra los detalles (LQDCNES_DTLLE tipo '04', período, siniestro, ramo) sin filtrar por estado, a diferencia de VLRES_LQDCION: puede borrar detalles ya pagados del período. Luego borra la cabecera LQDCNES tipo '04' del período. Los errores de ambos DELETE se ignoran. Los nombres FU_* son procedimientos y no retornan valor.
- Regla: DELETE LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_TPO_LQDCION = '04' AND LQT_PRDO = :SNA_PRDO AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_RAM_CDGO = RAMO; DELETE LQDCNES WHERE LQD_NMRO_SLCTUD = SOLICITUD AND LQD_TPO_LQDCION = '04' AND LQD_PRDO = :SNA_PRDO; EXCEPTION WHEN OTHERS THEN NULL
- Mensaje: -
- Tablas: LQDCNES_DTLLE, LQDCNES
- Origen: FU_BORRA_LIQ (fmt:L14519-L14562)
- Nota del clasificador: Hallazgo: FU_BORRA_LIQ borra LQDCNES_DTLLE tipo '04' sin filtrar estado (puede borrar pagados) y LQDCNES; ignora errores. Decisión pendiente de la persona.

Código fuente de la forma (solo para aclarar un detalle puntual): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\IRGSTROSNSTROS__PKG_LQDCN_SNSTROS\sources\pack_index.md
