# Pendientes de la suite de casos y de la guía QA (`PKG_RGSTRO_SNSTROS`)

Corte: 2026-12-11, tras el primer lote del grupo C (cortes anteriores: 2026-12-10 y la mañana del 2026-12-11). Este archivo es la lista de trabajo para continuar. El estado general de la corrida está en `ESTADO.md`; el método, en las skills `factory-barrido-casos`, `factory-rule-tests` y `factory-guia-qa`.

## Dónde quedó

| Medida | Valor |
|---|---|
| Casos en el escenario | 88: 86 OK y 2 casos de hallazgo en FALLA a propósito (`TC-HALLAZGO-D16`, `TC-HALLAZGO-D17`) |
| Casos en la guía | 331: 86 con datos reales, 2 ejecutados con falla, 243 en plantilla |
| Reglas con una prueba ejecutada | 69 de 307 aplicables |
| Vigilancia de escritura | Igual antes y después (0 filas del usuario de prueba); 0 filas nuevas en `CO532_AUD_DIST` |
| Guía QA | Regenerada en `guia_qa/` (HTML autónomo y `appsscript/`) |

Por operación pública (casos ejecutados de los que la incluyen): consultar 49 de 143, registrar 63 de 276, anular 6 de 42, borrar concepto 5 de 27 (un caso puede incluir varias operaciones, por eso no suman 86). Los números salen de `guia_qa/GUIA_QA.json`; regenera la guía para refrescarlos.

Qué se hizo en la sesión:
- Guía QA nueva (`tools/generar_guia_qa.py`) y publicada por ti en Apps Script (acceso por dominio). Revisada la interfaz con capturas.
- Barrido de la consulta en DEV (`tools/barrer_consulta.py`, ~5.400 llamadas en solo lectura en dos sesiones) y armado de casos del grupo A (`tools/armar_escenario_consulta.py`): 20 de 50. El 2026-12-11 salieron RN-030 y RN-029-A con barridos dirigidos.
- Casos de comportamiento con esperado desde un SELECT (`tools/perfilar_consulta.py`, `tools/armar_comportamiento_consulta.py`): 10.
- Skills nuevas `factory-barrido-casos` y `factory-guia-qa`; corregida una nota de `factory-rule-tests`.

Archivos de trabajo de esta sesión en la corrida: `barrido_consulta.jsonl` (resultados del barrido), `propuesta_escenario_consulta.json` y `propuesta_comportamiento_consulta.json` (últimas propuestas) y copias `escenario_pruebas.json.bak_20261210*`. Nada está confirmado en git: no se hizo commit.

## Para retomar mañana (en este orden)

1. **Publicar la guía actualizada.** Reemplaza `Datos.html` en Apps Script con `guia_qa/appsscript/Datos.html` y publica una versión nueva (Implementar, Administrar implementaciones, lápiz, Nueva versión). Lo publicado hoy es anterior a los últimos 23 casos y no tiene el estado "Ejecutado con falla" (cambió `Index.html`: reemplázalo también).
2. **Conectividad.** Todo lo que sigue necesita la VPN a DEV (`10.1.2.76:1521`) y las variables `SAI_ORACLE_*`. Si falla con ORA-12170, reconecta y repite con `--reanudar`.
3. **Llevar D-16 y D-17 a la persona aprobadora** (`PROPUESTA_correcciones_pruebas_2026-12-11.md`). Si se aprueban, aplicar con la receta de `factory-rule-tests` y comprobar que los casos de hallazgo pasan.
4. **Elegir el siguiente frente** (abajo). Los frentes A y C quedaron casi agotados con los datos de DEV: lo que queda depende de otras personas (usuario con permiso, resultados esperados de cálculo) o de decidir el frente D.

## Frentes pendientes

### A. Casos del grupo A sin dato (9 de 50) y su motivo

Segunda sesión (2026-12-11): con barridos dirigidos salieron RN-030 y RN-029-A. El barrido cubre ya ~5.400 combinaciones (unas 770 pólizas individuales y ~400 solicitudes de otros grupos). **Lo que queda no se alcanza con los datos de DEV**, salvo RN-067. El caso de RN-029-A usa una póliza que termina el 2026-12-06 y puede dejar de dar 1011 cuando pase el mes: regenerarlo con el grupo `individual_fin_cercano`.

| Caso | Código esperado | Qué falta |
|---|---|---|
| TC-RN-067-1 | 5017 | Un usuario de prueba con permiso de desocupación. Con `QA_EXITO_CTRL` y `UTPLSQL` sale 5018 antes. Lo tienen 368 usuarios y todos parecen de personas. Pedir al DBA que cree uno de prueba con un rol que tenga el submódulo `IDSCPCION` (por ejemplo el 9 o el 18). Luego: `python -X utf8 tools/barrer_consulta.py --extra --reanudar --usuario <USUARIO> --grupos desocupada` y armar el caso. |
| TC-RN-NEW-22-1, TC-RN-NEW-06-1 | 1015 | Ninguna póliza de `PLZAS` carece de forma de giro. Sin dato posible en DEV, salvo que el DBA provea una póliza de prueba. |
| TC-RN-028-A-1 | 1008 | Póliza provisoria: la marca viene de Tronador y no apareció en las ~770 individuales barridas. |
| TC-RN-118-1 | 1003 | Casi inalcanzable: exige arrendatario hallado y, a la vez, sin póliza ni estudio con arrendatario. |
| TC-RN-125-1 | 5013 | Exige riesgo vigente reciente sin recibos y mora anterior al vigente, pero choca con RN-024 (mora anterior al ingreso, 178 casos). 130 solicitudes sin resultado. |
| TC-RN-132-1 | 1034 | Los períodos no pasan de 2 con ninguna mora probada (5 a 200 días). |
| TC-RN-116-B-1, TC-RN-250-1 | 1035, 1113 | No alcanzables por la consulta (error inesperado de base y llave foránea). Marcar como estructurales. |

Estructurales en el grupo A (21 casos, no automatizables con la consulta): 19 exigen que falle la base o que se escriba (RN-107-A a D, RN-252-A a G, RN-254-A a C, RN-256-A y B, RN-NEW-19, RN-NEW-81, RN-134) y 2 dependen de rutinas vacías (RN-018 y RN-019, códigos 5004 y 5005). Pueden quedar como "no ejecutables en DEV" en la guía con su motivo.

### B. Casos de cálculo de la consulta (unos 50, esperado 0)

RN-087, RN-111 a RN-134, RN-NEW-63 a RN-NEW-80 y similares: períodos, recortes, valores mensuales, desfases. No se automatizaron porque comprobar con valores tomados de la salida no prueba nada, y un oráculo independiente es reimplementar la regla. Opciones:
1. Pedir a negocio (o a quien conozca la forma) 3 a 5 solicitudes con el resultado esperado calculado a mano por cada familia de reglas (vigente, retirada, mora anterior a la vigencia, fraccionado).
2. Construir un calculador aparte, revisado por una persona, en Python y con tests, y usarlo como oráculo.
Hasta entonces quedan como plantilla y la guía lo dice.

### C. Grupo C: rechazos de operaciones que escriben (87 casos)

Lote 1 hecho el 2026-12-11 (`lotes/lote_grupo_c_01.json` a `_03`): 6 OK (RN-090, RN-091-A, RN-262-B, RN-069 sin amparo básico, RN-031, RN-NEW-35), 2 defectos (D-16 y D-17, como casos de hallazgo) y 4 sin dato. Ninguna escritura.

Lo que se aprendió y cambia el plan:
- Los casos de anular (8) y borrar concepto (2) que quedan esperan 1301, 1305, 1306, 3001 o 3002: fallas que solo ocurren si la base falla al escribir. **No son automatizables.** Tampoco lo son los del registro con 1203, 1204, 1302 a 1309, 3003 a 3005 y 1110 (unos 60).
- Quedan unos 10 rechazos de validación del registro, todos sin dato en DEV por ahora:

| Caso | Motivo |
|---|---|
| TC-RN-172-1 | Los conceptos S sin base mensual tienen `VPR_VLOR_BASE` igual a su código; RN-NEW-90 los rechaza antes |
| TC-RN-NEW-36-1 | Liquidaciones candidatas de un solo día con hora; la mora sin hora no cae en el rango |
| TC-RN-123-1 | No hay dos avisos vigentes con la misma solicitud y mora |
| TC-RN-078-A-1 | Corre después del ciclo de conceptos: la barrera cortaría antes |
| TC-RN-140-1, TC-RN-147-1, TC-RN-083-1 | Exigen póliza individual con SIMON, que nunca pasa la cabecera en DEV |
| TC-RN-084-1 | Exige póliza de desempleo (rutina vacía en DEV) |
| TC-RN-263-B-1, TC-RN-081-1, TC-RN-NEW-07-1 | El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen |
| TC-RN-NEW-34-1 | `PRC_VERIFICAR_MISMA_MORA` corre antes de cargar los conceptos: posible defecto, sin confirmar con traza |
| Notificaciones del registro (5007, 5008, 5010, 5014, 5015, 5016, 5020) | Sin intentar: la mayoría se emiten después de validar los conceptos, así que la barrera ZZ corta antes. Revisar una por una con `tools/trazar_caso.py` |

Siguiente paso posible: confirmar TC-RN-NEW-34-1 con la traza (si es defecto, D-18) y revisar las notificaciones que se emitan antes del ciclo de conceptos.

### D. Grupo D: éxitos de operaciones que escriben (65 casos)

No se ejecutan con `ejecutar_pruebas`. Van por el ensayo de éxito controlado (skill `factory-exito-controlado`), un caso a la vez, con `ROLLBACK` y sesión observadora. Ya hay 4 ensayos de alta hechos en `EXITO_CONTROLADO/`. Falta decidir cuáles de los 65 vale la pena cubrir y quién autoriza los COMMIT reales.

### E. Mejoras de la guía y de la herramienta

- Mostrar en la guía el motivo de cada caso que no se puede ejecutar (estructural, rutina vacía, sin dato) en lugar de solo "Plantilla". Hoy ese dato solo está en las skills y en este archivo.
- Guardar el resultado de cada ejecución (OK, falla, bloqueado) en una hoja de Google desde Apps Script. Se descartó por ahora; ver `factory-guia-qa`.
- Leer `GUIA_QA.json` desde Drive para actualizar sin pegar `Datos.html` ni publicar versión.
- Revisar con capturas lo que no se vio: ficha de una regla y ficha de procedimiento después de los últimos ajustes, y la guía dentro de Apps Script (iframe, botón Copiar).
- `PRUEBAS_SQL_TRAZA.sql`, bloque 1: una línea del encabezado ("Tambien se puede lanzar sin abrir un cliente SQL...") quedó sin `--` y falla si se pega en SQL Developer. No se editó el archivo; la guía ya sale corregida. Decidir si se corrige.

## Decisiones y datos que dependen de otras personas

| Qué | Quién |
|---|---|
| Usuario de prueba con permiso `IDSCPCION` (RN-067) | DBA |
| Limpieza de `CO532_AUD_DIST` tras ensayos de alta | DBA |
| Dato de DEV con vigencia final en 2204 en la póliza usada por RN-029-B | Dueño de los datos |
| Resultados esperados de cálculo (frente B) | Negocio |
| Permiso de Seguridad de la Información para tener números de solicitud y siniestro de DEV en Google | Seguridad de la información |
| Autorizar COMMIT reales en DEV (frente D) | Persona aprobadora |

## Comandos para retomar

```powershell
# Barrido (solo lectura). Un solo barrido a la vez: todos escriben en barrido_consulta.jsonl
python -X utf8 tools/barrer_consulta.py --extra --reanudar --por-grupo 40 --grupos <grupo1,grupo2>
# Armar casos con dato (sin --aplicar solo propone)
python -X utf8 tools/armar_escenario_consulta.py
python -X utf8 tools/armar_comportamiento_consulta.py
# Ejecutar la suite y regenerar la guía
python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance "F2,F3,F4,F5,F6,F8,F9,F10,F11,F12,F15,F16,F17" --paquete PKG_RGSTRO_SNSTROS --fase ejecutar_pruebas
python -X utf8 tools/generar_guia_qa.py
python -X utf8 tests/docs_check.py check
```
