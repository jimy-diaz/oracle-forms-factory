# Reporte de recall (fábrica vs paquete existente)

- Reglas en el paquete existente: 16
- Recuperadas por la fábrica: 15 (94%)
- Faltantes: 1
- Extra en la fábrica (no etiquetadas en el paquete): 7

> Aviso: el cruce es por número de RN. El paquete reutiliza números con otro
> significado (p.ej. RN-20 = incremento > 20%), así que revisa cada fila a mano.

## Faltantes (en el paquete, no en la fábrica)

| RN | Descripción en el paquete |
|---|---|
| RN-20 | ', 'El incremento de canon + administracion supera el 20% (' || TO_CHAR(ROUND(V_INCREMENTO, 2)) |

## Recuperadas

| RN | Paquete | Reglas de la fábrica |
|---|---|---|
| RN-01 | valida la conexion con Tronador con un SELECT de prueba sobre VALIDA_CONTRON (via DB Link). Si no hay conexion retorna codigo 2001 (503). Se invoca de forma CON | R-001 |
| RN-02 | valida que el punto de atencion no sea NULL. Si lo es retorna codigo 1002. Origen: validacion del KEY-COMMIT de la forma. @param P_CTX contexto de la novedad (s | R-002 |
| RN-03 | valida que la poliza actual de la solicitud este vigente (estado IN 'V','R','T') y captura si es de facturacion mensual. Si no, codigo 1003. Origen: validacion  | R-003 |
| RN-04 | reasigna el analista de la solicitud segun la unidad del usuario y el nuevo canon (ASIGNAR_ANALISTA_UNIDAD). NO bloquea: si falla conserva el analista actual. O | R-004 |
| RN-06 | ', 'Debe indicar el valor del canon de arrendamiento.', 'CANON nulo o <= 0 en la entrada (AC)', | R-017 |
| RN-13 | ) normaliza el descuento <=0 a 0. Codigo 1009 si el resultado es negativo. Origen: procedimiento SUMATOTAL + WVI de TMP_VLOR_DESCTO de la forma. | R-030 |
| RN-16 | existe / RN-17 vigente en 'V','T'), captura si es de facturacion mensual, asigna la nueva poliza al contexto y aplica canon/cuota, analista, estudio y liquidaci | R-025 |
| RN-17 | vigente en 'V','T'), captura si es de facturacion mensual, asigna la nueva poliza al contexto y aplica canon/cuota, analista, estudio y liquidacion como AC. | R-026 |
| RN-38 | calcula el valor del estudio. Determina la base (cuota+canon si la cuota es >=50% del canon, si no canon), busca la tarifa por rango en VLRES_ESTDIO_INVSA (porc | R-036 |
| RN-39 | calcula el valor del estudio. Determina la base (cuota+canon si la cuota es >=50% del canon, si no canon), busca la tarifa por rango en VLRES_ESTDIO_INVSA (porc | R-039 |
| RN-40 | calcula el valor del estudio. Determina la base (cuota+canon si la cuota es >=50% del canon, si no canon), busca la tarifa por rango en VLRES_ESTDIO_INVSA (porc | R-040 |
| RN-41 | consolida el valor a liquidar a partir del estudio y el descuento, segun el tipo de concepto (VPM/DES restan, MPV suma). Antes (RN-13) normaliza el descuento <= | R-043 |
| RN-42 | ) ni si la liquidacion es <1. Si el concepto es MPV y el descuento supera el parametro, inserta nota credito (RN-44). Origen: procedimiento ABR_INSERTA_RCBO de  | R-046 |
| RN-43 | asegurabilidad (BLOQUEANTE). Si la solicitud ya esta como riesgo vigente en RSGOS_VGNTES (clave item + clase + ramo), la novedad NO se puede ejecutar: rechaza c | R-066 |
| RN-44 | ). Origen: procedimiento ABR_INSERTA_RCBO de la forma. @param P_CTX contexto de la novedad (entrada/salida) | R-057 |

## Extra en la fábrica

| RN | Reglas de la fábrica |
|---|---|
| RN-05 | R-006 |
| RN-07 | R-018 |
| RN-08 | R-022 |
| RN-09 | R-023 |
| RN-10 | R-034 |
| RN-11 | R-031 |
| RN-45 | R-009 |
