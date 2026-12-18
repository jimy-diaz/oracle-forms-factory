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

## Ensayos de avisos y de modificación (lección del 2026-12-11)

- **Los avisos del registro se comprueban aquí.** El alta con barrera ZZ no devuelve advertencias (solo un registro exitoso las devuelve). Un lote de ensayo con ROLLBACK (`probar_altas_lote.py`) sí las lista en `Advertencias:` del informe. Resultado medido: 5014 (RN-086) apareció en 3 de 3 altas retiradas con el canon `01` en 3 periodos (`"p_conceptos": "01|3|1000000|1000000||"`, sin fechas para que cargue la mora), junto con 5001, 5019 y 5020. 5020 (RN-155-A) sale en toda alta retirada exitosa.
- **Un lote por aviso.** Escribe el lote con los parámetros que activan la rama (`lote_avisos_<fecha>.json`) y compara las advertencias del informe con el código esperado.
- **Modificación con cambio de mora (5008, RN-268):** el aviso se emite, pero el UPDATE de `DVA_FCHA_MRA` en `PRC_ACTUALIZAR_DEUDA_MORA` falla con `ORA-02292` (`ADMSISA.SNA_DVA_FK`, hay avisos hijos) y el resultado es 9999. Los dos ensayos (mora 2026-10-02 y 2026-09-30 sobre el siniestro 2026101484) dieron lo mismo. Es candidato a defecto D-19: el paquete cambia la llave de la deuda sin mover los avisos que la referencian. Falta confirmar con la restricción (¿diferible?, ¿regla de borrado?) y con el orden de `POST` de la forma antes de proponer la corrección. Toda modificación parte de un siniestro existente, que ya tiene aviso hijo, así que el 5008 exitoso no es alcanzable con el paquete tal como está.
- **Traza de un ensayo:** `tools/trazar_ensayo_api.py --lote <json> --indice N --confirmar-ensayo [--ultimas 14]` corre un ítem del lote con ROLLBACK, muestra código, advertencias, `CLIENT_INFO` y las líneas `[TRZ]` que importan. Sirve para ubicar la excepción (`*** EXCEPCION sqlcode=...`) sin abrir un cliente SQL.
- **Un rechazo 9999 no es opaco:** la traza dice qué rutina falló y `CLIENT_INFO` trae el `SQLCODE`. El 9999 viene de `PRC_MAPEAR_EXCEPCION` con un error no mapeado.
- **Cada ensayo suma filas autónomas.** En esta sesión: 3 altas y 2 modificaciones rechazadas dejaron 1 fila cada una en `CO532_AUD_DIST`, y las rechazadas también 1 en `CO532_AUD_INTEGR_SINIESTRO_SAI`. Anótalas con la ventana de tiempo para el borrador de limpieza del DBA.
- **Espera a que termine el lote.** Un lote de 3 altas tarda más de un minuto: no mates el proceso por verlo "colgado" (se mata solo un proceso propio, y comprobando antes cuánto lleva). Si la salida llega vacía, espera y revisa el informe más reciente de `LOTE_ALTAS/`.
- **VPN.** Si aparece `ORA-12170` en medio de la sesión, la VPN cayó: reconecta y repite la consulta pendiente; los ensayos anteriores ya hicieron ROLLBACK por sí solos (la sesión se cierra).

## Riesgo vigente, semillas y limpieza (lecciones del 2026-12-16)

- **Riesgo vigente ya registra.** Tras DA-38 a DA-40 (D-8, D-23, D-24) un alta vigente da 0 y escribe liquidación, reserva (`MVNTOS_RSRVA` y detalle), interfaz contable y límite. Candidatas libres: pólizas colectivas tipo `C` de `RSGOS_VGNTES`, con canon 01 y cuota 02 en `RSGOS_VGNTES_AVLOR` (amparo 01), de 1 a 3 `RSGOS_VGNTES_NITS`, sin avisos, sin deudas y sin estudio. La consulta tarda varios minutos: córrela en un script con la conexión de la fábrica y escribe a archivo. Algunas tienen solo el concepto 01 (12313540): mira `RSGOS_VGNTES_AVLOR` antes de armar casos de la cuota.
- **Medir contra un oráculo, no contra el paquete.** `tools/medir_alta_vigente.py --solicitud N --sucursal S --mora AAAA-MM-DD [--dias-desfase 60] --confirmar-ensayo` hace el alta con ROLLBACK, lee en la misma sesión reserva, valores, deuda, aviso y límite, y los da junto al oráculo de `RSGOS_VGNTES_AVLOR` y `PLZAS`. Así se probaron RN-164 a RN-166 (reserva = suma de canon y cuota por los meses de reserva), RN-076 (desfase = días/30 por canon más cuota) y RN-200 (RE01 y RE02 = días/30 por cada valor), y se halló D-24 (la suma de valores no cuadraba con el avisado del aviso).
- **`p_dias_dsfse`** activa el desfase en el alta. Con 60 días deja RE01 y RE02 con 2 periodos y `DVA_DIAS_DSFSE` / `DVA_VLOR_DSFSE` en la deuda.
- **Semillas.** Una semilla de deuda sin aviso (RN-013) hace que `probar_altas_lote.py` omita la solicitud: pon `"permitir_deuda_previa": true` en el ítem del lote. La semilla de límite de cobertura (RN-160 a RN-162) en una retirada llega a objetar y `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION` rechaza con `ORA-20021` si no hay liquidación de concepto con estado de cuenta `S`: esos casos necesitan una solicitud vigente.
- **El número de siniestro se reutiliza.** Un ensayo con ROLLBACK consume el siguiente número del consecutivo y lo deshace; el alta real siguiente vuelve a usar ese mismo número. Las filas autónomas del ensayo y las legítimas del COMMIT quedan con el mismo siniestro. El borrador de limpieza se acota por `COD_AUD` / `ID_INT_SIN_SAI` exactos **y** por hora, nunca solo por siniestro. Ejemplos: `BORRADOR_limpieza_filas_autonomas_2026-12-16.sql` y `BORRADOR_limpieza_ensayo_altas_vigentes_2026-12-16.sql`, con conteo previo, DELETE comentado con el número esperado y comprobación final de que las filas reales siguen.
- **Una anulación con riesgo vigente** libera la reserva (fila tipo `N` en `DTLLE_MVNTOS_RSRVA`) y copia la liquidación anulada a `LQDCNES_DTLLE_BK` e `_IMG`. El ensayo no lo ve (la anulación da 1301 sin caso de cobranza): en una campaña van a `solo_commit_tablas` y se comprueban con invariantes (skill `factory-campana-commit`).
- **Borrar RE02 con riesgo vigente** elimina la liquidación del siniestro (`FU_BORRA_LIQ` de la forma borra detalle y cabecera sin filtrar concepto). Es comportamiento heredado: anótalo para negocio, no lo corrijas.

## Cambiar seguro de liquidación con COMMIT (lecciones del 2026-12-16)

- `PRC_CAMBIAR_SEGURO` llega a `PKG_OPERACION.PRC_NOVEDADES`, que hace COMMIT propio: no se ensaya con ROLLBACK. Se corre con `tools/campana_cambiar_seguro.py correr --casos CS-xx --confirmar-commit`, un caso a la vez y solo sobre `siniestros_permitidos` de `campana_cambiar_seguro.json` (agrega ahí los siniestros propios nuevos). Lánzalo en segundo plano (`control_pwsh_process`): tarda más de un minuto y la terminal lo corta.
- **Con el paquete instrumentado, el caso guarda la traza** (`"traza"` en `campana_cambiar_seguro_resultados.json`, líneas `[TRZ]` de `DBMS_OUTPUT`). La traza deja el `SQLERRM` completo en cada manejador de excepción, incluida la columna de un `ORA-01407`, que `CLIENT_INFO` corta a 64 caracteres.
- Un 9999 sin cambios en Flashback no escribió nada aunque haya COMMIT: `PRC_NOVEDADES` hace ROLLBACK ante su error. Igual comprueba Flashback y las filas autónomas en cada caso.
- **Unidades de la entrada de cambiar seguro:** `P_VLOR_AVSDO` es el avisado **mensual** y `P_VLOR_AVSDO_PREVIO` el **total** anterior (mensual por periodos). Compara `P_VLOR_AVSDO` con el asegurado mensual de `RSGOS_VGNTES_AVLOR`: mayor da 1101 (RN-097, aumento), menor 1103 (RN-095, disminución). CS-20 se armó como disminución tomando 840.000 como total y era un aumento; si el esperado sale mal por el dato, reclasifica el caso al id de catálogo cuyo esperado sí coincide con la condición (con nota en `reclasificado`), nunca cambies el esperado del catálogo.
- **Cada caso con COMMIT cambia el riesgo vigente de la solicitud** (asegurado, primas, novedad 04 en `RSGOS_RCBOS_NVDAD`): el caso siguiente sobre el mismo siniestro parte de esos valores (CS-21 usa como previo el avisado que dejó CS-20). Declara `depende_de` y verifica con SELECT el estado final: asegurado nuevo, `VLRES_SNSTROS` con avisado = constituido (RN-096), amparo y aviso recalculados.
- **Casos que esperan 0 en cambiar seguro:** con `P_ADICIONALES = N` todo cambio da una notificación (1101 si el avisado mensual es mayor o igual al asegurado, 1103 si es menor), así que no sirve para los casos de catálogo que esperan 0. Con `P_ADICIONALES = S` y avisado menor al asegurado no hay notificación y el cambio de seguro se ejecuta igual: resultado 0 (CS-22, CS-23). Declara `catalogo` vacío al correr y anota la evidencia después de comparar fotos.
- **Oráculo por regla con fotos:** `tools/estado_cambio_seguro.py --solicitud N --siniestro S --salida <foto>.json` antes y después de cada caso (carpeta `campana_cambiar_seguro_fotos/`). Compara: asegurado vigente = avisado mensual nuevo; `RVI_VLOR_ASGRDO_BIEN` = anterior - constituido mensual previo + nuevo (RN-209); `VLRES_SNSTROS` avisado = constituido = nuevo por periodos (RN-096); amparo y aviso = anterior - previo + nuevo total (RN-NEW-03); novedad 04 (RN-NEW-09).
- **Lo que no se ve en la base:** `PRC_NOVEDADES` puede repetir una novedad del mismo periodo sin crear fila nueva, y guarda la fecha de la novedad como `01:01:00` aunque el paquete envíe `12:01:06` (RN-206 queda sin probar). La corrección de liquidaciones del canon (RN-NEW-13, RN-214-A) y los acumulados de constituido (RN-NEW-04) solo corren con aviso de aumento `A`. Una consulta de deudas con fecha de desocupación unida a avisos y pólizas tardó más de 6 minutos sin terminar: acótala por fecha o por solicitud.
- Bloqueos encontrados en orden: D-38 (dos direcciones por solicitud, `ORA-01422`), D-39 (destino del estudio por otra llave), D-40 (`VALOR_ANT` nulo: se mandaba el constituido total aún no calculado en vez del constituido mensual anterior, `DRV_VLOR_CNSTTDO`). Los tres corregidos (DA-26 y DA-27); desde el 2026-12-16 cambiar seguro con riesgo vigente escribe. Para leer una rutina externa y su firma: `tools/leer_rutina_bd.py PKG_OPERACION <RUTINA>` y `ALL_ARGUMENTS`; para ubicar la sentencia que falla, busca en `ALL_SOURCE` el `UPDATE` de la tabla del error y compara cada expresión con los parámetros que manda el paquete.

## Lote de COMMIT del 2026-12-11: receta que funcionó

1. **Elige solicitudes libres** (0 avisos y 0 deudas) con una consulta acotada; otros usuarios registran en el ramo, así que no uses una solicitud de un lote anterior con otra mora (RN-031 y RN-NEW-35 rechazan por doble reporte).
2. **Ensaya antes con ROLLBACK** (`probar_altas_lote.py`) y toma las filas autónomas: cada ensayo con alta suma 1 fila en `CO532_AUD_DIST` con el siniestro que se deshizo.
3. **Limpieza por la persona o el DBA antes de las altas**, con una sección nueva del borrador acotada por `COD_AUD`, `FUNCION`, `PASO`, `HIST_DISTR_COD_HIS_DIS` y ventana de fecha. Verifica en solo lectura: filas del rango en 0, filas del siniestro en 0, consecutivo sin cambio.
4. **Línea base** (`base --mora ...`) y colección (`generar_postman_api.py --lote-commit-json`), validada con `node tools/validar_coleccion_lote.js`.
5. **La persona corre la colección.** Luego `verificar --solicitud N --sucursal S --mora M --siniestro X --desde 'AAAA-MM-DD HH:MM:SS' --etiqueta ...` por siniestro, dentro de la primera hora.
6. **Cuenta `CO532_AUD_DIST` por siniestro**, no por fecha (el informe suma otros). Las filas de un siniestro real no se limpian.
7. **Dos cosas no las ve la fábrica:** las advertencias de la respuesta de Postman (pídele a la persona que confirme el aviso que buscabas) y las bitácoras nuevas que otros procesos agregan después.
- **Borrar concepto, anular y modificar (2026-12-11):** `tools/ensayar_operacion_api.py --operacion <PRC_..._API> --solicitud N --siniestro X --mora M [--parametros '{...}'] --salida <json> --confirmar-ensayo` ensaya con ROLLBACK, segunda sesión y CRUD por tabla. La colección con COMMIT sale de `generar_postman_api.py --operaciones-commit-json <json>` (borrar concepto y anular; cada request se marca `hecho<Operacion><siniestro>` y no se repite).
  - Borrar el único concepto rechaza con 1036 (RN-NEW-104): elige un siniestro con dos conceptos (por ejemplo los de RE01 y RE02).
  - Una modificación de valores (`PRC_REGISTRAR_SINIESTRO_API` con `p_nmro_snstro`) rechaza siempre con 1022 por D-20 (amparo nulo en el contexto). No la incluyas en un lote de COMMIT hasta que se corrija.
  - Anular y borrar dejan 1 fila autónoma en `CO532_AUD_INTEGR_SINIESTRO_SAI` por el UPDATE del aviso (error ORA-04092 del trigger CO532). Lleva el número de un siniestro real, así que no se hereda.
  - Antes de tomar una línea base nueva de una solicitud que ya tiene `base_<sol>.json`, copia la anterior (`base_<sol>_<fecha>.json`): `base` la sobrescribe.
  - Resultado con COMMIT (2026-12-11): borrar RE02 de 2026101491 y anular 2026101508 cambiaron exactamente las tablas del ensayo. La anulación suma unas 7 filas legítimas de distribución en `CO532_AUD_DIST`; el borrado, 1.
  - `verificar` con `--desde "AAAA-MM-DD HH:MM:SS"`: pásalo como un solo argumento. Con `Start-Process -ArgumentList` la fecha se parte en dos y la herramienta falla; córrelo directo con redirección a archivo.
- **Desfase, reserva y límite (2026-12-11):** exigen valor asegurado vigente (`RSGOS_VGNTES_AVLOR`). En una solicitud retirada, un alta con `p_dias_dsfse` rechaza con 1037 RN-078-A (regla correcta) y ninguna alta escribe reserva. La rama vigente rechaza con 1022 RN-NEW-90 (D-8): hasta resolver D-8 no hay éxito controlado posible para esas reglas. Comprueba antes `SELECT COUNT(*) FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :sol`.
- **Salida de la terminal poco fiable:** con procesos que tardan, la salida puede llegar vacía o cortada. Usa `Start-Process -Wait -RedirectStandardOutput` o la opción `--salida` de las herramientas y lee el archivo.
- **PowerShell:** un `foreach` sobre un arreglo de arreglos (`@(@(a,b),@(c,d))`) no ejecutó los comandos y no dio error; lanza cada comando por separado y comprueba que el archivo de salida exista.

## Lote de COMMIT del 2026-12-14: evidencia para la guía QA

1. **Limpia antes y verifica.** Las filas autónomas de ensayos viejos (secciones 12 y 13 del borrador, siniestro 2026101509) se borraron antes de las altas. Así el siniestro real que recibió ese número no heredó nada. Comprueba también, con Flashback (`AS OF TIMESTAMP`), que no desaparecieron filas ajenas: los COD_AUD que el borrador marca como ajenos pueden haberse ido antes por otra causa.
2. **Confirma solo lo necesario.** Si las solicitudes también sirven para otra comparación (por ejemplo registrarlas con la forma, método B), confirma una por rama y deja las demás libres. Un alta con COMMIT hace que la forma rechace después esa solicitud con 1102.
3. **Mora por alta en un solo lote:** `generar_postman_api.py --lote-commit-json` acepta `"parametros": {"p_fcha_mra": "AAAA-MM-DD"}` por alta, y reemplaza la mora común del lote. Comprueba en la colección que cada request lleva la suya.
4. **Evidencia por regla, no por operación.** Un caso del catálogo se marca en `evidencias_exito.json` (`via: commit`) solo si lo escrito coincide con lo que dice la regla en el código de la forma, y con un valor que no sale del paquete. Ejemplo: RN-117-B y RN-NEW-71, con RE01 de 2 periodos, desfase 0 y avisado igual a 2 veces el canon del último recibo (`RSGOS_RCBOS_AVLOR`). Lee la rama de la forma (`.fmt`) antes de marcar: RN-117-B habla de un desfase del concepto '01' que no aplica porque el concepto ya es RE01.
5. **Después:** `clasificar_no_ejecutables.py --run ...` y `generar_guia_qa.py` (interno y `--perfil compartible`). El resultado va en `RESULTADO_COMMIT_<fecha>.md` con las filas por tabla y lo que no se escribió.
- **Anulación:** el ensayo (`ensayar_operacion_api.py --operacion PRC_ANULAR_SINIESTRO_API`) deja 1 fila autónoma en `CO532_AUD_INTEGR_SINIESTRO_SAI` por ensayo (el `ORA-04092` del trigger CO532) y ninguna en `CO532_AUD_DIST`. Llevan el número de un siniestro real, así que no se heredan; su limpieza es opcional (sección 14).
- **No anules el siniestro que es evidencia de un hallazgo.** `TC-HALLAZGO-D22` usa el 2026101509 con su deuda vigente: si se anula, la deuda pasa a 04 y el caso ya no sirve.
- **Los procesos que la terminal corta pueden seguir corriendo.** El 2026-12-14 un ensayo "cortado" terminó en segundo plano y otro lanzado después repitió el mismo siniestro. Antes de relanzar, revisa los archivos de salida y la bitácora.

## Al terminar, informa

- Las solicitudes ensayadas con su resultado y la regla o el defecto, y los candidatos válidos.
- Las filas medidas por tabla, incluidas las remotas y las colas.
- Las bitácoras autónomas confirmadas y el estado del borrador de limpieza.
- Los defectos nuevos con su propuesta (sin aplicar si no hay aprobación) y lo que sigue pendiente de autorización.
