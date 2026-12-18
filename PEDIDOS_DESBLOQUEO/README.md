# Pedidos para desbloquear casos (IRGSTROSNSTROS)

Fecha: 2026-12-17. Estado de partida: 208 de 409 casos ejecutados, 69 verificados por código (no cuentan como ejecutados).

| Archivo | Para quién | Contenido |
|---|---|---|
| `01_INDEMNIZACIONES_registro_con_la_forma.md` | Indemnizaciones | Registrar avisos con la forma en las solicitudes libres (método B, ola 4) |
| `02_DBA_datos_y_semillas.md` | DBA | Datos y semillas para 34 casos (grupos A 5, B 20, C 8, D 1) |
| `BORRADOR_semillas_2026-12-17.sql` | DBA | Semillas 1 a 4 y limpieza opcional; solo UPDATE sobre datos propios |
| `LIMPIEZA_autonomas_2026-12-18.sql` | DBA | 14 filas autónomas de `CO532_AUD_INTEGR_SINIESTRO_SAI` que dejaron los ensayos de la fábrica del 2026-12-17 y 2026-12-18 (siniestros propios) |
| `03_DECISIONES_aprobador.md` | Aprobador | 7 decisiones, entre ellas RN-208-B, D-42 y los 22 casos no verificables |
| `04_OTROS_EQUIPOS.md` | Terceros y dueños de rutinas | Mantis 75295, `PKG_SINIESTRO_DESEMPLEO`, `PRC_SUSPENDE_LQDCION`, SIMON |

## Orden sugerido

1. Decisiones del aprobador (03), sin dependencias.
2. DBA (02 y SQL) e Indemnizaciones (01) en paralelo.
3. Otros equipos (04).

## Cómo reportar

Avisar a quien opera la fábrica. Se repite `ejecutar_pruebas` y se regenera la guía con `tools/generar_guia_qa.py --forma IRGSTROSNSTROS`. La fábrica no ejecuta el SQL ni hace commit.
