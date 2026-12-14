---
titulo: Liquidación de siniestros
estado: Borrador
autor: agente (factory-guia-pruebas-pdf)
revisado_por:
fecha_revision:
---

## 1. Qué hace el paquete y qué se prueba

`PKG_LQDCN_SNSTROS` calcula y graba la liquidación de un concepto de un siniestro de arrendamiento (canon `01` o cuota de administración `02`). También borra la liquidación de un concepto, asegura el aumento de cuota que acompaña a cada aumento de canon y aplica el cambio de seguro cuando cambia el valor avisado. Reemplaza la lógica de liquidación de la forma `IRGSTROSNSTROS`.

En la operación normal **no lo llama nadie directamente**: lo invoca el paquete de registro (`PKG_RGSTRO_SNSTROS`) durante el alta, la modificación o el borrado de un concepto, siempre con `P_CONFIRMAR => FALSE`. El que confirma o revierte la transacción es registro. Por eso, al probarlo solo, tú haces el papel de registro: llamas con `FALSE` y terminas con `ROLLBACK`.

| Operación | Para qué sirve | Nivel de riesgo al probar |
|---|---|---|
| `PRC_GENERAR_LIQUIDACION` | Genera la liquidación de un concepto 01 o 02 con sus períodos | Ensayo con ROLLBACK |
| `PRC_CAMBIAR_LIQUIDACION` | Rehace la liquidación cuando cambia el valor avisado | Ensayo con ROLLBACK |
| `PRC_BORRAR_LIQUIDACION_CONCEPTO` | Borra aumentos, liquidaciones y el concepto base de recuperación de un concepto | Ensayo con ROLLBACK |
| `PRC_VALIDAR_CUOTA` | Asegura que cada aumento de canon tenga su aumento de cuota del mismo día | Ensayo con ROLLBACK |
| `PRC_CAMBIAR_SEGURO` | Aumenta o baja el valor asegurado al cambiar el avisado | **Llega a un COMMIT ajeno**: solo rechazos tempranos |
| `PRC_VALIDAR_EDICION_CONCEPTO` | Rechaza editar el valor de un concepto ya registrado | Solo lectura |

## 2. Antes de empezar

- Ambiente: **solo DEV** (esquema `ADMSISA`). Nunca STAGE ni producción.
- Cliente SQL con salida activa: `SET SERVEROUTPUT ON SIZE UNLIMITED`.
- Usuario de los bloques: `QA_EXITO_CTRL` en `P_USUARIO`. No uses tu usuario personal.
- Ten a mano un cliente con dos sesiones: una para el ensayo y otra para comprobar, al final, que no quedó nada confirmado.

> [!PELIGRO] Reglas que no se negocian
> Llama siempre con `P_CONFIRMAR => FALSE` (o el argumento `FALSE` en esa posición) y termina el bloque con `ROLLBACK`. Con `TRUE`, que es el valor por defecto, el paquete hace COMMIT. En `PRC_CAMBIAR_SEGURO` ejecuta solo los rechazos de la sección 8: si la operación pasa las validaciones llama a `PKG_OPERACION.PRC_NOVEDADES`, que pasa por `TASAS` y hace COMMIT por su cuenta, y tu ROLLBACK ya no lo deshace.

## 3. Cómo se arma un bloque de prueba

Todas las operaciones reciben el mismo record de entrada `T_ENTRADA` y devuelven `T_RESULTADO`. Cada operación usa solo una parte de los campos (sección de cada operación).

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := 6341511;
  V_ENT.P_NMRO_SNSTRO := 2026101484;
  V_ENT.P_RAM_CDGO    := '12';
  V_ENT.P_FCHA_MRA    := DATE '2026-10-01';
  V_ENT.P_CDGO_AMPRO  := '01';
  V_ENT.P_CNCPTO_VLOR := '01';
  -- ... campos propios de la operación ...
  ADMSISA.PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(V_ENT, FALSE, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO
                       || ' categoria=' || V_RES.CATEGORIA || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  ROLLBACK;
END;
/
```

`PRC_VALIDAR_EDICION_CONCEPTO` no tiene `P_CONFIRMAR`: se llama `PRC_VALIDAR_EDICION_CONCEPTO(V_ENT, V_RES)`.

| Campo de `T_RESULTADO` | Cómo leerlo |
|---|---|
| `CODIGO` | 0 es éxito sin avisos. 1001 a 1022 son rechazos de negocio, 1101 a 1103 avisos que no detienen la operación, 2000 a 2003 fallas de una dependencia, 3001 a 3003 y 9999 errores internos |
| `ESTADO` | `OK` o `ERROR`. Un aviso (1101 a 1103) sale con `OK` |
| `CATEGORIA` | La que decide qué hacer (sección 10) |
| `MENSAJE` | Mensaje para el usuario. Si hay varios avisos vienen separados |
| `REGLA` | Regla de negocio que produjo el resultado (`RN-xxx`). Compárala con la esperada |

Este paquete **no tiene traza `[TRZ]`**: el bloque solo informa el resultado final. Si necesitas saber qué escribió antes del ROLLBACK, agrega antes del `ROLLBACK` un `SELECT COUNT(*)` de las tablas de la sección 12, en la misma sesión.

## 4. Generar liquidación (`PRC_GENERAR_LIQUIDACION`)

### Para qué sirve

Calcula la liquidación de un concepto 01 o 02 con uno o dos períodos (desde, hasta, valor y días) y la inserta. En la forma corresponde a `PR_ENVIA_LIQUIDACION`. Con otro concepto, por ejemplo el 03, termina en 0 sin hacer nada.

### Datos que debes informar

| Campo | Obligatorio | Qué poner | Si no se envía |
|---|---|---|---|
| `P_USUARIO` | Sí | `QA_EXITO_CTRL` | 1001 |
| `P_NMRO_SLCTUD`, `P_NMRO_SNSTRO`, `P_RAM_CDGO` | Sí | Solicitud, siniestro y ramo de un aviso existente (`AVSOS_SNSTROS`) | 1001; si no existe el aviso, 1002 |
| `P_FCHA_MRA` | Sí | Fecha de mora del siniestro | 1001 |
| `P_CDGO_AMPRO` | Sí | Amparo del concepto (normalmente `01`) | 1001 |
| `P_CNCPTO_VLOR` | Sí | `01` o `02` | 1001; otro concepto también es 1001 |
| `P_VLOR_AVSDO` | Sí | Valor avisado **mensual**, 0 o mayor | 1001 |
| `P_FCHA_DSDE1`, `P_FCHA_HSTA1`, `P_VLOR1`, `P_DIAS1` | Al menos un período completo | Período 1: desde, hasta, valor y días | 1001 si no hay ningún período completo o uno está a medias |
| `P_FCHA_DSDE2` … `P_DIAS2` | No | Período 2, mismas reglas | No hay período 2 |
| `P_RETIRO` | No | `S` si la solicitud está retirada | `N` |
| `P_CAMBIO_FECHA` | No | `N` si no hubo cambio de fecha de mora | `N` |
| `P_VLDO` | No | `N` para reubicar las fechas al unificar períodos | `N` |

### Orden de las validaciones

El primer rechazo es el que se devuelve. Para probar una validación tardía, el dato tiene que pasar todas las anteriores.

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Entrada: obligatorios, concepto 01 o 02, períodos completos y coherentes | 1001 |
| 2 | Existe el aviso de la solicitud, el siniestro y el ramo | 1002 |
| 3 | Fecha de pago de la póliza (`PKG_SINIESTROS.FUN_FCHA_PAGO`) | 1021 si no hay; 2002 si la función falla |
| 4 | Fecha de retiro para el período 2 de una solicitud retirada con mora distinta de día 01 (RN-NEW-20) | 1014 |
| 5 | Unificación de períodos de igual valor y cálculo del valor a liquidar | — |
| 6 | Días con mes de 30 (`FU_RESTA_MES30`) cuando el concepto tiene 2 períodos registrados o la solicitud está retirada (RN-220) | 1018 |
| 7 | Valor a liquidar mayor que 0 (RN-222) | 1015 |
| 8 | No más de 60 días en un período (RN-223) | 1016 |
| 9 | Inserción de la liquidación (`INSERTA_CONCEPTO_LIQUIDACION`, RN-225) | 1017 |

### Escenarios a probar

| Escenario | Cómo preparar el dato | Entrada clave | Esperado | Qué verificar |
|---|---|---|---|---|
| Valor a liquidar en 0 | Concepto 01 de un siniestro con póliza de tarifa mensual y fecha de pago vigente | `P_VLOR_AVSDO = 0`, período 1 con valor 100.000 y 30 días | 1015, `RN-222` | No se insertó nada |
| Más de 60 días | Mismo siniestro, sin fecha de desocupación | Período 1 del 2026-10-01 al 2026-12-30, 90 días | 1016, `RN-223` | Los días los recalcula el paquete con mes de 30 |
| Días imposibles con 2 períodos registrados | Concepto 01 registrado con 2 períodos (`VSN_PRDOS = 2`), mora día 01 | Dos períodos de igual valor que, al unificarse, dejan el desde después del hasta | 1018, `RN-220-A` | El mensaje es "La Fecha Mayor es Menor" |
| Días imposibles en solicitud retirada | Mora día 01 | Lo anterior con `P_RETIRO = 'S'` y `P_CAMBIO_FECHA = 'N'` | 1018 (la regla informada es `RN-220-A`, ver sección 13) | Igual que el anterior |
| Póliza sin fecha de pago vigente | Póliza cuya forma de giro solo tiene fechas de pago cerradas | Cualquier entrada válida | 1021, `RN-NEW-12` | Corta antes de calcular |
| Concepto distinto de 01 y 02 | Cualquier siniestro | `P_CNCPTO_VLOR = '03'` | 1001 | El mensaje pide 01 o 02 |

Ejemplo real (valor a liquidar en 0):

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := 6341511;
  V_ENT.P_NMRO_SNSTRO := 2026101484;
  V_ENT.P_RAM_CDGO    := '12';
  V_ENT.P_FCHA_MRA    := DATE '2026-10-01';
  V_ENT.P_CDGO_AMPRO  := '01';
  V_ENT.P_CNCPTO_VLOR := '01';
  V_ENT.P_VLOR_AVSDO  := 0;
  V_ENT.P_FCHA_DSDE1  := DATE '2026-10-01';
  V_ENT.P_FCHA_HSTA1  := DATE '2026-10-30';
  V_ENT.P_VLOR1       := 100000;
  V_ENT.P_DIAS1       := 30;
  ADMSISA.PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(V_ENT, FALSE, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || V_RES.MENSAJE);
  -- ESPERADO: codigo=1015 regla=RN-222
  ROLLBACK;
END;
/
```

### Qué no se prueba con ROLLBACK

- El éxito (código 0) escribe en las tablas de liquidación. Se prueba en un ensayo controlado: se ejecuta, se cuentan las filas en la misma sesión y se hace ROLLBACK. El COMMIT real lo autoriza la persona aprobadora.
- 1014 (fecha de retiro) solo sale si la función `FECHA_RETIRO_SEG` falla en la base: con datos normales devuelve una fecha o nulo.
- 1017 solo sale si la rutina que inserta la liquidación falla.

## 5. Cambiar liquidación (`PRC_CAMBIAR_LIQUIDACION`)

### Para qué sirve

Cuando el valor avisado de un concepto 01 o 02 cambia, rehace su liquidación. Si el aviso es con aumento (`SNA_DSCRPCION_ESTDO = 'A'`) usa la rama de la forma `PR_CAMBIA_LIQUIDACION` (borra y reinserta); en otro caso genera igual que la sección 4. Si el concepto no es 01 o 02, o el avisado no cambió, termina en 0 sin hacer nada.

### Datos que debes informar

Los de la sección 4 más:

| Campo | Obligatorio | Qué poner | Si no se envía |
|---|---|---|---|
| `P_VLOR_AVSDO_PREVIO` | Sí | Valor avisado **total** guardado antes del cambio (`VSN_VLOR_AVSDO` del concepto) | 1001 |
| Períodos | Solo en la rama sin aviso A | Como en generar | En la rama A el paquete los recalcula |

### Orden de las validaciones

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Entrada | 1001 |
| 2 | Existe el aviso | 1002 |
| 3 | Concepto 01 o 02 y avisado distinto del previo | — (si no, termina en 0) |
| 4 | Fecha de pago de la póliza | 1021 / 2002 |
| 5 | Rama A: fecha desde del primer mes desde el riesgo vigente; si no hay riesgo vigente, aviso | 1102 (aviso, no detiene) |
| 6 | Rama A: días y valor a liquidar (sin rechazo por 0 ni por 60 días) | 1018 |
| 7 | Rama A: la fecha desde no puede ser menor que la mora (RN-228-A) | 1011 |
| 8 | Rama sin A: las validaciones de generar (sección 4) | 1015, 1016, 1018 |
| 9 | Borrado e inserción de la liquidación | 1019, 1022, 1017 |

### Escenarios a probar

| Escenario | Cómo preparar el dato | Entrada clave | Esperado | Qué verificar |
|---|---|---|---|---|
| Rama sin aviso A con valor en 0 | Siniestro cuyo aviso no es 'A' | Como el ejemplo de la sección 4 | 1015 | Igual que generar |
| Rama A, avisado sin cambio total (defecto D-37) | Aviso 'A', concepto 01 con 2 períodos | Avisado mensual igual a la mitad del total previo | 1011, `RN-213` hoy | Ver sección 13: con la corrección termina en 0 sin hacer nada |
| Avisado igual al previo | Cualquier concepto 01 | `P_VLOR_AVSDO = P_VLOR_AVSDO_PREVIO` | 0 | No llama a la liquidación |

### Qué no se prueba con ROLLBACK

- El éxito de la rama A borra y reinserta liquidaciones: ensayo controlado.
- 1102 no detiene la operación: llega hasta el borrado y la inserción, así que se ve en un ensayo controlado.
- 1019, 1022 y 1017 solo salen si la base falla al borrar o insertar.

## 6. Borrar liquidación de un concepto (`PRC_BORRAR_LIQUIDACION_CONCEPTO`)

### Para qué sirve

Registro la llama después de borrar un concepto: elimina los aumentos del concepto, sus liquidaciones pendientes, el detalle y la cabecera, y el concepto base de recuperación. No lee la fila del concepto (ya no existe).

### Datos que debes informar

Solicitud, siniestro, ramo, mora, amparo y concepto, con las mismas reglas de la sección 4. No usa avisado ni períodos.

### Orden de las validaciones

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Entrada | 1001 |
| 2 | Existe el aviso | 1002 |
| 3 | Fecha de pago de la póliza | 1021 / 2002 |
| 4 | Borrados en orden: aumentos, valores de liquidación, detalle y cabecera, concepto base | 1020, 1019, 1022, 3002 |

### Escenarios a probar

| Escenario | Cómo preparar el dato | Esperado | Qué verificar |
|---|---|---|---|
| Póliza sin fecha de pago vigente | Siniestro de una póliza cuya forma de giro tiene todas las fechas de pago cerradas | 1021, `RN-NEW-12` | No borró nada: corta antes del primer borrado |
| Aviso inexistente | Siniestro que no existe para la solicitud | 1002 | — |

### Qué no se prueba con ROLLBACK

El borrado exitoso (código 0) borra filas: ensayo controlado. 1019, 1020, 1022 y 3002 solo salen si falla la base.

## 7. Validar cuota (`PRC_VALIDAR_CUOTA`)

### Para qué sirve

Antes de grabar la deuda, por cada aumento de canon (concepto 01) de la solicitud, siniestro y mora, busca el aumento de cuota (02) del mismo día. Si falta, lo inserta en 0. No usa amparo ni concepto.

### Datos que debes informar

Usuario, solicitud, siniestro, ramo y fecha de mora.

### Orden de las validaciones

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Entrada | 1001 |
| 2 | Existe el aviso | 1002 |
| 3 | Por cada aumento 01: hay a lo sumo un aumento 02 del mismo día (RN-211) | 1012 |

### Escenarios a probar

| Escenario | Cómo preparar el dato | Esperado | Qué verificar |
|---|---|---|---|
| Dos aumentos de cuota el mismo día | Siniestro con un aumento 01 y dos aumentos 02 en la misma fecha, y sin aumentos 01 huérfanos | 1012, `RN-211` | No insertó nada antes del rechazo |
| Todos los aumentos con su cuota | Siniestro donde cada 01 tiene exactamente un 02 | 0 | Escribe solo si falta una cuota; en este dato no escribe |

### Qué no se prueba con ROLLBACK

Un 01 sin su 02 hace que el paquete inserte la cuota en 0: es un éxito que escribe y se prueba en ensayo controlado.

## 8. Cambiar seguro (`PRC_CAMBIAR_SEGURO`)

### Para qué sirve

Cuando cambia el avisado de un concepto, decide si hay que subir o bajar el valor asegurado, valida el aumento con Operación (`PKG_OPERACION.PRC_VALIDA_MANUAL`), registra la novedad (`PRC_NOVEDADES`), corrige liquidaciones y actualiza los acumulados. Si `P_GENERA = 'S'` (carga automática) o el avisado no cambió, termina en 0 sin hacer nada.

> [!PELIGRO] Solo rechazos tempranos
> `PRC_NOVEDADES` pasa por `TASAS`, que hace COMMIT. Ejecuta únicamente los tres escenarios de la tabla de abajo, que cortan antes de llamar a Operación. Cualquier otro caso de esta operación se prueba en una campaña con COMMIT autorizada.

### Datos que debes informar

Los de la sección 4 sin períodos, más `P_VLOR_AVSDO_PREVIO` (obligatorio) y `P_ADICIONALES` (`S` o `N`, obligatorio).

### Orden de las validaciones

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | `P_GENERA = 'N'` y avisado distinto del previo | — (si no, 0) |
| 2 | Entrada y aviso | 1001 / 1002 |
| 3 | Una recuperación (tipo R) no puede quedar en 0 (RN-099) | 1003 |
| 4 | Avisado menor que el asegurado con adicionales `N`: aviso de baja (RN-095) | 1103, aviso |
| 5 | Avisado mayor o igual al asegurado: aviso; si además supera el constituido y el concepto de siniestro no tiene recuperación mensual, rechazo (RN-097, RN-098) | 1101 aviso / 1006 |
| 6 | Avisado distinto de 0 para el aumento (RN-205) | 1007 |
| 7 | Desde aquí llama a Operación y a `PRC_NOVEDADES` | **No ejecutar** |

### Escenarios a probar

| Escenario | Cómo preparar el dato | Entrada clave | Esperado |
|---|---|---|---|
| Recuperación en 0 | Concepto de recuperación (tipo R, por ejemplo `RE01`) ya registrado | `P_VLOR_AVSDO = 0`, previo = su avisado guardado | 1003, `RN-099` |
| Sin concepto de recuperación mensual | Concepto de siniestro sin recuperación mensual (por ejemplo `C02`), con asegurado vigente | Avisado mayor que el asegurado y que el constituido | 1006, `RN-098` |
| Avisado en 0 para el aumento | Concepto 01 de siniestro (tipo S) con avisado guardado | `P_VLOR_AVSDO = 0`, previo = avisado guardado | 1007, `RN-205` |

### Qué no se prueba con ROLLBACK

Todo lo que sigue al paso 6: avisos 1101 y 1103 (no detienen la operación), rechazos de Operación (1008, 3001), fallas de `PRC_NOVEDADES` (1009), corrección de liquidaciones (1010, 1011, 1013) y dependencias (2001, 2003).

## 9. Validar edición de un concepto (`PRC_VALIDAR_EDICION_CONCEPTO`)

### Para qué sirve

Es de solo lectura. Registro la llama antes de aceptar un cambio directo del valor avisado de un concepto ya registrado: si el concepto existe y el avisado nuevo (mensual por los períodos guardados) es distinto del guardado, lo rechaza.

### Datos que debes informar

Usuario, solicitud, siniestro, ramo, mora, amparo, concepto y avisado mensual nuevo.

### Escenarios a probar

| Escenario | Cómo preparar el dato | Esperado |
|---|---|---|
| Concepto no registrado | Concepto sin fila en `VLRES_SNSTROS` para ese siniestro (por ejemplo `03`) | 0 |
| Concepto de siniestro registrado con otro valor | Concepto 01 o 02 (tipo S) registrado, avisado distinto | 1004, `RN-094` |
| Concepto de otro tipo registrado con otro valor | Recuperación (tipo R) registrada, avisado distinto | 1005, `RN-NEW-06` |
| Mismo valor | Avisado mensual × períodos igual al guardado | 0 |

## 10. Cómo interpretar los códigos de resultado

| Categoría | Códigos | Qué significa para QA | Qué hacer |
|---|---|---|---|
| OK | 0 | Terminó bien. En una operación que escribe, **ya escribió** (dentro de tu transacción) | Revisa las tablas y haz ROLLBACK |
| NOTIFICACION | 1101, 1102, 1103 | Aviso: la operación siguió hasta el final | Trátalo como un éxito con mensaje. No sirve como caso de rechazo |
| VALIDACION | 1001, 1003, 1006 a 1020, 1022 | La regla del campo `REGLA` rechazó el dato | Compara código y regla con lo esperado |
| NO_ENCONTRADO | 1002, 1021 | Falta el aviso o la fecha de pago | Revisa el dato con SELECT |
| CONFLICTO | 1004, 1005 | El concepto ya está registrado con otro valor | Esperado en la sección 9 |
| DEPENDENCIA | 2000 a 2003 | Falló una rutina externa o la conexión | Repite; si persiste, repórtalo al equipo |
| INTERNO | 3001 a 3003, 9999 | Error no esperado o de un trigger | Repórtalo con la salida completa |

## 11. Cómo conseguir datos de prueba

| Para probar | Busca | Consulta tipo |
|---|---|---|
| Liquidación de canon | Siniestro del ramo 12 con concepto 01, póliza con tarifa mensual (`TRFA_AMPROS_PRDCTO.TAP_TPO_TSA = 'M'`) y forma de giro con fecha de pago vigente | Ver abajo |
| Dos períodos registrados | Concepto 01 con `VSN_PRDOS = 2` | Igual, filtrando `VSN_PRDOS` |
| Aviso con aumento | `AVSOS_SNSTROS.SNA_DSCRPCION_ESTDO = 'A'` | Igual, filtrando el estado |
| Sin fecha de pago | Póliza cuya forma de giro (`PLZAS.POL_FRMA_GIRO`) no tiene fechas en estado `V` en `FCHAS_PGO` | Unir `FORMAS_GIRO` y `FCHAS_PGO` |
| Cuota duplicada | Dos filas 02 el mismo día en `AMNTOS_SNSTROS` para un aumento 01 | Agrupar por siniestro, mora y día |

```sql
SELECT S.SNA_NMRO_ITEM SOLICITUD, S.SNA_NMRO_SNSTRO SINIESTRO, S.SNA_FCHA_SNSTRO MORA,
       S.SNA_DSCRPCION_ESTDO ESTADO_AVISO, V.VSN_PRDOS PERIODOS, V.VSN_VLOR_AVSDO AVISADO_TOTAL
  FROM ADMSISA.AVSOS_SNSTROS S
  JOIN ADMSISA.VLRES_SNSTROS V
    ON V.VSN_NMRO_SNSTRO = S.SNA_NMRO_SNSTRO AND V.VSN_RAM_CDGO = S.SNA_RAM_CDGO
 WHERE S.SNA_RAM_CDGO = '12'
   AND V.VSN_CNCPTO_VLOR = '01'
   AND ROWNUM <= 20;
```

Los datos envejecen: un siniestro anulado, un concepto borrado o una mora que cambia dejan de servir. Antes de ejecutar, confirma con SELECT que el dato sigue cumpliendo la condición.

## 12. Qué revisar en la base después de un ensayo

Antes del `ROLLBACK`, en la misma sesión, puedes contar filas de las tablas que escribe el paquete para el siniestro:

| Tabla | Qué guarda |
|---|---|
| `LQDCNES_DTLLE` | Detalle de la liquidación por período |
| `LQDCNES` | Cabecera de liquidación |
| `VLRES_LQDCION` | Valores de liquidación pendientes |
| `AMNTOS_SNSTROS` | Aumentos de canon y cuota |
| `VLRES_SNSTROS` | Avisado y constituido del concepto (cambiar seguro) |

Después del `ROLLBACK`, desde otra sesión, confirma que no quedó nada con el usuario de prueba, por ejemplo `SELECT COUNT(*) FROM ADMSISA.AMNTOS_SNSTROS WHERE AMN_USRIO = 'QA_EXITO_CTRL'`. Si el conteo cambió, algo confirmó por su cuenta: detente y avisa al equipo y al DBA.

## 13. Diferencias con la forma y defectos conocidos

| Tema | Comportamiento del paquete | Por qué |
|---|---|---|
| Transacción | El paquete no confirma: con `P_CONFIRMAR FALSE` decide registro | Una sola transacción para el alta completa |
| Cambio de seguro | Devuelve éxito o error; si Operación rechaza el aumento no iguala los valores | En la forma se igualaban siempre |
| Validar edición | Es una operación aparte, de solo lectura | Registro la llama antes de aceptar el cambio |

> [!AVISO] Defecto D-37 (pendiente de decisión)
> En cambiar liquidación y cambiar seguro el paquete compara el avisado **mensual** con el total previo; la forma compara totales. Con un concepto de 2 períodos rehace la liquidación aunque el total no cambie, o ignora un cambio real. Hoy el caso de la sección 5 devuelve 1011; con la corrección devolverá 0 sin hacer nada. No lo reportes como falla nueva.

> [!NOTA] Regla informada en RN-220-B
> En una solicitud retirada el código 1018 es correcto, pero el campo `REGLA` dice `RN-220-A`. Es solo de trazabilidad.

## 14. Cómo reportar un resultado

Anota en el reporte:

1. Operación y escenario probado (por ejemplo, "Generar liquidación · más de 60 días").
2. El bloque completo que ejecutaste, con los datos usados.
3. La línea `RESULTADO` completa y, si la agregaste, los conteos por tabla.
4. El resultado esperado según esta guía y si coincidió.
5. Fecha y hora de la ejecución, y confirmación de que terminó con `ROLLBACK`.
