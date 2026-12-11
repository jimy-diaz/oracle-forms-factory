# Propuesta D-13: un concepto digitado en el alta no llega a los totales del aviso (1031)

Estado: **aplicada como DA-33** (`jidiaz`, 2026-12-03), con la interpretación "valor digitado = valor mensual", **confirmada** el mismo día por la forma (`DRV_VLOR_AVSDO × VSN_PRDOS`) y por los datos de DEV (ver `decisiones_aprobador.md`, DA-33). Recompilada en DEV a las 14:48:17, `VALID`.
Registro 50/50, API delgada 56/56, `verify` 5 hallazgos (igual a la línea base). El 1031 desapareció, pero la corrección destapó **D-14** (`PROPUESTA_D14_amparo_alta_digitada_2026-12-03.md`).
Nota: la primera versión de la condición (`VSN_VLOR_AVSDO IS NULL`) no se cumplía porque `T_CONCEPTO_CTX` inicia `VSN_*` en 0; se corrigió en la misma DA (`reemplazos_DA-33b.json`).
Hallada por el lote de ramas del 2026-12-03 (`EXITO_CONTROLADO/LOTE_RAMAS`).

## Síntoma

Un alta con `p_conceptos` digitado con valores distintos de cero rechaza con **1031 "No Puede Crear un Siniestro con Valores en Cero" (RN-032)** cuando el concepto es el canon `01` o una recuperación (`RE01`, `RE02`).

| Solicitud | Rama | `p_conceptos` | Esperado | Obtenido |
|---|---|---|---|---|
| 969696963 (suc. 2501) | Nunca asegurada, con dirección | `01\|1\|1000000\|1000000\|\|` | 0 | **1031 RN-032** |
| 11209572 (suc. 513) | Retirada sin estudio | `RE01\|2\|1000000\|0\|\|` | 0 | **1031 RN-032** |

La misma solicitud con carga automática (sin `p_conceptos`) sí registra: 11712225, 11520574, 4616379, 923872 y 6589366 dieron código 0 con `RE01` y `RE02`.

## Causa (lectura del `.pkb`, sin ejecutar nada más)

1. `PRC_ORQ_VALIDAR_CONCEPTOS` (línea ~6870) copia cada concepto de la entrada al contexto y solo llena `DRV_VLOR_AVSDO` y `DRV_VLOR_CNSTTDO` (líneas 6883 y 6884). `VSN_VLOR_AVSDO` y `VSN_VLOR_CNSTTDO` quedan nulos.
2. `PRC_CALCULAR_TOTALES_CONCEPTO` (línea 2640) es la que debería pasar de `DRV_*` a `VSN_*`:
   - Para `RE01` y `RE02` hace `RETURN` antes de calcular (línea ~2652): `VSN_*` queda nulo.
   - Para `01`, la condición `CNCPTO_VLOR <> C_CONCEPTO_CANON` es falsa, así que tampoco calcula. Hay un comentario `-- PENDIENTE: el total del canon 01 en aviso normal lo provee la carga (secciones 2 y 6)`. Con carga automática es cierto; con un concepto digitado, no.
   - Para otros conceptos (por ejemplo `03` o `05`) sí calcula `VSN = DRV * PRDOS`.
3. `PRC_CALCULAR_ACUMULADOS_CONCEPTOS` (línea 2692) suma `VSN_*`: da 0 y 0.
4. `PRC_VALIDAR_VALORES_AVISO` (línea 2351, RN-032) rechaza con 1031.

Por eso el caso de "valores en cero" (4706164, `RE01|1|0|0||`) también da 1031, pero por la misma razón: **ese caso no distingue la regla del defecto**. Con D-13 abierto, ningún `RE01` o `01` digitado puede dar un alta válida.

## Pregunta de negocio

¿El valor avisado que se digita es el **total** del concepto o el **valor por periodo**? El comentario del paquete delgado (`PKG_RGSTRO_SNSTROS_API`) da `01|2|1500000|1500000|2026-10-01|2026-11-30` sin aclararlo. La carga automática deja el total (RE01 = 1.892.000 con 2 periodos en 2026101488), y para los demás conceptos el paquete calcula `DRV * PRDOS`.

## Corrección propuesta (a confirmar con negocio)

En `PRC_CALCULAR_TOTALES_CONCEPTO`, cuando el concepto viene de la entrada y no tiene `VSN_*` (carga digitada, `EXISTE <> 'S'`):
- si el valor digitado es por periodo: `VSN = DRV * PRDOS` también para `01`, `RE01` y `RE02`, quitando el `RETURN` temprano solo para este caso;
- si es el total: `VSN = DRV`.

No cambia la carga automática (esos conceptos ya traen `VSN_*`). Después: recompilar con `--reemplazar`, repetir los casos 4 y 5 del lote (esperado 0), agregar al escenario un caso de camino feliz con concepto digitado y correr los 50 de registro y los 56 de la API delgada.

## Impacto

No afecta a las 5 altas con COMMIT ni a 11178721 (todas por carga automática). Sí impide registrar altas con conceptos digitados de canon o recuperación, que es la rama de las solicitudes nunca aseguradas (DA-31).
