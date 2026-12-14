# Propuesta D-22: la consulta no muestra un siniestro existente (2026-12-14)

Estado: **corregido por DA-37** (aprobado por `jidiaz` el 2026-12-14, cuerpo `VALID` a las 12:27:39). La pregunta sobre el 1102 en la consulta con una mora informada quedó como estaba: sigue rechazando. `TC-HALLAZGO-D22` pasa (mora 2026-12-04, 1 aviso), y RN-071 y RN-270 se movieron a esa solicitud para que no dependan de la coincidencia con el inicio del cobro.

## Qué pasa

`PRC_CONSULTAR_SOLICITUD` sobre una solicitud con deuda vigente y aviso no devuelve ese aviso:

| Entrada | Mora de la deuda | Resultado |
|---|---|---|
| 11242565, aviso hoy, sin mora | 2026-12-04 | 0, `FCHA_MRA` 2026-11-01 (inicio del rango de cobro), 0 avisos, RE01 propuesto otra vez con origen `S` (como si fuera un alta nueva) |
| 11579916, aviso hoy, sin mora | 2026-09-05 | Igual: mora 2026-11-01, 0 avisos |
| 11579916, sin aviso ni mora | 2026-09-05 | 1035 |
| 11579916, aviso hoy y mora 2026-09-05 | 2026-09-05 | 1102 (RN-012, siniestro ya existe) |
| 11821664, aviso hoy, sin mora (control) | 2026-11-01 | 0, 1 aviso y 4 conceptos guardados (origen `E`) |

Solo funciona cuando la mora de la deuda coincide con el inicio del rango de cobro del mes. Evidencia: `EXITO_CONTROLADO/LOTE_COMMIT_2026-12-14/consulta_D22_2026-12-14.json` (consultas con ROLLBACK).

## Causa

`PRC_CONSULTAR_SOLICITUD` llama a `PRC_ORQ_CONSULTAR_FECHAS` antes que a `PRC_ORQ_CONSULTAR_LISTADOS`.
1. `PRC_CALCULAR_RANGO_COBRO` (dentro de fechas), con fecha de aviso y sin mora, asigna `P_CTX.FCHA_MRA := P_CTX.FCHA_DSDE_COBRO`.
2. `PRC_CARGAR_DEUDA_CONSULTA` (dentro de listados) hace `P_CTX.FCHA_MRA := NVL(P_CTX.FCHA_MRA, V_DEUDA.DVA_FCHA_MRA)`: la mora ya tiene valor y la de la deuda no entra.
3. `PRC_CARGAR_AVISOS_CONSULTA` y `PRC_CARGAR_CONCEPTOS_CONSULTA` buscan con la mora equivocada y no encuentran nada.

En la forma el orden es el contrario. En modo consulta, el bloque `DVA` (deuda, `WHERE DVA_ESTDO = '01'`, RN-071 y RN-270) trae `DVA_FCHA_MRA` de la base. El `KEY-NEXT-ITEM` de `DRV_FCHA_AVISO` solo pone el inicio del cobro si la mora está vacía: `IF :DVA_FCHA_MRA IS NULL THEN :DVA_FCHA_MRA := :DVA_FCHA_DSDE` (`IRGSTROSNSTROS_fmb.xml`, ítem `DRV_FCHA_AVISO`).

## Corrección propuesta

En `PRC_ORQ_CONSULTAR_FECHAS`, antes de `PRC_CALCULAR_RANGO_COBRO` y solo si `P_ENTRADA.P_FCHA_MRA IS NULL`, cargar la mora de la deuda vigente más reciente (la misma consulta de `PRC_CARGAR_DEUDA_CONSULTA`, `DVA_ESTDO = '01'`, `ORDER BY DVA_FCHA_MRA DESC`) en `P_CTX.FCHA_MRA`. Así el rango de cobro la respeta, los periodos y la fecha de pago se calculan con la mora real, y los listados encuentran el aviso.

Queda una pregunta de diseño aparte: **¿la consulta con la mora de un siniestro existente debe responder 1102?** Hoy sí, porque valida como alta (`NVL(P_CTX.MODO, 'A')`). En la forma, consultar no valida. Si la consulta debe servir para ver un siniestro, `PRC_VALIDAR_SOLICITUD` y `PRC_VALIDAR_MORA_UNICA` no deberían rechazar en consulta. La decide la persona aprobadora.

## Pruebas

- `TC-HALLAZGO-D22` (nuevo, en FALLA a propósito): 11242565 con aviso de hoy y sin mora debe dar `FCHA_MRA` 2026-12-04 y 1 aviso.
- `TC-RN-071-1`, `TC-RN-270-1`, `TC-RN-072-1` y `TC-RN-NEW-13-1` pasan hoy **por coincidencia** (solicitud 11821664, mora 2026-11-01). En enero de 2027 el inicio del cobro será 2026-12-01 y fallarán. Lo mismo pasará con `TC-RN-075-A-1`, `TC-RN-075-B-1` y `TC-RN-NEW-09-1`, armados hoy con datos de la misma situación.
