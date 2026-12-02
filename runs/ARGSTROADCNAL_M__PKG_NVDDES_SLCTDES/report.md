# Reporte de verificación: PKG_NVDDES_SLCTDES

Procedimientos en el diseño: 69. Hallazgos: 0.

| Comprobación | Hallazgos | Estado |
|---|---|---|
| Estructura | 0 | OK |
| Dependencias | 0 | OK |
| Cobertura de escritura | 0 | OK |
| Campos de contexto y entrada | 0 | OK |
| Trazabilidad | 0 | OK |
| Granularidad | 0 | OK |
| Orden de definición | 0 | OK |
| Longitud de constantes | 0 | OK |
| Orden de declaración | 0 | OK |
| Tamaño de campos | 0 | OK |
| Transacción | 0 | OK |
| Estilo y seguridad | 0 | OK |
| Existencia en base de datos | 0 | OK |
| Sondeo de consultas en la base | 0 | OK |
| Compilación en Oracle | - | NO VERIFICADA (ejecuta la fase compilar) |

## Advertencias (no bloquean)

- PRC_INSERTAR_RESULTADO_NUEVO: 116 líneas (orientativo: máximo 60)
- PRC_INSERTAR_CONCEPTOS_RECIBO: 61 líneas (orientativo: máximo 60)
- PRC_REGISTRAR_FACTURACION_MENSUAL: 67 líneas (orientativo: máximo 60)
- OBJ-01 duplica_trigger: el diseño escribe RCBOS_CJA (reglas Q-051, R-055, R-067) y el trigger TRG_ACTUALIZA_SCRSL de DTLLES_RCBOS_CJA también la escribe; confirma que no se duplica el registro
- OBJ-03 columna_sobrescrita: el trigger ACTUALIZA_PGO reasigna SES_DEUDA de SLCTDES_ESTDIOS, que el paquete también actualiza
- OBJ-06 usa_user: ACTUALIZA_PGO (SLCTDES_ESTDIOS), TRG_DESTINO_TIPO (SLCTDES_ESTDIOS), TRG_DIRECCIONES (DIRECCIONES) registran USER o SYS_CONTEXT('USERENV'); la auditoría llevará la cuenta de conexión

