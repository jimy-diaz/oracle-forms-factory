// Valida sin llamar a la base: JSON de cada request, sintaxis de los scripts y tipo JSON de cada parametro.
const path = process.argv[2];
const collection = require(path);
for (const item of collection.item) {
  const body = JSON.parse(item.request.body.raw);
  const p = body.parameters;
  const tipos = { sol: typeof p.p_nmro_slctud, suc: typeof p.p_cdgo_sucursal, cia: typeof p.p_cdgo_compania, confirmar: p.p_confirmar };
  for (const e of item.event) { new Function(e.script.exec.join('\n')); }
  console.log(item.name, JSON.stringify(tipos), body.procedure);
}
for (const e of collection.event) { new Function(e.script.exec.join('\n')); }
console.log('variables:', collection.variable.filter(v => v.key !== 'helpers').map(v => `${v.key}=${v.value}`).join(', '));
console.log('JSON y scripts: sintaxis OK');
