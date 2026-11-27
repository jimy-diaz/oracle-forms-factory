# Complemento del clasificador: trabajo por lotes

Este complemento aplica cuando el catálogo es grande y varios clasificadores trabajan a la vez, cada uno con un lote
de reglas. Todo lo que dicen `classify.md` y el complemento del perfil sigue vigente; esto solo cambia el alcance de
lo que escribes y tres detalles de numeración.

## Qué lees y qué escribes
- Lee `rules_raw.json` COMPLETO, no solo tus reglas: necesitas ver el catálogo entero para detectar duplicados,
  reglas que se contradicen y reglas del requerimiento que dicen `REEMPLAZA <id>`.
- Clasifica y escribe SOLO las reglas de tu lote (los ids están en el prompt). Una regla que no es tuya la clasifica
  otro lote: no la escribas, aunque sea duplicada de una tuya.
- Duplicadas entre lotes: entre dos reglas duplicadas se conserva SIEMPRE la de id menor en el orden del catálogo
  crudo. Si la tuya es la de id menor, déjala aplicando; si es la de id mayor, déjala con `aplica_a_paquete: false` y
  `motivo: "duplicada de <id menor>"`. Así dos lotes nunca descartan la misma pareja a la vez. Si dudas de que sean
  duplicadas, conserva ambas y deja en `motivo` el id de la otra.
- Si una regla de OTRO lote dice `REEMPLAZA <id de una regla tuya>`, tu regla queda `descartada` con
  `motivo: "reemplazada por <id>"`. Si el reemplazo es parcial (por ejemplo "para AC"), no la descartes y dilo en `motivo`.

## Numeración
- `rn_propuesto`: reutiliza `doc_rn` cuando exista, igual que siempre. Para una regla que aplica y no tiene `doc_rn`,
  usa `RN-NEW-L<lote>-NN` con tu número de lote y NN desde 01 (por ejemplo `RN-NEW-L2-01`). El código las renumera
  después en una sola secuencia.
- `orden`: entero desde 1 dentro de tu lote, con el mismo criterio de siempre (precondiciones, validaciones,
  cálculos, persistencia, integraciones, cierre). Las reglas de tu lote que no aplican van al final de tu lote.
  El código combina los lotes después: no intentes numerar el catálogo completo.
- Si dos reglas tuyas comparten `doc_rn`, sigue agregando el sufijo a cada una, como indica `classify.md`.

## Salida
Igual que siempre: una lista JSON con un objeto por cada regla de tu lote (`id`, `modo_aplicacion`,
`aplica_a_paquete`, `regla_api`, `motivo`, `rn_propuesto`, `orden`) y nada más. Al terminar, relee el archivo y verifica
que sea JSON válido y que estén todos los ids de tu lote y ninguno ajeno.
