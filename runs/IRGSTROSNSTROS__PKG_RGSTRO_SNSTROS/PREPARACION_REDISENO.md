# Preparación del rediseño de `PKG_RGSTRO_SNSTROS` (registro)

**Estado: preparado, no ejecutado.** El diseño vigente (`design.json`) y los dos gates firmados por `jidiaz` el 2026-11-18 siguen intactos. Fecha: 2026-11-20.

## Qué falta para poder ejecutarlo

1. Decidir el **orden** (sección 3): recomiendo rediseñar liquidación primero.
2. Revisar `PROPUESTA_DECISIONES_REDISENO.md` y copiar a `decisiones_aprobador.md` las decisiones que apruebes. **Dos requieren tu elección o la de negocio:** `DA-21` (opción A, B o C para `CARPETA_UBICACION`) y `DA-25` (si `TRG_VALDA_VLD` duplica filas de `VLRES_DDAS`).
3. Confirmar con el DBA lo de las tablas remotas (`DA-21` y `DA-22`).

## 1. Por qué rediseñar

El diseño vigente se aprobó con un diccionario de 50 tablas y sin triggers. Hoy el diccionario tiene 134 tablas, 5 remotas y 170 triggers. Con eso, el diseño vigente tiene estos problemas:

| # | Hallazgo | Evidencia | Se corrige con |
|---|---|---|---|
| 1 | `PRC_CARGAR_FECHA_PAGO` nombra `SNA_FCHA_PGO` y `SNA_PRDO` como si fueran columnas de `AVSOS_SNSTROS`; no existen. Es el error que hace fallar `verify` en liquidación | Verificación previa al Gate 2 (2 hallazgos) | `DA-20` |
| 2 | El diseño escribe `CARPETA_UBICACION`, una tabla de **otra base** (`PSAI_PSAIJ.WORLD`), con la regla `R-G6-017`, y la sección de transacción no lo dice | `OBJ-08` | `DA-21` |
| 3 | 4 triggers que el diseño dispara escriben `DEUDAS_CLIENTES` y `DEUDORES`, también remotas | `OBJ-08` | `DA-22` |
| 4 | `TRG_VALDA_VLD` inserta en `VLRES_DDAS`, que el diseño también escribe | `OBJ-01` | `DA-25` (pregunta abierta) |
| 5 | 15 triggers de tablas escritas registran `USER` en vez de la persona | `OBJ-06` | Fuera del paquete (igual que `DA-27` de AMPRS) |

**Lo que no cambia:** las 4 operaciones públicas (`PRC_CONSULTAR_SOLICITUD`, `PRC_REGISTRAR_SINIESTRO`, `PRC_ANULAR_SINIESTRO`, `PRC_BORRAR_CONCEPTO`) y las 307 reglas que aplican; el código valida que todas queden cubiertas.

## 2. Lo que los datos nuevos ya resuelven

| Tema | Resultado |
|---|---|
| `D-03` (6 triggers de los que depende el diseño) | Todos `ENABLED`. `AUT_ESTDOS_DVA` y `ANULA_SINIESTRO` no asignan columnas de `NEW` y el segundo no escribe. Propuesto cerrar en `DA-23` |
| `D-02` (11 rutinas, ¿de la base o de la forma?) | 10 existen en la base; `F_POLIZA_PROVISORIA` es una unidad interna de la forma (17 líneas) y hay que reimplementarla. Propuesto en `DA-24` |
| Firma de `FECHA_INGRESO_SEG` | Faltaba en el diccionario. Consultada y agregada: 5 parámetros, devuelve `DATE`. Ya está en el brief |
| Tablas remotas | El brief las marca como «TABLA REMOTA, no inventes columnas» (4 en este diseño) |

## 3. Orden recomendado: liquidación primero

Registro **invoca 5 operaciones públicas de liquidación** (`PRC_GENERAR_LIQUIDACION`, `PRC_CAMBIAR_LIQUIDACION`, `PRC_BORRAR_LIQUIDACION_CONCEPTO`, `PRC_VALIDAR_CUOTA`, `PRC_VALIDAR_EDICION_CONCEPTO`) con el tipo `PKG_LQDCN_SNSTROS.T_ENTRADA`, y el diseño de registro lee sus firmas de `runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/design.json`. Las 5 existen como públicas hoy.

Liquidación también tiene lo suyo pendiente: 3 hallazgos de `verify` (los mismos 2 de columnas del punto 1 y un `COMMIT` en `PRC_FINALIZAR_TRANSACCION`, sección 1). Corregirlos no debería cambiar sus operaciones públicas, pero **sí puede cambiar los campos de su `T_ENTRADA`**, y registro los rellena al invocarla.

| Orden | Ventaja | Riesgo |
|---|---|---|
| **A. Liquidación, luego registro** | Registro se diseña contra las firmas definitivas | Dos diseños seguidos y dos aprobaciones |
| B. Registro, luego liquidación | Empiezas por lo que ya tienes preparado | Si cambia `T_ENTRADA`, hay que rediseñar registro otra vez |

Para la opción A, liquidación necesita su propio borrador de decisiones (el equivalente de `DA-20` y qué hacer con el `COMMIT` de la sección 1). No lo preparé porque pediste registro; lo hago si eliges A.

## 4. Pasos y comandos

Define las variables una vez (PowerShell, desde `PoC_Factory`):

```powershell
$p = "--forma IRGSTROSNSTROS --alcance F2,F3,F4,F5,F6,F8,F9,F10,F11,F12,F15,F16,F17 --paquete PKG_RGSTRO_SNSTROS".Split(" ")
```

| Paso | Comando | Quién | Qué pasa |
|---|---|---|---|
| 0 | Respaldo | Hecho | `respaldos/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_antes_rediseno_2026-11-20/`: `design.json`, `design.md`, gates, `rules.json`, decisiones, diccionario y brief nuevo |
| 1 | Copiar a `decisiones_aprobador.md` las decisiones aprobadas | Persona | El diseño las lee con prioridad sobre el catálogo |
| 2 | `python orchestrator.py @p --fase design --forzar` | Agente | **Invalida el Gate 2** (cambia `design.json`). Entre 18 y 30 minutos: las tres ejecuciones anteriores tardaron 1077, 1137 y 1626 s con un brief de 255 KB; el actual es de 297 KB. Si el servicio está saturado, el runner reintenta solo |
| 3 | Revisar `design.md` | Persona | Debe mostrar «Sin columnas inexistentes» en la verificación previa y la transacción debe nombrar `CARPETA_UBICACION` si elegiste `DA-21` A |
| 4 | `python orchestrator.py @p --fase aprobar-diseno --aprobador "tu.usuario"` | Persona | Nuevo Gate 2. Se niega si quedan columnas inexistentes salvo `--aceptar-hallazgos "motivo"` |
| 5 | `python orchestrator.py @p --fase generate` | Agente | Registro nunca se ha generado. Con AMPRS (202 procedimientos) tardó 1649 s; es una referencia, no una medición de esta corrida |
| 6 | `python orchestrator.py @p --fase verify` | Código | Hallazgos esperados: 0. Revisa los avisos `OBJ-xx` |
| 7 | `python tests/baseline.py snapshot --run IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` | Persona | Congela la nueva línea base. Antes de este paso, `baseline.py check` **fallará** para esta corrida: un diseño regenerado cambia los nombres de procedimientos (en AMPRS solo coincidieron 70 de 202) |

Si el paso 2 falla después de empezar, `design.json` puede haberse borrado: se restaura con `Copy-Item respaldos\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_antes_rediseno_2026-11-20\design.json runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS\design.json` y el Gate 2 vuelve a ser vigente.

## 5. Qué revisar en el diseño nuevo

- Las 4 operaciones públicas siguen y las 5 invocaciones a `PKG_LQDCN_SNSTROS` coinciden con sus firmas.
- `PRC_CARGAR_FECHA_PAGO` ya no lee `SNA_PRDO` ni `SNA_FCHA_PGO` de la tabla.
- La sección de transacción nombra `CARPETA_UBICACION`, `DEUDAS_CLIENTES` y `DEUDORES`. Si no lo hace, `OBJ-08` vuelve a avisar en `verify`.
- `F_POLIZA_PROVISORIA` está reimplementada en la sección 2 o 3, y las otras 10 rutinas se invocan con su firma real.
- Las decisiones abiertas bajan de 30: `D-02` y `D-03` deberían desaparecer o quedar como confirmadas.

## 6. Riesgos y límites

- **Los tiempos son estimaciones** a partir de ejecuciones anteriores. No hay una medición de este brief.
- **El agente puede no seguir una decisión.** El código valida estructura y cobertura de reglas, no que respete `DA-20` a `DA-25`; por eso el paso 3 es una revisión humana, y la verificación previa y `OBJ-08` son la red de seguridad.
- **El análisis de triggers es léxico** (no resuelve condiciones ni alcance de variables). La evidencia de `DA-23` y `DA-25` orienta la decisión, no la sustituye.
- **Lo que la base remota hace ante una falla del enlace no está verificado.** No se consultó esa base. Es una pregunta para el DBA.
- **`ALL_OBJECTS` solo muestra lo que ve el usuario del MCP.** `F_POLIZA_PROVISORIA` podría existir para otro usuario.
- **Registro no se ha generado a propósito**, para no repetir el error de liquidación en 176 procedimientos. Con el orden A se genera después de rediseñar liquidación.
