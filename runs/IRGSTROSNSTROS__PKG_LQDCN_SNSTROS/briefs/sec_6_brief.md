# Brief de la sección 6: ADMSISA.PKG_LQDCN_SNSTROS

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

### PRC_ORQ_CARGAR_BASE(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Orquesta la carga comun: valida la entrada, lee el aviso y el tipo de concepto. Se detiene en el primer error.
- Reglas: -
- Llama a: PRC_VALIDAR_ENTRADA, PRC_CARGAR_AVISO, PRC_CARGAR_TIPO_CONCEPTO, FUN_ES_ERROR

### PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Orquesta la carga de datos de la liquidacion: valores previos, fecha de pago y periodo, fecha de desocupacion, datos de poliza y tarifa. Todo sin escribir.
- Reglas: -
- Llama a: PRC_CARGAR_VALORES_PREVIOS, PRC_CARGAR_FECHA_PAGO, PRC_CARGAR_DESOCUPACION, PRC_CARGAR_DATOS_POLIZA, PRC_CARGAR_TARIFA, FUN_ES_ERROR

### PRC_ORQ_CALCULAR_GENERAR(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Modo generar: calcula y valida sin escribir, en este orden: periodo 2 por retiro, unificar periodos, ajuste de fraccionado, valor base, tarifa, dias, ajuste bisiesto y limites (valor a liquidar y 60 dias).
- Reglas: -
- Llama a: PRC_RESOLVER_RETIRO_PERIODO2, PRC_UNIFICAR_PERIODOS, PRC_AJUSTAR_FRACCIONADO, PRC_CALCULAR_VALOR_BASE_PERIODO, PRC_APLICAR_TARIFA_PERIODO, PRC_CALCULAR_DIAS_PERIODO, PRC_AJUSTAR_BISIESTO, PRC_VALIDAR_LIMITES_LIQUIDACION, FUN_ES_ERROR

### PRC_ORQ_CALCULAR_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Modo cambiar: calcula y valida sin escribir, en este orden: fechas del primer mes, forzar periodo 1 al total avisado, unificar periodos, valor base, tarifa, dias, limites (sin rechazo) y, con valor neto positivo, fecha desde de cada periodo contra la mora.
- Reglas: -
- Llama a: PRC_CALCULAR_FECHAS_PRIMER_MES, PRC_FORZAR_PERIODO_CAMBIO, PRC_UNIFICAR_PERIODOS, PRC_CALCULAR_VALOR_BASE_PERIODO, PRC_APLICAR_TARIFA_PERIODO, PRC_CALCULAR_DIAS_PERIODO, PRC_VALIDAR_LIMITES_LIQUIDACION, PRC_VALIDAR_FECHA_DESDE_MORA, FUN_ES_ERROR

### PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Persistencia de la liquidacion, solo si todo lo anterior fue OK. En modo cambiar borra primero valores pendientes, detalle y cabecera; en ambos modos inserta los periodos con valor neto positivo.
- Reglas: -
- Llama a: PRC_BORRAR_VALORES_LIQ_PENDIENTES, PRC_BORRAR_DETALLE_CABECERA_CAMBIO, PRC_INSERTAR_LIQUIDACION, FUN_ES_ERROR

### PRC_ORQ_LIQUIDAR_GENERAR(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con el contexto base ya cargado ejecuta la generacion: preparar datos, calcular y validar, persistir. Fija el modo del contexto en generar.
- Reglas: -
- Llama a: PRC_ORQ_PREPARAR_LIQUIDACION, PRC_ORQ_CALCULAR_GENERAR, PRC_ORQ_PERSISTIR_LIQUIDACION, FUN_ES_ERROR

### PRC_ORQ_LIQUIDAR_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con el contexto base ya cargado ejecuta el cambio de liquidacion: preparar datos, calcular y validar, persistir (borrar y reinsertar). Fija el modo del contexto en cambiar.
- Reglas: -
- Llama a: PRC_ORQ_PREPARAR_LIQUIDACION, PRC_ORQ_CALCULAR_CAMBIO, PRC_ORQ_PERSISTIR_LIQUIDACION, FUN_ES_ERROR

### PRC_ORQ_GENERAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Operacion 1. Carga base y, solo si el concepto es 01 o 02, genera la liquidacion con la rama de PR_ENVIA_LIQUIDACION; en el alta no se evalua SNA_DSCRPCION_ESTDO (RN-NEW-19). Con otro concepto termina OK sin hacer nada.
- Reglas: RN-NEW-19
- Llama a: PRC_ORQ_CARGAR_BASE, PRC_ORQ_LIQUIDAR_GENERAR, PRC_CERRAR_RESULTADO, FUN_ES_ERROR

### PRC_ORQ_CAMBIAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Operacion 2. Carga base y los valores previos y, solo si el concepto es 01 o 02 y el avisado total (P_VLOR_AVSDO mensual por SVE_PRDOS; un periodo si el concepto no tiene fila) difiere de P_VLOR_AVSDO_PREVIO, cambia la liquidacion: con aviso A usa la rama de PR_CAMBIA_LIQUIDACION; con otro estado genera con la rama de PR_ENVIA_LIQUIDACION (RN-NEW-18, D-36, DA-45). En otro caso termina OK sin hacer nada.
- Reglas: RN-NEW-18
- Llama a: PRC_ORQ_CARGAR_BASE, PRC_CARGAR_VALORES_PREVIOS, PRC_ORQ_LIQUIDAR_CAMBIO, PRC_ORQ_LIQUIDAR_GENERAR, PRC_CERRAR_RESULTADO, FUN_ES_ERROR

### PRC_ORQ_BORRAR_CONCEPTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Operacion 3. Carga base y la fecha de pago (para el periodo), y borra en este orden: aumentos del concepto, valores de liquidacion pendientes, detalle y cabecera, concepto base de recuperacion. No lee la fila del concepto en VLRES_SNSTROS (DA-19). La condicion FU_BORRA_CONCEPTO_DEUDA = TRUE la evalua registro antes de invocar (RN-229-A, DA-24).
- Reglas: RN-229-A
- Llama a: PRC_ORQ_CARGAR_BASE, PRC_CARGAR_FECHA_PAGO, PRC_BORRAR_AUMENTOS_CONCEPTO, PRC_BORRAR_VALORES_LIQ_PENDIENTES, PRC_BORRAR_DETALLE_CABECERA_CONCEPTO, PRC_BORRAR_VALOR_BASE, PRC_CERRAR_RESULTADO, FUN_ES_ERROR

### PRC_ORQ_VALIDAR_CUOTA(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Operacion 4. Carga base (sin concepto) y asegura el aumento 02 de cada 01. Registro la invoca antes de FU_ACTUALIZA_DEUDA y solo si VALIDAR_DVA devuelve N (RN-NEW-14); corre antes de cualquier otra persistencia. VALIDA_CNCPTO_SIN no se invoca (DA-06).
- Reglas: RN-NEW-14
- Llama a: PRC_ORQ_CARGAR_BASE, PRC_ASEGURAR_AUMENTO_CUOTA, PRC_CERRAR_RESULTADO, FUN_ES_ERROR

### PRC_ORQ_VALIDAR_EDICION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Operacion 6 (solo lectura). Carga base y valores del concepto registrado y ejecuta el rechazo de la edicion directa (RN-094, RN-NEW-06). No escribe.
- Reglas: -
- Llama a: PRC_ORQ_CARGAR_BASE, PRC_CARGAR_VALORES_PREVIOS, PRC_RECHAZAR_EDICION_CONCEPTO, FUN_ES_ERROR

### PRC_ORQ_CARGAR_DATOS_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Orquesta la carga de los datos que necesita el aumento: datos de poliza, tipo de amparo, destino del inmueble y division de la direccion.
- Reglas: -
- Llama a: PRC_CARGAR_DATOS_POLIZA, PRC_CARGAR_TIPO_AMPARO, PRC_CARGAR_DESTINO_DIVISION, FUN_ES_ERROR

### PRC_ORQ_CORREGIR_LIQ_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo con aviso A y sin mensaje de PRC_NOVEDADES: consulta la fecha de pago y corrige las liquidaciones por aumento. Un mensaje no nulo rechaza (RN-210-B).
- Reglas: RN-210-B
- Llama a: PRC_CARGAR_FECHA_PAGO, PRC_CORREGIR_LIQUIDACIONES, FUN_ES_ERROR

### PRC_ORQ_APLICAR_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de seguro por aumento (PR_CAMBIO_SEGURO). Valida todo lo posible antes de escribir: avisado no cero, fecha y novedad, periodo, datos del aumento, PRC_VALIDA_MANUAL y rechazo. Luego registra la novedad, audita el limite si el rechazo es no bloqueante y ENTRO = 0, y corrige liquidaciones. No invoca PRC_RECHAZAR_EDICION_CONCEPTO (DA-19).
- Reglas: -
- Llama a: PRC_VALIDAR_AVISADO_NO_CERO, PRC_PREPARAR_NOVEDAD_AUMENTO, PRC_CONSULTAR_PERIODO_SEGURO, PRC_ORQ_CARGAR_DATOS_AUMENTO, PRC_VALIDAR_AUMENTO_OPERACION, PRC_EVALUAR_RECHAZO_AUMENTO, PRC_REGISTRAR_NOVEDAD_AUMENTO, PRC_AUDITAR_LIMITE_NOVEDAD, PRC_ORQ_CORREGIR_LIQ_AUMENTO, FUN_ES_ERROR

### PRC_ORQ_VALIDAR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fase sin escritura propia de la operacion 5: carga base, valores previos y asegurado vigente; valida recuperacion en cero; evalua precondiciones, avisado contra asegurado y calcula los totales del avisado.
- Reglas: -
- Llama a: PRC_ORQ_CARGAR_BASE, PRC_CARGAR_VALORES_PREVIOS, PRC_CARGAR_ASEGURADO_VIGENTE, PRC_VALIDAR_RECUPERACION_CERO, PRC_EVALUAR_PRECONDICIONES_CAMBIO, PRC_EVALUAR_AVISADO_VS_ASEGURADO, PRC_CALCULAR_TOTALES_AVISADO, FUN_ES_ERROR

### PRC_ORQ_PERSISTIR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fase de persistencia de la operacion 5: ejecuta el aumento al seguro si hace falta, aplica la igualacion solo si termino sin error, calcula los valores finales y los guarda junto con los acumulados.
- Reglas: -
- Llama a: PRC_ORQ_APLICAR_AUMENTO, PRC_APLICAR_IGUALACION, PRC_CALCULAR_VALORES_PERSISTIR, PRC_ACTUALIZAR_VALORES_CONCEPTO, PRC_ACTUALIZAR_ACUMULADOS, FUN_ES_ERROR

### PRC_ORQ_CAMBIAR_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Operacion 5. Si las precondiciones (P_GENERA = N y avisado total distinto del previo: P_VLOR_AVSDO mensual por SVE_PRDOS, un periodo si el concepto no tiene fila, como RN-NEW-02; DA-45) no se cumplen termina OK sin hacer nada. Carga los valores previos antes de decidir. En otro caso ejecuta la fase de validacion y despues la de persistencia.
- Reglas: -
- Llama a: PRC_CARGAR_VALORES_PREVIOS, PRC_ORQ_VALIDAR_CAMBIO_SEGURO, PRC_ORQ_PERSISTIR_CAMBIO_SEGURO, PRC_CERRAR_RESULTADO, FUN_ES_ERROR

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
- [sección 5] PRC_BORRAR_VALORES_LIQ_PENDIENTES(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_BORRAR_DETALLE_CABECERA_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_BORRAR_DETALLE_CABECERA_CONCEPTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_BORRAR_AUMENTOS_CONCEPTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_BORRAR_VALOR_BASE(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_LIQUIDACION_ADICIONAL(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_VALOR_ORIGINAL(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_CORREGIR_LIQUIDACIONES(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_ASEGURAR_AUMENTO_CUOTA(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_VALORES_CONCEPTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_ACUMULADOS(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 5] PRC_AUDITAR_LIMITE_NOVEDAD(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CARGAR_BASE(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CALCULAR_GENERAR(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CALCULAR_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_LIQUIDAR_GENERAR(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_LIQUIDAR_CAMBIO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_GENERAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CAMBIAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_BORRAR_CONCEPTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_CUOTA(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_EDICION(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CARGAR_DATOS_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CORREGIR_LIQ_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_APLICAR_AUMENTO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_PERSISTIR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CAMBIAR_SEGURO(P_CTX IN OUT T_CONTEXTO, P_RES OUT T_RESULTADO)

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

- D-36: RN-NEW-18 y RN-NEW-19 decidian en la forma entre PR_CAMBIA_LIQUIDACION y PR_ENVIA_LIQUIDACION; DA-18 deja dos operaciones publicas y no dice quien las elige. PROPUESTA ACEPTADA: Registro invoca PRC_GENERAR_LIQUIDACION en el alta y PRC_CAMBIAR_LIQUIDACION en la actualizacion. Esta ultima aplica el criterio: con concepto 01 o 02 y avisado distinto del previo, si el aviso es A cambia la liquidacion y si no genera. Con otro concepto o sin cambio termina OK sin hacer nada.

## Reglas a implementar

### RN-210-B (directa, integracion, F13)
- Descripción: Sin rechazo y sin error de PRC_NOVEDADES, si el aviso es con aumento (SNA_DSCRPCION_ESTDO = 'A') se corrigen las liquidaciones con PR_CORREGIR_LIQ_AUMENTOS (solicitud, ramo, póliza, clase, amparo, concepto, nuevo valor avisado, fecha de mora, usuario); un MENSAJE no nulo aborta (raise TRUE).
- Regla: IF MENSAJE IS NULL AND :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CORREGIR_LIQ_AUMENTOS(:DVA_NMRO_SLCTUD,:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_VLOR_AVSDO,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE)
- Mensaje: MENSAJE devuelto por PR_CORREGIR_LIQ_AUMENTOS
- Tablas: -
- Origen: PR_CAMBIO_SEGURO (fmt:L11818-L11948)
- Nota del clasificador: Con aviso 'A' y sin mensaje, se corrigen las liquidaciones con PR_CORREGIR_LIQ_AUMENTOS; un mensaje no nulo rechaza.

### RN-229-A (directa, estado, F14)
- Descripción: Al borrar un concepto (KEY-DELREC de VSN), solo si FU_BORRA_CONCEPTO_DEUDA devuelve verdadero se ejecutan FU_BORRA_AMNTOS y FU_BORRA_LIQ para ramo, amparo, siniestro, solicitud y concepto. Tras el borrado de la fila (POST-DELETE) se ejecuta PR_BORRA_VALOR.
- Regla: IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN FU_BORRA_AMNTOS(...); FU_BORRA_LIQ(...); POST-DELETE (VSN): PR_BORRA_VALOR
- Mensaje: -
- Tablas: -
- Origen: KEY-DELREC (VSN) | POST-DELETE (VSN) (fmt:L6984-L6985)
- Nota del clasificador: Borrado de concepto: FU_BORRA_AMNTOS y FU_BORRA_LIQ solo si FU_BORRA_CONCEPTO_DEUDA devuelve verdadero; luego PR_BORRA_VALOR. Nota: R-G1-074 indica que los FU_* son procedimientos y no retornan valor; verificar la firma real.

### RN-NEW-14 (adaptada, estado, F13)
- Descripción: KEY-COMMIT invoca VALIDAR_CUOTA solo si VALIDAR_DVA devuelve 'N', antes de FU_ACTUALIZA_DEUDA. VALIDA_CNCPTO_SIN ya no se invoca (H-06: era inoperante).
- Regla: Antes de actualizar la deuda se ejecuta la validación de cuota (VALIDAR_CUOTA) solo si la validación de la deuda (VALIDAR_DVA) devuelve 'N'. En la API se ejecuta antes de cualquier persistencia (H-22). No existe la validación de concepto de siniestro (VALIDA_CNCPTO_SIN): se replica lo que hace hoy la forma.
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (fmt:L359-L362)
- Nota del clasificador: Orquestación de KEY-COMMIT; el orden se ajusta por H-22 (validar antes de insertar). DA-06: sin VALIDA_CNCPTO_SIN.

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6946-L7018 | KEY-DELREC (VSN)
DECLARE
	
	OBJETADO   NUMBER;
	EXISTE     NUMBER;
	
BEGIN
	SELECT COUNT(9)
    INTO OBJETADO
    FROM AVSOS_SNSTROS
   WHERE SNA_NMRO_ITEM = :SNA_NMRO_ITEM
     AND SNA_FCHA_SNSTRO = :SNA_FCHA_SNSTRO
     AND SNA_ESTDO_PGO = '03';
     
  SELECT COUNT(8)
    INTO EXISTE
    FROM ESTADO_CTA_RCBOS ,PRDCTO_RCDO , VLRES_PRDCTO
   WHERE EST_SLCTUD = :SNA_NMRO_ITEM
     AND EST_FCHA_MRA = :SNA_FCHA_SNSTRO
     AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO
     AND PRC_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR
     AND EST_ESTDO_RCBO IN ('I','M','T')
     AND VPR_CDGO = PRC_CNCPTO_VLOR;
     --AND VPR_ESTDO_CNTA = 'S';
 
  IF NVL(OBJETADO,0) > 0 THEN
  	IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja..','E',TRUE);
    ELSE
      MOSTRAR_MENSAJE('El siniestro se encuentra Objetado, no puede borrar el concepto.','E',TRUE);
    END IF;
  ELSE
  	IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('Existe un recibo de Caja o liquidación para este concepto..','E',TRUE);
    END IF;
    :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
    :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;

    IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN
      FU_BORRA_AMNTOS(:AMS_RAM_CDGO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR);
      FU_BORRA_LIQ(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR);
      IF :VSN_CNCPTO_VLOR = 'RE01' THEN
        :DVA_DIAS_DSFSE:=0;
        :DVA_VLOR_DSFSE:=0;
      END IF;
      delete_record;

      :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) ;

      :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);

      :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
  
      :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) ;
 
      :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) ;

      :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) ;
    ELSE
      MOSTRAR_MENSAJE('No se Pudo Borrar la Deuda','E', TRUE);
    END IF;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(sqlerrm,'E',TRUE);  	
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L188-L666 | KEY-COMMIT
DECLARE
  CURSOR C_DEUDA IS
	  SELECT *
      FROM VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
       
                	    
R_DEUDA         	    C_DEUDA%ROWTYPE;
EXISTE_S              NUMBER;			
NUMERO		            NUMBER;
V_PERMITIDO	          VARCHAR2(1):= 'N';
ESTA                  VARCHAR2(1);
EXISTE                NUMBER;
EXISTE_CASO           NUMBER;
V_ID_RESPONSABLE      NUMBER;
V_TIPO_ID_RESPONSABLE VARCHAR2(4);
V_ALISTA              NUMBER;
VR_SINIESTRO          NUMBER;
VR_SEGURO             NUMBER;
VR_DIF_CANON          NUMBER;
VR_DIF_CUOTA          NUMBER;
FECHA                 DATE;
VR_SEGURO_ADMON       NUMBER;
VR_SINIADMON          NUMBER;
TIPO_SNSTRO           NUMBER;
VALOR_C               NUMBER;
V_TIPO                PLZAS.POL_TPOPLZA%TYPE;
SUCURSAL              PLZAS.POL_SUC_CDGO%TYPE;
INSERTA_CANON         VARCHAR2(1):='N';
INSERTA_CUOTA         VARCHAR2(1):='N';
V_FECHA               DATE;
l_obsr                VARCHAR2(4000);
EXISTE_SNSTRO         NUMBER;
V_FECHA_DESDE         DATE;
FCHA_VENC_LIM         DATE;
VMENSAJE							VARCHAR2(500);
V_DRV_VLOR_CNSTTDO NUMBER; --MABO
V_POL_FCHA_HSTA_ACTUAL	DATE;

BEGIN
	IF :SNA_POLIZA_SIMON IS NOT NULL THEN
	  BEGIN
      SELECT POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL
        INTO V_FECHA, V_POL_FCHA_HSTA_ACTUAL
        FROM PLZAS
       WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
      IF TO_CHAR(:DVA_FCHA_MRA,'DD') != TO_CHAR(V_FECHA,'DD') THEN
      	MOSTRAR_MENSAJE('El día de la fecha mora es diferente al día de la fecha de vigencia de la póliza. '||V_FECHA||'  Verifique y cambie la fecha mora','E',TRUE);
        CLEAR_FORM(no_commit, full_rollback);
      END IF;
    EXCEPTION
  	  WHEN OTHERS THEN
  	    MOSTRAR_MENSAJE('Error en la consulta de la Póliza','E',TRUE);
    END;
  END IF;
    IF :TIPO_POLIZA = 'I' THEN
        IF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN
          MOSTRAR_MENSAJE('La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.','E',TRUE);     
        END IF;
    END IF;	
  VERIFICAR_SIN_ANTERIOR(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA);
  ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  IF ESTA = 'S' THEN
    MOSTRAR_MENSAJE('El rango de la fecha ya ha sido pagado en otro siniestro','E',TRUE);
    CLEAR_FORM(no_commit, full_rollback);
  END IF;

  IF (:ANT_FCHA_MRA != :DVA_FCHA_MRA) AND :GLOBAL.CAMBIO_FECHA = 'N' AND :ANT_FCHA_MRA IS NOT NULL THEN
    MOSTRAR_MENSAJE('Ha cambiado la fecha de mora. Por favor después de cambiar la fecha digite enter.','E',TRUE);
  ELSE
    IF :SNA.SNA_FCHA_AVSO != :DVA.DRV_FCHA_AVISO THEN
      MOSTRAR_MENSAJE('La fecha de aviso siniestro es diferente a la fecha de aviso','E',TRUE);
    ELSE
 	    post;
 	    
 	    -- mantis 68851 GGM. 19/10/2018 se valida que la fecha desde de la liquidacion y la fecha de mora sean iguales
 	    SELECT COUNT(8)
 	      INTO EXISTE_SNSTRO
        FROM VLRES_SNSTROS, VLRES_PRDCTO
       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
         AND VSN_CNCPTO_VLOR = VPR_CDGO
         AND VPR_ESTDO_CNTA = 'S';
 	    IF NVL(EXISTE_SNSTRO,0) > 0 THEN 
 	    	IF :GLOBAL.VLDO = 'N' AND :TIPO_POLIZA = 'I' THEN
		      BEGIN
		        SELECT MIN(LQT_FCHA_DSDE)
		          INTO V_FECHA_DESDE
		          FROM LQDCNES_DTLLE
		         WHERE LQT_NMRO_SLCTUD = :DVA_NMRO_SLCTUD
		           AND LQT_FCHA_MRA = :DVA_FCHA_MRA;
		        IF V_FECHA_DESDE != :DVA_FCHA_MRA THEN
		      	  MOSTRAR_MENSAJE('La fecha desde de la liquidacion es : '||V_FECHA_DESDE||' y es diferente a la fecha de mora..Si cambió la fecha de mora dé enter para confirmarla','E',TRUE);
		        END IF; 
		      EXCEPTION
		      	WHEN NO_DATA_FOUND THEN
		      	  V_FECHA_DESDE := NULL;
		      END;
	      END IF;
    END IF; 	    
      -- Se valida que el valor del canon en el seguro y en indemnizaciones queden iguales
      BEGIN
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'01',VR_SEGURO,VR_SINIESTRO);
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'02',VR_SEGURO_ADMON,VR_SINIADMON);
                
        FECHA  := TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
             
        IF VR_SINIESTRO > 0 AND VR_SEGURO > 0 THEN        
          IF VR_SINIESTRO != VR_SEGURO THEN            
            VR_DIF_CANON  := VR_SEGURO - VR_SINIESTRO;

            BEGIN
     	        INSERT INTO AMNTOS_SNSTROS
                 VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'01',VR_DIF_CANON,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,
                        'Se inserta este registro para que el valor indemnizado por canon quede igual al asegurado.'); 
              INSERTA_CANON := 'S';
            EXCEPTION
              WHEN OTHERS THEN
         	      MOSTRAR_MENSAJE('Error insertando el registro en amntos_snstros .'||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
            END;  
          END IF;
        END IF;
   
        -- Se valida que el valor de la admon en el seguro y en indemnizaciones queden iguales
     
        IF VR_SINIADMON > 0 AND VR_SINIADMON != VR_SEGURO_ADMON THEN            
          VR_DIF_CUOTA  := VR_SEGURO_ADMON - VR_SINIADMON;
            
          BEGIN
     	      INSERT INTO AMNTOS_SNSTROS
               VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'02',VR_DIF_CUOTA,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,
                      'Se inserta este registro para que el valor indemnizado de la cuota quede igual a la asegurada.'); 
               INSERTA_CUOTA := 'S';
          EXCEPTION
            WHEN OTHERS THEN
         	    MOSTRAR_MENSAJE('Error consultando los valores del seguro e indemnizaciones .'||sqlerrm,'E',FALSE);
              CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
              PRESENTACION;
          END;  
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error consultando los valores del seguro e indemnizaciones .'||sqlerrm,'E',FALSE);
          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
          PRESENTACION;
      END;  
   
      /* el desarrollo se deshabilita a petición de Gloria Rodriguez. Hasta nueva orden o
         ajustes a la definición.Correo #27189136 del 1 de junio de 2006. SPPC.
    
      BEGIN
 	
 	      -- VERIFICA SI EL SUARIO TIENE DELEGACION PARA INGRESAR EL SINIESTRO POR EL VALOR 
 	      -- RECLAMADO
        VALIDAR_INGRESO_SINIESTRO(:SNA_NMRO_SNSTRO,USER,V_PERMITIDO);
        IF V_PERMITIDO = 'N' THEN
     	    MOSTRAR_MENSAJE('El siniestro ha quedado pendiente de autorización. El usuario no tiene la delegación para este valor de siniestro','E',FALSE);
     	    ENVIAR_CORREO_ELEC(:sna_nmro_snstro);
     	    :SNA_ESTDO_SNSTRO := '09';
     	    :SNA_ESTDO_PGO    := '02';
        END IF;     
      EXCEPTION
   	    WHEN OTHERS THEN
   	      MOSTRAR_MENSAJE(SQLERRM,'E',FALSE);
   	      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
      END;	   
      */
      --mostrar_mensaje('validar dva '||validar_dva,'e',false);
      
      IF VALIDAR_DVA = 'N' THEN
        VALIDAR_CUOTA;
        VALIDA_CNCPTO_SIN;
        IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN
          -- VERIFICA SI LA DEUDA FUE CREADA
          ---mostrar_mensaje('despues validar dva '||validar_dva,'e',false);
          IF VALIDAR_DEUDA = 'N' THEN
       	    BEGIN
              SELECT COUNT(9)
                INTO NUMERO
                FROM VLRES_DDAS
               WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
                 AND VLD_FCHA_MRA    = :DVA_FCHA_MRA;
              IF NVL(NUMERO,0) = 0 THEN
                MOSTRAR_MENSAJE('No se creó la deuda del siniestro. Consulte al administrador del sistema. '||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
              ELSE
              	-- PAGOS ANTICIPADOS
              	-- SE CREO LA TABLA DE SNSTROS_NUEVOS PARA EL MANEJO DE TELEGRAMAS Y CARTAS GGM. 03/08/2012
              	BEGIN
          	      INSERT INTO SNSTROS_NUEVOS
          	        VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO, SYSDATE);
          	        --COMMIT;  JRIO 26/06/2019
              	EXCEPTION 
              	 WHEN DUP_VAL_ON_INDEX THEN
              	   NULL;	
                 WHEN OTHERS THEN
                   MOSTRAR_MENSAJE('Error insertando en snstros nuevos.'||sqlerrm,'E',FALSE);
                   CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                   PRESENTACION;
              	END;
              	
              	-- JRIO INICIO
                /* PROYECTO LIMITES DE COBERTURA E INDEMNIZACION 11/12/2017 JRIO */
                	  --validar los meses del limite
                	   BEGIN
                  	   SELECT TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HL.HST_SOLICITUD,HL.HST_NMRO_PLZA,'00','12','01'),
                  	          HL.HST_LIMITE_MESES)) FCHA_VENC
									       INTO FCHA_VENC_LIM
									       FROM HIST_LIMITES_COB_INDEM HL
									      WHERE HL.HST_TIPO_LIMITE = 'C'
									       AND HL.HST_FCHA_ACT = (SELECT MAX(HL1.HST_FCHA_ACT)
									                              FROM HIST_LIMITES_COB_INDEM HL1
									                              WHERE HL1.HST_TIPO_LIMITE = 'C'
									                                AND NVL(HL1.HST_LIMITE_MESES,0) <> 0
									                                AND HL1.HST_SOLICITUD = HL.HST_SOLICITUD
									                                AND HL1.HST_NMRO_PLZA = HL.HST_NMRO_PLZA
									                                AND HL1.HST_SOLICITUD = :DVA_NMRO_SLCTUD);
                	   EXCEPTION WHEN OTHERS THEN
                	   	  FCHA_VENC_LIM := NULL;
                	   END;
                	   IF TRUNC(FCHA_VENC_LIM) <= TRUNC(:DVA_FCHA_MRA) THEN
                	   	MOSTRAR_MENSAJE('El siniestro quedara Objetado por Cobertura de Indemnización..  '||FCHA_VENC_LIM,'I',FALSE);
                  	  -- llamar paquete pkg_objetar_subsanar.prc_objetar.
                	   	PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(
                	   	                     :DVA_NMRO_SLCTUD,
										                       :SNA_NMRO_SNSTRO,
										                       :DVA_FCHA_MRA,
										                       '01',
										                       '12',
										                       :SNA.SNA_ESTDO_SNSTRO,
										                       0, --DEDUCCION
										                       '03',
										                       'S',
										                       VMENSAJE);
                	   IF VMENSAJE IS NOT NULL THEN
                	   	  MOSTRAR_MENSAJE('Error al Objetar el Siniestro. '||sqlerrm,'E',FALSE);
                        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                        PRESENTACION;
                	   END IF;
                	 END IF;
                --- JRIO FIN 	

              
                -- SE SUMA A LA DEUDA EL VALOR DE LA DIFERENCIA SI LA HUBO CUANDO ES FRACCIONADO, PORQUE ESTABA QUEDANDO LOS DOS MESES CON EL PRIMER VALOR  
            	  IF INSERTA_CANON = 'S' THEN
                  BEGIN
            	      UPDATE VLRES_DDAS
            	         SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS)
            	       WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM
            	         AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO
            	         AND VLD_CNCPTO_VLOR = '01';
            	    EXCEPTION
                    WHEN OTHERS THEN
         	            MOSTRAR_MENSAJE('Error actualizando la deuda .'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
            	    END;   
            	  END IF;
              
                IF INSERTA_CUOTA = 'S' THEN
                  BEGIN
            	      UPDATE VLRES_DDAS
            	         SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CUOTA * :VSN_PRDOS)
            	       WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM
            	         AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO
            	         AND VLD_CNCPTO_VLOR = '02';
            	    EXCEPTION
                    WHEN OTHERS THEN
         	            MOSTRAR_MENSAJE('Error actualizando la deuda .'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
                  END;                    	           
                END IF;
            	
              --  COMMIT;
                -- Se incluye esta actualización para que actualice el responsable del caso en ubicación G.G.M. 23/06/2011
                -- Porque si se deja en el paquete de ubicación exige un rollback requerido
            
                BEGIN
                  SELECT SNA_NMROID_CBRDOR,SNA_TPOID_CBRDOR, NUMERO_ALISTAMIENTO
                    INTO V_ID_RESPONSABLE, V_TIPO_ID_RESPONSABLE, V_ALISTA
                    FROM AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO OA, DEUDAS_CLIENTES DE
                   WHERE SNA_NMRO_ITEM   = :DVA_NMRO_SLCTUD 
                     AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA
                     AND DE.NUMERO_OBLIGACION = SNA_NMRO_ITEM
                     AND DE.FECHA_INICIO_SINIESTRO = SNA_FCHA_SNSTRO
                     AND DE.SECUENCIA_DEUDA = OA.SECUENCIA_DEUDA;
                EXCEPTION
                  WHEN NO_DATA_FOUND THEN
                    MOSTRAR_MENSAJE('No existe el siniestro ','E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error Trayendo los datos del cobrador en SAI.'||sqlerrm,'E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                END;
            
                BEGIN
          	      UPDATE CARPETA_UBICACION
          	         SET TIPO_ID_RESPONSABLE = V_TIPO_ID_RESPONSABLE,
                         ID_RESPONSABLE = V_ID_RESPONSABLE,
                         USUARIO_MODIFICACION = :PARAMETER.P_CODIGO_USUARIO,
                         FECHA_MODIFICACION	= SYSDATE
                   WHERE NUMERO_ALISTAMIENTO = V_ALISTA;
                  --COMMIT; JRIO 26/06/2019
                  IF :V_ERROR = 'N' THEN
                    mostrar_mensaje('INFORMACION ACTUALIZADA','I',FALSE);
                  END IF;
                EXCEPTION 
                 WHEN OTHERS THEN
                   MOSTRAR_MENSAJE('Error actualizando la ubicación del siniestro.'||sqlerrm,'E',FALSE);
                   CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                   PRESENTACION;
                END;
                
                -- Mantis # 11626 donde no genero los registros en vlres_ddas GGM. 26/11/2012
                -- MANTIS 55286 GGM 13/06/2017 SI NO INSERTA LOS CONCEPTOS SE VALIDA Y SE INSERTAN
                OPEN C_DEUDA;
                LOOP
                	FETCH C_DEUDA INTO R_DEUDA;
                	IF C_DEUDA%NOTFOUND THEN
                		EXIT;
                	END IF;
                 	
                  SELECT COUNT(9)
                    INTO NUMERO
                    FROM VLRES_DDAS
                   WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
                     AND VLD_FCHA_MRA    = :DVA_FCHA_MRA
                     AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
                  IF NVL(NUMERO,0) = 0 THEN
                  	SELECT COUNT(8)
                  	  INTO EXISTE_S
                  	  FROM VLRES_PRDCTO
                  	 WHERE VPR_CDGO = R_DEUDA.VSN_CNCPTO_VLOR
                  	   AND VPR_ESTDO_CNTA = 'S';
                  	   
                  	IF NVL(EXISTE_S,0) > 0 THEN 
                  		BEGIN
	                	    INSERT INTO VLRES_DDAS
	                	      SELECT :DVA_NMRO_SLCTUD,
	                	             :DVA_FCHA_MRA,
	                	             VSN_RAM_CDGO,
	                	             VSN_CNCPTO_VLOR,
	                	             VSN_NMRO_SNSTRO,
	                	             VSN_CDGO_AMPRO,
	                	             0,
	                	             VSN_VLOR_CNSTTDO,
	                	             0,
	                	             VSN_USRIO,
	                	             VSN_FCHA_MDFCCION,
	                	             'G',2
	                	        FROM VLRES_SNSTROS
	                	       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
	                	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
	                	    --COMMIT;  JRIO 26/06/2019
	                	  EXCEPTION
	                		  WHEN OTHERS THEN
	                        MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	                        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	                        PRESENTACION;
	                    END;
                  	ELSE
	                	  BEGIN
	                	    INSERT INTO VLRES_DDAS
	                	      SELECT :DVA_NMRO_SLCTUD,
	                	             :DVA_FCHA_MRA,
	                	             VSN_RAM_CDGO,
	                	             VSN_CNCPTO_VLOR,
	                	             VSN_NMRO_SNSTRO,
	                	             VSN_CDGO_AMPRO,
	                	             0,
	                	             VSN_VLOR_AVSDO,
	                	             0,
	                	             VSN_USRIO,
	                	             VSN_FCHA_MDFCCION,
	                	             'G',2
	                	        FROM VLRES_SNSTROS
	                	       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
	                	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
	                	    --COMMIT;  JRIO 26/06/2019
	                	  EXCEPTION
	                		  WHEN OTHERS THEN
	                        MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	                        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	                        PRESENTACION;
	                	  END;
	                	END IF;
                  END IF;
                END LOOP;
                CLOSE C_DEUDA;
                                
                SELECT COUNT(8)
                  INTO TIPO_SNSTRO
                  FROM VLRES_SNSTROS
                 WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
                   AND VSN_CNCPTO_VLOR = '01';
                IF NVL(TIPO_SNSTRO,0) = 0 THEN
                	BEGIN
                	  UPDATE SNSTROS_NUEVOS
                	     SET SNV_TIPO_SNSTRO = 'R'
                	   WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
                	  --COMMIT;  JRIO 26/06/2019
                  EXCEPTION 
                    WHEN OTHERS THEN
                      MOSTRAR_MENSAJE('Error actualizando el tipo de siniestro.'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
                  END;
               END IF;

              END IF;    
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('error consultando valores deudas de la solicitud '||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
            END;
          ELSE
            MOSTRAR_MENSAJE('Error creando deuda.'||SQLERRM,'E',FALSE);
            CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
            PRESENTACION;
          END IF;
        ELSE
          MOSTRAR_MENSAJE ('La Deuda no se Genero, Intente Salvar Nuevamente','E',FALSE); 
          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
          PRESENTACION;
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Error creando el aviso del siniestro.'||SQLERRM,'E',FALSE);
        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
        PRESENTACION;
      END IF;
    END IF;
  END IF;
  --MABO RESERVAS INICIO
    GO_BLOCK('VSN');
    FIRST_RECORD;  
    BEGIN
    	SELECT POL_TPOPLZA
    	  INTO V_TIPO
    	  FROM PLZAS
    	 WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
      IF V_TIPO = 'C' THEN
		    LOOP
		      IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN	
			      V_DRV_VLOR_CNSTTDO := nvl(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO;
			    END IF;
			    EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
		      NEXT_RECORD;
		    END LOOP;
		    IF NVL(V_DRV_VLOR_CNSTTDO,0 ) <> 0 THEN
		       pkg_cntrol_reserva.prc_ingreso_reserva(:SNA.SNA_NMRO_SNSTRO,
		                          :SNA.SNA_RAM_CDGO,V_DRV_VLOR_CNSTTDO,VMENSAJE);
		                          --commit;
		       IF VMENSAJE IS NOT NULL THEN --  JRIO 26/06/2019 Manejo de Errores
		    	 	  MOSTRAR_MENSAJE('Error al Ingresar Reserva del Siniestro. '||VMENSAJE||' No se Crea Siniestro.','E',FALSE);
		          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
		          PRESENTACION;
		    	 END IF;
		
		    END IF;
	    END IF;
    END; 
     --MABO RESERVAS FINAL
  
  COMMIT;
  
  GO_BLOCK('DVA');
  GO_ITEM('DVA_NMRO_SLCTUD');
  
  
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6394-L6588 | POST-UPDATE (VSN)
DECLARE 
 VALOR_INI        NUMBER(18,2);
 TIPO_SNSTRO      NUMBER;
BEGIN
IF :AMS.SVE_VSN_VLOR_AVSDO   != :VSN.VSN_VLOR_AVSDO THEN
 IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN
   BEGIN
    IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
      PR_CAMBIA_LIQUIDACION;
    ELSE
     PR_ENVIA_LIQUIDACION;
    END IF;
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('ERROR EN PR_ENVIA_LIQUIDACION','E',TRUE);
   END;
 END IF;
 IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN
  IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
   /* DETECTA AUMENTO ENTRE LA FECHA DE MORA Y LA FECHA ACTUAL Y EL USUARIO DECIDE NO */
   /*PAGAR ESE AUMENTO REALIZADO POR EL SEGURO. POR TANTO SE DEBE BORRAR EL REGISTRO QUE */
   /*SE CREA EN LA TABLA DE AUMENTOS DE SINIESTROS Y ACTUALIZAR EL INICIAL AL VALOR QUE */
   /*EL USUARIO DIGITO*/
   IF :VSN.VSN_VLOR_AVSDO <= :VSN.VSN_VLOR_CNSTTDO THEN
     BEGIN
       UPDATE AMNTOS_SNSTROS
          SET AMN_VLOR        = :VSN.VSN_VLOR_AVSDO/:VSN.VSN_PRDOS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
          AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
          AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
          AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
   ELSE
     BEGIN
       UPDATE AMNTOS_SNSTROS
          SET AMN_VLOR        = :VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
          AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
          AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
          AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
   END IF;
     BEGIN
       DELETE AMNTOS_SNSTROS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
          AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
          AND AMN_FCHA_AMNTO  = ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1)
          AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error eliminando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;  
  ELSE
   IF :VSN.VSN_VLOR_AVSDO <= :VSN.VSN_VLOR_CNSTTDO THEN
     BEGIN
       UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR        = :VSN.VSN_VLOR_AVSDO/:VSN.VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
    ELSE
     BEGIN
       UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR        = :VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;     
    END IF;
   END IF;
 END IF;   
END IF;

IF :DRV_VLOR_AVSDO >  :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO is null THEN
  IF :VPR_VLOR_BSE IS NULL AND  :VPR_TPO_VLOR = 'S' THEN
    MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '||
                     :DSP_DSCRPCION ,'E',TRUE);
 ELSE
  IF :VPR_TPO_VLOR = 'S' THEN
   BEGIN
    UPDATE VLRES_SNSTROS
       SET VSN_VLOR_AVSDO=:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,
           VSN_VLOR_CNSTTDO = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
     WHERE VSN_NMRO_SNSTRO = :AMS_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE
       AND VSN_CDGO_AMPRO  = :AMS_CDGO_AMPRO
       AND VSN_RAM_CDGO    = :AMS_RAM_CDGO
       AND VSN_LQDCION     = '02';
   IF SQL%NOTFOUND THEN
     /*CREA EL REGISTRO EN VALORES SINIESTROS PARA LA RECUPERACION MENSUAL*/
     INSERT INTO VLRES_SNSTROS
     (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
     VALUES(:VPR_VLOR_BSE, :AMS_NMRO_SNSTRO,:AMS_CDGO_AMPRO,:AMS_RAM_CDGO,          
 	   '02',:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,(:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS,:SNA.SNA_FCHA_AVSO,         
	    '02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,:VSN_PRDOS);
     IF SQL%NOTFOUND THEN
       MOSTRAR_MENSAJE('No inserto el registro para la recuperación mensual.','E',TRUE);
    END IF; 
   END IF;             
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual.'||SQLERRM,'E',TRUE);
   END;
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error actualizando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

  END IF;
 END IF; 
END IF;


IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '01';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;

IF :VSN.VSN_CNCPTO_VLOR = 'RM02' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN

   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '02';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;

SELECT COUNT(8)
  INTO TIPO_SNSTRO
  FROM VLRES_SNSTROS
 WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
   AND VSN_CNCPTO_VLOR = '01';
IF NVL(TIPO_SNSTRO,0) = 0 THEN
 	BEGIN
 	  UPDATE SNSTROS_NUEVOS
 	     SET SNV_TIPO_SNSTRO = 'R'
	   WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
  EXCEPTION 
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error actualizando el tipo de siniestro.'||sqlerrm,'E',TRUE);
  END;
END IF;


END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6592-L6820 | POST-INSERT (VSN)
DECLARE
	 CURSOR C_DEUDA IS
	   SELECT * FROM VLRES_SNSTROS
	     WHERE VSN_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO;

R_DEUDA      C_DEUDA%ROWTYPE;
NUMERO       NUMBER;
EXISTE       NUMBER;

BEGIN
IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN
  PR_ENVIA_LIQUIDACION;
END IF;
/* GUARDAR EL CONCEPTO DE CANON Y CUOTA EN LA TABLA DE AUMENTOS DE SINIESTROS*/
/* PARA MANEJAR LOS CASOS ANTIGUOS QUE LLEVAN VALORES DIFERENTES EN INDEMNIZACIONES Y SEGURO*/

IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN
 IF (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL ) AND (:DRV_VLOR1<>:DRV_VLOR2) 
    AND (:DRV_VLOR1<> 0 and :DRV_VLOR2<> 0) THEN
  /*SI ENTRA POR ACA QUIERE DECIR QUE HUBO AUMENTO DE VALOR ASEGURADO Y PRIMERO INSERTA EL*/
  /*VALOR DEL PRIMER MES*/
   :SNA.SNA_DSCRPCION_ESTDO := 'A';
   BEGIN
    INSERT INTO AMNTOS_SNSTROS
      (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
       AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
    VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,:SNA.SNA_FCHA_SNSTRO,:SNA.SNA_NMRO_ITEM,
       :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.DRV_VLOR2,0,:PARAMETER.P_CODIGO_USUARIO,
       :SNA.SNA_FCHA_SNSTRO);
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
   END;   
   IF :VSN.VSN_PRDOS = 2 THEN
     /* AHORA INGRESA LA DIFERENCIA DEL SEGUNDO MES */
     BEGIN
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
         AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
      VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1),:SNA.SNA_NMRO_ITEM,
         :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.DRV_VLOR1-:VSN.DRV_VLOR2,0,:PARAMETER.P_CODIGO_USUARIO,
         ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1));
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
     END;   
   END IF;
 ELSE
   BEGIN
    INSERT INTO AMNTOS_SNSTROS
      (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
       AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
    VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,:SNA.SNA_FCHA_SNSTRO,:SNA.SNA_NMRO_ITEM,
       :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS,0,:PARAMETER.P_CODIGO_USUARIO,
       :SNA.SNA_FCHA_SNSTRO);
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
   END;
 END IF;  
END IF;

IF :DRV_VLOR_AVSDO >  :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO is null THEN
 IF :VPR_VLOR_BSE IS NULL AND  :VPR_TPO_VLOR = 'S' THEN
    MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '||
                     :DSP_DSCRPCION ,'E',TRUE);
 ELSE
  IF :VPR_TPO_VLOR = 'S' THEN
   BEGIN
    /*CREA EL REGISTRO EN VALORES SINIESTROS PARA LA RECUPERACION MENSUAL*/
    INSERT INTO VLRES_SNSTROS
    (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
    VALUES(:VPR_VLOR_BSE, :AMS_NMRO_SNSTRO,:AMS_CDGO_AMPRO,:AMS_RAM_CDGO,          
	   '02',:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,(:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS,
	   :SNA.SNA_FCHA_AVSO,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,:VSN_PRDOS);
    IF SQL%NOTFOUND THEN
      MOSTRAR_MENSAJE('No inserto el registro para la recuperación mensual.','E',TRUE);
   END IF;              
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual.'||SQLERRM,'E',TRUE);
   END;
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error actualizando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;
  END IF;
 END IF; 
END IF;

IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '01';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;

IF :VSN.VSN_CNCPTO_VLOR = 'RM02' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '02';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;
IF :DVA_VLOR_DSFSE != 0 THEN
 CALCULAR_DESFASE;
END IF;

  -- MANTIS 55286 GGM 13/06/2017 SI NO INSERTA LOS CONCEPTOS SE VALIDA Y SE INSERTAN -- CUANDO EL USUARIO SALE DE LA FORMA Y GRABA
  OPEN C_DEUDA;
  LOOP
  	FETCH C_DEUDA INTO R_DEUDA;
  	IF C_DEUDA%NOTFOUND THEN
  		EXIT;
  	END IF;
   	
    SELECT COUNT(9)
      INTO NUMERO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM
       AND VLD_FCHA_MRA    = :SNA.SNA_FCHA_SNSTRO
       AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
    IF NVL(NUMERO,0) = 0 THEN
  		SELECT COUNT(8)
    	  INTO EXISTE
    	  FROM VLRES_PRDCTO
    	 WHERE VPR_CDGO = R_DEUDA.VSN_CNCPTO_VLOR
    	   AND VPR_ESTDO_CNTA = 'S';
    	IF NVL(EXISTE,0) > 0 THEN
	  	  BEGIN
	  	    INSERT INTO VLRES_DDAS
	  	      SELECT :SNA.SNA_NMRO_ITEM,
	  	             :SNA.SNA_FCHA_SNSTRO,
	  	             VSN_RAM_CDGO,
	  	             VSN_CNCPTO_VLOR,
	  	             VSN_NMRO_SNSTRO,
	  	             VSN_CDGO_AMPRO,
	  	             0,
	  	             VSN_VLOR_CNSTTDO,
	  	             0,
	  	             VSN_USRIO,
	  	             VSN_FCHA_MDFCCION,
	  	             'G',2
	  	        FROM VLRES_SNSTROS
	  	       WHERE VSN_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO
	  	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR; 	         
	  	  EXCEPTION
	  		  WHEN OTHERS THEN
	          MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	          PRESENTACION;
	  	  END;
    	ELSE
    	  BEGIN
	  	    INSERT INTO VLRES_DDAS
	  	      SELECT :SNA.SNA_NMRO_ITEM,
	  	             :SNA.SNA_FCHA_SNSTRO,
	  	             VSN_RAM_CDGO,
	  	             VSN_CNCPTO_VLOR,
	  	             VSN_NMRO_SNSTRO,
	  	             VSN_CDGO_AMPRO,
	  	             0,
	  	             VSN_VLOR_AVSDO,
	  	             0,
	  	             VSN_USRIO,
	  	             VSN_FCHA_MDFCCION,
	  	             'G',2
	  	        FROM VLRES_SNSTROS
	  	       WHERE VSN_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO
	  	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR; 	         
	  	  EXCEPTION
	  		  WHEN OTHERS THEN
	          MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	          PRESENTACION;
	      END;
    	END IF;
    END IF;
  END LOOP;
  CLOSE C_DEUDA;
  
  -- MANTIS 70916 GGM 02/01/2019 NO GENERO EL PAGO EN SIMON PORQUE NO INSERTO EN LA TABLA DE SNSTROS_NUEVOS
  BEGIN
    INSERT INTO SNSTROS_NUEVOS
      VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO, SYSDATE);
    --COMMIT;
    -- JRIO GENERA ERROR EN LA FORMA 20/06/2019
	EXCEPTION 
	 WHEN DUP_VAL_ON_INDEX THEN
	   NULL;	
   WHEN OTHERS THEN
     MOSTRAR_MENSAJE('Error insertando en snstros nuevos.'||sqlerrm,'E',FALSE);
     CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
     PRESENTACION;
	END;

EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE(' 1 '||SQLERRM,'E',TRUE);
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
- ESTADO_CTA_RCBOS: EST_SLCTUD, EST_FCHA_MRA, EST_PLZA, EST_FCHA_MVTO, EST_TPO_RCBO, EST_VLOR_AFNZDO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_TPO_RFRNCIA, EST_ORGEN_RCDO, EST_ESTDO_RCBO, EST_CDGO_CNCPTO, EST_FCHA_DSDE, EST_FCHA_HSTA
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRDCTO_RCDO: PRC_RAM_CDGO!, PRC_CNCPTO_VLOR!, PRC_CNCPTO_RCDO!
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- SNSTROS_NUEVOS: SNV_FCHA_PGO!, SNA_NMRO_PLZA!, SNV_NMRO_ITEM!, SNV_FCHA_MRA!, SNV_NMRO_SNSTRO!, SNV_RAM_CDGO!, SNV_CDGO_AMPRO!, SNV_TIPO_SNSTRO!, SNV_USRIO_CREACION!, SNV_FCHA_CREACION!
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- HSTRCO_VLRES_SNSTROS: HVS_CNCPTO_VLOR!, HVS_NMRO_SNSTRO!, HVS_CDGO_AMPRO!, HVS_RAM_CDGO!, HVS_LQDCION!, HVS_VLOR_AVSDO!, HVS_VLOR_CNSTTDO!, HVS_FCHA_RPRTE!, HVS_ESTDO!, HVS_USRIO!, HVS_FCHA_MDFCCION!, HVS_PRDOS!, HVS_USRIO_HSTRCO!, HVS_FCHA_HSTRCO, HVS_OPRCION
- DEUDAS_CLIENTES: TABLA REMOTA (ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- CARPETA_UBICACION: TABLA REMOTA (ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)
- PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)
- PKG_OPERACION.PRC_NOVEDADES(SOLICITUD IN NUMBER, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN/OUT DATE, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, VALOR_ANT IN NUMBER, CERTIFICADO IN NUMBER, VALOR IN NUMBER, NOVEDAD IN VARCHAR2, ENTRO IN/OUT NUMBER, MODULO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, CESION IN VARCHAR2, COBRAR IN VARCHAR2, PERIODO IN VARCHAR2, TIPO_TASA_P IN VARCHAR2, TASA_P IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2)
- PKG_OPERACION.PRC_VALIDA_MANUAL(AUTOMATICO IN VARCHAR2, TIPO_NOVEDAD IN VARCHAR2, NMRO_SLCTUD IN NUMBER, NMRO_POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, AMPARO IN VARCHAR2, FECHA_NOVEDAD IN DATE, CERTIFICADO IN/OUT NUMBER, CONCEPTO IN VARCHAR2, VALOR IN NUMBER, COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO_AMPARO IN VARCHAR2, RESULTADO OUT NUMBER, MENSAJE IN/OUT VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, MENSAJE_INF IN/OUT VARCHAR2, TTAL_ASGRADO IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2, P_DESTINO_INMUEBLE IN VARCHAR2, P_DVSION_POLITICA IN NUMBER, P_SINPRIMA IN VARCHAR2, P_IVA IN VARCHAR2, P_TA_EXCEPCIONES IN VARRAY)
- PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2) RETURN VARCHAR2
- PKG_SINIESTROS.FUN_FCHA_PAGO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- INSERTAR_AUDITORIA(TABLA IN VARCHAR2, LLAVE1 IN VARCHAR2, LLAVE2 IN VARCHAR2, LLAVE3 IN VARCHAR2, LLAVE4 IN VARCHAR2, LLAVE5 IN VARCHAR2, LLAVE6 IN VARCHAR2, LLAVE7 IN VARCHAR2, LLAVE8 IN VARCHAR2, LLAVE9 IN VARCHAR2, LLAVE10 IN VARCHAR2, CAMPO IN VARCHAR2, VALOR_ANT IN VARCHAR2, VALOR IN VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, FECHA IN DATE, RAZON IN VARCHAR2, MENSAJE OUT VARCHAR2)
- INSERTA_CONCEPTO_LIQUIDACION(NMRO_SLCTUD IN NUMBER, PRDO IN VARCHAR2, SNSTRO IN NUMBER, DSDE IN DATE, HSTA IN DATE, TPO_LQDCION IN/OUT VARCHAR2, USUARIO IN VARCHAR2, DIAS IN NUMBER, FCHA_MRA IN DATE, RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, CNCPTO_VLOR IN VARCHAR2, VLOR IN NUMBER, VLOR_ORGNAL IN NUMBER, ORGEN IN VARCHAR2, FCHA_PGO IN DATE, MENSAJE OUT VARCHAR2)
