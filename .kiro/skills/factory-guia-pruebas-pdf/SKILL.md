---
name: factory-guia-pruebas-pdf
description: Redacta y genera el PDF "Guía de pruebas QA" de una forma de la fábrica Oracle Forms a PL/SQL (IRGSTROSNSTROS = registro + liquidación), con el estilo corporativo Bolívar. Un agente escribe por paquete runs/<FORMA>__<PAQUETE>/GUIA_PRUEBAS_QA.md explicando a QA cómo preparar, ejecutar y verificar las pruebas de cada operación, y tools/generar_pdf_pruebas_qa.py arma portada, contenido y capítulos y lo imprime a PDF. La persona revisa antes de publicar. Úsalo cuando pidan el PDF de pruebas, la documentación para QA, cómo probar los paquetes o actualizar la guía de pruebas.
always: false
triggers: PDF de pruebas, guía de pruebas QA, documentación QA, cómo probar los paquetes, GUIA_PRUEBAS_QA, generar_pdf_pruebas_qa
---

# Guía de pruebas QA en PDF

La audiencia es **QA**. El documento explica **cómo probar** cada paquete: qué preparar, cómo llamar cada operación, en qué orden valida, qué escenarios probar, qué esperar y qué verificar. **No es un reporte de avance**: no lleva porcentajes, conteos de casos ejecutados ni tableros (eso está en la guía HTML).

Referencia de estructura y tono: la documentación técnica de `PKG_NVDDES_SLCTDES` v1 (tablas con encabezado verde, avisos, bloques de código, secciones numeradas), adaptada a pruebas.

## Flujo

1. **Redacción (agente).** Escribe o actualiza `runs/<FORMA>__<PAQUETE>/GUIA_PRUEBAS_QA.md` de cada paquete con la estructura de abajo. Deja `estado: Borrador` y `revisado_por` vacío.
2. **Generación (determinista):**
   ```powershell
   python -X utf8 tools/generar_pdf_pruebas_qa.py --forma IRGSTROSNSTROS
   ```
   Escribe `guias_qa/IRGSTROSNSTROS/GUIA_PRUEBAS_IRGSTROSNSTROS.html` y `.pdf`. Un paquete sin markdown sale como "Pendiente de redacción".
3. **Revisión (persona).** Lee el PDF. Para aprobar una parte pone en su markdown `estado: Revisado`, `revisado_por: <usuario>` y `fecha_revision: AAAA-MM-DD`, y se regenera. El agente nunca marca una parte como revisada.
4. Revisa el PDF con una captura o abriéndolo, y anota el cambio en `CHANGELOG.md`. No hagas commit.

## Fuentes que debe leer el agente (solo lectura)

- `design.json` y `output/<PAQUETE>.pks`: operaciones, `T_ENTRADA` con descripción de cada campo, códigos (categoría, HTTP, reglas).
- `output/<PAQUETE>.pkb`: orquestadores `PRC_ORQ_*` (orden real de las validaciones) y validación de entrada.
- `escenario_pruebas.json` y `pruebas_ejecutadas.json`: datos reales que ya funcionaron (sirven de ejemplo) y la lógica para elegirlos.
- `motivos_no_ejecutables.json`, `ESTADO.md` (sección de la corrida), `PROPUESTA_D*.md`, `decisiones_aprobador.md`: qué no se puede probar con ROLLBACK, defectos abiertos y decisiones que cambian el comportamiento frente a la forma.
- Skills `factory-rule-tests`, `factory-barrido-casos`, `factory-exito-controlado`: salvaguardas y lecciones de pruebas.
- Consultas `oracle-sai::query` (solo SELECT) si necesita confirmar un dato. No escribe en la base.

## Estructura de `GUIA_PRUEBAS_QA.md`

```markdown
---
titulo: Liquidación de siniestros
estado: Borrador
autor: agente (factory-guia-pruebas-pdf)
revisado_por:
fecha_revision:
---

## 1. Qué hace el paquete y qué se prueba
## 2. Antes de empezar
## 3. Cómo se arma un bloque de prueba
## 4. <Operación 1>      (una sección por operación pública)
### Para qué sirve
### Datos que debes informar
### Orden de las validaciones
### Escenarios a probar
### Qué no se prueba con ROLLBACK
## N. Cómo interpretar los códigos de resultado
## N+1. Cómo conseguir datos de prueba
## N+2. Qué revisar en la base después de un ensayo
## N+3. Diferencias con la forma y defectos conocidos
## N+4. Cómo reportar un resultado
```

No uses `#` (el título de la parte lo pone el generador). Numera las secciones `##` a mano.

### Contenido mínimo por sección

- **1.** Qué hace el paquete en palabras de negocio (3 a 6 líneas), quién lo llama (por ejemplo, registro invoca a liquidación con `P_CONFIRMAR FALSE`) y tabla de operaciones con su nivel de riesgo (solo lectura, ensayo con ROLLBACK, llega a un COMMIT ajeno).
- **2.** Ambiente DEV, cliente SQL, `SET SERVEROUTPUT ON`, usuario de prueba de los bloques, y las salvaguardas en un aviso `[!PELIGRO]`: `P_CONFIRMAR => FALSE`, terminar en ROLLBACK, qué operaciones o ramas no ejecutar.
- **3.** Bloque modelo completo (DECLARE, asignaciones, llamada, impresión, ROLLBACK) y tabla de los campos de `T_RESULTADO` con cómo leerlos.
- **4.** Por operación:
  - *Datos que debes informar:* tabla Campo · Obligatorio · Qué poner · Si no se envía.
  - *Orden de las validaciones:* tabla Paso · Qué valida · Código si falla. Explica que el primer rechazo gana y cómo eso condiciona el dato.
  - *Escenarios a probar:* tabla o lista Escenario · Cómo preparar el dato · Entrada clave · Resultado esperado (código y categoría) · Qué verificar. Incluye el camino feliz y al menos los rechazos que QA puede reproducir. Un ejemplo real tomado del escenario se muestra como bloque SQL.
  - *Qué no se prueba con ROLLBACK* y por qué (falla de la base, COMMIT ajeno, depende de un defecto), en lenguaje de negocio.
- **N.** Categorías (OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO): qué significa cada una para QA y qué hacer. Las notificaciones de una operación que escribe significan que llegó al final.
- **N+1.** Qué condición buscar para cada familia de escenarios y una consulta SELECT tipo (con `ROWNUM`), más los datos que envejecen.
- **N+2.** Tablas a mirar con SELECT antes del ROLLBACK y bitácoras autónomas que puedan quedar.
- **N+3.** Diferencias deliberadas con la forma que cambian el resultado esperado y defectos abiertos (con su propuesta), dichos de modo que QA no los reporte como falla nueva.
- **N+4.** Qué anotar al reportar: caso, bloque ejecutado, salida completa, dato usado, fecha.

## Reglas de redacción

- Español claro para QA, frases completas, sin jerga del equipo. Si citas una regla, pon su id y qué valida (`RN-223, no más de 60 días`). Explica `DA-xx` o `D-xx` la primera vez o no los uses.
- Nada de cifras de avance (casos ejecutados, porcentajes) ni nombres de archivos de la fábrica salvo los que QA usa.
- Cada afirmación sale del código o de los artefactos; si no la puedes confirmar, no la escribas.
- Todo bloque SQL termina en `ROLLBACK;` y, si la firma lo tiene, llama con `P_CONFIRMAR => FALSE` (o el argumento `FALSE` en posición). Nunca un bloque que pueda llegar a un COMMIT ajeno.
- Markdown admitido por el generador: `##`, `###`, párrafos, listas `-` y `1.` (un nivel; las líneas de continuación con dos espacios), tablas `|`, bloques ``` con lenguaje, avisos `> [!NOTA] Título`, `> [!AVISO] Título`, `> [!PELIGRO] Título`, `**negrita**` y `` `código` ``. Nada de HTML, imágenes ni listas anidadas.

## Generador

`tools/generar_pdf_pruebas_qa.py` no redacta: junta los capítulos en el orden de `PROFILES` de `generar_guia_qa.py`, arma portada (verde, como la referencia), contenido con enlaces y un capítulo por paquete con su estado de revisión, y lo imprime con Chrome o Edge (`--headless=new --print-to-pdf`, o `CHROME_PATH`). `--solo-html` deja solo el HTML. Usa `fuentes.css` y `tokens.css` de `estilo-bolivar-html` más su CSS de impresión. Pruebas en `tests/test_generar_pdf_pruebas_qa.py`.
