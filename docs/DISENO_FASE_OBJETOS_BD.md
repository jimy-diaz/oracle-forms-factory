# Diseño de la fase `objetos_bd`: triggers y paquetes de la base de datos

**Estado:** implementada el 2026-11-19 (etapas A y B). Ver [sección 14](#14-diferencias-entre-el-diseño-y-la-implementación). **Fecha del diseño:** 2026-11-18.
**Objetivo de la fábrica que cubre:** extraer y documentar la lógica que vive en la base de datos (triggers, paquetes, procedimientos y funciones), no solo la que vive en la forma.

## 1. Problema

Hoy la fábrica documenta bien la forma, pero la base de datos solo aparece como una lista:

| Lo que la forma toca | Qué documenta hoy | Qué falta |
|---|---|---|
| Triggers de base de datos sobre las tablas de la forma | Nombre, evento, tipo y estado (`ALL_TRIGGERS`) | Qué hacen: condición, tablas que escriben, columnas que sobrescriben, errores que lanzan, si hacen COMMIT |
| Paquetes y rutinas que la forma invoca (`PKG_SINIESTROS.FUN_FCHA_PGO`, `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO`) | Firma (`ALL_ARGUMENTS`) | Qué tablas leen y escriben, qué rutinas llaman, si confirman la transacción por su cuenta |
| Efecto en cascada | Nada | Un UPDATE de la forma dispara un trigger que escribe una tabla de auditoría, que a su vez tiene otro trigger |

Consecuencias ya observadas en las corridas:

- El diseño duplica o ignora lo que hace un trigger. En `PKG_NVDDES_AMPRS`, DA-27 quedó pendiente porque 4 triggers de auditoría usan `USER` de la base y no la persona.
- Se descubrió a mano, y después de generar, que `PRC_REINGRESO_SEGURO` y `ACTUALIZAR_TASA` hacen COMMIT sin bandera y que `PRC_NOVEDADES` y `PRC_DEV_PRIMAS*` hacen ROLLBACK ante error. Estas conclusiones salieron de leer código fuente, no de la fábrica.
- Un rediseño completo de `PKG_LQDCN_SNSTROS` salió de que el diseño asumió columnas sin haber visto la base.

## 2. Datos medidos que sustentan el diseño

Medidos el 2026-11-18 sobre la corrida `ORGSNVDDES__PKG_NVDDES_AMPRS` y el repositorio `psai-admsisa-oracle-db`:

| Dato | Valor | Consecuencia |
|---|---|---|
| El repositorio de la base tiene el código fuente versionado | 254 triggers (`.trg`), 303 archivos de paquete (`.pks` y `.pkb`), 582 procedimientos (`.prc`), 175 funciones (`.fnc`), además de vistas, constraints, índices, secuencias y sinónimos | **Fuente local primero.** No hace falta pegar filas a mano desde el MCP |
| Triggers de base de datos de la corrida | 122 (89 habilitados, 33 deshabilitados) | El volumen es manejable |
| Triggers con código fuente local | 93 de 122. Los 29 que faltan son todos `DISABLED`, con prefijo `TRUPDSA_ADMSISA` o `TRDELSA_ADMSISA` (generados) | Todos los triggers habilitados están disponibles localmente |
| Paquetes invocados con fuente local | 6 de 6. Rutinas sueltas: 19 de 19 | La cobertura es completa para esta corrida |
| Tamaño de los cuerpos de paquete invocados | `PKG_OPERACION` 612 KB (17.027 líneas), `PKG_DETALLE_OPERACION` 258 KB, `PKG_NOVEDADES_WEB_JAVA` 141 KB, `PKG_SINIESTROS` 87 KB, `PK_TERCEROS` 63 KB, `PKG_INTERFACE_TRONADOR` 25 KB | **No se puede pasar un paquete completo a un agente.** Hay que recortar por rutina y de forma determinista |
| Tamaño de un trigger | Máximo 14 KB, promedio 2,7 KB | Un trigger cabe entero en un resumen |
| Cada archivo trae un encabezado `-- Dependencies:` con la lista de objetos que usa | Presente en los archivos revisados | Sirve como verificación cruzada del análisis |

Conclusión de diseño: **los hechos se extraen con código determinista; el agente, si se usa, solo redacta el efecto de negocio sobre hechos ya extraídos.** Es el mismo principio de `inventario` y `operations_doc`.

## 3. Alcance

### Incluye

1. **Triggers de base de datos** de las tablas que la forma toca (`inventario.json`), con análisis del cuerpo.
2. **Rutinas invocadas por la forma**: `PAQUETE.RUTINA` (desde `external_calls` del escaneo) y rutinas sueltas (procedimientos y funciones).
3. **Cascada**: tablas que esos objetos escriben, los triggers de esas tablas y las rutinas que llaman, hasta una profundidad configurable (por defecto 2).
4. **Estado de los objetos** en la base: `VALID` o `INVALID`, `ENABLED` o `DISABLED`.

### No incluye (versiones siguientes)

- Vistas, constraints, claves foráneas, índices, sinónimos y secuencias. Se tratan en una fase hermana `estructura_bd` (ver sección 12).
- Jobs y scheduler.
- Análisis semántico completo de PL/SQL (alcance de variables, flujo de datos). El análisis es léxico y por sentencia, como el de `form_db_scan`.
- Escritura en la base. Todo es de solo lectura.

## 4. Entradas y fuentes

### 4.1 Orden de resolución de código fuente

1. **Repositorio local** (`DB_REPO_ROOT`, por defecto el directorio padre de `PACKAGES_ROOT`):

   | Tipo | Carpeta | Archivo |
   |---|---|---|
   | Trigger | `Triggers\` | `<NOMBRE>.trg` |
   | Cuerpo de paquete | `Packages\` | `<PAQUETE>.pkb` |
   | Especificación | `Packages\` | `<PAQUETE>.pks` |
   | Procedimiento | `Procedimientos\` | `<NOMBRE>.prc` |
   | Función | `Funciones\` | `<NOMBRE>.fnc` |

2. **MCP `oracle-sai::get_source`** solo para lo que no está local (por ejemplo, los 29 triggers generados) o cuando el estado en la base indica que el repositorio está desactualizado. Se usa el mismo patrón que `diccionario`: la fábrica escribe `objetos_bd_consultas.json`, se ejecutan con el MCP y se guardan las filas en `objetos_bd_resultados.json`.

### 4.2 Verificación de que la fuente local está al día

El repositorio es un volcado; la base manda. La fase agrega al diccionario una consulta de estado por objeto:

```sql
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS, TO_CHAR(LAST_DDL_TIME, 'YYYY-MM-DD"T"HH24:MI:SS') LAST_DDL
FROM ALL_OBJECTS
WHERE OWNER = 'ADMSISA' AND OBJECT_TYPE IN ('TRIGGER', 'PACKAGE BODY', 'PROCEDURE', 'FUNCTION')
  AND OBJECT_NAME IN (...)
```

Se guarda en `db_dictionary.json` como `objetos` (nombre → tipo, estado, `last_ddl`). La fase compara `last_ddl` con la fecha del archivo local solo como aviso: si el objeto cambió después del volcado, lo marca `fuente_posiblemente_desactualizada` en la salida. No bloquea.

### 4.3 Configuración

| Variable | Origen | Por defecto |
|---|---|---|
| `DB_REPO_ROOT` | Variable de entorno `SAI_DB_REPO`, y si no existe, constante en `config.py` | `PACKAGES_ROOT.parent` |
| `--profundidad` | Parámetro del orquestador | `2` |

Esto es también el primer paso para eliminar las rutas absolutas de `config.py`.

## 5. Selección de objetos

Algoritmo, en orden:

```
semilla_tablas  = tablas de inventario.json
semilla_rutinas = external_calls de los escaneos de la forma  +  rutinas sueltas de db_dictionary.json
nivel = 0
mientras haya objetos nuevos y nivel <= profundidad:
    para cada tabla nueva:        triggers_bd[tabla] (solo ENABLED entran al análisis completo; DISABLED se listan)
    para cada rutina nueva:       cortar su código por rutina y analizarlo
    tablas_nuevas  = tablas que escriben los objetos analizados   (INSERT, UPDATE, DELETE, MERGE)
    rutinas_nuevas = rutinas a las que llaman los objetos analizados (dentro del paquete y hacia otros paquetes)
    nivel += 1
```

Reglas:

- **Un trigger se asocia a una tabla y a las operaciones que lo disparan.** Para cada (tabla, operación) de `OPERACIONES_BD.md` se calcula la lista de triggers que se disparan (`INSERT`, `UPDATE`, `DELETE`, y `UPDATE OF <columnas>` si aplica).
- **Para paquetes solo se analiza la rutina invocada y su cierre de llamadas internas**, no el paquete entero. Es lo que hace posible procesar `PKG_OPERACION` (17.027 líneas).
- **Ciclos:** se lleva un conjunto de visitados por `(tipo, nombre)`. Un trigger que escribe una tabla cuyo trigger lo vuelve a disparar se marca `ciclo` y no se recorre de nuevo.
- **Corte:** al llegar a la profundidad máxima los objetos se registran como `no_analizado: profundidad`, con nombre y tabla, para que la persona decida si sube `--profundidad`.
- Los triggers `DISABLED` aparecen en la salida con estado y sin análisis. Un trigger `ENABLED` puede cambiar de estado, así que el estado va siempre a la vista.

## 6. Análisis determinista

### 6.1 Módulo común de hechos

Hoy `form_db_scan.py` contiene los patrones y las funciones que sacan DML, transacciones, SQL dinámico y llamadas externas de una unidad de la forma. La fase nueva necesita exactamente lo mismo sobre código de base de datos. Se extrae a `factory/plsql_facts.py`:

| Función | Origen | Cambio |
|---|---|---|
| `mask_text` | `form_db_scan` | Se mueve |
| Patrones `INSERT_RE`, `UPDATE_RE`, `DELETE_RE`, `MERGE_RE`, `READ_RE`, `TRANSACTION_RE`, `DYNAMIC_RE`, `EXTERNAL_CALL_RE` | `form_db_scan` | Se mueven |
| `scan_unit(nombre, texto, linea_inicial)` | Cuerpo de `scan_units` | Recibe texto en lugar de `Unit` del `.fmt` |

`form_db_scan` pasa a importar de `plsql_facts`. No cambia su comportamiento; el criterio de aceptación es que `--fase inventario` produzca archivos idénticos para las cuatro corridas existentes (misma regresión que se usó al generalizar la fábrica).

### 6.2 Corte de un cuerpo de paquete por rutina

Un cuerpo de paquete se divide en subprogramas de nivel de paquete. `plsql_scan.find_definitions` no sirve tal cual: asume `END <nombre>;` y falla con sobrecargas, subprogramas anidados y rutinas cuyo `END;` no lleva nombre.

Algoritmo de `split_package_body` (en `plsql_units.py`):

1. Aplicar `mask_text` para ignorar comentarios y literales.
2. Recorrer los tokens llevando una pila de bloques: `BEGIN`, `LOOP`, `IF` y `CASE` abren; `END IF`, `END LOOP`, `END CASE` cierran su par; `END [nombre]` cierra el `BEGIN` más reciente.
3. Un `PROCEDURE` o `FUNCTION` con pila vacía inicia un subprograma de nivel de paquete. Si antes de `IS` o `AS` aparece `;`, es una declaración adelantada y se ignora.
4. El subprograma termina cuando su `BEGIN` principal se cierra con la pila vacía.
5. Cada subprograma recibe: `nombre`, `ordinal` (para sobrecargas), `linea_inicio`, `linea_fin`, `texto`.
6. **Verificación:** la lista de nombres obtenida se compara con las rutinas de la especificación `.pks` y con las firmas del diccionario. Si un nombre público no aparece, o la aridad no coincide, el paquete se marca `limites_no_verificados` y el análisis usa el recorte aproximado (desde el inicio de la rutina hasta el inicio de la siguiente). La salida lo indica.

Sobrecargas: se elige la sobrecarga cuya aridad coincide con la del diccionario (`rutinas` ya guarda las aridades por rutina). Si la forma invoca con un número de argumentos que no calza con ninguna, se registra `sobrecarga_ambigua` y se analizan todas.

### 6.3 Hechos por objeto

Todos los objetos (trigger, rutina de paquete, procedimiento, función) reciben:

| Hecho | Cómo se obtiene |
|---|---|
| `operaciones` | DML por tabla con línea y fragmento, como `DbOperation` |
| `lecturas` | `FROM` y `JOIN` por tabla |
| `transacciones` | `COMMIT`, `ROLLBACK`, `SAVEPOINT`; si el objeto declara `PRAGMA AUTONOMOUS_TRANSACTION`, se marca `autonoma: true` |
| `sql_dinamico` | `EXECUTE IMMEDIATE`, `DBMS_SQL` |
| `llamadas` | `PAQUETE.RUTINA(...)` y rutinas sueltas (resueltas contra los nombres conocidos del repositorio) |
| `secuencias` | `<SEQ>.NEXTVAL` y `.CURRVAL` |
| `errores` | `RAISE_APPLICATION_ERROR(<codigo>, '<mensaje>')`: código, mensaje y línea. Es lo que el paquete tiene que traducir a sus códigos de resultado |
| `db_links` | Referencias con `@` |
| `paquetes_sistema` | `DBMS_*`, `UTL_*` |
| `dependencias_declaradas` | Del encabezado `-- Dependencies:` del archivo |
| `dependencias_detectadas` | Del análisis |
| `diferencia_dependencias` | Declaradas menos detectadas y viceversa: señal de que el análisis léxico perdió algo (por ejemplo SQL dinámico) |

Hechos propios del **trigger**:

| Hecho | Cómo se obtiene |
|---|---|
| `tabla`, `momento` (`BEFORE`, `AFTER`, `INSTEAD OF`), `eventos`, `columnas_de` (`UPDATE OF ...`), `por_fila`, `cuando` (cláusula `WHEN`), `sigue_a` (`FOLLOWS`) | Del encabezado `CREATE OR REPLACE TRIGGER`; se verifica contra `ALL_TRIGGERS` del diccionario |
| `columnas_nuevas_asignadas` | `:NEW.<col> :=`. Son las columnas que el trigger **sobrescribe** |
| `columnas_leidas` | `:NEW.<col>` y `:OLD.<col>` en lecturas |
| `condiciones_evento` | `INSERTING`, `UPDATING`, `UPDATING('COL')`, `DELETING` |
| `usa_user` | Uso de `USER`, `SYS_CONTEXT('USERENV', ...)`: auditoría con el usuario de la base y no la persona (caso DA-27) |
| `estado` | `ENABLED` o `DISABLED` del diccionario |

Hechos propios de la **rutina de paquete**:

| Hecho | Cómo se obtiene |
|---|---|
| `firma` | De `ALL_ARGUMENTS` del diccionario |
| `visibilidad` | `pública` si aparece en la especificación `.pks` |
| `llamadas_internas` y `llamadas_externas` | Separadas por paquete |
| `cierre_transitivo` | Hechos agregados de la rutina y de todo lo que alcanza (profundidad máxima configurable), con la ruta de llamadas que lleva a cada hecho |

### 6.4 Efectos agregados

Con los hechos anteriores se calculan, para cada operación de la forma o del diseño:

- **Cascada:** `(tabla, operación) → triggers → tablas que escriben → triggers de esas tablas → ...`
- **Quién confirma:** rutinas alcanzables con `COMMIT` o `ROLLBACK` no autónomos, con la ruta de llamadas.
- **Errores posibles:** `RAISE_APPLICATION_ERROR` alcanzable desde cada operación.
- **Columnas sobrescritas:** columnas que un trigger `BEFORE ... FOR EACH ROW` reasigna, por tabla.

## 7. Salidas

Dentro de `runs/<FORMA>__<PAQUETE>/`:

| Archivo | Contenido |
|---|---|
| `objetos_bd.json` | Todos los hechos, por objeto. Es la fuente de verdad para `verify` y los briefs |
| `OBJETOS_BD.md` | Documento para personas (estructura abajo) |
| `objetos_bd_pendientes.json` | Lo que falta para completar el análisis: objetos sin fuente local, tablas sin triggers en el diccionario, objetos sin estado |
| `objetos_bd_consultas.json` | Consultas de solo lectura (`get_source`, `ALL_OBJECTS`) para esos pendientes |

### 7.1 Esquema de `objetos_bd.json` (resumido)

```json
{
  "forma": "ORGSNVDDES",
  "profundidad": 2,
  "generado": "2026-11-18",
  "objetos": {
    "TRIGGER:TRG_ACTLZA_AVSOS": {
      "tipo": "trigger",
      "nombre": "TRG_ACTLZA_AVSOS",
      "estado": "ENABLED",
      "fuente": {"origen": "local", "archivo": "Triggers/TRG_ACTLZA_AVSOS.trg", "lineas": 87},
      "tabla": "CASOS_CBRNZA",
      "momento": "AFTER",
      "eventos": ["INSERT", "UPDATE", "DELETE"],
      "por_fila": true,
      "cuando": null,
      "operaciones": [
        {"operacion": "INSERT", "tabla": "CASOS_CBRNZA_BK", "linea": 14, "fragmento": "INSERT INTO CASOS_CBRNZA_BK VALUES(:OLD...."}
      ],
      "transacciones": [],
      "errores": [],
      "columnas_nuevas_asignadas": [],
      "usa_user": true,
      "dependencias_declaradas": ["CASOS_CBRNZA", "CASOS_CBRNZA_BK"],
      "diferencia_dependencias": [],
      "disparado_por": [{"tabla": "CASOS_CBRNZA", "operaciones": ["INSERT", "UPDATE", "DELETE"], "origen": "inventario"}],
      "nivel": 0
    },
    "ROUTINE:PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO#13": {
      "tipo": "rutina_paquete",
      "paquete": "PKG_DETALLE_OPERACION",
      "nombre": "PRC_REINGRESO_SEGURO",
      "aridad": 13,
      "estado": "VALID",
      "visibilidad": "publica",
      "limites": "verificados",
      "transacciones": [{"tipo": "COMMIT", "linea": 412, "autonoma": false}],
      "llamadas": ["PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO"],
      "cierre_transitivo": {"escribe": ["NVDDES_SGRO", "..."], "confirma": [{"tipo": "COMMIT", "ruta": ["PRC_REINGRESO_SEGURO"]}]},
      "nivel": 0
    }
  },
  "cascada": [
    {"origen": {"tabla": "AVSOS_SNSTROS", "operacion": "UPDATE"}, "disparan": ["TRG_ACTLZA_AVSOS"], "escriben": ["CASOS_CBRNZA_BK"], "nivel": 1}
  ],
  "no_analizados": [{"objeto": "TRIGGER:TRUPDSA_ADMSISAAJSTES_SNSTROS", "motivo": "DISABLED"}]
}
```

### 7.2 Estructura de `OBJETOS_BD.md`

1. **Resumen**: medidas (objetos analizados, triggers habilitados y deshabilitados, rutinas, profundidad, objetos sin fuente, objetos `INVALID`).
2. **Triggers de base de datos por tabla**: para cada tabla de la forma, tabla con orden de disparo (momento, eventos, `WHEN`, estado) y, por trigger, qué escribe, qué columnas sobrescribe, qué errores lanza y si usa `USER`.
3. **Cascada por operación**: por cada fila de la matriz de `OPERACIONES_BD.md`, qué se dispara y qué termina escrito.
4. **Rutinas invocadas**: por paquete y rutina, firma, tablas leídas y escritas, llamadas, y quién confirma.
5. **Control transaccional de la base**: rutinas con COMMIT o ROLLBACK, con la ruta de llamadas. Es el insumo para la sección de transacción del diseño.
6. **Errores de la base**: lista de `RAISE_APPLICATION_ERROR` alcanzables, con el objeto que lo lanza.
7. **Objetos no analizados y pendientes**: por qué y qué hacer.
8. **Anexo**: para cada objeto, enlace a su archivo y rango de líneas.

Los documentos existentes se enriquecen con datos de `objetos_bd.json` si existe:

- `INVENTARIO_TABLAS_TRIGGERS.md`, sección 5: se agregan las columnas "Escribe", "Sobrescribe" y "Lanza error".
- `OPERACIONES_BD.md`: se agrega la sección "Efectos en cascada por trigger de base de datos" y se corrige la nota de limitación actual ("no analiza el código de paquetes ni de triggers de base de datos").

## 8. Integración con el pipeline

### 8.1 Posición en el flujo

```mermaid
flowchart LR
    I[inventario] --> D[diccionario]
    D --> O[objetos_bd]
    O -->|pendientes| D
    O --> E[extract / classify]
    O --> DS[design]
    O --> V[verify]
```

`objetos_bd` corre después de `inventario` y `diccionario`, y **antes** del Gate 1, para que la persona vea los efectos de la base mientras revisa las reglas. Es una fase sin gate propio: sus resultados son hechos y no decisiones. Las decisiones que de ahí se derivan (por ejemplo "el paquete no vuelve a escribir la auditoría que ya escribe el trigger") se registran como `DA-xx`.

Orden de ejecución con la fase nueva, para una forma nueva:

```
inventario → diccionario → (consultas MCP) → diccionario → objetos_bd
   → si hay pendientes: diccionario (con tablas nuevas) → objetos_bd
   → todas (locate → extract → classify → recall) → Gate 1 → design → Gate 2 → generate → verify
```

`diccionario` pasa a leer `objetos_bd_pendientes.json` (como ya lee `inventario.json`) para incluir las tablas de segundo nivel en sus consultas de columnas y triggers. Con el repositorio local, el bucle de pendientes solo se necesita para triggers de tablas de segundo nivel y para los 29 triggers deshabilitados que no tienen fuente local.

### 8.2 Uso en `extract` y `classify`

Fase 1 (sin cambios a prompts): `objetos_bd.json` no entra a `extract`. Razón: el extractor trabaja con la forma y el requerimiento; si se mezclan reglas de la base, el catálogo se llena de reglas que el paquete no debe implementar (porque ya las ejecuta el trigger).

Fase 2 (opcional): `classify` recibe un anexo con los **efectos de la base** de cada tabla para clasificar como `descartada` con motivo "lo hace el trigger X" las reglas de la forma que repiten una auditoría o un recálculo que ya hace la base. Hoy esto se decide a mano.

### 8.3 Uso en `design`

Se agrega al brief de diseño (`briefs.write_design_brief`) un bloque `_effects_block` con:

- Por tabla escrita, los triggers habilitados que se disparan y lo que escriben o sobrescriben.
- Rutinas externas con COMMIT o ROLLBACK, para la sección de transacción.
- Códigos `RAISE_APPLICATION_ERROR` alcanzables, para que el diseño los mapee a códigos de resultado.

Esto cierra además la limitación vigente: **el diccionario no llega al brief de `design`.** Se incluye `db_dictionary.json` (columnas y firmas) en el mismo bloque, que es la causa raíz del hallazgo 1 de `PKG_LQDCN_SNSTROS`.

### 8.4 Controles nuevos de `verify`

Todos son de solo lectura y no llaman a un LLM. Se activan solo si existe `objetos_bd.json`.

| Control | Qué detecta | Gravedad |
|---|---|---|
| `OBJ-01 duplica_trigger` | El diseño escribe una tabla que un trigger habilitado ya escribe con el mismo fin (por ejemplo auditoría `AUDTRIAS_SLCTDES`) | Hallazgo |
| `OBJ-02 commit_oculto` | Una rutina externa alcanzable desde el diseño hace COMMIT o ROLLBACK no autónomo y `design.transaccion` no la nombra | Hallazgo |
| `OBJ-03 columna_sobrescrita` | El diseño asigna una columna que un trigger `BEFORE` reasigna | Aviso |
| `OBJ-04 error_no_mapeado` | Un `RAISE_APPLICATION_ERROR` alcanzable no tiene un código de resultado en el diseño que lo atrape (`WHEN OTHERS` genérico no cuenta) | Aviso |
| `OBJ-05 objeto_invalido` | Una rutina externa o trigger invocado figura `INVALID` | Aviso |
| `OBJ-06 usa_user` | Un trigger habilitado de una tabla escrita usa `USER`, de modo que la auditoría registraría la cuenta de conexión y no la persona (DA-27) | Aviso |
| `OBJ-07 fuente_desactualizada` | `LAST_DDL_TIME` posterior a la fecha del archivo local | Aviso |
| `OBJ-08 escritura_remota` | El diseño escribe una tabla que el diccionario marca como remota (sinónimo por DB link), o un trigger o rutina alcanzable desde el diseño la escribe o declara un DB link: la transacción del paquete abarca dos bases de datos. No avisa por lo que `design.transaccion` ya nombra | Aviso |

Como el diseño guarda `sentencias_sql` como conteo y no como lista de tablas, `OBJ-01` y `OBJ-03` relacionan procedimiento → reglas (`reglas`) → `tablas` y columnas de cada regla, que es la misma vía que usa `check_rule_write_coverage`.

### 8.5 Cambios en el orquestador

- `--fase objetos_bd` en `FASES_SUELTAS` y en `ACCIONES`.
- Parámetro opcional `--profundidad` (entero, 1 a 4, por defecto 2).
- No se agrega a `FASES_SECUENCIA`: `--fase todas` no cambia.
- Caché de paso (`step_cache`) con la huella de: `inventario.json`, `db_dictionary.json`, hash de cada archivo fuente usado y `--profundidad`. Si ninguna cambia, no recalcula.

## 9. Etapa B (opcional): resumen funcional con agente

Los hechos dicen **qué** hace un trigger; no dicen **por qué**. Una etapa posterior puede pedir a un agente nuevo `factory-objects` que escriba, por objeto, una descripción de negocio y que proponga reglas implícitas.

Condiciones para que sea seguro:

- **Entrada acotada:** el brief de un objeto incluye su código (máximo ~14 KB para triggers; para rutinas, solo el recorte por rutina y su cierre de llamadas) y los hechos ya extraídos. Nunca un paquete completo.
- **Salida estructurada:** JSON con `descripcion`, `reglas_implicitas[]` (cada una con `fuente: "trg:<nombre>:L<n>-L<m>"`) y `efecto_en_forma`. Se valida con un `objects_schema.py` como se valida `rules_schema`.
- **Verificación sin LLM:** cada tabla, columna y línea citada debe existir en `objetos_bd.json`. Si no existe, la salida se rechaza y se reintenta con retroalimentación (como `agent_runner`).
- **No entra solo al catálogo.** Las `reglas_implicitas` se escriben en `objetos_bd_reglas_propuestas.json`. La persona decide en el Gate 1 cuáles pasan al catálogo, por `ajustes_aprobador.json` o `decisiones_aprobador.md`.
- **Caché y paralelismo** como `generate`: una llamada por objeto, hasta `MAX_PARALELO`.
- El agente tendría el mismo conjunto de herramientas que los demás (`fs_read`, `fs_write`, `grep`, `glob`) y su prompt en `agents/objects.md`.

Se recomienda implementar primero la etapa A y medir si la etapa B aporta; los hechos solos ya cubren lo que más problemas dio.

## 10. Módulos nuevos y cambios

| Archivo | Tipo | Contenido |
|---|---|---|
| `factory/plsql_facts.py` | Nuevo (extracción) | Patrones y `scan_unit` movidos de `form_db_scan` |
| `factory/plsql_units.py` | Nuevo | `split_package_body`, `parse_trigger_header`, `parse_dependencies_header` |
| `factory/db_sources.py` | Nuevo | Índice del repositorio local (nombre → ruta por tipo), lectura de fuentes, fallback a resultados del MCP |
| `factory/objects_phase.py` | Nuevo | `run_objetos_bd`: selección, análisis, cascada, escritura de JSON |
| `factory/objects_doc.py` | Nuevo | Render de `OBJETOS_BD.md` |
| `factory/objects_checks.py` | Nuevo | Controles `OBJ-01` a `OBJ-07` que `verify_phase` invoca |
| `factory/form_db_scan.py` | Cambio | Importa de `plsql_facts` |
| `factory/db_dictionary.py` | Cambio | Consulta `ALL_OBJECTS`; lee `objetos_bd_pendientes.json` |
| `factory/inventory_doc.py`, `operations_doc.py` | Cambio | Enriquecen con `objetos_bd.json` si existe |
| `factory/briefs.py` | Cambio | `_effects_block` en el brief de diseño |
| `factory/verify_phase.py` | Cambio | Llama a `objects_checks` |
| `factory/config.py` | Cambio | `DB_REPO_ROOT` y subcarpetas |
| `orchestrator.py` | Cambio | Fase y parámetro nuevos |
| `agents/objects.md`, `.kiro/agents/factory-objects.json`, `factory/objects_schema.py` | Nuevos (etapa B) | Agente de resumen funcional |

## 11. Plan de implementación y pruebas

Cada paso deja `inventario` y `verify` de las cuatro corridas existentes sin cambios.

| Paso | Entrega | Criterio de aceptación |
|---|---|---|
| 1 | Crear el directorio `tests/` y `pytest` (solo desarrollo), con fixtures pequeñas | Pruebas verdes en CI local |
| 2 | Extraer `plsql_facts.py` | `--fase inventario` produce archivos idénticos en las 4 corridas (comparar por hash) |
| 3 | `db_sources.py` + índice del repositorio | Para la corrida AMPRS resuelve 93 de 122 triggers, 6 de 6 paquetes y 19 de 19 rutinas sueltas, y lista los 29 faltantes como `DISABLED` |
| 4 | `parse_trigger_header` y análisis de triggers | Los 93 triggers locales se analizan sin excepción; el encabezado coincide con `ALL_TRIGGERS` (evento y momento) en todos |
| 5 | `split_package_body` | Sobre los 151 cuerpos de paquete locales: nombres detectados = rutinas de la especificación `.pks` en al menos el 95 % de los paquetes; el resto queda `limites_no_verificados` y no falla |
| 6 | Selección y cierre transitivo con ciclos y profundidad | Pruebas con un grafo sintético con ciclo; en AMPRS la corrida termina en menos de 60 s |
| 7 | `objects_phase`, `objects_doc` y `--fase objetos_bd` | `OBJETOS_BD.md` de AMPRS lista `PRC_REINGRESO_SEGURO` y `ACTUALIZAR_TASA` con COMMIT, y `PRC_NOVEDADES` y `PRC_DEV_PRIMAS*` con ROLLBACK |
| 8 | Enriquecer `inventario` y `operations_doc` | Las secciones nuevas aparecen solo si existe `objetos_bd.json`; sin él, salida idéntica a la actual |
| 9 | Efectos y diccionario en el brief de `design` | El brief de la corrida de liquidación incluye las columnas de `AVSOS_SNSTROS`; el hallazgo 1 de `PRC_CARGAR_AVISO` no se reproduce al rediseñar |
| 10 | Controles `OBJ-01` a `OBJ-07` en `verify` | Sobre AMPRS: `OBJ-02` coincide con las excepciones ya documentadas en `design.json`; `OBJ-06` marca los 4 triggers de DA-27 |
| 11 | Etapa B (opcional) | Ver sección 9 |

### Pruebas unitarias mínimas

- `parse_trigger_header`: `BEFORE INSERT OR UPDATE OF COL1, COL2 ON TABLA FOR EACH ROW WHEN (...)`, `AFTER DELETE`, `INSTEAD OF`, con y sin prefijo `ADMSISA.`.
- `split_package_body`: sobrecargas, subprogramas anidados, declaración adelantada, `END;` sin nombre, `CASE` como expresión y como sentencia, `IF` dentro de `LOOP`, comentarios y literales con la palabra `END`.
- `scan_unit` sobre un trigger real con `:OLD`, `:NEW`, `INSERTING` y `RAISE_APPLICATION_ERROR`.
- Cascada con ciclo y con corte por profundidad.

## 12. Riesgos y límites

| Riesgo | Mitigación |
|---|---|
| El análisis léxico pierde SQL dinámico (`EXECUTE IMMEDIATE` con tablas armadas en cadenas) | Se marca `sql_dinamico` y se compara el encabezado `-- Dependencies:` con lo detectado (`diferencia_dependencias`) |
| El volcado local no coincide con la base | Consulta de `LAST_DDL_TIME` y aviso `OBJ-07`; el fallback con `get_source` resuelve casos concretos |
| `split_package_body` falla con código PL/SQL poco común | Verificación contra la especificación y recorte aproximado marcado, sin detener la fase |
| Explosión de la cascada | Profundidad máxima, conjunto de visitados, y lista `no_analizados` |
| Cuerpos con código fuente cifrado (`WRAPPED`) | Se detecta la palabra `wrapped` y se registra `sin_fuente: cifrado` |
| El MCP rechaza consultas con ciertas palabras (como `TRUNCATE`) y limita las filas | Las consultas nuevas son cortas y se dividen en tramos, como las de `diccionario` |
| Los triggers deshabilitados se habilitan después | El estado se muestra siempre; el diseño se verifica contra los habilitados al momento de `verify` |
| Fuga de código de producción a un agente (etapa B) | La etapa B solo recibe recortes por objeto y se ejecuta con los agentes locales ya usados por la fábrica. Confirmar la política de datos antes de activarla |

### Fase hermana `estructura_bd` (siguiente)

Complementa esta fase con la estructura: constraints (`.sql` en `Constraints\`), claves foráneas entre las tablas de la forma, índices únicos que afectan al `INSERT`, vistas que la forma lee (`Vistas\`) y sinónimos. Con eso el diseño sabría, por ejemplo, qué columnas tienen restricción `NOT NULL` o `CHECK` antes de generar el `INSERT`.

## 13. Decisiones que necesito confirmar

1. **Profundidad por defecto de 2:** ¿es suficiente para la cascada (forma → trigger → tabla → trigger)?
2. **Etapa B con agente:** ¿se permite enviar al agente el código de triggers y rutinas de producción? Si no, la fase queda solo con la etapa A.
3. **Ubicación de `objetos_bd` antes del Gate 1:** ¿se acepta que la persona aprobadora vea `OBJETOS_BD.md` junto con el catálogo?
4. **Variable `SAI_DB_REPO`:** ¿se acepta que la ruta del repositorio de la base salga de una variable de entorno?
5. **Tratamiento de `OBJ-01` y `OBJ-02` como hallazgos que bloquean `verify`:** ¿o deben ser avisos hasta que la fase madure?
6. **Prioridad:** ¿se hace primero el paso 2 (extracción de `plsql_facts`) o se empieza con un prototipo de triggers solamente, que ya cubre los 89 triggers habilitados?

## 14. Diferencias entre el diseño y la implementación

Decisiones que se tomaron al implementar (las preguntas de la sección 13 quedaron resueltas así):

| Tema | Decisión |
|---|---|
| Etapa B con agente | Implementada como fase aparte, `--fase objetos_resumen`. El ambiente es de desarrollo, por lo que se permite enviar al agente el código de los objetos. Se probó con un lote real (6 objetos de `PKG_NVDDES_AMPRS`): 162 s y salida válida a la primera |
| Controles `OBJ-01` y `OBJ-02` | Empiezan como avisos. `BLOCKING` en `objects_checks.py` los vuelve bloqueantes cuando se verifique que no dan falsos positivos |
| Variable `SAI_DB_REPO` | Aceptada. Es el primer paso para quitar las rutas absolutas de `config.py` |
| Posición de `objetos_bd` | Antes del Gate 1 (con las rutinas de las reglas) y otra vez después de `design` (con las rutinas del diseño) |
| Pruebas | `unittest` de la biblioteca estándar en lugar de `pytest`, para mantener la fábrica sin dependencias |

Cambios respecto al diseño:

- **Semillas de diseño.** El diseño asumía que `design.json` lista las rutinas externas en `llama_a`. En los diseños anteriores a `dependencias_externas` (por ejemplo `PKG_NVDDES_AMPRS`) no está, así que las semillas salen también de las rutinas que mencionan las reglas que aplican (`db_dictionary.json`, clave `rutinas`). `objetos_bd.json` guarda la lista en `semillas_diseno`.
- **Rutinas solicitadas.** Cada rutina lleva `solicitada: true` si la pidió la forma o el diseño, y `false` si solo se alcanzó por una llamada interna del paquete. `objetos_resumen` y el control de transacciones usan solo las solicitadas.
- **Estados.** Un trigger puede estar `ENABLED`, `DISABLED`, `DESCONOCIDO` (el diccionario no tiene datos de su tabla) o `NO_CONFIRMADO` (está en el repositorio pero no en `ALL_TRIGGERS`). Los `DISABLED` no se analizan.
- **Triggers sin diccionario.** Si el diccionario no trae `triggers_bd` para una tabla, los triggers se descubren leyendo el encabezado de los archivos del repositorio. Así `objetos_bd` no depende de haber corrido antes `diccionario`.
- **Filtro de falsos positivos.** Una lectura (`FROM x`) solo cuenta si `x` es una tabla, vista o sinónimo conocido del repositorio o del diccionario. Una llamada a una rutina suelta solo cuenta como sentencia o con argumentos, no cuando el nombre aparece tras `FROM`, `INTO`, `CURSOR` o `END`.
- **Enmascarado.** `plsql_facts.mask_code` procesa comentarios y literales en una sola pasada y reconoce `q'[...]'`. Sin esto, `--` dentro de una cadena o un apóstrofo dentro de `q'[...]'` desbalanceaban el corte de rutinas.
- **Estado de objetos y fuentes del MCP.** `objetos_bd_resultados.json` (`{"estados": [...], "fuentes": {...}}`) se guarda a mano como el del diccionario; no se agregó una consulta a `db_dictionary.json`.

Mediciones sobre el repositorio real (`python tests/measure_repo.py`):

| Medida | Resultado |
|---|---|
| Triggers reconocidos | 254 de 254 |
| Paquetes cuyas rutinas declaradas se encuentran todas en el cuerpo | 149 de 151 (98 %). Fallan `SQLAB_TRACE_FILE_IO` y `SQLAB_TRACE_PARSE`; se marcan `limites: no_verificados` |
| Rutinas sueltas reconocidas | 756 de 757 (falla `CON_.prc`) |
| `objetos_bd` sobre `PKG_NVDDES_AMPRS` | 16 s; 118 objetos de nivel 0 y 1; 80 triggers analizados y 18 deshabilitados sin analizar |
| `OBJETOS_BD.md` de `PKG_NVDDES_AMPRS` | Muestra `ACTUALIZAR_TASA` con COMMIT y ROLLBACK, `PRC_REINGRESO_SEGURO` con COMMIT, y `PRC_NOVEDADES` con ROLLBACK a través de la ruta de llamadas, que son las excepciones que antes se habían descubierto a mano |

Resultados de la primera ejecución completa (`PKG_NVDDES_AMPRS`, 2026-11-19): `objetos_resumen` procesó 118 objetos en 20 lotes (9 minutos), con 552 reglas implícitas propuestas y 0 objetos que el agente declarara indeterminables; el estado real cargado muestra todo `VALID`; `OBJ-07` marca 67 objetos con fecha DDL posterior al último commit del repositorio, y la comparación puntual de `CLIENTE_RESTRINGIDO` con `get_source` dio código idéntico, por lo que el aviso mezcla cambios reales y recompilaciones.

Pendiente: la fase hermana `estructura_bd` (sección 12), calibrar los controles `OBJ` en más corridas antes de volverlos bloqueantes, y registrar en `objetos_bd_resultados.json` el estado real de los objetos (`VALID` o `INVALID`) para que `OBJ-05` y `OBJ-07` tengan datos.
