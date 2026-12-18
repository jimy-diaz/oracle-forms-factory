# Campaña altas_aumento: verificación

Fecha: 2026-12-17T09:36:41. Reportes de newman: reporte_newman_20261217T093329.json. Ensayo: 2026-12-17T08:27:00.

Hallazgos: 225 posibles defectos y 6 para revisar. Un posible defecto no se corrige aquí: se abre una propuesta `PROPUESTA_Dnn_*.md` y sigue el procedimiento DA-xx.

## Casos

| Caso | Rama | Operación | Esperado | Ensayo | COMMIT | Advertencias (COMMIT) |
|---|---|---|---|---|---|---|
| A1 | mixto_abierto | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 1102 |  |
| B1 | mixto_abierto | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 1102 |  |
| C1 | mixto_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 1102 |  |
| C2 | mixto_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | no se ejecutó |  |
| D1 | mixto_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 1102 |  |
| D2 | mixto_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | no se ejecutó |  |
| E1 | vigente_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 1102 |  |
| E2 | vigente_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | no se ejecutó |  |
| F1 | vigente_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 1102 |  |
| F2 | vigente_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | no se ejecutó |  |

## Hallazgos

- **defecto** · ensayo contra commit: A1: P_CODIGO 0 en el ensayo y 1102 con COMMIT
- **defecto** · ensayo contra commit: A1: P_REGLA None en el ensayo y RN-012 con COMMIT
- **defecto** · ensayo contra commit: B1: P_CODIGO 0 en el ensayo y 1102 con COMMIT
- **defecto** · ensayo contra commit: B1: P_REGLA None en el ensayo y RN-012 con COMMIT
- **defecto** · ensayo contra commit: C1: P_CODIGO 0 en el ensayo y 1102 con COMMIT
- **defecto** · ensayo contra commit: C1: P_REGLA None en el ensayo y RN-012 con COMMIT
- **defecto** · ensayo contra commit: D1: P_CODIGO 0 en el ensayo y 1102 con COMMIT
- **defecto** · ensayo contra commit: D1: P_REGLA None en el ensayo y RN-012 con COMMIT
- **defecto** · ensayo contra commit: E1: P_CODIGO 0 en el ensayo y 1102 con COMMIT
- **defecto** · ensayo contra commit: E1: P_REGLA None en el ensayo y RN-012 con COMMIT
- **defecto** · ensayo contra commit: F1: P_CODIGO 0 en el ensayo y 1102 con COMMIT
- **defecto** · ensayo contra commit: F1: P_REGLA None en el ensayo y RN-012 con COMMIT
- **defecto** · escritura: cadena A1 hasta A1: DDAS_VGNTES_ARRNDMNTOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: AMNTOS_SNSTROS ensayo (nuevas, borradas) [3, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: DDAS_ARRNDTRIOS ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: SNSTROS_NUEVOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: INTRFAZ_CNTBLE ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: LMTES_IND_RSGOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: HSTRCO_VLRES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: MIG_AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: MIG_AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: MIG_VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: MIG_VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: MIG_LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: MIG_LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: MIG_VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: LQDCNES_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: VLRES_DDAS_IMG ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: VLRES_LQDCION_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: SSPNSNES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena A1 hasta A1: DEUDAS_CLIENTES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: DEUDORES ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: OBLIGACIONES_ALISTAMIENTO ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena A1 hasta A1: CARPETA_UBICACION ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: DDAS_VGNTES_ARRNDMNTOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: AMNTOS_SNSTROS ensayo (nuevas, borradas) [3, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: DDAS_ARRNDTRIOS ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: SNSTROS_NUEVOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: INTRFAZ_CNTBLE ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: LMTES_IND_RSGOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: HSTRCO_VLRES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: MIG_AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: MIG_AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: MIG_VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: MIG_VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: MIG_LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: MIG_LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: MIG_VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: LQDCNES_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: VLRES_DDAS_IMG ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: VLRES_LQDCION_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: SSPNSNES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena B1 hasta B1: DEUDAS_CLIENTES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: DEUDORES ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: OBLIGACIONES_ALISTAMIENTO ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena B1 hasta B1: CARPETA_UBICACION ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: DDAS_VGNTES_ARRNDMNTOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: AMNTOS_SNSTROS ensayo (nuevas, borradas) [3, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: DDAS_ARRNDTRIOS ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: SNSTROS_NUEVOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: INTRFAZ_CNTBLE ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: LMTES_IND_RSGOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: HSTRCO_VLRES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: MIG_AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: MIG_AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: MIG_VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: MIG_VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: MIG_LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: MIG_LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: MIG_VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: LQDCNES_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: VLRES_DDAS_IMG ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: VLRES_LQDCION_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: SSPNSNES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena C1 hasta C1: DEUDAS_CLIENTES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: DEUDORES ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: OBLIGACIONES_ALISTAMIENTO ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena C1 hasta C1: CARPETA_UBICACION ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: DDAS_VGNTES_ARRNDMNTOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: AMNTOS_SNSTROS ensayo (nuevas, borradas) [3, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: DDAS_ARRNDTRIOS ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: SNSTROS_NUEVOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: INTRFAZ_CNTBLE ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: LMTES_IND_RSGOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: HSTRCO_VLRES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: MIG_AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: MIG_AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: MIG_VLRES_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: MIG_VLRES_DDAS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: MIG_LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: MIG_LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: MIG_VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: LQDCNES_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: VLRES_DDAS_IMG ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: VLRES_LQDCION_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: SSPNSNES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena D1 hasta D1: DEUDAS_CLIENTES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: DEUDORES ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: OBLIGACIONES_ALISTAMIENTO ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena D1 hasta D1: CARPETA_UBICACION ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: DDAS_VGNTES_ARRNDMNTOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: VLRES_SNSTROS ensayo (nuevas, borradas) [4, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: AMNTOS_SNSTROS ensayo (nuevas, borradas) [4, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: VLRES_DDAS ensayo (nuevas, borradas) [4, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: DDAS_ARRNDTRIOS ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: SNSTROS_NUEVOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: VLRES_LQDCION ensayo (nuevas, borradas) [4, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: INTRFAZ_CNTBLE ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: LMTES_IND_RSGOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: HSTRCO_VLRES_SNSTROS ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: MIG_AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: MIG_AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: MIG_VLRES_SNSTROS ensayo (nuevas, borradas) [4, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: MIG_VLRES_DDAS ensayo (nuevas, borradas) [4, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: MIG_LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: MIG_LQDCNES_DTLLE ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: MIG_VLRES_LQDCION ensayo (nuevas, borradas) [4, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: LQDCNES_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: VLRES_DDAS_IMG ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: VLRES_LQDCION_BK ensayo (nuevas, borradas) [4, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: SSPNSNES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena E1 hasta E1: DEUDAS_CLIENTES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: DEUDORES ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: OBLIGACIONES_ALISTAMIENTO ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena E1 hasta E1: CARPETA_UBICACION ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: DDAS_VGNTES_ARRNDMNTOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: VLRES_SNSTROS ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: AMNTOS_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: VLRES_DDAS ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: DDAS_ARRNDTRIOS ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: SNSTROS_NUEVOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: LQDCNES_DTLLE ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: INTRFAZ_CNTBLE ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: LMTES_IND_RSGOS ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: HSTRCO_VLRES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: MIG_AVSOS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: MIG_AMPROS_SNSTROS ensayo (nuevas, borradas) [1, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: MIG_VLRES_SNSTROS ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: MIG_VLRES_DDAS ensayo (nuevas, borradas) [2, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: MIG_LQDCNES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: MIG_LQDCNES_DTLLE ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: MIG_VLRES_LQDCION ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: LQDCNES_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: VLRES_LQDCION_BK ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: SSPNSNES_SNSTROS ensayo (nuevas, borradas) [0, 0] y COMMIT None (no se pudo leer en uno de los dos)
- **defecto** · escritura: cadena F1 hasta F1: DEUDAS_CLIENTES ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: DEUDORES ensayo (nuevas, borradas) [2, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: OBLIGACIONES_ALISTAMIENTO ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · escritura: cadena F1 hasta F1: CARPETA_UBICACION ensayo (nuevas, borradas) [1, 0] y COMMIT [0, 0]
- **defecto** · resultado: A1 (COMMIT): código 1102, se esperaba 0 (regla RN-012, mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026')
- **defecto** · resultado: A1 (COMMIT): faltan las advertencias 5020
- **defecto** · resultado: A1 (COMMIT): mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026', se esperaba 'Siniestro registrado'
- **defecto** · resultado: B1 (COMMIT): código 1102, se esperaba 0 (regla RN-012, mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026')
- **defecto** · resultado: B1 (COMMIT): faltan las advertencias 5020
- **defecto** · resultado: B1 (COMMIT): mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026', se esperaba 'Siniestro registrado'
- **defecto** · resultado: C1 (COMMIT): código 1102, se esperaba 0 (regla RN-012, mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026')
- **defecto** · resultado: C1 (COMMIT): faltan las advertencias 5020
- **defecto** · resultado: C1 (COMMIT): mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026', se esperaba 'Siniestro registrado'
- **defecto** · resultado: C2 (COMMIT): no se ejecutó
- **defecto** · resultado: D1 (COMMIT): código 1102, se esperaba 0 (regla RN-012, mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026')
- **defecto** · resultado: D1 (COMMIT): faltan las advertencias 5020
- **defecto** · resultado: D1 (COMMIT): mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 20/10/2026', se esperaba 'Siniestro registrado'
- **defecto** · resultado: D2 (COMMIT): no se ejecutó
- **defecto** · resultado: E1 (COMMIT): código 1102, se esperaba 0 (regla RN-012, mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 30/10/2026')
- **defecto** · resultado: E1 (COMMIT): faltan las advertencias 5020
- **defecto** · resultado: E1 (COMMIT): mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 30/10/2026', se esperaba 'Siniestro registrado'
- **defecto** · resultado: E2 (COMMIT): no se ejecutó
- **defecto** · resultado: F1 (COMMIT): código 1102, se esperaba 0 (regla RN-012, mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 30/10/2026')
- **defecto** · resultado: F1 (COMMIT): faltan las advertencias 5020
- **defecto** · resultado: F1 (COMMIT): mensaje 'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 30/10/2026', se esperaba 'Siniestro registrado'
- **defecto** · resultado: F2 (COMMIT): no se ejecutó
- **revisar** · ensayo contra commit: A1: advertencias ['5020'] en el ensayo y [] con COMMIT
- **revisar** · ensayo contra commit: B1: advertencias ['5020'] en el ensayo y [] con COMMIT
- **revisar** · ensayo contra commit: C1: advertencias ['5020'] en el ensayo y [] con COMMIT
- **revisar** · ensayo contra commit: D1: advertencias ['5020'] en el ensayo y [] con COMMIT
- **revisar** · ensayo contra commit: E1: advertencias ['5019', '5020'] en el ensayo y [] con COMMIT
- **revisar** · ensayo contra commit: F1: advertencias ['5019', '5020'] en el ensayo y [] con COMMIT

## Bitácoras autónomas

No se comparan; las de ensayos van a la limpieza del DBA.

- ninguna
