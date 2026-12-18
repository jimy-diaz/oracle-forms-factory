---
name: factory-decisiones-catalogo
description: Aplica las decisiones de la persona aprobadora que cambian qué se espera de un caso del catálogo de pruebas de un paquete de la fábrica Oracle Forms a PL/SQL, sin tocar design.json ni los gates. Cubre reclasificar el código esperado (ajustes_catalogo.json y el campo reclasificado), aceptar como esperado lo que el paquete devuelve con evidencia (evidencias_exito.json), el estado "Verificado por código" y retirar un hallazgo ya corregido. Explica cómo comprobar antes que el cambio es necesario, cómo aplicarlo sin arrastrar cambios ajenos y qué regenerar después. Úsalo cuando la persona apruebe un punto del pedido al aprobador sobre el catálogo, pida cambiar el código esperado, aceptar un resultado o reclasificar casos.
---

# Decisiones del aprobador sobre el catálogo de casos

Una decisión sobre el catálogo cambia **qué se espera** de un caso, no el código del paquete. Si la decisión pide cambiar el código del paquete, es una corrección (skill `factory-rule-tests`, receta "Aplicar una corrección aprobada"). Los borradores de decisión se preparan con la skill `factory-gate-review`. Esta skill los aplica cuando la persona ya decidió.

## Regla que no se negocia

- La persona aprobadora decide; la fábrica no aprueba. La decisión entra como `DA-xx` en `decisiones_aprobador.md` con su nombre de usuario, la fecha y la frase con que aprobó.
- La numeración DA es **compartida por la forma** desde DA-41. Toma el número siguiente de las dos corridas. Una DA que afecta a una corrida se escribe completa ahí y con una línea de referencia en la otra.
- No edites `design.json` para cambiar un esperado: invalida el Gate 2 y obliga a reaprobar un diseño que no cambió.
- Un caso solo cuenta como ejecutado si se ejecutó en DEV, o si tiene evidencia de un ensayo o COMMIT que pruebe lo que dice el caso.

## Corregir una reclasificación anterior

Si una DA nueva cambia otra vez el esperado de un caso ya reclasificado, como DA-48 sobre DA-42, conserva en `reclasificado.antes` el esperado **original** del catálogo, no el de la DA anterior. Edita la entrada en `ajustes_catalogo.json` con la DA nueva. No vuelvas a llamar a `apply_catalog_adjustments` sobre un `casos_prueba.json` que ya tiene el ajuste viejo, porque guardaría como "antes" el valor intermedio. Ajusta esos casos a mano, con copia previa, y compara con la copia (`git diff --no-index --stat`).

## Antes de aplicar: comprueba que el cambio hace falta

1. **Lee el código.** En el punto 2 del pedido del 2026-12-17, el verificador decía que 22 casos no tenían "rama propia". Leyendo el `.pkb`, 2 sí la tenían en una rutina llamada (`TC-RN-105-B-1`, `TC-RN-210-B-1`). Cambiarles el esperado a 9999 habría quedado mal. Para cada caso, recorre la rutina de la regla, las que llama y sus manejadores, y anota qué código asigna de verdad.
2. **Si la persona puso una condición** ("que no afecte lo que ya hemos construido"), mide el efecto antes de escribir. Guarda una copia de `casos_prueba.json`, `CASOS_PRUEBA.md` y `output/pruebas/` en `%TEMP%`, aplica y compara caso por caso (`id`, orden, cobertura, campos distintos de `esperado`).

## Reclasificar el código esperado (`ajustes_catalogo.json`)

`runs/<corrida>/ajustes_catalogo.json`:

```json
{"descripcion": "...", "casos": {"TC-RN-148-1": {"codigo": 9999, "constante": "C_ERR_INTERNO", "categoria": "INTERNO", "http": 500,
  "da": "DA-42", "motivo": "por qué el paquete devuelve este código"}}}
```

- Lo aplica la fase `pruebas` (`factory/test_cases.py`, `apply_catalog_adjustments`). El caso queda con el esperado nuevo y `reclasificado: {antes, da, motivo}`. La fase falla si el archivo nombra un caso que no existe o le falta un campo.
- **No regeneres todo `casos_prueba.json` si no hace falta.** El 2026-12-17 la fase `pruebas` cambiaba además 7 casos por cambios viejos del diseño (operaciones de `TC-RN-270-1`, `081-1`, `NEW-62-1`...), ajenos a la decisión. En ese caso, restaura la copia y aplica solo los ajustes en el sitio: llama a `apply_catalog_adjustments` sobre los casos cargados y conserva el formato del archivo (`indent=1` y CRLF si el original los usa). `git diff --stat` debe tocar solo esos casos.
- Anota en la DA cuántos casos se ajustaron, a qué código y por qué, cuáles **no** se ajustaron y por qué, y el hallazgo para negocio si el catálogo esperaba un código que el paquete nunca asignó.

## Aceptar como esperado lo que el paquete devuelve, con evidencia

Ejemplo: DA-43, `TC-RN-208-B-1`. El catálogo esperaba 0 y un aumento siempre notifica 1101 (RN-097).

1. Ajusta el esperado con `ajustes_catalogo.json`, como arriba.
2. Registra la evidencia en `evidencias_exito.json` de la corrida (`via` = `commit` o `ensayo`, `archivo` con el resultado y texto sin números de solicitud ni siniestro), con copia `.bak_<fecha>_<DA>`.
3. El caso pasa a ejecutado solo si la evidencia prueba exactamente lo que dice el caso.

## Estado "Verificado por código"

Para casos que esperan una falla de base que no se puede provocar en DEV (DA-41). `tools/verificar_por_codigo.py --run <corrida>` acepta tres caminos: asignación en la rutina de la regla, asignación en una rutina que esa llama, o mapeo por familia solo en casos reclasificados a 9999. Detalle en la skill `factory-guia-qa`. No cuenta como ejecutado.

## Retirar un hallazgo corregido

Cuando una corrección deja un `TC-HALLAZGO-Dn` en su resultado correcto y ese resultado es 0 en una operación que escribe, el escenario no lo admite. Retíralo con `tools/agregar_casos_escenario.py <lote vacío> --corrida <corrida> --quitar <ID> --aplicar`. Comprueba que el JSON reescrito solo perdió ese caso y anota el último resultado en la DA. Las reglas que solo se alcanzaban por el defecto pasan a "inalcanzable" en `tools/clasificar_no_ejecutables.py` (`SPECIFIC` o `SPECIFIC_LIQUIDACION`; una clave repetida pisa a la anterior).

## Después de aplicar, en este orden

1. `tools/clasificar_no_ejecutables.py --run <corrida>` (cada corrida).
2. `tools/verificar_por_codigo.py --run <RG> --run <LQ>`.
3. `tools/clasificar_complejidad.py --run <RG> --run <LQ>` y `tools/clasificar_olas.py --forma <FORMA>`.
4. Guía de la forma, interna y compartible (skill `factory-guia-qa`).
5. Marca el punto como resuelto en `PEDIDOS_DESBLOQUEO/03_DECISIONES_aprobador.md`, con la DA y lo que quedó distinto de la propuesta.
6. `CHANGELOG.md`, `ESTADO.md`, la fase `reglas` de cada corrida (`DETALLE_REGLAS.md` depende de `decisiones_aprobador.md`), `python tests/docs_check.py update` y `check`, y `pytest` solo, en segundo plano.

## Al terminar, informa

Qué casos cambiaron y a qué, cuáles no y por qué, las cifras de la guía antes y después, los hallazgos para negocio y lo que sigue pendiente de decisión. No hagas commit.
