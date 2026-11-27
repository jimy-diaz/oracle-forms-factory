# Cómo continuar la PoC

Este archivo ya no guarda el estado de las corridas, porque se desactualizaba. Las fuentes únicas son:

| Qué necesitas | Dónde |
|---|---|
| Estado actual de cada corrida (gates, reglas, diseño, hallazgos, pendientes) | `ESTADO.md` |
| Cómo ejecutar cada fase, flags y controles | `README.md` |
| Qué cambió y cuándo | `CHANGELOG.md` |
| Guía para quien aprueba los gates | `docs/GUIA_APROBADOR.md` |
| Historia de la corrida de registro y liquidación | `PLAN_IRGSTROSNSTROS.md` y `REVISION_GATE1_IRGSTROSNSTROS.md` (históricos, no se editan) |
| Rediseño preparado de cada paquete | `runs/<corrida>/PREPARACION_REDISENO.md` y `PROPUESTA_DECISIONES_REDISENO.md` |

## Comando general

```powershell
python orchestrator.py --forma <FORMA> --alcance <F1,F2 | AC,TS> --paquete <PAQUETE> --fase <fase>
```

Si sale `Not logged in`: `kiro-cli login` y repetir.

## Notas operativas

- Ajustes de un aprobador sin agente: editar `runs\<corrida>\ajustes_aprobador.json`, ejecutar `--fase classify` y luego `--fase recall`.
- Sondeo: `--fase sondeo` escribe `probes.json`; ejecutar su `consulta` con `oracle-sai::query`, guardar `[{"ID":"p1","N":0},...]` en `probe_results.json` y volver a correr `--fase verify`.
- El MCP rechaza consultas con la palabra `TRUNCATE`; la consulta de columnas usa `LISTAGG` simple.
- Las rutinas locales de una forma no existen en la base; no es un error del diccionario.
- Un `generate` completo de 91 procedimientos tardó unos 15 minutos.
- Respaldos de corridas anteriores: `PoC_Factory_archivo\` y `respaldos\` (ignorados por git).
- Borrar `__pycache__` y cualquier `tmp_*.py` o `_tmp\` al terminar.
- Pendientes que no son de código: aprobador real para los gates de `ARGSTROADCNAL_M`, esquema de desarrollo para compilar y confirmaciones de negocio. El detalle está en `ESTADO.md`.