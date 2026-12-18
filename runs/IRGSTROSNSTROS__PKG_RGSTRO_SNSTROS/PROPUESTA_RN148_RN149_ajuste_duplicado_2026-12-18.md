# Propuesta: esperado de TC-RN-148-1 y TC-RN-149-1 (ajuste de canon y cuota en AMNTOS_SNSTROS), 2026-12-18

**Estado: borrador para la persona aprobadora, sin aplicar.** Pedido de `jidiaz` el 2026-12-18: revisar en la forma el 1111 que dio el ensayo de D-42.

## Qué dice la forma (`IRGSTROSNSTROS_CLEAN.fmt`, KEY-COMMIT, líneas 290 a 330)

- `VALIDA_SEGURO_INDEMNIZA` (línea 14997) suma `AMN_VLOR` del concepto en `AMNTOS_SNSTROS` y lo compara con `RVL_VLOR` del riesgo vigente.
- Si difieren, hace un **INSERT** del ajuste (`'Se inserta este registro para que el valor indemnizado por canon quede igual al asegurado.'`), con fecha fija `TO_DATE(mora || ' 09:08:06')` en `AMN_FCHA_AMNTO` y en `AMN_FCHA_ACTLZCION`. No hay ningún UPDATE de ese ajuste: los UPDATE de `AMNTOS_SNSTROS` de la forma (líneas 6420 a 6720) son de los aumentos y de la recuperación mensual.
- Si el INSERT falla, `MOSTRAR_MENSAJE('Error insertando el registro en amntos_snstros .'||sqlerrm,'E',FALSE)` y `CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK)`: se deshace todo lo que no se había confirmado. Para la cuota (02) es igual, con otro mensaje.

## La llave

`AMN_PK` = `AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_CNCPTO, AMN_FCHA_ACTLZCION` (consultado en DEV). Como `AMN_FCHA_ACTLZCION` es siempre la mora a las 09:08:06, **un segundo ajuste del mismo concepto en el mismo siniestro viola la llave**. Eso ocurre en la forma y en el paquete.

## Qué hace el paquete

`PRC_INSERTAR_AJUSTE_CANON_CUOTA` hace el mismo INSERT, con la misma fecha y la misma observación. Su `WHEN OTHERS` llama a `PRC_MAPEAR_EXCEPCION`, que traduce `ORA-00001` por `PRC_MAPEAR_PK_DUPLICADA` a **1111** (`C_ERR_REGISTRO_DUPLICADO`, RN-256-A, "El registro viola una restriccion de integridad de los datos"). El registro termina sin escribir nada.

## Reproducido el 2026-12-18 (ensayo con ROLLBACK, paquete compilado con DA-46)

`tools/trazar_ensayo_api.py --lote EXITO_CONTROLADO/LOTE_OLA2_2026-12-17/lote_modificar_aviso_A.json --indice 0`: modificación del siniestro propio 2026101524 (aviso `A`, ya tiene el ajuste de canon de -50.000 del alta) con avisado mensual 2.000.000. La traza muestra:

```
PRC_CALCULAR_AJUSTE_CANON_CUOTA ... rama IF V_SINIES_CANON > 0 AND V_SEGURO_CANON > 0 AND V_SINIES_CANON <> V_SEGURO_CANON
PRC_INSERTAR_AJUSTE_CANON_CUOTA ... rama IF P_CTX.HAY_AJUSTE_CANON = 'S'
PRC_INSERTAR_AJUSTE_CANON_CUOTA ... rama EXCEPTION WHEN OTHERS sqlerrm=ORA-00001: unique constraint (ADMSISA.AMN_PK) violated
=== FIN PRC_REGISTRAR_SINIESTRO codigo=1111 regla=RN-256-A
```

## Conclusión

1. **No es un defecto del paquete.** La forma también inserta, con la misma llave fija, y también falla y deshace todo. El paquete responde 1111 donde la forma muestra "Error insertando el registro en amntos_snstros. ORA-00001" y limpia la pantalla. El comportamiento es el mismo: la operación se rechaza sin escribir. Que la forma no permita cambiar el avisado de un aviso que ya tiene ajuste puede ser una limitación de negocio heredada: queda como pregunta (abajo).
2. **El esperado de DA-42 está mal para estos dos casos.** DA-42 los pasó a 9999 (mapeo para "cualquier otro error"). Pero la falla de base que de verdad ocurre en esa rutina es la llave duplicada, y el paquete responde 1111.
3. **`TC-RN-148-1` se puede dar por ejecutado** con la traza de arriba como evidencia (vía `ensayo`), con esperado 1111.
4. **`TC-RN-149-1` (cuota) no se puede reproducir con datos propios.** Ningún siniestro propio tiene un ajuste de cuota previo ni cuota (02) en el riesgo vigente (consulta del 2026-12-18). Por la misma llave, su falla real también es 1111. Queda "Verificado por código" con esperado 1111.

## Qué se propone (a aprobar)

- **DA-48:** en `ajustes_catalogo.json` de registro, `TC-RN-148-1` y `TC-RN-149-1` pasan de 9999 a 1111 (`C_ERR_REGISTRO_DUPLICADO`, CONFLICTO, 409). El motivo es la llave fija `AMN_PK` en la forma y en el paquete.
- `TC-RN-148-1` se registra en `evidencias_exito.json` como ejecutado con la traza del ensayo. **No va al escenario de `ejecutar_pruebas`**: el caso escribe la cabecera antes de fallar y cada corrida dejaría una fila autónoma en `CO532_AUD_INTEGR_SINIESTRO_SAI`.
- `TC-RN-149-1` sigue "Verificado por código". Para eso, `tools/verificar_por_codigo.py` debe aceptar que un caso reclasificado a 1111 lo respalde la cadena `PRC_MAPEAR_EXCEPCION` → `PRC_MAPEAR_PK_DUPLICADA` (hoy el camino 3 solo acepta 9999).
- Efecto: +1 caso ejecutado y +1 regla probada (RN-148); RN-149 sigue verificada por código.

## Pregunta para negocio

Con un aviso que ya tiene el ajuste de canon del alta, un cambio posterior del avisado (aviso `A`) no se puede grabar ni en la forma ni en el paquete, porque el segundo ajuste choca con la llave. ¿Es lo esperado, o el ajuste debería actualizarse? Si debe actualizarse, es un cambio de comportamiento respecto de la forma y necesita su propia DA.

## Fila autónoma

El ensayo de traza dejó una fila en `CO532_AUD_INTEGR_SINIESTRO_SAI`. Se agrega a `PEDIDOS_DESBLOQUEO/LIMPIEZA_autonomas_2026-12-18.sql`.
