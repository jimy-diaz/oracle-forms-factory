---
name: factory-guia-qa
description: Genera y publica la guía QA de una corrida de la fábrica Oracle Forms a PL/SQL (tools/generar_guia_qa.py): un HTML autónomo con bloques PL/SQL de referencia por operación, procedimiento, regla y código de resultado, y la carpeta appsscript/ para publicarla en Google Apps Script restringida al dominio. Explica qué lee, qué muestra, cómo actualizarla y qué revisar en la interfaz. Úsalo cuando pidan una guía para QA, un tablero de pruebas, ejemplos de bloques PL/SQL por procedimiento, compartir con el equipo con Google Apps Script o actualizar la guía publicada.
always: false
triggers: guía QA, guia_qa, GUIA_QA, Apps Script, bloques PL/SQL de ejemplo, tablero QA, compartir con QA, generar_guia_qa
---

# Guía QA de una forma

**Varios paquetes (2026-12-11).** La guía reúne los paquetes de la forma (hoy `PKG_RGSTRO_SNSTROS` y `PKG_LQDCN_SNSTROS`) con un selector en el encabezado. Se declaran en `tools/guia_qa_paquetes.py` (corrida, alias, operaciones con nivel, campos obligatorios, salidas y avisos, y textos de lectura). Se escribe en la carpeta de la corrida de registro. `GUIA_QA.json` tiene `comun` y `paquetes[]`. `check_config` falla si las operaciones públicas o los campos de la configuración no coinciden con `design.json`. Para sumar un paquete, agrega su entrada y regenera; los tipos de salida que falten en `design.json` se leen de la especificación `.pks`.
- Un caso ejecutado de una operación de solo lectura sin lista `casos` en el escenario (liquidación) toma los datos del escenario base y de `operaciones_solo_lectura`; si no, queda en plantilla.
- El paquete de liquidación no tiene trazas `[TRZ]`: la guía rápida explica `RESULTADO`, `ANTES/DESPUES` y `FILA`.

La guía **solo muestra fragmentos PL/SQL de referencia**: no se conecta a Oracle ni ejecuta nada. La persona de QA copia el bloque y lo corre en su cliente SQL. Si alguien pide ejecutar desde la guía, no se hace.

## Generar

```powershell
python -X utf8 tools/generar_guia_qa.py --corrida IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS
```

Lee `design.json`, `rules.json`, `reglas_titulos.json`, `casos_prueba.json`, `escenario_pruebas.json`, `pruebas_ejecutadas.json` y los dos `PRUEBAS_SQL_*.sql`. Es determinista y sin LLM. Escribe en `runs/<corrida>/guia_qa/`:

- `GUIA_QA.html` (autónomo, abre con doble clic) y `GUIA_QA.json`.
- `appsscript/`: `Code.gs`, `Index.html`, `Datos.html` y `appsscript.json`.

La plantilla está en `tools/guia_qa/plantilla.html` y `tools/guia_qa/Code.gs`. El estilo sale de la skill `estilo-bolivar-html` (CSS inline, sin CDN).

## Qué contiene y cómo se calcula

- **4 operaciones públicas** con bloques por caso. Solo ellas se llaman desde fuera; los procedimientos privados se prueban a través de la operación que los alcanza (grafo `llama_a`) y se observan con la traza `[TRZ]`.
- **Estado de un caso:** `ejecutado` si está en `pruebas_ejecutadas.json` con resultado OK, `falla` si se corrió y no dio lo esperado (se muestra "Ejecutado con falla" con el código y la regla obtenidos; los casos `TC-HALLAZGO-*` quedan así a propósito), y `plantilla` si no se corrió. Hasta el 2026-12-11 un caso en FALLA salía como "Con datos reales": no vuelvas a contar como verificado algo que no pasó. Un caso ejecutado trae sus datos reales y su bloque sale de `escenario_pruebas.json`; una plantilla trae `COMPLETAR`. **No hay forma de marcar un caso como ejecutado sin correrlo**: ver la skill `factory-barrido-casos`.
- **Estado de una regla:** `verificada` si alguno de sus casos está ejecutado.
- **Títulos de reglas:** `reglas_titulos.json` usa como clave el RN (`RN-071`) para las reglas aplicables y el id del catálogo (`R-G1-008`) para las descartadas. Busca primero por RN y luego por id; si no hay título, resume la descripción sin cortar palabras (`short_text`).
- **Nivel de cada bloque:** solo lectura, ensayo con `ROLLBACK` (`P_CONFIRMAR => FALSE`) o escribe con `COMMIT` (los de `PRUEBAS_SQL_COMMIT.sql`, con `V_AUTORIZO`). Los ensayos de alta dejan filas en `CO532_AUD_DIST`; la guía lo avisa.
- Se omiten del texto: el host de Oracle, las credenciales, los comandos `tools/` y los valores obtenidos de las comprobaciones.

## Publicar en Google Apps Script

1. Proyecto nuevo en script.google.com. Copia `Code.gs`, `Index.html` y `Datos.html`. Los nombres deben ser exactamente `Index` y `Datos`.
2. `appsscript.json` no se sube como un archivo más: en **Configuración del proyecto** activa "Mostrar el archivo de manifiesto", ábrelo y pega el contenido. Es opcional si en la implementación pones "Ejecutar como: usuario que accede" y "Acceso: cualquier persona del dominio".
3. **Implementar → Nueva implementación → Aplicación web.** Comparte la URL `/exec`, no la del editor.
4. Antes de publicar, confirma con seguridad de la información que se pueden subir a Google los números de solicitud y siniestro de DEV.

### Actualizar la guía publicada

1. Regenera. Reemplaza `Datos.html` (trae los datos) y `Index.html` solo si cambió el diseño.
2. **Implementar → Administrar implementaciones → lápiz → Nueva versión → Implementar.** La URL `/exec` sirve la versión publicada, no el código guardado: sin este paso el equipo ve la versión anterior. Editar la implementación conserva la URL; crear una nueva la cambia.
3. Quién la abre: el campo "Quién tiene acceso" de la implementación (debe ser el dominio). Quién edita: el botón de compartir del editor. Apps Script no muestra el historial de visitas por persona.

Alternativas para no copiar a mano: `clasp push` (necesita instalar el paquete desde JFrog y el `scriptId`; no publica la versión) o leer `GUIA_QA.json` desde Drive en `Code.gs` (cambia solo el archivo de datos).

## Lecciones de interfaz (revisadas con capturas de Chrome headless)

- **Local y Apps Script se ven distintos aunque los datos sean iguales (2026-12-11):** casi siempre es el zoom del navegador (la lupa en la barra de direcciones; Ctrl+0 vuelve al 100 %) o el ancho útil. Revisa siempre la portada a 1020 px (Apps Script al 100 %) y a 1400 px. Un hijo de un contenedor flexible que comparte fila con tarjetas se estira a su altura: las etiquetas `.home__meta` se veían como óvalos hasta forzarlas a su propia fila (`flex-basis: 100%`).

Captura sin abrir ventanas: `chrome.exe --headless=new --disable-gpu --user-data-dir=<tmp> --window-size=1400,1500 --screenshot=<png> file:///.../GUIA_QA.html#<vista>/<id>`. Lanza una instancia por vista, con `--user-data-dir` distinto, y espera: tarda unos 15 s por captura. Las vistas se abren por hash (`#operaciones/PRC_REGISTRAR_SINIESTRO`, `#reglas/RN-025`, `#procedimientos/PRC_ORQ_REGISTRAR`, `#codigos`, `#ensayos`, `#guia`).

Problemas que aparecieron y cómo se resolvieron:

- Los títulos de grupo (`.group__title`) no tenían margen superior y se montaban sobre la tarjeta anterior: `margin-top: var(--sb-space-8)`, y cero si es el primero.
- Pasos numerados: usar `display: grid` con una columna de `1.5rem` y un contador CSS pequeño; con `flex` y un círculo de `1.75rem` el número quedaba más grande que el texto.
- Notas en `<pre>` dentro de tarjetas se salían de la caja: usar un párrafo con `white-space: pre-wrap; overflow-wrap: anywhere`.
- Etiquetas (chips) que se parten en dos líneas: `white-space: nowrap`; en tablas, mostrar tres y "+N más".
- Columna "Operaciones" con las cuatro operaciones repetidas: escribir "Todas".
- Títulos de reglas cortados a media palabra: ver `short_text` y la búsqueda por RN.
- Encabezado: recortar la insignia con `text-overflow: ellipsis` y ocultarla en pantallas angostas.
- Apps Script: un `<?` dentro de los datos se toma como scriptlet; el generador lo escapa como `\u003c?` en `Datos.html`, y falla si la plantilla lo trae.
- Un HTML no debe usar `innerHTML` con datos: todo se arma con `createElement` y `textContent`.

## Casos verificados con COMMIT (2026-12-11)

Los éxitos de las operaciones que escriben no pasan por `ejecutar_pruebas`. Para que la guía los cuente, regístralos en `runs/<corrida>/evidencias_exito.json` (`casos: {ID: {fecha, archivo, evidencia}}`): el generador los marca como ejecutados, con la etiqueta "Con COMMIT en DEV" y el texto de evidencia en la ficha, y `clasificar_no_ejecutables.py` deja de contarlos como plantilla.
- Escribe la evidencia **sin números de solicitud ni de siniestro**: cita el archivo del resultado (`EXITO_CONTROLADO/.../RESULTADO_*.md`).
- Agrega un caso solo si el COMMIT prueba exactamente lo que describe (por ejemplo, el aviso en la respuesta del adapter, confirmado por la persona). Los casos de falla de persistencia (1301, 1305...) no se cubren con un éxito.
- Primer registro (2026-12-11): 7 casos (los 3 caminos felices, RN-NEW-49, RN-NEW-95, RN-086 y RN-155-A). La guía queda en 332 casos: 93 con datos reales, 3 hallazgos y 236 en plantilla.
- Cada caso lleva `via`: `commit` (etiqueta "Con COMMIT en DEV") o `ensayo` (etiqueta "Ensayo con ROLLBACK en DEV", para un rechazo confirmado con traza que no se puede llevar al escenario por la barrera ZZ).
- **Comportamientos del registro:** muchos se verifican leyendo con SELECT las filas que dejó un COMMIT (valores por defecto, herencia de claves, estados iniciales). Compara cada caso columna por columna y anota en `COBERTURA_*.md` lo comprobado; no lo cuentes si la columna la sobrescribe otro proceso (CO532 pisa `SNA_USRIO`) o si el valor es intermedio (el cobrador nulo que luego llena RN-155). Segundo registro (2026-12-11): 27 casos más; la guía queda en 120 con datos reales y 209 en plantilla.

## Motivos de los casos en plantilla (2026-12-11)

Antes de generar la guía, ejecuta `python -X utf8 tools/clasificar_no_ejecutables.py --run runs/<corrida>`. Escribe `motivos_no_ejecutables.json` con la categoría y el motivo de cada caso sin escenario, y `generar_guia_qa.py` lo lee y lo muestra en la ficha del caso (`motivo` y `categoria` en `GUIA_QA.json`). Categorías: falla de base, rutina vacía, cálculo sin resultado esperado, éxito con escritura, sin dato en DEV, aviso solo visible en registro exitoso, bloqueado por defecto e inalcanzable.
- Los motivos concretos están en el diccionario `SPECIFIC` de la herramienta (por id de caso); el resto se clasifica por código esperado y operación. Cuando un caso cambie de estado (se ejecuta, aparece un defecto o se descubre que no se puede), actualiza `SPECIFIC` y vuelve a correr la herramienta y el generador.
- Sin el archivo, la guía sale igual, con los casos en plantilla sin motivo.

## Antes de entregar

- [ ] `python -X utf8 tests/docs_check.py check` sin problemas, y `update` si cambió el número de pruebas.
- [ ] La guía abre sin conexión, sin pedidos de red.
- [ ] Hay capturas de Inicio, una operación, una regla, una ficha de procedimiento y los códigos, y se revisaron.
- [ ] Se dijo qué falta: casos en plantilla, y que la vista dentro de Apps Script (iframe, botón Copiar) la valida quien publica.
