---
name: factory-referencia-calculo
description: Da un resultado esperado independiente a los casos de cálculo (periodos, fechas, valores mensuales, recortes, desfases) de un paquete de la fábrica Oracle Forms a PL/SQL, tomando como referencia lo que la forma original calculó. Elige avisos que registró la forma en DEV (tools/referencia_historica.py muestra), los compara con la consulta del paquete (comparar --par) y prepara el método B, en el que la forma y el paquete procesan la misma solicitud. Úsalo cuando pidan validar cálculos, datos históricos de referencia, comparar con la forma, casos de cálculo en plantilla o resultado esperado de negocio.
always: false
triggers: casos de calculo, resultado esperado, referencia historica, datos historicos, comparar con la forma, metodo B, periodos, recortes, valores mensuales, desfase, referencia_historica
---

# Referencia de cálculo: lo que calculó la forma como esperado

Un caso de cálculo no prueba nada si el esperado sale del paquete, y reimplementar la regla para calcularlo es duplicar el riesgo. La referencia es lo que la forma calculó y guardó: está en la base o la deja una persona que registra con la forma. Plan y resultados de `PKG_RGSTRO_SNSTROS`: `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/PLAN_REFERENCIA_CALCULO.md`.

## Antes de empezar: qué casos son de cálculo de verdad

`tools/clasificar_no_ejecutables.py` marca como "cálculo" todo caso de comportamiento con la consulta. Lee cada regla y sepáralos:
- **Cálculo de verdad:** periodos, fechas de periodo y de cobro, valores mensuales y acumulados, recortes, desfases y conceptos sugeridos. Necesitan una referencia.
- **Un valor guardado que la consulta muestra** (por ejemplo, el mensual = total / periodos de un aviso existente): se arma con un SELECT en `tools/armar_comportamiento_consulta.py` (skill `factory-barrido-casos`).
- **Una lectura de tabla que la consulta devuelve tal cual:** también va con un SELECT. Así salió `TC-RN-NEW-67-1` (amparo básico y su asegurado faltante, 2026-12-18).

Estado al 2026-12-18 (`PKG_RGSTRO_SNSTROS`): quedan **34 casos de cálculo**, todos de registro (liquidación no tiene). Todos esperan el método B. El pedido para Indemnizaciones es `PEDIDOS_DESBLOQUEO/01_INDEMNIZACIONES_registro_con_la_forma.md`, con 10 solicitudes y las moras fijas de M1 y M2 válidas hasta el 2027-02-13. Antes de mandarlo, compara su lista con `motivos_no_ejecutables.json` (categoría `calculo`). De los 34, 33 van al pedido. `TC-RN-NEW-28-1` (póliza SIMON) queda fuera porque es del grupo B2 del DBA. Quita de la lista lo que ya se ejecutó (`TC-RN-NEW-67-1`, 2026-12-18).
- **Lógica de pantalla o rutina externa:** categorías `pantalla` e `integracion_externa`. Se revisan contra el código.

## Método A: avisos históricos

1. `python -X utf8 tools/referencia_historica.py muestra --por-familia 8 [--desde AAAA-MM-DD --hasta AAAA-MM-DD --limite N]`. Solo hace SELECT. Elige avisos de usuarios reales (no `QA_EXITO_CTRL`, `UTPLSQL` ni `ADMSISA`) con mora de menos de 170 días y guarda lo que escribió la forma en `referencia_historica/referencias.json`. El usuario va en `AMPROS_SNSTROS.AMS_USRIO`, porque `SNA_USRIO` lo sobrescribe la cobranza.
2. `python -X utf8 tools/referencia_historica.py comparar --par SINIESTRO=SOLICITUD_PRUEBA[:SUC:CIA]`. Consulta el paquete con la mora y la fecha de aviso de la referencia, con ROLLBACK, y escribe `comparacion.json` y `COMPARACION.md`.

**Límite medido (2026-12-14):** sobre la solicitud original la consulta responde **1102** (RN-012 y RN-025 cuentan cualquier aviso de esa mora, incluso anulado) y las pólizas individuales dan 2001 en DEV. El método A solo funciona con una solicitud de prueba que copie los datos sin el aviso de referencia. Esa copia son INSERT en tablas existentes: borrador SQL para el DBA, con los triggers revisados. Por eso el camino práctico es el método B. Confirmado de nuevo el 2026-12-17: no hay atajo de solo lectura; no cambies la mora ni el estado de un aviso ajeno para esquivar RN-012, ni siquiera dentro de un ensayo con ROLLBACK (dispara `CO532_TR_SINCRONIZA_SINIESTRO` y su integración).

## Método B: la misma solicitud por la forma y por el paquete

1. **Elegir** solicitudes libres (0 avisos y 0 deudas) por familia, con SELECT, y consultarlas con ROLLBACK con 3 moras (10, 45 y 100 días). Las consultas no dejan filas autónomas. Resultado en `referencia_historica/metodo_b/consulta_candidatos.json`.
2. **Predicción:** ensayo de alta con ROLLBACK (`tools/probar_altas_lote.py --lote <json> --mora AAAA-MM-DD --confirmar-ensayo`, un lote por mora). Cada alta exitosa deja 1 fila autónoma en `CO532_AUD_DIST`; la limpia la persona con una sección nueva del borrador (skill `factory-exito-controlado`).
3. **Registro con la forma:** una persona con permiso de grabar en el menú **3.2.5 "REGISTRO DE SINIESTROS"** (en DEV, roles 10 Asistente o 68 Auxiliares de Indemnizaciones, entre otros: `PRMSOS_X_SUBMDLOS` con módulo 3 y submódulo 5) registra la misma solicitud, mora y aviso **sin editar los valores propuestos**. Las formas se abren por RDP a un servidor de desarrollo con un `.bat`; la documentación no los nombra (`DocumentacionSAI/ProcesosSAI/SAI-CAPACITACIONES.md`, 2.1 y 7.2).
4. **Repetir la predicción ese mismo día**: el paquete usa `SYSDATE` (mora máxima de 180 días y recortes por el día 15 del mes).
5. **Comparar** tabla por tabla (`AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`, `LQDCNES*`, `VLRES_LQDCION`, `DDAS_VGNTES_ARRNDMNTOS`, `VLRES_DDAS`) y clasificar cada diferencia: defecto, edición del analista, cambio de datos o fecha del sistema. Los defectos van a `PROPUESTA_Dnn_*.md`.

No confirmes con el paquete las solicitudes que se van a registrar con la forma: la forma las rechazaría por siniestro ya existente.

## Lo que ya se sabe (PKG_RGSTRO_SNSTROS)

- **Redondeo de periodos:** la forma asigna `DIAS/30` a un `NUMBER(4)`, que redondea igual que el `ROUND` del paquete. No es defecto.
- **Retiradas:** los periodos se cuentan desde la **fecha de retiro**, no desde la mora. Con más de 1 periodo la forma carga recuperación (RE01) con 2 periodos y constituido 0 (RN-117-B y RN-NEW-71, demostradas con COMMIT el 2026-12-14). El largo de la mora no cambia el resultado.
- **Recorte:** con 4 periodos de mora el avisado cubre 4 meses y el constituido 2. Falta compararlo con la forma.
- **Vigentes:** el alta rechaza con 1022 (D-8). La forma es la única referencia hasta que negocio decida.
- **RE01 guardado sin fechas** aunque la consulta muestra fechas para moras de 45 y 100 días. Pendiente de comparar con la forma.

## Seguridad

- Solo DEV (`10.1.2.76`). `muestra` solo hace SELECT; `comparar` y la consulta corren con ROLLBACK.
- No guardes números de identificación ni nombres. Los usuarios reales se muestran enmascarados (`****1234`); la consulta con los usuarios completos la corre la persona.
- La fábrica no inserta solicitudes ni borra filas: todo eso va a un borrador SQL para la persona o el DBA.

## Al terminar, informa

Familias con referencia y sin ella, diferencias clasificadas, defectos nuevos con su propuesta, filas autónomas y su sección de limpieza, y qué falta (acceso a la forma, decisiones de negocio).
