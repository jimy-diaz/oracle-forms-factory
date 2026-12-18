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

### Atajo y lecciones (forma nueva, IDVLCIONCNTRTOS)

- `python -X utf8 tools/preparar_revision_gate1.py --run runs/<FORMA>__<PAQUETE>` hace los pasos 1 a 5 que salen de `rules.json`: cifras, baja confianza, hallazgos que la fábrica marcó en `motivo`, estados usados, descartes con cita rota, tablas ausentes de `OPERACIONES_BD.md` y si faltan `diccionario` y `objetos_bd`. Escribe `PREPARACION_GATE1.md`. Después redacta `BORRADOR_decisiones_gate1.md` (no `decisiones_aprobador.md`, que es de la persona).
- **Códigos de estado:** no confíes en la documentación funcional. Consulta `CG_REF_CODES` (dominios `ESTADO_SINIESTRO` y `ESTADO_SINIESPAGO`) con `oracle-sai::query`. En SAI: 03 Terminado, 04 Desistido, 05 Desocupado, 06 Anulado, 09 Objetado. La documentación de IDVLCIONCNTRTOS llamaba "terminados/desistidos" a 06 y 09. Una rama que usa un código que el WHERE ya excluye es inalcanzable.
- **Defectos típicos de Forms:** un `MOSTRAR_MENSAJE(..., TRUE)` dentro de un bloque con `WHEN OTHERS` queda atrapado y el usuario ve el mensaje genérico. Busca esto en las reglas con "Hallazgo" en `motivo`.
- **Reglas deducidas:** una regla `confianza: baja` que dice "se deduce de los ítems" (un INSERT que la forma no hace) suele ser el trabajo de una rutina de la base; contrástala con `OBJETOS_BD.md` antes de aceptarla.
- **Agentes largos:** `--fase todas` tarda varios minutos. Lánzala con `control_pwsh_process` y revisa la salida; la herramienta de comandos corta a los 2 minutos y deja un `KeyboardInterrupt`. Si falla con "sesión de Kiro CLI vencida", la persona ejecuta `kiro-cli login`. Si falla con `PermissionError` al abrir un log, reintenta (era un proceso anterior que aún soltaba el archivo).
- **Semillas de `locate`:** el aviso "semillas sin coincidencia" en una forma nueva es normal (vienen de otra forma); lo que importa es la cobertura de `recall.md`.

## Gate 2: diseño

1. Lee `design.md`, incluida la sección «Verificación previa al Gate 2». Si tiene hallazgos, esos van primero: la persona debe corregir (`--fase design --forzar`) o aceptar con motivo.
2. Operaciones públicas contra la decisión que las lista; `T_ENTRADA` (obligatoriedad y defaults); códigos de resultado con categoría y regla de origen.
3. Texto de `transaccion`: un solo COMMIT, ROLLBACK ante error, y las rutinas externas que confirman por su cuenta (`OBJETOS_BD.md`, sección 4).
4. Decisiones abiertas: cuáles bloquean y cuáles pueden quedar como `-- PENDIENTE`.
5. Triggers de base de datos habilitados sobre las tablas que el paquete escribe: que el diseño no duplique lo que ya hacen.

## Borradores de decisiones

Formato de `decisiones_aprobador.md`: `### DA-nn: tema`, qué se decide, por qué y qué evidencia la sustenta (consulta, regla, línea de código). Márcalos «BORRADOR para la persona aprobadora». Para ajustes de reglas, propón el bloque JSON de `ajustes_aprobador.json` con el `DA-xx` citado en `motivo`. Desde DA-41 la numeración DA es compartida por las corridas de la forma: toma el número siguiente de todas. Cuando la persona apruebe un cambio del **esperado de un caso** (reclasificar un código, aceptar un resultado, verificado por código, retirar un hallazgo), aplícalo con la skill `factory-decisiones-catalogo`, no editando `design.json`.

## Cierre

Termina con: qué revisaste, qué no pudiste revisar y por qué, y qué debe decidir la persona antes de aprobar.
