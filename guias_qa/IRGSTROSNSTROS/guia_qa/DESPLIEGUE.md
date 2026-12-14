# Guía QA: despliegue

La guía es una página estática (sin servidor ni base de datos). Se genera desde la fábrica y se publica como aplicación web de Google Apps Script.

**La guía que se publica es la de la forma**, con todos sus paquetes: para `IRGSTROSNSTROS`, registro (`PKG_RGSTRO_SNSTROS`) y liquidación (`PKG_LQDCN_SNSTROS`) en `guias_qa/IRGSTROSNSTROS/`. Las guías de cada corrida (`runs/<corrida>/guia_qa/`) siguen existiendo, pero muestran un solo paquete.

## 1. Actualizar los datos de prueba y generar

Desde `PoC_Factory`, en este orden:

```powershell
# 1. Pruebas de cada paquete que cambió (ROLLBACK, P_CONFIRMAR FALSE)
python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance "F2,F3,F4,F5,F6,F8,F9,F10,F11,F12,F15,F16,F17" --paquete PKG_RGSTRO_SNSTROS --fase ejecutar_pruebas
python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance F13,F14 --paquete PKG_LQDCN_SNSTROS --fase ejecutar_pruebas

# 2. Motivos de los casos en plantilla
python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS
python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS

# 3. Guía de la forma, interna y compartible
python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS
python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS --perfil compartible
```

## 2. Revisar en local antes de publicar

```powershell
python -m http.server 8080 --directory "guias_qa/IRGSTROSNSTROS/guia_qa"
# http://localhost:8080/GUIA_QA.html
```

También abre con doble clic en `guias_qa/IRGSTROSNSTROS/guia_qa/GUIA_QA.html`. Abre en "Avance de la forma"; el selector "Paquete" del menú cambia entre registro y liquidación. Para la compartible usa `--directory "guias_qa/IRGSTROSNSTROS/guia_qa_compartible"`. Detén el servidor con Ctrl+C.

Logo: guarda el logo institucional como `tools/guia_qa/logo.png` antes de generar. Si no existe, el encabezado muestra la marca «SAI».

## 3. Publicar en Google Apps Script

Archivos en `guias_qa/IRGSTROSNSTROS/guia_qa/appsscript/`: `Index.html`, `Datos.html`, `Code.gs`, `appsscript.json`. No uses los de `runs/<corrida>/guia_qa/appsscript/`.

1. En script.google.com crea un proyecto nuevo (solo la primera vez).
2. Configuración del proyecto: activa «Mostrar el archivo de manifiesto appsscript.json» y pega el contenido del archivo.
3. Pega `Code.gs`. Crea dos archivos HTML llamados `Index` y `Datos` (sin extensión) y pega su contenido.
4. Implementar, Nueva implementación, Aplicación web. Ejecutar como: el usuario que accede. Acceso: tu dominio. Copia la URL.
5. Para actualizar: pega de nuevo `Datos.html` e `Index.html`, y crea una versión nueva en Administrar implementaciones. La URL no cambia.

Alternativa con clasp (Node.js 20+, paquete desde el repositorio institucional):

```powershell
clasp login
clasp create --type webapp --title "Guia QA" --rootDir guias_qa/IRGSTROSNSTROS/guia_qa/appsscript
clasp push
clasp deploy --description "Guia QA"
```

## 4. Versión compartible

Sale en `guias_qa/IRGSTROSNSTROS/guia_qa_compartible/`. Los números de solicitud y siniestro pasan a tokens `SOL-xxxxxx` / `SNS-xxxxxx` (HMAC-SHA256), la forma a `FORMA_ORIGEN`, cada paquete a `PAQUETE_1`, `PAQUETE_2` y el esquema a `ESQUEMA_DEV`. El mapa token a número real y la clave quedan en `runs/<corrida>/guia_qa/privado/` (ignorado por git). No compartas esa carpeta. Puedes fijar la clave con la variable de entorno `GUIA_QA_CLAVE`.

Esta versión sirve para revisión (incluida la de otra IA), no para ejecutar los bloques.

## Guía de una sola corrida

```powershell
python -X utf8 tools/generar_guia_qa.py --corrida IRGSTROSNSTROS__PKG_LQDCN_SNSTROS
python -m http.server 8080 --directory "runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/guia_qa"
```
