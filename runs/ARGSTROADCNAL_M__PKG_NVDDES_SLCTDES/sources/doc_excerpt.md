<!-- doc L40-L52 -->
### 1.2.1 Tablas Base de Bloques

| Bloque | Tabla Base | Permisos Bloque | WHERE Clause | ORDER BY |
|--------|-----------|-----------------|--------------|----------|
| CG$CTRL | (ninguna — bloque de control) | — | — | — |
| B_PRESENTACION | (ninguna — bloque de presentación) | — | — | — |
| DATOS | (ninguna — bloque de datos sin tabla) | — | — | — |
| SES | SLCTDES_ESTDIOS | QRY, UPD (no INS, no DEL) | — | — |
| DIR | DIRECCIONES | QRY, INS, UPD, DEL | `DI_TPO_DRCCION='E'` | — |
| DRCCNES | DIRECCIONES | QRY, UPD (no DEL) | `DI_TPO_DRCCION='E'` | — |
| ARR | ARRNDTRIOS | QRY, INS, UPD (no DEL) | — | `ARR_TPO_ARRNDTRIO DESC, ARR_NMRO_SLCTUD` |
| HIST_LIM_COB_INDEM | HIST_LIMITES_COB_INDEM | QRY (solo lectura) | — | `HST_FCHA_ACT DESC` |


<!-- doc L782-L789 -->
### Precondiciones Comunes (todos los tipos excepto CTI/CDT)

| Precondición | Validación | Mensaje de Error |
|-------------|-----------|-----------------|
| Conexión Tronador | SALIDA → SELECT 'X' FROM VALIDA_CONTRON | "En el momento no hay conexión con Tronador. Por favor intente más tarde." |
| Punto de atención | :REA_PUNTO_ATENCION IS NULL | "debe digitar el punto de atención." |
| Póliza vigente | :ESTADO IN ('V', 'R', 'T') | "No puede efectuar ninguna modificación a la solicitud. La póliza no se encuentra vigente" |


<!-- doc L790-L830 -->
### Tabla de Restricciones por Tipo de Novedad

#### Campos del Bloque SES

| Campo | AC | AD | RC | RI | RE | TS | AV | GL | MV/IC/GP | CTI | CDT | Otros |
|-------|----|----|----|----|----|----|----|----|----------|-----|-----|-------|
| ses_cnon_arrndmnto | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| ses_cta_admnstrcion | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| ses_nmro_plza | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| ses_tpo_inmble | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ |
| ses_dstno_inmble | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| ses_clse_plza | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| TMP_VLR_ESTDIOS | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ |
| TMP_VLOR_DESCTO | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ |
| LIQ_NO | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ |
| TMP_TPO_SLCTUD | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |

> ✏️ = Editable | ❌ = Solo lectura/deshabilitado

#### Campos del Bloque DIR

| Campo | CTI | CDT | Otros |
|-------|-----|-----|-------|
| dir.di_tlfno | ❌ | ✏️ | Normal |
| dir.di_direccion | ❌ | Normal | Normal |
| dir.di_divpol_codigo | ❌ | Normal | Normal |

#### Permisos del Bloque ARR

| Permiso | AD | RC | RI | AV | Otros |
|---------|----|----|----|----|-------|
| INSERT bloque | ✅ | ✅ | ❌ | ❌ | ❌ |
| UPDATE bloque | ✅ | ✅ | ✅ | ✅ | ✅ |
| ARR_TPO_IDNTFCCION editable | ✅ | ✅ | ✅ (insert) | ❌ | ❌ |
| ARR_NMRO_IDNTFCCION editable | ✅ | ✅ | ✅ (insert) | ❌ | ❌ |
| ARR_ESTDO_CMBIO editable | ✅ | ✅ | ✅ | ✅ | ❌ |
| ARR_TPO_ARRNDTRIO editable | ✅ | ✅ | ✅ (insert) | ❌ | ❌ |
| WHERE adicional en ARR | — | — | `ARR_TPO_ARRNDTRIO IN ('I','P','C')` | — | — |

---


<!-- doc L831-L856 -->
### F3: Novedad — Ampliación de Canon (AC)

#### Descripción
Permite modificar el canon de arrendamiento y la cuota de administración de una solicitud existente. Al cambiar estos valores, se recalcula automáticamente el valor del estudio y se genera una liquidación si corresponde.

#### Campos Habilitados
- SES_CNON_ARRNDMNTO (canon de arrendamiento)
- SES_CTA_ADMNSTRCION (cuota de administración)
- TMP_VLOR_DESCTO (descuento)

#### Flujo en KEY-COMMIT
1. Validar precondiciones comunes (Tronador, punto atención, póliza vigente)
2. No actualiza SES_TPO_SLCTUD (no entra en rama AD/RC/RE)
3. Genera resultado provisional (DAR_RESULTADO_PROVISIONAL)
4. Si VALOR_LIQUIDACION > 0: calcula impuestos y genera recibo (ABR_INSERTA_RCBO)
5. Si póliza mensual: inserta en FCTRCION_SLCTDES

#### Reglas de Negocio Específicas
- GLOBAL.TERMINA_BIEN se establece a 'S' al activar controles
- Al validar SES_CNON_ARRNDMNTO: si valor entre 1 y 20000, se multiplica por 1000; si < 1, se restaura valor anterior
- Al validar SES_CNON_ARRNDMNTO: se reasigna analista según unidad (ASIGNAR_ANALISTA_UNIDAD)
- Al validar SES_CTA_ADMNSTRCION: si valor entre 1 y 5000, se multiplica por 1000; si < 0, se restaura valor anterior
- Ambas validaciones ejecutan CALCULAR_ESTUDIOS y SUMATOTAL

---


<!-- doc L958-L974 -->
### F8: Novedad — Traslado (TS)

#### Descripción
Permite trasladar la solicitud a otra póliza. Habilita el campo de número de póliza para seleccionar la nueva.

#### Campos Habilitados
- SES_NMRO_PLZA (número de póliza — con LOV CGFK$SES_SES_NMRO_PLZA)
- SES_CNON_ARRNDMNTO, SES_CTA_ADMNSTRCION, TMP_VLOR_DESCTO

#### Reglas de Negocio Específicas
- Al validar SES_NMRO_PLZA: consulta PLZAS para verificar que la póliza existe y está vigente (estado V o T)
- Si póliza no existe: "La póliza digitada no existe"
- Si póliza no vigente: "La póliza digitada no se encuentra vigente. No puede realizar la operación."
- El botón L_POLIZA solo muestra LOV si el tipo es 'TS'

---


<!-- doc L1535-L1646 -->
## F14: Cálculo de Estudios e Impuestos

### Descripción
El sistema de cálculos se compone de tres niveles: (1) CALCULAR_ESTUDIOS determina el valor del estudio según el canon y cuota de administración, (2) el paquete IMPUESTOS calcula IVA y retenciones, y (3) SUMATOTAL consolida el total de la liquidación según el tipo de concepto.

### Diagrama de Flujo — Cadena de Cálculo

```mermaid
flowchart TD
    A[Usuario modifica canon o cuota] --> B[WHEN-VALIDATE-ITEM]
    B --> C[CALCULAR_ESTUDIOS]
    C --> C1{Tipo solicitud NO es IN IP PR AJ<br/>y tipo novedad NO es GP IC MV GL?}
    C1 -->|No| C2["TMP_VLR_ESTDIOS := 0"]
    C1 -->|Sí| C3{"Cuota/Canon >= 50%?"}
    C3 -->|Sí| C4["Base = Cuota + Canon"]
    C3 -->|No| C5["Base = Canon"]
    C4 --> C6["Consultar VLRES_ESTDIO_INVSA por rango"]
    C5 --> C6
    C6 --> C7{Indicador = S?}
    C7 -->|Sí| C8["Estudio = ROUND(Base * %/100) + ROUND(Base * %/100 * IVA)"]
    C7 -->|No| C9["Estudio = Valor fijo"]
    C8 --> C10["TMP_VLR_ESTDIOS = Estudio - EstudioAnterior"]
    C9 --> C10
    C10 --> D[SUMATOTAL]
    C2 --> D
    D --> D1{Tipo concepto?}
    D1 -->|VPM| D2["VALOR_LIQUIDACION = Estudio - Descuento"]
    D1 -->|MPV| D3["VALOR_LIQUIDACION = Estudio + Descuento"]
    D1 -->|DES| D4["VALOR_LIQUIDACION = Estudio - Descuento"]
    D1 -->|Otro| D5["VALOR_LIQUIDACION = Estudio"]
    D2 --> E["Impuestos.CalcPgoSol(VALOR_LIQUIDACION, 1)"]
    D3 --> E
    D4 --> E
    D5 --> E
    E --> F["LISTINSR = cadena con desglose TOT, PSE, IVAS, etc."]
```

### CALCULAR_ESTUDIOS — Detalle

**Entradas:**
- `SES_CNON_ARRNDMNTO` — Canon de arrendamiento
- `SES_CTA_ADMNSTRCION` — Cuota de administración
- `SES_VLR_ESTDIO` — Valor acumulado de estudio anterior
- `TMP_TPO_SLCTUD` — Tipo de novedad
- `SES_TPO_SLCTUD` — Tipo de solicitud actual
- `TIPO` — Concepto de liquidación (VPM, MPV, DES)
- `TMP_VLOR_DESCTO` — Valor del descuento
- Parámetro `liquida` — 'S' para recalcular, 'N' para solo si cambió

**Lógica de cálculo:**

| Paso | Regla | Detalle |
|------|-------|---------|
| 1 | Exclusión | No calcula si tipo solicitud es IN, IP, PR, AJ o novedad es GP, IC, MV, GL |
| 2 | Base de cálculo (RN-038) | Si `Cuota / Canon >= 50%` → Base = Cuota + Canon. Si no → Base = Canon |
| 3 | Consulta tarifa | `SELECT VEI_INDCDOR_VLOR_PRCNTJE, VEI_VLOR_PRCNTJE_ESTDIO FROM VLRES_ESTDIO_INVSA WHERE Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA` |
| 4 | Cálculo (RN-039) | Si indicador = 'S': `Estudio = ROUND(Base * Valor/100) + ROUND(Base * Valor/100 * IVA)`. Si no: `Estudio = Valor` (fijo) |
| 5 | Diferencia (RN-040) | Si diferencia entre 1 y 10 → se ignora (TMP_VLR_ESTDIOS := 0) |
| 6 | Asignación | `TMP_VLR_ESTDIOS = Estudio - EstudioAnterior` (ajustado por tipo concepto) |

**Salidas:**
- `TMP_VLR_ESTDIOS` — Valor del estudio de la novedad actual

### Paquete IMPUESTOS — Detalle

#### GenControl(Concepto, Cia)
Carga la estructura de impuestos en la cadena `P_IMPUESTOS`.

**Tablas consultadas:** IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS

**Formato de la cadena P_IMPUESTOS:**
```
#IMPUCIA CNPSC         BASE_IMPN         COBR_MINM   TASA
#IVA 42  IVASS         0                 0       0.19
```
Cada registro: `#` + impuesto(4) + compañía(2) + concepto(4) + cal_cobro(1) + rpo_suma(1) + base_impn(18) + cobr_minm(18) + tasa(7)

#### CambAutom(Impuestos, Cia, SiNo)
Cambia el indicador S/N de un impuesto específico en la cadena P_IMPUESTOS.

**Regla especial para jurídicos (NT):** Si el tercero es jurídico (NT) y su nacionalidad (NAZ_CODIGO) no es 2 (extranjero), los impuestos RIVA e ICA no se activan.

#### CalcPgoSol(vValorBase, Sign)
Calcula los impuestos sobre el valor base y genera la cadena LISTINSR con el desglose.

**Lógica por tipo de impuesto:**

| Tipo | Cálculo |
|------|---------|
| IVA | `vValorImp = vValorBases / (Tasa + 1)` → separa base e IVA del valor total |
| Otros (RET, RIVA, ICA) | Si base > mínimo: `vValorImp = vValorBases * Tasa`. Si no: `vValorImp = cobro_mínimo` |

**Formato de LISTINSR:**
```
,TOT 12345,PSE 10000,IVAS2345,
```

### SUMATOTAL — Detalle

**Lógica (RN-041):**

| Tipo Concepto | Fórmula |
|--------------|---------|
| VPM (Menor valor pagado) | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS - TMP_VLOR_DESCTO` |
| MPV (Mayor valor pagado) | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS + TMP_VLOR_DESCTO` |
| DES (Descuento) | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS - TMP_VLOR_DESCTO` |
| Otro | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS` |

Después del cálculo, ejecuta `Impuestos.CalcPgoSol(VALOR_LIQUIDACION, 1)` y limpia `LISTINSR`.

---


<!-- doc L1647-L1759 -->
## F15: Generación de Liquidaciones y Recibos

### Descripción
El procedimiento ABR_INSERTA_RCBO crea un recibo de caja completo con integración al sistema de tesorería (Tronador). Inserta en 4 tablas de recibos y llama a 3 procedimientos del paquete PK_INTER_TESO_SAI_INT.

### Diagrama de Flujo

```mermaid
flowchart TD
    A["ABR_INSERTA_RCBO(Ciudad, Oficina, Mensaje)"] --> B["Obtener IVA: PKG_OPERACION.FUN_VALOR_IVA"]
    B --> C{Tipo novedad?}
    C -->|MV| D1["vTexto='Pagos estudio por garantia' vCobro='73'"]
    C -->|IC| D2["vTexto='Pagos por visita inspección' vCobro='74'"]
    C -->|GP| D3["vTexto='Pagos estudio asignacion cupo' vCobro='72'"]
    C -->|Otros| D4["vTexto='Pago estudio solicitud No.X' vCobro='70'"]
    D1 --> E["Valor := VALOR_LIQUIDACION"]
    D2 --> E
    D3 --> E
    D4 --> E
    E --> F{Valor menor a 1?}
    F -->|Sí| G[RETURN sin crear recibo]
    F -->|No| H["1. INSERT RCBOS_CJA (estado 'T')"]
    H --> I["2. pk_inter_teso_sai_int.nuevo_docu"]
    I --> J["3. INSERT DTLLES_RCBOS_CJA"]
    J --> K["Calcular v_valor_e = VALOR / (1 + IVA/100)"]
    K --> L["4. INSERT CNCPTOS_DTLLE_RCBOS (concepto PSE, valor base)"]
    L --> M["5. pk_inter_teso_sai_int.total_concepto"]
    M --> N["6. INSERT CNCPTOS_DTLLE_RCBOS (concepto IVAS, valor IVA)"]
    N --> O["7. pk_inter_teso_sai_int.det_concepto"]
    O --> P["8. INSERT RLCION_RCBOS_CJA"]
    P --> Q["9. pk_inter_teso_sai_int.cerrar_liquidacion"]
    Q --> R{Tipo MPV y descuento >= parámetro?}
    R -->|Sí| S["INSERT NOTAS_CREDITO_CREAR"]
    R -->|No| T{Póliza mensual = S?}
    S --> T
    T -->|Sí| U["INSERT FCTRCION_SLCTDES + RELACION_FACTURAS_RCBOS"]
    T -->|No| V[Fin - Mensaje con número de liquidación]
    U --> V
```

### Tablas Insertadas

| Orden | Tabla | Campos Clave | Valores |
|-------|-------|-------------|---------|
| 1 | RCBOS_CJA | RCC_NMRO_RCBO, RCC_CIA_CDGO, RCC_ESTDO_RCBO | Numero_recibo, '42', 'T' (Tramitado) |
| 2 | DTLLES_RCBOS_CJA | DRC_NMRO_RCBO, DRC_CDGO_RCDO | Numero_recibo, vCobro (70/72/73/74) |
| 3 | CNCPTOS_DTLLE_RCBOS (base) | CDR_CDGO_CNCPTO, CDR_VLOR | ConceptoETS (PSE), v_valor_e |
| 4 | CNCPTOS_DTLLE_RCBOS (IVA) | CDR_CDGO_CNCPTO, CDR_VLOR | 'IVAS', VALOR_LIQUIDACION - v_valor_e |
| 5 | RLCION_RCBOS_CJA | Compañía, Número, Valor | '40', Numero, VALOR_LIQUIDACION |
| 6* | NOTAS_CREDITO_CREAR | SOLICITUD, LIQUIDACION, MAYOR_VALOR_PAGADO | SES_NMRO, Numero, TMP_VLOR_DESCTO |
| 7* | FCTRCION_SLCTDES | FCS_SLCTUD, FCS_LQDCION | SES_NMRO, Numero |
| 8* | RELACION_FACTURAS_RCBOS | RFR_NRO_RECIBO, RFR_NRO_POLIZA | Numero, SES_NMRO_PLZA |

> *Condicionales: 6 solo si tipo MPV y descuento >= parámetro. 7-8 solo si póliza mensual.

### Integraciones con Tesorería (PK_INTER_TESO_SAI_INT)

| Procedimiento | Parámetros | Propósito |
|--------------|-----------|-----------|
| `nuevo_docu` | Numero, P_CIA_TRO42, 'E', NMR_IDENTIFICACION, TPO_IDENTIFICACION, ACTIVIDAD, VALOR_LIQUIDACION, P_CON_TESO, P_AGCIA_TRON42, Descripcion, Texto, SES_NMRO_PLZA, user | Crear documento de liquidación en Tronador |
| `total_concepto` | Numero, ConceptoETS, DescConce, v_valor_e | Registrar total del concepto base (estudio) |
| `det_concepto` | Numero, ConceptoETS, Concepto, DescConce, v_valor_iva | Registrar detalle del concepto IVA |
| `cerrar_liquidacion` | Numero, P_CIA_TRO42, 'E', Fecha | Cerrar/finalizar la liquidación en Tronador |

### Otras Integraciones Externas

| Paquete | Procedimiento | Contexto | Datos Enviados | Datos Recibidos |
|---------|--------------|----------|----------------|-----------------|
| PKG_WRAPPER_TERCEROS_BASICO | PRC_CONSULTA_NATURAL | POST-QUERY ARR | tipo_doc, numero_doc, sistema_origen, pais, IP | primer_nombre, segundo_nombre, apellidos, sexo, email, dirección, ciudad, teléfono |
| PKG_WRAPPER_TERCEROS_BASICO | PRC_CONSULTA_JURIDICO | POST-QUERY ARR | tipo_doc, numero_doc, sistema_origen, pais, IP | razon_social, email, dirección oficina, ciudad, teléfono |
| PKG_WRAPPER_TERCEROS_BASICO | PRC_ACTUALIZA_NATURAL | POST-INSERT ARR | tipo_doc, numero_doc, fecha, email | codigo_error, mensaje_error |
| PKG_WRAPPER_TERCEROS_BASICO | PRC_ACTUALIZA_JURIDICO | POST-INSERT ARR | tipo_doc, numero_doc, fecha, email | codigo_error, mensaje_error |
| pkg_terceros_wrapper | CREA_TERCERO_NATURAL | INSERTAR_TERCERO | tipo_doc, numero_doc, nombres, apellidos, sexo, dirección, ciudad, teléfono, email | codigo_error, mensaje_error |
| pkg_terceros_wrapper | CREA_TERCERO_JURIDICO | INSERTAR_TERCERO | tipo_doc, numero_doc, razon_social, email, dirección, ciudad, teléfono | codigo_error, mensaje_error |
| PKG_API1 | PRC_MODIFICA_MEDIO | POST-UPDATE ARR | numero_doc, tipo_doc, descripcion_medio, tipo_medio=6, usuario | — |
| PKG_API1 | PRC_CREA_MEDIOS | POST-UPDATE ARR | secuencia_tercero, numero_doc, tipo_doc, tipo_medio=6, descripcion=email | p_sqlerr, p_sqlerrm |
| PKG_API1 | PRC_MODIFICA_JURIDICO | WVI PRS_NOMB_R | numero_doc, tipo_doc, secuencia, representante_legal, doc_representante | p_sqlerr, p_sqlerrm |
| PKG_OPERACION | FUN_VALOR_IVA | ABR_INSERTA_RCBO | — | Tasa de IVA vigente |
| PK_TERCEROS | F_NOMBRES | POST-QUERY SES/ARR | numero_doc, tipo_doc | Nombre completo |
| PK_TERCEROS | CLIENTE_RESTRINGIDO | WVI ARR_NMRO_IDNTFCCION | tipo_doc, numero_doc, modulo, operación | esta, tipo_res, mensaje |
| PK_TERCEROS | PRC_VALIDAR_DIRECCION | WVI DI_DIRECCION | dirección | dirección_estandar, mensaje, código |
| NUMERACIONR | TRAE_SECUENCIA | POST-QUERY SES | compañía, sucursal, 'Recibo Caja', secuencia | número |

### Diagrama de Integraciones Externas

```mermaid
flowchart LR
    FORMA[ARGSTROADCNAL_M] --> TESO["PK_INTER_TESO_SAI_INT<br/>(Tesorería/Tronador)"]
    FORMA --> TERC_W["PKG_WRAPPER_TERCEROS_BASICO<br/>(Consulta/Actualiza Terceros)"]
    FORMA --> TERC_C["pkg_terceros_wrapper<br/>(Crea Terceros)"]
    FORMA --> API1["PKG_API1<br/>(Medios comunicación/Jurídicos)"]
    FORMA --> PK_T["PK_TERCEROS<br/>(Nombres/Restricciones/Direcciones)"]
    FORMA --> PKG_OP["PKG_OPERACION<br/>(IVA)"]
    FORMA --> NUM["NUMERACIONR<br/>(Secuencias)"]
    FORMA --> AUD["AUDITORIA_SOL"]
    FORMA --> EST["CESTDOCNCTA"]
    FORMA --> CUM["ACMLOS.FMX"]
    FORMA --> NOV["NVDDES_ESTUDIOS"]
    TESO --> BD_TESO[("Tronador")]
    TERC_W --> BD_TERC[("Terceros")]
    TERC_C --> BD_TERC
    API1 --> BD_TERC
```

---

*Fin de Tarea 7 — Cálculos, Procesamiento e Integraciones (F14, F15)*

*Se documentaron: cadena de cálculo completa (CALCULAR_ESTUDIOS → SUMATOTAL → CalcPgoSol), paquete IMPUESTOS con 3 procedimientos, ABR_INSERTA_RCBO con 9 pasos y 8 tablas, 4 integraciones con tesorería, 14 integraciones externas totales, y diagrama de arquitectura de integraciones.*


---


<!-- doc L1336-L3331 -->
# PARTE 3: REGLAS DE NEGOCIO Y VALIDACIONES

## 3.1 Catálogo General de Reglas

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje de Error | Origen | Func. |
|----|-----------|-------------|-----------------|-----------------|--------|-------|
| RN-001 | Precondición | Debe existir conexión con Tronador | `SALIDA → SELECT 'X' FROM VALIDA_CONTRON` | "En el momento no hay conexión con Tronador. Por favor intente más tarde." | KEY-COMMIT | F3-F11 |
| RN-002 | Precondición | Debe existir punto de atención | `:REA_PUNTO_ATENCION IS NULL` | "debe digitar el punto de atención." | KEY-COMMIT, WHEN-VALIDATE-ITEM (REA_PUNTO_ATENCION) | F3-F11 |
| RN-003 | Estado | La póliza debe estar vigente | `:ESTADO IN ('V', 'R', 'T')` | "No puede efectuar ninguna modificación a la solicitud. La póliza no se encuentra vigente" | KEY-COMMIT | F3-F11 |
| RN-004 | Precondición | Debe ingresar solicitud y tipo de novedad | `:SES_NMRO IS NULL OR :TMP_TPO_SLCTUD IS NULL` | "Para nueva consulta digite la solicitud" | PRE-QUERY (SES) | F2 |
| RN-005 | Estado | No actualizar tipo si solicitud es PR, IN, IP o AJ | `:SES.SES_TPO_SLCTUD NOT IN('PR','IN','IP','AJ')` | (sin mensaje, simplemente no actualiza) | PRE-UPDATE (SES), KEY-COMMIT | F4,F5,F7 |
| RN-006 | Validación campo | Canon: si entre 1 y 20000, multiplicar por 1000 | `:SES.SES_CNON_ARRNDMNTO BETWEEN 1 AND 20000` | (auto-corrección) | WVI SES_CNON_ARRNDMNTO | F3 |
| RN-007 | Validación campo | Canon: si menor a 1, restaurar valor anterior | `:SES.SES_CNON_ARRNDMNTO < 1` | (auto-corrección a TMP_VLR_CNON) | WVI SES_CNON_ARRNDMNTO | F3 |
| RN-008 | Validación campo | Cuota admin: si entre 1 y 5000, multiplicar por 1000 | `:SES.SES_CTA_ADMNSTRCION BETWEEN 1 AND 5000` | (auto-corrección) | WVI SES_CTA_ADMNSTRCION | F3 |
| RN-009 | Validación campo | Cuota admin: si menor a 0, restaurar valor anterior | `:SES.SES_CTA_ADMNSTRCION < 0` | (auto-corrección a TMP_VLR_CUOTA) | WVI SES_CTA_ADMNSTRCION | F3 |
| RN-010 | Validación campo | Valor estudio no puede ser negativo | `NVL(:SES.TMP_VLR_ESTDIOS,0) < 0` | "El valor del Estudio no puede ser menor a $0." | WVI TMP_VLR_ESTDIOS | F11 |
| RN-011 | Validación campo | Descuento tipo DES: requiere autorización si > 1 | `:TIPO = 'DES' AND :SES.TMP_VLOR_DESCTO > 1` | "No se encuentra autorizado para realizar un descuento." | WVI TMP_VLOR_DESCTO | F3,F10 |
| RN-012 | Validación campo | Descuento GL: no puede superar valor del estudio | `:TMP_TPO_SLCTUD = 'GL' AND :SES.TMP_VLOR_DESCTO > NVL(:SES.SES_VLR_ESTDIO,0)` | "El descuento no puede ser mayor al valor del estudio" | WVI TMP_VLOR_DESCTO | F10 |
| RN-013 | Validación campo | Descuento no-GL: si <= 0, se establece a 0 | `:TMP_TPO_SLCTUD <> 'GL' AND NVL(:SES.TMP_VLOR_DESCTO,0) <= 0` | (auto-corrección a 0) | WVI TMP_VLOR_DESCTO | F3 |
| RN-014 | Validación campo | Liquidación GL: debe existir y estar anulada | `VERRECBAN: SELECT SUM(EST_VLOR_AFNZDO) FROM ESTADO_CTA_RCBOS WHERE EST_ESTDO_RCBO = 'A'` | "Liquidacion no existe o no esta anulada" | WVI LIQ_NO, VERRECBAN | F10 |
| RN-015 | Validación campo | Descuento GL no puede superar liquidación anterior | `Descuento > NVL(DUMMY,0) AND NVL(DUMMY,0) > 0` | "El descuento no puede superar la liquidacion anterior por valor de: $X" | VERRECBAN | F10 |
| RN-016 | Estado | Póliza debe existir para traslado | `SELECT ... FROM PLZAS WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA` | "La póliza digitada no existe." | WVI SES_NMRO_PLZA | F8 |
| RN-017 | Estado | Póliza debe estar vigente para traslado | `:ESTADO <> 'V' AND :ESTADO <> 'T'` | "La póliza digitada no se encuentra vigente. No puede realizar la operación." | WVI SES_NMRO_PLZA | F8 |
| RN-018 | Restricción tipo | RC: solo puede reemplazar coarrendatarios | `:ARR_TPO_ARRNDTRIO <> 'C'` (en PRE-INSERT con tipo RC) | "El cambio de Coarrendatario no puede ser por un inqulino." | PRE-INSERT (ARR) | F5 |
| RN-019 | Estado | RC: no puede reemplazar coarrendatario ya anulado | `:ARR_ESTDO = 'A'` (en WVI ARR_ESTDO_CMBIO con tipo RC) | "No puede remplazar un coarrendatario que ya esta anulado." | WVI ARR_ESTDO_CMBIO | F5 |
| RN-020 | Estado | RI: no puede anular arrendatario ya anulado | `:ARR_ESTDO = 'A'` (en WVI ARR_ESTDO_CMBIO con tipo RI) | "No puede remplazar un arrendatario que ya esta anulado." | WVI ARR_ESTDO_CMBIO | F6 |
| RN-021 | Restricción tipo | AV: solo puede reactivar arrendatarios anulados | `:ARR_ESTDO <> 'A'` (en CAMBIO_ESTADO) | "No puede activar un arrendatario vigente" | CAMBIO_ESTADO | F9 |
| RN-022 | Restricción tipo | AV: debe seleccionar exactamente un arrendatario | `MARCADOS = 0` o `MARCADOS >= 2` | "No escogio un arrendatario para reactivarlo." / "Sólo puede activar un arrendatario." | CAMBIO_ESTADO | F9 |
| RN-023 | Restricción tipo | RI: solo puede marcar un arrendatario para cambio | `MARCADOS >= 2` (en CAMBIO_INQUILINO) | "Sólo puede marcar un arrendatario por el cual va a hacer cambio del Inquilino principal." | CAMBIO_INQUILINO | F6 |
| RN-024 | Restricción tipo | RI: no puede cambiar por el mismo inquilino | `:ARR_NMRO_SLCTUD = :SES_NMRO` (en CAMBIO_INQUILINO) | "Error: Esta realizando el cambio de Inquilino por el mismo." | CAMBIO_INQUILINO | F6 |
| RN-025 | Integridad | Arrendatario no puede estar duplicado en solicitud | `SELECT ARR_NMRO_IDNTFCCION FROM ARRNDTRIOS WHERE ARR_NMRO_IDNTFCCION = :ARR AND ARR_SES_NMRO = :SES` | "La persona ya se encuentra asignada como arrendatario" | WVI ARR_NMRO_IDNTFCCION | F13 |
| RN-026 | Validación campo | Tipo arrendatario debe ser I, P o C | `:ARR.ARR_TPO_ARRNDTRIO NOT IN ('P','I','C')` | "El tipo de arrendatario debe ser I, P o C." | WVI ARR_TPO_ARRNDTRIO | F13 |
| RN-027 | Validación campo | Tipo identificación debe existir | `SELECT CODIGO FROM TIPOS_DOCUMENTO WHERE CODIGO = :ARR_TPO_IDNTFCCION` (NO_DATA_FOUND) | "Tipo de identificacion errado ..." | WVI ARR_TPO_IDNTFCCION | F13 |
| RN-028 | Seguridad | Verificar cliente restringido | `PK_TERCEROS.CLIENTE_RESTRINGIDO(...)` → ESTA = '1' | Mensaje dinámico de restricción | KEY-NEXT-ITEM ARR_NMRO_IDNTFCCION, WVI ARR_NMRO_IDNTFCCION | F19 |
| RN-029 | Seguridad | Verificar archivo especial | `VERIFICAR_ESPECIAL(...)` → ESTA = '1' | "El Arrendatario identificado como X Se encuentra en Archivo Especial." | PRE-INSERT (ARR) | F19 |
| RN-030 | Seguridad | Verificar proceso jurídico | `JURIDICO_ANALISIS(...)` → ESTA = '1' | "El Arrendatario identificado como X Se encuentra en Cobranza o Proceso Jurídico" | PRE-INSERT (ARR), POST-TEXT-ITEM ARR_NMRO_IDNTFCCION | F19 |
| RN-031 | Validación campo | Email: formato válido | `INSTR(@)=0 OR INSTR(.)=0 OR INSTR(' ')<>0 OR LENGTH<7` | "La dirección de Correo No es Valida." | WVI EMAIL | F13 |
| RN-032 | Validación campo | Apellido obligatorio | `:ARR.APE_ASEG IS NULL` | "Debe ingresar el Apellido o razón social del Arrendatario" | WVI APE_ASEG | F13 |
| RN-033 | Validación campo | Sexo obligatorio para personas naturales nuevas | `:ARR_TPO_IDNTFCCION <> 'NT' AND :ARR.SEXO IS NULL AND :EXISTE_TERCERO = 'N'` | "Debe ingresar el sexo del Arrendatario" | WVI SEXO | F13 |
| RN-034 | Integridad | No cambiar datos de tercero existente | `:EXISTE_TERCERO = 'S' AND campo <> campo_anterior` | "No puede cambiar el nombre/dirección/teléfono del arrendantario debe reportar el cambio por Terceros" | WVI APE_ASEG, NOMBRE_ARR, DIRECCION_ARR, TELEFONO_ARR | F13 |
| RN-035 | Validación campo | Dirección: estandarización obligatoria | `PK_TERCEROS.PRC_VALIDAR_DIRECCION(...)` → resultado NULL | Mensaje dinámico de validación | WVI DI_DIRECCION (DIR y DRCCNES) | F16 |
| RN-036 | Control acceso | Rol 5 requerido para editar SES_UAR | `SELECT COUNT(1) FROM ROLES_USRIOS WHERE RUS_CDGO_ROL = '5'` → 0 | (deshabilita campo sin mensaje) | PRE-BLOCK (SES) | F18 |
| RN-037 | Control acceso | Rol 5 requerido para cambio de estado de arrendatario | `PR_CONTROL_TRANSACCION(...)` → l_existe = 0 | "El usuario no cuenta con los permisos para realizar esta operación." | WHEN-CHECKBOX-CHANGED ARR_ESTDO_CMBIO | F18 |
| RN-038 | Cálculo | Base de estudio: si cuota/canon >= 50%, base = cuota + canon | `NVL(SES_CTA_ADMNSTRCION,0)/NVL(SES_CNON_ARRNDMNTO,0) >= 0.5` | — | CALCULAR_ESTUDIOS | F14 |
| RN-039 | Cálculo | Valor estudio por porcentaje o valor fijo | `IF INDICADOR = 'S' THEN Estudio := ROUND(Base * VALOR/100) + ROUND(Base * VALOR/100 * IVA)` | — | CALCULAR_ESTUDIOS | F14 |
| RN-040 | Cálculo | Diferencia menor a 10 se ignora | `(Estudio - EstudioOld) BETWEEN 1 AND 10` → TMP_VLR_ESTDIOS := 0 | — | CALCULAR_ESTUDIOS | F14 |
| RN-041 | Cálculo | Liquidación según tipo concepto | `DECODE(:TIPO,'DES',-1,1) * DESCTO + ESTUDIO` | — | SUMATOTAL | F14 |
| RN-042 | Precondición | No generar recibo para tipo Inducción | `:SES.SES_TPO_SLCTUD != 'IN'` | — | KEY-COMMIT | F15 |
| RN-043 | Integridad | Solicitud asegurada: advertencia informativa | `SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SES_NMRO` > 0 | "La solicitud ya se encuentra asegurada. Cualquier cambio debe ser reportado..." | POST-QUERY (SES) | F2 |
| RN-044 | Cálculo | Nota crédito si mayor valor pagado supera parámetro | `:TIPO = 'MPV' AND :TMP_VLOR_DESCTO >= V_VALOR_PAR` (de PRMTRS_FCTRCN cod=1) | — | ABR_INSERTA_RCBO | F15 |
| RN-045 | Estado | Deuda se marca 'N' si estudio - descuento - pagos = 0 | `:SES_VLR_ESTDIO - :SES.SES_VLOR_DESCTO - :SES.SES_PGO_PGDO = 0` | — | PRE-UPDATE (SES) | F3-F11 |

---

## 3.2 Validaciones por Campo

### SES_CNON_ARRNDMNTO (Canon de Arrendamiento)
| Regla | Validación | Efecto |
|-------|-----------|--------|
| RN-006 | Valor entre 1 y 20,000 | Se multiplica por 1,000 (asume que el usuario ingresó en miles) |
| RN-007 | Valor menor a 1 | Se restaura al valor anterior (TMP_VLR_CNON) |
| — | Cambio de valor | Reasigna analista (ASIGNAR_ANALISTA_UNIDAD), recalcula estudios (CALCULAR_ESTUDIOS), recalcula total (SUMATOTAL) |

### SES_CTA_ADMNSTRCION (Cuota de Administración)
| Regla | Validación | Efecto |
|-------|-----------|--------|
| RN-008 | Valor entre 1 y 5,000 | Se multiplica por 1,000 |
| RN-009 | Valor menor a 0 | Se restaura al valor anterior (TMP_VLR_CUOTA) |
| — | Cambio de valor | Recalcula estudios y total |

### TMP_VLR_ESTDIOS (Valor del Estudio de la Novedad)
| Regla | Validación | Efecto |
|-------|-----------|--------|
| RN-010 | Valor negativo | Se establece a 0 con mensaje |
| — | Cambio de valor | Ejecuta VALIDAR_ESTADO, recalcula si canon o cuota cambiaron, ejecuta SUMATOTAL |

### TMP_VLOR_DESCTO (Valor del Descuento)
| Regla | Validación | Efecto |
|-------|-----------|--------|
| RN-011 | Tipo DES y descuento > 1 | Requiere autorización (actualmente auto-aprobado, AUTORIZACION comentado). Calcula VALOR_LIQUIDACION |
| RN-012 | Tipo GL y descuento > valor estudio acumulado | Mensaje de error, no permite |
| RN-013 | Tipo no-GL y descuento <= 0 | Se establece a 0 |
| — | Cambio de valor | Ejecuta SUMATOTAL |

### LIQ_NO (Número de Liquidación para Descuento GL)
| Regla | Validación | Efecto |
|-------|-----------|--------|
| RN-014 | Si valor > 0 | Ejecuta VERRECBAN para validar que la liquidación existe y está anulada |

### ARR_NMRO_IDNTFCCION (Identificación del Arrendatario)
| Regla | Validación | Efecto |
|-------|-----------|--------|
| RN-025 | Ya existe en la solicitud | Mensaje de error |
| RN-028 | Cliente restringido | Mensaje de restricción (puede bloquear o advertir según tipo) |
| RN-030 | En proceso jurídico | Mensaje informativo, marca ARR_OBSRVCNES = 'J' |
| — | Cambio de valor | Consulta tercero, busca solicitud anterior, obtiene localidad |

---

## 3.3 Restricciones por Tipo de Operación

### Campos del Bloque SES

| Campo | AC | AD | RC | RI | RE | TS | AV | GL | MV/IC/GP | CTI | CDT |
|-------|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--------:|:---:|:---:|
| SES_CNON_ARRNDMNTO | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ |
| SES_CTA_ADMNSTRCION | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ |
| SES_NMRO_PLZA | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ |
| SES_TPO_INMBLE | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ |
| TMP_VLR_ESTDIOS | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ |
| TMP_VLOR_DESCTO | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ✏️ | ❌ | ❌ | ❌ |
| LIQ_NO | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ |

> ✏️ = Editable | ❌ = Solo lectura

### Permisos del Bloque ARR

| Operación | AD | RC | RI | AV | Otros |
|-----------|:--:|:--:|:--:|:--:|:-----:|
| INSERT | ✅ | ✅ | ❌ | ❌ | ❌ |
| UPDATE | ✅ | ✅ | ✅ | ✅ | ✅ |
| ARR_ESTDO_CMBIO editable | ✅ | ✅ | ✅ | ✅ | ❌ |
| ARR_TPO_IDNTFCCION editable | ✅ | ✅ | ✅(ins) | ❌ | ❌ |

### Permisos del Bloque DIR

| Operación | AD, RC, RI, null | CTI | CDT | Otros |
|-----------|:----------------:|:---:|:---:|:-----:|
| INSERT | ❌ | ❌ | ❌ | ✅ |
| UPDATE | ❌ | ❌ | ✅(teléfono) | ✅ |
| DI_DIRECCION editable | ❌ | ❌ | Normal | ✅ |
| DI_TLFNO editable | Normal | ❌ | ✅ | Normal |

---

## 3.4 Validaciones de Estado y Precondiciones

### Operación: Guardar (KEY-COMMIT) — Tipos NO CTI/CDT

| Orden | Regla | Precondición | Si falla |
|-------|-------|-------------|----------|
| 1 | RN-001 | Conexión con Tronador activa | EXIT_FORM con FULL_ROLLBACK |
| 2 | RN-002 | Punto de atención diligenciado | Mensaje de error |
| 3 | RN-003 | Póliza en estado V, R o T | Mensaje de error, no procesa |
| 4 | RN-005 | Tipo solicitud actual no es PR, IN, IP, AJ | No actualiza SES_TPO_SLCTUD (silencioso) |
| 5 | RN-042 | Tipo solicitud no es IN (Inducción) | No genera recibo (silencioso) |

### Operación: Guardar (KEY-COMMIT) — Tipos CTI/CDT

| Orden | Regla | Precondición | Si falla |
|-------|-------|-------------|----------|
| 1 | — | No requiere conexión Tronador | — |
| 2 | — | No requiere punto de atención | — |
| 3 | — | No requiere póliza vigente | — |
| — | — | Solo inserta en AUDTRIAS_SLCTDES y COMMIT | — |

### Operación: Consultar (PRE-QUERY)

| Orden | Regla | Precondición | Si falla |
|-------|-------|-------------|----------|
| 1 | RN-004 | SES_NMRO y TMP_TPO_SLCTUD no nulos | Mensaje informativo |

### Operación: Insertar Arrendatario (PRE-INSERT ARR)

| Orden | Regla | Precondición | Si falla |
|-------|-------|-------------|----------|
| 1 | RN-029 | Verificar archivo especial | Mensaje informativo, marca observaciones |
| 2 | RN-030 | Verificar proceso jurídico | Mensaje informativo, marca observaciones |
| 3 | RN-018 | Si tipo RC: arrendatario debe ser tipo C | TERMINA_BIEN := 'N', mensaje error |

### Operación: Verificar recibo generado (post KEY-COMMIT)

| Orden | Regla | Precondición | Si falla |
|-------|-------|-------------|----------|
| 1 | — | Recibo existe en RCBOS_CJA | EXIT_FORM con FULL_ROLLBACK |
| 2 | — | Detalle existe en DTLLES_RCBOS_CJA | Anula recibo (RCC_ESTDO_RCBO := 'V') |
| 3 | — | Conceptos existen en CNCPTOS_DTLLE_RCBOS | Anula recibo (RCC_ESTDO_RCBO := 'V') |

---

## 3.5 Control de Acceso por Rol

| Regla | Rol | Campo/Funcionalidad | Verificación | Efecto si no tiene rol |
|-------|-----|---------------------|-------------|----------------------|
| RN-036 | Rol 5 | Campo SES_UAR | `SELECT COUNT(1) FROM ROLES_USRIOS WHERE RUS_CDGO_ROL = '5' AND RUS_CDGO_USRIO = :P_CODIGO_USUARIO` | SET_ITEM_PROPERTY(SES_UAR, UPDATE_ALLOWED, PROPERTY_FALSE) — campo no editable |
| RN-037 | Rol 5 | Checkbox ARR_ESTDO_CMBIO (cuando codeudor es inquilino asegurado) | PR_CONTROL_TRANSACCION → `SELECT COUNT(1) FROM ROLES_USRIOS WHERE RUS_CDGO_ROL = 5` | Mensaje "El usuario no cuenta con los permisos para realizar esta operación." + revierte checkbox + navega a SES.SES_NMRO |
| — | (cualquiera) | Autorización de descuentos | AUTORIZACION → abre forma 'logon' | Si no autorizado: TMP_VLOR_DESCTO := 0, mensaje "No se encuentra autorizado para realizar un descuento." (Nota: actualmente auto-aprobado en código) |

> **Nota histórica (Mantis 61845, 27/07/2017)**: El control de transacción PR_CONTROL_TRANSACCION fue creado originalmente para el rol 131. Posteriormente se cambió al rol 5.

---

*Fin de Tarea 6 — Reglas de Negocio y Validaciones (Parte 3)*

*Se documentaron 45 reglas de negocio en 8 categorías: 5 precondiciones, 12 validaciones de campo, 7 restricciones por tipo, 4 validaciones de estado, 3 de seguridad, 5 de cálculo, 3 de integridad, 3 de control de acceso. Incluye tablas cruzadas de restricciones por tipo y precondiciones por operación.*


---

## F14: Cálculo de Estudios e Impuestos

### Descripción
El sistema de cálculos se compone de tres niveles: (1) CALCULAR_ESTUDIOS determina el valor del estudio según el canon y cuota de administración, (2) el paquete IMPUESTOS calcula IVA y retenciones, y (3) SUMATOTAL consolida el total de la liquidación según el tipo de concepto.

### Diagrama de Flujo — Cadena de Cálculo

```mermaid
flowchart TD
    A[Usuario modifica canon o cuota] --> B[WHEN-VALIDATE-ITEM]
    B --> C[CALCULAR_ESTUDIOS]
    C --> C1{Tipo solicitud NO es IN IP PR AJ<br/>y tipo novedad NO es GP IC MV GL?}
    C1 -->|No| C2["TMP_VLR_ESTDIOS := 0"]
    C1 -->|Sí| C3{"Cuota/Canon >= 50%?"}
    C3 -->|Sí| C4["Base = Cuota + Canon"]
    C3 -->|No| C5["Base = Canon"]
    C4 --> C6["Consultar VLRES_ESTDIO_INVSA por rango"]
    C5 --> C6
    C6 --> C7{Indicador = S?}
    C7 -->|Sí| C8["Estudio = ROUND(Base * %/100) + ROUND(Base * %/100 * IVA)"]
    C7 -->|No| C9["Estudio = Valor fijo"]
    C8 --> C10["TMP_VLR_ESTDIOS = Estudio - EstudioAnterior"]
    C9 --> C10
    C10 --> D[SUMATOTAL]
    C2 --> D
    D --> D1{Tipo concepto?}
    D1 -->|VPM| D2["VALOR_LIQUIDACION = Estudio - Descuento"]
    D1 -->|MPV| D3["VALOR_LIQUIDACION = Estudio + Descuento"]
    D1 -->|DES| D4["VALOR_LIQUIDACION = Estudio - Descuento"]
    D1 -->|Otro| D5["VALOR_LIQUIDACION = Estudio"]
    D2 --> E["Impuestos.CalcPgoSol(VALOR_LIQUIDACION, 1)"]
    D3 --> E
    D4 --> E
    D5 --> E
    E --> F["LISTINSR = cadena con desglose TOT, PSE, IVAS, etc."]
```

### CALCULAR_ESTUDIOS — Detalle

**Entradas:**
- `SES_CNON_ARRNDMNTO` — Canon de arrendamiento
- `SES_CTA_ADMNSTRCION` — Cuota de administración
- `SES_VLR_ESTDIO` — Valor acumulado de estudio anterior
- `TMP_TPO_SLCTUD` — Tipo de novedad
- `SES_TPO_SLCTUD` — Tipo de solicitud actual
- `TIPO` — Concepto de liquidación (VPM, MPV, DES)
- `TMP_VLOR_DESCTO` — Valor del descuento
- Parámetro `liquida` — 'S' para recalcular, 'N' para solo si cambió

**Lógica de cálculo:**

| Paso | Regla | Detalle |
|------|-------|---------|
| 1 | Exclusión | No calcula si tipo solicitud es IN, IP, PR, AJ o novedad es GP, IC, MV, GL |
| 2 | Base de cálculo (RN-038) | Si `Cuota / Canon >= 50%` → Base = Cuota + Canon. Si no → Base = Canon |
| 3 | Consulta tarifa | `SELECT VEI_INDCDOR_VLOR_PRCNTJE, VEI_VLOR_PRCNTJE_ESTDIO FROM VLRES_ESTDIO_INVSA WHERE Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA` |
| 4 | Cálculo (RN-039) | Si indicador = 'S': `Estudio = ROUND(Base * Valor/100) + ROUND(Base * Valor/100 * IVA)`. Si no: `Estudio = Valor` (fijo) |
| 5 | Diferencia (RN-040) | Si diferencia entre 1 y 10 → se ignora (TMP_VLR_ESTDIOS := 0) |
| 6 | Asignación | `TMP_VLR_ESTDIOS = Estudio - EstudioAnterior` (ajustado por tipo concepto) |

**Salidas:**
- `TMP_VLR_ESTDIOS` — Valor del estudio de la novedad actual

### Paquete IMPUESTOS — Detalle

#### GenControl(Concepto, Cia)
Carga la estructura de impuestos en la cadena `P_IMPUESTOS`.

**Tablas consultadas:** IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS

**Formato de la cadena P_IMPUESTOS:**
```
#IMPUCIA CNPSC         BASE_IMPN         COBR_MINM   TASA
#IVA 42  IVASS         0                 0       0.19
```
Cada registro: `#` + impuesto(4) + compañía(2) + concepto(4) + cal_cobro(1) + rpo_suma(1) + base_impn(18) + cobr_minm(18) + tasa(7)

#### CambAutom(Impuestos, Cia, SiNo)
Cambia el indicador S/N de un impuesto específico en la cadena P_IMPUESTOS.

**Regla especial para jurídicos (NT):** Si el tercero es jurídico (NT) y su nacionalidad (NAZ_CODIGO) no es 2 (extranjero), los impuestos RIVA e ICA no se activan.

#### CalcPgoSol(vValorBase, Sign)
Calcula los impuestos sobre el valor base y genera la cadena LISTINSR con el desglose.

**Lógica por tipo de impuesto:**

| Tipo | Cálculo |
|------|---------|
| IVA | `vValorImp = vValorBases / (Tasa + 1)` → separa base e IVA del valor total |
| Otros (RET, RIVA, ICA) | Si base > mínimo: `vValorImp = vValorBases * Tasa`. Si no: `vValorImp = cobro_mínimo` |

**Formato de LISTINSR:**
```
,TOT 12345,PSE 10000,IVAS2345,
```

### SUMATOTAL — Detalle

**Lógica (RN-041):**

| Tipo Concepto | Fórmula |
|--------------|---------|
| VPM (Menor valor pagado) | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS - TMP_VLOR_DESCTO` |
| MPV (Mayor valor pagado) | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS + TMP_VLOR_DESCTO` |
| DES (Descuento) | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS - TMP_VLOR_DESCTO` |
| Otro | `VALOR_LIQUIDACION = TMP_VLR_ESTDIOS` |

Después del cálculo, ejecuta `Impuestos.CalcPgoSol(VALOR_LIQUIDACION, 1)` y limpia `LISTINSR`.

---

## F15: Generación de Liquidaciones y Recibos

### Descripción
El procedimiento ABR_INSERTA_RCBO crea un recibo de caja completo con integración al sistema de tesorería (Tronador). Inserta en 4 tablas de recibos y llama a 3 procedimientos del paquete PK_INTER_TESO_SAI_INT.

### Diagrama de Flujo

```mermaid
flowchart TD
    A["ABR_INSERTA_RCBO(Ciudad, Oficina, Mensaje)"] --> B["Obtener IVA: PKG_OPERACION.FUN_VALOR_IVA"]
    B --> C{Tipo novedad?}
    C -->|MV| D1["vTexto='Pagos estudio por garantia' vCobro='73'"]
    C -->|IC| D2["vTexto='Pagos por visita inspección' vCobro='74'"]
    C -->|GP| D3["vTexto='Pagos estudio asignacion cupo' vCobro='72'"]
    C -->|Otros| D4["vTexto='Pago estudio solicitud No.X' vCobro='70'"]
    D1 --> E["Valor := VALOR_LIQUIDACION"]
    D2 --> E
    D3 --> E
    D4 --> E
    E --> F{Valor menor a 1?}
    F -->|Sí| G[RETURN sin crear recibo]
    F -->|No| H["1. INSERT RCBOS_CJA (estado 'T')"]
    H --> I["2. pk_inter_teso_sai_int.nuevo_docu"]
    I --> J["3. INSERT DTLLES_RCBOS_CJA"]
    J --> K["Calcular v_valor_e = VALOR / (1 + IVA/100)"]
    K --> L["4. INSERT CNCPTOS_DTLLE_RCBOS (concepto PSE, valor base)"]
    L --> M["5. pk_inter_teso_sai_int.total_concepto"]
    M --> N["6. INSERT CNCPTOS_DTLLE_RCBOS (concepto IVAS, valor IVA)"]
    N --> O["7. pk_inter_teso_sai_int.det_concepto"]
    O --> P["8. INSERT RLCION_RCBOS_CJA"]
    P --> Q["9. pk_inter_teso_sai_int.cerrar_liquidacion"]
    Q --> R{Tipo MPV y descuento >= parámetro?}
    R -->|Sí| S["INSERT NOTAS_CREDITO_CREAR"]
    R -->|No| T{Póliza mensual = S?}
    S --> T
    T -->|Sí| U["INSERT FCTRCION_SLCTDES + RELACION_FACTURAS_RCBOS"]
    T -->|No| V[Fin - Mensaje con número de liquidación]
    U --> V
```

### Tablas Insertadas

| Orden | Tabla | Campos Clave | Valores |
|-------|-------|-------------|---------|
| 1 | RCBOS_CJA | RCC_NMRO_RCBO, RCC_CIA_CDGO, RCC_ESTDO_RCBO | Numero_recibo, '42', 'T' (Tramitado) |
| 2 | DTLLES_RCBOS_CJA | DRC_NMRO_RCBO, DRC_CDGO_RCDO | Numero_recibo, vCobro (70/72/73/74) |
| 3 | CNCPTOS_DTLLE_RCBOS (base) | CDR_CDGO_CNCPTO, CDR_VLOR | ConceptoETS (PSE), v_valor_e |
| 4 | CNCPTOS_DTLLE_RCBOS (IVA) | CDR_CDGO_CNCPTO, CDR_VLOR | 'IVAS', VALOR_LIQUIDACION - v_valor_e |
| 5 | RLCION_RCBOS_CJA | Compañía, Número, Valor | '40', Numero, VALOR_LIQUIDACION |
| 6* | NOTAS_CREDITO_CREAR | SOLICITUD, LIQUIDACION, MAYOR_VALOR_PAGADO | SES_NMRO, Numero, TMP_VLOR_DESCTO |
| 7* | FCTRCION_SLCTDES | FCS_SLCTUD, FCS_LQDCION | SES_NMRO, Numero |
| 8* | RELACION_FACTURAS_RCBOS | RFR_NRO_RECIBO, RFR_NRO_POLIZA | Numero, SES_NMRO_PLZA |

> *Condicionales: 6 solo si tipo MPV y descuento >= parámetro. 7-8 solo si póliza mensual.

### Integraciones con Tesorería (PK_INTER_TESO_SAI_INT)

| Procedimiento | Parámetros | Propósito |
|--------------|-----------|-----------|
| `nuevo_docu` | Numero, P_CIA_TRO42, 'E', NMR_IDENTIFICACION, TPO_IDENTIFICACION, ACTIVIDAD, VALOR_LIQUIDACION, P_CON_TESO, P_AGCIA_TRON42, Descripcion, Texto, SES_NMRO_PLZA, user | Crear documento de liquidación en Tronador |
| `total_concepto` | Numero, ConceptoETS, DescConce, v_valor_e | Registrar total del concepto base (estudio) |
| `det_concepto` | Numero, ConceptoETS, Concepto, DescConce, v_valor_iva | Registrar detalle del concepto IVA |
| `cerrar_liquidacion` | Numero, P_CIA_TRO42, 'E', Fecha | Cerrar/finalizar la liquidación en Tronador |

### Otras Integraciones Externas

| Paquete | Procedimiento | Contexto | Datos Enviados | Datos Recibidos |
|---------|--------------|----------|----------------|-----------------|
| PKG_WRAPPER_TERCEROS_BASICO | PRC_CONSULTA_NATURAL | POST-QUERY ARR | tipo_doc, numero_doc, sistema_origen, pais, IP | primer_nombre, segundo_nombre, apellidos, sexo, email, dirección, ciudad, teléfono |
| PKG_WRAPPER_TERCEROS_BASICO | PRC_CONSULTA_JURIDICO | POST-QUERY ARR | tipo_doc, numero_doc, sistema_origen, pais, IP | razon_social, email, dirección oficina, ciudad, teléfono |
| PKG_WRAPPER_TERCEROS_BASICO | PRC_ACTUALIZA_NATURAL | POST-INSERT ARR | tipo_doc, numero_doc, fecha, email | codigo_error, mensaje_error |
| PKG_WRAPPER_TERCEROS_BASICO | PRC_ACTUALIZA_JURIDICO | POST-INSERT ARR | tipo_doc, numero_doc, fecha, email | codigo_error, mensaje_error |
| pkg_terceros_wrapper | CREA_TERCERO_NATURAL | INSERTAR_TERCERO | tipo_doc, numero_doc, nombres, apellidos, sexo, dirección, ciudad, teléfono, email | codigo_error, mensaje_error |
| pkg_terceros_wrapper | CREA_TERCERO_JURIDICO | INSERTAR_TERCERO | tipo_doc, numero_doc, razon_social, email, dirección, ciudad, teléfono | codigo_error, mensaje_error |
| PKG_API1 | PRC_MODIFICA_MEDIO | POST-UPDATE ARR | numero_doc, tipo_doc, descripcion_medio, tipo_medio=6, usuario | — |
| PKG_API1 | PRC_CREA_MEDIOS | POST-UPDATE ARR | secuencia_tercero, numero_doc, tipo_doc, tipo_medio=6, descripcion=email | p_sqlerr, p_sqlerrm |
| PKG_API1 | PRC_MODIFICA_JURIDICO | WVI PRS_NOMB_R | numero_doc, tipo_doc, secuencia, representante_legal, doc_representante | p_sqlerr, p_sqlerrm |
| PKG_OPERACION | FUN_VALOR_IVA | ABR_INSERTA_RCBO | — | Tasa de IVA vigente |
| PK_TERCEROS | F_NOMBRES | POST-QUERY SES/ARR | numero_doc, tipo_doc | Nombre completo |
| PK_TERCEROS | CLIENTE_RESTRINGIDO | WVI ARR_NMRO_IDNTFCCION | tipo_doc, numero_doc, modulo, operación | esta, tipo_res, mensaje |
| PK_TERCEROS | PRC_VALIDAR_DIRECCION | WVI DI_DIRECCION | dirección | dirección_estandar, mensaje, código |
| NUMERACIONR | TRAE_SECUENCIA | POST-QUERY SES | compañía, sucursal, 'Recibo Caja', secuencia | número |

### Diagrama de Integraciones Externas

```mermaid
flowchart LR
    FORMA[ARGSTROADCNAL_M] --> TESO["PK_INTER_TESO_SAI_INT<br/>(Tesorería/Tronador)"]
    FORMA --> TERC_W["PKG_WRAPPER_TERCEROS_BASICO<br/>(Consulta/Actualiza Terceros)"]
    FORMA --> TERC_C["pkg_terceros_wrapper<br/>(Crea Terceros)"]
    FORMA --> API1["PKG_API1<br/>(Medios comunicación/Jurídicos)"]
    FORMA --> PK_T["PK_TERCEROS<br/>(Nombres/Restricciones/Direcciones)"]
    FORMA --> PKG_OP["PKG_OPERACION<br/>(IVA)"]
    FORMA --> NUM["NUMERACIONR<br/>(Secuencias)"]
    FORMA --> AUD["AUDITORIA_SOL"]
    FORMA --> EST["CESTDOCNCTA"]
    FORMA --> CUM["ACMLOS.FMX"]
    FORMA --> NOV["NVDDES_ESTUDIOS"]
    TESO --> BD_TESO[("Tronador")]
    TERC_W --> BD_TERC[("Terceros")]
    TERC_C --> BD_TERC
    API1 --> BD_TERC
```

---

*Fin de Tarea 7 — Cálculos, Procesamiento e Integraciones (F14, F15)*

*Se documentaron: cadena de cálculo completa (CALCULAR_ESTUDIOS → SUMATOTAL → CalcPgoSol), paquete IMPUESTOS con 3 procedimientos, ABR_INSERTA_RCBO con 9 pasos y 8 tablas, 4 integraciones con tesorería, 14 integraciones externas totales, y diagrama de arquitectura de integraciones.*


---

# PARTE 4: DIAGRAMAS DE ARQUITECTURA

## 4.1 Diagrama de Flujo Principal de la Forma

```mermaid
flowchart TD
    A[Apertura de Forma] --> B[PRE99FORM: Inicializar GLOBALS]
    B --> C[PRE-FORM: Cargar impuestos y parámetros]
    C --> D[WHEN-NEW-FORM-INSTANCE: Configurar ventanas]
    D --> E[PRESENTACION: Encabezado y menú]
    E --> F[ENTER_QUERY: Modo consulta]
    F --> G[Usuario ingresa SES_NMRO y TMP_TPO_SLCTUD]
    G --> H[PRE-QUERY: Validar campos]
    H --> I[Oracle Forms: SELECT SLCTDES_ESTDIOS]
    I --> J[POST-QUERY: Cargar póliza, analista, numeración]
    J --> K[ON-POPULATE-DETAILS: Cargar ARR, DIR, HIST]
    K --> L[ACTIVAR_CONTROLES: Habilitar campos según tipo]
    L --> M{Usuario opera}
    M -->|Modifica datos| N[WHEN-VALIDATE-ITEM: Validar campos]
    M -->|Guarda| O[KEY-COMMIT]
    M -->|Navega| P[OPCION1-4 / DIR_ESTUDIO]
    M -->|Sale| Q[KEY-EXIT: EXIT_FORM]
    N --> M
    O --> R{TMP_TPO_SLCTUD?}
    R -->|CTI/CDT| S[INSERT AUDTRIAS_SLCTDES + COMMIT]
    R -->|RI| T[CAMBIO_INQUILINO]
    R -->|AV| U[CAMBIO_ESTADO]
    R -->|Otros| V[PRE-UPDATE + Liquidación]
    S --> W[PRC_EXISTE_DRCCION + Verificar recibo]
    T --> W
    U --> W
    V --> W
    W --> F
    P --> M
```

## 4.2 Diagrama de Integraciones Externas

```mermaid
flowchart LR
    FORMA["ARGSTROADCNAL_M<br/>Gestión Adicional<br/>de Arrendamientos"]
    
    FORMA -->|"nuevo_docu<br/>total_concepto<br/>det_concepto<br/>cerrar_liquidacion"| TESO["PK_INTER_TESO_SAI_INT<br/>Tesorería / Tronador"]
    
    FORMA -->|"Consulta/Actualiza<br/>Natural y Jurídico"| TERC_W["PKG_WRAPPER_TERCEROS_BASICO<br/>Terceros v2"]
    
    FORMA -->|"Crea Natural<br/>Crea Jurídico"| TERC_C["pkg_terceros_wrapper<br/>Terceros Creación"]
    
    FORMA -->|"Modifica Medio<br/>Crea Medios<br/>Modifica Jurídico"| API1["PKG_API1<br/>Terceros API"]
    
    FORMA -->|"F_NOMBRES<br/>CLIENTE_RESTRINGIDO<br/>PRC_VALIDAR_DIRECCION"| PK_T["PK_TERCEROS<br/>Utilidades Terceros"]
    
    FORMA -->|"FUN_VALOR_IVA"| PKG_OP["PKG_OPERACION"]
    
    FORMA -->|"TRAE_SECUENCIA"| NUM["NUMERACIONR"]
    
    FORMA -->|"CALL_FORM<br/>QUERY_ONLY"| AUD["AUDITORIA_SOL"]
    FORMA -->|"CALL_FORM<br/>QUERY_ONLY"| NOV["NVDDES_ESTUDIOS"]
    FORMA -->|"CALL_FORM<br/>DO_REPLACE"| EST["CESTDOCNCTA"]
    FORMA -->|"CALL_FORM<br/>DO_REPLACE"| CUM["ACMLOS.FMX"]
    
    TESO --> BD_T[("Tronador DB")]
    TERC_W --> BD_3[("Terceros DB")]
    TERC_C --> BD_3
    API1 --> BD_3
```

## 4.3 Diagrama de Bloques y Relaciones Maestro-Detalle

```mermaid
graph TD
    CTRL["CG$CTRL<br/>(Control — sin tabla)"]
    PRES["B_PRESENTACION<br/>(Encabezado — sin tabla)"]
    DATOS["DATOS<br/>(Punto atención — sin tabla)"]
    
    SES["SES<br/>SLCTDES_ESTDIOS<br/>QRY, UPD"]
    
    SES -->|"arr_ses_nmro = ses_nmro<br/>Cascading, Deferred, Auto-Query"| ARR["ARR<br/>ARRNDTRIOS<br/>QRY, INS, UPD"]
    
    SES -->|"DI_SOLICITUD = SES_NMRO<br/>Non Isolated, Auto-Query"| DIR["DIR<br/>DIRECCIONES (tipo E)<br/>QRY, INS, UPD, DEL"]
    
    SES -->|"HST_SOLICITUD = SES_NMRO<br/>Non Isolated, No Auto-Query"| HIST["HIST_LIM_COB_INDEM<br/>HIST_LIMITES_COB_INDEM<br/>QRY (solo lectura)"]
    
    DRCCNES["DRCCNES<br/>DIRECCIONES (tipo E)<br/>Popup PAGE_3<br/>QRY, UPD"]
```

## 4.4 Diagrama de Estados del Arrendatario

```mermaid
stateDiagram-v2
    [*] --> Vigente: PRE-INSERT ARR_ESTDO := V
    Vigente --> Anulado: RC/RI — ARR_ESTDO_CMBIO := A
    Anulado --> Vigente: AV — CAMBIO_ESTADO
    
    note right of Vigente
        Estado normal del arrendatario.
        Puede operar en la solicitud.
    end note
    
    note right of Anulado
        Arrendatario desactivado.
        Solo puede reactivarse con novedad AV.
    end note
```

---

# PARTE 5: REFERENCIA TÉCNICA

## 5.1 Catálogo de Triggers

| Nivel | Bloque | Item | Trigger | Funcionalidad |
|-------|--------|------|---------|---------------|
| Forma | — | — | BARRA | F1 |
| Forma | — | — | PRE99FORM | F1 |
| Forma | — | — | PRE-FORM | F1 |
| Forma | — | — | KEY-CLRBLK | Framework |
| Forma | — | — | KEY-CLRFRM | Framework |
| Forma | — | — | KEY-COMMIT | F3-F12, F15, F20 |
| Forma | — | — | KEY-CQUERY | F2 |
| Forma | — | — | KEY-ENTQRY | F2 |
| Forma | — | — | KEY-EXEQRY | F2 |
| Forma | — | — | KEY-EXIT | F2 |
| Forma | — | — | KEY-HELP | Framework |
| Forma | — | — | KEY-MENU | Framework |
| Forma | — | — | KEY-NXTKEY | Framework |
| Forma | — | — | ON-CLEAR-DETAILS | Framework |
| Forma | — | — | ON-ERROR | Framework |
| Forma | — | — | ON-MESSAGE | Framework |
| Forma | — | — | ON-POPULATE-DETAILS | F2 |
| Forma | — | — | POST-FORM | Framework |
| Forma | — | — | WHEN-NEW-BLOCK-INSTANCE | F1, Framework |
| Forma | — | — | WHEN-WINDOW-ACTIVATED | F1 |
| Forma | — | — | WHEN-NEW-FORM-INSTANCE | F1 |
| Forma | — | — | OPCION1 | F17 |
| Forma | — | — | OPCION2 | F17 |
| Forma | — | — | OPCION3 | F17 |
| Forma | — | — | OPCION4 | F17 |
| Bloque | DATOS | REA_PUNTO_ATENCION | WHEN-VALIDATE-ITEM | F2 (RN-002) |
| Bloque | SES | — | ON-POPULATE-DETAILS | F2 |
| Bloque | SES | — | PRE-DELETE | F13 |
| Bloque | SES | — | PRE-UPDATE | F3-F12 |
| Bloque | SES | — | WHEN9NEW9BLOCK9INSTANCE | F3-F12 |
| Bloque | SES | — | PRE-QUERY | F2 (RN-004) |
| Bloque | SES | — | ON-ERROR | Framework |
| Bloque | SES | — | POST-UPDATE | F3-F12 |
| Bloque | SES | — | POST-QUERY | F2 |
| Bloque | SES | — | ON-CHECK-DELETE-MASTER | F13 |
| Bloque | SES | — | PRE-BLOCK | F18 (RN-036) |
| Bloque | SES | — | PRE-INSERT | F13 |
| Item | SES | TMP_TPO_SLCTUD | WHEN-LIST-CHANGED | F3-F12 |
| Item | SES | SES_NMRO_PLZA | KEY-NEXT-ITEM | F2 |
| Item | SES | SES_NMRO_PLZA | WHEN-VALIDATE-ITEM | F8 (RN-016, RN-017) |
| Item | SES | L_POLIZA | WHEN-BUTTON-PRESSED | F8 |
| Item | SES | SES_ESTRATEGIA | KEY-NEXT-ITEM | F2 |
| Item | SES | SES_CNON_ARRNDMNTO | WHEN-VALIDATE-ITEM | F3, F14 (RN-006, RN-007) |
| Item | SES | SES_CTA_ADMNSTRCION | WHEN-VALIDATE-ITEM | F3, F14 (RN-008, RN-009) |
| Item | SES | TMP_VLR_ESTDIOS | WHEN-VALIDATE-ITEM | F11 (RN-010) |
| Item | SES | TIPO | WHEN-VALIDATE-ITEM | F14 |
| Item | SES | TMP_VLOR_DESCTO | WHEN-VALIDATE-ITEM | F3, F10 (RN-011 a RN-013) |
| Item | SES | LIQ_NO | KEY-NEXT-ITEM | F16 |
| Item | SES | LIQ_NO | WHEN-VALIDATE-ITEM | F10 (RN-014) |
| Item | SES | DIR_ESTUDIO | WHEN-BUTTON-PRESSED | F17 |
| Item | SES | HIST_LIM | WHEN-BUTTON-PRESSED | F16 |
| Item | SES | REGRESAR | WHEN-BUTTON-PRESSED | F16 |
| Bloque | DIR | — | ON-ERROR | Framework |
| Bloque | DIR | — | POST-UPDATE | F16 |
| Bloque | DIR | — | PRE-INSERT | F16 |
| Bloque | DIR | — | WHEN-NEW-BLOCK-INSTANCE | F16 |
| Bloque | DIR | — | POST-QUERY | F16 |
| Item | DIR | DIR_CDGO_DPTO | WHEN-VALIDATE-ITEM | F16 |
| Item | DIR | DI_DIVPOL_CODIGO | POST-CHANGE | F16 |
| Item | DIR | DI_DIRECCION | WHEN-VALIDATE-ITEM | F16 (RN-035) |
| Bloque | DRCCNES | — | PRE-INSERT | F16 |
| Item | DRCCNES | DI_DIRECCION | WHEN-VALIDATE-ITEM | F16 (RN-035) |
| Item | DRCCNES | GRABAR | WHEN-BUTTON-PRESSED | F16 |
| Bloque | ARR | — | POST-INSERT | F13 |
| Bloque | ARR | — | WHEN-NEW-RECORD-INSTANCE | F13 |
| Bloque | ARR | — | KEY-DELREC | F13 |
| Bloque | ARR | — | ON-ERROR | Framework |
| Bloque | ARR | — | KEY-DUPREC | Framework |
| Bloque | ARR | — | PRE-INSERT | F13 |
| Bloque | ARR | — | PRE-UPDATE | F13 |
| Bloque | ARR | — | POST-QUERY | F2, F13 |
| Bloque | ARR | — | POST-UPDATE | F13 |
| Item | ARR | ARR_TPO_ARRNDTRIO | WHEN-VALIDATE-ITEM | F13 (RN-026) |
| Item | ARR | ARR_NMRO_SLCTUD | WHEN-VALIDATE-ITEM | F13 |
| Item | ARR | ARR_TPO_IDNTFCCION | WHEN-VALIDATE-ITEM | F13 (RN-027) |
| Item | ARR | ARR_NMRO_IDNTFCCION | KEY-NEXT-ITEM | F13, F19 (RN-028) |
| Item | ARR | ARR_NMRO_IDNTFCCION | POST-TEXT-ITEM | F19 (RN-030) |
| Item | ARR | ARR_NMRO_IDNTFCCION | WHEN-VALIDATE-ITEM | F13 (RN-025) |
| Item | ARR | APE_ASEG | WHEN-VALIDATE-ITEM | F13 (RN-032, RN-034) |
| Item | ARR | APE_ASEG1 | WHEN-VALIDATE-ITEM | F13 (RN-034) |
| Item | ARR | NOMBRE_ARR | WHEN-VALIDATE-ITEM | F13 (RN-034) |
| Item | ARR | NOMBRE_ARR1 | WHEN-VALIDATE-ITEM | F13 (RN-034) |
| Item | ARR | SEXO | WHEN-VALIDATE-ITEM | F13 (RN-033) |
| Item | ARR | RETEN | WHEN-VALIDATE-ITEM | F14 |
| Item | ARR | GRAN | WHEN-VALIDATE-ITEM | F14 |
| Item | ARR | DIRECCION_ARR | WHEN-VALIDATE-ITEM | F13 (RN-034, RN-035) |
| Item | ARR | EMAIL | WHEN-VALIDATE-ITEM | F13 (RN-031) |
| Item | ARR | EMAIL | KEY-NEXT-ITEM | F13 |
| Item | ARR | TELEFONO_ARR | WHEN-VALIDATE-ITEM | F13 (RN-034) |
| Item | ARR | EXT_ARR | WHEN-VALIDATE-ITEM | F13 (RN-034) |
| Item | ARR | CIUDAD_ARR | WHEN-VALIDATE-ITEM | F13 (RN-034) |
| Item | ARR | LOCALIDAD | KEY-NEXT-ITEM | F13 |
| Item | ARR | L_IDENTIFICA | WHEN-BUTTON-PRESSED | F13 |
| Item | ARR | PRS_NMRO_IDNTFCCION | KEY-NEXT-ITEM | F13 |
| Item | ARR | PRS_NMRO_IDNTFCCION | WHEN-VALIDATE-ITEM | F13 |
| Item | ARR | PRS_NMRO_IDNTFCCION | PRE-TEXT-ITEM | F13 |
| Item | ARR | PRS_NOMB_R | PRE-TEXT-ITEM | F13 |
| Item | ARR | PRS_NOMB_R | WHEN-VALIDATE-ITEM | F13 |
| Item | ARR | PRS_NOMB_R | KEY-NEXT-ITEM | F13 |
| Item | ARR | PRS_NMBRE | KEY-NEXT-ITEM | F13 |
| Item | ARR | ARR_ESTDO_CMBIO | WHEN-VALIDATE-ITEM | F5, F6 (RN-019, RN-020) |
| Item | ARR | ARR_ESTDO_CMBIO | WHEN-CHECKBOX-CHANGED | F18 (RN-037) |
| Item | ARR | ARR_ESTDO | WHEN-VALIDATE-ITEM | F13 |
| Item | ARR | ARR_SOLICITUD | WHEN-VALIDATE-ITEM | F13 |
| Bloque | HIST_LIM_COB_INDEM | — | POST-QUERY | F16 |

---

## 5.2 Catálogo de LOVs y Record Groups

| LOV | Record Group | Consulta SQL | Item Destino |
|-----|-------------|-------------|--------------|
| LOV_CIUDAD | LOV_CIUDAD | `SELECT CODAZZI_CIU, NOM_CIU FROM V_DIVISION_POLITICAS WHERE NIV_CIU = 'MUN' ORDER BY 2` | DRCCNES.DI_DIVPOL_CODIGO, DRCCNES.DSP_CIU_CDGO |
| LOV_PUNTOS_ATENCION | LOV_PUNTOS_ATENCION | `SELECT codigo, descripcion FROM PUNTOS_ATENCION_RADICACION WHERE codigo_sucursal = :P_CODIGO_SUCURSAL AND ESTADO = 'A'` | DATOS.REA_PUNTO_ATENCION, DATOS.DESC_PUNTO_ATENCION |
| LOV_LOCALIDAD | R_LOCALIDAD | `SELECT nomb_prov, cod_prov, cod_postal FROM a1000100 ORDER BY 1` | LOCALIDAD, COD_PROV, CPOS |
| LOV_LOCALIDAD1 | R_LOCALIDAD | (misma consulta) | LOCALIDAD, CIUDAD_ARR, CPOS |
| TIPO_IDENTIFICACION | CGDV$TIPO_IDENTIFICACION | `SELECT codigo, descripcion FROM v_tipos_documento ORDER BY 1` | ARR_TPO_IDNTFCCION |
| TIPO_IDENTIFICACION1 | CGDV$TIPO_IDENTIFICACION | (misma consulta) | ARR.PRS_TPO_IDNTFCCION |
| LOV_CIUD_DIR | CGFK$CIU_CDGO | `SELECT CODAZZI_CIU, SUBSTR(NOM_CIU,1,30) FROM v_division_politicas ORDER BY NOM_CIU` | DIR.DI_DIVPOL_CODIGO, DIR.DSP_CIU_CDGO |
| CGFK$SES_SES_NMRO_PLZA | CGFK$SES_SES_NMRO_PLZA | `SELECT pol_nmro_plza, pol_cdgo_clse, pol_ram_cdgo, ..., pk_terceros.f_nombres(...) FROM plzas WHERE pol_suc_cdgo = :P_CODIGO_SUCURSAL` | SES.SES_NMRO_PLZA, SES.SES_CLSE_PLZA, SES.SES_RAM_CDGO, DSP_PLZA |
| CGDV$ARR_ARR_TPO_ARRNDTRIO | CGDV$TIPO_ARRENDATARIO | `SELECT RV_LOW_VALUE, RV_MEANING FROM CG_REF_CODES WHERE RV_DOMAIN = 'TIPO_ARRENDATARIO'` | ARR.ARR_TPO_ARRNDTRIO, ARR.MEAN_ARR_TPO_ARRNDTRIO |
| CGDV$SES_SES_TPO_INMBLE | CGDV$TIPO_INMUEBLE | `SELECT CODIGO, DESCRIPCION FROM V_TIPO_INMUEBLE WHERE VALOR = :SES_DSTNO_INMBLE` | SES.SES_TPO_INMBLE, SES.MEAN_SES_TPO_INMBLE |
| CGDV$SES_SES_DSTNO_INMBLE | CGDV$DESTINO_INMUEBLE | `SELECT RV_LOW_VALUE, RV_MEANING FROM CG_REF_CODES WHERE RV_DOMAIN = 'DESTINO_INMUEBLE'` | SES.SES_DSTNO_INMBLE, SES.MEAN_SES_DSTNO_INMBLE |
| ESTRATEGIAS | ESTRATEGIAS | `SELECT rv_low_value, rv_meaning FROM CG_REF_CODES WHERE rv_domain = 'ESTRATEGIA'` | SES.SES_ESTRATEGIA, SES.DESTRATEGIA |

---

## 5.3 Alertas y Mensajes

| Alerta | Tipo | Título | Mensaje | Botones | Uso |
|--------|------|--------|---------|---------|-----|
| CG$ASK_COMMIT | Caution | — | "Do you wish to commit the changes you have made?" | Yes / No / Cancel | Framework: confirmación de commit |
| MSG_CONTINUAR | Stop | CONTINUAR | (dinámico) | SI / NO | Confirmaciones de negocio |
| MSG_PRECAUCION | Caution | PRECAUCION | (dinámico) | SALIR | Mensajes de advertencia (MENSAJE_ERRORES) |
| MSG_INFORMATIVO | Note | INFORMACION | (dinámico) | SALIR | Mensajes informativos (MENSAJE_INFORMATIVOS) |
| MSG_ERROR | Caution | ERROR | (dinámico) | OK | Mensajes de error |

### Procedimientos de Mensajería

**MENSAJE_INFORMATIVOS:** Intercepta mensajes del sistema Oracle Forms y los muestra en la alerta MSG_INFORMATIVO con texto personalizado:
- 40100 → "Se encuentra en el primer registro"
- 40301/40350 → "No se obtuvieron registros en la consulta, Reintente"
- 40352 → "Se encuentra en el ultimo registro"
- 40353 → "Consulta cancelada"
- 40400 → "Informacion Actualizada"
- 41800 → "Campo no contiene lista de valores"
- 42100 → "No hay errores encontrados recientemente"

**MENSAJE_ERRORES:** Intercepta errores del sistema y los muestra en MSG_PRECAUCION:
- 40100 → "Se encuentra en el primer registro"
- 40102 → "El registro debe ser entrado o eliminado primero"
- 40200 → "El campo no se puede actualizar"
- 40202 → "El campo debe ser digitado"
- 40209 → "El campo ha sido digitado en un formato no valido"
- 41000 → "Esta funcion no esta actualmente disponible"
- 41830 → "La lista de valores no obtuvo datos"

---

## 5.4 Ventanas y Canvas

| Ventana | Tipo | Título | Tamaño | Canvas Asociados |
|---------|------|--------|--------|-----------------|
| ROOT_WINDOW | Document | SOLICITUD ARRENDAMIENTOS | 8.5 × 6.5 | CG$PAGE_1, CG$PAGE_2, CG$SPREAD_TABLE_1, C_ENCABEZADO_NEGOCIO |
| PAGE_3 | Dialog | Dirección de Estudio | 7 × 2 | CG$PAGE_3 |
| LIMITES | Document | — | 7.052 × 4.25 | HIST_LIMIT |

| Canvas | Tipo | Ventana | Propósito |
|--------|------|---------|-----------|
| C_ENCABEZADO_NEGOCIO | Horizontal Toolbar | ROOT_WINDOW | Encabezado con datos de compañía, sucursal, usuario, fecha |
| CG$PAGE_1 | Content | ROOT_WINDOW | Canvas principal: solicitud, dirección, arrendatarios |
| CG$PAGE_2 | Stacked | ROOT_WINDOW | Representante legal (visible solo para tipo NT) |
| CG$SPREAD_TABLE_1 | Stacked | ROOT_WINDOW | Grilla de arrendatarios con scroll horizontal |
| CG$PAGE_3 | Stacked | PAGE_3 | Edición de dirección de estudio (popup) |
| HIST_LIMIT | Content | LIMITES | Histórico de límites de cobertura/indemnización |

---

*Fin de Tarea 8 — Diagramas de Arquitectura y Referencia Técnica (Partes 4 y 5)*

*Se generaron: 4 diagramas Mermaid (flujo principal, integraciones, bloques, estados), catálogo de 96 triggers, 12 LOVs con consultas SQL, 5 alertas con mensajería personalizada, y 6 canvas en 3 ventanas.*


---

# RESUMEN DE DOCUMENTACIÓN

| Métrica | Valor |
|---------|-------|
| **Forma documentada** | ARGSTROADCNAL_M (Gestión Adicional de Arrendamientos) |
| **Archivo fuente** | Formas/Limpias/ARGSTROADCNAL_M_CLEAN.fmt (11,076 líneas) |
| **Archivo original** | Formas/Originales/ARGSTROADCNAL_M.fmt (30,189 líneas) |
| **Total líneas documentación** | ~2,100 |
| **Partes del documento** | 5 |
| **Funcionalidades documentadas** | 20 (F1-F20) |
| **Tipos de novedad** | 13 (AC, AD, RC, RI, RE, TS, AV, GL, MV, IC, GP, CTI, CDT) |
| **Reglas de negocio** | 45 (RN-001 a RN-045) |
| **Tablas base de bloques** | 5 (SLCTDES_ESTDIOS, ARRNDTRIOS, DIRECCIONES ×2, HIST_LIMITES_COB_INDEM) |
| **Tablas adicionales en código** | 39 |
| **Relaciones maestro-detalle** | 3 |
| **Parámetros de entrada** | 25 |
| **Unidades de programa** | 59 (17 framework, 42 negocio) |
| **Triggers documentados** | 96 |
| **LOVs** | 12 |
| **Alertas** | 5 |
| **Integraciones externas** | 14 paquetes + 4 formas destino |
| **Diagramas Mermaid** | 12 (erDiagram, flowcharts, stateDiagram, graph) |
| **Ventanas** | 3 |
| **Canvas** | 6 |

*Documento generado siguiendo la spec `documentar-forma-fmt` y los steering docs del proyecto.*
*Fecha de generación: Abril 2026*


---

## APÉNDICE: DETALLE DE CÓDIGO PL/SQL Y OBSERVACIONES TÉCNICAS

### A.1 Código PL/SQL de Triggers Principales

#### A.1.1 KEY-COMMIT — Trigger Principal de Guardado (13 ramas por TMP_TPO_SLCTUD)

Este es el trigger más complejo de la forma. Contiene la lógica principal de guardado ramificada por el tipo de novedad seleccionado. Se ejecuta a nivel de forma.

**Estructura general:**

```plsql
DECLARE
  Mensaje   VARCHAR2(450);
  Descuento NUMBER;
  Estudio   NUMBER;
  Numero    NUMBER;
  POL_M     VARCHAR2(1);
  RESUL     BOOLEAN;
  DEF_WHERE VARCHAR2(50);
  FECHA     DATE;
  EXISTE    NUMBER;
  NO_CONEXION Exception;
  PRAGMA Exception_init(NO_CONEXION, -3114);
  RECIBO      NUMBER(15);
  RECIBO_DET  NUMBER(15);
  RECIBO_CONC NUMBER(15);
  V_SOLICITUD NUMBER;
  EXISTE_FCTRA NUMBER;
  existe_recibo NUMBER;
  V_MENSUAL VARCHAR2(1);
BEGIN
  BREAK;  -- Instrucción de depuración (ver Gotchas A.5.7)

  -- ═══════════════════════════════════════════════════════════
  -- RAMA 1: CTI / CDT (Cambio Tipo Inmueble / Cambio Teléfono)
  -- Solo auditoría, NO requiere conexión con Tronador
  -- ═══════════════════════════════════════════════════════════
  IF :TMP_TPO_SLCTUD NOT IN ('CTI', 'CDT') THEN
    -- ... (ramas principales, ver abajo)
  ELSE
    INSERT INTO AUDTRIAS_SLCTDES
     (SLC_NMRO_SLCTUD, SLC_NMRO_PLZA, SLC_NVDAD, SLC_VLOR_CNON,
      SLC_VLOR_ESTDIO, SLC_VLOR_DESCTO, SLC_USER, SLC_FECHA,
      SLC_USER_DESC, SLC_MOTIVO, SLC_SOLICITUD_P, SLC_CTA_ADMNSTRCION)
    VALUES
      (:ses_nmro, :ses_nmro_plza, :tmp_tpo_slctud, :ses_cnon_arrndmnto,
       0, 0, user, sysdate, null, null, :arr_ses_nmro, :ses_cta_admnstrcion);
    COMMIT;
  END IF;
```

**Rama principal (todos los tipos excepto CTI/CDT):**

```plsql
  -- Validación de conexión con Tronador (obligatoria)
  SALIDA;
  VERRECBAN;  -- Validar recibo/liquidación para GL

  -- Cálculo de descuento y estudio
  SELECT NVL(DECODE(:TIPO, 'DES', :SES.TMP_VLOR_DESCTO, 0), 0)
    INTO Descuento FROM DUAL;
  Estudio := NVL(:TMP_VLR_ESTDIOS, 0);

  -- Validación de punto de atención (obligatorio)
  IF :REA_PUNTO_ATENCION IS NULL THEN
    MOSTRAR_MENSAJE('debe digitar el punto de atención.','E',TRUE);
  END IF;

  -- Validación de estado de póliza
  IF :ESTADO IN ('V', 'R', 'T') THEN
    -- Procesamiento por tipo...
  ELSE
    MOSTRAR_MENSAJE('No puede efectuar ninguna modificación a la solicitud.
      La póliza no se encuentra vigente','E',TRUE);
  END IF;
```

**Rama RI (Cambio de Inquilino Principal) — la más compleja:**

```plsql
  IF :TMP_TPO_SLCTUD = 'RI' THEN
    COMMIT;  -- Se cambia POST por COMMIT por bloqueos. SPPC. 09/02/2021
    CAMBIO_INQUILINO;
    PRC_EXISTE_DRCCION;

    IF :GLOBAL.TERMINA_BIEN = 'N' OR :GLOBAL.NO_HACER_COMMIT = 'N' THEN
      DO_KEY('EXIT');
    END IF;

    COMMIT;
    GO_BLOCK('SES');
    DEF_WHERE := 'SES_NMRO= ' || :GLOBAL.ARRENDATARIO;
    SET_BLOCK_PROPERTY('SES', DEFAULT_WHERE, DEF_WHERE);
  END IF;
```

**Rama AC/TS — Actualización de SES_TPO_SLCTUD con protección de tipos:**

```plsql
  IF :TMP_TPO_SLCTUD = 'AD' OR :TMP_TPO_SLCTUD = 'RC' THEN
    :SYSTEM.MESSAGE_LEVEL := '25';
    -- Protección de tipos: PR, IN, IP, AJ NO se sobreescriben
    IF :SES.SES_TPO_SLCTUD != 'PR' THEN
      IF :SES.SES_TPO_SLCTUD != 'IN' THEN
        IF :SES.SES_TPO_SLCTUD != 'IP' THEN
          IF :SES.SES_TPO_SLCTUD != 'AJ' THEN
            :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
          END IF;
        END IF;
      END IF;
    END IF;
  END IF;

  -- Misma lógica para RE
  IF :TMP_TPO_SLCTUD = 'RE' THEN
    IF :SES.SES_TPO_SLCTUD != 'PR' THEN
      IF :SES.SES_TPO_SLCTUD != 'IN' THEN
        IF :SES.SES_TPO_SLCTUD != 'IP' THEN
          IF :SES.SES_TPO_SLCTUD != 'AJ' THEN
            :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
          END IF;
        END IF;
      END IF;
    END IF;
  END IF;
```

**Rama TS (Traslado) — Lógica de facturación mensual:**

```plsql
  -- Generación de liquidación cuando VALOR_LIQUIDACION > 0
  IF :VALOR_LIQUIDACION > 0 THEN
    Impuestos.CalcPgoSol((Estudio - Descuento), 1);
    IF :SES.SES_TPO_SLCTUD != 'IN' THEN
      ABR_INSERTA_RCBO(:PARAMETER.P_Ciudad, :PARAMETER.P_Oficina, Mensaje);
    END IF;

    -- Verificación de facturación mensual post-liquidación
    IF :POLIZA_MENSUAL = 'S' AND :POLIZA_MENSUAL_TS = 'S' THEN
      IF :Numero_recibo IS NOT NULL THEN
        SELECT COUNT(8) INTO EXISTE_FCTRA
          FROM FCTRCION_SLCTDES WHERE FCS_LQDCION = :Numero_recibo;
        SELECT COUNT(8) INTO existe_recibo
          FROM RELACION_FACTURAS_RCBOS WHERE RFR_NRO_RECIBO = :Numero_recibo;
        IF NVL(existe_recibo,0) > 0 AND NVL(EXISTE_FCTRA,0) > 0 THEN
          COMMIT_FORM;
        ELSE
          MOSTRAR_MENSAJE('Error en la Radiciación. No insertó la solicitud
            en Factura mensual','e',true);
        END IF;
      END IF;
    END IF;
  ELSE
    -- Valor a liquidar = 0, pero si es factura mensual insertar en tablas
    IF :POLIZA_MENSUAL = 'S' THEN
      INSERT INTO FCTRCION_SLCTDES
        VALUES(:SES_NMRO,:SES_NMRO_PLZA,0,0,NULL,0,null,'S',0,null,0,
               0,0,:PARAMETER.P_CODIGO_USUARIO,sysdate);
      INSERT INTO RELACION_FACTURAS_RCBOS
        (RFR_SECUENCIA, RFR_NRO_FACTURA, RFR_CODIGO_CIA, RFR_SUCURSAL,
         RFR_NRO_RECIBO, RFR_NRO_POLIZA, RFR_FECHA_COBRO,
         RFR_VALOR_FACTURA, RFR_USUARIO, RFR_FCHA_MODIFICACION)
      VALUES(SEQ_REL_FCTRAS_RCBOS.NEXTVAL, 0, '42',
             :PARAMETER.P_CODIGO_SUCURSAL, 0, :SES_NMRO_PLZA,
             SYSDATE, 0, :PARAMETER.P_CODIGO_USUARIO, SYSDATE);
      COMMIT_FORM;
    END IF;
  END IF;
```

**Verificación de integridad post-commit (DAP. 10/09/2013. MANTIS 18025):**

```plsql
  -- Verifica que el recibo quedó correctamente grabado
  IF :global.recibo <> '0' THEN
    BEGIN
      SELECT RCC_NMRO_RCBO INTO RECIBO
        FROM RCBOS_CJA WHERE RCC_NMRO_RCBO = TO_NUMBER(:global.recibo);
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('Error: no quedo grabada la liquidación.','E',TRUE);
        EXIT_FORM(NO_COMMIT, FULL_ROLLBACK);
    END;
    -- Verifica detalle y conceptos
    BEGIN
      SELECT MAX(DRC_NMRO_RCBO) INTO RECIBO_DET
        FROM DTLLES_RCBOS_CJA WHERE DRC_NMRO_RCBO = RECIBO;
    EXCEPTION
      WHEN OTHERS THEN
        UPDATE RCBOS_CJA SET RCC_ESTDO_RCBO = 'V'
         WHERE RCC_NMRO_RCBO = RECIBO;
        COMMIT;
    END;
    :global.recibo := '0';
  END IF;
  -- Siempre ejecutar PRC_EXISTE_DRCCION al final
  PRC_EXISTE_DRCCION;
END;
```

---

#### A.1.2 ACTIVAR_CONTROLES — Habilitación/Deshabilitación de Campos por Tipo de Novedad

Procedimiento que implementa el patrón de campos dinámicos. Recibe un parámetro `TIPO` (`'S'` = activar según novedad, `'N'` = desactivar todo).

```plsql
PROCEDURE ACTIVAR_CONTROLES(TIPO VARCHAR2) IS
  block_id Block := find_block('ARR');
  def_where VARCHAR2(512);
BEGIN
  -- AV: Habilita cambio de estado en bloque ARR
  IF :TMP_tpo_slctud = 'AV' THEN
    set_block_property('arr', update_allowed, property_true);
    set_item_property('ARR_ESTDO_CMBIO', updateable, property_true);
  END IF;

  IF TIPO = 'S' THEN
    -- Habilitar TMP_VLR_ESTDIOS para todos excepto MV/IC/GP
    IF :TMP_tpo_slctud NOT IN ('MV','IC','GP') THEN
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_true);
      set_item_property('TMP_VLR_ESTDIOS', updateable, property_true);
      set_item_property('TMP_VLR_ESTDIOS', NAVIGABLE, property_true);
    END IF;

    -- Limpiar número de liquidación si no es GL
    IF :TMP_tpo_slctud <> 'GL' THEN
      :LIQ_NO := 0;
      set_item_property('LIQ_NO', updateable, property_false);
    END IF;

    -- ══════════════ MATRIZ POR TIPO ══════════════
    IF :TMP_tpo_slctud = 'AC' THEN
      -- Canon editable, póliza no editable, estudio deshabilitado
      set_item_property('ses_cnon_arrndmnto', updateable, property_true);
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_false);
      set_item_property('tmp_vlor_descto', updateable, property_true);
      set_item_property('ses_cta_admnstrcion', updateable, property_true);
      :GLOBAL.TERMINA_BIEN := 'S';

    ELSIF :TMP_tpo_slctud = 'TS' THEN
      -- Póliza editable (para traslado), canon editable
      set_item_property('ses_nmro_plza', updateable, property_true);
      set_item_property('ses_cnon_arrndmnto', updateable, property_true);
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_false);
      :GLOBAL.TERMINA_BIEN := 'S';

    ELSIF :TMP_tpo_slctud = 'RE' THEN
      -- Todo solo lectura (reestudio solo da resultado provisional)
      set_item_property('ses_cnon_arrndmnto', updateable, property_false);
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_false);
      :GLOBAL.TERMINA_BIEN := 'S';

    ELSIF :TMP_tpo_slctud = 'GL' THEN
      -- Solo descuento y número de liquidación editables
      set_item_property('tmp_vlor_descto', updateable, property_true);
      set_item_property('LIQ_NO', updateable, property_true);

    ELSIF :TMP_tpo_slctud IN ('MV','IC','GP') THEN
      -- Solo valor de estudio editable (cobro directo)
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_true);
      set_item_property('TMP_VLR_ESTDIOS', updateable, property_true);

    ELSIF :TMP_tpo_slctud IN ('CTI') THEN
      -- Solo tipo inmueble editable, dirección deshabilitada
      set_item_property('ses_tpo_inmble', updateable, property_true);
      set_item_property('dir.di_direccion', enabled, property_false);
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_false);

    ELSIF :TMP_tpo_slctud IN ('CDT') THEN
      -- Solo teléfono editable
      set_item_property('dir.di_tlfno', navigable, property_true);
      set_item_property('dir.di_tlfno', updateable, property_true);
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_false);

    ELSE -- AD, RC, RI, AV (default)
      -- Todo solo lectura en SES
      set_item_property('ses_cnon_arrndmnto', updateable, property_false);
      set_item_property('TMP_VLR_ESTDIOS', ENABLED, property_false);
    END IF;

    -- Deshabilitar selector después de elegir
    set_item_property('TMP_TPO_SLCTUD', ENABLED, property_false);

  ELSE -- TIPO = 'N' (desactivar todo)
    set_item_property('ses_cnon_arrndmnto', updateable, property_false);
    set_item_property('tmp_vlr_estdios', enabled, property_false);
    set_item_property('tmp_vlor_descto', updateable, property_false);
  END IF;

  -- ══════════════ BLOQUE ARR: Inserción según tipo ══════════════
  IF :TMP_tpo_slctud NOT IN ('AD','RC','RI') THEN
    set_block_property('arr', insert_allowed, property_false);
    set_item_property('ARR_TPO_IDNTFCCION', updateable, property_false);
    set_item_property('ARR_NMRO_IDNTFCCION', updateable, property_false);
  ELSE
    IF :TMP_tpo_slctud = 'RC' THEN
      set_block_property('arr', insert_allowed, property_true);
      set_item_property('ARR_ESTDO_CMBIO', updateable, property_true);
      set_item_property('ARR_TPO_ARRNDTRIO', updateable, property_true);
    ELSIF :TMP_tpo_slctud = 'RI' THEN
      set_block_property('arr', update_allowed, property_true);
      set_item_property('ARR_ESTDO_CMBIO', updateable, property_true);
    ELSIF :TMP_tpo_slctud = 'AV' THEN
      set_item_property('ARR_ESTDO_CMBIO', updateable, property_true);
    ELSE -- AD
      set_block_property('arr', insert_allowed, property_true);
    END IF;
  END IF;

  -- Filtro WHERE para RI (solo inquilinos y codeudores)
  IF :TMP_tpo_slctud = 'RI' THEN
    def_where := '((ARR_TPO_ARRNDTRIO) IN ' || '(''I'',''P'',''C''))';
    set_block_property(block_id, DEFAULT_WHERE, def_where);
    set_block_property(block_id, query_allowed, property_true);
  END IF;
END;
```


---

#### A.1.3 POST-QUERY del Bloque SES — Carga de Datos Relacionados

Trigger que se ejecuta después de cada consulta exitosa. Realiza múltiples lookups para llenar campos de presentación.

```plsql
-- POST-QUERY (SES)
DECLARE
  Numero NUMBER;
BEGIN
  -- 1. Obtener numeración de recibo
  IF NVL(:Numero_recibo, 0) <= 0 THEN
    DELETE FROM rcbos_cja_nrcion
     WHERE RCN_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
       AND RCN_USRIO = user;
    NUMERACIONR.TRAE_SECUENCIA(:PARAMETER.P_CODIGO_COMPAÑIA,
      :PARAMETER.P_CODIGO_SUCURSAL, 'Recibo Caja',
      :GLOBAL.SEQ_INVESA, Numero);
    :Numero_recibo := numero;
  END IF;

  -- 2. Descripción de destino inmueble (dominio CG_REF_CODES)
  CGDV$CHK_CHAR_REF_CODES(:SES.SES_DSTNO_INMBLE,
    :SES.MEAN_SES_DSTNO_INMBLE, 'DESTINO_INMUEBLE');

  -- 3. Tipo de inmueble (vista V_TIPO_INMUEBLE)
  SELECT DESCRIPCION INTO :MEAN_SES_TPO_INMBLE
    FROM V_TIPO_INMUEBLE
   WHERE VALOR = :SES_DSTNO_INMBLE AND CODIGO = :SES_TPO_INMBLE;

  -- 4. Nombre de póliza, estado y facturación mensual
  SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION, POL_PRS_TPO_IDNTFCCION),
         POL_ESTADO_PLZA, NVL(POL_FCTRA_MNSUAL,'N')
    INTO :DSP_PLZA, :ESTADO, :POLIZA_MENSUAL
    FROM PLZAS
   WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA
     AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE
     AND POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;

  -- 5. Verificar asegurabilidad (RSGOS_VGNTES)
  SELECT COUNT(8) INTO C FROM RSGOS_VGNTES
   WHERE RVI_NMRO_ITEM = :SES_NMRO
     AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
     AND RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
  IF C > 0 THEN
    MOSTRAR_MENSAJE('La solicitud ya se encuentra asegurada...','I',FALSE);
  END IF;

  -- 6. Nombre del analista (PK_TERCEROS.F_NOMBRES)
  SELECT SUBSTR(PK_TERCEROS.F_NOMBRES(PRS_NMRO_IDNTFCCION, PRS_TPO_IDNTFCCION), 1, 100)
    INTO :DSP_ANALISTA
    FROM ANLSTAS, PRSNAS
   WHERE ana_cdgo = :ses_cdgo_anlsta
     AND ANA_NMRO_IDNTFCCION = PRS_NMRO_IDNTFCCION
     AND ANA_TPO_IDNTFCCION = PRS_TPO_IDNTFCCION;

  -- 7. Asignar valores temporales
  :TIPO := 'DES';
  :TMP_VLR_ESTDIOS := 0;
  :TMP_VLOR_DESCTO := 0;
  :TMP_VLR_CNON := ROUND(NVL(:SES_CNON_ARRNDMNTO, 0), 0);
  :TMP_VLR_CUOTA := ROUND(NVL(:SES_CTA_ADMNSTRCION, 0), 0);
  :AUTORIZADO := 'FALSE';
  :GLOBAL.SES_NMRO_PLZA := :SES_NMRO_PLZA;
  :DESCRIPCION := 'Solicitud : ' || TO_CHAR(:SES.SES_NMRO);
  :TMP_TPO_SLCTUD := :GLOBAL.TIPO_SOLICITUD;

  -- 8. Activar controles según tipo de novedad
  ACTIVAR_CONTROLES('S');

  -- 9. Estrategia (Req. 17094)
  SELECT SUBSTR(rv_meaning, 1, 30) INTO :ses.destrategia
    FROM CG_REF_CODES
   WHERE rv_domain = 'ESTRATEGIA' AND rv_low_value = :ses.ses_estrategia;
END;
```

---

#### A.1.4 WHEN-LIST-CHANGED de TMP_TPO_SLCTUD — Selector de Tipo de Novedad

Este trigger se ejecuta cuando el usuario cambia el tipo de novedad en el List Item. Inicializa la variable TERMINA_BIEN y desactiva controles para que el POST-QUERY los reactive correctamente.

```plsql
-- WHEN-LIST-CHANGED (TMP_TPO_SLCTUD)
IF :TMP_tpo_slctud = 'RE' THEN
  :GLOBAL.TERMINA_BIEN := 'S';
ELSIF :TMP_tpo_slctud = 'TS' THEN
  :GLOBAL.TERMINA_BIEN := 'S';
ELSIF :TMP_tpo_slctud = 'AC' THEN
  :GLOBAL.TERMINA_BIEN := 'S';
END IF;

ACTIVAR_CONTROLES('N');
```

> **Nota:** El selector no tiene un WHEN-VALIDATE-ITEM independiente. La validación ocurre al momento de ejecutar KEY-COMMIT, no al seleccionar el tipo.


---

#### A.1.5 PRE-INSERT y POST-INSERT del Bloque ARR — Gestión de Arrendatarios

**PRE-INSERT (ARR) — Creación de persona, validaciones de seguridad, asignación de estado:**

```plsql
-- PRE-INSERT (ARR)
DECLARE
  TIPO VARCHAR2(1); NATURALEZA VARCHAR2(2); TIPO2 VARCHAR2(2);
  NUMERO NUMBER; ESTA VARCHAR2(1); SOLICITUD NUMBER;
  DGTO_CHQUEO NUMBER; P_NOMBRE VARCHAR(100);
BEGIN
  -- 1. Asignar nombre concatenado
  :ARR.ARR_NMBRE := :APE_ASEG || ' ' || :NOMBRE_ARR;

  -- 2. Crear persona en tabla PRSNAS (legacy)
  CREAR_PERSONA;

  -- 3. Verificar archivo especial
  ESTA := '0';
  VERIFICAR_ESPECIAL(:ARR.ARR_TPO_IDNTFCCION, :ARR.ARR_NMRO_IDNTFCCION, ESTA);
  IF ESTA = '1' THEN
    MOSTRAR_MENSAJE('El Arrendatario se encuentra en Archivo Especial.','E',FALSE);
    :ARR.ARR_OBSRVCNES := 'E';
  END IF;

  -- 4. Verificar jurídico / cobranza
  JURIDICO_ANALISIS(:ARR.ARR_NMRO_IDNTFCCION, :ARR.ARR_TPO_IDNTFCCION, ESTA, SOLICITUD);
  IF ESTA = '1' THEN
    MOSTRAR_MENSAJE('El Arrendatario se encuentra en Cobranza o Proceso Jurídico','E',FALSE);
    :ARR.ARR_OBSRVCNES := 'J';
  END IF;

  -- 5. Asignar solicitud (lógica de principal/codeudor)
  SELECT COUNT(9) INTO EXISTE FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = :SES_NMRO;
  IF EXISTE = 0 AND :ARR.ARR_TPO_ARRNDTRIO = 'P' THEN
    :ARR_NMRO_SLCTUD := :SES.SES_NMRO;
    :GLOBAL.PRINCIPAL := 'S';
  ELSIF EXISTE = 0 AND :ARR.ARR_TPO_ARRNDTRIO = 'I' AND :GLOBAL.PRINCIPAL = 'N' THEN
    :ARR_NMRO_SLCTUD := :SES.SES_NMRO;
  END IF;

  -- 6. Asignar usuario, fecha, estado
  :ARR_USRIO := :PARAMETER.P_CODIGO_USUARIO;
  :ARR_FCHA_ACTLZCION := SYSDATE;
  :ARR_ESTDO := 'V';

  -- 7. Validaciones por tipo de novedad
  IF :TMP_TPO_SLCTUD = 'RI' THEN
    :ARR_ESTDO_CMBIO := 'A';
  END IF;
  IF :TMP_TPO_SLCTUD = 'RC' THEN
    IF :ARR_TPO_ARRNDTRIO <> 'C' THEN
      :GLOBAL.TERMINA_BIEN := 'N';
      MOSTRAR_MENSAJE('El cambio de Coarrendatario no puede ser por un inquilino.','E',FALSE);
    END IF;
  END IF;
  IF :TMP_TPO_SLCTUD = 'AD' THEN
    IF :ARR_TPO_ARRNDTRIO = 'I' THEN
      :ARR_TPO_ARRNDTRIO := 'P';  -- Nuevo inquilino se vuelve principal
      :GLOBAL.TERMINA_BIEN := 'S';
    END IF;
  END IF;
END;
```

**POST-INSERT (ARR) — Creación en sistema de Terceros + actualización de correo:**

```plsql
-- POST-INSERT (ARR)
DECLARE
  t_parametros      PKG_WRAPPER_TERCEROS_BASICO.t_parametros;
  t_datos_naturales PKG_WRAPPER_TERCEROS_BASICO.t_datos_naturales;
  t_datos_juridicos PKG_WRAPPER_TERCEROS_BASICO.t_datos_juridicos;
  codigo_error      NUMBER(10);
  mensaje_error     VARCHAR2(2000);
BEGIN
  -- 1. Crear tercero en sistema externo si no existe
  INSERTAR_TERCERO;

  -- 2. Actualizar correo electrónico si cambió
  IF :EXISTE_TERCERO = 'S' THEN
    IF :ARR.EMAIL_ARRA IS NOT NULL AND :ARR.EMAIL <> NVL(:ARR.EMAIL_ARRA,'0') THEN
      -- Configurar parámetros
      t_parametros.p_tipo_documento   := :ARR.ARR_TPO_IDNTFCCION;
      t_parametros.p_numero_documento := :ARR.ARR_NMRO_IDNTFCCION;
      t_parametros.p_cod_usr          := USER;
      t_parametros.p_agencia_usr      := 4000;
      IF :arr_nmro_slctud = :ses_nmro THEN
        t_parametros.p_sistema_origen := 9563;  -- Rol Inquilino
      ELSE
        t_parametros.p_sistema_origen := 9564;  -- Rol deudor solidario
      END IF;
      t_parametros.p_pais           := 1;
      t_parametros.p_direccionIp    := '10.1.5.113';

      -- Actualizar según tipo de tercero (Natural o Jurídico)
      SELECT TIPO_TERCERO INTO TIPO_TER
        FROM V_TIPOS_DOCUMENTO WHERE CODIGO = :ARR_TPO_IDNTFCCION;

      IF TIPO_TER = 'J' THEN
        t_datos_juridicos.p_fcha_diligencia := SYSDATE;
        t_datos_juridicos.p_email := :ARR.EMAIL;
        PKG_WRAPPER_TERCEROS_BASICO.PRC_ACTUALIZA_JURIDICO(
          t_parametros, t_datos_juridicos, codigo_error, mensaje_error);
      ELSE
        t_datos_naturales.p_fecha_diligenciamiento := SYSDATE;
        t_datos_naturales.p_correo_electornico := :ARR.EMAIL;
        PKG_WRAPPER_TERCEROS_BASICO.PRC_ACTUALIZA_NATURAL(
          t_parametros, t_datos_naturales, codigo_error, mensaje_error);
      END IF;
    END IF;
  END IF;
END;
```


---

#### A.1.6 WHEN-VALIDATE-ITEM de SES_CNON_ARRNDMNTO — Validación de Canon con Auto-Corrección

```plsql
-- WHEN-VALIDATE-ITEM (SES_CNON_ARRNDMNTO)
DECLARE
  codigo_analista VARCHAR2(3);
BEGIN
  -- Auto-corrección: si el usuario digitó un valor entre 1-20000, multiplicar por 1000
  -- (interpreta que el usuario omitió los miles)
  IF :SES.SES_CNON_ARRNDMNTO BETWEEN 1 AND 20000 THEN
    :SES_CNON_ARRNDMNTO := NVL(:SES_CNON_ARRNDMNTO, 0) * 1000;
  ELSIF :SES.SES_CNON_ARRNDMNTO < 1 THEN
    -- Valor inválido: restaurar el canon anterior
    :SES.SES_CNON_ARRNDMNTO := NVL(:TMP_VLR_CNON, 0);
  END IF;

  -- Re-asignar analista según nuevo canon y unidad
  CODIGO_ANALISTA := ASIGNAR_ANALISTA_UNIDAD(
    :SES.SES_NMRO, :global.codigo_unidad, :ses_cnon_arrndmnto,
    :PARAMETER.P_CODIGO_SUCURSAL, :PARAMETER.P_CODIGO_COMPAÑIA);
  IF :ses.ses_cdgo_anlsta <> codigo_analista THEN
    :ses.ses_cdgo_anlsta := codigo_analista;
  END IF;

  -- Recalcular estudio e impuestos
  CALCULAR_ESTUDIOS('S');
  SUMATOTAL;
END;
```

> **Misma lógica para SES_CTA_ADMNSTRCION** (cuota de administración):
> - Auto-corrección: 1-5000 → multiplicar por 1000
> - Valor < 0 → restaurar anterior
> - Recalcular: `CALCULAR_ESTUDIOS('S'); SUMATOTAL;`

---

### A.2 Detalle de Procedimientos Principales

#### A.2.1 CAMBIO_INQUILINO (RI — Cambio de Inquilino Principal)

El procedimiento más complejo de la forma. Realiza un "swap" del inquilino principal: la solicitud que era cabeza se borra, se crea una nueva solicitud copia para el nuevo inquilino, y se actualizan todas las tablas dependientes.

**Variables locales:**

| Variable | Tipo | Propósito |
|----------|------|-----------|
| MARCADOS | NUMBER | Contador de arrendatarios marcados para cambio |
| TIPO | VARCHAR2(2) | Tipo de arrendatario actual |
| DIR_R | DIRECCIONES.DI_SOLICITUD%TYPE | Dirección asociada |
| NMRO_INQ | SLCTDES_ESTDIOS.SES_NMRO%TYPE | Número de solicitud del nuevo inquilino |
| CEDULA_INQ | PRSNAS.PRS_NMRO_IDNTFCCION%TYPE | Cédula del nuevo inquilino |
| v_liquidacion | AEW_ESTUDIOS.NMRO_LIQUIDACION%TYPE | Liquidación para AEW |
| v_filas_insertadas | NUMBER | Contador de filas insertadas en AEW |

**Flujo:**

```plsql
PROCEDURE CAMBIO_INQUILINO IS
BEGIN
  GO_BLOCK('ARR'); GO_RECORD('1');
  :GLOBAL.TERMINA_BIEN := 'S';

  LOOP
    IF :ARR.ARR_ESTDO_CMBIO = 'A' THEN
      -- Validar que no sea la misma solicitud
      IF :ARR_NMRO_SLCTUD = :SES_NMRO THEN
        MOSTRAR_MENSAJE('Error: Esta realizando el cambio por el mismo.','E',TRUE);
      END IF;

      MARCADOS := MARCADOS + 1;
      IF MARCADOS >= 2 THEN
        MOSTRAR_MENSAJE('Sólo puede marcar un arrendatario','E',FALSE);
        EXIT_FORM(NO_COMMIT, FULL_ROLLBACK);
      ELSE
        -- 1. CREAR nueva solicitud copiando de la actual
        INSERT INTO SLCTDES_ESTDIOS (...todos los campos...)
          SELECT :ARR_NMRO_SLCTUD, SES_NMRO_PLZA, SES_CLSE_PLZA, ...
                 DECODE(ses_tpo_slctud,'IN','IN','PR','PR','AJ','AJ',:TMP_TPO_SLCTUD),
                 ... FROM SLCTDES_ESTDIOS WHERE SES_NMRO = :SES_NMRO;

        -- 2. ACTUALIZAR tablas dependientes
        UPDATE SLCTDES_PRMTOR SET SLP_SES_NMRO = :ARR_NMRO_SLCTUD
         WHERE SLP_SES_NMRO = :SES_NMRO;
        UPDATE LQD_HNRRIOS SET LQD_NMRO_SLCTUD = :ARR_NMRO_SLCTUD
         WHERE LQD_NMRO_SLCTUD = :SES_NMRO;

        -- 3. MOVER dirección al nuevo inquilino
        UPDATE DIRECCIONES SET DI_SOLICITUD = :ARR_NMRO_SLCTUD
         WHERE DI_SOLICITUD = :SES_NMRO AND DI_TPO_DRCCION = 'E';

        -- 4. ACTUALIZAR facturación mensual
        UPDATE FCTRCION_SLCTDES SET FCS_SLCTUD = :ARR.ARR_NMRO_SLCTUD
         WHERE FCS_SLCTUD = :SES_NMRO;

        -- 5. MOVER arrendatarios a nueva solicitud
        UPDATE ARRNDTRIOS SET ARR_SES_NMRO = :ARR.ARR_NMRO_SLCTUD
         WHERE ARR_SES_NMRO = :SES_NMRO;

        -- 6. CAMBIAR tipo del anterior principal a codeudor
        UPDATE ARRNDTRIOS SET ARR_TPO_ARRNDTRIO = 'C'
         WHERE ARR_NMRO_SLCTUD = :SES_NMRO;
        :ARR_TPO_ARRNDTRIO := 'I';

        -- 7. ACTUALIZAR notas crédito (SPPC. 03/05/2024)
        UPDATE NOTAS_CREDITO_CREAR SET SOLICITUD = :ARR.ARR_NMRO_SLCTUD
         WHERE SOLICITUD = :SES_NMRO;

        -- 8. MIGRAR AEW_ESTUDIOS y AEW_DEUDORES
        INSERT INTO AEW_ESTUDIOS (...) SELECT :ARR_NMRO_SLCTUD, ...
          FROM AEW_ESTUDIOS WHERE SOLICITUD = :SES_NMRO;
        UPDATE AEW_DEUDORES SET SOLICITUD = :ARR_NMRO_SLCTUD
         WHERE SOLICITUD = :SES_NMRO;
        DELETE FROM AEW_ESTUDIOS WHERE SOLICITUD = :SES_NMRO;
        UPDATE AEW_ESTUDIOS SET NMRO_LIQUIDACION = v_liquidacion
         WHERE SOLICITUD = :ARR_NMRO_SLCTUD;
      END IF;
    END IF;
    IF :SYSTEM.LAST_RECORD = 'TRUE' THEN EXIT; ELSE NEXT_RECORD; END IF;
  END LOOP;

  -- 9. BORRAR solicitud anterior
  DELETE SLCTDES_ESTDIOS WHERE SES_NMRO = :SES_NMRO;
  :GLOBAL.CG$SES_SES_NMRO := :ARR_NMRO_SLCTUD;
END;
```


---

#### A.2.2 AMPLIACION_CANON (AC) — Cálculo de Diferencia de Estudio

La lógica de ampliación de canon no tiene un procedimiento dedicado — se implementa a través de la secuencia:
1. WHEN-VALIDATE-ITEM de `SES_CNON_ARRNDMNTO` llama a `CALCULAR_ESTUDIOS('S')`
2. `CALCULAR_ESTUDIOS` calcula la diferencia nuevo - anterior
3. `SUMATOTAL` calcula el valor de liquidación según TIPO (DES/VPM/MPV)

#### A.2.3 CALCULAR_ESTUDIOS — Motor de Cálculo de Valor de Estudio

```plsql
PROCEDURE CALCULAR_ESTUDIOS(liquida VARCHAR2) IS
  INDICADOR VARCHAR2(1); VALOR NUMBER; IVA NUMBER(5,2);
  Posc NUMBER := 1; EstudioOld NUMBER; Base NUMBER; Estudio NUMBER;
BEGIN
  -- Solo aplica para tipos que generan estudio (no IN/IP/PR/AJ, no GP/IC/MV/GL)
  IF :SES.SES_TPO_SLCTUD NOT IN ('IN','IP','PR','AJ') AND
     :TMP_TPO_SLCTUD NOT IN ('GP','IC','MV','GL') THEN

    -- REGLA: si cuota/canon >= 50%, base = cuota + canon
    IF NVL(:SES.SES_CTA_ADMNSTRCION,0) / NVL(:SES.SES_CNON_ARRNDMNTO,0) >= (50/100) THEN
      Base := NVL(:SES.SES_CTA_ADMNSTRCION,0) + NVL(:SES.SES_CNON_ARRNDMNTO,0);
    ELSE
      Base := :SES.SES_CNON_ARRNDMNTO;
    END IF;

    -- Consultar tabla de rangos VLRES_ESTDIO_INVSA
    SELECT VEI_INDCDOR_VLOR_PRCNTJE, VEI_VLOR_PRCNTJE_ESTDIO
      INTO INDICADOR, VALOR
      FROM VLRES_ESTDIO_INVSA
     WHERE VEI_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
       AND VEI_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA
       AND Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA;

    -- Obtener IVA de la cadena P_IMPUESTOS
    Posc := NVL(INSTR(:PARAMETER.P_IMPUESTOS, 'IVA', Posc), 0);
    IVA := TO_NUMBER(RTRIM(SUBSTR(:PARAMETER.P_IMPUESTOS, Posc + 48, 7)));

    -- Calcular estudio: porcentaje o valor fijo
    IF INDICADOR = 'S' THEN
      Estudio := ROUND((Base * (VALOR / 100)), 0) +
                 ROUND(((Base * (VALOR / 100)) * IVA), 0);
    ELSE
      Estudio := VALOR;
    END IF;

    -- EstudioOld = valor actual de estudio en la solicitud
    EstudioOld := :SES.SES_VLR_ESTDIO;

    -- Calcular diferencia (TMP_VLR_ESTDIOS = nuevo - anterior)
    IF (Estudio - EstudioOld) > (NVL(:SES.TMP_VLR_ESTDIOS, 0)) AND
       NVL(:SES.SES_VLR_ESTDIO, 0) < Estudio THEN
      IF (Estudio - EstudioOld) BETWEEN 1 AND 10 THEN
        :SES.TMP_VLR_ESTDIOS := 0;  -- Diferencia insignificante
      ELSE
        IF :TIPO = 'VPM' THEN
          :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO;
        ELSIF :TIPO = 'MVP' THEN
          :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld;
        ELSIF :TIPO = 'DES' THEN
          :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO;
        END IF;
      END IF;
    END IF;
  ELSIF :TMP_TPO_SLCTUD NOT IN ('GP','IC','MV','GL') THEN
    :SES.TMP_VLR_ESTDIOS := 0;
  END IF;
END;
```

#### A.2.4 SUMATOTAL — Cálculo de Valor de Liquidación

```plsql
PROCEDURE SUMATOTAL IS
BEGIN
  -- Fórmula según campo TIPO (discriminador secundario):
  IF :TIPO = 'VPM' THEN
    :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO, 0);
  ELSIF :TIPO = 'MPV' THEN
    :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS + NVL(:TMP_VLOR_DESCTO, 0);
  ELSIF :TIPO = 'DES' THEN
    :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO, 0);
  ELSE
    :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS;
  END IF;

  -- Ejecutar cálculo de impuestos sobre el valor de liquidación
  Impuestos.CalcPgoSol(NVL(:VALOR_LIQUIDACION, 0), 1);
  :LISTINSR := '';
END;
```


---

#### A.2.5 TRASLADO (TS) — Lógica en KEY-COMMIT

El traslado no tiene procedimiento propio — se ejecuta directamente en KEY-COMMIT. Permite cambiar la póliza (`SES_NMRO_PLZA`) y recalcular el canon. La lógica principal es:

1. `ACTIVAR_CONTROLES('S')` habilita el campo `ses_nmro_plza` como editable
2. El usuario modifica la póliza destino
3. En KEY-COMMIT se actualiza `SES_TPO_SLCTUD` (con protección de tipos)
4. Se ejecuta `DAR_RESULTADO_PROVISIONAL` si aplica
5. Se genera liquidación mediante `ABR_INSERTA_RCBO`
6. La variable `:POLIZA_MENSUAL_TS` controla si la póliza destino tiene facturación mensual

#### A.2.6 REESTUDIO (RE) — DAR_RESULTADO_PROVISIONAL

```plsql
PROCEDURE DAR_RESULTADO_PROVISIONAL(Fecha DATE) IS
BEGIN
  GO_BLOCK('ARR'); GO_RECORD('1');
  LOOP
    IF :ARR_TPO_ARRNDTRIO IS NULL THEN
      :GLOBAL.TERMINA_BIEN := 'N';
      EXIT;
    ELSE
      -- Inserta resultado provisional 'P' para CADA arrendatario vigente
      INSERT INTO Rsltdos_Arrndtrios
        (rea_nmro_slctud, rea_fcha_rsltdo, rea_tpo_estdio,
         rea_tpo_rsltdo, rea_fcha_entrga, rea_cdgo_anlsta,
         rea_usrio, rea_fcha_actlzcion, rea_punto_atencion)
      VALUES
        (:ARR_NMRO_SLCTUD, Fecha, :TMP_TPO_SLCTUD,
         'P', SYSDATE, :ses_cdgo_anlsta,
         :parameter.p_codigo_usuario, SYSDATE, :rea_punto_atencion);

      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE('La Solicitud no se Asigno para Reestudio','E',FALSE);
        EXIT_FORM(NO_COMMIT);
      END IF;

      IF :SYSTEM.LAST_RECORD = 'TRUE' THEN EXIT;
      ELSE NEXT_RECORD; END IF;
    END IF;
  END LOOP;

  IF :GLOBAL.TERMINA_BIEN = 'S' THEN
    MOSTRAR_MENSAJE('La Solicitud fue Enviada a Reestudio','I',FALSE);
  END IF;
END;
```

> **Nota:** Se inserta con `rea_tpo_rsltdo = 'P'` (Provisional). El resultado definitivo se asigna en la forma ARSLTDOS.

---

#### A.2.7 CONSULTAR_TERCERO — Consulta de Datos del Tercero

```plsql
PROCEDURE CONSULTAR_TERCERO(
  P_IDENTIFICACION PRSNAS.PRS_NMRO_IDNTFCCION%TYPE,
  P_TIPO PRSNAS.PRS_TPO_IDNTFCCION%TYPE) IS

  t_parametros        PKG_WRAPPER_TERCEROS_BASICO.t_parametros;
  t_datos_naturales   PKG_WRAPPER_TERCEROS_BASICO.t_datos_naturales;
  t_datos_juridicos   PKG_WRAPPER_TERCEROS_BASICO.t_datos_juridicos;
  codigo_error        NUMBER(10);
  mensaje_error       VARCHAR2(2000);
  TIPO_TER            VARCHAR2(1);
BEGIN
  -- Configurar parámetros de entrada
  t_parametros.p_tipo_documento   := P_TIPO;
  t_parametros.p_numero_documento := P_IDENTIFICACION;
  t_parametros.p_cod_usr          := USER;
  t_parametros.p_agencia_usr      := 4000;

  -- Rol según si es inquilino principal o codeudor
  IF :arr_nmro_slctud = :ses_nmro THEN
    t_parametros.p_sistema_origen := 9563;  -- Rol Inquilino
  ELSE
    t_parametros.p_sistema_origen := 9564;  -- Rol deudor solidario
  END IF;
  t_parametros.p_pais         := 1;
  t_parametros.p_direccionIp  := '10.1.5.113';  -- Servidor SAI producción

  -- Determinar tipo de tercero (Natural/Jurídico)
  SELECT TIPO_TERCERO INTO TIPO_TER
    FROM V_TIPOS_DOCUMENTO WHERE CODIGO = :ARR_TPO_IDNTFCCION;

  IF TIPO_TER = 'N' THEN
    PKG_WRAPPER_TERCEROS_BASICO.PRC_CONSULTA_NATURAL(
      t_parametros, t_datos_naturales, codigo_error, mensaje_error);
    -- Llenar campos de la forma
    :NOMBRE_ARR  := t_datos_naturales.p_primer_nombre;
    :NOMBRE_ARR1 := t_datos_naturales.p_segundo_nombre;
    :APE_ASEG    := t_datos_naturales.p_primer_apellido;
    :APE_ASEG1   := t_datos_naturales.p_segundo_apellido;
    :sexo        := t_datos_naturales.p_sexo_codigo;
    :ARR.EMAIL   := t_datos_naturales.p_correo_electornico;
    :DIRECCION_ARR := t_datos_naturales.p_direccionResidencia;
    :CIUDAD_ARR    := t_datos_naturales.p_ciudad_residencia;
    :TELEFONO_ARR  := t_datos_naturales.p_celular;
  ELSE -- Jurídico
    PKG_WRAPPER_TERCEROS_BASICO.PRC_CONSULTA_JURIDICO(
      t_parametros, t_datos_juridicos, codigo_error, mensaje_error);
    :APE_ASEG    := SUBSTR(t_datos_juridicos.p_rzon_social, 1, 30);
    :APE_ASEG1   := SUBSTR(t_datos_juridicos.p_rzon_social, 31, 60);
    :NOMBRE_ARR  := SUBSTR(t_datos_juridicos.p_rzon_social, 61, 90);
    :ARR.EMAIL   := t_datos_juridicos.p_email;
    :DIRECCION_ARR := t_datos_juridicos.p_drccion_oficina;
    :CIUDAD_ARR    := t_datos_juridicos.p_lcldad_oficina;
    :TELEFONO_ARR  := t_datos_juridicos.p_tlfno_oficina;
  END IF;

  -- Determinar si el tercero existe
  IF codigo_error != 0 THEN
    IF SUBSTR(mensaje_error, 1, 6) = '102001' THEN
      :EXISTE_TERCERO := 'N';  -- No existe, se creará al guardar
    ELSE
      :EXISTE_TERCERO := 'N';
    END IF;
  ELSE
    :EXISTE_TERCERO := 'S';
  END IF;
END;
```


---

#### A.2.8 CREAR_PERSONA — Inserción en Tabla Legacy PRSNAS

```plsql
PROCEDURE CREAR_PERSONA IS
  TIPO         PRSNAS.PRS_TPO_PRSNA%TYPE;
  NATURALEZA   PRSNAS.PRS_NTRLZA_JRDCA%TYPE;
  DGTO_CHQUEO  NUMBER;
  TIPO_TER     VARCHAR2(1);
BEGIN
  -- Determinar tipo de persona
  IF :ARR_TPO_IDNTFCCION = 'NT' THEN
    TIPO := 'I'; NATURALEZA := '00';   -- Persona jurídica (NIT)
  ELSE
    TIPO := 'N'; NATURALEZA := '11';   -- Persona natural
  END IF;

  :ARR_NMBRE := :APE_ASEG || ' ' || :NOMBRE_ARR;
  DGTO_CHQUEO := DIGITO_CHEQUEO(:ARR_NMRO_IDNTFCCION);

  -- Insertar en PRSNAS (tabla legacy, se ignora si ya existe)
  BEGIN
    INSERT INTO PRSNAS
      (PRS_NMRO_IDNTFCCION, PRS_TPO_IDNTFCCION, TPO_PRSNA, PRS_TPO_PRSNA,
       PRS_NMBRE_ANT, PRS_PAI_CDGO, PRS_ESTDO_PRSNA, PRS_NTRLZA_JRDCA,
       PRS_CLFCCION_INVSA, PRS_DGTO_CHQUEO, PRS_FCHA_CNSTTCION,
       PRS_PRPBDA, PRS_USRIO_PRPRBCION, PRS_USRIO, PRS_FCHA_ACTLZCION)
    VALUES
      (:ARR_NMRO_IDNTFCCION, :ARR_TPO_IDNTFCCION, TIPO, TIPO, NULL,
       :GLOBAL.PAIS, '01', NATURALEZA, NULL, DGTO_CHQUEO, NULL,
       NULL, NULL, :PARAMETER.P_CODIGO_USUARIO, SYSDATE);
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN NULL;  -- Ya existe, ignorar
  END;
END;
```

#### A.2.9 INSERTAR_TERCERO — Creación en Sistema de Terceros Externo

```plsql
PROCEDURE INSERTAR_TERCERO IS
  t_parametros        PKG_WRAPPER_TERCEROS_BASICO.t_parametros;
  t_datos_naturales   PKG_WRAPPER_TERCEROS_BASICO.t_datos_naturales;
  t_datos_juridicos   PKG_WRAPPER_TERCEROS_BASICO.t_datos_juridicos;
  codigo_error        NUMBER(10);
  mensaje_error       VARCHAR2(2000);
  TIPO_TER            VARCHAR2(1);
BEGIN
  IF :EXISTE_TERCERO = 'N' THEN
    SELECT TIPO_TERCERO INTO TIPO_TER
      FROM V_TIPOS_DOCUMENTO WHERE CODIGO = :ARR_TPO_IDNTFCCION;

    -- Configurar parámetros comunes
    t_parametros.p_tipo_documento   := :ARR_TPO_IDNTFCCION;
    t_parametros.p_numero_documento := :ARR_NMRO_IDNTFCCION;
    t_parametros.p_cod_usr          := USER;
    t_parametros.p_agencia_usr      := 4000;
    IF :arr_nmro_slctud = :ses_nmro THEN
      t_parametros.p_sistema_origen := 9563;  -- Inquilino
    ELSE
      t_parametros.p_sistema_origen := 9564;  -- Deudor solidario
    END IF;
    t_parametros.p_pais         := 1;
    t_parametros.p_direccionIp  := '10.1.5.113';

    IF TIPO_TER = 'N' THEN
      -- Persona Natural
      t_datos_naturales.p_fecha_diligenciamiento := SYSDATE;
      t_datos_naturales.p_primer_nombre     := :NOMBRE_ARR;
      t_datos_naturales.p_segundo_nombre    := :NOMBRE_ARR1;
      t_datos_naturales.p_primer_apellido   := :APE_ASEG;
      t_datos_naturales.p_segundo_apellido  := :APE_ASEG1;
      t_datos_naturales.p_sexo_codigo       := :SEXO;
      t_datos_naturales.p_direccionResidencia := :DIRECCION_ARR;
      t_datos_naturales.p_ciudad_residencia := :CIUDAD_ARR;
      t_datos_naturales.p_celular           := :TELEFONO_ARR;
      t_datos_naturales.p_correo_electornico := :EMAIL;

      pkg_terceros_wrapper.CREA_TERCERO_NATURAL(
        t_parametros, t_datos_naturales, codigo_error, mensaje_error);
    ELSE
      -- Persona Jurídica
      t_datos_juridicos.p_fcha_diligencia   := SYSDATE;
      t_datos_juridicos.p_rzon_social       := :APE_ASEG;
      t_datos_juridicos.p_email             := :EMAIL;
      t_datos_juridicos.p_drccion_oficina   := :DIRECCION_ARR;
      t_datos_juridicos.p_lcldad_oficina    := :CIUDAD_ARR;
      t_datos_juridicos.p_tlfno_oficina     := :TELEFONO_ARR;

      pkg_terceros_wrapper.CREA_TERCERO_JURIDICO(
        t_parametros, t_datos_juridicos, codigo_error, mensaje_error);
    END IF;

    -- Auditoría de la creación (SPPC. 23/11/2023)
    inserta_log_auditoria('CREACION TERCERO', TO_CHAR(CODIGO_ERROR),
      MENSAJE_ERROR, 'INS', TO_CHAR(:ARR_NMRO_IDNTFCCION),
      :ARR_TPO_IDNTFCCION, USER, TO_CHAR(t_parametros.p_sistema_origen), SYSDATE);

    IF codigo_error != 0 THEN
      MOSTRAR_MENSAJE('Error al crear el tercero ' || mensaje_error, 'e', true);
    END IF;
  END IF;
END;
```

> **Nota histórica (GD807-2, 07/11/2023 — SPPC):** Se migró de `PKG_API` / `PKG_API1` a `PKG_WRAPPER_TERCEROS_BASICO` / `pkg_terceros_wrapper` para usar los tipos propios del Libertador. Las versiones anteriores (`CONSULTAR_TERCERO_ANT`, `INSERTAR_TERCERO_ANT`) permanecen como código muerto.


---

### A.3 Integraciones Externas

#### A.3.1 PKG_WRAPPER_TERCEROS_BASICO / pkg_terceros_wrapper

| Procedimiento | Uso en la forma | Parámetros clave |
|---------------|----------------|------------------|
| `PRC_CONSULTA_NATURAL` | CONSULTAR_TERCERO (Tab en documento) | t_parametros → t_datos_naturales |
| `PRC_CONSULTA_JURIDICO` | CONSULTAR_TERCERO (persona jurídica) | t_parametros → t_datos_juridicos |
| `PRC_ACTUALIZA_NATURAL` | POST-INSERT ARR (actualizar email) | t_parametros + t_datos_naturales (solo email) |
| `PRC_ACTUALIZA_JURIDICO` | POST-INSERT ARR (actualizar email) | t_parametros + t_datos_juridicos (solo email) |
| `CREA_TERCERO_NATURAL` | INSERTAR_TERCERO (crear si no existe) | t_parametros + t_datos_naturales completo |
| `CREA_TERCERO_JURIDICO` | INSERTAR_TERCERO (crear si no existe) | t_parametros + t_datos_juridicos completo |

**Parámetros comunes (t_parametros):**

| Campo | Valor | Significado |
|-------|-------|-------------|
| `p_tipo_documento` | :ARR_TPO_IDNTFCCION | CC, CE, NT, PA, etc. |
| `p_numero_documento` | :ARR_NMRO_IDNTFCCION | Número de identificación |
| `p_cod_usr` | USER | Usuario Oracle conectado |
| `p_agencia_usr` | 4000 | Código fijo de agencia |
| `p_sistema_origen` | 9563 / 9564 | 9563=Inquilino, 9564=Deudor solidario |
| `p_pais` | 1 | Colombia |
| `p_direccionIp` | '10.1.5.113' | IP del servidor SAI producción |

#### A.3.2 PKG_DETALLE_OPERACION

No se encontró invocación directa en esta forma. Se referencia indirectamente a través de la integración con el sistema de operaciones.

#### A.3.3 PK_TERCEROS

| Función/Procedimiento | Uso |
|----------------------|-----|
| `F_NOMBRES(nmro, tipo)` | POST-QUERY SES: obtener nombre de póliza y analista |
| `PRC_VALIDAR_DIRECCION(dir, dir_std, msg, cod)` | WHEN-VALIDATE-ITEM DI_DIRECCION: estandarizar dirección |
| `CLIENTE_RESTRINGIDO` | VERIFICAR_ASEGURABILIDAD (llamada externa) |

#### A.3.4 NUMERACIONR

| Procedimiento | Uso |
|---------------|-----|
| `TRAE_SECUENCIA(cia, suc, tipo, seq, numero)` | POST-QUERY SES: obtener número de recibo disponible |

#### A.3.5 PK_INTER_TESO_SAI_INT

| Procedimiento | Uso |
|---------------|-----|
| `verifica_estado(rcbo, cia, tipo, estado, pago, doc, docm)` | VALIDAR_ESTADO: verificar recibos en tesorería |
| `PROCESADO_SAI(rcbo, cia, tipo)` | VALIDAR_ESTADO: marcar como procesado |
| Integración en `ABR_INSERTA_RCBO` | Envío de recibo a tesorería/Tronador |

#### A.3.6 CALL_FORM — Navegación a Otras Formas

| Forma destino | Trigger | Modo | Propósito |
|---------------|---------|------|-----------|
| AUDITORIA_SOL | OPCION1 | NO_HIDE, QUERY_ONLY | Ver historial de auditoría |
| CESTDOCNCTA | OPCION2 | HIDE, DO_REPLACE | Estado de cuenta del arrendatario |
| ACMLOS.FMX | OPCION3 | HIDE, DO_REPLACE | Consultar cúmulos de asegurabilidad |
| NVDDES_ESTUDIOS | OPCION4 | NO_HIDE, QUERY_ONLY | Ver novedades de la solicitud |
| ARDCCION_M | Ventana PAGE_3 (botón GRABAR) | Ventana interna | Gestión de dirección del inmueble |

> **Nota:** La forma ARDCCION_M no se invoca con CALL_FORM sino que su funcionalidad se replica en la ventana interna PAGE_3 con el bloque DRCCNES (misma tabla DIRECCIONES). El botón "Aplicar" hace COMMIT y cierra la ventana.

---

### A.4 Notas Históricas

| Fecha | Referencia | Cambio |
|-------|-----------|--------|
| 01/12/1998 | Creación original | Generado por Oracle Forms Generator 4.5.9.0.0 |
| 20/02/2019 | MABO (COI 15006) | Se referencia en verificación de cliente restringido |
| 10/09/2013 | DAP. MANTIS 18025 | Verificación de integridad post-commit (recibo grabado) |
| 12/03/2014 | GGM. MANTIS 24271 | Actualización de LQD_HNRRIOS en cambio de inquilino |
| 25/04/2016 | GGM. MANTIS 44321 | Fix: coarrendatario tipo 'C' en AD debe poner TERMINA_BIEN='S' |
| 06/10/2016 | GGM. MANTIS 49353 | Inserción en RELACION_FACTURAS_RCBOS para recaudo |
| 18/06/2018 | GGM. MANTIS 65705 | No generar recibo para tipo Inducción (IN) |
| 28/11/2020 | SPPC. Proyecto Facturación Electrónica | Eliminación de PRC_INSERTA_RCBO_DSCNTO para descuentos |
| 23/11/2020 | JRIO. Entregable 40419 | Actualización correo electrónico factura electrónica |
| 08/02/2021 | SPPC | Cambio de POST por COMMIT para evitar bloqueos |
| 09/02/2021 | SPPC | Mover INSERTAR_TERCERO de PRE-INSERT a POST-INSERT |
| 03/06/2014 | KMSS | Inclusión de estandarización de dirección con PK_TERCEROS |
| 07/11/2023 | SPPC. GD807-2 | Migración de PKG_API a PKG_WRAPPER_TERCEROS_BASICO |
| 03/05/2024 | SPPC | Fix: actualización de NOTAS_CREDITO_CREAR en cambio inquilino |
| — | MANTIS 76080 | Verificación de facturación mensual post-liquidación |
| — | MANTIS 58553 | Traslado de pólizas (JRIO) |
| — | Req. 17094 | Inclusión de campos SES_UAR y SES_ESTRATEGIA |
| 11/09/2006 | DAP | Fix en FCTRCION_SLCTDES: cambiar por ARR_NMRO_SLCTUD (no SES_NMRO) |


---

### A.5 Observaciones Técnicas (Gotchas)

#### A.5.1 Matriz de Habilitación de Campos por Tipo de Novedad (13 tipos)

| Campo / Propiedad | AC | AD | RC | RI | RE | TS | AV | GL | MV/IC/GP | CTI | CDT |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `ses_cnon_arrndmnto` | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `ses_cta_admnstrcion` | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `ses_nmro_plza` | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ | ❌ |
| `TMP_VLR_ESTDIOS` | ❌ | ✏️ | ✏️ | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ |
| `tmp_vlor_descto` | ✏️ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ✏️ | ❌ | ❌ | ❌ |
| `LIQ_NO` | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ |
| `ses_tpo_inmble` | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ | ❌ |
| `dir.di_tlfno` | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✏️ |
| ARR insert_allowed | ❌ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| ARR update_allowed | ❌ | ❌ | ❌ | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ | ❌ | ❌ |
| `ARR_ESTDO_CMBIO` | ❌ | ❌ | ✏️ | ✏️ | ❌ | ❌ | ✏️ | ❌ | ❌ | ❌ | ❌ |
| Actualiza SES_TPO_SLCTUD | ✅* | ✅* | ✅* | ✅* | ✅* | ✅* | ❌ | ❌ | ❌ | ❌ | ❌ |
| Genera liquidación | ✅ | ✅ | ✅ | ❌ | ❌ | ✅ | ❌ | ✅ | ✅ | ❌ | ❌ |
| DAR_RESULTADO_PROVISIONAL | ✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ❌ |

✏️ = Editable | ❌ = Deshabilitado/No aplica | ✅ = Sí ejecuta | ✅* = Solo si tipo actual no es PR/IN/IP/AJ

#### A.5.2 Procedimiento SALIDA — Validación de Conexión con Tronador

```plsql
PROCEDURE SALIDA IS
  Valor VARCHAR2(2);
BEGIN
  SELECT 'X' INTO Valor FROM VALIDA_CONTRON;
EXCEPTION
  WHEN OTHERS THEN LOGOUT;
END;
```

**Gotcha:** Si Tronador no está disponible, la forma ejecuta `LOGOUT` (cierra la sesión completa). Esto es intencional para evitar operaciones sin respaldo contable. La excepción `NO_CONEXION` (-3114) en KEY-COMMIT captura este caso y muestra un mensaje antes de salir.

#### A.5.3 Relación con ARDCCION_M

La forma **no** llama a ARDCCION_M con CALL_FORM. En cambio, implementa su propia gestión de direcciones a través de:
- Bloque `DRCCNES` (tabla DIRECCIONES, tipo 'E')
- Ventana `PAGE_3` con canvas `CG$PAGE_3`
- Botón `GRABAR` que hace COMMIT y cierra la ventana
- Validación de dirección con `PK_TERCEROS.PRC_VALIDAR_DIRECCION`
- Botón `DIR_ESTUDIO` que abre la ventana: `SHOW_WINDOW('PAGE_3')`

#### A.5.4 Tipos Protegidos (PR, IN, IP, AJ)

Los tipos de solicitud protegidos **nunca se sobreescriben** al guardar una novedad. La lógica usa 4 IFs anidados (no un `NOT IN`):

```plsql
IF :SES.SES_TPO_SLCTUD != 'PR' THEN
  IF :SES.SES_TPO_SLCTUD != 'IN' THEN
    IF :SES.SES_TPO_SLCTUD != 'IP' THEN
      IF :SES.SES_TPO_SLCTUD != 'AJ' THEN
        :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
      END IF;
    END IF;
  END IF;
END IF;
```

**Implicación para migración:** En Java, esto se simplifica a:
```java
Set<String> PROTECTED = Set.of("PR", "IN", "IP", "AJ");
if (!PROTECTED.contains(solicitud.getTipoSolicitud())) {
    solicitud.setTipoSolicitud(tipoNovedad);
}
```

#### A.5.5 Procedimientos de Librería No Visibles en el .fmt

Los siguientes procedimientos se invocan pero su código fuente está en bibliotecas PL/SQL adjuntas (no visibles en el .fmt):

| Procedimiento | Biblioteca | Propósito |
|---------------|-----------|-----------|
| `VERIFICAR_ESPECIAL` | SEGURO | Verificar archivo especial |
| `JURIDICO_ANALISIS` | SEGURO | Verificar cobranza/jurídico |
| `MOSTRAR_MENSAJE` | OFG4MES | Mensajes del sistema |
| `NUMERACIONR.TRAE_SECUENCIA` | LIQUIDADEUDAS | Secuencias de recibos |
| `DIGITO_CHEQUEO` | (framework) | Cálculo de dígito de verificación |
| `ASIGNAR_ANALISTA_UNIDAD` | SEGURO | Reasignación de analista por canon |
| `Impuestos.GenControl` | (Package interno) | Carga estructura de impuestos |
| `Impuestos.CambAutom` | (Package interno) | Auto-cambio de indicadores |
| `Impuestos.CalcPgoSol` | (Package interno) | Cálculo de IVA y retenciones |
| `inserta_log_auditoria` | (no visible) | Log de auditoría de terceros |

#### A.5.6 DLL / ACTIVA_MULTI_LISTAS

El paquete `DLL` en la forma contiene integración con DLLs de Windows para medición de texto (obsoleto en ambiente web). El procedimiento `ACTIVA_MULTI_LISTAS` habilita un botón de selección múltiple en listas — funcionalidad no documentada en detalle por ser puramente visual.

#### A.5.7 Instrucción BREAK en KEY-COMMIT

La primera línea del KEY-COMMIT es `BREAK;` — una instrucción de depuración de Oracle Forms que inserta un breakpoint para el debugger. **En producción no tiene efecto visible** pero indica que este trigger fue depurado extensivamente. En migración web se elimina completamente.

#### A.5.8 Código Muerto Identificado

| Ubicación | Descripción | Motivo |
|-----------|-------------|--------|
| KEY-COMMIT (comentado) | `PRC_INSERTA_RCBO_DSCNTO` — Crear recibo $0 para descuentos completos | Eliminado por proyecto Facturación Electrónica (SPPC. 28/11/2020) |
| KEY-COMMIT (comentado) | Lógica completa de `ELSIF ((Estudio - Descuento) <> 0)` | Reemplazada por control desde campo TIPO |
| PRE99FORM (comentado) | Obtención de secuencia, impresora, cuentas bancarias | Migrado a PRE-FORM |
| `CONSULTAR_TERCERO_ANT` | Versión anterior con PKG_API | Reemplazado por PKG_WRAPPER_TERCEROS_BASICO |
| `INSERTAR_TERCERO_ANT` | Versión anterior con PKG_API | Reemplazado por pkg_terceros_wrapper |
| POST-INSERT ARR (comentado) | Actualización de correo con PKG_API1 | Migrado a PKG_WRAPPER_TERCEROS_BASICO |
| KEY-COMMIT (comentado) | Actualización de correo en commit principal | Movido a POST-INSERT por bug de solo primer arrendatario |
| PRE-INSERT ARR (comentado) | `F_CONSECUTIVO` / `ACT_CONSEC` para nuevas solicitudes | Deshabilitado (se usa `null`) |

#### A.5.9 Patrón Strategy para Procesadores de Novedad

En el proyecto de migración (`sisa-backend`), la lógica de 13 tipos de novedad del KEY-COMMIT se ha diseñado como un **patrón Strategy** con un procesador por tipo:

```
sisa-backend/src/main/java/co/com/bolivar/sisa/modules/gestion/service/processors/
├── AdicionalProcessor.java       (AD)
├── AmpliacionCanonProcessor.java (AC)
├── CambioInquilinoProcessor.java (RI)
├── CambioCoarrendatarioProcessor.java (RC)
├── ReestudioProcessor.java       (RE)
├── TrasladoProcessor.java        (TS)
├── ReactivarProcessor.java       (AV)
├── DescuentoEstudioProcessor.java (GL)
├── MayorValorProcessor.java      (MV)
├── InspeccionProcessor.java      (IC)
├── AsignacionCupoProcessor.java  (GP)
├── CambioTipoInmuebleProcessor.java (CTI)
└── CambioTelefonoProcessor.java  (CDT)
```

Cada procesador implementa la interfaz `NovedadProcessor` con método `procesar(solicitud, request)`. Ver `project-context.md` para detalles de diseño.

#### A.5.10 Implicaciones de Migración

1. **COMMIT vs POST:** El cambio histórico de `POST` a `COMMIT` (SPPC. 09/02/2021) para evitar bloqueos indica que la transaccionalidad en Oracle Forms era problemática. En Spring Boot, usar `@Transactional` con `propagation = REQUIRES_NEW` para operaciones que requieren commit inmediato.

2. **IP hardcodeada:** La dirección `10.1.5.113` del servidor SAI está hardcodeada en múltiples procedimientos. En migración, extraer a configuración (`application.yml` o Parameter Store).

3. **Lógica dual de creación de tercero:** Se ejecuta `CREAR_PERSONA` (tabla legacy PRSNAS) en PRE-INSERT y `INSERTAR_TERCERO` (sistema externo via PKG_WRAPPER) en POST-INSERT. En migración web, solo se necesita la integración con el sistema de Terceros (PKG_WRAPPER) — la tabla PRSNAS es legacy.

4. **FULL_ROLLBACK:** Varios puntos usan `EXIT_FORM(NO_COMMIT, FULL_ROLLBACK)` como mecanismo de cancelación total. En Spring Boot, esto equivale a lanzar una excepción que propague el rollback de la transacción.

5. **Variables GLOBAL:** La forma usa extensivamente variables `GLOBAL.*` para comunicación entre triggers y procedimientos. En la migración, estas se modelan como estado del servicio o DTOs de contexto.

6. **Secuencias de numeración:** `NUMERACIONR.TRAE_SECUENCIA` y `SEQ_REL_FCTRAS_RCBOS.NEXTVAL` requieren manejo especial en migración — considerar secuencias de PostgreSQL o servicio de numeración centralizado.

7. **Facturación mensual condicional:** La lógica de `POLIZA_MENSUAL = 'S'` que inserta en `FCTRCION_SLCTDES` y `RELACION_FACTURAS_RCBOS` es un punto de integración crítico con el cierre mensual. En migración, modelar como evento asíncrono o proceso batch.

---

*Fin del Apéndice — Detalle de Código PL/SQL y Observaciones Técnicas*

*Archivo fuente analizado: Formas/Limpias/ARGSTROADCNAL_M_CLEAN.fmt (11,076 líneas)*
*Generado a partir de: Formas/Originales/ARGSTROADCNAL_M.fmt (30,189 líneas)*