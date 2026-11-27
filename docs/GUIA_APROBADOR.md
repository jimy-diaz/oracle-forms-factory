# Guía del aprobador

Para quien revisa y aprueba lo que produce la fábrica. Cubre el **Gate 1** (catálogo de reglas) y el **Gate 2** (diseño del paquete).

## Qué significa aprobar

- Declaras que el catálogo (Gate 1) o el diseño (Gate 2) es correcto y que la fábrica puede avanzar con él.
- La aprobación se guarda en `gate1.approved.json` o `gate2.approved.json` con tu usuario, la fecha y el hash SHA-256 del archivo aprobado (`rules.json` o `design.json`).
- **Si el archivo cambia después, la aprobación deja de ser vigente** y hay que aprobar otra vez. Esto incluye una corrección de una sola regla.
- `design` exige el Gate 1 vigente. `generate` exige los dos gates vigentes.
- Usa tu usuario real en `--aprobador`. El valor `aprobador-poc` es un placeholder y no cuenta como aprobación humana.

Qué no aprobar: algo que no abriste. Si no puedes revisar una parte, escribe una decisión abierta en `decisiones_aprobador.md` y dilo en el registro de la aprobación.

## Antes de empezar

1. Confirma que el nombre del paquete es el definitivo. La carpeta de la corrida se llama `forma__paquete`; cambiarlo después implica una corrida nueva.
2. Confirma que el alcance (`--alcance`) es el que negocio pidió y qué queda fuera.
3. Abre la carpeta `runs/<FORMA>__<PAQUETE>/`. Los archivos que usarás:

| Archivo | Para qué sirve |
|---|---|
| `rules.md` | Catálogo de reglas legible: orden, RN, modo, tipo, condición, mensaje, origen y confianza |
| `rules.json` | Lo mismo en JSON; es lo que se aprueba |
| `recall.md` | Qué reglas del paquete de referencia o del catálogo RN recuperó la fábrica |
| `REGLAS_CONSOLIDADAS.md` | Reglas por funcionalidad, por tabla y por unidad de código |
| `OPERACIONES_BD.md` | Qué escribe la forma en la base y dónde hace COMMIT o ROLLBACK |
| `INVENTARIO_TABLAS_TRIGGERS.md` | Tablas, columnas y triggers de la forma y de la base |
| `OBJETOS_BD.md` | Qué hacen los triggers y las rutinas de la base que la forma dispara o invoca: qué escriben, qué errores lanzan y quién confirma la transacción |
| `objetos_bd_reglas_propuestas.json` | Reglas implícitas que propone el agente de resumen (solo si corriste `objetos_resumen`); no están en el catálogo |
| `design.md` | Diseño: entrada, tipos, constantes, códigos de resultado, procedimientos, transacción y decisiones abiertas |
| `decisiones_aprobador.md` | Tus decisiones; prevalecen sobre el catálogo y las propuestas del diseño |
| `ajustes_aprobador.json` | Correcciones puntuales de reglas, sin volver a llamar al agente |

Si aún no corriste `inventario` y `diccionario`, hazlo antes del Gate 1: te dan las columnas reales de la base para detectar reglas que inventan columnas.

## Gate 1: catálogo de reglas

### Cómo leer una regla

| Campo | Qué mirar |
|---|---|
| `modo_aplicacion` | `directa`: se implementa como la forma. `adaptada`: se reescribe para el API (mira `regla_api`). `descartada`: no entra al paquete (mira `motivo`) |
| `aplica_a_paquete` | `true` si entra al paquete. Debe ser coherente con el modo |
| `tipo` | `validacion_campo`, `estado`, `calculo`, `persistencia`, `integracion`, `ui`, etc. Una regla `ui` casi nunca aplica |
| `condicion`, `mensaje` | Qué se evalúa y qué se le dice al usuario |
| `tablas` | Tablas que toca. Debe coincidir con `OPERACIONES_BD.md` |
| `fuente` | Líneas del `.fmt` (`fmt:L123-L140`) o del documento (`doc:L45`) donde se apoya |
| `confianza` | `baja` exige que la mires una por una |
| `en_catalogo_doc` | `false` indica que la regla no está en el catálogo RN del documento; puede ser válida (persistencia implícita) o inventada |
| `orden` | Orden de ejecución; debe ser único entre las reglas que aplican |

### Lista de verificación

1. **Cobertura.** Abre `recall.md`.
   - Revisa cada RN faltante: ¿es una regla real, un fragmento mal parseado o una regla que solo existe en el requerimiento?
   - Revisa las "extra": reglas que la fábrica encontró y el paquete de referencia no tiene.
   - Con el perfil funcionalidades, el reporte indica qué RN del documento quedaron sin ninguna regla. Cada una necesita una regla que aplique o un descarte justificado.
2. **Descartes.** Lee el `motivo` de cada regla descartada.
   - "Duplicada de R-xxx": confirma que R-xxx existe y aplica.
   - "Pantalla pura", "navegación", "depuración": confirma que no esconde una consecuencia de negocio, como un mensaje que además bloquea.
   - "Código muerto": confirma que ninguna unidad lo invoca (`INVENTARIO_TABLAS_TRIGGERS.md`, sección de program units).
3. **Confianza baja.** Revisa cada regla con `confianza: baja`. Decide: se mantiene, se corrige o se descarta.
4. **Persistencia.** Por cada tabla que la forma escribe (`OPERACIONES_BD.md`, sección 1), debe haber una regla de persistencia.
   - Los bloques con tabla base se guardan solos al hacer commit, sin que ningún trigger lo escriba. Busca la regla "Commit implícito del bloque X".
   - Compara las columnas de cada regla con `db_dictionary.json`. Los ítems de pantalla no son columnas (por ejemplo `DVA_FCHA_DSDE` no existe en la tabla).
5. **Reglas con efecto sobre otros paquetes.** Si hay paquete hermano, decide quién es dueño de la lógica compartida y que no se implemente dos veces.
6. **Comportamientos defectuosos de la forma.** Si la forma hoy falla o ignora un resultado (por ejemplo una división por cero, o un parámetro OUT que nunca se asigna), decide: replicar el comportamiento actual o corregirlo. Registra la decisión como `DA-xx` con la evidencia.
7. **Orden y unicidad.** `orden` único entre las reglas que aplican, y `rn_propuesto` sin repetidos.
8. **Transacciones.** Revisa en `OPERACIONES_BD.md` dónde la forma hace COMMIT o ROLLBACK. El paquete debe tener un solo punto de commit.
9. **Lógica de la base.** Abre `OBJETOS_BD.md`.
   - Sección 1: ¿algún trigger hace lo que una regla del catálogo también describe (auditoría, recálculo de estado, valores por defecto)? Si el paquete lo repite, descarta la regla con el motivo "lo hace el trigger X" y cita un `DA-xx`.
   - Sección 4: cada COMMIT o ROLLBACK de una rutina externa es una excepción al punto único de commit. Anótala.
   - Sección 5: los errores `RAISE_APPLICATION_ERROR` deben tener un código de resultado en el diseño.
   - Si corriste `objetos_resumen`, revisa `objetos_bd_reglas_propuestas.json`: cada propuesta cita las líneas del código. Acepta solo las que confirmes leyendo el código, e inclúyelas con `ajustes_aprobador.json` o `decisiones_aprobador.md`.

### Cómo corregir sin llamar al agente

Edita `ajustes_aprobador.json`, con el id de la regla como clave y solo los campos que cambian:

```json
{
  "R-G1-035": {
    "modo_aplicacion": "descartada",
    "aplica_a_paquete": false,
    "regla_api": null,
    "motivo": "DA-06: se replica lo que hace hoy la forma; VALIDA_CNCPTO_SIN nunca inserta el concepto de relleno.",
    "rn_propuesto": null,
    "orden": 991035
  }
}
```

Reglas del archivo:
- Los ids deben existir. No puedes cambiar el campo `id`.
- Cita siempre el `DA-xx` en `motivo`.
- Después ejecuta `--fase classify` (regenera `rules.json` y `rules.md`) y luego `--fase recall`.

Escribe en `decisiones_aprobador.md` el razonamiento de cada decisión: `### DA-nn: tema`, qué se decide, por qué y qué evidencia la sustenta.

### Aprobar

```powershell
python orchestrator.py --forma <FORMA> --alcance <ALCANCE> --paquete <PAQUETE> --fase aprobar --aprobador "tu.usuario"
```

Si cambias una regla después, repite `classify`, `recall` y la aprobación.

## Gate 2: diseño

`design.md` es el diseño que va a convertirse en código. Revísalo como si fuera la especificación técnica.

### Lista de verificación

1. **Operaciones públicas.** ¿Son exactamente las que acordó negocio? Todo lo demás debe ser privado. Revisa nombres y firmas: las consume un microservicio.
2. **Entrada (`T_ENTRADA`).** ¿Cada parámetro es obligatorio solo donde corresponde? ¿Los valores por defecto son correctos? El backend solo debería enviar lo necesario.
3. **Códigos de resultado.** ¿Cada código tiene categoría, mensaje saneado (sin datos sensibles) y regla de origen? ¿Ninguna excepción se propaga sin convertirse en un código?
4. **Transacción.** Lee el texto de transacción completo:
   - un solo COMMIT, al final, solo si el resultado no es error;
   - ROLLBACK ante error;
   - ninguna rutina privada hace COMMIT;
   - las rutinas externas que hacen COMMIT por su cuenta están identificadas y documentadas como excepción (por ejemplo `PRC_REINGRESO_SEGURO`).
5. **Procedimientos.** Cada procedimiento debe tener:
   - las reglas que implementa (trazabilidad);
   - las tablas y columnas que toca, sin columnas que no existan en `db_dictionary.json`;
   - sus llamadas (`llama_a`), con rutinas externas que existan y cuyo número de argumentos coincida.
6. **Dependencias externas.** Rutinas de otros paquetes, funciones de la base, DB links. Confirma que existen y que su estado en la base es `VALID`.
7. **Decisiones abiertas.** Cada una necesita respuesta tuya o de negocio. Las que queden sin respuesta se vuelven comentarios `-- PENDIENTE` en el código.
8. **Efectos laterales de los triggers de la base.** Si una tabla tiene triggers de BD habilitados, el paquete no debe duplicar lo que ellos hacen (auditoría, recálculos, sincronización). Compara con `INVENTARIO_TABLAS_TRIGGERS.md`, sección 5.
9. **Tamaño y complejidad.** Procedimientos muy largos o muchas decisiones abiertas son señal de que el catálogo todavía tiene dudas.

### Aprobar

```powershell
python orchestrator.py --forma <FORMA> --alcance <ALCANCE> --paquete <PAQUETE> --fase aprobar-diseno --aprobador "tu.usuario"
```

Si necesitas cambiar el diseño, edita `design.json` o escribe la decisión en `decisiones_aprobador.md` y ejecuta `--fase design --forzar`. En ambos casos el Gate 2 deja de ser vigente y hay que aprobar otra vez. Si hay paquete hermano que lee las firmas de este, rediseña también el hermano.

## Después del Gate 2

`generate` crea el paquete y `verify` lo revisa. Revisa `report.md`:

| Resultado | Qué hacer |
|---|---|
| Hallazgos > 0 | No corrijas el `.pkb` a mano si puedes evitarlo: un `generate` posterior borra el cambio. Corrige el diseño o las decisiones y regenera |
| Advertencias de longitud | Son orientativas (60 líneas); no bloquean |
| "Compilación en Oracle: NO VERIFICADA" | El paquete pasó controles estáticos pero no compila aún. No lo trates como entregable hasta compilar en un esquema de desarrollo |
| Avisos `OBJ-xx` | Controles contra los triggers y rutinas de la base (`objetos_bd`). `OBJ-02` indica un COMMIT o ROLLBACK que la sección de transacción del diseño no menciona; `OBJ-01`, una escritura que un trigger ya hace; `OBJ-06`, un trigger que registra `USER` en vez de la persona; `OBJ-08`, una tabla remota (otra base de datos por DB link) que el diseño o sus triggers escriben, de modo que el `COMMIT` abarca dos bases: nómbrala en la sección de transacción del diseño tras confirmarlo con el DBA. Hoy no bloquean, pero cada uno merece una decisión `DA-xx` |
| Comentarios `-- PENDIENTE` | Cada uno es una decisión abierta sin respuesta. Resuélvelos antes de entregar |

## Errores frecuentes

| Error | Consecuencia | Cómo evitarlo |
|---|---|---|
| Editar `rules.json` o `design.json` a mano después de aprobar | El gate deja de ser vigente | Usa `ajustes_aprobador.json` o `decisiones_aprobador.md` y vuelve a aprobar |
| Aprobar con `aprobador-poc` | No hay aprobación humana real | Usa tu usuario |
| Corregir el `.pkb` a mano | Se pierde en el siguiente `generate` | Corrige el diseño |
| Aprobar un diseño sin revisar el diccionario de la base | Columnas o rutinas que no existen llegan al código | Corre `inventario` y `diccionario` antes del Gate 1 |
| Decidir sin dejar evidencia | La decisión no se puede auditar | Un `DA-xx` por decisión, con la consulta o la regla que la sustenta |
