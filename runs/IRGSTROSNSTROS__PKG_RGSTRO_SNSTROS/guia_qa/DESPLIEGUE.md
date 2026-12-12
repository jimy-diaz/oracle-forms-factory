# Guía QA: despliegue

La guía es una página estática (sin servidor ni base de datos). Se genera desde la fábrica y se publica como aplicación web de Google Apps Script.

## 1. Probar en local

```powershell
# desde PoC_Factory
python -X utf8 tools/generar_guia_qa.py
```

Abre `runs/<corrida>/guia_qa/GUIA_QA.html` con doble clic, o sírvela:

```powershell
python -m http.server 8080 --directory runs/<corrida>/guia_qa
# http://localhost:8080/GUIA_QA.html
```

Logo: guarda el logo institucional como `tools/guia_qa/logo.png` antes de generar. Si no existe, el encabezado muestra la marca «SAI».

## 2. Publicar en Google Apps Script

Archivos en `guia_qa/appsscript/`: `Index.html`, `Datos.html`, `Code.gs`, `appsscript.json`.

1. En script.google.com crea un proyecto nuevo.
2. Configuración del proyecto: activa «Mostrar el archivo de manifiesto appsscript.json» y pega el contenido del archivo.
3. Pega `Code.gs`. Crea dos archivos HTML llamados `Index` y `Datos` (sin extensión) y pega su contenido.
4. Implementar, Nueva implementación, Aplicación web. Ejecutar como: el usuario que accede. Acceso: tu dominio. Copia la URL.
5. Para actualizar: pega de nuevo `Datos.html` e `Index.html`, y crea una versión nueva en Administrar implementaciones. La URL no cambia.

Alternativa con clasp (Node.js 20+, paquete desde el repositorio institucional):

```powershell
clasp login
clasp create --type webapp --title "Guia QA" --rootDir runs/<corrida>/guia_qa/appsscript
clasp push
clasp deploy --description "Guia QA"
```

## 3. Versión compartible

```powershell
python -X utf8 tools/generar_guia_qa.py --perfil compartible
```

Sale en `runs/<corrida>/guia_qa_compartible/`. Los números de solicitud y siniestro pasan a tokens `SOL-xxxxxx` / `SNS-xxxxxx` (HMAC-SHA256) y forma, paquete y esquema pasan a alias. El mapa token a número real y la clave quedan en `guia_qa/privado/` (ignorado por git). No compartas esa carpeta. Puedes fijar la clave con la variable de entorno `GUIA_QA_CLAVE`.

Esta versión sirve para revisión (incluida la de otra IA), no para ejecutar los bloques.
