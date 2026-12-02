# Propuesta: `T_VALOR_CONCEPTO.CONCEPTO` es más corto que el concepto real

**Estado:** borrador para la persona aprobadora. No cambia el diseño aprobado ni el Gate 2 hasta que se decida. Fecha: 2026-11-25.

## Hallazgo

El control "Tamaño de campos" de `verify` (fase `tamanos` y `factory/field_sizes.py`) marca:

- `PRC_VALIDAR_MANUAL_RETIRO`: `V_CONCEPTO.CONCEPTO VARCHAR2(2)` recibe `RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR`, que es `VARCHAR2(4)`.

`CONCEPTO` es un campo del tipo público `T_VALOR_CONCEPTO`, definido en `design.json` (`tipos`) como `VARCHAR2(2)`. En el ramo 12 hay **13.441 filas** de `RSGOS_VGNTES_AVLOR` con el concepto `C02` (copropiedades, cuota de administración), de 3 caracteres. La consulta toma el primer concepto del amparo de mayor código, ordenado por concepto; si en una solicitud ese concepto es `C02`, el retiro falla con ORA-06502 y devuelve el error interno 9999.

Un caso parecido en `PRC_VALIDAR_MANUAL_CUOTA` queda como aviso: la consulta filtra el concepto con `= C_CNF_CONCEPTO_CUOTA`, así que el valor siempre mide lo que mide la constante.

Además, un consumidor no puede enviar `C02` en `P_VALORES` (lista de `T_VALOR_CONCEPTO`): no cabe en el campo.

## Por qué no lo corregí

Es el contrato público del paquete: cambiarlo cambia `design.json` (invalida el Gate 2) y la especificación que ven los consumidores. La regla de la fábrica es que esas decisiones son de la persona aprobadora.

## Propuesta

`DA-28` (borrador): declarar `T_VALOR_CONCEPTO.CONCEPTO` como `VARCHAR2(4)` (el tamaño de `RVL_CNCPTO_VLOR`) en `design.json` y en la especificación, y revisar si algún código compara el concepto con constantes de 2 caracteres que deban aceptar `C02`.

Pasos si se aprueba:
1. Copiar `DA-28` a `decisiones_aprobador.md` y cambiar el tipo en `design.json` (o pedir `design --forzar`, que rehace todo el diseño; no lo recomiendo por un campo).
2. Reaprobar el Gate 2.
3. Cambiar `VARCHAR2(2)` por `VARCHAR2(4)` en `T_VALOR_CONCEPTO` del `.pks` y recompilar con la fase `compilar` (`--reemplazar`; el paquete es propio).
4. `verify` debe dar 0 en "Tamaño de campos".

## Qué no está verificado

No conté cuántas solicitudes tienen `C02` como primer concepto del amparo de mayor código: la cifra de 13.441 son filas, no solicitudes afectadas.
