---
name: estilo-bolivar-html
description: Aplica el estilo corporativo Grupo Bolívar (sistema de diseño sb-ui, el mismo de td-libertador-consulta-frontend-sai) a HTML de un solo archivo, como tableros, reportes y páginas de resultados que genera la fábrica. Da los tokens (verde #009056, dorado #ffe16f, Roboto), los componentes sb-* (encabezado, botones, tarjetas, tablas, etiquetas, campos) y las reglas de accesibilidad. Úsalo cuando generes o modifiques un HTML que deba verse corporativo.
always: false
triggers: estilo bolivar, estilo corporativo, sb-ui, grupo bolivar, tablero html, reporte html, tema corporativo
---
# estilo-bolivar-html

Hace que un HTML autónomo (sin servidor ni CDN) tome el aspecto del frontend corporativo `td-libertador-consulta-frontend-sai`.
La fuente de verdad de los tokens es ese proyecto (`src/styles/tokens.css`); aquí solo hay copias sincronizadas.

## Archivos (carpeta `assets/`)

| Archivo | Qué es | Se edita a mano |
|---|---|---|
| `tokens.css` | Variables `--sb-*` de Grupo Bolívar, copia literal del frontend | No: `scripts/sincronizar_estilo.py` |
| `fuentes.css` | Roboto latin 400, 500 y 700 embebida en base64 | No: `scripts/sincronizar_estilo.py` |
| `componentes.css` | Componentes genéricos `sb-*` y el estilo base de `body` | Sí, con cuidado: son los que comparte todo HTML |
| `tablero.css` | Patrones propios del tablero (estructura con barra lateral, bloque de bienvenida, iconos, indicadores, flujo por etapas, barras, lista de documentos) | Sí |
| `markdown.css` | Vista previa de documentos markdown con apariencia tipo Obsidian (oscuro por defecto, con modo claro) | Sí |

El orden de carga es siempre `fuentes.css`, `tokens.css`, `componentes.css` y, si aplica, `tablero.css`, `markdown.css` o un CSS propio del HTML.
`markdown.css` es la excepción de color: la lectura de documentos usa una paleta oscura tipo Obsidian en variables `--md-*`, con el verde `sb-ui` como acento. El generador del
tablero (`factory/dashboard_html.py`) los lee de esta carpeta y los inserta en una etiqueta `<style>`, así el resultado sigue siendo un solo archivo.

## Cómo aplicarlo a un HTML nuevo

1. Inserta los cuatro CSS (o los tres primeros si no hay patrones propios) dentro de `<style>`. No enlaces archivos externos: el HTML se comparte suelto.
2. Estructura semántica: `header.sb-header` con la marca y el `h1` (uno solo por página), `nav` para la navegación (barra lateral si hay varias secciones; ver "Patrones del tablero"), `main` para el contenido y `section` por bloque.
3. Usa las clases `sb-*` de la tabla de abajo. No inventes colores: todo sale de `var(--sb-...)`.
4. Si falta un patrón, créalo en un CSS propio con tokens, con nombres en minúsculas y BEM (`bloque__elemento--modificador`). No lo agregues a `componentes.css` salvo que lo vayan a usar varios HTML.
5. Abre el resultado y compáralo con la aplicación del frontend: encabezado verde con degradado, marca dorada, botones en píldora, tarjetas con radio grande, tablas con encabezado verde claro.

## Componentes

| Necesidad | Clase | Notas |
|---|---|---|
| Encabezado | `sb-header` con `sb-brand__mark` (marca dorada), `h1` y `sb-header__badge` | Degradado `--sb-gradient-primary` |
| Botón principal | `sb-btn sb-btn--primary` | Verde, forma de píldora |
| Botón secundario | `sb-btn sb-btn--ghost` | Borde verde claro. `sb-btn--secondary` es el dorado |
| Tarjeta | `sb-card` (+ `sb-card__body`) | Radio `--sb-radius-lg`, sombra `--sb-shadow-xs` |
| Campo | `sb-field` con `label`, y `sb-input` en `input`, `select` o `textarea` | Foco: borde verde y halo `--sb-primary-l200` |
| Tabla | `div.sb-table-wrap > table.sb-table` (`sb-table--dense` para tablas chicas) | Encabezado `--sb-primary-l400` |
| Estado | `sb-badge sb-badge--success`, `--warning`, `--error`, `--info`, `--neutral` | Nunca comuniques el estado solo con color: lleva texto |
| Texto secundario | `sb-muted` | |
| Título de bloque | `sb-section-title` | Verde oscuro |

Mapa de estados que usa el tablero: correcto → `success`, atención → `warning`, error o bloqueo → `error`, sin dato → `neutral`.

## Patrones del tablero (`tablero.css`)

Réplica de la estructura de `app.component` y de `inicio` del frontend. Son del tablero hasta que otro HTML los necesite; entonces se pasan a un CSS compartido.

| Necesidad | Clases | Notas |
|---|---|---|
| Estructura de página | `div.layout` > `header.sb-header.app-header`, `aside.app-sidebar`, `main.app-content` | Rejilla de dos columnas (`--sb-sidebar-width`). El encabezado queda fijo |
| Plegar la barra lateral | `button.hamburger` y el modificador `layout--collapsed` | Con `aria-controls` hacia el `aside` y `aria-expanded` al día. Con menos de 62 rem la barra pasa a panel sobrepuesto y parte plegada |
| Navegación | `nav.sidenav` > `div.nav-group` > `span.nav-group__title` y `button.nav-item` | La página activa lleva la clase `on` y `aria-current="page"` |
| Bloque de bienvenida | `section.hero.sb-card` con `hero__text` y `hero__stats` > `hero__stat` (`__stat-icon`, `__stat-num`, `__stat-label`) | Degradado verde, cifras en dorado. Úsalo una vez, en la portada |
| Título de grupo | `h2.group__title` | Verde oscuro con línea inferior `--sb-primary-l200` |
| Título de sección con icono | `h3.section__title` con un `.icon` antes del texto | El icono va en verde corporativo |
| Icono | `svg.icon` | Trazo de 2 px con `currentColor`; hereda el color del texto. Mide 1,25 rem (1 rem dentro de `.sb-btn`) |

### Iconos

No hay CDN ni fuente de iconos. Cada icono es un `<path>` de 24 × 24 con trazo, guardado en el mapa `ICONS` del script de `factory/dashboard_html.py` y creado con `icon(nombre)`, que usa `createElementNS` (nunca `innerHTML`) y marca el SVG con `aria-hidden="true"`.

- Iconos disponibles: `menu`, `dashboard`, `help`, `database`, `clock`, `download`, `arrow`, `back`, `layers`, `bolt`, `table`, `pencil`, `folder`, `shield`, `package`.
- Para uno nuevo, agrega su trazo al mapa con el mismo estilo (24 × 24, sin relleno, líneas y esquinas redondeadas). No traigas imágenes externas.
- Un icono nunca es el único portador del significado: acompáñalo de texto o de un `aria-label` en el botón que lo contiene.

## Tokens que más se usan

- Verde corporativo `--sb-primary` `#009056` (oscuros `--sb-primary-d300`/`d200`, claros `--sb-primary-l300`/`l400`).
- Dorado `--sb-secondary` `#ffe16f` y `--sb-secondary-d400` `#ffc918`.
- Grises `--sb-gray-*`; fondo de página `--sb-gray-l300`; texto `--sb-black`.
- Retroalimentación: `--sb-error`, `--sb-warning`, `--sb-info`, `--sb-success` (y sus `-l400`).
- Espaciado en escala de 4 px (`--sb-space-1` a `--sb-space-12`), radios `--sb-radius-sm|md|lg|pill`, sombras `--sb-shadow-xs|s|m|l`.
- Tipografía `--sb-font-family` (`'Bolivar', 'Roboto', sans-serif`). La fuente `Bolivar` no está disponible fuera de la aplicación corporativa, así que se ve Roboto.

## Reglas obligatorias

- Accesibilidad: todo campo con `label`; contraste AA; foco visible (los tokens ya traen `:focus-visible`; nunca `outline: none` sin reemplazo); `prefers-reduced-motion` respetado (viene en `tokens.css`).
- Sin estilos inline salvo valores dinámicos puntuales, como el ancho de una barra de avance.
- Unidades relativas (`rem`, `fr`, `minmax()`); `px` solo para bordes y detalles finos.
- Nada de datos en `innerHTML`: construye el DOM con `textContent` o `createElement`. Los datos embebidos en un `<script type="application/json">` escapan `</` como `<\/`.
- Un solo archivo HTML: sin CDN, sin imágenes externas, sin fuentes externas.

## Sincronizar con el frontend

Cuando cambie el sistema de diseño en `td-libertador-consulta-frontend-sai`:

```powershell
python .kiro\skills\estilo-bolivar-html\scripts\sincronizar_estilo.py
python orchestrator.py ... --fase tablero
```

El script usa la ruta por defecto del frontend o la variable de entorno `SAI_FRONTEND`. Necesita `node_modules` instalado en el frontend para las fuentes.

## Antes de entregar

- [ ] El HTML abre sin conexión y no hace pedidos de red.
- [ ] Solo hay un `h1` y la jerarquía de encabezados no salta niveles.
- [ ] Los colores salen de `var(--sb-...)`; no hay `#hex` en el HTML ni en el CSS propio.
- [ ] Botones, campos y tablas usan clases `sb-*`.
- [ ] Se navega con el teclado y el foco se ve.
- [ ] Si hay barra lateral: el botón hamburguesa la pliega, `aria-expanded` cambia y con menos de 62 rem se abre como panel y se cierra al elegir una sección.
- [ ] Los iconos son SVG en línea con `aria-hidden="true"`, y cada botón con icono tiene texto o `aria-label`.
- [ ] Se comparó visualmente con el frontend corporativo. Esto lo hace una persona: el generador no puede verificarlo.
