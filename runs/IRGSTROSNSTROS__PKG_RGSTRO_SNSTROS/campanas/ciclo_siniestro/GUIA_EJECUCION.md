# Guía para ejecutar la campaña `ciclo_siniestro` (registro de siniestros)

Qué hace: 5 cadenas sobre solicitudes retiradas libres en DEV. Primero 5 altas, luego 2 borrados de concepto y al final 5 anulaciones. Cada cadena corre primero con ROLLBACK (ensayo) y después con COMMIT por newman. La verificación compara lo escrito contra el ensayo, tabla por tabla, y revisa 8 invariantes.

Todo se corre desde `C:\Proyectos\Bolivar-SAI-apis\PoC_Factory`, solo en DEV (10.1.2.76), con la VPN activa. Requisitos: Python, Node 20 y newman (`npm install -g newman`).

## 1. Preparar los datos (solo si cambia el día o se reutilizan solicitudes)

Cada solicitud solo sirve una vez: tras el alta ya tiene aviso y deuda. Para repetir la campaña hay que cambiar las variables `sol_X`, `suc_X`, `mora_X` y `aviso` en `campana.json`.

1. Buscar candidatas libres (solo lectura):
   `python -X utf8 tools/ejecutar_consultas_sql.py runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/EXITO_CONTROLADO/consultas_candidatas_alta.sql --salida candidatas.md`
2. Las cadenas A y B necesitan que el último recibo tenga los conceptos 01 y 02 (si no, el borrado de RE02 da 1022). La mora usual es hoy menos 10 días y el aviso es hoy.
3. Validar: `python -X utf8 tools/campana.py validar --campana runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas/ciclo_siniestro/campana.json`

## 2. Ensayo con ROLLBACK

`python -X utf8 tools/campana.py ensayo --campana <campana.json> --confirmar-ensayo`

Esperado: altas 0, borrados 0, anulaciones 1301 (en el ensayo el caso de cobranza aún no existe; con COMMIT lo crea un job). Debe terminar con "Casos que no dieron lo esperado: 0". Si dice "CONFIRMADO DESDE OTRA SESIÓN", detenerse y avisar al DBA.

El ensayo deja 1 fila por cadena en `CO532_AUD_DIST` y filas en `CO532_AUD_INTEGR_SINIESTRO_SAI`. Se anotan para la limpieza del DBA. No se borran desde la fábrica.

## 3. Colección y línea base

1. `python -X utf8 tools/campana.py coleccion --campana <campana.json>` genera la colección y `correr-campana.ps1`.
2. `python -X utf8 tools/campana.py linea-base --campana <campana.json>` justo antes de newman.

## 4. Ejecutar con newman (COMMIT)

```powershell
& ".\runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS\campanas\ciclo_siniestro\correr-campana.ps1" -Escribir
```

- Si PowerShell bloquea scripts: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`.
- Sin `-Escribir` todas las requests se omiten (sirve para probar la colección).
- Pide confirmación escrita. Cada request se omite fuera de DEV, si ya se confirmó o si falló el caso anterior de su cadena.
- Dura unos 6 minutos: las anulaciones esperan 360 s desde el alta.
- Deja `reporte_newman_<fecha>.json` en la carpeta de la campaña.

## 5. Verificar

`python -X utf8 tools/campana.py verificar --campana runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas/ciclo_siniestro/campana.json --reporte reporte_newman_<fecha>.json`

Usar solo el nombre del reporte (se busca en la carpeta de la campaña). Si se corrió más de una vez, repetir `--reporte` en orden. Salidas: `verificacion.json` y `HALLAZGOS.md`.

| Hallazgo | Qué significa |
|---|---|
| defecto · escritura | el COMMIT escribió distinto que el ensayo en una tabla |
| defecto · resultado | código, advertencias o mensaje distintos de lo esperado |
| defecto · invariante | un dato incoherente |
| revisar | advertencias distintas entre ensayo y COMMIT, o invariantes que son hipótesis |

Un posible defecto no se corrige en la campaña. Se abre `PROPUESTA_Dnn_*.md` y sigue el procedimiento DA-xx.

## 6. Resultado de la primera corrida (2026-12-16)

Newman: 13 requests, 44 aserciones, 0 fallidas, 6 min 11 s. Verificación: 0 posibles defectos y 0 para revisar. No se registró evidencia nueva porque los casos de la campaña no declaran casos de catálogo nuevos (`catalogo` vacío): las operaciones de registro, borrado y anulación ya estaban evidenciadas el 2026-12-11.

## 7. Casos de catálogo y avance de la forma

El avance sale de `pruebas_ejecutadas.json` y de `evidencias_exito.json`. Esta campaña solo suma si un caso de campaña lista en `catalogo` un caso de catálogo pendiente y la verificación queda sin hallazgos. 
Para actualizar la pantalla "Avance de la forma", desde `PoC_Factory`:

```powershell
python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS
python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS
python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS
python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS --perfil compartible
python -m http.server 8080 --directory "guias_qa/IRGSTROSNSTROS/guia_qa"
```

Se abre `http://localhost:8080/GUIA_QA.html`. Para publicar en Apps Script se usan `Index.html` y `Datos.html` de `guias_qa/IRGSTROSNSTROS/guia_qa/appsscript/`, con una versión nueva en Administrar implementaciones.

Si además se quiere refrescar la ejecución por regla (casos de rechazo con ROLLBACK), antes del paso de la guía:

```powershell
python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance "F2,F3,F4,F5,F6,F8,F9,F10,F11,F12,F15,F16,F17" --paquete PKG_RGSTRO_SNSTROS --fase ejecutar_pruebas
python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance F13,F14 --paquete PKG_LQDCN_SNSTROS --fase ejecutar_pruebas
```

Cada una tarda de 1 a 2 minutos. Revise la vigilancia de escritura y cada FALLA antes de generar la guía.
