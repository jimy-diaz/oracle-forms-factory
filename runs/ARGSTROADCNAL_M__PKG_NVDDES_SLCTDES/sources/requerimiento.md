# Documentación Final — PKG_NVDDES_SLCTDES

**Paquete:** `ADMSISA.PKG_NVDDES_SLCTDES`
**Esquema:** ADMSISA (SAI — Sistema de Arrendamiento e Indemnizaciones)
**Novedades soportadas:** Ampliación de Canon (AC) y Traslado (TS)
**Origen funcional:** forma Oracle Forms `ARGSTROADCNAL_M`
**Autor:** miguel.lopez@segurosbolivar.com

> Documento único de referencia para integración, operación y mantenimiento del
> paquete. Consolida parámetros, reglas, códigos de resultado, diagramas de flujo,
> dependencias externas y aspectos a tener en cuenta.

---

## Tabla de contenido

1. [Visión general](#1-vision-general)
2. [API pública](#2-api-publica)
3. [Parámetros por novedad (obligatoriedad y ejemplos)](#3-parametros-por-novedad)
4. [Reglas por tipo de novedad](#4-reglas-por-tipo-de-novedad)
5. [Códigos de resultado por escenario y novedad](#5-codigos-de-resultado)
6. [Inventario de reglas: migradas de la forma vs. agregadas](#6-inventario-de-reglas)
7. [Diagramas de funcionamiento end-to-end](#7-diagramas-end-to-end)
8. [Dependencias de sistemas externos (Tronador y terceros)](#8-dependencias-externas)
9. [Aspectos a tener en cuenta](#9-aspectos-a-tener-en-cuenta)
10. [Estudio, descuento y liquidación](#10-estudio-descuento-y-liquidacion)
11. [Consulta de inmobiliaria por póliza](#11-consulta-de-inmobiliaria)
12. [Contrato de respuesta sugerido (JSON)](#12-contrato-json)
13. [Definiciones pendientes para activar el cobro](#13-activacion-del-cobro)

---

## 1. Visión general

El paquete valida y ejecuta dos novedades sobre las solicitudes de estudio de
arrendamiento, exponiendo una interfaz amigable para consumo desde un microservicio.

- **Ampliación de Canon (AC):** modifica el canon (y opcionalmente la cuota de
  administración) de una solicitud, sin cambiar de póliza.
- **Traslado (TS):** mueve la solicitud de su póliza actual a una póliza destino.

Además expone una consulta independiente de solo lectura: **nombre de la inmobiliaria
a partir del número de póliza colectiva** (sección 11).

Principios de diseño:

- **La capa pública nunca propaga excepciones.** Siempre retorna un `T_RESULTADO`
  (código, estado, categoría, mensaje). Ante cualquier excepción no controlada hace
  `ROLLBACK` y devuelve código `9999`.
- **Fail-fast:** primero valida todas las reglas; solo si todo pasa ejecuta la
  persistencia en una transacción única (COMMIT al final / ROLLBACK ante error).
- **No duplica triggers:** la auditoría (`AUDTRIAS_SLCTDES`), el recálculo de deuda
  (`SES_DEUDA`) y la sincronización a Análisis Web (`TRG_AEW_SINC_...`) los generan
  los triggers de BD existentes al ejecutar el `UPDATE`.

---

## 2. API pública

Cuatro puntos de entrada, todos en `PKG_NVDDES_SLCTDES`:

| Procedimiento | Uso | Salida |
|---|---|---|
| `PRC_AMPLIACION_CANON(P_ENTRADA, P_RESULTADO)` | Fachada AC. Fuerza `TIPO_NOVEDAD='AC'`. | `T_RESULTADO` (record) |
| `PRC_TRASLADO(P_ENTRADA, P_RESULTADO)` | Fachada TS. Fuerza `TIPO_NOVEDAD='TS'`. | `T_RESULTADO` (record) |
| `PRC_EJECUTAR_NOVEDAD(P_ENTRADA, P_CODIGO, P_ESTADO, ...)` | Variante API REST. Enruta a AC/TS según `P_ENTRADA.TIPO_NOVEDAD`. | 11 parámetros escalares OUT |
| `PRC_CONSULTAR_INMOBILIARIA(P_POLIZA, P_CODIGO, ...)` | Consulta de solo lectura: inmobiliaria de una póliza colectiva (sección 11). | 5 parámetros escalares OUT |

**Recomendación de integración:** desde la API REST usar `PRC_EJECUTAR_NOVEDAD`,
que desarma el resultado en parámetros escalares (fácil de mapear desde JDBC /
node-postgres / psycopg sin manejar RECORD PL/SQL). Las tres fachadas de novedad
comparten el mismo blindaje transaccional (ROLLBACK + 9999 ante excepción).

**Firma de `PRC_EJECUTAR_NOVEDAD`** (orden de los parámetros):

```sql
PRC_EJECUTAR_NOVEDAD (P_ENTRADA            IN  T_ENTRADA,
                      P_CODIGO             OUT PLS_INTEGER,
                      P_ESTADO             OUT VARCHAR2,
                      P_CATEGORIA          OUT VARCHAR2,
                      P_MENSAJE            OUT VARCHAR2,
                      P_REGLA              OUT VARCHAR2,
                      P_NUMERO_LIQUIDACION OUT NUMBER,
                      P_NUMERO_RECIBO      OUT NUMBER,
                      P_VALOR_LIQUIDACION  OUT NUMBER,
                      P_VALOR_ESTUDIO      OUT NUMBER,
                      P_VALOR_DESCUENTO    OUT NUMBER,
                      P_TIPO_CONCEPTO      OUT VARCHAR2);
```

> **Tipos de la firma:** `PRC_EJECUTAR_NOVEDAD` recibe el record `T_ENTRADA` y devuelve
> `P_CODIGO` como `PLS_INTEGER`; un consumidor que solo maneje tipos SQL escalares necesita
> una fachada que arme el record. `PRC_CONSULTAR_INMOBILIARIA` usa solo tipos SQL
> (`NUMBER` / `VARCHAR2`) y se puede invocar directamente.

### Estructura de salida `T_RESULTADO`

| Campo | Tipo | Descripción |
|---|---|---|
| `CODIGO` | PLS_INTEGER | 0 = OK; >0 = código del catálogo |
| `ESTADO` | VARCHAR2(10) | `OK` \| `ERROR` \| `APLAZADO` \| `APROBADO` (este último solo en TS con código 1031) |
| `CATEGORIA` | VARCHAR2(20) | `OK` \| `VALIDACION` \| `NO_ENCONTRADO` \| `CONFLICTO` \| `NOTIFICACION` \| `DEPENDENCIA` \| `INTERNO` |
| `MENSAJE` | VARCHAR2(500) | Mensaje saneado para el consumidor |
| `REGLA` | VARCHAR2(12) | Regla RN-xx que originó el resultado |
| `NUMERO_LIQUIDACION` | NUMBER | Número de liquidación; solo si se generó recibo (ver 10.6) |
| `NUMERO_RECIBO` | NUMBER | Número del recibo de caja; mismo valor que `NUMERO_LIQUIDACION` |
| `VALOR_LIQUIDACION` | NUMBER | Lo que se cobra: estudio − descuento (`DES`/`VPM`) o estudio + valor (`MPV`) |
| `VALOR_ESTUDIO` | NUMBER | Estudio **de esta novedad**: diferencia entre el estudio con el canon nuevo y el ya acumulado |
| `VALOR_DESCUENTO` | NUMBER | Descuento efectivo aplicado al estudio de la novedad |
| `TIPO_CONCEPTO` | VARCHAR2(3) | Concepto efectivo del descuento: `DES` \| `VPM` \| `MPV` \| NULL |

> Los campos de liquidación (`NUMERO_*`, `VALOR_*`, `TIPO_CONCEPTO`) solo se llenan cuando la
> novedad **se ejecuta** (código 0 en AC; 1024 o 1031 en TS). En rechazos, aplazamientos y
> notificaciones vienen NULL.

---

## 3. Parámetros por novedad

El record de entrada es `T_ENTRADA`. Los campos se agrupan en: obligatorios, de
operación (según novedad), dirección (solo TS) y ambiente (opcionales, derivados de
`SUCURSAL` si llegan NULL).

### 3.1 Tabla de parámetros

| Campo | Tipo | AC | TS | Descripción |
|---|---|:--:|:--:|---|
| `SOLICITUD` | NUMBER | **Oblig.** | **Oblig.** | Número de solicitud (`SES_NMRO`) |
| `TIPO_NOVEDAD` | VARCHAR2(3) | Forzado `'AC'` | Forzado `'TS'` | Lo fija la fachada; en `PRC_EJECUTAR_NOVEDAD` debe venir en el body |
| `USUARIO` | VARCHAR2(30) | **Oblig.** | **Oblig.** | Usuario autenticado (auditoría) |
| `CANON` | NUMBER | **Oblig.** | Opcional | Valor COMPLETO (no en miles). AC: obligatorio; TS: si llega 0/nulo conserva el vigente |
| `CUOTA_ADMON` | NUMBER | Opcional | Opcional | Cuota de administración (valor completo). Negativo → conserva la anterior; 0 válido |
| `POLIZA_DESTINO` | NUMBER | No aplica | **Oblig.** | Póliza a la que se traslada. En AC, si difiere de la actual → rechazo 1004 |
| `MISMO_GRUPO_EMPRESARIAL` | VARCHAR2(1) | Se ignora | Opcional | Indicador `'S'`/`'N'`. `NULL` se toma como `'N'`. Con `'S'` (o póliza origen 999) un traslado exitoso conserva el resultado vigente (código 1031). Otro valor se rechaza con 1012 (sección 3.1.2) |
| `SUCURSAL` | VARCHAR2(5) | Opcional | Opcional | Base para derivar el ambiente. Default `'2501'` |
| `PUNTO_ATENCION` | VARCHAR2(3) | Opcional | Opcional | Default `'01'` |
| `VALOR_DESCUENTO` | NUMBER | Opcional | Opcional | Descuento; `<= 0` se normaliza a 0. **Con `C_DESCONTAR_LIQUIDACION='S'` se ignora**: el paquete aplica un descuento igual al estudio de la novedad (sección 10) |
| `TIPO_CONCEPTO` | VARCHAR2(3) | Opcional | Opcional | `'VPM'` \| `'MPV'` \| `'DES'` \| NULL. VPM/DES restan, MPV suma. **Con `C_DESCONTAR_LIQUIDACION='S'` se ignora**: el concepto aplicado es `'DES'` |
| `CORRELACION_ID` | VARCHAR2(60) | Opcional | Opcional | Trazabilidad |
| `DIRECCION` | VARCHAR2 | No se procesa | Opcional | Solo TS. Si llega, valida formato y persiste en `DIRECCIONES` |
| `DIVPOL_CODIGO` | NUMBER | No se procesa | Condicional | Obligatorio si `DIRECCION` llega (ciudad Codazzi) |
| `TELEFONO` | NUMBER | No se procesa | Opcional | Teléfono del inmueble (TS) |
| `CIA` | VARCHAR2(2) | Opcional | Opcional | Default `'40'` |
| `CIA_INVSA` | VARCHAR2(2) | Opcional | Opcional | Default `'42'` |
| `CIA_TRO` | NUMBER | Opcional | Opcional | Derivado de `CNVRSION_TRNDOR` |
| `AGENCIA_TRO` | NUMBER | Opcional | Opcional | Derivado de `CNVRSION_TRNDOR` |
| `RAMO` | VARCHAR2(2) | Opcional | Opcional | Default `'12'` |
| `CLASE` | VARCHAR2(2) | Opcional | Opcional | Default `'00'` |
| `CIUDAD` | NUMBER | Opcional | Opcional | Derivado de `PRMTROS` (módulo 6, código 3) |
| `OFICINA` | VARCHAR2(2) | Opcional | Opcional | Derivado de `PRMTROS` (módulo 6, código 2) |
| `CON_TESO` | VARCHAR2(10) | Opcional | Opcional | Concepto tesorería, derivado de `CG_REF_CODES` |

> **Nota de ambiente:** el backend solo debería enviar los campos obligatorios y los
> de operación. Todo el bloque de AMBIENTE lo completa el paquete en el paso 0
> (`PRC_RESOLVER_PARAMETROS_AMBIENTE`), antes de cualquier validación. Si el backend
> los envía, se respetan tal cual.

### 3.1.1 Qué se toma por defecto, qué se deriva de BD y qué es obligatorio

Todo campo opcional que llega NULL se completa en el **paso 0**, antes de validar. Hay
tres mecanismos distintos; conviene no confundirlos:

**A) Valor por defecto fijo (constante del paquete).** No consulta BD. El backend puede
sobreescribirlo enviando el campo.

| Campo | Valor por defecto | Constante (`.pks`) |
|---|---|---|
| `SUCURSAL` | `'2501'` | `C_SUCURSAL_DEFAULT` |
| `PUNTO_ATENCION` | `'01'` | `C_PUNTO_ATENCION_DEFAULT` |
| `CIA` | `'40'` | `C_CIA_DEFAULT` |
| `CIA_INVSA` | `'42'` | `C_CIA_INVSA_DEFAULT` |
| `RAMO` | `'12'` | `C_RAMO_DEFAULT` |
| `CLASE` | `'00'` | `C_CLASE_DEFAULT` |

**B) Derivado de BD (según la sucursal).** Se consulta una tabla; si el backend lo envía,
no se consulta.

| Campo | Fuente | Si no se encuentra |
|---|---|---|
| `CIA_TRO` | `CNVRSION_TRNDOR` (cia INVESA + sucursal + `'RAR'`) | **Bloquea** → código 1012 |
| `AGENCIA_TRO` | `CNVRSION_TRNDOR` (misma fila) | **Bloquea** → código 1012 |
| `OFICINA` | `PRMTROS` módulo 6, código 2 (por sucursal y cia) | Queda NULL, no bloquea |
| `CIUDAD` | `PRMTROS` módulo 6, código 3 (por sucursal y cia) | Queda NULL, no bloquea |
| `CON_TESO` | `CG_REF_CODES` dominio `CONCEP_TESORERIA` (cia INVESA) | Queda NULL, no bloquea |

**C) Valor por defecto de operación (comportamiento de la novedad).**

| Campo | Si llega NULL |
|---|---|
| `CUOTA_ADMON` | Se toma 0 (sin cuota). Si llega negativa, se conserva la cuota anterior |
| `VALOR_DESCUENTO` | Con el interruptor en `'S'`: el estudio de la novedad. Con `'N'`: se toma 0; si llega ≤ 0 se normaliza a 0 |
| `TIPO_CONCEPTO` | Con el interruptor en `'S'`: `'DES'`. Con `'N'`: queda NULL → liquidación = valor del estudio |
| `CANON` (solo TS) | Si llega 0/NULL se conserva el canon vigente. En AC no hay default: es obligatorio (1005) |
| `DIRECCION` (solo TS) | Si no llega, no se valida ni se modifica la dirección existente |

**Obligatorios sin default:** `SOLICITUD`, `USUARIO`, `CANON` (AC), `POLIZA_DESTINO` (TS),
y `TIPO_NOVEDAD` cuando se usa `PRC_EJECUTAR_NOVEDAD`. `DIVPOL_CODIGO` es obligatorio solo si
llega `DIRECCION`.

> **Punto de atención y el código 1002:** como `PUNTO_ATENCION` toma `'01'` en el paso 0
> cuando llega NULL, la validación de "punto de atención no nulo" nunca encuentra el campo
> vacío. El código **1002 es una salvaguarda defensiva y no se emite en uso normal**: una
> llamada sin punto de atención procede con `'01'`, no se rechaza. Esto aplica también si el
> backend envía el campo explícitamente en NULL.

### 3.1.2 Indicador `MISMO_GRUPO_EMPRESARIAL` (solo TS)

Indica que la póliza origen y la destino pertenecen al mismo grupo empresarial, o que se trata
de la misma inmobiliaria con varias pólizas. Lo decide el microservicio; el paquete no lo
deduce.

| Aspecto | Detalle |
|---|---|
| Campo / tipo | `T_ENTRADA.MISMO_GRUPO_EMPRESARIAL` · `VARCHAR2(1)` |
| Valores válidos | `'S'` (sí) · `'N'` (no) |
| Default | `NULL` se toma como `'N'` (comportamiento anterior del traslado) |
| Aplica a | Solo TS. En AC el valor se ignora (se fuerza a `'N'`) y no cambia el resultado |
| Efecto con `'S'` | Si el traslado pasa **todas** las validaciones (incluidos 20 % y límite de indemnización), conserva el resultado vigente y responde **1031** (sección 4.5) |
| Valor inválido | Cualquier valor distinto de `'S'`/`'N'` (por ejemplo `'X'`, `'s'`, `'SI'`) se rechaza en el paso 0 con **1012**, `CATEGORIA='VALIDACION'`, `REGLA='RN-GRP'` y el mensaje «El indicador de mismo grupo empresarial debe ser S o N.». El mensaje no incluye el valor recibido y no se escribe nada en BD |

**Por qué `'S'`/`'N'` y no un booleano:** el tipo `BOOLEAN` de PL/SQL no se puede enlazar
desde JDBC antes de Oracle 23c. El microservicio expone el campo como **booleano** en su JSON
(`mismoGrupoEmpresarial`, sección 12) y lo traduce a `'S'` (verdadero) o `'N'` (falso/ausente)
antes de invocar el paquete.

La póliza origen **999** (`C_POLIZA_DEFAULT`) produce el mismo efecto que `'S'`, aunque el
indicador llegue en `'N'`.

### 3.2 Ejemplos

**Mínimo absoluto — AC (solo 4 campos):**
```sql
V_IN.SOLICITUD    := 12352130;
V_IN.TIPO_NOVEDAD := 'AC';
V_IN.USUARIO      := USER;
V_IN.CANON        := 1200000;
-- SUCURSAL y PUNTO_ATENCION omitidos => default 2501 / 01
-- resto de ambiente derivado de la sucursal
```

**AC con cuota de administración:**
```sql
V_IN.SOLICITUD    := 12348152;
V_IN.TIPO_NOVEDAD := 'AC';
V_IN.USUARIO      := USER;
V_IN.CANON        := 1050000;
V_IN.CUOTA_ADMON  := 500000;   -- si cuota >= 50% del canon, base = canon + cuota
```

**TS básico:**
```sql
V_IN.SOLICITUD      := 12374041;
V_IN.TIPO_NOVEDAD   := 'TS';
V_IN.USUARIO        := USER;
V_IN.CANON          := 4100000;   -- opcional; si nulo conserva el vigente
V_IN.POLIZA_DESTINO := 429;        -- OBLIGATORIO, distinta de la actual y vigente
```

**TS con dirección del inmueble:**
```sql
V_IN.SOLICITUD      := 7898428;
V_IN.TIPO_NOVEDAD   := 'TS';
V_IN.USUARIO        := USER;
V_IN.CANON          := 2850000;
V_IN.POLIZA_DESTINO := 429;
V_IN.DIRECCION      := 'CALLE 100 No 20 30 APARTAMENTO 502';  -- se estandariza
V_IN.DIVPOL_CODIGO  := 11001;      -- obligatorio si hay direccion
V_IN.TELEFONO       := 6012223344;
```

**TS dentro del mismo grupo empresarial (conserva el resultado vigente):**
```sql
V_IN.SOLICITUD                := 12512377;
V_IN.TIPO_NOVEDAD             := 'TS';
V_IN.USUARIO                  := USER;
V_IN.POLIZA_DESTINO           := 429;
V_IN.MISMO_GRUPO_EMPRESARIAL  := 'S';   -- el microservicio traduce true -> 'S'
```

### 3.3 Ejemplo completo de entrada/salida por novedad

Patrón de llamada:

```sql
DECLARE
   V_IN  ADMSISA.PKG_NVDDES_SLCTDES.T_ENTRADA;
   V_OUT ADMSISA.PKG_NVDDES_SLCTDES.T_RESULTADO;
BEGIN
   V_IN := NULL;
   -- ... asignar campos ...
   ADMSISA.PKG_NVDDES_SLCTDES.PRC_AMPLIACION_CANON(V_IN, V_OUT);  -- o PRC_TRASLADO
END;
```

> Valores de ambiente de ejemplo (sucursal 2501 / cia INVESA 42): `CIA_TRO=7`,
> `AGENCIA_TRO=5010`, `OFICINA='01'`, `CIUDAD=11001`, `CON_TESO='408'`. Son exactamente los
> que el paquete derivaría si NO se envían.

#### 3.3.1 Ampliación de Canon (AC) — entrada

| Campo | Obligatorio | Valor ejemplo | Si NO se envía |
|---|---|---|---|
| `SOLICITUD` | ✅ Sí | `7897666` | Error 1001 |
| `TIPO_NOVEDAD` | ✅ Sí | `'AC'` | Error 1012 |
| `USUARIO` | ✅ Sí | `'miguel.lopez'` | Auditoría sin usuario (recomendado no-nulo) |
| `CANON` | ✅ Sí | `1020000` | Error 1005 si 0/nulo |
| `SUCURSAL` | ⬜ Opcional | `'2501'` | Toma `'2501'` (`C_SUCURSAL_DEFAULT`) |
| `PUNTO_ATENCION` | ⬜ Opcional | `'01'` | Toma `'01'` (`C_PUNTO_ATENCION_DEFAULT`) |
| `CUOTA_ADMON` | ⬜ Opcional | `0` | Toma 0; negativo conserva la anterior |
| `VALOR_DESCUENTO` | ⬜ Opcional | `0` | Con el interruptor en `'S'` se ignora (descuento = estudio) |
| `TIPO_CONCEPTO` | ⬜ Opcional | `'DES'` | Con el interruptor en `'S'` se ignora (concepto `'DES'`) |
| `CORRELACION_ID` | ⬜ Opcional | `'TEST-AC-001'` | NULL |
| `CIA` / `CIA_INVSA` / `RAMO` / `CLASE` | ⬜ Opcional | `'40'`/`'42'`/`'12'`/`'00'` | Constantes |
| `CIA_TRO` / `AGENCIA_TRO` | ⬜ Opcional | `7` / `5010` | Derivados de `CNVRSION_TRNDOR` (**bloquea** si no existe) |
| `OFICINA` / `CIUDAD` / `CON_TESO` | ⬜ Opcional | `'01'` / `11001` / `'408'` | Derivados; si no, NULL (no bloquea) |
| `POLIZA_DESTINO` | 🚫 No aplica | — | Si se envía distinta de la actual → 1004 |
| `DIRECCION` / `DIVPOL_CODIGO` / `TELEFONO` | 🚫 No aplica (solo TS) | — | Se ignoran en AC |

**Salida — ÉXITO:**

| Campo | Valor | Comentario |
|---|---|---|
| `CODIGO` | `0` | OK |
| `ESTADO` | `'OK'` | |
| `CATEGORIA` | `'OK'` | |
| `MENSAJE` | `'Operacion ejecutada correctamente.'` | |
| `VALOR_ESTUDIO` | p.ej. `142800` | Estudio de esta novedad (diferencia contra el acumulado; 0 si no aumenta) |
| `VALOR_DESCUENTO` | p.ej. `142800` | Con el interruptor en `'S'`: igual a `VALOR_ESTUDIO` |
| `TIPO_CONCEPTO` | `'DES'` | Concepto aplicado |
| `VALOR_LIQUIDACION` | `0` | Estudio − descuento |
| `NUMERO_RECIBO` / `NUMERO_LIQUIDACION` | `NULL` | No se genera recibo (liquidación 0) |

**Efecto en BD (AC exitosa):** actualiza canon/cuota en `SLCTDES_ESTDIOS`, suma el estudio
de la novedad a `SES_VLR_ESTDIO` y el descuento a `SES_VLOR_DESCTO` (saldo sin cambio,
`SES_DEUDA='N'` si queda en 0), y registra **resultado DEFINITIVO '01'** por arrendatario
conservando los subcódigos previos (marca `'D'`, analista `'999'`). **Cierra la solicitud.**
No cambia la póliza.

#### 3.3.2 Traslado (TS) — entrada

| Campo | Obligatorio | Valor ejemplo | Si NO se envía |
|---|---|---|---|
| `SOLICITUD` | ✅ Sí | `12374041` | Error 1001 |
| `TIPO_NOVEDAD` | ✅ Sí | `'TS'` | Error 1012 |
| `USUARIO` | ✅ Sí | `'miguel.lopez'` | Auditoría sin usuario |
| `CANON` | ⬜ Opcional | `4100000` | Conserva el canon vigente si 0/nulo |
| `POLIZA_DESTINO` | ✅ Sí (TS) | `429` | Error 1007 |
| `MISMO_GRUPO_EMPRESARIAL` | ⬜ Opcional | `'S'` | Toma `'N'`; valor distinto de `'S'`/`'N'` → 1012 |
| `SUCURSAL` / `PUNTO_ATENCION` | ⬜ Opcional | `'2501'` / `'01'` | Defaults |
| `DIRECCION` | ⬜ Opcional | `'CALLE 100 No 20 30 AP 502'` | No se actualiza la dirección |
| `DIVPOL_CODIGO` | ⬜ Condicional | `11001` | Requerido si se envía `DIRECCION` |
| `TELEFONO` | ⬜ Opcional | `6012223344` | NULL |
| `CUOTA_ADMON` / `VALOR_DESCUENTO` / `TIPO_CONCEPTO` / `CORRELACION_ID` | ⬜ Opcional | `0`/`0`/`'DES'`/`'TEST-TS-001'` | Toma 0 / 0 / NULL / NULL |
| Ambiente (`CIA`...`CON_TESO`) | ⬜ Opcional | igual que AC | Derivado de SUCURSAL |

**Salida — ÉXITO (traslado ejecutado):**

| Campo | Valor | Comentario |
|---|---|---|
| `CODIGO` | `1024` | Traslado exitoso → resultado 02-189 |
| `ESTADO` | `'APLAZADO'` | El traslado SÍ se ejecutó; el resultado queda aplazado-viable |
| `CATEGORIA` | `'OK'` | Es una ejecución exitosa: la categoría es `OK` (HTTP 200); el detalle del resultado aplazado lo da `ESTADO` |
| `REGLA` | `'RN-TS-OK'` | |
| `MENSAJE` | `'Traslado ejecutado correctamente; queda con resultado aplazado (02-189)...'` | |
| `VALOR_ESTUDIO` | p.ej. `2975` | Estudio de esta novedad (diferencia contra el acumulado) |
| `VALOR_DESCUENTO` | p.ej. `2975` | Con el interruptor en `'S'`: igual a `VALOR_ESTUDIO` |
| `TIPO_CONCEPTO` | `'DES'` | Concepto aplicado |
| `VALOR_LIQUIDACION` | `0` | Estudio − descuento |
| `NUMERO_RECIBO` / `NUMERO_LIQUIDACION` | `NULL` | No se genera recibo (liquidación 0) |

**Efecto en BD (TS exitoso):** cambia `SES_NMRO_PLZA` a la destino, reasigna analista,
suma el estudio a `SES_VLR_ESTDIO` y el descuento a `SES_VLOR_DESCTO` (sin deuda), y
registra **resultado DEFINITIVO 02-189** por arrendatario (marca `'D'`) junto con los
subcódigos 02 permitidos que ya tenía (sección 4.5). Si el indicador es `'S'` o la póliza
origen es 999, en lugar del 02-189 conserva el resultado vigente y responde **1031**
(estado `APROBADO` si el resultado era 01, `APLAZADO` si era 02). Si se envió dirección
válida, actualiza `DIRECCIONES`. **Cierra la solicitud.**

---

## 4. Reglas por tipo de novedad

### 4.1 Orden de evaluación en el orquestador (`PRC_PROCESAR_NOVEDAD`)

```
0.   Resolver parámetros de ambiente (derivar de SUCURSAL lo que llegue NULL);
     en TS valida MISMO_GRUPO_EMPRESARIAL (NULL -> 'N'; distinto de S/N -> 1012)
1.   Cargar solicitud (SLCTDES_ESTDIOS)              -> 1001 si no existe
1-asg. Asegurabilidad (AC y TS): ya es riesgo?        -> 1027  [BLOQUEA]
1-pol. Póliza especial de origen (solo TS)            -> 1022/1023 [NOTIFICACION]
2.   Verificar resultado de estudio previo           -> 1013 si no tiene
3.   Precondiciones comunes (póliza vigente -> 1003; punto de atención ya viene
     con default '01' del paso 0, el 1002 es solo salvaguarda)
4.   Validación específica por novedad (AC o TS)      -> ver abajo
4-apl. Aplazamiento por 20% en AC                     -> 1020 (02-190)
4-bis. Dirección del inmueble (solo TS)               -> 1014 / 1015
4-ter. Consolidación de aplazamiento TS (20% y/o LMI) -> 1020 / 1021 / 1025
4-quater. Conservación del resultado vigente (solo TS): si pasó TODO y el
      indicador es 'S' o la póliza origen es 999, marca "conserva" -> 1031
5-10. EJECUCIÓN (solo si todo pasó): actualizar solicitud, resultado,
      recibo, verificación, facturación, dirección -> COMMIT
```

### 4.2 Reglas de Ampliación de Canon (AC)

| Orden | Regla | Resultado si falla |
|---|---|---|
| 1 | La solicitud debe existir | 1001 |
| 2 | La solicitud NO debe estar asegurada como riesgo (`RSGOS_VGNTES`) | 1027 |
| 3 | Debe tener resultado de estudio previo | 1013 |
| 4 | Punto de atención: si no llega toma el default `'01'` (no rechaza; el 1002 es solo salvaguarda) | — |
| 5 | La póliza actual debe estar vigente (`V`/`R`/`T`) | 1003 |
| 6 | **El estudio debe estar APROBADO (tipo '01' estricto)** | 1026 |
| 6-bis | **La radicación no debe superar 3 meses** (`SES_FCHA_INGRSO`) | 1018 |
| 7 | No se permite cambiar de póliza en AC | 1004 |
| 8 | El canon es obligatorio (> 0) | 1005 |
| 9 | El incremento (canon+cuota) no debe superar el 20% | 1020 (aplaza 02-190) |
| 10 | Debe existir tarifa de estudio para la base | 1011 |
| 10b | Debe existir IVA configurado para el concepto de estudio `PSE` (`IMPSTOS`) | 9999 (`RN-39`) |
| 11 | La liquidación no puede ser negativa (solo alcanzable con el interruptor en `'N'`) | 1009 |
| — | **Éxito:** resultado DEFINITIVO '01' conservando los subcódigos previos; cierra la solicitud | 0 (OK) |

### 4.3 Reglas de Traslado (TS)

| Orden | Regla | Resultado si falla |
|---|---|---|
| 1 | La solicitud debe existir | 1001 |
| 2 | La solicitud NO debe estar asegurada como riesgo (`RSGOS_VGNTES`) | 1027 |
| 3 | La póliza de origen no debe ser la inmobiliaria 483 | 1022 (NOTIFICACION) |
| 3 | La póliza de origen no debe ser de brokers (1993/1994/1995) | 1023 (NOTIFICACION) |
| 4 | Debe tener resultado de estudio previo | 1013 |
| 5 | Punto de atención: si no llega toma el default `'01'` (1002 solo salvaguarda). La póliza actual debe estar vigente | 1003 |
| 6 | **Regla de aprobación para TS** (sección 4.4): el resultado debe permitir traslado: aprobado '01', o aplazado '02' con subcódigo en {18,59,121,122} | 1017 |
| 7 | La radicación no debe superar 3 meses | 1018 |
| 8 | No debe superar 2 traslados completados (los que vienen de póliza 999 no cuentan) | 1019 |
| 9 | La póliza destino debe indicarse y existir | 1007 |
| 10 | La póliza destino debe estar vigente (`V`/`T`) | 1008 |
| 11 | Incremento (canon+cuota) > 20%: se marca y se evalúa al final (13) | — |
| 12 | Tarifa de estudio para la base / IVA del concepto `PSE` configurado | 1011 / 9999 (`RN-39`) |
| 12b | La liquidación no puede ser negativa (solo alcanzable con el interruptor en `'N'`) | 1009 |
| 13 | Dirección (si llega): formato válido / ciudad existente | 1014 / 1015 |
| 14 | Solo 20% | 1020 (aplaza 02-190) |
| 14b | Solo límite de indemnización (LMI > 0) | 1021 (aplaza 02-191) |
| 14c | 20% **y** LMI a la vez | 1025 (aplaza 02-190 + 02-191) |
| — | **Éxito (indicador `'N'` y origen distinta de 999):** el traslado SE EJECUTA; resultado DEFINITIVO 02-189 más los subcódigos 02 permitidos conservados; estado de salida APLAZADO | 1024 |
| — | **Éxito con conservación (indicador `'S'` u origen 999):** el traslado SE EJECUTA y el resultado vigente se copia tal cual; estado APROBADO si era 01, APLAZADO si era 02 | 1031 |

> En los aplazamientos 14, 14b y 14c el resultado nuevo conserva además los subcódigos 02
> permitidos del resultado anterior (sección 4.5).

### 4.4 Regla de aprobación para TS (`PRC_VALIDAR_APROBADA`)

Esta es la regla que decide si una solicitud **puede ser trasladada** según el resultado de
su estudio. Se evalúa en la validación específica de TS, después de verificar que existe un
resultado previo (1013) y antes de la regla de radicación (1018). **Solo aplica a TS.** La
Ampliación de Canon tiene su propia regla, más estricta (1026: exige aprobado '01').

**Cómo se evalúa:**

1. Toma la **última fecha** de resultado de la solicitud en `RSLTDO_ESTDIO`
   (`MAX(RET_FCHA_RSLTDO)`). Si no existe resultado, no duplica el error: ya lo cubre 1013.
2. Lee **todos** los subcódigos registrados en esa fecha (una solicitud puede tener varios,
   por ejemplo 02 con 121 y 190) y los cruza con el catálogo `CDGOS_RSLTDS` de la sucursal
   **2501**, que da el tipo de cada subcódigo (`'01'` aprobado, `'02'` aplazado).
3. Cuenta dos cosas: los subcódigos de tipo `'01'` y los subcódigos de tipo `'02'` cuyo
   código está en la lista **18, 59, 121, 122** (`C_SUBCDGS_APLAZ_TS`).
4. **Permite** el traslado si hay **al menos uno** de los dos. Si no hay ninguno, rechaza con
   **1017**, `REGLA='RN-APR'`, categoría `CONFLICTO` (HTTP 409).

**Lista de subcódigos 02 que permiten el traslado:**

| Subcódigo | Origen del permiso |
|---|---|
| 18 | Confirmación de límite con la nueva inmobiliaria |
| 59 | Confirmación de límite con la nueva inmobiliaria |
| 121 | Confirmación de límite con la nueva inmobiliaria |
| 122 | Confirmación de límite con la nueva inmobiliaria |

El subcódigo 61 **ya no forma parte de la lista**: un resultado 02 cuyo único subcódigo
permitido era el 61 se rechaza con 1017 (caso de prueba 24).

**Ejemplos:**

| Último resultado de la solicitud | Subcódigos en la última fecha | Resultado de la regla |
|---|---|---|
| 01 aprobado | 01 + 70 | Permite (hay un '01') |
| 02 aplazado | 02-61 solamente | **Rechaza 1017** (el 61 no está en la lista) |
| 02 aplazado | 02-121 | Permite (121 está en la lista) |
| 02 aplazado | 02-18 + 02-190 | Permite (18 está en la lista; el 190 no la invalida) |
| 02 aplazado | 02-190 solamente | Rechaza 1017 (190 no está en la lista) |
| 02 aplazado | 02-61 + 02-122 | Permite (basta un subcódigo de la lista) |

**Notas:**

- Es una regla de **todo o nada sobre la existencia**: no exige que todos los subcódigos
  estén en la lista, solo que haya uno aprobado o uno permitido.
- Los subcódigos permitidos que habilitaron el traslado **no se pierden** en los resultados
  que el traslado asigna después (sección 4.5).
- Si el catálogo no se puede consultar para esos subcódigos, la regla los toma como no
  clasificados y rechaza con 1017.

### 4.5 Asignación del resultado del TS

Cuando el traslado termina (ejecutado o aplazado) el paquete registra un resultado definitivo
por arrendatario. Esta sección define **qué código y qué subcódigos** quedan grabados.

#### 4.5.1 Persistencia de los subcódigos 02 permitidos

Si el último resultado del arrendatario es 02 y contiene subcódigos de la lista permitida
(18, 59, 121, 122), esos subcódigos **se conservan, con su observación original, en el
resultado nuevo** que asigna el TS. Reglas:

- Aplica a todos los resultados de TS que asignan subcódigos propios: **1020, 1021, 1025 y
  1024**. Los permitidos se **agregan** a los subcódigos nuevos (189, 190, 191); no los
  reemplazan.
- **No se duplican:** si el subcódigo ya viene entre los nuevos, se graba una sola vez.
- **No se arrastran los subcódigos 01** a un resultado 02 (excepto en 1031, que copia todo).
- Los subcódigos 02 que no están en la lista permitida (por ejemplo el 190 de un aplazamiento
  anterior) tampoco se arrastran.
- Se leen del último resultado **antes** de eliminar el resultado anterior.
- Solo en TS; la Ampliación de Canon no los arrastra.

#### 4.5.2 Conservación del resultado vigente (código 1031)

Un traslado que pasa **todas** las validaciones (aprobación, radicación, traslados, póliza
destino, tarifa, dirección, 20 % y límite de indemnización) conserva el resultado vigente
cuando se cumple **cualquiera** de estas condiciones:

- `MISMO_GRUPO_EMPRESARIAL = 'S'`, o
- la póliza **origen** es la 999 (`C_POLIZA_DEFAULT`), aunque el indicador sea `'N'`.

El traslado se ejecuta (póliza, estudio, descuento, recibo si aplica, dirección) y el nuevo
resultado definitivo es una **copia de todos los códigos y subcódigos** del último resultado
de cada arrendatario, con sus observaciones. Se responde **1031**, categoría `OK`
(HTTP 200), regla `RN-TS-GRP`, y el estado depende del resultado conservado:

| Resultado vigente | Estado de salida |
|---|---|
| 01 (aprobado) | `APROBADO` |
| 02 (aplazado con subcódigo permitido) | `APLAZADO` |

El tipo (01/02) se determina con el resultado del arrendatario principal de la solicitud.

#### 4.5.3 Prevalencia de las validaciones

El orden de decisión es fijo y las validaciones más restrictivas **prevalecen**:

1. Cualquier **rechazo** (1007, 1008, 1011, 1014, 1017, 1018, 1019, ...) termina el proceso
   sin ejecutar nada; el indicador no lo evita.
2. Si no hay rechazo pero se supera el **20 %** y/o hay **límite de indemnización**, el
   traslado **no se ejecuta** y se aplaza con 1020 / 1021 / 1025, aunque el indicador sea `'S'`
   o la póliza origen sea 999. Esos aplazamientos conservan los subcódigos 02 permitidos
   (4.5.1) pero no el resultado 01 ni se convierten en 1031.
3. Solo si pasó todo, se decide entre **1031** (indicador `'S'` u origen 999) y **1024**
   (resto de los casos).

#### 4.5.4 Tabla escenario → código → estado → resultado grabado

| Escenario del TS (después de pasar la regla de aprobación) | Código | Estado | Resultado grabado en `RSLTDO_ESTDIO` |
|---|---|---|---|
| Supera 20 % (cualquier indicador / origen) | 1020 | APLAZADO | 02 + 190 + permitidos del resultado anterior |
| Límite de indemnización > 0 | 1021 | APLAZADO | 02 + 191 + permitidos |
| 20 % **y** límite de indemnización | 1025 | APLAZADO | 02 + 190 + 191 + permitidos |
| Pasa todo, indicador `'N'`, origen distinta de 999 | 1024 | APLAZADO | 02 + 189 + permitidos |
| Pasa todo, indicador `'S'` u origen 999, vigente 01 | 1031 | APROBADO | Copia exacta del resultado 01 (todos sus códigos y subcódigos) |
| Pasa todo, indicador `'S'` u origen 999, vigente 02 con permitido | 1031 | APLAZADO | Copia exacta del resultado 02 (todos sus subcódigos) |

**Ejemplos (casos de prueba del script `test_PKG_NVDDES_SLCTDES.sql`):**

| Caso | Situación | Resultado esperado |
|---|---|---|
| 17B | TS sobre solicitud 02 con subcódigo permitido (121), indicador `'N'` | 1024: 02 + 189 + 121; los demás subcódigos no se arrastran |
| 24 | 02 con 61 y 64 (el 61 era el único que habilitaba) | Rechazo 1017 (`RN-APR`); no consume la solicitud |
| 25 | 02 + 18 + 64, indicador `'N'` | 1024: 02 + 189 + 18; el 64 no se arrastra |
| 26 | 02 con 121 y 18 (más otros no permitidos), indicador `'N'` | 1024: 02 + 189 + 121 + 18; el 61 y los demás no quedan |
| 27 | Vigente 01 + 70, indicador `'S'` | 1031 APROBADO: copia 01 + 70, sin 189 |
| 28 | Vigente 02 + 121 + 64 + 80, indicador `'S'` | 1031 APLAZADO: copia todos los subcódigos, incluidos 64 y 80; sin 189 |
| 29 | Póliza origen 999, indicador `'N'`, vigente 01 | 1031 APROBADO |
| 30 | 02 + 18, supera 20 %, indicador `'S'` | 1020: 190 + 18 |
| 31 | 02 + 18, límite de indemnización | 1021: 191 + 18 |
| 31B | 02 + 121, 20 % y límite de indemnización | 1025: 190 + 191 + 121 |
| 32 | AC con indicador `'S'` | El indicador se ignora; resultado normal de AC |
| 33 | TS con indicador `'X'` | Rechazo 1012 (`RN-GRP`) |

---

## 5. Códigos de resultado por escenario y novedad

### 5.1 Catálogo completo

| Código | HTTP | Categoría | Regla | Aplica | Significado |
|---|---|---|---|---|---|
| 0 | 200/201 | OK | — | AC/TS | Operación ejecutada correctamente (AC exitosa) |
| 1001 | 404 | NO_ENCONTRADO | — | AC/TS | La solicitud no existe |
| 1002 | 400 | VALIDACION | RN-02 | AC/TS | Punto de atención nulo. **Salvaguarda: no se emite en uso normal** (el paso 0 aplica el default `'01'`) |
| 1003 | 409 | CONFLICTO | RN-03 | AC/TS | Póliza (origen) no vigente o no encontrada |
| 1004 | 400 | VALIDACION | AC | AC | AC no permite cambiar de póliza |
| 1005 | 400 | VALIDACION | RN-06/07 | AC | Canon inválido (obligatorio en AC) |
| 1007 | 400 | VALIDACION | RN-16 | TS | Póliza destino no indicada / no existe |
| 1008 | 409 | CONFLICTO | RN-17 | TS | Póliza destino no vigente |
| 1009 | 422 | VALIDACION | RN-41 | AC/TS | Liquidación negativa |
| 1010 | 409 | CONFLICTO | — | AC/TS | Sin arrendatarios para generar resultado |
| 1011 | 409 | CONFLICTO | RN-39 | AC/TS | No existe tarifa de estudio para la base |
| 1012 | 400 | VALIDACION | — / RN-GRP | AC/TS/Consulta | Entrada inválida: tipo de novedad no soportado; sin conversión Tronador para la sucursal (AC/TS); `MISMO_GRUPO_EMPRESARIAL` distinto de `S`/`N` (TS, `REGLA='RN-GRP'`); número de póliza nulo o ≤ 0 (consulta) |
| 1013 | 409 | CONFLICTO | — | AC/TS | Solicitud sin resultado de estudio |
| 1014 | 400 | VALIDACION | — | TS | Dirección con formato inválido |
| 1015 | 400 | VALIDACION | — | TS | Ciudad (división política) inexistente |
| 1017 | 409 | CONFLICTO | RN-APR | TS | Resultado no permite traslado |
| 1018 | 409 | CONFLICTO | RN-RAD | AC y TS | Radicación > 3 meses (el mensaje nombra «la ampliacion de canon» o «el traslado» según la novedad) |
| 1019 | 409 | CONFLICTO | RN-TRA | TS | Supera 2 traslados |
| 1020 | 409 | CONFLICTO | RN-20 | AC/TS | **Aplazado:** incremento > 20% → 02-190 (en TS, más los subcódigos 02 permitidos conservados) |
| 1021 | 409 | CONFLICTO | RN-LMI | TS | **Aplazado:** límite de indemnización → 02-191 (más los subcódigos 02 permitidos conservados) |
| 1022 | 409 | NOTIFICACION | RN-INM | TS | Póliza origen inmobiliaria 483 (notificar) |
| 1023 | 409 | NOTIFICACION | RN-BRK | TS | Póliza origen brokers (notificar) |
| 1024 | 200 | OK (estado APLAZADO) | RN-TS-OK | TS | **Traslado EXITOSO** ejecutado → 02-189 (más los subcódigos 02 permitidos conservados). Es un éxito: categoría `OK`, el estado indica que el resultado quedó aplazado-viable. Con indicador `'N'` y origen distinta de 999 |
| 1025 | 409 | CONFLICTO | RN-20-LMI | TS | **Aplazado combinado:** 20% + LMI → 02-190 + 02-191 (más los subcódigos 02 permitidos conservados) |
| 1026 | 409 | CONFLICTO | RN-AC-APR | AC | AC requiere estudio aprobado (tipo '01') |
| 1027 | 409 | CONFLICTO | RN-ASG | AC/TS | Solicitud ya asegurada como riesgo |
| 1028 | 404 | NO_ENCONTRADO | — | Consulta | La póliza no existe (consulta de inmobiliaria) |
| 1029 | 404 | NO_ENCONTRADO | — | Consulta | La póliza colectiva no tiene inmobiliaria con nombre registrado |
| 1030 | 400 | VALIDACION | — | Consulta | La póliza existe pero no es colectiva |
| 1031 | 200 | OK (estado APROBADO o APLAZADO) | RN-TS-GRP | TS | **Traslado EXITOSO que conserva el resultado vigente** (indicador `MISMO_GRUPO_EMPRESARIAL='S'` o póliza origen 999). Estado `APROBADO` si el resultado conservado es 01; `APLAZADO` si es 02 |
| 2001 | 503 | DEPENDENCIA | RN-01 | AC/TS | Tronador no disponible (solo si hay cobro) |
| 3001 | 500 | INTERNO | — | AC/TS | Recibo inconsistente (solo si hay cobro) |
| 9999 | 500 | INTERNO | — / RN-39 | AC/TS/Consulta | Error interno no controlado. Con `REGLA='RN-39'`: no existe IVA configurado en `IMPSTOS` para el concepto de estudio `PSE` |

### 5.2 Desenlaces de éxito y aplazamiento (resultado en BD)

| Escenario | Código | Estado | Subcódigo(s) en RSLTDO_ESTDIO | Cierra solicitud |
|---|---|---|---|---|
| AC exitosa | 0 | OK | '01' + subcódigos previos (conservados) | Sí (marca 'D') |
| TS exitoso (indicador `'N'`, origen ≠ 999) | 1024 | APLAZADO | 02 + 189 + permitidos conservados | Sí (marca 'D') |
| TS exitoso con conservación, vigente 01 (indicador `'S'` u origen 999) | 1031 | APROBADO | Copia de todos los códigos/subcódigos del 01 vigente | Sí (marca 'D') |
| TS exitoso con conservación, vigente 02 (indicador `'S'` u origen 999) | 1031 | APLAZADO | Copia de todos los códigos/subcódigos del 02 vigente | Sí (marca 'D') |
| Aplazado 20% (AC) | 1020 | APLAZADO | 02 + 190 | Sí (marca 'D') |
| Aplazado 20% (TS) | 1020 | APLAZADO | 02 + 190 + permitidos conservados | Sí (marca 'D') |
| Aplazado LMI (TS) | 1021 | APLAZADO | 02 + 191 + permitidos conservados | Sí (marca 'D') |
| Aplazado 20% + LMI (TS) | 1025 | APLAZADO | 02 + 190 + 191 + permitidos conservados | Sí (marca 'D') |

> **Permitidos conservados:** subcódigos 02 de la lista 18/59/121/122 que tenía el último
> resultado; se agregan sin duplicar y con su observación original (sección 4.5).

> Todos los aplazamientos y los éxitos registran el resultado **por cada arrendatario
> vigente** del estudio, replicando el patrón del proceso automático ANALISIS_WEB:
> reestudio ('RE' + provisional 'P') → marcar 'D' (analista '999') → DELETE del
> resultado anterior → INSERT del nuevo. Marcar 'D' cierra la solicitud.

### 5.3 Catálogo total de respuesta por escenario

Cada fila es un escenario concreto: qué entrada lo dispara y qué devuelve el paquete
(código, estado, categoría, regla). Ordenado por el momento del flujo en que se resuelve.

#### 5.3.1 Escenarios comunes (AC y TS)

| # | Escenario (entrada que lo dispara) | Código | Estado | Categoría | Regla |
|---|---|---|---|---|---|
| 1 | Solicitud inexistente | 1001 | ERROR | NO_ENCONTRADO | — |
| 2 | Tipo de novedad no soportado (ej. 'XX' en `PRC_EJECUTAR_NOVEDAD`) | 1012 | ERROR | VALIDACION | — |
| 3 | Solicitud ya asegurada como riesgo (`RSGOS_VGNTES`) | 1027 | ERROR | CONFLICTO | RN-ASG |
| 4 | Solicitud sin resultado de estudio previo | 1013 | ERROR | CONFLICTO | — |
| 5 | Punto de atención sin informar → **no es un error**: procede con el default `'01'` (1002 solo existe como salvaguarda, no alcanzable por la entrada) | 0 / continúa | — | — | — |
| 6 | Póliza actual (origen) no vigente | 1003 | ERROR | CONFLICTO | RN-03 |
| 7 | Base del canon sin tarifa de estudio (hueco 27–200k) | 1011 | ERROR | CONFLICTO | RN-39 |
| 8 | Liquidación resultante negativa | 1009 | ERROR | VALIDACION | RN-41 |
| 9 | Solicitud sin arrendatarios para el resultado | 1010 | ERROR | CONFLICTO | — |
| 10 | Conexión Tronador caída (solo si hay cobro, liquidación > 0) | 2001 | ERROR | DEPENDENCIA | RN-01 |
| 11 | Recibo generado inconsistente (sin detalle/conceptos) | 3001 | ERROR | INTERNO | — |
| 12 | Excepción no controlada (cualquier error inesperado) | 9999 | ERROR | INTERNO | — |
| 13 | Sin IVA configurado en `IMPSTOS` para el concepto de estudio `PSE` | 9999 | ERROR | INTERNO | RN-39 |

#### 5.3.2 Escenarios de Ampliación de Canon (AC)

| # | Escenario | Código | Estado | Categoría | Regla |
|---|---|---|---|---|---|
| A1 | AC exitosa (todo pasa) → definitivo '01' conservando subcódigos | 0 | OK | OK | — |
| A2 | Estudio NO aprobado (último resultado no es tipo '01') | 1026 | ERROR | CONFLICTO | RN-AC-APR |
| A3 | Intenta cambiar de póliza (`POLIZA_DESTINO` ≠ actual) | 1004 | ERROR | VALIDACION | AC |
| A4 | Canon 0/nulo (obligatorio en AC) | 1005 | ERROR | VALIDACION | RN-06 |
| A5 | Incremento (canon+cuota) > 20% → aplaza 02-190 | 1020 | APLAZADO | CONFLICTO | RN-20 |
| A6 | Radicación > 3 meses | 1018 | ERROR | CONFLICTO | RN-RAD |

#### 5.3.3 Escenarios de Traslado (TS)

| # | Escenario | Código | Estado | Categoría | Regla |
|---|---|---|---|---|---|
| T1 | TS exitoso (todo pasa, indicador `'N'`, origen ≠ 999) → ejecuta y deja 02-189 + permitidos | 1024 | APLAZADO | OK | RN-TS-OK |
| T1b | TS exitoso (todo pasa) con indicador `'S'` u origen 999, vigente 01 → ejecuta y conserva el resultado | 1031 | APROBADO | OK | RN-TS-GRP |
| T1c | TS exitoso (todo pasa) con indicador `'S'` u origen 999, vigente 02 permitido → ejecuta y conserva el resultado | 1031 | APLAZADO | OK | RN-TS-GRP |
| T1d | `MISMO_GRUPO_EMPRESARIAL` distinto de `S`/`N` | 1012 | ERROR | VALIDACION | RN-GRP |
| T2 | Póliza origen = inmobiliaria 483 (notificar) | 1022 | ERROR | NOTIFICACION | RN-INM |
| T3 | Póliza origen = broker (1993/1994/1995) (notificar) | 1023 | ERROR | NOTIFICACION | RN-BRK |
| T4 | Resultado no permite traslado (no '01' ni '02' con 18/59/121/122; p. ej. 02-61 solamente) | 1017 | ERROR | CONFLICTO | RN-APR |
| T5 | Radicación > 3 meses | 1018 | ERROR | CONFLICTO | RN-RAD |
| T6 | Ya tiene 2 traslados (excluye origen 999) | 1019 | ERROR | CONFLICTO | RN-TRA |
| T7 | Póliza destino no indicada / no existe | 1007 | ERROR | VALIDACION | RN-16 |
| T8 | Póliza destino no vigente (estado ≠ V/T) | 1008 | ERROR | CONFLICTO | RN-17 |
| T9 | Dirección con formato inválido (si se envía) | 1014 | ERROR | VALIDACION | — |
| T10 | Ciudad (división política) inexistente (si se envía) | 1015 | ERROR | VALIDACION | — |
| T11 | Incremento (canon+cuota) > 20% → aplaza 02-190 | 1020 | APLAZADO | CONFLICTO | RN-20 |
| T12 | Límite de indemnización > 0 → aplaza 02-191 | 1021 | APLAZADO | CONFLICTO | RN-LMI |
| T13 | Incremento > 20% **y** LMI > 0 → aplaza combinado 02-190 + 02-191 | 1025 | APLAZADO | CONFLICTO | RN-20-LMI |

> **Orden importa:** en TS, la primera regla que falla es la que se devuelve. Para reproducir
> un escenario "tardío" (T7–T13), la solicitud debe pasar primero asegurabilidad (T/1027),
> póliza especial (T2/T3), resultado (1013), aprobación (T4), vigencia (T5) y límite (T6).

---

## 6. Inventario de reglas: migradas de la forma vs. agregadas

Leyenda: **[FORMA]** = replicada de `ARGSTROADCNAL_M`. **[NUEVA]** = agregada
deliberadamente en el paquete, no existe en la forma legacy.

### 6.1 Reglas de Ampliación de Canon

| Regla | Código | Origen | Nota |
|---|---|---|---|
| Solicitud existe | 1001 | [FORMA] | Carga de la solicitud |
| Punto de atención: default `'01'` si no llega | — | [FORMA]* | *La forma lo exigía (KEY-COMMIT, error si nulo). El paquete lo completa con `'01'`; el 1002 queda como salvaguarda |
| Póliza actual vigente | 1003 | [FORMA] | KEY-COMMIT |
| No cambiar de póliza en AC | 1004 | [FORMA] | Rama AC |
| Canon obligatorio | 1005 | [FORMA] | Validación de canon |
| Resultado de estudio previo | 1013 | [FORMA] | VERIFICAR_RESULTADO |
| Tarifa de estudio existe | 1011 | [FORMA] | CALCULAR_ESTUDIOS (RN-39) |
| Liquidación no negativa | 1009 | [FORMA]* | SUMATOTAL (RN-41). *Con descuento `DES` mayor al estudio la forma no cobra y deja saldo a favor; el paquete rechaza (ver sección 13) |
| Base = canon+cuota si cuota ≥ 50% | — | [FORMA] | RN-38 (cálculo de estudio) |
| Estudio = tarifa + IVA del concepto `PSE` (`IMPSTOS`) | — | [FORMA] | CALCULAR_ESTUDIOS + GenControl (sección 10) |
| Descuento `DES` = estudio para no cobrar | — | [FORMA]* | *En la forma lo digita el usuario; el paquete lo aplica cuando `C_DESCONTAR_LIQUIDACION='S'` |
| Incremento > 20% → aplaza 02-190 | 1020 | [FORMA]* | *La forma rechaza; el paquete aplaza con resultado definitivo |
| **Estudio debe estar aprobado (01)** | 1026 | **[NUEVA]** | La forma no valida tipo de resultado en AC |
| **Radicación ≤ 3 meses** | 1018 | **[NUEVA]** | Vigencia de la solicitud (misma regla que TS) |
| **No asegurada como riesgo** | 1027 | **[NUEVA]** | La forma solo advertía (informativo); aquí bloquea |
| **Resultado definitivo '01' al éxito** | 0 | **[NUEVA]** | La forma dejaba provisional; aquí definitivo conservando subcódigos |

### 6.2 Reglas de Traslado

| Regla | Código | Origen | Nota |
|---|---|---|---|
| Solicitud existe | 1001 | [FORMA] | — |
| Punto de atención: default `'01'` si no llega | — | [FORMA]* | *La forma lo exigía; el paquete lo completa con `'01'`. El 1002 queda como salvaguarda |
| Póliza actual vigente | 1003 | [FORMA] | — |
| Resultado de estudio previo | 1013 | [FORMA] | — |
| Póliza destino indicada / existe | 1007 | [FORMA] | RN-16 |
| Póliza destino vigente (V/T) | 1008 | [FORMA] | RN-17 |
| Tarifa de estudio existe | 1011 | [FORMA] | RN-39 |
| Liquidación no negativa | 1009 | [FORMA]* | RN-41. *Ver nota de AC y sección 13 |
| Estudio = tarifa + IVA del concepto `PSE` (`IMPSTOS`) | — | [FORMA] | CALCULAR_ESTUDIOS + GenControl (sección 10) |
| Descuento `DES` = estudio para no cobrar | — | [FORMA]* | *En la forma lo digita el usuario; el paquete lo aplica cuando `C_DESCONTAR_LIQUIDACION='S'` |
| Canon opcional (conserva vigente) | — | [FORMA] | TS permite canon nulo |
| Incremento > 20% → aplaza 02-190 | 1020 | [FORMA]* | *La forma rechaza; el paquete aplaza con resultado definitivo |
| Dirección: formato / ciudad | 1014 / 1015 | [FORMA] | WVI de DI_DIRECCION |
| **Resultado aprobado para trasladar** | 1017 | **[NUEVA]** | Aprobado '01' o aplazado permitido |
| **Radicación ≤ 3 meses** | 1018 | **[NUEVA]** | Vigencia de la solicitud |
| **Máximo 2 traslados** | 1019 | **[NUEVA]** | Excluye origen 999 |
| **Límite de indemnización → 02-191** | 1021 | **[NUEVA]** | Aplaza si LMI > 0 |
| **Aplazamiento combinado 20% + LMI** | 1025 | **[NUEVA]** | 02-190 + 02-191 |
| **Póliza origen inmobiliaria 483** | 1022 | **[NUEVA]** | Notificación |
| **Póliza origen brokers** | 1023 | **[NUEVA]** | Notificación |
| **No asegurada como riesgo** | 1027 | **[NUEVA]** | Bloqueo (la forma solo advertía) |
| **Traslado exitoso → 02-189** | 1024 | **[NUEVA]** | Resultado definitivo aplazado; estado APLAZADO |
| **Lista de aplazados que permiten TS = 18, 59, 121, 122** | 1017 | **[NUEVA]** | Regla de aprobación para TS (sección 4.4); el subcódigo 61 ya no está en la lista |
| **Indicador `MISMO_GRUPO_EMPRESARIAL` (S/N)** | 1012 | **[NUEVA]** | Solo TS; NULL = `'N'`; otro valor se rechaza (`RN-GRP`) |
| **Conservación del resultado vigente con `'S'` u origen 999** | 1031 | **[NUEVA]** | Copia todos los códigos/subcódigos; APROBADO si 01, APLAZADO si 02 (`RN-TS-GRP`) |
| **Persistencia de subcódigos 02 permitidos** | 1020 / 1021 / 1025 / 1024 | **[NUEVA]** | Se agregan a 190 / 191 / 190+191 / 189 sin duplicar; no se arrastran los 01 |
| **Prevalencia 20 % / LMI sobre la conservación** | 1020 / 1021 / 1025 | **[NUEVA]** | Si hay 20 % o LMI el traslado se aplaza aunque el indicador sea `'S'` u origen 999 |

---

## 7. Diagramas end-to-end

### 7.1 Ampliación de Canon (AC)

```mermaid
flowchart TD
    A[PRC_AMPLIACION_CANON] --> B[Resolver ambiente de SUCURSAL]
    B --> C[Cargar solicitud]
    C -->|no existe| E1[1001 NO_ENCONTRADO]
    C --> D{Ya asegurada en RSGOS_VGNTES?}
    D -->|si| E2[1027 CONFLICTO]
    D -->|no| F[Verificar resultado previo]
    F -->|sin resultado| E3[1013 CONFLICTO]
    F --> G[Precondicion: poliza vigente - punto atencion ya tiene default 01]
    G -->|falla| E4[1003]
    G --> H{Estudio aprobado tipo 01?}
    H -->|no| E5[1026 CONFLICTO]
    H --> H2{Radicacion <= 3 meses?}
    H2 -->|no| E5b[1018 CONFLICTO]
    H2 --> I{Intenta cambiar poliza?}
    I -->|si| E6[1004 VALIDACION]
    I --> J{Canon > 0?}
    J -->|no| E7[1005 VALIDACION]
    J --> L{Incremento > 20%?}
    L -->|si| M[Aplaza 02-190 + COMMIT]
    M --> R1[1020 APLAZADO]
    L -->|no| K[Calcular estudio: tarifa + IVA PSE]
    K -->|sin tarifa| E8[1011 CONFLICTO]
    K --> K2[Liquidacion: descuento DES = estudio si interruptor S]
    K2 --> N[EJECUTAR: UPDATE solicitud - estudio y descuento acumulados]
    N --> O[Resultado DEFINITIVO 01 conservando subcodigos + marca D]
    O --> P[Recibo / facturacion si aplica]
    P --> Q[COMMIT]
    Q --> R2[0 OK - solicitud cerrada]
```

### 7.2 Traslado (TS)

```mermaid
flowchart TD
    A[PRC_TRASLADO] --> B[Resolver ambiente]
    B --> C[Cargar solicitud]
    C -->|no existe| E1[1001]
    C --> D{Ya asegurada?}
    D -->|si| E2[1027]
    D -->|no| P1{Poliza origen 483 / brokers?}
    P1 -->|483| N1[1022 NOTIFICACION]
    P1 -->|broker| N2[1023 NOTIFICACION]
    P1 -->|no| F[Verificar resultado previo]
    F -->|sin resultado| E3[1013]
    F --> G[Precondicion: poliza vigente - punto atencion ya tiene default 01]
    G -->|falla| E4[1003]
    G --> H{Resultado permite traslado? 01 o 02 permitido}
    H -->|no| E5[1017]
    H --> I{Radicacion <= 3 meses?}
    I -->|no| E6[1018]
    I --> J{<= 2 traslados?}
    J -->|no| E7[1019]
    J --> K{Poliza destino existe y vigente?}
    K -->|no existe| E8[1007]
    K -->|no vigente| E9[1008]
    K --> T{Tarifa de estudio e IVA PSE configurados?}
    T -->|sin tarifa| E11[1011]
    T -->|sin IVA| E12[9999 RN-39]
    T --> L{Direccion valida? si llega}
    L -->|no| E10[1014 / 1015]
    L --> M{Incremento > 20% detectado?}
    M --> N{LMI > 0?}
    N -->|20% y LMI| AP3["1025 -> 02-190 + 02-191 + permitidos"]
    N -->|solo LMI| AP2["1021 -> 02-191 + permitidos"]
    M -->|solo 20%| AP1["1020 -> 02-190 + permitidos"]
    M -->|ninguno| EX["EJECUTAR traslado: UPDATE poliza, estudio y descuento; recibo solo si liquidacion >= 1"]
    EX --> G{"Indicador S u origen 999?"}
    G -->|si| RC["1031: copia del vigente. APROBADO (01) o APLAZADO (02)"]
    G -->|no| R["1024: 02-189 + permitidos. APLAZADO"]```

Los tres aplazamientos (20 %, LMI, ambos) prevalecen sobre la conservación: aunque el
indicador sea `'S'` o la póliza origen sea 999, el traslado no se ejecuta y se aplaza. El
detalle de qué subcódigos quedan grabados está en la sección 4.5.

#### 7.2.1 Asignación del resultado del TS (detalle)

```mermaid
flowchart TD
    A["TS validado: regla de aprobacion 01 o 02 con 18/59/121/122"] --> B{"Supera 20% o hay LMI?"}
    B -->|"20%"| C["1020: 02-190 + permitidos"]
    B -->|"LMI"| D["1021: 02-191 + permitidos"]
    B -->|"20% y LMI"| E["1025: 02-190 + 02-191 + permitidos"]
    B -->|"no"| F{"Indicador S u origen 999?"}
    F -->|"si"| G["1031: copia del vigente. 01 -> APROBADO, 02 -> APLAZADO"]
    F -->|"no"| H["1024: 02-189 + permitidos. APLAZADO"]
```

### 7.3 Patrón de resultado definitivo (común a aplazamientos y éxitos)

```mermaid
flowchart LR
    A[Reestudio: auditoria + SES_TPO_SLCTUD=RE + provisional P] --> B[Por cada arrendatario vigente]
    B --> C[Marcar provisional como D, analista 999]
    C --> D[DELETE resultado anterior en RSLTDO_ESTDIO]
    D --> E[INSERT cabecera 02/01 + subcodigos]
    E --> F[COMMIT - solicitud CERRADA]
```

---

## 8. Dependencias de sistemas externos

### 8.1 Tronador (tesorería) — vía DB Link

- **Qué se usa:** `PK_INTER_TESO_SAI_INT` (NUEVO_DOCU, TOTAL_CONCEPTO, DET_CONCEPTO,
  CERRAR_LIQUIDACION) y `VALIDA_CONTRON` para verificar conexión.
- **Cuándo se invoca:** solo cuando hay **cobro** (liquidación > 0). La verificación
  de conexión (`PRC_VALIDAR_CONEXION_TRONADOR`) es **condicional al cobro**: ocurre
  dentro de `PRC_GENERAR_RECIBO`, no al inicio.
- **Resultado si no hay conexión:** código **2001** (HTTP 503, categoría DEPENDENCIA).
  La transacción hace ROLLBACK.
- **Importante — interruptor de cobro (`C_DESCONTAR_LIQUIDACION`):** valor `'S'`. Con
  este valor la novedad aplica un descuento `DES` igual al estudio, la liquidación es 0 y
  **no se genera recibo ni se invoca Tronador** (sección 10). Con `'N'` se cobra la
  liquidación y se activa la dependencia de Tronador (sección 13).
- **Excepción Oracle manejada:** `ORA-03114` (DB Link caído) → mapeada a 2001.

### 8.2 Terceros (`PK_TERCEROS`)

- **`PK_TERCEROS.F_NOMBRES`:** nombre del tomador de la póliza (texto "ADMINISTRADO POR"
  del recibo; falla controlada → NULL, no bloquea) y nombre de la inmobiliaria cuando el
  tomador no está en `V_JURIDICOS` (consulta de inmobiliaria, sección 11). Internamente
  usa `PKG_API.PRC_RETORNA_NOMBRES`, que escribe en BD: **no funciona en una sesión de
  solo lectura** (`ORA-01456`).
- **`PK_TERCEROS.PRC_VALIDAR_DIRECCION`:** valida/estandariza la dirección del
  inmueble (solo TS). Si el estándar sale NULL → código 1014. Mensaje real del
  validador, p. ej. "Dirección Urbana No Cumple Estandarización".

### 8.3 Otras dependencias de datos

| Objeto | Uso |
|---|---|
| `CNVRSION_TRNDOR` | Deriva CIA_TRO / AGENCIA_TRO desde cia INVESA + sucursal + 'RAR' |
| `PRMTROS` (módulo 6) | Deriva OFICINA (cód 2) y CIUDAD (cód 3) principales |
| `CG_REF_CODES` | Concepto de tesorería (CONCEP_TESORERIA) y secuencia de recibos (SECUENCIA) |
| `VLRES_ESTDIO_INVSA` | Tarifa de estudio por rango de la base: indicador (`S` porcentaje / `N` valor fijo) y valor — RN-39. La columna `VEI_PRCNTJE_IVA` **no se usa** (la forma tampoco) |
| `IMPSTOS` + `CNCPTOS_IMPSTOS` + `CNCPTOS_RCDOS` | IVA del estudio: tasa `IMP_TASA / IMP_CADA` del impuesto `IVA` del concepto `PSE`, compañía `CIA_INVSA` (sección 10.2) |
| `CDGOS_RSLTDS` (suc 2501) | Catálogo de subcódigos de resultado; valida tipo '01'/'02' |
| `RSGOS_VGNTES` | Asegurabilidad: si la solicitud ya está como riesgo (RN-ASG, 1027) |
| `RSLTDO_ESTDIO` / `RSLTDOS_ARRNDTRIOS` | Resultados de estudio por arrendatario |
| `PKG_OPERACION.FUN_VALOR_IVA` | IVA del **recibo** (separa base e IVA del valor cobrado). No interviene en el cálculo del estudio |
| `NUMERACIONR.TRAE_SECUENCIA` | Numeración del recibo de caja |
| `PLZAS` + `V_JURIDICOS` | Consulta de inmobiliaria: tomador de la póliza colectiva y su razón social (sección 11) |
| `SLCTDES_ESTDIOS` / `ARRNDTRIOS` / `AUDTRIAS_SLCTDES` | Solicitud (UPDATE), arrendatarios vigentes (resultados por arrendatario) y auditoría (reestudio y conteo de traslados) |
| `ANLSTAS` / `UNDDES` / `ASIGNAR_ANALISTA_UNIDAD` | Reasignación del analista según la unidad del usuario y el canon nuevo; no bloquea si falla |
| `DIRECCIONES` + sinónimo público `DIVISION_POLITICAS` | Dirección del inmueble (solo TS): validación de la ciudad por `CODIGO_CODAZZI` y persistencia |
| `RCBOS_CJA`, `DTLLES_RCBOS_CJA`, `CNCPTOS_DTLLE_RCBOS`, `RLCION_RCBOS_CJA`, `VALIDA_CONTRON` | Recibo de caja y verificación de conexión con Tronador; solo con cobro (sección 13) |
| `PRMTRS_FCTRCN` / `NOTAS_CREDITO_CREAR` / `SEQ_NC_IND` | Nota crédito por concepto `MPV`; solo con cobro |
| `FCTRCION_SLCTDES` / `RELACION_FACTURAS_RCBOS` / `SEQ_REL_FCTRAS_RCBOS` | Facturación mensual de pólizas con `POL_FCTRA_MNSUAL='S'` (con o sin cobro) |

> En total el paquete referencia 35 objetos del esquema ADMSISA más el sinónimo público
> `DIVISION_POLITICAS`; el script de validación previa los comprueba (sección 14 del PDF).

### 8.4 Triggers de BD que complementan (no los ejecuta el paquete)

- `ACTUALIZA_PGO` — recalcula `SES_DEUDA` con el saldo
  `SES_VLR_ESTDIO − SES_VLOR_DESCTO − SES_PGO_PGDO` (0 o negativo → `'N'`, positivo → `'S'`)
  y registra en `AUDTRIAS_SLCTDES` los deltas de canon, estudio y descuento y el usuario del
  descuento (`SES_USRIO_DESC`).
- `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` — sincroniza la novedad a Análisis Web.
- Trigger de `DIRECCIONES` — graba el historial de direcciones.

---

## 9. Aspectos a tener en cuenta

### 9.1 Transaccionalidad

- La transacción es **única y atómica**: COMMIT al final de la ejecución exitosa /
  ROLLBACK ante error. `PK_INTER_TESO_SAI_INT` no hace COMMIT propio.
- Los **aplazamientos hacen COMMIT interno** del resultado definitivo aplazado (la novedad no se
  ejecuta). Un ROLLBACK posterior del consumidor NO revierte ese COMMIT.
- La **AC exitosa y el TS exitoso (1024 o 1031)** consolidan todo (novedad, resultado definitivo, recibo,
  facturación y dirección) con el COMMIT final de la transacción única.

### 9.2 Interruptor de cobro (crítico)

- `C_DESCONTAR_LIQUIDACION = 'S'`: la novedad no genera cobro. El paquete aplica el mismo
  descuento `DES` que el usuario digita en la forma para no cobrar (sección 10.4).
- El paso a `'N'` requiere las definiciones de la **sección 13** antes de producción.

### 9.3 Cierre de solicitud

- La AC exitosa, el TS exitoso y los aplazamientos **cierran la solicitud** marcando el
  resultado del arrendatario como `'D'` (definitivo). En la forma, la AC deja el resultado
  provisional.

### 9.4 Semántica de estados vs. categorías

- El consumidor debe enrutar por **CATEGORIA**, no solo por ESTADO. Ejemplo: las
  notificaciones (1022/1023) salen con `ESTADO='ERROR'` pero `CATEGORIA='NOTIFICACION'`;
  el microservicio debe tratarlas como "notificar al broker/inmobiliaria", no como
  error de validación.
- Los resultados aplazados salen con `ESTADO='APLAZADO'` (no es error), pero con
  categoría distinta según lo que ocurrió:
  - **1024 (traslado exitoso):** `CATEGORIA='OK'`. El traslado se ejecutó y se hizo COMMIT;
    el estado indica que el resultado quedó aplazado-viable (02-189). HTTP 200.
  - **1031 (traslado exitoso que conserva el resultado):** `CATEGORIA='OK'`. El traslado se
    ejecutó y se hizo COMMIT; el estado es `APROBADO` si el resultado conservado es 01 y
    `APLAZADO` si es 02. El consumidor debe tratarlo como éxito (HTTP 200) y no asumir que
    `APLAZADO` significa pendiente de reestudio. El estado `APROBADO` solo se emite en este código.
  - **1020 / 1021 / 1025 (aplazados por regla):** `CATEGORIA='CONFLICTO'`. La novedad NO
    se ejecutó porque una regla de negocio (20%, límite de indemnización o ambas) chocó
    con el estado de la solicitud, igual que 1017/1018/1019; la diferencia es que además
    se registra el resultado definitivo y se cierra la solicitud. Lo que distingue estos
    códigos de un rechazo es `ESTADO='APLAZADO'`, y la regla que lo causó viene en `REGLA`
    (`RN-20`, `RN-LMI`, `RN-20-LMI`). HTTP sugerido 409.

### 9.5 Reglas nuevas vs. forma legacy

- Las reglas marcadas **[NUEVA]** en la sección 6 no existen en `ARGSTROADCNAL_M`.
  Se agregaron deliberadamente; tenerlo presente al comparar comportamiento con la
  forma original.

### 9.6 Parametrización centralizada en sucursal 2501

- El catálogo `CDGOS_RSLTDS` y la tarifa de estudio están poblados para la sucursal
  2501. Si se opera otra sucursal, debe existir su parametrización o varias reglas
  (tarifa, aprobación) no encontrarán datos.

### 9.7 Subcódigos de resultado del catálogo

- Los subcódigos 02 permitidos para TS son **18, 59, 121 y 122** (sección 4.4); se conservan
  en los resultados 1020, 1021, 1025 y 1024 del traslado (sección 4.5).
- Aplazamientos usan subcódigos 190 (20%) y 191 (LMI), y el traslado exitoso 189;
  todos tipo '02' en `CDGOS_RSLTDS` suc 2501. Deben existir en el catálogo (ver
  script `INSERT_CDGOS_RSLTDS_190_191.sql`).
- La AC exitosa **conserva** los subcódigos '01' que ya tenía el estudio (no inventa
  uno nuevo): copia todas las filas del último resultado tal cual.

### 9.8 Consideraciones de datos para pruebas (DEV)

- Los casos de éxito **consumen** la solicitud (COMMIT + cierre). Al repetir
  el script el mismo día hay que refrescar esas solicitudes.
- Las solicitudes con límite de indemnización (LMI > 0) no aseguradas son escasas en
  DEV; los casos 19B/19F preparan el LMI temporalmente (UPDATE + restauración).

---

## 10. Estudio, descuento y liquidación

El cálculo replica los procedimientos `CALCULAR_ESTUDIOS`, `SUMATOTAL` y el `PRE-UPDATE` de la
forma. Hay tres valores distintos por novedad:

| Valor | Qué es | Salida |
|---|---|---|
| Estudio de la novedad | Estudio con el canon nuevo menos el estudio ya acumulado en la solicitud | `VALOR_ESTUDIO` |
| Descuento | Lo que se descuenta de ese estudio | `VALOR_DESCUENTO` (+ `TIPO_CONCEPTO`) |
| Liquidación | Lo que se cobra | `VALOR_LIQUIDACION` |

### 10.1 Base del estudio (RN-38)

- Si la cuota de administración es ≥ 50 % del canon: **base = canon + cuota**.
- En otro caso: **base = canon**.
- Las solicitudes de tipo `IN`, `IP`, `PR` y `AJ` no generan estudio (estudio de la novedad = 0).

### 10.2 Tarifa e IVA (RN-39)

1. **Tarifa:** `VLRES_ESTDIO_INVSA` por sucursal, compañía y rango de la base.
   `VEI_INDCDOR_VLOR_PRCNTJE = 'S'` → porcentaje; `'N'` → valor fijo. Sin rango → **1011**.
2. **IVA:** tasa `IMP_TASA / IMP_CADA` del impuesto `IVA` asociado al concepto de estudio
   `PSE` (`C_CONCEPTO_ESTUDIO`), compañía `CIA_INVSA`, región `'0000'` o la sucursal (la
   regional prevalece). Tablas: `IMPSTOS`, `CNCPTOS_IMPSTOS`, `CNCPTOS_RCDOS`. Es la misma
   consulta que hace la forma al abrir (`GenControl('PSE','42')`, que carga
   `:PARAMETER.P_IMPUESTOS`). Si no hay IVA configurado → **9999** con `REGLA='RN-39'`.
3. **Estudio total** (misma fórmula de la forma):

```
indicador 'S':  estudio = ROUND(base × tarifa/100) + ROUND(base × tarifa/100 × IVA)
indicador 'N':  estudio = valor fijo de la tarifa
```

- La tasa se maneja como fracción (0,19) en una variable `NUMBER(5,2)`, igual que la forma.
- La tasa es un dato: cambiar el IVA del estudio = actualizar `IMPSTOS`; no requiere cambiar
  el paquete.

Tarifas vigentes en DEV (sucursal 2501, compañía 40):

| Rango de la base | Indicador | Valor |
|---|---|---|
| 1 – 26 | N | 15.000 |
| 200.001 – 500.000 | N | 31.000 |
| 500.001 – 700.000 | N | 41.000 |
| 700.001 – 999.999 | N | 51.200 |
| 1.000.000 – 12.000.000 | S | 5 % + IVA |
| 12.000.001 en adelante | N | 714.000 |

> No hay tarifa entre 27 y 200.000: una base en ese rango devuelve 1011.

### 10.3 Estudio de la novedad (RN-40)

```
diferencia = estudio total − SES_VLR_ESTDIO (estudio ya acumulado)
  diferencia entre 1 y 10  → estudio de la novedad = 0
  diferencia > 10          → estudio de la novedad = diferencia
  diferencia ≤ 0           → estudio de la novedad = 0
```

Si el canon baja o se mantiene en el mismo rango de valor fijo, el estudio de la novedad es 0.

### 10.4 Descuento y liquidación

| Concepto | Liquidación | ¿Se acumula en `SES_VLOR_DESCTO`? |
|---|---|---|
| `DES` (descuento) | estudio − descuento | Sí |
| `VPM` | estudio − valor | No |
| `MPV` (mayor valor pagado) | estudio + valor | No |
| NULL | estudio | No |

- Un descuento ≤ 0 se normaliza a 0.
- **Interruptor `C_DESCONTAR_LIQUIDACION = 'S'`:** el paquete fija concepto `DES` y descuento =
  estudio de la novedad. Es lo que hace el usuario en la forma para no cobrar: la forma
  propone `DES` por defecto y el usuario digita un descuento igual al estudio. Resultado:
  liquidación 0, sin recibo ni Tronador, y sin deuda. El concepto y descuento enviados por el
  consumidor no se usan.
- **Interruptor en `'N'`:** se usan el concepto y el descuento enviados por el consumidor
  (sección 13).
- `VALOR_DESCUENTO` y `TIPO_CONCEPTO` de la salida son siempre los **efectivos**: los mismos
  que se persisten.

### 10.5 Persistencia y auditoría

Al ejecutar la novedad, el `UPDATE` de `SLCTDES_ESTDIOS` aplica la misma secuencia del
`PRE-UPDATE` de la forma:

| Columna | Efecto |
|---|---|
| `SES_TPO_SLCTUD` | Tipo de la novedad (`AC`/`TS`), salvo tipos protegidos `PR`, `IN`, `IP`, `AJ` |
| `SES_VLOR_FCTRA` | Se pone en 0 solo si estudio − descuento > 0 |
| `SES_DEUDA` | Prefijo con el tipo de novedad; `'N'` si el saldo queda en 0 |
| `SES_VLR_ESTDIO` | + estudio de la novedad |
| `SES_VLOR_DESCTO` | + descuento, solo si el concepto es `DES` |
| `SES_USRIO_DESC` | Usuario de la novedad, si el concepto es `DES` y el descuento > 1 |
| `SES_UAR` | `'N'` si estaba nulo |
| `SES_USRIO` / `SES_FCHA_ACTLZCION` | Usuario y fecha de la novedad |

- El trigger `ACTUALIZA_PGO` recalcula `SES_DEUDA` con el saldo (sección 8.4). Con el
  interruptor en `'S'`, el estudio y el descuento suben lo mismo: el saldo no cambia y la
  novedad no deja deuda.
- En `AUDTRIAS_SLCTDES` queda una fila con los deltas (p. ej. estudio +2.975 / descuento
  +2.975). Cuando el saldo queda en 0 esa fila sale con novedad `'N'`, porque el código de la
  novedad se toma de `SES_DEUDA`; es el mismo comportamiento de la forma. El reestudio del
  resultado definitivo agrega otra fila con el tipo de la novedad.
- **`SES_USRIO_DESC`:** el paquete registra el usuario que ejecuta la novedad. La forma
  registra `NVL(:global.logon_user, :SES_USRIO)`; como su login de autorización está
  deshabilitado, en la práctica guarda el último usuario que modificó la solicitud antes de
  la novedad.

### 10.6 Recibo, número de liquidación y número de recibo

`NUMERO_LIQUIDACION` y `NUMERO_RECIBO` se llenan **solo si se genera recibo**, lo que exige
todas estas condiciones (las mismas del `KEY-COMMIT` de la forma):

1. La novedad se ejecuta (código 0 en AC; 1024 o 1031 en TS).
2. La liquidación es ≥ 1. Con el interruptor en `'S'` siempre es 0, por lo que **no se llenan**.
3. La solicitud no es de tipo inducción (`IN`).
4. El recibo se genera bien: conexión con Tronador (si no, 2001), secuencia de numeración de la
   sucursal en `CG_REF_CODES` (si no, 3001) y verificación de integridad del recibo (si no,
   3001). Cualquier falla hace ROLLBACK de toda la novedad.

Ambos campos traen el **mismo número**: el del recibo de caja que entrega
`NUMERACIONR.TRAE_SECUENCIA` (la forma lo muestra como "Se creó la liquidación No. …").

**Factura mensual:** si la póliza efectiva (destino en TS, actual en AC) es de facturación
mensual (`POL_FCTRA_MNSUAL='S'`), se inserta en `FCTRCION_SLCTDES` y
`RELACION_FACTURAS_RCBOS`: con el recibo y su valor si hubo cobro, o con valores en 0 si no lo
hubo (registro para el cierre mensual, igual que la forma).

### 10.7 Ejemplo numérico (TS, interruptor `'S'`)

Solicitud con estudio acumulado 151.725 y descuento acumulado 151.725; canon nuevo 2.600.000,
cuota 0:

| Paso | Valor |
|---|---|
| Base | 2.600.000 (rango 1.000.000 – 12.000.000, 5 %) |
| Estudio total | ROUND(2.600.000 × 0,05) + ROUND(2.600.000 × 0,05 × 0,19) = 130.000 + 24.700 = **154.700** |
| Estudio de la novedad | 154.700 − 151.725 = **2.975** |
| Descuento (`DES`) | **2.975** |
| Liquidación | 2.975 − 2.975 = **0** → sin recibo |
| `SES_VLR_ESTDIO` / `SES_VLOR_DESCTO` | 154.700 / 154.700 |
| Saldo / `SES_DEUDA` | 0 / `'N'` |

---

## 11. Consulta de inmobiliaria por póliza

Procedimiento independiente de las novedades: no usa el orquestador, no escribe en BD ni hace
COMMIT/ROLLBACK, y nunca propaga excepciones.

```sql
PRC_CONSULTAR_INMOBILIARIA (P_POLIZA        IN  NUMBER,
                            P_CODIGO        OUT NUMBER,
                            P_ESTADO        OUT VARCHAR2,
                            P_CATEGORIA     OUT VARCHAR2,
                            P_MENSAJE       OUT VARCHAR2,
                            P_INMOBILIARIA  OUT VARCHAR2);
```

**Funcionamiento:**

1. Valida la entrada: póliza nula o ≤ 0 → **1012**.
2. Busca la póliza en `PLZAS`. No existe → **1028**.
3. Si `POL_TPOPLZA` no es `'C'` (colectiva), por ejemplo `'I'` individual → **1030**. En
   `CG_REF_CODES` (dominio `TIPOS_POLIZA`): `C` = COLECTIVA, `I` = INDIVIDUAL.
4. La inmobiliaria es el **tomador** de la póliza colectiva (`POL_PRS_TPO_IDNTFCCION` /
   `POL_PRS_NMRO_IDNTFCCION`). El nombre sale de `V_JURIDICOS.RAZON_SOCIAL`; si el tomador no
   está ahí (p. ej. persona natural), de `PK_TERCEROS.F_NOMBRES` (apellidos y nombres). Es la
   misma lógica de las vistas del sistema `V_DATOS_POLIZA` y `VIEW_NVDDES_WEB_PLIZAS_NVDDES`.
5. Sin nombre → **1029**. Con nombre → **0** y `P_INMOBILIARIA` con el nombre.
6. Cualquier excepción → **9999**.

| Código | Estado | Categoría | HTTP | Mensaje |
|---|---|---|---|---|
| 0 | OK | OK | 200 | Consulta ejecutada correctamente. |
| 1012 | ERROR | VALIDACION | 400 | El numero de poliza es obligatorio y debe ser mayor a cero. |
| 1028 | ERROR | NO_ENCONTRADO | 404 | La poliza no existe. |
| 1029 | ERROR | NO_ENCONTRADO | 404 | La poliza no tiene una inmobiliaria con nombre registrado. |
| 1030 | ERROR | VALIDACION | 400 | La poliza no es colectiva; solo se consulta la inmobiliaria de polizas colectivas. |
| 9999 | ERROR | INTERNO | 500 | Error interno consultando la inmobiliaria. |

**Notas:**

- Solo devuelve el nombre; no expone el documento del tomador (en persona natural sería la
  cédula).
- `PK_TERCEROS.F_NOMBRES` no funciona en una sesión de solo lectura (sección 8.2). Si el
  consumidor usa una conexión de solo lectura, los tomadores que no están en `V_JURIDICOS`
  devolverán 9999.
- En DEV los nombres de terceros están anonimizados; los nombres reales se ven en ambientes con
  datos reales (p. ej. póliza 13327 → "PORTADA INMOBILIARIA S.A.S.").

---

## 12. Contrato de respuesta sugerido (JSON)

El paquete devuelve parámetros escalares; el microservicio arma el JSON.

**Campo de entrada nuevo (solo TS):**

| Campo JSON de entrada | Tipo JSON | Campo del paquete | Traducción |
|---|---|---|---|
| `mismoGrupoEmpresarial` | booleano (opcional) | `T_ENTRADA.MISMO_GRUPO_EMPRESARIAL` | `true` → `'S'`; `false` o ausente → `'N'` |

El microservicio hace la traducción porque `BOOLEAN` de PL/SQL no es enlazable por JDBC antes
de Oracle 23c. En AC el campo se ignora.

**Campos de salida:**

| Parámetro | Campo JSON |
|---|---|
| `P_CODIGO` | `codigo` |
| `P_ESTADO` | `estado` |
| `P_CATEGORIA` | `categoria` |
| `P_MENSAJE` | `mensaje` |
| `P_REGLA` | `regla` |
| `P_VALOR_ESTUDIO` | `liquidacion.valorEstudio` |
| `P_VALOR_DESCUENTO` | `liquidacion.valorDescuento` |
| `P_TIPO_CONCEPTO` | `liquidacion.tipoConcepto` |
| `P_VALOR_LIQUIDACION` | `liquidacion.valorLiquidacion` |
| `P_NUMERO_LIQUIDACION` | `liquidacion.numeroLiquidacion` |
| `P_NUMERO_RECIBO` | `liquidacion.numeroRecibo` |

**Categoría → HTTP:** `OK` 200 · `VALIDACION` 400 (1009 → 422) · `NO_ENCONTRADO` 404 ·
`CONFLICTO` 409 · `NOTIFICACION` 409 · `DEPENDENCIA` 503 · `INTERNO` 500.

**TS exitoso — 1024 (HTTP 200):**

```json
{
  "codigo": 1024,
  "estado": "APLAZADO",
  "categoria": "OK",
  "regla": "RN-TS-OK",
  "mensaje": "Traslado ejecutado correctamente; queda con resultado aplazado (02-189), viable pero pendiente de validar la informacion del solicitante.",
  "liquidacion": {
    "valorEstudio": 2975,
    "valorDescuento": 2975,
    "tipoConcepto": "DES",
    "valorLiquidacion": 0,
    "numeroLiquidacion": null,
    "numeroRecibo": null
  },
  "correlacionId": "a7f3c2e1-..."
}
```

**TS exitoso conservando el resultado — 1031 (HTTP 200).** Con `estado: "APROBADO"` si el
resultado vigente era 01 y `estado: "APLAZADO"` si era 02:

```json
{
  "codigo": 1031,
  "estado": "APROBADO",
  "categoria": "OK",
  "regla": "RN-TS-GRP",
  "mensaje": "Traslado exitoso, se conserva el resultado vigente",
  "liquidacion": {
    "valorEstudio": 2975,
    "valorDescuento": 2975,
    "tipoConcepto": "DES",
    "valorLiquidacion": 0,
    "numeroLiquidacion": null,
    "numeroRecibo": null
  },
  "correlacionId": "a7f3c2e1-..."
}
```

**Valor inválido del indicador — 1012 (HTTP 400):** `regla: "RN-GRP"`, `categoria:
"VALIDACION"`, mensaje «El indicador de mismo grupo empresarial debe ser S o N.».

**AC exitosa — 0 (HTTP 200):**

```json
{
  "codigo": 0,
  "estado": "OK",
  "categoria": "OK",
  "regla": null,
  "mensaje": "Operacion ejecutada correctamente.",
  "liquidacion": {
    "valorEstudio": 142800,
    "valorDescuento": 142800,
    "tipoConcepto": "DES",
    "valorLiquidacion": 0,
    "numeroLiquidacion": null,
    "numeroRecibo": null
  },
  "correlacionId": "a7f3c2e1-..."
}
```

**Aplazado por 20 % — 1020 (HTTP 409).** Igual forma para 1021 (`RN-LMI`) y 1025 (`RN-20-LMI`):

```json
{
  "codigo": 1020,
  "estado": "APLAZADO",
  "categoria": "CONFLICTO",
  "regla": "RN-20",
  "mensaje": "El incremento de canon + administracion supera el 20% (30,43%). La solicitud queda aplazada para reestudio por el area de analisis.",
  "liquidacion": { "valorEstudio": null, "valorDescuento": null, "tipoConcepto": null,
                   "valorLiquidacion": null, "numeroLiquidacion": null, "numeroRecibo": null },
  "correlacionId": "a7f3c2e1-..."
}
```

**Rechazo por regla — p. ej. 1027 (HTTP 409).** Igual forma para 1003, 1008, 1011, 1013, 1017,
1018, 1019, 1026:

```json
{
  "codigo": 1027,
  "estado": "ERROR",
  "categoria": "CONFLICTO",
  "regla": "RN-ASG",
  "mensaje": "La solicitud ya se encuentra asegurada como riesgo; no es posible procesar la novedad. Cualquier cambio debe reportarse a las areas de seguro de arrendamiento e indemnizaciones.",
  "liquidacion": { "valorEstudio": null, "valorDescuento": null, "tipoConcepto": null,
                   "valorLiquidacion": null, "numeroLiquidacion": null, "numeroRecibo": null },
  "correlacionId": "a7f3c2e1-..."
}
```

**Notificación — 1022 / 1023 (HTTP 409):** misma estructura, `categoria: "NOTIFICACION"`. No se
escribe nada en SAI; el microservicio notifica a la inmobiliaria o al broker.

**Consulta de inmobiliaria:**

```json
{ "codigo": 0, "estado": "OK", "categoria": "OK",
  "mensaje": "Consulta ejecutada correctamente.",
  "poliza": 13327, "inmobiliaria": "PORTADA INMOBILIARIA S.A.S." }
```

```json
{ "codigo": 1030, "estado": "ERROR", "categoria": "VALIDACION",
  "mensaje": "La poliza no es colectiva; solo se consulta la inmobiliaria de polizas colectivas.",
  "poliza": 156591, "inmobiliaria": null }
```

---

## 13. Definiciones pendientes para activar el cobro

> **Mención especial.** Con `C_DESCONTAR_LIQUIDACION = 'S'` ninguna novedad genera cobro y lo
> descrito en esta sección no aplica. Antes de cambiar el interruptor a `'N'` hay que definir y
> probar los puntos siguientes.

### 13.1 Valor del interruptor en producción

- Decidir si producción opera con `'S'` (sin cobro, descuento automático) o `'N'` (cobro).
- El interruptor es una constante del `.pks`: cambiarlo exige recompilar el paquete.

### 13.2 Descuento enviado por el consumidor

Con `'N'`, el descuento y el concepto vienen del consumidor. A definir:

- **Quién calcula el descuento:** el consumidor no conoce el estudio de la novedad antes de
  llamar. Si se quiere "no cobrar" una novedad puntual con el interruptor en `'N'`, hay que
  definir cómo se indica (p. ej. un descuento igual al estudio calculado por el paquete).
- **Descuento `DES` mayor al estudio:** la forma acepta el valor, no genera recibo, acumula el
  descuento completo y deja el saldo negativo (saldo a favor, `SES_DEUDA='N'`). El paquete
  rechaza con **1009** (liquidación negativa). Definir cuál de los dos comportamientos aplica.
- **Validaciones de `VPM` / `MPV`:** en la forma, las validaciones de montos para estos
  conceptos están deshabilitadas. Definir si el paquete debe validar rangos.

### 13.3 Ruta de cobro (no probada)

Con liquidación ≥ 1 se ejecuta una ruta que **no ha sido probada** en DEV:

| Paso | Componente | Falla |
|---|---|---|
| Conexión | `VALIDA_CONTRON` vía DB Link | 2001 |
| Secuencia de recibos | `CG_REF_CODES` dominio `SECUENCIA` (sucursal + cia INVESA) | 3001 |
| Numeración | `NUMERACIONR.TRAE_SECUENCIA` | 3001 |
| Recibo | `RCBOS_CJA` + `PK_INTER_TESO_SAI_INT` (NUEVO_DOCU, TOTAL_CONCEPTO, DET_CONCEPTO, CERRAR_LIQUIDACION) | 3001 / ROLLBACK |
| Verificación | Detalle y conceptos del recibo | 3001 |
| Nota crédito MPV | `PRMTRS_FCTRCN` (umbral) + `NOTAS_CREDITO_CREAR` | 3001 / ROLLBACK |
| Factura mensual | `FCTRCION_SLCTDES` + `RELACION_FACTURAS_RCBOS` con el recibo | 9999 |

Requiere un plan de prueba propio en un ambiente con Tronador disponible.

### 13.4 Dos fuentes de IVA

- El **estudio** toma el IVA de `IMPSTOS` (concepto `PSE`): hoy 19 / 100.
- El **recibo** separa base e IVA con `PKG_OPERACION.FUN_VALOR_IVA` (`PRMTROS` módulo 6,
  código 4): hoy 19.

Ambos valores coinciden hoy. Si cambia el IVA, deben actualizarse las dos fuentes; de lo
contrario el estudio y el desglose del recibo quedarían con tasas distintas.

### 13.5 Transaccionalidad del cobro

- Cualquier falla del recibo hace ROLLBACK de toda la novedad (incluida la actualización de la
  solicitud).
- `NUMERACIONR.TRAE_SECUENCIA` consume la secuencia aunque la transacción haga ROLLBACK
  (puede dejar huecos en la numeración).
