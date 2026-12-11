# Guía de uso: Adapter SAI (PKG_RGSTRO_SNSTROS_API)

Esta colección prueba el paquete `ADMSISA.PKG_RGSTRO_SNSTROS_API` a través del **adapter SAI** (`comunes-adapter-sai-ms`). `PKG_RGSTRO_SNSTROS_API` es una capa delgada con parámetros escalares sobre `PKG_RGSTRO_SNSTROS` (registro de siniestros de arrendamientos): traduce los parámetros y delega, sin reglas de negocio. La guía está pensada para quien nunca ha usado el adapter.

## 1. Qué es el adapter

El adapter es un servicio REST que **ejecuta procedimientos almacenados Oracle** y devuelve el resultado en JSON.

- Solo ejecuta **procedimientos de un paquete** (`owner` + `package` + `procedure` + parámetros). **No acepta SQL libre**.
- El ejecutor solo maneja `NUMBER` y `VARCHAR2`. Por eso existe `PKG_RGSTRO_SNSTROS_API`: el paquete original usa RECORD, colecciones, `BOOLEAN` y `DATE`, que el adapter no acepta.
- Hay dos versiones del contrato, **v2** y **v3**. La colección funciona con las dos: se elige con la variable `adapterVersion` del environment (por defecto `v3`).

## 2. Requisitos previos

1. Postman Desktop o Web con acceso a la red de los endpoints. STAGE usa un endpoint privado: requiere VPN o red corporativa.
2. `client_id` y `client_secret` del cliente técnico Cognito de cada ambiente. **Nunca los escribas en la colección ni los subas a git.**
3. Los paquetes `PKG_RGSTRO_SNSTROS` y `PKG_RGSTRO_SNSTROS_API` compilados en el ambiente, con especificación y cuerpo en `VALID`.
4. Para v3: `GRANT EXECUTE ON ADMSISA.PKG_RGSTRO_SNSTROS_API TO C_COMUNES;` (lo concede el DBA). Con v2 no hace falta.

## 3. Configuración paso a paso

1. **Importar** en Postman la colección `PKG_RGSTRO_SNSTROS_API.postman_collection.json` y los environments DEV y STAGE.
2. Seleccionar el **environment** (arriba a la derecha).
3. Completar **solo en tu copia local** `clientSecret` (variable *secret*, en *Current value*) y, en STAGE, `clientId`.
4. Ejecutar *Prueba de humo (token + conectividad)* de esta carpeta. Si responde HTTP 200 y pasa, la configuración es correcta. Si responde `ADAP0001` y el paquete existe, falta el permiso `EXECUTE` (sección 2).

El script *pre-request* de la colección pide el token solo, lo guarda y lo renueva 30 segundos antes de que expire.

### Variables del environment

| Variable | Qué es | DEV | STAGE |
|---|---|---|---|
| `baseUrl` | URL del API Gateway | `https://4tldca0v35.execute-api.us-east-1.amazonaws.com/dev` | `https://oyfs497h3h-vpce-0744be6dd75daec35.execute-api.us-east-1.amazonaws.com/stage` |
| `adapterPath` / `adapterPathV3` | Rutas del adapter v2 y v3 | `/ejecutor_sai/api/v2/...` y `/v3/...` | igual |
| `adapterVersion` | `v3` o `v2` | `v3` | `v3` |
| `channelOperation` | Header `channel_operation` | `DEVELOP` | `STAGE` |
| `clientId` / `clientSecret` | Credenciales Cognito | las de DEV | las de STAGE |
| `owner` / `packageName` | Dueño y paquete Oracle | `ADMSISA` / `PKG_RGSTRO_SNSTROS_API` | igual |
| `usuario` | Usuario de auditoría que se envía en `p_usuario` | `POSTMAN_QA` | `POSTMAN_QA` |

**Los datos de los casos (solicitudes, siniestros, pólizas) son de DEV.** Fuera de DEV las requests se omiten solas: si `channelOperation` no es `DEVELOP`, aparece un aviso en la consola de Postman y no se envía nada.

Las fechas relativas de los casos (hoy, hoy+5, hoy-10) se calculan con la fecha del equipo y se envían en las variables `hoy`, `hoyMas5`, `hoyMenos10`, etc. La base compara con su propia fecha: cerca de la medianoche pueden diferir.

## 4. Cómo funciona la autenticación

1. Token: `POST {{baseUrl}}/oauth2/token` (`application/x-www-form-urlencoded`) con `scope`, `grant_type=client_credentials`, `client_id` y `client_secret`.
2. Consumo: `POST {{baseUrl}}{{adapterPathV3}}` con los headers `Authorization: <access_token>` (**sin** `Bearer`), `channel: SAI`, `channel_operation: DEVELOP` o `STAGE` y `Content-Type: application/json`.

## 5. Cómo hacer una consulta

El cuerpo v3 lleva `owner`, `package`, `procedure`, `parameters` y `useCache: false`. **Todos los parámetros de entrada van siempre**, con `null` los que no apliquen. Los `NUMBER` van sin comillas.

```json
{
  "owner": "ADMSISA",
  "package": "PKG_RGSTRO_SNSTROS_API",
  "procedure": "PRC_CONSULTAR_SOLICITUD_API",
  "parameters": {
    "p_usuario": "POSTMAN_QA",
    "p_nmro_slctud": 6341511,
    "p_cdgo_sucursal": 2501,
    "p_cdgo_compania": 40,
    "p_fcha_aviso": "2026-12-02",
    "p_fcha_mra": null
  },
  "useCache": false
}
```

### Convenciones de los parámetros

| Tipo | Formato |
|---|---|
| Fechas | Texto `AAAA-MM-DD` (entrada y salida) |
| `p_confirmar` | `"S"` hace COMMIT o ROLLBACK dentro de la operación. `"N"` o `null` deja la decisión al llamador y **no confirma**. Cualquier otro valor: 1001. **La colección siempre envía `"N"`** |
| `p_conceptos` (registrar) | Conceptos separados por `;` y campos por `\|`, en este orden: `concepto\|periodos\|valor_avisado\|valor_constituido\|fecha_desde\|fecha_hasta`. Ejemplo: `01\|2\|1500000\|1500000\|2026-10-01\|2026-11-30;02\|2\|200000\|200000\|2026-10-01\|2026-11-30` |
| Listas de salida | Mismo formato: registros por `;` y campos por `\|`. Si una lista pasa de 3.900 caracteres se corta en un registro completo y `p_listas_truncadas` = `S` |
| Entrada mal formada | Fecha, número, concepto, `p_confirmar` o texto más largo que el campo: `p_codigo` = 1001 sin llamar al paquete original |

### Salida común

Todas las operaciones devuelven `p_codigo` (0 = correcto), `p_estado` (`OK`, `ERROR` o `NOTIFICACION`), `p_categoria`, `p_mensaje` y `p_regla` (la regla RN-xx que originó el resultado).

### PRC_CONSULTAR_SOLICITUD_API (solo lectura)

| Entrada | Tipo | Descripción |
|---|---|---|
| `p_usuario`, `p_nmro_slctud`, `p_cdgo_sucursal`, `p_cdgo_compania` | texto, número | Obligatorios |
| `p_fcha_aviso`, `p_fcha_mra` | fecha | Opcionales. Si falta la mora, se propone a partir del aviso |

Salidas escalares: `p_prs_tpo_idntfccion`, `p_prs_nmro_idntfccion`, `p_prs_nmbre`, `p_nmro_plza`, `p_clse_plza`, `p_ram_cdgo`, `p_poliza_simon`, `p_tipo_poliza`, `p_marca_poliza`, `p_prdo_carencia`, `p_fcha_aviso_out`, `p_fcha_mra_out`, `p_fcha_dsde_cobro`, `p_fcha_hsta_cobro`, `p_fcha_pgo`, `p_prdo_pgo`, `p_periodos`, `p_fcha_dscpcion`, `p_puede_desocupar`, `p_requiere_direccion`, `p_sum_vlor_avsdo`, `p_sum_vlor_cnsttdo`.

Listas de salida (campos en orden):

| Salida | Campos |
|---|---|
| `p_avisos` | nmro_snstro, ram, nmro_plza, clse_plza, fcha_snstro, fcha_avso, fcha_pgo, prdo, causa, estdo_snstro, estdo_pgo, vlor_avsdo, vlor_cnsttdo |
| `p_riesgos` | nmro_plza, clse_plza, ram, cdgo_ampro, vlor_asgrdo_fltnte, fcha_dsde_actual, fcha_hsta_actual, origen |
| `p_conceptos_out` | cncpto_vlor, dscrpcion, tpo_vlor, cdgo_ampro, prdos, vlor_avsdo, vlor_cnsttdo, vlor_avsdo_mensual, vlor_cnsttdo_mensual, asgrdo, fcha_dsde1, fcha_hsta1, dias1, vlor1, fcha_dsde2, fcha_hsta2, dias2, vlor2, origen |
| `p_arrendatarios` | tpo_idntfccion, nmro_idntfccion, nmbre, tpo_nit, origen |
| `p_advertencias` | codigo, mensaje, regla |

### PRC_REGISTRAR_SINIESTRO_API

Entradas, en el orden de la firma: `p_usuario`, `p_nmro_slctud`, `p_cdgo_sucursal`, `p_cdgo_compania`, `p_rol_usuario`, `p_fcha_aviso`, `p_fcha_mra`, `p_nmro_snstro`, `p_ram_cdgo`, `p_cdgo_ampro`, `p_cdgo_causa`, `p_vlor_slvmnto_rcbro`, `p_direccion_inmueble`, `p_dias_dsfse`, `p_vlor_dsfse`, `p_conceptos`, `p_confirmar`.

- **Alta:** sin `p_nmro_snstro`. Exige fecha de aviso y de mora.
- **Modificación:** con `p_nmro_snstro` y `p_ram_cdgo`, amparo nulo o `01`.
- **Amparo adicional:** `p_cdgo_ampro` 04 o 05 (02 y 03 se rechazan con 1019), con siniestro, ramo, fecha de aviso y conceptos.

Salidas: `p_nmro_snstro_out`, `p_ram_cdgo_out`, `p_fcha_mra_out`, `p_advertencias`, `p_listas_truncadas`.

### PRC_ANULAR_SINIESTRO_API

Entradas: `p_usuario`, `p_nmro_slctud`, `p_fcha_mra`, `p_nmro_snstro`, `p_ram_cdgo`, `p_confirmar`. Solo la salida común.

### PRC_BORRAR_CONCEPTO_API

Entradas: `p_usuario`, `p_nmro_slctud`, `p_fcha_mra`, `p_nmro_snstro`, `p_ram_cdgo`, `p_cdgo_ampro`, `p_cncpto_vlor`, `p_confirmar`. Solo la salida común. Un siniestro no puede quedar sin conceptos (1036).

### Códigos de resultado

El rango indica el tipo: `0` correcto, `1xxx` rechazo de validación o conflicto, `2xxx` falla de un sistema externo, `3xxx` y `9999` error interno, `5xxx` advertencia que no bloquea (viaja en `p_advertencias`, el resultado sigue siendo 0).

{{TABLA_CODIGOS}}

**HTTP 200 no significa que la regla de negocio haya sido exitosa.** Revise siempre `p_codigo` y `p_estado`.

### Errores del adapter

| Respuesta | Causa |
|---|---|
| 400 | Cuerpo mal formado o faltan parámetros |
| 401, 403 | Token o headers incorrectos, o credenciales de otro ambiente |
| 422 `NO existe` (v2) o `ADAP0001` (v3) | El paquete o el procedimiento no existe, o falta `EXECUTE` en v3 |
| 500 | Error del adapter: guarde `id_transaccion` y avise a plataforma |

## 6. Contenido de la colección

{{TABLA_CARPETAS}}

## 7. Cómo agregar un caso nuevo

1. Duplica una request de la carpeta del procedimiento.
2. Cambia los valores de `parameters`. Envía todos los parámetros de entrada, con `null` los que no apliquen.
3. En la pestaña *Tests* deja `eval(pm.collectionVariables.get('helpers'));` y llama `expectCase(<p_codigo esperado>, '<p_estado esperado>');`. Opcionales: `expectRegla('RN-xxx')`, `expectAdvertencia(<codigo>)`, `expectCampo('P_NMRO_PLZA', 'igual', 1836)`, `expectConteo('P_CONCEPTOS_OUT', 'minimo', 1)` y `expectCampoLista('P_RIESGOS', 1, 5, 'VLOR_ASGRDO_FLTNTE', 'igual', 2041417)`.
4. Los datos salen de consultas de solo lectura: guarda en la descripción de qué tabla y filtro sale cada valor.
5. Escríbelo siempre en v3: con `adapterVersion = v2` la colección lo convierte sola.

## 8. Problemas frecuentes

| Síntoma | Causa probable | Solución |
|---|---|---|
| `Defina clientSecret en el environment` | Falta el secreto | Complétalo en *Current value* |
| `Token endpoint respondio HTTP 400/401` | Credenciales o scope incorrectos o de otro ambiente | Verifica las del ambiente seleccionado |
| Timeout o `ECONNREFUSED` en STAGE | Sin VPN o red corporativa | Conéctate a la red |
| La request se omite | El environment no es DEV | Selecciona DEV: los datos son de desarrollo |
| HTTP 200 pero falla el test con otro `p_codigo` | El dato de prueba cambió (por ejemplo, se registró un siniestro más reciente) | Mira `p_mensaje` y `p_regla` en la consola y actualiza el caso |
| `p_codigo` 1001 con "debe tener formato AAAA-MM-DD" | Fecha mal escrita | Usa `AAAA-MM-DD` |
| `p_codigo` 9999 | Error no clasificado dentro del paquete | Revisa la consola y avisa al equipo de la fábrica |
| v3 responde `ADAP0001` y el paquete sí existe | El usuario de BD del adapter (`C_COMUNES`) no tiene `EXECUTE` | Pedir el `GRANT` al DBA o usar `adapterVersion = v2` |
| v3 devuelve el mismo resultado aunque cambie los datos | Caché de v3 (30 s) | Enviar `"useCache": false` (la colección ya lo envía) |

## 9. Seguridad y escrituras

- No guardes secretos en *Initial value*, en la colección ni en git.
- Los datos de prueba son datos reales de desarrollo: no compartas capturas de respuestas con datos personales.
- No uses credenciales de un ambiente en otro.
- **Las carpetas 2, 3 y 4 solo contienen casos de rechazo y se envían con `p_confirmar = "N"`.** Aun así, no agregue casos que puedan terminar en éxito:
  - Un alta que pase todas las validaciones escribe de verdad (aviso, deuda, valores, liquidaciones, reserva y asientos contables). Con `"N"` el paquete no hace COMMIT, pero no se sabe si el adapter confirma al terminar la llamada. La rutina de reserva no hace COMMIT: solo deshace lo pendiente si falla.
  - Por eso cada alta de la colección lleva un concepto inexistente (`ZZ`) como segunda barrera: si la regla probada fallara, el rechazo del `ZZ` impide que llegue a escribir.
- Con `p_confirmar = "S"` las operaciones hacen COMMIT o ROLLBACK dentro del paquete. No reintente automáticamente ante un timeout o un error 5xx sin comprobar antes el estado del siniestro.

## 10. Consumo directo desde un desarrollo (backend)

- **Backend:** es el lugar correcto. Guarde `client_id` y `client_secret` en un gestor de secretos, nunca en el código.
- **Frontend:** no consuma el adapter directamente: el `client_secret` quedaría visible en el navegador. El frontend llama a su backend y este al adapter.
- Reutilice el token hasta 30 segundos antes de que venza. Envíe siempre `"useCache": false` y todos los parámetros de entrada. Defina timeout y circuit breaker. Guarde `id_transaccion` en sus logs y no registre el token ni datos personales.

Ejemplo (bash, DEV, consulta de solo lectura):

```bash
curl --location 'https://4tldca0v35.execute-api.us-east-1.amazonaws.com/dev/ejecutor_sai/api/v3/database/adapter' \
--header 'Authorization: <access_token>' \
--header 'channel: SAI' \
--header 'channel_operation: DEVELOP' \
--header 'Content-Type: application/json' \
--data '{
  "owner": "ADMSISA",
  "package": "PKG_RGSTRO_SNSTROS_API",
  "procedure": "PRC_CONSULTAR_SOLICITUD_API",
  "parameters": {
    "p_usuario": "USUARIO_QA",
    "p_nmro_slctud": 6341511,
    "p_cdgo_sucursal": 2501,
    "p_cdgo_compania": 40,
    "p_fcha_aviso": "2026-12-02",
    "p_fcha_mra": null
  },
  "useCache": false
}'
```

| | DEV | STAGE |
|---|---|---|
| URL base | `https://4tldca0v35.execute-api.us-east-1.amazonaws.com/dev` | `https://oyfs497h3h-vpce-0744be6dd75daec35.execute-api.us-east-1.amazonaws.com/stage` |
| Token | `<URL base>/oauth2/token` | igual |
| Header `channel_operation` | `DEVELOP` | `STAGE` |
| Red | Endpoint público | Endpoint privado: red corporativa o VPN |
