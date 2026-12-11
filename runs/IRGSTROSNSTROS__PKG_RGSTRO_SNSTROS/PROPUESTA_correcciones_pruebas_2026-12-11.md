# Propuesta de corrección: D-16 y D-17 (pruebas del grupo C, 2026-12-11)

Borrador para la persona aprobadora. No se cambió el paquete: viene de un diseño con Gate 2 y la corrección necesita una decisión `DA-xx` (receta en la skill `factory-rule-tests`, sección "Aplicar una corrección aprobada").

Los dos defectos salieron al probar rechazos del registro con la segunda barrera (concepto `ZZ`). En ambos casos el resultado es 1022 (la barrera) en vez del código de la regla: la regla no se evalúa. La vigilancia de escritura dio 0 filas en todas las corridas.

## D-16: RN-146 (fecha de aviso distinta, 1017) nunca se evalúa

- **Dónde:** `PRC_VALIDAR_COHERENCIA_FECHAS` (`.pkb` línea 3220) compara `P_CTX.SNA_FCHA_AVSO` con `P_ENTRADA.P_FCHA_AVISO`, solo si el primero no es nulo.
- **Por qué no corre:** en la modificación, `PRC_ORQ_VALIDAR_MODIFICACION` llama primero a `PRC_ORQ_VALIDAR_CABECERA_ALTA` (que incluye la coherencia de fechas) y después a `PRC_CARGAR_AVISO_EXISTENTE`, que es quien carga `SNA_FCHA_AVSO` (líneas 883 a 887). En el alta el aviso es nuevo y el campo siempre es nulo. Resultado: la condición nunca se cumple.
- **Evidencia:** `TC-HALLAZGO-D16`. Modificación del siniestro 2026101484 (aviso del 2026-11-25) con fecha de aviso digitada hoy: devuelve 1022 (barrera) en vez de 1017. La traza (`tools/trazar_caso.py TC-HALLAZGO-D16`) muestra la rama `IF P_CTX.POLIZA_SIMON IS NULL` de `PRC_VALIDAR_COHERENCIA_FECHAS`: salió por la segunda condición sin evaluar RN-146.
- **Corrección propuesta:** en `PRC_ORQ_VALIDAR_MODIFICACION`, evaluar RN-146 después de `PRC_CARGAR_AVISO_EXISTENTE` (por ejemplo, separar la comprobación de RN-146 en un procedimiento propio y llamarlo ahí), o leer la fecha de aviso del siniestro dentro de la coherencia cuando hay `P_NMRO_SNSTRO`.
- **Pregunta para negocio:** en la forma, RN-146 se dispara al validar la fecha de aviso con el aviso ya cargado en pantalla. Confirmar que debe rechazar en la modificación y que en el alta no aplica.
- **Regresión:** `TC-HALLAZGO-D16` debe pasar a 1017; `TC-RN-121-1` y los demás casos de modificación con fecha de aviso 2026-11-25 deben seguir igual.

## D-17: RN-NEW-52 (póliza o ramo no modificables, 1039) nunca rechaza

- **Dónde:** `PRC_ORQ_VALIDAR_MODIFICACION` (línea 7964) rechaza si `P_CTX.NMRO_PLZA <> P_CTX.SNA_NMRO_PLZA` o `P_CTX.RAM_CDGO <> P_CTX.SNA_RAM_CDGO`.
- **Por qué no corre:** justo antes, `PRC_CARGAR_AVISO_EXISTENTE` asigna `P_CTX.NMRO_PLZA := P_CTX.SNA_NMRO_PLZA` (línea 899), `P_CTX.CLSE_PLZA := P_CTX.SNA_CLSE_PLZA` y `P_CTX.RAM_CDGO := P_ENTRADA.P_RAM_CDGO`, y también `SNA_RAM_CDGO := P_ENTRADA.P_RAM_CDGO`. Los dos lados de la comparación son siempre iguales.
- **Evidencia:** `TC-HALLAZGO-D17`. Siniestro 2026064734 en la póliza 12606 de la solicitud 11822886, cuyo riesgo vigente está en la póliza 12267: devuelve 1022 (barrera) en vez de 1039.
- **Corrección propuesta:** guardar la póliza y el ramo resueltos por la cabecera antes de `PRC_CARGAR_AVISO_EXISTENTE` (o comparar contra `P_ENTRADA.P_RAM_CDGO` y la póliza del riesgo vigente) y hacer la comparación con esos valores.
- **Pregunta para negocio:** qué valor representa "la póliza que el usuario quiere poner": en la forma el campo es editable en pantalla; en la API no hay un parámetro de póliza. Puede que la regla, adaptada a la API, solo deba aplicar al ramo (`P_RAM_CDGO` distinto del ramo del aviso), que hoy da 1201 porque el aviso se busca por ramo. Si es así, la regla se puede descartar del paquete con su motivo.
- **Regresión:** `TC-HALLAZGO-D17` debe dar 1039 o, si se descarta la regla, retirarse del escenario.

## Otros resultados del lote (no son defectos)

| Caso | Resultado | Motivo |
|---|---|---|
| TC-RN-172-1 | Sin caso | En el ramo 12, todo concepto de tipo S sin recuperación mensual base (`VPR_VLOR_BSE` nulo) tiene `VPR_VLOR_BASE` igual a su código (CH01, CHB1), y `PRC_VALIDAR_CONCEPTO_PRODUCTO` los rechaza antes con RN-NEW-90. Para los amparos 04 y 05 no hay conceptos así. RN-172 no se alcanza con los datos de DEV |
| TC-RN-NEW-36-1 | Sin caso | Las liquidaciones pagadas que solo tienen origen V, A o R (las que RN-027-A no cuenta) cubren un solo día con hora (2026-10-14 08:18:38). Una mora sin hora no cae en `BETWEEN desde AND hasta`. No hay liquidaciones de más de un día con ese origen |
| TC-RN-123-1 | Sin caso | Ninguna solicitud tiene dos avisos vigentes con la misma mora en los últimos 170 días |
| TC-RN-078-A-1 | Sin caso | `PRC_VALIDAR_DESFASE_MANUAL` corre después del ciclo de conceptos: la barrera ZZ cortaría antes, y sin barrera el caso llegaría a escribir |
| TC-RN-024-1 | Corregido | El dato envejeció (mora `HOY-10` ya no era anterior al ingreso 2026-12-01); se fijó la mora en 2026-11-15 |
