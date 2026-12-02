<!-- doc L4938-L5663 -->
### F11. Gestión de Valores del Siniestro (VSN — `VLRES_SNSTROS`): Persistencia, Aumentos, Recuperación Mensual y Borrado

> Las validaciones de ítem (`VSN_CNCPTO_VLOR`, `VSN_PRDOS`, `DRV_VLOR_AVSDO`, `VSN_FCHA_DSDE/HSTA`) están en **F11** y **F13**; el cálculo automático de conceptos en **F10**; la liquidación en **F14**. Aquí se documentan los triggers de **bloque** `VSN` (`PRE-UPDATE`, `POST-UPDATE`, `POST-INSERT`, `POST-DELETE`, `POST-QUERY`, `KEY-CLRREC`, `KEY-DELREC`, `PRE-INSERT`, `ON-ERROR`).

#### Descripción

El bloque `VSN` (tabla `VLRES_SNSTROS`, hijo de `AMS` por `AMS.AMS_RAM_CDGO = VSN.VSN_RAM_CDGO AND AMS.AMS_CDGO_AMPRO = VSN.VSN_CDGO_AMPRO AND AMS.AMS_NMRO_SNSTRO = VSN.VSN_NMRO_SNSTRO`) contiene los **conceptos de valor** del siniestro. Cada fila muestra valores **mensuales** derivados (`DRV_VLOR_AVSDO`, `DRV_VLOR_CNSTTDO`, no DB) y valores **totales** persistentes (`VSN_VLOR_AVSDO = DRV_VLOR_AVSDO × VSN_PRDOS`, `VSN_VLOR_CNSTTDO`). Los triggers de bloque garantizan:

1. **Alta** (`PRE-INSERT`): hereda clave del amparo, fija liquidación `'02'`, estado `'02'` y, para conceptos de recuperación (`VPR_TPO_VLOR = 'R'`), el valor constituido mensual.
2. **Después de insertar** (`POST-INSERT`): dispara la liquidación (conceptos `'01'`/`'02'`), registra el aumento inicial en `AMNTOS_SNSTROS`, crea la **recuperación mensual** (`VPR_VLOR_BSE`) si el avisado supera al constituido, calcula el desfase y completa las **deudas** (`VLRES_DDAS`) y `SNSTROS_NUEVOS`.
3. **Después de modificar** (`POST-UPDATE`): vuelve a liquidar si cambió el valor avisado, mantiene `AMNTOS_SNSTROS` y la recuperación mensual y marca el siniestro nuevo como tipo `'R'` si ya no existe concepto `'01'`.
4. **Borrado** (`KEY-DELREC` + `POST-DELETE`): impide borrar si el siniestro está objetado o si hay recibo/liquidación del concepto y limpia deuda, aumentos y liquidación.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Usuario crea concepto VSN"] --> B["PRE-INSERT: clave, LQDCION 02, ESTDO 02, recuperacion R: CNSTTDO mensual"]
    B --> C["INSERT VLRES_SNSTROS"]
    C --> D["POST-INSERT"]
    D --> E{"Concepto 01 o 02?"}
    E -->|"Si"| F["PR_ENVIA_LIQUIDACION"]
    F --> G{"VLOR1 y VLOR2 distintos y no cero?"}
    G -->|"Si"| H["SNA_DSCRPCION_ESTDO = A, INSERT AMNTOS_SNSTROS mes1 y, si PRDOS = 2, diferencia mes2"]
    G -->|"No"| I["INSERT AMNTOS_SNSTROS con VSN_VLOR_CNSTTDO / VSN_PRDOS"]
    E -->|"No"| J["Evalua recuperacion mensual"]
    H --> J
    I --> J
    J --> K{"AVSDO mayor que CNSTTDO y SNA_DSCRPCION_ESTDO nulo y tipo S?"}
    K -->|"Si"| L["INSERT VLRES_SNSTROS concepto VPR_VLOR_BSE LQDCION 02"]
    K -->|"No"| M["RM01 y RM02: UPDATE AMN_VLOR_FRA"]
    L --> M
    M --> N{"DVA_VLOR_DSFSE distinto de 0?"}
    N -->|"Si"| O["CALCULAR_DESFASE"]
    N -->|"No"| P["Cursor C_DEUDA: completa VLRES_DDAS faltantes"]
    O --> P
    P --> Q["INSERT SNSTROS_NUEVOS"]
```

#### Campos Involucrados

| Bloque | Ítem | Tipo | Descripción |
|--------|------|------|-------------|
| VSN | `VSN_CNCPTO_VLOR` | Char (DB, LOV) | Código del concepto (`'01'` canon, `'02'` cuota/administración, `RE01`/`RE02` recuperación del desfase, `RM01`/`RM02` recuperación mensual; el significado de cada código proviene de `VLRES_PRDCTO` y no es visible en el `.fmt`) |
| VSN | `VSN_PRDOS` | Number (DB) | Número de períodos |
| VSN | `VSN_VLOR_AVSDO`, `VSN_VLOR_CNSTTDO` | Number (DB) | Valores totales avisado y constituido |
| VSN | `DRV_VLOR_AVSDO`, `DRV_VLOR_CNSTTDO`, `DRV_ASGRDO` | No DB | Valores mensuales y valor asegurado |
| VSN | `VPR_TPO_VLOR`, `VPR_VLOR_BSE`, `VPR_VLOR_RCPRCION` | No DB | Tipo (`S` siniestro, `R` recuperación, `D` deducible), concepto base y concepto de recuperación |
| VSN | `VSN_LQDCION`, `VSN_ESTDO`, `VSN_FCHA_RPRTE`, `VSN_USRIO`, `VSN_FCHA_MDFCCION` | DB | Auditoría y estado (`'02'`) |
| AMS | `SVE_VSN_VLOR_AVSDO`, `SVE_VSN_VLOR_CNSTTDO`, `SVE_ROWID_VSN` | No DB | Valores "salvados" para recalcular acumulados |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-170 | Cálculo condicional | En aviso con aumento (`SNA_DSCRPCION_ESTDO = 'A'`), antes de actualizar se recalculan los totales como `DRV_VLOR_AVSDO × VSN_PRDOS` (el aumento se borra y queda sólo el inicial) | `PRE-UPDATE`: `:VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS` | — |
| RN-171 | Cálculo condicional | Conceptos de recuperación (`VPR_TPO_VLOR = 'R'`): el constituido es el avisado dividido por períodos | `:VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS` (`PRE-UPDATE` y `PRE-INSERT`) | — |
| RN-172 | Precondición | Un concepto `VPR_TPO_VLOR = 'S'` con valor avisado mayor al constituido requiere que exista el concepto de recuperación mensual base (`VPR_VLOR_BSE`) | `IF :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO is null THEN IF :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'` | "No Existe el Concepto de Recuperacion Mensual para "‖`DSP_DSCRPCION` (`E`, raise TRUE) |
| RN-173 | Integridad | La recuperación mensual se crea/actualiza en `VLRES_SNSTROS` con `VSN_LQDCION='02'`, valor = avisado − constituido, períodos = `VSN_PRDOS`, y su valor mensual se guarda en `AMNTOS_SNSTROS.AMN_VLOR_FRA` | `INSERT INTO VLRES_SNSTROS (…) VALUES (:VPR_VLOR_BSE, …, '02', :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO, …)` | "No inserto el registro para la recuperación mensual." / "Error insertando el registro para la recuperación mensual."‖`SQLERRM` |
| RN-174 | Integridad | Los aumentos de canon/cuota (`'01'`,`'02'`) se registran en `AMNTOS_SNSTROS` para manejar los casos antiguos con valores diferentes en Indemnizaciones y Seguro | `INSERT INTO AMNTOS_SNSTROS (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)` | "Error insertando en amntos_snstros "‖`sqlerrm` |
| RN-175 | Cálculo condicional | Si hay dos valores distintos y no cero (`DRV_VLOR1 <> DRV_VLOR2`) el siniestro se marca como aumento (`'A'`) y se insertan dos filas de aumento: mes 1 con `DRV_VLOR2` y, si `VSN_PRDOS = 2`, mes 2 con `DRV_VLOR1 − DRV_VLOR2` en `ADD_MONTHS(SNA_FCHA_SNSTRO,1)`; si no, una fila con `VSN_VLOR_CNSTTDO / VSN_PRDOS` | `IF (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) AND (:DRV_VLOR1<>0 AND :DRV_VLOR2<>0)` | — |
| RN-176 | Cálculo condicional | Si el usuario decidió no pagar un aumento detectado entre mora y fecha actual (`'A'`), se actualiza el aumento inicial con el menor entre avisado y constituido (por período) y se **elimina** el aumento del mes siguiente | `UPDATE AMNTOS_SNSTROS SET AMN_VLOR = … ; DELETE AMNTOS_SNSTROS … AMN_FCHA_AMNTO = ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1)` | "Error actualizando el registro en amntos_snstros." / "Error eliminando el registro en amntos_snstros." |
| RN-177 | Integridad | Los conceptos de recuperación mensual `RM01`/`RM02` actualizan `AMN_VLOR_FRA` del aumento del canon (`'01'`) / cuota (`'02'`) | `IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL` | "Error insertando el registro para la recuperación mensual en amntos_snstros." |
| RN-178 | Integridad | Todo concepto de `VLRES_SNSTROS` debe tener su fila en `VLRES_DDAS`; si falta se inserta (valor constituido para conceptos con `VPR_ESTDO_CNTA = 'S'`, avisado en los demás) con origen `'G'` y `VLD_NMRO_PGOS = 2` (Mantis 55286 GGM 13/06/2017) | cursor `C_DEUDA` | "Error insertando en vlres_ddas.   "‖concepto‖`sqlerrm` + `CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK)` + `PRESENTACION` |
| RN-179 | Integridad | El siniestro nuevo debe registrarse en `SNSTROS_NUEVOS` (Mantis 70916 GGM 02/01/2019: sin esta fila no se generaba el pago en SIMON); un duplicado se ignora | `INSERT INTO SNSTROS_NUEVOS VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO,SYSDATE)` | "Error insertando en snstros nuevos."‖`sqlerrm` |
| RN-180 | Cálculo condicional | Si el siniestro ya no tiene concepto `'01'` el siniestro nuevo se marca como tipo `'R'` (recuperación) | `SELECT COUNT(8) … VSN_CNCPTO_VLOR = '01'` → `UPDATE SNSTROS_NUEVOS SET SNV_TIPO_SNSTRO = 'R'` | "Error actualizando el tipo de siniestro." |
| RN-181 | Validación de estado | No se puede borrar un concepto de un siniestro objetado (`SNA_ESTDO_PGO = '03'`) | `KEY-DELREC`: `OBJETADO > 0` | "El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja.." / "El siniestro se encuentra Objetado, no puede borrar el concepto." |
| RN-182 | Validación de estado | No se puede borrar un concepto con recibo de caja en estado `I`,`M` o `T` | `ESTADO_CTA_RCBOS … EST_ESTDO_RCBO IN ('I','M','T')` | "Existe un recibo de Caja o liquidación para este concepto.." |
| RN-183 | Integridad | Al borrar se limpian deuda, aumentos y liquidación del concepto y se ajustan los acumulados `AMS_`, `SNA_`, `SUM_SNA_`; para `RE01` se reinician días y valor de desfase | `FU_BORRA_CONCEPTO_DEUDA` → `FU_BORRA_AMNTOS` → `FU_BORRA_LIQ` → `delete_record` | "No se Pudo Borrar la Deuda" (`E`, raise TRUE) |
| RN-184 | Integridad | FK `VSN_VAR_FK` (concepto inexistente en `VLRES_AMPRO_PRDCTO`) | `ON-ERROR` `server_err = 2291` | "Este Concepto no Existe" |
| RN-185 | Precondición | Para buscar/insertar valores debe existir un registro en `AMS` | `ON-ERROR` `41105` / `41106` | "Error:Debe Tener un Regostro en Amparos Siniestros Para Buscar Valores Siniestros / Para Insertar Valores Siniestros" (la palabra "Regostro" es un error de tipeo del fuente) |
| RN-186 | Validación de estado | No se permite insertar un concepto si el siniestro está reportado en doble | `PRE-INSERT`: `NOT :System.Form_Status = 'QUERY' AND :SNSTRO_DOBLE = 'S'` | "El siniestro esta siendo doblemente reportado" (`E`, raise TRUE) |

#### Operaciones de Base de Datos

| Operación | Tabla | Trigger |
|-----------|-------|---------|
| INSERT/UPDATE/DELETE | `VLRES_SNSTROS` | Persistencia del bloque; `POST-UPDATE`/`POST-INSERT` (recuperación mensual), `PR_BORRA_VALOR` |
| INSERT/UPDATE/DELETE | `AMNTOS_SNSTROS` | `POST-INSERT`, `POST-UPDATE`, `KEY-DELREC` (`FU_BORRA_AMNTOS`) |
| INSERT | `VLRES_DDAS` | `POST-INSERT` (cursor `C_DEUDA`) |
| INSERT/UPDATE | `SNSTROS_NUEVOS` | `POST-INSERT`, `POST-UPDATE` |
| SELECT | `AVSOS_SNSTROS`, `ESTADO_CTA_RCBOS`, `PRDCTO_RCDO`, `VLRES_PRDCTO` | `KEY-DELREC` |
| SELECT | `VLRES_PRDCTO` | `PRE-INSERT`: `VPR_VLOR_BSE` |
| SELECT | `VLRES_SNSTROS` (por `ROWID`) | `KEY-CLRREC` |

#### Integraciones

`PR_ENVIA_LIQUIDACION`, `PR_CAMBIA_LIQUIDACION`, `CALCULAR_DESFASE`, `PR_BORRA_VALOR`, `FU_BORRA_AMNTOS`, `FU_BORRA_LIQ`, `FU_BORRA_CONCEPTO_DEUDA` (*código fuente no visible*; firma por uso: `(ramo, amparo, siniestro, solicitud, concepto) RETURN BOOLEAN`), `BUSCAR_ASEGURADO`, `PRESENTACION`, `CG$CHK_PACKAGE_FAILURE` (librería), `CGTE$*` (librería).

#### Triggers y Procedimientos Participantes (código real)

**`VSN` `PRE-UPDATE` (6374) y `POST-DELETE` (6387):**

```plsql
-- PRE-UPDATE
/* HAY QUE MODIFICAR LOS VALORES PARA QUE EL AUMENTO SE BORRE Y QUEDE SOLAMENTE EL INICIAL*/
IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
  :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
  :VSN.VSN_VLOR_AVSDO   := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
END IF;
IF :VPR_TPO_VLOR = 'R' THEN
  :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS;
END IF;

-- POST-DELETE
PR_BORRA_VALOR;
```

**`VSN` `POST-UPDATE` (6392) — código real completo**

```plsql
DECLARE 
 VALOR_INI        NUMBER(18,2);
 TIPO_SNSTRO      NUMBER;
BEGIN
IF :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO THEN
 IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN
   BEGIN
    IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
      PR_CAMBIA_LIQUIDACION;
    ELSE
     PR_ENVIA_LIQUIDACION;
    END IF;
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('ERROR EN PR_ENVIA_LIQUIDACION','E',TRUE);
   END;
 END IF;
 IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN
  IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
   /* DETECTA AUMENTO ENTRE LA FECHA DE MORA Y LA FECHA ACTUAL Y EL USUARIO DECIDE NO PAGAR ESE AUMENTO
      REALIZADO POR EL SEGURO. POR TANTO SE DEBE BORRAR EL REGISTRO QUE SE CREA EN LA TABLA DE AUMENTOS
      DE SINIESTROS Y ACTUALIZAR EL INICIAL AL VALOR QUE EL USUARIO DIGITO*/
   IF :VSN.VSN_VLOR_AVSDO <= :VSN.VSN_VLOR_CNSTTDO THEN
     BEGIN
       UPDATE AMNTOS_SNSTROS SET AMN_VLOR = :VSN.VSN_VLOR_AVSDO/:VSN.VSN_PRDOS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO AND AMN_RAM_CDGO = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO = :VSN.VSN_CDGO_AMPRO AND AMN_FCHA_AMNTO = :SNA.SNA_FCHA_SNSTRO
          AND AMN_CNCPTO = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
   ELSE
     BEGIN
       UPDATE AMNTOS_SNSTROS SET AMN_VLOR = :VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO AND AMN_RAM_CDGO = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO = :VSN.VSN_CDGO_AMPRO AND AMN_FCHA_AMNTO = :SNA.SNA_FCHA_SNSTRO
          AND AMN_CNCPTO = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
   END IF;
   BEGIN
     DELETE AMNTOS_SNSTROS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO AND AMN_RAM_CDGO = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO = ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1) AND AMN_CNCPTO = :VSN.VSN_CNCPTO_VLOR;
   EXCEPTION
     WHEN OTHERS THEN MOSTRAR_MENSAJE('Error eliminando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;  
  ELSE
   -- (rama sin aumento: mismo UPDATE de AMN_VLOR con el menor entre VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO,
   --  dividido por VSN_PRDOS; sin DELETE del mes siguiente)
   NULL;
  END IF;
 END IF;   
END IF;

IF :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO is null THEN
  IF :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S' THEN
    MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '||:DSP_DSCRPCION ,'E',TRUE);
  ELSE
    IF :VPR_TPO_VLOR = 'S' THEN
      BEGIN
        UPDATE VLRES_SNSTROS
           SET VSN_VLOR_AVSDO = :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,
               VSN_VLOR_CNSTTDO = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
         WHERE VSN_NMRO_SNSTRO = :AMS_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE
           AND VSN_CDGO_AMPRO = :AMS_CDGO_AMPRO AND VSN_RAM_CDGO = :AMS_RAM_CDGO AND VSN_LQDCION = '02';
        IF SQL%NOTFOUND THEN
          /*CREA EL REGISTRO EN VALORES SINIESTROS PARA LA RECUPERACION MENSUAL*/
          INSERT INTO VLRES_SNSTROS
            (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,VSN_VLOR_AVSDO,
             VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,VSN_FCHA_MDFCCION,VSN_PRDOS)
          VALUES(:VPR_VLOR_BSE, :AMS_NMRO_SNSTRO,:AMS_CDGO_AMPRO,:AMS_RAM_CDGO,'02',
                 :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,(:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS,
                 :SNA.SNA_FCHA_AVSO,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,:VSN_PRDOS);
          IF SQL%NOTFOUND THEN MOSTRAR_MENSAJE('No inserto el registro para la recuperación mensual.','E',TRUE); END IF; 
        END IF;             
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual.'||SQLERRM,'E',TRUE);
      END;
      BEGIN
        UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
         WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO AND AMN_RAM_CDGO = :VSN.VSN_RAM_CDGO
           AND AMN_CDGO_AMPRO = :VSN.VSN_CDGO_AMPRO AND AMN_FCHA_AMNTO = :SNA.SNA_FCHA_SNSTRO
           AND AMN_CNCPTO = :VSN.VSN_CNCPTO_VLOR;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error actualizando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
      END;
    END IF;
  END IF; 
END IF;

IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
  BEGIN
    UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = (:VSN_VLOR_AVSDO)
     WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO AND AMN_RAM_CDGO = :VSN.VSN_RAM_CDGO
       AND AMN_CDGO_AMPRO = :VSN.VSN_CDGO_AMPRO AND AMN_FCHA_AMNTO = :SNA.SNA_FCHA_SNSTRO AND AMN_CNCPTO = '01';
  EXCEPTION
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
  END;
END IF;
IF :VSN.VSN_CNCPTO_VLOR = 'RM02' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
  -- idéntico a RM01 pero con AMN_CNCPTO = '02'
  NULL;
END IF;

SELECT COUNT(8) INTO TIPO_SNSTRO FROM VLRES_SNSTROS
 WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = '01';
IF NVL(TIPO_SNSTRO,0) = 0 THEN
  BEGIN
    UPDATE SNSTROS_NUEVOS SET SNV_TIPO_SNSTRO = 'R' WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
  EXCEPTION 
    WHEN OTHERS THEN MOSTRAR_MENSAJE('Error actualizando el tipo de siniestro.'||sqlerrm,'E',TRUE);
  END;
END IF;
END;
```

> Los dos `NULL;` marcados como "idéntico/ rama sin aumento" resumen tramos literales del fuente (≈20 líneas cada uno) ya cubiertos arriba por simetría: la rama sin aumento (`ELSE` de `SNA_DSCRPCION_ESTDO = 'A'`) ejecuta sólo el `UPDATE AMNTOS_SNSTROS SET AMN_VLOR = …/VSN_PRDOS` eligiendo `VSN_VLOR_AVSDO` si `<= VSN_VLOR_CNSTTDO`, en otro caso `VSN_VLOR_CNSTTDO`; no hace `DELETE`.

**Variables locales de `POST-UPDATE`:** `VALOR_INI NUMBER(18,2)` (sin uso), `TIPO_SNSTRO NUMBER`.

**`VSN` `POST-INSERT` (6590) — código real (extracto estructural):**

```plsql
DECLARE
  CURSOR C_DEUDA IS SELECT * FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO;
  R_DEUDA C_DEUDA%ROWTYPE;  NUMERO NUMBER;  EXISTE NUMBER;
BEGIN
  IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN
    PR_ENVIA_LIQUIDACION;
  END IF;
  /* GUARDAR EL CONCEPTO DE CANON Y CUOTA EN LA TABLA DE AUMENTOS DE SINIESTROS PARA MANEJAR LOS CASOS
     ANTIGUOS QUE LLEVAN VALORES DIFERENTES EN INDEMNIZACIONES Y SEGURO*/
  IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN
    IF (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) 
       AND (:DRV_VLOR1<> 0 and :DRV_VLOR2<> 0) THEN
      /*SI ENTRA POR ACA QUIERE DECIR QUE HUBO AUMENTO DE VALOR ASEGURADO Y PRIMERO INSERTA EL VALOR DEL PRIMER MES*/
      :SNA.SNA_DSCRPCION_ESTDO := 'A';
      BEGIN
        INSERT INTO AMNTOS_SNSTROS
          (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
           AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
        VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,:SNA.SNA_FCHA_SNSTRO,:SNA.SNA_NMRO_ITEM,
           :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.DRV_VLOR2,0,:PARAMETER.P_CODIGO_USUARIO,:SNA.SNA_FCHA_SNSTRO);
      EXCEPTION
        WHEN OTHERS THEN MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
      END;   
      IF :VSN.VSN_PRDOS = 2 THEN
        /* AHORA INGRESA LA DIFERENCIA DEL SEGUNDO MES */
        BEGIN
          INSERT INTO AMNTOS_SNSTROS
            (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
             AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
          VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1),
             :SNA.SNA_NMRO_ITEM,:DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.DRV_VLOR1-:VSN.DRV_VLOR2,0,
             :PARAMETER.P_CODIGO_USUARIO,ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1));
        EXCEPTION
          WHEN OTHERS THEN MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
        END;   
      END IF;
    ELSE
      BEGIN
        INSERT INTO AMNTOS_SNSTROS
          (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
           AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
        VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,:SNA.SNA_FCHA_SNSTRO,:SNA.SNA_NMRO_ITEM,
           :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS,0,:PARAMETER.P_CODIGO_USUARIO,
           :SNA.SNA_FCHA_SNSTRO);
      EXCEPTION
        WHEN OTHERS THEN MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
      END;
    END IF;  
  END IF;
  -- Recuperación mensual (INSERT en VLRES_SNSTROS con VPR_VLOR_BSE) y RM01/RM02: como en POST-UPDATE, pero
  -- el INSERT de VLRES_SNSTROS es incondicional (no hace UPDATE previo) y RM01/RM02 usan
  -- AMN_VLOR_FRA = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
  IF :DVA_VLOR_DSFSE != 0 THEN
    CALCULAR_DESFASE;
  END IF;
  -- MANTIS 55286 GGM 13/06/2017: completa VLRES_DDAS (cursor C_DEUDA, igual al de KEY-COMMIT pero con
  --   :SNA.SNA_NMRO_ITEM y :SNA.SNA_FCHA_SNSTRO en lugar de :DVA_NMRO_SLCTUD / :DVA_FCHA_MRA)
  OPEN C_DEUDA;
  LOOP
    FETCH C_DEUDA INTO R_DEUDA;
    IF C_DEUDA%NOTFOUND THEN EXIT; END IF;
    SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND VLD_FCHA_MRA = :SNA.SNA_FCHA_SNSTRO
       AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
    IF NVL(NUMERO,0) = 0 THEN
      SELECT COUNT(8) INTO EXISTE FROM VLRES_PRDCTO WHERE VPR_CDGO = R_DEUDA.VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'S';
      IF NVL(EXISTE,0) > 0 THEN
        -- INSERT INTO VLRES_DDAS SELECT … VSN_VLOR_CNSTTDO … 'G',2 FROM VLRES_SNSTROS (ver KEY-COMMIT, RN-178)
        NULL;
      ELSE
        -- INSERT INTO VLRES_DDAS SELECT … VSN_VLOR_AVSDO … 'G',2 FROM VLRES_SNSTROS
        NULL;
      END IF;
    END IF;
  END LOOP;
  CLOSE C_DEUDA;
  -- MANTIS 70916 GGM 02/01/2019 NO GENERO EL PAGO EN SIMON PORQUE NO INSERTO EN LA TABLA DE SNSTROS_NUEVOS
  BEGIN
    INSERT INTO SNSTROS_NUEVOS
    VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',
           :PARAMETER.P_CODIGO_USUARIO, SYSDATE);
    --COMMIT;
    -- JRIO GENERA ERROR EN LA FORMA 20/06/2019
  EXCEPTION 
    WHEN DUP_VAL_ON_INDEX THEN NULL;	
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error insertando en snstros nuevos.'||sqlerrm,'E',FALSE);
      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
      PRESENTACION;
  END;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(' 1 '||SQLERRM,'E',TRUE);
END;
```

> Los tramos marcados con `-- …` / `NULL;` resumen sentencias idénticas ya mostradas (`INSERT … SELECT … FROM VLRES_SNSTROS` de `KEY-COMMIT` §RN-178 y el bloque de recuperación mensual de `POST-UPDATE`); el cuerpo íntegro está en las líneas 6590–6821.

**Variables locales de `POST-INSERT`:** `C_DEUDA` (cursor sobre `VLRES_SNSTROS`), `R_DEUDA C_DEUDA%ROWTYPE`, `NUMERO NUMBER`, `EXISTE NUMBER`.

**`VSN` `POST-QUERY` (6822):**

```plsql
BEGIN	
	IF :VSN_PRDOS  > 0 THEN  
	   :VSN.DRV_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO/:VSN_PRDOS;
	   :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO/:VSN_PRDOS;
	END IF;
	:AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
	:AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
	--PR_DESCRIBE_CONCEPTO;
	IF :VPR_TPO_VLOR = 'R' THEN
	 :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
	END IF;
	BUSCAR_ASEGURADO;
END;
```

| # | Paso | Detalle |
|---|------|---------|
| 1 | Valores mensuales | Dividen los totales entre `VSN_PRDOS` (si > 0) |
| 2 | Valores "salvados" | `SVE_VSN_VLOR_*` guardan los totales para detectar cambios en `POST-UPDATE` |
| 3 | `VPR_TPO_VLOR = 'R'` | El constituido mensual es el total (no se divide), coherente con RN-171 |
| 4 | `BUSCAR_ASEGURADO` | Llena `DRV_ASGRDO` desde `RSGOS_VGNTES_AVLOR` (0 si no existe) |
| 5 | `PR_DESCRIBE_CONCEPTO` | Comentado: en consulta **no** se bloquean ítems por tipo de concepto |

**`VSN` `KEY-CLRREC` (6842):** tres bloques: (1) guarda `SVE_ROWID_VSN` (nulo si el registro está en `INSERT`) y los valores `SVE_VSN_*`; (2) `clear_record` + `CG$CHK_PACKAGE_FAILURE`; (3) recalcula los acumulados de los niveles superiores: si el registro era nuevo **resta** `SVE_VSN_*` de `AMS_`, `SNA_` y `SUM_SNA_`; si ya existía, abre un cursor `C` sobre `VLRES_SNSTROS` por `ROWID` y suma los valores de la BD a `AMS_VLOR_*` y resta los salvados de `SNA_`/`SUM_SNA_` (si la fila no existe: "Ejecute busqueda para desplegar las filas existentes", `I`).

**`VSN` `KEY-DELREC` (6944) — código real:**

```plsql
DECLARE
  OBJETADO   NUMBER;
  EXISTE     NUMBER;
BEGIN
  SELECT COUNT(9) INTO OBJETADO FROM AVSOS_SNSTROS
   WHERE SNA_NMRO_ITEM = :SNA_NMRO_ITEM AND SNA_FCHA_SNSTRO = :SNA_FCHA_SNSTRO AND SNA_ESTDO_PGO = '03';
  SELECT COUNT(8) INTO EXISTE
    FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO, VLRES_PRDCTO
   WHERE EST_SLCTUD = :SNA_NMRO_ITEM AND EST_FCHA_MRA = :SNA_FCHA_SNSTRO
     AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR
     AND EST_ESTDO_RCBO IN ('I','M','T') AND VPR_CDGO = PRC_CNCPTO_VLOR;
     --AND VPR_ESTDO_CNTA = 'S';
  IF NVL(OBJETADO,0) > 0 THEN
    IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja..','E',TRUE);
    ELSE
      MOSTRAR_MENSAJE('El siniestro se encuentra Objetado, no puede borrar el concepto.','E',TRUE);
    END IF;
  ELSE
    IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('Existe un recibo de Caja o liquidación para este concepto..','E',TRUE);
    END IF;
    :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
    :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
    IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN
      FU_BORRA_AMNTOS(:AMS_RAM_CDGO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR);
      FU_BORRA_LIQ(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR);
      IF :VSN_CNCPTO_VLOR = 'RE01' THEN
        :DVA_DIAS_DSFSE:=0;
        :DVA_VLOR_DSFSE:=0;
      END IF;
      delete_record;
      :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
      :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
      :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
      :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);
      :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);
      :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);
    ELSE
      MOSTRAR_MENSAJE('No se Pudo Borrar la Deuda','E', TRUE);
    END IF;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(sqlerrm,'E',TRUE);  	
END;
```

**`VSN` `PRE-INSERT` (7020):**

```plsql
DECLARE 
 VALOR VARCHAR2(4);
BEGIN
/* SI ES UN CONCEPTO DE RECUPERACION MENSUAL DEBE TENER VALOR CONSTITUIDO PARA QUE EL
   PROCESO DE CIERRE SUME MENSUAL ESTOS CONCEPTOS*/
IF :VPR_TPO_VLOR = 'R' THEN
  BEGIN
   SELECT VPR_VLOR_BSE INTO VALOR FROM VLRES_PRDCTO WHERE VPR_VLOR_BSE = :VSN_CNCPTO_VLOR;
   :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN MOSTRAR_MENSAJE('ERROR AL CAPTURAR EL CONCEPTO','E',FALSE);
  END;
END IF;
 :VSN_CDGO_AMPRO    := :AMS_CDGO_AMPRO;        
 :VSN_RAM_CDGO      := :AMS_RAM_CDGO;       
 :VSN_NMRO_SNSTRO   := :AMS_NMRO_SNSTRO;        
 :VSN_LQDCION       := '02';      
 :VSN_FCHA_RPRTE    := :SNA.SNA_FCHA_AVSO;                
 :VSN_ESTDO         := '02';      
 :VSN_USRIO         := :parameter.p_codigo_usuario;      
-- :VSN_FCHA_MDFCCION :=SYSDATE;
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
     MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF;
END;
```

**`VSN` `ON-ERROR` (7058):** trap estándar del generador (mismo patrón que `AMS`, ver F9) con los mensajes: FK `VSN_VAR_FK` → "Este Concepto no Existe"; `41105`/`41106` → "Error:Debe Tener un Regostro en Amparos Siniestros Para Buscar / Insertar Valores Siniestros"; en `2292` sólo `message(server_msg)` y `RAISE FORM_TRIGGER_FAILURE`.

**Triggers nulos del bloque `VSN`:** `KEY-CLRBLK` (6929), `KEY-DUPREC` (6934), `KEY-DUP-ITEM` (6939) = `null;`.

**Gotchas de F11 (triggers de bloque `VSN`):**

1. **Posible doble inserción en `AMNTOS_SNSTROS`/`VLRES_DDAS`:** `VSN` `POST-INSERT` se ejecuta una vez **por concepto insertado**; el cursor `C_DEUDA` recorre **todos** los conceptos del siniestro y `INSERT INTO SNSTROS_NUEVOS` se intenta en cada una (la clave primaria evita el duplicado: `DUP_VAL_ON_INDEX` ignorado).
2. **`POST-UPDATE` no valida `SQL%NOTFOUND`** en los `UPDATE AMNTOS_SNSTROS`: si el aumento no existe, no hay error ni se crea.
3. **Valor `VSN_PRDOS` en divisiones:** `/:VSN.VSN_PRDOS` sin protección de cero → `ORA-01476` si `VSN_PRDOS = 0` (el ON-ERROR genérico lo mostraría con el prefijo `FRM`/`ORA`).
4. **`PRE-INSERT` valida `VPR_VLOR_BSE = :VSN_CNCPTO_VLOR`** (el concepto digitado como base de otro): `SELECT … INTO VALOR` con `TOO_MANY_ROWS` (más de una fila) cae en `WHEN OTHERS` → "ERROR AL CAPTURAR EL CONCEPTO" con `FALSE`.
5. **`MENSAJE_ERRORES` se invoca al inicio del `ON-ERROR`** y `MENSAJE_INFORMATIVOS` al final (código inalcanzable si antes hubo `RAISE FORM_TRIGGER_FAILURE`).
6. **Error de tipeo en mensajes:** "Regostro" (por "Registro").
7. **`KEY-DELREC` borra la deuda con `FU_BORRA_CONCEPTO_DEUDA` antes de `delete_record`**: si `delete_record` falla, la deuda ya fue eliminada en la sesión (pero sin `COMMIT` hasta el guardado).

#### Detalle: Concepto, Períodos y Fechas del Valor del Siniestro — `VSN_CNCPTO_VLOR`, `VSN_PRDOS`, `VSN_FCHA_DSDE/HSTA`


##### Descripción

El bloque `VSN` (`VLRES_SNSTROS`) guarda los conceptos monetarios de cada amparo (canon `'01'`, cuota `'02'`, recuperaciones `RE01/RE02/RM01/RM02`, deducibles, etc.). El concepto se elige con la LOV `CGFK$VSN_CNCPTO_VLOR` ("Conceptos Amparo", `Validate from List = Yes`, `Update Allowed = No` una vez creado). Al salir del concepto la forma valida las restricciones por tipo de póliza (SIMON / desempleo), describe el concepto y recalcula los acumulados de AMS/SNA/DVA. `VSN_PRDOS` (períodos/meses) multiplica el valor mensual (`DRV_VLOR_*`) para obtener los valores totales. `VSN_FCHA_DSDE/HSTA` acotan el rango cubierto por cada concepto.

##### Diagrama de Flujo

```mermaid
flowchart TD
    A["VSN_CNCPTO_VLOR KEY-NEXT-ITEM"] --> A1["pr_describe_concepto; next_item"]
    A1 --> B["VSN_CNCPTO_VLOR WHEN-VALIDATE-ITEM"]
    B --> C{"Poliza sin SIMON? PLZAS POL_POLIZA_SIMON nulo o 0"}
    C -->|"Si"| D{"Concepto con VPR_ESTDO_CNTA = R?"}
    D -->|"Si"| D1["La poliza fue expedida en SIMON - no puede ingresar conceptos de recuperacion"]
    D -->|"No"| E{"MARCA_POLIZA = D y EXISTE mayor 0?"}
    C -->|"No"| E
    E -->|"Si"| E1["La Solicitud tiene poliza de Desempleo - no puede ingresar conceptos de recuperacion"]
    E -->|"No"| F["PR_DESCRIBE_CONCEPTO"]
    D1 --> F
    E1 --> F
    F --> G{"GLOBAL.GENERA = N?"}
    G -->|"Si"| H["PR_BUSCA_CONCEPTO_SNSTRO + PR_VALIDA_CONCEPTO + acumulados AMS / SNA / DVA"]
    G -->|"No"| I["Fin"]
    H --> J["VSN_PRDOS WHEN-VALIDATE-ITEM"]
    J --> K{"Concepto distinto de 01?"}
    K -->|"Si"| L["VSN_VLOR_AVSDO/CNSTTDO = DRV_* x VSN_PRDOS; ajusta acumulados"]
    K -->|"No, 01 con periodos distintos de 2 y 0, CAMBIO_FECHA N"| M["Informa retiro del seguro si RETIRO S"]
    L --> N["VSN_FCHA_DSDE / VSN_FCHA_HSTA"]
    M --> N
```

##### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Descripción |
|--------|------|------|----------|-------------|
| VSN | `VSN_CNCPTO_VLOR` | Char(4), Required, LOV | Insert sí / Update **no** | Código del concepto |
| VSN | `DSP_DSCRPCION`, `VPR_VLOR_RCPRCION`, `VPR_TPO_VLOR`, `VPR_VLOR_BSE` | No DB | No | Descripción, concepto de recuperación asociado, tipo (`S` siniestro / `R` recuperación / `D` deducible) y concepto base |
| VSN | `VSN_PRDOS` | Number(4), Initial `1`, Required | Sí | Períodos (meses) |
| VSN | `DRV_VLOR_AVSDO`, `DRV_VLOR_CNSTTDO`, `DRV_ASGRDO` | No DB | Sí / No | Valor mensual avisado/constituido y valor asegurado |
| VSN | `VSN_VLOR_AVSDO`, `VSN_VLOR_CNSTTDO` | DB | Calculado | Valor total (= `DRV_* × VSN_PRDOS`) |
| VSN | `VSN_FCHA_DSDE`, `VSN_FCHA_HSTA` | Date `dd/mm/yyyy` | Sí | Rango cubierto |
| VSN | `DRV_FCHA_DSDE1/HSTA1/DSDE2/HSTA2`, `DRV_DIAS1/DIAS2`, `DRV_VLOR1/VLOR2` | No DB | Sí | Desglose por mes (fraccionados) |
| AMS | `SVE_VSN_VLOR_AVSDO`, `SVE_VSN_VLOR_CNSTTDO` | No DB | No | Valores previos del VSN (`PRE-TEXT-ITEM`) |
| TOOLBAR | `RETIRADA` | Char(1), Initial `S` | — | Parámetro del LOV (`:retirada`): con `'S'` el `LIKE '%'` lista todos los conceptos |

##### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición | Mensaje |
|----|-----------|-------------|-----------|---------|
| RN-083 | Restricción de tipo | Póliza **no SIMON** (`NVL(POL_POLIZA_SIMON,0) = 0` según `PLZAS`): no admite conceptos de recuperación (`VPR_ESTDO_CNTA = 'R'`) | `EXISTE_P = 0` y `EXISTE > 0` | "La póliza fue expedida en SIMON, no le puede ingresar conceptos de recuperación" |
| RN-084 | Restricción de tipo | Póliza de desempleo (`MARCA_POLIZA = 'D'`) no admite conceptos de recuperación | `:MARCA_POLIZA = 'D' AND NVL(EXISTE,0) > 0` | "La Solicitud tiene póliza de Desempleo, no le puede ingresar conceptos de recuperación" |
| RN-085 | Cálculo condicional | Si el concepto ≠ `'01'`: `VSN_VLOR_AVSDO = DRV_VLOR_AVSDO × VSN_PRDOS` y `VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO × VSN_PRDOS`; se ajustan AMS/SNA/DVA restando el valor previo (`SVE_VSN_*`) y sumando el nuevo | `:VSN_CNCPTO_VLOR != '01'` | — |
| RN-086 | Validación de campo | El canon (`'01'`) normalmente se paga en 2 períodos; cambiarlos sin `CAMBIO_FECHA` solo informa: con `GLOBAL.RETIRO='S'` y `SNA_DSCRPCION_ESTDO IS NULL` → mensaje informativo; con `RETIRO='N'` y `SNA_DSCRPCION_ESTDO='A'` no hace nada | `:VSN_CNCPTO_VLOR = '01' AND :VSN_PRDOS != 2 AND :VSN_PRDOS != 0 AND :GLOBAL.CAMBIO_FECHA = 'N'` | "No puede cambiar los períodos. El sistema ha detectado un retiro del seguro." (`I`, `FALSE`: no bloquea) |
| RN-087 | Cálculo condicional | Con cambio de fecha de mora (`CAMBIO_FECHA='S'`), un período (`VSN_PRDOS = 1`) y `VLDO='N'`: si la mora es ≥ 15 del mes anterior y su día ≠ `01`, se fija un solo mes de 30 días (`DRV_FCHA_DSDE1 = DVA_FCHA_MRA`, `DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1)-1`, `DRV_DIAS1 = 30`, segundo mes en `NULL`/0) | `DVA_FCHA_MRA >= TO_DATE('15/'||TO_CHAR(add_months(SYSDATE,-1),'MM/YYYY'),'DD/MM/YYYY') AND TO_CHAR(:DVA_FCHA_MRA,'DD') != '01'` | — |
| RN-088 | Validación de campo | Conceptos con `VPR_ESTDO_CNTA = 'S'`: `VSN_FCHA_DSDE` debe ser igual a la fecha de mora | `:VSN_FCHA_DSDE != :DVA_FCHA_MRA` | "La fecha desde no puede ser diferente a la fecha mora" |
| RN-089 | Validación de campo | Otros conceptos: `VSN_FCHA_DSDE` no puede ser futura | `:VSN_FCHA_DSDE > trunc(SYSDATE)` | "La fecha desde no puede ser mayor a la fecha actual" |
| RN-090 | Validación de campo | Conceptos `'S'`: `VSN_FCHA_HSTA ≤ ADD_MONTHS(DVA_FCHA_MRA, VSN_PRDOS) - 1` | — | "La fecha hasta no puede ser mayor a la mora mas los periodos" |
| RN-091 | Validación de campo | Otros conceptos: `VSN_FCHA_HSTA ≤ TRUNC(SYSDATE)`; en todos: `VSN_FCHA_HSTA ≥ VSN_FCHA_DSDE` | — | "La fecha hasta no puede ser mayor a la fecha actual" / "La fecha hasta no puede ser menor a la fecha desde" |
| RN-092 | Cálculo condicional | Concepto de recuperación (`VPR_TPO_VLOR='R'`): en `PRE-INSERT` el valor constituido mensual es `VSN_VLOR_AVSDO / VSN_PRDOS`; `PRE-UPDATE` lo reitera; con `SNA_DSCRPCION_ESTDO='A'` el aumento se borra y queda solo el valor inicial (`VSN_VLOR_* = DRV_VLOR_AVSDO × VSN_PRDOS`) | `:VPR_TPO_VLOR = 'R'` | "ERROR AL CAPTURAR EL CONCEPTO" (si falla el `SELECT`) |

##### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `PLZAS` | SELECT COUNT | `POL_NMRO_PLZA = :SNA_NMRO_PLZA AND NVL(POL_POLIZA_SIMON,0) = 0` |
| `VLRES_PRDCTO` | SELECT COUNT / SELECT | `VPR_CDGO`, `VPR_ESTDO_CNTA`, `VPR_TPO_VLOR`, `VPR_VLOR_BSE` |
| `VLRES_AMPRO_PRDCTO` | SELECT (LOV) | Conceptos permitidos por ramo y amparo |
| `VLRES_SNSTROS` | INSERT / UPDATE | `PRE-INSERT`, `PRE-UPDATE`, `POST-UPDATE`, `POST-INSERT` (F11, F14) |

##### Integraciones

`PR_DESCRIBE_CONCEPTO`, `PR_BUSCA_CONCEPTO_SNSTRO`, `PR_VALIDA_CONCEPTO`, `UP_VLDAR_RGSTRO_SNSTRO` (se dispara en `VSN_PRDOS` `WHEN-NEW-RECORD-INSTANCE` si `GLOBAL.VLDO='S'`): ver F10.

##### Triggers y Procedimientos Participantes

```plsql
-- LOV CGFK$VSN_CNCPTO_VLOR (record group, línea 15415)
select var_cncpto_vlor vsn_cncpto_vlor, vpr_dscrpcion dsp_dscrpcion, vpr_vlor_rcprcion, vpr_tpo_vlor, vpr_vlor_bse
  from vlres_ampro_prdcto var, vlres_prdcto vpr
 where vpr.vpr_cdgo = var.var_cncpto_vlor
   and vpr.vpr_ram_cdgo = var.var_ram_cdgo
   and var.var_ram_cdgo = :vsn_ram_cdgo
   and var.var_cdgo_ampro = :vsn_cdgo_ampro
   and vpr_cdgo <> vpr_vlor_base
   and vpr.vpr_estdo_cnta LIKE DECODE(:retirada,'S','%','R')
```

```plsql
-- VSN_CNCPTO_VLOR: KEY-NEXT-ITEM (7167) y WHEN-VALIDATE-ITEM (7173)
pr_describe_concepto;
next_item;

DECLARE
  EXISTE   NUMBER;
  EXISTE_P NUMBER;
BEGIN
  -- POLIZA DE DESEMPLEO 29/01/2018  GGM
  SELECT COUNT(8) INTO EXISTE_P FROM PLZAS
   WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA AND NVL(POL_POLIZA_SIMON,0) = 0;
  IF NVL(EXISTE_P,0) = 0 THEN
    SELECT COUNT(8) INTO EXISTE FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'R';
    IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('La póliza fue expedida en SIMON, no le puede ingresar conceptos de recuperación  ','E',TRUE);
    END IF;
  END IF;
  IF :MARCA_POLIZA = 'D' THEN
    IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('La Solicitud tiene póliza de Desempleo, no le puede ingresar conceptos de recuperación  ','E',TRUE);
    END IF;
  END IF;
  PR_DESCRIBE_CONCEPTO;
  IF :GLOBAL.GENERA = 'N' THEN
    PR_BUSCA_CONCEPTO_SNSTRO;
    PR_VALIDA_CONCEPTO;
    BEGIN
      :AMS.SVE_VSN_VLOR_AVSDO := 0;
      :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
      :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
      :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
      :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
      :GLOBAL.PRIMER := 'N';
    END;
  END IF;
exception
  when others then
    mostrar_mensaje('Error en vsn_cncpto_vlor  '||sqlerrm,'e',true);
END;
```

```plsql
-- VSN_PRDOS: PRE-TEXT-ITEM (7274), WHEN-VALIDATE-ITEM (7281), WHEN-NEW-RECORD-INSTANCE (7328)
:AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
:AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;

BEGIN
IF :VSN_CNCPTO_VLOR != '01' THEN
  :VSN.VSN_VLOR_AVSDO   := :VSN.DRV_VLOR_AVSDO   * :VSN_PRDOS;
  :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
  :AMS.AMS_VLOR_AVSDO   := nvl(:AMS.AMS_VLOR_AVSDO,0)   - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0)   + nvl(:VSN.VSN_VLOR_AVSDO,0);
  :SNA.SNA_VLOR_AVSDO   := nvl(:SNA.SNA_VLOR_AVSDO,0)   - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0)   + nvl(:VSN.VSN_VLOR_AVSDO,0);
  :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
  :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
  :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
  :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
ELSIF :VSN_CNCPTO_VLOR = '01' AND :VSN_PRDOS !=2 AND :VSN_PRDOS !=0 AND :GLOBAL.CAMBIO_FECHA = 'N' THEN
 IF :GLOBAL.RETIRO = 'N' AND :SNA_DSCRPCION_ESTDO = 'A' THEN
  NULL;
 ELSIF :GLOBAL.RETIRO = 'S' AND :SNA_DSCRPCION_ESTDO IS NULL THEN
  mostrar_mensaje('No puede cambiar los períodos. El sistema ha detectado un retiro del seguro.','I',FALSE);
 /*ELSE IF :GLOBAL.VLDO = 'N' THEN MOSTRAR_MENSAJE('Si desea cambiar los períodos al canon de arrendamiento, debe hacerlo cambiando la fecha de mora.','E',FALSE); ... (comentado) */
 END IF;
END IF;
 IF :GLOBAL.CAMBIO_FECHA = 'S' AND :VSN_PRDOS =1 AND :GLOBAL.VLDO = 'N' THEN
  -- FRACCIONADOS CON PERIODO = 2 PERO QUE SE DEBE PAGAR SOLO UN MES
  IF :DVA_FCHA_MRA >= TO_DATE('15/'||TO_CHAR(add_months(SYSDATE,-1),'MM/YYYY'),'DD/MM/YYYY')
     AND TO_CHAR(:DVA_FCHA_MRA,'DD') != '01' THEN
    :VSN.DRV_FCHA_DSDE1 := :DVA_FCHA_MRA;
    :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:DVA_FCHA_MRA,1)-1;
    :VSN.DRV_DIAS1 := 30;
    :VSN.DRV_FCHA_DSDE2 := NULL;  :VSN.DRV_FCHA_HSTA2 := NULL;  :VSN.DRV_DIAS2 := 0;
  END IF;
 END IF;
END;

IF :GLOBAL.VLDO = 'S' THEN UP_VLDAR_RGSTRO_SNSTRO; END IF;    -- WHEN-NEW-RECORD-INSTANCE
```

```plsql
-- VSN_FCHA_DSDE (7676) y VSN_FCHA_HSTA (7709) — WHEN-VALIDATE-ITEM
DECLARE EXISTE NUMBER;
BEGIN
  IF :VSN_FCHA_DSDE IS NOT NULL THEN
    SELECT COUNT(8) INTO EXISTE FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'S';
    IF NVL(EXISTE,0) > 0 THEN
      IF :VSN_FCHA_DSDE != :DVA_FCHA_MRA THEN
        MOSTRAR_MENSAJE('La fecha desde no puede ser diferente a la fecha mora','E',TRUE);
      END IF;
    ELSE
      IF :VSN_FCHA_DSDE > trunc(SYSDATE) THEN
        MOSTRAR_MENSAJE('La fecha desde no puede ser mayor a la fecha actual','E',TRUE);
      END IF;
    END IF;
  END IF;
END;

DECLARE EXISTE NUMBER;
BEGIN
  IF :VSN_FCHA_HSTA IS NOT NULL THEN
    SELECT COUNT(8) INTO EXISTE FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'S';
    IF NVL(EXISTE,0) > 0 THEN
      IF :VSN_FCHA_HSTA > ADD_MONTHS(:DVA_FCHA_MRA,:VSN_PRDOS)-1 THEN
        MOSTRAR_MENSAJE('La fecha hasta no puede ser mayor a la mora mas los periodos','E',TRUE);
      END IF;
    ELSE
      IF :VSN_FCHA_HSTA > TRUNC(SYSDATE) THEN
        MOSTRAR_MENSAJE('La fecha hasta no puede ser mayor a la fecha actual','E',TRUE);
      END IF;
    END IF;
    IF :VSN_FCHA_HSTA < :VSN_FCHA_DSDE THEN
      MOSTRAR_MENSAJE('La fecha hasta no puede ser menor a la fecha desde','E',TRUE);
    END IF;
  END IF;
END;
```

```plsql
-- VSN.PRE-INSERT (7020) — propagación de claves y estados
DECLARE VALOR VARCHAR2(4);
BEGIN
/* SI ES UN CONCEPTO DE RECUPERACION MENSUAL DEBE TENER VALOR CONSTITUIDO PARA QUE EL PROCESO DE CIERRE SUME MENSUAL ESTOS CONCEPTOS */
IF :VPR_TPO_VLOR = 'R' THEN
  BEGIN
    SELECT VPR_VLOR_BSE INTO VALOR FROM VLRES_PRDCTO WHERE VPR_VLOR_BSE = :VSN_CNCPTO_VLOR;
    :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN MOSTRAR_MENSAJE('ERROR AL CAPTURAR EL CONCEPTO','E',FALSE);
  END;
END IF;
 :VSN_CDGO_AMPRO  := :AMS_CDGO_AMPRO;
 :VSN_RAM_CDGO    := :AMS_RAM_CDGO;
 :VSN_NMRO_SNSTRO := :AMS_NMRO_SNSTRO;
 :VSN_LQDCION     := '02';
 :VSN_FCHA_RPRTE  := :SNA.SNA_FCHA_AVSO;
 :VSN_ESTDO       := '02';
 :VSN_USRIO       := :parameter.p_codigo_usuario;
-- :VSN_FCHA_MDFCCION :=SYSDATE;   (comentado)
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE); END IF;
 END IF;
END;

-- VSN.PRE-UPDATE (6374)
 IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN   -- aumento: se borra el aumento y queda solo el valor inicial
   :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
   :VSN.VSN_VLOR_AVSDO   := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
 END IF;
IF :VPR_TPO_VLOR = 'R' THEN
  :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS;
END IF;
```

**Variables locales:** `VSN_CNCPTO_VLOR` WVI: `EXISTE NUMBER`, `EXISTE_P NUMBER`; `VSN_FCHA_DSDE/HSTA` WVI: `EXISTE NUMBER`; `VSN.PRE-INSERT`: `VALOR VARCHAR2(4)`.

**Inconsistencias / gotchas de F11:**

1. **Comentario heredado incorrecto:** `VSN_PRDOS` (línea 7240) conserva `ITEM NAME VSN_VLOR` / "Valor del siniestro" aunque representa los **períodos**; igual `DRV_VLOR_AVSDO` (7335).
2. **`EXISTE` posiblemente NULL (RN-084):** `EXISTE` solo se asigna si `EXISTE_P = 0`; si la póliza **sí** tiene póliza SIMON, `EXISTE` queda `NULL` y el chequeo de desempleo `NVL(EXISTE,0) > 0` nunca dispara, aunque `MARCA_POLIZA = 'D'`.
3. `RN-084`: la lógica exige simultáneamente que la póliza sea no-SIMON, por lo que en la práctica el bloqueo por desempleo sólo se aplica a pólizas sin SIMON.
4. Mensajes de tipo error (`'E'`) con `TRUE` abortan; el aviso de retiro (RN-086) es informativo (`'I'`, `FALSE`).
5. El `SELECT` de `VSN.PRE-INSERT` filtra `VPR_VLOR_BSE = :VSN_CNCPTO_VLOR` (compara el concepto **base** con el concepto digitado) y asigna el valor constituido sin usar `VALOR`; la variable `VALOR` se declara y solo sirve de destino del `SELECT`.
6. En `WHEN-VALIDATE-ITEM` de `VSN_PRDOS` hay un `ELSE` comentado con `MOSTRAR_MENSAJE('Si desea cambiar los períodos al canon…')`: regla antigua deshabilitada.

---


<!-- doc L5664-L6073 -->
### F12. Desfase y Recuperación de Meses (`CALCULAR_DESFASE`, `INSERTAR_RECUPERACION`)

#### Descripción

Cuando la fecha de mora es muy antigua (más de 2 períodos mensuales atrás), solo se indemnizan **2 períodos**; los períodos restantes ("desfase") no se pagan sino que se registran como **valor de recuperación** (conceptos `RE01` para el canon `'01'` y `RE02` para la cuota `'02'`, amparo `'01'`, tipo de liquidación `'02'`) para su cobro posterior al inquilino. Los ítems `DVA_DIAS_DSFSE` / `DVA_VLOR_DSFSE` (validación de ítem documentada en **F12**) capturan días y valor del desfase; esta funcionalidad documenta las dos unidades que **persisten** la recuperación:

- `INSERTAR_RECUPERACION(DIAS, VALOR)` (línea 13530): se ejecuta en `AMS` `POST-INSERT` si `GLOBAL.INSERTAR_RECUPERACION = 'S'` (la bandera la activa `PR_BUSCAR_RSGOS_VGNTES` en el flujo de retiro con más de 1 período; ver F10). Actualiza o inserta el concepto `RE01` en `VLRES_SNSTROS`.
- `CALCULAR_DESFASE` (línea 14747): se ejecuta desde `DVA_DIAS_DSFSE` WVI cuando cambian los días (registro `CHANGED` y `ANT_DIAS_DSFSE != DVA_DIAS_DSFSE`) y desde `VSN` `POST-INSERT` (si `DVA_VLOR_DSFSE != 0`). Recalcula **ambos** conceptos (`RE01`/`RE02`) desde `RSGOS_VGNTES_AVLOR` y actualiza/inserta también en `VLRES_DDAS` (Mantis 67821).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["DVA_DIAS_DSFSE cambia o VSN POST-INSERT con DVA_VLOR_DSFSE distinto de 0"] --> B["CALCULAR_DESFASE"]
    B --> C["Cursor: RSGOS_VGNTES_AVLOR conceptos 01 y 02, amparo 01, REC = RE01 o RE02"]
    C --> D["V_VALOR = DVA_DIAS_DSFSE / 30 x RVL_VLOR"]
    D --> E["UPDATE VLRES_SNSTROS concepto REC"]
    E --> F{"SQL%NOTFOUND?"}
    F -->|"Si"| G["INSERT VLRES_SNSTROS: LQDCION 02, ESTDO 02, CNSTTDO 0"]
    F -->|"No"| H["Acumula en AMS_VLOR_AVSDO, SNA_VLOR_AVSDO, SUM_SNA_VLOR_AVSDO"]
    G --> H
    H --> I["UPDATE VLRES_DDAS concepto REC (Mantis 67821)"]
    I --> J{"SQL%NOTFOUND?"}
    J -->|"Si"| K["INSERT VLRES_DDAS origen G"]
    J -->|"No"| C
    K --> C
```

#### Campos Involucrados

| Bloque | Ítem | Uso |
|--------|------|-----|
| DVA | `DVA_DIAS_DSFSE`, `DVA_VLOR_DSFSE`, `ANT_DIAS_DSFSE` | Días y valor del desfase; valor anterior para detectar cambio |
| AMS / SNA / DVA | `AMS_VLOR_AVSDO`, `SNA_VLOR_AVSDO`, `SUM_SNA_VLOR_AVSDO` | Acumulados que suman el valor de recuperación |
| SNA | `SNA_NMRO_SNSTRO`, `SNA_RAM_CDGO`, `SNA_NMRO_ITEM`, `SNA_FCHA_SNSTRO` | Clave de las filas escritas |
| GLOBAL | `INSERTAR_RECUPERACION` | Bandera de `INSERTAR_RECUPERACION` |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-200 | Cálculo condicional | El valor de recuperación de cada concepto es `(DVA_DIAS_DSFSE/30) × RVL_VLOR` (valor asegurado del concepto) y los períodos `VSN_PRDOS = DVA_DIAS_DSFSE/30` | `V_VALOR := (:DVA_DIAS_DSFSE/30) * (P_VLRES_SNSTRO.RVL_VLOR)` | — |
| RN-201 | Cálculo condicional | Mapeo de concepto asegurado → concepto de recuperación: `'01'`→`'RE01'`, `'02'`→`'RE02'` | `DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02')` | — |
| RN-202 | Integridad | Si el concepto de recuperación ya existe se actualiza, si no se inserta con `VSN_LQDCION='02'`, `VSN_ESTDO='02'`, `VSN_VLOR_CNSTTDO=0`, `VSN_FCHA_RPRTE=SYSDATE` | `UPDATE … WHERE VSN_CNCPTO_VLOR = REC … ; IF SQL%NOTFOUND THEN INSERT` | "No se pudo actualizar el valor por recuperación. " / "No se pudo ingresar el valor por recuperación." (`E`, raise TRUE) |
| RN-203 | Integridad | La recuperación debe quedar también en `VLRES_DDAS` para que el recibo la despliegue (Mantis 67821 GGM 18/10/2018) | `UPDATE VLRES_DDAS … ; IF SQL%NOTFOUND THEN INSERT INTO VLRES_DDAS (…)` | "No se pudo actualizar el valor por recuperación EN VLRES_DDAS." / "…en vlres_ddas" |
| RN-204 | Integridad | `INSERTAR_RECUPERACION` genera el consecutivo del siniestro si aún no existe | `IF :SNA_NMRO_SNSTRO IS NULL THEN ACT_CONSEC` | "Error en el consecutivo del siniestro.." (`E`, raise TRUE) |

#### Operaciones de Base de Datos

| Operación | Tabla | Detalle |
|-----------|-------|---------|
| SELECT | `RSGOS_VGNTES_AVLOR` | Conceptos `'01'`,`'02'` del amparo `'01'` y ramo del aviso |
| UPDATE / INSERT | `VLRES_SNSTROS` | Concepto `RE01`/`RE02`, amparo `'01'` |
| UPDATE / INSERT | `VLRES_DDAS` | Sólo `CALCULAR_DESFASE`; origen `'G'`, `VLD_NMRO_PGOS=0` |

#### Código real — `INSERTAR_RECUPERACION` (13530)

```plsql
PROCEDURE INSERTAR_RECUPERACION (DIAS NUMBER, VALOR NUMBER) IS
BEGIN
  IF :SNA_NMRO_SNSTRO IS NULL THEN
    ACT_CONSEC;
  END IF;
  BEGIN
    UPDATE VLRES_SNSTROS
       SET VSN_VLOR_AVSDO    = VALOR,
           VSN_PRDOS         = ROUND(DIAS/30),
           VSN_USRIO         = :PARAMETER.P_CODIGO_USUARIO,
           VSN_FCHA_MDFCCION = SYSDATE
     WHERE VSN_CNCPTO_VLOR   = 'RE01'
       AND VSN_NMRO_SNSTRO   = :SNA_NMRO_SNSTRO
       AND VSN_CDGO_AMPRO    = '01'
       AND VSN_RAM_CDGO      = :SNA_RAM_CDGO;
  EXCEPTION
    WHEN OTHERS THEN 
      MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación.','E',TRUE); 
  END;
  IF SQL%NOTFOUND THEN
    BEGIN 
      INSERT INTO VLRES_SNSTROS
              (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
               VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
               VSN_FCHA_MDFCCION,VSN_PRDOS)
        VALUES('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
               VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,(DIAS/30));
      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.'||SQLERRM,'E',TRUE);
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.'||SQLERRM,'E',TRUE);
    END;
  END IF;
END;
```

#### Código real — `CALCULAR_DESFASE` (14747)

```plsql
PROCEDURE CALCULAR_DESFASE IS
  CURSOR C_VLRES_SNSTRO IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR, DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02') REC
      FROM RSGOS_VGNTES_AVLOR 
     WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD 
       AND RVL_CNCPTO_VLOR IN ('01','02')
       AND RVL_CDGO_AMPRO  = '01'
       AND RVL_RAM_CDGO    = :SNA_RAM_CDGO;
  P_VLRES_SNSTRO   C_VLRES_SNSTRO%ROWTYPE;
  V_VALOR NUMBER;
BEGIN
  OPEN C_VLRES_SNSTRO;
  LOOP
    FETCH C_VLRES_SNSTRO INTO P_VLRES_SNSTRO;
    IF C_VLRES_SNSTRO%NOTFOUND THEN EXIT;
    ELSE
      V_VALOR := (:DVA_DIAS_DSFSE/30) * (P_VLRES_SNSTRO.RVL_VLOR);
      BEGIN
        UPDATE VLRES_SNSTROS
           SET VSN_VLOR_AVSDO = V_VALOR, VSN_PRDOS = :DVA_DIAS_DSFSE/30,
               VSN_USRIO = :PARAMETER.P_CODIGO_USUARIO, VSN_FCHA_MDFCCION = SYSDATE
         WHERE VSN_CNCPTO_VLOR = P_VLRES_SNSTRO.REC AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
           AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO;
      EXCEPTION
        WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación. '||SQLERRM,'E',TRUE); 
      END;
      IF SQL%NOTFOUND THEN
        BEGIN 
          INSERT INTO VLRES_SNSTROS
          (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
           VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,VSN_FCHA_MDFCCION,VSN_PRDOS)
          VALUES(P_VLRES_SNSTRO.REC,:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
                 V_VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,(:DVA_DIAS_DSFSE/30));
          IF SQL%NOTFOUND THEN
            MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.'||SQLERRM,'E',TRUE);
          END IF;
        EXCEPTION
          WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
        END;
      END IF;
      :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + V_VALOR;
      :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + V_VALOR;
      :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + V_VALOR;
    END IF;
    --- mantis 67821 GGM. 18/10/2018 TIENE QUE INSERTAR EN LA TABLA VLRES_DDAS PARA CUANDO INGRESEN EL RECIBO
    --- EL SISTEMA LAS DESPLIEGUE
    BEGIN
      UPDATE VLRES_DDAS
         SET VLD_VLOR_CNSTTDO = V_VALOR, VLD_USRIO = :PARAMETER.P_CODIGO_USUARIO, VLD_FCHA_MDFCCION = SYSDATE
       WHERE VLD_CNCPTO_VLOR = P_VLRES_SNSTRO.REC AND VLD_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VLD_CDGO_AMPRO = '01';
    EXCEPTION
      WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación EN VLRES_DDAS.  ','E',TRUE); 
    END;
    IF SQL%NOTFOUND THEN
      BEGIN 
        INSERT INTO VLRES_DDAS
          (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO, 
           VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION, VLD_ORGEN, VLD_NMRO_PGOS)
        VALUES(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_RAM_CDGO,P_VLRES_SNSTRO.REC,:SNA_NMRO_SNSTRO,'01',0,V_VALOR,
               0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,'G',0);
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación. en vlres_ddas  '||SQLERRM,'E',TRUE);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación. en vlres_ddas  '||SQLERRM,'E',TRUE);
      END;
    END IF; 
  END LOOP;
  CLOSE C_VLRES_SNSTRO;
END;
```

| # | Aspecto | `INSERTAR_RECUPERACION` | `CALCULAR_DESFASE` |
|---|---------|------------------------|--------------------|
| 1 | Parámetros | `DIAS NUMBER`, `VALOR NUMBER` | ninguno (usa `:DVA_DIAS_DSFSE`) |
| 2 | Conceptos | sólo `RE01` | `RE01` y `RE02` (según el cursor) |
| 3 | Períodos | `ROUND(DIAS/30)` en el UPDATE, `DIAS/30` en el INSERT | `DIAS/30` en ambos |
| 4 | `VLRES_DDAS` | no | sí (Mantis 67821) |
| 5 | Acumulados | no | suma a `AMS_`/`SNA_`/`SUM_SNA_VLOR_AVSDO` |

**Gotchas de F12:**

1. **`SQL%NOTFOUND` tras `BEGIN … EXCEPTION … END`:** ambas unidades evalúan `SQL%NOTFOUND` después del bloque con `UPDATE`; funciona porque el `UPDATE` es la última sentencia, pero si el `UPDATE` falla con excepción, `MOSTRAR_MENSAJE(...,TRUE)` levanta `FORM_TRIGGER_FAILURE` antes.
2. **Incoherencia de redondeo:** `INSERTAR_RECUPERACION` usa `ROUND(DIAS/30)` en el `UPDATE` y `(DIAS/30)` sin redondeo en el `INSERT`.
3. **`UPDATE VLRES_DDAS` sin `VLD_NMRO_SLCTUD` ni `VLD_FCHA_MRA` en el `WHERE`** (sólo concepto, siniestro y amparo): depende de que `VLD_NMRO_SNSTRO` sea único.
4. **Acumulados en bucle:** los acumulados `AMS_/SNA_VLOR_AVSDO` se suman una vez por cada iteración (dos conceptos → suma ambos), incluso si se recalcula más de una vez el mismo desfase (cada llamada vuelve a sumar al acumulado vigente).
5. **Cursor con `IN ('01','02')` sobre riesgo vigente:** si el siniestro es de un riesgo retirado (sin fila en `RSGOS_VGNTES_AVLOR`) el cursor no devuelve filas y no se calcula nada.

#### Detalle: Desfase de Meses y Valor de Recuperación — `DVA_DIAS_DSFSE` / `DVA_VLOR_DSFSE`


##### Descripción

El **desfase** son los meses que el inquilino adeuda "de más" (recuperación de meses). Al cambiar `DVA_DIAS_DSFSE` (nombre histórico: "días", pero el comentario de columna indica **meses** de desfase) se calcula `DVA_VLOR_DSFSE = (DVA_DIAS_DSFSE/30) * (canon asegurado + cuota asegurada)` usando `F_VALORES_ASEGURADOS` con los conceptos `'01'` (canon) y `'02'` (cuota). Si el registro es modificado y el valor cambió, `CALCULAR_DESFASE` crea o actualiza los conceptos de recuperación **`RE01`** (canon) y **`RE02`** (cuota) en `VLRES_SNSTROS` y `VLRES_DDAS`, y acumula el valor en `AMS_VLOR_AVSDO`, `SNA_VLOR_AVSDO` y `SUM_SNA_VLOR_AVSDO`. Si el usuario edita directamente `DVA_VLOR_DSFSE`, su `WHEN-VALIDATE-ITEM` hace el upsert solo de `RE01`.

##### Diagrama de Flujo

```mermaid
flowchart TD
    A["DVA_DIAS_DSFSE PRE-TEXT-ITEM: ANT_DIAS_DSFSE"] --> B["DVA_DIAS_DSFSE WHEN-VALIDATE-ITEM"]
    B --> C["F_VALORES_ASEGURADOS concepto 01 (canon) y 02 (cuota)"]
    C --> D["DVA_VLOR_DSFSE = DIAS/30 * canon + cuota"]
    D --> E{"RECORD_STATUS CHANGED y ANT_DIAS_DSFSE distinto de DVA_DIAS_DSFSE?"}
    E -->|"Si"| F["CALCULAR_DESFASE"]
    F --> G["Cursor RSGOS_VGNTES_AVLOR conceptos 01 y 02, amparo 01"]
    G --> H["UPDATE VLRES_SNSTROS RE01/RE02; si SQL NOTFOUND INSERT"]
    H --> I["UPDATE VLRES_DDAS; si SQL NOTFOUND INSERT"]
    I --> J["Acumula AMS_VLOR_AVSDO, SNA_VLOR_AVSDO, SUM_SNA_VLOR_AVSDO"]
    K["DVA_VLOR_DSFSE WHEN-VALIDATE-ITEM"] --> L{"CHANGED y ANT_VLOR_DSFSE distinto?"}
    L -->|"Si"| M{"Existe RSGOS_VGNTES_AVLOR 01/01?"}
    M -->|"Si"| N["UPDATE VLRES_SNSTROS RE01; si NOTFOUND INSERT; ajusta acumulados"]
    M -->|"No"| O["El Siniestro No Tiene el Valor Avisado para el Amparo Basico; DVA_DIAS_DSFSE = ANT_DIAS_DSFSE"]
```

##### Campos Involucrados

| Bloque | Ítem | Tipo | Descripción |
|--------|------|------|-------------|
| DVA | `DVA_DIAS_DSFSE` | Number(5), Initial `0`, Required | "Numero de meses de desfase. Meses a cobrar por recuperaciones." |
| DVA | `DVA_VLOR_DSFSE` | Number(23), Initial `.00`, `999,999,999,999.99` | "Valor de desfase. Valor a cobrar por concepto de recuperacion." |
| DVA | `ANT_DIAS_DSFSE`, `ANT_VLOR_DSFSE` | No DB | Valores previos (`PRE-TEXT-ITEM`) |
| AMS / SNA / DVA | `AMS_VLOR_AVSDO`, `SNA_VLOR_AVSDO`, `SUM_SNA_VLOR_AVSDO` | Number | Acumulados por nivel |

##### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición | Mensaje |
|----|-----------|-------------|-----------|---------|
| RN-076 | Cálculo condicional | `DVA_VLOR_DSFSE = (DVA_DIAS_DSFSE/30) * (F_VALORES_ASEGURADOS(...,'01') + F_VALORES_ASEGURADOS(...,'02'))` | WVI de `DVA_DIAS_DSFSE` | — |
| RN-077 | Cálculo condicional | Solo si el registro está `CHANGED` y cambió el desfase se recalculan los conceptos de recuperación | `:SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_DIAS_DSFSE!=:DVA_DIAS_DSFSE` | — |
| RN-078 | Precondición | El siniestro debe tener valor avisado del amparo básico en `RSGOS_VGNTES_AVLOR` (`RVL_CNCPTO_VLOR='01'`, `RVL_CDGO_AMPRO='01'`) para registrar la recuperación manual | cursor `C_VLRES_SNSTRO%FOUND` | "El Siniestro No Tiene el Valor Avisado para el Amparo Basico" (`I`; revierte `DVA_DIAS_DSFSE := ANT_DIAS_DSFSE`) |
| RN-079 | Cálculo condicional | Los conceptos de recuperación por desfase son `RE01` (canon) y `RE02` (cuota), con `VSN_LQDCION='02'`, `VSN_ESTDO='02'`, valor constituido `0`, `VSN_PRDOS = DVA_DIAS_DSFSE/30` | `DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02')` | "No se pudo actualizar/ingresar el valor por recuperación." |
| RN-080 | Integridad | Mantis 67821 (GGM 18/10/2018): el desfase también se refleja en `VLRES_DDAS` (origen `'G'`) para que el recibo de caja lo despliegue | `CALCULAR_DESFASE` | "No se pudo actualizar el valor por recuperación EN VLRES_DDAS." |

##### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `RSGOS_VGNTES_AVLOR` | SELECT | Cursor de valores asegurados por concepto `'01'`/`'02'`, `RVL_CDGO_AMPRO='01'`, `RVL_RAM_CDGO = :SNA_RAM_CDGO` |
| `VLRES_SNSTROS` | UPDATE / INSERT | Conceptos `RE01`/`RE02` del siniestro |
| `VLRES_DDAS` | UPDATE / INSERT | Mantis 67821: `VLD_VLOR_CNSTTDO = V_VALOR`, `VLD_ORGEN = 'G'`, `VLD_NMRO_PGOS = 0` |

##### Integraciones

`F_VALORES_ASEGURADOS(solicitud, plza, '01', ramo, concepto, OUT aseg) RETURN NUMBER` — **código fuente no visible**. `INSERTAR_RECUPERACION(dias, valor)` se invoca desde `AMS.POST-INSERT` cuando `GLOBAL.INSERTAR_RECUPERACION = 'S'` (F12).

##### Triggers y Procedimientos Participantes

```plsql
-- DVA_DIAS_DSFSE: PRE-TEXT-ITEM (2790) y WHEN-VALIDATE-ITEM (2795)
:ANT_DIAS_DSFSE := :DVA_DIAS_DSFSE;

DECLARE
  VALOR_CANON NUMBER;  VALOR_CUOTA NUMBER;  ASEG VARCHAR2(2);
BEGIN
  VALOR_CANON := F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'01',ASEG);
  VALOR_CUOTA := F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'02',ASEG);
  :DVA_VLOR_DSFSE := (:DVA_DIAS_DSFSE/30) * (VALOR_CANON + VALOR_CUOTA);
  IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_DIAS_DSFSE!=:DVA_DIAS_DSFSE THEN
    CALCULAR_DESFASE;
  END IF;
END;
```

```plsql
-- DVA_VLOR_DSFSE.WHEN-VALIDATE-ITEM (línea 2851) — idéntico en SNA_POLIZA_SIMON.WHEN-VALIDATE-ITEM (5368)
IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_DSFSE!=:DVA_VLOR_DSFSE THEN
   DECLARE CURSOR C_VLRES_SNSTRO IS
           SELECT RVL_VLOR
             FROM RSGOS_VGNTES_AVLOR
            WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD
              AND RVL_CNCPTO_VLOR = '01'
              AND RVL_CDGO_AMPRO  = '01'
              AND RVL_RAM_CDGO    = :SNA_RAM_CDGO;
   P_VLRES_SNSTRO   C_VLRES_SNSTRO%ROWTYPE;
   BEGIN
      OPEN C_VLRES_SNSTRO;
      FETCH C_VLRES_SNSTRO INTO P_VLRES_SNSTRO;
      IF C_VLRES_SNSTRO%FOUND THEN
        BEGIN
        UPDATE VLRES_SNSTROS
           SET VSN_VLOR_AVSDO    = :DVA_VLOR_DSFSE,
               VSN_PRDOS         = :DVA_DIAS_DSFSE/30,
               VSN_USRIO         = :PARAMETER.P_CODIGO_USUARIO,
               VSN_FCHA_MDFCCION = SYSDATE
         WHERE VSN_CNCPTO_VLOR   = 'RE01'
           AND VSN_NMRO_SNSTRO   = :SNA_NMRO_SNSTRO
           AND VSN_CDGO_AMPRO    = '01'
           AND VSN_RAM_CDGO      = :SNA_RAM_CDGO;
        EXCEPTION
          WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación.','E',TRUE);
        END;
        IF SQL%NOTFOUND THEN
          BEGIN
           INSERT INTO VLRES_SNSTROS
           (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
           VALUES('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
                  :DVA_VLOR_DSFSE,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,
                  SYSDATE,(:DVA_DIAS_DSFSE/30));
           IF SQL%NOTFOUND THEN
             MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
           ELSE
            IF :ANT_DIAS_DSFSE = 0 THEN
             :AMS_VLOR_AVSDO     := :AMS_VLOR_AVSDO + :DVA_VLOR_DSFSE;
             :SNA_VLOR_AVSDO     := :SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
            ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE THEN   -- <== comparación días vs. valor (inconsistencia evidente)
             :AMS_VLOR_AVSDO     := :AMS_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) * :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SNA_VLOR_AVSDO     := :SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) * :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) * :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
            END IF;
           END IF;
          EXCEPTION
            WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
          END;
        ELSE
          -- UPDATE exitoso: mismo ajuste de acumulados (misma comparación ANT_DIAS_DSFSE != DVA_VLOR_DSFSE)
          IF :ANT_DIAS_DSFSE = 0 THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + :DVA_VLOR_DSFSE; ...
          ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) * :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE; ...
          END IF;
        END IF;
      ELSE
         MOSTRAR_MENSAJE('El Siniestro No Tiene el Valor Avisado para el Amparo Basico ', 'I',FALSE);
         :DVA_DIAS_DSFSE := :ANT_DIAS_DSFSE;
      END IF;
   END;
END IF;
```

```plsql
-- CALCULAR_DESFASE (línea 14747)
PROCEDURE CALCULAR_DESFASE IS
     CURSOR C_VLRES_SNSTRO IS
           SELECT RVL_CNCPTO_VLOR, RVL_VLOR, DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02') REC
             FROM RSGOS_VGNTES_AVLOR
            WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD
              AND RVL_CNCPTO_VLOR IN ('01','02')
              AND RVL_CDGO_AMPRO  = '01'
              AND RVL_RAM_CDGO    = :SNA_RAM_CDGO;
   P_VLRES_SNSTRO   C_VLRES_SNSTRO%ROWTYPE;
   V_VALOR NUMBER;
BEGIN
    OPEN C_VLRES_SNSTRO;
    LOOP
      FETCH C_VLRES_SNSTRO INTO P_VLRES_SNSTRO;
      IF C_VLRES_SNSTRO%NOTFOUND THEN EXIT;
      ELSE
        V_VALOR := (:DVA_DIAS_DSFSE/30) * (P_VLRES_SNSTRO.RVL_VLOR);
        BEGIN
          UPDATE VLRES_SNSTROS
             SET VSN_VLOR_AVSDO = V_VALOR, VSN_PRDOS = :DVA_DIAS_DSFSE/30,
                 VSN_USRIO = :PARAMETER.P_CODIGO_USUARIO, VSN_FCHA_MDFCCION = SYSDATE
           WHERE VSN_CNCPTO_VLOR = P_VLRES_SNSTRO.REC AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
             AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO;
        EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación. '||SQLERRM,'E',TRUE);
        END;
        IF SQL%NOTFOUND THEN
          BEGIN
           INSERT INTO VLRES_SNSTROS
           (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,VSN_FCHA_MDFCCION,VSN_PRDOS)
           VALUES(P_VLRES_SNSTRO.REC,:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
                  V_VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,(:DVA_DIAS_DSFSE/30));
           IF SQL%NOTFOUND THEN MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.'||SQLERRM,'E',TRUE); END IF;
          EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
          END;
        END IF;
        :AMS_VLOR_AVSDO     := :AMS_VLOR_AVSDO + V_VALOR;
        :SNA_VLOR_AVSDO     := :SNA_VLOR_AVSDO + V_VALOR;
        :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + V_VALOR;
      END IF;

      --- mantis 67821 GGM. 18/10/2018: insertar en VLRES_DDAS para que el recibo despliegue el desfase
      BEGIN
        UPDATE VLRES_DDAS
           SET VLD_VLOR_CNSTTDO = V_VALOR, VLD_USRIO = :PARAMETER.P_CODIGO_USUARIO, VLD_FCHA_MDFCCION = SYSDATE
         WHERE VLD_CNCPTO_VLOR = P_VLRES_SNSTRO.REC AND VLD_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VLD_CDGO_AMPRO = '01';
      EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación EN VLRES_DDAS.  ','E',TRUE);
      END;
      IF SQL%NOTFOUND THEN
        BEGIN
          INSERT INTO VLRES_DDAS
            (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO,
             VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION, VLD_ORGEN, VLD_NMRO_PGOS)
          VALUES(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_RAM_CDGO,P_VLRES_SNSTRO.REC,:SNA_NMRO_SNSTRO,'01',0,V_VALOR,
                 0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,'G',0);
          IF SQL%NOTFOUND THEN MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación. en vlres_ddas  '||SQLERRM,'E',TRUE); END IF;
        EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación. en vlres_ddas  '||SQLERRM,'E',TRUE);
        END;
      END IF;
    END LOOP;
    CLOSE C_VLRES_SNSTRO;
END;
```

**Variables locales:** `DVA_DIAS_DSFSE` WVI: `VALOR_CANON NUMBER`, `VALOR_CUOTA NUMBER`, `ASEG VARCHAR2(2)` (OUT); `DVA_VLOR_DSFSE` WVI: cursor `C_VLRES_SNSTRO`, `P_VLRES_SNSTRO C_VLRES_SNSTRO%ROWTYPE`; `CALCULAR_DESFASE`: `V_VALOR NUMBER`, cursor con `REC`.

**Inconsistencias / gotchas de F12:**

1. **Inconsistencia evidente en el código:** `ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE` compara **días contra valor**; debería ser `:ANT_VLOR_DSFSE != :DVA_VLOR_DSFSE` (o `:ANT_DIAS_DSFSE != :DVA_DIAS_DSFSE`). Aparece 4 veces: dos en `DVA_VLOR_DSFSE` y dos en `SNA_POLIZA_SIMON` (rama INSERT y rama UPDATE de cada trigger). En la práctica casi siempre es verdadero, por lo que el ajuste de acumulados se ejecuta aunque no hubiera cambio.
2. **Doble procesamiento:** `DVA_DIAS_DSFSE` (vía `CALCULAR_DESFASE`, que suma `V_VALOR` a los acumulados **sin restar** el valor previo) y luego `DVA_VLOR_DSFSE` (que sí resta `ANT_*`) pueden ejecutarse en la misma edición y duplicar el efecto sobre `AMS_VLOR_AVSDO`/`SNA_VLOR_AVSDO`/`SUM_SNA_VLOR_AVSDO`.
3. `CALCULAR_DESFASE`: tras el `UPDATE` de `VLRES_DDAS` se evalúa `SQL%NOTFOUND` fuera del sub-bloque; funciona porque `SQL%` conserva el estado del último comando, pero un cambio de código intermedio lo rompería. Además `V_VALOR` se arrastra de la fila anterior si el `FETCH` ya no devuelve datos (no ocurre porque se sale por `EXIT`).
4. **Comentario heredado:** `SNA_POLIZA_SIMON` (ver F5 gotcha 1) ejecuta esta lógica de recuperación al validarse; su `Maximum Length` es 23, `Required = No`.
5. El nombre `DVA_DIAS_DSFSE` ("días") contradice el comentario de columna ("meses de desfase"); se divide por 30 (`/30`), lo que sugiere que el valor es en **días** y `VSN_PRDOS` en meses.
6. `MOSTRAR_MENSAJE` con salto de línea literal en "El Siniestro No Tiene el Valor Avisado para el \n Amparo Basico".

---

