---
inclusion: always
---

# Actualizar los datos de prueba y la guía QA (oracle-forms-factory)

Cuando la persona pida "actualizar los datos de prueba", "actualizar la guía" o "regenerar la guía QA", el entregable es la **guía consolidada de la forma**, no la guía de una corrida. Para `IRGSTROSNSTROS` junta `PKG_RGSTRO_SNSTROS` y `PKG_LQDCN_SNSTROS` en `guias_qa/IRGSTROSNSTROS/`.

## Procedimiento (siempre en este orden, desde `PoC_Factory`)

1. **Pruebas de cada paquete que cambió**, con ROLLBACK y `P_CONFIRMAR FALSE` (skill `factory-rule-tests`):
   ```powershell
   python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance "F2,F3,F4,F5,F6,F8,F9,F10,F11,F12,F15,F16,F17" --paquete PKG_RGSTRO_SNSTROS --fase ejecutar_pruebas
   python -X utf8 orchestrator.py --forma IRGSTROSNSTROS --alcance F13,F14 --paquete PKG_LQDCN_SNSTROS --fase ejecutar_pruebas
   ```
   Tarda 1 a 2 minutos por paquete: lánzalo como proceso en segundo plano y lee la salida. Revisa la vigilancia y cada FALLA antes de seguir.
2. **Motivos de los casos en plantilla**, una vez por corrida:
   ```powershell
   python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS
   python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS
   python -X utf8 tools/verificar_por_codigo.py --run runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS --run runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS
   python -X utf8 tools/marcar_no_aplica_api.py --run runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS --run runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS
   ```
   El segundo deja los casos de falla de base como "Verificado por código" (DA-41, DA-42) y el tercero saca del total los que no aplican a la API (DA-47).
3. **Guía consolidada de la forma**, interna y compartible:
   ```powershell
   python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS
   python -X utf8 tools/generar_guia_qa.py --forma IRGSTROSNSTROS --perfil compartible
   ```
   Las guías por corrida (`--corrida ...`) se pueden regenerar también, pero no son las que se publican.
4. **Revisión local antes de publicar.** La persona la abre así:
   ```powershell
   python -m http.server 8080 --directory "guias_qa/IRGSTROSNSTROS/guia_qa"
   # http://localhost:8080/GUIA_QA.html
   ```
   Para la compartible, `--directory "guias_qa/IRGSTROSNSTROS/guia_qa_compartible"`. No ejecutes tú el servidor: es un proceso largo; da el comando.
5. **Publicación en Apps Script** (la hace la persona): `Index.html` y `Datos.html` de `guias_qa/IRGSTROSNSTROS/guia_qa/appsscript/`, y una versión nueva en Administrar implementaciones para conservar la URL. Nunca los de `runs/<corrida>/guia_qa/appsscript/`.
6. **Documentación:** cifras de la guía en la sección de la forma de `ESTADO.md`, entrada en `CHANGELOG.md` si cambió algo, y `python tests/docs_check.py update` y `check`.

## PDF "Guía de pruebas QA"

Documento aparte para QA que explica cómo probar cada paquete (no muestra avance). Si cambió una operación, una validación o un defecto, el agente actualiza `runs/<FORMA>__<PAQUETE>/GUIA_PRUEBAS_QA.md` (skill `factory-guia-pruebas-pdf`) y regenera:
```powershell
python -X utf8 tools/generar_pdf_pruebas_qa.py --forma IRGSTROSNSTROS
```
Sale en `guias_qa/IRGSTROSNSTROS/GUIA_PRUEBAS_IRGSTROSNSTROS.pdf`. La persona lo revisa y marca cada parte como `Revisado`; el agente no lo hace.

## Al informar

Entrega las cifras de "Avance de la forma" (casos ejecutados, reglas probadas, fallas y preguntas abiertas, total y por paquete) y repite los comandos de los pasos 4 y 5. No hagas commit.

## Si la forma tiene otro paquete

`generar_guia_qa.py --forma` solo incluye las corridas cuyo paquete tiene perfil en `PROFILES`. Un paquete nuevo de la forma necesita su perfil antes de aparecer (skill `factory-guia-qa`).
