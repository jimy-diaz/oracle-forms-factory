---
name: factory-gate-review
description: Prepara la revisión de un gate de la fábrica Oracle Forms a PL/SQL (Gate 1, catálogo de reglas; Gate 2, diseño del paquete). Reúne los hallazgos objetivos, prioriza lo que la persona aprobadora debe mirar y redacta borradores de decisiones DA-xx. Nunca aprueba. Úsalo cuando alguien vaya a revisar rules.md, recall.md, design.md u OBJETOS_BD.md, o pida ayuda para decidir.
always: false
triggers: revisar gate, gate 1, gate 2, aprobar reglas, aprobar diseño, guía del aprobador, decisiones del aprobador, preparar revisión
---
# factory-gate-review

Prepara la revisión; la decisión es de la persona. La guía completa de la persona aprobadora está en `docs/GUIA_APROBADOR.md`: léela antes de empezar y no la repitas.

## Regla que no se negocia

**No ejecutes `--fase aprobar` ni `--fase aprobar-diseno`, ni uses `--aceptar-hallazgos`, ni escribas el nombre de otra persona en `--aprobador`.** Aprobar es un acto humano atado al hash del artefacto. Entrega la preparación y detente. Tampoco edites `rules.json` ni `design.json`: las correcciones van en `ajustes_aprobador.json` o `decisiones_aprobador.md`, y las escribe la persona o las propones tú como borrador.

## Gate 1: catálogo

1. Comprueba que existen `rules.md`, `recall.md`, `OPERACIONES_BD.md` y `OBJETOS_BD.md` (si faltan, di qué fase los produce).
2. Calcula con Python sobre `rules.json`: reglas que aplican, descartadas, `confianza: baja`, `en_catalogo_doc: false`, `rn_propuesto` repetidos.
3. Si existe `classification_avisos.md`, tradúcelo en preguntas concretas (reemplazos que quizá son parciales).
4. De `recall.md`: RN sin ninguna regla y RN extra.
5. Contrasta las tablas de las reglas de persistencia con `OPERACIONES_BD.md` y las columnas con `db_dictionary.json`.
6. Entrega: lista priorizada de qué mirar (primero baja confianza y descartes con motivo débil), con el id de cada regla y el archivo donde verla.

## Gate 2: diseño

1. Lee `design.md`, incluida la sección «Verificación previa al Gate 2». Si tiene hallazgos, esos van primero: la persona debe corregir (`--fase design --forzar`) o aceptar con motivo.
2. Operaciones públicas contra la decisión que las lista; `T_ENTRADA` (obligatoriedad y defaults); códigos de resultado con categoría y regla de origen.
3. Texto de `transaccion`: un solo COMMIT, ROLLBACK ante error, y las rutinas externas que confirman por su cuenta (`OBJETOS_BD.md`, sección 4).
4. Decisiones abiertas: cuáles bloquean y cuáles pueden quedar como `-- PENDIENTE`.
5. Triggers de base de datos habilitados sobre las tablas que el paquete escribe: que el diseño no duplique lo que ya hacen.

## Borradores de decisiones

Formato de `decisiones_aprobador.md`: `### DA-nn: tema`, qué se decide, por qué y qué evidencia la sustenta (consulta, regla, línea de código). Márcalos «BORRADOR para la persona aprobadora». Para ajustes de reglas, propón el bloque JSON de `ajustes_aprobador.json` con el `DA-xx` citado en `motivo`.

## Cierre

Termina con: qué revisaste, qué no pudiste revisar y por qué, y qué debe decidir la persona antes de aprobar.
