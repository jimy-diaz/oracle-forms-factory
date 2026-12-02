<!-- doc L3470-L3830 -->
### F9. Registro y Validación de Amparos (AMS — `AMPROS_SNSTROS`)

#### Descripción

El bloque `AMS` (tabla `AMPROS_SNSTROS`, hijo de `SNA` por `AMS.AMS_NMRO_SNSTRO = SNA.SNA_NMRO_SNSTRO AND AMS.AMS_RAM_CDGO = SNA.SNA_RAM_CDGO`) registra los **amparos afectados** por el aviso de siniestro. El amparo básico (`'01'`) se genera automáticamente por `PR_BUSCAR_RSGOS_VGNTES` (F10); los adicionales (`'02'`–`'05'`) los digita el usuario. En el alta (`PRE-INSERT`) el bloque hereda del aviso padre la clave completa (ramo, ítem, fecha de mora, número de siniestro, causa, certificado), fija el estado `'02'` y bloquea el alta si el siniestro está reportado en doble. La validación del código de amparo (`AMS_CDGO_AMPRO` WVI, `GLOBAL.ADICIONALES`, `PR_TIPO_DE_PRIMA`) ya está documentada en **F9**.

Propiedades del bloque (leídas del `.fmt`): `Navigation Style = Change Data Block`, `Query Array Size = 3`, `Number of Records Buffered = 3`, `Insert/Update/Delete/Query Allowed = Yes`, `Query Data Source = AMPROS_SNSTROS`. `TABLE USAGES`: `AMS_NMRO_SNSTRO`, `AMS_RAM_CDGO`, `AMS_NMRO_PLZA`, `AMS_NMRO_CRTFCDO`, `AMS_CDGO_CAUSA`, `AMS_NMRO_ITEM`, `AMS_USRIO`, `AMS_FCHA_MDFCCION`, `AMS_CLSE_PLZA`, `AMS_FCHA_MRA` son sólo `INS`; `AMS_CDGO_AMPRO` `SEL INS`; `AMS_VLOR_AVSDO`, `AMS_VLOR_CNSTTDO`, `AMS_ESTDO` `SEL INS UPD`; `AMS_VLOR_PGDO` sin uso declarado. Lookup: `AMPROS_PRDCTO` (`APR_RAM_CDGO`, `APR_CDGO_AMPRO`, `APR_TPO_AMPRO`, `APR_DSCRPCION`).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Alta de registro AMS"] --> B["PRE-INSERT AMS"]
    B --> C["Hereda clave de SNA: ramo, item, fecha mora, siniestro, certificado"]
    C --> D{"AMS_CDGO_CAUSA nulo?"}
    D -->|"Si"| E["AMS_CDGO_CAUSA = SNA_CAUSA_SNSTRO"]
    D -->|"No"| F["Conserva causa"]
    E --> G["AMS_VLOR_PGDO = 0, AMS_ESTDO = 02, AMS_USRIO = P_CODIGO_USUARIO"]
    F --> G
    G --> H{"Form_Status distinto de QUERY y SNSTRO_DOBLE = S?"}
    H -->|"Si"| I["MOSTRAR_MENSAJE doblemente reportado - raise"]
    H -->|"No"| J["INSERT en AMPROS_SNSTROS"]
    J --> K["POST-INSERT AMS"]
    K --> L{"GLOBAL.INSERTAR_RECUPERACION = S?"}
    L -->|"Si"| M["INSERTAR_RECUPERACION DVA_DIAS_DSFSE, DVA_VLOR_DSFSE"]
    L -->|"No"| N["Fin"]
    M --> N
```

#### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Descripción |
|--------|------|------|----------|-------------|
| AMS | `AMS_NMRO_SNSTRO` | Number (DB) | No (PRE-INSERT) | Número del siniestro, copiado de `SNA_NMRO_SNSTRO` |
| AMS | `AMS_RAM_CDGO` | Char (DB) | No (PRE-INSERT) | Ramo, copiado de `SNA_RAM_CDGO` |
| AMS | `AMS_CDGO_AMPRO` | Char (DB, LOV) | Sí | Código del amparo (LOV `CGFK$AMS_DSP_APR_DSCRPCION`) |
| AMS | `AMS_NMRO_ITEM` | Number (DB) | No | Número de ítem = `SNA_NMRO_ITEM` (solicitud) |
| AMS | `AMS_FCHA_MRA` | Date (DB) | No | Fecha de mora = `SNA_FCHA_SNSTRO` |
| AMS | `AMS_CDGO_CAUSA` | Char (DB) | Sí | Causa; por defecto `SNA_CAUSA_SNSTRO` |
| AMS | `AMS_NMRO_CRTFCDO` | Number (DB) | No | Certificado = `SNA_NMRO_CRTFCDO` |
| AMS | `AMS_VLOR_AVSDO` / `AMS_VLOR_CNSTTDO` | Number (DB) | Calculado | Valor avisado / constituido del amparo |
| AMS | `AMS_VLOR_PGDO` | Number (DB) | No | Valor pagado: se fija en `0` |
| AMS | `AMS_ESTDO` / `MEAN_AMS_ESTDO` | Char / No DB | No | Estado (`'02'` en alta) y su significado (dominio `ESTADO_SINIESTRO`) |
| AMS | `AMS_USRIO` / `AMS_FCHA_MDFCCION` | Char / Date | No | Auditoría: `:parameter.p_codigo_usuario` / `SYSDATE` |
| AMS | `TAP_TPO_TSA`, `TPO_AMPRO` | Char(1), No DB, no navegables | No | Tipo de tarifa (`PR_TIPO_DE_PRIMA`) y tipo de amparo |
| AMS | `DSP_APR_DSCRPCION`, `DSP_APR_TPO_AMPRO` | No DB | No | Lookup del amparo |
| AMS | `SVE_VSN_VLOR_AVSDO`, `SVE_VSN_VLOR_CNSTTDO`, `SVE_ROWID_VSN` | No DB (ocultos) | No | Valores "salvados" de VSN para recalcular acumulados |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-081 / RN-082 | Integridad / Restricción de tipo | Existencia del amparo y prerrequisito de desocupación para `02`–`05` (documentadas en F9) | ver F9 | ver F9 |
| RN-100 | Integridad | El amparo hereda siempre la clave del aviso padre al insertar (ramo, ítem, fecha de mora, siniestro, certificado) | `:AMS_RAM_CDGO := :SNA_RAM_CDGO; :AMS_NMRO_ITEM := :SNA_NMRO_ITEM; :AMS_FCHA_MRA := :SNA_FCHA_SNSTRO; :AMS_NMRO_SNSTRO := :SNA_NMRO_SNSTRO; :AMS_NMRO_CRTFCDO := :SNA_NMRO_CRTFCDO` (`PRE-INSERT`) | — |
| RN-101 | Cálculo condicional | Si no se digitó causa del amparo se usa la causa del aviso | `IF :AMS_CDGO_CAUSA IS NULL THEN :AMS_CDGO_CAUSA := :SNA_CAUSA_SNSTRO` | — |
| RN-102 | Integridad | Estado inicial del amparo `'02'`, valor pagado `0`, usuario y fecha de auditoría | `:AMS_VLOR_PGDO := 0; :AMS_ESTDO := '02'; :AMS_USRIO := :parameter.p_codigo_usuario; IF :AMS_FCHA_MDFCCION IS NULL THEN :AMS_FCHA_MDFCCION := SYSDATE` | — |
| RN-103 | Validación de estado | No se puede insertar un amparo si el siniestro está reportado en doble (se evalúa sólo si el formulario no está en modo consulta) | `IF NOT :System.Form_Status = 'QUERY' THEN IF :SNSTRO_DOBLE = 'S'` | "El siniestro esta siendo doblemente reportado" (`E`, raise TRUE) |
| RN-104 | Integridad | No se puede borrar el registro padre `AMS` mientras exista algún concepto en `VSN` | `ON-CHECK-DELETE-MASTER`: `IF :VSN.VSN_CNCPTO_VLOR IS NOT NULL` | "Debe Borrar Primero los Conceptos " (`E`, raise TRUE) |
| RN-105 | Integridad | Si el amparo insertado generó recuperación pendiente (`GLOBAL.INSERTAR_RECUPERACION = 'S'`) se inserta el concepto de recuperación en `POST-INSERT` | `INSERTAR_RECUPERACION(:DVA_DIAS_DSFSE,:DVA_VLOR_DSFSE)` | " 2 "‖`SQLERRM` (`E`, raise TRUE) en error |
| RN-106 | Integridad | Un amparo en consulta debe existir en `AMPROS_PRDCTO` (se re-valida en cada fila consultada) | `POST-QUERY` → `CGFK$CHK_AMS_AMS_APR_FK(TRUE)` → `NO_DATA_FOUND` | "EL Codigo de Amparo no Existe" (`E`, raise TRUE) |
| RN-107 | Integridad | No se puede borrar un amparo con valores/ pagos/ deudas/ ajustes asociados (FK `VSN_AMS_FK`, `VPE_AMS_FK`, `VLD_AMS_FK`, `VAJ_AMS_FK`) | `ON-ERROR` con `server_err = 2292` y `err_code = 40510` | "No Puede borrar Amparos Siniestros mientras existan Valores Siniestros / Valores Pagos Efectuados / Valores Deudas / Valores Ajustados" |
| RN-108 | Integridad | FK `AMS_APR_FK` (código de amparo inexistente en `AMPROS_PRDCTO`) | `ON-ERROR` con `server_err = 2291` | "Error: Esta Descripcion no Existe" |
| RN-109 | Precondición | Para buscar/insertar amparos debe existir un aviso en `SNA` | `ON-ERROR` códigos `41105` / `41106` | "Error:Debe Tener un Registro de Avisos Siniestros para Buscar Amparos / Insertar Amparos" |

#### Operaciones de Base de Datos

| Operación | Tabla | Detalle |
|-----------|-------|---------|
| INSERT | `AMPROS_SNSTROS` | Generado por el framework al hacer `POST`/commit del bloque (columnas `INS` listadas arriba) |
| UPDATE | `AMPROS_SNSTROS` | Sólo `AMS_VLOR_AVSDO`, `AMS_VLOR_CNSTTDO`, `AMS_ESTDO` |
| DELETE | `AMPROS_SNSTROS` | Permitido por propiedad del bloque; restringido por RN-104 / RN-107 |
| SELECT (lookup) | `AMPROS_PRDCTO` | Record group `CGFK$AMS_DSP_APR_DSCRPCION` (`WHERE apr.apr_ram_cdgo = :ams.ams_ram_cdgo`), `CGFK$CHK_AMS_AMS_APR_FK` |
| SELECT | `TRFA_AMPROS_PRDCTO` | `PR_TIPO_DE_PRIMA` |
| SELECT (dominio) | `CG_REF_CODES` | `CGDV$CHK_CHAR_REF_CODES(curr_value, :AMS.MEAN_AMS_ESTDO, 'ESTADO_SINIESTRO')` en `POST-QUERY` |

#### Integraciones

`INSERTAR_RECUPERACION` (F12), `PR_TIPO_DE_PRIMA`, `CGFK$CHK_AMS_AMS_APR_FK` (generador), `CGDV$CHK_CHAR_REF_CODES` (generador), `MENSAJE_ERRORES` / `MENSAJE_INFORMATIVOS` (plantilla), `CGTE$CHECK_CONSTRAINT_VIO`, `CGTE$POP_ERROR_STACK`, `CGTE$STRIP_CONSTRAINT`, `CGTE$OTHER_EXCEPTIONS` (librería del generador; *código fuente no visible*).

#### Triggers y Procedimientos Participantes

**Código real — `AMS` `PRE-INSERT` (línea 5641):**

```plsql
/* CGFK$CLR_FK_ON_INS */
/* Clear foreign key columns if any optional columns are null */

 :AMS_RAM_CDGO     := :SNA_RAM_CDGO;               
 :AMS_NMRO_ITEM    := :SNA_NMRO_ITEM;                
 :AMS_FCHA_MRA     := :SNA_FCHA_SNSTRO;              
 :AMS_NMRO_SNSTRO  := :SNA_NMRO_SNSTRO;               
 IF  :AMS_CDGO_CAUSA  IS NULL THEN
  :AMS_CDGO_CAUSA :=  :SNA_CAUSA_SNSTRO;  
 END IF;               
 :AMS_NMRO_CRTFCDO  := :SNA_NMRO_CRTFCDO;          
 :AMS_VLOR_PGDO     := 0;              
 :AMS_ESTDO         := '02';              
 :AMS_USRIO         := :parameter.p_codigo_usuario;             
 IF :AMS_FCHA_MDFCCION IS NULL THEN 
    :AMS_FCHA_MDFCCION := SYSDATE;             
 END IF;
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
   	MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF;
```

**Código real — `AMS` `POST-INSERT` (5516) y `ON-CHECK-DELETE-MASTER` (5529):**

```plsql
-- POST-INSERT
BEGIN
IF :GLOBAL.INSERTAR_RECUPERACION = 'S' THEN
  INSERTAR_RECUPERACION(:DVA_DIAS_DSFSE,:DVA_VLOR_DSFSE);
END IF;
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE(' 2 '||SQLERRM,'E',TRUE);
END;

-- ON-CHECK-DELETE-MASTER
IF :VSN.VSN_CNCPTO_VLOR IS NOT NULL THEN
   MOSTRAR_MENSAJE('Debe Borrar Primero los Conceptos ','E',TRUE);
END IF;
```

**Código real — `AMS` `POST-QUERY` (5668):** dos pasos + llamada a `PR_TIPO_DE_PRIMA`:

```plsql
/* CGDV$POPULATE_MEANING */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :AMS.AMS_ESTDO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value             /* MOD: Value to be validated             */
     ,:AMS.MEAN_AMS_ESTDO    /* MOD: Domain meaning                    */
     ,'ESTADO_SINIESTRO' );  /* IN : Reference codes domain            */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :AMS.MEAN_AMS_ESTDO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
  CGFK$CHK_AMS_AMS_APR_FK(TRUE);  /* IN : Is the trigger item level? */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('EL Codigo de Amparo no Existe','E', TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
END;

PR_TIPO_DE_PRIMA;
```

**Código real — `AMS` `ON-ERROR` (5552):** trap estándar del generador (`CGTE$BLK_LEVEL_ERROR_TRAP`) con mensajes propios del bloque:

```plsql
BEGIN
  DECLARE
    err_code        CONSTANT NUMBER         := ERROR_CODE;
    err_type        CONSTANT VARCHAR2(3)    := ERROR_TYPE;
    server_err               NUMBER         := abs(DBMS_ERROR_CODE);
    server_msg               VARCHAR2(2000) := DBMS_ERROR_TEXT;
    constraint_name          VARCHAR2(61);
  BEGIN
    MENSAJE_ERRORES;
    IF (err_type = 'FRM' AND err_code IN (40506, 40508, 40509, 40510) ) THEN
      /* Remove recursive errors from the top of the stack */
      WHILE (server_err = 604) LOOP
        CGTE$POP_ERROR_STACK(server_err, server_msg);
      END LOOP;
      /* Check and report the generic constraint violations */
      IF ( CGTE$CHECK_CONSTRAINT_VIO(server_err, server_msg) ) THEN
        RAISE FORM_TRIGGER_FAILURE;
      END IF;
      constraint_name := CGTE$STRIP_CONSTRAINT(server_msg);
      /* FK - Parent key not found */
      IF (server_err = 2291) THEN
        IF (constraint_name = 'AMS_APR_FK') THEN
          message('Error: Esta Descripcion no Existe');
        ELSE
          message(server_msg);
        END IF;
        RAISE FORM_TRIGGER_FAILURE;
      END IF;
      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'VSN_AMS_FK') THEN
            MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan Valores Siniestros','E',TRUE);
          ELSIF (constraint_name = 'VPE_AMS_FK') THEN
            MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan Valores Pagos Efectuados ','E',TRUE);
          ELSIF (constraint_name = 'VLD_AMS_FK') THEN
            MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan Valores Deudas ','E',TRUE);
          ELSIF (constraint_name = 'VAJ_AMS_FK') THEN
            MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan Valores Ajustados ','E',TRUE);
          ELSE
            message(server_msg);
            RAISE FORM_TRIGGER_FAILURE;
          END IF;
        ELSIF (err_code = 40509) THEN
          message(server_msg);
          RAISE FORM_TRIGGER_FAILURE;
        END IF;
      END IF;
    END IF;
    IF (err_type = 'FRM' AND err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
        MOSTRAR_MENSAJE('Error:Debe Tener un Registro de Avisos Siniestros para Buscar Amparos','E',TRUE);
      ELSIF (err_code = 41106) THEN
        MOSTRAR_MENSAJE('Error:Debe Tener un Registro en Avisos Siniestros para Insertar Amparos','E',TRUE);
      END IF;
    END IF;
    /* If error not found, issue default message */
    message(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT);
    RAISE FORM_TRIGGER_FAILURE;
  END;
  MENSAJE_INFORMATIVOS;
END;
```

> Nota (formateo): el texto de los mensajes de `VPE_AMS_FK`/`VLD_AMS_FK`/`VAJ_AMS_FK` en el `.fmt` contiene saltos de línea embebidos; aquí se muestra aplanado.

**Triggers nulos del bloque `AMS`:** `KEY-CLRBLK` (5537), `KEY-DUPREC` (5542) y `KEY-DUP-ITEM` (5547) contienen sólo `null;` → deshabilitan limpiar bloque y duplicar registro/ítem dentro de `AMS` (a diferencia de `VSN`, que tiene sus propios triggers).

**`PR_TIPO_DE_PRIMA` (línea 10567) — código real:**

```plsql
PROCEDURE PR_TIPO_DE_PRIMA IS
BEGIN
   DECLARE CURSOR C_trfa_ampros_prdcto  IS SELECT  TAP_TPO_TSA 
           FROM  trfa_ampros_prdcto 
           WHERE TAP_CDGO_AMPRO  = :AMS_CDGO_AMPRO AND        
           TAP_RAM_CDGO          = :AMS_RAM_CDGO   AND       
           TAP_SUC_CDGO          = :parameter.p_codigo_sucursal AND       
           TAP_CIA_CDGO          = :parameter.p_codigo_compañia;
   BEGIN
     OPEN C_trfa_ampros_prdcto;  
     FETCH  C_trfa_ampros_prdcto    INTO :AMS.TAP_TPO_TSA;
     IF  C_trfa_ampros_prdcto%NOTFOUND THEN 
        MOSTRAR_MENSAJE('La Tarifa No Existe','I',FALSE);
         :AMS.TAP_TPO_TSA := 'U';
     END IF ;    
   END;
END;
```

| # | Aspecto | Detalle |
|---|---------|---------|
| 1 | Parámetros | Sin parámetros; lee `:AMS_CDGO_AMPRO`, `:AMS_RAM_CDGO`, `:parameter.p_codigo_sucursal`, `:parameter.p_codigo_compañia` |
| 2 | Salida | `:AMS.TAP_TPO_TSA`: tipo de tarifa. En `PR_VALIDA_CONCEPTO` el valor `'M'` significa **mensual** (períodos × 30 días); cualquier otro valor se trata como no mensual (1 período, 1 día). Valor `'U'` = fallback cuando no hay tarifa |
| 3 | Gotcha | El cursor `C_trfa_ampros_prdcto` **nunca se cierra** (`CLOSE` ausente) |
| 4 | Gotcha | Usa `P_CODIGO_SUCURSAL` del parámetro (valor por defecto de diseño `2501`, sobrescrito por el llamador) como `TAP_SUC_CDGO` |

**`PR_VALIDA_AMPARO` (10592):** duplicado exacto de la validación de `AMS_CDGO_AMPRO` WVI (RN-081/RN-082 + `PR_TIPO_DE_PRIMA`) empaquetado como procedimiento. Según el inventario de llamadas del `.fmt` **no tiene invocadores** → candidato a código muerto (ver Observaciones B).

**Observaciones de F9:**

1. `AMS_CDGO_CAUSA` se hereda de `SNA_CAUSA_SNSTRO` sólo cuando está nulo.
2. La LOV `CGFK$AMS_DSP_APR_DSCRPCION` ("Amparos") filtra por el ramo del amparo; no filtra por tipo de amparo, por lo que el usuario puede escoger cualquier amparo del producto (la restricción de `'02'`–`'05'` se hace sólo al validar).
3. El borrado de `AMS` se restringe por RN-104 (`ON-CHECK-DELETE-MASTER`) y por las FK de base de datos (RN-107); `AMS` no define `KEY-DELREC` propio en el `.fmt`.

#### Detalle: Amparo del Siniestro — `AMS_CDGO_AMPRO`


##### Descripción

El bloque `AMS` (`AMPROS_SNSTROS`) se alimenta con el amparo elegido (LOV `CGFK$AMS_DSP_APR_DSCRPCION`, "Amparos", record group sobre `AMPROS_PRDCTO WHERE apr_ram_cdgo = :ams.ams_ram_cdgo`). El amparo `'01'` es el **amparo básico** (arrendamiento); `'02'`–`'05'` son amparos **adicionales** que exigen inmueble desocupado y cambian el modo de cálculo de fechas (`GLOBAL.ADICIONALES := 'S'`).

##### Diagrama de Flujo

```mermaid
flowchart TD
    A["AMS_CDGO_AMPRO WHEN-VALIDATE-ITEM"] --> B{"DSP_APR_DSCRPCION nulo?"}
    B -->|"Si (no vino de LOV)"| C["CGFK CHK_AMS_AMS_APR_FK"]
    C -->|"NO_DATA_FOUND"| D["EL Codigo de Amparo no Existe - raise"]
    C -->|"OK"| E{"Amparo IN 02,03,04,05?"}
    B -->|"No"| E
    E -->|"Si"| F["GLOBAL.ADICIONALES = S"]
    F --> G{"DVA_FCHA_DSCPCION nula?"}
    G -->|"Si"| H["El Inmueble debe estar Desocupado para Recibir este Amparo - raise TRUE"]
    G -->|"No"| I["PR_TIPO_DE_PRIMA"]
    E -->|"No"| I
```

##### Campos Involucrados

| Bloque | Ítem | Tipo | Descripción |
|--------|------|------|-------------|
| AMS | `AMS_CDGO_AMPRO` | Char, Required, LOV | Código del amparo |
| AMS | `DSP_APR_DSCRPCION`, `DSP_APR_TPO_AMPRO`, `TPO_AMPRO` | No DB | Descripción/tipo del amparo (lookup `AMPROS_PRDCTO`) |
| AMS | `TAP_TPO_TSA` | No DB | Tipo de tarifa (`PR_TIPO_DE_PRIMA`) |
| DVA | `DVA_FCHA_DSCPCION` | Date | Prerrequisito de los amparos 02–05 |

##### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición | Mensaje |
|----|-----------|-------------|-----------|---------|
| RN-081 | Integridad | El código del amparo debe existir en `AMPROS_PRDCTO` (solo se valida si la descripción no fue traída por la LOV) | `IF :AMS.DSP_APR_DSCRPCION IS NULL THEN CGFK$CHK_AMS_AMS_APR_FK(TRUE)` | "EL Codigo de Amparo no Existe" (`E`, raise) |
| RN-082 | Restricción de tipo | Los amparos `'02'`,`'03'`,`'04'`,`'05'` marcan `GLOBAL.ADICIONALES := 'S'` y requieren inmueble desocupado | `:AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL` | "El Inmueble debe estar Desocupado para Recibir este Amparo" (`TRUE`) |

##### Operaciones de Base de Datos / Integraciones

`AMPROS_PRDCTO` (lookup), `TRFA_AMPROS_PRDCTO` (`PR_TIPO_DE_PRIMA`, filtro por amparo, ramo, `P_CODIGO_SUCURSAL` y `P_CODIGO_COMPAÑIA`; si no hay tarifa → "La Tarifa No Existe" y `TAP_TPO_TSA := 'U'`).

##### Triggers y Procedimientos Participantes

```plsql
-- AMS_CDGO_AMPRO.WHEN-VALIDATE-ITEM (línea 5819)
/* CGFK$VALDIDATE_FK */
BEGIN
  IF (:AMS.DSP_APR_DSCRPCION IS NULL) THEN
  BEGIN
    CGFK$CHK_AMS_AMS_APR_FK(TRUE);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('EL Codigo de Amparo no Existe','E', TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
END;
IF :AMS_CDGO_AMPRO IN ('02','03','04','05') THEN
   :GLOBAL.ADICIONALES := 'S';
   IF :DVA_FCHA_DSCPCION IS NULL THEN
      MOSTRAR_MENSAJE('El Inmueble debe estar Desocupado para Recibir este Amparo','E', TRUE);
   END IF;
END IF;
PR_TIPO_DE_PRIMA;
```

```plsql
-- PR_TIPO_DE_PRIMA (línea 10567)
PROCEDURE PR_TIPO_DE_PRIMA IS
BEGIN
   DECLARE CURSOR C_trfa_ampros_prdcto IS
      SELECT TAP_TPO_TSA FROM trfa_ampros_prdcto
       WHERE TAP_CDGO_AMPRO = :AMS_CDGO_AMPRO AND TAP_RAM_CDGO = :AMS_RAM_CDGO AND
             TAP_SUC_CDGO = :parameter.p_codigo_sucursal AND TAP_CIA_CDGO = :parameter.p_codigo_compañia;
   BEGIN
     OPEN C_trfa_ampros_prdcto;
     FETCH C_trfa_ampros_prdcto INTO :AMS.TAP_TPO_TSA;
     IF C_trfa_ampros_prdcto%NOTFOUND THEN
        MOSTRAR_MENSAJE('La Tarifa No Existe','I',FALSE);
        :AMS.TAP_TPO_TSA := 'U';
     END IF;
   END;
END;
```

**Inconsistencias / gotchas de F9:** (1) `PR_VALIDA_AMPARO` (línea 10592) duplica la validación del trigger **sin** asignar `GLOBAL.ADICIONALES := 'S'` y no tiene invocadores en el fuente (búsqueda por nombre solo devuelve su definición): código muerto probable; (2) `GLOBAL.ADICIONALES` solo vuelve a `'N'` en `WHEN-NEW-FORM-INSTANCE`: tras elegir un amparo adicional el resto de la sesión opera con el esquema "adicionales" (la mora pasa a ser la fecha de aviso en F4); (3) el cursor `C_trfa_ampros_prdcto` no se cierra (`CLOSE` ausente).

---

