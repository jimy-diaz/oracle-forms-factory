<!-- doc L1068-L1284 -->
### F2. Consulta de la Solicitud en Mora (DVA) y Carga de Datos Asociados

#### Descripción

La consulta parte del bloque maestro `DVA` (`DDAS_VGNTES_ARRNDMNTOS`, `WHERE DVA_ESTDO = '01'`). Al recuperar una fila, `POST-QUERY` de DVA resuelve el arrendatario principal y la póliza (`IBUSCA_ARRENDATARIO`, `IBUSCA_POLIZA`) y avisa si la solicitud tuvo cambios de arrendatarios en el módulo de operación (`PR_CONSULTA_RSGOS_SGMNTO`). Los detalles se encadenan por las relaciones `CGFK$SNA_DVA_FK` (DVA→SNA), `CGFK$AMS_SNA_FK` (SNA→AMS) y `CGFK$VSN_AMS_FK` (AMS→VSN), todas **Deferred = Yes, Automatic Query = No**; la coordinación la hace el código del generador (`ON-POPULATE-DETAILS` → `CGBS$.QUERY_DETAILS`, `WHEN-NEW-BLOCK-INSTANCE` → `CGBS$.NEW_BLOCK`, `ON-CLEAR-DETAILS` → `CGBS$.CLEAR_MASTER_DETAIL`).

Además existe un camino de **consulta por llamada**: las formas hijas devuelven el control y `DVA.PRE-QUERY` inyecta `GLOBAL.SOLICITUD` en `DVA_NMRO_SLCTUD` (el botón `DESOCUPA` lo usa para refrescar la fila tras volver de `IDSCPCION`).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["ENTER-QUERY / EXECUTE-QUERY en DVA"] --> B["DVA PRE-QUERY"]
    B -->|"GLOBAL.SOLICITUD no nulo"| C["DVA_NMRO_SLCTUD = TO_NUMBER GLOBAL.SOLICITUD; GLOBAL.SOLICITUD = null"]
    B --> D["SELECT DDAS_VGNTES_ARRNDMNTOS WHERE DVA_ESTDO = 01"]
    C --> D
    D --> E["DVA POST-QUERY"]
    E --> F["PR_CONSULTA_RSGOS_SGMNTO"]
    F --> G["IBUSCA_ARRENDATARIO"]
    G -->|"P_RESUL TRUE"| H["PRS_*1 = arrendatario; IBUSCA_POLIZA"]
    G -->|"P_RESUL FALSE"| X["MOSTRAR_MENSAJE: La Solicitud no ha sido Estudiada, raise TRUE"]
    H --> I["PRS_* = poliza o NULL"]
    I --> J["ON-POPULATE-DETAILS: CGBS$.QUERY_DETAILS"]
    J --> K["SNA PRE-QUERY / POST-QUERY<br/>filtro SNA_ESTDO_PGO IN 00,03"]
    K --> L["AMS POST-QUERY"]
    L --> M["VSN POST-QUERY"]
```

#### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Rol en la consulta |
|--------|------|------|----------|--------------------|
| DVA | `DVA_NMRO_SLCTUD` | Number(11), Database | Insert Yes / Update **No** | Llave de la consulta; PRE-QUERY lo puede sobrescribir |
| DVA | `DVA_FCHA_MRA` | Date, Database | Sí | Llave maestro→SNA (`SNA_FCHA_SNSTRO`) |
| DVA | `PRS_TPO_IDNTFCCION1`, `PRS_NMRO_IDNTFCCION1`, `PRS_NMBRE1` | No DB | No | Arrendatario principal de la solicitud |
| DVA | `PRS_TPO_IDNTFCCION`, `PRS_NMRO_IDNTFCCION`, `PRS_NMBRE` | No DB | No | Persona titular de la póliza (resultado de `IBUSCA_POLIZA`) |
| DVA | `SUM_SNA_VLOR_AVSDO`, `SUM_SNA_VLOR_CNSTTDO` | No DB (sumario `CGSD$`) | No | Totales de SNA (se recalculan en `PRE-QUERY` de SNA y `KEY-CLRBLK`) |
| SNA | `MEAN_SNA_ESTDO_SNSTRO`, `MEAN_SNA_ESTDO_PGO`, `DSP_CAS_DSCRPCION` | No DB | No | Significados de dominio y causa |
| SNA | `DRV_FCHA_AVISO` (en DVA) / `SNA_FCHA_AVSO` | Date | Sí | Se sincronizan en el POST-QUERY |
| AMS | `MEAN_AMS_ESTDO`, `DSP_APR_DSCRPCION`, `DSP_APR_TPO_AMPRO`, `TAP_TPO_TSA` | No DB | No | Descripción del amparo y tipo de tarifa |
| VSN | `DRV_VLOR_AVSDO`, `DRV_VLOR_CNSTTDO` | No DB | Sí/No | Valor mensual = valor total / períodos |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Origen |
|----|-----------|-------------|--------|
| RN-071 | Precondición | Solo se consultan deudas en estado `'01'` (`WHERE DVA_ESTDO = '01'`); la deuda anulada (`'04'` por `ANULAR_SINIESTRO`) deja de aparecer | `DVA` Query WHERE |
| RN-072 | Precondición | Los avisos del detalle SNA se limitan a `SNA_ESTDO_PGO IN ('00','03')`; un siniestro anulado (`SNA_ESTDO_PGO='02'`) no se lista | `SNA` Query WHERE |
| RN-073 | Validación de estado | Si `IBUSCA_ARRENDATARIO` no encuentra arrendatario: "La Solicitud no ha sido Estudiada" (aborta con `TRUE`) | `DVA POST-QUERY` |
| RN-074 | Integridad | Si la solicitud tiene filas en `RSGOS_SGMNTO` se informa "La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique" (mensaje `'I'`, no bloquea) | `PR_CONSULTA_RSGOS_SGMNTO` |
| RN-075 | Integridad | El dominio de `SNA_ESTDO_SNSTRO` es `ESTADO_SINIESTRO`, el de `SNA_ESTDO_PGO` es `ESTADO_SINIESPAGO` y el de `AMS_ESTDO` también `ESTADO_SINIESTRO` (`CGDV$CHK_CHAR_REF_CODES`); si el código no existe el significado queda `NULL` | POST-QUERY SNA / AMS |

#### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `DDAS_VGNTES_ARRNDMNTOS` | SELECT | Bloque DVA, `DVA_ESTDO = '01'` |
| `AVSOS_SNSTROS` | SELECT | Bloque SNA, `ORDER BY SNA_RAM_CDGO,SNA_NMRO_SNSTRO`; `SUM(SNA_VLOR_AVSDO)`, `SUM(SNA_VLOR_CNSTTDO)` por `SNA_FCHA_SNSTRO`/`SNA_NMRO_ITEM` |
| `CAUSAS_SNSTRO` | SELECT (lookup) | `CGFK$CHK_SNA_SNA_CAS_FK` |
| `AMPROS_SNSTROS`, `AMPROS_PRDCTO`, `TRFA_AMPROS_PRDCTO` | SELECT | Bloque AMS + lookup de amparo + `PR_TIPO_DE_PRIMA` |
| `VLRES_SNSTROS`, `VLRES_PRDCTO` | SELECT | Bloque VSN; `VPR_TPO_VLOR` por `VLRES_PRDCTO` |
| `RSGOS_SGMNTO` | SELECT | `PR_CONSULTA_RSGOS_SGMNTO` (`ROWNUM = 1`) |
| `CG_REF_CODES` | SELECT | Dominios `ESTADO_SINIESTRO`, `ESTADO_SINIESPAGO` (vía `CGDV$CHK_CHAR_REF_CODES`) |
| `RSGOS_VGNTES`, `SLCTDES_ESTDIOS`, `ARRNDTRIOS`, `PLZAS` | SELECT | Dentro de `IBUSCA_ARRENDATARIO` / `IBUSCA_POLIZA` (**código fuente no visible**) |

#### Integraciones

`IBUSCA_ARRENDATARIO` y `IBUSCA_POLIZA` (código fuente no visible; firmas deducidas del uso: `IBUSCA_ARRENDATARIO(solicitud, OUT tpo_id, OUT nmro_id, OUT nombre, OUT BOOLEAN)` e `IBUSCA_POLIZA(solicitud, tpo_id, nmro_id, nombre, OUT BOOLEAN, OUT nmro_plza, OUT clse_plza, OUT ram_cdgo, OUT poliza_simon)`). `TRAER_ULTIMO_AUMENTO` aparece **comentada** en el POST-QUERY (lentitud, GGM 09/10/2014).

#### Triggers y Procedimientos Participantes

```plsql
-- DVA.PRE-QUERY (línea 2071)
IF :GLOBAL.SOLICITUD IS NOT NULL THEN
  :DVA_NMRO_SLCTUD := TO_NUMBER(:GLOBAL.SOLICITUD);
  :GLOBAL.SOLICITUD := null;
END IF;
```

```plsql
-- DVA.POST-QUERY (línea 2172)
BEGIN
   DECLARE
   P_TPO_IDNTFCCION  VARCHAR2(2);
   P_NMRO_IDNTFCCION NUMBER(12);
   P_NMBRE           VARCHAR(100);
   P_RESUL           BOOLEAN;
   P_NMRO_PLZA       NUMBER(10);
   P_CLSE_PLZA       VARCHAR2(2);
   P_RAM_CDGO        VARCHAR2(2);
   V_POLIZA_SIMON    NUMBER;
   BEGIN
      ----------------> MANTIS 50163 <----------------
      PR_CONSULTA_RSGOS_SGMNTO;
      --TRAER_ULTIMO_AUMENTO;
      IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION,P_NMRO_IDNTFCCION,P_NMBRE,P_RESUL);
      IF P_RESUL THEN
         :PRS_TPO_IDNTFCCION1   :=  P_TPO_IDNTFCCION;
         :PRS_NMRO_IDNTFCCION1  :=  P_NMRO_IDNTFCCION;
         :PRS_NMBRE1            :=  P_NMBRE;
         IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION,P_NMRO_IDNTFCCION,P_NMBRE,P_RESUL,
                       P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON);
            IF P_RESUL THEN
               :PRS_TPO_IDNTFCCION   :=  P_TPO_IDNTFCCION;
               :PRS_NMRO_IDNTFCCION  :=  P_NMRO_IDNTFCCION;
               :PRS_NMBRE            :=  P_NMBRE;
            ELSE
               :PRS_TPO_IDNTFCCION   :=  null;
               :PRS_NMRO_IDNTFCCION  :=  null;
               :PRS_NMBRE            :=  null;
         END IF;
      ELSE
         MOSTRAR_MENSAJE('La Solicitud no ha sido Estudiada ', 'E',TRUE);
      END IF;
   END;
END;
```

```plsql
-- PR_CONSULTA_RSGOS_SGMNTO (línea 15266) — MANTIS 50163, Asesoftware 28/10/2016
PROCEDURE PR_CONSULTA_RSGOS_SGMNTO IS
l_existe NUMBER;
BEGIN
  SELECT 1 INTO l_existe
  FROM   RSGOS_SGMNTO rsm
  WHERE  rsm.rsg_slctd = :DVA.DVA_NMRO_SLCTUD
  AND    ROWNUM = 1;
  IF l_existe = 1 THEN
    MOSTRAR_MENSAJE('La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique', 'I',FALSE);
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN NULL;
END PR_CONSULTA_RSGOS_SGMNTO;
```

**Cursores de sumario del generador (SNA)** — se ejecutan en `PRE-QUERY` (`CGSD$GET_SUM_ON_QUERY`) y en `KEY-CLRBLK` de SNA:

```plsql
-- SNA.PRE-QUERY (3 piezas del generador) — línea 4203
-- (a) CGFK$DEFAULT_WHERE: si el usuario digita DSP_CAS_DSCRPCION en ENTER-QUERY, restringe por subconsulta
sub_where := '(CAS_DSCRPCION LIKE ''' || :SNA.DSP_CAS_DSCRPCION || ''')';
def_where := '((SNA_CAUSA_SNSTRO, SNA_RAM_CDGO) IN (SELECT CAS_CDGO_CAUSA, CAS_RAM_CDGO '||
             'FROM CAUSAS_SNSTRO WHERE '|| sub_where || '))';
set_block_property(block_id, DEFAULT_WHERE, def_where);

-- (b) CGSD$GET_SUM_ON_QUERY: advierte si la consulta es restrictiva y recalcula los sumarios de DVA
IF (:SNA.SNA_NMRO_SNSTRO IS NOT NULL OR :SNA.SNA_RAM_CDGO IS NOT NULL OR :SNA.SNA_CLSE_PLZA IS NOT NULL
 OR :SNA.SNA_NMRO_PLZA IS NOT NULL OR :SNA.SNA_CAUSA_SNSTRO IS NOT NULL OR :SNA.DSP_CAS_DSCRPCION IS NOT NULL
 OR :SNA.SNA_FCHA_AVSO IS NOT NULL OR :SNA.SNA_VLOR_AVSDO IS NOT NULL
 OR :SNA.SNA_VLOR_CNSTTDO IS NOT NULL OR :SNA.SNA_VLOR_SLVMNTO_RCBRO IS NOT NULL) THEN
  message('Warning: Summary data not accurate on restricted queries');
END IF;
DECLARE
  CURSOR C IS
    SELECT sum(SNA_VLOR_AVSDO), sum(SNA_VLOR_CNSTTDO)
      FROM AVSOS_SNSTROS
     WHERE SNA_FCHA_SNSTRO = :DVA.DVA_FCHA_MRA
       AND SNA_NMRO_ITEM   = :DVA.DVA_NMRO_SLCTUD;
BEGIN
  OPEN C;
  FETCH C INTO :DVA.SUM_SNA_VLOR_AVSDO, :DVA.SUM_SNA_VLOR_CNSTTDO;
  IF C%NOTFOUND THEN RAISE NO_DATA_FOUND; END IF;
  CLOSE C;
EXCEPTION WHEN OTHERS THEN CGTE$OTHER_EXCEPTIONS;
END;
```

**POST-QUERY por bloque (tablas paso a paso):**

*SNA.POST-QUERY (línea 4290):*

| # | Paso | Detalle |
|---|------|---------|
| 1 | `CGDV$CHK_CHAR_REF_CODES(curr_value, :SNA.MEAN_SNA_ESTDO_SNSTRO, 'ESTADO_SINIESTRO')` | `NO_DATA_FOUND` → `MEAN_SNA_ESTDO_SNSTRO := NULL` |
| 2 | `CGDV$CHK_CHAR_REF_CODES(curr_value, :SNA.MEAN_SNA_ESTDO_PGO, 'ESTADO_SINIESPAGO')` | Igual para el estado de pago |
| 3 | `CGFK$CHK_SNA_SNA_CAS_FK(TRUE)` | Trae `DSP_CAS_DSCRPCION`; si no existe → `message('Error: This Causa,Ramo does not exist')` (sin abortar) |
| 4 | Sincroniza fechas de aviso | Si `:DRV_FCHA_AVISO IS NULL` → `:DRV_FCHA_AVISO := :SNA_FCHA_AVSO`; si no → `:SNA_FCHA_AVSO := :DRV_FCHA_AVISO` |
| 5 | Copia llaves a DVA | `:DVA_CLSE_PLZA := :SNA_CLSE_PLZA` (**dos veces**), `:DVA_NMRO_PLZA := :SNA_NMRO_PLZA`, `:DVA_RAM_CDGO := :SNA_RAM_CDGO` |
| 6 | Recalcula fecha de pago | `:SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO)` y `:SNA_PRDO := PRDO`; error → "Error en la  consulta de la fecha de pago."; fecha nula → "No encontro fecha de pago." (ambos `TRUE`) |

*AMS.POST-QUERY (línea 5668):*

| # | Paso | Detalle |
|---|------|---------|
| 1 | `CGDV$CHK_CHAR_REF_CODES(..., :AMS.MEAN_AMS_ESTDO, 'ESTADO_SINIESTRO')` | Significado del estado del amparo |
| 2 | `CGFK$CHK_AMS_AMS_APR_FK(TRUE)` | `NO_DATA_FOUND` → "EL Codigo de Amparo no Existe" + `RAISE FORM_TRIGGER_FAILURE` |
| 3 | `PR_TIPO_DE_PRIMA` | Lee `TRFA_AMPROS_PRDCTO.TAP_TPO_TSA` para el amparo/ramo/sucursal/compañía; si no existe → "La Tarifa No Existe" y `TAP_TPO_TSA := 'U'` |

*VSN.POST-QUERY (línea 6822):*

| # | Paso | Detalle |
|---|------|---------|
| 1 | Si `VSN_PRDOS > 0` | `DRV_VLOR_AVSDO := VSN_VLOR_AVSDO / VSN_PRDOS`; `DRV_VLOR_CNSTTDO := VSN_VLOR_CNSTTDO / VSN_PRDOS` |
| 2 | Guarda valores previos | `:AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO`; `:AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO` |
| 3 | Concepto de recuperación (`VPR_TPO_VLOR = 'R'`) | `DRV_VLOR_CNSTTDO := VSN_VLOR_CNSTTDO` (sin dividir por períodos) |
| 4 | `BUSCAR_ASEGURADO` | Unidad documentada en F10; completa `DRV_ASGRDO` |
| — | `PR_DESCRIBE_CONCEPTO` | Llamada **comentada** en el POST-QUERY (`--PR_DESCRIBE_CONCEPTO;`) |

*ARR_RET.POST-QUERY (1894) y ARR_VIG.POST-QUERY (1965):*

```plsql
:ARR_RET.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RRN_PRS_NMRO_IDNTFCCION,:RRN_PRS_TPO_IDNTFCCION);
:ARR_VIG.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RVN_PRS_NMRO_IDNTFCCION,:RVN_PRS_TPO_IDNTFCCION);
```

**Variables locales (`DVA.POST-QUERY`):** `P_TPO_IDNTFCCION VARCHAR2(2)`, `P_NMRO_IDNTFCCION NUMBER(12)`, `P_NMBRE VARCHAR(100)`, `P_RESUL BOOLEAN`, `P_NMRO_PLZA NUMBER(10)`, `P_CLSE_PLZA VARCHAR2(2)`, `P_RAM_CDGO VARCHAR2(2)`, `V_POLIZA_SIMON NUMBER`. Los tres últimos y `V_POLIZA_SIMON` se reciben de `IBUSCA_POLIZA` pero **no se usan** después (la póliza efectiva la fija `FU_VALIDA_SOLICITUD` en F3, no el POST-QUERY).

**Inconsistencias / gotchas de F2:**

1. `DVA.POST-QUERY` no asigna `:TIPO_POLIZA`, `:VIGENCIA_FINAL` ni `:SNA_POLIZA_SIMON`; esas variables solo se cargan dentro de `FU_VALIDA_SOLICITUD` (línea 10721, F3). En una **consulta** de un siniestro ya existente quedan `NULL`, por lo que las reglas de póliza individual de `DRV_FCHA_AVISO` (`IF :TIPO_POLIZA = 'I'`) no se evalúan hasta que se revalide la solicitud (inferido por grep: `TIPO_POLIZA` se asigna solo en esa unidad).
2. El POST-QUERY de SNA sobrescribe `:SNA_FCHA_AVSO` con `:DRV_FCHA_AVISO` cuando éste ya tiene valor: con varios avisos (filas SNA) todos los registros posteriores al primero heredan la fecha de aviso del primero.
3. SNA recalcula `SNA_FCHA_PGO` en **cada fila** consultada (llamada a `PKG_SINIESTROS.FUN_FCHA_PAGO`), con impacto en rendimiento.
4. `:DVA_CLSE_PLZA := :SNA_CLSE_PLZA;` se repite dos veces (código duplicado inocuo).
5. `AMS.POST-QUERY` aborta la carga de la fila con `RAISE FORM_TRIGGER_FAILURE` si el amparo no existe en `AMPROS_PRDCTO`.

---


<!-- doc L1285-L1549 -->
### F3. Validación de la Solicitud y Marcas de Desempleo / Carencia

#### Descripción

Es la primera validación del ingreso de un siniestro. Al salir de `DVA_NMRO_SLCTUD` (`WHEN-VALIDATE-ITEM`) la forma: (1) reinicia las marcas de desempleo; (2) avisa si la solicitud tuvo cambios de arrendatarios (`PR_CONSULTA_RSGOS_SGMNTO`); (3) valida la solicitud con `FU_VALIDA_SOLICITUD` (deuda previa, arrendatario estudiado, póliza vigente/de sucursal correcta, pago de primas en póliza individual); (4) informa si el contrato ya fue revisado (`DTLLE_DCMNTOS_SNSTRO`); (5) consulta las marcas de **póliza de desempleo** y **período de carencia** (`PKG_SINIESTRO_DESEMPLEO`) y (6) obtiene el estado vigente de la póliza de desempleo del arrendatario (`PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo`) para el campo `DVA.POLDESEMPLEO`.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["DVA_NMRO_SLCTUD WHEN-VALIDATE-ITEM"] --> B["Reinicia POLIZA_DESEMPLEO, PRDO_CARENCIA, MARCA_POLIZA"]
    B --> C["PR_CONSULTA_RSGOS_SGMNTO"]
    C --> D{"FU_VALIDA_SOLICITUD"}
    D -->|"FALSE"| E["La Solicitud Es Invalida - raise TRUE"]
    D -->|"TRUE"| F{"Existe DTLLE_DCMNTOS_SNSTRO?"}
    F -->|"Si"| G["El contrato ya fue revisado y aprobado - info"]
    F -->|"No"| H{"FUN_TIENE_POLDES_VIGENTE = S?"}
    G --> H
    H -->|"Si"| I["POLIZA_DESEMPLEO = SI; MARCA_POLIZA = D; mensaje info"]
    H -->|"No"| J{"FUN_TIENE_PERI_CARENCIA = S?"}
    I --> J
    J -->|"Si"| K["PRDO_CARENCIA = SI; mensaje info"]
    J -->|"No"| L["Arrendatario P, si no existe I"]
    K --> L
    L --> M{"Tiene arrendatario?"}
    M -->|"Si"| N["PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo 3, 33, 506"]
    M -->|"No"| O["POLDESEMPLEO = N"]
    N --> P["DVA.POLDESEMPLEO = V_ESTDO_VGNTE"]
```

#### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Descripción |
|--------|------|------|----------|-------------|
| DVA | `DVA_NMRO_SLCTUD` | Number(11), Required | Insert sí / Update no | Número de solicitud del contrato de arrendamiento |
| DVA | `POLIZA_DESEMPLEO` | Display, Char(2) | No | `'SI'` cuando hay póliza de desempleo vigente |
| DVA | `PRDO_CARENCIA` | Display, Char(2) | No | `'SI'` cuando la solicitud está en período de carencia |
| DVA | `MARCA_POLIZA` | Char(1), no DB | No | `'D'` = póliza de desempleo (se copia a `SNA_MARCA_POLIZA` en el alta) |
| DVA | `POLDESEMPLEO` | Display, Char(2) | No | Estado vigente de la póliza de desempleo (OUT `V_ESTDO_VGNTE`) o `'N'` |
| DVA | `TIPO_POLIZA` | Char(1) | No | `PLZAS.POL_TPOPLZA` (`'I'` individual, `'C'` colectiva) |
| DVA | `VIGENCIA_FINAL`, `VIGENCIA_INICIAL`, `FCHA_HSTA_ACTUAL` | Date | No | Vigencias de la póliza (`POL_FCHA_HSTA_INCIAL`, `POL_FCHA_DSDE_ACTUAL`) |
| DVA | `DVA_NMRO_PLZA`, `DVA_CLSE_PLZA`, `DVA_RAM_CDGO` | DB | No | Póliza resuelta (`IBUSCA_POLIZA`) |
| SNA | `SNA_NMRO_PLZA`, `SNA_CLSE_PLZA`, `SNA_RAM_CDGO`, `SNA_POLIZA_SIMON` | DB / no DB | No | Espejo de la póliza para el aviso; `SNA_POLIZA_SIMON` = `PLZAS.POL_POLIZA_SIMON` |
| DVA | `PRS_TPO_IDNTFCCION1`, `PRS_NMRO_IDNTFCCION1`, `PRS_NMBRE1`, `PRS_*` | No DB | No | Arrendatario principal y persona de la póliza |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición | Mensaje |
|----|-----------|-------------|-----------|---------|
| RN-011 | Validación de campo | La solicitud debe ser válida según `FU_VALIDA_SOLICITUD` | `IF NOT FU_VALIDA_SOLICITUD` | "La Solicitud Es Invalida" (raise) |
| RN-012 | Validación de estado | Si ya existe un aviso para la misma solicitud y fecha de mora, la solicitud es inválida | `SELECT SNA_NMRO_SNSTRO ... SNA_FCHA_SNSTRO = FECHA_MORA` encuentra fila | "Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: <fecha>" |
| RN-013 | Integridad | Si hay una deuda `'01'` previa **sin** aviso asociado, `FU_VALIDA_SOLICITUD` la **borra** (`DELETE DDAS_VGNTES_ARRNDMNTOS`) antes de continuar | `NO_DATA_FOUND` en el SELECT de `AVSOS_SNSTROS` | (sin mensaje) |
| RN-014 | Validación de estado | La solicitud debe haber sido estudiada (arrendatario encontrado) | `IBUSCA_ARRENDATARIO` → `P_RESUL = FALSE` | "La Solicitud no ha sido Estudiada" |
| RN-015 | Control de acceso | La póliza debe pertenecer a la sucursal/compañía del parámetro | `SELECT ... FROM PLZAS WHERE POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA` → `NO_DATA_FOUND` | "No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal" |
| RN-016 | Validación de estado | Póliza individual (`TIPO_POLIZA = 'I'`) con vigencia vencida a la fecha de mora no admite siniestros | `ESTADO IN ('V','P')` y `V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA` | "La póliza Individual no se encuentra vigente. No se pueden registrar siniestros." |
| RN-017 | Validación de estado | Póliza individual con póliza SIMON debe tener las primas pagadas | `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(:SNA_POLIZA_SIMON) = 'N'` | "No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas." |
| RN-018 | Cálculo condicional | Desempleo (GGM 29/01/2018): `FUN_TIENE_POLDES_VIGENTE = 'S'` → `POLIZA_DESEMPLEO = 'SI'`, `MARCA_POLIZA = 'D'` | PKG_SINIESTRO_DESEMPLEO | "LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO" (info) |
| RN-019 | Cálculo condicional | Carencia: `FUN_TIENE_PERI_CARENCIA = 'S'` → `PRDO_CARENCIA = 'SI'` | PKG_SINIESTRO_DESEMPLEO | "LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA" (info) |
| RN-020 | Cálculo condicional | Marca 23788 (MABO 21/03/2019): el arrendatario de referencia es el `'P'` (principal); si no existe se usa el `'I'`; con alguno de ellos se consulta `prc_dat_plza_dsmpleo(3,33,506,...)` y `POLDESEMPLEO := V_ESTDO_VGNTE`; sin arrendatario o ante cualquier excepción `POLDESEMPLEO := 'N'` | `SELECT ... FROM arrndtrios WHERE arr_nmro_slctud = :DVA.DVA_nmro_SLCTUD AND arr_tpo_arrndtrio IN ('P'/'I')` | — |

#### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `DDAS_VGNTES_ARRNDMNTOS` | SELECT / **DELETE** | Cursor `C_DDAS_VGNTES` (outer join con `AMPROS_SNSTROS`, amparo `'01'`); borra la deuda `'01'` huérfana |
| `AVSOS_SNSTROS` | SELECT | Existencia de aviso por `SNA_NMRO_ITEM` y `SNA_FCHA_SNSTRO = FECHA_MORA` |
| `DTLLE_DCMNTOS_SNSTRO` | SELECT COUNT | `DDS_NMRO_ITEM = :DVA_NMRO_SLCTUD` |
| `PLZAS` | SELECT | `POL_NMRO_PLZA, POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL, POL_FCHA_HSTA_ACTUAL, POL_POLIZA_SIMON` |
| `ARRNDTRIOS`, `SLCTDES_ESTDIOS` | SELECT | Arrendatario y póliza de la solicitud si `IBUSCA_POLIZA` no resuelve (ramo `'12'`, clase `'00'`) |
| `RSGOS_SGMNTO` | SELECT | `PR_CONSULTA_RSGOS_SGMNTO` |

#### Integraciones

| Paquete / Unidad | Llamada | Parámetros |
|------------------|---------|------------|
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` | `(IN solicitud) RETURN 'S'/'N'` | `:DVA_NMRO_SLCTUD` |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA` | `(IN solicitud) RETURN 'S'/'N'` | `:DVA_NMRO_SLCTUD` |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES` | `(IN solicitud) RETURN DATE` | Se usa en `SNA.PRE-INSERT` (F5) |
| `PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo` | `(IN 3 compañía, IN 33 sección, IN 506 ramo, IN tipo_id, IN nmro_id, IN solicitud, OUT nmro_plza_simon, OUT fcha_inicio_vigencia, OUT fcha_final_vigencia, OUT estado_plza_simon, OUT estado_carencia, OUT estado_vigente, OUT mensaje)` | Constantes 3/33/506 **hardcodeadas** |
| `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` | `(IN poliza_simon) RETURN 'S'/'N'` | `:SNA_POLIZA_SIMON` |
| `PK_TERCEROS.F_NOMBRES` | `(numero, tipo)` | Nombre en `SELECT` de `FU_VALIDA_SOLICITUD` |
| `IBUSCA_ARRENDATARIO`, `IBUSCA_POLIZA` | ver F2 | — |
| `PKG_ANALISIS.FUN_VALORLMTESLCTUD` | — | **Solo en comentario** (uriel garcia 28/04/2010, alerta de límite especial) — no activo |

**Código fuente no visible:** los cuerpos de `PKG_SINIESTRO_DESEMPLEO`, `PKG_POLIZA_DESEMPLEO`, `PKG_OPERACION`; solo se documenta el contrato por uso.

#### Triggers y Procedimientos Participantes

```plsql
-- DVA_NMRO_SLCTUD.WHEN-VALIDATE-ITEM (línea 2251)
DECLARE
  EXISTE  NUMBER;
  l_paso  VARCHAR2(4000);
  l_prog  VARCHAR2(500);
  l_obsr  VARCHAR2(4000);
  l_linea NUMBER;
  l_vig   NUMBER;
  l_exc   EXCEPTION;
  -- uriel garcia 28042010. genera alerta cuando la solicitud tiene limite especial
  --  v_ValorLimite number := pkg_analisis.fun_ValorLmteSlctud (:dva.dva_nmro_slctud,'I');
BEGIN
  :POLIZA_DESEMPLEO := NULL;
  :PRDO_CARENCIA    := NULL;
  :MARCA_POLIZA     := NULL;

  ----------------> MANTIS 50163 <----------------
  PR_CONSULTA_RSGOS_SGMNTO;
  l_prog := 'DVA_NMRO_SLCTUD-WHENVALIDATE';
  IF NOT FU_VALIDA_SOLICITUD THEN
    MOSTRAR_MENSAJE('La Solicitud Es Invalida ','E',TRUE);
  END IF ;

  SELECT COUNT(8) INTO EXISTE
    FROM DTLLE_DCMNTOS_SNSTRO
   WHERE DDS_NMRO_ITEM = :DVA_NMRO_SLCTUD;
  IF NVL(EXISTE,0) > 0 THEN
    MOSTRAR_MENSAJE('El contrato ya fue revisado y aprobado.. ','I',FALSE);
  END IF;

  -- POLIZA DE DESEMPLEO 29/01/2018  GGM
  IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(:DVA_NMRO_SLCTUD) = 'S' THEN
    :POLIZA_DESEMPLEO := 'SI';
    :MARCA_POLIZA := 'D';
    MOSTRAR_MENSAJE('LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO','I',FALSE);
  END IF;
  IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(:DVA_NMRO_SLCTUD) = 'S' THEN
    :PRDO_CARENCIA := 'SI';
    MOSTRAR_MENSAJE('LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA','I',FALSE);
  END IF;

  -- 23788_SAI_marca_desempleo MABO 21/03/2019  (INICIO)
  DECLARE
    V_TPO_IDNTFCCION    VARCHAR2(3);
    V_NMRO_IDNTFCCION   NUMBER;
    V_MNRO_PLZA_SMON    NUMBER;
    V_FCHA_INCIO_VGNCIA DATE;
    V_FCHA_FNAL_VGNCIA  DATE;
    V_ESTDO_PLZA_SMON   VARCHAR2(50);
    V_ESTDO_CRNCIA      VARCHAR2(50);
    V_ESTDO_VGNTE       VARCHAR2(50);
    V_MNSJE             VARCHAR2(50);
  BEGIN
    BEGIN
      :DVA.POLDESEMPLEO := NULL;
      select arr.arr_tpo_idntfccion, arr.arr_nmro_idntfccion
        into V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION
        from arrndtrios arr
       where arr.arr_nmro_slctud  = :DVA.DVA_nmro_SLCTUD
         and arr.arr_tpo_arrndtrio in ('P');
    EXCEPTION WHEN NO_DATA_FOUND THEN
      BEGIN
        select arr.arr_tpo_idntfccion, arr.arr_nmro_idntfccion
          into V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION
          from arrndtrios arr
         where arr.arr_nmro_slctud  = :DVA.DVA_nmro_SLCTUD
           and arr.arr_tpo_arrndtrio in ('I');
      EXCEPTION WHEN OTHERS THEN
        V_TPO_IDNTFCCION := NULL;
        V_NMRO_IDNTFCCION := NULL;
      END;
    END;

    IF V_TPO_IDNTFCCION IS NOT NULL THEN
      BEGIN
        V_ESTDO_VGNTE := 'N';
        PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo(3,       -- P_CMPNIA
                         33,                                -- P_SCCION
                         506,                               -- P_RMO
                         V_TPO_IDNTFCCION,
                         V_NMRO_IDNTFCCION,
                         :DVA.DVA_nmro_SLCTUD,
                         V_MNRO_PLZA_SMON,
                         V_FCHA_INCIO_VGNCIA,
                         V_FCHA_FNAL_VGNCIA,
                         V_ESTDO_PLZA_SMON,
                         V_ESTDO_CRNCIA,
                         V_ESTDO_VGNTE,
                         V_MNSJE);
        :DVA.POLDESEMPLEO := V_ESTDO_VGNTE;
      EXCEPTION WHEN OTHERS THEN
        :DVA.POLDESEMPLEO := 'N';
      END;
    ELSE
      :DVA.POLDESEMPLEO := 'N';
    END IF;
  END;
  -- 23788_SAI_marca_desempleo MABO 21/03/2019  (FINAL)
exception
  when others then
    mostrar_mensaje('Error en dva_nmro_slctud  '||sqlerrm,'e',true);
end;
```

```plsql
-- FU_VALIDA_SOLICITUD (línea 10622) — variables locales y cursor
FUNCTION FU_VALIDA_SOLICITUD RETURN BOOLEAN IS
BEGIN
  DECLARE
    P_TPO_IDNTFCCION   VARCHAR2(2);   P                  PLZAS.POL_NMRO_PLZA%TYPE;
    P_NMRO_IDNTFCCION  NUMBER(12);    P_NMBRE            VARCHAR(100);
    P_RESUL            BOOLEAN;       P_TPO_IDNTFCCION1  VARCHAR2(2);
    P_NMRO_IDNTFCCION1 NUMBER(12);    P_NMBRE1           VARCHAR(100);
    P_VALIDA           BOOLEAN;       x DATE;  Y NUMBER(10);
    P_NMRO_PLZA        NUMBER(10);    P_CLSE_PLZA VARCHAR2(2);  P_RAM_CDGO VARCHAR2(2);
    ESTADO             PLZAS.POL_ESTADO_PLZA%TYPE;
    SALDO              CRTFCDOS.CER_VLOR_SLDO%TYPE;
    FECHA_MORA         DATE;   SIN NUMBER;   V_PAGO VARCHAR2(1);
    V_POLIZA_SIMON     NUMBER; V_POL_FCHA_HSTA_ACTUAL DATE;

    CURSOR C_DDAS_VGNTES IS
      SELECT DVA_FCHA_DSCPCION, DVA_FCHA_MRA
        FROM DDAS_VGNTES_ARRNDMNTOS, AMPROS_SNSTROS
       WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_ESTDO = '01' AND
             DVA_NMRO_SLCTUD = AMS_NMRO_ITEM(+) AND
             DVA_FCHA_MRA = AMS_FCHA_MRA(+) AND AMS_CDGO_AMPRO(+) = '01';
  BEGIN
    P_VALIDA := TRUE;
    -- Paso 1: deuda vigente existente
    BEGIN
      OPEN C_DDAS_VGNTES;
      FETCH C_DDAS_VGNTES INTO x, fecha_mora;
      IF C_DDAS_VGNTES%FOUND THEN
        BEGIN
          SELECT SNA_NMRO_SNSTRO INTO SIN
            FROM AVSOS_SNSTROS
           WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = FECHA_MORA;
          P_VALIDA := FALSE;
          MOSTRAR_MENSAJE('Ya existe un Siniestro Vigente para la Solicitud'||' FECHA MORA: '|| FECHA_MORA,'E',FALSE);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            DELETE DDAS_VGNTES_ARRNDMNTOS
             WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = FECHA_MORA;
        END;
      END IF;
      CLOSE C_DDAS_VGNTES;
    END;
    -- Paso 2: arrendatario estudiado  (IBUSCA_ARRENDATARIO) → PRS_*1 o 'La Solicitud no ha sido Estudiada'
    -- Paso 3: póliza (IBUSCA_POLIZA) y lectura de PLZAS (ver bloque siguiente)
    ...
```

Pasos 3 a 5 de `FU_VALIDA_SOLICITUD`:

| # | Paso | Detalle |
|---|------|---------|
| 1 | Deuda vigente | Abre `C_DDAS_VGNTES`; si hay fila y hay aviso → `P_VALIDA := FALSE` + mensaje; si no hay aviso → **elimina la cabecera** `DDAS_VGNTES_ARRNDMNTOS` de esa fecha de mora |
| 2 | Arrendatario | `IBUSCA_ARRENDATARIO`; si `P_RESUL` carga `PRS_*1`; si no, `PRS_*1 := NULL`, `P_VALIDA := FALSE` y "La Solicitud no ha sido Estudiada" (`FALSE`) |
| 3 | Póliza | `IBUSCA_POLIZA(solicitud, tpo1, nmro1, nombre1, OUT resul, OUT plza, OUT clse, OUT ramo, OUT poliza_simon)` |
| 4 | Lectura de `PLZAS` | `INTO P, :TIPO_POLIZA, ESTADO, :VIGENCIA_FINAL, :DVA.VIGENCIA_INICIAL, V_POL_FCHA_HSTA_ACTUAL, :SNA.SNA_POLIZA_SIMON` filtrando por póliza, clase, ramo, sucursal y compañía del parámetro |
| 5 | Póliza individual (`'I'`) | `ESTADO NOT IN ('V','P')` → rama `null` (mensaje comentado); `ELSIF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA` → "La póliza Individual no se encuentra vigente…"; si `SNA_POLIZA_SIMON` no es nulo → `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` = `'N'` → bloqueo por primas pendientes (el chequeo por `CRTFCDOS.CER_VLOR_SLDO` está **comentado**) |
| 6 | Asignación | Si `P_RESUL`: `PRS_* := …1`, `DVA_NMRO_PLZA/CLSE/RAM`, `SNA_NMRO_PLZA/CLSE/RAM` con la póliza; si no, lee `ARRNDTRIOS` + `SLCTDES_ESTDIOS` con clase `'00'` y ramo `'12'` (constantes) |
| 7 | Retorno | `RETURN(P_VALIDA)` |

**Variables locales de `WHEN-VALIDATE-ITEM`:** `EXISTE NUMBER`; `l_paso VARCHAR2(4000)`, `l_prog VARCHAR2(500)`, `l_obsr VARCHAR2(4000)`, `l_linea NUMBER`, `l_vig NUMBER`, `l_exc EXCEPTION` (**declaradas y casi sin uso**: solo `l_prog` se asigna); bloque interno: `V_TPO_IDNTFCCION VARCHAR2(3)`, `V_NMRO_IDNTFCCION NUMBER`, `V_MNRO_PLZA_SMON NUMBER`, `V_FCHA_INCIO_VGNCIA/V_FCHA_FNAL_VGNCIA DATE`, `V_ESTDO_PLZA_SMON/V_ESTDO_CRNCIA/V_ESTDO_VGNTE/V_MNSJE VARCHAR2(50)`.

**Inconsistencias / gotchas de F3:**

1. **Efecto de escritura en una validación:** `FU_VALIDA_SOLICITUD` ejecuta un `DELETE` sobre `DDAS_VGNTES_ARRNDMNTOS` (cabecera huérfana) dentro de un `WHEN-VALIDATE-ITEM`; no hay `COMMIT` inmediato, queda en la transacción de la forma (se confirma o revierte con ella).
2. `PERMISO`/`TIPO_POLIZA`: la rama `ESTADO NOT IN ('V','P')` quedó en `null` (mensaje comentado); sólo el segundo criterio (`POL_FCHA_HSTA_ACTUAL <= fecha mora`) bloquea.
3. `P_CODIGO_COMPAÑIA` incluye la `Ñ` en el nombre del parámetro (`:PARAMETER.P_CODIGO_COMPAÑIA`): relevante para migración (nombres con caracteres no ASCII).
4. Constantes mágicas en las llamadas: `prc_dat_plza_dsmpleo(3, 33, 506, …)` (compañía/sección/ramo de desempleo) y ramo `'12'`/clase `'00'` en el respaldo de `ARRNDTRIOS`.
5. `uriel garcia 28/04/2010`: alerta de límite especial (`pkg_analisis.fun_ValorLmteSlctud`) comentada; ya no se informa el límite especial en este punto.

---


<!-- doc L1550-L2097 -->
### F4. Fecha de Aviso, Fecha de Pago, Período y Fecha de Mora

#### Descripción

Tras validar la solicitud, el usuario digita la **fecha de aviso** (`DRV_FCHA_AVISO`, ítem calculado no persistente) y la **fecha de mora** (`DVA_FCHA_MRA`). Al pasar de `DRV_FCHA_AVISO` con `KEY-NEXT-ITEM` la forma:

1. Informa si existe un siniestro previo objetado (`SNA_ESTDO_SNSTRO='09'` y `SNA_ESTDO_PGO='03'`).
2. Consulta la fecha de pago y período con `PKG_SINIESTROS.FUN_FCHA_PAGO` (Mantis "pagos anticipados", GGM 13/03/2012).
3. Si `GLOBAL.ADICIONALES = 'N'` calcula el rango `DVA_FCHA_DSDE`–`DVA_FCHA_HSTA` (primer día del **mes anterior** al de la fecha de aviso hasta el último día del mes del aviso) y propone `DVA_FCHA_MRA = DVA_FCHA_DSDE` si estaba vacía; si `ADICIONALES <> 'N'` (amparos adicionales) la mora es la fecha de aviso y el cursor salta directo a `AMS_CDGO_AMPRO`.
4. En una fila nueva (`RECORD_STATUS = 'INSERT'` y `GLOBAL.YA_GENERO = 'N'`) dispara `PR_BUSCAR_RSGOS_VGNTES` (F10), reconcilia la póliza tras una cesión y verifica que la póliza SIMON no sea provisoria ni anulada.
5. Para pólizas individuales valida que la fecha hasta no exceda la vigencia final.

Después, al salir de `DVA_FCHA_MRA`, se valida contra: 6 meses hacia atrás, fecha de aviso, fecha de ingreso al seguro (`FUN_FCHA_INGRSO`), siniestro duplicado, siniestro con fecha de mora más reciente (SPPC 31/10/2023) y pagos anteriores (`PR_VALIDA_PAGO_ANTERIOR`).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["DRV_FCHA_AVISO WHEN-VALIDATE-ITEM"] --> B{"Aviso mayor a SYSDATE?"}
    B -->|"Si"| B1["La Fecha de Aviso no Puede ser Mayor a la Fecha Actual - E, FALSE"]
    B -->|"No"| C{"Form_Status distinto de QUERY?"}
    B1 --> C
    C -->|"Si"| D["VERIFICAR_SIN_ANTERIOR solicitud, fecha mora"]
    C -->|"No"| E["KEY-NEXT-ITEM"]
    D --> E
    E --> F["Bloque 1: siniestro objetado previo - info"]
    F --> G["PKG_SINIESTROS.FUN_FCHA_PAGO plza, clse, ramo, OUT PRDO"]
    G --> H{"ADICIONALES = N?"}
    H -->|"Si"| I["HSTA = LAST_DAY aviso; DSDE = primer dia del mes anterior; MRA = DSDE si nula"]
    H -->|"No"| J["MRA = aviso; SNA.SNA_FCHA_AVSO = aviso; GO_BLOCK AMS, GO_ITEM AMS_CDGO_AMPRO"]
    I --> K{"SNA_FCHA_PGO nula?"}
    J --> K
    K -->|"Si"| K1["Limpia aviso, mora, pago, periodo - error raise TRUE"]
    K -->|"No"| L{"RECORD_STATUS INSERT y YA_GENERO N?"}
    L -->|"Si"| M["PR_BUSCAR_RSGOS_VGNTES; cesion; PLZAS.POL_POLIZA_SIMON; F_POLIZA_PROVISORIA"]
    L -->|"No"| N["NEXT_ITEM"]
    M --> N
    N --> O{"TIPO_POLIZA = I?"}
    O -->|"Si"| P["Valida DVA_FCHA_HSTA contra VIGENCIA_FINAL"]
    O -->|"No"| Q["Bloque 2 duplicado: recalcula fechas y repite PR_BUSCAR_RSGOS_VGNTES"]
    P --> Q
    Q --> R["DVA_FCHA_MRA PRE-TEXT-ITEM: ANT_FCHA_MRA = DVA_FCHA_MRA"]
    R --> S["DVA_FCHA_MRA WHEN-VALIDATE-ITEM y KEY-NEXT-ITEM"]
```

#### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Descripción |
|--------|------|------|----------|-------------|
| DVA | `DRV_FCHA_AVISO` | Date, Required, no DB, Initial `$$DATE$$`, DD/MM/YYYY | Sí | Fecha de aviso del siniestro; copia a `SNA_FCHA_AVSO` (`Copy Value from Item`) |
| DVA | `DVA_FCHA_MRA` | Date, Required, DB | Insert sí / Update sí | Fecha de mora de la deuda (llave con la solicitud) |
| DVA | `ANT_FCHA_MRA` | Date, no DB | Sí | Valor previo de la fecha de mora (`PRE-TEXT-ITEM`) |
| DVA | `DVA_FCHA_DSDE`, `DVA_FCHA_HSTA` | Date, DB | Calculados | Rango del mes de cobro |
| SNA | `SNA_FCHA_AVSO` | Date, Required, DB | Sí | Fecha de aviso persistida (`Copy Value from Item DRV_FCHA_AVISO`) |
| SNA | `SNA_FCHA_PGO` | Date, no DB | Calculado | Fecha de pago devuelta por `FUN_FCHA_PAGO` |
| SNA | `SNA_PRDO` | Char(6), no DB | Calculado | Período (`PRDO` OUT de `FUN_FCHA_PAGO`) |
| DVA | `GLOBAL.ADICIONALES`, `GLOBAL.YA_GENERO`, `GLOBAL.SUMAR`, `GLOBAL.CAMBIO_FECHA` | Global | — | Banderas de control |
| DVA | `TIPO_POLIZA`, `VIGENCIA_FINAL` | no DB | No | Validación de póliza individual |
| DVA | `SNSTRO_DOBLE` | Char(1), Initial `N` | No | Marca de doble reporte (`VERIFICAR_SIN_ANTERIOR`) |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje | Origen |
|----|-----------|-------------|------------------|---------|--------|
| RN-021 | Validación de campo | La fecha de aviso no puede ser futura | `:DRV_FCHA_AVISO > SYSDATE` | "La Fecha de Aviso no Puede ser  Mayor a la Fecha Actual" (`E`, `FALSE`: **no bloquea**) | `DRV_FCHA_AVISO` WVI |
| RN-022 | Validación de campo | La fecha de mora no puede ser anterior a 6 meses (180 días) | `:DVA_FCHA_MRA < (SYSDATE - 180)` | "La Fecha de Mora no Puede ser menor a 6 meses" (`TRUE`) | `DVA_FCHA_MRA` WVI y KEY-NEXT-ITEM |
| RN-023 | Validación de campo | La fecha de mora no puede ser posterior a la fecha de aviso | `:DVA_FCHA_MRA > :DRV_FCHA_AVISO` | "La Fecha de Mora no Puede ser  Mayor a la Fecha de Aviso" (`TRUE`) | `DVA_FCHA_MRA` WVI |
| RN-024 | Validación de campo | La fecha de mora no puede ser anterior al ingreso al seguro (Mantis 5151, GGM 20/02/2012) | `TRUNC(:DVA_FCHA_MRA) < TRUNC(FUN_FCHA_INGRSO(solicitud,plza,clse,ramo,'01'))` | "La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro" | `DVA_FCHA_MRA` KEY-NEXT-ITEM |
| RN-025 | Integridad | No puede existir ya un aviso con la misma solicitud y fecha de mora | `SELECT 'S' FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM=:DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO=:DVA_FCHA_MRA` | "El siniestro ya ha sido ingresado. Existe el número de la solicitud y la fecha de mora creados." | `DVA_FCHA_MRA` KEY-NEXT-ITEM |
| RN-026 | Validación de estado | SPPC 31/10/2023: la mora debe ser posterior a la del último siniestro con amparo básico `'01'` | `:DVA_FCHA_MRA <= MAX(sna_fcha_snstro)` | "Existe un siniestro con fecha de mora  mas reciente <fecha>. No se puede grabar este siniestro." + `EXIT_FORM(NO_COMMIT,FULL_ROLLBACK)` | `DVA_FCHA_MRA` KEY-NEXT-ITEM y `VERIFICAR_SIN_ANTERIOR` |
| RN-027 | Validación de estado | El rango de mora no puede estar ya pagado por un siniestro anterior | `PR_VALIDA_PAGO_ANTERIOR(...) = 'S'` | "El rango de la fecha ya ha sido pagado en otro siniestro" + `CLEAR_FORM(no_commit, full_rollback)` | `DVA_FCHA_MRA` KEY-NEXT-ITEM |
| RN-028 | Validación de estado | La póliza SIMON no puede ser provisoria ni estar anulada | `F_POLIZA_PROVISORIA(3,37,486,...)`: `V_PROVISORIA='S'` / `V_ANUPOL='S'` | "La Póliza esta provisoria…" / "La Póliza esta Anulada…" (Emisión) | `DRV_FCHA_AVISO` KEY-NEXT-ITEM |
| RN-029 | Validación de estado | Póliza individual: el mes de `DVA_FCHA_HSTA` no puede coincidir con el mes de fin de vigencia ni ser anterior a ella (GGM 05/12/2012, pagos anticipados) | `TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') = TO_CHAR(:VIGENCIA_FINAL,'MMYYYY')` o `TRUNC(:DVA_FCHA_HSTA) < TRUNC(:VIGENCIA_FINAL)` | "La fecha de terminación de la vigencia de la póliza es : <fecha>" | `DRV_FCHA_AVISO` KEY-NEXT-ITEM |
| RN-030 | Cálculo condicional | Si `SNA_FCHA_PGO` queda nula (sin fecha de pago) se limpian aviso, mora, pago y período y se aborta | `:SNA_FCHA_PGO IS NULL` | "Error en la  consulta de la fecha de pago." / "No encontro fecha de pago .." | KEY-NEXT-ITEM y `SNA_FCHA_AVSO` WVI |

#### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `AVSOS_SNSTROS` | SELECT | `MAX(SNA_FCHA_AVSO)` de siniestros objetados (`SNA_ESTDO_SNSTRO='09' AND SNA_ESTDO_PGO='03'`); duplicado por mora; `MAX(sna_fcha_snstro)` con join a `AMPROS_SNSTROS` (`ams_cdgo_ampro='01'`); conteo del mes anterior en `VERIFICAR_SIN_ANTERIOR` |
| `RSGOS_VGNTES` | SELECT | `RVI_NMRO_PLZA` por `RVI_NMRO_ITEM`: reconciliación de póliza tras cesión (SPPC 19/01/2008) |
| `PLZAS` | SELECT | `POL_POLIZA_SIMON` por `POL_NMRO_PLZA` |
| `SLCTDES_ESTDIOS` | SELECT | `SES_NMRO_PLZA, SES_CLSE_PLZA, SES_RAM_CDGO` si `SNA_NMRO_PLZA` es nulo (`SNA_FCHA_AVSO` WVI) |
| `LQDCNES_DTLLE`, `VLRES_LQDCION` | SELECT | `PR_VALIDA_PAGO_ANTERIOR` (cursor `c_lqdcnes`) y `VERIFICAR_SIN_ANTERIOR` |
| `VLRES_SNSTROS`, `VLRES_PRDCTO` | SELECT | `VERIFICAR_SIN_ANTERIOR`: máximo de períodos del amparo `'01'` con `VPR_TPO_VLOR='S'` |

#### Integraciones

| Paquete / Unidad | Llamada y parámetros |
|------------------|----------------------|
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | `(IN :SNA_NMRO_PLZA, IN :SNA_CLSE_PLZA, IN :SNA_RAM_CDGO, OUT PRDO VARCHAR2(6)) RETURN DATE` — asigna `:SNA_FCHA_PGO` y `:SNA_PRDO` |
| `PKG_SINIESTROS.FUN_CONSULTA_PERIODO` | `(IN nmro_plza, IN clse_plza, IN ram_cdgo) RETURN VARCHAR2(6)` — usada por `TRAER_PERIODOS` |
| `SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA` | `(IN cia, IN seccion, IN ramo, IN poliza_simon, OUT provisoria, OUT termok, OUT anupol)` — dentro de `F_POLIZA_PROVISORIA(3, 37, 486, …)` |
| `FUN_FCHA_INGRSO` | `(solicitud, plza, clse, ramo, '01') RETURN DATE` — **código fuente no visible** |
| `PR_BUSCAR_RSGOS_VGNTES`, `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA` | F10 |
| `FU_RESTA_MES30` | usada por `TRAER_PERIODOS` — **código fuente no visible** |

#### Triggers y Procedimientos Participantes

```plsql
-- DRV_FCHA_AVISO.WHEN-VALIDATE-ITEM (línea 2410)
DECLARE
  V_FECHA DATE;  l_fecha DATE;  l_obsr VARCHAR2(4000);
BEGIN
  IF :DRV_FCHA_AVISO > SYSDATE THEN
    MOSTRAR_MENSAJE('La Fecha de Aviso no Puede ser  Mayor a la Fecha Actual','E',FALSE);
  END IF;
  IF NOT :System.Form_Status = 'QUERY' THEN
    VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA);
  END IF;
END;
```

```plsql
-- DRV_FCHA_AVISO.KEY-NEXT-ITEM (línea 2430) — PRIMER bloque BEGIN..END (con validaciones extra)
DECLARE
  V_POLIZA NUMBER;  FECHA DATE;  V_PROVISORIA VARCHAR2(1);
  V_TERMOK VARCHAR2(1);  V_ANUPOL VARCHAR2(1);
BEGIN
  BEGIN
   IF :DRV_FCHA_AVISO IS NOT NULL THEN
     BEGIN
        DECLARE
        DIAS NUMBER(2);  FECHA DATE;  MENSAJE VARCHAR2(50);  PRDO VARCHAR2(6);
        BEGIN
            BEGIN
              SELECT MAX(SNA_FCHA_AVSO) INTO FECHA
                FROM AVSOS_SNSTROS
               WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
                 AND SNA_ESTDO_SNSTRO = '09'
                 AND SNA_ESTDO_PGO = '03';
              IF FECHA IS NOT NULL THEN
                MOSTRAR_MENSAJE('Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso  '||fecha,'I',FALSE);
              END IF;
            EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
            END;
            -- GGM. 13/03/2012 PAGOS ANTICIPADOS
            --:SNA_FCHA_PGO := FU_BUSCAR_FCHA_PGO(:DRV_FCHA_AVISO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO ,MENSAJE,PRDO );
            BEGIN
              :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
            EXCEPTION WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
            END;
            :SNA_PRDO := PRDO;

           IF :GLOBAL.ADICIONALES = 'N' THEN
            :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO);  -- PARA SUBSANACIONES 11/03/2014  GGM.
            :DVA_FCHA_DSDE := :DVA_FCHA_HSTA -31;
            FECHA := :DVA_FCHA_DSDE ;
            DIAS  := TO_NUMBER(TO_CHAR(FECHA,'dd'));
            :DVA_FCHA_DSDE := FECHA-DIAS+1;
            IF :DVA_FCHA_MRA IS NULL THEN
              :DVA_FCHA_MRA  := :DVA_FCHA_DSDE;
            END IF;
           ELSE
              :DVA_FCHA_MRA := :DRV_FCHA_AVISO;
              GO_BLOCK('SNA');
              FIRST_RECORD;
              :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO;
              GO_BLOCK('AMS');
              GO_ITEM('AMS_CDGO_AMPRO');
           END IF;
           IF :SNA_FCHA_PGO IS NULL THEN
              :DRV_FCHA_AVISO := NULL;  :DVA_FCHA_MRA := NULL;
              :SNA_FCHA_PGO := NULL;    :SNA_PRDO := NULL;
              MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'E',TRUE);
           END IF;
         END;
     END;
   END IF;
   IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N'  THEN
      PR_BUSCAR_RSGOS_VGNTES;
      --TRAER_ULTIMO_AUMENTO;
      -- se debe incluir validación para la cesión porque cuando se presentaba y la fecha de mora era menor a la fecha de la
      -- novedad se iba la histórico y traía todos los valores incluyendo la póliza que estaba antes de la cesión. SPPC. 19/01/2008.
      BEGIN
        SELECT RVI_NMRO_PLZA INTO V_POLIZA
          FROM RSGOS_VGNTES
         WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD;
        IF V_POLIZA != :DVA_NMRO_PLZA THEN
          :DVA_NMRO_PLZA := V_POLIZA;
          :SNA_NMRO_PLZA := V_POLIZA;
        END IF;
      EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
      END;
      BEGIN
        SELECT POL_POLIZA_SIMON INTO :SNA_POLIZA_SIMON
          FROM PLZAS
         WHERE POL_NMRO_PLZA = V_POLIZA;
        IF :SNA_POLIZA_SIMON IS NOT NULL THEN
          V_PROVISORIA := F_POLIZA_PROVISORIA(3,37,486,:SNA_POLIZA_SIMON ,V_TERMOK,V_ANUPOL);
          IF V_PROVISORIA = 'S' THEN
            MOSTRAR_MENSAJE('La Póliza esta provisoria no puede ingresar el siniestro. Verifique con Emisión ','E',TRUE);
          END IF;
          IF V_ANUPOL = 'S' THEN
            MOSTRAR_MENSAJE('La Póliza esta Anulada no puede ingresar el siniestro. Verifique con Emisión ','E',TRUE);
          END IF;
        END IF;
      EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
      END;
      NEXT_ITEM;
   ELSE
      NEXT_ITEM;
   END IF;
  END;

  IF :TIPO_POLIZA = 'I' THEN
    -- Validación fecha hasta póliza individual (ajuste pagos anticipados) GGM. 05/12/2012
    IF TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') = TO_CHAR(:VIGENCIA_FINAL,'MMYYYY') THEN
       MOSTRAR_MENSAJE('La fecha de terminación de la vigencia de la póliza es : '||:VIGENCIA_FINAL,'E',TRUE);
    ELSE
      IF TRUNC(:DVA_FCHA_HSTA) < TRUNC(:VIGENCIA_FINAL) THEN
        MOSTRAR_MENSAJE('La fecha de terminación de la vigencia de la póliza es : '||:VIGENCIA_FINAL,'E',TRUE);
      END IF;
    END IF;
  END IF;
END;

-- SEGUNDO bloque BEGIN..END (misma trigger): repite el cálculo desde/hasta y la consulta de FUN_FCHA_PAGO,
-- PERO sin las validaciones de objetado, póliza provisoria/anulada ni póliza individual.
BEGIN
   IF :DRV_FCHA_AVISO IS NOT NULL THEN
     DECLARE DIAS NUMBER(2); FECHA DATE; MENSAJE VARCHAR2(50); PRDO VARCHAR2(6);
     BEGIN
       IF :GLOBAL.ADICIONALES = 'N' THEN
         :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO);
         :DVA_FCHA_DSDE := :DVA_FCHA_HSTA -31;
         FECHA := :DVA_FCHA_DSDE;  DIAS := TO_NUMBER(TO_CHAR(FECHA,'dd'));
         :DVA_FCHA_DSDE := FECHA-DIAS+1;
         IF :DVA_FCHA_MRA IS NULL THEN :DVA_FCHA_MRA := :DVA_FCHA_DSDE; END IF;
       ELSE
         :DVA_FCHA_MRA := :DRV_FCHA_AVISO;
         GO_BLOCK('SNA'); FIRST_RECORD;
         :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO;
         GO_BLOCK('AMS'); GO_ITEM('AMS_CDGO_AMPRO');
       END IF;
       BEGIN
         :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
       EXCEPTION WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
       END;
       :SNA_PRDO := PRDO;
       IF :SNA_FCHA_PGO IS NULL THEN
         :DRV_FCHA_AVISO := NULL; :DVA_FCHA_MRA := NULL; :SNA_FCHA_PGO := NULL; :SNA_PRDO := NULL;
         MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'E',TRUE);
       END IF;
     END;
   END IF;
   IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN
      PR_BUSCAR_RSGOS_VGNTES;
      -- se quita provisional porque esta la consulta demorada GGM. 09/10/2014
      --  TRAER_ULTIMO_AUMENTO;
      NEXT_ITEM;
   ELSE
      NEXT_ITEM;
   END IF;
END;
```

**Cálculo de `DVA_FCHA_DSDE` / `DVA_FCHA_HSTA` (ejemplo verificado a mano sobre el código):** `HSTA = LAST_DAY(aviso)`; `DSDE₀ = HSTA − 31`; `DIAS = día(DSDE₀)`; `DSDE = DSDE₀ − DIAS + 1`. Para un aviso del 15/03 → `HSTA = 31/03`, `DSDE₀ = 28/02`, `DIAS = 28`, `DSDE = 01/02`: el rango es el **mes anterior completo** al mes del aviso hasta el cierre del mes del aviso.

```plsql
-- DVA_FCHA_MRA: PRE-TEXT-ITEM (2660), WHEN-VALIDATE-ITEM (2666)
:ANT_FCHA_MRA := :DVA_FCHA_MRA;                                   -- PRE-TEXT-ITEM

BEGIN                                                              -- WHEN-VALIDATE-ITEM
  IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a 6 meses','E',TRUE);
  END IF;
  IF :DVA_FCHA_MRA  > :DRV_FCHA_AVISO THEN
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser  Mayor a la Fecha de Aviso','E',TRUE);
  ELSE
    VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA);
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
END;
```

```plsql
-- DVA_FCHA_MRA.KEY-NEXT-ITEM (línea 2683)
DECLARE
  EXISTE VARCHAR2(1);  ESTA VARCHAR2(1);
  FECHA_INGRESO DATE;  ultima_fecha_mora DATE;
BEGIN
  -- Mantis 5151 GGM. 20/02/2012: la mora no puede ser menor a la fecha de ingreso
  FECHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(:DVA.DVA_NMRO_SLCTUD,:SNA.SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:PARAMETER.P_CODIGO_RAMO,'01'));
  IF TRUNC(:DVA_FCHA_MRA) < FECHA_INGRESO THEN
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro','E',TRUE);
  END IF;
  IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a 6 meses','E',TRUE);
  END IF;
  BEGIN
    SELECT 'S' INTO EXISTE
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA;
    MOSTRAR_MENSAJE('El siniestro ya ha sido ingresado. Existe el número de la solicitud y la fecha de mora creados.' ,'E',TRUE);
  EXCEPTION WHEN NO_DATA_FOUND THEN null;
  END;

  -- SPPC. 31/10/2023: no permitir siniestro con fecha de mora anterior
  select max(a.sna_fcha_snstro) into ultima_fecha_mora
    from avsos_snstros a, ampros_snstros m
   where a.sna_nmro_item = :DVA_NMRO_SLCTUD
     and a.sna_nmro_snstro = m.ams_nmro_snstro
     and m.ams_cdgo_ampro = '01';
  if :DVA_FCHA_MRA <= ultima_fecha_mora then
    MOSTRAR_MENSAJE('Existe un siniestro con fecha de mora  mas reciente '||ultima_fecha_mora ||'. No se puede grabar este siniestro.','E',False);
    EXIT_FORM(NO_COMMIT,FULL_ROLLBACK);
  end if;

  ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA);
  IF ESTA = 'S' THEN
    MOSTRAR_MENSAJE('El rango de la fecha ya ha sido pagado en otro siniestro','E',TRUE);
    CLEAR_FORM(no_commit, full_rollback);
  END IF;

  IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN
    :GLOBAL.SUMAR := 'N';
    PR_BUSCAR_RSGOS_VGNTES;
    :GLOBAL.SUMAR := 'S';
    :GLOBAL.CAMBIO_FECHA := 'N';
    NEXT_ITEM;
  ELSE
    IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN
      :GLOBAL.SUMAR := 'N';
      :GLOBAL.CAMBIO_FECHA := 'S';
      PR_BUSCAR_RSGOS_VGNTES_DIF_MRA;
      :GLOBAL.SUMAR := 'S';
    END IF;
    NEXT_ITEM;
  END IF;
END;
```

```plsql
-- SNA_FCHA_AVSO.WHEN-VALIDATE-ITEM (línea 4576)
BEGIN
DECLARE
MENSAJE VARCHAR2(50);  PRDO VARCHAR2(6);
   BEGIN
    IF :SNA_NMRO_PLZA IS NULL THEN
      BEGIN
        SELECT SES_NMRO_PLZA, SES_CLSE_PLZA, SES_RAM_CDGO
          INTO :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO
          FROM SLCTDES_ESTDIOS
         WHERE SES_NMRO = :DVA_NMRO_SLCTUD;
        :DVA_NMRO_PLZA := :SNA_NMRO_PLZA;
        :DVA_CLSE_PLZA := :SNA_CLSE_PLZA;
        :DVA_RAM_CDGO  := :SNA_RAM_CDGO;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          MOSTRAR_MENSAJE('La solicitud digitada no existe.','E',FALSE);
      END;
    END IF;
     BEGIN
       :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
     END;
     :SNA_PRDO := PRDO;
     IF :SNA_FCHA_PGO IS NULL THEN
        MOSTRAR_MENSAJE('No encontro fecha de pago ..'||sqlerrm,'E',TRUE);
     END IF;
   END;
END;
```

```plsql
-- VERIFICAR_SIN_ANTERIOR (línea 13620) — se invoca desde DRV_FCHA_AVISO WVI y DVA_FCHA_MRA WVI
PROCEDURE VERIFICAR_SIN_ANTERIOR (SOLICITUD NUMBER, FECHA_MORA DATE) IS
 SINIESTRO AVSOS_SNSTROS.SNA_NMRO_SNSTRO%TYPE;
 FECHA DATE;  CANT_MESES NUMBER;  EXISTE_SIN NUMBER;  EXISTE NUMBER;
 EXISTE_RECUP NUMBER;  EXISTE_DOBLE NUMBER;  V_CONCEPTO VARCHAR2(6);  ultima_fecha_mora DATE;
BEGIN
  :snstro_doble := 'N';
  -- Caso solicitud 4697620, Mantis 4263 (22/12/2011): se dejan ambas validaciones (siniestro anterior y liquidaciones)
  SELECT COUNT(8) INTO EXISTE_SIN FROM AVSOS_SNSTROS
   WHERE SNA_NMRO_ITEM = SOLICITUD AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA_MORA);
  SELECT COUNT(8) INTO EXISTE_RECUP FROM VLRES_PRDCTO
   WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA != 'S';

  IF NVL(EXISTE_SIN,0) > 0 THEN
    IF NVL(EXISTE_RECUP,0) = 0 AND :VSN_CNCPTO_VLOR IS NOT NULL THEN
      MOSTRAR_MENSAJE('1.Existe un siniestro con la misma fecha de mora.','E',FALSE);
    END IF;
  END IF;
  IF :VSN_CNCPTO_VLOR IS NOT NULL AND NVL(EXISTE_RECUP,0) > 0 AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN
    MOSTRAR_MENSAJE('No puede ingresar la recuperación en cero','E',TRUE);
  END IF;

  FECHA := ADD_MONTHS(FECHA_MORA,-1);
  SINIESTRO := NULL;
  BEGIN
    SELECT SNA_NMRO_SNSTRO INTO SINIESTRO FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = SOLICITUD AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA)
       AND SNA_ESTDO_SNSTRO NOT IN ('04','06');
    IF SQL%FOUND OR SINIESTRO IS NOT NULL THEN
      BEGIN
        SELECT MAX(VSN_PRDOS) INTO CANT_MESES
          FROM VLRES_SNSTROS,VLRES_PRDCTO
         WHERE VSN_NMRO_SNSTRO = SINIESTRO AND VSN_CDGO_AMPRO = '01'
           AND VSN_CNCPTO_VLOR = VPR_CDGO AND VPR_TPO_VLOR = 'S';
      EXCEPTION WHEN OTHERS THEN
        MOSTRAR_MENSAJE('error consultando si el siniestro está reportado doblemente.'||SQLERRM,'E',FALSE);
        CLEAR_FORM(no_commit, full_rollback);
      END;
      IF CANT_MESES > 1 THEN
        MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',false);
        :snstro_doble := 'S';
      END IF;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('error consultando si el siniestro está reportado doblemente.'||SQLERRM,'E',false);
      CLEAR_FORM(no_commit, full_rollback);  EXIT_FORM;
  END;

  -- Solicitud 4093604, G.G.M. 13/03/2009: validar liquidaciones pagadas de meses del nuevo siniestro
  SELECT COUNT(8) INTO EXISTE
    FROM LQDCNES_DTLLE,VLRES_LQDCION,VLRES_PRDCTO,AMPROS_SNSTROS
   WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_MRA != FECHA_MORA
     AND LQT_ESTDO_LQDCION = '03'
     AND VLQ_NMRO_SLCTUD = LQT_NMRO_SLCTUD AND VLQ_TPO_LQDCION = LQT_TPO_LQDCION
     AND VLQ_PRDO = LQT_PRDO AND VLQ_SERIE = LQT_SERIE
     AND VLQ_CNCPTO_VLOR = VPR_CDGO AND VPR_TPO_VLOR = 'S'
     AND VLQ_ORGEN NOT IN ('N','E')
     AND LQT_NMRO_SNSTRO = AMS_NMRO_SNSTRO AND AMS_CDGO_AMPRO = '01'
     AND AMS_RAM_CDGO = LQT_RAM_CDGO
     AND FECHA_MORA BETWEEN LQT_FCHA_DSDE AND LQT_FCHA_HSTA;
  IF EXISTE > 0 THEN
    :snstro_doble := 'S';
    MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',FALSE);
    CLEAR_FORM(no_commit, full_rollback);
  END IF;
  -- (bloque equivalente con LQT_ESTDO_LQDCION = '01' comentado: "validar si hay otro siniestro nuevo. Sadith 31/08/2023")

  -- Sadith 31/08/2023: no indemnizar con fecha de mora hacia atrás de un siniestro vigente
  select max(a.sna_fcha_snstro) into ultima_fecha_mora
    from avsos_snstros a, ampros_snstros m
   where a.sna_nmro_item = SOLICITUD and a.sna_nmro_snstro = m.ams_nmro_snstro and m.ams_cdgo_ampro = '01';
  if fecha_mora <= ultima_fecha_mora then
    MOSTRAR_MENSAJE('Existe un siniestro con fecha de mora  mas reciente '||ultima_fecha_mora ||'. No se puede grabar este siniestro.','E',False);
    EXIT_FORM(NO_COMMIT,FULL_ROLLBACK);
  end if;
END;
```

```plsql
-- PR_VALIDA_PAGO_ANTERIOR (línea 14950): ¿el rango de la fecha de mora ya fue liquidado y pagado?
Function pr_valida_pago_anterior(solicitud number,fecha_snstro date) return varchar2 IS
  cursor c_lqdcnes is
      select lqt_fcha_dsde,lqt_fcha_hsta,vlq_vlor
        from lqdcnes_dtlle,vlres_lqdcion
       where lqt_nmro_slctud = solicitud
         and lqt_fcha_mra < fecha_snstro
         and lqt_estdo_lqdcion = '03'
         and lqt_nmro_slctud = vlq_nmro_slctud
         and lqt_tpo_lqdcion = vlq_tpo_lqdcion
         and lqt_prdo  = vlq_prdo
         and lqt_serie = vlq_serie
         and vlq_orgen not in ('V','E','N','A','R')
         order by lqt_fcha_dsde;
fechad date; fechah date; valor number; esta varchar2(1):='N';
begin
   open c_lqdcnes;
   loop
     fetch c_lqdcnes into fechad,fechah,valor;
     if c_lqdcnes%notfound then exit; end if;
     if trunc(fecha_snstro) between trunc(fechad) and trunc(fechah) then
       esta := 'S';
       if valor <= 0 then esta := 'N'; end if;
     end if;
   end loop;
   close c_lqdcnes;
   Return esta;
end;
```

```plsql
-- TRAER_PERIODOS (línea 12851) — MANTIS 67825 (parámetro de período); no se invoca desde los triggers de la forma
FUNCTION TRAER_PERIODOS(MORA DATE,MENSAJE OUT VARCHAR2,P_PERIODO OUT VARCHAR2) RETURN NUMBER IS
 PERIODO_ACTUAL VARCHAR2(6);  PERIODOS NUMBER(4):=0;  DIAS NUMBER(4);  FECHA_FINAL DATE;
BEGIN
  -- GGM. 13/03/2011 PAGOS ANTICIPADOS
  BEGIN
    PERIODO_ACTUAL := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO);
  EXCEPTION WHEN OTHERS THEN
    PERIODO_ACTUAL := NULL;
    MOSTRAR_MENSAJE('Error en la consulta del periodo..'||sqlerrm,'E',TRUE);
  END;
  IF PERIODO_ACTUAL IS NULL THEN RETURN(PERIODOS);
  ELSE
    FECHA_FINAL := LAST_DAY(TO_DATE('01'||PERIODO_ACTUAL,'DDMMYYYY'));
    DIAS := FU_RESTA_MES30(FECHA_FINAL,MORA,MENSAJE);
    IF MENSAJE IS NOT NULL THEN RETURN(PERIODOS);
    ELSE
      PERIODOS := DIAS/30;
      IF PERIODOS = 0 AND MORA < :SNA_FCHA_AVSO AND (MORA - :SNA_FCHA_AVSO) >= 5 THEN PERIODOS := 1; END IF;
      RETURN(PERIODOS);
    END IF;
  END IF;
RETURN NULL;
END;
```

```plsql
-- F_POLIZA_PROVISORIA (línea 15245)
FUNCTION F_POLIZA_PROVISORIA(P_CIA NUMBER, P_SECCION NUMBER, P_RAMO NUMBER,
                             P_POLIZA PLZAS.POL_POLIZA_SIMON%TYPE,
                             P_TERMOK OUT VARCHAR2, P_ANUPOL OUT VARCHAR2) RETURN VARCHAR2 IS
  V_PROVISORIA VARCHAR2(3);
BEGIN
  SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA(P_CIA,P_SECCION,P_RAMO,P_POLIZA,V_PROVISORIA,P_TERMOK,P_ANUPOL);
  RETURN(V_PROVISORIA);
EXCEPTION
  WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando si la póliza es Provisoria','E',TRUE);
END;
```

**Variables locales:**

| Unidad | Variable | Tipo | Uso |
|--------|----------|------|-----|
| `DRV_FCHA_AVISO` WVI | `V_FECHA`, `l_fecha` DATE; `l_obsr VARCHAR2(4000)` | — | Declaradas sin uso |
| `DRV_FCHA_AVISO` KEY-NEXT-ITEM (externo) | `V_POLIZA NUMBER`, `FECHA DATE`, `V_PROVISORIA/V_TERMOK/V_ANUPOL VARCHAR2(1)` | — | Póliza tras cesión; marcas SIMON |
| KEY-NEXT-ITEM (interno) | `DIAS NUMBER(2)`, `FECHA DATE`, `MENSAJE VARCHAR2(50)`, `PRDO VARCHAR2(6)` | — | Cálculo de fechas y período |
| `DVA_FCHA_MRA` KEY-NEXT-ITEM | `EXISTE VARCHAR2(1)`, `ESTA VARCHAR2(1)`, `FECHA_INGRESO DATE`, `ultima_fecha_mora DATE` | — | Validaciones de mora |
| `VERIFICAR_SIN_ANTERIOR` | `SINIESTRO`, `FECHA`, `CANT_MESES`, `EXISTE_SIN`, `EXISTE`, `EXISTE_RECUP`, `EXISTE_DOBLE`, `V_CONCEPTO`, `ultima_fecha_mora` | — | `EXISTE_DOBLE` y `V_CONCEPTO` declaradas sin uso |

**Inconsistencias / gotchas de F4:**

1. **Comentario heredado incorrecto:** el ítem `DRV_FCHA_AVISO` conserva `ITEM NAME DVA_FCHA_MDFCCION` y `COLUMN COMMENT "Fecha de la ultima modificacion."` (copia del generador); en realidad es la **fecha de aviso**, ítem no persistente (`Database Item = No`).
2. **Doble ejecución del `BEGIN`:** `KEY-NEXT-ITEM` contiene dos bloques `BEGIN … END;` consecutivos casi idénticos; el cálculo de `HSTA/DSDE`, `FUN_FCHA_PAGO` y `PR_BUSCAR_RSGOS_VGNTES` se ejecuta **dos veces** por cada tecla (el segundo bloque no repite objetado/provisoria/individual). Si `ADICIONALES <> 'N'`, el `GO_ITEM('AMS_CDGO_AMPRO')` también se ejecuta dos veces. Migrar una sola vez.
3. `RN-021` usa `MOSTRAR_MENSAJE(…,FALSE)`: el mensaje de aviso futuro no aborta la validación.
4. `CLEAR_FORM(no_commit, full_rollback)` en `DVA_FCHA_MRA` y `VERIFICAR_SIN_ANTERIOR` no levanta excepción: el flujo continúa ejecutando el resto del trigger tras el `CLEAR_FORM` (observación para migración: usar excepciones explícitas).
5. `FUN_FCHA_INGRSO` se invoca con `:PARAMETER.P_CODIGO_RAMO` (parámetro, valor de diseño `12`) y **`:DVA_CLSE_PLZA`** pero con `:SNA.SNA_NMRO_PLZA` (no `DVA_NMRO_PLZA`).
6. La ventana de 6 meses es `SYSDATE - 180` días, no un `ADD_MONTHS(…,-6)`: el mensaje dice "6 meses" pero la regla es 180 días calendario.
7. `PR_VALIDA_PAGO_ANTERIOR` sólo marca `'S'` si el **último** rango del cursor (ordenado por `lqt_fcha_dsde`) que cubre la fecha tiene valor `> 0`; cada coincidencia posterior sobrescribe `esta`.
8. `VERIFICAR_SIN_ANTERIOR` y `DVA_FCHA_MRA` KEY-NEXT-ITEM duplican la validación SPPC/Sadith de "mora más reciente" (mismas consultas, fechas 31/10/2023 y 31/08/2023).

---

