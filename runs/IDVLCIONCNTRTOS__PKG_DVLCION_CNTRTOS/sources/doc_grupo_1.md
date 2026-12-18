<!-- doc L319-L483 -->
### F2. Consulta de Siniestros del Contrato

#### Descripción

Permite consultar los siniestros asociados a una solicitud de arrendamiento. El bloque SNA consulta la tabla AVSOS_SNSTROS filtrado por número de solicitud (SNA_NMRO_ITEM) excluyendo siniestros terminados ('06') y desistidos ('09'). El POST-QUERY carga una gran cantidad de datos complementarios: nombre de la inmobiliaria (póliza), identificación y nombre del inquilino, canon de arrendamiento, cuota de administración, fecha de ingreso de la solicitud, dirección de riesgo, amparo del siniestro, cálculo de deuda, y datos de una devolución previa si existe.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A[PRE-QUERY: Asigna GLOBAL.SOLICITUD a SNA_NMRO_ITEM] --> B[Ejecuta Query en AVSOS_SNSTROS]
    B --> C[POST-QUERY: Inicia carga de datos]
    C --> D[TRAER_NOMBRE_POLIZA: Nombre inmobiliaria]
    D --> E[Obtener identificación tomador de PLZAS]
    E --> F[Decodifica estados: ESTADO_SINIESTRO, ESTADO_SINIESPAGO]
    F --> G[Consulta canon de RSGOS_VGNTES_VLRES o RSGOS_RCBO_VLOR]
    G --> H[Consulta cuota administración]
    H --> I[Consulta fecha ingreso de SLCTDES_ESTDIOS]
    I --> J[Consulta inquilino de RSGOS_VGNTES o RSGOS_RCBOS o ARRNDTRIOS]
    J --> K[Consulta dirección de DIRECCIONES]
    K --> L{Estado terminado/desistido?}
    L -- Sí --> M[Mensaje informativo]
    L -- No --> N[Calcula deuda: CONSULTAR_DEUDA_DEV]
    N --> O[Consulta amparo de AMPROS_SNSTROS]
    O --> P{Siniestro suspendido?}
    P -- Sí --> Q[Muestra advertencia con F_SSPNDDOS]
    P -- No --> R[Consulta devolución previa de CNTRTOS_DVLVER]
    Q --> R
    R --> S[Consulta nombre usuario de USRIOS o PK_TERCEROS]
```

#### Campos Involucrados

| Bloque | Campo | Tipo | Editable | Propósito |
|--------|-------|------|----------|-----------|
| SNA | SNA_NMRO_ITEM | Number | Solo Query | Número de solicitud |
| SNA | SNA_NMRO_SNSTRO | Number | No | Número del siniestro |
| SNA | SNA_FCHA_SNSTRO | Date | No | Fecha del siniestro |
| SNA | SNA_NMRO_PLZA | Number | No | Número de póliza |
| SNA | DSP_NMBRE_PLZA | Display | No | Nombre de la inmobiliaria |
| SNA | SNA_FCHA_AVSO | Date | No | Fecha de aviso del siniestro |
| SNA | SNA_FCHA_ULTMO_PGO | Date | No | Fecha último pago |
| SNA | SNA_ESTDO_SNSTRO | Char(2) | No | Estado del siniestro (código) |
| SNA | MEAN_ESTDO_SNSTRO | Display | No | Descripción del estado del siniestro |
| SNA | SNA_ESTDO_PGO | Char(2) | No | Estado de pago |
| SNA | MEAN_ESTDO_PGO | Display | No | Descripción del estado de pago |
| SNA | AMS_CDGO_AMPRO | Char(4) | No | Código del amparo del siniestro |
| SNA | AMS_DSCRPCION | Display | No | Descripción del amparo |
| SNA | DEUDA | Number | No | Valor de la deuda calculada |
| SNA | TEXTO | Display | No | Texto descriptivo sobre la deuda |
| SNA | USUARIO_INGRESO | Display | No | Usuario que ingresó el siniestro |
| SOL | SES_FCHA_INGRSO | Date | No | Fecha de ingreso de la solicitud |
| SOL | SES_CNON_ARRNDMNTO | Number | No | Canon de arrendamiento |
| SOL | SES_CTA_ADMNSTRCION | Number | No | Cuota de administración |
| SOL | DIR_DRCCION | Char(100) | No | Dirección del inmueble |
| SOL | ARR_NMRO_IDNTFCCION | Number | No | Identificación del inquilino |
| SOL | ARR_NMBRE | Char(100) | No | Nombre del inquilino |
| SOL | ARR_TPO_IDNTFCCION | Char(2) | No | Tipo de identificación del inquilino |

#### Reglas de Negocio y Validaciones

- Ver RN-003: Filtro WHERE — solo siniestros con estado NOT IN ('06','09')
- Ver RN-004: Ordenamiento DESC por fecha de siniestro
- Ver RN-005: Validación de póliza por sucursal (TRAER_NOMBRE_POLIZA)
- Ver RN-006: Mensaje si contrato terminado (estado '03' o '09')
- Ver RN-007: Mensaje si contrato desistido (estado '04')
- Ver RN-008: Advertencia si siniestro suspendido (estado pago '02')

#### Operaciones de Base de Datos

**PRE-QUERY:**
```sql
-- WHERE implícito del bloque SNA
SELECT * FROM AVSOS_SNSTROS
 WHERE SNA_NMRO_ITEM = :SNA_NMRO_ITEM
   AND SNA_ESTDO_SNSTRO NOT IN ('06','09')
 ORDER BY SNA_FCHA_SNSTRO DESC
```

**POST-QUERY — Paso a paso:**

| # | Operación | Tabla/Paquete | SQL/Llamada | Campo Destino |
|---|-----------|--------------|-------------|---------------|
| 1 | Obtener nombre inmobiliaria | PLZAS + PK_TERCEROS | `TRAER_NOMBRE_POLIZA(:SNA_NMRO_PLZA)` | DSP_NMBRE_PLZA |
| 2 | Obtener identificación tomador | PLZAS | `SELECT POL_PRS_NMRO_IDNTFCCION FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA` | V_IDENTIFICACION (local) |
| 3 | Decodificar estado siniestro | CG_REF_CODES | `CGDV$CHK_CHAR_REF_CODES(curr_value, :MEAN_ESTDO_SNSTRO, 'ESTADO_SINIESTRO')` | MEAN_ESTDO_SNSTRO |
| 4 | Decodificar estado pago | CG_REF_CODES | `CGDV$CHK_CHAR_REF_CODES(curr_value, :MEAN_ESTDO_PGO, 'ESTADO_SINIESPAGO')` | MEAN_ESTDO_PGO |
| 5 | Canon arrendamiento (vigente) | RSGOS_VGNTES_VLRES | `SELECT rvv_vlor FROM Rsgos_Vgntes_Vlres WHERE ... AND rvv_cncpto_vlor='01'` | SES_CNON_ARRNDMNTO |
| 6 | Canon arrendamiento (fallback) | RSGOS_RCBO_VLOR | `SELECT rhv_vlor FROM Rsgos_rcbo_Vlor WHERE ... AND rhv_cncpto_vlor='01' AND rhv_fcha_mdfccion = (SELECT MAX(...))` | SES_CNON_ARRNDMNTO |
| 7 | Cuota administración (vigente) | RSGOS_VGNTES_VLRES | `SELECT rvv_vlor FROM Rsgos_Vgntes_Vlres WHERE ... AND rvv_cncpto_vlor='02'` | SES_CTA_ADMNSTRCION |
| 8 | Cuota administración (fallback) | RSGOS_RCBO_VLOR | `SELECT rhv_vlor FROM Rsgos_rcbo_Vlor WHERE ... AND rhv_cncpto_vlor='02' AND rhv_fcha_mdfccion = (SELECT MAX(...))` | SES_CTA_ADMNSTRCION |
| 9 | Fecha ingreso solicitud | SLCTDES_ESTDIOS | `SELECT SES_FCHA_INGRSO FROM SLCTDES_ESTDIOS WHERE SES_NMRO=:SNA_NMRO_ITEM` | SES_FCHA_INGRSO |
| 10 | Fecha ingreso (fallback) | ARRNDTRIOS + SLCTDES_ESTDIOS | `SELECT ARR_SES_NMRO FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = :SNA_NMRO_ITEM` → `SELECT SES_FCHA_INGRSO ...` | SES_FCHA_INGRSO |
| 11 | Inquilino (vigente) | RSGOS_VGNTES + PK_TERCEROS | `SELECT RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...)` | ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_NMBRE |
| 12 | Inquilino (fallback recibos) | RSGOS_RCBOS + PK_TERCEROS | `SELECT RIR_NMRO_IDNTFCCION, ... FROM RSGOS_RCBOS WHERE ... AND RIR_FCHA_MDFCCION = (SELECT MAX(...))` | ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_NMBRE |
| 13 | Inquilino (fallback arrendatario P) | ARRNDTRIOS + PK_TERCEROS | `SELECT ARR_NMRO_IDNTFCCION, ... FROM ARRNDTRIOS WHERE ARR_SES_NMRO = :SNA_NMRO_ITEM AND ARR_TPO_ARRNDTRIO = 'P'` | ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_NMBRE |
| 14 | Inquilino (fallback arrendatario I) | ARRNDTRIOS + PK_TERCEROS | `... AND ARR_TPO_ARRNDTRIO = 'I'` | ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_NMBRE |
| 15 | Dirección de riesgo | DIRECCIONES | `SELECT DI_DIRECCION FROM DIRECCIONES WHERE DI_SOLICITUD = :SNA_NMRO_ITEM AND DI_TPO_DRCCION = 'R'` | DIR_DRCCION |
| 16 | Cálculo de deuda | CONSULTAR_DEUDA_DEV (función) | `CONSULTAR_DEUDA_DEV(:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, CLASE_SNSTRO)` | DEUDA, TEXTO |
| 17 | Consulta amparo | AMPROS_SNSTROS + AMPROS_PRDCTO | `SELECT AMS_CDGO_AMPRO, APR_DSCRPCION, AMS_USRIO FROM AMPROS_SNSTROS, AMPROS_PRDCTO WHERE ...` | AMS_CDGO_AMPRO, AMS_DSCRPCION, V_USRIO |
| 18 | Consulta devolución previa | CNTRTOS_DVLVER + DVLCION_CNTRTOS | `SELECT CN.CND_CDGO_DVLCION, CN.CND_FCHA_DVLCION, CN.CND_TXTO, DVC.DVC_DSCRPCION, CND_USRIO, CND_FCHA_MDFCCION FROM ...` | CND_CDGO_DVLCION, CND_FCHA_DVLCION, CND_TXTO, DSP_CND_DSCRPCION, CND_USRIO, CND_FCHA_MDFCCION |
| 19 | Nombre usuario (SAI) | USRIOS | `SELECT USR_NMBRE FROM USRIOS WHERE UPPER(USR_CDGO_USRIO) = UPPER(:CND_USRIO)` | NMBRE_USRIO, ES_USRIO_SAI='SI' |
| 20 | Nombre usuario (terceros) | PK_TERCEROS | `PK_TERCEROS.F_NOMBRES(:CND_USRIO,'CC')` o `F_NOMBRES(:CND_USRIO,'NT')` | NMBRE_USRIO, ES_USRIO_SAI='NO' |

#### Integraciones

| Paquete/Función | Propósito |
|-----------------|-----------|
| PK_TERCEROS.F_NOMBRES | Obtener nombre de persona por identificación y tipo |
| TRAER_NOMBRE_POLIZA | Obtener nombre de la inmobiliaria dueña de la póliza |
| CONSULTAR_DEUDA_DEV | Calcular deuda del siniestro (librería LIQUIDADEUDAS) |
| VALIDA_SIN_RECUP | Determinar clase de siniestro (recuperatorio o no) |
| CGDV$CHK_CHAR_REF_CODES | Decodificar códigos de dominio a descripciones |
| F_SSPNDDOS | Obtener texto concatenado de causales de suspensión |

#### Triggers y Procedimientos Participantes

```plsql
-- SNA.PRE-QUERY
BEGIN
  IF :GLOBAL.SOLICITUD <> '0' THEN
    :SNA.SNA_NMRO_ITEM := nvl(:GLOBAL.SOLICITUD,0);
  END IF;
  :CND_CDGO_DVLCION  := NULL;
  :CND_FCHA_DVLCION  := NULL;
  :CND_TXTO          := NULL;
  :DSP_CND_DSCRPCION := NULL;
END;
```

```plsql
-- TRAER_NOMBRE_POLIZA (extracto)
FUNCTION TRAER_NOMBRE_POLIZA(POLIZA IN NUMBER) RETURN VARCHAR2 IS
  NOMBRE VARCHAR2(100);
BEGIN
  SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION)
    INTO NOMBRE
    FROM PLZAS
   WHERE POL_NMRO_PLZA    = POLIZA
     AND POL_SUC_CDGO     = :PARAMETER.P_CODIGO_SUCURSAL
     AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA;
  RETURN NOMBRE;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    IF :parameter.p_permisos = 2 THEN
      NULL;
    ELSE
      MOSTRAR_MENSAJE('La solicitud pertenece a una póliza de una Sucursal diferente...','E',TRUE);
    END IF;
END;
```

**Variables locales del POST-QUERY:**

| Variable | Tipo | Propósito |
|----------|------|-----------|
| VLOR_DEUDA | NUMBER | Valor temporal para invertir signo de deuda negativa |
| V_USUARIO | NUMBER | Almacena temporalmente usuario numérico |
| V_USRIO | VARCHAR2(30) | Código del usuario que ingresó el siniestro |
| V_IDENTIFICACION | NUMBER | Identificación del tomador de la póliza |
| CLASE_SNSTRO | VARCHAR2(2) | Resultado de VALIDA_SIN_RECUP (tipo de siniestro) |
| V_ARR_NUMERO_SOL | NUMBER(10) | Número de solicitud obtenido de arrendatarios |

---


<!-- doc L484-L657 -->
### F3. Registro y Ejecución de Devolución

#### Descripción

Funcionalidad principal de la forma. Permite registrar la causal de devolución del contrato y ejecutar el proceso. El usuario debe seleccionar un código de devolución (de la tabla DVLCION_CNTRTOS vía LOV), indicar la fecha de devolución, opcionalmente agregar observaciones, y seleccionar el estado final (Terminado '03' o Desistido '04'). Al guardar (KEY-COMMIT → GRABAR), se ejecutan validaciones complejas de estado, se informa al usuario sobre la deuda y se solicita confirmación antes de ejecutar PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A[Usuario ingresa datos de devolución] --> B[KEY-COMMIT invoca GRABAR]
    B --> C[CONSULTAR_DEVUELTO: Verifica si ya fue devuelto]
    C --> D{Módulo = 5 Y Estado = 04?}
    D -- Sí --> E[Error: Jurídico no puede desistir]
    D -- No --> F{Estado siniestro IN 03,04,09?}
    F -- Sí --> G[Error: Contrato ya terminado/desistido]
    F -- No --> H{Estado != 01 Y selección = 04 Desistido?}
    H -- Sí --> I[Error: Siniestro vigente no se puede desistir]
    H -- No --> J{Estado = 01 Y selección = 03 Terminado?}
    J -- Sí --> K[FUN_VALIDA_PAGOS: Verifica pagos previos]
    J -- No --> L[Evaluación de deuda]
    K --> M{Tiene pagos?}
    M -- No --> N[Verifica V_ABRESTDCUENTASTT]
    M -- Sí --> L
    N --> O{Valor pagado = 0?}
    O -- Sí --> P[Error: Siniestro nuevo, debe desistir]
    O -- No --> L
    L --> Q{Deuda = 0?}
    Q -- Sí --> R[Pregunta: Desea continuar?]
    Q -- No --> S{Deuda menor 0?}
    S -- Sí --> T[Informa valor a girar + Pregunta continuar]
    S -- No --> U[Informa valor a descontar + Pregunta continuar]
    R --> V{Confirma?}
    T --> V
    U --> V
    V -- No --> W[RAISE Form_Trigger_Failure]
    V -- Sí --> X[PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION]
    X --> Y[COMMIT]
    Y --> Z[Mensaje: La Devolución fue Realizada]
```

#### Campos Involucrados

| Bloque | Campo | Tipo | Editable | Propósito |
|--------|-------|------|----------|-----------|
| CND | CND_CDGO_DVLCION | Char(3) | Sí (INSERT) | Código de la causal de devolución |
| CND | DSP_CND_DSCRPCION | Display | No | Descripción de la causal |
| CND | CND_FCHA_DVLCION | Date | Sí (INSERT) | Fecha de la devolución (default: SYSDATE) |
| CND | CND_TXTO | Char(1000) | Sí (INSERT/UPDATE) | Observaciones de la devolución |
| CND | ESTADO | Radio Group | Sí | Estado final: Terminado (03) o Desistido (04) |
| CND | CND_RAM_CDGO | Char(2) | No | Código del ramo (se copia de SNA) |
| CND | CND_NMRO_SNSTRO | Number | No | Número del siniestro (se copia de SNA) |
| CND | CND_USRIO | Display | No | Usuario que registra (de P_CODIGO_USUARIO) |
| CND | NMBRE_USRIO | Display | No | Nombre del usuario |
| CND | CND_FCHA_MDFCCION | Display (Datetime) | No | Fecha de modificación |
| CND | CND_MDLO_RLZA | Hidden | No | Módulo que realiza (de P_CODIGO_MODULO) |
| CND | ES_USRIO_SAI | Display | No | Indica si el usuario es de SAI ('SI'/'NO') |

#### Reglas de Negocio y Validaciones

- Ver RN-009: Debe ingresar causal de devolución antes de fecha
- Ver RN-010: Fecha de devolución no puede ser mayor a SYSDATE
- Ver RN-011: Módulo jurídico (5) no puede usar estado '04' (Desistido)
- Ver RN-012: Si contrato ya terminado/desistido → no permite operación
- Ver RN-013: Si siniestro vigente (!=01) y se selecciona Desistido → error
- Ver RN-014: Si siniestro nuevo (01) y se selecciona Terminado sin pagos → debe desistir
- Ver RN-015: Si contrato ya devuelto (DVA_ESTDO='02') → error
- Ver RN-016: Confirmación obligatoria del usuario antes de ejecutar

#### Operaciones de Base de Datos

```sql
-- CONSULTAR_DEVUELTO
SELECT DVA_ESTDO
  FROM DDAS_VGNTES_ARRNDMNTOS
 WHERE DVA_NMRO_SLCTUD = :SNA_NMRO_ITEM
   AND DVA_FCHA_MRA    = :SNA_FCHA_SNSTRO;
```

```sql
-- Validación de pagos en GRABAR (estado '01' + terminado '03')
SELECT SUM(V.EST_VLOR_CIA)
  FROM V_ABRESTDCUENTASTT V
 WHERE V.EST_SLCTUD = :SNA_NMRO_ITEM
   AND V.EST_FCHA_MRA = :SNA_FCHA_SNSTRO
   AND V.EST_CRTRIO_CNSLTA = 'S'
   AND V.EST_ESTADO LIKE 'PAGADO%';
```

```sql
-- PRE-DELETE del bloque SNA (borrar devolución previa)
DELETE FROM CNTRTOS_DVLVER
 WHERE CND_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO
   AND CND_RAM_CDGO = :SNA.SNA_RAM_CDGO;
```

#### Integraciones

| Paquete/Función | Propósito |
|-----------------|-----------|
| PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION | Ejecuta el proceso completo de devolución del contrato |
| PKG_NVDDES_INDMNZCNES.FUN_VALIDA_PAGOS | Verifica si existen pagos previos del siniestro |
| CONSULTAR_DEUDA_DEV | Calcula la deuda (librería LIQUIDADEUDAS) |
| VALIDA_SIN_RECUP | Determina clase de siniestro |

**Parámetros de PRC_DEVOLUCION:**

```plsql
PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION(
  :SNA.SNA_NMRO_ITEM,       -- Número de solicitud
  :SNA_FCHA_SNSTRO,          -- Fecha del siniestro
  :CND_FCHA_DVLCION,         -- Fecha de devolución
  :PARAMETER.P_CODIGO_USUARIO, -- Usuario que ejecuta
  :ESTADO,                    -- Estado final (03 o 04)
  :PARAMETER.P_CODIGO_MODULO, -- Módulo que ejecuta
  :CND.CND_TXTO,             -- Observaciones
  :CND.CND_CDGO_DVLCION      -- Código de causal
);
```

#### Triggers y Procedimientos Participantes

```plsql
-- GRABAR (procedimiento completo)
PROCEDURE GRABAR IS
  MENSAJE    VARCHAR2(100);
  Fecha      DATE;
  PAGO       VARCHAR2(1);
  RESP       NUMBER;
  valor      number;
BEGIN
  BREAK;
  CONSULTAR_DEVUELTO;
  IF :PARAMETER.P_CODIGO_MODULO = '5' THEN
    IF :ESTADO = '04' THEN
      MOSTRAR_MENSAJE('En el módulo jurídico no se pueden devolver contratos por este concepto.','E',TRUE);
    END IF;
  END IF;
  
  IF :SNA.SNA_ESTDO_SNSTRO IN ('03','04','09') THEN
    MOSTRAR_MENSAJE('El contrato se encuentra desistido o terminado. No puede realizar la operación.','E',TRUE);
  ELSIF :SNA.SNA_ESTDO_SNSTRO != '01' AND :ESTADO = '04' THEN
    MOSTRAR_MENSAJE('El siniestro esta vigente no se puede desistir, se debe terminar el contrato.','E',TRUE);
  ELSIF :SNA.SNA_ESTDO_SNSTRO = '01' AND :ESTADO = '03' THEN
    PAGO := PKG_NVDDES_INDMNZCNES.FUN_VALIDA_PAGOS(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO);
    IF PAGO = 'N' THEN
      SELECT SUM(V.EST_VLOR_CIA) INTO VALOR
        FROM V_ABRESTDCUENTASTT V
       WHERE V.EST_SLCTUD = :SNA_NMRO_ITEM
         AND V.EST_FCHA_MRA = :SNA_FCHA_SNSTRO
         AND V.EST_CRTRIO_CNSLTA = 'S'
         AND V.EST_ESTADO LIKE 'PAGADO%';
      IF NVL(valor,0) = 0 THEN
        MOSTRAR_MENSAJE('El siniestro es nuevo no se puede devolver, se debe desistir el contrato.','E',TRUE);
      END IF;
    END IF;
  END IF;
  -- [Evaluación de deuda y confirmación...]
  -- [Invocación de PRC_DEVOLUCION + COMMIT]
END;
```

**Variables locales de GRABAR:**

| Variable | Tipo | Propósito |
|----------|------|-----------|
| MENSAJE | VARCHAR2(100) | Texto de mensaje (no usado directamente) |
| Fecha | DATE | Variable temporal (no usada) |
| PAGO | VARCHAR2(1) | Resultado de FUN_VALIDA_PAGOS ('S'/'N') |
| RESP | NUMBER | Respuesta de la alerta de confirmación |
| valor | NUMBER | Suma de valores pagados en V_ABRESTDCUENTASTT |

---

