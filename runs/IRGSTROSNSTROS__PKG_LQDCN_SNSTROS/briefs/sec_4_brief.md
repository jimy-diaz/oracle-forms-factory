# Brief de la sección 4: ADMSISA.PKG_LQDCN_SNSTROS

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

### PRC_RESOLVER_RETIRO_PERIODO2(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo solicitudes retiradas (P_RETIRO = S) y fraccionadas. Si no hay periodo 2 y la mora no es dia 01: desde2 = mora y hasta2 = FECHA_RETIRO_SEG(solicitud, poliza, clase, ramo, amparo C_CNF_AMPARO_CANON) menos 1 dia. Un error rechaza con C_ERR_FECHA_RETIRO.
- Reglas: RN-NEW-20
- Llama a: PRC_SET_OK, PRC_SET_ERROR, PRC_LOG

### PRC_APLICAR_TARIFA_PERIODO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Segun la tarifa cargada. M: MENOR_VLOR/30 y hasta1 limitada a la fecha de desocupacion; en modo cambiar recalcula los dias con FU_RESTA_MES30 al recortar, y en los demas casos los dias quedan en VSN_PRDOS por 30 (RN-219-A). U: hasta1 = desde1 y valor igual al menor entre VLOR1 y el avisado, sin dividir (RN-219-B; hallazgos del desde nulo y del periodo 2 con datos del periodo 1 en D-32). Otra tarifa no calcula dias ni desde.
- Reglas: RN-219-A, RN-219-B
- Llama a: PRC_SET_OK, PRC_SET_ERROR

### PRC_CALCULAR_DIAS_PERIODO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Dias con base de mes de 30 usando FU_RESTA_MES30(hasta, desde). Con VSN_PRDOS = 2 el desde es desde1 (RN-220-A). Con P_CAMBIO_FECHA = N y P_RETIRO = S el desde es desde1 (RN-220-B). En esas dos rutas un mensaje de FU_RESTA_MES30 rechaza con C_ERR_CALCULO_DIAS y el llamador revierte la transaccion. Con N y sin retiro, el desde se adelanta un mes si hasta1 < desde1 + 1 mes y el aviso no es A; con P_CAMBIO_FECHA distinto de N el desde es desde1; en esas rutas no se evalua el mensaje (RN-220-C).
- Reglas: RN-220-A, RN-220-B, RN-220-C
- Llama a: PRC_SET_OK, PRC_SET_ERROR

### PRC_REGISTRAR_NOVEDAD_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Registra la novedad con PKG_OPERACION.PRC_NOVEDADES. Con aviso A envia el valor asegurado, en otro caso el constituido mensual anterior (SVE_VLOR_CNSTTDO / SVE_PRDOS, DRV_VLOR_CNSTTDO de la forma, DA-27); el avisado es siempre DRV_VLOR_AVSDO (RN-209). Compania, sucursal y modulo vienen de PLZAS y C_CNF_MODULO; cesion, cobrar y periodo en los literales C_CNF_NV_*. Con rechazo no bloqueante el mensaje se anula antes de la llamada y el resultado no se evalua (RN-NEW-10, D-33). Sin rechazo una excepcion se registra en el log y continua, y luego un mensaje no nulo rechaza con C_ERR_NOVEDAD_AUMENTO (RN-210-A). Deja ENTRO en el contexto. PRC_NOVEDADES hace COMMIT y ROLLBACK propios (D-16).
- Reglas: RN-209, RN-NEW-10, RN-210-A
- Llama a: PRC_SET_OK, PRC_SET_ERROR, PRC_LOG

### PRC_CALCULAR_VALORES_PERSISTIR(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula los valores que se guardan en VLRES_SNSTROS. Con aviso A, avisado y constituido son DRV_VLOR_AVSDO por VSN_PRDOS; si el concepto es de recuperacion (R) el constituido es avisado/VSN_PRDOS. Sin aviso A conserva los calculados en el contexto (RN-NEW-17, parte de calculo).
- Reglas: RN-NEW-17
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
- [sección 4] PRC_RESOLVER_RETIRO_PERIODO2(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 4] PRC_APLICAR_TARIFA_PERIODO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 4] PRC_CALCULAR_DIAS_PERIODO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 4] PRC_REGISTRAR_NOVEDAD_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 4] PRC_CALCULAR_VALORES_PERSISTIR(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)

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
- D-16: PKG_OPERACION.PRC_NOVEDADES hace COMMIT y ROLLBACK sin bandera. Con P_CONFIRMAR FALSE confirmaria o desharia el trabajo pendiente del paquete de registro. PROPUESTA ACEPTADA: Dejar la llamada lo mas tarde posible dentro de PRC_CAMBIAR_SEGURO (despues de todas las validaciones) y pedir a su dueno una bandera de no confirmar. Mientras tanto, avisar a registro de que esa operacion puede confirmar su transaccion.
- D-20: Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban en la pantalla fuera de las funcionalidades F13 y F14. El catalogo solo explica el periodo 1 al cambiar (RN-NEW-05, RN-227-D). Ademas, al generar por la rama no A de PRC_CAMBIAR_LIQUIDACION tambien se necesitan. PROPUESTA ACEPTADA: Recibirlos en T_ENTRADA para generar liquidacion y para cambiar liquidacion cuando el aviso no es A (los valida PRC_VALIDAR_ENTRADA). Si registro no puede calcularlos, definir la regla de calculo en otra corrida.
- D-24: TAP_TPO_PLZA de TRFA_AMPROS_PRDCTO se llena con POL_TPOPLZA, y compania y sucursal con POL_SUC_CIA_CDGO y POL_SUC_CDGO de PLZAS. Los valores M y U de TAP_TPO_TSA no estan confirmados (DA-22). PROPUESTA ACEPTADA: Usar esa correspondencia de columnas y pedir a una persona que confirme los nombres y los valores M y U con datos reales.
- D-32: RN-219-B: con tarifa U, generar no asigna el desde (queda nulo, y LQT_FCHA_DSDE es NOT NULL) y el periodo 2 usa VLOR1 y fechas del periodo 1. PROPUESTA ACEPTADA: Usar desde1 como desde y los datos de cada periodo. Decision pendiente de la persona.
- D-33: RN-NEW-10: en la rama de rechazo no bloqueante el resultado de PRC_NOVEDADES no se evalua; un error no se muestra. PROPUESTA ACEPTADA: Evaluar el mensaje y devolver C_ERR_NOVEDAD_AUMENTO, porque ignorarlo deja el aviso sin novedad. Si la persona decide replicar, solo se registra en el log.
- D-35: Dependencia de triggers: TR_VLDAR_VLRES (-20500, valida avisado y constituido), TRI_ACT_LIQUI (-20501, concepto de liquidacion invalido), TR_LQD_FCHA (-20501 a -20503, fecha de pago vigente), TRG_VALIDA_FECHA y TR_AUD_ACTLZCION (-20500 a -20502, fechas), TRI_ACT_DDAS (-20501, -20502, -20506, genera la deuda en VLRES_DDAS y DDAS_PLZAS) y AUD_BRRDO (-20500). PROPUESTA ACEPTADA: No duplicar su trabajo. Confirmar que existen y que la deuda la genera TRI_ACT_DDAS; sus errores se devuelven como C_ERR_TRIGGER_BD con detalle solo en el log.

## Reglas a implementar

### RN-209 (directa, integracion, F13)
- Descripción: Con rechazo no bloqueante (tipo distinto de 'E') o sin rechazo, se registra la novedad con PKG_OPERACION.PRC_NOVEDADES: para aviso con aumento (SNA_DSCRPCION_ESTDO = 'A') se envía el valor asegurado (DRV_ASGRDO); en otro caso el valor constituido (DRV_VLOR_CNSTTDO). En ambos casos el valor avisado es DRV_VLOR_AVSDO; los literales 'NO','SI','N' y V_PERIODO se pasan posicionales (significado no visible).
- Regla: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PRC_NOVEDADES(... :DRV_ASGRDO, CERTIFICADO, :DRV_VLOR_AVSDO, :GLOBAL.NOVEDAD_AUMENTO, ENTRO, ..., MENSAJE, ..., 'NO','SI',V_PERIODO,NULL,NULL,'N') ELSE PRC_NOVEDADES(... :DRV_VLOR_CNSTTDO ...)
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Registro de la novedad con PRC_NOVEDADES: con aviso 'A' envía el asegurado, en otro caso el constituido. Literales 'NO','SI','N' de significado no visible.

### RN-210-A (adaptada, integracion, F13)
- Descripción: Sin rechazo, PRC_NOVEDADES se ejecuta en un bloque cuyo WHEN OTHERS solo muestra el error con FALSE (no detiene el flujo). Luego, si MENSAJE no es nulo se muestra el error y se aborta (raise TRUE).
- Regla: Sin rechazo, si PRC_NOVEDADES lanza una excepción se agrega MENSAJE||SQLERRM como error en el resultado y se continúa; luego, si MENSAJE no es nulo, se rechaza la operación con ese mensaje.
- Mensaje: MENSAJE devuelto por PRC_NOVEDADES (o MENSAJE||SQLERRM)
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: WHEN OTHERS con FALSE pasa a error no abortante; MENSAJE no nulo con TRUE pasa a rechazo.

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

### RN-NEW-10 (directa, validacion_campo, F13)
- Descripción: En la rama de rechazo no bloqueante, MENSAJE se asigna a NULL antes de PRC_NOVEDADES y su resultado no se evalúa después: un error devuelto por PRC_NOVEDADES no se muestra ni detiene el proceso en esa rama (a diferencia de la rama sin rechazo, RN-210).
- Regla: ELSE (TIPO <> 'E'): MENSAJE := NULL; PRC_NOVEDADES(... MENSAJE ...); sin IF MENSAJE IS NOT NULL posterior
- Mensaje: -
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Hallazgo de comportamiento: en la rama con rechazo no bloqueante el resultado de PRC_NOVEDADES no se evalúa y un error no se muestra. Se registra tal como está; la persona decide si replica o corrige.

### RN-NEW-17 (directa, persistencia, F13,F14)
- Descripción: Commit implícito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): al guardar un concepto modificado, el bloque actualiza sus columnas de valor. En F13 se afectan VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO (recalculados por DRV_VLOR_AVSDO). En PRE-UPDATE, con aviso con aumento ('A'), ambos se fuerzan a DRV_VLOR_AVSDO x VSN_PRDOS; si el concepto es recuperación (R), VSN_VLOR_CNSTTDO := VSN_VLOR_AVSDO / VSN_PRDOS.
- Regla: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO WHERE <clave: VSN_NMRO_SNSTRO, VSN_RAM_CDGO, VSN_CDGO_AMPRO, VSN_CNCPTO_VLOR>; PRE-UPDATE: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; IF :VPR_TPO_VLOR = 'R' THEN :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO / :VSN_PRDOS
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: Commit implicito del bloque VSN (fmt:L6376-L6385)
- Nota del clasificador: Efecto principal del bloque VSN: UPDATE de VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO; con aviso 'A' ambos = avisado x períodos y con recuperación (R) constituido = avisado/períodos. Confianza media (reglas del PRE-UPDATE).

### RN-NEW-20 (adaptada, calculo, F14)
- Descripción: Solo para solicitudes retiradas y fraccionadas (marca 'RE OJO DAP'): si no hay período 2 (DSDE2 nula), la mora no es día '01' y RETIRO = 'S', el período 2 empieza en la mora y termina un día antes de la fecha de retiro del seguro (FECHA_RETIRO_SEG con ramo, solicitud, póliza, clase y '01'); un error aborta con el mensaje (raise TRUE).
- Regla: Para solicitudes retiradas (p_retiro = 'S') y fraccionadas, si no hay período 2, la mora no es día '01': desde2 := mora y hasta2 := FECHA_RETIRO_SEG(solicitud, póliza, clase, ramo, '01') - 1. Un error rechaza con 'Error al consultar la fecha de retiro del riesgo '||SQLERRM.
- Mensaje: Error al consultar la fecha de retiro del riesgo ||SQLERRM
- Tablas: -
- Origen: PR_ENVIA_LIQUIDACION (fmt:L10901-L11516)
- Nota del clasificador: GLOBAL.RETIRO pasa a parámetro; el amparo '01' debe ser parámetro configurable.

## Código fuente de la forma citado por las reglas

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6376-L6385 | PRE-UPDATE (VSN)
/* HAY QUE MODIFICAR LOS VALORES PARA QUE EL AUMENTO SE BORRE Y QUEDE SOLAMENTE EL INICIAL*/
 IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
   :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
   :VSN.VSN_VLOR_AVSDO   := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
 END IF;

IF :VPR_TPO_VLOR = 'R' THEN
  :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS;
END IF;

```


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- DDAS_PLZAS: DDP_NMRO_PLZA!, DDP_CLSE_PLZA!, DDP_RAM_CDGO!, DDP_SERIE!, DDP_NMRO_SLCTUD!, DDP_FCHA_MRA!, DDP_FCHA_DSDE!, DDP_FCHA_HSTA!, DDP_CNCPTO!, DDP_VLOR_DDA!, DDP_VLOR_PGDO!, DDP_ORGEN!, DDP_USRIO!, DDP_FCHA_MDFCCION!, DDP_PGDO!, DDP_CAUSAL, DDP_DSCRPCION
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
