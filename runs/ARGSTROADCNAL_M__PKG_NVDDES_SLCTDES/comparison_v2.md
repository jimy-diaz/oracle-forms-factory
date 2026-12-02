# Comparación: paquete generado vs existente

| Métrica | Generado | Existente |
|---|---|---|
| Líneas del cuerpo | 2281 | 2881 |
| Procedimientos | 55 | 48 |
| Públicos | 3 | 4 |
| Códigos de resultado | 38 | 37 |
| COMMIT | 1 | 2 |

## Operaciones públicas

- En ambos: 1
- Solo generado (2): PRC_CONSULTAR_VALORES, PRC_VALIDAR_NOVEDAD
- Solo existente (3): PRC_AMPLIACION_CANON, PRC_CONSULTAR_INMOBILIARIA, PRC_TRASLADO

## Tablas que escribe

- En ambos: 9
- Solo generado (1): RCBOS_CJA_NRCION
- Solo existente (3): AUDTRIAS_SLCTDES, DIRECCIONES, RSLTDO_ESTDIO

## Tablas que lee

- En ambos: 17
- Solo generado (5): ESTADO_CTA_RCBOS, FCTRCION_SLCTDES, RCBOS_CJA_NRCION, RELACION_FACTURAS_RCBOS, V_TIPO_INMUEBLE
- Solo existente (7): ANLSTAS, AUDTRIAS_SLCTDES, CDGOS_RSLTDS, DIVISION_POLITICAS, RSLTDOS_ARRNDTRIOS, RSLTDO_ESTDIO, V_JURIDICOS

## Llamadas a otros paquetes

- En ambos: 7
- Solo generado (3): PK_INTER_TESO_SAI_INT.PROCESADO_SAI, PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO, RECIBOS_MORA.NEXT
- Solo existente (5): PK_TERCEROS.PRC_VALIDAR_DIRECCION, P_LISTA.NEXT, V_FILAS.NEXT, V_LISTA.NEXT, V_PERMIT.NEXT

## Etiquetas de reglas

- En ambos: 1
- Solo generado (63): RN-001, RN-002, RN-003, RN-004, RN-005, RN-006, RN-007, RN-008, RN-009, RN-010, RN-011, RN-013, RN-016, RN-017, RN-038, RN-039, RN-040, RN-041, RN-042, RN-044, RN-045, RN-NEW-01, RN-NEW-02, RN-NEW-03, RN-NEW-04, RN-NEW-06, RN-NEW-07, RN-NEW-08, RN-NEW-09, RN-NEW-10, RN-NEW-11, RN-NEW-12, RN-NEW-14, RN-NEW-15, RN-NEW-18, RN-NEW-20, RN-NEW-21, RN-NEW-22, RN-NEW-23, RN-NEW-24, RN-NEW-25, RN-NEW-26, RN-NEW-27, RN-NEW-28, RN-NEW-29, RN-NEW-30, RN-NEW-31, RN-NEW-32, RN-NEW-33, RN-NEW-34, RN-NEW-35, RN-NEW-36, RN-NEW-37, RN-NEW-38, RN-NEW-39, RN-NEW-40, RN-NEW-41, RN-NEW-42, RN-NEW-44, RN-NEW-45, RN-NEW-46, RN-NEW-48, RN-NEW-49
- Solo existente (16): RN-01, RN-02, RN-03, RN-04, RN-06, RN-13, RN-16, RN-17, RN-20, RN-20-LMI, RN-38, RN-39, RN-40, RN-41, RN-42, RN-44

## Números de código de resultado

- En ambos: 26
- Solo generado (12): 1006, 1016, 1301, 1302, 200, 2002, 2003, 2004, 3002, 3003, 3004, 4
- Solo existente (11): 1025, 1026, 1027, 1028, 1029, 1030, 1031, 2, 3, 483, 999

