# Lote de 10 altas ensayadas (2026-12-03): resultado y hallazgos

Referencia: siniestro 2026101488 (solicitud 11648823), `../REFERENCIA_ALTA_2026101488.md`.
Log: `log_pruebas_altas.jsonl` (una línea por ensayo, solo se agrega). Informe: `INFORME_LOTE_20261203T095414.md`.
Herramientas: `tools/probar_altas_lote.py` (ensayo), `tools/trazabilidad_reglas_alta.py` (reglas y CRUD del paquete),
`../consultas_crud_ciclo_siniestro.sql` (consultas de CRUD).

## Qué se hizo y qué no

- 10 solicitudes nuevas, con la misma rama del flujo que llegó al final en 11648823: retirada, sin estudio, ramo 12, compañía 40,
  póliza colectiva, sin riesgo vigente, con novedad de retiro 02 del amparo 01, sin aviso ni deuda desde 2026-09-01. Seis sucursales.
- Cada una corrió `PRC_REGISTRAR_SINIESTRO_API` con `p_confirmar N` (carga automática de conceptos, mora = hoy − 10 = 2026-11-23), una
  segunda sesión comprobó que no había filas confirmadas y el ROLLBACK devolvió el estado inicial.
- **No se confirmó ningún siniestro.** Un alta real (`p_confirmar S`) necesita autorización aparte (skill `factory-exito-controlado`). "Éxito"
  aquí significa que el paquete llegó al final, escribió todo en la sesión y respondió código 0.

## Resultado

| Solicitud | Suc. | Resultado | Arrendatarios | Conceptos | Advertencias |
|---|---|---|---:|---|---|
| 11712225 | 6811 | 0, Siniestro registrado | 2 | 1 | 5003, 5019, 5001, 5020 |
| 11209572 | 0513 | 0 | 2 | 1 | 5019, 5001, 5020 |
| 5853004 | 0814 | 0 | 3 | 1 | 5019, 5001, 5020 |
| 923872 | 2501 | 0 | 3 | 1 | 5019, 5001, 5020 |
| 5063598 | 6811 | 0 | 3 | 1 | 5019, 5001, 5020 |
| 4616379 | 6612 | 0 | 6 | 1 | 5019, 5001, 5020 |
| 4706164 | 7610 | 0 | 2 | 1 | 5003, 5019, 5001, 5020 |
| 11520574 | 0814 | 0 | 3 | 2 (RE01 y RE02) | 5003, 5019, 5001, 5020 |
| 11647355 | 2501 | 0 | 2 | 1 | 5019, 5001, 5020 |
| 6589366 | 0513 | 0 | 2 | 1 | 5019, 5001, 5020 |

**10 de 10 con código 0. Ninguna regla rechazó.** Por eso no hay trazabilidad de regla incumplida en este lote. Las reglas que sí
detuvieron solicitudes antes (RN-NEW-90 con D-8, RN-256-A con D-7, RN-NEW-102 con D-10, RN-116-A con D-11, RN-229 con D-12) están en
`../CANDIDATOS_EXITO_CONTROLADO.md` y `../REFERENCIA_ALTA_2026101488.md` sección 7.

## CRUD medido (igual en las 10)

INSERT en `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS` (1 por concepto), `VLRES_DDAS` (1 por concepto),
`DDAS_ARRNDTRIOS` (1 por arrendatario), `SNSTROS_NUEVOS`; UPDATE de `NMRCION_SNSTROS`; colas `MIG_AVSOS_SNSTROS`, `MIG_AMPROS_SNSTROS`,
`MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS`; remotas `DEUDAS_CLIENTES` (1), `DEUDORES` (1 por arrendatario), `OBLIGACIONES_ALISTAMIENTO` (1) y
`CARPETA_UBICACION` (1); bitácora autónoma `CO532_AUD_DIST` (1). Sin reserva, sin liquidaciones y sin direcciones en las 10.
Detalle en el informe del lote. El CRUD que declara el cuerpo del paquete está en `../TRAZABILIDAD_REGLAS_ALTA.md` (sección final)
y `../CRUD_PAQUETE_ALTA.json`.

## Hallazgos

1. **La rama "retirada sin estudio" es estable.** Seis sucursales, 2 a 6 arrendatarios y 1 o 2 conceptos dan el mismo patrón de filas.
   `DEUDORES` y `DDAS_ARRNDTRIOS` siempre tienen el mismo número de filas.
2. **Los 10 recibieron el mismo número de siniestro, 2026101490.** Es la señal de que el consecutivo se deshizo con el ROLLBACK. El 2026101489
   lo tomó otro usuario durante la sesión: el próximo alta real heredará 2026101490 y sus filas autónomas.
3. **Cada ensayo deja 1 fila autónoma e irrecuperable por ROLLBACK** en `CO532_AUD_DIST`: 10 filas, COD_AUD 223539069 a 223539078.
   Se agregó la sección 7 al borrador de limpieza (la ejecuta la persona o el DBA). `CO532_AUD_INTEGR_SINIESTRO_SAI` no recibió filas.
4. **`CLIENT_INFO = 'LIMITE_COBERTURA: 100'` al final de un alta exitosa.** Es la última traza de `PRC_LOG`; sirve de marcador de que la
   sesión llegó hasta el cierre. Un rechazo deja otra traza (SQLCODE y error).
5. **La advertencia 5003 ("contrato ya revisado y aprobado", RN-NEW-18) aparece en 3 de 10** (11712225, 4706164, 11520574) y no bloquea.
   No estaba en los candidatos anteriores.
6. **`MIG_MOVIMIENTOS_CRM` no sirve para atribuir filas a un caso.** Desde las 09:50 mostró 88.888 movimientos `PLZAS`/`U`/`P` de otros
   procesos. Se filtra por siniestro en las colas `MIG_*` y no por esta tabla.
7. **Las tablas de historia no fechan el borrado.** `HSTRCO_VLRES_SNSTROS.HVS_FCHA_MDFCCION` y `VLRES_DDAS_IMG.VLD_FCHA_MDFCCION` guardan la
   fecha de la fila original. Para el siniestro 2026101488 es 16:13:58 (alta), aunque el DELETE fue a las 16:40:44. La operación se lee en
   `HVS_OPRCION`/`VLD_OPRCION` (`D`) y la hora, en el UPDATE del aviso.
8. **Límite de la prueba:** las 10 son la misma rama. No cubren riesgo vigente (D-8 sigue con negocio), retirada con estudio, nunca asegurada
   (DA-31, dirección obligatoria) ni conceptos digitados. Un lote de esas ramas sí puede mostrar reglas incumplidas.

## Cómo repetirlo

```
python -X utf8 tools/probar_altas_lote.py --lote runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/EXITO_CONTROLADO/LOTE_ALTAS/lote_2026-12-03.json --confirmar-ensayo
```

Cambia las solicitudes del JSON (`solicitud`, `sucursal`, `perfil`). La búsqueda de candidatos usó `RSGOS_RCBOS_NVDAD` (novedad 02, amparo 01,
ramo 12, máximo por solicitud) unida a `PLZAS` (`POL_SUC_CIA_CDGO = 40`) y descartó las que tienen `RSGOS_VGNTES`, `SLCTDES_ESTDIOS`,
`AVSOS_SNSTROS` o `DDAS_VGNTES_ARRNDMNTOS` desde 2026-09-01.
