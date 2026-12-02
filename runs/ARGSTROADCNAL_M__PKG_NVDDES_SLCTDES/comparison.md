# Comparación: paquete generado vs existente

| Métrica | Generado | Existente |
|---|---|---|
| Líneas del cuerpo | 2727 | 2881 |
| Procedimientos | 72 | 48 |
| Públicos | 3 | 4 |
| Códigos de resultado | 41 | 37 |
| COMMIT | 2 | 2 |

## Operaciones públicas

- En ambos: 1
- Solo generado (2): PRC_CONSULTAR_LIQUIDACION_NOVEDAD, PRC_VALIDAR_NOVEDAD
- Solo existente (3): PRC_AMPLIACION_CANON, PRC_CONSULTAR_INMOBILIARIA, PRC_TRASLADO

## Tablas que escribe

- En ambos: 9
- Solo generado (1): RCBOS_CJA_NRCION
- Solo existente (3): AUDTRIAS_SLCTDES, DIRECCIONES, RSLTDO_ESTDIO

## Tablas que lee

- En ambos: 12
- Solo generado (5): ESTADO_CTA_RCBOS, FCTRCION_SLCTDES, RCBOS_CJA_NRCION, RELACION_FACTURAS_RCBOS, V_TIPO_INMUEBLE
- Solo existente (12): ANLSTAS, AUDTRIAS_SLCTDES, CDGOS_RSLTDS, CG_REF_CODES, CNCPTOS_IMPSTOS, CNVRSION_TRNDOR, DIVISION_POLITICAS, IMPSTOS, PRMTROS, RSLTDOS_ARRNDTRIOS, RSLTDO_ESTDIO, V_JURIDICOS

## Llamadas a otros paquetes

- En ambos: 6
- Solo generado (5): DBMS_OUTPUT.PUT_LINE, IMPUESTOS.CALCPGOSOL, PK_INTER_TESO_SAI_INT.PROCESADO_SAI, PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO, RECIBOS_A_MORA.NEXT
- Solo existente (6): DBMS_APPLICATION_INFO.SET_CLIENT_INFO, PK_TERCEROS.PRC_VALIDAR_DIRECCION, P_LISTA.NEXT, V_FILAS.NEXT, V_LISTA.NEXT, V_PERMIT.NEXT

## Etiquetas de reglas

- En ambos: 1
- Solo generado (63): RN-001, RN-002, RN-003, RN-004, RN-005, RN-006, RN-007, RN-008, RN-009, RN-010, RN-011, RN-013, RN-016, RN-017, RN-038, RN-039, RN-040, RN-041, RN-042, RN-044, RN-045, RN-NEW-01, RN-NEW-02, RN-NEW-03, RN-NEW-04, RN-NEW-06, RN-NEW-07, RN-NEW-08, RN-NEW-09, RN-NEW-10, RN-NEW-11, RN-NEW-12, RN-NEW-14, RN-NEW-15, RN-NEW-18, RN-NEW-20, RN-NEW-21, RN-NEW-22, RN-NEW-23, RN-NEW-24, RN-NEW-25, RN-NEW-26, RN-NEW-27, RN-NEW-28, RN-NEW-29, RN-NEW-30, RN-NEW-31, RN-NEW-32, RN-NEW-33, RN-NEW-34, RN-NEW-35, RN-NEW-36, RN-NEW-37, RN-NEW-38, RN-NEW-39, RN-NEW-40, RN-NEW-41, RN-NEW-42, RN-NEW-44, RN-NEW-45, RN-NEW-46, RN-NEW-48, RN-NEW-49
- Solo existente (16): RN-01, RN-02, RN-03, RN-04, RN-06, RN-13, RN-16, RN-17, RN-20, RN-20-LMI, RN-38, RN-39, RN-40, RN-41, RN-42, RN-44

## Números de código de resultado

- En ambos: 23
- Solo generado (18): 1006, 1016, 1101, 1102, 200, 2002, 2003, 2004, 3002, 3003, 3004, 3005, 3006, 3007, 3008, 3009, 3010, 4
- Solo existente (14): 1001, 1023, 1024, 1025, 1026, 1027, 1028, 1029, 1030, 1031, 2, 3, 483, 999


---

# Lectura de la comparación (revisión manual, 2026-11-13)

Las etiquetas RN no son comparables tal cual: el generado usa `RN-001`/`RN-NEW-xx` y el existente `RN-01`.
Comparando por número, las reglas de la forma coinciden; las diferencias reales son estas.

## Diferencias que vienen de reglas no entregadas a la fábrica (requerimientos)
- Cobro: el existente aplica por defecto un descuento DES por el valor del estudio (`C_DESCONTAR_LIQUIDACION = 'S'`,
  liquidación 0, sin recibo ni cobro). El generado liquida y cobra normal.
- Operaciones públicas: el existente expone `PRC_AMPLIACION_CANON`, `PRC_TRASLADO` y `PRC_CONSULTAR_INMOBILIARIA`;
  el generado expone `PRC_VALIDAR_NOVEDAD`, `PRC_EJECUTAR_NOVEDAD` y `PRC_CONSULTAR_LIQUIDACION_NOVEDAD`.
- Aplazamientos y resultados (190/191/189, `RSLTDO_ESTDIO`), límite de traslados, vigencia de 3 meses,
  estudio aprobado, brokers e inmobiliaria 483, escritura de `DIRECCIONES` y `AUDTRIAS_SLCTDES`: solo en el existente.

## Diferencias que son de la fábrica
- **Dependencia posiblemente inexistente en BD:** el generado llama a `IMPUESTOS.CALCPGOSOL`. `IMPUESTOS` es un
  program unit interno de la forma (no se encontró como paquete de BD; no se pudo confirmar por falta de conexión).
  El existente no lo usa: calcula el IVA con `PKG_OPERACION.FUN_VALOR_IVA` y consulta `IMPSTOS`.
- **Fuente del IVA del estudio:** la forma lo toma de `P_IMPUESTOS` (configuración de `IMPSTOS`). El generado lo toma de
  `PKG_OPERACION.FUN_VALOR_IVA` (decisión D-07). El existente respeta la forma (`IMPSTOS`).
- **Entrada de la API:** el generado exige oficina, agencia, concepto de tesorería, identificación y actividad en
  `T_ENTRADA` (decisión D-20). El existente las deriva por consulta (`PRMTROS`, `CNVRSION_TRNDOR`, `CG_REF_CODES`,
  arrendatario principal).
- **Log:** el generado usa `DBMS_OUTPUT`; el existente `DBMS_APPLICATION_INFO`.
- **Solo en el generado:** limpia `RCBOS_CJA_NRCION` y lee `ESTADO_CTA_RCBOS`, `FCTRCION_SLCTDES` y
  `RELACION_FACTURAS_RCBOS` (verificación de recibos y facturación mensual de la forma).

## Sin verificar
- Existencia de objetos referenciados en BD: la consulta falló con ORA-12170 (sin conectividad al servidor).
- Compilación y ejecución de ambos paquetes.
