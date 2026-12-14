---
titulo: Registro de siniestros
estado: Borrador
autor: agente (factory-guia-pruebas-pdf)
revisado_por:
fecha_revision:
---

## 1. Qué hace el paquete y qué se prueba

`PKG_RGSTRO_SNSTROS` reemplaza en la base Oracle la lógica de la forma de registro de siniestros de arrendamientos (`IRGSTROSNSTROS`). Con él se consulta una solicitud de arrendamiento, se registra el aviso de un siniestro (con su deuda, sus conceptos y sus arrendatarios), se anula un siniestro y se borra un concepto de un siniestro registrado.

Ninguna operación lanza excepciones al que llama. Todas devuelven un resultado (`T_RESULTADO`) con un código, una categoría, un mensaje y, cuando aplica, la regla de negocio que originó el rechazo. Las operaciones que escriben validan todo antes de escribir y hacen un único COMMIT al final, o ROLLBACK si algo falla, cuando se les pide confirmar (`P_CONFIRMAR` en `TRUE`). En esta guía siempre se llama con `P_CONFIRMAR` en `FALSE` y el bloque termina en `ROLLBACK`.

El registro invoca al paquete de liquidación `PKG_LQDCN_SNSTROS` para generar, cambiar y borrar las liquidaciones de los conceptos, y lo hace siempre con `P_CONFIRMAR` en `FALSE`: la transacción la cierra el registro. Por eso las pruebas del registro ejercitan también, de forma indirecta, el paquete de liquidación.

| Operación | Qué hace | Nivel de riesgo para QA |
|---|---|---|
| `PRC_CONSULTAR_SOLICITUD` | Valida la solicitud y su póliza, calcula fechas y periodos, y devuelve riesgos, conceptos sugeridos, avisos y arrendatarios | Solo lectura. Se puede ejecutar con libertad en DEV |
| `PRC_REGISTRAR_SINIESTRO` | Alta del aviso, modificación del aviso o alta de un amparo adicional | Escribe. En esta guía solo se ejecutan rechazos con una barrera que corta antes de escribir. El caso de éxito es un ensayo con ROLLBACK que requiere autorización de la persona responsable |
| `PRC_ANULAR_SINIESTRO` | Anula el aviso (estado 06, pago 02) y la deuda, y propaga la anulación a la cobranza y las liquidaciones | Escribe. Se ensaya con ROLLBACK. Un siniestro de prueba no se borra: se anula |
| `PRC_BORRAR_CONCEPTO` | Borra un concepto de un siniestro registrado y deja que liquidación limpie aumentos y liquidaciones | Escribe. Se ensaya con ROLLBACK |

Lo que se prueba es que cada regla de negocio rechaza con el código y la categoría esperados cuando el dato la incumple, que los casos válidos devuelven 0 con las advertencias correctas, y que ningún ensayo deja datos escritos en las tablas del negocio.

## 2. Antes de empezar

- **Ambiente:** solo DEV (`10.1.2.76`), esquema `ADMSISA`. Se necesita la VPN. Si aparece `ORA-12170` en medio de una sesión, la VPN cayó: reconecta y repite la consulta. Los ensayos anteriores ya se deshicieron porque la sesión se cierra.
- **Cliente SQL:** cualquier cliente que ejecute bloques PL/SQL (SQL Developer, SQL*Plus). Antes de ejecutar un bloque escribe `SET SERVEROUTPUT ON SIZE UNLIMITED` y `SET DEFINE OFF`.
- **Usuario de prueba:** los bloques de esta guía usan `QA_EXITO_CTRL` en `P_USUARIO`. Es un texto de auditoría que el paquete guarda en las filas que escribe y no existe en la tabla de usuarios de la aplicación.
- **Permiso de desocupación:** un usuario sin permiso sobre la pantalla de desocupación (`IDSCPCION`) recibe el aviso 5018 y la bandera `PUEDE_DESOCUPAR` en `N`. Es normal en los bloques de esta guía.

> [!PELIGRO] Salvaguardas obligatorias
> Llama siempre a las operaciones que escriben con `P_CONFIRMAR => FALSE` (o el argumento `FALSE` en la posición del medio) y termina cada bloque con `ROLLBACK;`. No cambies esos valores a `TRUE`. No ejecutes el archivo `PRUEBAS_SQL_COMMIT.sql` con `V_AUTORIZO := TRUE`: confirmar un cambio en DEV lo autoriza solo la persona responsable. No ejecutes `INSERT`, `UPDATE`, `DELETE`, `MERGE` ni DDL por tu cuenta sobre las tablas del negocio.

> [!AVISO] Un ensayo de alta deja huellas que ROLLBACK no deshace
> La integración CO532 escribe su bitácora en la tabla `CO532_AUD_DIST` con una transacción autónoma. Cada ensayo que llega a modificar el aviso deja una fila allí, aunque termines en ROLLBACK. Esas filas no se pueden borrar desde las pruebas. Anota cada ensayo de éxito (solicitud, hora) y avisa al DBA para que las limpie antes de la próxima alta real. Un ensayo de alta que rechaza antes de escribir no deja esas filas.

> [!AVISO] No anular el siniestro 2026101509
> El siniestro 2026101509 (solicitud 11242565) es el dato de varios casos de consulta que comprueban que la consulta propone la mora de una deuda vigente. Si se anula, su deuda deja de estar vigente y esos casos hay que rehacerlos. No lo uses en ningún bloque de anulación, ni siquiera como ensayo.

Qué no ejecutar nunca:

- Ningún bloque con `P_CONFIRMAR => TRUE`.
- Una alta (`P_NMRO_SNSTRO` nulo) cuya mora y solicitud puedan pasar todas las validaciones, sin autorización de la persona responsable. Un alta que llega a 0 escribe de verdad dentro de la transacción y llama rutinas externas.
- Un rechazo de registro sin la barrera de la sección 5 (el concepto `ZZ`), salvo los rechazos de entrada (1001), que cortan antes de leer cualquier dato.

## 3. Cómo se arma un bloque de prueba

Todos los bloques tienen la misma forma: se declara la entrada (`T_ENTRADA`), se llenan los campos, se llama a la operación, se imprime el resultado y se termina en `ROLLBACK`. La entrada es un registro con campos nulos por defecto; solo asigna los que la prueba necesita.

Bloque modelo (consulta, solo lectura, con la solicitud 6341511 de la sucursal 2501):

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_CON ADMSISA.PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
  V_I   PLS_INTEGER;
BEGIN
  V_ENT.P_USUARIO       := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD   := 6341511;
  V_ENT.P_CDGO_SUCURSAL := 2501;
  V_ENT.P_CDGO_COMPANIA := 40;
  V_ENT.P_FCHA_AVISO    := TRUNC(SYSDATE);
  V_ENT.P_FCHA_MRA      := TRUNC(SYSDATE) - 10;
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(V_ENT, V_CON, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO
                       || ' categoria=' || V_RES.CATEGORIA || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  DBMS_OUTPUT.PUT_LINE('poliza=' || V_CON.NMRO_PLZA || ' tipo=' || V_CON.TIPO_POLIZA
                       || ' mora=' || V_CON.FCHA_MRA || ' periodos=' || V_CON.PERIODOS
                       || ' requiere_direccion=' || V_CON.REQUIERE_DIRECCION);
  V_I := V_CON.ADVERTENCIAS.FIRST;
  WHILE V_I IS NOT NULL LOOP
    DBMS_OUTPUT.PUT_LINE('advertencia ' || V_CON.ADVERTENCIAS(V_I).CODIGO || ' '
                         || V_CON.ADVERTENCIAS(V_I).MENSAJE);
    V_I := V_CON.ADVERTENCIAS.NEXT(V_I);
  END LOOP;
  ROLLBACK;
END;
/
```

Campos de `T_RESULTADO`, que devuelven las cuatro operaciones:

| Campo | Cómo leerlo |
|---|---|
| `CODIGO` | 0 es éxito. 1001 a 1399 son rechazos de negocio. 2001 a 2003 son fallas de una dependencia. 3001 a 3005 y 9999 son errores internos. 5001 a 5020 son notificaciones |
| `ESTADO` | `OK` si el código es 0, `NOTIFICACION` si el código es de la familia 5xxx y `ERROR` en los demás casos |
| `CATEGORIA` | `OK`, `VALIDACION`, `NO_ENCONTRADO`, `CONFLICTO`, `NOTIFICACION`, `DEPENDENCIA` o `INTERNO`. Se deriva del código (sección 8) |
| `MENSAJE` | Texto para el usuario. Un mensaje que contendría texto del servidor (`ORA-`) se reemplaza por "No fue posible completar la operacion" |
| `REGLA` | Etiqueta de la regla de negocio que rechazó (por ejemplo `RN-025`). Puede venir vacía en los rechazos de entrada y en algunos de existencia |

Salidas adicionales:

- **Consulta:** `T_CONSULTA_SOLICITUD` trae el titular, la póliza, las fechas de aviso, mora, cobro y pago, los periodos, las banderas `PUEDE_DESOCUPAR` y `REQUIERE_DIRECCION`, y las listas `AVISOS`, `RIESGOS`, `CONCEPTOS`, `ARRENDATARIOS` y `ADVERTENCIAS`. Los conceptos sugeridos traen `ORIGEN = 'S'`.
- **Registro:** `T_SALIDA_REGISTRO` trae el número y el ramo del siniestro, la mora y las advertencias. **Solo se llena cuando el resultado es 0**: un rechazo no devuelve advertencias. Para ver los avisos de un caso que rechaza hay que leer la traza (sección 7).
- **Anular y borrar concepto:** solo devuelven `T_RESULTADO`. El éxito de anular responde "El siniestro ha sido anulado" y el de borrar, "Concepto borrado".

Campos de `T_ENTRADA` que usa cada operación (el detalle de cada una está en las secciones 4 a 7):

| Campo | Consulta | Registro | Anular | Borrar concepto |
|---|---|---|---|---|
| `P_USUARIO` | Obligatorio | Obligatorio | Obligatorio | Obligatorio |
| `P_NMRO_SLCTUD` | Obligatorio | Obligatorio | Obligatorio | Obligatorio |
| `P_CDGO_SUCURSAL` | Obligatorio | Obligatorio | No se usa | No se usa |
| `P_CDGO_COMPANIA` | Obligatorio | Obligatorio | No se usa | No se usa |
| `P_FCHA_AVISO` | Opcional | Obligatoria en alta y amparo adicional | No se usa | No se usa |
| `P_FCHA_MRA` | Opcional | Obligatoria | Obligatoria | Obligatoria |
| `P_NMRO_SNSTRO` | Opcional | Nulo en el alta. Obligatorio en modificación y amparo adicional | Obligatorio | Obligatorio |
| `P_RAM_CDGO` | Opcional | Obligatorio con siniestro informado | Obligatorio | Obligatorio |
| `P_CDGO_AMPRO` | Opcional (amparo a consultar) | Nulo o 01 basico, 04 o 05 adicional | No se usa | Obligatorio |
| `P_CNCPTO_VLOR` | No se usa | No se usa | No se usa | Obligatorio |
| `P_CONCEPTOS` | No se usa | Lista de conceptos del amparo | No se usa | No se usa |

## 4. PRC_CONSULTAR_SOLICITUD

### Para qué sirve

Es la pantalla de entrada del registro: dado el número de una solicitud, valida que se pueda registrar un siniestro, calcula la fecha de mora propuesta, el rango de cobro, la fecha de pago y los periodos, y devuelve lo que la pantalla necesita para el alta: riesgo vigente o de recibos, conceptos sugeridos, avisos existentes de esa mora, arrendatarios, bandera de dirección requerida y bandera de desocupación. No escribe. Aun así llama por enlace de base de datos a rutinas del módulo de terceros y de pólizas que pueden escribir dentro de la sesión, por lo que el bloque debe terminar en `ROLLBACK`.

### Datos que debes informar

| Campo | Obligatorio | Qué poner | Si no se envía |
|---|---|---|---|
| `P_USUARIO` | Sí | Un texto, por ejemplo `QA_EXITO_CTRL` | 1001 |
| `P_NMRO_SLCTUD` | Sí | Entero mayor que cero | 1001 (también si es cero, negativo o tiene decimales) |
| `P_CDGO_SUCURSAL` | Sí | Sucursal del consumidor. Debe ser la de la póliza de la solicitud | 1001. Con otra sucursal rechaza 1004 |
| `P_CDGO_COMPANIA` | Sí | 40 en todos los datos de prueba | 1001 |
| `P_FCHA_AVISO` | No | Fecha de aviso. No puede ser posterior a hoy | La consulta usa la fecha del día. Sin fecha de aviso en solicitudes retiradas puede rechazar 1035 |
| `P_FCHA_MRA` | No | Fecha de mora a validar | La consulta propone una (ver más abajo) |
| `P_CDGO_AMPRO` | No | Amparo a consultar, por ejemplo `10` | Amparo básico |

Sin `P_FCHA_MRA` la consulta propone la mora: si la solicitud tiene una deuda vigente, usa la mora de la deuda vigente más reciente; si no, el inicio del rango de cobro. Con una mora informada, valida esa mora.

### Orden de las validaciones

El primer rechazo gana: la operación se detiene en la primera regla que falla y no evalúa las siguientes. Para probar una regla hay que escoger un dato que haya pasado todas las anteriores. La consulta sigue este orden.

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Datos obligatorios y número de solicitud entero positivo | 1001 |
| 2 | Arrendatario principal de la solicitud (RN-073, RN-014) | 1003 solicitud no estudiada, o 1002 solicitud inválida |
| 3 | Póliza de la solicitud existe y el arrendatario existe (RN-NEW-17) | 1007, o 3003 si falla la consulta de la póliza |
| 4 | Datos de la póliza y sucursal (RN-015, RN-NEW-14, RN-NEW-16) | 1004 póliza de otra sucursal, o 3003 |
| 5 | Reconciliación de póliza con cesión (RN-NEW-27, RN-NEW-28) | 3003 |
| 6 | Solicitud válida y sin aviso con esa mora (RN-011, RN-012) | 1002, o 1102 |
| 7 | Póliza individual: sucursal, vigencia en SIMON y primas pagadas (RN-016, RN-017, RN-NEW-15, RN-NEW-82) | 1004, 1005, 1006, o 2001 si falla la consulta del pago |
| 8 | Póliza no provisoria ni anulada (RN-028-A, RN-028-B, RN-NEW-29) | 1008, 1009, o 2002 si falla la consulta |
| 9 | Marcas de desempleo (RN-018, RN-019, RN-020-A, RN-020-B) | No rechaza: avisa 5004 y 5005 |
| 10 | Cambios de arrendatarios en operación y contrato revisado (RN-074, RN-NEW-18) | No rechaza: avisa 5002 y 5003 |
| 11 | Existencia de estudio (RN-NEW-25) | No rechaza: avisa 5019 |
| 12 | Fecha de aviso no futura (RN-021) | 1010 |
| 13 | Avisos objetados de la solicitud (RN-NEW-21) | No rechaza: avisa 5006 |
| 14 | Fecha de pago de la póliza (RN-030, RN-NEW-22, RN-NEW-06) | 1015 |
| 15 | Rango de cobro (RN-NEW-23, RN-NEW-24, RN-270) | No rechaza |
| 16 | Póliza individual: el rango de cobro cabe en la vigencia (RN-029-A, RN-029-B) | 1011 |
| 17 | Solo si se informó mora: rango de la mora (RN-022, RN-023, RN-024) | 1012 mora de más de 180 días, 1013 mora posterior al aviso, 1014 mora anterior al ingreso al seguro |
| 18 | Solo si se informó mora: mora única (RN-025, RN-026) | 1102 ya existe un siniestro con esa mora, 1103 existe uno con mora más reciente |
| 19 | Solo si se informó mora: rango ya pagado (RN-027-A, RN-027-B) | 1104 |
| 20 | Periodo contable (RN-NEW-80, RN-NEW-81) | 1205 |
| 21 | Carga de riesgo y conceptos sugeridos (RN-110 a RN-132) | 1035 sin fecha de retiro, 1034 periodos no recortables, 1022 concepto no existe, 1019 y 1020 amparo, 5001 solicitud retirada, entre otros |
| 22 | Listados: deuda, avisos, tarifa, conceptos, arrendatarios, dirección de estudio y desocupación (RN-067, RN-068, RN-072, RN-NEW-08 a RN-NEW-13) | No rechaza: avisa 5009, 5011, 5017 y 5018 |

Consecuencias para la preparación del dato:

- Una regla de la fecha de mora (pasos 17 a 19) solo se puede probar con una solicitud cuya póliza pase los pasos 2 a 16. No sirve una solicitud de póliza individual en DEV: en las pólizas individuales de la muestra la consulta del pago falla antes con 2001.
- Las reglas de mora solo corren si informas `P_FCHA_MRA`. Si quieres probar 1012, 1013, 1014 o 1102, informa la mora.
- Un rechazo del paso 7 impide ver el 8, y así sucesivamente. Si el código que obtienes no es el esperado, compara con esta tabla qué regla cortó antes.

### Escenarios a probar

Los datos de esta tabla funcionaron en DEV con `P_CDGO_COMPANIA = 40`. Son datos reales que envejecen (sección 9): antes de usarlos, confirma con la consulta que sigan cumpliendo la condición. "Hoy" es la fecha del día de la prueba.

Camino feliz y avisos:

| Escenario | Cómo preparar el dato | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|---|
| Consulta completa de una póliza colectiva con riesgo vigente | Solicitud 6341511, sucursal 2501, póliza colectiva 1836, riesgo vigente con asegurado 2.553.711 | Aviso hoy, mora hoy menos 10 | 0, con aviso 5018 | `TIPO_POLIZA` es `C`, un riesgo con `ORIGEN` `V`, al menos un concepto con `ORIGEN` `S` y código 01, dos arrendatarios |
| Solicitud retirada sin estudio | Solicitud 640538, sucursal 2501 | Aviso hoy | 0, con avisos 5019, 5001 y 5018 | `FCHA_PGO` informada (RN-NEW-25, RN-115) |
| Retirada sin estudio y sin dirección de estudio | Solicitud 902594, sucursal 2501 | Aviso hoy | 0, con avisos 5019, 5001, 5011 y 5018 | Aviso 5011 de dirección de estudio no encontrada (RN-NEW-53) |
| Solicitud con aviso objetado | Solicitud 4885574, sucursal 513 | Aviso hoy | 0, con avisos 5003, 5006 y 5018 | Aviso 5006 (RN-NEW-21) |
| Solicitud estudiada que no está en el seguro | Solicitud 7899186, sucursal 2501 | Aviso hoy | 0, con avisos 5001, 5012 y 5018 | Aviso 5012 (RN-NEW-65) |
| Amparo sin tarifa | Solicitud 4848697, sucursal 5178 | Aviso hoy, `P_CDGO_AMPRO` 10 | 0, con avisos 5003, 5009 y 5018 | Aviso 5009: la tarifa no existe y se asume U (RN-NEW-08) |
| Estudiada y nunca asegurada | Solicitud 969696963, sucursal 2501 | Aviso hoy, mora hoy menos 10 | 0 | `REQUIERE_DIRECCION` marcada y sin conceptos sugeridos: la carga automática no los trae, se digitan |
| Un solo concepto cargado | Solicitud 7496371, sucursal 513 | Aviso hoy | 0 | Un concepto sugerido (RN-NEW-72) |
| Avisos de la mora | Solicitud 11821664, sucursal 2501 | Aviso hoy | 0 | Un aviso en `AVISOS`, con los significados de estado de siniestro "Nuevo" y de estado de pago "NUEVO" (RN-072, RN-075-A, RN-075-B) y suma avisada de 1.600.000 (RN-NEW-13) |
| Mora tomada de la deuda vigente | Solicitud 11242565, sucursal 2501, con el siniestro 2026101509 | Aviso hoy, sin mora | 0 | `FCHA_MRA` igual a la mora de la deuda vigente (2026-12-04) y no al inicio del cobro (RN-071, RN-270). Si el siniestro 2026101509 se anuló, el caso ya no aplica |
| Arrendatarios del riesgo vigente | Solicitud 12500871, sucursal 814 | Aviso hoy | 0 | Dos arrendatarios con `ORIGEN` `V` (RN-051-A) |
| Arrendatarios de recibos | Solicitud 7309894, sucursal 513 | Aviso hoy | 0 | Dos arrendatarios con `ORIGEN` `R` (RN-051-B, RN-052) |
| Conceptos de la solicitud | Solicitud 6971194, sucursal 6811 | Aviso hoy | 0 | Al menos dos conceptos (RN-074) |

Rechazos de la consulta:

| Escenario | Cómo preparar el dato | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|---|
| Entrada incompleta | Cualquiera | `P_USUARIO` nulo | 1001, VALIDACION | Mensaje "Debe informar usuario, solicitud, sucursal y compania" |
| Solicitud no estudiada | La solicitud 999999990 no existe ni en estudios ni en avisos | Solicitud 999999990 | 1003, regla RN-014 | Mensaje "La Solicitud no ha sido Estudiada" |
| Arrendatario inexistente | La solicitud 1 no tiene arrendatario | Solicitud 1, sucursal 2501 | 1007, NO_ENCONTRADO, regla RN-NEW-17 | Mensaje "El arrendatario no existe." |
| Solicitud inválida | Solicitud 6763880, sucursal 2501, vigente y sin arrendatario | Aviso hoy | 1002, regla RN-011 | Mensaje "La Solicitud Es Invalida" |
| Arrendatario de otra sesión | Solicitud 1670154, sucursal 6811 | Aviso hoy | 1003, regla RN-073 | |
| Póliza de otra sucursal | Solicitud 6341511 (póliza de la sucursal 2501) | Sucursal 513 | 1004, regla RN-015 | Mensaje de póliza de otra sucursal |
| Póliza no vigente en SIMON | Solicitud 6491753, sucursal 2501 | Aviso hoy | 1004, regla RN-NEW-82 | |
| Individual no vigente | Solicitud 6399867, sucursal 2501 | Aviso hoy, mora hoy menos 10 | 1005, regla RN-016 | |
| Individual con primas sin pagar | Solicitud 6240648, sucursal 2501 | Aviso hoy | 1006, regla RN-017 | |
| Póliza anulada | Solicitud 6111273, sucursal 2501 | Aviso hoy | 1009, regla RN-028-B | |
| Error consultando si es provisoria | Solicitud 6451518, sucursal 2501 | Aviso hoy | 2002, DEPENDENCIA, regla RN-NEW-29 | Es una falla de la dependencia, no de negocio |
| Error consultando el pago de la póliza | Solicitud 11938298 (individual 153651), sucursal 2501 | Aviso 2026-11-06, mora 2026-11-01 | 2001, DEPENDENCIA, regla RN-NEW-15 | En DEV esta consulta falla con ORA-20502 para las individuales de la muestra |
| Fecha de aviso futura | Solicitud 6341511 | Aviso hoy más 5 días | 1010, regla RN-021 | |
| Sin fecha de pago | Solicitud 15591, sucursal 2501 | Aviso hoy | 1015, regla RN-030 | Mensaje "No encontro fecha de pago." |
| Vigencia individual | Solicitud 10831172, sucursal 2501 (póliza individual que termina en 2026-12-06) | Aviso hoy | 1011, regla RN-029-A | El dato envejece: cuando pase el fin de vigencia puede dejar de rechazar |
| Mora de más de 180 días | Solicitud 6341511 | Aviso hoy, mora hoy menos 200 | 1012, regla RN-022 | |
| Mora posterior al aviso | Solicitud 6341511 | Aviso hoy menos 10, mora hoy menos 5 | 1013, regla RN-023 | |
| Mora anterior al ingreso | Solicitud 7908302, sucursal 513 (ingreso al seguro 2026-12-01) | Aviso hoy, mora 2026-11-15 | 1014, regla RN-024 | |
| Siniestro existente con esa mora | Solicitud 6341511 tiene el siniestro 2026101484 con mora 2026-10-01 | Aviso 2026-11-26, mora 2026-10-01 | 1102, CONFLICTO | La regla puede venir como RN-012 o RN-025 según el paso que lo detecte |
| Mora más antigua que la del último siniestro | Misma solicitud | Mora 2026-09-01 | 1103, regla RN-026 | El mensaje trae la mora más reciente (01/10/2026) |
| Rango ya pagado en otro siniestro | Solicitud 6143698, sucursal 513 | Aviso hoy, mora hoy menos 60 | 1104, regla RN-027-A, con aviso 5003 | |
| Retirada sin fecha de retiro | Solicitud 640538, sucursal 2501 | Sin fecha de aviso | 1035, regla RN-116-A | Trae los avisos 5019 y 5001 |

### Qué no se prueba con ROLLBACK

La consulta no tiene partes que escriban en las tablas del negocio, así que todo lo que se puede alcanzar con datos se prueba aquí. Quedan fuera:

- Las ramas que dependen de una rutina que en DEV está vacía: la póliza de desempleo (RN-018, RN-019) devuelve siempre que no tiene póliza vigente de desempleo.
- La desocupación con permiso (RN-067, aviso 5017): exige un usuario con permiso sobre `IDSCPCION`, y los usuarios de prueba no lo tienen. Con el usuario de prueba solo se ve el aviso 5018 (RN-068).
- Las pólizas individuales con SIMON vigente (RN-NEW-15 a RN-029-B): la consulta del pago de la póliza falla en DEV con 2001 antes de llegar a esas reglas.
- El aviso 5015 de arrendatario restringido: el paquete y la forma se comportan igual y el aviso no sale en DEV.
- Los errores que solo ocurren si la base falla (3001 a 3005 y 1111 a 1114).
- Los cálculos de periodos, recortes y valores mensuales: se prueban contra un resultado esperado calculado por negocio. No los des por aprobados por el solo hecho de que la consulta devuelva 0.

## 5. PRC_REGISTRAR_SINIESTRO

### Para qué sirve

Es la operación más larga. Según los datos que recibe, hace tres cosas distintas:

| Modo | Cuándo ocurre | Qué hace |
|---|---|---|
| Alta | `P_NMRO_SNSTRO` nulo | Registra un siniestro nuevo con su deuda, aviso, amparo, conceptos y arrendatarios. Si no informas conceptos, el amparo básico los carga automáticamente |
| Modificación | `P_NMRO_SNSTRO` informado y amparo nulo o 01 | Cambia los conceptos, la causa o los valores de un aviso registrado. La mora de un siniestro registrado no se puede cambiar |
| Amparo adicional | `P_NMRO_SNSTRO` informado y amparo 04 o 05 | Agrega el amparo adicional a un siniestro que ya tiene el amparo básico. Exige conceptos |

Los amparos 02 y 03 se tratan como adicionales no vigentes y rechazan. Los amparos 06 a 13 están vigentes en el producto pero el paquete los rechaza con 1001 (es una decisión pendiente de negocio).

Las advertencias (códigos 5xxx) solo se devuelven cuando la operación termina en 0.

### Datos que debes informar

| Campo | Obligatorio | Qué poner | Si no se envía |
|---|---|---|---|
| `P_USUARIO` | Sí | `QA_EXITO_CTRL` | 1001 |
| `P_NMRO_SLCTUD` | Sí | Solicitud | 1001 |
| `P_CDGO_SUCURSAL` | Sí | Sucursal de la póliza de la solicitud | 1001 |
| `P_CDGO_COMPANIA` | Sí | 40 | 1001 |
| `P_FCHA_MRA` | Sí | Fecha de mora del siniestro | 1001 |
| `P_FCHA_AVISO` | En el alta y en el amparo adicional | Fecha de aviso, no futura. En la modificación, si la informas, debe ser igual a la del aviso registrado | 1001 en alta y adicional. En la modificación se ignora la comparación |
| `P_NMRO_SNSTRO` | En modificación y amparo adicional | Número del siniestro registrado. Nulo en el alta | Sin número es un alta |
| `P_RAM_CDGO` | En modificación y amparo adicional | `12` | 1001 |
| `P_CDGO_AMPRO` | No | Nulo o `01` para el básico, `04` o `05` para el adicional | Amparo básico. Cualquier otro valor da 1001 |
| `P_CDGO_CAUSA` | No | Código de causa del ramo | Se usa la causa `01` |
| `P_DIRECCION_INMUEBLE` | Según la solicitud | Texto. Es obligatoria si la solicitud fue estudiada y no está en el seguro (RN-236) | Rechaza 1033 cuando la solicitud la exige |
| `P_VLOR_SLVMNTO_RCBRO` | No | Valor de salvamento o recobro. No puede ser negativo | Cero en el alta |
| `P_DIAS_DSFSE` y `P_VLOR_DSFSE` | No | Días y valor de desfase digitados. No pueden ser negativos | Sin desfase |
| `P_CONCEPTOS` | En el amparo adicional | Lista de conceptos con código, periodos, valor avisado, valor constituido y fechas | Alta con amparo básico: carga automática. Adicional: 1001 |

Reglas de forma de la lista de conceptos: cada concepto debe traer código y valores no negativos (si no, 1001). El valor avisado y el constituido que digitas son **mensuales**: el paquete los multiplica por los periodos para obtener el total del aviso. Para los campos de fecha de un concepto se usa `FCHA_DSDE` y `FCHA_HSTA`.

### Orden de las validaciones

Todo lo que sigue sucede antes de escribir. El paquete valida por completo y solo después persiste. El primer rechazo gana.

Pasos comunes a las tres modalidades:

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Campos obligatorios, valores y días no negativos, amparo permitido, siniestro y ramo coherentes con el modo, y lista de conceptos bien formada | 1001 |

Alta (`P_NMRO_SNSTRO` nulo):

| Paso | Qué valida | Código si falla |
|---|---|---|
| 2 | Cabecera: la misma validación de la consulta (pasos 2 a 11 de la sección 4) | Los de la consulta: 1002, 1003, 1004, 1005, 1006, 1007, 1008, 1009, 2001, 2002, 3003 |
| 3 | Causa del siniestro (RN-034, RN-262-A) | 1032 la causa no existe para el ramo |
| 4 | Dirección del inmueble cuando la solicitud la exige (RN-236) | 1033 |
| 5 | Coherencia de fechas: fecha de aviso y día de mora contra la vigencia (RN-146, RN-140, RN-141) | 1017, 1016 |
| 6 | Fechas: las validaciones de fechas de la consulta (pasos 12 a 20 de la sección 4) | 1010, 1015, 1011, 1012, 1013, 1014, 1102, 1103, 1104, 1205 |
| 7 | Misma mora y doble reporte (RN-NEW-33 a RN-NEW-36, RN-031) | 1101 siniestro doblemente reportado. La misma mora solo avisa 5007 |
| 8 | Fecha desde de la liquidación igual a la mora (RN-147) | 1018 |
| 9 | Carga de conceptos y riesgo (RN-110, RN-115 a RN-132): automática si el amparo es básico y no informas conceptos; manual si informas conceptos (en ese caso valida el amparo, RN-263-A y RN-263-B) | 1019 amparo no vigente, 1020 amparo no existe, 1035, 1034, 1004, entre otros |
| 10 | Validación de los conceptos, uno por uno (ver la tabla siguiente) | Ver tabla siguiente |

Validación de cada concepto, en este orden (se repite concepto por concepto):

| Paso | Qué valida | Código si falla |
|---|---|---|
| 10.1 | El concepto existe en el producto (RN-121, RN-NEW-90, RN-122) | **1022** |
| 10.2 | Misma mora y recuperación en cero (RN-NEW-33, RN-NEW-34) | 1026 |
| 10.3 | Recuperaciones: la póliza debe ser SIMON y no ser de desempleo (RN-083, RN-084) | 1024, 1025 |
| 10.4 | Concepto no registrado en otro aviso de la misma mora (RN-123) | 1023 |
| 10.5 | Fechas del concepto (RN-088, RN-089, RN-090, RN-091-A, RN-091-B) | 1027 fecha desde, 1028 fecha hasta |
| 10.6 | Periodos mayores que cero (RN-NEW-103, RN-086) | 1030. Avisa 5014 si no puede cambiar periodos por retiro |
| 10.7 | Recuperación mensual con base (RN-172) | 1029 |
| 10.8 | Totales del concepto (RN-085, RN-092-A, RN-092-B, RN-171) | 1030 |

Después de los conceptos se validan los acumulados, la marca de aviso con aumento (RN-036), el desfase digitado (RN-078-A, RN-076, RN-077: 1037 si falta el valor avisado del amparo básico), los valores del aviso (RN-032: 1031 si el avisado y el constituido quedan en cero) y que el siniestro no quede sin conceptos (RN-NEW-104: 1036).

Modificación (`P_NMRO_SNSTRO` informado, amparo nulo o 01): hace la validación de cabecera del alta (pasos 2 a 5) y luego:

| Paso | Qué valida | Código si falla |
|---|---|---|
| M.1 | El siniestro existe para esa solicitud y ramo (RN-232) | 1201 |
| M.2 | La fecha de aviso informada es igual a la del aviso registrado (RN-146) | 1017 |
| M.3 | La mora informada es igual a la del siniestro registrado (RN-NEW-38) | 1039 |
| M.4 | Validaciones de fechas del alta | Las del paso 6 |
| M.5 | Validación de conceptos (paso 10) | Los del paso 10 |

La póliza y el ramo de un aviso registrado no se validan en la modificación: no se pueden cambiar y el paquete no los actualiza.

Amparo adicional (`P_CDGO_AMPRO` 04 o 05 con siniestro):

| Paso | Qué valida | Código si falla |
|---|---|---|
| D.1 | El siniestro existe (RN-232) | 1201 |
| D.2 | El amparo es válido y vigente en el producto (RN-263-A, RN-263-B) | 1019 amparos 02 y 03, 1020 amparo no vigente |
| D.3 | El aviso ya tiene el amparo básico y el inmueble está desocupado (RN-069) | 1038 sin amparo básico, 1021 inmueble no desocupado |
| D.4 | Validación de conceptos (paso 10) | Los del paso 10 |

Solo si todo lo anterior da 0, el paquete persiste: consecutivo del siniestro, deuda, aviso, amparo, conceptos, desfase, arrendatarios, cierre de la deuda e integraciones finales (límite de cobertura, reserva, cola del CRM). Cualquier error ahí rechaza con 13xx o 3005.

### Cómo probar un rechazo sin escribir: la barrera ZZ

Un alta, una modificación o un amparo adicional que pasara todas las validaciones escribiría de verdad. Para que un caso de rechazo nunca llegue a escribir, todos los casos de rechazo del registro llevan una **barrera**: un concepto con código `ZZ` que no existe en el producto. La validación 10.1 lo rechaza con 1022 antes de cualquier escritura.

Cómo funciona la barrera:

1. El paquete valida los conceptos uno por uno y la regla del concepto inexistente (RN-121) corre primero para cada concepto.
2. Si la regla que pruebas rechaza antes de llegar a los conceptos (por ejemplo la dirección, la mora o el siniestro inexistente), el resultado es el código esperado y la barrera no interviene.
3. Si la regla que pruebas **no** rechaza porque el dato no la incumple, la validación sigue, llega al concepto `ZZ` y devuelve 1022. El caso sale como falla (esperabas otro código) y no escribió nada.
4. Cuando la regla que pruebas es del primer concepto (fechas, periodos), el concepto con la regla va primero y el `ZZ` va como segundo concepto de la lista. Así el concepto bueno se valida completo antes de llegar al `ZZ`.

La barrera solo sirve si la regla probada se evalúa antes de los conceptos o dentro del primer concepto. Las reglas que se evalúan después de los conceptos, o los éxitos, no tienen barrera y no son casos de rechazo seguros. Por eso:

- Un caso de rechazo debe tener el `ZZ` en la lista de conceptos, salvo que rechace por entrada (1001), por siniestro inexistente o por una regla de cabecera (causa, dirección, solicitud, mora).
- Un rechazo con barrera **no puede esperar advertencias**: el registro solo devuelve advertencias con código 0. Las advertencias se leen en la traza (sección 7) o en un ensayo de éxito.
- Si el resultado de un caso con barrera es 1022 y esperabas otro código, la regla que probabas no se disparó con ese dato. Es un dato mal escogido, un cambio en el orden de las validaciones o un defecto. No lo repitas con otro dato sin entender cuál fue.
- La barrera no protege los amparos 04 y 05 sobre un siniestro sin amparo básico ni los otros rechazos de existencia (1201, 1038): rechazan antes de la validación de conceptos.

### Escenarios a probar

Todos los siguientes se ejecutan con `P_CONFIRMAR => FALSE` y terminan en `ROLLBACK`. La entrada base es la solicitud 6341511, sucursal 2501, compañía 40, siniestro 2026101484 (mora 2026-10-01, fecha de aviso 2026-11-25), ramo 12, a menos que la columna de entrada diga otra cosa. El concepto de barrera es `ZZ` con 1 periodo y valores de 1.000.000.

Rechazos de entrada (no necesitan barrera):

| Escenario | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|
| Sin fecha de mora | Alta con aviso hoy y sin `P_FCHA_MRA` | 1001, VALIDACION | Mensaje "Debe informar usuario, solicitud, sucursal, compania y fecha de mora" |
| Amparo inválido | Amparo `99` | 1001 | Mensaje "El codigo de amparo informado no es valido" |
| Días de desfase negativos | `P_DIAS_DSFSE` en -1 | 1001 | Mensaje de valores no negativos |
| Adicional sin siniestro | Amparo 04 sin `P_NMRO_SNSTRO` | 1001 | Mensaje "Faltan datos del aviso" |
| Adicional sin conceptos | Siniestro 2026101484, amparo 04, lista vacía | 1001 | Mismo mensaje |
| Concepto con valor negativo | Concepto 01 con valor avisado -5 | 1001 | Mensaje "Cada concepto debe tener codigo y valores no negativos" |

Alta (barrera `ZZ` cuando se indica):

| Escenario | Cómo preparar el dato | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|---|
| Siniestro ya registrado | La solicitud 6341511 tiene el siniestro 2026101484 con mora 2026-10-01 | Aviso 2026-11-26, mora 2026-10-01, sin conceptos | 1102, CONFLICTO, regla RN-025 | Rechaza antes de leer conceptos: no necesita barrera |
| Causa inexistente | Solicitud 6341511, la causa `ZZ` no existe en las causas del ramo | Aviso hoy, mora 2026-11-01, causa `ZZ` | 1032, NO_ENCONTRADO, regla RN-262-A | |
| Dirección obligatoria | Solicitud 969696963 (sucursal 2501), estudiada y sin riesgo vigente ni de recibos | Aviso hoy, mora hoy menos 10, sin dirección, concepto `ZZ` | 1033, regla RN-236 | Si informas la dirección, el caso llega al concepto y devuelve 1022 |
| Doble reporte del mes anterior | Solicitud 11558256, sucursal 814, con el siniestro 2026099804 de mora 2026-10-01 | Aviso hoy, mora 2026-11-01, concepto `ZZ` | 1101, CONFLICTO, regla RN-031 | |
| Doble reporte, segunda solicitud | Solicitud 7088418, sucursal 6811, con el siniestro 2026098621 de mora 2026-10-01 | Aviso hoy, mora 2026-11-01, concepto `ZZ` | 1101, regla RN-NEW-35 | |
| Recuperación en cero | Solicitud base, concepto `RCC` (recuperación) con valores en cero, y el `ZZ` de barrera | Aviso hoy, mora 2026-11-01 | 1026, VALIDACION, regla RN-NEW-34 | |

Modificación del siniestro 2026101484 (aviso 2026-11-25, mora 2026-10-01, con barrera):

| Escenario | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|
| Concepto inexistente | Concepto `ZZ` solo | 1022, NO_ENCONTRADO, regla RN-121 | Es la barrera misma: confirma que funciona |
| Fecha de aviso distinta | Aviso hoy (el registrado es 2026-11-25) | 1017, regla RN-146 | Mensaje "La fecha de aviso siniestro es diferente a la fecha de aviso" |
| Cambio de mora | Mora 2026-10-02 | 1039, regla RN-NEW-38 | Rechaza antes de los conceptos: mensaje "La fecha de mora de un siniestro registrado no se puede cambiar" |
| Causa inexistente | Causa `ZZ` | 1032, regla RN-262-B | En la modificación rechaza; en la consulta solo avisa |
| Periodos en cero | Concepto `01` con 0 periodos, y `ZZ` | 1030, regla RN-NEW-103 | Mensaje "El numero de periodos debe ser mayor que cero" |
| Fecha desde distinta de la mora | Concepto `01` con `FCHA_DSDE` hoy más 5, y `ZZ` | 1027, regla RN-088 | |
| Fecha desde futura de un concepto de recuperación | Concepto `RE03` con `FCHA_DSDE` hoy más 5, y `ZZ` | 1027, regla RN-089 | |
| Fecha hasta mayor que mora más periodos | Concepto `01`, 1 periodo, `FCHA_HSTA` 2026-11-15, y `ZZ` | 1028, regla RN-090 | |
| Fecha hasta futura | Concepto `RE03` con `FCHA_HSTA` hoy más 5, y `ZZ` | 1028, regla RN-091-A | |
| Fecha hasta anterior a la desde | Concepto `01` con desde 2026-10-01 y hasta 2026-09-15, y `ZZ` | 1028, regla RN-091-B | Mensaje "La fecha hasta no puede ser menor a la fecha desde" |
| Póliza distinta a la del riesgo | Siniestro 2026064734 (póliza 12606) de la solicitud 11822886, sucursal 6612, aviso 2026-07-10, mora 2026-07-01, concepto `ZZ` | 1022, regla RN-NEW-52 | La modificación no rechaza por póliza: llega a la barrera |

Amparo adicional (con barrera):

| Escenario | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|
| Amparo no vigente | Siniestro 2026101484, amparo 02, concepto `ZZ` | 1019, regla RN-263-A | Mensaje "Este amparo no se encuentra vigente para generar siniestro" |
| Inmueble no desocupado | Siniestro 2026101484, amparo 04, concepto `ZZ` (la fecha de desocupación de su deuda es nula) | 1021, regla RN-069 | |
| Sin amparo básico | Siniestro 2026056112 de la solicitud 11532118, mora 2026-07-01, amparo 04, concepto `ZZ` | 1038, regla RN-069 | |
| Siniestro inexistente | Siniestro 999999999, amparo 04, concepto `ZZ` | 1201, regla RN-232 | |

Ejemplo real de un rechazo con barrera (modificación con fecha de aviso distinta):

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_SAL ADMSISA.PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO       := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD   := 6341511;
  V_ENT.P_CDGO_SUCURSAL := 2501;
  V_ENT.P_CDGO_COMPANIA := 40;
  V_ENT.P_NMRO_SNSTRO   := 2026101484;
  V_ENT.P_RAM_CDGO      := '12';
  V_ENT.P_FCHA_AVISO    := TRUNC(SYSDATE);
  V_ENT.P_FCHA_MRA      := DATE '2026-10-01';
  -- Barrera: concepto inexistente que corta antes de escribir (1022)
  V_ENT.P_CONCEPTOS(1).CNCPTO_VLOR  := 'ZZ';
  V_ENT.P_CONCEPTOS(1).PRDOS        := 1;
  V_ENT.P_CONCEPTOS(1).VLOR_AVSDO   := 1000000;
  V_ENT.P_CONCEPTOS(1).VLOR_CNSTTDO := 1000000;
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(V_ENT, FALSE, V_SAL, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO
                       || ' categoria=' || V_RES.CATEGORIA || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  ROLLBACK;
END;
/
```

Resultado esperado: código 1017, categoría VALIDACION, regla RN-146. Si obtienes 1022, la regla no se disparó (la fecha de aviso que informaste coincide con la registrada) y el caso llegó a la barrera.

Ejemplo de un rechazo de alta sin barrera (siniestro ya registrado):

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_SAL ADMSISA.PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO       := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD   := 6341511;
  V_ENT.P_CDGO_SUCURSAL := 2501;
  V_ENT.P_CDGO_COMPANIA := 40;
  V_ENT.P_FCHA_AVISO    := DATE '2026-11-26';
  V_ENT.P_FCHA_MRA      := DATE '2026-10-01';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(V_ENT, FALSE, V_SAL, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' categoria=' || V_RES.CATEGORIA
                       || ' regla=' || V_RES.REGLA || ' mensaje=' || V_RES.MENSAJE);
  ROLLBACK;
END;
/
```

Resultado esperado: 1102, categoría CONFLICTO.

Caso de éxito del alta (solo con autorización de la persona responsable):

> [!PELIGRO] El éxito del alta no tiene barrera
> Este bloque llega a código 0, es decir, escribe dentro de la transacción de la sesión y deja filas autónomas en `CO532_AUD_DIST` aunque termines en `ROLLBACK`. Ejecútalo solo con la autorización expresa de la persona responsable y regístralo (solicitud y hora) para que el DBA limpie esas filas. Usa una solicitud que no tenga siniestro con esa mora: el bloque que se usa para el ciclo con COMMIT se detiene si ya existe una deuda con la misma solicitud y mora.

Candidatas ensayadas con código 0 en la rama "solicitud retirada sin estudio", con mora igual a hoy menos 10: solicitud 7309894 (sucursal 513), 10427617 (sucursal 7610) y 11648823 (sucursal 6811). Antes de usarlas, comprueba con un SELECT que no tengan ya un siniestro con esa mora.

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_SAL ADMSISA.PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
  V_I   PLS_INTEGER;
BEGIN
  V_ENT.P_USUARIO            := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD        := 7309894;
  V_ENT.P_CDGO_SUCURSAL      := 513;
  V_ENT.P_CDGO_COMPANIA      := 40;
  V_ENT.P_FCHA_AVISO         := TRUNC(SYSDATE);
  V_ENT.P_FCHA_MRA           := TRUNC(SYSDATE) - 10;
  V_ENT.P_DIRECCION_INMUEBLE := 'DIRECCION DE PRUEBA QA';
  -- P_NMRO_SNSTRO nulo = alta; P_CONCEPTOS vacio = carga automatica de conceptos
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(V_ENT, FALSE, V_SAL, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO
                       || ' regla=' || V_RES.REGLA || ' mensaje=' || V_RES.MENSAJE
                       || ' siniestro=' || V_SAL.NMRO_SNSTRO);
  V_I := V_SAL.ADVERTENCIAS.FIRST;
  WHILE V_I IS NOT NULL LOOP
    DBMS_OUTPUT.PUT_LINE('advertencia ' || V_SAL.ADVERTENCIAS(V_I).CODIGO || ' '
                         || V_SAL.ADVERTENCIAS(V_I).MENSAJE);
    V_I := V_SAL.ADVERTENCIAS.NEXT(V_I);
  END LOOP;
  -- Aqui, antes del ROLLBACK, se pueden hacer los SELECT de la seccion 10
  ROLLBACK;
END;
/
```

Resultado esperado: código 0, mensaje "Siniestro registrado", un número de siniestro nuevo en la salida y advertencias que dependen de la solicitud. En altas de solicitudes retiradas se han visto los avisos 5019, 5001, 5014 y 5020. Un siniestro nuevo no se borra: si alguna vez se confirmara, se anula con `PRC_ANULAR_SINIESTRO`.

### Qué no se prueba con ROLLBACK

- **El alta que llega a 0 en cualquier modalidad (alta, modificación sin rechazo, amparo adicional válido)** escribe y llama rutinas de otros paquetes (reserva, integración con el CRM, tablas remotas). No se ha descartado que alguna rutina externa confirme por su cuenta. Solo se prueba con la autorización de la persona responsable y con el observador de tablas.
- **Los avisos del registro** (por ejemplo 5014 o 5020) solo salen en un registro exitoso. No se pueden comprobar con un caso de rechazo.
- **Los errores de persistencia** (1111 llave duplicada, 1112 registro con dependientes, 13xx errores al guardar) solo ocurren si la base falla al escribir o viola una llave. No se pueden provocar sin tocar datos.
- **Desfase, reserva, límite de cobertura y aumentos:** necesitan una solicitud con valor asegurado vigente. En solicitudes retiradas no existe, y la rama de riesgo vigente rechaza con 1022 por un defecto pendiente con negocio (sección 11). Por eso esos casos no tienen dato en DEV.
- **El cambio de mora de un siniestro registrado:** no se prueba como éxito. En la API es un alta con la mora final: la mora de un siniestro registrado no cambia (rechaza con 1039).
- **El amparo `RN-032` con valores en cero:** no se prueba como rechazo, porque un alta con valores en cero que no rechazara llegaría a escribir. Se valida al final de la validación de conceptos.

## 6. PRC_ANULAR_SINIESTRO

### Para qué sirve

Anula un siniestro registrado: deja el aviso en estado 06 y el estado de pago en 02, anula la deuda (estado 04), la cobranza y las liquidaciones del siniestro. Es la forma de devolver un siniestro de prueba: los siniestros no se borran. No consulta permisos del usuario: esa autorización queda a cargo de la capa que invoca la API. No usa la fecha de pago.

### Datos que debes informar

| Campo | Obligatorio | Qué poner | Si no se envía |
|---|---|---|---|
| `P_USUARIO` | Sí | `QA_EXITO_CTRL` | 1001, mensaje "Debe informar usuario y ramo" |
| `P_NMRO_SLCTUD` | Sí | Solicitud del siniestro | 1001, mensaje "Debe escoger primero el siniestro que desea anular." (regla RN-046) |
| `P_FCHA_MRA` | Sí | Mora del siniestro | 1001, mismo mensaje |
| `P_NMRO_SNSTRO` | Sí | Número del siniestro | 1001, mismo mensaje |
| `P_RAM_CDGO` | Sí | `12` | 1001, mensaje "Debe informar usuario y ramo" |

### Orden de las validaciones

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Solicitud, mora y siniestro informados (RN-046), y usuario y ramo | 1001 |
| 2 | El siniestro existe para esa solicitud y ramo (RN-232) | 1201, NO_ENCONTRADO |
| 3 | El inquilino no tiene abonos al siniestro (RN-043, RN-NEW-47) | 1105, o 3001 si falla la consulta |
| 4 | No hay pagos a la inmobiliaria (RN-044, RN-NEW-48) | 1106, o 3002 |
| 5 | El estado del siniestro no es 02, pagos efectuados (RN-045) | 1107 |
| 6 | Anula el aviso y la deuda (RN-041, RN-234-A, RN-234-B) | 1301 |
| 7 | Anula la cobranza y las liquidaciones (RN-234-C, RN-234-D, RN-047) | 1301 |

Los pasos 3 a 5 son los que QA puede reproducir con datos. Para probar 1105 o 1106 conviene un siniestro que además esté en estado 02: si la regla probada fallara, la 1107 corta antes de escribir. Para probar 1107 no hay segunda barrera, pero esa operación solo hace `UPDATE` y se deshace con el ROLLBACK.

### Escenarios a probar

| Escenario | Cómo preparar el dato | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|---|
| Sin mora | Cualquiera | Siniestro 2026101484, ramo 12, sin `P_FCHA_MRA` | 1001, regla RN-046 | Mensaje "Debe escoger primero el siniestro que desea anular." |
| Sin ramo | Siniestro 2026027154, mora 2025-09-02 | Sin `P_RAM_CDGO` | 1001 | Mensaje "Debe informar usuario y ramo" |
| Siniestro inexistente | Siniestro 999999990 | Mora 2026-10-01, ramo 12 | 1201, regla RN-232 | Mensaje "El siniestro no existe." |
| Con abonos del inquilino | Siniestro 2025074431 de la solicitud 7675308, mora 2025-09-08: tiene recibos por 46.923 y además estado 02 | Ramo 12 | 1105, CONFLICTO, regla RN-043 | |
| Con pagos a la inmobiliaria | Siniestro 2026067061 de la solicitud 7766047, mora 2026-06-02: 5.190.375 pagados a la inmobiliaria y sin abonos del inquilino | Ramo 12 | 1106, regla RN-044 | |
| Con pagos efectuados | Siniestro 2026027154 de la solicitud 10911828, mora 2025-09-02: estado 02, sin abonos ni pagos a la inmobiliaria | Ramo 12 | 1107, regla RN-045 | Solo esa regla lo rechaza |
| Anulación válida (ensayo) | Siniestro en estado 01 y sin pagos. En el ciclo de evidencia de 2026-12-03 se dejaron, entre otros, el 2026101493 de la solicitud 923872 (mora 2026-11-23) y el 2026101490 de la 11712225 (mora 2026-11-23). Confirma su estado actual con un SELECT: pueden haberse anulado después | Ramo 12 | 0, "El siniestro ha sido anulado" | Ver sección 10. Solo con ROLLBACK |

Ejemplo (rechazo por pagos efectuados):

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := 10911828;
  V_ENT.P_FCHA_MRA    := DATE '2025-09-02';
  V_ENT.P_NMRO_SNSTRO := 2026027154;
  V_ENT.P_RAM_CDGO    := '12';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(V_ENT, FALSE, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' categoria=' || V_RES.CATEGORIA
                       || ' regla=' || V_RES.REGLA || ' mensaje=' || V_RES.MENSAJE);
  ROLLBACK;
END;
/
```

Resultado esperado: 1107, CONFLICTO, regla RN-045.

### Qué no se prueba con ROLLBACK

- **Anular de verdad** (con confirmación): lo hace la persona responsable. Es la forma de devolver un siniestro de prueba creado por un alta real. En el ensayo con ROLLBACK, el éxito (código 0) modifica el aviso dentro de la sesión y puede activar la integración CO532; avisa al DBA si lo ejecutas.
- **El fallo de un paso de la anulación (1301):** necesita que un `UPDATE` no encuentre fila o que la base falle. No se puede provocar.
- **Los errores de consulta de pagos (3001 y 3002):** solo ocurren si la base falla.
- La anulación dispara en la base un error benigno (`ORA-04092`) del trigger de sincronización con CO532 que se registra en su bitácora de errores y no afecta la operación. Es del sistema existente: se informa al dueño de CO532, no se reporta como falla del paquete.

## 7. PRC_BORRAR_CONCEPTO

### Para qué sirve

Borra un concepto de valor de un siniestro registrado: elimina la deuda del concepto y ajusta los totales, borra la fila del concepto y luego pide a liquidación que limpie los aumentos y liquidaciones asociadas (RN-229). No se puede borrar el último concepto de un siniestro.

### Datos que debes informar

| Campo | Obligatorio | Qué poner | Si no se envía |
|---|---|---|---|
| `P_USUARIO` | Sí | `QA_EXITO_CTRL` | 1001 |
| `P_NMRO_SLCTUD` | Sí | Solicitud del siniestro | 1001 |
| `P_FCHA_MRA` | Sí | Mora del siniestro | 1001 |
| `P_NMRO_SNSTRO` | Sí | Número del siniestro | 1001 |
| `P_RAM_CDGO` | Sí | `12` | 1001 |
| `P_CDGO_AMPRO` | Sí | Amparo del concepto, por ejemplo `01` | 1001 |
| `P_CNCPTO_VLOR` | Sí | Código del concepto a borrar | 1001. Mensaje "Debe informar usuario, solicitud, mora, siniestro, ramo, amparo y concepto" |

### Orden de las validaciones

| Paso | Qué valida | Código si falla |
|---|---|---|
| 1 | Todos los campos obligatorios | 1001 |
| 2 | El siniestro existe para esa solicitud y ramo (RN-232) | 1201 |
| 3 | El siniestro no está objetado y el concepto no está en un recibo de caja (RN-181, RN-182) | 1108 siniestro objetado (estado de pago 03), 1109 concepto en recibo de caja |
| 4 | Después de borrar quedaría al menos un concepto (RN-NEW-104) | 1036 |
| 5 | Borra la deuda del concepto y ajusta totales (RN-183-A) | 1306 |
| 6 | Borra el concepto del siniestro (RN-NEW-95) | 1022 si el concepto no existe en el siniestro |
| 7 | Pide a liquidación el borrado de aumentos y liquidaciones (RN-229) | 1305 si liquidación rechaza |

Si el siniestro está objetado y además el concepto está en un recibo de caja, el rechazo es 1108 con otro mensaje ("...y el concepto que intenta borrar existe en un recibo de Caja.."), no 1109. Para probar 1109 elige un siniestro que no esté objetado.

### Escenarios a probar

| Escenario | Cómo preparar el dato | Entrada clave | Resultado esperado | Qué verificar |
|---|---|---|---|---|
| Sin concepto | Siniestro 2026028690, ramo 12, mora 2026-02-04, amparo 05 | Sin `P_CNCPTO_VLOR` | 1001 | Mensaje de campos obligatorios |
| Siniestro objetado | Siniestro 2026098130 de la solicitud 7909234, estado de pago 03, mora 2026-11-01 | Amparo 01, concepto 01 | 1108, CONFLICTO, regla RN-181 | Mensaje "El siniestro se encuentra Objetado, no puede borrar el concepto." |
| Concepto en recibo de caja | Siniestro 2025045081 de la solicitud 10156842, mora 2025-06-03, no objetado, con un recibo en estado I, M o T del concepto 16 | Amparo 08, concepto 16 | 1109, regla RN-182 | Mensaje "Existe un recibo de Caja o liquidacion para este concepto.." |
| Último concepto del siniestro | Siniestro 2026028690 de la solicitud 10335240, mora 2026-02-04, una sola fila de valores (amparo 05, concepto 05), no objetado y sin recibo | Amparo 05, concepto 05 | 1036, regla RN-NEW-104 | Mensaje "No puede borrar todos los conceptos del siniestro. Verifique" |
| Borrado válido (ensayo) | Siniestro con dos o más conceptos, no objetado y sin recibo. En el ciclo de evidencia, el 2026101491 de la solicitud 11520574 (mora 2026-11-23) tenía `RE01` y `RE02`. Confirma con un SELECT que aún los tenga | Amparo 01, concepto `RE02` | 0, "Concepto borrado" | Ver sección 10: dentro del bloque, antes del ROLLBACK, el concepto ya no aparece |

Ejemplo (rechazo por último concepto):

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := 10335240;
  V_ENT.P_FCHA_MRA    := DATE '2026-02-04';
  V_ENT.P_NMRO_SNSTRO := 2026028690;
  V_ENT.P_RAM_CDGO    := '12';
  V_ENT.P_CDGO_AMPRO  := '05';
  V_ENT.P_CNCPTO_VLOR := '05';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(V_ENT, FALSE, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' categoria=' || V_RES.CATEGORIA
                       || ' regla=' || V_RES.REGLA || ' mensaje=' || V_RES.MENSAJE);
  ROLLBACK;
END;
/
```

Resultado esperado: 1036, VALIDACION, regla RN-NEW-104.

Ejemplo del borrado válido, con lectura de los conceptos antes y después (solo si confirmas antes que el siniestro conserva `RE01` y `RE02`):

```sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;

  FUNCTION CONCEPTOS RETURN VARCHAR2 IS
    V_LISTA VARCHAR2(200);
  BEGIN
    FOR R IN (SELECT VSN_CNCPTO_VLOR, VSN_VLOR_AVSDO FROM ADMSISA.VLRES_SNSTROS
               WHERE VSN_NMRO_SNSTRO = 2026101491 AND VSN_RAM_CDGO = '12'
               ORDER BY VSN_CNCPTO_VLOR) LOOP
      V_LISTA := V_LISTA || R.VSN_CNCPTO_VLOR || '=' || R.VSN_VLOR_AVSDO || ' ';
    END LOOP;
    RETURN NVL(V_LISTA, '(sin conceptos)');
  END CONCEPTOS;
BEGIN
  DBMS_OUTPUT.PUT_LINE('ANTES   conceptos: ' || CONCEPTOS);
  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := 11520574;
  V_ENT.P_FCHA_MRA    := DATE '2026-11-23';
  V_ENT.P_NMRO_SNSTRO := 2026101491;
  V_ENT.P_RAM_CDGO    := '12';
  V_ENT.P_CDGO_AMPRO  := '01';
  V_ENT.P_CNCPTO_VLOR := 'RE02';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(V_ENT, FALSE, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO
                       || ' regla=' || V_RES.REGLA || ' mensaje=' || V_RES.MENSAJE);
  DBMS_OUTPUT.PUT_LINE('DESPUES conceptos: ' || CONCEPTOS);
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('TRAS ROLLBACK conceptos: ' || CONCEPTOS);
END;
/
```

Resultado esperado: el código 0, la lista "después" sin `RE02` y la lista "tras ROLLBACK" igual a la inicial.

### Qué no se prueba con ROLLBACK

- **El borrado confirmado:** una vez confirmado, el concepto no existe y la imagen queda en las tablas históricas con la fecha de la fila original, no la del borrado. Lo hace solo la persona responsable.
- **Los errores de borrado de la deuda del concepto (1306) y de liquidación (1305):** dependen de que la base o el paquete de liquidación fallen.
- **El borrado del último concepto por otro camino:** lo cubre 1036.

## 8. Cómo interpretar los códigos de resultado

La categoría se deriva del código. El tipo de respuesta HTTP que usa el consumidor es el de la última columna.

| Categoría | Códigos | Qué significa para QA | Qué hacer | HTTP |
|---|---|---|---|---|
| OK | 0 | La operación terminó bien. En una operación que escribe, el ensayo escribió dentro de la sesión y el ROLLBACK lo deshizo | Revisar la salida, las advertencias y, si escribe, las tablas antes del ROLLBACK (sección 10) | 200 |
| VALIDACION | 1001 a 1039, 1301 a 1309 | El dato incumple una regla de negocio o falta información. 13xx son fallos de un paso de la persistencia | Comparar con la regla indicada en `REGLA`. Si el código no es el esperado, revisar el orden de validaciones | 400, y 422 para 1034 y 13xx |
| NO_ENCONTRADO | 1007, 1020, 1022, 1032, 1035, 1113, 1201 a 1205 | Un dato que la operación necesita no existe: arrendatario, amparo, concepto, causa, fecha de retiro, siniestro o periodo | Revisar que el dato de prueba exista. Con la barrera `ZZ`, 1022 es lo esperado | 404 |
| CONFLICTO | 1023, 1101 a 1114 | El dato choca con el estado de la base: siniestro ya existente, doble reporte, abonos, pagos, objeción, recibo de caja, llave duplicada | Revisar el estado del siniestro. 1111 y 1112 no se esperan en pruebas: ver sección 11 | 409 |
| NOTIFICACION | 5001 a 5020 | Un aviso, no un error. La operación sigue. Una notificación de una operación que escribe significa que llegó al final | Revisar que el aviso sea el esperado. Con código 0, las 5xxx están en `ADVERTENCIAS` | 200 |
| DEPENDENCIA | 2001 a 2003 | Falló algo de lo que el paquete depende: pago de póliza, provisoria o conexión | Probar de nuevo. Si es 2001 o 2002 en una póliza individual, puede ser del dato en DEV: no reportar como falla nueva | 503 |
| INTERNO | 3001 a 3005, 9999 | Error no clasificado. 9999 indica un error que no se esperaba | Reportar siempre, con el bloque y la traza. Revisar el cliente: `SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL;` muestra el último evento que registró el paquete | 500 |

Las notificaciones más frecuentes:

| Código | Aviso | Dónde aparece |
|---|---|---|
| 5001 | La solicitud se encuentra retirada | Solicitudes retiradas |
| 5002 | Cambios de arrendatarios en operación | Consulta |
| 5003 | Contrato ya revisado y aprobado | Consulta |
| 5004, 5005 | Póliza de desempleo, periodo de carencia | Consulta |
| 5006 | Existe un siniestro objetado | Consulta |
| 5007 | Existe un siniestro con la misma mora | Alta |
| 5008 | Se actualizará la fecha de mora | Cambio de mora |
| 5009 | La tarifa no existe, se asume U | Consulta |
| 5011 | Sin dirección de estudio | Consulta |
| 5012 | Solicitud estudiada, no está en el seguro | Consulta |
| 5014 | No puede cambiar periodos por retiro | Registro |
| 5017, 5018 | El inmueble ya fue desocupado, sin permiso para desocupar | Consulta |
| 5019 | La solicitud no existe en estudios | Consulta |
| 5020 | Información de ubicación del responsable de cobro actualizada | Registro |

Cuando un rechazo de la tabla de escenarios no coincide con tu resultado, hay cuatro explicaciones frecuentes: el dato envejeció, otra regla cortó antes, el siniestro de prueba cambió de estado o se trata de un defecto conocido (sección 11). Compara siempre el `CODIGO`, la `REGLA` y el `MENSAJE`. Un mismo código puede venir con reglas distintas.

## 9. Cómo conseguir datos de prueba

La mayoría de los casos necesitan una solicitud o un siniestro con una condición concreta. Se buscan con SELECT de solo lectura (`oracle-sai` o el cliente SQL), limitando siempre el resultado con `ROWNUM`. Los datos reales de los escenarios son un punto de partida, no una garantía: envejecen.

Qué condición buscar según la familia de escenarios:

| Familia | Condición que debe cumplir el dato | Cómo se busca |
|---|---|---|
| Rechazos de la consulta | Una solicitud que incumpla una sola regla, para que no corte antes otra | Con la consulta misma: probar varias solicitudes y anotar el código. Es lo más rápido para reglas de póliza |
| Mora y fechas | Una póliza colectiva con riesgo vigente y sin aviso reciente | Se valida con la consulta y una mora informada |
| Siniestro objetado | Aviso con estado de pago 03 | Consulta de avisos con `SNA_ESTDO_PGO = '03'` |
| Siniestro con pagos efectuados | Aviso con estado de siniestro 02 | Consulta de avisos con `SNA_ESTDO_SNSTRO = '02'` |
| Pagos a la inmobiliaria | Valor pagado en `V_ABRESTDCUENTASTT` | Consulta de esa vista con `EST_ESTADO` que empiece por `PAGADO` |
| Concepto en recibo de caja | Recibo en estado I, M o T | Consulta de `ESTADO_CTA_RCBOS` |
| Siniestro con un solo concepto | Una sola fila en `VLRES_SNSTROS` | Consulta con `GROUP BY` y `HAVING COUNT(*) = 1` |
| Alta con éxito | Solicitud retirada sin estudio, sin siniestro con esa mora | Se prueba con la consulta; debe devolver 0 y los avisos 5019 y 5001 |

Consultas tipo (solo SELECT, con `ROWNUM`):

```sql
-- Siniestros objetados (estado de pago 03) del ramo 12
SELECT SNA_NMRO_ITEM, SNA_NMRO_SNSTRO, SNA_FCHA_SNSTRO
  FROM ADMSISA.AVSOS_SNSTROS
 WHERE SNA_RAM_CDGO = '12'
   AND SNA_ESTDO_PGO = '03'
   AND ROWNUM <= 5;

-- Siniestros con pagos efectuados (estado 02)
SELECT SNA_NMRO_ITEM, SNA_NMRO_SNSTRO, SNA_FCHA_SNSTRO
  FROM ADMSISA.AVSOS_SNSTROS
 WHERE SNA_RAM_CDGO = '12'
   AND SNA_ESTDO_SNSTRO = '02'
   AND ROWNUM <= 5;

-- Siniestros nuevos (estado 01) y con estado de pago inicial (00), candidatos a ensayar la anulación
SELECT SNA_NMRO_ITEM, SNA_NMRO_SNSTRO, SNA_FCHA_SNSTRO
  FROM ADMSISA.AVSOS_SNSTROS
 WHERE SNA_RAM_CDGO = '12'
   AND SNA_ESTDO_SNSTRO = '01'
   AND SNA_ESTDO_PGO = '00'
   AND ROWNUM <= 5;

-- Recibos de caja en estado I, M o T (revisa luego que el concepto sea el que vas a borrar)
SELECT EST_SLCTUD, EST_FCHA_MRA, EST_CDGO_CNCPTO
  FROM ADMSISA.ESTADO_CTA_RCBOS
 WHERE EST_ESTDO_RCBO IN ('I', 'M', 'T')
   AND ROWNUM <= 5;

-- Pagos a la inmobiliaria
SELECT EST_SLCTUD, EST_FCHA_MRA, EST_VLOR_CIA
  FROM ADMSISA.V_ABRESTDCUENTASTT
 WHERE EST_CRTRIO_CNSLTA = 'S'
   AND EST_ESTADO LIKE 'PAGADO%'
   AND ROWNUM <= 5;

-- Siniestros con un solo concepto (puede tardar: consulta toda la tabla)
SELECT *
  FROM (SELECT VSN_NMRO_SNSTRO, VSN_RAM_CDGO
          FROM ADMSISA.VLRES_SNSTROS
         GROUP BY VSN_NMRO_SNSTRO, VSN_RAM_CDGO
        HAVING COUNT(*) = 1)
 WHERE ROWNUM <= 5;
```

Un siniestro que cumple una familia no necesariamente cumple las demás: revisa el caso contra la columna "Cómo preparar el dato" de las tablas anteriores. Para los rechazos de pagos de la anulación elige un siniestro que además tenga estado de siniestro 02, así la regla de pagos efectuados corta aunque la que pruebas fallara.

Datos que envejecen:

- **La mora relativa a hoy:** los casos con "hoy menos 10" o "hoy menos 60" cambian con el día. Recalcula siempre con `TRUNC(SYSDATE)`. La regla de los 180 días y la del ingreso al seguro cambian de resultado con los días.
- **Pólizas individuales que terminan pronto:** el caso de 1011 con la solicitud 10831172 usa una póliza que termina el 2026-12-06. Pasada la fecha, deja de rechazar. Busca otra póliza individual con fin de vigencia cercano.
- **La solicitud 6341511:** desde 2026-11-25 tiene el siniestro 2026101484. Una consulta sin mora lo muestra. Las altas sobre esa solicitud con otra mora siguen probándose, pero no con la mora 2026-10-01.
- **Siniestros de evidencia:** los que se anulan dejan de servir para el éxito de anular y cambian el estado de la deuda. El 2026101509 no se anula.
- **Solicitudes de éxito del alta:** una vez que una solicitud tiene un siniestro con esa mora, el alta rechaza con 1102. Cada ensayo de éxito consume el dato si alguien después lo confirma.

## 10. Qué revisar en la base después de un ensayo

Un ensayo con `P_CONFIRMAR => FALSE` y ROLLBACK no debe dejar nada escrito en las tablas del negocio. Se comprueba mirando, **dentro del mismo bloque y antes del ROLLBACK**, que el paquete escribió lo esperado, y **después del ROLLBACK** que ya no está.

Tablas a mirar con SELECT antes del ROLLBACK, según la operación:

| Operación | Tablas | Qué debe verse en el ensayo de éxito |
|---|---|---|
| Alta | `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS` (una fila por concepto), `VLRES_DDAS` (una por concepto), `DDAS_ARRNDTRIOS` (una por arrendatario), `SNSTROS_NUEVOS` | Filas nuevas para la solicitud y la mora. El alta no escribe reserva ni liquidación en la tabla de movimientos de reserva (el conteo de `MVNTOS_RSRVA` para esa solicitud y mora es 0) |
| Anular | `AVSOS_SNSTROS`, `DDAS_VGNTES_ARRNDMNTOS`, `ESTDOS_SNSTROS`, `ESTDOS_DDAS_VGNTES` | El aviso en estado 06 y pago 02, la deuda en estado 04 y filas nuevas de estado |
| Borrar concepto | `VLRES_SNSTROS`, `VLRES_DDAS` | Una fila menos por el concepto. Quedan imágenes en las tablas históricas con la fecha de la fila original |

Ejemplo de conteo dentro del bloque (cambia el nombre de la tabla y las columnas por las del caso):

```sql
SELECT COUNT(*) FROM ADMSISA.DDAS_VGNTES_ARRNDMNTOS
 WHERE DVA_NMRO_SLCTUD = 7309894 AND DVA_FCHA_MRA = TRUNC(SYSDATE) - 10;
```

Vigilancia general de un ensayo: las filas del usuario de prueba en las tablas del negocio deben ser iguales antes y después de ejecutar el bloque.

```sql
SELECT 'AVSOS_SNSTROS' AS tabla, COUNT(*) AS filas FROM ADMSISA.AVSOS_SNSTROS WHERE SNA_USRIO = 'QA_EXITO_CTRL'
UNION ALL
SELECT 'AMPROS_SNSTROS', COUNT(*) FROM ADMSISA.AMPROS_SNSTROS WHERE AMS_USRIO = 'QA_EXITO_CTRL'
UNION ALL
SELECT 'DDAS_VGNTES_ARRNDMNTOS', COUNT(*) FROM ADMSISA.DDAS_VGNTES_ARRNDMNTOS WHERE DVA_USRIO = 'QA_EXITO_CTRL'
UNION ALL
SELECT 'VLRES_SNSTROS', COUNT(*) FROM ADMSISA.VLRES_SNSTROS WHERE VSN_USRIO = 'QA_EXITO_CTRL';
```

Ejecútalo antes y después. Si cambia el conteo, hubo una escritura que el ROLLBACK no deshizo: detente y avisa a la persona responsable. Ojo: el usuario `QA_EXITO_CTRL` ya tiene siniestros legítimos de pruebas confirmadas anteriormente, así que lo que importa es que el conteo no cambie, no que sea cero.

Bitácoras autónomas que pueden quedar aunque haya ROLLBACK:

| Tabla | Qué es | Qué hacer |
|---|---|---|
| `CO532_AUD_DIST` | Bitácora de la integración CO532 que escribe el trigger del aviso con una transacción autónoma. Un ensayo que llega a modificar el aviso deja una fila con un número de siniestro que no existe, porque el consecutivo se deshizo | Anotar solicitud y hora. El DBA las limpia acotando por rango de la clave de bitácora, función, paso y fecha, nunca solo por número de siniestro: ese número lo puede tomar un siniestro real de otro usuario |
| `CO532_AUD_INTEGR_SINIESTRO_SAI` | Errores benignos de la integración (`ORA-04092`) en cada modificación del aviso | Informar al dueño de CO532. No afecta la operación |

Cuenta las filas de `CO532_AUD_DIST` por siniestro, no por fecha: el conteo por fecha mezcla a otros usuarios de DEV.

Si ejecutas una consulta y no ves el cambio, recuerda que lo que escribió un ensayo solo lo ve **tu** sesión y solo hasta el ROLLBACK. Otra sesión (por ejemplo, otra persona o la herramienta de consulta) no lo verá.

## 11. Diferencias con la forma y defectos conocidos

Esta sección evita reportar como falla nueva algo ya conocido. Las decisiones de la persona aprobadora se identifican como DA-xx (decisión de aprobación) y los defectos como D-xx.

Comportamientos que cambian el resultado esperado frente a la forma original:

- **La mora de un siniestro registrado no se puede cambiar (DA-37, D-19).** En la forma, el cambio de mora recalcula el siniestro en pantalla antes de grabar por primera vez. En la API eso equivale a un alta con la mora final. Una modificación con mora distinta rechaza con 1039. Para cambiar la mora de un siniestro registrado: anularlo y registrar uno nuevo.
- **La póliza y el ramo de un aviso registrado no se modifican, y no hay rechazo (DA-37, D-17).** En la forma esos campos no se pueden actualizar y el paquete tampoco los actualiza. No esperes 1039 por cambio de póliza.
- **La consulta sin mora toma la mora de la deuda vigente (DA-37, D-22).** Antes proponía siempre el inicio del cobro y no mostraba el aviso existente. Con una mora que ya tiene aviso sigue rechazando con 1102.
- **La fecha de aviso de una modificación se compara con la del aviso registrado (DA-36, D-16).** Una fecha distinta rechaza con 1017.
- **El valor avisado que se digita es mensual (DA-33).** El paquete lo multiplica por los periodos. Se verificó contra la forma: el operador digita el valor mensual y la forma calcula el total.
- **Un canon o cuota digitados sin periodos se registran sin liquidación (DA-35, DA-37).** El concepto `01` o `02` solo se envía a liquidación si tiene un periodo con fecha desde y valor positivo. Sin periodo, el alta o la modificación siguen.
- **Una solicitud estudiada y nunca asegurada no carga conceptos (DA-31).** Se digitan, y se exige la dirección del inmueble, como la forma.
- **Los avisos no aparecen en un rechazo del registro.** Es de diseño: solo un registro exitoso devuelve advertencias.
- **La anulación no consulta permisos del usuario.** Esa autorización queda a cargo de la capa que invoca la API.
- **No hay borrado físico de aviso, amparo ni deuda.** La anulación es lógica. Las reglas de borrado físico de la forma no tienen caso.
- **Aviso 5015 (arrendatario restringido):** no sale en DEV ni en la forma. El paquete se comporta igual.

Pendientes con negocio o del DBA, conocidos y sin falla nueva que reportar:

| Tema | Qué pasa | Efecto en las pruebas |
|---|---|---|
| Valor asegurado vigente en solicitudes retiradas (D-8) | En solicitudes retiradas no existe valor asegurado vigente y la rama de riesgo vigente rechaza con 1022. Está pendiente con negocio | No hay datos en DEV para desfase, reserva, límite de cobertura ni aumentos. Esos casos quedan sin ejecutar |
| Amparos 06 a 13 (D-6) | Están vigentes en el producto y el paquete los rechaza con 1001. Decisión de negocio abierta | No esperes que el paquete los acepte |
| Concepto único de la carga automática (D-3) | La corrección asigna el índice antes de recalcular el concepto único. Falta confirmar con negocio que la forma lo recalcula | Un resultado distinto con una solicitud de un solo concepto puede ser esto |
| Pólizas individuales en DEV | La consulta del pago de la póliza falla con `ORA-20502` y rechaza con 2001 | RN-029-B, RN-NEW-15 y las reglas de póliza individual con SIMON no se pueden alcanzar |
| Póliza provisoria (RN-NEW-29) | La consulta de si es provisoria falla con 2002 en la solicitud 6451518 | Un caso ya documentado como dependencia |
| Desempleo (RN-018, RN-019) | La función de póliza de desempleo vigente es un esqueleto y las tablas relacionadas están vacías | No se prueban |
| Usuario con permiso de desocupación (RN-067) | Ningún usuario de prueba tiene el permiso. Hay un borrador para el DBA que crea uno | Solo se ve el aviso 5018 |
| Fecha de pago no encontrada (RN-NEW-22, RN-NEW-06) | Ninguna póliza de DEV carece por completo de forma de giro | Solo se prueba el 1015 de RN-030 con la solicitud 15591. Las otras dos reglas quedan sin dato |
| Filas autónomas en `CO532_AUD_DIST` | Cada ensayo de alta deja una fila que ROLLBACK no deshace | Limpieza a cargo del DBA |
| Error benigno `ORA-04092` del trigger de CO532 | Ocurre en cada modificación del aviso (alta, anulación) | Se informa al dueño de CO532 |

Los casos de "hallazgo" que el equipo conserva (D-3, D-4, D-5, D-11, D-16, D-17, D-18, D-19 y D-22) ya están corregidos o resueltos por las decisiones DA-29 a DA-37. Si uno de esos casos vuelve a dar un resultado distinto del esperado, sí es una regresión y hay que reportarla.

## 12. Cómo leer la traza de depuración

El paquete compilado en DEV imprime una traza con `DBMS_OUTPUT` (todas las líneas empiezan con `[TRZ]`), siempre que ejecutes el bloque con `SET SERVEROUTPUT ON SIZE UNLIMITED`. La traza no cambia el resultado. Sirve para ver por qué se cortó una operación y por cuál regla, y para ver los avisos de un caso que rechaza.

| Línea de la traza | Qué significa |
|---|---|
| `[TRZ] === INICIO PRC_X` y `[TRZ] === FIN PRC_X` | Entrada (solicitud, mora, siniestro, ramo, amparo, concepto, usuario) y resultado final de la operación pública |
| `[TRZ] ANTES   PRC_Y RN-nn` | La operación va a llamar a un paso y muestra las reglas que ese paso declara |
| `[TRZ] DESPUES PRC_Y codigo=N regla=R` | El paso terminó y dejó ese código y esa regla. Código 0 o vacío: el paso pasó |
| `[TRZ] [PRC_Z RN-nn] rama ...` | Rama condicional tomada dentro de un paso: un `IF`, un `ELSIF`, un `ELSE` o una excepción |
| `[TRZ] [...] rama RETURN: se corta el flujo tras PRC_Y` | La operación se detuvo en ese paso y no siguió con los demás |
| `[TRZ] *** RECHAZO codigo=N regla=R mensaje=M` | **La validación que rechazó**: es la regla de negocio que falló |
| `[TRZ] *** ADVERTENCIA codigo=N mensaje=M` | Un aviso que no detiene la operación (código 5xxx) |
| `[TRZ] *** EXCEPCION sqlcode=N` | Un error de la base. Lleva el código `ORA-` real; es el dato clave para reportar un 9999 |

Cómo usarla:

1. Ejecuta el bloque con `SET SERVEROUTPUT ON SIZE UNLIMITED`.
2. Busca la línea `*** RECHAZO`: indica la regla que cortó. Compara con el orden de validaciones de la operación.
3. Busca las líneas `DESPUES` justo antes: el último paso con código 0 es hasta donde llegó el dato.
4. Busca `*** ADVERTENCIA` para ver los avisos que el resultado de un rechazo no entrega.
5. Si el resultado es 9999 o 1111 sin una regla clara, copia las últimas 15 líneas de la traza y la salida de `SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL;` en el reporte.

Para ver la traza con los bloques ya armados de los cuatro procedimientos, usa los bloques 1 a 4 de `PRUEBAS_SQL_TRAZA.sql`: todos terminan en ROLLBACK y llaman con `P_CONFIRMAR => FALSE`. En ese archivo, el bloque de alta sirve para el éxito con autorización y los bloques de anulación y borrado traen los siniestros de evidencia; verifica su estado con un SELECT antes de usarlos. No ejecutes `PRUEBAS_SQL_COMMIT.sql`: con `V_AUTORIZO` en `FALSE` se comporta como un ensayo, pero con `TRUE` confirma un cambio y eso solo lo autoriza la persona responsable.

## 13. Cómo reportar un resultado

Para que otra persona pueda reproducir lo que viste, anota en cada reporte:

- **Caso:** operación y escenario de esta guía (por ejemplo "registro, modificación, fecha de aviso distinta").
- **Bloque ejecutado:** el texto completo del bloque, con los valores de entrada. No resumas.
- **Salida completa:** la línea `RESULTADO` con código, estado, categoría, regla y mensaje, las advertencias y, si el resultado es inesperado, las líneas `[TRZ]` desde el último `INICIO`.
- **Dato usado:** solicitud, sucursal, siniestro, mora y amparo. Si el dato era un siniestro, su estado de siniestro y de pago antes de la prueba.
- **Fecha y hora** del ensayo, y el usuario de prueba. La hora sirve al DBA para ubicar las filas autónomas de `CO532_AUD_DIST`.
- **Resultado esperado y obtenido:** código y regla de ambos.
- **Si hubo escritura:** el conteo de vigilancia (sección 10) antes y después.

Clasifica lo que ves antes de reportar:

| Qué ves | Qué es probable | Qué hacer |
|---|---|---|
| Un código distinto al esperado y 1022 en un caso con barrera | El dato no incumplió la regla. Dato mal escogido, u orden de validaciones distinto | Reintentar con otro dato después de leer la traza. Reportar solo si el dato sí cumple la condición |
| 9999 | Error interno no clasificado | Reportar siempre, con la traza y el `CLIENT_INFO` |
| 2001 o 2002 en una póliza individual | Falla de una dependencia conocida en DEV | No reportar como falla nueva (sección 11) |
| Una advertencia que no esperabas, con código 0 | Las advertencias dependen de la solicitud | Anotar la solicitud y los avisos. Reportar si contradice la regla |
| Cambió el conteo de vigilancia | Una escritura que el ROLLBACK no deshizo | Detener las pruebas y avisar a la persona responsable |
| Un caso de esta guía que ya no rechaza | El dato envejeció o la regla cambió | Revisar la sección 9. Si el dato sigue cumpliendo la condición, reportar |

Un siniestro de prueba no se borra, se anula con `PRC_ANULAR_SINIESTRO` y solo con autorización. No anules el 2026101509. Si alguna prueba dejó filas en `CO532_AUD_DIST`, indícalo en el reporte para que el DBA las limpie.
