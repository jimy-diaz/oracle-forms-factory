---
name: factory-run-doctor
description: Diagnostica una corrida de la fábrica Oracle Forms a PL/SQL que falló, está lenta o parece desactualizada. Lee metrics.json, logs/calls.jsonl, .cache.json, los gates y la línea base, y dice qué falló, por qué y qué comando sigue. Úsalo cuando una fase termine en error, tarde mucho, pida repetir un agente o haya dudas de si un gate sigue vigente.
always: false
triggers: corrida falló, fase en error, fábrica lenta, gate no vigente, diagnosticar corrida, run doctor, agente excedió, sesión vencida
---
# factory-run-doctor

Diagnóstico de solo lectura de `runs/<FORMA>__<PAQUETE>/`. No ejecuta fases con agente ni aprueba gates: propone el comando y deja que la persona lo ejecute.

## Pasos

1. **Identifica la corrida.** Carpeta `runs/<FORMA>__<PAQUETE>/`. Si hay varias, pregunta cuál.
2. **Últimas fases.** Lee `metrics.json` (lista de `fase`, `estado`, `segundos`, `llamadas_herramientas`, `llamadas_agente`, `reintentos`). Mira las últimas 10 entradas: una fase con `estado: error` y los segundos que gastó.
3. **Invocaciones al CLI.** Lee `logs/calls.jsonl` (una línea por invocación: `log`, `agente`, `resultado`, `segundos`, `llamadas_herramientas`, `bytes_log`). Busca:
   - `resultado: transitorio` repetido: problema de red del CLI, se reintenta solo (hasta 3 veces por invocación).
   - El mismo `log` varias veces: la validación rechazó la salida y hubo reintento. Lee el final de ese log en `logs/`.
   - Invocaciones de más de 1500 s: cerca del tope de 1800 s (`AGENT_TIMEOUT_SECONDS`).
4. **Caché.** `.cache.json` guarda un hash por paso. Un paso que se repite sin motivo suele haber cambiado una de sus entradas (el brief, el prompt del agente o la documentación). `--forzar` ignora la caché y, en `design`, invalida el Gate 2.
5. **Gates.** Con Python: `from factory.gates import is_gate_valid` y `is_gate_valid(Path('runs/<corrida>'), 'gate1')` (y `'gate2'`). Un gate no vigente significa que `rules.json` o `design.json` cambió después de aprobarse. Revisa `gateN.approved.json`: si `aprobado_por` es `aprobador-poc`, no es una aprobación humana.
6. **Regresión.** `python tests/baseline.py check --run <FORMA>__<PAQUETE>` compara con la línea base: reglas, procedimientos, operaciones públicas y hallazgos de `verify`.
7. **Verificación previa del diseño.** Si hay `design.json`, la sección «Verificación previa al Gate 2» de `design.md` lista columnas inexistentes.

## Mensajes frecuentes

| Mensaje | Causa | Qué hacer |
|---|---|---|
| `sesión de Kiro CLI vencida (ejecuta kiro-cli login)` | Sin sesión | La persona ejecuta `kiro-cli login` y repite la fase |
| `conexión interrumpida` | Fallo de red del CLI | Repetir; la fase reutiliza lo que ya terminó por la caché |
| `excedió 1800s` | Agente sin terminar | Revisa el log; en `classify` con catálogos grandes, ya hay lotes paralelos |
| `Salida inválida tras reintentos` | El agente no cumplió el esquema dos veces | Lee los errores del mensaje; corrige la causa (brief, decisión) antes de repetir |
| `gateN no vigente` | El artefacto cambió | Revisa el cambio y vuelve a aprobar (decisión humana) |
| `Faltan db_dictionary.json, objetos_bd.json` | `design` sin diccionario | Pasos 1 a 5 de la receta del README, o `--sin-bd` si es a propósito |
| `El diseño menciona N columnas que no existen` | Gate 2 con hallazgos | `--fase design --forzar`, o `--aceptar-hallazgos "motivo"` |
| `tablas_sin_diccionario` no vacío | Cascada con tablas sin columnas | Repetir `--fase diccionario` con `objetos_bd_pendientes.json` |

## Reglas

- Solo lectura. No edites `rules.json`, `design.json` ni los `.pkb`.
- No ejecutes `--fase aprobar` ni `--fase aprobar-diseno`.
- Termina con un diagnóstico en 3 partes: qué pasó, causa probable (con el archivo y la línea que la sustenta) y el comando siguiente.
