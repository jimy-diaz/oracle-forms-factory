# Propuesta D-38 y D-39: destino del inmueble y división política en cambiar seguro (`PKG_LQDCN_SNSTROS`)

Borrador para la persona aprobadora. No está aplicado. Si se aprueba, se copia como DA-xx a `decisiones_aprobador.md`, se corrige `output/PKG_LQDCN_SNSTROS.pkb` y se recompila con `--fase compilar --reemplazar` (paquete propio, figura en `objetos_creados_bd.json`).

## Cómo se encontró

Campaña con COMMIT de cambiar seguro del 2026-12-15 (`tools/campana_cambiar_seguro.py`, caso CS-10, siniestro 2026101499, solicitud 11437811, concepto 02 de 130.000 a 120.000). Autorizada por la persona.

- Resultado: 9999 "Error interno al procesar la operacion".
- `CLIENT_INFO` de la sesión después de la llamada: `SQLCODE -1422 ORA-01422: exact fetch returns more than requested`.
- Flashback sobre las 222 tablas con columna de solicitud o siniestro: ninguna fila cambió. `OBJCNES_SNSTROS` no se pudo comparar (columna LONG), pero su conteo quedó igual.

## D-38: la división política sale de una consulta sin filtro de tipo

`PRC_CARGAR_DESTINO_DIVISION` lee `DI_DIVPOL_CODIGO` de `DIRECCIONES` solo con `DI_SOLICITUD`. Las 6 solicitudes con riesgo vigente y siniestro de DEV (11437811, 11611986, 11821664, 7387053, 12317941 y 10356279) tienen 2 direcciones, tipos `E` y `R`. La consulta da `TOO_MANY_ROWS` y la operación termina en 9999 antes de llamar a Operación.

El diseño (D-25) decía que `FUN_DIVISION_DIRECCION` no existía en la base. **Hoy existe** en `PKG_OPERACION` (leída con `tools/leer_rutina_bd.py PKG_OPERACION FUN_DIVISION_DIRECCION`):

```sql
SELECT D.DI_DIVPOL_CODIGO INTO V_DIVISION
  FROM DIRECCIONES D
 WHERE D.DI_SOLICITUD = P_SOLICITUD
   AND D.DI_TPO_DRCCION = 'R';
-- WHEN OTHERS: RAISE_APPLICATION_ERROR(-20501, ...)
```

Es la función que llama la forma (`PR_CAMBIO_SEGURO`, `sources/pack/081_program_unit__PR_CAMBIO_SEGURO.pl`, línea 54).

## D-39: el destino del inmueble se busca con otra llave

El paquete lee `SES_DSTNO_INMBLE` de `SLCTDES_ESTDIOS` con `SES_NMRO = solicitud`. `PKG_OPERACION.FUN_DESTINO_SOLICITUD`, la que llama la forma, lo busca por el arrendatario (Mantis 37877):

```sql
SELECT SES_DSTNO_INMBLE INTO V_DESTINO
  FROM SLCTDES_ESTDIOS, ARRNDTRIOS
 WHERE ARR_NMRO_SLCTUD = P_SOLICITUD
   AND ARR_SES_NMRO = SES_NMRO;
```

Con una solicitud cuyo estudio tiene otro número (arrendatario de otra sesión, ver RN-073), el paquete manda nulo o el destino de otro estudio.

## Opciones

| Opción | Cambio | A favor | En contra |
|---|---|---|---|
| A (recomendada) | Llamar `PKG_OPERACION.FUN_DESTINO_SOLICITUD` y `FUN_DIVISION_DIRECCION`, como la forma. Un error -20501 de cualquiera de las dos rechaza con `C_ERR_VALIDA_MANUAL_NO_DISPONIBLE` (2003) | Mismo comportamiento que la forma; menos código propio | Si la solicitud no tiene dirección `R`, la forma también fallaba: se rechaza en vez de mandar nulo |
| B | Mantener las consultas propias, agregar `DI_TPO_DRCCION = 'R'` y la unión con `ARRNDTRIOS`; sin fila, nulo | No depende de rutinas de otro paquete; tolera solicitudes sin dirección `R` | Duplica la lógica de `PKG_OPERACION` y se desactualiza si cambia |

## Qué desbloquea

Los 17 casos de cambiar seguro que siguen en plantilla (TC-OP-PRC_CAMBIAR_SEGURO, RN-095, 096, 097, 206, 207, 208-A, 208-B, 209, 213, 214-A, NEW-03, NEW-04, NEW-09, NEW-11, NEW-13, NEW-15, NEW-17): hoy todos los siniestros con riesgo vigente de DEV terminan en 9999 en este paso.

## Pasos si se aprueba

1. Copiar la decisión a `decisiones_aprobador.md` (la persona).
2. Corregir `PRC_CARGAR_DESTINO_DIVISION` en `output/PKG_LQDCN_SNSTROS.pkb`, recompilar con `--fase compilar --reemplazar --confirmar-compilar 10.1.2.76` y correr `ejecutar_pruebas` del paquete.
3. Comprobar que `PKG_RGSTRO_SNSTROS` y `PKG_RGSTRO_SNSTROS_API` siguen `VALID`.
4. Repetir la campaña: `python -X utf8 tools/campana_cambiar_seguro.py correr --casos CS-10 --confirmar-commit` y después CS-11.

## Evidencia nueva (2026-12-16, siniestros propios con riesgo vigente)

Los siniestros propios 2026101517 a 2026101519 (campaña `altas_vigentes`, COMMIT del 2026-12-16) confirman los dos defectos:

| Siniestro | Solicitud | Direcciones | Estudio propio (`SES_NMRO` = solicitud) | Destino por arrendatario (`FUN_DESTINO_SOLICITUD`) | Qué pasa en cambiar seguro |
|---|---|---|---|---|---|
| 2026101517 | 11622156 | E y R | sí | C | D-38: `TOO_MANY_ROWS` en `DIRECCIONES`, 9999 antes de Operación (igual que CS-10) |
| 2026101518 | 12313540 | E y R | sí | V | D-38, igual |
| 2026101519 | 12402741 | solo R | **no** | V | Pasa D-38; con D-39 el paquete manda destino nulo |

Caso `CS-20` (2026-12-16 14:36, COMMIT autorizado por la persona): cuota 02 del siniestro 2026101519 de 920.000 a 840.000. Resultado 9999; `CLIENT_INFO`: `SQLCODE -1407 ORA-01407: cannot update ("ADMSISA"."RSGOS_VGNTES"...`. Flashback sobre las tablas con solicitud o siniestro: **ninguna fila cambió**, y 0 filas nuevas en `CO532_AUD_DIST`. El error ocurre dentro de `PKG_OPERACION` (camino de `PRC_VALIDA_MANUAL` o `PRC_NOVEDADES`), que intenta dejar nula una columna obligatoria de `RSGOS_VGNTES`. La única diferencia de entrada frente a lo que manda la forma es el destino del inmueble nulo (D-39), así que es la causa más probable; no se trazó la sentencia exacta porque está en una rutina que no es de la fábrica.

Conclusión: con el código actual ningún siniestro con riesgo vigente de DEV llega a escribir en cambiar seguro. La opción A (llamar `PKG_OPERACION.FUN_DESTINO_SOLICITUD` y `FUN_DIVISION_DIRECCION`) resolvería los tres siniestros propios: 2026101517 y 2026101518 tienen dirección `R` única y 2026101519 tiene destino `V` por arrendatario.

## Aplicado como DA-26 (2026-12-16) y lo que destapó

Opción A aplicada (`jidiaz`): cuerpo `VALID` a las 14:54:52, 13 de 13 pruebas OK, `verify` con el mismo hallazgo de la línea base, `PKG_RGSTRO_SNSTROS` y `PKG_RGSTRO_SNSTROS_API` siguen `VALID`.

CS-20 repetido a las 14:57 sobre 2026101519 (ahora con destino `V` y división 76001, los que da `PKG_OPERACION`): **sigue en 9999 con el mismo `ORA-01407` en `RSGOS_VGNTES`**, sin filas cambiadas ni autónomas. La hipótesis de que el destino nulo causaba el `ORA-01407` era falsa: D-39 era un defecto real (el destino se buscaba con otra llave), pero no el de este error.

Nuevo defecto abierto, **D-40**: el `ORA-01407` ocurre dentro de `PKG_OPERACION.PRC_NOVEDADES` (o de una rutina que llama), código que no es de la fábrica. Lo leído en `ALL_SOURCE`:
- `PRC_NOVEDADES` recibe `VALOR_ANT` = `V_VLOR_ENVIADO` (asegurado vigente o constituido total) y `VALOR` = avisado nuevo; ninguno es nulo en CS-20.
- `PRC_INGRESOS` actualiza `RSGOS_VGNTES` con `RVI_VLOR_ASGRDO_* = ... - VALOR_ANT + VALOR` y primas con `NVL` en la rama de aumento; las columnas obligatorias de esas sentencias no deberían quedar nulas con estas entradas.
- El mensaje completo (con el nombre de la columna) no se ve: `PRC_LOG` lo guarda en `CLIENT_INFO`, que corta a 64 caracteres.

Siguiente paso propuesto (no ejecutado): instrumentar con traza `PKG_LQDCN_SNSTROS` (solo líneas `PRC_TRZ`, sin cambiar la lógica, como se hizo con registro) para ver el `SQLERRM` completo y la rama exacta, y repetir CS-20. Requiere recompilar el paquete en DEV.
