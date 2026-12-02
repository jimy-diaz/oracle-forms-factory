# Preparación del rediseño de `PKG_LQDCN_SNSTROS` (liquidación)

**Estado: preparado, no ejecutado.** `design.json` y los dos gates firmados por `jidiaz` (2026-11-18) siguen intactos. Fecha: 2026-11-20.
Respaldo: `respaldos/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS_antes_rediseno_2026-11-20/`.

## Qué falta para ejecutarlo

1. Revisar `PROPUESTA_DECISIONES_REDISENO.md` y copiar a `decisiones_aprobador.md` lo que apruebes.
2. Decidir si congelas la API pública (DA-L4). Es lo que permite rediseñar registro una sola vez.
3. Confirmar con el DBA los valores `'M'` y `'U'` de `TRFA_AMPROS_PRDCTO.TAP_TPO_TSA` y la llave completa (sucursal, compañía y tipo de póliza).

## 1. Por qué rediseñar

El diseño vigente se aprobó con un diccionario más pequeño y sin triggers. Hoy el diccionario tiene 134 tablas, 4 remotas y 170 triggers.

| # | Hallazgo | Evidencia | Se corrige con |
|---|---|---|---|
| 1 | `PRC_CARGAR_AVISO` describe `SNA_PRDO` y `SNA_FCHA_PGO` como columnas de `AVSOS_SNSTROS`; no existen | `verify` (2 hallazgos) y verificación previa al Gate 2 | DA-L1 |
| 2 | `COMMIT` en `PRC_FINALIZAR_TRANSACCION`, sección 1 | `verify` (1 hallazgo). Es intencional: solo con `P_CONFIRMAR` TRUE; registro invoca con FALSE | DA-L2 (aceptar, sin cambiar diseño) |
| 3 | 5 comentarios `-- PENDIENTE` en el `.pkb` por columnas que el brief no traía | `.pkb` líneas 421, 537, 600, 953, 2199 | DA-L3 |

## 2. Lo que los datos ya resuelven

| Tema | Resultado |
|---|---|
| D-02 (`SNA_NMRO_ITEM` como solicitud) | Consulta agregada: en los 1.709.356 avisos de `AVSOS_SNSTROS`, `SNA_NMRO_ITEM` coincide con un `DVA_NMRO_SLCTUD` de `DDAS_VGNTES_ARRNDMNTOS` (100 %). `AVSOS_SNSTROS` no tiene columna de solicitud, así que la forma tiene razón. Se puede cerrar |
| D-08 (`FU_BORRA_*`) | `FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO, CDGO_AMPRO, NMRO_SNSTRO, NMRO_SLCTUD, CNCPTO_VLOR) RETURN BOOLEAN` existe en la base. `FU_BORRA_AMNTOS` y `FU_BORRA_LIQ` no existen: son unidades de la forma (DA-01 ya las hace de este paquete) |
| D-14 (firmas) | `INSERTA_CONCEPTO_LIQUIDACION`, `FECHA_RETIRO_SEG`, `FU_RESTA_MES30`, `F_ESBISIESTO`, `INSERTAR_AUDITORIA`, `PKG_OPERACION.PRC_NOVEDADES`, `PKG_SINIESTROS.FUN_CONSULTA_PERIODO` y `FUN_FCHA_PAGO` están en el diccionario. Falta confirmar que no hacen COMMIT (no se ve desde el diccionario) |
| D-15 (columnas de `AMNTOS_SNSTROS`) | Están en el diccionario: `AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION` |
| Fecha de desocupación | `DDAS_VGNTES_ARRNDMNTOS.DVA_FCHA_DSCPCION` existe (PENDIENTE de la línea 421) |
| Tipo de amparo | `AMPROS_PRDCTO.APR_TPO_AMPRO` existe; `AMPROS_SNSTROS` no tiene `TPO_AMPRO` (PENDIENTE de la línea 953) |
| `SNA_PRDO` y `SNA_FCHA_PGO` | No son columnas. El periodo y la fecha de pago salen de `PKG_SINIESTROS.FUN_FCHA_PAGO(poliza, clase, ramo, periodo OUT)`. `AVSOS_SNSTROS` tiene `SNA_FCHA_ULTMO_PGO` (uso por confirmar) |
| D-04 (triggers) | Sin triggers que escriban tablas remotas desde este paquete (OBJ-08: 0). `OBJ-06`: 6 triggers usan `USER`; `OBJ-01`: 0 |

## 3. Sigue sin resolverse

- Tarifa por amparo: `TAP_TPO_TSA` es una columna de `TRFA_AMPROS_PRDCTO` (corrección: antes la busqué como tabla y concluí que no existía). Faltan por confirmar los valores `'M'` y `'U'` y la llave completa.
- Descripción del concepto: `VLRES_PRDCTO.VPR_DSCRPCION` (`DSCRPCION_CNCPTO` es solo un campo de contexto de la forma).
- D-03 (compañía, sucursal, módulo), D-05 a D-07, D-09 a D-13, D-16 a D-20: son de negocio; no los cierran los datos.

## 4. Relación con registro

Registro invoca 5 de las 6 operaciones públicas con `T_ENTRADA`. Agregar campos opcionales a `T_ENTRADA` no rompe a registro; quitar o renombrar sí. DA-L4 propone congelar las 6 operaciones y los campos actuales.

## 5. Pasos y comandos

```powershell
$p = "--forma IRGSTROSNSTROS --alcance F13,F14 --paquete PKG_LQDCN_SNSTROS".Split(" ")
```

| Paso | Comando | Quién | Qué pasa |
|---|---|---|---|
| 0 | Respaldo | Hecho | Ver ruta arriba |
| 1 | Copiar decisiones aprobadas a `decisiones_aprobador.md` | Persona | El diseño las lee con prioridad |
| 2 | `python orchestrator.py @p --fase design --forzar` | Agente | **Invalida el Gate 2.** Cuesta créditos y varios minutos |
| 3 | Revisar `design.md` | Persona | Debe mostrar "sin columnas inexistentes" en la verificación previa |
| 4 | `python orchestrator.py @p --fase aprobar-diseno --aprobador "tu.usuario"` | Persona | Firma el Gate 2. Si `verify` previo marca el COMMIT de la sección 1, usar `--aceptar-hallazgos "motivo"` (DA-L2) |
| 5 | `python orchestrator.py @p --fase generate --forzar` | Agente | Seguro: el `.pkb` actual no tiene ediciones manuales (el guard lo confirma) |
| 6 | `python orchestrator.py @p --fase verify` | Código | Debe dar 0 hallazgos (o 1 aceptado con DA-L2) |
| 7 | `python tests/baseline.py check` y luego `snapshot` | Código | `check` avisa del cambio de diseño sin fallar; `snapshot` congela el nuevo |
