# Propuesta: correcciones que encontraron las pruebas por regla (2026-12-01)

## Estado (2026-12-01, 21:25 UTC): aplicadas y recompiladas

Por pedido de la persona, las dos correcciones se aplicaron a mano en `output/PKG_RGSTRO_SNSTROS.pkb` y se recompilaron en dev (10.1.2.76) con `--fase compilar --reemplazar`. Spec y body quedaron `VALID`. El respaldo del código anterior está en `respaldos_bd/20261201T212451Z/`.

- **D-1:** se quitó el reinicio del contexto en `PRC_ORQ_CONSULTAR_CABECERA`.
- **D-2:** se agregó `PRC_ARMAR_SALIDA_CONSULTA`, que se llama desde `PRC_CONSULTAR_SOLICITUD` en el camino normal y en el de excepción.

Después de recompilar, las pruebas por regla dan 20 de 20 OK y 28 de 28 comprobaciones de la salida OK. La vigilancia quedó en 0 filas antes y después.

**Aprobado por `jidiaz` el 2026-12-01 (`DA-28`) y llevado al diseño el mismo día:**
- `design.json` tiene `PRC_ARMAR_SALIDA_CONSULTA` en la sección 6, junto con el inicio único del contexto.
- Las partes `sec_6` y `sec_7` tienen las correcciones y la caché quedó registrada.
- El Gate 2 se volvió a aprobar.
- `generate` reproduce el `.pkb` sin agente y se recompiló en dev.
- `verify` volvió a 5 hallazgos.

Antes de llevarlo al diseño, `verify` decía:
- `PRC_ARMAR_SALIDA_CONSULTA` está en el cuerpo pero no en `design.json` (hallazgo "Estructura").
- Las dos correcciones son ediciones manuales (`output/correcciones_manuales.diff`). Si se vuelve a ejecutar `generate` sin llevarlas al diseño, se pierden.

Para no perderlas hay dos caminos:
1. Registrar en `decisiones_aprobador.md` una decisión con este texto, que después se lleva al diseño en el próximo `design`:
   - (a) la cabecera no reinicia el contexto;
   - (b) la consulta copia a `T_CONSULTA_SOLICITUD` los datos del contexto, más el riesgo (V o R) y los conceptos sugeridos (origen S).
2. Rediseñar con esas dos decisiones. Esto invalida el Gate 2.

La línea base de `verify` se movió de 5 a 6 hallazgos como cambio intencional (`tests/baseline.py snapshot`).

## Hallazgo original

Evidencia de la primera corrida: 20 casos en dev, con ROLLBACK por caso y la vigilancia en 0 filas antes y después. Dieron 17 OK y 3 FALLA.

## D-1. La mora informada se ignora en la consulta y en el registro

**Síntoma:**

| Caso | Entrada | Esperado | Obtenido |
|---|---|---|---|
| TC-RN-022-1 | Mora de hace 200 días, aviso de hoy | 1012 | 0 |
| TC-RN-023-1 | Mora posterior al aviso (aviso HOY-10, mora HOY-5) | 1013 | 1102 |
| TC-RN-026-1 | Mora anterior a la del último siniestro (2026-09-01) | 1103 | 0 |

Con aviso de hoy y mora HOY-91 también devuelve 0.

Comprobación con aviso HOY-10:
- Sin mora informada, devuelve 0.
- Con mora HOY-5, HOY-60 o HOY-300, devuelve 1102 en los tres casos.

La mora informada solo decide si las validaciones de mora corren, porque `V_VALIDA_MORA` mira `P_ENTRADA.P_FCHA_MRA IS NOT NULL`. Su valor no se usa: una mora de hace 300 días debería dar 1012.

**Causa:**
1. `PRC_VALIDAR_ENTRADA_CONSULTA` (línea 1549) y `PRC_VALIDAR_ENTRADA_REGISTRO` (línea 1614) copian `P_FCHA_MRA` a `P_CTX.FCHA_MRA`.
2. Después, `PRC_ORQ_CONSULTAR_CABECERA` llama de nuevo a `PRC_INICIALIZAR_CONTEXTO` (línea 6582). Esa rutina hace `P_CTX := V_VACIO` y solo conserva `MODO`.
3. Con `P_CTX.FCHA_MRA` nulo, `PRC_CALCULAR_RANGO_COBRO` propone como mora el primer día del mes anterior al aviso (línea 1876).
4. `PRC_VALIDAR_RANGO_FECHA_MORA` y `PRC_VALIDAR_MORA_UNICA` usan `NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA)` y validan la mora propuesta, no la informada.

Los resultados coinciden con esa mora propuesta:
- Con aviso de hoy, la mora propuesta es 2026-11-01. Pasa todas las validaciones.
- Con aviso HOY-10, la mora propuesta es 2026-10-01. Ya existe un aviso con esa mora, por eso sale 1102.

**Impacto:**
- En el registro también pasa por `PRC_ORQ_VALIDAR_CABECERA_ALTA`. Un alta con la mora digitada quedaría con la mora propuesta, salvo que la validación de la solicitud la detenga antes.
- RN-022, RN-023, RN-024 y RN-026 no protegen la mora que envía el adapter.

**Propuesta:**
- Que `PRC_ORQ_CONSULTAR_CABECERA` no reinicie el contexto. La inicialización ya la hace la operación pública: líneas 7154, 7294 y 7343.
- Otra opción: que conserve `FCHA_AVISO` y `FCHA_MRA` igual que conserva `MODO`.
- Una vez corregido, los tres casos deberían pasar sin cambiar el escenario.

## D-2. La consulta devuelve 0 con la salida casi vacía

**Síntoma:** el camino feliz (solicitud 6341511, aviso de hoy) devuelve 0. En `T_CONSULTA_SOLICITUD`:
- Vienen vacíos: `NMRO_PLZA`, `TIPO_POLIZA`, `FCHA_AVISO`, `FCHA_MRA`, `FCHA_PGO`, `PERIODOS` y `PRS_NMRO_IDNTFCCION`.
- `AVISOS`, `RIESGOS` y `CONCEPTOS` traen 0 filas.
- Solo se llenan `ARRENDATARIOS` (2), `ADVERTENCIAS` (2) y `SUM_VLOR_*`.

**Causa:** el body solo asigna `P_CTX.CONSULTA.ARRENDATARIOS`, `SUM_VLOR_AVSDO`, `SUM_VLOR_CNSTTDO`, y `AVISOS`/`CONCEPTOS` en dos sitios. Los datos se calculan en otros campos de `P_CTX` (`NMRO_PLZA`, `FCHA_MRA`, `PERIODOS`...), pero nadie los copia a `P_CTX.CONSULTA` antes de `P_CONSULTA := V_CTX.CONSULTA`.

**Impacto:** el adapter recibe una consulta "exitosa" sin los datos que necesita para armar el registro.

**Propuesta:**
- Agregar al final de `PRC_CONSULTAR_SOLICITUD` el mapeo de cada campo de `T_CONSULTA_SOLICITUD` desde el contexto.
- Agregar al ejecutor de pruebas aserciones sobre campos de la salida, no solo sobre el código.

## No probado y por qué

- **RN-029-B (hallazgo de la sección 11 del análisis):** en las pólizas individuales, `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` falla antes en dev con ORA-20502. El paquete devuelve 2001 (TC-RN-NEW-15-1 OK).
- **RN-022 por el registro:** con D-1 abierto, un alta con datos válidos llegaría a escribir. Se probó en su lugar RN-032 (valores en cero, 1031).
- **Casos de comportamiento y caminos felices de las operaciones que escriben:** el ejecutor los rechaza a propósito.
