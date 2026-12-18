# Casos pendientes por complejidad: IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS

Ejecutados: 168 de 312; verificados por código (no cuentan como ejecutados): 76; no aplican a la API (DA-47, fuera del total): 32. Documento generado por `tools/clasificar_complejidad.py`.

## N1 · Consulta con rechazo o aviso (6)

Solo lectura: barrido de PRC_CONSULTAR_SOLICITUD y armador de escenario.

Motivos vigentes: sin_dato 6

- `TC-RN-NEW-06-1` (esperado 1015): Ninguna póliza de DEV carece de forma de giro.
- `TC-RN-NEW-22-1` (esperado 1015): Ninguna póliza de DEV carece de forma de giro.
- `TC-RN-028-A-1` (esperado 1008): La marca de póliza provisoria viene de Tronador y no apareció en las pólizas probadas.
- `TC-RN-118-1` (esperado 1003): Exige un arrendatario hallado y a la vez sin póliza ni estudio con arrendatario. Casi inalcanzable.
- `TC-RN-125-1` (esperado 5013): Exige riesgo vigente reciente sin recibos y mora anterior al vigente, pero choca con RN-024.
- `TC-RN-132-1` (esperado 1034): Los períodos no pasan de 2 con ninguna mora probada.

## N2 · Consulta con resultado 0 y oráculo SQL (1)

Solo lectura: Spec con SELECT como oráculo.

Motivos vigentes: sin_dato 1

- `TC-RN-NEW-27-1` (esperado 0): Exige una solicitud cuya póliza resuelta por IBUSCA_POLIZA difiera de la del riesgo vigente (cesión). En 3.620 consultas con traza del barri

## N3 · Escritura con rechazo de validación (10)

Operación que escribe pero rechaza antes: ROLLBACK, barrera ZZ, dato elegido uno a uno.

Motivos vigentes: sin_dato 10

- `TC-RN-081-1` (esperado 1020): El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen.
- `TC-RN-083-1` (esperado 1024): Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV.
- `TC-RN-084-1` (esperado 1025): Exige póliza de desempleo; la rutina está vacía en DEV.
- `TC-RN-123-1` (esperado 1023): No hay dos avisos vigentes con la misma solicitud y mora.
- `TC-RN-140-1` (esperado 1016): Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV.
- `TC-RN-147-1` (esperado 1018): Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV.
- `TC-RN-162-1` (esperado 5016): Con la semilla de límite de cobertura (2026-12-16) la retirada llega a objetar (RN-163) y PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION, de la b
- `TC-RN-172-1` (esperado 1029): Los conceptos S sin base mensual tienen la base igual a su código y RN-NEW-90 los rechaza antes.
- `TC-RN-263-B-1` (esperado 1020): El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen.
- `TC-RN-NEW-07-1` (esperado 1020): El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen.

## N4 · Éxito con escritura (COMMIT) (3)

Ensayo con ROLLBACK, luego newman con COMMIT controlado en DEV.

Motivos vigentes: sin_dato 2, exito_escritura 1

- `TC-RN-027-B-1` (esperado 0): PRC_VALIDAR_PAGO_ANTERIOR solo corre en el alta (modo A), no en la consulta. El caso es un alta que sigue adelante porque la liquidación pag
- `TC-RN-036-1` (esperado 0): El aviso también queda en A por RN-113 (el vigente no tiene amparo básico a la mora), y los siniestros propios con A salieron de esa rama o 
- `TC-RN-160-1` (esperado 0): Con la semilla de límite de cobertura (2026-12-16) la retirada llega a objetar (RN-163) y PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION, de la b

## N5 · Requiere referencia o revisión humana (34)

Cálculo sin esperado independiente, lógica de pantalla, rutina externa.

Motivos vigentes: calculo 34

- `TC-RN-087-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-111-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-112-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-113-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-113-B-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-114-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-117-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-119-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-120-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-120-B-1` (esperado 0): Modo mixto (vigente más recibos): el SELECT da el valor del recibo y el del vigente, pero la consulta los combina con el recorte de RN-128 y
- `TC-RN-126-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-126-B-1` (esperado 0): Modo mixto (vigente más recibos): el SELECT da el valor del recibo y el del vigente, pero la consulta los combina con el recorte de RN-128 y
- `TC-RN-128-A-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-128-B-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-128-C-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-128-D-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-128-E-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-128-F-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-129-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-130-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-131-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-133-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-24-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-28-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-63-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-68-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-70-1` (esperado 0): Modo mixto (vigente más recibos): el SELECT da el valor del recibo y el del vigente, pero la consulta los combina con el recorte de RN-128 y
- `TC-RN-NEW-72-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-73-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-74-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-75-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-80-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-83-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.
- `TC-RN-NEW-64-1` (esperado 0): Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar.

## N6 · No automatizable en DEV (4)

Falla de base, rutina vacía, inalcanzable o bloqueado por un defecto.

Motivos vigentes: rutina_vacia 4

- `TC-RN-018-1` (esperado 5004): La rutina de la que depende está vacía en DEV, así que la regla no se puede disparar.
- `TC-RN-019-1` (esperado 5005): La rutina de la que depende está vacía en DEV, así que la regla no se puede disparar.
- `TC-RN-037-A-1` (esperado 0): Póliza de desempleo: la rutina está vacía en DEV.
- `TC-RN-037-B-1` (esperado 0): Póliza de desempleo: la rutina está vacía en DEV.
