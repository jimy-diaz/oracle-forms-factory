# Resultado de DA-37 (D-17, D-19, D-21 y D-22), 2026-12-14

Aprobado por `jidiaz`. Aplicado con la receta de la skill `factory-rule-tests`: respaldo en `respaldos_bd/20261214_antes_DA-37/`, reemplazos en partes, `.pkb` sin traza y `design.json`, caché, Gate 2 (`jidiaz`), reensamblado con el mismo hash (`790f6caf…`), traza, comparación con la base y compilación con `--reemplazar`. Cuerpo `VALID` a las 12:27:39; especificación sin cambios. El paquete delgado del adapter sigue `VALID`.

## Qué comprobó cada corrección

| Defecto | Caso | Antes | Después |
|---|---|---|---|
| D-22 (consulta sin mora) | `TC-HALLAZGO-D22`: solicitud 11242565, siniestro 2026101509 | Mora 2026-11-01 (inicio del cobro), 0 avisos | Mora 2026-12-04 (deuda vigente), 1 aviso |
| D-22 | `TC-RN-071-1` y `TC-RN-270-1`, movidos a la misma solicitud | Pasaban por coincidencia (mora del día 1 del mes anterior) | Prueban la regla con una mora distinta del inicio del cobro |
| D-17 (RN-NEW-52) | `TC-HALLAZGO-D17` | Esperaba 1039 y obtenía 1022 | No rechaza por póliza, como la forma: llega a la barrera ZZ (1022) |
| D-19 (RN-NEW-38) | `TC-HALLAZGO-D19` (nuevo): siniestro 2026101484, mora 2026-10-01 a 2026-10-02 | 9999 por `ORA-02292` | 1039 "La fecha de mora de un siniestro registrado no se puede cambiar…" |
| D-21 (RN-NEW-91) | Ensayo con ROLLBACK: modificación del canon 01 digitado del siniestro 2026101506 (1.000.000 a 1.100.000 mensual) | 1305 | 0, "Siniestro registrado". Concepto, amparo y aviso pasan de 3.000.000 a 3.300.000 y vuelven a 3.000.000 tras el ROLLBACK |

Evidencia del ensayo: `ensayo_modificar_2026101506_DA37.json` (filas por tabla, segunda sesión sin filas, todo restaurado) y `acumulados_modificar_2026101506_DA37.json` (valores antes, dentro y después). El ensayo dejó 1 fila autónoma en `CO532_AUD_INTEGR_SINIESTRO_SAI` (ID 1658585, siniestro real 2026101506); la medición de acumulados, otra (1658586). Ninguna se hereda.

## Efecto en otros casos

- `TC-OP-PRC_CONSULTAR_SOLICITUD` (solicitud 6341511) pasó a mostrar el siniestro 2026101484 que otro usuario registró el 2026-11-25. Es lo correcto después de D-22. El caso ahora informa una mora nueva (`HOY-10`) para seguir probando la propuesta de un alta.
- Reclasificados en la guía:
  - RN-127, RN-NEW-30, RN-NEW-38 y RN-NEW-76 a 79 pasan a "lógica de pantalla": el cambio de mora es un recálculo antes de grabar.
  - RN-268 (aviso 5008) y RN-NEW-52 (1039 por póliza) pasan a inalcanzables, igual que en la forma.
