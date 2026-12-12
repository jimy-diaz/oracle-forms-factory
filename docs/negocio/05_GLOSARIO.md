# 5. Glosario en lenguaje llano

## Palabras del negocio

| Término | Qué significa |
|---|---|
| **Amparo** | Una cobertura específica del seguro. El 01 es el básico (canon y administración). Ver [03](03_AMPAROS_Y_CONCEPTOS.md) |
| **Arrendatario** | Persona que participa en un estudio de arrendamiento. Puede ser inquilino (I), codeudor (C), propietario (P) o deudor (D) |
| **Asegurable** | Resultado 01 de un estudio: el solicitante califica para entrar al seguro |
| **Aviso de siniestro** | El registro que se crea cuando se reporta que el inquilino dejó de pagar (`AVSOS_SNSTROS`) |
| **Canon** | Lo que el inquilino paga al propietario cada mes por el arriendo. Es el concepto 01 |
| **Certificado de prima** | Cobro mensual del seguro que se genera en cada cierre |
| **Cesión de contratos** | Novedad que traslada un riesgo de una póliza a otra |
| **Cierre** | Proceso batch que corre dos veces al mes: factura primas, paga indemnizaciones y genera extractos |
| **Codeudor** | Persona que respalda al inquilino. Responde si él no paga |
| **Concepto de valor** | Una partida de dinero dentro de un amparo: canon (01), administración (02), servicios públicos (03), etc. |
| **Cruce de cuentas** | En la póliza colectiva, los siniestros por pagar se compensan con las primas por cobrar. Queda un giro neto |
| **Cuotas al Día** | Producto para copropiedades: cubre las cuotas de administración que los residentes no pagan |
| **Desfase** | Días de diferencia entre el ciclo de pago del contrato y el periodo del seguro (por confirmar con negocio) |
| **Desocupación** | El inquilino entrega el inmueble. Cambia lo que se puede hacer con el siniestro |
| **Deuda vigente** | Lo que el inquilino debe por el arriendo, tabla `DDAS_VGNTES_ARRNDMNTOS`. El aviso de siniestro cuelga de ella |
| **El Libertador** | Empresa del Grupo Bolívar (compañía 42), fundada en 1956, que estudia, opera y cobra |
| **Estudio** | Evaluación de la solvencia de quien quiere arrendar. Puede ser automático o manual |
| **Fecha de aviso** | Cuándo se reportó el siniestro |
| **Fecha de mora** | Desde cuándo el inquilino debe |
| **Giro neto** | Resultado del cruce de cuentas: siniestros por pagar menos primas por cobrar |
| **Honorarios** | Lo que cobra El Libertador por gestionar la cobranza |
| **Indemnización** | Dinero que la aseguradora paga al propietario o a la inmobiliaria cuando el inquilino no pagó |
| **Inmobiliaria** | Empresa que administra muchos inmuebles. Es el tomador de la póliza colectiva |
| **Inquilino** | Persona que arrienda el inmueble |
| **Límite de indemnización** | Máximo de pagos que recibe un siniestro (típicamente 12). Al alcanzarlo se suspende |
| **Liquidación de cobro** | Referencia de pago que se crea para que el inquilino moroso pague (`RCBOS_CJA`) |
| **Liquidación de indemnización** | Registro programado para pagar un siniestro en un periodo (`LQDCNES`) |
| **Mora** | Estado del inquilino que no ha pagado |
| **Novedad** | Cambio formal a un riesgo vigente: ingreso (01), retiro (02), modificación (03), aumento (04), reingreso (05), cesión (06) |
| **Objetación** | Bloqueo temporal de un siniestro mientras se investiga su legitimidad. Se reversa con la subsanación |
| **Periodo** | Un mes de arriendo que se indemniza. En el paquete, un mes comercial de 30 días |
| **Póliza colectiva (C)** | Un contrato de una inmobiliaria con muchos inmuebles |
| **Póliza individual (I)** | Un contrato de un propietario con un inmueble. Se gestiona en Simón |
| **Prima** | Precio mensual del seguro por un riesgo |
| **Ramo** | Categoría del seguro. El 12 es arrendamiento |
| **Recuperación** | Dinero que se cobra de vuelta al inquilino. Conceptos RE01, RE02, RM01 y RM02 |
| **Reserva** | Dinero que la aseguradora aparta para pagar un siniestro. Solo las pólizas tipo C la generan en este flujo |
| **Riesgo vigente** | Un inmueble que hoy está asegurado, con sus amparos, valores y prima |
| **Salvamento** | Dinero recuperado del inquilino moroso. Va a Seguros Bolívar |
| **Siniestro** | Evento en que el inquilino deja de pagar y se activa el seguro |
| **Solicitud** | El número único que identifica un estudio de arrendamiento y acompaña todo el ciclo |
| **Subsanación** | Desbloqueo de un siniestro objetado una vez confirmada su legitimidad |
| **Sucursal** | Oficina regional. Existe para ambas compañías (40 y 42) |
| **Tomador** | Quien contrata la póliza y paga la prima. Colectiva: la inmobiliaria. Individual: el propietario |
| **Valor avisado** | Monto reportado como adeudado en el aviso (por confirmar con negocio) |
| **Valor constituido** | Monto reconocido y apartado para pagar, la reserva constituida (por confirmar con negocio) |

## Palabras del sistema

| Término | Qué significa |
|---|---|
| **SAI** | Sistema de Arrendamiento e Indemnizaciones: el sistema central de El Libertador, sobre una base Oracle (esquema `ADMSISA`) |
| **SIOS** | Portal web donde las inmobiliarias radican solicitudes, reportan siniestros y aplican novedades |
| **Simón** | Sistema para expedir y modificar pólizas individuales |
| **Tronador** | Sistema financiero central del Grupo Bolívar: pagos, tesorería y contabilidad |
| **Huella** | Plataforma de cobranza donde los gestores ven deudas y registran gestiones |
| **Análisis Digital** | Plataforma web (ellibertador.co) donde el inquilino pide el estudio y recibe un resultado automático |
| **OpenL Tablets** | Motor de reglas que decide el resultado del estudio en Análisis Digital |
| **PROCEDATOS** | Equipo que ejecuta manualmente los cierres y procesos batch |
| **Oracle Forms / forma** | Tecnología antigua de pantallas del sistema. Cada pantalla es una "forma" (`IRGSTROSNSTROS` registra siniestros) |
| **Paquete PL/SQL** | Conjunto de procedimientos dentro de la base de datos. `PKG_RGSTRO_SNSTROS` es el paquete que generó la fábrica |
| **Fábrica** | Este proyecto (`oracle-forms-factory`): extrae las reglas de negocio de una forma y genera el paquete PL/SQL equivalente, con aprobación humana |
| **Regla (RN-xx)** | Una regla de negocio numerada, extraída de la forma. El paquete aplica 307 |
| **Gate 1 y Gate 2** | Dos aprobaciones humanas: el catálogo de reglas y el diseño del paquete |
| **Adapter** | Servicio (`comunes-adapter-sai-ms`) que ejecuta procedimientos de Oracle desde una API web. Solo acepta números y textos |
| **DB link** | Enlace entre bases de datos Oracle. SAI lo usa para leer y escribir en Tronador y otros sistemas |
| **ROLLBACK / COMMIT** | Deshacer o confirmar los cambios de una transacción. Las pruebas siempre hacen ROLLBACK |

## Códigos que se repiten

| Código | Dónde | Significado |
|:---:|---|---|
| 12 | Ramo | Arrendamiento |
| 40 | Compañía | Seguros Bolívar |
| 42 | Compañía | El Libertador |
| 01 / 02 / 03 | Resultado del estudio | Asegurable / aplazado / negado |
| C / I / P | Tipo de póliza | Colectiva / individual / copropiedades |
| W / S | Sistema de origen de la solicitud | Análisis Digital / SAI manual |
| 999 | Código de analista | Análisis Digital (automático) |
| 0 | Código de resultado del paquete | Operación correcta |
| 1xxx | Código de resultado | Rechazo de validación o conflicto |
| 2xxx | Código de resultado | Falla de un sistema externo (por ejemplo Simón) |
| 5xxx | Código de resultado | Advertencia que no bloquea |
| 9999 | Código de resultado | Error interno no clasificado |
