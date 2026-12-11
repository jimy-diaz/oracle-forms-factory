---
name: factory-exito-controlado
description: Prepara y ejecuta el caso de éxito controlado de un paquete de la fábrica Oracle Forms a PL/SQL en desarrollo (alta, cambio y anulación que sí escriben). Busca solicitudes candidatas por la rama del flujo, corre ensayos con ROLLBACK y sesión observadora, diagnostica cada rechazo hasta la regla o el defecto, mide las filas reales por tabla, detecta bitácoras autónomas y deja el borrador de limpieza para el DBA. Úsalo cuando pidan un caso de éxito, probar que el paquete escribe, buscar candidatos, ensayar un alta o trazar tablas antes y después.
always: false
triggers: caso de exito, exito controlado, ensayo con rollback, candidatos, trazabilidad de tablas, alta real, p_confirmar S, sesion observadora, bitacora autonoma, limpieza DBA
---
# factory-exito-controlado

El caso de éxito prueba lo que las pruebas por regla no ven: que una operación que escribe **llega al final**. Los casos de rechazo detienen el flujo antes de escribir, así que los defectos del tramo final (armado de llamadas a otros paquetes, tipos, banderas) solo aparecen aquí. En `PKG_RGSTRO_SNSTROS` aparecieron cuatro (D-7, D-9, D-10 y D-11) con 49 de 49 pruebas en verde.

Carpeta de trabajo: `runs/<corrida>/EXITO_CONTROLADO/` (plan, candidatos, `base_*.json`, `ensayo_alta_*.json/.md`, `trazabilidad.sql`, borrador de limpieza). Herramienta: `tools/trazar_exito_controlado.py`.

## Salvaguardas (no se negocian)

1. **Solo desarrollo** (`10.1.2.76`). La herramienta lo comprueba.
2. **Ensayo antes que escritura real.** El ensayo corre la operación con `p_confirmar N` y hace ROLLBACK. Requiere `--confirmar-ensayo` y la autorización explícita de la persona.
3. **La escritura real** (`p_confirmar S`, colección Postman de éxito con `habilitarEscritura = SI`) requiere una autorización aparte. También requiere las aprobaciones de F0: DBA para la limpieza, dueño del CRM para la cola `MIG_*`, contabilidad si hay reserva y DBA para las tablas remotas.
4. **La fábrica no borra.** Toda limpieza va a `BORRADOR_limpieza_exito_controlado.sql` y la ejecuta el DBA.
5. **Sin datos personales** en informes ni en la conversación. La herramienta enmascara las columnas de nombres, identificaciones y direcciones. Para comprobar duplicados cuenta filas, no las listes.
6. Las correcciones que salgan del caso siguen el procedimiento de aprobación DA-xx (skill `factory-rule-tests`, receta "Aplicar una corrección aprobada").

## Pasos

1. **Plan** (`PLAN_CASO_EXITO_CONTROLADO.md`): objetivo, fases F0 a F7, catálogo de tablas e hipótesis, riesgos y aprobaciones. Genera `trazabilidad.sql` con `trazar_exito_controlado.py sql`.
2. **Candidatos por la rama del flujo**, no solo porque "tiene conceptos". Pasa cada uno por la consulta con ROLLBACK, que no escribe, y anota las advertencias. Lo que aprendimos en `PKG_RGSTRO_SNSTROS`:
   - **Con riesgo vigente** (`RSGOS_VGNTES`), la carga trae 01/02 (estado de cuenta `S`), y RN-NEW-90 solo admite `R` si la solicitud no está retirada. Esto está pendiente en D-8.
   - **Retirada** (novedad 02 del amparo 01 en `RSGOS_RCBOS_NVDAD`, sin vigente, con recibos a la mora): carga RE01/RE02. **Es el perfil que llegó al final.**
   - **Estudiada y nunca asegurada** (sin vigente ni recibos): carga automática → 1035 (D-11). El alta con conceptos digitados exige dirección (RN-236).
   - Busca con SQL acotado (fechas recientes, ramo, compañía, póliza colectiva, sin deuda previa) y valida al menos tres.
3. **Línea base:** `trazar_exito_controlado.py base --solicitud N --sucursal S`.
4. **Ensayo:** `trazar_exito_controlado.py ensayo --solicitud N --sucursal S --confirmar-ensayo`. Revisa las cuatro líneas del resultado:
   - el código de la operación;
   - si la segunda sesión vio filas;
   - si el ROLLBACK devolvió el estado inicial;
   - las **bitácoras autónomas confirmadas**.
5. **Si rechaza, diagnostica hasta la causa**, en este orden:
   - **`CLIENT_INFO`** de la sesión, antes del ROLLBACK (`SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL`). `PRC_LOG` deja ahí el `SQLCODE` y los primeros caracteres del error, aunque el resultado sea genérico (1111, 1305).
   - **`ORA-00001`**: busca la PK por prefijo en `ALL_CONSTRAINTS` y cuenta las coincidencias de la clave entre las fuentes que insertan.
   - **`ORA-06502` en una llamada a otro paquete**: compara el largo de cada campo del `T_ENTRADA` destino con la columna real (`ALL_TAB_COLUMNS`) y con el valor enviado.
   - **El otro paquete rechaza con 1001 (entrada inválida)**: en la misma sesión, después de la operación y antes del ROLLBACK, lee lo que se escribió y llama al otro paquete directo con esos valores (`P_CONFIRMAR FALSE`). Si así pasa, el problema es lo que se le envía. Revisa:
     - que la variable armada sea la que se envía (D-9: global llena, local vacía);
     - que las banderas no traigan valores fuera de S/N (D-9: `RETIRADA = 'R'`).
   - **Compara siempre con la forma** (`DocumentacionSAI/OracleForms/fmt/<FORMA>_CLEAN.fmt`) antes de llamar defecto a algo. Cuando la forma pone una bandera en una sola rama, el paquete tampoco debe ponerla siempre (D-7).
6. **Documenta cada solicitud** en `CANDIDATOS_EXITO_CONTROLADO.md` con la regla o el defecto que la detuvo. Un rechazo es una regla que aplica.
7. **Con el ensayo en 0:** copia las filas medidas por tabla al plan, en lugar de las hipótesis. Anota también lo que **no** se escribe (en el ejemplo, ni reserva ni asientos contables para RE01/RE02).
8. **Escritura real** (F3 a F6, con autorización): anota `T0`, la persona ejecuta por el adapter y tú corres `verificar --siniestro N --desde 'T0' --etiqueta <paso>` (Flashback) después de cada paso.
   - Las tablas remotas no admiten Flashback por el DB link (`ORA-01031`): `verificar` las compara con `base_<solicitud>.json`. Toma la base justo antes del paso.
   - En el comando, `N` se reemplaza por el número del siniestro que devolvió la respuesta. En PowerShell, `<N>` literal falla porque `<` es redirección.
   - Antes de la primera escritura, revisa la colección Postman sin llamar a la base: simula en node el script de la colección y el de la request en ámbitos separados, y compara el tipo JSON de cada parámetro con el `.pks` del paquete delgado. Así se habrían visto los dos errores de F3: la función definida en otro ámbito, y el NUMBER enviado entre comillas, que da `ADAP0010`.
   - Una bitácora como `CO532_AUD_DIST` sigue creciendo después del alta real (la distribución de cobranza corre aparte). Esas filas son legítimas.
   - Si la persona ejecuta dos pasos seguidos (E3 y E4), basta una verificación desde la base anterior al primero. Para separar qué hizo cada uno, usa la hora del UPDATE del aviso (las filas de `CO532_AUD_DIST` del trigger marcan cada operación).
   - Cuando compares con una base cargada de JSON, convierte las filas a tuplas: una lista no es igual a una tupla y todas las filas se verían cambiadas. Para leer un cambio remoto, compara columna por columna.
   - `CO532_TR_SINCRONIZA_SINIESTRO` falla con `ORA-04092` (COMMIT en trigger) en cada UPDATE del aviso y deja el error en `CO532_AUD_INTEGR_SINIESTRO_SAI`. No afecta la operación, y el job `CO532_PR_SINCRONIZACION_SAI` sincroniza minutos después. Es del sistema existente: se informa, no se corrige desde la fábrica.
   - Cierra el caso con un documento de referencia (`REFERENCIA_ALTA_<siniestro>.md`): entrada, respuesta, camino por el paquete, filas por tabla y columna, lo que no se escribió y por qué, línea de tiempo y cómo repetirlo.

## Bitácoras autónomas (lección del 2026-12-02)

- `CO532_PK_INTEGRACION_SAI` lo dispara el trigger `CO532_TR_SINCRONIZA_SINIESTRO` en el UPDATE de `AVSOS_SNSTROS`. Escribe su bitácora en `CO532_AUD_DIST` (y sus errores en `CO532_AUD_INTEGR_SINIESTRO_SAI`) con `PRAGMA AUTONOMOUS_TRANSACTION` y COMMIT. **Cada ensayo que llega al UPDATE del aviso deja 1 fila confirmada**, aunque haya ROLLBACK.
- Esas filas llevan un número de siniestro que no existe, porque el consecutivo se deshizo. El próximo siniestro real del ramo lo recibirá y heredaría las filas. Van a la limpieza del DBA.
- Que un trigger no sea autónomo no basta: revisa también los paquetes que llama (`ALL_SOURCE` con `AUTONOMOUS_TRANSACTION` en el nombre del paquete).
- Filtra las bitácoras **por fecha desde t0**, no por siniestro. Si la operación falla no hay número, y la fila igual queda. Así se escapó en los primeros ensayos.
- Una señal útil: si varios ensayos seguidos reciben **el mismo número de siniestro**, la transacción principal sí se deshizo.
- **Ese número no es tuyo.** En DEV trabajan otros: el 2026101487 de los ensayos lo tomó, minutos después, un siniestro real de otro usuario, cuya distribución escribió 22 filas legítimas en la misma bitácora. Acota siempre la limpieza por **rango de `COD_AUD`** y por función, paso y fecha, nunca solo por siniestro. Vuelve a contar las filas justo antes de limpiar.
- **Quién limpia.** La fábrica y el agente no ejecutan DML (regla `compilacion-solo-objetos-nuevos`): dejan el script acotado con conteo previo, DELETE y conteo posterior. La persona puede ejecutarlo en DEV con el usuario dueño de la tabla, o pedírselo al DBA. Antes, comprueba triggers y FK hijas de la tabla (`ALL_TRIGGERS`, `ALL_CONSTRAINTS`).

## Lote de altas y trazabilidad (lección del 2026-12-03)

- **Lote de ensayos:** `tools/probar_altas_lote.py --lote <json> --confirmar-ensayo` corre N altas con ROLLBACK, mide el CRUD por tabla, comprueba la segunda sesión y deja un log append-only (`LOTE_ALTAS/log_pruebas_altas.jsonl`) y un informe. Si una rechaza, deja el código, la regla y `CLIENT_INFO`.
- **Búsqueda de candidatos en una consulta:** novedad 02 del amparo 01 (`RSGOS_RCBOS_NVDAD`, máximo por solicitud) unida a `PLZAS` (compañía 40), sin `RSGOS_VGNTES`, `SLCTDES_ESTDIOS`, `AVSOS_SNSTROS` ni `DDAS_VGNTES_ARRNDMNTOS` recientes. De 40 candidatas, las 10 ensayadas dieron código 0: la rama es estable.
- **Un lote de una sola rama solo prueba esa rama.** Varía la rama (vigente, estudiada, nunca asegurada, conceptos digitados) para encontrar reglas incumplidas.
- **Trazabilidad de reglas:** `tools/trazabilidad_reglas_alta.py` recorre `design.json` desde `PRC_ORQ_REGISTRAR` y lista, por paso, procedimientos, reglas, código de rechazo y DML del cuerpo. Sale `TRAZABILIDAD_REGLAS_ALTA.md`. Lo que no ve (consecutivo, colas `MIG_*`, historias, remotas, `CO532`) lo ponen funciones y triggers: se mide con `consultas_crud_ciclo_siniestro.sql`.
- **Señales:** varios ensayos con el mismo número de siniestro indican que el consecutivo se deshizo. `CLIENT_INFO = 'LIMITE_COBERTURA: 100'` indica que el alta llegó al cierre. Cada ensayo suma 1 fila autónoma en `CO532_AUD_DIST`; acota su limpieza por rango de `COD_AUD`.
- **No atribuyas `MIG_MOVIMIENTOS_CRM` a un caso** (trae miles de movimientos `PLZAS` de otros procesos): filtra las colas `MIG_*` por siniestro.
- **Flashback caduca (2026-12-03):** a hora y media de la línea base, `verificar` dio `ORA-01555` en las tablas leídas con `AS OF TIMESTAMP` filtradas por siniestro. Verifica dentro de la primera hora; después usa los conteos por siniestro de `trazabilidad_lote_commit.sql` y las remotas contra `base_<solicitud>.json`.
- **`CO532_AUD_DIST` se cuenta por siniestro**, no por fecha (el informe de `verificar` corta en 60 filas y mezcla otros usuarios). En un siniestro real la fila autónoma "DATOS ALISTAMIENTO" es legítima; lo que se limpia son las de los ensayos con ROLLBACK, antes de las altas reales, para que no las herede el primer siniestro.
- **Lote con COMMIT:** `generar_postman_api.py --lote-commit` genera una colección con una alta por solicitud, fechas fijas de la línea base y salto si la solicitud ya tiene siniestro guardado. Resultado del primer lote (5 de 5, siniestros 2026101490 a 2026101494): `LOTE_COMMIT/RESULTADO_5_ALTAS_COMMIT.md`.
- **Un caso negativo con valores en cero no prueba la regla si el camino feliz del mismo concepto falla.** En el lote de ramas (2026-12-03), `RE01|1|0|0||` dio 1031 igual que `RE01|2|1000000|0||` (D-13: el concepto digitado no llega a los totales). Antes de dar por buena una regla negativa, comprueba que su par válido llega al final.
- **Las correcciones destapan el siguiente defecto del mismo camino** (2026-12-03, conceptos digitados): D-13 (totales en cero, 1031) tapaba D-14 (amparo nulo, ORA-01400), que tapaba D-15 (liquidación sin periodos, 1305). Después de cada DA, repite el mismo ensayo antes de dar la rama por cerrada, y anota el código nuevo en el resultado del lote.
- **Antes de llamar defecto a una diferencia, mira la forma.** D-15 se resolvió copiando la condición del `POST-INSERT` de `VSN` (solo liquida si hay fecha desde y valor). Para el valor digitado, la forma (`DRV_VLOR_AVSDO × VSN_PRDOS`) y un conteo en DEV (37.027 contra 7) confirmaron que es mensual.
- **`ORA-01400` en un INSERT:** `CLIENT_INFO` corta el nombre de la columna. Compara qué tablas sí se escribieron en la sesión (el informe del lote lo muestra) con el orden de los INSERT del paquete, y busca quién llena la columna `NOT NULL` en esa rama.
- **Evidencia con COMMIT de una rama corregida:** arma la colección con `generar_postman_api.py --lote-commit-json <lote.json>` (parámetros propios por alta, por ejemplo `p_conceptos`), toma la línea base justo antes, y verifica con `verificar` dentro de la primera hora y con un `.sql` de conteos por siniestro que corres con `tools/ejecutar_consultas_sql.py` (solo SELECT). Ejemplo: `LOTE_RAMAS/RESULTADO_COMMIT_RAMAS.md` (2026101496 a 2026101498).
- **Antes de `--reemplazar`**, `tools/comparar_fuente_bd.py <PAQUETE> <respaldo.pkb> <nuevo.pkb>` confirma que la base es el respaldo y lista solo las líneas del cambio.
- **El ensayo de ramas** (`LOTE_RAMAS`) acepta `parametros` por caso (por ejemplo `p_conceptos` con formato `concepto|periodos|avisado|constituido|desde|hasta`) y un `esperado`. Cuando el resultado no coincide, hay un defecto o una pregunta de negocio: abre una propuesta (`PROPUESTA_Dnn_*.md`), no cambies el paquete.
- **Las historias no fechan el borrado:** `HVS_FCHA_MDFCCION` y `VLD_FCHA_MDFCCION` guardan la fecha de la fila original. Lee la operación en `HVS_OPRCION`/`VLD_OPRCION` y la hora en el UPDATE del aviso.

## Rama sin riesgo vigente ni de recibos (D-11, DA-31)

Una solicitud estudiada y nunca asegurada no tiene fecha de retiro. La forma (`BUSCA_ESTUDIO`) no carga conceptos y pide la dirección. Después de DA-31 la consulta responde 0, sin conceptos y con `REQUIERE_DIRECCION = S`. Para un alta de esta rama envía los conceptos digitados y la dirección del inmueble.

## Al terminar, informa

- Las solicitudes ensayadas con su resultado y la regla o el defecto, y los candidatos válidos.
- Las filas medidas por tabla, incluidas las remotas y las colas.
- Las bitácoras autónomas confirmadas y el estado del borrador de limpieza.
- Los defectos nuevos con su propuesta (sin aplicar si no hay aprobación) y lo que sigue pendiente de autorización.
