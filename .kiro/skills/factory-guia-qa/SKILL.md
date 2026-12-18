---
name: factory-guia-qa
description: Genera, revisa en local y publica la guía QA de la fábrica Oracle Forms a PL/SQL (tools/generar_guia_qa.py). La guía de una forma junta todos sus paquetes (IRGSTROSNSTROS = registro + liquidación) en guias_qa/<FORMA>/ con la vista "Avance de la forma" y un selector de paquete; también hay guía por corrida. Es un HTML autónomo con el estilo Bolívar (sb-ui) y bloques PL/SQL de referencia por operación, caso, regla, procedimiento y código, más la carpeta appsscript/ para Google Apps Script. Explica el procedimiento de actualización, la interfaz y sus componentes, cómo agregar un paquete o una vista sin romper el estilo, y qué revisar con capturas. Úsalo cuando pidan actualizar los datos de prueba, la guía QA, el avance de la forma, un tablero de pruebas, compartir con QA o publicar en Apps Script.
always: false
triggers: guía QA, guia_qa, GUIA_QA, guias_qa, avance de la forma, actualizar datos de prueba, Apps Script, bloques PL/SQL de ejemplo, tablero QA, compartir con QA, generar_guia_qa, http.server
---

# Guía QA

La guía **solo muestra fragmentos PL/SQL de referencia**: no se conecta a Oracle ni ejecuta nada. QA copia el bloque y lo corre en su cliente SQL. Si alguien pide ejecutar desde la guía, no se hace.

**El entregable es la guía de la forma** (`guias_qa/<FORMA>/`), no la de una corrida. El procedimiento obligatorio está en la regla de steering `guia-qa-forma` y en `tools/guia_qa/DESPLIEGUE.md`.

## Actualizar los datos de prueba (procedimiento)

Desde `PoC_Factory`, en este orden:

```powershell
# 1. Pruebas de cada paquete que cambió (ROLLBACK, P_CONFIRMAR FALSE; skill factory-rule-tests)
python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance "F2,F3,F4,F5,F6,F8,F9,F10,F11,F12,F15,F16,F17" --paquete PKG_RGSTRO_SNSTROS --fase ejecutar_pruebas
python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance F13,F14 --paquete PKG_LQDCN_SNSTROS --fase ejecutar_pruebas
# 2. Motivos de los casos en plantilla
python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS
python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS
# 3. Guía de la forma, interna y compartible
python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS
python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS --perfil compartible
```

4. **Revisión local** (la persona; no lances tú el servidor, es un proceso largo):
   ```powershell
   python -m http.server 8080 --directory "guias_qa/IRGSTROSNSTROS/guia_qa"
   # http://localhost:8080/GUIA_QA.html
   ```
5. **Publicación** (la persona): `Index.html` y `Datos.html` de `guias_qa/IRGSTROSNSTROS/guia_qa/appsscript/` y una versión nueva de la implementación. Nunca los de `runs/<corrida>/guia_qa/appsscript/`.
6. Cifras en `ESTADO.md`, `CHANGELOG.md` si cambió algo, `python tests/docs_check.py update` y `check`.

Al informar: cifras de "Avance de la forma" (total y por paquete) y los comandos de los pasos 4 y 5. No hagas commit.

## Qué genera

| Comando | Salida |
|---|---|
| `--forma IRGSTROSNSTROS` | `guias_qa/IRGSTROSNSTROS/guia_qa/` con todos los paquetes con perfil (`_API` queda fuera) |
| `--forma ... --perfil compartible` | `guias_qa/<FORMA>/guia_qa_compartible/` |
| `--corrida IRGSTROSNSTROS__PKG_LQDCN_SNSTROS` | `runs/<corrida>/guia_qa/`, un solo paquete (no se publica) |

Cada carpeta trae `GUIA_QA.html` (autónomo, doble clic), `GUIA_QA.json`, `DESPLIEGUE.md` y `appsscript/` (`Code.gs`, `Index.html`, `Datos.html`, `appsscript.json`). Lee de cada corrida `design.json`, `rules.json`, `reglas_titulos.json`, `casos_prueba.json`, `escenario_pruebas.json`, `pruebas_ejecutadas.json`, `motivos_no_ejecutables.json`, `evidencias_exito.json`, `preguntas_negocio.json`, `compilacion.json`, `db_dictionary.json` y los `PRUEBAS_SQL_*.sql` (`COMMIT` es opcional). Es determinista y sin LLM.

## La interfaz

Estilo de la skill `estilo-bolivar-html` (CSS inline, sin CDN, tokens `--sb-*`): encabezado verde fijo con marca, botón Buscar (Ctrl K) y Descargar guía (PDF); menú lateral por grupos; contenido en tarjetas `sb-card`.

| Vista (hash) | Qué muestra |
|---|---|
| `#forma` (solo guía de forma, abre ahí) | Héroe "Forma X" con 4 tarjetas de avance sumado (casos ejecutados, reglas probadas, fallas, preguntas abiertas); una tarjeta por paquete con insignias de compilación y gates, barras de casos y reglas y 3 KPI; tabla "Detalle por paquete" con fila Total y cifras que abren la lista filtrada del paquete |
| `#inicio` | Héroe "Prueba PAQUETE" con el avance del paquete, accesos directos, "Tu avance" (marcas del navegador), "Antes de ejecutar" y "Análisis de la migración" plegado |
| `#operaciones[/OP]` | Tarjetas de operaciones públicas; la ficha tiene pestañas Escenarios, Preparar (firma, entrada, salida), Reglas y Trazabilidad, y los avisos del perfil |
| `#casos[/ID]` | Lista filtrable y ficha: marcar resultado, Buscar dato, Copiar bloque, anterior/siguiente/siguiente pendiente, motivo si está en plantilla |
| `#consultas`, `#reglas`, `#procedimientos`, `#codigos`, `#preguntas` | Explorador SELECT, catálogo de reglas, procedimientos, códigos y preguntas para negocio |
| `#ensayos`, `#commit`, `#guia` | Bloques de `PRUEBAS_SQL_TRAZA.sql`, ciclo con COMMIT (se oculta si no hay `PRUEBAS_SQL_COMMIT.sql`) y guía rápida |
| `#tecnico`, `#despliegue` | Seguimiento técnico (compilación, gates, huella de casos) y pasos de despliegue con los comandos de la forma o la corrida |

En la guía de forma el hash lleva el paquete: `#PKG_LQDCN_SNSTROS/casos/TC-RN-NEW-12-1`. El selector "Paquete" (arriba del menú) cambia el paquete activo y vuelve a su Inicio; el encabezado dice "Guía QA · Forma X" en el avance y "Guía QA · X · Liquidación de siniestros" en lo demás.

### Componentes de la plantilla (reutilízalos; no crees otros)

`el()` (nunca `innerHTML`), `badge(kind, texto)`, `chip(texto, onclick)`, `stateBadge(mapa, clave)`, `legend(mapa)`, `titleBlock(icono, texto)`, `progressCard(n, total, etiqueta, onclick, alerta)`, `bar(etiqueta, valor, total, 'ok'|'warn'|'bad')`, `kpi(valor, etiqueta)`, `table(encabezados, filas, densa)`, `dtable(...)` (tabla con filtro, paginado y CSV), `dashCard(...)`, `alertBox('info'|'warning'|'error', ...)`, `codeBlock(sql, etiqueta)`, `field(label, control)`, `selectBox(opciones, valor, onchange)`, `icon(nombre)`. Clases de maquetación ya probadas: `home`, `hero`, `hero__progress`, `home__intro`, `grid`, `card card--clickable`, `kpis`, `sb-card section`, `group__title`, `note`, `count`.

Estados y etiquetas: `CASE_STATE` (Ejecutado, Con falla, Sin datos, Verificado por código), `RULE_STATE` (Probada, Verificada por código, Por probar, Sin caso), `LEVEL` (Solo lectura, Ensayo con ROLLBACK, Escribe con COMMIT), `KIND`, `CODE_CAT`. No escribas otros nombres a mano. Un caso en FALLA nunca se cuenta como verificado, y no hay forma de marcar un caso como ejecutado sin correrlo (skill `factory-barrido-casos`).

### Cómo está armada (para cambiarla sin romperla)

- **Datos:** `<script id="data">` trae un paquete o, en la guía de forma, `{forma, generado, perfil, paquetes: [...]}`. `BUNDLE`, `PACKAGES` e `IS_BUNDLE` lo distinguen.
- **Paquete activo:** `DATA` y los índices derivados (`PROCS`, `CASES`, `OPS`, `QUESTIONS`, `RULES`, `OP_SHORT`, `OP_OUT`, `OP_NEEDS`, `INDEX`, `HAS_COMMIT`, `NAV`) son `let` y los llena `bindPackage(i)`, que también llama a `renderShell()` (marca, selector y menú). Todo lo que dependa del paquete va ahí o dentro de una función de vista, nunca en una constante de nivel superior.
- **Cifras de otro paquete:** usa `packageSummary(p)`, que no depende del paquete activo. `store.get(clave, p)` lee las marcas de ese paquete.
- **Marcas de QA:** `localStorage` con clave `guiaqa:<PAQUETE>:<clave>`. Solo el paquete con `marcas_antiguas` (registro) lee las claves por fecha de las guías anteriores al 2026-12-11.
- **Navegación:** `go(vista, id, filtros, nav)` escribe el hash con el prefijo del paquete; `render()` pinta y actualiza el título; una vista nueva se registra en `VIEWS` y en `NAV` (dentro de `bindPackage`).
- **Generador:** lo propio de cada paquete está en `PROFILES` de `tools/generar_guia_qa.py`: operaciones en orden con nombre corto, nivel, salidas, variable de salida, si la firma lleva `P_CONFIRMAR`, campos de plantilla y obligatorios, avisos de la ficha; tablas de consulta por defecto; textos de la guía rápida (`lectura_salida`, `datos_prueba`, `cuidados`); `marcas_antiguas`. Forma y paquete salen de la carpeta (`FORMA__PAQUETE`). Si `design.json` no trae `tipos`, las salidas se leen de `output/<PAQUETE>.pks`. La operación de la ficha es la que se ejecutó.

### Agregar un paquete a la forma

1. Agrega su perfil en `PROFILES` (copia el de liquidación y ajusta). Sin perfil, `--forma` no lo incluye y `--corrida` se detiene.
2. Agrega su perfil en `PROFILES` de `tools/clasificar_no_ejecutables.py` (motivos y códigos de falla de base).
3. Genera la guía de la forma y compara los casos de `GUIA_QA.json` de los paquetes que ya estaban: deben quedar iguales.
4. Prueba en `tests/test_generar_guia_qa.py` y capturas (abajo).

## Versión compartible

Números de solicitud y siniestro como tokens `SOL-xxxxxx` / `SNS-xxxxxx` (HMAC, clave en `runs/<corrida>/guia_qa/privado/`, fuera de git, o `GUIA_QA_CLAVE`); forma `FORMA_ORIGEN`, esquema `ESQUEMA_DEV`; en la guía de forma cada paquete `PAQUETE_1`, `PAQUETE_2` (con un solo alias se confundirían selector, enlace y marcas); en la de corrida, `PAQUETE_QA` y `PAQUETE_HERMANO`. Comprueba con `Select-String` sobre `GUIA_QA.json` que no queden números de prueba ni nombres de paquete o forma. Sirve para revisar, no para ejecutar. No compartas `privado/`.

## Publicar en Google Apps Script

1. Proyecto nuevo en script.google.com (la primera vez). Archivos HTML `Index` y `Datos` (sin extensión) y `Code.gs`.
2. Manifiesto: Configuración del proyecto → "Mostrar el archivo de manifiesto" y pega `appsscript.json` (ejecutar como el usuario que accede, acceso del dominio).
3. Implementar → Nueva implementación → Aplicación web. Comparte la URL `/exec`.
4. Para actualizar: reemplaza `Datos.html` e `Index.html` y **Administrar implementaciones → lápiz → Nueva versión**. Sin la versión nueva el equipo ve la anterior; editar conserva la URL.
5. Antes de la primera publicación, confirma con seguridad de la información que se pueden subir números de solicitud y siniestro de DEV. La guía de forma pesa unos 1,9 MB en `Datos.html`.
6. Un `<?` en los datos sería un scriptlet: el generador lo escapa como `\u003c?` y falla si la plantilla lo trae.

## Motivos de los casos en plantilla

`tools/clasificar_no_ejecutables.py --run runs/<corrida>` escribe `motivos_no_ejecutables.json` (categoría y motivo) y la ficha lo muestra. Motivos y códigos van por paquete (`PROFILES`: `SPECIFIC` registro, `SPECIFIC_LIQUIDACION` liquidación) porque los ids y códigos se repiten con otro significado. Categorías: falla de base, rutina vacía, cálculo, éxito con escritura, sin dato, aviso solo en éxito, defecto, inalcanzable, pantalla, integración externa y `riesgo_commit` (llega a `PRC_VALIDA_MANUAL`/`PRC_NOVEDADES`; su bloque empieza con "NO EJECUTAR"). Sin el archivo la guía sale igual, sin motivos.

## Casos verificados con COMMIT

Los éxitos que escriben se registran en `runs/<corrida>/evidencias_exito.json` (`casos: {ID: {fecha, archivo, evidencia, via}}`, `via` = `commit` o `ensayo`); la guía los muestra como ejecutados con su etiqueta. Evidencia sin números de solicitud ni siniestro (cita el `RESULTADO_*.md`). Solo si el COMMIT prueba exactamente lo que dice el caso; una falla de persistencia no se cubre con un éxito. Un comportamiento leído con SELECT tras un COMMIT no cuenta si otro proceso sobrescribe la columna (CO532 pisa `SNA_USRIO`). Los ensayos sobre semillas del DBA se registran igual, con `via: ensayo` (skill `factory-semillas-dba`).

## Casos verificados por código

Estado aparte, aceptado por la persona el 2026-12-17 (DA-41) para casos que no se pueden ejecutar en DEV. `python -X utf8 tools/verificar_por_codigo.py --run runs/<corrida>` lee el `.pkb` y escribe `verificaciones_codigo.json` (`--solo-informe` no escribe). Un caso queda verificado por uno de tres caminos, en este orden, y la evidencia dice cuál:
1. Una rutina ligada a la regla asigna el código esperado.
2. Una rutina que esa llama lo asigna (`via: rutina llamada`). Pasa cuando la rutina que asigna cita otra regla en su traza: `TC-RN-105-B-1` llega a 3005 por `PRC_INSERTAR_AVISO` y `TC-RN-210-B-1` a 1010 por `PRC_CORREGIR_LIQUIDACIONES`.
3. Solo si el caso fue reclasificado por la persona aprobadora (`reclasificado` en `casos_prueba.json`), y en ese caso se prueba primero: un `WHEN OTHERS` de la rutina o de un llamador alcanzable llama a `PRC_MAPEAR_EXCEPCION`, y la constante esperada la asigna el mapeador (9999 para un error sin familia, DA-42) o una de sus rutinas de familia (1111 de `PRC_MAPEAR_PK_DUPLICADA`, DA-48) (`via: mapeo por familia`).

Antes de reclasificar a 9999, pregunta qué falla de base puede ocurrir de verdad en esa rutina. Si es una llave duplicada, el paquete responde 1111, no 9999. Fue el caso de RN-148 y RN-149: el ajuste de `AMNTOS_SNSTROS` usa una llave fija. Si la falla se puede provocar con datos propios y ROLLBACK, el caso pasa a ejecutado con la traza como evidencia (`TC-RN-148-1`). El grafo de llamadas se calcula una vez (`direct_calls`), así que la herramienta tarda 1 segundo.

Si ningún camino vale, el caso queda en `sin_verificar`. Antes de proponer reclasificar un caso, revisa el camino 2: en el punto 2 del pedido al aprobador, 2 de los 22 casos "sin rama propia" sí la tenían. `clasificar_no_ejecutables.py` trata como falla de base a un caso reclasificado cuyo código original lo era, para que siga en esta categoría. **No cuenta como ejecutado**: la guía lo muestra con su insignia, su barra y la columna "Verificados por código" (`casos_verificados_codigo`), y `executed` sigue siendo ejecutado más con falla. Una regla sin caso ejecutado y con un caso verificado queda en el estado de regla `codigo` (Verificada por código), que tampoco cuenta como probada. El avance de la forma lo muestra en el héroe, en las tarjetas de cada paquete y en la sección "Panorama de la migración" (`#panorama`: casos y reglas por estado, cobertura y casos sin datos por motivo, que sale de `categoria`). `clasificar_complejidad.py` y `clasificar_olas.py` lo leen y lo sacan de las olas.

## Casos que no aplican a la API (DA-47)

Estado aparte, aprobado por `jidiaz` el 2026-12-18, para los casos en plantilla de las categorías `pantalla`, `inalcanzable` e `integracion_externa`. `python -X utf8 tools/marcar_no_aplica_api.py --run runs/<corrida>` escribe `no_aplica_api.json` (`--solo-informe` no escribe). Córrelo después de `clasificar_no_ejecutables.py` y de `verificar_por_codigo.py`: un caso ejecutado o verificado nunca queda como "no aplica".

- **En la guía:** el caso tiene el estado `no_aplica` (`CASE_STATE.no_aplica`, neutral) y una nota con su motivo. Una regla cuyos casos son todos `no_aplica` tiene `RULE_STATE.no_aplica`.
- **Porcentajes:** todos los de casos y reglas (héroe, tarjetas de paquete, panorama, `viewInicio`) usan como total los que aplican (`capl`, `rapl` en `packageSummary`). Los que no aplican se informan aparte, con su cuenta.
- **Detalle por paquete:** la tabla sigue con 10 columnas. Los que no aplican van entre paréntesis en la celda Casos, como texto con espacio no separable (`\u00a0`). Un chip dentro de la celda la parte en varias líneas.
- **`clasificar_complejidad.py`:** los saca de los niveles y los cuenta en `no_aplica_api`.
- Resultado al 2026-12-18: 36 casos (32 de registro y 4 de liquidación) y 34 reglas fuera del total. Casos ejecutados 219 de 372 (59 %), reglas probadas 189 de 340 (56 %).

## Revisar con capturas (Chrome headless)

```powershell
& "C:\Program Files\Google\Chrome\Application\chrome.exe" --headless=new --disable-gpu --user-data-dir=$env:TEMP\cap1 `
  --window-size=1400,1500 --virtual-time-budget=10000 --screenshot=$env:TEMP\forma.png `
  "file:///C:/Proyectos/Bolivar-SAI-apis/PoC_Factory/guias_qa/IRGSTROSNSTROS/guia_qa/GUIA_QA.html"
```

Una instancia por vista, cada una con su `--user-data-dir`, lanzadas con `Start-Process -PassThru` y `Wait-Process` (unos 15 s). Mínimo: `#forma`, `#PKG/inicio` y una ficha de caso de cada paquete (`#PKG/casos/ID`, con un id que exista en los dos), `#PKG/operaciones/OP` y `#guia`, y el `#inicio` de una guía por corrida para ver que no cambió.

Lecciones de interfaz ya resueltas (no las rompas):
- `.group__title` con `margin-top` salvo el primero; pasos numerados con `display: grid` y contador de `1.5rem`.
- Notas largas en párrafo con `white-space: pre-wrap; overflow-wrap: anywhere`, no en `<pre>`.
- Chips con `white-space: nowrap`; en tablas, tres y "+N más"; "Todas" cuando un procedimiento lo alcanzan todas las operaciones.
- Títulos sin cortar palabras (`short_text`), insignia del encabezado con elipsis.
- Tabla del avance con 10 columnas: más columnas obligan a desplazar a 1400 px; las opciones del selector usan solo el título del paquete.
- Una tarjeta del héroe siempre hace algo al pulsarla (en el avance de la forma baja a la tabla de detalle).

## Antes de entregar

- [ ] Se siguió el procedimiento de arriba y la guía de forma está regenerada (interna y compartible).
- [ ] Los casos de los paquetes que no cambiaron quedaron iguales en `GUIA_QA.json`.
- [ ] La compartible no tiene números de prueba ni nombres internos.
- [ ] Capturas revisadas; la guía abre sin conexión.
- [ ] `python -m unittest tests.test_generar_guia_qa` y `tests/docs_check.py check` sin problemas.
- [ ] Se dijo qué falta (casos en plantilla) y que la vista dentro de Apps Script la valida quien publica.
