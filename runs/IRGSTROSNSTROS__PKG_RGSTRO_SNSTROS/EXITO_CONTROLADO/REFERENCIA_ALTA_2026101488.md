# Referencia: primer ciclo real de `PKG_RGSTRO_SNSTROS` por el adapter (siniestro 2026101488: alta, borrado de concepto y anulación)

Documento de referencia del primer siniestro registrado de punta a punta con el paquete generado por la fábrica,
consumido por `comunes-adapter-sai-ms` a través del paquete delgado `PKG_RGSTRO_SNSTROS_API`. Sirve para comparar
cualquier alta futura (otra solicitud, otro ambiente o el paquete corregido) contra un resultado conocido.

Ambiente: DEV (`10.1.2.76`, base `PSAI`, esquema `ADMSISA`). Fecha: 2026-12-02. Ejecutó: `jidiaz`, desde Postman.
Datos personales: enmascarados (`***`) en todo el documento.

## 1. Resumen

| Dato | Valor |
|---|---|
| Solicitud | 11648823 |
| Póliza | 11551 / clase 00 / ramo 12, colectiva (tipo C), sucursal 6811, compañía 40 |
| Situación de la solicitud | **Retirada**: sin `RSGOS_VGNTES`; con riesgo de recibos a la mora y novedad de retiro 02 del amparo 01; **sin estudio** (`SLCTDES_ESTDIOS`) |
| Fecha de aviso | 2026-12-02 (hoy) |
| Fecha de mora | 2026-11-22 (hoy − 10) |
| Fecha de pago | 2026-12-22 (periodo 122026) |
| Siniestro asignado | **2026101488**, ramo 12, amparo 01, causa 01 |
| Conceptos (carga automática) | RE01 = 1.892.000 y RE02 = 494.000 (recuperaciones; constituido 0) |
| Valor avisado total | 2.386.000 |
| Resultado | Código 0, OK, "Siniestro registrado" |
| Transacción del adapter | `ee5b9fb3-8552-4447-b47b-15c0f605bfe6`, 16:13:57.997 a 16:13:59.099 (1,1 s) |
| Escritura | 10 tablas locales del siniestro, 4 colas del CRM, 4 tablas remotas (`PSAI_PSAIJ`), bitácora y distribución de cobranza |
| No escribió | Reserva (`MVNTOS_RSRVA`, `DTLLE_MVNTOS_RSRVA`), contabilidad (`INTRFAZ_CNTBLE`), liquidaciones (`LQDCNES*`, `VLRES_LQDCION`), direcciones |

## 2. Entrada (request E1 de la colección de éxito controlado)

`POST {{baseUrl}}{{adapterPathV3}}`, environment `PKG_RGSTRO_SNSTROS_API - DEV`, con `habilitarEscritura = SI`.

```json
{
  "owner": "ADMSISA",
  "package": "PKG_RGSTRO_SNSTROS_API",
  "procedure": "PRC_REGISTRAR_SINIESTRO_API",
  "parameters": {
    "p_usuario": "QA_EXITO_CTRL",
    "p_nmro_slctud": 11648823,
    "p_cdgo_sucursal": 6811,
    "p_cdgo_compania": 40,
    "p_rol_usuario": null,
    "p_fcha_aviso": "2026-12-02",
    "p_fcha_mra": "2026-11-22",
    "p_nmro_snstro": null,
    "p_ram_cdgo": null,
    "p_cdgo_ampro": null,
    "p_cdgo_causa": null,
    "p_vlor_slvmnto_rcbro": null,
    "p_direccion_inmueble": "DIRECCION DE PRUEBA QA EXITO CONTROLADO",
    "p_dias_dsfse": null,
    "p_vlor_dsfse": null,
    "p_conceptos": null,
    "p_confirmar": "S"
  },
  "useCache": false
}
```

Notas de la entrada:

- `p_nmro_snstro` nulo indica modo **A** (alta). `p_cdgo_ampro` nulo toma el amparo básico 01. `p_conceptos` nulo con amparo básico activa la **carga automática** (RN-NEW-88).
- Los números van sin comillas: el adapter valida el tipo (`ADAP0010` si `p_cdgo_sucursal` llega como texto).
- La dirección se envía siempre. En esta solicitud no se usa: no está estudiada, así que no exige dirección (RN-236).
- `p_confirmar = 'S'`: el paquete confirma la transacción al final. Con `'N'` o nulo hace ROLLBACK.

## 3. Respuesta

```json
{
  "p_categoria": "OK",
  "p_estado": "OK",
  "p_codigo": 0,
  "p_advertencias": "5019|La solicitud digitada no existe.|;5001|La solicitud se encuentra retirada.|;5020|INFORMACION ACTUALIZADA|",
  "p_listas_truncadas": "N",
  "p_ram_cdgo_out": "12",
  "p_nmro_snstro_out": 2026101488,
  "p_regla": null,
  "p_mensaje": "Siniestro registrado",
  "p_fcha_mra_out": "2026-11-22",
  "fecha_inicio": "2026-12-02 16:13:57.997278",
  "fecha_fin": "2026-12-02 16:13:59.099701",
  "id_transaccion": "ee5b9fb3-8552-4447-b47b-15c0f605bfe6"
}
```

| Advertencia | Constante | Regla | Significado | Origen en la forma |
|---|---|---|---|---|
| 5019 | `C_NTF_SOLICITUD_SIN_ESTUDIO` | RN-NEW-25 | La solicitud no existe en estudios (`SLCTDES_ESTDIOS`); no bloquea porque la póliza ya se resolvió | `WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO)` |
| 5001 | `C_NTF_SOLICITUD_RETIRADA` | RN-115 | Sin riesgo vigente: se trata como retirada y se busca en recibos | `PR_BUSCAR_RSGOS_VGNTES` |
| 5020 | `C_NTF_RESPONSABLE_COBRO_ACTUALIZADO` | RN-155-A | Se actualizó el responsable de cobro en la carpeta de ubicación (remota) | `PRC_COPIAR_RESPONSABLE_COBRO` |

## 4. Camino por el paquete (`PRC_ORQ_REGISTRAR`, modo A)

Primero toda la validación, sin escribir; después la persistencia. Un rechazo en cualquier paso termina sin escribir (y con `p_confirmar S` hace ROLLBACK).

| # | Paso | Qué hizo en este caso |
|---|---|---|
| 1 | `PRC_VALIDAR_ENTRADA_REGISTRO` | Obligatorios, formatos y tipos de la entrada |
| 2 | `PRC_ORQ_VALIDAR_CABECERA_ALTA` | Arrendatario principal, póliza 11551 (`IBUSCA_POLIZA`), datos de póliza (`PLZAS`, sucursal 6811/compañía 40), validaciones de solicitud y póliza. `PRC_VERIFICAR_ESTUDIO_CABECERA` (DA-30): póliza resuelta y con recibos a la mora, así que solo advierte 5019 y no marca "fuera del seguro" |
| 3 | `PRC_ORQ_VALIDAR_FECHAS_ALTA` | Aviso 2026-12-02, mora 2026-11-22, fecha de pago 2026-12-22 (`PKG_SINIESTROS.FUN_FCHA_PAGO`), periodo 122026, sin avisos previos para la mora |
| 4 | `PRC_ORQ_CARGAR_CONCEPTOS_ALTA` | Carga automática: `PRC_CARGAR_RIESGO_VIGENTE` sin vigente (advierte 5001), con riesgo de recibos → `PRC_RESOLVER_CARGA_RETIRO` (DA-31): fecha de retiro de `RSGOS_RCBOS_NVDAD`, periodos de recuperación → `RETIRADA = 'R'`, conceptos RE01 y RE02 con 2 periodos |
| 5 | `PRC_ORQ_VALIDAR_CONCEPTOS` | RN-121/RN-NEW-90: RE01 y RE02 existen en `VLRES_PRDCTO` y están permitidos para ramo 12 y amparo 01 (`VLRES_AMPRO_PRDCTO`); al ser solicitud retirada se admiten conceptos con estado de cuenta R |
| 6 | `PRC_ORQ_PERSISTIR_CABECERA_ALTA` | Consecutivo `F_NMRCION_SNSTROS('12')` → 2026101488. Inserta deuda vigente, aviso y amparo |
| 7 | `PRC_ORQ_PERSISTIR_CONCEPTOS` | Inserta RE01 y RE02 en `VLRES_SNSTROS`. Liquidación (`PRC_INVOCAR_LIQUIDACION_ALTA`) solo aplica a 01 y 02, así que no se llama |
| 8 | `PRC_ORQ_PERSISTIR_DESFASE` | Días y valor de desfase en 0 |
| 9 | `PRC_ORQ_PERSISTIR_ARRENDATARIOS` | Fuente R (recibos, certificado más reciente): 4 arrendatarios (2 C, 2 I) a `DDAS_ARRNDTRIOS`. Sin estudio no se agregan aprobados (D-7) ni se inserta dirección de riesgo |
| 10 | `PRC_ORQ_CERRAR_DEUDA` | `PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA` responde OK (DA-25 y DA-30); valores de la deuda en `VLRES_DDAS` |
| 11 | `PRC_ORQ_INTEGRACIONES_FINALES` | Cola de siniestros nuevos (`SNSTROS_NUEVOS`, tipo R); deuda jurídica remota (triggers); responsable de cobro en `CARPETA_UBICACION` (5020). Póliza tipo C con RE01/RE02: sin reserva ni asiento contable |
| 12 | `PRC_REGISTRAR_SINIESTRO` (operación pública, llamada por `PRC_REGISTRAR_SINIESTRO_API`) | Resultado OK y `p_confirmar S`: COMMIT, que confirma también las tablas remotas (commit distribuido) |

## 5. Filas escritas, tabla por tabla

Medido con `trazar_exito_controlado.py verificar` (Flashback desde `T0 = 2026-12-02 15:47:23` en las locales; las remotas contra `base_11648823.json`). Informe completo: `verificar_alta.md/.json`.

### 5.1 Siniestro (locales, escritas por el paquete)

**DDAS_VGNTES_ARRNDMNTOS** (1 fila, insert): `DVA_NMRO_SLCTUD=11648823`, `DVA_FCHA_MRA=2026-11-22`, `DVA_DIAS_DSFSE=0`, `DVA_VLOR_DSFSE=0`, `DVA_RPRTDO_CBRNZA=N`, `DVA_ESTDO=01`, `DVA_USRIO=QA_EXITO_CTRL`, `DVA_FCHA_MDFCCION=16:13:58`.

**AVSOS_SNSTROS** (1 fila, insert y luego update de la distribución): `SNA_NMRO_SNSTRO=2026101488`, `SNA_NMRO_ITEM=11648823`, `SNA_NMRO_PLZA=11551`, `SNA_CLSE_PLZA=00`, `SNA_RAM_CDGO=12`, `SNA_CAUSA_SNSTRO=01`, `SNA_FCHA_AVSO=2026-12-02`, `SNA_FCHA_SNSTRO=2026-11-22`, `SNA_VLOR_AVSDO=2.386.000`, `SNA_VLOR_CNSTTDO=0`, `SNA_VLOR_PGDO=0`, `SNA_VLOR_GSTOS=0`, `SNA_VLOR_SLVMNTO_RCBRO=0`, `SNA_ESTDO_SNSTRO=01`, `SNA_ESTDO_PGO=00`, `SNA_FCHA_ESTDO=2026-12-02`, `SNA_NMRO_CRTFCDO=2237967`, `SNA_TPO_CBRNZA=C`, `SNA_MARCA_OPERA_SNSTRO=N`, `SNA_RPRTADO_CNTRLES_RSGOS=N`, `CLASIFICACION_CASO=1`, `FECHA_CLASIFICACION=16:13:58`. Después del alta, a las 16:16:11, la distribución de cobranza actualizó `SNA_USRIO=ADMSISA`, `SNA_FCHA_MDFCCION` y el cobrador (`SNA_TPOID_CBRDOR`/`SNA_NMROID_CBRDOR`, enmascarados).

**AMPROS_SNSTROS** (1 fila): `AMS_NMRO_SNSTRO=2026101488`, `AMS_CDGO_AMPRO=01`, `AMS_RAM_CDGO=12`, `AMS_NMRO_ITEM=11648823`, `AMS_FCHA_MRA=2026-11-22`, `AMS_NMRO_CRTFCDO=2237967`, `AMS_CDGO_CAUSA=01`, `AMS_VLOR_AVSDO=2.386.000`, `AMS_VLOR_CNSTTDO=0`, `AMS_VLOR_PGDO=0`, `AMS_ESTDO=02`, `AMS_USRIO=QA_EXITO_CTRL`.

**VLRES_SNSTROS** (2 filas):

| Concepto | Amparo | Liquidación | Avisado | Constituido | Periodos | Estado | Fecha reporte |
|---|---|---|---:|---:|---:|---|---|
| RE01 (recuperación canon) | 01 | 02 | 1.892.000 | 0 | 2 | 02 | 2026-12-02 |
| RE02 (recuperación cuota de administración) | 01 | 02 | 494.000 | 0 | 2 | 02 | 2026-12-02 |

**VLRES_DDAS** (2 filas, origen `G`, 1 pago): RE01 constituido de deuda 1.892.000 y RE02 494.000; pagado compañía 0, pagado afianzado 0; siniestro 2026101488, amparo 01.

**DDAS_ARRNDTRIOS** (4 filas): póliza 11551/00/12, mora 2026-11-22; tipos de arrendatario `C`, `C`, `I`, `I`; identificaciones enmascaradas. Fuente: riesgo de recibos del certificado más reciente.

**SNSTROS_NUEVOS** (1 fila): `SNV_NMRO_SNSTRO=2026101488`, `SNV_NMRO_ITEM=11648823`, `SNA_NMRO_PLZA=11551`, `SNV_RAM_CDGO=12`, `SNV_CDGO_AMPRO=01`, `SNV_FCHA_MRA=2026-11-22`, `SNV_FCHA_PGO=2026-12-22`, `SNV_TIPO_SNSTRO=R`, `SNV_USRIO_CREACION=QA_EXITO_CTRL`.

**NMRCION_SNSTROS** (update): ramo 12, `NMS_ULTMO_SNSTRO_ASGNDO` de 2026101487 a **2026101488**. La función no cambia `NMS_USRIO` ni `NMS_FCHA_MDFCCION`.

### 5.2 Cola de migración al CRM (triggers sobre las tablas del siniestro)

| Tabla | Filas | Secuencias | Llave |
|---|---:|---|---|
| MIG_AVSOS_SNSTROS | 1 | 445581197 | siniestro 2026101488, ramo 12 |
| MIG_AMPROS_SNSTROS | 1 | 445581198 | siniestro, amparo 01 |
| MIG_VLRES_SNSTROS | 2 | 445581199, 445581200 | RE01, RE02, liquidación 02 |
| MIG_VLRES_DDAS | 2 | 445581202, 445581203 | solicitud 11648823, RE01, RE02 |

`MIG_MOVIMIENTOS_CRM` entre 16:13:55 y 16:14:05: `AVSOS_SNSTROS` U ×1 y `PLZAS` U ×4, todas con estado `E`. Puede incluir movimientos de otros usuarios del ambiente: no se filtra por siniestro.

### 5.3 Tablas remotas (`PSAI_PSAIJ.WORLD`, escritas por triggers e integraciones)

**DEUDAS_CLIENTES** (1 fila): `SECUENCIA_DEUDA=1717310`, `NUMERO_OBLIGACION=11648823`, `NUMERO_SINIESTRO=2026101488`, `APR_CDGO_AMPRO=01`, `RAM_CDGO=12`, `CODIGO_CLASE=1`, `CODIGO_UBICACION_DEUDA=2`, `SECUENCIA_ENTIDAD=3`, `FECHA_INICIO_SINIESTRO=2026-11-22`, `FECHA_INICIO_DEUDA=2026-11-22`, `CODIGO_SUCURSAL=6811`, `CODIGO_CIA=40`, `NUMERO_POLIZA=11551`; valores de cuota, administración, deuda y abonos en 0; `USUARIO_CREACION=QA_EXITO_CTRL`; deudor enmascarado.

**DEUDORES** (4 filas): `SECUENCIA_DEUDA=1717310`, `CODIGO_CLASE=1`, `TIPO_DEUDOR` 14, 14, 15 y 15 (los cuatro arrendatarios), `USUARIO_CREACION=C_COMUNES`.

**OBLIGACIONES_ALISTAMIENTO** (1 fila): `NUMERO_ALISTAMIENTO=1352347`, `SECUENCIA_DEUDA=1717310`.

**CARPETA_UBICACION** (1 fila): `NUMERO_CARPETA=1412779`, `NUMERO_ALISTAMIENTO=1352347`, `NUMERO_UBICACION=1`, `NUMERO_OBLIGACION=11648823`, `ESTADO=D`, `MARCA_TIPO_CARPETA=P`, `EN_ARCHIVO=N`; responsable enmascarado; modificada a las 16:16:11 por `ADMSISA` (distribución).

### 5.4 Cobranza (después del alta)

- `CO532_AUD_DIST`, 25 filas. 1 fila a las 16:13:58, dentro de la transacción del alta, escrita en transacción autónoma por `CO532_PK_INTEGRACION_SAI` ("No se encuentra informacion de alistamiento ni de ubicacion", paso 99). 24 filas de 16:16:10 a 16:16:12, de la distribución: histórico 23637801, solicitud 11648823 como principal, regla de distribución 23 (las 10, 32 y 30 no aplican), sin exclusiones, siniestro **asignado al gestor 20074**, "FIN DE ASIGNACION".
- `CO532_SINIESTRO`: 1 fila (siniestro sincronizado con cobranza).

## 6. Lo que no se escribió y por qué

| Tabla | Por qué |
|---|---|
| `MVNTOS_RSRVA`, `DTLLE_MVNTOS_RSRVA`, `INTRFAZ_CNTBLE` | Los conceptos de recuperación (RE01, RE02) no constituyen reserva: constituido 0 |
| `LQDCNES`, `LQDCNES_DTLLE`, `VLRES_LQDCION` | Solo se liquidan 01 y 02 (`PRC_INVOCAR_LIQUIDACION_ALTA`) |
| `DIRECCIONES` | `PRC_INSERTAR_DIRECCION_RIESGO` solo escribe si `REQUIERE_DIRECCION = 'S'` (solicitud estudiada sin vigente ni recibos). Aquí es N, así que la dirección enviada se ignora |
| `SLCTDES_ENVIAR_AREAS` | No se generó la petición de archivo al área 14 para esta solicitud (0 filas medidas) |
| `AMNTOS_SNSTROS` | No hay aumento de valor asegurado |
| `ESTDOS_*`, `HSTRCO_VLRES_SNSTROS`, `LMTES_IND_RSGOS`, `DDAS_PLZAS` | Sus triggers no se dispararon con estos valores (0 filas medidas) |

## 7. Lo que hizo falta para llegar aquí

Defectos encontrados por los ensayos con ROLLBACK, que las 49 pruebas de rechazo no veían:

| Defecto | Síntoma | Corrección |
|---|---|---|
| D-10 | 1305 RN-NEW-102, `ORA-06502`: `T_ENTRADA.P_CNCPTO_VLOR VARCHAR2(2)` no admite `RE01` | DA-25 (`PKG_LQDCN_SNSTROS`) |
| D-9 | Liquidación recibía una entrada vacía; luego `P_RETIRO = 'R'` (1001) | DA-30 |
| D-7 | Solicitudes estudiadas duplicaban arrendatarios (`DAR_PK`, 1111) y exigían dirección | DA-30 |
| D-11 | Nunca aseguradas: 1035 en la carga automática | DA-31 |
| Colección Postman | `fechaTexto` no visible desde la request; sucursal como texto (`ADAP0010`) | Generador corregido |

Candidatos descartados y por qué: `CANDIDATOS_EXITO_CONTROLADO.md`.

## 8. Cómo repetir un alta igual (para comparar)

1. Elegir una solicitud **retirada, sin estudio**, ramo 12, compañía 40, póliza colectiva, sin deuda para la mora, con novedad de retiro 02 del amparo 01. La consulta (solo lectura) debe dar código 0, conceptos RE01/RE02, dirección N y las advertencias 5019, 5001, 5011 y 5018.
2. `trazar_exito_controlado.py base --solicitud N --sucursal S` (línea base, incluye las remotas).
3. `trazar_exito_controlado.py ensayo --solicitud N --sucursal S --confirmar-ensayo`: código 0, segunda sesión limpia, ROLLBACK completo. Cuenta la fila autónoma de `CO532_AUD_DIST` para la limpieza.
4. Alta por Postman (E1) con `habilitarEscritura = SI`.
5. `trazar_exito_controlado.py verificar --solicitud N --sucursal S --siniestro <número de la respuesta> --desde "<T0>" --etiqueta alta`.
6. Comparar con la sección 5. Diferencias esperadas: número de siniestro, secuencias, montos (dependen del riesgo de recibos) y número de arrendatarios.

Consultas manuales: `trazabilidad.sql` (binds `:sol`, `:mora`, `:sin`, `:ram`, `:t0`).

## 9. Borrar concepto RE02 (E3) y anular (E4)

Ejecutados por `jidiaz` desde Postman con `p_confirmar S`, después de DA-32. El paquete tocó el aviso a las **16:40:44 (E3)** y a las **16:41:15 (E4)**. Verificación: `verificar_borrar_y_anular.md/.json`, con Flashback desde `T0 = 16:39:01` en las locales; las remotas contra `base_11648823.json` tomada a esa hora.

Entradas:

```json
E3: {"procedure": "PRC_BORRAR_CONCEPTO_API", "parameters": {"p_usuario": "QA_EXITO_CTRL", "p_nmro_slctud": 11648823,
     "p_fcha_mra": "2026-11-22", "p_nmro_snstro": 2026101488, "p_ram_cdgo": "12", "p_cdgo_ampro": "01",
     "p_cncpto_vlor": "RE02", "p_confirmar": "S"}}
E4: {"procedure": "PRC_ANULAR_SINIESTRO_API", "parameters": {"p_usuario": "QA_EXITO_CTRL", "p_nmro_slctud": 11648823,
     "p_fcha_mra": "2026-11-22", "p_nmro_snstro": 2026101488, "p_ram_cdgo": "12", "p_confirmar": "S"}}
```

Respuestas esperadas y obtenidas: E3 código 0, "Concepto borrado"; E4 código 0, "El siniestro ha sido anulado".

### 9.1 Cambios de E3 (borrar RE02)

| Tabla | Cambio |
|---|---|
| `VLRES_SNSTROS` | Se borra la fila RE02 (494.000). Queda RE01 = 1.892.000 |
| `VLRES_DDAS` | Se borra la fila RE02 de la deuda. Queda RE01 |
| `AVSOS_SNSTROS` | `SNA_VLOR_AVSDO` de 2.386.000 a **1.892.000** |
| `AMPROS_SNSTROS` | `AMS_VLOR_AVSDO` de 2.386.000 a **1.892.000** |
| `HSTRCO_VLRES_SNSTROS` | +1: imagen de la fila borrada (RE02, `HVS_OPRCION=D`, 16:40:44, usuario de base `C_COMUNES`) |
| `VLRES_DDAS_IMG` | +1: imagen del valor de deuda borrado (RE02, `VLD_OPRCION=D`, 16:40:44) |
| `MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS` | Se retiran de la cola las filas de RE02 (secuencias 445581200 y 445581203) |
| `CO532_AUD_DIST` | +1 "ok" de `CO532_TR_SINCRONIZA_SINIESTRO` (16:40:44) |
| `CO532_AUD_INTEGR_SINIESTRO_SAI` | +1 `ORA-04092: cannot COMMIT in a trigger` (ver 9.3) |
| Liquidación | `PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO` respondió OK. No había liquidaciones ni aumentos que limpiar (los conceptos de recuperación no se liquidan) |

### 9.2 Cambios de E4 (anular)

| Tabla | Cambio |
|---|---|
| `AVSOS_SNSTROS` | `SNA_ESTDO_SNSTRO` de 01 a **06** (anulado), `SNA_ESTDO_PGO` de 00 a **02** |
| `DDAS_VGNTES_ARRNDMNTOS` | `DVA_ESTDO` de 01 a **04**, `DVA_FCHA_MDFCCION` 16:41:15 |
| `ESTDOS_SNSTROS` | +1: histórico del estado anterior del aviso (01/00), secuencia 26357014 |
| `ESTDOS_DDAS_VGNTES` | +1: histórico del estado anterior de la deuda (01), secuencia 8461331 |
| `DEUDAS_CLIENTES` (remota) | `ESTADO_SINIESTRO` de 01 a 06, `ESTADO_PAGO` de 00 a 02, `ULTIMA_MORA` de S a N, modificada por `ADMSISA` a las 16:41:15 |
| `DEUDORES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` (remotas) | Sin cambios |
| `CO532_AUD_DIST` | +1 "ok" del trigger (16:41:15) |
| `CO532_AUD_INTEGR_SINIESTRO_SAI` | +1 `ORA-04092` (ver 9.3) |
| Reserva, contabilidad, liquidaciones | Sin movimientos: no existían |

Las dos operaciones no actualizaron `SNA_USRIO` ni `SNA_FCHA_MDFCCION` del aviso: siguen con los valores de la distribución (`ADMSISA`, 16:16:11). El usuario `QA_EXITO_CTRL` no queda en el aviso después de anular.

### 9.3 Sincronización con cobranza: un error de la base, no del paquete

- En cada UPDATE del aviso, el trigger `CO532_TR_SINCRONIZA_SINIESTRO` llama `CO532_PK_INTEGRACION_SAI.PR_ACTUALIZAR_SINIESTROS`. Esa rutina intenta un COMMIT dentro del trigger y falla con `ORA-04092`. La excepción se atrapa: se registra en `CO532_AUD_INTEGR_SINIESTRO_SAI` (autónoma) y el trigger igual escribe "ok" en `CO532_AUD_DIST`. **La operación del paquete no se ve afectada.**
- El job `CO532_PR_SINCRONIZACION_SAI` corrigió `CO532_SINIESTRO` a las **16:43:11** (estado 06, pago 02). En `CO532_AUD_DIST` dejó 6 filas: histórico 23637802, "NO HAY REGLA / SALE DEL PROCESO". No hubo redistribución para el siniestro anulado.
- Es comportamiento del sistema existente (trigger y paquete de cobranza que la fábrica no puede modificar). Pasa igual con cualquier UPDATE del aviso. Queda informado para el dueño de `CO532`.

### 9.4 Estado final del siniestro 2026101488

| Dato | Valor |
|---|---|
| Aviso | Estado 06 (anulado), pago 02, avisado 1.892.000, constituido 0 |
| Conceptos | RE01 = 1.892.000 (RE02 borrado) |
| Deuda vigente | Estado 04 |
| Deuda jurídica remota | Estado 06/02, `ULTIMA_MORA = N` |
| Cobranza (`CO532_SINIESTRO`) | 06/02 (sincronizado por el job) |
| Colas del CRM | Aviso, amparo, RE01 y su valor de deuda |

Es el estado final esperado del caso (F6): el siniestro queda en DEV como evidencia, anulado. No hace falta limpieza de datos de negocio. La única limpieza del caso fueron las 19 filas autónomas de los ensayos, ya hecha por `jidiaz`.

## 10. Línea de tiempo

| Hora (2026-12-02) | Evento |
|---|---|
| 14:16 a 15:24 | Ensayos con ROLLBACK (19 filas autónomas, ya limpiadas) |
| 15:25:35 | Otro usuario usa el número 2026101487 para un siniestro real |
| 15:47:23 | Línea base y T0 del alta |
| 16:13:58 | **E1, alta**: siniestro 2026101488 |
| 16:16:10 a 16:16:12 | Distribución de cobranza: gestor 20074, regla 23 |
| 16:19:54 | E3 rechazado (D-12), sin escritura |
| 16:37:42 | DA-32 compilado |
| 16:39:01 | Línea base y T0 de E3 y E4 |
| 16:40:44 | **E3, borrar RE02** |
| 16:41:15 | **E4, anular** |
| 16:43:10 a 16:43:11 | Job de sincronización de cobranza: `CO532_SINIESTRO` a 06/02 |

## 11. Historia de esta referencia

- E3 del 16:19:54 fue rechazado con 1305 RN-229 (D-12), sin escritura. Se corrigió como DA-32 y se repitió a las 16:40:44 con éxito (sección 9).
- El caso de éxito controlado queda **cerrado**: alta, borrado de un concepto y anulación ejecutados por el adapter y verificados tabla por tabla.
