# Pedido 1: registrar 10 siniestros de prueba con la forma `IRGSTROSNSTROS` en DEV

Destinatario: persona de Indemnizaciones con rol 10 (Asistente) o 68 (Auxiliar) vigente en DEV, o a quien el equipo designe.
Fecha del pedido: 2026-12-17. Ambiente: **solo DEV** (10.1.2.76 detrás de la VPN); nada de esto se hace en STAGE ni en producción.

## Para qué sirve

La migración a PL/SQL (`PKG_RGSTRO_SNSTROS`) calcula periodos, fechas, valores mensuales, recortes y desfases al registrar un siniestro. Hoy no hay un resultado esperado independiente para esos cálculos, y comparar el paquete contra sí mismo no prueba nada. La forma original sí es la referencia. Si se registran las mismas solicitudes con la forma y con el paquete, se compara tabla por tabla y cada diferencia se clasifica.

Desbloquea **33 casos de cálculo** (ola 4) que hoy no se pueden ejecutar:
`TC-RN-087-1, 111-1, 112-1, 113-A-1, 113-B-1, 114-1, 117-A-1, 119-1, 120-A-1, 120-B-1, 126-A-1, 126-B-1, 128-A-1 a 128-F-1, 129-1, 130-1, 131-1, 133-1, NEW-24-1, NEW-63-1, NEW-64-1, NEW-68-1, NEW-70-1, NEW-72-1, NEW-73-1, NEW-74-1, NEW-75-1, NEW-80-1, NEW-83-1`.
(`TC-RN-NEW-67-1` se ejecutó el 2026-12-18 con un SELECT como referencia y ya no está en este pedido.)

## Qué se pide, en una frase

Registrar con la forma los 10 siniestros de la tabla de abajo, **sin editar ningún valor que la forma proponga**, y anotar el número de siniestro de cada uno.

## Antes de empezar

1. **Avisa a la fábrica el día anterior** (o la mañana del mismo día). Las fechas de mora se cuentan desde la fecha del sistema y la predicción del paquete se repite ese mismo día: si se registra otro día, la comparación no vale.
2. Confirma que la forma abre: menú **3.2.5 "REGISTRO DE SINIESTROS"**, por RDP al servidor de desarrollo y el `.bat` de las formas SAI (el acceso exacto lo da Control de Accesos). Si el usuario no tiene rol 10 o 68 en DEV, hay que pedírselo a Control de Accesos antes (una escritura en `ROLES_USRIOS` que hace esa área, no la fábrica).
3. No registres otras solicitudes ese día en estas mismas pólizas.

## Las 10 solicitudes (comprobadas el 2026-12-17: libres y la consulta del paquete responde 0 con la mora indicada)

Compañía 40 en todas. "Mora" es la fecha de mora que se digita; **HOY** es el día del registro. La fecha de aviso es siempre HOY.

| # | Solicitud | Sucursal | Familia | Mora |
|---|---|---|---|---|
| R1 | 10717527 | 0513 | Retirada, 1 periodo | HOY − 10 días |
| R2 | 11721199 | 0513 | Retirada, 2 periodos | HOY − 45 días |
| R3 | 12033956 | 0513 | Retirada, 4 periodos (recorte) | HOY − 100 días |
| R4 | 11753305 | 0513 | Retirada, 2 periodos | HOY − 45 días |
| R5 | 10146321 | 0513 | Retirada, 1 periodo | HOY − 10 días |
| V1 | 10939576 | 2501 | Riesgo vigente, 1 periodo | HOY − 10 días |
| V2 | 11838721 | 0814 | Riesgo vigente, 2 periodos | HOY − 45 días |
| V3 | 7746665 | 2501 | Riesgo vigente con **desfase de 60 días** | HOY − 10 días |
| M1 | 6071662 | 7610 | Mixta (vigente más recibos, valor del recibo distinto del vigente) | **2026-08-17** (fecha fija) |
| M2 | 11563221 | 0814 | Mixta (vigente más recibos) | **2026-10-15** (fecha fija) |

Las moras de M1 y M2 son fijas porque dependen del inicio del riesgo vigente (2026-09-01 y 2026-11-01). Valen hasta el 2027-02-13; si el registro es después, avisa a la fábrica para elegir otra.

Reservas por si alguna deja de estar libre: retiradas 10717527 y 11721199 ya listadas; vigentes 11117485 (2501), 5866012 (0814). La fábrica confirma antes del día cuáles siguen libres.

## Cómo registrar cada una

Por cada fila de la tabla:

1. Entra a la forma, menú 3.2.5. Compañía 40 y la sucursal de la tabla.
2. Digita el número de **solicitud**, la **fecha de aviso** (HOY) y la **fecha de mora** de la tabla.
3. Acepta los conceptos, periodos, valores y fechas que la forma propone. **No edites nada.** Si la forma rechaza o muestra un mensaje, **anótalo textualmente y no sigas** con esa solicitud.
4. Solo en **V3**: en el campo de días de desfase digita **60** y acepta el valor que la forma calcule para el desfase.
5. Guarda (Ctrl+S).
6. Anota: número de siniestro, hora del guardado (hh:mm:ss), mensajes o avisos que mostró la forma, y una captura de la pantalla con periodos, conceptos y valores antes de guardar.

## Qué entregar

Una tabla con una fila por solicitud: `# | número de siniestro | hora de guardado | mensajes de la forma`, más las capturas. Pásala a la fábrica el mismo día.

## Después (lo hace la fábrica, no tú)

1. La mañana del registro, la fábrica corre la predicción del paquete con ROLLBACK para cada solicitud (`tools/probar_altas_lote.py`, `tools/medir_alta_vigente.py`) y guarda lo que el paquete habría escrito.
2. Con tus números de siniestro compara tabla por tabla lo que escribió la forma contra la predicción (`tools/trazar_exito_controlado.py verificar --solicitud N --sucursal S --mora M --siniestro X --desde 'AAAA-MM-DD HH:MM:SS'`): `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`, `LQDCNES_DTLLE`, `VLRES_LQDCION`, `DDAS_VGNTES_ARRNDMNTOS`, `VLRES_DDAS`.
3. Cada diferencia se clasifica como defecto del paquete, edición del analista, cambio de datos posterior o límite de la fecha del sistema. Los defectos van a una propuesta para la persona aprobadora; no se corrige nada sin ella.
4. Los casos de cálculo pasan a "Ejecutado" solo cuando el valor de la forma coincide con lo que el paquete escribe, o cuando la diferencia está explicada y aprobada.

## Qué pasa con los 10 siniestros

Son reales en DEV: crean deudas, avisos, reserva y filas de bitácora. Al terminar la comparación se **anulan por el flujo normal** (tú o quien indique la persona aprobadora). La fábrica no los anula ni los borra.

## Riesgos y límites

- El registro con la forma escribe en DEV y deja filas autónomas en `CO532_AUD_DIST`; es el comportamiento normal de la forma y se limpia con el borrador del DBA.
- Las pólizas individuales no sirven para esta prueba en DEV (la consulta da 2001 por `FUN_VALIDA_PAGO_PLZA`).
- Si una solicitud resulta ya registrada por otra persona entre la fecha del pedido y el registro, se salta y se usa una reserva.
- Alternativa si no hay acceso a la forma: que negocio entregue, para 3 a 5 solicitudes por familia, el resultado esperado calculado a mano (periodos, fechas desde y hasta, valores mensuales y totales). Sirve el mismo método de comparación.
