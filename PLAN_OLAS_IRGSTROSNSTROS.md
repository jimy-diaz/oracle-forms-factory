# Plan por olas de esfuerzo: IRGSTROSNSTROS

Generado por `tools/clasificar_olas.py`. Ejecutados 220 de 372; verificados por lectura de código 90 (no cuentan como ejecutados); en plantilla 62.
Las cifras de casos nuevos son una cota superior: un caso solo pasa a Ejecutado si corre en DEV con el esperado del catálogo.

| Ola | Casos | RGSTRO | LQDCN | Acumulado si se completa |
|---|---|---|---|---|
| Ola 1 · Esfuerzo bajo | 0 | 0 | 0 | 220 |
| Ola 2 · Esfuerzo bajo-medio | 0 | 0 | 0 | 220 |
| Ola 3 · Esfuerzo medio | 1 | 1 | 0 | 221 |
| Ola 4 · Esfuerzo alto | 33 | 33 | 0 | 254 |
| Ola 5 · Bloqueado por un tercero | 24 | 20 | 4 | 278 |
| Ola 6 · No ejecutable en DEV | 4 | 4 | 0 | no aplica |

## Ola 1 · Esfuerzo bajo (0)

El agente solo, con SELECT y consulta con ROLLBACK. Sin escritura ni terceros.

Herramientas: armar_comportamiento_consulta.py (Spec con oráculo SELECT) y ejecutar_pruebas.

Motivos: 


## Ola 2 · Esfuerzo bajo-medio (0)

El agente solo: valores guardados con oráculo, o ensayo de éxito con ROLLBACK de a un caso.

Herramientas: armar_comportamiento_consulta.py, ensayar_liquidacion.py, skill factory-exito-controlado.

Motivos: 


## Ola 3 · Esfuerzo medio (1)

Una búsqueda de datos dirigida desbloquea varios casos a la vez; puede pedir una decisión o una semilla.

Herramientas: barrer_consulta.py --extra, medir_alta_vigente.py, trazar_caso.py.

Motivos: sin_dato 1

- `RG` `TC-RN-036-1` (esperado 0): El aviso también queda en A por RN-113 (el vigente no tiene amparo básico a la mora), y los siniestros propios con A salieron de esa rama o cambiaron 

## Ola 4 · Esfuerzo alto (33)

Cálculo: exige un resultado de referencia independiente (la forma original) y a una persona con acceso a la forma.

Herramientas: referencia_historica.py (método A/B), skill factory-referencia-calculo.

Motivos: calculo 33

- `RG` `TC-RN-087-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-111-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-112-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-113-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-113-B-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-114-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-117-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-119-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-120-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-120-B-1` (esperado 0): Modo mixto (vigente más recibos): el SELECT da el valor del recibo y el del vigente, pero la consulta los combina con el recorte de RN-128 y con las f
- `RG` `TC-RN-126-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-126-B-1` (esperado 0): Modo mixto (vigente más recibos): el SELECT da el valor del recibo y el del vigente, pero la consulta los combina con el recorte de RN-128 y con las f
- `RG` `TC-RN-128-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-128-B-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-128-C-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-128-D-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-128-E-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-128-F-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-129-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-130-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-131-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-133-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-24-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-63-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-68-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-70-1` (esperado 0): Modo mixto (vigente más recibos): el SELECT da el valor del recibo y el del vigente, pero la consulta los combina con el recorte de RN-128 y con las f
- `RG` `TC-RN-NEW-72-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-73-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-74-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-75-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-80-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-83-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `RG` `TC-RN-NEW-64-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.

## Ola 5 · Bloqueado por un tercero (24)

No hay dato en DEV: depende de DBA, dueño de una rutina o negocio. Se desbloquea con una petición, no con trabajo del agente.

Herramientas: BORRADOR_*.sql para el DBA o PROPUESTA_*.md.

Motivos: sin_dato 22, exito_escritura 1, calculo 1

- `RG` `TC-RN-NEW-06-1` (esperado 1015): Ninguna póliza de DEV carece de forma de giro.
- `RG` `TC-RN-NEW-22-1` (esperado 1015): Ninguna póliza de DEV carece de forma de giro.
- `RG` `TC-RN-028-A-1` (esperado 1008): La marca de póliza provisoria viene de Tronador y no apareció en las pólizas probadas.
- `RG` `TC-RN-118-1` (esperado 1003): Exige un arrendatario hallado y a la vez sin póliza ni estudio con arrendatario. Casi inalcanzable.
- `RG` `TC-RN-125-1` (esperado 5013): Exige riesgo vigente reciente sin recibos y mora anterior al vigente, pero choca con RN-024.
- `RG` `TC-RN-132-1` (esperado 1034): Los períodos no pasan de 2 con ninguna mora probada.
- `RG` `TC-RN-NEW-27-1` (esperado 0): Exige una solicitud cuya póliza resuelta por IBUSCA_POLIZA difiera de la del riesgo vigente (cesión). En 3.620 consultas con traza del barrido ninguna
- `RG` `TC-RN-081-1` (esperado 1020): El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen.
- `RG` `TC-RN-083-1` (esperado 1024): Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV.
- `RG` `TC-RN-084-1` (esperado 1025): Exige póliza de desempleo; la rutina está vacía en DEV.
- `RG` `TC-RN-123-1` (esperado 1023): No hay dos avisos vigentes con la misma solicitud y mora.
- `RG` `TC-RN-140-1` (esperado 1016): Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV.
- `RG` `TC-RN-147-1` (esperado 1018): Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV.
- `RG` `TC-RN-162-1` (esperado 5016): Con la semilla de límite de cobertura (2026-12-16) la retirada llega a objetar (RN-163) y PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION, de la base, recha
- `RG` `TC-RN-172-1` (esperado 1029): Los conceptos S sin base mensual tienen la base igual a su código y RN-NEW-90 los rechaza antes.
- `RG` `TC-RN-263-B-1` (esperado 1020): El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen.
- `RG` `TC-RN-NEW-07-1` (esperado 1020): El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen.
- `RG` `TC-RN-027-B-1` (esperado 0): PRC_VALIDAR_PAGO_ANTERIOR solo corre en el alta (modo A), no en la consulta. El caso es un alta que sigue adelante porque la liquidación pagada que cu
- `RG` `TC-RN-160-1` (esperado 0): Con la semilla de límite de cobertura (2026-12-16) la retirada llega a objetar (RN-163) y PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION, de la base, recha
- `RG` `TC-RN-NEW-28-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `LQ` `TC-RN-NEW-12-2` (esperado 2002): El 2002 exige una póliza sin forma de giro o con una forma de giro cuyo orden no tenga fechas de pago; en DEV todas las pólizas del ramo 12 tienen for
- `LQ` `TC-RN-213-1` (esperado 1011): RN-213 compara el desde de cada liquidación de canon con su propia fecha de mora (LQT_FCHA_MRA), no con la mora que se envía: solo falla si existe una
- `LQ` `TC-RN-219-B-1` (esperado 0): Exige una tarifa U (única) en TRFA_AMPROS_PRDCTO; en DEV el amparo 01 del ramo 12 solo tiene M y A.
- `LQ` `TC-RN-224-1` (esperado 0): Exige un hasta en febrero bisiesto con mora el dia 29 o 30. Los triggers de LQDCNES_DTLLE rechazan las fechas de febrero de 2024 y de 2028 (RN-225 sin

## Ola 6 · No ejecutable en DEV (4)

Falla de base, rutina vacía, borrado físico, lógica de pantalla o dato personal. Se documenta el motivo; se revisa contra el código, no se ejecuta.

Herramientas: Revisión de código; sin ejecución.

Motivos: rutina_vacia 4

- `RG` `TC-RN-018-1` (esperado 5004): La rutina de la que depende está vacía en DEV, así que la regla no se puede disparar.
- `RG` `TC-RN-019-1` (esperado 5005): La rutina de la que depende está vacía en DEV, así que la regla no se puede disparar.
- `RG` `TC-RN-037-A-1` (esperado 0): Póliza de desempleo: la rutina está vacía en DEV.
- `RG` `TC-RN-037-B-1` (esperado 0): Póliza de desempleo: la rutina está vacía en DEV.
