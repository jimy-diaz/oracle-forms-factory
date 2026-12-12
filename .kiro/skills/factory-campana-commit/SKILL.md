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

## Para otro paquete

La campaña es un JSON por corrida: `tablas` (filtro WHERE con binds `:sol`, `:mora`, `:sin`, `:t0`...), `casos` e `invariantes`. Toma como modelo la de registro. La plantilla de la colección es cualquier colección generada del adapter (aporta token, cabeceras, v2/v3 y helpers).
