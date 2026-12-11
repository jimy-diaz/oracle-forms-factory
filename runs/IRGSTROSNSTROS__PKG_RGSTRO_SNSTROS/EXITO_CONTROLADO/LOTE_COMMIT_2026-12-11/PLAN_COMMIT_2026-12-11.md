# Plan: 3 altas con COMMIT en DEV (2026-12-11)

Estado: **ejecutado el 2026-12-11 (10:29 a 10:31) y verificado: siniestros 2026101506 a 2026101508. Ver `RESULTADO_COMMIT_2026-12-11.md`.** Texto original: preparado, sin ejecutar ninguna escritura. Las altas las ejecuta la persona por el adapter (Postman), como en los lotes del 2026-12-03. La fábrica solo lee y verifica
(reglas `compilacion-solo-objetos-nuevos` y skill `factory-exito-controlado`).

Objetivo: dejar en base evidencia real de solicitudes retiradas sin estudio y del aviso 5014 (RN-086), que no se puede comprobar con casos de rechazo.

## 1. Las 3 altas

Aviso 2026-12-11, mora 2026-12-01, usuario `QA_EXITO_CTRL`, `p_confirmar S`. Las 3 se ensayaron con ROLLBACK el 2026-12-11 y dieron código 0, `LIMITE_COBERTURA: 100`, segunda sesión sin filas y tablas restauradas.

| Request | Solicitud | Suc. | `p_conceptos` | Advertencias esperadas |
|---|---|---|---|---|
| L1 | 5853004 | 814 | `01\|3\|1000000\|1000000\|\|` | 5019, 5001, **5014**, 5020 |
| L2 | 11647355 | 2501 | carga automática | 5019, 5001, 5020 |
| L3 | 5063598 | 6811 | carga automática | 5019, 5001, 5020 |

Respuesta esperada: código 0, "Siniestro registrado". Sin reserva ni contabilidad (no aparecen tablas de reserva en el ensayo).
Las 3 solicitudes tenían 0 avisos y 0 deudas antes de empezar (verificado 10:05). Otras personas siguen registrando en el ramo 12 (último siniestro: 2026101505): los números que reciban las altas se leen de la respuesta, no se asumen.

Lo que escribe cada alta (medido en el ensayo con ROLLBACK de L1): `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`, `VLRES_DDAS`, `SNSTROS_NUEVOS`, `LMTES_IND_RSGOS` (1 fila c/u),
`DDAS_ARRNDTRIOS` y `DEUDORES` remota (1 por arrendatario), `NMRCION_SNSTROS` (+1), colas `MIG_AVSOS_SNSTROS`, `MIG_AMPROS_SNSTROS`, `MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS`,
`DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO` y `CARPETA_UBICACION` remotas, y 1 fila de `CO532_AUD_DIST`.

## 2. Orden de ejecución

### Paso 0. Aprobaciones de F0 (la persona)
Las mismas de los lotes del 2026-12-03: DBA (tablas remotas `PSAI_PSAIJ`), dueño del CRM (colas `MIG_*`) y dueño de `CO532` (bitácora y sincronización). Registro: el 2026-12-11 la persona
pidió los COMMIT reales en DEV y **aprobó el paso 0 en la sesión con el usuario `jidiaz`** (las tres aprobaciones descritas arriba). Queda anotada su aprobación, sin la hora de confirmación de cada dueño.
Si el DBA, el dueño del CRM o el de `CO532` dieron su visto bueno por separado, agrega aquí quién y cuándo. La vuelta atrás es **anular** el siniestro (E4), no borrarlo.

### Paso 1. Limpiar las 6 filas autónomas **antes** de las altas
Por qué antes: las 6 filas de los ensayos de hoy llevan el siniestro 2026101506. La primera alta real recibirá ese número y las heredaría.
Script acotado: sección 10 de `../BORRADOR_limpieza_exito_controlado.sql` (conteo previo 6, `DELETE` por `COD_AUD` 223539485 a 223539488, 223539492 y 223539493, `FUNCION`, `PASO`,
`HIST_DISTR_COD_HIS_DIS` y `FECHA`, conteo posterior 0). No toques `COD_AUD` 223539489 a 223539491: no son de la fábrica. Lo ejecuta la persona o el DBA con el dueño de la tabla.
Avísame cuando esté hecho y lo verifico (solo lectura) antes de las altas.

### Paso 2. Línea base (hecha, 10:13)
`trazar_exito_controlado.py base --mora 2026-12-01` para las 3 solicitudes: `../base_5853004.json`, `../base_11647355.json`, `../base_5063598.json`.
Si las altas se corren otro día, repite `base` con la mora y la fecha del día y regenera la colección con otras fechas.

### Paso 3. Altas por Postman (la persona)
Colección `PKG_RGSTRO_SNSTROS_API.lote_commit_avisos.postman_collection.json` (en esta carpeta), environment `PKG_RGSTRO_SNSTROS_API - DEV` con `habilitarEscritura = SI`.
Trae 3 requests, **L1 a L3**. Corre una por una; no hay que cambiar variables. Valores fijos: `usuarioExito = QA_EXITO_CTRL`, `avisoLote = 2026-12-11`, `moraLote = 2026-12-01`.
Solicitud y sucursal van como NUMBER en el cuerpo (evita `ADAP0010`). Cada request guarda el siniestro en `siniestroLote<solicitud>` y se omite si esa variable ya tiene valor;
vacíala solo si el alta no se confirmó. Se omite fuera de DEV o sin `habilitarEscritura = SI`.
Validada sin llamar a la base (`node tools/validar_coleccion_lote.js`): JSON, sintaxis de los scripts y tipos NUMBER.

### Paso 4. Verificación (la fábrica, solo lectura)
Dentro de la primera hora (el Flashback caduca): conteos por siniestro de las tablas locales, remotas contra `base_<solicitud>.json`, advertencias de la respuesta (5014 en L1) y filas de
`CO532_AUD_DIST` por siniestro. Resultado en `RESULTADO_COMMIT_2026-12-11.md`.

## 3. Qué avanza en los datos de prueba

- Tres siniestros reales en DEV de solicitudes retiradas sin estudio, con la evidencia por tabla.
- RN-086 (5014) y RN-155-A (5020) pasan de "verificado por traza y ensayo" a "verificado con COMMIT real".
- Los siniestros quedan disponibles para los casos de éxito de modificación, borrado de concepto y anulación (grupo D), sobre datos propios.
