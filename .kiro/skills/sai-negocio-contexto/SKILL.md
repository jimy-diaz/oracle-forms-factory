---
name: sai-negocio-contexto
description: Explica el negocio de SAI (Sistema de Arrendamiento e Indemnizaciones, El Libertador y Seguros Bolívar) a quien no lo conoce: qué es el seguro de arrendamiento, el ciclo de vida de una solicitud, qué es un amparo, un concepto y un siniestro, qué dispara el flujo de registro de siniestros y qué hace cada procedimiento de PKG_RGSTRO_SNSTROS. Úsalo cuando alguien pregunte qué hace la compañía, qué significa un término del negocio, cómo empieza un siniestro o necesite orientarse antes de leer reglas o código.
always: false
triggers: negocio, qué hace la compañía, amparo, siniestro, ciclo de vida, glosario, El Libertador, seguro de arrendamiento, onboarding, explicar el negocio
---

# sai-negocio-contexto

Los documentos para una persona sin contexto están en `docs/negocio/` del proyecto `oracle-forms-factory`:

| Documento | Úsalo para |
|---|---|
| `00_INDICE.md` | Orden de lectura y cómo leer las marcas de certeza |
| `01_QUE_ES_EL_NEGOCIO.md` | Qué hace la compañía, actores, productos y flujo del dinero |
| `02_CICLO_DE_VIDA.md` | Las 8 fases y qué dispara cada una; tipos de póliza |
| `03_AMPAROS_Y_CONCEPTOS.md` | Amparos, conceptos de valor, avisado y constituido, periodos, desfase |
| `04_EL_SINIESTRO_Y_LOS_4_PROCEDIMIENTOS.md` | Qué dispara el siniestro y qué hace cada procedimiento del paquete |
| `05_GLOSARIO.md` | Términos del negocio, del sistema y códigos |

## Cómo responder

1. Lee primero el documento que corresponde; no inventes términos de seguros.
2. Marca como "por confirmar con negocio" todo lo que sea interpretación. Hay dos temas abiertos: el significado de los estados de pago 02 y 03 (la capacitación dice suspendido, el paquete dice anulado y objetado; los datos de dev apoyan al paquete) y los amparos 06 a 13, que están vigentes en `AMPROS_PRDCTO` pero el paquete rechaza (defecto D-6, decisión de negocio). Los amparos 02 y 03 están retirados (estado R).
3. Para cifras o reglas del paquete, ve a la corrida: `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/` (`REGLAS_CONSOLIDADAS.md`, `DETALLE_REGLAS.md`, `PRUEBAS_EJECUTADAS.md`).

## Fuentes originales (solo lectura, son de otro proyecto)

- `DocumentacionSAI/ProcesosSAI/CICLO-VIDA-POLIZAS-SAI.md`: ciclo de vida, tablas y glosario.
- `DocumentacionSAI/ProcesosSAI/SAI-CAPACITACIONES.md`: 12 capacitaciones, visión del negocio, cierres e interfaces.
- Servidor `sai-docs`: `sai_get_form_doc` con el nombre de la forma (por ejemplo `IRGSTROSNSTROS`) y `sai_search`. La documentación de una forma pesa cientos de miles de caracteres: la herramienta la guarda en un archivo y se lee por partes con `Select-String`.

## Cómo mantenerlos al día

- Si cambia el paquete, las pruebas o una decisión (`DA-xx`), actualiza el cuadro "Qué se ha probado" de `04` con los números de `pruebas_ejecutadas.json` (cuenta por el campo `operacion` de cada caso).
- Cada afirmación nueva debe salir de una fuente o de una consulta, y llevar la marca de certeza que corresponda.
- No cambies los documentos de `DocumentacionSAI`: son de otro proyecto.
