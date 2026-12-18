---
name: factory-campana-commit
description: Prepara, ensaya y verifica una campaña de pruebas con COMMIT en desarrollo para un paquete de la fábrica Oracle Forms a PL/SQL, con al menos 10 casos de al menos 3 ramas y cadenas alta, borrar concepto y anular sobre el mismo siniestro. Corre el ensayo con ROLLBACK como predicción, genera la colección newman con guardas, y después del COMMIT compara tabla por tabla lo escrito contra el ensayo y contra invariantes de datos para encontrar defectos. Úsalo cuando pidan una campaña de pruebas, probar con newman y COMMIT, endurecer pruebas con datos reales, o buscar bugs del tramo final.
always: false
triggers: campaña, campana, newman, commit controlado, pruebas con commit, colección postman masiva, 10 datos, ensayo contra commit, invariantes, buscar bugs
---
# factory-campana-commit

Herramienta: `tools/campana.py` (lógica en `factory/campaign.py`). Campaña de registro: `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas/ciclo_siniestro/campana.json`. Complementa a `factory-exito-controlado`, que explica cómo elegir candidatos, diagnosticar un rechazo y limpiar las bitácoras autónomas.

## Idea

El ensayo con ROLLBACK **predice** qué escribe cada cadena, tabla por tabla. newman escribe con COMMIT. La verificación compara las dos cosas y revisa invariantes (por ejemplo, todo valor tiene su amparo y hay un solo aviso por siniestro). Una diferencia es un posible defecto: el paquete no hace con COMMIT lo mismo que en el ensayo, o deja datos incoherentes.

## Salvaguardas (no se negocian)

1. **Solo desarrollo** (`host_desarrollo` de la campaña). La herramienta se niega con otro host.
2. **El ensayo necesita `--confirmar-ensayo`** y la autorización de la persona. Hace ROLLBACK, pero cada alta deja 1 fila confirmada en `CO532_AUD_DIST` (bitácora autónoma). Anótalas para la limpieza del DBA.
3. **Tú no haces COMMIT.** Lo hace la persona con `correr-campana.ps1 -Escribir`, que pide confirmación escrita. Cada request se omite fuera de DEV o sin `habilitarEscritura = SI`. Tampoco se repite si ya se confirmó (`estado_coleccion.json`), ni corre si el caso anterior de su cadena falló.
4. **Nada se borra desde la fábrica.** La limpieza va a `BORRADOR_limpieza_*.sql` y la ejecuta el DBA.
5. **Sin datos personales.** Las columnas sensibles se enmascaran. Los reportes de newman se limpian de secretos y tokens. No pegues filas en la conversación.
6. Un posible defecto **no se corrige aquí**. Se abre `PROPUESTA_Dnn_*.md` y sigue el procedimiento DA-xx (skill `factory-rule-tests`).

## Pasos

1. **Datos.** Completa `variables` de la campaña. Para cada cadena X: `sol_X`, `suc_X` y `mora_X` (AAAA-MM-DD); además `aviso`.
   - Busca solicitudes libres (0 avisos y 0 deudas para la mora) con `EXITO_CONTROLADO/consultas_candidatas_alta.sql` y `tools/ejecutar_consultas_sql.py`.
   - Las cadenas A y B necesitan dos conceptos (RE01 y RE02), porque borrar el único rechaza con 1036.
   - La rama vigente (D-8) y la modificación (D-20) están fuera hasta que se corrijan.
2. **Validar:** `python -X utf8 tools/campana.py validar --campana <campana.json>`. Exige 10 casos o más y 3 ramas o más. Revisa las referencias entre casos y que todo SQL sea de solo lectura.
3. **Ensayo:** `... ensayo --campana <campana.json> --confirmar-ensayo`. Deja `ensayo.json` (conteos por paso) y `ensayo_detalle.json` (filas enmascaradas).
   - Si un caso no da lo esperado, diagnostícalo con `client_info` del paso y la skill `factory-exito-controlado`, antes de seguir.
   - Si dice "CONFIRMADO DESDE OTRA SESIÓN", detente y avisa al DBA.
4. **Colección:** `... coleccion --campana <campana.json>`. Escribe `campana.postman_collection.json` y `correr-campana.ps1`. Requiere newman (`npm install -g newman`).
5. **Línea base, justo antes:** `... linea-base --campana <campana.json>`.
6. **La persona corre** `correr-campana.ps1 -Escribir`. Sin `-Escribir` todas las requests se omiten (sirve para probar la colección).
7. **Verificar:** `... verificar --campana <campana.json> --reporte <reporte_newman_*.json>`. Si se corrió más de una vez, repite `--reporte` en orden. Escribe `verificacion.json` y `HALLAZGOS.md`:
   - **defecto · escritura**: el COMMIT escribió distinto que el ensayo en una tabla.
   - **defecto · resultado**: código, advertencias o mensaje distintos de lo esperado.
   - **defecto · invariante**: un dato incoherente.
   - **revisar**: advertencias distintas entre ensayo y COMMIT, o invariantes que son hipótesis (p.ej. `totales_del_aviso_cuadran`).
8. **Informa** los hallazgos, las filas autónomas y la propuesta de cada posible defecto, sin aplicarla.

## Efectos que solo existen con COMMIT (2026-12-16)

Hay efectos que crea un job después de confirmar y que el ensayo no ve. El caso conocido: `PRC_ANULAR_SINIESTRO` necesita una fila en `CASOS_CBRNZA` (RN-234-C), que la distribución de cobranza crea unos 3 minutos después del alta con COMMIT. Con ROLLBACK da 1301. Campos opcionales del caso:
- `esperado_ensayo` `{codigo, regla}`: lo que debe dar el ensayo; `esperado` sigue siendo lo del COMMIT y no se compara ensayo contra COMMIT en ese caso.
- `espera_despues_de` y `espera_segundos`: la request espera hasta N segundos después de la hora de confirmación del caso indicado (se mide contra esa hora, las esperas de varias cadenas no se suman). Pon primero todas las altas y al final las anulaciones. Si newman no respeta la espera, el síntoma es un 1301 con COMMIT.
- `solo_commit_tablas`: tablas que solo escribe ese caso con COMMIT (por ejemplo `ESTDOS_SNSTROS`) y que no se comparan.
- `catalogo`: casos del catálogo que cubre. Si `verificar` no deja hallazgos de ningún tipo, los anota en `evidencias_exito.json` (los ya anotados no se tocan).
Solicitudes candidatas: la consulta de `consultas_candidatas_alta.sql` da retiradas libres; para RE01 y RE02 hace falta que el último recibo tenga los conceptos 01 y 02 (en DEV hubo 4 de 29: 10668687, 10880270, 11445158, 10193708).

## Lecciones de las corridas con newman (2026-12-16)

- **Primera corrida (`ciclo_siniestro`, retiradas):** 13 requests, 44 aserciones, 0 fallas; la espera de 360 s funcionó. `verificar` dio 0 hallazgos y no registró evidencia porque `catalogo` estaba vacío: una campaña solo sube el avance si sus casos declaran casos de catálogo **pendientes**. Revisa `CLASIFICACION_COMPLEJIDAD.md` antes de armar la campaña.
- **Segunda corrida (`altas_vigentes`, riesgo vigente):** armada con `campanas/altas_vigentes/armar_campana.py` a partir de `ciclo_siniestro` (copia casos cambiando la letra de la cadena). Primera verificación: 7 "defectos" de escritura en `DTLLE_MVNTOS_RSRVA`, `LQDCNES_DTLLE_BK` y `LQDCNES_DTLLE_IMG`, todos de las anulaciones. No eran defectos: la anulación con riesgo vigente libera la reserva y copia la liquidación anulada, y el ensayo no lo predice porque da 1301. Se resolvió con `solo_commit_tablas` en las anulaciones y tres invariantes (reserva liberada, liquidación en 02, aviso en 06/02). Se verificó de nuevo con el **mismo reporte** de newman (no hace falta repetir el COMMIT) y quedó en 0. Guarda la primera verificación (`HALLAZGOS_primera_verificacion_*.md`) para dejar traza del cambio.
- **Antes de llamar defecto a una diferencia de escritura**, mira con SELECT qué filas escribió el COMMIT y si el ensayo podía haberlas visto. Si es un efecto del camino que el ensayo no recorre, va a `solo_commit_tablas` con una invariante que lo compruebe; si no, es candidato a defecto (`PROPUESTA_Dnn_*.md`).
- **Comandos en Windows:** `correr-campana.ps1` se llama con ruta (`& ".\runs\...\correr-campana.ps1" -Escribir`), con `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` si hace falta. `verificar` se corre desde `PoC_Factory` y `--reporte` lleva solo el nombre del archivo (se busca en la carpeta de la campaña).
- **Limpieza:** las filas autónomas del ensayo comparten número de siniestro con las del COMMIT (el número se reutiliza tras el ROLLBACK). Separa por `COD_AUD` e `ID_INT_SIN_SAI` exactos y por hora (skill `factory-exito-controlado`).
- **Guía para la persona:** cada campaña lleva `GUIA_EJECUCION.md` con la tabla de cadenas, el estado del ensayo, los tres comandos y el resultado de cada corrida.
- **Tercera corrida (`altas_aumento`, primer intento):** 182 "posibles defectos", todos falsos. `armar_campana.py` quitaba `p_dias_dsfse` de las altas sin desfase; el adapter exige el juego completo de parámetros del procedimiento y respondió HTTP 400 `ADAP0004` en A–D y F, que no escribieron nada. La verificación comparó el ensayo (que sí escribió) contra "nada" y reportó cada tabla. Solo E1/E2 llegaron al paquete. Lecciones:
  - **Nunca quites un parámetro**: manda `null`. `validar` ahora rechaza un caso cuyo juego de parámetros difiere del de la plantilla para el mismo procedimiento (`_parameter_set_errors`).
  - **Antes de leer los hallazgos, mira el código HTTP** de cada ejecución en el reporte de newman. Un 400 o un 401 invalida la verificación de su cadena: es un error de armado, no del paquete.
  - **Cambia la solicitud de una cadena que ya se confirmó** (E pasó de 11714559 a 11779541) y comprueba con SELECT que las nuevas no tienen aviso.
  - **`coleccion` archiva `estado_coleccion.json`** (`estado_coleccion_<fecha>.json`): `correr-campana.ps1` prefiere ese estado a la colección, y sin archivarlo newman repetiría las requests viejas y omitiría los casos con `hecho_` de la corrida anterior.

## Para otro paquete

La campaña es un JSON por corrida: `tablas` (filtro WHERE con binds `:sol`, `:mora`, `:sin`, `:t0`...), `casos` e `invariantes`. Toma como modelo la de registro. La plantilla de la colección es cualquier colección generada del adapter (aporta token, cabeceras, v2/v3 y helpers).
