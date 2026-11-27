---
name: oracle-dictionary-runner
description: Ejecuta los pasos manuales de diccionario de la fábrica Oracle Forms a PL/SQL (pasos 2 a 4 de la receta del README). Corre las consultas de diccionario_consultas.json con el MCP oracle-sai en solo lectura, guarda las filas en diccionario_resultados.json y regenera db_dictionary.json. Úsalo cuando haya que construir o completar el diccionario de una corrida, o repetirlo con las tablas pendientes de objetos_bd.
always: false
triggers: diccionario, db_dictionary, diccionario_consultas, diccionario_resultados, tablas pendientes, columnas de la base, objetos_bd_pendientes
---
# oracle-dictionary-runner

Automatiza lo que la receta del README hace a mano. Usa el MCP `oracle-sai` (solo lectura, esquema ADMSISA). La base se consulta con `SELECT`; no hay escritura ni DDL.

## Pasos

0. **Antes de empezar, ejecuta `--fase inventario`.** Es el paso 1 de la receta del README y es el que lista las tablas que toca la forma; sin él el diccionario queda sin esas tablas y `objetos_bd` deja triggers en `DESCONOCIDO`.
1. **Genera las consultas.** `python orchestrator.py --forma <F> --alcance <A> --paquete <P> --fase diccionario` escribe `runs/<F>__<P>/diccionario_consultas.json` la primera vez. Si ya existe `diccionario_resultados.json`, la fase arma el diccionario y, en vez de repetirlo todo, deja en `diccionario_consultas_extra.json` solo las consultas de las tablas que aún faltan (vacío si no falta nada).
1b. **Reutiliza lo que ya se consultó.** Si hay otra corrida del mismo esquema con su diccionario hecho, agrega `--reusar-diccionario <corrida>`: la fase toma de ella las filas de las tablas que faltan (columnas, triggers y sinónimos remotos) y solo deja por consultar lo que esa corrida tampoco tenía. Es lo más barato y evita copiar filas a mano. La fase registra el origen en `diccionario_reutilizado.json`.
2. **Ejecuta cada consulta** con `oracle-sai::query`, una por una, tal como está en `sql`. No las modifiques ni agregues otras. El MCP devuelve como máximo 500 filas; si una consulta llega al tope, divídela por tablas (mismo `SELECT` con menos nombres en el `IN`) y une las filas.
3. **Guarda los resultados** agrupados por el `tipo` de cada consulta, con las columnas como claves del objeto. La primera vez, en `diccionario_resultados.json`; en las rondas siguientes, en `diccionario_resultados_extra.json` (la fase lo fusiona sin duplicar filas, así que repetirla es seguro). **Incluye siempre la clave `triggers`, aunque esté vacía.** Si el archivo trae varias corridas pendientes, usa un solo archivo de registro y reparte a cada corrida solo lo que necesita:

```json
{
  "columnas":   [{"TABLE_NAME": "...", "COLS": "A!,B,C"}],
  "triggers":   [{"TABLE_NAME": "...", "TRIGGER_NAME": "...", "TRIGGERING_EVENT": "...", "TRIGGER_TYPE": "...", "STATUS": "..."}],
  "argumentos": [{"PACKAGE_NAME": "...", "OBJECT_NAME": "...", "OVERLOAD": "0", "NARGS": 3, "RET": null, "ARGS": "..."}],
  "secuencias": [{"SEQUENCE_NAME": "..."}],
  "sinonimos":  [{"OWNER": "...", "SYNONYM_NAME": "...", "TABLE_OWNER": "...", "TABLE_NAME": "...", "DB_LINK": null}]
}
```

4. **Arma el diccionario.** Repite `--fase diccionario`: escribe `db_dictionary.json` y vuelve a calcular lo que falta.
5. **Contrasta lo copiado.** Copiar filas a mano puede introducir erratas, y también puede omitir tablas: `python tests/check_dictionary_vs_ddl.py <F>__<P>` compara cada tabla con su DDL en el repositorio de la base. Una errata probable se corrige; una diferencia real (columna solo en la base) es normal cuando el repositorio está desactualizado. **Cuenta además las tablas:** las del resultado más las remotas deben ser las que pidió la consulta (una tabla que falta no la detecta la comparación con los DDL). Para los triggers, todo nombre debe existir en `Triggers\` del repositorio, salvo los de auditoría autogenerados (`TRUPDSA_*`, `TRDELSA_*`, `TRINSSA_*`), que están `DISABLED` y no tienen archivo.
6. **Pendientes.** Si luego corres `--fase objetos_bd` y `objetos_bd_pendientes.json` trae `tablas_sin_diccionario`, repite los pasos 1 a 4 y vuelve a correr `objetos_bd`.

## Tablas que no vuelven en el resultado

Una tabla que la consulta de columnas no devuelve puede ser un sinónimo. La consulta `sinonimos` lo comprueba. Si el sinónimo tiene `DB_LINK`, la tabla vive en **otra base de datos**: el diccionario la guarda en `remotas` y no se vuelve a pedir. **No consultes esa base a través del enlace** (`ALL_TAB_COLUMNS@enlace`): es otro sistema y requiere autorización explícita. Dile a la persona que esa tabla es remota, porque un trigger que la escribe hace que la transacción toque dos bases.

## Estado de objetos (opcional)

`objetos_bd_consultas.json` trae las consultas de estado (`VALID` o `INVALID`) y de fuentes ausentes del repositorio. Guarda las filas en `objetos_bd_resultados.json` como `{"estados": [...], "fuentes": {"TRIGGER:NOMBRE": "texto"}}` y repite `--fase objetos_bd`.

## Reglas

- Solo `SELECT` sobre el diccionario de Oracle; ninguna consulta de datos de negocio.
- No pegues en el diccionario filas que no vengan de la consulta.
- Si una consulta falla, no inventes el resultado: informa cuál falló y por qué.
- Al terminar, informa tablas y rutinas encontradas frente a las pedidas, y las que faltaron.
