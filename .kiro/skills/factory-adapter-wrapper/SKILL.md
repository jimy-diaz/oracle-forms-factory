---
name: factory-adapter-wrapper
description: Diseña la capa escalar que permite consumir con el adapter SAI (comunes-adapter-sai-ms, ejecutor genérico de procedimientos) los paquetes que genera la fábrica Oracle Forms a PL/SQL, cuyas operaciones usan RECORD, colecciones, BOOLEAN y DATE. Define el patrón de paquete delgado PKG_<X>_API que delega en el paquete original, cómo se compila y cómo se arma la colección de Postman. Úsalo cuando pidan consumir un paquete de la fábrica por el adapter, generar una colección Postman de un paquete o crear envoltorios escalares.
always: false
triggers: adapter, comunes-adapter-sai-ms, postman, colección postman, envoltorio escalar, PRC_*_API, ejecutor genérico, consumir procedimiento
---

# factory-adapter-wrapper

El adapter (`comunes-adapter-sai-ms`, rutas v2 y v3 `/ejecutor_sai/api/vN/database/adapter`) ejecuta `owner + package + procedure + parameters` y no acepta SQL libre. El ejecutor genérico solo maneja `NUMBER` y `VARCHAR2`: no acepta RECORD de paquete, colecciones, `BOOLEAN`, `PLS_INTEGER` ni `DATE` (documentado en `comunes-adapter-sai-ms/docs/PKG_NVDDES_SLCTDES_PRC_EJECUTAR_NOVEDAD_API.sql`, que habla del ejecutor v2: comprueba el v3 con la prueba de humo antes de dar nada por hecho).

## Límites del proyecto

- No edites `comunes-adapter-sai-ms` ni sus `docs/*.sql`: son de otro proyecto (regla `modificar-solo-lo-que-se-compila`). Los borradores van en la corrida como `BORRADOR_*` o `PROPUESTA_*`.
- La fase `compilar` solo maneja el paquete de la corrida (nombre en `RunParams.paquete`) y el hook `proteger-codigo-ajeno` bloquea escribir `.pks`/`.pkb` en `output/` de una corrida sin `objetos_creados_bd.json`. Para compilar un paquete envoltorio hace falta una corrida nueva con el nombre del envoltorio, o una excepción de la persona en `.kiro/hooks/excepciones.txt`. No lo evites con otro comando.
- El permiso `EXECUTE` del usuario del adapter sobre el paquete nuevo es un `GRANT` que solo hace el DBA.

## Patrón: paquete delgado, no copia

Para `PKG_RGSTRO_SNSTROS` se eligió un paquete aparte `PKG_RGSTRO_SNSTROS_API` que delega en el original (borradores en `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/BORRADOR_PKG_RGSTRO_SNSTROS_API.pks/.pkb`).

- Una copia del paquete (8.000 líneas) diverge con cada corrección del original (D-1, D-2, DA-28). El delgado no tiene reglas: solo traduce.
- Un procedimiento `PRC_<OP>_API` por operación pública, con parámetros escalares y salida escalar.
- Sin lógica de negocio, sin `COMMIT` ni `ROLLBACK`: los hace la operación delegada según `P_CONFIRMAR`.

## Convenciones de traducción

| Tipo original | Escalar |
|---|---|
| `DATE` | `VARCHAR2` `YYYY-MM-DD` (entrada y salida) |
| `BOOLEAN` (`P_CONFIRMAR`) | `VARCHAR2` `S`/`N`; nulo = `N` (no confirma: una llamada sin el parámetro nunca escribe permanente; el original tiene `DEFAULT TRUE`) |
| `PLS_INTEGER` (código) | `NUMBER` |
| RECORD de entrada | un parámetro por campo, solo los de esa operación |
| Lista de entrada (conceptos) | texto: registros por `;`, campos por `|`, en orden fijo documentado en la spec |
| RECORD de salida | un `OUT` por campo escalar |
| Lista de salida | texto con el mismo formato; se corta en un registro completo a 3.900 caracteres y `P_LISTAS_TRUNCADAS = 'S'` |

- Entrada mal formada (fecha, número, concepto, `P_CONFIRMAR`, longitud mayor que el campo del RECORD): código `C_ERR_ENTRADA_INVALIDA` (1001), estado `ERROR`, categoría `VALIDACION`, sin llamar al paquete original.
- Atrapa solo la excepción propia de entrada (`E_ENTRADA`). `WHEN OTHERS` solo dentro de las funciones hoja de conversión, que relanzan como `E_ENTRADA`.
- Quita `|`, `;` y saltos de línea de los textos libres antes de ponerlos en una lista.
- Nombres de salida que chocan con una entrada llevan sufijo `_OUT` (`P_FCHA_MRA_OUT`).
- Orden de declaración: constantes, excepciones y variables antes de los subprogramas (el control `verify` lo exige en los paquetes de la fábrica).

## Pasos

1. Lee la spec del paquete original: operaciones públicas, `T_ENTRADA`, tipos de salida y listas.
2. Define la spec del envoltorio con el formato de listas documentado en el comentario de cabecera.
3. Escribe el body; borradores como `BORRADOR_<PAQUETE>_API.pks/.pkb` en la corrida.
4. Crea la corrida del envoltorio (o pide la excepción del hook), compila con `--fase compilar --confirmar-compilar <HOST>` (objeto nuevo) y comprueba `VALID` con 0 errores. Compilar no se probó para `PKG_RGSTRO_SNSTROS_API` (pendiente).
5. Verifica con `all_arguments` que el ejecutor ve solo `NUMBER` y `VARCHAR2`.
6. Pide el `GRANT EXECUTE` al DBA y ejecuta la prueba de humo de la colección.

## Colección de Postman

Modelo: `comunes-adapter-sai-ms/postmanCollections/PKG_NVDDES_SLCTDES.postman_collection.json` (más los environments DEV y STAGE y `run-stage-readonly.ps1`).

- Carpeta `0. Guía` con la prueba de humo (token y conectividad), una plantilla v2 y una v3.
- Una carpeta por procedimiento y un request por código de resultado. Cuerpo v3: `{"owner","package","procedure","parameters":{...},"useCache":false}`. Parámetros en minúscula (`p_solicitud`), nulos como `null`.
- El script `prerequest` de la colección pide el token y pone los headers `Authorization` (sin `Bearer`), `channel` y `channel_operation`. Los tests usan `expectCase(codigo, estado)` y leen la salida aplanando el JSON.
- Datos de cada request: salen de `escenario_pruebas.json` y de `casos_prueba.json` de la corrida. Las escrituras van con `p_confirmar = "N"`. Lo que no se puede probar en dev se deja marcado como pendiente.
- Nunca guardes `clientId` ni `clientSecret` en la colección.

## Herramientas y lecciones (2026-12-02, PKG_RGSTRO_SNSTROS_API)

**Generar la colección desde las pruebas, no a mano.** `tools/generar_postman_api.py` arma la colección de Postman con los casos de `escenario_pruebas.json` que ya corrieron (`pruebas_ejecutadas.json`): una request por caso, con el código, el estado, la regla y las comprobaciones de salida que dio la fase `ejecutar_pruebas`. Salen `runs/<corrida>/postman/` con la colección, los environments DEV y STAGE y `run-dev-newman.ps1`. La guía de la carpeta 0 está en `tools/guia_postman_api.md` (tablas de códigos y carpetas se completan solas).

- La plantilla (script de token, cabeceras, v2/v3, `variable.helpers`) se lee de la colección de `PKG_NVDDES_SLCTDES`. Si el adapter cambia su contrato, regenera.
- Fechas relativas (`HOY`, `HOY+5`, `HOY-10`) se envían como variables de Postman (`hoy`, `hoyMas5`, `hoyMenos10`) que el pre-request calcula con la fecha local. Las comprobaciones usan `fechaRelativa(n)`.
- Las requests con datos de DEV se omiten solas si `channelOperation` no es `DEVELOP`.
- Las operaciones que escriben solo llevan casos de rechazo, con `p_confirmar = "N"`. Un caso de éxito escribe de verdad. Con `p_confirmar = "N"` la transacción queda abierta (las rutinas de reserva no hacen COMMIT), pero no se sabe si el adapter confirma al terminar la llamada: se comprueba en el caso de éxito controlado. Con `"S"` el paquete hace COMMIT.
- Cada alta lleva un concepto `ZZ` como segunda barrera (ver `factory-rule-tests`).
- Los parámetros de cada request salen de la lista `OPERATIONS` del generador, en el orden de la firma. Después de cambiar la spec del paquete delgado, compara nombres y orden (hay una prueba para el orden).

**Validar la colección sin el adapter.** `tools/simulador_adapter.py` (puerto 8765) responde el token y el endpoint v3 con lo que obtuvo cada caso. Genera la colección con `--con-cabecera-caso` (agrega `X-Caso` con el id del caso, solo para el simulador; no se entrega) y ejecuta `newman run <coleccion> -e <DEV.json> --env-var baseUrl=http://127.0.0.1:8765 --env-var clientSecret=simulado`. Con el simulador se comprueban scripts, listas y fechas; no se comprueba el paquete ni el adapter. Controles hechos: STAGE omite los casos con datos de DEV y un código esperado cambiado a propósito falla.

**Revisar la sintaxis de los scripts de Postman** extrayéndolos a archivos `.js` (`(function(){ ... });`) y ejecutando `node --check`.

**Lecciones**

- El hook `modificar-solo-lo-que-se-compila` bloquea comandos de shell que mencionan `comunes-adapter-sai-ms` y parecen escribir (dio un falso positivo con un `python -c` que solo leía). Lee esos archivos con `read_file` o con un comando más simple, y deja todo lo que genere la fábrica dentro de `runs/<corrida>/`.
- Un comando `python -` sin archivo espera por la entrada estándar y cuelga la sesión 120 segundos. Usa `python -c` o un archivo.
- La fase `compilar` solo necesita `runs/<FORMA>__<PAQUETE>/output/<PAQUETE>.pks` y `.pkb`: para un paquete envoltorio basta una carpeta de corrida con esa subcarpeta. La excepción del hook para esas dos rutas la agrega la persona en `.kiro/hooks/excepciones.txt`.
- Antes de compilar un envoltorio hay dos incógnitas que solo se resuelven ejecutando contra DEV: si el ejecutor acepta salidas `VARCHAR2` de 4.000 caracteres y cómo devuelve los `NUMBER`.

## Probar la capa delgada contra la base, antes del adapter (2026-12-02)

`tools/probar_api_delgada.py` corre en desarrollo los casos de `pruebas_ejecutadas.json` por las operaciones `*_API`: arma los parámetros igual que la colección de Postman (`generar_postman_api.build_parameters`, con `{{usuario}}` = `UTPLSQL` y las fechas relativas resueltas), llama con un bloque PL/SQL de binds por nombre, compara el código, la advertencia esperada y las comprobaciones de campos y listas, hace ROLLBACK por caso y cuenta antes y después las filas vigiladas (segunda sesión). Rechaza cualquier host distinto de `10.1.2.76`. Agrega 6 casos propios de la capa (fecha, usuario largo, `p_confirmar` inválido, concepto con número, código o fecha mal formados) que deben dar 1001 y nombrar el campo.

- Resultado en `PKG_RGSTRO_SNSTROS_API`: 55 de 55 OK, vigilancia en 0. Así se separa un defecto de la capa delgada de un problema del adapter: si la colección falla contra el adapter y esta prueba pasa, el problema está en el ejecutor (búfer de las listas, tipos, permisos).
- Los parámetros y las salidas se leen de `ALL_ARGUMENTS`; solo se interpolan en el SQL identificadores del diccionario, y los valores van por bind.
- No reemplaza la prueba por el adapter: no prueba v2 ni v3, ni el `GRANT EXECUTE`.
- Comprobar que la compilación manual es la del borrador: `oracle-sai::get_source` del cuerpo y comparar con el `.pkb`; y `all_arguments` solo con `NUMBER` y `VARCHAR2`.
- Para saber si el adapter ya puede ver el paquete: `SELECT grantee, privilege FROM all_tab_privs WHERE table_name = '<PAQUETE>'` debe listar `C_COMUNES`. Un paquete compilado a mano no figura en `objetos_creados_bd.json`: la fábrica no lo recompila hasta que se registre en una corrida con su `output/`.

## Cuando se corrige el paquete base (DA-25 y DA-30, 2026-12-02)

- El paquete delgado **no cambia** si la firma pública del paquete base no cambia: delega y se queda `VALID`. Compruébalo con `ALL_OBJECTS` después de recompilar el base y su dependencia (`PKG_LQDCN_SNSTROS` → `PKG_RGSTRO_SNSTROS` → `PKG_RGSTRO_SNSTROS_API`). Si quedara `INVALID`, la recompilación la hace la persona, porque el delgado no figura en `objetos_creados_bd.json`.
- Corre `tools/probar_api_delgada.py` después de cada corrección del paquete base (55/55 tras DA-30).
- La colección de **éxito controlado** (`EXITO_CONTROLADO/*.exito_controlado.postman_collection.json`) apunta a la solicitud candidata. Si el candidato cambia (11673381 → 11648823, sucursal 6811), regenérala con `generar_postman_api.py --exito-controlado`, o cambia la variable de la solicitud antes de usarla. El concepto que se borra en E3 es **RE02** para solicitudes retiradas, no 02.
- El método completo del caso de éxito está en la skill `factory-exito-controlado`.
