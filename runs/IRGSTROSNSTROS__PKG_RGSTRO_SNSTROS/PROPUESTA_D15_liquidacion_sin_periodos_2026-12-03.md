# Propuesta D-15: el alta con un canon o cuota digitados llama a liquidación sin periodos (1305 RN-174-B)

Estado: **aplicada como DA-35** (`jidiaz`, 2026-12-03: "registremos el canon digitado sin liquidación como indica la forma"). Recompilada en DEV a las 15:19:07, `VALID`.
Registro 50/50, API delgada 56/56, `verify` 5. 969696963 con `01` digitado registra (0, sin liquidación). La pregunta de negocio quedó resuelta por esa decisión.
Sin advertencia nueva: la traza queda en `CLIENT_INFO` (`LIQ_ALTA: sin periodos`). Destapada al corregir D-14 (DA-34) el 2026-12-03.

## Síntoma

Solicitud 969696963 (estudiada, nunca asegurada), alta con `p_conceptos = 01|1|1000000|1000000||` y dirección: **1305 "Error en la generación de la liquidación" (RN-174-B)**.
`CLIENT_INFO`: `LIQ_ALTA: rechazo 1001`. Con el mismo cambio, la solicitud 11209572 con `RE01` digitado ya registra (código 0): `RE01` no se liquida.

## Causa

- `PRC_INVOCAR_LIQUIDACION_ALTA` (sección 5) llama siempre a `PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION` para un concepto `01` o `02`.
- Liquidación exige al menos un periodo completo (`P_FCHA_DSDE1`, `P_FCHA_HSTA1`, `P_VLOR1`, `P_DIAS1`) y devuelve 1001 "Debe informar al menos un periodo completo".
- Esos periodos los llena la **carga automática** desde el riesgo vigente o de recibos. Un concepto digitado no los trae, y en esta rama no hay riesgo del cual sacarlos.
- **La forma no falla aquí:** en el `POST-INSERT` de `VSN` (`IRGSTROSNSTROS_CLEAN.fmt`, líneas ~14280 a 14320) solo liquida
  `IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0`; sin periodo, no inserta liquidación y el siniestro se graba.

## Corrección propuesta

En `PRC_INVOCAR_LIQUIDACION_ALTA`, igual que la forma: si el concepto no tiene un periodo con fecha desde y valor (`FCHA_DSDE1` nula o `VLOR1` no positivo, y lo mismo para el periodo 2), no llamar a liquidación y seguir sin error.
Opcional: registrar una advertencia (5xxx) "Siniestro sin liquidación: el concepto no tiene periodos" para que el operador lo vea.

Después: recompilar, repetir el caso de 969696963 (esperado 0), y correr registro (50), API delgada (56) y `verify`.

## Pregunta de negocio

¿Es válido registrar un canon `01` digitado en una solicitud nunca asegurada sin liquidación (como hace la forma), o la liquidación de esos casos se hace después en otro proceso?
