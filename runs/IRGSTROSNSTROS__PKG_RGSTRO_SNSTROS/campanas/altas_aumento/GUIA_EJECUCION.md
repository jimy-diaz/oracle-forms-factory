# Guía para ejecutar la campaña `altas_aumento` (altas con aviso de aumento)

Objetivo: crear con COMMIT en DEV siniestros propios con aviso de aumento (`SNA_DSCRPCION_ESTDO = 'A'`) y liquidación con el valor diario (después de DA-28, D-41). Con ellos se prueban en liquidación los casos de cambiar seguro con aumento: corrección de liquidaciones del canon (RN-NEW-13, RN-214-A, RN-213) y acumulados de constituido (RN-NEW-04).

El alta marca `A` en **modo mixto**: la mora (2026-10-20) es posterior al inicio del riesgo vigente y anterior al inicio del amparo básico (2026-11-01), y hay recibos a la mora (`PRC_RESOLVER_CARGA_VIGENTE`). El paquete carga un periodo del vigente y uno de recibos.

## Versión 2 (2026-12-17, solicitudes nuevas)

| Cadena | Solicitud | Sucursal | Mora | Pasos | Rama |
|---|---|---|---|---|---|
| A | 2620806 | 2501 | 2026-10-20 | alta mixta, canon y cuota (queda abierta) | mixto_abierto |
| B | 1328337 | 0513 | 2026-10-20 | alta mixta (queda abierta) | mixto_abierto |
| C | 1227729 | 6612 | 2026-10-20 | alta mixta, anular | mixto_anulacion |
| D | 1682790 | 6811 | 2026-10-20 | alta mixta, anular | mixto_anulacion |
| E | 11849741 | 6811 | 2026-10-30 | alta vigente con 60 días de desfase, anular | vigente_anulacion |
| F | 7808410 | 6811 | 2026-10-30 | alta vigente, anular | vigente_anulacion |

Criterio de las solicitudes: sucursal con tarifa `M` y póliza colectiva `C`, sin avisos ni deudas, de 1 a 3 nits. Las mixtas tienen el riesgo vigente desde antes de la mora, el amparo básico desde 2026-11-01 y recibos a la mora. En E y F el amparo básico empezó antes de la mora (2026-03-01 y 2026-10-01), así que no quedan en modo mixto.

Orden de las 10 requests: las 6 altas y después las 4 anulaciones (esperan 360 s desde su alta). Dura unos 6 minutos.

### Estado

- Validada: 10 casos, 6 cadenas, 3 ramas, 46 tablas, 12 invariantes. La nueva es `liquidacion_con_valor_diario` (D-41): ninguna liquidación puede valer, por 30, más que el avisado del aviso. Probada contra datos de DEV: marca 2026101517, 2026101524 y 2026101528 (valor mensual) y no marca los siniestros de la forma.
- Ensayo con ROLLBACK del 2026-12-17: las 6 altas dan 0 y las 4 anulaciones el 1301 esperado en el ensayo. Casos que no dieron lo esperado: 0.

| Alta | Avisado | Aviso | Liquidación (VLQ_VLOR por concepto) |
|---|---|---|---|
| A1 | 5.271.900 | A | 01: 65.233,33; 02: 22.266,67 y 22.996,67 |
| B1 | 14.174.090 | A | 01: 252.716,33 y 219.753,33 |
| C1 | 943.460 | A | 01: 16.115,33 y 15.333,33 |
| D1 | 1.367.872 | A | 01: 22.953,87 y 22.641,87 |
| E1 | 7.196.000 | (nulo) | 01: 48.333,33; 02: 11.633,33 |
| F1 | 2.618.000 | (nulo) | 01: 34.333,33; 02: 9.300 |

- El ensayo dejó 6 filas en `CO532_AUD_DIST` y 4 en `CO532_AUD_INTEGR_SINIESTRO_SAI` (10:16 a 10:22 aprox.), para la limpieza del DBA.
- Colección regenerada; las 6 altas llevan `p_dias_dsfse`. No hay `estado_coleccion.json` previo.

## Cómo ejecutarla (desde `C:\Proyectos\Bolivar-SAI-apis\PoC_Factory`, VPN activa)

Corre los tres pasos **una sola vez y en este orden**. Si newman ya escribió, no lo repitas: la segunda corrida da 1102 (RN-012) y la verificación sale con falsos positivos.

1. Línea base, justo antes de newman:
   ```powershell
   python -X utf8 tools/campana.py linea-base --campana runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas/altas_aumento/campana.json
   ```
2. Newman con COMMIT (pide confirmación escrita):
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   & ".\runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS\campanas\altas_aumento\correr-campana.ps1" -Escribir
   ```
3. Verificación, con el nombre del reporte que deje newman en la carpeta de la campaña:
   ```powershell
   python -X utf8 tools/campana.py verificar --campana runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas/altas_aumento/campana.json --reporte reporte_newman_<fecha>.json
   ```

### Corrida con newman (2026-12-17, `reporte_newman_20261217T103006.json`)

`verificar`: 0 posibles defectos y 0 para revisar.

| Cadena | Solicitud | Siniestro | Estado | Aviso |
|---|---|---|---|---|
| A | 2620806 | 2026101530 | 01 / 00 abierto | A |
| B | 1328337 | 2026101531 | 01 / 00 abierto | A |
| C | 1227729 | 2026101532 | 06 / 02 anulado | A |
| D | 1682790 | 2026101533 | 06 / 02 anulado | A |
| E | 11849741 | 2026101534 | 06 / 02 anulado | (nulo) |
| F | 7808410 | 2026101535 | 06 / 02 anulado | (nulo) |

### Uso en liquidación (2026-12-17)

A y B se agregaron a `siniestros_permitidos` de `runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/campana_cambiar_seguro.json`. Con COMMIT y fotos antes y después:

- CS-30 (B, canon a 7.800.000): 1101 RN-097; adicionales de 7.283,67 y 40.246,67 y originales en 260.000.
- CS-31 (A, canon a 1.900.000, `P_ADICIONALES = S`): 0; adicional de −1.900 en 60 días, original en 63.333,33, constituidos de 5.271.900 a 5.157.900. Ejecutados TC-RN-NEW-13-1, TC-RN-214-A-1 y TC-RN-NEW-04-1.

Pendiente: la limpieza de las filas autónomas de los ensayos (por `COD_AUD` e `ID` exactos y hora).

## Historial (versión 1, solicitudes 12389545, 7855897, 11780399, 7877984, 11779541, 11739329)

Archivos en `corrida_2026-12-17_siniestros_2026101524_a_29/`.

- **Primera corrida (2026-12-16 16:39), no válida:** 182 posibles defectos falsos. `armar_campana.py` quitaba `p_dias_dsfse` y el adapter rechazó 5 altas con HTTP 400 `ADAP0004`. Solo E escribió (siniestro 2026101523 sobre 11714559, creado y anulado).
- **Segunda corrida (2026-12-17 08:34–08:38), escribió:** siniestros 2026101524 y 2026101525 abiertos con aviso `A`, 2026101526 a 2026101529 anulados. Invariantes y conteos de 7 tablas iguales al ensayo (comprobación manual; el reporte de newman no quedó en la carpeta). Sus liquidaciones guardan el valor mensual (D-41, corregido después con DA-28): no sirven para cambiar seguro con aumento.
- **Tercera corrida (2026-12-17 09:33), repetición:** 1102 RN-012 en las 6 altas y 225 posibles defectos falsos (línea base tomada después de la segunda corrida).
