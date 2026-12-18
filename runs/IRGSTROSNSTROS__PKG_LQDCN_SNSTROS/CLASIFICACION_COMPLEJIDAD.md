# Casos pendientes por complejidad: IRGSTROSNSTROS__PKG_LQDCN_SNSTROS

Ejecutados: 52 de 74; verificados por código (no cuentan como ejecutados): 14; no aplican a la API (DA-47, fuera del total): 4. Documento generado por `tools/clasificar_complejidad.py`.

## N3 · Escritura con rechazo de validación (2)

Operación que escribe pero rechaza antes: ROLLBACK, barrera ZZ, dato elegido uno a uno.

Motivos vigentes: sin_dato 2

- `TC-RN-NEW-12-2` (esperado 2002): El 2002 exige una póliza sin forma de giro o con una forma de giro cuyo orden no tenga fechas de pago; en DEV todas las pólizas del ramo 12 
- `TC-RN-213-1` (esperado 1011): RN-213 compara el desde de cada liquidación de canon con su propia fecha de mora (LQT_FCHA_MRA), no con la mora que se envía: solo falla si 

## N4 · Éxito con escritura (COMMIT) (2)

Ensayo con ROLLBACK, luego newman con COMMIT controlado en DEV.

Motivos vigentes: sin_dato 2

- `TC-RN-219-B-1` (esperado 0): Exige una tarifa U (única) en TRFA_AMPROS_PRDCTO; en DEV el amparo 01 del ramo 12 solo tiene M y A.
- `TC-RN-224-1` (esperado 0): Exige un hasta en febrero bisiesto con mora el dia 29 o 30. Los triggers de LQDCNES_DTLLE rechazan las fechas de febrero de 2024 y de 2028 (
