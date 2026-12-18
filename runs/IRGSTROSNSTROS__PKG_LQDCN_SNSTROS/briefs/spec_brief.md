# Brief de especificación: ADMSISA.PKG_LQDCN_SNSTROS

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


## Campos de T_ENTRADA

- P_USUARIO VARCHAR2(30) obligatorio=True default=None: Usuario que se guarda en las columnas de auditoria (DA-08). Todas las operaciones.
- P_NMRO_SLCTUD NUMBER obligatorio=True default=None: Numero de solicitud (DVA_NMRO_SLCTUD). Se cruza con AVSOS_SNSTROS.SNA_NMRO_ITEM (DA-23). Todas las operaciones, obligatorio.
- P_NMRO_SNSTRO NUMBER obligatorio=True default=None: Numero de siniestro. Todas las operaciones, obligatorio.
- P_RAM_CDGO VARCHAR2(2) obligatorio=True default=None: Ramo del siniestro. Todas las operaciones, obligatorio. Se usa junto a solicitud y siniestro para ubicar el aviso.
- P_FCHA_MRA DATE obligatorio=True default=None: Fecha de mora (DVA_FCHA_MRA). Todas las operaciones, obligatorio.
- P_CDGO_AMPRO VARCHAR2(2) obligatorio=True default=None: Codigo de amparo. Obligatorio en generar liquidacion, cambiar liquidacion, borrar liquidacion de concepto, cambiar seguro y validar edicion de concepto. No se usa en validar cuota.
- P_CNCPTO_VLOR VARCHAR2(4) obligatorio=True default=None: Concepto de valor. Obligatorio en generar liquidacion, cambiar liquidacion (solo se liquidan los conceptos 01 y 02, con otro concepto la operacion termina OK sin hacer nada), borrar liquidacion de concepto, cambiar seguro y validar edicion de concepto. No se usa en validar cuota.
- P_VLOR_AVSDO NUMBER obligatorio=True default=None: Valor avisado mensual digitado (DRV_VLOR_AVSDO). Obligatorio en generar liquidacion, cambiar liquidacion, cambiar seguro y validar edicion de concepto.
- P_VLOR_AVSDO_PREVIO NUMBER obligatorio=True default=None: Valor avisado total previo del concepto antes del cambio (SVE_VSN_VLOR_AVSDO, mensual por periodos). Lo envia el paquete de registro (DA-19). Obligatorio en cambiar liquidacion y cambiar seguro; no se usa en las demas.
- P_GENERA VARCHAR2(1) obligatorio=False default='N': GLOBAL.GENERA: S si es carga automatica. Solo cambiar seguro: con S se omiten el cambio de seguro y los acumulados (RN-NEW-02).
- P_ADICIONALES VARCHAR2(1) obligatorio=True default=None: GLOBAL.ADICIONALES. Solo cambiar seguro, obligatorio: con N y avisado menor al asegurado se ejecuta el cambio de seguro (RN-095).
- P_RETIRO VARCHAR2(1) obligatorio=False default='N': GLOBAL.RETIRO: S si la solicitud esta retirada. Generar liquidacion (RN-NEW-20, RN-220-B, RN-220-C) y cambiar liquidacion.
- P_CAMBIO_FECHA VARCHAR2(1) obligatorio=False default='N': GLOBAL.CAMBIO_FECHA: N si no hubo cambio de fecha de mora. Generar liquidacion y cambiar liquidacion (RN-220-B, RN-220-C).
- P_VLDO VARCHAR2(1) obligatorio=False default='N': GLOBAL.VLDO. Solo generar liquidacion: con N se reubican las fechas tras unificar periodos (RN-216-B).
- P_FCHA_DSDE1 DATE obligatorio=False default=None: DRV_FCHA_DSDE1, fecha desde del periodo 1. Generar liquidacion, y cambiar liquidacion con aviso distinto de A (D-20, D-36). Nula significa que el periodo 1 no se liquida (RN-NEW-21).
- P_FCHA_HSTA1 DATE obligatorio=False default=None: DRV_FCHA_HSTA1, fecha hasta del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatoria si hay periodo 1.
- P_VLOR1 NUMBER obligatorio=False default=None: DRV_VLOR1, valor del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatorio si hay periodo 1.
- P_DIAS1 NUMBER obligatorio=False default=None: DRV_DIAS1, dias del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatorio si hay periodo 1.
- P_FCHA_DSDE2 DATE obligatorio=False default=None: DRV_FCHA_DSDE2, fecha desde del periodo 2. Solo generar liquidacion. Nula significa que no hay periodo 2 (RN-NEW-20, RN-NEW-21).
- P_FCHA_HSTA2 DATE obligatorio=False default=None: DRV_FCHA_HSTA2, fecha hasta del periodo 2. Generar liquidacion; en cambiar liquidacion solo la usa RN-216-A cuando el avisado es 0.
- P_VLOR2 NUMBER obligatorio=False default=None: DRV_VLOR2, valor del periodo 2. Solo generar liquidacion.
- P_DIAS2 NUMBER obligatorio=False default=None: DRV_DIAS2, dias del periodo 2. Solo generar liquidacion.

## Constantes

- C_CNF_CNCPTO_CANON VARCHAR2(2) := '01'  -- Concepto de canon. Solo este y la cuota se liquidan (RN-NEW-18, RN-NEW-19, RN-NEW-13, RN-211).
- C_CNF_CNCPTO_CUOTA VARCHAR2(2) := '02'  -- Concepto de cuota (aumento). RN-NEW-18, RN-NEW-19, RN-211.
- C_CNF_AMPARO_CANON VARCHAR2(2) := '01'  -- Amparo de canon para retiro del seguro y correccion de liquidaciones (RN-NEW-20, RN-NEW-13).
- C_CNF_TPO_LQDCION VARCHAR2(2) := '04'  -- Tipo de liquidacion fijo (RN-215, RN-227-C, RN-229-F).
- C_CNF_NOVEDAD_AUMENTO VARCHAR2(2) := '04'  -- Codigo de novedad de aumento de valor asegurado (RN-NEW-09).
- C_CNF_ESTDO_LQDCION_PNDTE VARCHAR2(2) := '01'  -- Estado de liquidacion pendiente (RN-227-A, RN-229-C, RN-229-E).
- C_CNF_ORGEN_GENERADA VARCHAR2(1) := 'G'  -- Origen de la liquidacion generada (RN-225).
- C_CNF_ORGEN_ADICIONAL VARCHAR2(1) := 'A'  -- Origen de la liquidacion adicional por aumento (RN-214-B, RN-NEW-13).
- C_CNF_LQDCION_BASE_RCPRCION VARCHAR2(2) := '02'  -- Valor de VSN_LQDCION del concepto base de recuperacion que borra RN-229-B.
- C_CNF_MODULO VARCHAR2(10) := 'SNSTROS'  -- Modulo que se envia a PKG_OPERACION.PRC_VALIDA_MANUAL, PRC_NOVEDADES e INSERTAR_AUDITORIA (P_CODIGO_MODULO de la forma). Valor provisional, ver D-11.
- C_CNF_VM_AUTOMATICO VARCHAR2(1) := 'N'  -- Parametro AUTOMATICO de PRC_VALIDA_MANUAL (RN-NEW-08).
- C_CNF_VM_TTAL_ASGRADO NUMBER := 0  -- Parametro TTAL_ASGRADO de PRC_VALIDA_MANUAL (RN-NEW-08).
- C_CNF_VM_NOVEDAD_WEB VARCHAR2(1) := 'N'  -- Parametro P_NOVEDAD_WEB de PRC_VALIDA_MANUAL (RN-NEW-08).
- C_CNF_VM_SIN_PRIMA VARCHAR2(1) := 'S'  -- Parametro P_SINPRIMA de PRC_VALIDA_MANUAL (RN-NEW-08).
- C_CNF_NV_CESION VARCHAR2(2) := 'NO'  -- Parametro CESION de PRC_NOVEDADES (RN-209).
- C_CNF_NV_COBRAR VARCHAR2(2) := 'SI'  -- Parametro COBRAR de PRC_NOVEDADES (RN-209).
- C_CNF_NV_NOVEDAD_WEB VARCHAR2(1) := 'N'  -- Parametro P_NOVEDAD_WEB de PRC_NOVEDADES (RN-209).
- C_DIAS_MES_COMERCIAL NUMBER := 30  -- Base de mes de 30 dias (RN-214-A, RN-219-A, RN-227-D).
- C_MAX_DIAS_LIQUIDACION NUMBER := 60  -- Maximo de dias en una liquidacion (RN-223).
- C_PRDOS_DOS NUMBER := 2  -- Numero de periodos que obliga a usar DSDE1 como desde (RN-220-A).
- C_TPO_TSA_MENSUAL VARCHAR2(1) := 'M'  -- Tarifa mensual (RN-219-A). Valor no confirmado en el diccionario (DA-22).
- C_TPO_TSA_UNICA VARCHAR2(1) := 'U'  -- Tarifa unica (RN-219-B). Valor no confirmado en el diccionario (DA-22).
- C_TPO_VLOR_SINIESTRO VARCHAR2(1) := 'S'  -- Tipo de concepto siniestro (RN-094, RN-098).
- C_TPO_VLOR_RECUPERACION VARCHAR2(1) := 'R'  -- Tipo de concepto recuperacion (RN-099, RN-NEW-17).
- C_RECHAZO_ERROR VARCHAR2(1) := 'E'  -- Tipo de rechazo que bloquea el aumento (RN-208-A).
- C_AVISO_CON_AUMENTO VARCHAR2(1) := 'A'  -- Valor de SNA_DSCRPCION_ESTDO para aviso con aumento (RN-NEW-04, RN-209, RN-NEW-17, RN-NEW-18).
- C_SI VARCHAR2(1) := 'S'  -- Respuesta afirmativa de los indicadores de entrada.
- C_NO VARCHAR2(1) := 'N'  -- Respuesta negativa de los indicadores de entrada.
- C_DIA_PRIMERO VARCHAR2(2) := '01'  -- Dia 01 de la fecha de mora (RN-NEW-20, RN-216-B, RN-217).
- C_DIA_29 VARCHAR2(2) := '29'  -- Dia 29 de la fecha de mora (RN-224).
- C_DIA_30 VARCHAR2(2) := '30'  -- Dia 30 de la fecha de mora (RN-224).
- C_MES_FEBRERO VARCHAR2(2) := '02'  -- Mes de febrero (RN-224).
- C_FORMATO_FECHA_NOVEDAD VARCHAR2(30) := 'DD/MM/YYYY HH24:MI:SS'  -- Formato de la fecha de la novedad de aumento (RN-206).
- C_HORA_NOVEDAD VARCHAR2(10) := ' 12:01:06'  -- Hora fija de la novedad de aumento (RN-206).
- C_MSG_PASA_LIMITE VARCHAR2(40) := 'Pasa el limite permitido'  -- Razon de la auditoria de RN-208-B.
- C_ESTADO_OK VARCHAR2(10) := 'OK'  -- Valor de T_RESULTADO.ESTADO cuando la operacion termina bien (con o sin notificacion).
- C_ESTADO_ERROR VARCHAR2(10) := 'ERROR'  -- Valor de T_RESULTADO.ESTADO cuando la operacion termina con error.
- C_OP_GENERAR_LIQUIDACION VARCHAR2(30) := 'GENERAR_LIQUIDACION'  -- Identificador de la operacion 1 para PRC_VALIDAR_ENTRADA.
- C_OP_CAMBIAR_LIQUIDACION VARCHAR2(30) := 'CAMBIAR_LIQUIDACION'  -- Identificador de la operacion 2.
- C_OP_BORRAR_LIQUIDACION VARCHAR2(30) := 'BORRAR_LIQUIDACION'  -- Identificador de la operacion 3.
- C_OP_VALIDAR_CUOTA VARCHAR2(30) := 'VALIDAR_CUOTA'  -- Identificador de la operacion 4.
- C_OP_CAMBIAR_SEGURO VARCHAR2(30) := 'CAMBIAR_SEGURO'  -- Identificador de la operacion 5.
- C_OP_VALIDAR_EDICION VARCHAR2(30) := 'VALIDAR_EDICION'  -- Identificador de la operacion 6.
- C_ORA_CONEXION PLS_INTEGER := -3114  -- Excepcion de conexion perdida.
- C_ORA_TRIGGER_BRRDO PLS_INTEGER := -20500  -- Error que lanza el trigger AUD_BRRDO al borrar detalles de liquidacion (D-22).

## Códigos de resultado (PLS_INTEGER)

- C_OK := 0  -- OK, HTTP 200: Operacion exitosa.
- C_ERR_ENTRADA_INVALIDA := 1001  -- VALIDACION, HTTP 400: Falta un dato obligatorio o un valor de la entrada es invalido.
- C_ERR_AVISO_NO_ENCONTRADO := 1002  -- NO_ENCONTRADO, HTTP 404: No existe aviso para la solicitud, siniestro y ramo.
- C_ERR_RECUPERACION_EN_CERO := 1003  -- VALIDACION, HTTP 422: No puede ingresar la recuperacion en cero.
- C_ERR_CAMBIO_VLOR_SINIESTRO := 1004  -- CONFLICTO, HTTP 409: El valor de un concepto de siniestro ya registrado no se puede cambiar; debe hacerse por aumento de valor asegurado.
- C_ERR_EDICION_CONCEPTO_REGISTRADO := 1005  -- CONFLICTO, HTTP 409: El valor avisado de un concepto ya registrado no se puede modificar.
- C_ERR_SIN_CONCEPTO_RECUPERACION := 1006  -- VALIDACION, HTTP 422: No existe el concepto de recuperacion mensual para el concepto de siniestro.
- C_ERR_AVISADO_CERO := 1007  -- VALIDACION, HTTP 422: El valor avisado no puede ser cero para solicitar el aumento al seguro.
- C_ERR_AUMENTO_RECHAZADO := 1008  -- VALIDACION, HTTP 422: Operacion rechazo el aumento al seguro (rechazo tipo E). El cambio de seguro termina con error y no se igualan constituido y asegurado (DA-05).
- C_ERR_NOVEDAD_AUMENTO := 1009  -- VALIDACION, HTTP 422: PRC_NOVEDADES devolvio mensaje de error o lanzo excepcion al registrar la novedad de aumento.
- C_ERR_CORRECCION_LIQUIDACIONES := 1010  -- VALIDACION, HTTP 422: Fallo la correccion de liquidaciones por aumento (insercion de la liquidacion adicional).
- C_ERR_FECHA_DESDE_MENOR_MORA := 1011  -- VALIDACION, HTTP 422: La fecha desde de la liquidacion es menor a la fecha mora.
- C_ERR_CUOTA_AUMENTO := 1012  -- VALIDACION, HTTP 422: Error creando el registro de cuota (aumento 02), incluye dos aumentos 02 el mismo dia.
- C_ERR_ACTUALIZAR_VALOR_ORIGINAL := 1013  -- VALIDACION, HTTP 422: No se pudo actualizar el valor original en la liquidacion anterior.
- C_ERR_FECHA_RETIRO := 1014  -- VALIDACION, HTTP 422: Error al consultar la fecha de retiro del riesgo.
- C_ERR_VALOR_LIQUIDAR_NO_POSITIVO := 1015  -- VALIDACION, HTTP 422: El valor a liquidar es menor o igual a cero; no se genera liquidacion (solo al generar).
- C_ERR_MAXIMO_DIAS_LIQUIDACION := 1016  -- VALIDACION, HTTP 422: La liquidacion paga mas de 60 dias.
- C_ERR_LIQUIDACION_NO_REALIZADA := 1017  -- VALIDACION, HTTP 422: INSERTA_CONCEPTO_LIQUIDACION devolvio mensaje o error: no se realizo la liquidacion.
- C_ERR_CALCULO_DIAS := 1018  -- VALIDACION, HTTP 422: FU_RESTA_MES30 devolvio mensaje al calcular los dias de la liquidacion.
- C_ERR_BORRAR_LIQUIDACION := 1019  -- VALIDACION, HTTP 422: Error borrando los valores de la liquidacion del concepto.
- C_ERR_BORRAR_AUMENTOS := 1020  -- VALIDACION, HTTP 422: Error al borrar la tabla de aumentos del concepto.
- C_ERR_FECHA_PAGO_NO_ENCONTRADA := 1021  -- NO_ENCONTRADO, HTTP 404: No se encontro fecha de pago para la poliza.
- C_ERR_BORRAR_DETALLE_LIQUIDACION := 1022  -- VALIDACION, HTTP 422: Error borrando detalle o cabecera de liquidacion distinto del que la forma ignoraba (D-22).
- C_NTF_VALOR_MAYOR_ASEGURADO := 1101  -- NOTIFICACION, HTTP 200: El valor que esta ingresando es mayor al valor asegurado.
- C_NTF_RIESGO_NO_VIGENTE := 1102  -- NOTIFICACION, HTTP 200: NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO: no hay riesgo vigente para calcular la fecha desde.
- C_NTF_ACTUALIZA_VALOR_MENOR := 1103  -- NOTIFICACION, HTTP 200: Actualizara el valor asegurado a un menor valor del que estaba.
- C_ERR_CONEXION := 2000  -- DEPENDENCIA, HTTP 503: Conexion con la base de datos perdida (ORA-03114).
- C_ERR_PERIODO_NO_DISPONIBLE := 2001  -- DEPENDENCIA, HTTP 503: Error en la consulta del periodo con PKG_SINIESTROS.FUN_CONSULTA_PERIODO.
- C_ERR_FECHA_PAGO_NO_DISPONIBLE := 2002  -- DEPENDENCIA, HTTP 503: Error en la consulta de la fecha de pago con PKG_SINIESTROS.FUN_FCHA_PAGO.
- C_ERR_VALIDA_MANUAL_NO_DISPONIBLE := 2003  -- DEPENDENCIA, HTTP 503: PKG_OPERACION.PRC_VALIDA_MANUAL lanzo una excepcion.
- C_ERR_RECHAZO_NO_CATALOGADO := 3001  -- INTERNO, HTTP 500: El codigo de rechazo devuelto no existe en RCHZOS_NVDDES para el ramo. Consulte al administrador.
- C_ERR_BORRAR_VALOR_BASE := 3002  -- INTERNO, HTTP 500: Error borrando el concepto base de recuperacion (PR_BORRA_VALOR no manejaba excepciones).
- C_ERR_TRIGGER_BD := 3003  -- INTERNO, HTTP 500: Un trigger de la base rechazo la escritura (-20500 a -20506, -20020, -20021). El detalle va solo al log.
- C_ERR_INTERNO := 9999  -- INTERNO, HTTP 500: Error interno no esperado.

## Operaciones públicas (firmas)

- PRC_GENERAR_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 1 (PR_ENVIA_LIQUIDACION). Genera la liquidacion de un concepto 01 o 02. Nunca propaga excepciones: las captura por nombre, las mapea y devuelve T_RESULTADO. Con P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; con FALSE solo devuelve el resultado.
- PRC_CAMBIAR_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 2 (PR_CAMBIA_LIQUIDACION). Cambia la liquidacion al cambiar el avisado. Misma politica de excepciones y de P_CONFIRMAR.
- PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 3 (FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR). Borra aumentos y liquidaciones de un concepto. Registro la invoca despues de borrar la fila del concepto. Misma politica de excepciones y de P_CONFIRMAR.
- PRC_VALIDAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 4 (VALIDAR_CUOTA). Asegura el aumento 02 de cada aumento 01 de la solicitud, siniestro y mora. Misma politica de excepciones y de P_CONFIRMAR.
- PRC_CAMBIAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 5 (PR_CAMBIO_SEGURO y PR_CORREGIR_LIQ_AUMENTOS, con la correccion DA-05: devuelve exito o error). No aplica el rechazo de edicion de concepto registrado (DA-19). Misma politica de excepciones y de P_CONFIRMAR.
- PRC_VALIDAR_EDICION_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): Operacion publica 6, solo lectura, sin COMMIT ni ROLLBACK (DA-19). Recibe el concepto y el avisado nuevo, y devuelve el rechazo de RN-094 o RN-NEW-06, o OK. Registro la usa en la edicion directa de un concepto ya registrado.

## Transacción
Cada operacion de escritura valida primero todo sin escribir (entrada, carga de datos, calculos y reglas) y solo si el resultado es OK ejecuta la persistencia (borrados, inserciones y actualizaciones de la seccion 5). Ningun procedimiento privado hace COMMIT ni ROLLBACK. La unica unidad que los hace es PRC_FINALIZAR_TRANSACCION, desde la capa publica: con P_CONFIRMAR TRUE hace COMMIT si el resultado no es error y ROLLBACK si lo es; con FALSE no hace ninguno y decide el paquete de registro, que invoca con FALSE para tener una sola transaccion. PRC_VALIDAR_EDICION_CONCEPTO solo lee. Excepcion conocida: PKG_OPERACION.PRC_NOVEDADES (cambio de seguro) hace COMMIT y ROLLBACK propios sin bandera, por lo que en PRC_CAMBIAR_SEGURO esa llamada es la unica que puede confirmar o deshacer el trabajo pendiente del llamador (D-16). Cuando el resultado es error en una operacion con P_CONFIRMAR FALSE, el llamador debe hacer ROLLBACK.
