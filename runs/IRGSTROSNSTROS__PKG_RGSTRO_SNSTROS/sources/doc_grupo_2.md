<!-- doc L2098-L2631 -->
### F5. Aviso de Siniestro (SNA): Alta, Anulación y Borrado

#### Descripción

El bloque `SNA` (`AVSOS_SNSTROS`) registra el aviso de siniestro bajo la deuda `DVA`. El alta se hace al guardar: `PRE-INSERT` valida doble reporte y valores en cero, asigna el consecutivo (`ACT_CONSEC` → `F_NMRCION_SNSTROS`), hereda póliza/ramo de `DVA`, fija estados iniciales (`SNA_ESTDO_SNSTRO='01'`, `SNA_ESTDO_PGO='00'`), obtiene el certificado (`BUSCAR_CERTIFICADO`) y calcula las marcas de **póliza de desempleo** (`SNA_MARCA_POLIZA`, `SNA_MARCA_OPERA_SNSTRO`). `POST-INSERT` guarda los arrendatarios (`GUARDAR_ARRENDATARIOS`, ver detalle en esta funcionalidad).

El borrado de un aviso **no elimina la fila**: `ON-DELETE` la pasa a estado anulado (`'06'`/`'02'`). El botón `ANULAR` (`ANULAR_SINIESTRO`) hace lo propio con validaciones de pagos y además anula la deuda (`DVA_ESTDO='04'`), el caso de cobranza y las liquidaciones.

Los ítems de sumario (`SUM_SNA_*`, `SVE_*`) son código del generador (`CGSD$`) y mantienen los totales de DVA al duplicar, limpiar o borrar registros.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Guardar (KEY-COMMIT)"] --> B["SNA PRE-INSERT"]
    B --> C{"NOT Form_Status = QUERY y SNSTRO_DOBLE = S?"}
    C -->|"Si"| C1["El siniestro esta siendo doblemente reportado - raise"]
    C -->|"No"| D{"VLOR_AVSDO = 0 y VLOR_CNSTTDO = 0?"}
    D -->|"Si"| D1["No Puede Crear un Siniestro con Valores en Cero - raise"]
    D -->|"No"| E{"SNA_NMRO_SNSTRO nulo?"}
    E -->|"Si"| F["ACT_CONSEC: f_nmrcion_snstros ramo"]
    E -->|"No"| G["Hereda ITEM, causa 01, poliza, clase, ramo de DVA"]
    F --> G
    G --> H["Estados 01 / 00, valores en 0, BUSCAR_CERTIFICADO"]
    H --> I["Marca de aumento A si DRV_VLOR1 distinto de DRV_VLOR2"]
    I --> J["Marcas desempleo: SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO"]
    J --> K["INSERT AVSOS_SNSTROS"]
    K --> L["SNA POST-INSERT: GUARDAR_ARRENDATARIOS"]
    M["Borrar registro SNA"] --> N["KEY-DELREC: CGRI CHK_AVSOS_SNSTROS"]
    N --> O["ON-DELETE: UPDATE estado 06 / pago 02"]
    P["Boton ANULAR"] --> Q["ANULAR_SINIESTRO"]
    Q --> R["COMMIT + mensaje El siniestro ha sido anulado"]
```

#### Campos Involucrados

| Bloque | Ítem | Tipo / Longitud | Editable | Descripción |
|--------|------|-----------------|----------|-------------|
| SNA | `SNA_NMRO_SNSTRO` | Number, PK | No (consecutivo) | Número del siniestro (`F_NMRCION_SNSTROS(ramo)`) |
| SNA | `SNA_RAM_CDGO`, `SNA_CLSE_PLZA`, `SNA_NMRO_PLZA` | Char / Number | No | Heredados de DVA (`WHEN-CREATE-RECORD`, `PRE-INSERT`) |
| SNA | `SNA_NMRO_ITEM` | Number | No | Número de solicitud (`:DVA_NMRO_SLCTUD`) |
| SNA | `SNA_FCHA_SNSTRO` | Date | No | Fecha de mora (`:DVA_FCHA_MRA`) |
| SNA | `SNA_FCHA_AVSO` | Date | Sí | Fecha de aviso (F4) |
| SNA | `SNA_CAUSA_SNSTRO` | Char(2), Initial `01`, LOV `CGFK$SNA_SNA_RAM_CDGO` | Sí | Causa; `Validate from List = Yes` |
| SNA | `DSP_CAS_DSCRPCION` | Char(50) | No | Descripción de la causa (`CAUSAS_SNSTRO.CAS_DSCRPCION`) |
| SNA | `SNA_VLOR_AVSDO`, `SNA_VLOR_CNSTTDO` | Number | Calculados | Totales de los amparos/conceptos |
| SNA | `SNA_VLOR_PGDO`, `SNA_VLOR_GSTOS`, `SNA_VLOR_SLVMNTO_RCBRO` | Number | No | Inician en `0` |
| SNA | `SNA_ESTDO_SNSTRO`, `SNA_ESTDO_PGO`, `SNA_FCHA_ESTDO` | Char(2) / Date | No | `'01'`, `'00'`, `= SNA_FCHA_AVSO` |
| SNA | `SNA_DSCRPCION_ESTDO` | Char | No | `NULL` o `'A'` (aumento de valor asegurado entre meses) |
| SNA | `SNA_TPO_CBRNZA`, `SNA_TPOID_CBRDOR`, `SNA_NMROID_CBRDOR` | Char / Number | No | `'C'`, `NULL`, `NULL` |
| SNA | `SNA_NMRO_CRTFCDO` | Number(10) | No | `BUSCAR_CERTIFICADO` |
| SNA | `SNA_USRIO`, `SNA_FCHA_MDFCCION` | Char / Date | No | `:parameter.p_codigo_usuario`, `SYSDATE` |
| SNA | `SNA_MARCA_POLIZA`, `SNA_MARCA_OPERA_SNSTRO` | Char(1) | No | Desempleo (`'D'`; `'S'`/`'N'`) |
| SNA | `SNA_POLIZA_SIMON` | Number, DB | Sí | Póliza SIMON (ver gotcha 3) |
| DVA | `SUM_SNA_VLOR_AVSDO`, `SUM_SNA_VLOR_CNSTTDO`, `SVE_ROWID_SNA`, `SVE_SNA_VLOR_AVSDO`, `SVE_SNA_VLOR_CNSTTDO` | No DB | No | Sumario y valores previos (`CGSD$`) |
| TOOLBAR | `ANULAR` | Botón | Sí | Anular siniestro |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje | Origen |
|----|-----------|-------------|------------------|---------|--------|
| RN-031 | Validación de estado | No se puede crear un siniestro doblemente reportado | `NOT :System.Form_Status = 'QUERY' AND :SNSTRO_DOBLE = 'S'` | "El siniestro esta siendo doblemente reportado" | PRE-INSERT de DVA, SNA, AMS, VSN |
| RN-032 | Validación de campo | No se crea un aviso con valores avisado y constituido en cero | `:SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO = 0` | "No Puede Crear un Siniestro con Valores en Cero" | SNA PRE-INSERT |
| RN-033 | Cálculo condicional | El número de siniestro se obtiene por ramo | `:SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)` | "Error en el consecutivo del siniestro.." + SQLERRM | `ACT_CONSEC` |
| RN-034 | Cálculo condicional | Causa por defecto `'01'` si viene nula | `:SNA_CAUSA_SNSTRO IS NULL` | — | SNA PRE-INSERT |
| RN-035 | Integridad | Estados iniciales: `SNA_ESTDO_SNSTRO='01'`, `SNA_ESTDO_PGO='00'`, `SNA_TPO_CBRNZA='C'`; valores pagado/gastos/salvamento en `0` | — | — | SNA PRE-INSERT |
| RN-036 | Cálculo condicional | Marca de aumento: si `DRV_VLOR1` y `DRV_VLOR2` no son nulos, distintos de 0 y distintos entre sí → `SNA_DSCRPCION_ESTDO := 'A'`; en otro caso `NULL` | `(DRV_VLOR1 IS NOT NULL AND DRV_VLOR2 IS NOT NULL) AND DRV_VLOR1<>DRV_VLOR2 AND DRV_VLOR1<>0 AND DRV_VLOR2<>0` | — | SNA PRE-INSERT |
| RN-037 | Cálculo condicional | Desempleo (GGM 29/01/2018): `SNA_MARCA_POLIZA := :MARCA_POLIZA`; `SNA_MARCA_OPERA_SNSTRO := 'S'` solo si `MARCA_POLIZA='D'`, `PRDO_CARENCIA='SI'` y (no hay siniestro de desempleo previo o `ROUND(MONTHS_BETWEEN(DRV_FCHA_AVISO, V_FECHA),0) > 6`) | `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(:DVA_NMRO_SLCTUD)` | — | SNA PRE-INSERT |
| RN-038 | Integridad | Un aviso no se borra con amparos hijos | `:AMS.AMS_CDGO_AMPRO IS NOT NULL` | "Debe Borrar Primero los Amparos" | SNA ON-CHECK-DELETE-MASTER |
| RN-039 | Integridad | Un amparo no se borra con conceptos hijos | `:VSN.VSN_CNCPTO_VLOR IS NOT NULL` | "Debe Borrar Primero los Conceptos" | AMS ON-CHECK-DELETE-MASTER |
| RN-040 | Integridad | La deuda DVA no se borra si hay aviso (se evalúa `:SNA.SNA_CAUSA_SNSTRO`) | `:SNA.SNA_CAUSA_SNSTRO IS NOT NULL` | "Debe Borrar Primero los Amparos" | DVA ON-CHECK-DELETE-MASTER |
| RN-041 | Integridad | El borrado de SNA es lógico: el aviso pasa a `SNA_ESTDO_SNSTRO='06'`, `SNA_ESTDO_PGO='02'` | `ON-DELETE` | — | SNA ON-DELETE |
| RN-042 | Integridad | Verificación de integridad referencial antes de borrar: `CGRI$CHK_AVSOS_SNSTROS` (SNA) y `CGRI$CHK_DDAS_VGNTES_ARRNDMNTO` (DVA); `DVA` tiene `Delete Allowed = No` | `KEY-DELREC`, `PRE-DELETE` | Mensajes `ON-ERROR` (ver 3.7) | DVA / SNA |
| RN-043 | Validación de estado | Anular: no si el inquilino ya abonó (suma `EST_VLOR_AFNZDO` de recibos no anulados con `VPR_ESTDO_CNTA IN ('S','R')` > 0; mantis 49429, GGM 12/10/2016) | `VALOR > 0` / `TOO_MANY_ROWS` | "El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular." | `ANULAR_SINIESTRO` |
| RN-044 | Validación de estado | Anular: no si ya se pagó a la inmobiliaria (Mantis 87936, GGM 10/08/2020) | `SUM(EST_VLOR_CIA) > 0` en `V_ABRESTDCUENTASTT` con `EST_CRTRIO_CNSLTA='S'` y `EST_ESTADO LIKE 'PAGADO%'` | "Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro." | `ANULAR_SINIESTRO` |
| RN-045 | Validación de estado | Anular: no si el siniestro está en estado `'02'` | `ESTADO_SINIESTRO = '02'` | "Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular." | `ANULAR_SINIESTRO` |
| RN-046 | Precondición | Botón ANULAR exige solicitud y fecha de mora cargadas | `:DVA_NMRO_SLCTUD IS NOT NULL AND :DVA_FCHA_MRA IS NOT NULL` | "Debe escoger primero el siniestro que desea anular." | `ANULAR` |
| RN-047 | Integridad | Anular propaga: `AVSOS_SNSTROS` → `'06'/'02'`; `DDAS_VGNTES_ARRNDMNTOS.DVA_ESTDO='04'`; `CASOS_CBRNZA.CSC_ESTDO_CBRANZA='03'`; `LQDCNES_DTLLE.LQT_ESTDO_LQDCION='02'` | `ANULAR_SINIESTRO` | "Error al anular …" (por paso) | `ANULAR_SINIESTRO` |
| RN-048 | Control de acceso | `ANULAR` no consulta `FUN_PERMISO_USUARIO`: sólo depende de `P_PERMISOS`/`PERMISOS` (bloque `TOOLBAR` sin DML) | — | — | `ANULAR` |
| RN-049 | Cálculo condicional | Al duplicar/limpiar/borrar un SNA los sumarios `SUM_SNA_*` se ajustan restando el valor previo (`nvl(SUM,0) - nvl(SVE,0)`); si la fila existía en BD se vuelve a sumar el valor de BD (cursor por `ROWID`) | `CGSD$RECALC_SUM*` | "Cleared row no longer exists; requery to display current rows" | SNA KEY-DUPREC / KEY-CLRREC / KEY-DELREC / KEY-CLRBLK |
| RN-050 | Integridad | Si `DVA_CLSE_PLZA` ya está cargada, un nuevo registro SNA hereda `SNA_CLSE_PLZA/NMRO_PLZA/RAM_CDGO` y pone `GLOBAL.DIRECCION := 'N'` | `WHEN-CREATE-RECORD` | — | SNA WHEN-CREATE-RECORD |

#### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `AVSOS_SNSTROS` | INSERT | Alta por forma (todos los campos listados en TABLE USAGES) |
| `AVSOS_SNSTROS` | UPDATE | `ON-DELETE` (`'06'/'02'`); `ANULAR_SINIESTRO` |
| `DDAS_VGNTES_ARRNDMNTOS` | INSERT / UPDATE | Cabecera DVA (`PRE-INSERT`: `DVA_FCHA_DSCPCION := NULL`, `DVA_RPRTDO_CBRNZA := 'N'`, `DVA_USRIO`, `DVA_FCHA_MDFCCION := SYSDATE`, `DVA_FCHA_ULTMO_PGO := NULL`, `DVA_FCHA_CRTA1/2 := NULL`); `ANULAR_SINIESTRO` fija `DVA_ESTDO='04'` |
| `CASOS_CBRNZA` | UPDATE | `CSC_ESTDO_CBRANZA='03'`, `CSC_USRIO`, `CSC_FCHA_MDFCCION` |
| `LQDCNES_DTLLE` | UPDATE | `LQT_ESTDO_LQDCION='02'`, `LQT_USER`, `LQT_FCHA_MDFCCION` |
| `ESTADO_CTA_RCBOS`, `VLRES_PRDCTO`, `V_ABRESTDCUENTASTT` | SELECT | Validaciones de pagos |
| `ARRNDTRIOS` | INSERT/UPDATE | `GUARDAR_ARRENDATARIOS` (POST-INSERT, F6) |

#### Integraciones

`F_NMRCION_SNSTROS(ramo)` y `BUSCAR_CERTIFICADO(plza, clse, ramo, OUT certificado)` — **código fuente no visible**; `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(solicitud) RETURN DATE`. `INSERTAR_LIMITE` está **comentado** en `POST-INSERT` (GGM 17/03/2011: el insert del límite pasó a un trigger de `VLRES_SNSTROS` en BD).

#### Triggers y Procedimientos Participantes

```plsql
-- SNA.PRE-INSERT (línea 3910)
DECLARE
  V_FECHA     DATE;
  CERTIFICADO NUMBER(10);
BEGIN
  IF NOT :System.Form_Status = 'QUERY' THEN
    IF :SNSTRO_DOBLE = 'S' THEN
      MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
    END IF;
  END IF;
  IF :SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO= 0 THEN
    MOSTRAR_MENSAJE('No Puede Crear un Siniestro con Valores en Cero','E',TRUE);
  END IF;
  IF :SNA_NMRO_SNSTRO IS NULL THEN
    BEGIN
      ACT_CONSEC;
    EXCEPTION
      WHEN OTHERS THEN MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
    END;
  END IF;
  :SNA_NMRO_ITEM := :DVA_NMRO_SLCTUD;
  IF :SNA_CAUSA_SNSTRO IS NULL THEN :SNA_CAUSA_SNSTRO := '01'; END IF;
  IF :DVA_NMRO_PLZA IS NOT NULL THEN
    :SNA_NMRO_PLZA := :DVA_NMRO_PLZA;
    :SNA_CLSE_PLZA := :DVA_CLSE_PLZA;
    :SNA_RAM_CDGO  := :DVA_RAM_CDGO;
  END IF;
  :SNA_FCHA_ESTDO         := :SNA_FCHA_AVSO;
  :SNA_FCHA_SNSTRO        := :DVA_FCHA_MRA;
  :SNA_VLOR_PGDO          := 0;
  :SNA_ESTDO_SNSTRO       := '01';
  :SNA_ESTDO_PGO          := '00';
  :SNA_VLOR_GSTOS         := 0;
  :SNA_VLOR_SLVMNTO_RCBRO := 0;
  :SNA_NMRO_ITEM          := :DVA_NMRO_SLCTUD;
  BUSCAR_CERTIFICADO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,CERTIFICADO);
  :SNA_NMRO_CRTFCDO   := CERTIFICADO;
  :SNA_USRIO          := :parameter.p_codigo_usuario;
  :SNA_FCHA_MDFCCION  := SYSDATE;
  :SNA_FCHA_ULTMO_PGO := null;
  :SNA_DSCRPCION_ESTDO := null;
  IF (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2)
     and (:DRV_VLOR1<>0 and :DRV_VLOR2<>0) THEN
    /* HUBO AUMENTO DE VALOR ASEGURADO: primero inserta el valor del primer mes */
    :SNA.SNA_DSCRPCION_ESTDO := 'A';
  END IF;
  :SNA_TPO_CBRNZA    := 'C';
  :SNA_TPOID_CBRDOR  := NULL;
  :SNA_NMROID_CBRDOR := NULL;

  -- POLIZA DE DESEMPLEO 29/01/2018  GGM
  :SNA_MARCA_POLIZA := :MARCA_POLIZA;
  V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(:DVA_NMRO_SLCTUD);
  IF :SNA_MARCA_POLIZA = 'D' AND :PRDO_CARENCIA = 'SI' THEN
    IF V_FECHA IS NULL OR ROUND(MONTHS_BETWEEN(:DRV_FCHA_AVISO,V_FECHA),0) > 6 THEN
      :SNA_MARCA_OPERA_SNSTRO := 'S';   -- SI OPERA PARA SINIESTRO DE DESEMPLEO
    ELSE
      :SNA_MARCA_OPERA_SNSTRO := 'N';
    END IF;
  ELSE
    :SNA_MARCA_OPERA_SNSTRO := 'N';
  END IF;
exception
  when others then
    mostrar_mensaje('Error en pre-insert SNA  '||sqlerrm,'e',true);
END;
```

**Orden de asignación de `SNA.PRE-INSERT` (paso a paso):**

| # | Campo / acción | Valor |
|---|----------------|-------|
| 1 | Validación doble reporte | `SNSTRO_DOBLE='S'` aborta |
| 2 | Validación ceros | `SNA_VLOR_AVSDO=0 AND SNA_VLOR_CNSTTDO=0` aborta |
| 3 | `SNA_NMRO_SNSTRO` | `ACT_CONSEC` si es nulo |
| 4 | `SNA_NMRO_ITEM` | `:DVA_NMRO_SLCTUD` |
| 5 | `SNA_CAUSA_SNSTRO` | `'01'` si nulo |
| 6 | `SNA_NMRO_PLZA`, `SNA_CLSE_PLZA`, `SNA_RAM_CDGO` | De DVA si `DVA_NMRO_PLZA` no es nulo |
| 7 | `SNA_FCHA_ESTDO`, `SNA_FCHA_SNSTRO` | `SNA_FCHA_AVSO`, `DVA_FCHA_MRA` |
| 8 | `SNA_VLOR_PGDO`, `SNA_VLOR_GSTOS`, `SNA_VLOR_SLVMNTO_RCBRO` | `0` |
| 9 | `SNA_ESTDO_SNSTRO`, `SNA_ESTDO_PGO` | `'01'`, `'00'` |
| 10 | `SNA_NMRO_CRTFCDO` | `BUSCAR_CERTIFICADO` |
| 11 | `SNA_USRIO`, `SNA_FCHA_MDFCCION` | `p_codigo_usuario`, `SYSDATE` |
| 12 | `SNA_FCHA_ULTMO_PGO`, `SNA_DSCRPCION_ESTDO` | `NULL` (luego `'A'` si hay aumento) |
| 13 | `SNA_TPO_CBRNZA`, `SNA_TPOID_CBRDOR`, `SNA_NMROID_CBRDOR` | `'C'`, `NULL`, `NULL` |
| 14 | `SNA_MARCA_POLIZA`, `SNA_MARCA_OPERA_SNSTRO` | Desempleo (RN-037) |

```plsql
-- SNA.POST-INSERT (línea 3747), SNA.ON-DELETE (3739), SNA.WHEN-CREATE-RECORD (3772), ON-CHECK-DELETE-MASTER (3783)
BEGIN GUARDAR_ARRENDATARIOS;
EXCEPTION WHEN OTHERS THEN
  MOSTRAR_MENSAJE('ERROR GUARDANDO ARRENDATARIO '||SQLERRM,'e',true);
END;
-- SE QUITA DE LA FORMA EL INSERT DEL LIMITE, SE COLOCO TRIGGER EN VLRES_SNSTROS GGM. 17/03/2011
/* BEGIN INSERTAR_LIMITE(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO); ... END; */

UPDATE AVSOS_SNSTROS
   SET SNA_ESTDO_SNSTRO = '06',
       SNA_ESTDO_PGO    = '02'
 WHERE SNA_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;                       -- ON-DELETE

IF :DVA_CLSE_PLZA IS NOT NULL THEN                               -- WHEN-CREATE-RECORD
   :GLOBAL.DIRECCION := 'N';
   :SNA_CLSE_PLZA  := :DVA_CLSE_PLZA;
   :SNA_NMRO_PLZA  := :DVA_NMRO_PLZA;
   :SNA_RAM_CDGO   := :DVA_RAM_CDGO;
END IF;

IF :AMS.AMS_CDGO_AMPRO IS NOT NULL THEN                          -- SNA ON-CHECK-DELETE-MASTER
   MOSTRAR_MENSAJE('Debe Borrar Primero los Amparos ','E',TRUE);
END IF;
```

```plsql
-- DVA: WHEN-CREATE-RECORD (2079), PRE-INSERT (2095), POST-UPDATE (2063), ON-CHECK-DELETE-MASTER (2088)
:GLOBAL.YA_GENERO := 'N';  :GLOBAL.INSERTAR_RECUPERACION := 'N';
:GLOBAL.DIRECCION := 'N';  :GLOBAL.CAMBIO_FECHA := 'N';  :GLOBAL.RETIRO := 'N';   -- WHEN-CREATE-RECORD

 :DVA_FCHA_DSCPCION  := null;
 :DVA_RPRTDO_CBRNZA  := 'N';
 :DVA_USRIO          := :parameter.p_codigo_usuario;
 :DVA_FCHA_MDFCCION  := SYSDATE;
 :DVA_FCHA_ULTMO_PGO := null;
 :DVA_FCHA_CRTA1     := NULL;
 :DVA_FCHA_CRTA2     := NULL;
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
     MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF;
--GO_BLOCK('VSN'); IF :VSN_CNCPTO_VLOR IS NULL THEN MOSTRAR_MENSAJE('No se ha ingresado los conceptos para el siniestro.','E',TRUE); ... (comentado)

IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN                           -- POST-UPDATE
  MOSTRAR_MENSAJE('VA A ACTUALIZAR LA FECHA DE MORA','E',FALSE);
END IF;

IF :SNA.SNA_CAUSA_SNSTRO IS NOT NULL THEN                        -- DVA ON-CHECK-DELETE-MASTER
   MOSTRAR_MENSAJE('Debe Borrar Primero los Amparos ','E',TRUE);
END IF;
```

```plsql
-- AMS.PRE-INSERT (5641) — propagación de claves al insertar un amparo
 :AMS_RAM_CDGO     := :SNA_RAM_CDGO;
 :AMS_NMRO_ITEM    := :SNA_NMRO_ITEM;
 :AMS_FCHA_MRA     := :SNA_FCHA_SNSTRO;
 :AMS_NMRO_SNSTRO  := :SNA_NMRO_SNSTRO;
 IF :AMS_CDGO_CAUSA IS NULL THEN :AMS_CDGO_CAUSA := :SNA_CAUSA_SNSTRO; END IF;
 :AMS_NMRO_CRTFCDO  := :SNA_NMRO_CRTFCDO;
 :AMS_VLOR_PGDO     := 0;
 :AMS_ESTDO         := '02';
 :AMS_USRIO         := :parameter.p_codigo_usuario;
 IF :AMS_FCHA_MDFCCION IS NULL THEN :AMS_FCHA_MDFCCION := SYSDATE; END IF;
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE); END IF;
 END IF;

-- AMS.POST-INSERT (5516)
BEGIN
IF :GLOBAL.INSERTAR_RECUPERACION = 'S' THEN
  INSERTAR_RECUPERACION(:DVA_DIAS_DSFSE,:DVA_VLOR_DSFSE);
END IF;
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(' 2 '||SQLERRM,'E',TRUE);
END;
```

```plsql
-- SNA_CAUSA_SNSTRO.WHEN-VALIDATE-ITEM (línea 4650)
BEGIN
  CGFK$CHK_SNA_SNA_CAS_FK(TRUE);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    MOSTRAR_MENSAJE('Esta Causa no Existe para el Ramo','I',FALSE);
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
-- LOV CGFK$SNA_SNA_RAM_CDGO ("Causas de Siniestro"); record group: SELECT CAS_RAM_CDGO, CAS_CDGO_CAUSA, CAS_DSCRPCION FROM CAUSAS_SNSTRO
```

```plsql
-- ACT_CONSEC (línea 10819)
PROCEDURE ACT_CONSEC IS
BEGIN
  :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO);
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('	Error en el consecutivo del siniestro..'||SQLERRM,'E',TRUE);
END;
```

```plsql
-- Botón ANULAR (WHEN-BUTTON-PRESSED, línea 1139)
DECLARE
  MENSAJE VARCHAR2(100);
BEGIN
  IF :DVA_NMRO_SLCTUD IS NOT NULL AND :DVA_FCHA_MRA IS NOT NULL THEN
     ANULAR_SINIESTRO(:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_NMRO_SLCTUD,:SNA_NMRO_SNSTRO,
                      :DVA_FCHA_MRA,:SNA_FCHA_PGO,:PARAMETER.P_CODIGO_USUARIO,MENSAJE);
     COMMIT;
     MOSTRAR_MENSAJE('El siniestro ha sido anulado','E',FALSE);
  ELSE
     MOSTRAR_MENSAJE('Debe escoger primero el siniestro que desea anular.','E',TRUE);
  END IF;
END;
```

```plsql
-- ANULAR_SINIESTRO (línea 12893) — firma y cuerpo (resumen de SQL completo)
PROCEDURE ANULAR_SINIESTRO(RAMO VARCHAR2, POLIZA IN NUMBER, SOLICITUD IN NUMBER, SINIESTRO IN NUMBER,
                           FECHA_MORA DATE, FECHA_PAGO IN DATE, USUARIO VARCHAR2, MENSAJE OUT VARCHAR2) IS
  ESTADO_SINIESTRO VARCHAR2(2);  RECIBO NUMBER(1);  VALOR NUMBER(18,2);  PAGOS_AGENCIA NUMBER;
BEGIN
  BEGIN  -- (1) abonos del inquilino  — mantis 49429 GGM. 12/10/2016
    SELECT SUM(EST_VLOR_AFNZDO) INTO VALOR
      FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO
     WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA
       AND EST_ESTDO_RCBO != 'A' AND EST_CDGO_CNCPTO = VPR_CDGO
       AND VPR_ESTDO_CNTA IN ('S','R');
    IF VALOR > 0 THEN
      mostrar_mensaje('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN TOO_MANY_ROWS THEN MOSTRAR_MENSAJE('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);
    WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando los pagos efectuados '||sqlerrm,'E',TRUE);
  END;
  BEGIN  -- (2) pagos a la inmobiliaria — Mantis 87936 10/08/2020 GGM.
    SELECT NVL(SUM(EST_VLOR_CIA),0) INTO PAGOS_AGENCIA
      FROM V_ABRESTDCUENTASTT
     WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA
       AND EST_CRTRIO_CNSLTA = 'S' AND EST_ESTADO LIKE 'PAGADO%';
    IF NVL(PAGOS_AGENCIA,0) > 0 THEN
      mostrar_mensaje('Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.','E',TRUE);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN null;
    WHEN OTHERS THEN mostrar_mensaje('Error consultando los pagos a la inmobiliaria.','E',TRUE);
  END;
  BEGIN  -- (3) estado actual
    SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_NMRO_SNSTRO = SINIESTRO
       AND SNA_NMRO_PLZA = POLIZA AND SNA_RAM_CDGO = RAMO;
  EXCEPTION WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE('El siniestro no existe.','E',TRUE);
  END;
  IF ESTADO_SINIESTRO = '02' THEN
    MOSTRAR_MENSAJE('Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.','E',TRUE);
  ELSE
    -- (4) UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO='06', SNA_ESTDO_PGO='02'  (mismo filtro del SELECT)
    -- (5) UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_ESTDO='04', DVA_USRIO=USUARIO, DVA_FCHA_MDFCCION=SYSDATE
    --      WHERE DVA_NMRO_SLCTUD=SOLICITUD AND DVA_FCHA_MRA=FECHA_MORA
    -- (6) UPDATE CASOS_CBRNZA SET CSC_ESTDO_CBRANZA='03', CSC_USRIO=USUARIO, CSC_FCHA_MDFCCION=SYSDATE
    --      WHERE CSC_NMRO_SLCTUD=SOLICITUD AND CSC_FCHA_MRA=FECHA_MORA
    -- (7) UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION='02', LQT_USER=USUARIO, LQT_FCHA_MDFCCION=SYSDATE
    --      WHERE LQT_NMRO_SLCTUD=SOLICITUD AND LQT_FCHA_MRA=FECHA_MORA AND LQT_NMRO_SNSTRO=SINIESTRO AND LQT_RAM_CDGO=RAMO
    NULL;
  END IF;
END;
```

**Variables locales:**

| Unidad | Variable | Tipo | Uso |
|--------|----------|------|-----|
| `SNA.PRE-INSERT` | `V_FECHA` | `DATE` | Fecha del último siniestro de desempleo |
| `SNA.PRE-INSERT` | `CERTIFICADO` | `NUMBER(10)` | OUT de `BUSCAR_CERTIFICADO` |
| `ANULAR` (botón) | `MENSAJE` | `VARCHAR2(100)` | OUT de `ANULAR_SINIESTRO` (nunca se consulta) |
| `ANULAR_SINIESTRO` | `ESTADO_SINIESTRO VARCHAR2(2)`, `RECIBO NUMBER(1)` (sin uso), `VALOR NUMBER(18,2)`, `PAGOS_AGENCIA NUMBER` | — | Controles previos |

**Inconsistencias / gotchas de F5:**

1. **Comentario heredado incorrecto en `SNA_POLIZA_SIMON`:** el ítem (línea 5329) lleva `ITEM NAME DVA_VLOR_DSFSE` / "Valor de desfase…", y sus triggers `PRE-TEXT-ITEM` (5363) y `WHEN-VALIDATE-ITEM` (5368) son **copia exacta** de los de `DVA_VLOR_DSFSE` (ver F12). Resultado: al editar `SNA_POLIZA_SIMON` se ejecuta la lógica de recuperación `RE01` (posible error de generación; la columna real es la póliza SIMON, `Number(23)`).
2. **Trigger duplicado:** la lógica del `WHEN-VALIDATE-ITEM` de `DVA_VLOR_DSFSE` existe dos veces (en `DVA_VLOR_DSFSE` y en `SNA_POLIZA_SIMON`); un cambio futuro debe aplicarse a ambos o eliminarse el duplicado.
3. `ON-DELETE` de SNA es lógico (`UPDATE` a `'06'/'02'`); sin embargo el `WHERE` del bloque SNA (`SNA_ESTDO_PGO IN ('00','03')`) oculta el aviso anulado en la próxima consulta, lo que da la apariencia de borrado físico.
4. En `ANULAR`, el mensaje de **éxito** usa tipo `'E'` (error) con `FALSE` (`MOSTRAR_MENSAJE('El siniestro ha sido anulado','E',FALSE)`); el `COMMIT` se ejecuta antes del mensaje y sin confirmación del usuario.
5. `ANULAR_SINIESTRO` no usa su parámetro `FECHA_PAGO` ni asigna el OUT `MENSAJE`; las excepciones internas (`MOSTRAR_MENSAJE(...,TRUE)`) levantan `FORM_TRIGGER_FAILURE` sin deshacer los `UPDATE` previos de la misma ejecución (se apoya en el rollback de la sesión).
6. `SNA_ESTDO_SNSTRO` ≠ `ESTADO_SINIESTRO` de AMS: ambos usan el dominio `ESTADO_SINIESTRO`, pero `AMS_ESTDO` se inserta como `'02'` y `VSN_ESTDO` como `'02'` en sus `PRE-INSERT`; el significado de cada código no es visible en el `.fmt` (reside en `CG_REF_CODES`).

#### Detalle: Anulación del Siniestro — `ANULAR_SINIESTRO` (botón `ANULAR`)


##### Descripción

La unidad `ANULAR_SINIESTRO` (línea 12893) es invocada por el botón `ANULAR` del `TOOLBAR` (que exige `DVA_NMRO_SLCTUD` y `DVA_FCHA_MRA`; hace `COMMIT` y muestra "El siniestro ha sido anulado" con tipo `'E'`, ver F5/F7). Valida que el inquilino y la inmobiliaria no hayan recibido pagos y, si procede, **anula en cascada**: aviso (`AVSOS_SNSTROS`), deuda (`DDAS_VGNTES_ARRNDMNTOS`), caso de cobranza (`CASOS_CBRNZA`) y liquidaciones (`LQDCNES_DTLLE`).

##### Diagrama de Flujo

```mermaid
flowchart TD
    A["ANULAR_SINIESTRO"] --> B["SUM EST_VLOR_AFNZDO en ESTADO_CTA_RCBOS con VPR_ESTDO_CNTA S o R, recibo no anulado"]
    B --> C{"VALOR mayor a 0 o TOO_MANY_ROWS?"}
    C -->|"Si"| X1["Error: el inquilino ya pago abonos - raise"]
    C -->|"No"| D["SUM EST_VLOR_CIA en V_ABRESTDCUENTASTT: PAGADO%"]
    D --> E{"PAGOS_AGENCIA mayor a 0?"}
    E -->|"Si"| X2["Error: ya se pago a la inmobiliaria - raise"]
    E -->|"No"| F["SELECT SNA_ESTDO_SNSTRO de AVSOS_SNSTROS"]
    F --> G{"Existe?"}
    G -->|"No"| X3["Error: El siniestro no existe"]
    G -->|"Si"| H{"Estado = 02?"}
    H -->|"Si"| X4["Ya se efectuaron pagos - no se puede anular"]
    H -->|"No"| I["UPDATE AVSOS_SNSTROS: ESTDO_SNSTRO = 06, ESTDO_PGO = 02"]
    I --> J["UPDATE DDAS_VGNTES_ARRNDMNTOS: DVA_ESTDO = 04"]
    J --> K["UPDATE CASOS_CBRNZA: CSC_ESTDO_CBRANZA = 03"]
    K --> L["UPDATE LQDCNES_DTLLE: LQT_ESTDO_LQDCION = 02"]
```

##### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-230 | Validación de estado | No se anula si el inquilino ya abonó al siniestro (Mantis 49429 GGM 12/10/2016: suma de recibos no anulados de conceptos con `VPR_ESTDO_CNTA IN ('S','R')`) | `IF VALOR > 0` / `WHEN TOO_MANY_ROWS` | "El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular." (`E`, raise TRUE) |
| RN-231 | Validación de estado | No se anula si ya se pagó a la inmobiliaria (Mantis 87936 GGM 10/08/2020) | `V_ABRESTDCUENTASTT … EST_CRTRIO_CNSLTA = 'S' AND EST_ESTADO LIKE 'PAGADO%'` y `NVL(PAGOS_AGENCIA,0) > 0` | "Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro." |
| RN-232 | Integridad | El siniestro debe existir por (solicitud, siniestro, póliza, ramo) | `SELECT SNA_ESTDO_SNSTRO … NO_DATA_FOUND` | "El siniestro no existe." |
| RN-233 | Validación de estado | Estado de siniestro `'02'` (el código asociado con pagos efectuados) impide anular | `IF ESTADO_SINIESTRO = '02'` | "Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular." |
| RN-234 | Cálculo condicional | Anulación en cascada: aviso → `'06'/'02'`; deuda `DVA_ESTDO := '04'` (con usuario y fecha); caso de cobranza `CSC_ESTDO_CBRANZA := '03'`; liquidaciones `LQT_ESTDO_LQDCION := '02'` | `UPDATE … WHERE …` con `SQL%NOTFOUND` | "Error al anular el siniestro" / "Error al anular la deuda" / "Error al anular el caso en cobranza" / "Error al anular las liquidaciones" |

> Los significados exactos de `'02'`, `'03'`, `'04'`, `'06'` (como estados de siniestro, caso o liquidación) provienen de dominios de `CG_REF_CODES` y **no son visibles en el `.fmt`**; los textos de arriba describen cómo se usan en el código.

##### Operaciones de Base de Datos

| Operación | Tabla | Detalle |
|-----------|-------|---------|
| SELECT | `ESTADO_CTA_RCBOS` + `VLRES_PRDCTO` | `SUM(EST_VLOR_AFNZDO)` con `EST_ESTDO_RCBO != 'A'` |
| SELECT | `V_ABRESTDCUENTASTT` | `NVL(SUM(EST_VLOR_CIA),0)` |
| SELECT / UPDATE | `AVSOS_SNSTROS` | Estado → `'06'`, pago → `'02'` |
| UPDATE | `DDAS_VGNTES_ARRNDMNTOS` | `DVA_ESTDO='04'`, `DVA_USRIO=USUARIO`, `DVA_FCHA_MDFCCION=SYSDATE` |
| UPDATE | `CASOS_CBRNZA` | `CSC_ESTDO_CBRANZA='03'`, usuario y fecha |
| UPDATE | `LQDCNES_DTLLE` | `LQT_ESTDO_LQDCION='02'`, `LQT_USER`, fecha (filtra por solicitud, mora, siniestro, ramo) |

##### Código real — `ANULAR_SINIESTRO` (12893)

```plsql
PROCEDURE ANULAR_SINIESTRO(RAMO VARCHAR2, POLIZA IN NUMBER, SOLICITUD IN NUMBER, SINIESTRO IN NUMBER,
                           FECHA_MORA DATE, FECHA_PAGO IN DATE, USUARIO VARCHAR2, MENSAJE OUT VARCHAR2) IS
  ESTADO_SINIESTRO VARCHAR2(2);
  RECIBO           NUMBER(1);
  VALOR            NUMBER(18,2);
  PAGOS_AGENCIA    NUMBER;
BEGIN
  BEGIN
    SELECT SUM(EST_VLOR_AFNZDO) INTO VALOR
      FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO
     WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_ESTDO_RCBO != 'A'
       AND EST_CDGO_CNCPTO = VPR_CDGO
       AND VPR_ESTDO_CNTA IN ('S','R');  -- mantis 49429 GGM. 12/10/2016
    IF VALOR > 0 THEN
      mostrar_mensaje('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);      
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN TOO_MANY_ROWS THEN
      MOSTRAR_MENSAJE('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);      
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE( 'Error consultando los pagos efectuados '||sqlerrm,'E',TRUE);
  END;
  -- Mantis 87936 10/08/2020 GGM.
  BEGIN
    SELECT NVL(SUM(EST_VLOR_CIA),0) INTO PAGOS_AGENCIA
      FROM V_ABRESTDCUENTASTT
     WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA
       AND EST_CRTRIO_CNSLTA = 'S' AND EST_ESTADO LIKE 'PAGADO%';
    IF NVL(PAGOS_AGENCIA,0) > 0 THEN
      mostrar_mensaje('Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.','E',TRUE);      
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN null;
    WHEN OTHERS THEN mostrar_mensaje('Error consultando los pagos a la inmobiliaria.','E',TRUE);
  END;
  BEGIN
    SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_NMRO_SNSTRO = SINIESTRO
       AND SNA_NMRO_PLZA = POLIZA AND SNA_RAM_CDGO = RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE('El siniestro no existe.','E',TRUE);
  END;
  IF ESTADO_SINIESTRO = '02' THEN
    MOSTRAR_MENSAJE('Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.','E',TRUE);
  ELSE
    BEGIN
      UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO = '06', SNA_ESTDO_PGO = '02'
       WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_NMRO_SNSTRO = SINIESTRO AND SNA_NMRO_PLZA = POLIZA AND SNA_RAM_CDGO = RAMO;
      IF SQL%NOTFOUND THEN MOSTRAR_MENSAJE('Error al anular el siniestro','E',TRUE); END IF;
    EXCEPTION
      WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al anular el siniestro','E',TRUE);
    END;
    BEGIN
      UPDATE DDAS_VGNTES_ARRNDMNTOS
         SET DVA_ESTDO = '04', DVA_USRIO = USUARIO, DVA_FCHA_MDFCCION = SYSDATE
       WHERE DVA_NMRO_SLCTUD = SOLICITUD AND DVA_FCHA_MRA = FECHA_MORA;
    EXCEPTION
      WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al anular la deuda','E',TRUE);
    END;
    IF SQL%NOTFOUND THEN
      MOSTRAR_MENSAJE('Error al anular la deuda','E',TRUE);
    ELSE
      BEGIN 
        UPDATE CASOS_CBRNZA
           SET CSC_ESTDO_CBRANZA = '03', CSC_USRIO = USUARIO, CSC_FCHA_MDFCCION = SYSDATE
         WHERE CSC_NMRO_SLCTUD = SOLICITUD AND CSC_FCHA_MRA = FECHA_MORA;
      EXCEPTION
        WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al anular el caso en cobranza','E',TRUE);
      END;
      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE( 'Error al anular el caso en cobranza','E',TRUE);
      ELSE
        --TERMINAR LAS LIQUIDACIONES
        BEGIN 
          UPDATE LQDCNES_DTLLE
             SET LQT_ESTDO_LQDCION = '02', LQT_USER = USUARIO, LQT_FCHA_MDFCCION = SYSDATE
           WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_MRA = FECHA_MORA
             AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_RAM_CDGO = RAMO;
        EXCEPTION
          WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al anular las liquidaciones','E',TRUE);           
        END;
      END IF;          
    END IF;
  END IF;
END;
```

**Parámetros:** `RAMO VARCHAR2`, `POLIZA IN NUMBER`, `SOLICITUD IN NUMBER`, `SINIESTRO IN NUMBER`, `FECHA_MORA DATE`, `FECHA_PAGO IN DATE` (no usado), `USUARIO VARCHAR2`, `MENSAJE OUT VARCHAR2` (nunca asignado). **Variables locales:** `ESTADO_SINIESTRO VARCHAR2(2)`, `RECIBO NUMBER(1)` (no usada), `VALOR NUMBER(18,2)`, `PAGOS_AGENCIA NUMBER`.

**Gotchas:**

1. El `UPDATE` de `AVSOS_SNSTROS` no incluye `FECHA_MORA` en el `WHERE`: identifica el aviso por (solicitud, siniestro, póliza, ramo).
2. `SQL%NOTFOUND` tras el bloque `BEGIN … EXCEPTION … END` de `DDAS_VGNTES_ARRNDMNTOS` evalúa el último DML ejecutado en la sesión; funciona porque el `UPDATE` es la última sentencia SQL del bloque, pero sería frágil si se agregara otra.
3. El `UPDATE` de `LQDCNES_DTLLE` **no valida** `SQL%NOTFOUND` (a diferencia de los anteriores): si no hay liquidaciones, no se informa.
4. `FECHA_PAGO`, `RECIBO` y `MENSAJE` no se usan.
5. Un `SELECT SUM(…)` sin `GROUP BY` siempre retorna una fila (NULL si no hay datos), por lo que `WHEN NO_DATA_FOUND` y `TOO_MANY_ROWS` son inalcanzables; `VALOR > 0` con `VALOR` nulo es `UNKNOWN` → no bloquea.
6. La anulación es **lógica** (cambio de estado); el `COMMIT` lo hace el botón (F7).

---


<!-- doc L2632-L3074 -->
### F6. Arrendatarios del Siniestro (Ventanas, Bloques ARR / ARR_RET / ARR_VIG y DRC)

#### Descripción

El botón `ARRENDATARIOS` muestra los arrendatarios asociados a la solicitud del siniestro. Si la solicitud tiene riesgo vigente en `RSGOS_VGNTES` abre `WINDOW1` con el bloque `ARR_VIG` (`RSGOS_VGNTES_NITS`, arrendatarios **vigentes**); si no existe riesgo vigente (`NO_DATA_FOUND`) abre `WINDOW2` con el bloque `ARR_RET` (`RSGOS_RCBOS_NITS`, arrendatarios del **último registro de retiro**, filtrado por `MAX(RRN_FCHA_MDFCCION)`). Ambos son de **solo consulta** (`Insert/Update/Delete Allowed = No`) y completan el nombre con `PK_TERCEROS.F_NOMBRES` en `POST-QUERY`. Los botones `SALIR` / `SALIR_RET` / `SALIR_ARR` cierran la ventana respectiva y devuelven el cursor al botón `ARRENDATARIOS`.

El bloque `ARR` (`ARRNDTRIOS`, `ARR_SES_NMRO = :DVA_NMRO_SLCTUD AND ARR_ESTDO = 'V'`) y su ventana `WINDOW3` / canvas `CG$PAGE_4` están definidos, pero **ningún trigger leído abre `WINDOW3` ni navega a `ARR`** (búsqueda en el fuente: solo `SALIR_ARR` referencia `WINDOW3` con `HIDE_WINDOW`). La persistencia de arrendatarios (`GUARDAR_ARRENDATARIOS`, `NRO_SOL`) se dispara desde `SNA.POST-INSERT` (detalle más adelante en esta funcionalidad).

El bloque de control `DRC` (canvas `CG$PAGE_5`, ventana `PAGE_2`) captura la dirección del inmueble: lo muestra `PR_BUSCAR_RSGOS_VGNTES` (`SHOW_window('PAGE_2'); show_view('cg$page_5'); go_block('DRC')`, línea ~10101) y sus triggers `WHEN-NEW-BLOCK-INSTANCE` / botón `SALIR` ya están documentados en 1.2 (cargan `DIRECCIONES.DI_DIRECCION` con `DI_TPO_DRCCION = 'E'` y exigen "Digite la direccion del inmueble.").

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Boton ARRENDATARIOS"] --> B["SELECT RVI_NMRO_ITEM FROM RSGOS_VGNTES<br/>item, poliza, clase, ramo"]
    B -->|"Existe"| C["SHOW_WINDOW WINDOW1"]
    C --> D["GO_BLOCK ARR_VIG + EXECUTE_QUERY"]
    D --> E["POST-QUERY: ARR_NMBRE = PK_TERCEROS.F_NOMBRES"]
    B -->|"NO_DATA_FOUND"| F["SHOW_WINDOW WINDOW2"]
    F --> G["GO_BLOCK ARR_RET + EXECUTE_QUERY"]
    G --> H["POST-QUERY: ARR_NMBRE = PK_TERCEROS.F_NOMBRES"]
    E --> I["SALIR: HIDE_WINDOW WINDOW1"]
    H --> J["SALIR_RET: HIDE_WINDOW WINDOW2"]
    I --> K["GO_ITEM ARRENDATARIOS"]
    J --> K
    L["SALIR_ARR: HIDE_WINDOW WINDOW3"] --> K
```

#### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Descripción |
|--------|------|------|----------|-------------|
| ARR_VIG | `RVN_PRS_TPO_IDNTFCCION` (Char 2), `RVN_PRS_NMRO_IDNTFCCION` (Number 14), `ARR_NMBRE` (Char 100, no DB), `RVN_TPO_NIT` (Char 1) | Text | No | Arrendatarios vigentes (canvas `CG$PAGE2`, `WINDOW1`) |
| ARR_RET | `RRN_PRS_TPO_IDNTFCCION`, `RRN_PRS_NMRO_IDNTFCCION`, `ARR_NMBRE`, `RRN_TPO_NIT` | Text | No | Arrendatarios retirados (canvas `CG$PAGE_3`, `WINDOW2`) |
| ARR | `ARR_TPO_IDNTFCCION`, `ARR_NMRO_IDNTFCCION`, `ARR_NMBRE`, `ARR_TPO_ARRNDTRIO` | Text | No | Sin navegación disponible (canvas `CG$PAGE_4`, `WINDOW3`) |
| TOOLBAR | `ARRENDATARIOS`, `SALIR`, `SALIR_RET`, `SALIR_ARR` | Botones | Sí | Apertura y cierre de ventanas |
| DRC | `DIRECCION`, `SALIR` | Control | Sí | Dirección del inmueble |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Origen |
|----|-----------|-------------|--------|
| RN-051 | Restricción de tipo | Con riesgo vigente (`RSGOS_VGNTES` por `RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD`, `RVI_NMRO_PLZA`, `RVI_CLSE_PLZA`, `RVI_RAM_CDGO` de SNA) se muestran los arrendatarios vigentes (`ARR_VIG`); sin riesgo vigente se muestran los del último retiro (`ARR_RET`) | Botón `ARRENDATARIOS` |
| RN-052 | Restricción de tipo | `ARR_RET` muestra solo la fila más reciente (`RRN_FCHA_MDFCCION = MAX(...)` para la misma solicitud/póliza/clase/ramo), ordenada por `RRN_TPO_NIT DESC` | `ARR_RET` WHERE / ORDER BY |
| RN-053 | Control de acceso | `ARR`, `ARR_RET` y `ARR_VIG` son de solo consulta (DML = No) | Propiedades de bloque |
| RN-054 | Integridad | El nombre del arrendatario no se almacena en el bloque; se obtiene con `PK_TERCEROS.F_NOMBRES(numero, tipo)` | `ARR_RET` / `ARR_VIG` POST-QUERY |
| RN-055 | Precondición | La dirección del inmueble es obligatoria para continuar desde `DRC` ("Digite la direccion del inmueble.") | `DRC.SALIR` |

#### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `RSGOS_VGNTES` | SELECT | Existencia de riesgo vigente |
| `RSGOS_VGNTES_NITS` | SELECT | Bloque `ARR_VIG`, `ORDER BY RVN_TPO_NIT DESC` |
| `RSGOS_RCBOS_NITS` | SELECT | Bloque `ARR_RET` con subconsulta `MAX(RRN_FCHA_MDFCCION)` |
| `ARRNDTRIOS` | SELECT | Bloque `ARR`; `NRO_SOL`; `GUARDAR_ARRENDATARIOS` (F6) |
| `DIRECCIONES` | SELECT | `DRC` (1.2) |

#### Integraciones

`PK_TERCEROS.F_NOMBRES(numero, tipo)` (paquete externo; **código fuente no visible**). `GUARDAR_ARRENDATARIOS` valida `PK_TERCEROS.CLIENTE_RESTRINGIDO` en tres puntos (F6).

#### Triggers y Procedimientos Participantes

```plsql
-- TOOLBAR.ARRENDATARIOS — WHEN-BUTTON-PRESSED (línea 1179)
DECLARE
 ITEM NUMBER(10);
BEGIN
 SELECT RVI_NMRO_ITEM INTO ITEM
  FROM RSGOS_VGNTES
 WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD
   AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA
   AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA
   AND RVI_RAM_CDGO  = :SNA_RAM_CDGO;
 IF ITEM IS NOT NULL THEN
  SHOW_WINDOW('WINDOW1');
  GO_BLOCK('ARR_VIG');
  EXECUTE_QUERY;
 END IF;
EXCEPTION
WHEN NO_DATA_FOUND THEN
  SHOW_WINDOW('WINDOW2');
  GO_BLOCK('ARR_RET');
  EXECUTE_QUERY;
END;

-- SALIR_RET (1108):  HIDE_WINDOW('WINDOW2'); GO_ITEM('ARRENDATARIOS');
-- SALIR_ARR (1122):  HIDE_WINDOW('WINDOW3'); GO_ITEM('ARRENDATARIOS');
-- SALIR (1163):      HIDE_WINDOW('WINDOW1'); GO_ITEM('ARRENDATARIOS');
```

```plsql
-- NRO_SOL (línea 13572) — resuelve el número de solicitud de un arrendatario (usada por GUARDAR_ARRENDATARIOS, F6)
FUNCTION NRO_SOL (NIT NUMBER, TIP VARCHAR, SES NUMBER) RETURN NUMBER IS
NUMSOL NUMBER(10);  PRINCIPAL NUMBER(10);
BEGIN
  BEGIN
    SELECT ARR_SES_NMRO INTO PRINCIPAL FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = SES;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN mostrar_mensaje('No encontro arrendatario principal','I',FALSE);
  END;
  IF PRINCIPAL != SES THEN
    BEGIN
      SELECT ARR_NMRO_SLCTUD INTO NUMSOL FROM ARRNDTRIOS
       WHERE ARR_NMRO_IDNTFCCION = NIT AND ARR_TPO_IDNTFCCION = TIP
         AND ARR_SES_NMRO = PRINCIPAL AND ARR_ESTDO = 'A';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN mostrar_mensaje('No encontro arrendatario cuando son diferentes','I',FALSE);
    END;
  ELSE
    BEGIN
      SELECT ARR_NMRO_SLCTUD INTO NUMSOL FROM ARRNDTRIOS
       WHERE ARR_NMRO_IDNTFCCION = NIT AND ARR_TPO_IDNTFCCION = TIP
         AND ARR_SES_NMRO = SES AND arr_estdo = 'V';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN mostrar_mensaje('No encontro arrendatario cuando son iguales','I',FALSE);
    END;
  END IF;
  RETURN NUMSOL;
END;
```

**Variables locales:** botón `ARRENDATARIOS`: `ITEM NUMBER(10)`; `NRO_SOL`: `NUMSOL NUMBER(10)`, `PRINCIPAL NUMBER(10)`.

**Inconsistencias / gotchas de F6:**

1. **Bloque `ARR` y `WINDOW3` inaccesibles desde los triggers leídos:** solo existe el botón `SALIR_ARR` (cierre). Posible resto de una versión anterior; verificar con el negocio antes de migrar.
2. `ARRENDATARIOS` solo ejecuta consulta cuando el `SELECT` encuentra **una** fila; si hubiese varias filas en `RSGOS_VGNTES` para el mismo item/póliza/clase/ramo (`TOO_MANY_ROWS`) no hay manejador y la excepción sube sin control.
3. `PERMISOS('1')` activa `INSERT_ALLOWED` en `ARR*` (ver gotcha 2 de F1), aunque su diseño sea de solo consulta.
4. `NRO_SOL`: si `PRINCIPAL` queda nulo (sin fila), la comparación `PRINCIPAL != SES` es `NULL` y se toma la rama `ELSE`.

#### Detalle: Registro de Arrendatarios de la Deuda — `GUARDAR_ARRENDATARIOS` y `NRO_SOL`


##### Descripción

`GUARDAR_ARRENDATARIOS` (línea 13095, ≈435 líneas) pobla `DDAS_ARRNDTRIOS` (arrendatarios asociados a la deuda por fecha de mora) y envía a archivo las solicitudes de cada arrendatario (`SLCTDES_ENVIAR_AREAS`, área `'14'`). Determina la **fuente** de arrendatarios con prioridad: (1) riesgo vigente `RSGOS_VGNTES_NITS`; (2) riesgo de recibos `RSGOS_RCBOS_NITS` del certificado más reciente; (3) si `GLOBAL.DIRECCION = 'S'` (solicitud estudiada sin seguro) `ARRENDATARIOS_APROBADOS` + inserción de la dirección del riesgo (`DIRECCIONES`); (4) como último recurso `ARRNDTRIOS`. Para **cada** persona verifica si es **cliente restringido** (`PK_TERCEROS.CLIENTE_RESTRINGIDO`). Al final exige que se haya insertado al menos un arrendatario.

> **Llamador:** `GUARDAR_ARRENDATARIOS` se invoca desde `SNA` `POST-INSERT` (línea 3747, llamada en 3752), es decir, **cuando se inserta el aviso**, no desde `KEY-COMMIT`.

##### Diagrama de Flujo

```mermaid
flowchart TD
    A["GUARDAR_ARRENDATARIOS"] --> B["Cursor NITS: RSGOS_VGNTES_NITS por item, poliza, clase, ramo"]
    B --> C{"Hay fila?"}
    C -->|"Si"| D["NRO_SOL, INSERT SLCTDES_ENVIAR_AREAS area 14, CLIENTE_RESTRINGIDO, INSERT DDAS_ARRNDTRIOS"]
    D --> B
    C -->|"No y INSERTO = 0"| E["Cursor NITS_RET: RSGOS_RCBOS_NITS con ultimo CRTFCDOS"]
    E --> F["Mismas 3 acciones por cada fila"]
    B --> G{"GLOBAL.DIRECCION = S?"}
    F --> G
    G -->|"Si, DRC.DIRECCION nula"| X["Error: La direccion del inmueble no ha sido ingresada"]
    G -->|"Si"| H["Cursor ARRENDATARIOS_APROBADOS: para cada uno CLIENTE_RESTRINGIDO, NRO_SOL, envio a areas"]
    H --> I{"TPO_NIT = P o I y PRINCIPAL = N?"}
    I -->|"Si"| J["Lee PRMTROS 6/3 ciudad principal, INSERT DIRECCIONES tipo R, PRINCIPAL = S"]
    I -->|"No"| K["INSERT DDAS_ARRNDTRIOS"]
    J --> K
    G -->|"No"| L{"INSERTO = 0?"}
    K --> L
    L -->|"Si"| M["Cursor C_ARRNDTRIOS: INSERT DDAS_ARRNDTRIOS"]
    L -->|"No"| N["COUNT DDAS_ARRNDTRIOS"]
    M --> N
    N --> O{"NUMERO = 0?"}
    O -->|"Si"| Y["Error: No inserto registros en deudas de arrendatarios"]
    O -->|"No"| Z["Fin"]
```

##### Campos Involucrados

| Bloque | Ítem | Uso |
|--------|------|-----|
| SNA | `SNA_NMRO_ITEM`, `SNA_FCHA_SNSTRO`, `SNA_NMRO_PLZA`, `SNA_CLSE_PLZA`, `SNA_RAM_CDGO` | Clave de la deuda y del riesgo |
| DRC | `DIRECCION` | Dirección del inmueble capturada cuando la solicitud no está en el seguro |
| GLOBAL | `DIRECCION` | `'S'` activa captura de dirección e inserción en `DIRECCIONES` |
| PARAMETER | `P_CODIGO_COMPAÑIA`, `P_CODIGO_USUARIO`, `P_CODIGO_MODULO`, `P_CODIGO_SUCURSAL` | Auditoría, módulo, parametrización de ciudad |

##### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-235 | Seguridad | Cada arrendatario se verifica contra clientes restringidos antes de asociarse a la deuda (3 llamadas: riesgo de recibos, riesgo vigente y arrendatarios aprobados); si `ESTA = '1'` se muestra el mensaje devuelto (con `FALSE`: no detiene el proceso) | `PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S')` | Mensaje devuelto por el paquete (`E`, `FALSE`); ante excepción `MOSTRAR_MENSAJE(MENSAJE,'E',TRUE)` |
| RN-236 | Integridad | Si la solicitud está sin seguro y estudiada (`GLOBAL.DIRECCION = 'S'`) la dirección del inmueble es obligatoria | `IF :DRC.DIRECCION IS NULL` | "La dirección del inmueble no ha sido ingresada." (`E`, raise TRUE) |
| RN-237 | Integridad | Debe existir el parámetro de ciudad principal (`PRMTROS` módulo `'6'`, código `'3'`, sucursal y compañía) para insertar la dirección de riesgo | `SELECT … FROM PRMTROS WHERE PAR_MDLO='6' AND PAR_CDGO='3' …` | "No Se Encontro el Parametro de Ciudad Principal" (`E`, raise TRUE) |
| RN-238 | Integridad | Sólo el **primer** arrendatario principal (`TPO_NIT = 'P'`) o inquilino (`'I'`) dispara la inserción de la dirección (`PRINCIPAL`) | `IF TPO_NIT = 'P' AND PRINCIPAL = 'N' … ELSIF TPO_NIT = 'I' AND PRINCIPAL = 'N'` | "No insertó la dirección de riesgo" |
| RN-239 | Integridad | Debe quedar al menos un arrendatario asociado a la deuda; si ningún origen retorna filas se cae a `ARRNDTRIOS` y, si aún así no hay, el siniestro no puede grabarse | `IF INSERTO = 0 … SELECT COUNT(8) … FROM DDAS_ARRNDTRIOS WHERE DAR_NMRO_SLCTUD = :SNA_NMRO_ITEM AND DAR_FCHA_MRA = :SNA_FCHA_SNSTRO` | "No insertó registros en la tabla deudas de arrendatarios. Verificar Cargue." (`E`, raise TRUE) |
| RN-240 | Integridad | La petición de la solicitud a archivo (`SLCTDES_ENVIAR_AREAS`, área `'14'`) es idempotente: un duplicado se ignora | `WHEN DUP_VAL_ON_INDEX THEN NULL` | "…Error al hacer la petición de la solicitud a archivo." para otros errores (con prefijos `1`, `2`, `11` según el tramo) |

##### Operaciones de Base de Datos

| Operación | Tabla | Detalle |
|-----------|-------|---------|
| SELECT | `RSGOS_VGNTES_NITS` | Cursor `NITS` (`RVN_PRS_NMRO_IDNTFCCION, RVN_PRS_TPO_IDNTFCCION, RVN_TPO_NIT`) |
| SELECT | `RSGOS_RCBOS_NITS` + `CRTFCDOS` | Cursor `NITS_RET` con `MAX(CER_FCHA_DSDE_ACTUAL)` |
| SELECT | `ARRENDATARIOS_APROBADOS` | Cursor `ARRENDATARIOS` por `ARR_SES_NMRO` |
| SELECT | `ARRNDTRIOS` | Cursor `C_ARRNDTRIOS` (último recurso) y `NRO_SOL` |
| SELECT | `PRMTROS` | Ciudad principal (`PAR_MDLO='6'`, `PAR_CDGO='3'`) |
| INSERT | `SLCTDES_ENVIAR_AREAS` | `('14', P_CODIGO_COMPAÑIA, NMRO_SOL, P_CODIGO_USUARIO, P_CODIGO_USUARIO, SYSDATE)` |
| INSERT | `DDAS_ARRNDTRIOS` | `(SNA_NMRO_ITEM, SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, SNA_NMRO_PLZA, SNA_CLSE_PLZA, SNA_RAM_CDGO)` |
| INSERT | `DIRECCIONES` | `(DI_SOLICITUD, 'R', :DRC.DIRECCION, COD_CODAZZI, usuario, SYSDATE, NULL, NULL, NULL, NULL)` |

##### Integraciones

`PK_TERCEROS.CLIENTE_RESTRINGIDO` (paquete externo, *código fuente no visible*; contrato por uso: `(tpo_id, nmro_id, OUT estado, OUT tipo_restricción, OUT mensaje, módulo, 'AS', 'S')`), `NRO_SOL` (local), `MOSTRAR_MENSAJE`.

##### Código real — `GUARDAR_ARRENDATARIOS` (13095): cursores, variables y flujo

```plsql
PROCEDURE GUARDAR_ARRENDATARIOS IS
  CURSOR NITS IS
    SELECT RVN_PRS_NMRO_IDNTFCCION, RVN_PRS_TPO_IDNTFCCION, RVN_TPO_NIT
      FROM RSGOS_VGNTES_NITS
     WHERE RVN_NMRO_ITEM = :SNA_NMRO_ITEM AND RVN_NMRO_PLZA = :SNA_NMRO_PLZA
       AND RVN_CLSE_PLZA = :SNA_CLSE_PLZA AND RVN_RAM_CDGO = :SNA_RAM_CDGO;
  CURSOR NITS_RET IS
    SELECT RRN_NMRO_IDNTFCCION, RRN_TPO_IDNTFCCION, RRN_TPO_NIT
      FROM RSGOS_RCBOS_NITS, CRTFCDOS
     WHERE RRN_NMRO_ITEM = :SNA_NMRO_ITEM AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA
       AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA AND RRN_RAM_CDGO = :SNA_RAM_CDGO
       AND RRN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO AND RRN_NMRO_PLZA = CER_NMRO_PLZA
       AND RRN_CLSE_PLZA = CER_CLSE_PLZA AND RRN_RAM_CDGO = CER_RAM_CDGO 
       AND CER_FCHA_DSDE_ACTUAL =
           (SELECT MAX(CER_FCHA_DSDE_ACTUAL)
              FROM RSGOS_RCBOS_NITS, CRTFCDOS
             WHERE RRN_NMRO_ITEM = :SNA_NMRO_ITEM AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA
               AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA AND RRN_RAM_CDGO = :SNA_RAM_CDGO
               AND RRN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO AND RRN_NMRO_PLZA = CER_NMRO_PLZA
               AND RRN_CLSE_PLZA = CER_CLSE_PLZA AND RRN_RAM_CDGO = CER_RAM_CDGO);
  CURSOR ARRENDATARIOS IS
    SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
      FROM ARRENDATARIOS_APROBADOS WHERE ARR_SES_NMRO = :SNA_NMRO_ITEM;
  CURSOR C_ARRNDTRIOS IS
    SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
      FROM ARRNDTRIOS WHERE ARR_SES_NMRO = :SNA_NMRO_ITEM;
  NMRO_IDEN NUMBER(12);  TPO_IDEN VARCHAR2(2);  TPO_NIT VARCHAR2(1);
  INSERTO NUMBER(1):= 0;  PRINCIPAL VARCHAR2(1);  COD_CODAZZI NUMBER;
  NMRO_SOL NUMBER(10);  NUMERO NUMBER;  ESTA VARCHAR2(1);
BEGIN
  OPEN NITS;
  LOOP
    FETCH NITS INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
    IF NITS%NOTFOUND THEN
      IF INSERTO = 0 THEN
        OPEN NITS_RET;
        LOOP
          FETCH NITS_RET INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
          IF NITS_RET%NOTFOUND THEN EXIT;
          ELSE
            /*buscar el numero de radicacion del siniestro*/
            /*buscar el último número radicado de la persona*/
            /*insertar el número en la tabla solicitudes a enviar a las areas*/
            BEGIN
              NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM);
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('11Error consultando el último número radicado...' ||sqlerrm,'E',TRUE);
            END;
            IF NMRO_SOL IS NOT NULL THEN     
              BEGIN
                INSERT INTO SLCTDES_ENVIAR_AREAS
                  (SEA_CDGO_AREA, SEA_CIA_CDGO, SEA_NMRO_SLCTUD, SEA_USRIO_PIDE, SEA_USRIO, SEA_FCHA_ACTLZCION)
                VALUES ('14', :PARAMETER.P_CODIGO_COMPAÑIA, NMRO_SOL,
                        :PARAMETER.P_CODIGO_USUARIO, :PARAMETER.P_CODIGO_USUARIO, SYSDATE);
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN NULL;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error al hacer la petición de la solicitud a archivo.' ||SQLERRM,'E',TRUE);
              END;
            END IF;
            -- VERIFICAR SI ES CLIENTE RESTRINGIDO Y GUARDAR EL LOG DE REGISTRO
            BEGIN
              DECLARE
                ESTA VARCHAR2(1);  TIPO_RES NUMBER;  MENSAJE VARCHAR2(1000);
              BEGIN
                ESTA:='0';  MENSAJE := NULL;
                PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S');
                IF ESTA = '1' THEN   	  
                  MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
                END IF;
              EXCEPTION
                WHEN OTHERS THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
              END;
            END;
            BEGIN
              INSERT INTO DDAS_ARRNDTRIOS
              VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN,
                      :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO);
              INSERTO := 1;
              IF SQL%NOTFOUND THEN
                MOSTRAR_MENSAJE('Error asociando los arrendatarios === a la deuda','E',TRUE);
              END IF;
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error asociando los arrendatarios +++ a la deuda' ||SQLERRM,'E',TRUE);
            END;
          END IF;
        END LOOP;
        CLOSE NITS_RET;
        EXIT;
      ELSE
        EXIT;
      END IF;
    ELSE
      -- (rama NITS%FOUND: misma secuencia NRO_SOL -> SLCTDES_ENVIAR_AREAS -> CLIENTE_RESTRINGIDO -> INSERT DDAS_ARRNDTRIOS)
      NULL;
    END IF;
  END LOOP;
  CLOSE NITS;
  IF :GLOBAL.DIRECCION = 'S' THEN
    IF :DRC.DIRECCION IS NULL THEN
      MOSTRAR_MENSAJE('La dirección del inmueble no ha sido ingresada.','E',TRUE);
    ELSE
      PRINCIPAL := 'N';
      OPEN ARRENDATARIOS;
      LOOP
        FETCH ARRENDATARIOS INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
        IF ARRENDATARIOS%NOTFOUND THEN EXIT;
        ELSE
          -- CLIENTE_RESTRINGIDO, NRO_SOL, INSERT SLCTDES_ENVIAR_AREAS (mensaje con prefijo "2Error ...")
          BEGIN
            IF TPO_NIT = 'P' AND PRINCIPAL = 'N' THEN
              BEGIN
                SELECT RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) INTO COD_CODAZZI FROM PRMTROS
                 WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
                   AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA;
              EXCEPTION
                WHEN OTHERS THEN MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
              END;
              BEGIN
                INSERT INTO DIRECCIONES
                  (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO, DI_USRIO, DI_FCHA_MDFCCION,
                   DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA)
                VALUES (:SNA_NMRO_ITEM, 'R', :DRC.DIRECCION, COD_CODAZZI, :PARAMETER.P_CODIGO_USUARIO, SYSDATE,
                        NULL, NULL, null, null);
                IF SQL%NOTFOUND THEN MOSTRAR_MENSAJE('No insertó la dirección de riesgo','E',TRUE); END IF;
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN NULL;
                WHEN OTHERS THEN MOSTRAR_MENSAJE('No insertó la dirección de riesgo ' ||sqlerrm,'E',TRUE);
              END;
              PRINCIPAL := 'S';
            ELSIF TPO_NIT = 'I' AND PRINCIPAL = 'N' THEN
              -- igual, pero sin RTRIM(SUBSTR(...,1,6)) y con INSERT INTO DIRECCIONES VALUES (...) posicional
              NULL;
              PRINCIPAL := 'S';
            END IF;
            INSERT INTO DDAS_ARRNDTRIOS
            VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO);
            INSERTO := 1;
            IF SQL%NOTFOUND THEN MOSTRAR_MENSAJE('error asociando los arrendatarios === a la deuda','E',TRUE); END IF;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('error asociando los arrendatarios +++ a la deuda' ||SQLERRM,'E',TRUE);
          END;
        END IF;
      END LOOP;
      CLOSE ARRENDATARIOS;
    END IF;
  END IF;
  -- VERIFICA SI ENCONTRO DATOS PARA PODER POBLAR LA TABLA DDAS_ARRNDTRIOS
  -- DE LO CONTRARIO NO DEJA GRABAR EL SINIESTRO.
  IF INSERTO = 0 THEN
    OPEN C_ARRNDTRIOS;
    LOOP
      FETCH C_ARRNDTRIOS INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
      IF C_ARRNDTRIOS%NOTFOUND THEN EXIT; END IF;
      BEGIN
        INSERT INTO DDAS_ARRNDTRIOS
        VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO);
        INSERTO := 1;
        IF SQL%NOTFOUND THEN MOSTRAR_MENSAJE('Error insertanto los arrendatarios a la deuda','E',TRUE); END IF;
      EXCEPTION
        WHEN OTHERS THEN MOSTRAR_MENSAJE('Error1. Insertando los arrendatarios a la deuda' ||SQLERRM,'E',TRUE);
      END;
    END LOOP;
    CLOSE C_ARRNDTRIOS;
  END IF;
  BEGIN
    SELECT COUNT(8) INTO NUMERO FROM DDAS_ARRNDTRIOS
     WHERE DAR_NMRO_SLCTUD = :SNA_NMRO_ITEM AND DAR_FCHA_MRA = :SNA_FCHA_SNSTRO;
    IF NVL(NUMERO, 0) = 0 THEN
      MOSTRAR_MENSAJE('No insertó registros en la tabla deudas de arrendatarios. Verificar Cargue.','E',TRUE);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error consultando en la tabla deudas de arrendatarios. ' ||sqlerrm,'E',TRUE);
  END;
END;
```

> Las dos ramas marcadas con comentarios (`-- …`) resumen tramos idénticos a los ya mostrados para no duplicar ≈60 líneas; el fuente completo está entre las líneas 13095 y 13529.

**Variables locales:** `NMRO_IDEN NUMBER(12)`, `TPO_IDEN VARCHAR2(2)`, `TPO_NIT VARCHAR2(1)`, `INSERTO NUMBER(1) := 0`, `PRINCIPAL VARCHAR2(1)`, `COD_CODAZZI NUMBER`, `NMRO_SOL NUMBER(10)`, `NUMERO NUMBER`, `ESTA VARCHAR2(1)` (sombreada por la `ESTA` interna de cada bloque `DECLARE`).

**Código real — `NRO_SOL` (13572):**

```plsql
FUNCTION NRO_SOL (NIT NUMBER, TIP VARCHAR, SES NUMBER) RETURN NUMBER IS
NUMSOL NUMBER(10);
PRINCIPAL NUMBER(10);
BEGIN
  BEGIN
    SELECT ARR_SES_NMRO INTO PRINCIPAL FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = SES;	
  EXCEPTION
    WHEN NO_DATA_FOUND THEN mostrar_mensaje('No encontro arrendatario principal','I',FALSE);
  END;
  IF PRINCIPAL != SES THEN
    BEGIN
      SELECT ARR_NMRO_SLCTUD INTO NUMSOL FROM ARRNDTRIOS
       WHERE ARR_NMRO_IDNTFCCION = NIT AND ARR_TPO_IDNTFCCION = TIP AND ARR_SES_NMRO = PRINCIPAL AND ARR_ESTDO = 'A';	
    EXCEPTION
      WHEN NO_DATA_FOUND THEN mostrar_mensaje('No encontro arrendatario cuando son diferentes','I',FALSE);
    END;    
  ELSE
    BEGIN
      SELECT ARR_NMRO_SLCTUD INTO NUMSOL FROM ARRNDTRIOS
       WHERE ARR_NMRO_IDNTFCCION = NIT AND ARR_TPO_IDNTFCCION = TIP AND ARR_SES_NMRO = SES and arr_estdo = 'V';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN mostrar_mensaje('No encontro arrendatario cuando son iguales','I',FALSE);
    END;    
  END IF;     
  RETURN NUMSOL;
END;
```

| # | Aspecto | Detalle |
|---|---------|---------|
| 1 | Parámetros | `NIT NUMBER`, `TIP VARCHAR`, `SES NUMBER` (solicitud del siniestro) |
| 2 | Retorno | Número de la solicitud (`ARR_NMRO_SLCTUD`) del arrendatario; `NULL` si no se halla (los mensajes son informativos y el flujo continúa) |
| 3 | Regla | `ARR_ESTDO = 'A'` cuando la solicitud del siniestro es hija de otra principal (`PRINCIPAL != SES`); `'V'` cuando la solicitud es su propia principal |
| 4 | Gotcha | Si no hay arrendatario principal `PRINCIPAL` queda NULL y `PRINCIPAL != SES` es `UNKNOWN` → cae en el `ELSE` |

**Gotchas de F6:**

1. **Bandera `ESTA` sin uso externo:** la variable `ESTA VARCHAR2(1)` del bloque principal no se usa (cada validación declara la suya).
2. **Rama de excepción de cliente restringido:** `EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE)` puede mostrar un mensaje nulo si el paquete falló antes de asignarlo.
3. **Las dos primeras verificaciones de cliente restringido (riesgo de recibos y riesgo vigente) están en el mismo bucle de inserción y la tercera sólo en `ARRENDATARIOS_APROBADOS`**; el fallback `C_ARRNDTRIOS` **no valida** clientes restringidos.
4. **Cursores:** `NITS`, `NITS_RET`, `ARRENDATARIOS`, `C_ARRNDTRIOS` se cierran explícitamente (a diferencia de los de F10).
5. **`INSERT` sin lista de columnas** en `DDAS_ARRNDTRIOS`, `DIRECCIONES` (rama `'I'`): depende del orden físico de columnas.
6. El fallback `ARRNDTRIOS` se ejecuta con `INSERTO = 0` también cuando los cursores anteriores tuvieron filas pero todas fallaron antes de `INSERTO := 1`.

---


<!-- doc L3365-L3469 -->
### F8. Desocupación y Fecha de Desocupación

#### Descripción

El botón `DESOCUPA` abre `IDSCPCION` para registrar la desocupación del inmueble. Antes verifica permiso (`FUN_PERMISO_USUARIO(..., 'IDSCPCION')`) y que el inmueble **no** esté ya desocupado (`DVA_FCHA_DSCPCION IS NOT NULL`). Confirma cambios pendientes (`PR_COMMIT(0)`), envía la solicitud en `GLOBAL.SOLICITUD` y, al regresar, si `GLOBAL.FCHA_DSCPCION` trae fecha, la convierte con `TO_DATE(..., 'DD/MM/YYYY')`, la asigna a `DVA_FCHA_DSCPCION` con `MESSAGE_LEVEL = 20` (silencia mensajes) y refresca el bloque (`GO_BLOCK('DVA'); EXECUTE_QUERY`). La fecha de desocupación es prerrequisito para los **amparos adicionales 02–05** (F9).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Boton DESOCUPA"] --> B["PERMISO = FUN_PERMISO_USUARIO IDSCPCION"]
    B --> C{"PERMISO = N?"}
    C -->|"Si"| D["No existe permiso asignados para esta opcion - raise TRUE"]
    C -->|"No"| E{"DVA_FCHA_DSCPCION no nula?"}
    E -->|"Si"| F["El Inmueble Ya Fue Desocupado - info"]
    E -->|"No"| G["Arma LISTA con 8 parametros"]
    G --> H{"FORM_STATUS CHANGED?"}
    H -->|"Si"| I["PR_COMMIT 0"]
    H -->|"No"| J["GLOBAL.SOLICITUD = DVA_NMRO_SLCTUD"]
    I --> J
    J --> K["CALL_FORM IDSCPCION"]
    K --> L["PRESENTACION; GO_ITEM DVA_NMRO_SLCTUD"]
    L --> M{"GLOBAL.FCHA_DSCPCION no nulo?"}
    M -->|"Si"| N["AUX_FECHA = TO_DATE; MESSAGE_LEVEL 20; DVA_FCHA_DSCPCION = AUX_FECHA; MESSAGE_LEVEL 0"]
    N --> O["GO_BLOCK DVA; EXECUTE_QUERY"]
```

#### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Descripción |
|--------|------|------|----------|-------------|
| DVA | `DVA_FCHA_DSCPCION` | Date, DB (`UPD NUL`), Keyboard Navigable = No | No (se asigna por retorno de `IDSCPCION`) | Fecha de desocupación del inmueble |
| TOOLBAR | `DESOCUPA` | Botón | Sí | Abre `IDSCPCION` |
| (global) | `GLOBAL.FCHA_DSCPCION` | Global (texto `DD/MM/YYYY`) | — | Retorno de `IDSCPCION` (se inicializa `NULL` en `PRE-FORM`) |
| (global) | `GLOBAL.SOLICITUD` | Global | — | Entrada a `IDSCPCION` y a `DVA.PRE-QUERY` |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición | Mensaje |
|----|-----------|-------------|-----------|---------|
| RN-067 | Validación de estado | No se puede desocupar un inmueble ya desocupado | `:DVA_FCHA_DSCPCION IS NOT NULL` | "El Inmueble Ya Fue Desocupado" (`I`, `FALSE`) |
| RN-068 | Control de acceso | Requiere permiso `IDSCPCION` | `FUN_PERMISO_USUARIO(...,'IDSCPCION') = 'N'` | "No existe permiso asignados para esta opción" |
| RN-069 | Precondición | La desocupación es requisito de los amparos 02, 03, 04 y 05 | `:AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL` | "El Inmueble debe estar Desocupado para Recibir este Amparo" |
| RN-070 | Integridad | Al insertar una deuda nueva la fecha de desocupación se inicializa en `NULL` | `DVA.PRE-INSERT` | — |

#### Operaciones de Base de Datos

`DDAS_VGNTES_ARRNDMNTOS.DVA_FCHA_DSCPCION` se refresca por `EXECUTE_QUERY`; la actualización persistente la realiza la forma `IDSCPCION` (**no visible**) o el `UPDATE` automático de la forma al guardar (el ítem tiene `UPD NUL` en `TABLE USAGES`).

#### Integraciones

Forma `IDSCPCION` por `CALL_FORM`; contrato de retorno por `GLOBAL.FCHA_DSCPCION` (texto `DD/MM/YYYY`).

#### Triggers y Procedimientos Participantes

```plsql
-- TOOLBAR.DESOCUPA — WHEN-BUTTON-PRESSED (línea 1349)
DECLARE
LISTA_PARAM ParamList;
AUX_FECHA   DATE;
PERMISO     VARCHAR2(1);
BEGIN
  PERMISO := FUN_PERMISO_USUARIO(:PARAMETER.P_CODIGO_USUARIO,'IDSCPCION');
  IF PERMISO = 'N' THEN
    presentacion;
    GO_ITEM('DVA_NMRO_SLCTUD');
    MOSTRAR_MENSAJE('No existe permiso asignados para esta opción','E',TRUE);
  ELSE
    IF :DVA_FCHA_DSCPCION IS NOT NULL THEN
       MOSTRAR_MENSAJE('El Inmueble Ya Fue Desocupado ','I',FALSE);
    ELSE
      LISTA_PARAM:= Get_Parameter_List('LISTA');
      IF NOT Id_Null(LISTA_PARAM) THEN Destroy_Parameter_List(LISTA_PARAM); END IF;
      LISTA_PARAM:= Create_Parameter_List('LISTA');
      -- 8 Add_Parameter: modulo, usuario, nombre_modulo, compañia, sucursal, nombre_compania, nombre_sucursal, permisos=PERMISO
      IF :SYSTEM.FORM_STATUS = 'CHANGED' THEN
        PR_COMMIT(0);
      END IF;
      :GLOBAL.SOLICITUD:= :DVA_NMRO_SLCTUD;
      CALL_FORM('IDSCPCION',hide,no_replace,no_query_only,LISTA_PARAM);
      PRESENTACION;
      GO_ITEM('DVA_NMRO_SLCTUD');
      IF :GLOBAL.FCHA_DSCPCION IS NOT NULL THEN
         AUX_FECHA := TO_DATE(:GLOBAL.FCHA_DSCPCION, 'DD/MM/YYYY');
         :SYSTEM.MESSAGE_LEVEL:= 20;
         :DVA_FCHA_DSCPCION :=AUX_FECHA;
         :SYSTEM.MESSAGE_LEVEL:= 0;
         GO_BLOCK('DVA');
         EXECUTE_QUERY;
      END IF;
    END IF;
  END IF;
END;
```

**Variables locales:** `LISTA_PARAM ParamList`, `AUX_FECHA DATE`, `PERMISO VARCHAR2(1)`.

**Inconsistencias / gotchas de F8:**

1. `GLOBAL.FCHA_DSCPCION` nunca se limpia después de usarla: una segunda apertura de `DESOCUPA` en la misma sesión (con otro inmueble) vuelve a asignar la fecha anterior si `IDSCPCION` no la reemplaza.
2. `DVA_FCHA_DSCPCION` se asigna por código en un ítem con `Keyboard Navigable = No` y justo después se ejecuta `EXECUTE_QUERY`, descartando la asignación de pantalla (el valor mostrado es el de BD; depende de que `IDSCPCION` haya persistido).
3. `MESSAGE_LEVEL` se pone en `20` y luego en `0` (el valor original no se restablece, se fuerza `0`).

---

