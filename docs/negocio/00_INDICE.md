# El negocio detrás de SAI: guía para quien llega sin contexto

Estos documentos explican, sin suponer conocimientos previos, a qué se dedica la compañía, qué problema resuelve el sistema SAI y cómo encajan los cuatro procedimientos que generó la fábrica (`PKG_RGSTRO_SNSTROS`). Están escritos para una persona que nunca ha trabajado en seguros.

## Orden de lectura

| # | Documento | Qué responde | Tiempo |
|---|---|---|---|
| 1 | [01_QUE_ES_EL_NEGOCIO.md](01_QUE_ES_EL_NEGOCIO.md) | ¿A qué se dedica la compañía? ¿Quién paga a quién y por qué? | 10 min |
| 2 | [02_CICLO_DE_VIDA.md](02_CICLO_DE_VIDA.md) | ¿Cómo empieza todo y qué fases tiene un seguro de arrendamiento? | 10 min |
| 3 | [03_AMPAROS_Y_CONCEPTOS.md](03_AMPAROS_Y_CONCEPTOS.md) | ¿Qué es un amparo? ¿Qué es un concepto de valor? ¿Qué son valor avisado y valor constituido? | 10 min |
| 4 | [04_EL_SINIESTRO_Y_LOS_4_PROCEDIMIENTOS.md](04_EL_SINIESTRO_Y_LOS_4_PROCEDIMIENTOS.md) | ¿Qué dispara el flujo de siniestro? ¿Qué hace cada uno de los cuatro procedimientos? | 20 min |
| 5 | [05_GLOSARIO.md](05_GLOSARIO.md) | Palabras del negocio y del sistema, en lenguaje llano | consulta |

## De dónde sale la información

- `DocumentacionSAI/ProcesosSAI/CICLO-VIDA-POLIZAS-SAI.md` y `SAI-CAPACITACIONES.md`: documentación funcional del negocio (solo lectura, es de otro proyecto).
- La documentación de la forma Oracle `IRGSTROSNSTROS` (registro de siniestros), consultada con el servidor `sai-docs`.
- El paquete generado `PKG_RGSTRO_SNSTROS`, su catálogo de reglas y las pruebas ejecutadas en desarrollo.

## Cómo leer las marcas de certeza

- **Confirmado:** viene de la documentación de negocio y coincide con lo que hace el paquete o con datos reales de desarrollo.
- **Interpretación:** es la lectura más razonable del código o de un término de seguros, pero ninguna fuente lo dice así. Está marcada con "(por confirmar con negocio)".
- Las cifras de la compañía (cantidad de pólizas, siniestros por mes) son las de la capacitación y pueden estar desactualizadas.
- Los valores en pesos de los ejemplos son ilustrativos, salvo cuando se indica que salen de datos de desarrollo.

## Datos que conviene tener presentes

- Todo gira en torno al **número de solicitud**: un número único que sigue a cada arrendamiento desde el estudio hasta el cobro.
- El **ramo** del seguro de arrendamiento es el **12**. La compañía de seguros es la **40** (Seguros Bolívar) y la que opera el negocio es la **42** (El Libertador).
- El sistema se llama **SAI** (Sistema de Arrendamiento e Indemnizaciones). Está hecho sobre una base de datos Oracle (esquema `ADMSISA`) y formas de Oracle Forms, una tecnología antigua. El proyecto de la fábrica convierte la lógica de esas formas en paquetes PL/SQL que otros sistemas pueden llamar.
