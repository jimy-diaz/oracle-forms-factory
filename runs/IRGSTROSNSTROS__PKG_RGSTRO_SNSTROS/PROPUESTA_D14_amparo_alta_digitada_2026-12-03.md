# Propuesta D-14: el alta con conceptos digitados no fija el amparo (ORA-01400 en `AMPROS_SNSTROS`)

Estado: **aplicada como DA-34** (`jidiaz`, 2026-12-03), con la corrección principal (llamar `PRC_VALIDAR_AMPARO_ENTRADA` en el alta con conceptos digitados). Recompilada en DEV a las 15:06:48, `VALID`.
Registro 50/50, API delgada 56/56, `verify` 5. 11209572 con `RE01` digitado registra (0). Destapó **D-15** (`PROPUESTA_D15_liquidacion_sin_periodos_2026-12-03.md`).
Destapada al corregir D-13 (DA-33) el 2026-12-03.

## Síntoma

Con DA-33 compilada, el alta con un concepto digitado ya pasa RN-032 y llega a escribir, pero termina en **9999 "Error interno al procesar la solicitud"**.
`CLIENT_INFO`: `EXCEPCION: -1400 ORA-01400: cannot insert NULL into ("ADM…` (truncado a 64 bytes). En la sesión del ensayo se ven escritas
`DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS` y `NMRCION_SNSTROS`, y no `AMPROS_SNSTROS`: el error es el INSERT del amparo.

| Solicitud | `p_conceptos` | `p_cdgo_ampro` | Resultado |
|---|---|---|---|
| 969696963 (2501) | `01\|1\|1000000\|1000000\|\|` | nulo | 9999, ORA-01400 |
| 11209572 (513) | `RE01\|2\|1000000\|0\|\|` | nulo | 9999, ORA-01400 |
| 11209572 (513) | `RE01\|2\|1000000\|0\|\|` | `01` | 9999, ORA-01400 |
| 5853004 (814) | `RE01\|2\|1000000\|0\|\|` | `01`, causa `01` | 9999, ORA-01400 |

Todo con ROLLBACK; la segunda sesión no vio filas y no quedaron filas autónomas.

## Causa (lectura del `.pkb`)

- `PRC_INSERTAR_AMPARO` (sección 5) inserta `AMS_CDGO_AMPRO = P_CTX.AMS_CDGO_AMPRO`, columna `NOT NULL`.
- En el alta, `P_CTX.AMS_CDGO_AMPRO` solo lo llena la **carga automática** (`R_AMPARO.RVA_CDGO_AMPRO` o `RRA_CDGO_AMPRO`, líneas ~3742, ~3871 y ~4018).
- `PRC_VALIDAR_AMPARO_ENTRADA`, que fija `AMS_CDGO_AMPRO := NVL(P_CDGO_AMPRO, '01')` y valida el amparo contra `AMPROS_PRDCTO` (RN-263-A y RN-263-B), solo se llama desde
  `PRC_ORQ_VALIDAR_AMPARO_ADICIONAL`. El alta no la llama, así que con conceptos digitados el amparo queda nulo aunque se envíe `p_cdgo_ampro`.
- Hasta DA-33 no se veía: D-13 rechazaba antes con 1031.

## Corrección propuesta

En la orquestación del alta (modo A), cuando los conceptos son digitados (`P_ENTRADA.P_CONCEPTOS.COUNT > 0`), llamar a `PRC_VALIDAR_AMPARO_ENTRADA` antes de validar los conceptos.
Así el amparo queda fijado (01 por defecto) y validado igual que en el amparo adicional. La carga automática no cambia (ya lo fija desde el riesgo).
Alternativa mínima: en `PRC_PREPARAR_DATOS_AMPARO`, `P_CTX.AMS_CDGO_AMPRO := NVL(P_CTX.AMS_CDGO_AMPRO, NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO))`; fija el valor pero no valida el amparo.

Después: recompilar, repetir `lote_d13_reprueba_2026-12-03.json` (esperado 0, 0 y 1031), y correr registro (50), API delgada (56) y `verify`.
Si el alta llega al final, cada ensayo dejará 1 fila autónoma en `CO532_AUD_DIST` (para la limpieza).

## Impacto

Sin D-14 corregido, **ningún alta con conceptos digitados puede registrarse** (rama de solicitudes nunca aseguradas, DA-31). La carga automática, que usaron las 6 altas reales, no se ve afectada.
