# Brief de la sección 3: ADMSISA.PKG_LQDCN_SNSTROS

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

### PRC_VALIDAR_RECUPERACION_CERO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Rechaza con C_ERR_RECUPERACION_EN_CERO si hay concepto, el tipo es R y el avisado es nulo o 0. La misma validacion de VERIFICAR_SIN_ANTERIOR queda fuera.
- Reglas: RN-099
- Llama a: PRC_SET_OK, PRC_SET_ERROR

### PRC_EVALUAR_PRECONDICIONES_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Marca en el contexto si el cambio de seguro y los acumulados deben ejecutarse: solo con P_GENERA = N y avisado total (mensual por periodos) distinto del avisado previo (RN-NEW-02). Marca ademas si hace falta el aumento al seguro: avisado menor al asegurado vigente y P_ADICIONALES = N; en ese caso agrega la notificacion C_NTF_ACTUALIZA_VALOR_MENOR y no pregunta al usuario (RN-095). Con P_ADICIONALES distinto de N no se hace nada.
- Reglas: RN-NEW-02, RN-095
- Llama a: PRC_SET_OK, PRC_AGREGAR_NOTIFICACION

### PRC_EVALUAR_AVISADO_VS_ASEGURADO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si el avisado es mayor o igual al asegurado vigente agrega la notificacion C_NTF_VALOR_MAYOR_ASEGURADO (RN-097) y, si ademas supera el constituido, el concepto es de siniestro (S) y VPR_VLOR_BSE es nulo, rechaza con C_ERR_SIN_CONCEPTO_RECUPERACION incluyendo la descripcion del concepto (RN-098; D-27 por la condicion de SNA_DSCRPCION_ESTDO).
- Reglas: RN-097, RN-098
- Llama a: PRC_SET_OK, PRC_SET_ERROR, PRC_AGREGAR_NOTIFICACION

### PRC_RECHAZAR_EDICION_CONCEPTO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo lo invoca la operacion PRC_VALIDAR_EDICION_CONCEPTO (DA-19); PRC_CAMBIAR_SEGURO no lo invoca. Sobre un concepto ya registrado en VLRES_SNSTROS compara el avisado nuevo (por periodos) con el guardado. Si el concepto es de siniestro (S) y difiere rechaza con C_ERR_CAMBIO_VLOR_SINIESTRO (RN-094); si no, y difiere, rechaza con C_ERR_EDICION_CONCEPTO_REGISTRADO (RN-NEW-06). Si no difiere o no existe la fila devuelve OK.
- Reglas: RN-094, RN-NEW-06
- Llama a: PRC_SET_OK, PRC_SET_ERROR

### PRC_VALIDAR_AVISADO_NO_CERO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Rechaza con C_ERR_AVISADO_CERO si el avisado es 0 antes de solicitar el aumento al seguro.
- Reglas: RN-205
- Llama a: PRC_SET_OK, PRC_SET_ERROR

### PRC_CALCULAR_TOTALES_AVISADO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula en el contexto el avisado total del concepto (mensual por VSN_PRDOS) y los acumulados de avisado del amparo y del siniestro: acumulado menos el previo mas el nuevo (RN-NEW-03). Con SNA_DSCRPCION_ESTDO = A recalcula igual los acumulados de constituido (RN-NEW-04; detalle en D-28). El acumulado de la deuda (DVA.SUM_*) es un total de pantalla y solo se calcula, no se escribe (D-29).
- Reglas: RN-NEW-03, RN-NEW-04
- Llama a: PRC_SET_OK

### PRC_CALCULAR_FECHAS_PRIMER_MES(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si el avisado cambio, la fecha desde del periodo 1 es RVI_FCHA_DSDE_ACTUAL de RSGOS_VGNTES (RVI_NMRO_ITEM = solicitud, RVI_NMRO_PLZA, RVI_CLSE_PLZA, RVI_RAM_CDGO del aviso); si queda anterior a la mora se usa la mora. La fecha hasta es desde mas VSN_PRDOS meses menos 1 dia. Sin riesgo vigente agrega la notificacion C_NTF_RIESGO_NO_VIGENTE y continua.
- Reglas: RN-NEW-05
- Llama a: PRC_SET_OK, PRC_AGREGAR_NOTIFICACION, PRC_MAPEAR_EXCEPCION

### PRC_PREPARAR_NOVEDAD_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula la fecha de la novedad de aumento como la fecha de mora a las 12:01:06 (C_HORA_NOVEDAD, C_FORMATO_FECHA_NOVEDAD) y fija el codigo de novedad C_CNF_NOVEDAD_AUMENTO ('04') en el contexto.
- Reglas: RN-206, RN-NEW-09
- Llama a: PRC_SET_OK

### PRC_CONSULTAR_PERIODO_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Consulta el periodo con PKG_SINIESTROS.FUN_CONSULTA_PERIODO(poliza, clase, ramo del aviso) y lo guarda en el contexto. Cualquier excepcion rechaza con C_ERR_PERIODO_NO_DISPONIBLE (el detalle va al log).
- Reglas: RN-NEW-07
- Llama a: PRC_SET_OK, PRC_SET_ERROR, PRC_LOG

### PRC_VALIDAR_AUMENTO_OPERACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Invoca PKG_OPERACION.PRC_VALIDA_MANUAL con sus 28 parametros por nombre: automatico C_CNF_VM_AUTOMATICO, novedad C_CNF_NOVEDAD_AUMENTO, solicitud, poliza, clase, ramo, amparo, fecha de aumento, certificado IN/OUT (SNA_NMRO_CRTFCDO), concepto, avisado, compania y sucursal de PLZAS, tipo de amparo, resultado de rechazo OUT, mensajes IN/OUT, C_CNF_MODULO, usuario, total asegurado C_CNF_VM_TTAL_ASGRADO, novedad web, destino del inmueble y division de politica cargados, sin prima C_CNF_VM_SIN_PRIMA, IVA y excepciones nulos. Deja el codigo de rechazo y mensajes en el contexto. Una excepcion da C_ERR_VALIDA_MANUAL_NO_DISPONIBLE.
- Reglas: RN-NEW-08
- Llama a: PRC_SET_OK, PRC_SET_ERROR, PRC_LOG

### PRC_EVALUAR_RECHAZO_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si el codigo de rechazo no es nulo lo consulta en RCHZOS_NVDDES (RCN_CDGO = rechazo, RCN_RAM_CDGO = ramo) y lee RCN_TPO_CDGO y RCN_DSCRPCION; si no existe rechaza con C_ERR_RECHAZO_NO_CATALOGADO (RN-207). Si el tipo es E marca el cambio de seguro como fallido y devuelve C_ERR_AUMENTO_RECHAZADO con 'No se puede realizar el aumento al seguro. ' mas la descripcion; no se llama a PRC_NOVEDADES (RN-208-A, DA-05). Con otro tipo deja el rechazo como no bloqueante en el contexto.
- Reglas: RN-207, RN-208-A
- Llama a: PRC_SET_OK, PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_APLICAR_IGUALACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo si el cambio de seguro termino sin error iguala en el contexto el constituido y el asegurado al avisado, recalcula el constituido total (por periodos) y los acumulados de constituido del amparo y del siniestro (RN-096). Si termino con error no iguala nada y conserva el error (RN-NEW-11, DA-05; en la forma se igualaba siempre).
- Reglas: RN-096, RN-NEW-11
- Llama a: PRC_SET_OK

### PRC_VALIDAR_FECHA_DESDE_MORA(P_FCHA_DSDE IN DATE, P_FCHA_MRA IN DATE, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Rechaza con C_ERR_FECHA_DESDE_MENOR_MORA ('La fecha desde de la liquidacion es menor a la fecha mora.', sin la indicacion de dar Enter) si la fecha desde evaluada es menor a la mora. Se usa con la fecha desde del periodo 1 y del periodo 2 al cambiar liquidacion con neto positivo (RN-228-A, RN-228-B) y con la fecha desde de cada liquidacion al corregir por aumento (RN-213). En generar liquidacion esta validacion no se aplica.
- Reglas: RN-213, RN-228-A, RN-228-B
- Llama a: PRC_SET_OK, PRC_SET_ERROR

### PRC_UNIFICAR_PERIODOS(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Decide que periodos se liquidan: el periodo 1 con fecha desde y valor mayor que 0, el 2 igual (RN-NEW-21). Si ambos valores son iguales los unifica: VLOR1 = VLOR1 + VLOR2, VLOR2 = 0, DIAS1 = DIAS1 + DIAS2 (RN-216-A; en modo cambiar solo se cumple con avisado 0 y desde2 y hasta2 pasan a nulos con HSTA1 := HSTA2). Solo en modo generar y con P_VLDO = N reubica fechas segun RN-216-B.
- Reglas: RN-NEW-21, RN-216-A, RN-216-B
- Llama a: PRC_SET_OK

### PRC_AJUSTAR_FRACCIONADO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Siniestros fraccionados: si DIAS1 = 30, DIAS2 = 0, el rango real hasta1 - desde1 supera 30 dias y la mora es dia 01, resta un dia a hasta1.
- Reglas: RN-217
- Llama a: PRC_SET_OK

### PRC_CALCULAR_VALOR_BASE_PERIODO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula MENOR_VLOR de cada periodo: con un solo periodo es el menor entre VLOR1 y el avisado (RN-218-A); con valores distintos aplica las reglas de fraccionados (RN-218-B). En modo generar el periodo 2 con ambos valores distintos de 0 toma el mayor de los dos; en modo cambiar toma VLOR1 (diferencia conservada, D-30).
- Reglas: RN-218-A, RN-218-B
- Llama a: PRC_SET_OK

### PRC_AJUSTAR_BISIESTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo modo generar. Con F_ESBISIESTO(hasta) = S y hasta en febrero: periodo 1, mora dia 29 suma un dia a hasta1 y dia 30 suma un dia a DIAS1; periodo 2, mora dia 29 resta un dia a DIAS2.
- Reglas: RN-224
- Llama a: PRC_SET_OK

### PRC_VALIDAR_LIMITES_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: En modo generar rechaza con C_ERR_VALOR_LIQUIDAR_NO_POSITIVO si MENOR_VLOR (sin deducible, DA-13) es menor o igual a 0 (RN-222) y con C_ERR_MAXIMO_DIAS_LIQUIDACION si DIAS1 supera 60; en el periodo 2 la forma compara tambien DIAS1 (RN-223, D-31). En modo cambiar no rechaza: con MENOR_VLOR <= 0 marca que no se genera liquidacion ni mensaje y no valida los 60 dias.
- Reglas: RN-222, RN-223
- Llama a: PRC_SET_OK, PRC_SET_ERROR

### PRC_FORZAR_PERIODO_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo modo cambiar. Fuerza el periodo 1 al total del avisado: VLOR1 = avisado por VSN_PRDOS, VLOR2 = 0, DIAS1 = VSN_PRDOS por 30. Descarta lo calculado antes y debe correr antes de los calculos de periodo.
- Reglas: RN-227-D
- Llama a: PRC_SET_OK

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
- [sección 2] PRC_VALIDAR_ENTRADA(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_AVISO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_TIPO_CONCEPTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_VALORES_PREVIOS(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_ASEGURADO_VIGENTE(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_DESOCUPACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_DATOS_POLIZA(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_TARIFA(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_TIPO_AMPARO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_DESTINO_DIVISION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_FECHA_PAGO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_RECUPERACION_CERO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_EVALUAR_PRECONDICIONES_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_EVALUAR_AVISADO_VS_ASEGURADO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_RECHAZAR_EDICION_CONCEPTO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_AVISADO_NO_CERO(P_CTX IN T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_TOTALES_AVISADO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_FECHAS_PRIMER_MES(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_PREPARAR_NOVEDAD_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_CONSULTAR_PERIODO_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_AUMENTO_OPERACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_EVALUAR_RECHAZO_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_APLICAR_IGUALACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_FECHA_DESDE_MORA(P_FCHA_DSDE IN DATE, P_FCHA_MRA IN DATE, P_RES OUT T_RESULTADO)
- [sección 3] PRC_UNIFICAR_PERIODOS(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_AJUSTAR_FRACCIONADO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_VALOR_BASE_PERIODO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_AJUSTAR_BISIESTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_LIMITES_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 3] PRC_FORZAR_PERIODO_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)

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

- D-11: Origen de las constantes C_CNF_*. C_CNF_MODULO ('SNSTROS') no consta en el catalogo: es el codigo de modulo de PRC_VALIDA_MANUAL, PRC_NOVEDADES e INSERTAR_AUDITORIA. PROPUESTA ACEPTADA: Por DA-19 quedan como constantes con su valor actual. Confirmar el valor real del modulo y, mas adelante, leer las C_CNF_* de PRMTROS (PAR_CDGO, PAR_MDLO, PAR_VLOR1).
- D-20: Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban en la pantalla fuera de las funcionalidades F13 y F14. El catalogo solo explica el periodo 1 al cambiar (RN-NEW-05, RN-227-D). Ademas, al generar por la rama no A de PRC_CAMBIAR_LIQUIDACION tambien se necesitan. PROPUESTA ACEPTADA: Recibirlos en T_ENTRADA para generar liquidacion y para cambiar liquidacion cuando el aviso no es A (los valida PRC_VALIDAR_ENTRADA). Si registro no puede calcularlos, definir la regla de calculo en otra corrida.
- D-24: TAP_TPO_PLZA de TRFA_AMPROS_PRDCTO se llena con POL_TPOPLZA, y compania y sucursal con POL_SUC_CIA_CDGO y POL_SUC_CDGO de PLZAS. Los valores M y U de TAP_TPO_TSA no estan confirmados (DA-22). PROPUESTA ACEPTADA: Usar esa correspondencia de columnas y pedir a una persona que confirme los nombres y los valores M y U con datos reales.
- D-25: FUN_DIVISION_DIRECCION no existe en la base. DIRECCIONES tiene varios tipos de direccion por solicitud (DI_TPO_DRCCION) y no se sabe cual toma la forma. PROPUESTA ACEPTADA: Tomar DI_DIVPOL_CODIGO del tipo de direccion del inmueble. Confirmar el tipo antes de la generacion; mientras no se confirme se envia nulo.
- D-27: RN-098: el documento agrega que solo aplica con SNA_DSCRPCION_ESTDO nulo, condicion que el codigo de la forma no muestra. PROPUESTA ACEPTADA: Implementar el codigo de la forma (sin condicion sobre SNA_DSCRPCION_ESTDO). Decision de la persona.
- D-28: RN-NEW-04: el detalle del calculo de los acumulados de constituido con aviso A no esta transcrito (confianza media). PROPUESTA ACEPTADA: Mismo calculo que el avisado: acumulado menos constituido previo mas constituido nuevo del concepto. Confirmar con la persona.
- D-29: Los acumulados AMS_*, SNA_* y DVA.SUM_* eran items de pantalla. No esta definido que paquete guarda los acumulados de AMPROS_SNSTROS y AVSOS_SNSTROS, ni existe columna para el total de la deuda (DVA.SUM_*). PROPUESTA ACEPTADA: Este paquete guarda los de AMPROS_SNSTROS y AVSOS_SNSTROS en PRC_CAMBIAR_SEGURO; el total de deuda se calcula y no se guarda. Confirmar que registro no los actualiza tambien. Verificar que TRG_ACTUALIZA_ESTADO y TRG_LIMITE_SNSTRO no dupliquen el efecto.
- D-30: RN-218-B: en el periodo 2 con ambos valores distintos de cero, generar toma el mayor de VLOR1 y VLOR2 y cambiar toma VLOR1. PROPUESTA ACEPTADA: Conservar cada comportamiento segun el modo del contexto. Decision pendiente de la persona.
- D-31: RN-223: en el periodo 2 la forma compara DIAS1 en vez de DIAS2. PROPUESTA ACEPTADA: Comparar DIAS2 en el periodo 2. Si la persona prefiere replicar la forma, comparar DIAS1.

## Reglas a implementar

### RN-094 (adaptada, validacion_campo, F13)
- Descripción: Un concepto de siniestro (S) en un registro consultado no se puede modificar: se restaura el valor anterior y se aborta (raise TRUE). El cambio debe hacerse por aumento de valor asegurado.
- Regla: Si el concepto es de siniestro (tipo S), el registro ya existe (SYSTEM.RECORD_STATUS='QUERY' pasa a ser 'el concepto ya está persistido') y el valor avisado nuevo difiere del anterior (no nulo), se rechaza la operación y se conserva el valor anterior. Mensaje: 'El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado'.
- Mensaje: El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Nace del estado de pantalla (RECORD_STATUS) y de ANT_VLOR_AVSDO; en la API el valor anterior se lee de la base de datos.

### RN-095 (adaptada, integracion, F13)
- Descripción: Si el valor avisado es menor que el valor asegurado vigente y GLOBAL.ADICIONALES = 'N', se muestra la alerta MSG_PRECAUCION y se invoca PR_CAMBIO_SEGURO (cambio de valor asegurado en Operación). Por decisión de la compañía se actualiza siempre: la respuesta del usuario a la alerta se sobrescribe con ALERT_BUTTON1 y la pregunta original está comentada. Con ADICIONALES <> 'N' no se hace nada (sin ELSE).
- Regla: Si el valor avisado es menor que el valor asegurado vigente y p_adicionales = 'N', se agrega al resultado el aviso 'Actualizará el valor asegurado a un menor valor del que estaba.' y se ejecuta siempre el cambio de seguro (decisión de la compañía: no se pregunta al usuario). Con p_adicionales <> 'N' no se hace nada.
- Mensaje: Actualizará el valor asegurado a un menor valor del que estaba.
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: La alerta se convierte en aviso; la respuesta del usuario ya estaba forzada a ALERT_BUTTON1. GLOBAL.ADICIONALES pasa a parámetro.

### RN-096 (directa, calculo, F13)
- Descripción: Si PR_CAMBIO_SEGURO no devuelve mensaje, se iguala el valor constituido y el asegurado al valor avisado y se recalcula VSN_VLOR_CNSTTDO (x períodos) y los acumulados de constituido de AMS, SNA y DVA. Si devuelve mensaje, no se iguala nada.
- Regla: IF MENSAJE IS NULL THEN :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :VSN_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :DRV_ASGRDO := :DRV_VLOR_AVSDO; :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS; AMS/SNA/SUM_SNA_VLOR_CNSTTDO := NVL(acum,0) - NVL(SVE_VSN_VLOR_CNSTTDO,0) + NVL(VSN_VLOR_CNSTTDO,0)
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: DA-05: la igualación ocurre solo si el cambio de seguro termina sin error (R-G1-027 corregida). En la forma se igualaba siempre porque MENSAJE1 nunca se asignaba.

### RN-097 (adaptada, validacion_campo, F13)
- Descripción: Si el valor avisado es mayor o igual al asegurado solo se informa (tipo I, sin abortar).
- Regla: Si el valor avisado es mayor o igual al asegurado se agrega la advertencia informativa 'El valor que esta ingresando es mayor al valor asegurado.' y la operación continúa.
- Mensaje: El valor que esta ingresando es mayor al valor asegurado.
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Mensaje tipo I, no bloquea.

### RN-098 (directa, validacion_campo, F13)
- Descripción: En la rama de avisado >= asegurado, si el avisado supera el constituido y el concepto es de siniestro (S) sin concepto de recuperación mensual base (VPR_VLOR_BSE), se rechaza (raise TRUE). Incluye la descripción del concepto (:DSP_DSCRPCION).
- Regla: :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'
- Mensaje: No Existe el Concepto de Recuperacion Mensual para <:DSP_DSCRPCION>
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Rechazo si avisado > constituido, concepto S sin concepto base de recuperación (VPR_VLOR_BSE). Nota H-13: la columna se escribe VPR_VLOR_BSE y VPR_VLOR_BASE; verificar contra el esquema. El documento (3.3.2) agrega que solo aplica con SNA_DSCRPCION_ESTDO nulo, condición que el código de la regla no muestra: decisión pendiente.

### RN-099 (directa, validacion_campo, F13)
- Descripción: Una recuperación (R) no puede ingresarse con valor avisado en cero. La misma validación existe en VERIFICAR_SIN_ANTERIOR (fuera del alcance de esta llamada).
- Regla: :VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0
- Mensaje: No puede ingresar la recuperación en cero
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: Una recuperación (R) no puede tener avisado en cero.

### RN-205 (directa, precondicion, F13)
- Descripción: El valor avisado no puede ser cero para solicitar el aumento al seguro (raise TRUE).
- Regla: IF :VSN.DRV_VLOR_AVSDO = 0
- Mensaje: El Valor Avisado no puede ser cero.
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: El valor avisado no puede ser cero para solicitar el aumento.

### RN-206 (directa, calculo, F13)
- Descripción: La fecha de la novedad de aumento es la fecha de mora a las 12:01:06. Así se permite un aumento en el mismo mes que uno hecho en Operación; Indemnizaciones lo corregirá.
- Regla: FECHA := TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 12:01:06'; FECHA_AUMENTO := TO_DATE(FECHA,'DD/MM/YYYY H24:MI:SS')
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Fecha de la novedad de aumento = fecha de mora a las 12:01:06.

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

### RN-213 (adaptada, validacion_campo, F13)
- Descripción: Al corregir liquidaciones, la fecha desde de la liquidación no puede ser menor que la fecha de mora (raise TRUE).
- Regla: Si la fecha desde de la liquidación es menor que la fecha de mora se rechaza la operación. Mensaje sugerido: 'La fecha desde de la liquidación es menor a la fecha mora.' (se elimina la indicación de dar Enter en la pantalla).
- Mensaje: La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
- Tablas: -
- Origen: PR_CORREGIR_LIQ_AUMENTOS (fmt:L13793-L13914)
- Nota del clasificador: El mensaje original hace referencia a una acción de pantalla.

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

### RN-224 (directa, calculo, F14)
- Descripción: Año bisiesto (Mantis 42975, GGM 26/02/2015 y 26/02/2016), solo en PR_ENVIA_LIQUIDACION. Período 1: si HSTA1 cae en febrero bisiesto y la mora es día 29 se suma un día a DRV_FCHA_HSTA1; si es día 30 se suma un día a DRV_DIAS1. Período 2: si HSTA2 cae en febrero bisiesto y la mora es día 29 se resta un día a DRV_DIAS2.
- Regla: IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S' THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') IN ('29') THEN :DRV_FCHA_HSTA1 := :DRV_FCHA_HSTA1 + 1 ELSIF TO_CHAR(:DVA_FCHA_MRA,'DD') = '30' THEN :DRV_DIAS1 := :DRV_DIAS1 + 1; período 2: ... = '29' THEN :DRV_DIAS2 := :DRV_DIAS2 - 1
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Ajustes por año bisiesto (Mantis 42975), solo PR_ENVIA_LIQUIDACION, con F_ESBISIESTO.

### RN-227-D (directa, calculo, F14)
- Descripción: Después de borrar, PR_CAMBIA_LIQUIDACION fuerza el período 1 al total del avisado: DRV_VLOR1 := DRV_VLOR_AVSDO x VSN_PRDOS, DRV_VLOR2 := 0 y DRV_DIAS1 := VSN_PRDOS x 30; descarta lo calculado por el usuario o por la carga automática.
- Regla: :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_AVSDO*:VSN_PRDOS; :VSN.DRV_VLOR2 := 0; :VSN.DRV_DIAS1 := :VSN_PRDOS*30
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIA_LIQUIDACION (fmt:L14214-L14495)
- Nota del clasificador: Fuerza el período 1 al total avisado (VLOR1 = avisado x períodos, VLOR2 = 0, días = períodos x 30), descartando lo calculado antes. Debe ejecutarse antes de los cálculos de período en PR_CAMBIA_LIQUIDACION.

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

### RN-NEW-02 (adaptada, precondicion, F13)
- Descripción: La lógica de cambio de seguro y de acumulados solo se ejecuta si no es carga automática (GENERA = 'N') y el valor avisado total (mensual x períodos) difiere del avisado previo del amparo (SVE_VSN_VLOR_AVSDO). Con GENERA = 'S' se omiten estas validaciones.
- Regla: La lógica de cambio de seguro y de acumulados se ejecuta solo si no es carga automática (parámetro p_genera = 'N') y el valor avisado total (mensual x períodos) difiere del avisado previo del amparo. Con p_genera = 'S' se omite.
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: GLOBAL.GENERA pasa a parámetro de entrada.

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

### RN-NEW-06 (adaptada, validacion_campo, F13)
- Descripción: Modificar el valor avisado (DRV_VLOR_AVSDO) de un concepto ya registrado no está permitido. En la forma, cuando se edita el avisado de un registro guardado (RECORD_STATUS = 'CHANGED' y ANT_VLOR_AVSDO distinto), el trigger recalcula las fechas y muestra el mensaje de depuración 'cambio la fecha hasta' con tipo E y raise TRUE (H-02), que levanta FORM_TRIGGER_FAILURE: el usuario no puede salir del campo y el cambio no se guarda. Para los conceptos de siniestro (S) el cambio ya se rechaza antes (R-G1-002) y los ítems no son editables (R-G4-031).
- Regla: Si el concepto ya está registrado y el valor avisado recibido difiere del guardado, se rechaza la operación con el mensaje 'El valor avisado de un concepto ya registrado no se puede modificar' (texto propuesto; la forma mostraba el mensaje de depuración). No se ejecuta la asignación posterior de DRV_VLOR1. Los cambios de valor se hacen por aumento (R-G1-002).
- Mensaje: El valor avisado de un concepto ya registrado no se puede modificar
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L7379-L7533)
- Nota del clasificador: DA-16 (H-02): el aprobador no conoce la regla; se adopta el comportamiento efectivo de hoy. Evidencia: en HSTRCO_VLRES_SNSTROS las modificaciones de conceptos de recuperación bajan de 205 (2021) a 39, 22, 12 y 4 (2022 a 2025), y las de los conceptos '01' y '02' vienen del flujo de aumentos. Confirmar con negocio.

### RN-NEW-07 (directa, integracion, F13)
- Descripción: Antes de proponer el aumento se consulta el período con PKG_SINIESTROS.FUN_CONSULTA_PERIODO; cualquier excepción aborta con el mensaje de error (raise TRUE).
- Regla: V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); EXCEPTION WHEN OTHERS
- Mensaje: Error en la consulta del periodo..||SQLERRM
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Consulta del período con PKG_SINIESTROS.FUN_CONSULTA_PERIODO; cualquier excepción rechaza con 'Error en la consulta del periodo..'||SQLERRM.

### RN-NEW-08 (directa, integracion, F13)
- Descripción: Valida el aumento en Operación con PKG_OPERACION.PRC_VALIDA_MANUAL (28 parámetros posicionales: 'N', novedad, solicitud, póliza, clase, ramo, amparo, fecha de aumento, certificado OUT, concepto, valor avisado, compañía, sucursal, tipo de amparo, rechazo OUT, mensaje OUT, módulo, usuario, mensaje2 OUT, 0, 'N', destino de la solicitud (FUN_DESTINO_SOLICITUD), división de dirección (FUN_DIVISION_DIRECCION), 'S', NULL, NULL). El significado de los literales no es visible en el .fmt. La novedad es GLOBAL.NOVEDAD_AUMENTO = '04'.
- Regla: PKG_OPERACION.PRC_VALIDA_MANUAL('N', :GLOBAL.NOVEDAD_AUMENTO, :DVA_NMRO_SLCTUD, :DVA_NMRO_PLZA, :DVA_CLSE_PLZA, :DVA_RAM_CDGO, :AMS.AMS_CDGO_AMPRO, FECHA_AUMENTO, CERTIFICADO, :VSN_CNCPTO_VLOR, :DRV_VLOR_AVSDO, :PARAMETER.P_CODIGO_COMPAÑIA, :PARAMETER.P_CODIGO_SUCURSAL, :AMS.TPO_AMPRO, RECHAZO, MENSAJE, :PARAMETER.P_CODIGO_MODULO, :PARAMETER.P_CODIGO_USUARIO, V_MENSAJE, 0, 'N', ..., 'S', NULL, NULL)
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Llamada a PKG_OPERACION.PRC_VALIDA_MANUAL con 28 parámetros posicionales (literales 'N','S',0 de significado no visible, H-... obs. B-11). Sucursal, compañía, módulo y usuario deben ser parámetros configurables.

### RN-NEW-09 (directa, estado, F13)
- Descripción: El código de novedad de aumento de valor asegurado es fijo '04' (GLOBAL.NOVEDAD_AUMENTO, asignado en WHEN-NEW-FORM-INSTANCE). Coincide con REN_TPO_NVDAD = '04' en TRAER_ULTIMO_AUMENTO.
- Regla: :GLOBAL.NOVEDAD_AUMENTO := '04'
- Mensaje: -
- Tablas: -
- Origen: WHEN-NEW-FORM-INSTANCE (fmt:L913)
- Nota del clasificador: Código de novedad de aumento fijo '04'; debe ser parámetro configurable.

### RN-NEW-11 (adaptada, integracion, F13)
- Descripción: CORRECCIÓN: en la forma el parámetro OUT MENSAJE1 de PR_CAMBIO_SEGURO nunca se asignaba, así que el llamador (DRV_VLOR_AVSDO) recibía siempre NULL e igualaba constituido y asegurado al avisado incluso cuando el cambio de seguro había sido rechazado con tipo 'E'. En este paquete el cambio de seguro devuelve su resultado al llamador.
- Regla: El cambio de seguro devuelve su resultado: éxito, o error con mensaje (rechazo tipo 'E' de PRC_VALIDA_MANUAL, R-G1-021, u otro mensaje de error). Si termina con error, no se igualan el valor constituido y el asegurado al avisado (R-G1-006) y la operación devuelve ese error. Solo si termina sin error se iguala, como hace la forma en el caso feliz.
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO | WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) (fmt:L11818-L11948)
- Nota del clasificador: DA-05: corrección decidida por el aprobador. El resultado del cambio de seguro condiciona la igualación de constituido y asegurado; la forma igualaba siempre.

### RN-NEW-21 (directa, estado, F14)
- Descripción: Cada período se liquida solo si tiene fecha desde y valor mayor que cero: período 1 con DRV_FCHA_DSDE1 no nula y DRV_VLOR1 > 0; período 2 con DRV_FCHA_DSDE2 no nula y DRV_VLOR2 > 0.
- Regla: IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 ... IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0
- Mensaje: -
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: Cada período se liquida solo con fecha desde no nula y valor > 0.

## Código fuente de la forma citado por las reglas

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7379-L7533 | WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO)
DECLARE
N_ALERTA NUMBER;
MENSAJE VARCHAR2(1000);
BEGIN
BEGIN
 SELECT VPR_TPO_VLOR
   INTO :VPR_TPO_VLOR
   FROM VLRES_PRDCTO
  WHERE VPR_RAM_CDGO = :SNA_RAM_CDGO
    AND VPR_CDGO     = :VSN_CNCPTO_VLOR;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    MOSTRAR_MENSAJE('Error consultando el tipo del concepto.','E', FALSE);
END;
--DRV_VLOR_AVSDO
IF :VPR_TPO_VLOR = 'S' AND :SYSTEM.RECORD_STATUS IN ('QUERY') AND (:ANT_VLOR_AVSDO !=:DRV_VLOR_AVSDO) AND :ANT_VLOR_AVSDO IS NOT NULL THEN 
  :DRV_VLOR_AVSDO := :ANT_VLOR_AVSDO;
  MOSTRAR_MENSAJE('El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado','E',TRUE);
ELSE
 IF :GLOBAL.GENERA   = 'N' THEN  
  IF :VSN.DRV_VLOR_AVSDO *:VSN_PRDOS <> :AMS.SVE_VSN_VLOR_AVSDO  THEN
       BEGIN
--          IF :DRV_VLOR_AVSDO <  :DRV_VLOR_CNSTTDO THEN
          IF :DRV_VLOR_AVSDO <  :DRV_ASGRDO THEN
           IF :GLOBAL.ADICIONALES = 'N' THEN
/*POR DECISION DE LA COMPAÑIA DEBE ACTUALIZAR SIEMPRE EL SEGURO DE ARRENDAMIENTO*/
--             SET_ALERT_PROPERTY('MSG_PREGUNTA',ALERT_MESSAGE_TEXT,
--                         'Desea Actualizar el Valor Asegurado?');
--             N_ALERTA := SHOW_ALERT('MSG_PRECAUCION');
               N_ALERTA := ALERT_BUTTON1;
             IF N_ALERTA = ALERT_BUTTON1 THEN                
               IF :DRV_VLOR_AVSDO < :DRV_ASGRDO THEN
                 SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'Actualizará el valor asegurado a un menor valor del que estaba.');
                 N_ALERTA := SHOW_ALERT('MSG_PRECAUCION');
                 N_ALERTA := ALERT_BUTTON1;
                 IF N_ALERTA = ALERT_BUTTON2 THEN                
                   NULL;
                 ELSE
                    PR_CAMBIO_SEGURO(MENSAJE); 
                    IF MENSAJE IS NULL THEN  
                      :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :VSN_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :DRV_ASGRDO := :DRV_VLOR_AVSDO;
                      BEGIN
                        :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                        :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);

                        :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
    
                        :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                      END;
--                    ELSE
--                      MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
                    END IF;
                 END IF;
             ELSE
                    PR_CAMBIO_SEGURO(MENSAJE); 
                    IF MENSAJE IS NOT NULL THEN  
                      :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :DRV_ASGRDO :=:DRV_VLOR_AVSDO;
                      BEGIN
                        :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                        :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);

                        :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
    
                        :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                      END;
                    END IF;
             END IF;
            ELSE
            /* SE ADICIONO ESTA PARTE DEL ELSE*/
		:DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                   BEGIN
                     :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                     :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
                      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);

                     :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
                     nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
    
                     :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
                     nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                   END;
               END IF; 
            END IF;
           ELSE
MOSTRAR_MENSAJE('El valor que esta ingresando es mayor al valor asegurado.','I',FALSE);
               IF :DRV_VLOR_AVSDO >  :DRV_VLOR_CNSTTDO THEN
                 IF :VPR_VLOR_BSE IS NULL AND  :VPR_TPO_VLOR = 'S' THEN
                    MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '||
                                     :DSP_DSCRPCION ,'E',TRUE);
                 END IF; 
               END IF;
           END IF; 
       END;
         /* Calcula las sumas a nivel de amparo, siniestro y deuda */
       BEGIN
          :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
          :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
          nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
          nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
          :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
          :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
          END IF;
       END;
   END IF;

/* SI ESTAN ACTUALIZANDO EL VALOR AVISADO DEBE ACTUALIZAR DESDE LA FECHA DE INGRESO O DESDE LA FECHA DE MORA*/
  IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND  :ANT_VLOR_AVSDO != :DRV_VLOR_AVSDO THEN
   BEGIN
     SELECT RVI_FCHA_DSDE_ACTUAL INTO :DRV_FCHA_DSDE1
       FROM RSGOS_VGNTES
      WHERE RVI_NMRO_ITEM = :SNA_NMRO_ITEM
        AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA
        AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA
        AND RVI_RAM_CDGO  = :SNA_RAM_CDGO;
   EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MOSTRAR_MENSAJE('NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO','E',FALSE);
   END;
   IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN
     :DRV_FCHA_DSDE1 := :DVA_FCHA_MRA;
   END IF;
  -- IF :GLOBAL.VLDO = 'N' THEN
    :DRV_FCHA_HSTA1 := ADD_MONTHS(:DRV_FCHA_DSDE1,:VSN_PRDOS)-1;
     MOSTRAR_MENSAJE('cambio la fecha hasta','E',true);
    :DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO;
  -- END IF; 
  END IF;
  END IF;   
END IF;

IF :VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN
	MOSTRAR_MENSAJE('No puede ingresar la recuperación en cero','E',TRUE);
END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L11818-L11948 | PR_CAMBIO_SEGURO
PROCEDURE PR_CAMBIO_SEGURO(MENSAJE1 OUT VARCHAR2) IS

 RECHAZO       VARCHAR2(3);
 TIPO          VARCHAR2(2);
 DESCRIPCION   VARCHAR2(1000);
 MENSAJE       VARCHAR2(2000):=NULL;
 CERTIFICADO   NUMBER;  
 N             NUMBER;
 ENTRO         NUMBER;
 FECHA         VARCHAR2(20);
 FECHA_AUMENTO DATE;
 V_PERIODO     VARCHAR2(6);
 V_MENSAJE     VARCHAR2(1000);

BEGIN
	-- GGM. 13/03/2012 PAGOS ANTICIPADOS
	BEGIN
	  V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO);
	EXCEPTION
		WHEN OTHERS THEN
	    MOSTRAR_MENSAJE('Error en la consulta del periodo..'||sqlerrm,'E',TRUE);
	END;
  /* LA FECHA SE CALCULA ASI PARA QUE DEJE HACER UN AUMENTO EN EL MISMO MES POR SI SE HIZO EN OPERACION */
  /* E INDEMNNIZACIONES VA A CORREGIR EL AUMENTO*/
  FECHA := TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 12:01:06';
  FECHA_AUMENTO := TO_DATE(FECHA,'DD/MM/YYYY H24:MI:SS');
  IF :VSN.DRV_VLOR_AVSDO = 0 THEN
    MOSTRAR_MENSAJE('El Valor Avisado no puede ser cero.','E',TRUE);
  ELSE
    ENTRO := 0;
    PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                  :GLOBAL.NOVEDAD_AUMENTO,
                  :DVA_NMRO_SLCTUD,
                  :DVA_NMRO_PLZA,
                  :DVA_CLSE_PLZA,
                  :DVA_RAM_CDGO,
                  :AMS.AMS_CDGO_AMPRO,
                  FECHA_AUMENTO,
                  CERTIFICADO,
                  :VSN_CNCPTO_VLOR,
                  :DRV_VLOR_AVSDO,
                  :PARAMETER.P_CODIGO_COMPAÑIA,
                  :PARAMETER.P_CODIGO_SUCURSAL,
                  :AMS.TPO_AMPRO,
                  RECHAZO,
                  MENSAJE,
                  :PARAMETER.P_CODIGO_MODULO,
                  :PARAMETER.P_CODIGO_USUARIO,
                  V_MENSAJE,
                  0,
                  'N',
                  PKG_OPERACION.FUN_DESTINO_SOLICITUD(:DVA_NMRO_SLCTUD),
                  PKG_OPERACION.FUN_DIVISION_DIRECCION(:DVA_NMRO_SLCTUD),'S',NULL,NULL);
    IF RECHAZO IS NOT NULL THEN
      BEGIN
        SELECT RCN_TPO_CDGO, RCN_DSCRPCION 
          INTO TIPO,DESCRIPCION
          FROM RCHZOS_NVDDES
         WHERE RCN_CDGO = RECHAZO
           AND RCN_RAM_CDGO = :SNA_RAM_CDGO;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
	    END;
      IF TIPO = 'E' THEN
        MOSTRAR_MENSAJE('No se puede realizar el aumento al seguro. '||DESCRIPCION,'E',FALSE);
        MENSAJE := 'ERROR';
      ELSE
        MENSAJE := NULL;
        IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          PKG_OPERACION.PRC_NOVEDADES(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO,
                    :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,
                    FECHA_AUMENTO,:AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_ASGRDO,
                    CERTIFICADO,:DRV_VLOR_AVSDO,:GLOBAL.NOVEDAD_AUMENTO,ENTRO,
                    :PARAMETER.P_CODIGO_MODULO,MENSAJE,:PARAMETER.P_CODIGO_USUARIO,
                    'NO','SI',V_PERIODO,NULL,NULL,'N');
        ELSE
          PKG_OPERACION.PRC_NOVEDADES(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO,
                    :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,
                    FECHA_AUMENTO,:AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,
                    :DRV_VLOR_CNSTTDO,CERTIFICADO,:DRV_VLOR_AVSDO,:GLOBAL.NOVEDAD_AUMENTO,
                    ENTRO,:PARAMETER.P_CODIGO_MODULO,MENSAJE,:PARAMETER.P_CODIGO_USUARIO,
                    'NO','SI',V_PERIODO,NULL,NULL,'N');
        END IF;
        IF ENTRO = 0 THEN
          insertar_auditoria('RSGOS_VGNTES_NVDDES',to_char(sysdate), :AMS.AMS_CDGO_AMPRO,
                             :DVA_RAM_CDGO,TO_CHAR(:DVA_NMRO_SLCTUD),TO_CHAR(:DVA_NMRO_PLZA),
                             :GLOBAL.NOVEDAD_AUMENTO,NULL,NULL,NULL,NULL,'RIVN_VLOR_DFRNCIA',
                             TO_CHAR(:DRV_VLOR_CNSTTDO),TO_CHAR(:DRV_VLOR_AVSDO),
                             :PARAMETER.P_CODIGO_MODULO,:PARAMETER.P_CODIGO_USUARIO,
                             SYSDATE,'Pasa el límite permitido',MENSAJE);
        END IF;
        ENTRO := 1;
        RECHAZO := NULL;
      END IF;
    ELSE 
      BEGIN 
        IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          PKG_OPERACION.PRC_NOVEDADES(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO,
                    :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,FECHA_AUMENTO,
                    :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_ASGRDO,CERTIFICADO,
                    :DRV_VLOR_AVSDO,:GLOBAL.NOVEDAD_AUMENTO,ENTRO,:PARAMETER.P_CODIGO_MODULO,
                    MENSAJE,:PARAMETER.P_CODIGO_USUARIO,'NO','SI',V_PERIODO,NULL,NULL,'N');
        ELSE
          PKG_OPERACION.PRC_NOVEDADES(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO,
                    :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,FECHA_AUMENTO,
                    :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_VLOR_CNSTTDO,CERTIFICADO,
                    :DRV_VLOR_AVSDO,:GLOBAL.NOVEDAD_AUMENTO,ENTRO,:PARAMETER.P_CODIGO_MODULO,
                    MENSAJE,:PARAMETER.P_CODIGO_USUARIO,'NO','SI',V_PERIODO,NULL,NULL,'N');
        END IF;
      EXCEPTION 
        WHEN OTHERS THEN 
          MOSTRAR_MENSAJE(MENSAJE||SQLERRM, 'E', FALSE); 
      END;
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      ELSE
        IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          PR_CORREGIR_LIQ_AUMENTOS(:DVA_NMRO_SLCTUD,:DVA_RAM_CDGO,:DVA_NMRO_PLZA,
                                   :DVA_CLSE_PLZA,:AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,
                                   :DRV_VLOR_AVSDO,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,
                                   MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
          END IF;
        END IF;
      END IF;
    END IF;
  END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13793-L13914 | PR_CORREGIR_LIQ_AUMENTOS
PROCEDURE PR_CORREGIR_LIQ_AUMENTOS(SOLICITUD   IN NUMBER,
                                   RAMO        IN VARCHAR2,
                                   POLIZA      IN NUMBER, 
                                   CLASE       IN VARCHAR2,
                                   AMPARO      IN VARCHAR2,
                                   CONCEPTO    IN VARCHAR2,
                                   NUEVO_VALOR IN NUMBER,
                                   FCHA_DSDE   IN DATE,
                                   USUARIO     IN VARCHAR2,
                                   MENSAJE     IN OUT VARCHAR2) IS
                                   
/* Vamos a hacer la correccion para canon, mientras lo trabajamos generico */
--   FCHA_DSDE    DATE;
   FCHA_AVSO    DATE; 
   FCHA_PGO     DATE; 
   FCHA_HSTA    DATE;
   VALOR_NUEVO  NUMBER(18,2);
   VALOR_ANTER  NUMBER(18,2);
   VLOR         NUMBER(18,2);
   DIAS         NUMBER(4);
   CNCPTO_VLOR  VARCHAR2(4);
   RAM_CDGO     VARCHAR2(2);
   CDGO_AMPRO   VARCHAR2(2);
   PRDO         VARCHAR2(6);
   PERIODO	NUMBER(5);
   MENSAJE2      VARCHAR2(50);
   
   CURSOR C_LQDCNES_DTLLE(P_FCHA_DSDE DATE)IS
     SELECT LQT_NMRO_SLCTUD,LQT_TPO_LQDCION,LQT_PRDO,LQT_SERIE,LQT_FCHA_DSDE,LQT_FCHA_HSTA,
            LQT_NMRO_DIAS,LQT_ESTDO_LQDCION,LQT_USER,LQT_FCHA_MDFCCION,LQT_FCHA_MRA,LQT_NMRO_SNSTRO,     
            LQT_RAM_CDGO,VLQ_NMRO_SLCTUD,VLQ_TPO_LQDCION,VLQ_PRDO,VLQ_SERIE,VLQ_RAM_CDGO,VLQ_CDGO_AMPRO, 
            VLQ_CNCPTO_VLOR,VLQ_USER,VLQ_VLOR,VLQ_VLOR_ORGNAL,VLQ_FCHA_MDFCCION,VLQ_ORGEN,VLQ_DSCRPCION              
     FROM LQDCNES_DTLLE,VLRES_LQDCION
    WHERE LQT_NMRO_SLCTUD = SOLICITUD
      AND LQT_FCHA_HSTA   >= P_FCHA_DSDE
      AND VLQ_NMRO_SLCTUD  = LQT_NMRO_SLCTUD
      AND VLQ_TPO_LQDCION  = LQT_TPO_LQDCION
      AND VLQ_PRDO         = LQT_PRDO
      AND VLQ_SERIE        = LQT_SERIE
      AND VLQ_RAM_CDGO     = LQT_RAM_CDGO
      AND VLQ_CDGO_AMPRO   = '01'
      AND VLQ_CNCPTO_VLOR  = '01'
      AND VLQ_ORGEN       <> 'A';

P_LQDCNES_DTLLE  C_LQDCNES_DTLLE%ROWTYPE;      
  
BEGIN
   SELECT SYSDATE INTO FCHA_AVSO FROM DUAL;
   FCHA_AVSO  := SYSDATE;
   CNCPTO_VLOR := CONCEPTO;
   CDGO_AMPRO  := AMPARO;
   RAM_CDGO    := RAMO;
   VALOR_NUEVO := NUEVO_VALOR/30;
   -- GGM. 13/03/2012 PAGOS ANTICIPADOS
   --FCHA_PGO := FU_BUSCAR_PROX_FECHA_PAGO(FCHA_AVSO,POLIZA,CLASE,RAM_CDGO,MENSAJE2,PRDO);
   BEGIN
     FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
   EXCEPTION
   	 WHEN OTHERS THEN
   	   MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
   END;
   IF FCHA_PGO IS NULL THEN 
   	 MOSTRAR_MENSAJE('No encontro fecha de pago.'||sqlerrm,'e',true);
   ELSE
      OPEN C_LQDCNES_DTLLE(FCHA_DSDE); 
      LOOP
          FETCH  C_LQDCNES_DTLLE INTO P_LQDCNES_DTLLE;
          IF C_LQDCNES_DTLLE%NOTFOUND THEN 
             EXIT;
          END IF;
          VALOR_ANTER := P_LQDCNES_DTLLE.VLQ_VLOR_ORGNAL;
          VLOR        := VALOR_NUEVO - VALOR_ANTER; 
          FCHA_HSTA := P_LQDCNES_DTLLE.LQT_FCHA_HSTA;
          IF VLOR <> 0 THEN 
            DIAS:= FU_RESTA_MES30(FCHA_HSTA,P_LQDCNES_DTLLE.LQT_FCHA_DSDE,MENSAJE); 
          	-- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
            -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
      	    IF P_LQDCNES_DTLLE.LQT_FCHA_DSDE < P_LQDCNES_DTLLE.LQT_FCHA_MRA THEN
      		    MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..','E',TRUE);
      	    END IF;
      	    BEGIN
--mostrar_mensaje(' 5   '||P_LQDCNES_DTLLE.LQT_FCHA_DSDE||' '||P_LQDCNES_DTLLE.LQT_FCHA_HSTA||' '||DIAS,'i',false);          	    	
             INSERTA_CONCEPTO_LIQUIDACION(SOLICITUD,PRDO ,P_LQDCNES_DTLLE.LQT_NMRO_SNSTRO,
                  P_LQDCNES_DTLLE.LQT_FCHA_DSDE,P_LQDCNES_DTLLE.LQT_FCHA_HSTA,P_LQDCNES_DTLLE.LQT_TPO_LQDCION
                  ,USUARIO,DIAS,P_LQDCNES_DTLLE.LQT_FCHA_MRA,
                   RAM_CDGO,P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO,P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR,
                   VLOR,0,'A',FCHA_PGO,MENSAJE);
             IF MENSAJE IS NOT NULL THEN
                RETURN;
             END IF;
           EXCEPTION
              WHEN OTHERS THEN
                 MENSAJE:='Error cambiando la liquidacion actual.';
                 RETURN;
           END;
             IF SQL%NOTFOUND THEN
                MENSAJE:='No se pudo Insertar el Valor Adicional en la Liquidacion ';
             ELSE
                UPDATE  VLRES_LQDCION 
                   SET  VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR
                  WHERE VLQ_NMRO_SLCTUD = P_LQDCNES_DTLLE.VLQ_NMRO_SLCTUD      
                    AND VLQ_TPO_LQDCION = P_LQDCNES_DTLLE.VLQ_TPO_LQDCION       
                    AND VLQ_PRDO        = P_LQDCNES_DTLLE.VLQ_PRDO       
                    AND VLQ_SERIE       = P_LQDCNES_DTLLE.VLQ_SERIE        
                    AND VLQ_RAM_CDGO    = P_LQDCNES_DTLLE.VLQ_RAM_CDGO        
                    AND VLQ_CDGO_AMPRO  = P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO       
                    AND VLQ_CNCPTO_VLOR = P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR;
                IF SQL%NOTFOUND THEN
                    MENSAJE:='No se pudo Actualizar el Valor Original en la Liquidacion Anterior';
                END IF; 
             END IF;
--          ELSE
--             MENSAJE := 'El Valor Actual es igual al Anterior'; 
          END IF; 
          IF MENSAJE IS NOT NULL THEN 
             EXIT;
          END IF;
      END LOOP;
      CLOSE C_LQDCNES_DTLLE;
   END IF; 
END ; 

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10901-L11516 | PR_ENVIA_LIQUIDACION
PROCEDURE PR_ENVIA_LIQUIDACION IS

BEGIN
  DECLARE
    MENSAJE           VARCHAR2(100);
    MENOR_VLOR        NUMBER(18, 2);
    DEDUCIBLE         NUMBER(18, 2);
    TPO_LQDCION       VARCHAR2(4);
    DESDE             DATE;

  BEGIN
    TPO_LQDCION := '04';									 													 
    
    IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN
      :VSN.DRV_VLOR1 := :VSN.DRV_VLOR1 + :VSN.DRV_VLOR2;
      :VSN.DRV_VLOR2 := 0;
      :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 + :VSN.DRV_DIAS2;
      IF :GLOBAL.VLDO = 'N' THEN 
	      IF TO_CHAR(:DVA_FCHA_MRA, 'DD') = '01' THEN
	        :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2;
	      ELSE
	        IF :VSN.DRV_FCHA_DSDE1 != :VSN.DRV_FCHA_DSDE2 THEN
	          IF :VSN.DRV_FCHA_HSTA2 < :VSN.DRV_FCHA_DSDE1 THEN
	            :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2;
	          ELSE
	            :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA2;
	          END IF;
	        END IF;
	      END IF;
	    END IF;  
      :VSN.DRV_FCHA_HSTA2 := NULL;
      :VSN.DRV_FCHA_DSDE2 := NULL;
    END IF;
   
    -- Se incluye la validación para los fraccionados porque estaba tomado 59 dias. Pruebas pagos anticipados GGM. 04/02/2013
    -- Lo reportaron para los siniestros fraccionados
    IF :VSN.DRV_DIAS1 = 30 AND :VSN.DRV_DIAS2 = 0 AND
       :VSN.DRV_FCHA_HSTA1 - :VSN.DRV_FCHA_DSDE1 > 30 THEN
      IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN
        :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA1 - 1;
      END IF;
    END IF;
    
    --UP_VLDAR_RGSTRO_SNSTRO;
    
 /*   IF :GLOBAL.VLDO = 'S' THEN
    	:DRV_FCHA_HSTA1    := TRUNC(LAST_DAY(:DVA_FCHA_MRA));
    	:VSN.DRV_DIAS1 		:= (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1;			
    END IF;	*/

    IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN
      IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN
        IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
          MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR1;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE1;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                           :DRV_FCHA_DSDE1,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE1;
            ELSE
              IF :DRV_FCHA_HSTA1 < ADD_MONTHS(:DRV_FCHA_DSDE1, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE1, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE1;
              END IF;
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, DESDE, MENSAJE);
            END IF;
          ELSE
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            DESDE      := :DRV_FCHA_DSDE1;
          END IF;
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días','E', TRUE);
          END IF;
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
         
          --Se espera respuesta para saber si se quita esta condición
          /*IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/


					--mostrar_mensaje(' 1  '||DESDE||' '||:DRV_FCHA_HSTA1||' '||:DRV_DIAS1,'i',false);  
    	        
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA1,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS1,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
        
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
        
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E', TRUE);
        END IF;
      END IF;
      IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0 THEN
        IF :VSN.DRV_VLOR2 >= :VSN.DRV_VLOR_AVSDO THEN
          MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR2;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA2 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA2 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                           :DRV_FCHA_DSDE2,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE2;
            ELSE
              IF :DRV_FCHA_HSTA2 < ADD_MONTHS(:DRV_FCHA_DSDE2, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE2, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE2;
              END IF;
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2, DESDE, MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
            END IF;
          ELSE
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          END IF;
        
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
        
          --         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días','E',TRUE);
          END IF;
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
         /* IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/
--mostrar_mensaje('21  '||DESDE||' '||:DRV_FCHA_HSTA2||' '||:DRV_DIAS2,'i',false);              
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA2,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS2,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
        
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro', 'E', TRUE);
        END IF;
      END IF;
    ELSE
      IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN
        IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
          IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN
            MENOR_VLOR := :VSN.DRV_VLOR1;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          END IF;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR1;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE1;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                           :DRV_FCHA_DSDE1,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE1;
            ELSE
              IF :DRV_FCHA_HSTA1 < ADD_MONTHS(:DRV_FCHA_DSDE1, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE1, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE1;
              END IF;
            
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, DESDE, MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
            END IF;
          ELSE
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE1;
          END IF;
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
        
          --         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;
      
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días', 'E', TRUE);
          END IF;
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
          /*IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/
          -- MANTIS 42975 GGM 26/02/2015
          IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S' THEN
          	IF TO_CHAR(:DVA_FCHA_MRA,'DD') IN ('29') THEN
          		:DRV_FCHA_HSTA1 := :DRV_FCHA_HSTA1 + 1;
          	ELSIF TO_CHAR(:DVA_FCHA_MRA,'DD') = '30' THEN
          	   :DRV_DIAS1 := :DRV_DIAS1 + 1;
            END IF;
          END IF;
--mostrar_mensaje(' 3  '||DESDE||' '||:DRV_FCHA_HSTA1||' '||:DRV_DIAS1,'i',false); 
    	             
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA1,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS1,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
        
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E', TRUE);
        END IF;
      END IF;
    
      --RE OJO DAP. SOLO PARA LOS QUE SON RETIRADOS Y ADEMAS FGRACCIONADOS.
      IF :VSN.DRV_FCHA_DSDE2 IS NULL AND
         TO_CHAR(:DVA_FCHA_MRA, 'DD') <> '01' AND :GLOBAL.RETIRO = 'S' THEN
        :VSN.DRV_FCHA_DSDE2 := :DVA_FCHA_MRA;
        BEGIN
          :VSN.DRV_FCHA_HSTA2 := FECHA_RETIRO_SEG(:DVA_NMRO_SLCTUD,
                                                  :DVA_NMRO_PLZA,
                                                  :DVA_CLSE_PLZA,
                                                  :DVA_RAM_CDGO,
                                                  '01') - 1;
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo ' || SQLERRM,'e',TRUE);
        END;
      END IF; --HASTA AQUI DAP. REOJO.
      
      -- SEGUN MANTIS 1982 - PARA LA SOLICITUD 4477859 CUMPLE LOS 3 IFS Y ASIGNA MENOR_VLOR := :VSN.DRV_VLOR1 QUE ES 398338
      -- PERO LO CORRECTO ES QUE ASIGNE MENOR_VLOR := :VSN.DRV_VLOR2 QUE SON 408718 QUE ES EL VALOR DE JUNIO
      -- Y DEJA AMBAS LIQUIDACIONES CON EL MISMO VALOR, SE VALIDA QUE SI :VSN.DRV_VLOR1 ES MENOR A :VSN.DRV_VLOR2 TOME EL VALOR DE :VSN.DRV_VLOR2 
      -- DE LO CONTRARIO QUE TOME EL VALOR :VSN.DRV_VLOR1     -- 11/11/2011  G.G.M.
  
      IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0 THEN
        IF :VSN.DRV_VLOR2 >= :VSN.DRV_VLOR_AVSDO THEN
          IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN
          	-- Cambio Mantis 1982
          	IF :VSN.DRV_VLOR1 < :VSN.DRV_VLOR2 THEN
              MENOR_VLOR := :VSN.DRV_VLOR2;
            ELSE
              MENOR_VLOR := :VSN.DRV_VLOR1;
            END IF; 
            --  MENOR_VLOR := :VSN.DRV_VLOR1;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          END IF;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR2;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA2 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA2 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                           :DRV_FCHA_DSDE2,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE2;
            ELSE
              IF :DRV_FCHA_HSTA2 < ADD_MONTHS(:DRV_FCHA_DSDE2, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE2, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE2;
              END IF;
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2, DESDE, MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
            END IF;
          ELSE
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          END IF;
        
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
        
          --         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;

        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;    
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días', 'E', TRUE);
          END IF;
        
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PERO NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
          /*IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/
          BEGIN   
            -- MANTIS 42975 GGM 26/02/2016
          IF TO_CHAR(:DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA2) = 'S' THEN 
          	IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '29' THEN     	
          	  :DRV_DIAS2 := :DRV_DIAS2 - 1;
          	END IF;
          END IF;
--mostrar_mensaje(' 4  '||DESDE||' '||:DRV_FCHA_HSTA2||' '||:DRV_DIAS2,'i',false);              
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA2,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS2,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
          EXCEPTION
          	WHEN OTHERS THEN
          	  MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
          END;
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E', TRUE);
        
        END IF;
      END IF;
    END IF;
  END;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14214-L14495 | PR_CAMBIA_LIQUIDACION
PROCEDURE PR_CAMBIA_LIQUIDACION IS



BEGIN
 DECLARE MENSAJE VARCHAR2(100);
         MENOR_VLOR      NUMBER(18,2); 
         DEDUCIBLE       NUMBER(18,2);
         TPO_LQDCION     VARCHAR2(4);
     
 BEGIN
-- 12/04/2012 MANTIS NO. 5973 Y 6400
 BEGIN
  DELETE VLRES_LQDCION
   WHERE VLQ_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM
     --AND VLQ_TPO_LQDCION = '04'
     AND VLQ_PRDO        = :SNA_PRDO
    -- AND VLQ_SERIE       in (1,2)
     AND VLQ_RAM_CDGO    = :SNA.SNA_RAM_CDGO
     AND VLQ_CDGO_AMPRO  = :AMS.AMS_CDGO_AMPRO
     AND VLQ_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR
     AND EXISTS (SELECT * FROM LQDCNES_DTLLE
                   WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
                     AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
                     AND LQT_PRDO = VLQ_PRDO
                     AND LQT_SERIE = VLQ_SERIE
                     AND LQT_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO
                     AND LQT_ESTDO_LQDCION = '01');
 EXCEPTION
   WHEN OTHERS THEN
     MOSTRAR_MENSAJE('Error borrando los valores de las liquidaciones.','E',TRUE);
 END;
 BEGIN
  DELETE LQDCNES_DTLLE
   WHERE LQT_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM
   -- AND LQT_TPO_LQDCION = '04'
     AND LQT_PRDO        = :SNA_PRDO
   --  AND LQT_SERIE       in (1,2)
     AND LQT_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO;
 EXCEPTION
   WHEN OTHERS THEN
--     MOSTRAR_MENSAJE('Error borrando los detalles de las liquidaciones.','E',TRUE);
    NULL;
 END;
 BEGIN
  DELETE LQDCNES
   WHERE LQD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM
     AND LQD_TPO_LQDCION = '04'
     AND LQD_PRDO        = :SNA_PRDO;
 EXCEPTION
   WHEN OTHERS THEN
--     MOSTRAR_MENSAJE('Error borrando las liquidaciones.','E',TRUE);
    NULL;
 END;

TPO_LQDCION := '04';
   :VSN.DRV_VLOR1         := :VSN.DRV_VLOR_AVSDO*:VSN_PRDOS;
   :VSN.DRV_VLOR2         := 0;
   :VSN.DRV_DIAS1	  := :VSN_PRDOS*30;

   IF :VSN.DRV_VLOR1      =    :VSN.DRV_VLOR2 THEN
      :VSN.DRV_VLOR1      :=   :VSN.DRV_VLOR1 + :VSN.DRV_VLOR2 ;
      :VSN.DRV_VLOR2      :=   0;
      :VSN.DRV_FCHA_HSTA1 :=   :VSN.DRV_FCHA_HSTA2;
      :VSN.DRV_FCHA_HSTA2 :=   NULL;
      :VSN.DRV_FCHA_DSDE2  :=   NULL;
   END IF;
  IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN
   IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN 
      IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN 
         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR1;
      END IF;
      IF :TAP_TPO_TSA = 'M'THEN
         MENOR_VLOR  := MENOR_VLOR /30;
         IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION ;
            :DRV_DIAS1      := FU_RESTA_MES30(:DRV_FCHA_HSTA1,:DRV_FCHA_DSDE1,MENSAJE);   
         END IF;
      ELSIF :TAP_TPO_TSA = 'U' THEN
      IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN 
         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR1;
      END IF;
         :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
      END IF;
      DEDUCIBLE   :=  DEDUCIBLES(:SNA.SNA_NMRO_ITEM,:SNA.SNA_NMRO_PLZA,:AMS.AMS_CDGO_AMPRO,
                      :SNA.SNA_CLSE_PLZA,MENOR_VLOR,:PARAMETER.P_CODIGO_SUCURSAL,
		      :PARAMETER.P_CODIGO_COMPAÑIA,:SNA.SNA_RAM_CDGO,:SNA_FCHA_AVSO,NULL,MENSAJE);
      IF MENSAJE IS NOT NULL THEN
         MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      END IF;
      MENOR_VLOR :=  MENOR_VLOR - DEDUCIBLE;
      IF MENOR_VLOR > 0 THEN
      	-- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
        -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
      	IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN
      	  MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..','E',TRUE);
      	END IF;
--mostrar_mensaje(' 6   '||:DRV_FCHA_DSDE1||' '||:DRV_FCHA_HSTA1||' '||:DRV_DIAS1,'i',false);        	
        INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,:SNA_PRDO,:SNA_NMRO_SNSTRO,:DRV_FCHA_DSDE1,
                                       :DRV_FCHA_HSTA1,TPO_LQDCION,:PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS1,:DVA_FCHA_MRA,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,MENOR_VLOR,MENOR_VLOR,'G', :SNA_FCHA_PGO, MENSAJE);
        IF MENSAJE IS NOT NULL THEN 
           MOSTRAR_MENSAJE('No se Realizo la Liquidacion ','E',TRUE );
        END IF; 


        INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM, :DVA_FCHA_MRA, :SNA_RAM_CDGO, :SNA_NMRO_SNSTRO,
				 :AMS_CDGO_AMPRO, :PARAMETER.P_CODIGO_USUARIO, :VSN_CNCPTO_VLOR,DEDUCIBLE);
      END IF;

   END IF;
   IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0 THEN 
      IF :VSN.DRV_VLOR2 >= :VSN.DRV_VLOR_AVSDO THEN 
          MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR2;
      END IF;
      IF :TAP_TPO_TSA = 'M'THEN
          MENOR_VLOR  := MENOR_VLOR /30;
         IF :DRV_FCHA_HSTA2 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA2 := :DVA_FCHA_DSCPCION ;
            :DRV_DIAS2      := FU_RESTA_MES30(:DRV_FCHA_HSTA2,:DRV_FCHA_DSDE2,MENSAJE);   
         END IF;
      ELSIF :TAP_TPO_TSA = 'U' THEN
      IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN 
         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR1;
      END IF;

--         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
         :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
      END IF;
      DEDUCIBLE   :=  DEDUCIBLES(:SNA.SNA_NMRO_ITEM,:SNA.SNA_NMRO_PLZA,:AMS.AMS_CDGO_AMPRO,
                      :SNA.SNA_CLSE_PLZA,MENOR_VLOR,:PARAMETER.P_CODIGO_SUCURSAL,
		      :PARAMETER.P_CODIGO_COMPAÑIA,:SNA.SNA_RAM_CDGO,:SNA_FCHA_AVSO,NULL,MENSAJE);
      IF MENSAJE IS NOT NULL THEN
         MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      END IF;
      MENOR_VLOR :=  MENOR_VLOR - DEDUCIBLE;
      IF MENOR_VLOR > 0 THEN
      	-- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
        -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
      	IF :DRV_FCHA_DSDE2 < :DVA_FCHA_MRA THEN
      	  MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..','E',TRUE);
      	END IF;
--mostrar_mensaje(' 7   '||:DRV_FCHA_DSDE2||' '||:DRV_FCHA_HSTA2||' '||:DRV_DIAS2,'i',false);       	
        INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,:SNA_PRDO,:SNA_NMRO_SNSTRO,:DRV_FCHA_DSDE2,
                                       :DRV_FCHA_HSTA2,TPO_LQDCION,:PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS2,:DVA_FCHA_MRA,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,MENOR_VLOR,MENOR_VLOR,'G',:SNA_FCHA_PGO, MENSAJE);
        IF MENSAJE IS NOT NULL THEN 
           MOSTRAR_MENSAJE('No se Realizo la Liquidacion ','E',TRUE );
        END IF;  


        INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM, :DVA_FCHA_MRA, :SNA_RAM_CDGO, :SNA_NMRO_SNSTRO,
				 :AMS_CDGO_AMPRO, :PARAMETER.P_CODIGO_USUARIO, :VSN_CNCPTO_VLOR,DEDUCIBLE);
      END IF;
   END IF;
 ELSE
   IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN 
      IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN 
        IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN
          MENOR_VLOR := :VSN.DRV_VLOR1;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
        END IF;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR1;
      END IF;
--mostrar_mensaje(to_char(menor_vlor),'e',false);
      IF :TAP_TPO_TSA = 'M' THEN
--mostrar_mensaje('mensual','e',false);
          MENOR_VLOR  := MENOR_VLOR /30;
          IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN
             :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION ;
             :DRV_DIAS1      := FU_RESTA_MES30(:DRV_FCHA_HSTA1,:DRV_FCHA_DSDE1,MENSAJE);   
          END IF;
       ELSIF :TAP_TPO_TSA = 'U' THEN
      IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN 
         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR1;
      END IF;

--         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
         :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
      END IF;
--mostrar_mensaje('desde1 no null y vlor1 >0','e',false);
--mostrar_mensaje(to_char(menor_vlor),'e',false);
      DEDUCIBLE   :=  DEDUCIBLES(:SNA.SNA_NMRO_ITEM,:SNA.SNA_NMRO_PLZA,:AMS.AMS_CDGO_AMPRO,
                      :SNA.SNA_CLSE_PLZA,MENOR_VLOR,:PARAMETER.P_CODIGO_SUCURSAL,
		      :PARAMETER.P_CODIGO_COMPAÑIA,:SNA.SNA_RAM_CDGO,:SNA_FCHA_AVSO,NULL,MENSAJE);
      IF MENSAJE IS NOT NULL THEN
         MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      END IF;
      MENOR_VLOR :=  MENOR_VLOR - DEDUCIBLE;
      IF MENOR_VLOR > 0 THEN
      	-- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
        -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
      	IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN
      	  MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..','E',TRUE);
      	END IF;
--mostrar_mensaje(' 8   '||:DRV_FCHA_DSDE1||' '||:DRV_FCHA_HSTA1||' '||:DRV_DIAS1,'i',false);       	
        INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,:SNA_PRDO,:SNA_NMRO_SNSTRO,:DRV_FCHA_DSDE1,
                                       :DRV_FCHA_HSTA1,TPO_LQDCION,:PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS1,:DVA_FCHA_MRA,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,MENOR_VLOR,MENOR_VLOR,'G', :SNA_FCHA_PGO, MENSAJE);
        IF MENSAJE IS NOT NULL THEN 
          MOSTRAR_MENSAJE('No se Realizo la Liquidacion ','E',TRUE );
        END IF; 


        INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM, :DVA_FCHA_MRA, :SNA_RAM_CDGO, :SNA_NMRO_SNSTRO,
				 :AMS_CDGO_AMPRO, :PARAMETER.P_CODIGO_USUARIO, :VSN_CNCPTO_VLOR,DEDUCIBLE);

      END IF;
   END IF;
   IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0 THEN 
      IF :VSN.DRV_VLOR2 >= :VSN.DRV_VLOR_AVSDO THEN 
        IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN
          MENOR_VLOR := :VSN.DRV_VLOR1;
        ELSE
         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
        END IF;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR2;
      END IF;
      IF :TAP_TPO_TSA = 'M'THEN
          MENOR_VLOR  := MENOR_VLOR /30;
         IF :DRV_FCHA_HSTA2 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA2 := :DVA_FCHA_DSCPCION ;
            :DRV_DIAS2      := FU_RESTA_MES30(:DRV_FCHA_HSTA2,:DRV_FCHA_DSDE2,MENSAJE);   
         END IF;
       ELSIF :TAP_TPO_TSA = 'U' THEN
      IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN 
         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
      ELSE 
         MENOR_VLOR := :VSN.DRV_VLOR1;
      END IF;

--         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
         :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
      END IF;
      DEDUCIBLE   :=  DEDUCIBLES(:SNA.SNA_NMRO_ITEM,:SNA.SNA_NMRO_PLZA,:AMS.AMS_CDGO_AMPRO,
                      :SNA.SNA_CLSE_PLZA,MENOR_VLOR,:PARAMETER.P_CODIGO_SUCURSAL,
		      :PARAMETER.P_CODIGO_COMPAÑIA,:SNA.SNA_RAM_CDGO,:SNA_FCHA_AVSO,NULL,MENSAJE);
      IF MENSAJE IS NOT NULL THEN
         MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      END IF;

      MENOR_VLOR :=  MENOR_VLOR - DEDUCIBLE;
      IF MENOR_VLOR > 0 THEN
      	-- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
        -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
      	IF :DRV_FCHA_DSDE2 < :DVA_FCHA_MRA THEN
      	  MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..','E',TRUE);
      	END IF;
--mostrar_mensaje(' 9   '||:DRV_FCHA_DSDE2||' '||:DRV_FCHA_HSTA2||' '||:DRV_DIAS2,'i',false);       	
        INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,:SNA_PRDO,:SNA_NMRO_SNSTRO,:DRV_FCHA_DSDE2,
                                       :DRV_FCHA_HSTA2,TPO_LQDCION,:PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS2,:DVA_FCHA_MRA,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,MENOR_VLOR,MENOR_VLOR,'G',:SNA_FCHA_PGO, MENSAJE);
        IF MENSAJE IS NOT NULL THEN 
           MOSTRAR_MENSAJE('No se Realizo la Liquidacion ','E',TRUE );
        END IF;  


        INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM, :DVA_FCHA_MRA, :SNA_RAM_CDGO, :SNA_NMRO_SNSTRO,
				 :AMS_CDGO_AMPRO, :PARAMETER.P_CODIGO_USUARIO, :VSN_CNCPTO_VLOR,DEDUCIBLE);
       END IF;
   END IF;
 END IF;
  END;
END;

```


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
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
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
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- FU_RESTA_MES30(FECHAFF IN DATE, FECHAII IN DATE, MENSAJE OUT VARCHAR2) RETURN NUMBER
- F_ESBISIESTO(FECHA IN DATE) RETURN VARCHAR2
- INSERTAR_AUDITORIA(TABLA IN VARCHAR2, LLAVE1 IN VARCHAR2, LLAVE2 IN VARCHAR2, LLAVE3 IN VARCHAR2, LLAVE4 IN VARCHAR2, LLAVE5 IN VARCHAR2, LLAVE6 IN VARCHAR2, LLAVE7 IN VARCHAR2, LLAVE8 IN VARCHAR2, LLAVE9 IN VARCHAR2, LLAVE10 IN VARCHAR2, CAMPO IN VARCHAR2, VALOR_ANT IN VARCHAR2, VALOR IN VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, FECHA IN DATE, RAZON IN VARCHAR2, MENSAJE OUT VARCHAR2)
- INSERTA_CONCEPTO_LIQUIDACION(NMRO_SLCTUD IN NUMBER, PRDO IN VARCHAR2, SNSTRO IN NUMBER, DSDE IN DATE, HSTA IN DATE, TPO_LQDCION IN/OUT VARCHAR2, USUARIO IN VARCHAR2, DIAS IN NUMBER, FCHA_MRA IN DATE, RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, CNCPTO_VLOR IN VARCHAR2, VLOR IN NUMBER, VLOR_ORGNAL IN NUMBER, ORGEN IN VARCHAR2, FCHA_PGO IN DATE, MENSAJE OUT VARCHAR2)
