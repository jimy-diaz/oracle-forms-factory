"""Plantilla del tablero: un solo HTML sin dependencias externas que lee los datos embebidos (sin servidor)."""
import json

from factory.config import FACTORY_ROOT
from factory.dashboard_docs_js import DOCS_JS

DOCS_JS_PLACEHOLDER = "__JS_DOCUMENTOS__"
DATA_PLACEHOLDER = "__DATOS__"
STYLE_PLACEHOLDER = "__ESTILO__"
STYLE_DIR = FACTORY_ROOT / ".kiro" / "skills" / "estilo-bolivar-html" / "assets"
STYLE_FILES = ("fuentes.css", "tokens.css", "componentes.css", "tablero.css", "markdown.css")


def load_style() -> str:
    """CSS corporativo Grupo Bolívar de la skill estilo-bolivar-html, en el orden de carga que ella define.

    Raises:
        FileNotFoundError: si falta algún archivo; se regeneran con scripts/sincronizar_estilo.py de la skill.
    """
    parts = []
    for name in STYLE_FILES:
        path = STYLE_DIR / name
        if not path.is_file():
            raise FileNotFoundError(f"Falta {path}; ejecuta .kiro/skills/estilo-bolivar-html/scripts/sincronizar_estilo.py")
        parts.append(path.read_text(encoding="utf-8"))
    return "\n".join(parts)


def render_dashboard(payload: dict) -> str:
    """HTML completo del tablero.

    Args:
        payload: {"generado": str, "corridas": [{"nombre", "metricas", "preguntas", "respuestas"}]}.
    Returns:
        Texto HTML. Los datos se embeben como JSON con `</` escapado, para que ningún texto cierre la etiqueta script.
    """
    data = json.dumps(payload, ensure_ascii=False).replace("</", "<\\/")
    page = TEMPLATE.replace(DOCS_JS_PLACEHOLDER, DOCS_JS).replace(STYLE_PLACEHOLDER, load_style())
    return page.replace(DATA_PLACEHOLDER, data)


TEMPLATE = r"""<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tablero de la fábrica de reglas</title>
<style>__ESTILO__</style>
</head>
<body>
<div class="layout" id="layout">
<header class="sb-header app-header">
  <button class="hamburger" id="menuToggle" type="button" aria-label="Alternar menú" aria-controls="menu" aria-expanded="true"></button>
  <span class="sb-brand__mark">SAI</span><h1>Tablero de la fábrica de reglas</h1><span class="sb-header__spacer"></span><span class="sb-header__badge" id="generado"></span>
</header>
<aside class="app-sidebar" id="menu"><nav class="sidenav" id="tabs" aria-label="Secciones del tablero"></nav></aside>
<main class="app-content">
  <section id="tab-resumen"></section>
  <section id="tab-preguntas" hidden></section>
  <section id="tab-objetos" hidden></section>
  <section id="tab-estimacion" hidden></section>
  <section id="tab-exportar" hidden></section>
</main>
</div>
<script id="data" type="application/json">__DATOS__</script>
<script>
"use strict";
const DATA = JSON.parse(document.getElementById('data').textContent);
const STORE = 'tablero_fabrica_v1';
const OWNERS = ['negocio', 'arquitectura', 'dba', 'otros'];
const STATES = ['abierta', 'respondida', 'descartada', 'cubierta'];
const PRIOS = ['alta', 'media', 'baja'];
const KINDS = { decision_diseno: 'Decisión de diseño', pendiente_codigo: 'Pendiente en código', regla_implicita: 'Regla implícita' };
const EDITABLE = ['estado', 'responsable', 'prioridad', 'respuesta', 'responde', 'fecha'];
const saved = JSON.parse(localStorage.getItem(STORE) || '{}');
const state = { edits: saved.edits || {}, minutes: saved.minutes || { decision_diseno: 20, pendiente_codigo: 10, regla_implicita: 3 },
  detail: null,
  filter: { run: '', owner: '', status: 'abierta', prio: '', kind: 'explicit', text: '' }, expanded: null,
  obj: { run: '', kind: '', flag: '', onlyRules: true, onlyOpen: false, text: '', expanded: null } };

const ICONS = {
  menu: 'M4 6h16M4 12h16M4 18h16',
  dashboard: 'M3 3h8v8H3z M13 3h8v5h-8z M13 12h8v9h-8z M3 15h8v6H3z',
  help: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z M9.1 9a3 3 0 0 1 5.8 1c0 2-3 3-3 3 M12 17h.01',
  database: 'M4 6c0-1.7 3.6-3 8-3s8 1.3 8 3-3.6 3-8 3-8-1.3-8-3z M4 6v6c0 1.7 3.6 3 8 3s8-1.3 8-3V6 M4 12v6c0 1.7 3.6 3 8 3s8-1.3 8-3v-6',
  clock: 'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z M12 7v5l3 2',
  download: 'M12 3v12 M7 10l5 5 5-5 M4 21h16',
  arrow: 'M5 12h14 M13 6l6 6-6 6',
  back: 'M19 12H5 M11 6l-6 6 6 6',
  layers: 'M12 3l9 5-9 5-9-5 9-5z M3 13l9 5 9-5',
  bolt: 'M13 2L4 14h7l-1 8 9-12h-7z',
  table: 'M3 5h18v14H3z M3 10h18 M9 5v14',
  pencil: 'M4 20l4-1 11-11-3-3L5 16z M14 6l3 3',
  folder: 'M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
  shield: 'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6l8-3z M9 12l2 2 4-4',
  package: 'M12 3l8 4v10l-8 4-8-4V7l8-4z M4 7l8 4 8-4 M12 11v10'
};
const SVG_NS = 'http://www.w3.org/2000/svg';
function icon(name) {
  const svg = document.createElementNS(SVG_NS, 'svg'), path = document.createElementNS(SVG_NS, 'path');
  svg.setAttribute('viewBox', '0 0 24 24'); svg.setAttribute('class', 'icon'); svg.setAttribute('aria-hidden', 'true');
  path.setAttribute('d', ICONS[name]);
  svg.append(path);
  return svg;
}
const SECTION_ICONS = [['Reglas de negocio', 'layers'], ['Reglas de triggers', 'bolt'], ['Inventario', 'table'], ['Dise', 'pencil'], ['Preguntas', 'help'], ['Documentos', 'folder']];
function sectionIcon(title) { const hit = SECTION_ICONS.find(([prefix]) => title.startsWith(prefix)); return hit ? icon(hit[1]) : null; }
function persist() { localStorage.setItem(STORE, JSON.stringify({ edits: state.edits, minutes: state.minutes })); }
function el(tag, attrs, ...children) {
  const node = document.createElement(tag);
  if (['select', 'input', 'textarea'].includes(tag)) node.className = 'sb-input';
  for (const [key, value] of Object.entries(attrs || {})) {
    if (key === 'class') node.className = (node.className ? node.className + ' ' : '') + value;
    else if (key.startsWith('on')) node.addEventListener(key.slice(2), value);
    else if (value !== false && value !== null && value !== undefined) node.setAttribute(key, value === true ? '' : value);
  }
  for (const child of children.flat()) if (child !== null && child !== undefined) node.append(child instanceof Node ? child : String(child));
  return node;
}
function select(options, value, onchange, labels) {
  const node = el('select', { onchange: (event) => onchange(event.target.value) },
    options.map((option) => el('option', { value: option, selected: option === value }, labels ? labels[option] : option)));
  return node;
}
function effective(run, question) { return Object.assign({}, question, (state.edits[run.nombre] || {})[question.id] || {}); }
function allQuestions() { return DATA.corridas.flatMap((run) => run.preguntas.map((q) => ({ run, q: effective(run, q) }))); }
function setEdit(run, id, field, value) {
  const runEdits = (state.edits[run.nombre] = state.edits[run.nombre] || {});
  const item = (runEdits[id] = runEdits[id] || {});
  item[field] = value;
  if (field === 'estado' && ['respondida', 'descartada'].includes(value) && !item.fecha) item.fecha = new Date().toISOString().slice(0, 10);
  persist();
}
function pct(value) { return value === null || value === undefined ? null : value; }
function bar(label, percent, detail, invert) {
  const value = pct(percent);
  const cls = value === null ? '' : (invert ? (value <= 20 ? 'ok' : value <= 50 ? 'warn' : 'bad') : (value >= 90 ? 'ok' : value >= 60 ? 'warn' : 'bad'));
  return el('div', { class: 'bar' },
    el('div', { class: 'lbl' }, el('span', {}, label), el('span', {}, value === null ? 'sin datos' : value + '% ' + (detail || ''))),
    el('div', { class: 'track' }, el('div', { class: 'fill ' + cls, style: 'width:' + (value || 0) + '%' })));
}
const BADGE_KIND = { ok: 'success', warn: 'warning', bad: 'error', '': 'neutral' };
function badge(text, cls) { return el('span', { class: 'sb-badge sb-badge--' + (BADGE_KIND[cls || ''] || 'neutral') }, text); }
function tbl(attrs, ...children) {
  return el('div', { class: 'sb-table-wrap' }, el('table', Object.assign({ class: 'sb-table' }, attrs), ...children));
}

function heroStat(value, label, iconName) {
  return el('div', { class: 'hero__stat' }, el('span', { class: 'hero__stat-icon' }, icon(iconName)),
    el('span', { class: 'hero__stat-num' }, value), el('span', { class: 'hero__stat-label' }, label));
}
// Bloque de bienvenida del Resumen: mismo patrón que el inicio del frontend corporativo (degradado verde, cifras en dorado).
function hero() {
  const runs = DATA.corridas;
  const gates = runs.flatMap((r) => [r.metricas.gates.gate1, r.metricas.gates.gate2]);
  const open = allQuestions().filter(({ q }) => q.tipo !== 'regla_implicita' && q.estado === 'abierta').length;
  const applying = runs.reduce((sum, r) => sum + r.metricas.reglas.aplican, 0);
  return el('section', { class: 'hero sb-card' },
    el('div', { class: 'hero__text' }, el('h2', {}, 'Avance de la conversión de formas Oracle'),
      el('p', {}, 'Seguimiento de las corridas de la fábrica: reglas de negocio, objetos de base de datos, diseño del paquete y preguntas pendientes de respuesta.')),
    el('div', { class: 'hero__stats' },
      heroStat(runs.length, runs.length === 1 ? 'corrida' : 'corridas', 'package'),
      heroStat(gates.filter((g) => g.aprobado && g.vigente).length + ' de ' + gates.length, 'gates vigentes', 'shield'),
      heroStat(applying, 'reglas aplican', 'layers'),
      heroStat(open, 'preguntas abiertas', 'help')));
}
// Corridas que no se pudieron leer (JSON dañado, archivo ilegible) y mensaje cuando no hay ninguna: el tablero sigue funcionando con el resto.
function unreadableRuns() {
  const failed = DATA.corridas_con_error || [];
  return [
    DATA.corridas.length || failed.length ? null : el('div', { class: 'note' }, 'No hay corridas en runs/. Ejecuta la fábrica para crear la primera.'),
    failed.length ? el('section', { class: 'sb-card section' },
      el('h3', { class: 'section__title' }, 'Corridas que no se pudieron leer (' + failed.length + ')'),
      el('div', { class: 'note' }, 'Revisa o regenera los archivos de la corrida; el resto del tablero no se ve afectado.'),
      el('ul', {}, failed.map((item) => el('li', {}, el('strong', {}, item.nombre), ': ', item.error)))) : null,
  ];
}
function renderSummary() {
  const root = document.getElementById('tab-resumen');
  const run = DATA.corridas.find((r) => r.nombre === state.detail);
  if (run) { renderRunDetail(root, run); return; }
  root.replaceChildren(hero(), el('h2', { class: 'group__title' }, 'Corridas'),
    el('div', { class: 'note' }, 'Haz clic en una corrida para ver su detalle: reglas de negocio, reglas de triggers, inventario, diseño, preguntas y documentos.'),
    el('div', { class: 'grid' }, DATA.corridas.map(card)),
    unreadableRuns());
}
function openRun(name) { state.detail = name; renderSummary(); window.scrollTo(0, 0); }
function goTo(tab, setup) { if (setup) setup(); show(tab); }
// Una tarjeta es un botón si tiene destino: un documento de la corrida (con el encabezado al que saltar) o una pestaña del tablero.
function kpi(value, label, cls, link) {
  const body = [el('div', { class: 'v' }, value === null || value === undefined ? '-' : value), el('div', { class: 'l' }, label)];
  if (!link) return el('div', { class: 'kpi ' + (cls || '') }, body);
  return el('button', { type: 'button', class: 'kpi kpi--link ' + (cls || ''), title: link.hint, onclick: link.go }, body, el('span', { class: 'kpi__go' }, icon('arrow')));
}
function docLink(run, name, heading) {
  const doc = run.detalle.documentos.find((d) => d.nombre === name);
  return doc ? { hint: 'Abrir ' + doc.titulo + (heading ? ' · ' + heading : ''), go: () => openDoc(run, doc, heading) } : null;
}
function tabLink(run, tab, setup, hint) { return { hint, go: () => goTo(tab, () => setup && setup()) }; }
function kpis(...items) { return el('div', { class: 'kpis' }, items); }
function section(title, hint, ...children) {
  return el('section', { class: 'sb-card section' }, el('h3', { class: 'section__title' }, sectionIcon(title), title), hint ? el('div', { class: 'note' }, hint) : null, children);
}
function hbars(counts, labels) {
  const entries = Object.entries(counts || {}).filter(([, v]) => v > 0), max = Math.max(1, ...entries.map(([, v]) => v));
  if (!entries.length) return el('div', { class: 'note' }, 'Sin datos.');
  return el('div', { class: 'hb' }, entries.map(([key, value]) => el('div', { class: 'row' },
    el('span', { class: 'k' }, (labels && labels[key]) || key), el('span', { class: 'track' }, el('span', { class: 'fill', style: 'width:' + Math.round(100 * value / max) + '%' })), el('span', { class: 'n' }, value))));
}
function miniTable(headers, rows) {
  return tbl({ class: 'sb-table sb-table--dense' }, el('thead', {}, el('tr', {}, headers.map((h) => el('th', {}, h)))),
    el('tbody', {}, rows.map((row) => el('tr', {}, row.map((cell) => el('td', {}, cell))))));
}
function stepper(stages) {
  return el('div', { class: 'stepper' }, stages.map((s, i) => el('div', { class: 'step ' + s.estado, title: s.detalle },
    el('span', { class: 'dot' }, s.estado === 'ok' ? '✓' : s.estado === 'alerta' ? '!' : i + 1), el('span', { class: 'sn' }, s.nombre), s.detalle ? el('small', {}, s.detalle) : null)));
}
const RULES_DOC = 'REGLAS_CONSOLIDADAS.md', OBJECTS_DOC = 'OBJETOS_BD.md', INVENTORY_DOC = 'INVENTARIO_TABLAS_TRIGGERS.md', OPERATIONS_DOC = 'OPERACIONES_BD.md', DESIGN_DOC = 'design.md';
const SCOPE_LABEL = (run) => (/^F\d+/.test((run.detalle.reglas.por_alcance[0] || {}).id || '') ? 'Funcionalidad' : 'Novedad');
function rulesSection(run) {
  const m = run.metricas, r = run.detalle.reglas, recall = m.recall;
  return section('Reglas de negocio', 'Extraídas del código y la documentación de la forma, ya clasificadas. Fuente: rules.json.',
    kpis(kpi(m.reglas.aplican, 'aplican al paquete', 'ok', docLink(run, RULES_DOC, '2. Reglas que aplican')), kpi(m.reglas.total, 'reglas en total', '', docLink(run, RULES_DOC, '1. Resumen')),
      kpi(r.por_modo.adaptada || 0, 'adaptadas a la API', '', docLink(run, RULES_DOC, '3. Reglas adaptadas')), kpi(r.por_modo.descartada || 0, 'descartadas', '', docLink(run, RULES_DOC, '4. Reglas descartadas')),
      kpi(recall.pct === null ? '-' : recall.pct + '%', 'catálogo RN cubierto' + (recall.total ? ' (' + recall.cubiertos + '/' + recall.total + ')' : ''), '', docLink(run, 'recall.md')),
      kpi(r.del_requerimiento, 'vienen del requerimiento', '', docLink(run, RULES_DOC, '1. Resumen'))),
    el('div', { class: 'cols' }, el('div', {}, el('h4', {}, 'Por tipo'), hbars(r.por_tipo)),
      el('div', {}, el('h4', {}, 'Por confianza'), hbars(r.por_confianza), el('h4', {}, 'Por modo de aplicación'), hbars(r.por_modo))),
    r.por_alcance.length > 1 ? el('div', {}, el('h4', {}, 'Por ' + SCOPE_LABEL(run).toLowerCase()),
      miniTable([SCOPE_LABEL(run), 'Reglas', 'Aplican', 'Descartadas'], r.por_alcance.map((s) => [s.id, s.total, s.aplican, s.total - s.aplican]))) : null,
    r.tablas_top.length ? el('div', {}, el('h4', {}, 'Tablas con más reglas'), hbars(Object.fromEntries(r.tablas_top.map((t) => [t.tabla, t.reglas])))) : null);
}
function triggersSection(run) {
  const o = run.metricas.objetos, objects = run.objetos || [];
  const rules = run.preguntas.filter((q) => q.tipo === 'regla_implicita').map((q) => effective(run, q));
  const byState = (s) => rules.filter((q) => q.estado === s).length;
  const perObject = {};
  rules.forEach((q) => { perObject[q.origen] = (perObject[q.origen] || 0) + 1; });
  const top = Object.entries(perObject).sort((a, b) => b[1] - a[1]).slice(0, 10);
  const objectsTab = (kind, flag, onlyOpen) => tabLink(run, 'objetos', () => { Object.assign(state.obj, { run: run.nombre, kind: kind || '', flag: flag || '', onlyOpen: !!onlyOpen, onlyRules: !kind && !flag, text: '', expanded: null }); },
    'Abrir la pestaña Objetos de BD' + (kind || flag ? ' filtrada' : ''));
  return section('Reglas de triggers y rutinas de la base de datos',
    'Lo que hacen por dentro los triggers y rutinas que la forma dispara o invoca. Fuente: objetos_bd y objetos_resumen.',
    !o.existe ? el('div', { class: 'note' }, 'Aún no se ejecutó la fase objetos_bd en esta corrida.') : null,
    o.existe ? kpis(kpi(o.analizados + ' de ' + o.encontrados, 'objetos analizados', '', docLink(run, OBJECTS_DOC, '1. Triggers de base de datos')), kpi(objects.filter((x) => x.tipo === 'trigger').length, 'triggers', '', objectsTab('trigger')),
      kpi(objects.filter((x) => x.tipo === 'rutina').length, 'rutinas', '', docLink(run, OBJECTS_DOC, '3. Rutinas de paquetes')), kpi(objects.filter((x) => x.transacciones.length).length, 'con COMMIT o ROLLBACK', 'warn', docLink(run, OBJECTS_DOC, '4. Control transaccional')),
      kpi(objects.filter((x) => x.usa_user).length, 'registran USER', 'warn', objectsTab('', 'user')), kpi(objects.filter((x) => x.autonoma).length, 'transacción autónoma', '', objectsTab('', 'auto')),
      kpi(o.no_analizados, 'sin analizar (deshabilitados)', '', docLink(run, OBJECTS_DOC, '6. Objetos no analizados'))) : null,
    rules.length ? kpis(kpi(rules.length, 'reglas implícitas propuestas', '', objectsTab('')), kpi(byState('abierta'), 'por confirmar', 'warn', objectsTab('', '', true)), kpi(byState('cubierta'), 'ya en el catálogo', 'ok', docLink(run, OBJECTS_DOC, '9. Reglas implícitas')),
      kpi(byState('respondida'), 'confirmadas', '', objectsTab('')), kpi(byState('descartada'), 'descartadas', '', objectsTab(''))) :
      (o.existe ? el('div', { class: 'note' }, 'Sin reglas implícitas: ejecuta la fase objetos_resumen para obtenerlas.') : null),
    top.length ? el('div', {}, el('h4', {}, 'Objetos con más reglas implícitas'), hbars(Object.fromEntries(top))) : null,
    objects.length ? el('p', {}, el('button', { class: 'sb-btn sb-btn--primary', onclick: () => goTo('objetos', () => { state.obj.run = run.nombre; state.obj.expanded = null; }) }, 'Ver todos los objetos y sus reglas')) : null);
}
function inventorySection(run) {
  const inv = run.detalle.inventario;
  if (!inv) return section('Inventario de la forma', null, el('div', { class: 'note' }, 'No se encontró el .fmt de esta forma para calcular el inventario.'));
  const ops = inv.operaciones, rows = inv.tablas_escritas_detalle;
  return section('Inventario de la forma', 'Tablas, triggers y operaciones sobre base de datos que se leen del .fmt (análisis estático) y del diccionario de la base.',
    kpis(kpi(inv.tablas, 'tablas referenciadas', '', docLink(run, INVENTORY_DOC, '1. Tablas')), kpi(inv.tablas_escritas, 'se escriben por código', 'warn', docLink(run, OPERATIONS_DOC, '1. Matriz tabla')),
      kpi(inv.tablas_solo_lectura, 'solo lectura', '', docLink(run, INVENTORY_DOC, '1. Tablas')),
      kpi(inv.triggers_forma, 'triggers de la forma', '', docLink(run, INVENTORY_DOC, '3. Triggers de la forma')), kpi(inv.program_units, 'program units', '', docLink(run, INVENTORY_DOC, '4. Program units')),
      kpi(inv.bloques_con_tabla, 'bloques con tabla base', '', docLink(run, OPERATIONS_DOC, '5. DML implícito')),
      kpi(inv.listas_de_valores, 'listas de valores', '', docLink(run, INVENTORY_DOC, '6. Record groups')), kpi(inv.unidades_con_transaccion, 'unidades con COMMIT/ROLLBACK', 'warn', docLink(run, OPERATIONS_DOC, '4. Control transaccional')),
      kpi(inv.rutinas_externas, 'rutinas de paquetes que invoca', '', docLink(run, OPERATIONS_DOC, '6. Llamadas a paquetes')),
      kpi(inv.triggers_bd ? inv.triggers_bd_habilitados + ' de ' + inv.triggers_bd : '-', 'triggers de BD habilitados', '', docLink(run, INVENTORY_DOC, '5. Triggers de base de datos')),
      kpi(inv.columnas_en_diccionario, 'tablas con columnas en el diccionario', '', docLink(run, INVENTORY_DOC, '2. Columnas por tabla'))),
    el('div', { class: 'cols' }, el('div', {}, el('h4', {}, 'Sentencias SQL en el código de la forma'), hbars({ INSERT: ops.INSERT, UPDATE: ops.UPDATE, 'DELETE/MERGE': ops.DELETE + ops.MERGE, SELECT: ops.SELECT })),
      el('div', {})),
    rows.length ? el('div', {}, el('h4', {}, 'Tablas que escribe el código (' + rows.length + ')'),
      miniTable(['Tabla', 'INSERT', 'UPDATE', 'DELETE', 'SELECT', 'Bloque base', 'Triggers de BD'],
        rows.slice(0, 25).map((x) => [x.tabla, x.insert || '', x.update || '', x.delete || '', x.select || '', x.bloque.join(', '), x.triggers_bd ? x.triggers_habilitados + ' habilitados de ' + x.triggers_bd : '']),
      ), rows.length > 25 ? el('div', { class: 'note' }, 'Se muestran las 25 con más escrituras; el resto está en OPERACIONES_BD.md.') : null) : null);
}
function designSection(run) {
  const m = run.metricas, d = m.diseno, c = m.codigo, ops = run.detalle.operaciones_publicas;
  return section('Diseño y paquete generado', 'Fuente: design.json, el código generado y report.md.',
    !d.existe ? el('div', { class: 'note' }, 'Aún no hay diseño.') : kpis(kpi(d.procedimientos, 'procedimientos', '', docLink(run, DESIGN_DOC, 'Procedimientos')), kpi(d.publicas, 'operaciones públicas', '', docLink(run, DESIGN_DOC, 'Procedimientos')),
      kpi(d.codigos, 'códigos de resultado', '', docLink(run, DESIGN_DOC, 'Códigos de resultado')),
      kpi(d.abiertas, 'decisiones abiertas del diseño', d.abiertas ? 'warn' : 'ok', docLink(run, DESIGN_DOC, 'Decisiones abiertas')),
      kpi(c.generado ? c.kb_cuerpo + ' KB' : '-', 'cuerpo del paquete', '', docLink(run, run.metricas.paquete + '.pkb')),
      kpi(c.hallazgos === null ? '-' : c.hallazgos, 'hallazgos de verify', c.hallazgos ? 'bad' : 'ok', docLink(run, 'report.md')),
      kpi(c.generado ? c.pendientes : '-', 'comentarios PENDIENTE', c.pendientes ? 'warn' : 'ok', docLink(run, run.metricas.paquete + '.pkb'))),
    ops.length ? el('div', {}, el('h4', {}, 'Operaciones públicas'), el('div', { class: 'badges' }, ops.map((n) => badge(n, '')))) : null);
}
function questionsSection(run) {
  const questions = run.preguntas.map((q) => effective(run, q)).filter((q) => q.tipo !== 'regla_implicita');
  const open = questions.filter((q) => q.estado === 'abierta');
  const count = (owner, prio) => open.filter((q) => q.responsable === owner && q.prioridad === prio).length;
  return section('Preguntas abiertas', 'Decisiones del diseño y pendientes del código, sin las reglas implícitas. El responsable es una sugerencia que se puede cambiar.',
    questions.length ? miniTable(['Responsable', 'Alta', 'Media', 'Baja', 'Total'], [...OWNERS.map((o) => [o, count(o, 'alta'), count(o, 'media'), count(o, 'baja'), open.filter((q) => q.responsable === o).length]),
      ['Total', open.filter((q) => q.prioridad === 'alta').length, open.filter((q) => q.prioridad === 'media').length, open.filter((q) => q.prioridad === 'baja').length, open.length]]) :
      el('div', { class: 'note' }, 'Esta corrida no tiene preguntas abiertas registradas.'),
    el('p', {}, el('button', { class: 'sb-btn sb-btn--primary', onclick: () => goTo('preguntas', () => { state.filter.run = run.nombre; state.filter.status = 'abierta'; state.filter.kind = 'explicit'; }) }, 'Ver y responder las preguntas de esta corrida')));
}
__JS_DOCUMENTOS__
function renderRunDetail(root, run) {
  const m = run.metricas;
  root.replaceChildren(
    el('button', { class: 'sb-btn sb-btn--ghost', onclick: () => { state.detail = null; renderSummary(); } }, icon('back'), ' Todas las corridas'),
    el('h2', { class: 'title' }, m.paquete), el('div', { class: 'sub' }, 'Forma ' + m.forma + ' · ' + run.nombre),
    el('div', { class: 'badges' }, ...['gate1', 'gate2'].map((g, i) => { const info = m.gates[g];
      return badge('Gate ' + (i + 1) + ': ' + (!info.aprobado ? 'sin aprobar' : info.vigente ? 'vigente (' + info.por + ', ' + info.fecha + ')' : 'NO vigente'), !info.aprobado ? 'warn' : info.vigente ? 'ok' : 'bad'); })),
    stepper(run.detalle.etapas), rulesSection(run), triggersSection(run), inventorySection(run), designSection(run), questionsSection(run), documentsSection(run));
}
function liveQuestionStats(run) {
  const explicit = run.preguntas.map((q) => effective(run, q)).filter((q) => q.tipo !== 'regla_implicita');
  const answered = explicit.filter((q) => ['respondida', 'descartada'].includes(q.estado)).length;
  return { total: explicit.length, answered, pct: explicit.length ? Math.round(100 * answered / explicit.length) : null };
}
function card(run) {
  const m = run.metricas, live = liveQuestionStats(run);
  const gate = (name, info) => badge(name + ': ' + (!info.aprobado ? 'sin aprobar' : info.vigente ? 'vigente (' + info.por + ')' : 'NO vigente'), !info.aprobado ? 'warn' : info.vigente ? 'ok' : 'bad');
  const code = m.codigo;
  return el('div', { class: 'sb-card card card--clickable', onclick: () => openRun(run.nombre) },
    el('h3', {}, m.paquete), el('div', { class: 'sub' }, 'Forma ' + m.forma + ' · clic para ver el detalle →'),
    bar('Reglas que aplican', m.reglas.pct_aplican, m.reglas.aplican + ' de ' + m.reglas.total),
    bar('Catálogo RN del documento cubierto', m.recall.pct, m.recall.total ? m.recall.cubiertos + ' de ' + m.recall.total : ''),
    m.objetos.existe ? bar('Objetos de BD analizados', m.objetos.pct_analizados, m.objetos.analizados + ' de ' + m.objetos.encontrados) : null,
    m.objetos.existe ? bar('Objetos con resumen de negocio', m.objetos.pct_resumen, m.objetos.con_resumen === null ? '' : m.objetos.con_resumen + ' de ' + m.objetos.analizados) : null,
    bar('Preguntas respondidas (sin reglas implícitas)', live.pct, live.answered + ' de ' + live.total),
    el('div', { class: 'badges' },
      gate('Gate 1', m.gates.gate1), gate('Gate 2', m.gates.gate2),
      m.diseno.existe ? badge(m.diseno.procedimientos + ' procedimientos · ' + m.diseno.publicas + ' públicas') : badge('sin diseño', 'warn'),
      code.generado ? badge('verify: ' + (code.hallazgos === null ? 'sin reporte' : code.hallazgos + ' hallazgos'), code.hallazgos === 0 ? 'ok' : code.hallazgos === null ? 'warn' : 'bad') : badge('paquete sin generar', 'warn'),
      code.generado ? badge(code.pendientes + ' PENDIENTE en código', code.pendientes ? 'warn' : 'ok') : null,
      m.preguntas.implicitas ? badge(m.preguntas.implicitas_cubiertas + ' de ' + m.preguntas.implicitas + ' reglas implícitas ya en el catálogo') : null));
}

function visibleRows() {
  const f = state.filter, text = f.text.trim().toLowerCase();
  return allQuestions().filter(({ run, q }) =>
    (!f.run || run.nombre === f.run) && (!f.owner || q.responsable === f.owner) && (!f.status || q.estado === f.status) &&
    (!f.prio || q.prioridad === f.prio) &&
    (f.kind === 'explicit' ? q.tipo !== 'regla_implicita' : !f.kind || q.tipo === f.kind) &&
    (!text || (q.pregunta + ' ' + q.propuesta + ' ' + q.ref + ' ' + q.origen + ' ' + q.reglas.join(' ')).toLowerCase().includes(text)));
}
function filterBox(label, node) { return el('label', {}, label, node); }
function renderQuestions() {
  const root = document.getElementById('tab-preguntas'), f = state.filter;
  const runs = ['', ...DATA.corridas.map((r) => r.nombre)];
  const rerender = () => renderQuestions();
  const kindOptions = ['explicit', '', ...Object.keys(KINDS)];
  const kindLabels = Object.assign({ explicit: 'Sin reglas implícitas', '': 'Todos' }, KINDS);
  const rows = visibleRows(), shown = rows.slice(0, 300);
  const body = el('tbody', {});
  for (const { run, q } of shown) {
    const open = state.expanded === run.nombre + q.id;
    body.append(el('tr', { class: open ? 'open' : '' },
      el('td', {}, q.ref), el('td', {}, run.metricas.forma), el('td', {}, KINDS[q.tipo] || q.tipo),
      el('td', {}, select(PRIOS, q.prioridad, (v) => { setEdit(run, q.id, 'prioridad', v); rerender(); })),
      el('td', {}, select(OWNERS, q.responsable, (v) => { setEdit(run, q.id, 'responsable', v); rerender(); })),
      el('td', {}, select(STATES, q.estado, (v) => { setEdit(run, q.id, 'estado', v); rerender(); })),
      el('td', { class: 'q', onclick: () => { state.expanded = open ? null : run.nombre + q.id; rerender(); } }, (open ? '▾ ' : '▸ ') + q.pregunta.slice(0, 220))));
    if (open) body.append(el('tr', {}, el('td', { colspan: 7 }, detail(run, q))));
  }
  root.replaceChildren(
    el('div', { class: 'filters' },
      filterBox('Corrida', select(runs, f.run, (v) => { f.run = v; rerender(); }, { '': 'Todas' })),
      filterBox('Responsable', select(['', ...OWNERS], f.owner, (v) => { f.owner = v; rerender(); }, { '': 'Todos' })),
      filterBox('Estado', select(['', ...STATES], f.status, (v) => { f.status = v; rerender(); }, { '': 'Todos' })),
      filterBox('Prioridad', select(['', ...PRIOS], f.prio, (v) => { f.prio = v; rerender(); }, { '': 'Todas' })),
      filterBox('Tipo', select(kindOptions, f.kind, (v) => { f.kind = v; rerender(); }, kindLabels)),
      filterBox('Buscar', el('input', { value: f.text, oninput: (e) => { f.text = e.target.value; state.timer && clearTimeout(state.timer); state.timer = setTimeout(rerender, 300); } }))),
    el('div', { class: 'note' }, rows.length + ' preguntas' + (rows.length > shown.length ? ' (se muestran las primeras ' + shown.length + '; filtra para ver el resto)' : '') +
      '. Responsable y prioridad iniciales son una sugerencia por palabras clave. Tus cambios se guardan en este navegador; descárgalos en la pestaña Exportar.'),
    tbl({}, el('thead', {}, el('tr', {}, ['Ref', 'Forma', 'Tipo', 'Prioridad', 'Responsable', 'Estado', 'Pregunta'].map((h) => el('th', {}, h)))), body));
  const input = root.querySelector('input'); if (input && f.text) { input.focus(); input.setSelectionRange(f.text.length, f.text.length); }
}
function detail(run, q) {
  return el('div', { class: 'detail' },
    q.propuesta ? el('p', {}, el('b', {}, 'Propuesta: '), q.propuesta) : null,
    el('p', {}, el('b', {}, 'Pregunta completa: '), q.pregunta),
    el('p', {}, el('b', {}, 'Origen: '), q.origen, q.reglas.length ? ' · Reglas: ' + q.reglas.join(', ') : ''),
    q.detalle && q.detalle.condicion ? el('p', {}, el('b', {}, 'Condición: '), q.detalle.condicion) : null,
    q.detalle && q.detalle.tablas && q.detalle.tablas.length ? el('p', {}, el('b', {}, 'Tablas: '), q.detalle.tablas.join(', ')) : null,
    el('p', {}, el('b', {}, 'Respuesta')),
    el('textarea', { onchange: (e) => setEdit(run, q.id, 'respuesta', e.target.value) }, q.respuesta || ''),
    el('p', {}, 'Responde: ', el('input', { value: q.responde || '', onchange: (e) => setEdit(run, q.id, 'responde', e.target.value) }),
      q.fecha ? '  Fecha: ' + q.fecha : ''));
}

function renderEstimate() {
  const root = document.getElementById('tab-estimacion');
  const runName = state.estRun || '';
  const rows = allQuestions().filter(({ run, q }) => (!runName || run.nombre === runName) && q.estado === 'abierta');
  const kinds = Object.keys(KINDS);
  const hours = (owner, kind) => rows.filter(({ q }) => q.responsable === owner && q.tipo === kind).length * state.minutes[kind] / 60;
  const table = tbl({ class: 'sb-table est' },
    el('thead', {}, el('tr', {}, el('th', {}, 'Responsable'), kinds.map((k) => el('th', {}, KINDS[k] + ' (preguntas · h)')), el('th', {}, 'Total horas'))),
    el('tbody', {}, OWNERS.map((owner) => {
      const total = kinds.reduce((sum, kind) => sum + hours(owner, kind), 0);
      return el('tr', {}, el('td', {}, owner), kinds.map((kind) => el('td', {}, rows.filter(({ q }) => q.responsable === owner && q.tipo === kind).length + ' · ' + hours(owner, kind).toFixed(1))), el('td', {}, total.toFixed(1)));
    }), el('tr', { class: 'total' }, el('td', {}, 'Total'), kinds.map((kind) => el('td', {}, rows.filter(({ q }) => q.tipo === kind).length + ' · ' + OWNERS.reduce((s, o) => s + hours(o, kind), 0).toFixed(1))),
      el('td', {}, kinds.reduce((s, k) => s + OWNERS.reduce((t, o) => t + hours(o, k), 0), 0).toFixed(1)))));
  root.replaceChildren(
    el('div', { class: 'filters' }, filterBox('Corrida', select(['', ...DATA.corridas.map((r) => r.nombre)], runName, (v) => { state.estRun = v; renderEstimate(); }, { '': 'Todas' })),
      kinds.map((kind) => filterBox('Minutos por ' + KINDS[kind].toLowerCase(), el('input', { type: 'number', min: 1, value: state.minutes[kind], onchange: (e) => { state.minutes[kind] = Math.max(1, Number(e.target.value) || 1); persist(); renderEstimate(); } })))),
    el('div', { class: 'note' }, 'Estimación aproximada: preguntas abiertas por minutos de cada tipo. Los minutos son un supuesto tuyo, no una medición. Una sola persona puede responder varias preguntas a la vez, así que las horas son tiempo de atención, no de calendario.'),
    table);
}

function openText(owner, includeImplicit) {
  const rows = allQuestions().filter(({ q }) => q.estado === 'abierta' && (!owner || q.responsable === owner) && (includeImplicit || q.tipo !== 'regla_implicita'));
  const lines = ['# Preguntas abiertas' + (owner ? ' para ' + owner : ''), '', 'Generado: ' + new Date().toISOString().slice(0, 10), ''];
  for (const { run, q } of rows) {
    lines.push('- **' + q.ref + '** (' + run.metricas.forma + ', ' + q.prioridad + ') ' + q.pregunta);
    if (q.propuesta) lines.push('  - Propuesta: ' + q.propuesta);
    lines.push('  - Respuesta: ______________________');
  }
  return lines.join('\n') + '\n';
}
function download(name, text, type) {
  const url = URL.createObjectURL(new Blob([text], { type: type || 'text/plain;charset=utf-8' }));
  const link = el('a', { href: url, download: name }); document.body.append(link); link.click(); link.remove(); URL.revokeObjectURL(url);
}
function answersFor(run) {
  const merged = JSON.parse(JSON.stringify(run.respuestas || {}));
  for (const [id, fields] of Object.entries(state.edits[run.nombre] || {})) merged[id] = Object.assign(merged[id] || {}, fields);
  return merged;
}
function renderExport() {
  const root = document.getElementById('tab-exportar');
  const ex = state.exp = state.exp || { owner: '', implicit: false };
  const out = el('textarea', { class: 'out', readonly: true }, openText(ex.owner, ex.implicit));
  root.replaceChildren(
    el('h3', {}, 'Texto para enviar'),
    el('div', { class: 'filters' },
      filterBox('Responsable', select(['', ...OWNERS], ex.owner, (v) => { ex.owner = v; renderExport(); }, { '': 'Todos' })),
      filterBox('Reglas implícitas', select(['no', 'si'], ex.implicit ? 'si' : 'no', (v) => { ex.implicit = v === 'si'; renderExport(); })),
      el('button', { class: 'sb-btn sb-btn--primary', onclick: () => { out.select(); navigator.clipboard && navigator.clipboard.writeText(out.value); } }, 'Copiar'),
      el('button', { class: 'sb-btn sb-btn--ghost', onclick: () => download('preguntas_abiertas' + (ex.owner ? '_' + ex.owner : '') + '.md', out.value) }, 'Descargar .md')),
    out,
    el('h3', {}, 'Guardar las respuestas en la corrida'),
    el('div', { class: 'note' }, 'Descarga el archivo y cópialo como preguntas_respuestas.json en la carpeta de la corrida. La próxima ejecución de la fase preguntas lo aplica y el tablero lo muestra.'),
    el('div', { class: 'filters' }, DATA.corridas.map((run) =>
      el('button', { class: 'sb-btn sb-btn--ghost', onclick: () => download('preguntas_respuestas.json', JSON.stringify(answersFor(run), null, 1), 'application/json') }, run.nombre))),
    el('button', { class: 'sb-btn sb-btn--ghost', onclick: () => { if (confirm('¿Borrar los cambios guardados en este navegador?')) { state.edits = {}; persist(); renderAll(); } } }, 'Descartar cambios locales'));
}

const FLAGS = { '': 'Todas', tx: 'Hace COMMIT o ROLLBACK', auto: 'Transacción autónoma', user: 'Registra USER', err: 'Lanza errores', inactivo: 'Deshabilitado o INVALID' };
const FLAG_TESTS = {
  tx: (o) => o.transacciones.length > 0, auto: (o) => o.autonoma, user: (o) => o.usa_user, err: (o) => o.errores > 0,
  inactivo: (o) => !['VALID', 'ENABLED', null, undefined].includes(o.estado) };
function objectFlags(o) {
  const flags = [];
  if (o.transacciones.length) flags.push(badge(o.transacciones.join('/'), 'warn'));
  if (o.autonoma) flags.push(badge('autónoma', 'warn'));
  if (o.usa_user) flags.push(badge('USER', 'warn'));
  if (o.errores) flags.push(badge(o.errores + ' errores', ''));
  if (FLAG_TESTS.inactivo(o)) flags.push(badge(o.estado, 'bad'));
  return flags;
}
function setMany(run, rules, field, value) { rules.filter((r) => r.estado === 'abierta').forEach((r) => setEdit(run, r.id, field, value)); }
function objectDetail(run, o, rules, rerender) {
  const open = rules.filter((r) => r.estado === 'abierta');
  return el('div', { class: 'detail' },
    o.descripcion ? el('p', {}, el('b', {}, 'Qué hace: '), o.descripcion) : null,
    o.efecto ? el('p', {}, el('b', {}, 'Efecto en la forma: '), o.efecto) : null,
    el('p', {}, el('b', {}, 'Origen: '), o.origen || '-', o.tabla ? ' · Tabla: ' + o.tabla + (o.momento ? ' (' + o.momento + ')' : '') : '',
      o.escribe.length ? ' · Escribe: ' + o.escribe.join(', ') : ''),
    open.length ? el('p', {},
      el('button', { class: 'sb-btn sb-btn--primary', onclick: () => { setMany(run, rules, 'estado', 'respondida'); rerender(); } }, 'Confirmar las ' + open.length + ' abiertas'), ' ',
      el('button', { class: 'sb-btn sb-btn--ghost', onclick: () => { setMany(run, rules, 'estado', 'descartada'); rerender(); } }, 'No aplican'), ' ') : null,
    rules.length ? tbl({}, el('thead', {}, el('tr', {}, ['Estado', 'Responsable', 'Regla implícita', 'Respuesta'].map((h) => el('th', {}, h)))),
      el('tbody', {}, rules.map((r) => el('tr', {},
        el('td', {}, select(STATES, r.estado, (v) => { setEdit(run, r.id, 'estado', v); rerender(); })),
        el('td', {}, select(OWNERS, r.responsable, (v) => setEdit(run, r.id, 'responsable', v))),
        el('td', {}, r.pregunta.replace(/^.*? aplica esta regla implícita: /, ''),
          r.detalle && r.detalle.condicion ? el('div', { class: 'note' }, 'Condición: ' + r.detalle.condicion + (r.detalle.fuente ? ' (' + r.detalle.fuente + ')' : '')) : null),
        el('td', {}, el('input', { value: r.respuesta || '', onchange: (e) => setEdit(run, r.id, 'respuesta', e.target.value) })))))) :
      el('p', { class: 'note' }, 'Este objeto no tiene reglas implícitas propuestas.'));
}
function renderObjects() {
  const root = document.getElementById('tab-objetos'), f = state.obj;
  const runs = DATA.corridas.filter((r) => (r.objetos || []).length);
  if (!runs.length) { root.replaceChildren(el('div', { class: 'note' }, 'Ninguna corrida tiene objetos analizados (fase objetos_bd).')); return; }
  if (!runs.some((r) => r.nombre === f.run)) f.run = runs[0].nombre;
  const run = runs.find((r) => r.nombre === f.run), rerender = () => renderObjects(), text = f.text.trim().toLowerCase();
  const rulesBy = {};
  for (const raw of run.preguntas) if (raw.tipo === 'regla_implicita') { const q = effective(run, raw); (rulesBy[q.origen] = rulesBy[q.origen] || []).push(q); }
  const all = Object.values(rulesBy).flat();
  const count = (state_) => all.filter((r) => r.estado === state_).length;
  const rows = run.objetos.map((o) => ({ o, rules: rulesBy[o.nombre] || [] })).filter(({ o, rules }) =>
    (!f.kind || o.tipo === f.kind) && (!f.onlyRules || rules.length) && (!f.flag || FLAG_TESTS[f.flag](o)) &&
    (!f.onlyOpen || rules.some((r) => r.estado === 'abierta')) &&
    (!text || (o.nombre + ' ' + o.descripcion + ' ' + o.escribe.join(' ') + ' ' + (o.tabla || '')).toLowerCase().includes(text)));
  const body = el('tbody', {});
  for (const { o, rules } of rows) {
    const open = f.expanded === o.nombre, pending = rules.filter((r) => r.estado === 'abierta').length;
    body.append(el('tr', { class: open ? 'open' : '' },
      el('td', { class: 'q', onclick: () => { f.expanded = open ? null : o.nombre; rerender(); } }, (open ? '▾ ' : '▸ ') + o.nombre),
      el('td', {}, o.tipo), el('td', {}, o.tabla || o.escribe.slice(0, 3).join(', ') || '-'),
      el('td', {}, rules.length ? pending + ' abiertas de ' + rules.length : '-'), el('td', { class: 'badges' }, objectFlags(o))));
    if (open) body.append(el('tr', {}, el('td', { colspan: 5 }, objectDetail(run, o, rules, rerender))));
  }
  root.replaceChildren(
    el('div', { class: 'filters' },
      filterBox('Corrida', select(runs.map((r) => r.nombre), f.run, (v) => { f.run = v; f.expanded = null; rerender(); })),
      filterBox('Tipo', select(['', 'trigger', 'rutina'], f.kind, (v) => { f.kind = v; rerender(); }, { '': 'Todos', trigger: 'Triggers', rutina: 'Rutinas' })),
      filterBox('Característica', select(Object.keys(FLAGS), f.flag, (v) => { f.flag = v; rerender(); }, FLAGS)),
      filterBox('Solo con reglas', select(['si', 'no'], f.onlyRules ? 'si' : 'no', (v) => { f.onlyRules = v === 'si'; rerender(); })),
      filterBox('Solo con abiertas', select(['no', 'si'], f.onlyOpen ? 'si' : 'no', (v) => { f.onlyOpen = v === 'si'; rerender(); })),
      filterBox('Buscar', el('input', { value: f.text, oninput: (e) => { f.text = e.target.value; state.timer && clearTimeout(state.timer); state.timer = setTimeout(rerender, 300); } }))),
    el('div', { class: 'note' }, all.length + ' reglas implícitas en ' + Object.keys(rulesBy).length + ' objetos: ' + count('abierta') + ' abiertas, ' + count('cubierta') +
      ' ya cubiertas por el catálogo, ' + count('respondida') + ' confirmadas, ' + count('descartada') + ' descartadas. Se muestran ' + rows.length + ' de ' + run.objetos.length + ' objetos.'),
    tbl({}, el('thead', {}, el('tr', {}, ['Objeto', 'Tipo', 'Tabla o escribe', 'Reglas', 'Características'].map((h) => el('th', {}, h)))), body));
  const input = root.querySelector('input'); if (input && f.text) { input.focus(); input.setSelectionRange(f.text.length, f.text.length); }
}

const TABS = [['resumen', 'Resumen', renderSummary], ['preguntas', 'Preguntas', renderQuestions], ['objetos', 'Objetos de BD', renderObjects], ['estimacion', 'Estimación', renderEstimate], ['exportar', 'Exportar', renderExport]];
const NAV = [['Panel', [['resumen', 'dashboard']]], ['Trabajo', [['preguntas', 'help'], ['objetos', 'database'], ['estimacion', 'clock']]], ['Salida', [['exportar', 'download']]]];
const LABELS = Object.fromEntries(TABS.map(([id, label]) => [id, label]));
function show(name) {
  for (const [id, , render] of TABS) { const section = document.getElementById('tab-' + id); section.hidden = id !== name; if (id === name) render(); }
  document.querySelectorAll('#tabs button').forEach((b) => { const on = b.dataset.tab === name; b.classList.toggle('on', on); if (on) b.setAttribute('aria-current', 'page'); else b.removeAttribute('aria-current'); });
}
function renderAll() { const current = (document.querySelector('#tabs button.on') || {}).dataset; show(current ? current.tab : 'resumen'); }
document.getElementById('generado').textContent = 'Generado el ' + DATA.generado + ' · ' + DATA.corridas.length + ' corridas';
const layout = document.getElementById('layout'), menuToggle = document.getElementById('menuToggle');
const narrow = window.matchMedia('(max-width: 62rem)');
function setMenu(open) { layout.classList.toggle('layout--collapsed', !open); menuToggle.setAttribute('aria-expanded', String(open)); }
menuToggle.append(icon('menu'));
menuToggle.addEventListener('click', () => setMenu(layout.classList.contains('layout--collapsed')));
setMenu(!narrow.matches);
narrow.addEventListener('change', () => setMenu(!narrow.matches));
document.getElementById('tabs').append(...NAV.map(([group, items]) => el('div', { class: 'nav-group' },
  el('span', { class: 'nav-group__title' }, group),
  items.map(([id, iconName]) => el('button', { type: 'button', class: 'nav-item', 'data-tab': id, onclick: () => { if (id === 'resumen') state.detail = null; show(id); if (narrow.matches) setMenu(false); } },
    icon(iconName), el('span', {}, LABELS[id]))))));
const hash = new URLSearchParams(location.hash.slice(1));
if (DATA.corridas.some((r) => r.nombre === hash.get('corrida'))) state.detail = hash.get('corrida');
show(TABS.some((t) => t[0] === hash.get('tab')) ? hash.get('tab') : 'resumen');
const linkedRun = DATA.corridas.find((r) => r.nombre === state.detail);
const linkedDoc = linkedRun && linkedRun.detalle.documentos.find((d) => d.nombre === hash.get('doc'));
if (linkedDoc) openDoc(linkedRun, linkedDoc, hash.get('seccion'), hash.get('ancla'));
</script>
</body>
</html>
"""
