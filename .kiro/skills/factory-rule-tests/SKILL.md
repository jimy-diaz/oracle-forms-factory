---
name: factory-rule-tests
description: Arma y ejecuta pruebas por regla de un paquete generado por la fábrica Oracle Forms a PL/SQL, desde Python y contra desarrollo, sin utPLSQL. Elige datos reales con SELECT, escribe los casos en escenario_pruebas.json, corre la fase ejecutar_pruebas (ROLLBACK por caso, P_CONFIRMAR FALSE, vigilancia de escritura) y analiza cada FALLA hasta separar defecto del paquete, dato mal elegido u orden de validaciones. Úsalo cuando pidan probar reglas, ampliar casos, activar pruebas o revisar pruebas_ejecutadas.json.
always: false
triggers: pruebas por regla, ejecutar_pruebas, escenario_pruebas, casos de prueba, pruebas_ejecutadas, PRUEBAS_EJECUTADAS, utPLSQL, probar reglas, test del paquete
---
# factory-rule-tests

Prueba las reglas de un paquete de la fábrica por su API pública, con datos reales de desarrollo, desde la fase `ejecutar_pruebas` (`factory/test_scenario.py`). Sirve mientras utPLSQL no esté instalado. La suite `output/pruebas/*_TEST.*` queda para cuando el DBA lo instale en un esquema propio. **No instales utPLSQL en `ADMSISA`.**

> **Para completar muchos casos a la vez** (convertir plantillas en casos con datos) usa la skill `factory-barrido-casos`; para mostrarlos a QA, `factory-guia-qa`.

## Salvaguardas (no se negocian)

- Solo el host de desarrollo `10.1.2.76`. Nunca STAGE ni producción.
- Cada caso termina con ROLLBACK. Las operaciones que escriben se llaman siempre con `P_CONFIRMAR => FALSE` (lo pone `call_declaration`).
- Una operación que escribe solo se ejecuta si está en `operaciones_con_rollback` **y** el caso espera un rechazo (código distinto de 0). El cargador rechaza lo demás.
- `vigilancia_escritura` cuenta, desde otra sesión, las filas con el usuario de prueba antes y después. Si cambian, la fase falla: detente y avisa a la persona y al DBA. No repitas la corrida.
- Los datos se buscan con `oracle-sai::query` (solo SELECT). No crees ni modifiques datos para que un caso cumpla.
- No edites el paquete para que una prueba pase. Un defecto se documenta en un `PROPUESTA_*.md` de la corrida y lo decide la persona, porque el paquete viene de un diseño con Gate 2.

## Pasos

1. **Revisa las transacciones antes del primer caso que escribe.**
   - En el `.pkb`, busca `COMMIT`, `ROLLBACK` y `AUTONOMOUS_TRANSACTION`, y lista las rutinas externas que llama (`PAQUETE.RUTINA(`).
   - En `psai-admsisa-oracle-db`, solo lectura, busca COMMIT, ROLLBACK y transacciones autónomas dentro de esas rutinas.
   - Para las remotas, consulta `all_synonyms` (`DB_LINK`).
   - Si una dependencia confirma por su cuenta, sus casos no se ejecutan.
   - Prueba indirecta: si una escritura remota falla con ORA-01456 en una transacción READ ONLY, es parte de la transacción de la sesión y el ROLLBACK la deshace.
2. **Elige los casos.**
   - Salen de `casos_prueba.json` (`id`, `operaciones`, `esperado`, `precondicion`).
   - Empieza por los negativos de la consulta, después los rechazos de registro, anulación y borrado que cortan en la cabecera o en la entrada.
   - Lee el orquestador (`PRC_ORQ_*`) para saber qué validación corre antes de cuál.
   - Para un rechazo de una operación que escribe, elige datos que también rechace una validación temprana: si la regla probada tuviera un defecto, el caso no debe llegar a escribir.
3. **Busca los datos con SELECT**, uno por precondición. Anota en `datos` de dónde salió cada valor: tabla, filtro y cifra. Para fechas usa `HOY`, `HOY-200` o `HOY+5`, así el caso no envejece. Una solicitud inexistente se comprueba con un COUNT igual a 0.
4. **Escribe `escenario_pruebas.json`** con la entrada base y una lista `casos`. Cada caso puede traer `comprobar` para revisar la salida principal: `CAMPO`, el tamaño de una lista o `LISTA(n).CAMPO`, con `igual` (acepta `HOY±n`), `no_nulo`, `nulo`, `minimo` o `maximo`. Úsalo siempre en el camino feliz. En los rechazos, comprueba que la entrada informada llegó tal cual (por ejemplo `FCHA_MRA`). Los valores esperados salen de un SELECT, no de lo que devuelve el paquete. Para datos personales usa `no_nulo`, que no guarda el valor. Cada caso trae `id` y cambios de `entrada` o `conceptos`. Un caso fuera del catálogo trae además `operacion`, `regla`, `tipo` y `esperado` (por ejemplo, las validaciones de entrada). El formato está en el docstring de `factory/test_scenario.py`.
5. **Ejecuta:** `python orchestrator.py --forma <F> --alcance <A> --paquete <P> --fase ejecutar_pruebas`. El alcance de la corrida está en `PREPARACION_REDISENO.md` o en la documentación de la corrida. Salen `pruebas_ejecutadas.json` y `PRUEBAS_EJECUTADAS.md`.
6. **Analiza cada FALLA o ERROR** con la tabla de abajo. No cierres un caso sin explicar su causa con el código y una consulta de comprobación.
7. **Registra:**
   - los defectos en `runs/<corrida>/PROPUESTA_correcciones_pruebas_<fecha>.md`;
   - el resultado en la sección de la corrida en `ESTADO.md`;
   - la entrada en `CHANGELOG.md`;
   - corre `python tests/docs_check.py check` y después `update`.

## Cómo leer una falla

| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| Otro código de rechazo que corresponde a una validación anterior del orquestador | Orden de validaciones: tus datos cumplen otra regla antes | Si los mismos datos cumplen la precondición de esa otra regla, conviértelo en el caso de esa regla. Si no, busca otros datos. Nunca relajes una validación de una operación que escribe para llegar más lejos |
| Código 0 donde se esperaba un rechazo | La validación no ve el dato informado, o la regla no está implementada | Lee qué variable compara la rutina. Las validaciones usan `NVL(P_CTX.campo, P_ENTRADA.campo)`: si un paso reinicia o reemplaza el contexto, el dato informado se pierde. Compruébalo con un bloque de solo lectura que imprima la salida |
| El mismo rechazo con datos distintos | El paquete reemplaza la entrada por un valor propuesto | Compara con distintas entradas: si el resultado solo depende de otro campo (por ejemplo, la fecha de aviso), la entrada se ignora |
| 2001-2999 (dependencia) o 1114 con ORA-20xxx en la traza | Falla una rutina externa en dev | Regístralo como caso de dependencia. La regla que viene después no se puede probar por la API en dev: anótalo en `datos` |
| ERROR (ORA-06550) | El bloque no compila: tipo, campo o firma | Revisa la `.pks`. Puede ser un campo de `T_ENTRADA` mal escrito en el escenario |
| OK con código 0 | Solo prueba que no hubo error | Agrega `comprobar` con los campos que el consumidor necesita (póliza, fechas, listas). Un camino feliz que devuelve 0 con la salida vacía no está probado |
| FALLA solo en una comprobación | La operación decide bien pero devuelve mal | Lee qué asigna la salida (`P_CONSULTA := V_CTX.CONSULTA`) y si alguien copia el campo del contexto a la salida |
| ERROR ORA-06550 al agregar `comprobar` en registro | Nombre de variable que choca con una salida (`P_SALIDA` genera `l_salida`) | Revisa el bloque con `build_block` desde Python antes de ejecutar |

## Herramientas para el día a día (2026-12-11)

- `tools/trazar_caso.py <ID>`: ejecuta un caso del escenario con DBMS_OUTPUT y muestra las ramas `[TRZ]`, rechazos y advertencias, con ROLLBACK. Úsala antes de concluir sobre cualquier FALLA (`--filtro NOMBRE_RUTINA` para acotar).
- `tools/agregar_casos_escenario.py <lote.json>`: agrega o retira casos del escenario con copia previa y controles (barrera ZZ en el registro, sin esperado 0 en operaciones que escriben, `datos` obligatorio).
- Un caso que pasó ayer puede fallar hoy porque su dato envejece (fecha relativa que cruza una fecha fija de la base, como el ingreso al seguro). Antes de buscar un defecto, revisa si el dato sigue cumpliendo la condición; si la condición depende de una fecha fija, usa una fecha fija en el caso.

## Lecciones de la primera corrida (PKG_RGSTRO_SNSTROS, 2026-12-01)

- Fueron 20 casos: 17 OK y 3 FALLA, y las 3 eran defectos reales. Corregidos y recompilados, quedaron 20 de 20 OK y 28 de 28 comprobaciones OK. La vigilancia dio 0 filas en todas las corridas.
- Después de corregir el paquete a mano, ejecuta `--fase verify` y `tests/baseline.py check`. Una rutina nueva aparece como "Estructura: no está en el diseño" y la corrección queda como edición manual: deja la propuesta para la persona aprobadora, porque el próximo `generate` la pierde.
- Para no perder la corrección cuando la persona la aprueba (fue `DA-28`), sigue estos pasos:
  1. Agrega la decisión en `decisiones_aprobador.md`.
  2. Edita `design.json`. Una rutina privada no puede ir en la sección 7.
  3. Aplica el mismo cambio en `output/parts/sec_N.sql`.
  4. Comprueba que el ensamblado con ajuste de tamaños sea igual al `.pkb`.
  5. Registra la caché con `tools/cache_generate_estado.py --registrar`: la decisión cambia el hash de todos los briefs.
  6. Vuelve a aprobar el Gate 2 en nombre de la persona.
  7. Ejecuta `generate --sobrescribir-manual`, que no llama al agente, y comprueba que el hash del `.pkb` no cambió.
  8. Recompila, repite las pruebas y ejecuta `verify`.
- `PRC_ORQ_CONSULTAR_CABECERA` vuelve a llamar a `PRC_INICIALIZAR_CONTEXTO` y borra la mora que guardó `PRC_VALIDAR_ENTRADA_*`. Después `PRC_CALCULAR_RANGO_COBRO` propone la mora a partir del aviso. Por eso RN-022, RN-023 y RN-026 nunca evalúan la mora del usuario.
- La consulta devuelve 0 pero solo llena arrendatarios, sumas y advertencias. Póliza, fechas, períodos, avisos y conceptos vuelven vacíos. Revisar solo el código no lo detecta.
- En las pólizas individuales cuya póliza SIMON no está en `POLIZAS_SIMON`, `FUN_VALIDA_PAGO_PLZA` falla en dev (2001) y RN-017 y RN-029 quedan detrás. **Corrección del 2026-12-10:** con las 843 pólizas individuales que sí están en `POLIZAS_SIMON`, RN-017 (1006), RN-028-B (1009) y RN-029-B (1011) se prueban por la API (ver `factory-barrido-casos`).
- Un rechazo del registro con los valores en cero (RN-032) corta antes que las fechas. Agregar valores para llegar a RN-022 habría dejado que el registro escribiera, por culpa del defecto de la mora.

## Lecciones de los avisos y hallazgos del registro (2026-12-11)

- **Las advertencias del registro solo salen con código 0.** `PRC_REGISTRAR_SINIESTRO` copia `ADVERTENCIAS` a la salida solo cuando termina bien. Un caso del escenario con barrera ZZ no puede esperar un aviso del registro: saldrá FALLA con 1022. Verifica el aviso con `trazar_caso.py` (línea `*** ADVERTENCIA`) o con un ensayo de éxito. Detalle en `factory-barrido-casos` y `factory-exito-controlado`.
- **Un caso retirado del escenario no deja rastro.** Si armas un caso para ver una traza, retíralo con `agregar_casos_escenario.py --quitar ID` o borrándolo antes de ejecutar la suite; si no, sale en FALLA en `pruebas_ejecutadas.json` aunque no sea un defecto. Tras retirar un caso, vuelve a ejecutar `ejecutar_pruebas` para regenerar los resultados.
- **`ejecutar_pruebas` tarda 1 a 2 minutos con 89 casos.** Redirige la salida a un archivo (`> run.log 2>&1`) y léelo al final; la tubería con `Out-String` o `Select -Last` a veces devuelve vacío. Compara la hora de `pruebas_ejecutadas.json` con la actual para saber si corrió.
- **Hallazgos como casos.** Los casos de defecto (`TC-HALLAZGO-Dn`) se dejan en FALLA a propósito y no cuentan como reglas con prueba. La suite de `PKG_RGSTRO_SNSTROS` queda en 89 casos: 86 OK y 3 hallazgos (D-16, D-17 y D-18).
- **Heredoc.** En PowerShell no sirve `python - <<EOF`: la herramienta rechaza el comando. Usa `python -X utf8 -c "..."`, un archivo `.py` o la herramienta de edición.

## Lecciones de liquidación (PKG_LQDCN_SNSTROS, 2026-12-14)

- **Mira las dependencias que confirman antes de habilitar una operación.** `PRC_CAMBIAR_SEGURO` llega a `PKG_OPERACION.PRC_NOVEDADES`, que pasa por `TASAS`, que hace COMMIT. En cambiar seguro solo se habilitan rechazos que cortan antes de `PRC_VALIDA_MANUAL`: RN-099 (1003) y RN-098 (1006) en la fase de validación, y RN-205 (1007) en el primer paso del aumento. Los avisos 1101 y 1103 no detienen la operación: no sirven como caso de rechazo. `tools/clasificar_no_ejecutables.py` los marca como `riesgo_commit`.
- **La operación del caso es la primera de `operaciones` en el catálogo.** Varios casos de liquidación listan `PRC_CAMBIAR_LIQUIDACION` antes que `PRC_GENERAR_LIQUIDACION`. Si los datos son de generar, pon `"operacion": "PRC_GENERAR_LIQUIDACION"` en el caso. Con cambiar y el avisado igual al previo, la operación termina en 0 sin hacer nada y el caso sale FALLA.
- **Un aviso de la forma que no detiene la operación tampoco sirve para un rechazo.** RN-NEW-05 (1102) sigue hasta borrar e insertar la liquidación: va a un ensayo controlado.
- **Lee las funciones externas antes de dar un rechazo por imposible.** `FECHA_RETIRO_SEG` usa `MAX` y nunca da NO_DATA_FOUND, así que RN-NEW-20 (1014) solo sale si falla la base. `PKG_SINIESTROS.FUN_FCHA_PAGO` devuelve nulo (1021) con una forma de giro cuyas fechas de pago están todas cerradas: la póliza 10682 (forma de giro 1) sirve.
- **Una unificación de períodos puede dejar el desde después del hasta.** Con dos períodos de igual valor y mora día 01, RN-216-B pone el desde del período 2 en el período 1 y `FU_RESTA_MES30` devuelve mensaje. Así se llega a RN-220-A (con 2 períodos registrados) y a RN-220-B (con `P_RETIRO = S`) sin datos especiales.
- **Un hallazgo cuyo comportamiento correcto es "OK sin hacer nada" no se puede dejar en FALLA** en una operación que escribe, porque el cargador rechaza el esperado 0. Se escribe como caracterización con el código actual y una `nota` que explica qué haría la forma (caso `TC-HALLAZGO-D37-1`). Al aplicar la corrección se retira.
- **Compara la condición de la orquestación con la de la forma, no solo con el diseño.** D-37 apareció al ver que el paquete compara el avisado mensual (`P_VLOR_AVSDO`) con el total previo; la forma compara totales. Con `VSN_PRDOS = 1` no se nota.
- Resultado: 13 casos, 13 OK (11 rechazos del catálogo, el camino feliz y el hallazgo D-37). La vigilancia de 6 tablas y `CO532_AUD_*` quedaron en 0.

## Al terminar, informa

- Casos ejecutados y conteo de OK, FALLA y ERROR.
- Resultado de la vigilancia.
- Cada falla con su causa (defecto, dato u orden) y la evidencia.
- Las reglas que no se pudieron probar y por qué.
- Qué queda pendiente de decisión.

No hagas commit ni push.

## Lecciones de la segunda sesión (PKG_RGSTRO_SNSTROS, consulta, 2026-12-02)

**Comandos en PowerShell**
- Entrecomilla el alcance: `--alcance "F2,F3,F4"`. Sin comillas la coma arma un arreglo y la corrida se queda esperando entrada.
- No uses `<<EOF` ni `< $null`: el analizador de comandos los rechaza. Para unir casos al escenario escribe los casos en un JSON aparte y mézclalos con `python -c`, o edita el JSON con `str_replace`.
- Haz copia de `escenario_pruebas.json` antes de modificarlo (`escenario_pruebas.json.bak_<fecha>`).

**Buscar datos**
- `oracle-sai::query` acepta funciones de paquete dentro del `SELECT` (por ejemplo `PKG_X.FUN_Y(sol)`) y filtros `EXISTS`/`NOT EXISTS` sobre varias tablas. Una sola consulta con subconsultas `COUNT(*)` por escenario da el mapa de solicitudes (`seg`, `docs`, `dir_e`, `rv`).
- Pide pocas columnas y `ROWNUM <= n`: cada fila ocupa mucho en la respuesta.
- Las solicitudes muy antiguas (riesgo vigente desde los años 90) llegan a rechazos de cálculo de conceptos (1022). Para el camino feliz y las notificaciones elige solicitudes con riesgo vigente reciente (`RVI_FCHA_HSTA_ACTUAL` de los dos últimos años).
- Una solicitud tiene tantos casos como notificaciones: 6971194 da 5002 y 5003 a la vez, 6470728 solo 5003, 7496371 solo 5002.
- Los permisos de usuario salen de `ROLES_USRIOS`, `PRMSOS_X_SUBMDLOS` y `SBMDLOS` (`FUN_PERMISO_USUARIO` devuelve `N`, `1` o `2`). No pongas el código de una persona real en el escenario sin avisar a la persona: pide un usuario de prueba.

**Notificaciones: la regla de aceptación es laxa**
- Para un caso que espera 5xxx, el ejecutor da OK si el código está entre las advertencias, aunque la operación termine con otro rechazo (1022, 1035...). Así un caso de 5002 quedó OK con la operación fallando.
- Añade siempre `comprobar` con un campo que solo se llena si la operación llegó al final (por ejemplo `CONCEPTOS` con `minimo`) y revisa que el código obtenido sea 0.
- Si el código obtenido no es 0 y los datos son correctos, es un defecto: crea un caso `TC-HALLAZGO-nn` con `esperado` 0 y déjalo en FALLA como evidencia.

**Estructura de defectos que se repite**
- Un contexto (`T_CONTEXTO`) con un índice o bandera que vale 0 o `NULL` por defecto y que solo asigna la captura manual. La carga automática la deja sin asignar. Revisa `IDX_*` y las banderas antes de llamar rutinas "de un solo elemento".

**Reglas que no se pueden probar en dev (comprobado)**
- `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` es un esqueleto (la consulta del estado está comentada): siempre `N`, así que 5004 es inalcanzable.
- `FUN_TIENE_PERI_CARENCIA` solo da `S` si hay filas en `PD_DETALLE_POLIZAS` y `PD_COTIZACIONES`; en dev están vacías.
- Antes de armar un caso de notificación, lee la función que la dispara con `oracle-sai::get_source`: puede ser un esqueleto o depender de tablas vacías.

**Sandbox propio: descartado**
- Las reglas del proyecto (`compilacion-solo-objetos-nuevos`) prohíben a la fábrica crear tablas o insertar datos. El plan es dev con ROLLBACK y datos elegidos con SELECT. Un sandbox lo crea y lo aprueba el DBA y exige enmascarar datos personales.
- Un sandbox "mínimo" no existe: la corrida de registro toca 134 tablas, 71 triggers, 31 rutinas ajenas y 5 tablas remotas.

## Lecciones del borrado de concepto (PKG_RGSTRO_SNSTROS, 2026-12-02)

- **Orden de validaciones de `PRC_BORRAR_CONCEPTO`:** entrada (1001) → siniestro existe (1201) → objetado o concepto en recibo (1108, 1109) → último concepto (1036) → escrituras. Solo los cuatro primeros rechazos cortan antes de escribir. El caso 1036 puede llegar a escribir si el concepto informado no es el único que tiene el siniestro: el conteo de restantes excluye solo la pareja amparo + concepto informada. Usa el amparo y el concepto exactos de la única fila de `VLRES_SNSTROS`.
- **Datos:** un siniestro con una sola fila en `VLRES_SNSTROS`, estado de pago distinto de 03 y sin recibo (`ESTADO_CTA_RCBOS` unida a `PRDCTO_RCDO` y `VLRES_PRDCTO` da 0) sirve para 1036. Uno con recibo en estado `I`, `M` o `T` para el concepto sirve para 1109. La solicitud del escenario es `SNA_NMRO_ITEM`, la mora es `SNA_FCHA_SNSTRO`.
- **Antes del primer caso que escribe**, revisa las transacciones con consultas de solo lectura:
  - Triggers de las tablas que toca la operación: `all_triggers` unida a `all_source` con `LIKE '%AUTONOMOUS%'` (en `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`, `DDAS_VGNTES_ARRNDMNTOS`, `LQDCNES`, `LQDCNES_DTLLE` y `VLRES_LQDCION` dio 0). Un trigger no puede hacer `COMMIT` si no es autónomo.
  - Rutinas externas que llama el borrado: `FU_BORRA_CONCEPTO_DEUDA` es solo un `DELETE` de `VLRES_DDAS`.
  - La herramienta `oracle-sai::query` rechaza consultas que contienen la palabra `COMMIT` ("Operación prohibida detectada"). No la esquives con concatenaciones: busca `AUTONOMOUS` o lee la fuente con `get_source`.
- **Camino feliz de una operación que escribe:** no se puede ejecutar con esta fase (solo corre casos que esperan rechazo). Queda sin cubrir y se dice así en el informe.
- **Python:** usa `python -X utf8` al imprimir texto con tildes o símbolos; sin eso la consola de Windows falla con `UnicodeEncodeError`.
- **`oracle-sai::query`:** los alias de columna `SIN`, `COUNT`... pueden chocar; usa alias con otro nombre (`sin_`). Una columna no agrupada junto a un agregado da ORA-00937: separa en subconsultas escalares.

## Lecciones de la anulación (PKG_RGSTRO_SNSTROS, 2026-12-02)

- **Orden de validaciones de `PRC_ANULAR_SINIESTRO`:** entrada (1001: sin solicitud, mora o siniestro; sin usuario o ramo) → siniestro existe (1201) → abonos del inquilino (1105) → pagos a la inmobiliaria (1106) → estado 02 (1107) → escrituras. Los cinco rechazos cortan antes de escribir.
- **Datos:** 1105 sale de sumar `EST_VLOR_AFNZDO` en `ESTADO_CTA_RCBOS` (recibos no anulados, unidos a `VLRES_PRDCTO` con `VPR_ESTDO_CNTA` en `S` o `R`). 1106 sale de `V_ABRESTDCUENTASTT` (`EST_CRTRIO_CNSLTA = 'S'`, `EST_ESTADO LIKE 'PAGADO%'`, suma de `EST_VLOR_CIA`). 1107 pide estado de siniestro 02 con ambas sumas en 0.
- **Doble protección:** para 1105 y 1106 escoge un siniestro que además tenga estado 02. Si la regla probada fallara, la 1107 corta antes de escribir. Para 1107 no hay segunda barrera: aun así solo hace UPDATE y se deshace con el ROLLBACK.
- **Códigos de estado:** el estado de siniestro 02 no es raro, es el de 11.691 avisos que ya pagan. Elegir "cualquier siniestro" para probar otra cosa puede toparse con 1107. Antes de elegir datos, mira la distribución real: `SELECT sna_estdo_snstro, sna_estdo_pgo, COUNT(*) ... GROUP BY ...`.
- **Reglas que no se pueden probar:** 1301 (un `UPDATE` que no encuentra la fila, lo detecta `SQL%NOTFOUND`) y 3001 y 3002 (error al consultar los pagos) exigen que falle la base. No se simulan.

## Lecciones del registro (PKG_RGSTRO_SNSTROS, 2026-12-02)

- **Riesgo propio del registro:** Corrección del 2026-12-02: `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` no hace COMMIT (se leyo su codigo el 2026-12-02): inserta en `MVNTOS_RSRVA` y `DTLLE_MVNTOS_RSRVA`, contabiliza con `INTERFAZ_CONTABLE` y solo hace ROLLBACK de todo lo pendiente cuando falla; `PKG_OPERACION.PRC_NOVEDADES` solo tiene ROLLBACK y el registro no la invoca. Lo que no se pudo descartar es que otra rutina o trigger no analizado confirme, ni que el adapter confirme al terminar la llamada. Si un caso de rechazo del alta pasara todas las validaciones, dejaría datos reales en dev (confirmados o no). Cada caso del registro necesita una **segunda barrera**.
- **Segunda barrera:** agrega a `P_CONCEPTOS` un concepto `ZZ` inexistente. `PRC_VALIDAR_CONCEPTO_PRODUCTO` lo rechaza con 1022 antes de cualquier escritura. Úsalo cuando la regla probada se valida antes que los conceptos, y como segundo concepto de la lista cuando la regla probada es del primero. Si la regla probada fallara, el caso devuelve 1022 en lugar del código esperado y queda en FALLA sin escribir. Primero verifica la barrera con un caso propio (`TC-RN-121-1`).
- **Modos del registro:** alta `A` (sin `P_NMRO_SNSTRO`), modificación `M` (siniestro y amparo básico) y adicional `D` (amparo 02 a 05 con siniestro, fecha de aviso y conceptos obligatorios). Para probar reglas de conceptos sin que el alta lo impida, usa la modificación `M` con un siniestro existente: toma la fecha de aviso y la mora guardadas en `AVSOS_SNSTROS` y `DDAS_VGNTES_ARRNDMNTOS`, de modo que no hay cambio de mora.
- **Validaciones de entrada de bajo riesgo:** un caso de entrada (`regla` = `ENTRADA`, `tipo` = `caracterizacion`) rechaza antes de tocar la base: días negativos, amparo adicional sin siniestro, amparo adicional sin conceptos, concepto con valor negativo.
- **Cuándo un resultado inesperado es un defecto y no un dato mal elegido:**
  - El mismo código en casos con datos distintos, con valores válidos: orden de validaciones (D-4: 1031 siempre en el alta, porque la regla corre antes de calcular los totales).
  - `9999` con traza `ORA-06502`: tamaño o tipo de una variable. Compara la columna (`all_tab_columns`) con la declaración del registro. Caso real: `VLOR_BSE NUMBER` contra una columna `VARCHAR2(4)` que guarda `RM01` (D-5).
- **Datos que no son obvios:** `VLRES_PRDCTO.VPR_VLOR_BSE` guarda el código del concepto de recuperación mensual (`RM01`, `RM02`...), no un número. Los conceptos permitidos por amparo salen de `VLRES_AMPRO_PRDCTO`. `AMPROS_PRDCTO` marca 02 y 03 como retirados (R) y 04 a 13 como vigentes (V).
- **Caso de hallazgo:** crea un caso `TC-HALLAZGO-Dn` con el resultado correcto en `esperado` y déjalo en FALLA como evidencia; el defecto va a `PROPUESTA_*` con causa, línea, corrección y regresión.
- **PowerShell:** el comando largo con `python -c` y `cd ..\..` a veces se queda colgado en el orquestador. Si pasa, ejecuta el orquestador en una llamada aparte.

## Aplicar una corrección aprobada (DA-29, 2026-12-02): receta probada

Orden que funcionó, sin llamar al agente y sin perder el paquete compilado:

1. **Respaldo local** en `runs/<corrida>/respaldos_bd/<fecha>_antes_<DA>/`: `design.json`, `gate2.approved.json`, `.cache.json`, `decisiones_aprobador.md`, `escenario_pruebas.json`, `output/parts`, `.pkb`, `.pks` y `generado.json`.
2. **Una sola secuencia de edición** con `tools/aplicar_reemplazos.py <reemplazos.json> [--base <corrida>] [--revisar]`. Aplica el mismo reemplazo exacto a `output/parts/sec_N.sql`, al `.pkb`/`.pks` y a `design.json`. Si un texto viejo no aparece exactamente una vez no escribe nada, y adapta `\n` a CRLF. Guarda el JSON de reemplazos en el respaldo, y si son bloques largos arma el JSON con un script que lea el texto actual (ejemplo en `respaldos_bd/20261202_antes_DA-30/armar_reemplazos_DA-30.py`). En `design.json` edita la lista `llama_a` y la descripción de las rutinas que cambian (un procedimiento privado no va en la sección 7). Un procedimiento nuevo es una línea más en `procedimientos`, con la sección donde vive.
3. **Decisión** `DA-xx` al final de `decisiones_aprobador.md` (la persona la aprobó en la conversación). Cambia el hash de todos los briefs.
4. **Caché:** `python tools/cache_generate_estado.py ... --registrar design spec sec_1 ... sec_7` (todos los pasos). Después debe informar `reutiliza` en todos.
5. **Gate 2:** `--fase aprobar-diseno --aprobador <usuario>`.
6. **Reensamblar:** `--fase generate --sobrescribir-manual`. No llama al agente. El hash SHA-256 del `.pkb` debe quedar igual al de antes (si no, las partes y el `.pkb` no coinciden).
7. **Compilar:** primero `--fase compilar` (verifica, no escribe) y comprueba que las fechas DDL coinciden con `objetos_creados_bd.json`; luego `--fase compilar --confirmar-compilar <HOST> --reemplazar`. La fase respalda lo que hay en la base.
8. **Probar y verificar:** `ejecutar_pruebas`, `--fase verify` (mismos hallazgos que la línea base) y `python tests/baseline.py snapshot --run <corrida>` si el diseño cambió a propósito.
9. **Documentar:** propuesta con el estado, `ESTADO.md`, `CHANGELOG.md`, `docs_check update` y `check`.

**Corrección que toca a dos corridas (DA-25 + DA-30, 2026-12-02)**

- Si cambia la **especificación** de un paquete del que otro depende (`PKG_LQDCN_SNSTROS.T_ENTRADA`), aplica la receta en las dos corridas, cada una con su DA, su caché y su Gate 2. Compila primero la dependencia y después quien la usa (`PACKAGE BODY` de registro queda `INVALID` en medio; `--reemplazar` lo recompila). Revisa el estado del paquete delgado del adapter, que no es de la fábrica: si queda inválido, su recompilación la hace la persona.
- Antes de recompilar, compara el fuente de la base con el de disco (`ALL_SOURCE` contra `.pks`/`.pkb`, sin la primera línea). Así sabes que el `--reemplazar` solo lleva tu cambio.
- `aprobar-diseno` puede volver a marcar los mismos falsos positivos de la verificación previa. Reaprueba con `--aceptar-hallazgos` y el mismo motivo de la aprobación anterior, más la DA nueva.
- Escribe la DA **antes** de `--registrar` en la caché: el texto de la decisión entra en el hash. Si las dos van en paralelo, registra de nuevo.
- Una corrección puede dejar sin datos a un caso: `TC-RN-236-1` dependía de D-7 para exigir dirección. Cambia el dato (solicitud de la rama correcta), no el esperado.

**Corrección sobre un paquete con traza (DA-36, 2026-12-11)**
- Si el `.pkb` de `output/` tiene la traza `PRC_TRZ` (`tools/instrumentar_traza.py`), las partes no la tienen y un reemplazo exacto puede no coincidir. Orden que funcionó:
  1. Respaldo del `.pkb` con traza en `respaldos_bd/<fecha>_antes_<DA>/`.
  2. Copia a `output/` el `.pkb` sin traza del último `output/respaldo_manual_*` y comprueba que su SHA-256 sea igual al `pkb_sha256` de `generado.json`.
  3. Reemplazos sobre partes, `.pkb` sin traza y `design.json`.
  4. DA, caché, Gate 2 y `generate --sobrescribir-manual`, con el hash igual al del `.pkb` editado.
  5. `instrumentar_traza.py --aplicar`.
  6. `comparar_fuente_bd.py` contra el respaldo con traza, para confirmar que la base es el respaldo y ver solo tus líneas.
  7. Compilar con `--reemplazar`.
- **`verify` con traza da 3 hallazgos más** (`PRC_TRZ` fuera del diseño, `DBMS_OUTPUT` y su `WHEN OTHERS THEN NULL`). Para comparar con la línea base, corre `verify` con el `.pkb` sin traza, toma `baseline.py snapshot` si el diseño cambió y vuelve a dejar en `output/` el `.pkb` con traza, que es el compilado. Comprueba al final que disco y base coinciden.
- **`design.json` es JSON compacto** (`"clave":"valor"` sin espacios): escribe los textos viejos de los reemplazos con ese formato.
- **`aplicar_reemplazos.py --base`** recibe la ruta de la corrida (`runs/<corrida>`), no solo su nombre.
- **En un diccionario literal de Python una clave repetida pisa a la anterior:** al actualizar motivos en `clasificar_no_ejecutables.py`, quita la entrada vieja.

**Corrección con opciones abiertas (DA-37, 2026-12-14)**
- Si la persona aprueba un defecto cuya propuesta trae dos opciones sin elegir, toma la que replica la forma y deja el motivo en la DA:
  - D-17: en la forma la póliza es `Update Allowed = No` y no hay rechazo, así que se quitó la comparación muerta;
  - D-19: `SNA_FCHA_SNSTRO` no es actualizable y `SNA_DVA_FK` no es diferible, así que se rechaza el cambio de mora.
  Lee las propiedades del ítem en `xml/<FORMA>_fmb.xml` (`UpdateAllowed`) y la llave en `ALL_CONSTRAINTS`.
- Un "cambio" que la forma hace antes de grabar por primera vez (`YA_GENERO`, recálculo en pantalla) no es una modificación en la API: es un alta con el valor final. Reclasifica esos casos como `pantalla`.
- **`report.md` versionado es el del `verify` sin traza.** Después de compilar el `.pkb` con traza, deja en `report.md` el informe sin traza (guárdalo en el respaldo antes de instrumentar) y comprueba `tests/baseline.py check`. `verify.json` queda con el del `.pkb` compilado.
- **`comprobar` siempre es una lista**, aunque tenga una sola comprobación. Si lo editas con PowerShell, `ConvertFrom-Json` muestra un elemento como objeto: escribe con Python.
- **Una corrección de la consulta cambia lo que ven los casos de solicitudes con siniestros de otros usuarios.** Tras D-22, `TC-OP-PRC_CONSULTAR_SOLICITUD` mostraba el siniestro que otra persona registró después de armar el caso. Cambia el dato (mora nueva `HOY-10`), no el esperado.
- **Mueve los casos que pasan por coincidencia** a un dato donde la regla se vea (RN-071 y RN-270 con una mora distinta del inicio del cobro).

**Lecciones del paso 6 al 8**

- **Una corrección destapa reglas que estaban tapadas.** Al corregir D-4 el alta llegó a RN-236 (dirección del inmueble) y el caso de hallazgo pasó de 1031 a 1033. Antes de recompilar, revisa qué casos del escenario dependían del defecto como barrera y qué códigos darán ahora.
- **Un caso que usaba el defecto como protección deja de proteger.** `TC-RN-032-1` rechazaba con 1031 porque la regla corría antes de los totales. Tras la corrección, un alta con valores en cero que pasara llegaría a escribir y confirmar. Se retiró del escenario y se dejó anotado. Revisa siempre los casos de rechazo del alta cuando cambie el orden de validaciones.
- **Dos llamadas en paralelo no son una secuencia:** crear un archivo con `fs_write` y leerlo con un comando del shell en la misma ronda puede fallar con "archivo no encontrado". Espera a que el archivo exista.
- **Datos del escenario envejecen o se destapan:** al cambiar un caso a otro concepto (`RE03` a `01`) la regla probada puede ser otra (RN-088 en vez de RN-089). Renombra el caso con el id del catálogo que corresponde.

## Lecciones del caso de éxito controlado (PKG_RGSTRO_SNSTROS, 2026-12-02)

El método completo (candidatos, ensayo, diagnóstico, bitácoras autónomas, limpieza) está en la skill **`factory-exito-controlado`**. Aquí queda lo que afecta a las pruebas por regla:

- **49 de 49 en verde no prueba que el alta termine.** Los casos de rechazo cortan antes del tramo final. Con todos en verde había cuatro defectos que solo salieron en el ensayo de éxito (D-7, D-9, D-10, D-11). Después de cada corrección, repite un ensayo de éxito además de `ejecutar_pruebas`.
- **Bitácoras autónomas:** un caso que llega al UPDATE del aviso deja una fila en `CO532_AUD_DIST` aunque haya ROLLBACK. La vigilancia de escritura de `ejecutar_pruebas` no mira esa tabla. Si un caso nuevo pasa ese punto, cuéntalo para la limpieza.

- **Ensayo antes de escribir de verdad.** `tools/trazar_exito_controlado.py ensayo --solicitud N --sucursal S --confirmar-ensayo` corre el alta con `p_confirmar N` y una segunda sesión que vigila, hace ROLLBACK y compara con la línea base. Guarda `ensayo_alta_<solicitud>.json/.md`. Si el alta falla, el ensayo igual demuestra que no quedó nada escrito.
- **Un rechazo del ensayo es una regla que aplica, no un fracaso.** Anota cada solicitud con la regla que la detuvo en `EXITO_CONTROLADO/CANDIDATOS_EXITO_CONTROLADO.md`.
- **Error genérico 1111 / RN-256-A:** el paquete solo guarda el texto Oracle en `CLIENT_INFO` (64 bytes, vía `PRC_LOG`). Léelo en la misma sesión antes del ROLLBACK con `SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL`. Luego busca la PK por prefijo en `ALL_CONSTRAINTS`.
- **Elegir candidatos por la rama del flujo, no solo por "tiene conceptos":**
  - Con riesgo vigente (`RETIRADA = N`), RN-NEW-90 solo admite conceptos con estado de cuenta `R`, así que 01/02 se rechazan (pregunta D-8).
  - Las retiradas cargan RE01/RE02 (`R`) y pasan RN-NEW-90.
  - Las retiradas **estudiadas** (advertencia 5012) caen en D-7 si los aprobados repiten a los arrendatarios de recibos. Prefiere retiradas **sin estudio** (advertencia 5019, dirección N).
- **Comprueba duplicados sin mostrar datos personales:** cuenta filas y coincidencias de la PK, nunca listes identificaciones.
- **Si la VPN cae a mitad del ensayo**, mira en el traceback si el corte fue después de `session.rollback()`. Oracle deshace igual la transacción de una sesión muerta. Al volver la conexión, confirma con una lectura que no quedaron filas.
- **El guardián de comandos** trata `numero:numero` en los argumentos como un puerto. Usa `-` como separador.
- **Error 1305 / RN-NEW-102 (y otros "Error en ... liquidacion")**: el `CLIENT_INFO` trae `SQLCODE` y el mensaje. Un `ORA-06502` ahí no viene de `PKG_LQDCN_SNSTROS`, que atrapa todo error, sino del armado de su `T_ENTRADA`: compara la longitud de cada campo con la de la columna (`ALL_TAB_COLUMNS`) y con el valor real (D-10: `RE01` en `VARCHAR2(2)`).
- **Cada operación que llama a otro paquete necesita su propio ensayo de éxito.** El alta llegó a 0 y el borrado seguía roto (D-12): el armado común de la entrada tomaba el concepto de la lista, y el borrado lo guarda en otro campo. Después de corregir un armado compartido, ensaya cada operación que lo usa (alta, borrar, anular) con `p_confirmar N` y ROLLBACK.
- **Revisa que la entrada armada sea la que se envía.** D-9: `PRC_ARMAR_ENTRADA_LIQUIDACION` llena una variable global y quien llama envía una local vacía. Ninguna prueba de rechazo lo detecta: solo aparece en un camino de éxito.
