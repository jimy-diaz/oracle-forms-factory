---
name: factory-rule-tests
description: Arma y ejecuta pruebas por regla de un paquete generado por la fábrica Oracle Forms a PL/SQL, desde Python y contra desarrollo, sin utPLSQL. Elige datos reales con SELECT, escribe los casos en escenario_pruebas.json, corre la fase ejecutar_pruebas (ROLLBACK por caso, P_CONFIRMAR FALSE, vigilancia de escritura) y analiza cada FALLA hasta separar defecto del paquete, dato mal elegido u orden de validaciones. Úsalo cuando pidan probar reglas, ampliar casos, activar pruebas o revisar pruebas_ejecutadas.json.
always: false
triggers: pruebas por regla, ejecutar_pruebas, escenario_pruebas, casos de prueba, pruebas_ejecutadas, PRUEBAS_EJECUTADAS, utPLSQL, probar reglas, test del paquete
---
# factory-rule-tests

Prueba las reglas de un paquete de la fábrica por su API pública, con datos reales de desarrollo, desde la fase `ejecutar_pruebas` (`factory/test_scenario.py`). Sirve mientras utPLSQL no esté instalado. La suite `output/pruebas/*_TEST.*` queda para cuando el DBA lo instale en un esquema propio. **No instales utPLSQL en `ADMSISA`.**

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
- En las pólizas individuales, `FUN_VALIDA_PAGO_PLZA` falla en dev (2001). RN-029-B queda detrás y no se puede probar por la API.
- Un rechazo del registro con los valores en cero (RN-032) corta antes que las fechas. Agregar valores para llegar a RN-022 habría dejado que el registro escribiera, por culpa del defecto de la mora.

## Al terminar, informa

- Casos ejecutados y conteo de OK, FALLA y ERROR.
- Resultado de la vigilancia.
- Cada falla con su causa (defecto, dato u orden) y la evidencia.
- Las reglas que no se pudieron probar y por qué.
- Qué queda pendiente de decisión.

No hagas commit ni push.
