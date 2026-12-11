# Plan de Mejora Frontend y UX — Guía QA (`appsscript`)

**Objetivo:** Mejorar la UI/UX, la organización de la información y las métricas de migración de la Guía QA publicada como aplicación web en Google Apps Script (`runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/guia_qa/appsscript`), manteniendo la compatibilidad con el entorno sandboxed de GAS y el generador de la fábrica (`tools/generar_guia_qa.py`).

---

## 1. Diagnóstico del estado actual

### Qué está bien resuelto hoy
- **Arquitectura compatible con Google Apps Script (GAS):** `Code.gs` sirve `Index.html` e incluye `Datos.html` con el JSON embebido, sin dependencias de CDNs externos (fuente Roboto en base64, iconos SVG inline). Esto evita bloqueos de CSP en el iframe de GAS.
- **Trazabilidad cruzada:** Los chips (`ruleChip`, `procChip`, `caseChip`, `opChip`) permiten navegar entre operaciones, reglas, procedimientos y casos.
- **Búsqueda global (`Ctrl+K`), exportación CSV/JSON y vista imprimible (`#printdoc`):** Cubren adecuadamente la consulta puntual y la generación de PDF.

### Brechas de UI/UX, Información y GAS
1. **Falta una vista ejecutiva de migración (Dashboard real):**
   - `viewInicio()` mezcla un *hero* descriptivo, 4 accesos rápidos, alertas puntuales y solo 3 tarjetas con barras simples (`Casos`, `Reglas`, `Tu avance`).
   - `viewTecnico()` muestra el estado de compilación, los gates y 2 barras adicionales, pero **no clasifica ni desglosa** la información de migración (por operación, tipo de regla, modo directa vs. adaptada, categoría de códigos, criticidad de preguntas, etc.).
2. **Datos ricos subutilizados:**
   - En `GUIA_QA.json` ya existen **307 reglas**, **332 casos**, **170 procedimientos**, **97 códigos**, **31 preguntas abiertas** y **134 tablas**, pero en `Inicio` solo se ve el conteo plano.
   - Adicionalmente, la corrida cuenta con artefactos como `classification.json` (reglas descartadas de la forma y su motivo), `motivos_no_ejecutables.json` y `metrics.json` que pueden enriquecer el dashboard si `tools/generar_guia_qa.py` los resume en `Datos.html`.
3. **Problemas de usabilidad en tablas y listas largas:**
   - En `opCases()` la lista muestra tarjetas de 20 en 20, sin vista compacta/tabla para comparar rápido.
   - El caso fallido (`falla`) solo aparece en una alerta en `Inicio`, sin un filtro directo de *"Con falla"* en los selectores de `viewCasos()` ni `opCases()` (el `<select>` de estado solo ofrece `ejecutado` y `plantilla`).
   - El menú lateral tiene **13 ítems** en 5 grupos (`Panel`, `Probar`, `Consultar`, `Referencia`, `Proyecto`), diluyendo qué es trabajo diario de QA vs. referencia o administración (`Despliegue` aparece al mismo nivel para todos los usuarios).
4. **Particularidades de Google Apps Script a cuidar:**
   - **Peso del payload:** `Datos.html` pesa ~1.5 MB y `Index.html` ~194 KB. Para no degradar la carga en el iframe de GAS, cualquier visualización gráfica debe implementarse con **SVG nativo y CSS puro** (evitando librerías externas pesadas).
   - **Persistencia local frágil:** El avance del QA (`markBox`, respuestas a preguntas) se guarda en `localStorage`. En el iframe de GAS (`googleusercontent.com`), si cambia la versión de implementación o el usuario cambia de navegador, el avance queda aislado.
   - **Rutas `#hash` en iframe:** `history.replaceState` puede fallar dentro del iframe de GAS, por lo que compartir enlaces directos desde la barra del navegador no funciona para otros usuarios.

---

## 2. Propuesta de Dashboard y Clasificación de Datos

Con los datos actuales de `GUIA_QA.json`, se propone construir una vista **`Dashboard de Migración`** (o potenciar `Inicio`) organizada en 4 bloques clasificatorios:

### A. Salud y Avance de la Migración (KPIs ejecutivos)
- **Estado del paquete:** `VALID` (`PACKAGE` y `PACKAGE BODY` con fecha de compilación) + estado de `Gate 1` y `Gate 2`.
- **Madurez de pruebas (332 casos):**
  - `129` ejecutados con datos reales (`38.9%`)
  - `1` ejecutado con falla (`0.3%` — destacado como bloqueante/alerta accionable)
  - `202` en plantilla por completar (`60.8%`)
- **Cobertura de reglas (307 reglas):**
  - `107` verificadas con caso ejecutado (`34.9%`)
  - `200` con caso asignado pendiente (`65.1%`)
- **Riesgos / Pendientes de definición:** `31` preguntas abiertas (`7` prioridad alta, `24` media; `17` arquitectura, `14` negocio).

### B. Clasificación por Operación Pública (Matriz comparativa)
Tabla/tarjetas comparativas de las 4 operaciones públicas:
- `PRC_REGISTRAR_SINIESTRO` (`ensayo`): 156 casos · 145 procedimientos.
- `PRC_CONSULTAR_SOLICITUD` (`lectura`): 143 casos · 68 procedimientos.
- `PRC_ANULAR_SINIESTRO` (`ensayo`): 25 casos · 17 procedimientos.
- `PRC_BORRAR_CONCEPTO` (`ensayo`): 8 casos · 20 procedimientos.
*(Cada fila con barra apilada de casos `ejecutado / falla / plantilla` y enlace directo).*

### C. Clasificación de Reglas de Negocio
1. **Por naturaleza funcional (`tipo`):**
   - `calculo` (94) · `estado` (61) · `validacion_campo` (48) · `integracion` (41) · `persistencia` (37) · `precondicion` (14) · `seguridad` (9) · `auditoria` (3).
2. **Por estrategia de migración (`modo`):**
   - `Directa` (212 — 69.1%) vs. `Adaptada a la API` (95 — 30.9%, reglas que provenían de UI/globals de Oracle Forms y se adaptaron a parámetros/respuestas PL/SQL).
   - *Opcional desde `classification.json`:* incluir el conteo de reglas `descartadas` de la forma `IRGSTROSNSTROS` para dar visibilidad del universo completo extraído.

### D. Clasificación de Pruebas, Códigos y Pendientes
- **Casos por `tipo`:** `negativo` (170), `comportamiento` (142), `caracterizacion` (15), `camino_feliz` (4), sin clasificar (1).
- **Catálogo de Códigos (`97`):** `VALIDACION` (42), `NOTIFICACION` (20), `CONFLICTO` (14), `NO_ENCONTRADO` (11), `INTERNO` (6), `DEPENDENCIA` (3), `OK` (1).
- **Preguntas abiertas (`31`):** matriz `Responsable (Arquitectura vs. Negocio)` × `Prioridad (Alta vs. Media)`.

---

## 3. Mejoras de UI/UX recomendadas

1. **Jerarquizar la navegación del sidebar:**
   - Separar claramente: **Dashboard / Resumen**, **Mesa de trabajo QA** (`Operaciones`, `Casos`, `Consultas`), **Catálogos** (`Reglas`, `Procedimientos`, `Códigos`, `Preguntas`) y agrupar `Despliegue` y `Seguimiento técnico` en **Proyecto / Administración**.
2. **Filtros cruzados desde el Dashboard (Drill-down):**
   - Hacer que cada barra o segmento del dashboard sea interactivo: al hacer clic en *"7 preguntas de prioridad alta"*, *"1 caso con falla"* o *"95 reglas adaptadas"*, navegar a la vista correspondiente con el filtro aplicado.
3. **Corregir inconsistencias de filtros actuales:**
   - Agregar el estado `falla` al filtro de `viewCasos()` y `opCases()`.
   - Agregar filtro por `tipo` de caso (`negativo`, `comportamiento`, `caracterizacion`, `camino_feliz`) y por `modo` de regla (`directa` / `adaptada`).
4. **Mejorar la experiencia en `Casos` y `Operaciones`:**
   - Toggle entre **Vista Tarjetas** (actual, para copiar SQL) y **Vista Compacta/Tabla** con estado de marca del tester (`Pasó / Falló / Bloqueado / Sin revisar`).
   - Resaltar visualmente las variables `&` o placeholders en los bloques SQL (`codeBlock`) para evitar olvidos al ejecutar.
5. **UX específica para Google Apps Script:**
   - Indicador visible de perfil (`interno` vs. `compartible`) y botón **"Copiar referencia"** en fichas de reglas/casos para compartir fácilmente identificadores (`RN-xxx`, `TC-xxx`) dado que la URL del navegador en GAS no refleja el `#hash`.

---

## 4. Ideas adicionales de alto impacto

1. **Persistencia colaborativa en Google Apps Script (sin BD externa):**
   - Aprovechando que `appsscript.json` usa `"executeAs": "USER_ACCESSING"` y `"access": "DOMAIN"`, `Code.gs` puede identificar al usuario (`Session.getActiveUser().getEmail()`) y guardar/leer las marcas de QA y respuestas en una **Google Sheet vinculada** mediante `google.script.run`, con fallback a `localStorage` en modo local.
2. **Análisis de brechas ("Qué falta por probar"):**
   - Cruzar reglas `con_caso` (200) vs. casos en `plantilla` (202) para priorizar qué reglas críticas (`seguridad`, `persistencia`) o procedimientos aún no tienen datos reales ejecutados.
3. **Diagrama de flujo de dependencias en SVG:**
   - En `fichaProc()`, complementar los chips de *"Lo llaman"* y *"Llama a"* con un mini diagrama SVG de flujo (`Operación Pública → Orquestador → Procedimiento`).
4. **Comparador "Antes (Oracle Forms) vs. Ahora (PL/SQL API)":**
   - Destacar las **95 reglas `adaptada`** mostrando lado a lado el comportamiento original en Forms (`GLOBAL.*`, `SYSTEM.FORM_STATUS`, `EXIT_FORM`) frente a la implementación actual en `PKG_RGSTRO_SNSTROS`.
5. **Reporte Ejecutivo de Cierre QA en PDF:**
   - Incluir los gráficos SVG del dashboard y el resumen de avance del tester dentro de `#printdoc`.

---

## 5. Plan de implementación por fases

> **Nota arquitectónica:** Dado que `appsscript/Index.html` y `Datos.html` se generan desde `tools/generar_guia_qa.py`, los cambios deben realizarse en la plantilla/generador para no perderse al regenerar la guía.

| Fase | Alcance | Esfuerzo estimado | Dependencias |
| :--- | :--- | :--- | :--- |
| **Fase 1: Dashboard de Migración (Frontend)** | Nueva vista/sección `Dashboard` con clasificación de reglas (`tipo`, `modo`), casos (`estado`, `tipo`, por operación), códigos (`categoria`), preguntas (`responsable` × `prioridad`) usando **SVG nativo + CSS**. Drill-down con clic a filtros. | Bajo – Medio | Ninguna (usa 100% los datos actuales de `Datos.html`). |
| **Fase 2: Mejoras UI/UX en filtros y flujos QA** | Agregar filtros faltantes (`falla`, `tipo` de caso, `modo` de regla), vista compacta en casos, reorganización del sidebar y botón de copiar referencia interna para GAS. | Bajo | Ninguna. |
| **Fase 3: Enriquecimiento de datos en el generador** | Actualizar `tools/generar_guia_qa.py` para inyectar métricas adicionales de la corrida (`classification.json`: reglas descartadas, `motivos_no_ejecutables.json` para los 202 casos plantilla, y resumen de `metrics.json`). | Medio | Revisar estructura de `tools/generar_guia_qa.py`. |
| **Fase 4: Colaboración en Google Apps Script (Opcional)** | Añadir endpoints en `Code.gs` (`google.script.run`) conectados a una Google Sheet del dominio para persistir marcas de casos y respuestas a preguntas de forma compartida. | Medio – Alto | Definir ID de Google Sheet y permisos en `appsscript.json`. |
