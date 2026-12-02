# Propuesta: llevar al diseño las correcciones manuales del `.pkb`

**Estado:** borrador para la persona aprobadora, 2026-11-26. Aplicarlo cambia `design.json` e **invalida el Gate 2**; hay que reaprobar. Mientras no se aplique, `generate` no se debe ejecutar con `--sobrescribir-manual` sin revisar el resultado con `verify` y `compilar`.

## Qué corrección necesita el diseño y cuáles no

| Corrección manual del 2026-11-25 | ¿Se pierde si se regenera? | Dónde queda resuelta |
|---|---|---|
| Constantes de las secciones 5 y 6 después de los procedimientos (PLS-00103) | No | `generate` las sube al ensamblar (`factory/body_assembly.py`) |
| 5 campos de `T_CONTEXTO` más cortos que su columna | No | `generate` los declara con `%TYPE` al ensamblar (`factory/field_sizes.py`) |
| `C_FORMATO_FECHA_HORA` `VARCHAR2(20)` con un literal de 21 | Puede volver | `verify` lo detecta ("Longitud de constantes") |
| `AMPROS_SNSTROS` con prefijo `ASN_` en lugar de `AMS_` | Probablemente no | Al generar, el diccionario no tenía la tabla (se agregó el 2026-11-20); hoy el brief trae sus columnas. Si vuelve, `verify` lo detecta (control nuevo de columnas con alias) |
| `CLIENTE_RESTRINGIDO` con 8 argumentos sobre la función de 3 | **Sí** | **Necesita este cambio del diseño** |

## Cambio propuesto (`DA-29`, borrador)

En `design.json`, procedimiento `PRC_VALIDAR_CLIENTE_RESTRINGIDO` (sección 3), cambiar en la descripción:

- **Antes:** «Con poliza vigente y novedad distinta de retiro llama ADMSISA.CLIENTE_RESTRINGIDO; resultados '1' y '2' rechazan (DA-08). Excepcion de la rutina: dependencia.»
- **Después:** «Con poliza vigente y novedad distinta de retiro llama PK_TERCEROS.CLIENTE_RESTRINGIDO (8 parametros: tipo e identificacion, esta, tipo de respuesta y mensaje de salida, modulo, operacion e insertar), como la forma en HACER_COMMIT; resultados '1' y '2' rechazan (DA-08). Excepcion de la rutina: dependencia.»

Evidencia:
- La forma llama `PK_TERCEROS.CLIENTE_RESTRINGIDO(:SES.TIPO_IDEN, :SES.NMRO_IDEN, ESTA, TIPO_RES, MENSAJE, :PARAMETER.P_CODIGO_MODULO, :NOVEDADES, 'S')` (`sources/pack/102_program_unit__HACER_COMMIT.pl`, línea 70).
- `ALL_ARGUMENTS` (2026-11-25): `PK_TERCEROS.CLIENTE_RESTRINGIDO` tiene 8 parámetros; la función suelta `ADMSISA.CLIENTE_RESTRINGIDO` tiene 3 (`TIPO_IDEN`, `IDENT`, `ESTA`).
- Ya está en el diccionario de la corrida (`diccionario_resultados_extra.json`, 2026-11-26), así que el brief de `generate` muestra la firma real.

## Pasos si se aprueba

1. Copiar `DA-29` a `decisiones_aprobador.md`.
2. Cambiar la descripción en `design.json` (yo lo hago si lo pides; es un solo texto).
3. `python orchestrator.py ... --fase aprobar-diseno --aprobador "jidiaz"`.
4. El `.pkb` actual no hay que regenerarlo: ya llama a `PK_TERCEROS.CLIENTE_RESTRINGIDO`. El cambio es para que una regeneración futura no repita el error.
