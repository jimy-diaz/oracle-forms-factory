---
name: factory-semillas-dba
description: Diseña, comprueba y aprovecha semillas de datos de prueba que ejecuta una persona con rol de DBA en DEV para un paquete de la fábrica Oracle Forms a PL/SQL, cuando un caso no tiene dato en DEV (sin_dato). Escribe el borrador SQL con comprobación previa, UPDATE sobre datos propios, comprobación posterior, triggers y reversa; después de que la persona hace COMMIT lo comprueba desde otra sesión, corre el ensayo con ROLLBACK que prueba la regla, registra la evidencia y regenera la guía. Úsalo cuando pidan semillas, preparar datos para el DBA, "ejecuté la semilla N, compruébalo" o desbloquear casos sin dato.
---
# factory-semillas-dba

Una semilla es un UPDATE mínimo sobre datos **propios** de la fábrica (siniestros y solicitudes que creó una campaña con COMMIT) que pone el dato que DEV no tiene. La fábrica **no ejecuta la semilla**: la escribe en `PEDIDOS_DESBLOQUEO/BORRADOR_semillas_<fecha>.sql` y la ejecuta la persona como DBA (reglas `compilacion-solo-objetos-nuevos` y `modificar-solo-lo-que-se-compila`). Complementa a `factory-exito-controlado` (ensayos y bitácoras autónomas) y a `factory-barrido-casos` (cuándo un caso queda "sin dato").

## Diseñar la semilla

0. **Antes de sembrar, prueba sin semilla.** Muchos rechazos solo dependen de la entrada: un ensayo de alta con ROLLBACK (`tools/probar_altas_lote.py` con `"parametros": {"p_conceptos": ...}` en el lote) alcanzó RN-032 (valores en cero, 1031) y RN-NEW-90 (concepto digitado, 1022) el 2026-12-17. El lote debe ir en UTF-8 sin BOM: `probar_altas_lote.py` lo lee con `utf-8` y falla con BOM (`Set-Content -Encoding utf8` de PowerShell 5 lo agrega). Si pasa, reescríbelo con `Path.write_text(p.read_text(encoding='utf-8-sig'), encoding='utf-8')`.

1. **Solo datos propios.** Siniestros y solicitudes de las campañas de la fábrica, que no use otro caso vigente. Antes de elegir, busca el número en `escenario_pruebas.json`, `ensayos_liquidacion.json` y `campana_*.json` de las corridas: si otro caso lo usa, la semilla puede cambiarle el resultado.
2. **Lee la rama completa en el `.pkb` antes de elegir el dato.** No basta con la condición de la regla: mira qué `IF`/`ELSIF` corren antes. Lección del 2026-12-17: RN-220-C (desde que se adelanta un mes) se sembró en un siniestro con `VSN_PRDOS = 2`, y con dos periodos `PRC_CALCULAR_DIAS_PERIODO` toma primero la rama RN-220-A, así que la semilla no servía. Comprueba con SELECT cada condición previa del camino (periodos, tarifa `TAP_TPO_TSA`, estado del aviso, recibos), no solo la de la regla.
3. **UPDATE de una fila, con la condición del valor actual** (`... AND COLUMNA IS NULL`), para que repetirlo no haga nada y la reversa sea exacta.
4. **Triggers.** Lista los triggers de la tabla y lee su fuente. Mira la lista de columnas `AFTER UPDATE OF ...` y la cláusula `WHEN`: si la columna sembrada no está, el trigger no corre. `CO532_TR_SINCRONIZA_SINIESTRO` solo se dispara con fechas, valores o estados del aviso; por eso un UPDATE de `SNA_DSCRPCION_ESTDO` no deja filas en `CO532_AUD_DIST` ni en `CO532_AUD_INTEGR_SINIESTRO_SAI`. Dilo en la semilla con el conteo esperado, para que la persona no lo tome como falla.
5. **Ordena las reglas que compiten.** Si una regla anterior rechaza con el mismo dato, elige un dato que solo active la buscada (RN-NEW-36 usa una liquidación de origen A, que RN-027-A excluye).
6. **No siembres** cuando el trigger valida o escribe fuera de ADMSISA de forma difícil de revertir (`TRI_ACT_DDAS`, `TRG_VALIDA_FECHA`), ni cuando una llave foránea obliga a crear filas en otras tablas (`VLD_AMS_FK` en `VLRES_DDAS`). Pasa el caso a decisión del aprobador. Tampoco cambies parametría compartida (`TRFA_AMPROS_PRDCTO`, `AMPROS_PRDCTO`, formas de giro) fuera de una ventana acordada, ni crees avisos con INSERT (RN-123 necesita dos avisos de la misma solicitud y mora).
7. Cada semilla trae: por qué (regla y caso), comprobación previa con el resultado esperado, sentencia, comprobación posterior, `-- COMMIT;` comentado, reversa comentada y qué hará la fábrica después.

## Cuando la persona dice "ejecuté la semilla N"

1. **Compruébalo desde otra sesión** con `oracle-sai::query`. Si no ves el cambio, casi siempre falta el `COMMIT` (en el borrador está comentado) o el UPDATE dio 0 filas. Dilo así y no sigas.
2. **Ensayo con ROLLBACK** de la operación que prueba la regla:
   - Liquidación: agrega un caso `ENS-*` a `runs/<corrida>/ensayos_liquidacion.json` (con `requiere_semilla` y, si hubo un intento fallido, `historial`) y corre `python -X utf8 tools/ensayar_liquidacion.py --casos ENS-xx --confirmar-ensayo`. Si da OK registra solo la evidencia en `evidencias_exito.json`.
   - Registro (modificación de un siniestro propio): `python -X utf8 tools/medir_modificar_desfase.py --solicitud N --siniestro S --sucursal X --mora AAAA-MM-DD --salida runs/<corrida>/EXITO_CONTROLADO/<carpeta>/<archivo>.json --confirmar-ensayo`. Lee aviso, amparo, conceptos, desfase y la deuda de `VLRES_DDAS` antes y después; registra a mano la evidencia en `evidencias_exito.json` (`via: ensayo`, sin números de solicitud ni siniestro; copia de respaldo `.bak_<fecha>_*` antes de editar).
   - Escribe el oráculo **antes** de correr, desde el código de la forma (por ejemplo el reparto de `FU_ACTUALIZA_DEUDA`), y compáralo con lo medido. Un código 0 sin la fila esperada no es ejecutado.
3. Comprueba que otra sesión ve el estado inicial tras el ROLLBACK y anota las bitácoras autónomas que deje el ensayo.
4. Regenera en este orden: `tools/clasificar_no_ejecutables.py --run ...`, `tools/clasificar_complejidad.py --run <RG> --run <LQ>` (sin este paso el plan de olas sigue contando los casos ya ejecutados), `tools/clasificar_olas.py --forma IRGSTROSNSTROS` y la guía de la forma interna y compartible (skill `factory-guia-qa`).
5. Anota el resultado debajo de la semilla en el borrador SQL, en `ESTADO.md` y en `CHANGELOG.md`; corre `python tests/docs_check.py update` y `check`.
6. Recuerda a la persona la reversa de cada semilla aplicada, para cuando ya no se necesite el dato.

## Resultados de referencia (2026-12-17)

| Semilla | Dato | Caso | Ensayo | Resultado |
|---|---|---|---|---|
| 1 | `SNA_DSCRPCION_ESTDO = VIGENTE` en un siniestro con 2 periodos | TC-RN-220-C-1 | `ENS-GENERAR-08` | No sirve (rama RN-220-A); revertida |
| 1-bis | lo mismo en un siniestro con 1 periodo | TC-RN-220-C-1 | `ENS-GENERAR-08` | OK, 0 días |
| 2 | `DVA_FCHA_DSCPCION` dentro del periodo | TC-RN-219-A-1 | `ENS-GENERAR-09` | OK, hasta recortado |
| 3 | `VLD_VLOR_PGDO_AFNZDO = 3.000.000` en el concepto 01 | TC-RN-NEW-96-1, TC-RN-NEW-98-1 | modificación con `medir_modificar_desfase.py` | OK, reparto 2.780.000 + 220.000 |
| 4 | usuario `QA_DESOCUPACION` con el rol 78 (permiso IDSCPCION) | TC-RN-067-1 | barrido `desocupada` con `--usuario` y `armar_escenario_consulta.py --aplicar`, luego `ejecutar_pruebas` | OK, 5017 (solo en la solicitud de la semilla 2) |
| 5 | `VSN_VLOR_CNSTTDO = 600.000` en el RE01 de un siniestro propio | TC-RN-NEW-10-1 | consulta en el escenario (`agregar_casos_escenario.py`, lote `{"casos": [...]}`) | OK, 600.000 sin dividir |
| 6 | `LQT_ESTDO_LQDCION = '03'` en una liquidación de origen A de otra mora | TC-RN-NEW-36-1 | alta con `probar_altas_lote.py` | OK, 1101 RN-031 |

**Semillas que dependen de otras.** Un caso puede necesitar dos semillas a la vez (RN-067 pide el usuario de la semilla 4 y la fecha de desocupación de la semilla 2). Anótalo en el resultado y avisa antes de que la persona ejecute una reversa.

Para un caso de consulta (solo lectura) no hace falta ensayo: el barrido con `tools/barrer_consulta.py --reanudar --grupos <grupo>` (y `--usuario` si aplica) encuentra el dato, `tools/armar_escenario_consulta.py --aplicar` agrega el caso y la fase `ejecutar_pruebas` lo corre.

## Antes de prometer cifras, lee los resultados ya anotados

El borrador SQL y `02_DBA_datos_y_semillas.md` llevan un `RESULTADO <fecha>` debajo de cada semilla ejecutada. El 2026-12-18 se estimó que las semillas 2 a 4 desbloquearían unos 23 casos, y ya estaban ejecutadas desde el día anterior. Lo que quedaba "sin dato" era de los grupos B y C, que no se resuelven con un UPDATE sobre datos propios. Antes de proponer el siguiente paso, busca `RESULTADO` en el borrador y compara la lista de casos con `pruebas_ejecutadas.json` y `evidencias_exito.json`.

## Limpieza de filas autónomas: un archivo para la persona

Los ensayos con ROLLBACK de registro dejan filas en `CO532_AUD_INTEGR_SINIESTRO_SAI` (trigger `CO532_TR_SINCRONIZA_SINIESTRO`, transacción autónoma). Cuando la persona pide "déjame la limpieza para ejecutarla", junta todo lo pendiente en `PEDIDOS_DESBLOQUEO/LIMPIEZA_autonomas_<fecha>.sql` (ejemplo: `LIMPIEZA_autonomas_2026-12-18.sql`, 14 filas en dos bloques):

1. Mide con SELECT desde otra sesión: las filas con `ID_INT_SIN_SAI` mayor que el último id anotado, con `SINIESTRO_SAI`, `FECHA_REPLICA` y `PROCESO`. Así ves si alguna es de otra persona. Cuenta también `CO532_AUD_DIST` del día.
2. Un bloque por día u origen, con los ids exactos y el siniestro propio en el `WHERE`, conteo previo con el número esperado, `DELETE` con el mismo filtro y conteo posterior en 0.
3. Al inicio, la comprobación de base (`SYS_CONTEXT('USERENV','DB_NAME')` y esquema). Al final, una comprobación total y `-- COMMIT;` comentado.
4. Marca en el borrador de semillas las secciones de limpieza que el archivo reemplaza ("No ejecutes esta sección") y agrega el archivo a la tabla de `PEDIDOS_DESBLOQUEO/README.md`.
5. No incluyas las reversas de las semillas: sostienen casos ejecutados. Se revierten aparte, cuando se decida dejar de conservarlos.
6. Si después del archivo corre otro ensayo, vuelve a medir y actualízalo antes de entregarlo.

## Nunca

- Ejecutar la semilla, su reversa ni un DML desde la fábrica, tampoco dentro de un ensayo con ROLLBACK.
- Sembrar sobre datos de otras personas o de casos vigentes.
- Marcar el caso como ejecutado si el ensayo no dio la fila que pide la regla.
- Hacer commit o push de git.
