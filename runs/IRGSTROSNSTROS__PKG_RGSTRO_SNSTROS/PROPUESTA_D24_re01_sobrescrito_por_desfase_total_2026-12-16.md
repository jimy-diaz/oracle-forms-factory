# Propuesta D-24: el valor de RE01 queda con el desfase total y no con el del canon (2026-12-16)

**Estado: borrador, sin aprobar.** Lo destapó la corrección de D-8 y D-23 (DA-38 y DA-39): el alta con riesgo vigente y días de desfase ahora llega hasta el final.

## Evidencia

Ensayo de alta con ROLLBACK de una solicitud con riesgo vigente y 60 días de desfase (`EXITO_CONTROLADO/LOTE_ALTAS/medicion_alta_vigente_desfase60_2026-12-16.json`, generado con `tools/medir_alta_vigente.py`). El oráculo sale de `RSGOS_VGNTES_AVLOR`: canon 683.150 y cuota 95.000.

| Valor | Esperado (días/30 por el valor vigente) | Obtenido |
|---|---:|---:|
| RE02 (cuota): 2 x 95.000 | 190.000 | 190.000 |
| RE01 (canon): 2 x 683.150 | 1.366.300 | **1.556.300** |
| Desfase de la deuda (DVA_VLOR_DSFSE): 2 x (683.150 + 95.000) | 1.556.300 | 1.556.300 |
| Avisado del aviso (conceptos 01 y 02 + desfase) | 3.112.600 | 3.112.600 |

RE01 quedó con el desfase total de la deuda, que incluye la cuota. La suma de las filas de `VLRES_SNSTROS` (3.302.600) no coincide con el avisado del aviso (3.112.600): la diferencia son los 190.000 de RE02 contados dos veces en RE01.

## Causa (por lectura del código)

`PRC_ORQ_PERSISTIR_DESFASE` (sección 6) llama en este orden:
1. `PRC_UPSERT_RECUPERACION_CONCEPTOS` (RN-079-B): RE01 = días/30 x canon y RE02 = días/30 x cuota. Correcto.
2. `PRC_UPSERT_RE01_DESDE_DESFASE` (RN-078-B): vuelve a escribir RE01 con `DVA_VLOR_DSFSE`, el desfase total (canon más cuota), y pisa el valor del paso 1.

En la forma, RN-078-B corresponde al `WHEN-VALIDATE-ITEM` de `DVA_VLOR_DSFSE`, que ocurre antes del `POST-INSERT` del concepto, donde `CALCULAR_DESFASE` (RN-079-B) deja el valor final. El paquete invierte el orden, y por eso gana RN-078-B.

## Corrección propuesta (a confirmar por la persona)

Ejecutar `PRC_UPSERT_RE01_DESDE_DESFASE` antes de `PRC_UPSERT_RECUPERACION_CONCEPTOS` en `PRC_ORQ_PERSISTIR_DESFASE`, de modo que el valor calculado por concepto sea el último en escribirse. Alternativa más pequeña: que `PRC_UPSERT_RE01_DESDE_DESFASE` solo escriba RE01 si el concepto aún no existe.

Antes de decidir hay que confirmar contra la forma (`IRGSTROSNSTROS_CLEAN.fmt`, `INSERTAR_RECUPERACION` y `CALCULAR_DESFASE`) qué valor tiene RE01 al grabar, porque la regla RN-NEW-84 menciona los acumulados con el valor de desfase y podría ser que la forma sí deje el total en RE01 en alguna ruta (retiro con más de un periodo, RN-105-A).

## Casos afectados

- `TC-RN-200-1` (valor de recuperación = días/30 x valor asegurado): FALLA con RE01. Queda como bloqueado por defecto.
- `TC-RN-079-A-1` pasa (concepto, liquidación, estado, constituido y periodos); el valor avisado de RE01 queda a cargo de este defecto.
