---
inclusion: always
name: documentacion-al-dia
description: Mantiene al día la documentación de oracle-forms-factory. Usar al cambiar código de factory/, orchestrator.py, artefactos de una corrida (rules.json, design.json, db_dictionary.json, objetos_bd.json) o al cerrar una tarea.
---

# Documentación al día (oracle-forms-factory)

La documentación de este repositorio se desactualiza cuando cambia el código o una corrida y nadie la regenera. Esta regla dice qué actualizar y cómo comprobarlo.

## Antes de terminar cualquier tarea que cambie código o corridas

1. Ejecuta `python tests/docs_check.py check`.
2. Si informa problemas, corrígelos según la tabla de abajo y repite hasta que diga "Documentación al día", o explica al usuario por qué un problema queda abierto.
3. Ejecuta `python tests/docs_check.py update` para refrescar el bloque "Cifras medidas" de `ESTADO.md`. Ese bloque no se edita a mano.

## Qué actualizar según lo que cambió

| Cambió | Actualiza |
|---|---|
| Código en `factory/` o `orchestrator.py` (fase, flag, módulo, control) | `README.md` (fases, estructura, flags), `CHANGELOG.md` en `[No publicado]` (en español, categorías de `rule-changelog-standard`) y la fila correspondiente de "Estado de la fábrica" en `ESTADO.md` |
| Resultado de una corrida (gate aprobado, diseño regenerado, `verify`, diccionario) | La sección de esa corrida en `ESTADO.md` (a mano) y `python tests/baseline.py snapshot --run <corrida>` si el cambio es intencional |
| Un documento generado más viejo que sus entradas | Regenéralo con el comando que imprime `docs_check` (fases deterministas: `inventario`, `objetos_bd`, `reglas`, `preguntas`, `resumen`, `tablero`). No lo edites a mano |
| Número de pruebas | Lo mide `docs_check update`; no lo escribas a mano |

## Qué no se edita

- `PLAN_IRGSTROSNSTROS.md` y `REVISION_GATE1_IRGSTROSNSTROS.md` son históricos: conservan su encabezado "Documento histórico" y su contenido.
- `decisiones_aprobador.md` y los `gate*.approved.json` son de la persona aprobadora. Los borradores van en archivos `PROPUESTA_*` o `BORRADOR_*`.
- `CONTINUAR.md` solo apunta a `ESTADO.md` y `README.md`: no copies estado ahí.

## Reglas de fondo

- Una sola fuente por dato: el estado vive en `ESTADO.md`, el cómo en `README.md`, el cuándo en `CHANGELOG.md`.
- Las cifras salen de los artefactos, no de la memoria. Si no puedes medirlas, escribe que no están verificadas.
- Una fase de agente (`design`, `generate`, `classify`) cambia artefactos e invalida gates: no la ejecutes solo para refrescar documentos. Los documentos generados se refrescan con las fases deterministas.
- No hagas commit ni push sin autorización explícita.
