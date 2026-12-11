# Plan: 5 altas con COMMIT en DEV (2026-12-03)

Estado: **preparado, sin ejecutar ninguna escritura.** Las altas las ejecuta la persona por el adapter (Postman), como en el caso 2026101488.
La fábrica no ejecuta DML ni borra (reglas `compilacion-solo-objetos-nuevos` y skill `factory-exito-controlado`).

## 1. Las 5 solicitudes y por qué cumplen el perfil

Verificado con SQL el 2026-12-03 10:13 contra `RSGOS_RCBOS_NVDAD`, `PLZAS`, `RSGOS_VGNTES`, `SLCTDES_ESTDIOS`, `DDAS_VGNTES_ARRNDMNTOS` y `AVSOS_SNSTROS`.
Las 10 solicitudes del lote cumplen: ramo 12, compañía 40, póliza tipo C (colectiva), novedad 02 del amparo 01, 0 riesgos vigentes, 0 estudios,
0 deudas y 0 avisos para la mora 2026-11-23.

| # | Solicitud | Suc. | Retiro 02 amparo 01 | Arrendatarios | Conceptos | Por qué se eligió |
|---|---|---|---|---:|---|---|
| 1 | 11712225 | 6811 | 2026-11-01 | 2 | 1 concepto | Misma sucursal que la referencia; advierte 5003 |
| 2 | 11520574 | 0814 | 2026-10-01 | 3 | 2 conceptos | Único con dos conceptos (permite probar el borrado de uno después) |
| 3 | 4616379 | 6612 | 2026-10-01 | 6 | 1 concepto | Más arrendatarios: prueba `DEUDORES` remotos con 6 filas |
| 4 | 923872 | 2501 | 2026-11-01 | 3 | 1 concepto | Sucursal 2501 |
| 5 | 6589366 | 0513 | 2026-11-01 | 2 | 1 concepto | Sucursal 0513 |

Resultado esperado de cada alta (igual que el ensayo del 2026-12-03): código 0, "Siniestro registrado", advertencias 5019, 5001 y 5020 (y 5003 en 11712225 y 11520574).

## 2. Orden de ejecución

### Paso 0. Aprobaciones de F0 (la persona)

**Registro (2026-12-03):** la persona que ejecuta el lote aprobó el paso 0 en la sesión, con las tres aprobaciones descritas abajo. Queda anotada su aprobación, sin
nombre ni hora de confirmación de cada dueño. Si el DBA, el dueño del CRM o el de `CO532` dieron su visto bueno por separado, agrega aquí quién y cuándo.

DBA (tablas remotas `PSAI_PSAIJ`: `DEUDAS_CLIENTES`, `DEUDORES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION`), dueño del CRM (colas `MIG_*`)
y dueño de `CO532` (bitácora y sincronización). Sin reserva ni contabilidad en esta rama (constituido 0). Los 5 siniestros quedarán en DEV;
la vuelta atrás es **anularlos** (E4), no borrarlos.

### Paso 1. Limpiar las 10 filas autónomas **antes** de las altas

Por qué antes: las 10 filas llevan el siniestro 2026101490. La primera alta real recibirá ese número y heredaría esas filas.
Script acotado: sección 7 de `../BORRADOR_limpieza_exito_controlado.sql` (conteo previo 10, DELETE por rango `COD_AUD 223539069 a 223539078`, `FUNCION`, `PASO`,
`HIST_DISTR_COD_HIS_DIS` y `FECHA`, conteo posterior 0). Lo ejecuta la persona o el DBA con el dueño de la tabla.
**Hecho por la persona y verificado por la fábrica (solo lectura, 2026-12-03):** 0 filas en el rango `COD_AUD 223539069 a 223539078`, 0 filas del siniestro 2026101490, y las 22 filas legítimas del siniestro real 2026101487 intactas. El último siniestro asignado del ramo 12 sigue en 2026101489 y ninguna de las 5 solicitudes tiene aviso para la mora.

### Paso 2. Línea base (hecha)

`trazar_exito_controlado.py base` con mora 2026-11-23 para las 5 solicitudes, a las **10:13:55**: `../base_11712225.json`, `../base_11520574.json`,
`../base_4616379.json`, `../base_923872.json`, `../base_6589366.json`. Las 5 tienen 0 filas en deuda, aviso y `DEUDAS_CLIENTES`.
Si las altas se corren otro día, repite `base` con la mora y la fecha del día.

### Paso 3. Altas por Postman (la persona)

Colección `../PKG_RGSTRO_SNSTROS_API.lote_commit.postman_collection.json` (generada con `python -X utf8 tools/generar_postman_api.py --lote-commit --salida <carpeta>`),
environment `PKG_RGSTRO_SNSTROS_API - DEV` con `habilitarEscritura = SI`. Trae 5 requests ya parametrizadas, **L1 a L5**, en el orden de la tabla 1.
Corre una por una; no hay que cambiar variables. Valores fijos de la colección: `usuarioExito = QA_EXITO_CTRL`, `avisoLote = 2026-12-03`, `moraLote = 2026-11-23`
(no se recalculan, coinciden con la línea base). Solicitud y sucursal van como NUMBER en el cuerpo (evita `ADAP0010`).

- Cada request guarda el siniestro en `siniestroLote<solicitud>` y, si esa variable ya tiene valor, se omite: no se repite un alta confirmada.
  Vacía la variable solo si el alta no se confirmó.
- Se omite fuera de DEV o sin `habilitarEscritura = SI`.
- Si cambia el día, no la corras: repite la línea base y regenera la colección con otras fechas.

Validada sin llamar a la base (`node tools/validar_coleccion_lote.js <ruta absoluta>`): JSON, sintaxis de los scripts y tipos NUMBER.

Cuerpo de cada request (con `p_confirmar S`):

```json
{"owner":"ADMSISA","package":"PKG_RGSTRO_SNSTROS_API","procedure":"PRC_REGISTRAR_SINIESTRO_API",
 "parameters":{"p_usuario":"QA_EXITO_CTRL","p_nmro_slctud":<SOLICITUD>,"p_cdgo_sucursal":<SUCURSAL>,"p_cdgo_compania":40,
 "p_rol_usuario":null,"p_fcha_aviso":"2026-12-03","p_fcha_mra":"2026-11-23","p_nmro_snstro":null,"p_ram_cdgo":null,
 "p_cdgo_ampro":null,"p_cdgo_causa":null,"p_vlor_slvmnto_rcbro":null,
 "p_direccion_inmueble":"DIRECCION DE PRUEBA QA EXITO CONTROLADO","p_dias_dsfse":null,"p_vlor_dsfse":null,
 "p_conceptos":null,"p_confirmar":"S"},"useCache":false}
```

Anota por cada alta: `p_nmro_snstro_out`, hora de `fecha_inicio` y `id_transaccion`. Una alta por vez, en el orden de la tabla 1.

### Paso 4. Verificación (la fábrica, solo lectura)

Una vez ejecutadas las 5, pasa los números de siniestro. Por cada solicitud:

```
python -X utf8 tools/trazar_exito_controlado.py verificar --solicitud <SOL> --sucursal <SUC> --mora 2026-11-23 --siniestro <SINIESTRO> --desde "2026-12-03 10:13:55" --etiqueta lote_alta_<SOL>
```

Las remotas se comparan con `base_<SOL>.json`. Complementa con `trazabilidad_lote_commit.sql` (consultas 1 a 8, solo lectura, agrupadas para las 5).

## 3. Qué debe verse después del COMMIT (por solicitud)

| Tabla | Filas |
|---|---|
| `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `SNSTROS_NUEVOS` | 1 cada una |
| `VLRES_SNSTROS` y `VLRES_DDAS` | 1 por concepto (2 en 11520574) |
| `DDAS_ARRNDTRIOS` y `DEUDORES` (remota) | 1 por arrendatario (2, 3, 6, 3, 2) |
| `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` (remotas) | 1 cada una |
| `MIG_AVSOS_SNSTROS`, `MIG_AMPROS_SNSTROS` | 1 cada una |
| `MIG_VLRES_SNSTROS` y `MIG_VLRES_DDAS` | 1 por concepto |
| `NMRCION_SNSTROS` | último asignado sube 1 por alta (de 2026101489 a 2026101494 si nadie más da altas) |
| `CO532_AUD_DIST` | 1 fila "DATOS ALISTAMIENTO" por alta, y minutos después ~24 filas de la distribución de cobranza |
| `MVNTOS_RSRVA`, `INTRFAZ_CNTBLE`, `LQDCNES*`, `DIRECCIONES` | 0 (sin reserva, contabilidad, liquidación ni dirección nueva) |

Diferencias aceptables: números de siniestro, secuencias, montos y el gestor asignado por cobranza. Si una alta rechaza, no queda nada confirmado; el código y
`CLIENT_INFO` de la sesión indican la regla.

## 4. Efectos que quedan en DEV tras las 5 altas

- 5 siniestros reales en estado 01 (`QA_EXITO_CTRL`), con 5 deudas vigentes, cola del CRM y 4 tablas remotas escritas por solicitud.
- La distribución de cobranza asignará gestor a cada uno y el job `CO532_PR_SINCRONIZACION_SAI` los sincronizará.
- Para devolverlos al estado inicial hay que **anularlos** (E4, deja estado 06/02 y 5 UPDATE con `ORA-04092` benigno en la bitácora de integración). No se borran filas.
