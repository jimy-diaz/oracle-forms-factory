# Preparación de la revisión del Gate 1: IDVLCIONCNTRTOS__PKG_DVLCION_CNTRTOS

Generado por `tools/preparar_revision_gate1.py`. No aprueba nada.

## Cifras
- Reglas: 74; aplican: 65; modos: {'directa': 41, 'adaptada': 24, 'descartada': 9}
- Confianza baja: 2 (R-G1-049, R-G1-069)
- Aplican y no están en el catálogo del documento: 43
- Aplican de tipo `ui`: ninguna
- Aplican sin `orden`: ninguna; `orden` repetido: ninguno
- `rn_propuesto` repetido: ninguno
- Diccionario de BD: NO (ejecuta --fase diccionario); OBJETOS_BD.md: NO (ejecuta --fase objetos_bd)

## Cobertura (recall.md)
- RN del documento en el alcance: 16
- Con al menos una regla que aplica al paquete: 16 (100%)
- Solo con reglas descartadas: 0
- Sin ninguna regla: 0
- Reglas del código que aplican y no están en el catálogo: 41

## Hallazgos que la propia fábrica marcó (decidir: replicar o corregir)
- R-G1-001: Filtro de avisos de la solicitud. Hallazgo: la documentación habla de terminados/desistidos pero el WHERE solo excluye '06' y '09'; '04' sí se consulta. Se implementa como el código; decisión pendiente de la persona.
- R-G1-018: MOSTRAR_MENSAJE E TRUE pasa a rechazo con código; el error genérico queda como advertencia.
- R-G1-025: Aviso que no detiene pasa a advertencia. Hallazgo: '09' nunca llega porque R-G1-001 lo excluye; decisión pendiente de la persona.
- R-G1-037: Valor de pantalla inicializado con SYSDATE pasa a parámetro con valor por defecto. Se solapa con R-G1-039 y R-G1-070 (misma inicialización).
- R-G1-055: Contrato ya devuelto (DVA_ESTDO = '02' y estado de pago <> '02'). Hallazgo: el catálogo dice DVA_ESTDO != '02' pero el código evalúa al revés y su mensaje queda atrapado por WHEN OTHERS (R-G1-056); decisión pendiente de la persona.
- R-G1-056: MOSTRAR_MENSAJE E TRUE pasa a rechazo con código.
- R-G1-073: tipo ui: traducción de errores de Forms (ON-ERROR); en la API los errores se devuelven como código y mensaje (R-G1-068).

## Códigos de estado usados por reglas que aplican
- '03': R-G1-025, R-G1-058, R-G1-060, R-G1-064, R-G1-066, R-G1-070
- '04': R-G1-001, R-G1-026, R-G1-057, R-G1-058, R-G1-059, R-G1-063, R-G1-064, R-G1-066, R-G1-070
- '06': R-G1-001
- '09': R-G1-001, R-G1-025, R-G1-058

## Descartes con motivo débil o cita rota
- R-G1-053: motivo corto ('duplicada de R-G1-057')

## Tablas de reglas que no aparecen en OPERACIONES_BD.md
- AMPROS_PRDCTO

## Reglas de baja confianza (revisar una por una)
- R-G1-049 (directa): Commit implícito del bloque CND. TABLE USAGES lista como base SSPNSNES_SNSTROS (SEL INS), copiada del generador; el bloque tiene Insert Allowed = Yes, Update/Delete = No y DML Data Target Type = None,
- R-G1-069 (directa): Datos que se registran en la devolución por PRC_DEVOLUCION/CNTRTOS_DVLVER según los campos del bloque CND: causal, fecha, observaciones, ramo, siniestro, usuario P_CODIGO_USUARIO (CND_USRIO), fecha de
