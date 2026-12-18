# Pedido 2: datos de prueba en DEV (rol DBA)

Destinatario: quien actúe como DBA de DEV (10.1.2.76, esquema `ADMSISA`). Fecha del pedido: 2026-12-17.
Regla de trabajo: **la fábrica no escribe ni modifica datos existentes en la base**. Todo lo de este pedido lo ejecuta una persona con rol de DBA; la fábrica solo lee, ensaya con ROLLBACK y registra.

Desbloquea los **34 casos de la ola 5**. Se agrupan por lo que realmente se puede hacer; no todo se resuelve con una semilla.

| Grupo | Casos | Qué es |
|---|---|---|
| A | 5 | Semilla lista: SQL escrito y revisado contra metadatos de DEV |
| B | 20 | Dato o configuración que hay que crear o ubicar (se da la condición exacta, sin SQL) |
| C | 8 | No se resuelve con datos: casi inalcanzables o requieren revisar la regla con negocio |
| D | 1 | Decisión de la persona aprobadora (ver `03_DECISIONES_aprobador.md`) |
| Total | 34 | La sección "Casos por grupo" al final los enumera uno por uno |

## Orden recomendado

1. **Grupo A** (1 a 2 horas): cuatro semillas en `BORRADOR_semillas_2026-12-17.sql`. Cada una se ejecuta, se comprueba y se avisa a la fábrica antes de la siguiente.
2. **Limpieza opcional** de 9 filas autónomas de bitácora (misma hoja, sección final).
3. **Grupo B**, en el orden de la tabla: de más a menos casos desbloqueados por esfuerzo.

## Cómo ejecutar una semilla (grupo A)

1. Conéctate a DEV con tu usuario DBA. Verifica el host antes de escribir.
2. Corre la **comprobación previa** de la semilla: debe dar exactamente lo que dice el comentario. Si no da eso, **no sigas** y avisa.
3. Corre la sentencia **sin COMMIT**. Debe decir "1 fila actualizada".
4. Corre la **comprobación posterior** y el conteo de filas autónomas de la sección.
5. Si todo coincide, `COMMIT`. Si algo no coincide, `ROLLBACK` y avisa.
6. Avisa a la fábrica con el número de la semilla. Ella ensaya con ROLLBACK y registra el caso.
7. Cuando la fábrica diga que terminó, corre la **reversa** de esa semilla.

**Revisado:** columnas, llaves y triggers habilitados de cada tabla, y el estado actual de las filas (todo en solo lectura, 2026-12-17).
**No revisado:** el efecto de ejecutar los UPDATE. Por eso cada semilla lista los triggers que dispara y pide lectura de sus fuentes antes de confirmar.

## Grupo A: semillas listas

| Semilla | Casos que desbloquea | Qué cambia | Por qué |
|---|---|---|---|
| 1 | `TC-RN-220-C-1` | `AVSOS_SNSTROS.SNA_DSCRPCION_ESTDO = 'VIGENTE'` del siniestro propio 2026101519 | RN-220-C solo se activa con un estado distinto de nulo y de 'A' (`NULL <> 'A'` no es verdadero, ni en la forma ni en el paquete). 'VIGENTE' ya lo usan 2.511 avisos del ramo 12. |
| 2 | `TC-RN-219-A-1` | `DDAS_VGNTES_ARRNDMNTOS.DVA_FCHA_DSCPCION = 2026-11-15` de la deuda 12402741, mora 2026-10-30 | RN-219-A recorta la fecha hasta a la de desocupación; ninguna deuda propia la tiene. |
| 3 | `TC-RN-NEW-96-1`, `TC-RN-NEW-98-1` | `VLRES_DDAS.VLD_VLOR_PGDO_AFNZDO = 3.000.000` del concepto 01 del siniestro 2026101519 | `FU_ACTUALIZA_DEUDA` reparte lo ya pagado. No se puede sembrar una deuda "sin aviso": `VLD_AMS_FK` exige un amparo de siniestro existente, así que se prueba como modificación del siniestro propio. |
| 4 | `TC-RN-067-1` | Usuario `QA_DESOCUPACION` con el rol 78 (script ya escrito: `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/BORRADOR_usuario_prueba_IDSCPCION.sql`) | Sin un usuario con permiso de desocupación sale 5018 antes que 5017. |
| 5 | `TC-RN-NEW-10-1` | `VLRES_SNSTROS.VSN_VLOR_CNSTTDO = 600.000` del RE01 del siniestro propio 2026101497 | En recuperación el constituido mensual es el total sin dividir; con constituido 0 dividir o no da lo mismo. |
| 6 | `TC-RN-NEW-36-1` | `LQDCNES_DTLLE.LQT_ESTDO_LQDCION = '03'` de la serie 3 (origen A) del siniestro propio 2026101525 | El doble reporte (1101) exige una liquidación pagada de otra mora que cubra la mora nueva; con origen G saldría antes 1104 (RN-027-A). |

**Resultado (2026-12-17):** las semillas 1-bis, 2, 3 y 4 se ejecutaron y desbloquearon `TC-RN-220-C-1`, `TC-RN-219-A-1`, `TC-RN-NEW-96-1`, `TC-RN-NEW-98-1` y `TC-RN-067-1`. Sin semilla, con ensayo de alta, salieron `TC-RN-032-1` (1031) y `TC-RN-NEW-90-1` (1022). Las semillas 5 y 6 (segunda tanda del borrador SQL) se ejecutaron y desbloquearon `TC-RN-NEW-10-1` y `TC-RN-NEW-36-1`. `TC-RN-123-1` y los casos de parametría compartida no se siembran (ver el final del borrador).

Qué hace la fábrica después de cada una:

- **1 y 2:** ensayo con ROLLBACK de la generación de liquidación (`tools/ensayar_liquidacion.py`) y medición de la fila escrita contra `FU_RESTA_MES30`.
- **3:** ensayo con ROLLBACK de una modificación de 2026101519 (`tools/medir_modificar_desfase.py`) y comparación del reparto contra la regla de la forma.
- **4:** `tools/barrer_consulta.py --extra --reanudar --usuario QA_DESOCUPACION --grupos desocupada`.
- **5:** agrega `TC-RN-NEW-10-1` al escenario de consulta de la solicitud 11209572 y corre `ejecutar_pruebas`.
- **6:** ensayo de alta con ROLLBACK de la solicitud 7855897 con mora 2026-12-01 (`tools/probar_altas_lote.py`); esperado 1101 RN-031.

## Grupo B: dato o configuración que hay que crear o ubicar

No se da SQL porque cada uno toca datos compartidos o configuración que otro equipo posee. Se da la **condición exacta** que debe cumplir el dato. Una vez que exista, avisa a la fábrica con el número de solicitud o póliza; ella lo prueba con ROLLBACK.

| # | Casos | Condición del dato | Hoy en DEV |
|---|---|---|---|
| B1 | `TC-RN-NEW-06-1`, `TC-RN-NEW-22-1` (1015), `TC-RN-NEW-12-2` de liquidación (2002) | Una póliza colectiva del ramo 12, compañía 40, con una solicitud vigente o retirada elegible, cuya `POL_FRMA_GIRO` sea nula o apunte a una forma de giro sin fecha de pago vigente en `FCHAS_PGO`. | 0 pólizas sin forma de giro. Conviene una póliza de prueba con pocas solicitudes: cambiar una compartida afecta a otros usuarios de DEV. |
| B2 | `TC-RN-083-1` (1024), `TC-RN-140-1` (1016), `TC-RN-147-1` (1018), `TC-RN-028-A-1` (1008), `TC-RN-NEW-28-1` | Póliza **individual** (`POL_TPOPLZA = 'I'`) con `POL_POLIZA_SIMON` no nulo que **pase** `FUN_VALIDA_PAGO_PLZA` y la cabecera; póliza **provisoria** (la marca viene de `SIM_PCK_NOVEDADES_LIBERTADOR` por el enlace de Tronador); y una colectiva con `POL_POLIZA_SIMON` no nulo. | Las individuales dan 2001 en la consulta porque `FUN_VALIDA_PAGO_PLZA` falla; la marca provisoria no apareció en ~770 individuales barridas. Requiere al equipo de SIMON y Tronador. |
| B3 | `TC-RN-084-1` (1025) | Solicitud con póliza de desempleo (marca `D`) y `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` implementada. | La rutina es un esqueleto en DEV. Mismo requisito que desbloquearía `TC-RN-018-1`, `019-1`, `037-A-1` y `037-B-1` (ola 6). |
| B4 | `TC-RN-219-B-1` | Una combinación (sucursal, compañía, tipo de póliza) con `TAP_TPO_TSA = 'U'` para el ramo 12, amparo 01 en `TRFA_AMPROS_PRDCTO`, usada solo por una póliza de prueba. | Solo hay tarifas `M` (todas) y `A` (2501, tipo `I`). Cambiar una tarifa compartida afecta a todos los usuarios de esa sucursal: hace falta una póliza de prueba aparte. |
| B5 | `TC-RN-172-1` (1029), `TC-RN-NEW-90-1` (1022), `TC-RN-032-1` (1031) | 172: concepto tipo `S` del ramo 12 con base mensual (`VPR_VLOR_BASE`) distinta de su propio código para que `RN-NEW-90` no lo rechace antes. 032 y NEW-90: el motivo registrado es "no se encontró una solicitud que cumpla la condición"; la fábrica reabre el análisis con la fuente de la forma cuando el DBA confirme qué conceptos existen. | Los conceptos `S` sin base mensual tienen la base igual a su código. |
| B6 | `TC-RN-NEW-27-1`, `TC-RN-NEW-10-1` | NEW-27: solicitud cuya póliza resuelta por `IBUSCA_POLIZA` difiera de la del riesgo vigente (cesión). NEW-10: aviso guardado con un concepto de recuperación (`VPR_TPO_VLOR = 'R'`) de constituido mayor que 0 y 2 o más periodos, que la consulta cargue. | NEW-27: 0 de 3.620 consultas con traza tomaron la rama. NEW-10: la recuperación se guarda con constituido 0. |
| B7 | `TC-RN-027-B-1`, `TC-RN-NEW-36-1`, `TC-RN-213-1` | 027-B: liquidación pagada (estado 03) de valor 0 o menor, origen distinto de V, E, N, A, R, de un siniestro **anulado**, que cubra una mora de menos de 180 días. NEW-36: liquidación cuyo rango (con hora) cubra una mora sin hora. 213: liquidación de canon con desde menor que su propia `LQT_FCHA_MRA`. | Hay 519 solicitudes con liquidaciones 03 de valor 0, pero son de avisos vigentes y RN-031 rechaza el alta. **Cuidado:** `VLRES_LQDCION` dispara `TRI_ACT_DDAS` (recalcula la deuda) y `LQDCNES_DTLLE` dispara `TRG_VALIDA_FECHA`; leer sus fuentes antes de tocar. `LQT_FCHA_MRA` no se puede cambiar libremente: `LQT_DVA_FK` la liga a una deuda. |
| B8 | `TC-RN-160-1`, `TC-RN-162-1` (5016) | El alta llega a objetar (RN-163) y `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION` rechaza con `ORA-20021` si la solicitud no tiene una liquidación de concepto con estado de cuenta `S`. Hace falta una solicitud **vigente** con esa liquidación, o que el dueño de esa rutina la corrija. | La semilla de límite de cobertura del 2026-12-11 ya está; la retirada no tiene la liquidación. |

## Grupo C: no se resuelve con datos

| Casos | Por qué |
|---|---|
| `TC-RN-118-1`, `TC-RN-125-1`, `TC-RN-132-1` | La condición choca con otras reglas (118 exige un arrendatario hallado y a la vez sin póliza ni estudio; 125 choca con RN-024; en 132 los periodos nunca pasan de 2 con ninguna mora probada de 5 a 200 días). Se dejan como no ejecutables. |
| `TC-RN-224-1` | Exige un hasta en febrero bisiesto. Los triggers de `LQDCNES_DTLLE` rechazan las fechas de febrero de 2024 y de 2028 (RN-225); solo se podrá probar cuando una mora real caiga en febrero de 2028. |
| `TC-RN-123-1` | Dos avisos vigentes con la misma solicitud y mora: habría que insertar avisos a mano (consecutivo, amparo, valores). Muy invasivo; no se recomienda. |
| `TC-RN-081-1`, `TC-RN-263-B-1`, `TC-RN-NEW-07-1` (1020) | El motivo del catálogo es "el adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen"; no se pudo definir un dato que produzca 1020. Requiere revisar la regla con negocio. |

## Casos por grupo (los 34 de la ola 5)

- **A (5):** `TC-RN-220-C-1`, `TC-RN-219-A-1`, `TC-RN-NEW-96-1`, `TC-RN-NEW-98-1`, `TC-RN-067-1`.
- **B (20):** B1 `TC-RN-NEW-06-1`, `TC-RN-NEW-22-1`, `TC-RN-NEW-12-2` (3) · B2 `TC-RN-083-1`, `TC-RN-140-1`, `TC-RN-147-1`, `TC-RN-028-A-1`, `TC-RN-NEW-28-1` (5) · B3 `TC-RN-084-1` (1) · B4 `TC-RN-219-B-1` (1) · B5 `TC-RN-172-1`, `TC-RN-NEW-90-1`, `TC-RN-032-1` (3) · B6 `TC-RN-NEW-27-1`, `TC-RN-NEW-10-1` (2) · B7 `TC-RN-027-B-1`, `TC-RN-NEW-36-1`, `TC-RN-213-1` (3) · B8 `TC-RN-160-1`, `TC-RN-162-1` (2).
- **C (8):** `TC-RN-118-1`, `TC-RN-125-1`, `TC-RN-132-1`, `TC-RN-224-1`, `TC-RN-123-1`, `TC-RN-081-1`, `TC-RN-263-B-1`, `TC-RN-NEW-07-1`.
- **D (1):** `TC-RN-208-B-1`.

## Cómo reportar

Por cada ítem, un mensaje a la fábrica con: número de la semilla o del grupo, hora de ejecución, resultado de la comprobación previa y posterior, y los conteos de filas autónomas. Si algo no coincidió, el texto del error de Oracle.

La fábrica registra cada resultado en `runs/<corrida>/` y en el `CHANGELOG.md`. Las reversas las corre el DBA cuando la fábrica avise.
