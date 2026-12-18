# Reporte de verificación: PKG_LQDCN_SNSTROS

Procedimientos en el diseño: 82. Hallazgos: 1.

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
| Transacción | 1 | FALLA |
| Estilo y seguridad | 0 | OK |
| Llamadas a paquetes hermanos | 0 | OK |
| Existencia en base de datos | 0 | OK |
| No verificable | 2 | NO VERIFICADO (ver sección al final) |
| Compilación en Oracle | - | VALID (2026-12-18, host 10.1.2.76) |

## Advertencias (no bloquean)

- PRC_VALIDAR_ENTRADA: 83 líneas (orientativo: máximo 60)
- PRC_APLICAR_TARIFA_PERIODO: 77 líneas (orientativo: máximo 60)
- PRC_REGISTRAR_NOVEDAD_AUMENTO: 68 líneas (orientativo: máximo 60)
- PRC_INSERTAR_LIQUIDACION: 70 líneas (orientativo: máximo 60)
- PRC_CORREGIR_LIQUIDACIONES: 68 líneas (orientativo: máximo 60)
- Sondeo de consultas en la base NO ejecutado (fases sondeo y resultados del MCP)
- OBJ-06 usa_user: AUD_AMNTOS_SNSTROS (AMNTOS_SNSTROS), TRG_HSTRCO_VLRES (VLRES_SNSTROS), TRI_ACT_LIQUI (VLRES_LQDCION), TRI_DDCNES_ATMTCAS (VLRES_LQDCION), TR_AUD_ACTLZCION (LQDCNES_DTLLE), TR_LQD_FCHA (LQDCNES) registran USER o SYS_CONTEXT('USERENV'); la auditoría llevará la cuenta de conexión

## Transacción

- PRC_FINALIZAR_TRANSACCION: hace COMMIT fuera de las secciones 6 y 7

## Ediciones manuales (no bloquean)

- PKG_LQDCN_SNSTROS.pks tiene correcciones hechas a mano
- PKG_LQDCN_SNSTROS.pkb tiene correcciones hechas a mano: 46 líneas agregadas y 38 quitadas respecto de lo generado
- Esas correcciones no están en el diseño ni en las partes de output/parts: `generate` las perdería. El diff está en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\IRGSTROSNSTROS__PKG_LQDCN_SNSTROS\output\correcciones_manuales.diff. Llévalas al diseño o a decisiones_aprobador.md, o confirma con --sobrescribir-manual (se respalda antes)

## No verificable

El análisis no pudo comprobar esto; no cuenta como aprobado.

- PKG_OPERACION.FUN_DESTINO_SOLICITUD: sin firma en db_dictionary.json; no se comprobaron cantidad, nombres ni modos de los argumentos
- PKG_OPERACION.FUN_DIVISION_DIRECCION: sin firma en db_dictionary.json; no se comprobaron cantidad, nombres ni modos de los argumentos

