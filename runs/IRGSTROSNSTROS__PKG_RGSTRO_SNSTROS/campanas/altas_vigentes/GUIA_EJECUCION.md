# Guía para ejecutar la campaña `altas_vigentes` (registro con riesgo vigente)

Objetivo: crear con COMMIT en DEV siniestros propios sobre solicitudes con riesgo vigente. Los tres primeros (A, B y C) quedan abiertos: sirven para probar `PRC_CAMBIAR_SEGURO` de liquidación, que solo se puede probar sobre siniestros propios. Las demás cadenas prueban desfase, borrado de concepto y anulación sobre vigentes.

| Cadena | Solicitud | Sucursal | Pasos | Rama |
|---|---|---|---|---|
| A | 11622156 | 6811 | alta | vigente_base |
| B | 12313540 | 6612 | alta | vigente_base |
| C | 12402741 | 7610 | alta | vigente_base |
| D | 10629222 | 7610 | alta con 60 días de desfase, borrar RE02, anular | vigente_desfase |
| E | 11913919 | 6811 | alta, anular | vigente_anulacion |
| F | 11821175 | 513 | alta con 60 días de desfase, anular | vigente_desfase |

Mora 2026-10-30 y aviso 2026-12-16 en todas. Orden de las 10 requests: las 6 altas, el borrado de D y las 3 anulaciones. Las anulaciones esperan 360 s desde el alta (el caso de cobranza lo crea un job después del COMMIT), por eso la corrida dura unos 6 minutos.

## Estado

- Validada: 10 casos, 6 cadenas, 3 ramas, 46 tablas, 8 invariantes.
- Ensayo con ROLLBACK del 2026-12-16: las 6 altas dan 0, el borrado de D da 0 y las 3 anulaciones dan 1301 (RN-234-C, esperado en el ensayo). Casos que no dieron lo esperado: 0.
- El ensayo dejó 6 filas en `CO532_AUD_DIST` y 4 en `CO532_AUD_INTEGR_SINIESTRO_SAI`, para la limpieza del DBA.
- Colección generada: `campana.postman_collection.json` (10 requests) y `correr-campana.ps1`.

## Cómo ejecutarla (desde `C:\Proyectos\Bolivar-SAI-apis\PoC_Factory`, VPN activa)

1. **Línea base, justo antes de newman:**
   ```powershell
   python -X utf8 tools/campana.py linea-base --campana runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas/altas_vigentes/campana.json
   ```
2. **Newman con COMMIT** (pide confirmación escrita; sin `-Escribir` omite todas las requests):
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   & ".\runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS\campanas\altas_vigentes\correr-campana.ps1" -Escribir
   ```
   Deja `reporte_newman_<fecha>.json` en la carpeta de la campaña.
3. **Verificación** (solo el nombre del reporte):
   ```powershell
   python -X utf8 tools/campana.py verificar --campana runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas/altas_vigentes/campana.json --reporte reporte_newman_<fecha>.json
   ```
   Salidas: `verificacion.json` y `HALLAZGOS.md`. Pegue la salida de la consola y el agente revisa los hallazgos.

Si una request da un código distinto del esperado, newman la marca y las siguientes de su cadena se omiten. No repita el paso 2 sin avisar: una alta ya confirmada no se repite (la colección lo evita), pero el ensayo y la línea base deben rehacerse si cambia el día.

## Resultado de la primera corrida (2026-12-16)

Newman con COMMIT: las 10 requests dieron el código esperado, incluidas las 3 anulaciones. Siniestros creados: A 2026101517, B 2026101518, C 2026101519 (abiertos); D 2026101520, E 2026101521 y F 2026101522 (anulados).

La primera verificación dio 7 posibles defectos de escritura (`HALLAZGOS_primera_verificacion_2026-12-16.md`). Todos eran efectos de la anulación sobre un siniestro con riesgo vigente que el ensayo no puede predecir (la anulación da 1301 en el ensayo): una fila de liberación en `DTLLE_MVNTOS_RSRVA` y las copias `LQDCNES_DTLLE_BK` y `LQDCNES_DTLLE_IMG` de la liquidación anulada. Se comprobó con los datos: la reserva queda liberada por completo (`MRE_VLOR_LBRDO` igual a la reserva, movimiento tipo N), la liquidación pasa a estado 02 y el aviso a 06 y 02. Esas tres tablas pasaron a `solo_commit_tablas` de las anulaciones y se agregaron tres invariantes que lo comprueban. Con el mismo reporte de newman, la segunda verificación dio 0 defectos y 0 por revisar.

Observación para negocio (comportamiento heredado de la forma, no es un defecto del paquete): borrar el concepto RE02 de un siniestro con riesgo vigente elimina la liquidación del siniestro (`LQDCNES_DTLLE` y `LQDCNES`) y deja los valores de `VLRES_LQDCION` de 01 y 02. `FU_BORRA_LIQ` de la forma borra el detalle y la cabecera sin filtrar por concepto.

## Después de la verificación (lo hace el agente)

1. Agregar los siniestros nuevos de A, B y C a `siniestros_permitidos` de `runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/campana_cambiar_seguro.json`.
2. Armar los casos de cambiar seguro con riesgo vigente. El `CS-10` del 2026-12-15 sobre un siniestro vigente de una persona dio 9999 "Error interno": hay que diagnosticarlo antes de dar por buenos los casos de liquidación.
3. `python -X utf8 tools/campana_cambiar_seguro.py correr --casos CS-xx --confirmar-commit`, un caso a la vez.
4. Regenerar la guía QA y actualizar `ESTADO.md` y `CHANGELOG.md`.

## Limpieza

Las filas autónomas del ensayo y las legítimas del COMMIT se separan como en `BORRADOR_limpieza_filas_autonomas_2026-12-16.sql`: las del ensayo llevan el número de siniestro que luego usa el alta real, así que se borran por rango de `COD_AUD` y hora, nunca solo por siniestro.
