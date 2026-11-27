"""JavaScript del tablero para previsualizar documentos markdown (estilo Obsidian) y descargarlos.

Se inserta en la plantilla de `dashboard_html` en lugar del marcador `__JS_DOCUMENTOS__`. Construye el DOM con
createElement y textContent: ningún texto del documento se interpreta como HTML.
"""

DOCS_JS = r"""
// ---- Documentos: vista previa estilo Obsidian y descarga ----
const THEME_KEY = 'tablero_fabrica_md_tema';
function plainText(text) { return text.normalize('NFD').replace(/[\u0300-\u036f`*]/g, '').toLowerCase().trim(); }
function formatBytes(bytes) { return bytes < 1024 ? bytes + ' B' : Math.round(bytes / 1024) + ' KB'; }
async function inflateText(b64) {
  if (typeof DecompressionStream === 'undefined') throw new Error('Este navegador no puede abrir los documentos incrustados. Usa una versión reciente de Chrome, Edge, Firefox o Safari.');
  const bytes = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
  return new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('deflate'))).text();
}
async function downloadDoc(doc) {
  try {
    if (!doc.contenido) throw new Error('Este documento es demasiado grande para incrustarlo. Ábrelo desde la carpeta de la corrida: ' + doc.ruta);
    download(doc.nombre, await inflateText(doc.contenido), doc.tipo === 'md' ? 'text/markdown;charset=utf-8' : 'text/plain;charset=utf-8');
  } catch (error) { alert(error.message); }
}

const INLINE_SOURCE = '`([^`]+)`|\\*\\*([^*]+)\\*\\*|(?<![\\w*])\\*([^*\\s][^*]*?)\\*(?![\\w*])|\\[([^\\]]+)\\]\\(([^)\\s]+)\\)|<br\\s*/?>|\\n';
// Debe producir lo mismo que `slugify` de factory/rule_titles.py: las anclas de los documentos se calculan allá.
function slugify(text) { return text.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, ''); }
function findAnchor(outline, anchor) {
  const wanted = slugify(anchor);
  return outline.find((h) => slugify(h.text) === wanted) || outline.find((h) => slugify(h.text).startsWith(wanted + '-'));
}
function mdLink(label, href, ctx) {
  if (/^https?:\/\//i.test(href)) return el('a', { href, target: '_blank', rel: 'noopener noreferrer' }, label);
  const [file, fragment] = href.split('#');
  let name = file.split('/').pop();
  try { name = decodeURIComponent(name); } catch (error) { /* se deja el nombre tal cual */ }
  const target = name ? ctx.docs.find((d) => d.nombre === name) : ctx.doc;
  if (!target) return el('span', {}, label);
  return el('a', { href: '#', onclick: (event) => {
    event.preventDefault();
    if (target === ctx.doc) { const h = fragment && findAnchor(ctx.outline, fragment); if (h) h.node.scrollIntoView({ block: 'start' }); } else openDoc(ctx.run, target, null, fragment);
  } }, label);
}
function mdInline(text, ctx) {
  const re = new RegExp(INLINE_SOURCE, 'g'), nodes = [];
  let last = 0, m;
  while ((m = re.exec(text)) !== null) {
    if (m.index > last) nodes.push(text.slice(last, m.index));
    if (m[1] !== undefined) nodes.push(el('code', {}, m[1]));
    else if (m[2] !== undefined) nodes.push(el('strong', {}, mdInline(m[2], ctx)));
    else if (m[3] !== undefined) nodes.push(el('em', {}, mdInline(m[3], ctx)));
    else if (m[4] !== undefined) nodes.push(mdLink(m[4], m[5], ctx));
    else nodes.push(el('br'));
    last = re.lastIndex;
  }
  if (last < text.length) nodes.push(text.slice(last));
  return nodes;
}
const LIST_RE = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/;
const TABLE_SEPARATOR_RE = /^\s*\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$/;
function splitRow(line) {
  const inner = line.trim().replace(/^\|/, '').replace(/\|$/, '');
  return inner.split(/(?<!\\)\|/).map((cell) => cell.trim().replace(/\\\|/g, '|'));
}
function startsBlock(line, next) {
  return /^(`{3,}|~{3,})/.test(line) || /^#{1,6}\s/.test(line) || /^\s*>/.test(line) || LIST_RE.test(line) || /^\s*([-*_])\1{2,}\s*$/.test(line) ||
    (/^\s*\|/.test(line) && next !== undefined && TABLE_SEPARATOR_RE.test(next));
}
function mdTable(lines, start, ctx) {
  const header = splitRow(lines[start]);
  let i = start + 2;
  const rows = [];
  while (i < lines.length && /^\s*\|/.test(lines[i])) rows.push(splitRow(lines[i++]));
  const table = el('table', {}, el('thead', {}, el('tr', {}, header.map((cell) => el('th', {}, mdInline(cell, ctx))))),
    el('tbody', {}, rows.map((row) => el('tr', {}, row.map((cell) => el('td', {}, mdInline(cell, ctx)))))));
  return { node: el('div', { class: 'md-table' }, table), next: i };
}
function buildList(items, ctx) {
  const root = el(items[0].ordered ? 'ol' : 'ul');
  const stack = [{ indent: items[0].indent, list: root }];
  let lastItem = null;
  for (const item of items) {
    while (stack.length > 1 && item.indent < stack[stack.length - 1].indent) stack.pop();
    if (item.indent > stack[stack.length - 1].indent && lastItem) {
      const sub = el(item.ordered ? 'ol' : 'ul');
      lastItem.append(sub);
      stack.push({ indent: item.indent, list: sub });
    }
    const task = item.text.match(/^\[( |x|X)\]\s+(.*)$/s);
    const li = el('li', {}, task ? (task[1] === ' ' ? '☐ ' : '☑ ') : null, mdInline(task ? task[2] : item.text, ctx));
    stack[stack.length - 1].list.append(li);
    lastItem = li;
  }
  return root;
}
function mdBlocks(lines, ctx, outline) {
  const out = [];
  let i = 0;
  while (i < lines.length) {
    const line = lines[i];
    let m;
    if (/^\s*$/.test(line) || /^\s*<!--.*-->\s*$/.test(line)) { i++; continue; }
    if ((m = line.match(/^(`{3,}|~{3,})/))) {
      const body = [];
      i++;
      while (i < lines.length && !lines[i].startsWith(m[1])) body.push(lines[i++]);
      i++;
      out.push(el('pre', { class: 'md-code' }, el('code', {}, body.join('\n'))));
    } else if ((m = line.match(/^(#{1,6})\s+(.*?)\s*#*\s*$/))) {
      const level = m[1].length;
      const heading = el('h' + Math.min(6, level + 2), { class: 'md-h' + level }, mdInline(m[2], ctx));
      outline.push({ level, text: m[2].replace(/[`*]/g, ''), node: heading });
      out.push(heading);
      i++;
    } else if (/^\s*([-*_])\1{2,}\s*$/.test(line)) {
      out.push(el('hr'));
      i++;
    } else if (/^\s*\|/.test(line) && i + 1 < lines.length && TABLE_SEPARATOR_RE.test(lines[i + 1])) {
      const table = mdTable(lines, i, ctx);
      out.push(table.node);
      i = table.next;
    } else if (/^\s*>/.test(line)) {
      const quote = [];
      while (i < lines.length && /^\s*>/.test(lines[i])) quote.push(lines[i++].replace(/^\s*>\s?/, ''));
      out.push(el('blockquote', {}, mdBlocks(quote, ctx, outline)));
    } else if (LIST_RE.test(line)) {
      const items = [];
      while (i < lines.length) {
        const item = lines[i].match(LIST_RE);
        if (item) { items.push({ indent: item[1].replace(/\t/g, '    ').length, ordered: /\d/.test(item[2]), text: item[3] }); i++; }
        else if (items.length && /^\s+\S/.test(lines[i])) { items[items.length - 1].text += '\n' + lines[i].trim(); i++; }
        else if (/^\s*$/.test(lines[i]) && i + 1 < lines.length && LIST_RE.test(lines[i + 1])) i++;
        else break;
      }
      out.push(buildList(items, ctx));
    } else {
      const paragraph = [];
      while (i < lines.length && !/^\s*$/.test(lines[i]) && (paragraph.length === 0 || !startsBlock(lines[i], lines[i + 1]))) paragraph.push(lines[i++].replace(/\s+$/, ''));
      out.push(el('p', {}, mdInline(paragraph.join('\n'), ctx)));
    }
  }
  return out;
}
function renderMarkdown(text, ctx) {
  const outline = [];
  const nodes = mdBlocks(text.replace(/\r\n?/g, '\n').split('\n'), ctx, outline);
  return { nodes, outline };
}

function ensureDocDialog() {
  let dialog = document.getElementById('docDialog');
  if (dialog) return dialog;
  dialog = el('dialog', { id: 'docDialog', class: 'docdlg md--' + (localStorage.getItem(THEME_KEY) || 'dark'), 'aria-labelledby': 'docTitle' },
    el('header', { class: 'docdlg__bar' }, el('h2', { id: 'docTitle' }, ''),
      el('span', { class: 'sb-header__spacer' }),
      el('button', { class: 'sb-btn sb-btn--primary sb-btn--sm', id: 'docDownload' }, 'Descargar'),
      el('button', { class: 'sb-btn sb-btn--ghost sb-btn--sm', id: 'docTheme' }, 'Modo claro'),
      el('button', { class: 'sb-btn sb-btn--ghost sb-btn--sm', onclick: () => dialog.close() }, 'Cerrar')),
    el('div', { class: 'docdlg__body' }, el('nav', { class: 'docdlg__outline', 'aria-label': 'Contenido del documento' }), el('article', { class: 'md', tabindex: '0' })));
  dialog.addEventListener('click', (event) => { if (event.target === dialog) dialog.close(); });
  dialog.querySelector('#docTheme').addEventListener('click', () => {
    const dark = dialog.classList.toggle('md--dark');
    dialog.classList.toggle('md--light', !dark);
    localStorage.setItem(THEME_KEY, dark ? 'dark' : 'light');
    syncThemeLabel(dialog);
  });
  document.body.append(dialog);
  syncThemeLabel(dialog);
  return dialog;
}
function syncThemeLabel(dialog) { dialog.querySelector('#docTheme').textContent = dialog.classList.contains('md--dark') ? 'Modo claro' : 'Modo oscuro'; }
async function openDoc(run, doc, heading, anchor) {
  const dialog = ensureDocDialog(), article = dialog.querySelector('article'), outline = dialog.querySelector('.docdlg__outline');
  state.doc = doc;
  dialog.querySelector('#docTitle').textContent = doc.titulo + ' · ' + doc.nombre;
  dialog.querySelector('#docDownload').onclick = () => downloadDoc(doc);
  article.replaceChildren(el('p', { class: 'md-note' }, 'Cargando…'));
  outline.replaceChildren();
  if (!dialog.open) dialog.showModal();
  try {
    if (!doc.contenido) throw new Error('Este documento es demasiado grande para incrustarlo. Ábrelo desde la carpeta de la corrida: ' + doc.ruta);
    const text = await inflateText(doc.contenido);
    if (state.doc !== doc) return;
    if (doc.tipo !== 'md') { article.replaceChildren(el('pre', { class: 'md-code' }, el('code', {}, text))); return; }
    const ctx = { docs: run.detalle.documentos, run, doc, outline: [] };
    const rendered = renderMarkdown(text, ctx);
    ctx.outline = rendered.outline;
    article.replaceChildren(...rendered.nodes);
    outline.replaceChildren(...rendered.outline.filter((h) => h.level <= 2 || (h.level === 3 && rendered.outline.length <= 60)).map((h) =>
      el('button', { class: 'outline__item outline__item--' + h.level, onclick: () => h.node.scrollIntoView({ block: 'start' }) }, h.text)));
    article.scrollTop = 0;
    const wanted = heading ? plainText(heading) : '';
    const target = wanted && rendered.outline.find((h) => plainText(h.text).startsWith(wanted)) || wanted && rendered.outline.find((h) => plainText(h.text).includes(wanted));
    const byAnchor = anchor ? findAnchor(rendered.outline, anchor) : null;
    if (byAnchor || target) (byAnchor || target).node.scrollIntoView({ block: 'start' });
  } catch (error) { if (state.doc === doc) article.replaceChildren(el('p', { class: 'md-note' }, error.message)); }
}
function documentsSection(run) {
  const docs = run.detalle.documentos;
  return section('Documentos', 'Vista previa en estilo Obsidian y descarga del archivo original.',
    docs.length ? el('div', { class: 'docs' }, docs.map((d) => el('div', { class: 'doc' },
      el('div', { class: 'doc__info' }, el('b', {}, d.titulo), el('small', { class: 'sb-muted' }, d.nombre + ' · ' + formatBytes(d.bytes))),
      el('div', { class: 'doc__actions' },
        el('button', { class: 'sb-btn sb-btn--primary sb-btn--sm', onclick: () => openDoc(run, d) }, 'Ver'),
        el('button', { class: 'sb-btn sb-btn--ghost sb-btn--sm', onclick: () => downloadDoc(d) }, 'Descargar'))))) :
      el('div', { class: 'note' }, 'Sin documentos.'));
}
"""
