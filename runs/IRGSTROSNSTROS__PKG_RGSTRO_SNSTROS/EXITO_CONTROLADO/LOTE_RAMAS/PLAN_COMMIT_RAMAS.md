# Plan: altas con COMMIT de las ramas corregidas (DEV, 2026-12-03)

Estado: **preparado, sin ejecutar ninguna escritura.** Las altas las ejecuta la persona por el adapter (Postman), como en el lote de 5. La fábrica solo lee.
Objetivo: dejar en base la evidencia de las ramas que el ensayo con ROLLBACK llevó al final tras DA-30 y DA-33 a DA-35.

## 1. Comprobaciones previas (hechas, solo lectura, 15:37)

- Limpieza de las 4 filas autónomas de los reensayos (COD_AUD 223539240 a 223539243): **0 filas**. El siniestro 2026101496 no tiene filas en `CO532_AUD_DIST`.
  Las 23 filas del siniestro real 2026101495 (otro usuario) siguen intactas.
- Consecutivo del ramo 12: 2026101495. Las altas recibirán 2026101496, 2026101497 y 2026101498 si nadie más registra en el ramo.
- Las 3 solicitudes no tienen aviso ni deuda para la mora 2026-11-23.
- Línea base a las **15:37:32** (`../base_969696963.json`, `../base_11209572.json`, `../base_11178721.json`), con las tablas remotas.
- Paquetes `PKG_RGSTRO_SNSTROS`, `PKG_RGSTRO_SNSTROS_API` y `PKG_LQDCN_SNSTROS`: `VALID` (cuerpo de registro compilado a las 15:19:07, DA-35).

## 2. Las 3 altas

Colección: `PKG_RGSTRO_SNSTROS_API.lote_ramas_commit.postman_collection.json` (en esta carpeta), generada con
`python -X utf8 tools/generar_postman_api.py --lote-commit-json runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/EXITO_CONTROLADO/LOTE_RAMAS/lote_ramas_commit_2026-12-03.json --salida runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/EXITO_CONTROLADO/LOTE_RAMAS`.
Validada sin llamar a la base (`tools/validar_coleccion_lote.js`). Aviso 2026-12-03, mora 2026-11-23, usuario `QA_EXITO_CTRL`, `p_confirmar S`.

| Request | Solicitud | Suc. | Rama | `p_conceptos` | Resultado del ensayo |
|---|---|---|---|---|---|
| L1 | 969696963 | 2501 | Nunca asegurada (estudiada, sin vigente ni recibos), con dirección | `01\|1\|1000000\|1000000\|\|` | 0, sin liquidación |
| L2 | 11209572 | 513 | Retirada sin estudio, concepto digitado | `RE01\|2\|1000000\|0\|\|` | 0 |
| L3 | 11178721 | 2501 | Retirada con estudio, carga automática | (carga automática) | 0 |

Respuesta esperada en las 3: código 0, "Siniestro registrado". Advertencias del ensayo: L1 5012, 5001, 5014 y 5020; L2 5019, 5001 y 5020; L3 5001 y 5020.

## 3. Lo que escribe cada alta (medido en el ensayo con ROLLBACK)

| Tabla | L1 | L2 | L3 |
|---|---:|---:|---:|
| `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `SNSTROS_NUEVOS` | 1 c/u | 1 c/u | 1 c/u |
| `VLRES_SNSTROS`, `VLRES_DDAS` | 1 c/u | 1 c/u | 2 c/u |
| `DDAS_ARRNDTRIOS` y `DEUDORES` (remota) | 1 | 2 | 2 |
| `DIRECCIONES` (dirección de riesgo) | **1** | 0 | 0 |
| `SLCTDES_ENVIAR_AREAS` (pedido de archivo al área 14) | **1** | 0 | 0 |
| `LMTES_IND_RSGOS` (trigger de límites) | **1** | 0 | 0 |
| `NMRCION_SNSTROS` | +1 | +1 | +1 |
| Colas `MIG_*` del CRM | sí | sí | sí |
| Remotas `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` | 1 c/u | 1 c/u | 1 c/u |
| `CO532_AUD_DIST` | 1 en la transacción + la distribución | igual | igual |
| Liquidación, reserva, contabilidad | 0 | 0 | 0 |

**Distinto del lote anterior:** L1 escribe la dirección de prueba (`DIRECCION DE PRUEBA QA EXITO CONTROLADO`) en `DIRECCIONES` y un pedido al área 14 en `SLCTDES_ENVIAR_AREAS`.
Ambos quedan como datos de prueba en DEV. El aval del paso 0 (DBA, CRM y `CO532`) que diste para el lote de 5 cubre las mismas tablas remotas y colas; el pedido al área 14 es nuevo.

## 4. Después de las altas

Pasa los 3 números de siniestro. La fábrica verifica, solo lectura, **dentro de la primera hora** (Flashback caduca, `ORA-01555`):

```
python -X utf8 tools/trazar_exito_controlado.py verificar --solicitud <SOL> --sucursal <SUC> --mora 2026-11-23 --siniestro <SINIESTRO> --desde "2026-12-03 15:37:32" --etiqueta ramas_alta_<SOL>
```

y con `verificar_commit_ramas.sql` (conteos por siniestro). Los siniestros quedan en DEV en estado 01; para devolverlos se anulan (E4), no se borran.
