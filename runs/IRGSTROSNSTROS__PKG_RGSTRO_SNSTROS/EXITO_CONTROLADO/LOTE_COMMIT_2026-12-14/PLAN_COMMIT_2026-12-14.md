# Altas retiradas con COMMIT del 2026-12-14

Estado: **colección lista, sin ejecutar**. La ejecuta la persona por el adapter (Postman), con el usuario `QA_EXITO_CTRL`.

## Qué se confirma y por qué

Tres de las seis retiradas del método B, una por largo de mora. Las otras tres (B2 10717527, B4 11721199 y B6 12033956) se reservan para registrarlas con la forma. Si se confirmaran aquí, la forma las rechazaría con 1102.

| Request | Solicitud | Sucursal | Mora | Aviso | Ensayo con ROLLBACK (2026-12-14) |
|---|---|---|---|---|---|
| L1 | 11242565 | 2501 | 2026-12-04 (1 periodo de mora) | 2026-12-14 | 0, advertencias 5001 y 5020 |
| L2 | 10214591 | 7610 | 2026-10-30 (2 periodos) | 2026-12-14 | 0, advertencias 5001 y 5020 |
| L3 | 11579916 | 7610 | 2026-09-05 (4 periodos) | 2026-12-14 | 0, advertencias 5001 y 5020 |

Lo que se espera en base, por alta (medido en el ensayo): 1 fila en `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS` (RE01), `VLRES_DDAS`, `SNSTROS_NUEVOS` y las 4 colas `MIG_*`; 2 en `DDAS_ARRNDTRIOS`; en las remotas, 1 en `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO` y `CARPETA_UBICACION`, y 2 en `DEUDORES`. Sin liquidación ni reserva. El concepto RE01 con 2 periodos y constituido 0.

Casos del catálogo que se dan por demostrados si la base coincide:
- **TC-RN-117-B-1**: retiro con más de un periodo; los conceptos pasan a recuperación con `VSN_PRDOS = 2`.
- **TC-RN-NEW-71-1**: el concepto de recuperación es `VPR_VLOR_RCPRCION` del concepto del recibo (01 da RE01).

## Antes de correr

- Bitácora limpia: 0 filas del siniestro 2026101509 en `CO532_AUD_DIST` (verificado a las 11:02).
- Línea base: `base_11242565.json`, `base_10214591.json` y `base_11579916.json` (11:05:56 a 11:06:12).
- Colección validada sin llamar a la base (`node tools/validar_coleccion_lote.js`): los tipos JSON coinciden y cada request lleva su `p_fcha_mra`.

## Cómo correr

1. Importa `PKG_RGSTRO_SNSTROS_API.lote_commit_retiradas_2026-12-14.postman_collection.json` con el environment DEV y `habilitarEscritura = SI`.
2. Corre L1, L2 y L3 en orden, una por una, y anota el número de siniestro y la hora de cada una (la consola los imprime).
3. Si alguna no da 0, no corras la siguiente y avisa.

## Después (agente)

`trazar_exito_controlado.py verificar` por siniestro dentro de la primera hora, conteo de `CO532_AUD_DIST` por siniestro, resultado en `RESULTADO_COMMIT_2026-12-14.md`, evidencias en `evidencias_exito.json` y regeneración de la guía QA.
