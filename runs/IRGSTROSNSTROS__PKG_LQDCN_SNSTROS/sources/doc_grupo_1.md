<!-- doc L6074-L6649 -->
### F13. Aumento de Valor Asegurado / Cambio de Seguro (`PR_CAMBIO_SEGURO`, `PR_CORREGIR_LIQ_AUMENTOS`, `VALIDAR_CUOTA`, `VALIDA_CNCPTO_SIN`, `TRAER_ULTIMO_AUMENTO`)

#### Descripción

Cuando el usuario reduce el valor avisado por debajo del asegurado (validación de ítem `DRV_VLOR_AVSDO`, **F13**), la forma **propaga el cambio al seguro** invocando el paquete de operación (`PKG_OPERACION`) para registrar una novedad de aumento (`GLOBAL.NOVEDAD_AUMENTO = '04'`) y corrige las liquidaciones ya generadas (`PR_CORREGIR_LIQ_AUMENTOS`). Al guardar (F15) dos unidades garantizan que las filas de `AMNTOS_SNSTROS` (aumentos del siniestro) sean consistentes para canon y cuota: `VALIDAR_CUOTA` y `VALIDA_CNCPTO_SIN`.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["DRV_VLOR_AVSDO menor que DRV_ASGRDO"] --> B["PR_CAMBIO_SEGURO"]
    B --> C["V_PERIODO = PKG_SINIESTROS.FUN_CONSULTA_PERIODO"]
    C --> D{"DRV_VLOR_AVSDO = 0?"}
    D -->|"Si"| X["Error: El Valor Avisado no puede ser cero"]
    D -->|"No"| E["PKG_OPERACION.PRC_VALIDA_MANUAL N con novedad 04"]
    E --> F{"RECHAZO nulo?"}
    F -->|"No"| G["RCHZOS_NVDDES: tipo y descripcion"]
    G --> H{"Tipo = E?"}
    H -->|"Si"| I["Error: No se puede realizar el aumento + MENSAJE = ERROR"]
    H -->|"No"| J["PKG_OPERACION.PRC_NOVEDADES + insertar_auditoria si ENTRO = 0"]
    F -->|"Si"| K["PKG_OPERACION.PRC_NOVEDADES sin rechazo"]
    K --> L{"MENSAJE nulo y SNA_DSCRPCION_ESTDO = A?"}
    L -->|"Si"| M["PR_CORREGIR_LIQ_AUMENTOS"]
```

#### Campos Involucrados

| Bloque | Ítem | Uso |
|--------|------|-----|
| VSN | `DRV_VLOR_AVSDO`, `DRV_VLOR_CNSTTDO`, `DRV_ASGRDO`, `VSN_CNCPTO_VLOR` | Nuevo valor, valor asegurado actual, concepto |
| AMS | `AMS_CDGO_AMPRO`, `TPO_AMPRO` | Amparo del aumento |
| DVA | `DVA_NMRO_SLCTUD`, `DVA_NMRO_PLZA`, `DVA_CLSE_PLZA`, `DVA_RAM_CDGO`, `DVA_FCHA_MRA` | Clave del riesgo |
| SNA | `SNA_DSCRPCION_ESTDO` | `'A'` = aviso con aumento entre meses (cambia el origen del valor a enviar) |
| GLOBAL | `NOVEDAD_AUMENTO` (`'04'`) | Código de la novedad de aumento |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-205 | Precondición | El valor avisado no puede ser cero para solicitar el aumento | `IF :VSN.DRV_VLOR_AVSDO = 0` | "El Valor Avisado no puede ser cero." (`E`, raise TRUE) |
| RN-206 | Cálculo condicional | La fecha de la novedad es la fecha de mora a las `12:01:06` (permite un aumento en el mismo mes que uno hecho en Operación, e Indemnizaciones lo corregirá) | `FECHA := TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 12:01:06'; FECHA_AUMENTO := TO_DATE(FECHA,'DD/MM/YYYY H24:MI:SS')` | — |
| RN-207 | Integridad | El rechazo devuelto por `PRC_VALIDA_MANUAL` debe existir en `RCHZOS_NVDDES` para el ramo | `SELECT RCN_TPO_CDGO, RCN_DSCRPCION … WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :SNA_RAM_CDGO` | "El código arrojado como error no existe. Consulte al administrador del sistema." (`E`, raise TRUE) |
| RN-208 | Validación de estado | Un rechazo de tipo `'E'` (error) impide el aumento; otro tipo permite continuar y registra auditoría `Pasa el límite permitido` si `ENTRO = 0` | `IF TIPO = 'E'` / `IF ENTRO = 0 THEN insertar_auditoria(…)` | "No se puede realizar el aumento al seguro. "‖`DESCRIPCION` |
| RN-209 | Cálculo condicional | Para avisos con aumento entre meses (`SNA_DSCRPCION_ESTDO = 'A'`) la novedad se registra con el valor asegurado (`DRV_ASGRDO`); en otro caso con el valor constituido (`DRV_VLOR_CNSTTDO`) | `IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PRC_NOVEDADES(… :DRV_ASGRDO …) ELSE PRC_NOVEDADES(… :DRV_VLOR_CNSTTDO …)` | — |
| RN-210 | Integridad | Un mensaje de error de `PRC_NOVEDADES` detiene el proceso; sin error y con aumento (`'A'`), se corrigen las liquidaciones | `IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE) ELSE … PR_CORREGIR_LIQ_AUMENTOS` | `MENSAJE` devuelto |
| RN-211 | Integridad | Por cada aumento de cuota `'01'` debe existir su par de cuota `'02'` del mismo día en `AMNTOS_SNSTROS` (si no existe se inserta con valores `0`) | `VALIDAR_CUOTA` | "Error creando registro de cuota "‖`SQLERRM` (`e`, `FALSE`) |
| RN-212 | Integridad | Por cada aumento del concepto `'02'` (sólo cuota) debe existir su par `'01'` del mismo día (se inserta con `0`, `DUP_VAL_ON_INDEX` ignorado) | `VALIDA_CNCPTO_SIN` | "Error creando registro de siniestro "‖`SQLERRM` |
| RN-213 | Validación de campo | Al corregir liquidaciones, la fecha desde de la liquidación no puede ser menor que la fecha de mora | `IF P_LQDCNES_DTLLE.LQT_FCHA_DSDE < P_LQDCNES_DTLLE.LQT_FCHA_MRA` | "La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora.." (`E`, raise TRUE) |
| RN-214 | Cálculo condicional | La corrección de liquidaciones por aumento inserta una liquidación adicional (origen `'A'`) con la diferencia diaria `NUEVO_VALOR/30 − VLQ_VLOR_ORGNAL` y actualiza `VLQ_VLOR_ORGNAL` | `VALOR_NUEVO := NUEVO_VALOR/30; VLOR := VALOR_NUEVO - VALOR_ANTER; … 'A'` | "No se pudo Insertar el Valor Adicional en la Liquidacion " / "No se pudo Actualizar el Valor Original en la Liquidacion Anterior" |

#### Operaciones de Base de Datos

| Operación | Tabla / Paquete | Detalle |
|-----------|-----------------|---------|
| SELECT | `RCHZOS_NVDDES` | Tipo y descripción del rechazo |
| EXEC | `PKG_OPERACION.PRC_VALIDA_MANUAL`, `PRC_NOVEDADES`, `FUN_DESTINO_SOLICITUD`, `FUN_DIVISION_DIRECCION` | Operación sobre el seguro (*código fuente no visible*) |
| EXEC | `insertar_auditoria('RSGOS_VGNTES_NVDDES', …)` | Auditoría del límite permitido (*código fuente no visible*) |
| SELECT | `LQDCNES_DTLLE` + `VLRES_LQDCION` | Cursor de `PR_CORREGIR_LIQ_AUMENTOS` (`VLQ_CNCPTO_VLOR='01'`, `VLQ_CDGO_AMPRO='01'`, `VLQ_ORGEN<>'A'`, `LQT_FCHA_HSTA >= FCHA_DSDE`) |
| INSERT / UPDATE | `VLRES_LQDCION` (vía `INSERTA_CONCEPTO_LIQUIDACION`) y `UPDATE VLRES_LQDCION SET VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR` | Liquidación adicional |
| SELECT / INSERT | `AMNTOS_SNSTROS` | `VALIDAR_CUOTA`, `VALIDA_CNCPTO_SIN`, `TRAER_ULTIMO_AUMENTO` |
| SELECT | `RSGOS_RCBOS_NVDAD` + `CRTFCDOS` | `TRAER_ULTIMO_AUMENTO` (fecha de último aumento si no hay en `AMNTOS_SNSTROS`) |

#### Integraciones

`PKG_OPERACION.PRC_VALIDA_MANUAL(…)` (28 parámetros posicionales: `'N'`, novedad, solicitud, póliza, clase, ramo, amparo, fecha de aumento, certificado, concepto, valor, compañía, sucursal, tipo de amparo, OUT rechazo, OUT mensaje, módulo, usuario, OUT mensaje2, `0`, `'N'`, destino de la solicitud, división de dirección, `'S'`, `NULL`, `NULL`), `PKG_OPERACION.PRC_NOVEDADES(…)`, `PKG_SINIESTROS.FUN_CONSULTA_PERIODO`, `insertar_auditoria`, `INSERTA_CONCEPTO_LIQUIDACION` (*código fuente no visible*).

#### Código real — `PR_CAMBIO_SEGURO` (11816)

```plsql
PROCEDURE PR_CAMBIO_SEGURO(MENSAJE1 OUT VARCHAR2) IS
 RECHAZO       VARCHAR2(3);
 TIPO          VARCHAR2(2);
 DESCRIPCION   VARCHAR2(1000);
 MENSAJE       VARCHAR2(2000):=NULL;
 CERTIFICADO   NUMBER;  
 N             NUMBER;
 ENTRO         NUMBER;
 FECHA         VARCHAR2(20);
 FECHA_AUMENTO DATE;
 V_PERIODO     VARCHAR2(6);
 V_MENSAJE     VARCHAR2(1000);
BEGIN
  -- GGM. 13/03/2012 PAGOS ANTICIPADOS
  BEGIN
    V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO);
  EXCEPTION
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error en la consulta del periodo..'||sqlerrm,'E',TRUE);
  END;
  /* LA FECHA SE CALCULA ASI PARA QUE DEJE HACER UN AUMENTO EN EL MISMO MES POR SI SE HIZO EN OPERACION */
  /* E INDEMNNIZACIONES VA A CORREGIR EL AUMENTO*/
  FECHA := TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 12:01:06';
  FECHA_AUMENTO := TO_DATE(FECHA,'DD/MM/YYYY H24:MI:SS');
  IF :VSN.DRV_VLOR_AVSDO = 0 THEN
    MOSTRAR_MENSAJE('El Valor Avisado no puede ser cero.','E',TRUE);
  ELSE
    ENTRO := 0;
    PKG_OPERACION.PRC_VALIDA_MANUAL('N', :GLOBAL.NOVEDAD_AUMENTO, :DVA_NMRO_SLCTUD, :DVA_NMRO_PLZA,
                  :DVA_CLSE_PLZA, :DVA_RAM_CDGO, :AMS.AMS_CDGO_AMPRO, FECHA_AUMENTO, CERTIFICADO,
                  :VSN_CNCPTO_VLOR, :DRV_VLOR_AVSDO, :PARAMETER.P_CODIGO_COMPAÑIA, :PARAMETER.P_CODIGO_SUCURSAL,
                  :AMS.TPO_AMPRO, RECHAZO, MENSAJE, :PARAMETER.P_CODIGO_MODULO, :PARAMETER.P_CODIGO_USUARIO,
                  V_MENSAJE, 0, 'N',
                  PKG_OPERACION.FUN_DESTINO_SOLICITUD(:DVA_NMRO_SLCTUD),
                  PKG_OPERACION.FUN_DIVISION_DIRECCION(:DVA_NMRO_SLCTUD),'S',NULL,NULL);
    IF RECHAZO IS NOT NULL THEN
      BEGIN
        SELECT RCN_TPO_CDGO, RCN_DSCRPCION INTO TIPO,DESCRIPCION
          FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :SNA_RAM_CDGO;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
      END;
      IF TIPO = 'E' THEN
        MOSTRAR_MENSAJE('No se puede realizar el aumento al seguro. '||DESCRIPCION,'E',FALSE);
        MENSAJE := 'ERROR';
      ELSE
        MENSAJE := NULL;
        IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          PKG_OPERACION.PRC_NOVEDADES(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO,
                    :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,FECHA_AUMENTO,
                    :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_ASGRDO,CERTIFICADO,:DRV_VLOR_AVSDO,
                    :GLOBAL.NOVEDAD_AUMENTO,ENTRO,:PARAMETER.P_CODIGO_MODULO,MENSAJE,
                    :PARAMETER.P_CODIGO_USUARIO,'NO','SI',V_PERIODO,NULL,NULL,'N');
        ELSE
          PKG_OPERACION.PRC_NOVEDADES(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO,
                    :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,FECHA_AUMENTO,
                    :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_VLOR_CNSTTDO,CERTIFICADO,:DRV_VLOR_AVSDO,
                    :GLOBAL.NOVEDAD_AUMENTO,ENTRO,:PARAMETER.P_CODIGO_MODULO,MENSAJE,
                    :PARAMETER.P_CODIGO_USUARIO,'NO','SI',V_PERIODO,NULL,NULL,'N');
        END IF;
        IF ENTRO = 0 THEN
          insertar_auditoria('RSGOS_VGNTES_NVDDES',to_char(sysdate), :AMS.AMS_CDGO_AMPRO,
                             :DVA_RAM_CDGO,TO_CHAR(:DVA_NMRO_SLCTUD),TO_CHAR(:DVA_NMRO_PLZA),
                             :GLOBAL.NOVEDAD_AUMENTO,NULL,NULL,NULL,NULL,'RIVN_VLOR_DFRNCIA',
                             TO_CHAR(:DRV_VLOR_CNSTTDO),TO_CHAR(:DRV_VLOR_AVSDO),
                             :PARAMETER.P_CODIGO_MODULO,:PARAMETER.P_CODIGO_USUARIO,
                             SYSDATE,'Pasa el límite permitido',MENSAJE);
        END IF;
        ENTRO := 1;
        RECHAZO := NULL;
      END IF;
    ELSE 
      BEGIN 
        IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          PKG_OPERACION.PRC_NOVEDADES(… :DRV_ASGRDO … );   -- igual que la rama anterior
        ELSE
          PKG_OPERACION.PRC_NOVEDADES(… :DRV_VLOR_CNSTTDO … );
        END IF;
      EXCEPTION 
        WHEN OTHERS THEN 
          MOSTRAR_MENSAJE(MENSAJE||SQLERRM, 'E', FALSE); 
      END;
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      ELSE
        IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          PR_CORREGIR_LIQ_AUMENTOS(:DVA_NMRO_SLCTUD,:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,
                                   :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_VLOR_AVSDO,:DVA_FCHA_MRA,
                                   :PARAMETER.P_CODIGO_USUARIO,MENSAJE);
          IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE); END IF;
        END IF;
      END IF;
    END IF;
  END IF;
END;
```

> La rama `ELSE` (sin rechazo) repite literalmente las dos llamadas `PRC_NOVEDADES` de la rama con rechazo no bloqueante; por eso se muestra abreviada con `…`.

**Parámetros / variables:** `MENSAJE1 OUT VARCHAR2` (**nunca asignado**: la unidad comunica errores por `MOSTRAR_MENSAJE`); locales `RECHAZO VARCHAR2(3)`, `TIPO VARCHAR2(2)`, `DESCRIPCION VARCHAR2(1000)`, `MENSAJE VARCHAR2(2000) := NULL`, `CERTIFICADO NUMBER` (OUT de `PRC_VALIDA_MANUAL`), `N NUMBER` (sin uso), `ENTRO NUMBER`, `FECHA VARCHAR2(20)`, `FECHA_AUMENTO DATE`, `V_PERIODO VARCHAR2(6)`, `V_MENSAJE VARCHAR2(1000)`.

#### Código real — `PR_CORREGIR_LIQ_AUMENTOS` (13791)

```plsql
PROCEDURE PR_CORREGIR_LIQ_AUMENTOS(SOLICITUD IN NUMBER, RAMO IN VARCHAR2, POLIZA IN NUMBER, CLASE IN VARCHAR2,
                                   AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, NUEVO_VALOR IN NUMBER,
                                   FCHA_DSDE IN DATE, USUARIO IN VARCHAR2, MENSAJE IN OUT VARCHAR2) IS
/* Vamos a hacer la correccion para canon, mientras lo trabajamos generico */
   FCHA_AVSO DATE; FCHA_PGO DATE; FCHA_HSTA DATE;
   VALOR_NUEVO NUMBER(18,2); VALOR_ANTER NUMBER(18,2); VLOR NUMBER(18,2); DIAS NUMBER(4);
   CNCPTO_VLOR VARCHAR2(4); RAM_CDGO VARCHAR2(2); CDGO_AMPRO VARCHAR2(2); PRDO VARCHAR2(6);
   PERIODO NUMBER(5); MENSAJE2 VARCHAR2(50);
   CURSOR C_LQDCNES_DTLLE(P_FCHA_DSDE DATE) IS
     SELECT LQT_NMRO_SLCTUD,LQT_TPO_LQDCION,LQT_PRDO,LQT_SERIE,LQT_FCHA_DSDE,LQT_FCHA_HSTA,
            LQT_NMRO_DIAS,LQT_ESTDO_LQDCION,LQT_USER,LQT_FCHA_MDFCCION,LQT_FCHA_MRA,LQT_NMRO_SNSTRO,     
            LQT_RAM_CDGO,VLQ_NMRO_SLCTUD,VLQ_TPO_LQDCION,VLQ_PRDO,VLQ_SERIE,VLQ_RAM_CDGO,VLQ_CDGO_AMPRO, 
            VLQ_CNCPTO_VLOR,VLQ_USER,VLQ_VLOR,VLQ_VLOR_ORGNAL,VLQ_FCHA_MDFCCION,VLQ_ORGEN,VLQ_DSCRPCION              
       FROM LQDCNES_DTLLE,VLRES_LQDCION
      WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_HSTA >= P_FCHA_DSDE
        AND VLQ_NMRO_SLCTUD = LQT_NMRO_SLCTUD AND VLQ_TPO_LQDCION = LQT_TPO_LQDCION
        AND VLQ_PRDO = LQT_PRDO AND VLQ_SERIE = LQT_SERIE AND VLQ_RAM_CDGO = LQT_RAM_CDGO
        AND VLQ_CDGO_AMPRO = '01' AND VLQ_CNCPTO_VLOR = '01' AND VLQ_ORGEN <> 'A';
   P_LQDCNES_DTLLE  C_LQDCNES_DTLLE%ROWTYPE;      
BEGIN
   SELECT SYSDATE INTO FCHA_AVSO FROM DUAL;
   FCHA_AVSO := SYSDATE; CNCPTO_VLOR := CONCEPTO; CDGO_AMPRO := AMPARO; RAM_CDGO := RAMO;
   VALOR_NUEVO := NUEVO_VALOR/30;
   BEGIN
     FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
   EXCEPTION
     WHEN OTHERS THEN MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
   END;
   IF FCHA_PGO IS NULL THEN 
     MOSTRAR_MENSAJE('No encontro fecha de pago.'||sqlerrm,'e',true);
   ELSE
     OPEN C_LQDCNES_DTLLE(FCHA_DSDE); 
     LOOP
       FETCH C_LQDCNES_DTLLE INTO P_LQDCNES_DTLLE;
       IF C_LQDCNES_DTLLE%NOTFOUND THEN EXIT; END IF;
       VALOR_ANTER := P_LQDCNES_DTLLE.VLQ_VLOR_ORGNAL;
       VLOR        := VALOR_NUEVO - VALOR_ANTER; 
       FCHA_HSTA   := P_LQDCNES_DTLLE.LQT_FCHA_HSTA;
       IF VLOR <> 0 THEN 
         DIAS := FU_RESTA_MES30(FCHA_HSTA,P_LQDCNES_DTLLE.LQT_FCHA_DSDE,MENSAJE); 
         IF P_LQDCNES_DTLLE.LQT_FCHA_DSDE < P_LQDCNES_DTLLE.LQT_FCHA_MRA THEN
           MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..','E',TRUE);
         END IF;
         BEGIN
           INSERTA_CONCEPTO_LIQUIDACION(SOLICITUD,PRDO,P_LQDCNES_DTLLE.LQT_NMRO_SNSTRO,
                P_LQDCNES_DTLLE.LQT_FCHA_DSDE,P_LQDCNES_DTLLE.LQT_FCHA_HSTA,P_LQDCNES_DTLLE.LQT_TPO_LQDCION,
                USUARIO,DIAS,P_LQDCNES_DTLLE.LQT_FCHA_MRA,RAM_CDGO,P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO,
                P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR,VLOR,0,'A',FCHA_PGO,MENSAJE);
           IF MENSAJE IS NOT NULL THEN RETURN; END IF;
         EXCEPTION
           WHEN OTHERS THEN MENSAJE:='Error cambiando la liquidacion actual.'; RETURN;
         END;
         IF SQL%NOTFOUND THEN
           MENSAJE:='No se pudo Insertar el Valor Adicional en la Liquidacion ';
         ELSE
           UPDATE VLRES_LQDCION SET VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR
            WHERE VLQ_NMRO_SLCTUD = P_LQDCNES_DTLLE.VLQ_NMRO_SLCTUD AND VLQ_TPO_LQDCION = P_LQDCNES_DTLLE.VLQ_TPO_LQDCION       
              AND VLQ_PRDO = P_LQDCNES_DTLLE.VLQ_PRDO AND VLQ_SERIE = P_LQDCNES_DTLLE.VLQ_SERIE        
              AND VLQ_RAM_CDGO = P_LQDCNES_DTLLE.VLQ_RAM_CDGO AND VLQ_CDGO_AMPRO = P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO       
              AND VLQ_CNCPTO_VLOR = P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR;
           IF SQL%NOTFOUND THEN MENSAJE:='No se pudo Actualizar el Valor Original en la Liquidacion Anterior'; END IF; 
         END IF;
       END IF; 
       IF MENSAJE IS NOT NULL THEN EXIT; END IF;
     END LOOP;
     CLOSE C_LQDCNES_DTLLE;
   END IF; 
END;
```

**Gotchas de `PR_CORREGIR_LIQ_AUMENTOS`:** la corrección es **sólo para canon** (`VLQ_CNCPTO_VLOR = '01'` fijo, comentario "mientras lo trabajamos genérico"); `PRDO` se pasa a `INSERTA_CONCEPTO_LIQUIDACION` tras ser OUT de `FUN_FCHA_PAGO`; variables no usadas: `FCHA_AVSO`, `CNCPTO_VLOR`, `CDGO_AMPRO`, `PERIODO`, `MENSAJE2`, `POLIZA`, `CLASE`; `SQL%NOTFOUND` tras un procedimiento no definido (`INSERTA_CONCEPTO_LIQUIDACION`) refleja la última sentencia SQL ejecutada dentro de ese procedimiento externo, no un resultado confiable.

#### Código real — `VALIDAR_CUOTA` (13971) y `VALIDA_CNCPTO_SIN` (14666)

```plsql
PROCEDURE VALIDAR_CUOTA IS
  CURSOR AUMENTOS IS
    SELECT AMN_FCHA_AMNTO FROM AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD
       AND AMN_FCHA_MRA = :DVA_FCHA_MRA AND AMN_CNCPTO = '01';
  FECHA DATE;  VALOR NUMBER(18,2);
BEGIN
  OPEN AUMENTOS;
  LOOP
    FETCH AUMENTOS INTO FECHA;
    IF AUMENTOS%NOTFOUND THEN EXIT;
    ELSE
      BEGIN
        SELECT AMN_VLOR INTO VALOR FROM AMNTOS_SNSTROS
         WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD
           AND AMN_FCHA_MRA = :DVA_FCHA_MRA AND AMN_CNCPTO = '02' AND TRUNC(AMN_FCHA_AMNTO) = FECHA;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          INSERT INTO AMNTOS_SNSTROS
          VALUES(:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,FECHA,'02',0,0,
                 :DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,NULL);
      END;
    END IF;
  END LOOP;
  CLOSE AUMENTOS;
EXCEPTION
  WHEN OTHERS THEN MOSTRAR_MENSAJE('Error creando registro de cuota '||SQLERRM,'e',false);
END;

--Cuando efectuan aumento desde el seguro solo e la cuota debe insertar el concepto de siniestro en cero
PROCEDURE VALIDA_CNCPTO_SIN IS
  CURSOR AUMENTOS IS
    SELECT AMN_FCHA_AMNTO FROM AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD
       AND AMN_FCHA_MRA = :DVA_FCHA_MRA AND AMN_CNCPTO = '02';
  FECHA DATE;  VALOR NUMBER(18,2);
BEGIN
  OPEN AUMENTOS;
  LOOP
    FETCH AUMENTOS INTO FECHA;
    IF AUMENTOS%NOTFOUND THEN EXIT;
    ELSE
      BEGIN
        SELECT SUM(AMN_VLOR) INTO VALOR FROM AMNTOS_SNSTROS
         WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD
           AND AMN_FCHA_MRA = :DVA_FCHA_MRA AND AMN_CNCPTO = '01' AND TRUNC(AMN_FCHA_AMNTO) = FECHA;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          BEGIN
            INSERT INTO AMNTOS_SNSTROS
            VALUES(:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,FECHA,'01',0,0,
                   :DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,NULL);
          EXCEPTION
            WHEN DUP_VAL_ON_INDEX THEN NULL;
          END;
      END;
    END IF;
  END LOOP;
  CLOSE AUMENTOS;
EXCEPTION
  WHEN OTHERS THEN MOSTRAR_MENSAJE('Error creando registro de siniestro '||SQLERRM,'e',false);
END;
```

**Estructura de `AMNTOS_SNSTROS`:** las columnas se ven en el `INSERT` con lista de columnas de `VSN` `POST-INSERT` (F11): `AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION`. Los `INSERT` **posicionales** de `KEY-COMMIT`, `VALIDAR_CUOTA` y `VALIDA_CNCPTO_SIN` son consistentes entre sí y revelan el orden físico probable: `(siniestro, ramo, amparo, fecha de aumento, concepto, valor, valor fraccionado = 0, solicitud, fecha de mora, usuario, fecha de actualización, observación)`; la 12.ª posición (observación; texto fijo en `KEY-COMMIT`, `NULL` en las otras dos) no figura en la lista de columnas de `VSN` `POST-INSERT`. `KEY-COMMIT` usa los literales ramo `'12'` y amparo `'01'`; las otras dos usan `:SNA_RAM_CDGO` y `:AMS_CDGO_AMPRO`.

**Gotchas de `VALIDAR_CUOTA` / `VALIDA_CNCPTO_SIN`:**

1. `VALIDAR_CUOTA` hace `SELECT AMN_VLOR INTO …` con `TO_DATE` por día: si hay dos aumentos `'02'` el mismo día se produce `TOO_MANY_ROWS` (no capturado por el handler `NO_DATA_FOUND`, lo toma el `WHEN OTHERS` externo, aborta el bucle y muestra el error con `FALSE`).
2. `VALIDA_CNCPTO_SIN` usa `SELECT SUM(…)` que **nunca** lanza `NO_DATA_FOUND`; por tanto el `INSERT` del concepto `'01'` en cero **no se ejecuta nunca** (el `SUM` devuelve `NULL` sin error). Es una validación inoperante.
3. Ambos insertan `FECHA` también como fecha de modificación y `NULL` como observación.

#### Código real — `TRAER_ULTIMO_AUMENTO` (13917) y `BUSCAR_ASEGURADO` (13768)

```plsql
PROCEDURE BUSCAR_ASEGURADO IS
BEGIN
  BEGIN
    SELECT RVL_VLOR INTO :VSN.DRV_ASGRDO
      FROM RSGOS_VGNTES_AVLOR
     WHERE RVL_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND RVL_NMRO_ITEM = :SNA.SNA_NMRO_ITEM
       AND RVL_NMRO_PLZA = :DVA_NMRO_PLZA AND RVL_CLSE_PLZA = :SNA.SNA_CLSE_PLZA
       AND RVL_RAM_CDGO = :SNA.SNA_RAM_CDGO AND RVL_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN :VSN.DRV_ASGRDO :=0;
  END;  
END;

PROCEDURE TRAER_ULTIMO_AUMENTO IS
FECHA DATE;
FECHA_CER DATE;
BEGIN
  SELECT MAX(AMN_FCHA_AMNTO) INTO FECHA FROM AMNTOS_SNSTROS
   WHERE AMN_SLCTUD = :DVA.DVA_NMRO_SLCTUD AND AMN_FCHA_MRA = :DVA.DVA_FCHA_MRA;
  IF FECHA IS NOT NULL THEN
    :FCHA_ULTMO_AMNTO := FECHA;
  ELSE
    BEGIN
      SELECT max(REN_FCHA_NVDAD) INTO :FCHA_ULTMO_AMNTO
        FROM RSGOS_RCBOS_NVDAD REN, CRTFCDOS
       WHERE REN.REN_CDGO_AMPRO = '01' AND REN.REN_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
         AND REN.REN_NMRO_PLZA = :DVA.DVA_NMRO_PLZA AND REN.REN_CLSE_PLZA = :DVA.DVA_CLSE_PLZA
         AND REN.REN_RAM_CDGO = :DVA.DVA_RAM_CDGO AND REN.REN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO
         AND REN.REN_NMRO_PLZA = CER_NMRO_PLZA AND REN.REN_CLSE_PLZA = CER_CLSE_PLZA AND REN.REN_RAM_CDGO = CER_RAM_CDGO
         AND CER_FCHA_DSDE_ACTUAL = (SELECT MAX(CER_FCHA_DSDE_ACTUAL) FROM RSGOS_RCBOS_NVDAD, CRTFCDOS
               WHERE REN_CDGO_AMPRO = '01' AND REN_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
                 AND REN_NMRO_PLZA = :DVA.DVA_NMRO_PLZA AND REN_CLSE_PLZA = :DVA.DVA_CLSE_PLZA
                 AND REN_RAM_CDGO = :DVA.DVA_RAM_CDGO
                 AND REN_TPO_NVDAD = '04'
                 AND REN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO AND REN_NMRO_PLZA = CER_NMRO_PLZA
                 AND REN_CLSE_PLZA = CER_CLSE_PLZA AND REN_RAM_CDGO = CER_RAM_CDGO)
         AND REN.REN_TPO_NVDAD = '04';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN NULL;
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('Error consultando la última fecha de aumento. '||sqlerrm,'I',FALSE);
    END;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('EN OTHERS THEN','E',FALSE);
END;
```

`TRAER_ULTIMO_AUMENTO` asigna `:FCHA_ULTMO_AMNTO` con la fecha del último aumento registrado en `AMNTOS_SNSTROS` para la solicitud y la mora; si no hay, usa la última novedad de tipo `'04'` (aumento; coincide con `GLOBAL.NOVEDAD_AUMENTO`) del amparo `'01'` en `RSGOS_RCBOS_NVDAD` para el certificado más reciente. Las llamadas a `TRAER_ULTIMO_AUMENTO` están **comentadas** en `DVA_FCHA_MRA` y `DRV_FCHA_AVISO` por lentitud (GGM 09/10/2014; ver F4). Variables sin uso: `FECHA_CER`. El `EXCEPTION WHEN OTHERS` externo muestra el mensaje de depuración `'EN OTHERS THEN'`.

**Gotchas de F13:**

1. `PR_CAMBIO_SEGURO` tiene `MENSAJE1 OUT` jamás asignado y variables `N`, `ENTRO := 1`, `RECHAZO := NULL` sin efecto posterior (asignaciones muertas al final del bloque).
2. El `EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(MENSAJE||SQLERRM,'E',FALSE)` en la rama sin rechazo **no detiene** el flujo: si `PRC_NOVEDADES` falla, el código evalúa `MENSAJE IS NOT NULL` (puede ser nulo) y puede continuar a corregir liquidaciones.
3. Los parámetros posicionales (28 en `PRC_VALIDA_MANUAL`, 20 en `PRC_NOVEDADES`) incluyen literales `'NO'`, `'SI'`, `'N'`, `'S'`, `0`, `NULL` cuyo significado **no es visible** en el `.fmt`.
4. `BUSCAR_ASEGURADO` se invoca en los triggers de `VSN` (no en este módulo) y es el origen de `DRV_ASGRDO` para conceptos digitados.

#### Detalle: Valor Avisado Mensual — `DRV_VLOR_AVSDO` (aumento / cambio de seguro)


##### Descripción

`DRV_VLOR_AVSDO` es el valor mensual avisado del concepto. Al validarlo la forma: (1) consulta el tipo del concepto (`VLRES_PRDCTO.VPR_TPO_VLOR`); (2) impide cambiar conceptos de siniestro (`'S'`) en consulta (`RECORD_STATUS = 'QUERY'`), obligando a usar el botón **Aumentos de Valor Asegurado**; (3) si el valor ingresado es **menor** que el valor asegurado vigente (`DRV_ASGRDO`) y `GLOBAL.ADICIONALES = 'N'`, advierte "Actualizará el valor asegurado a un menor valor del que estaba." y llama `PR_CAMBIO_SEGURO` (que a su vez usa `PKG_OPERACION.PRC_VALIDA_MANUAL` y `PRC_NOVEDADES`), tras lo cual iguala valor constituido y asegurado; (4) si es **mayor** informa "El valor que esta ingresando es mayor al valor asegurado."; (5) recalcula acumulados AMS/SNA/DVA; (6) si el registro está `CHANGED` y el valor cambió, recalcula `DRV_FCHA_DSDE1/HSTA1`; (7) rechaza recuperaciones en cero.

##### Diagrama de Flujo

```mermaid
flowchart TD
    A["DRV_VLOR_AVSDO PRE-TEXT-ITEM: guarda SVE_* y ANT_VLOR_AVSDO"] --> B["WHEN-VALIDATE-ITEM"]
    B --> C["SELECT VPR_TPO_VLOR FROM VLRES_PRDCTO ramo, concepto"]
    C --> D{"Tipo S y RECORD_STATUS QUERY y valor cambiado?"}
    D -->|"Si"| E["Restaura ANT_VLOR_AVSDO; El valor no se puede cambiar - usar aumento de valor asegurado - raise"]
    D -->|"No"| F{"GLOBAL.GENERA = N y DRV x PRDOS distinto de SVE?"}
    F -->|"Si"| G{"DRV_VLOR_AVSDO menor que DRV_ASGRDO?"}
    G -->|"Si, ADICIONALES N"| H["Alerta MSG_PRECAUCION: Actualizara el valor asegurado a un menor valor"]
    H --> I["PR_CAMBIO_SEGURO MENSAJE"]
    I -->|"MENSAJE nulo"| J["DRV_VLOR_CNSTTDO = DRV_VLOR_AVSDO; DRV_ASGRDO = DRV_VLOR_AVSDO; recalcula CNSTTDO"]
    G -->|"No"| K["El valor que esta ingresando es mayor al valor asegurado - info"]
    J --> L["Recalcula VSN_VLOR_AVSDO y acumulados AMS / SNA / DVA"]
    K --> L
    L --> M{"CHANGED y ANT_VLOR_AVSDO distinto de DRV_VLOR_AVSDO?"}
    M -->|"Si"| N["DRV_FCHA_DSDE1 = RVI_FCHA_DSDE_ACTUAL o mora; HSTA1 = ADD_MONTHS DSDE1, PRDOS - 1; mensaje de depuracion cambio la fecha hasta (raise TRUE)"]
    M -->|"No"| O{"Concepto R y valor 0?"}
    N --> O
    O -->|"Si"| P["No puede ingresar la recuperacion en cero - raise TRUE"]
```

##### Campos Involucrados

| Bloque | Ítem | Tipo | Editable | Descripción |
|--------|------|------|----------|-------------|
| VSN | `DRV_VLOR_AVSDO` | Number(23), `9999,999,999,999,999.99`, no DB | Sí | Valor mensual avisado |
| VSN | `DRV_VLOR_CNSTTDO`, `DRV_ASGRDO` | Number, no DB | Calculados | Valor constituido mensual / valor asegurado vigente |
| VSN | `ANT_VLOR_AVSDO` | Number, no DB | No | Valor previo (`PRE-TEXT-ITEM`) |
| VSN | `VPR_TPO_VLOR` | Char(1), no DB | No | `'S'` siniestro, `'R'` recuperación, `'D'` deducible |
| VSN | `VSN_VLOR_AVSDO`, `VSN_VLOR_CNSTTDO` | DB | Calculados | Totales |
| VSN | `DRV_FCHA_DSDE1`, `DRV_FCHA_HSTA1`, `DRV_VLOR1` | no DB | Calculados | Primer mes del desglose |
| ventana | Alerta `MSG_PRECAUCION` | Alert (Caution, botón SALIR) | — | Mensaje "Actualizará el valor asegurado…" |

##### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición | Mensaje |
|----|-----------|-------------|-----------|---------|
| RN-093 | Validación de campo | El tipo del concepto debe existir en `VLRES_PRDCTO` para el ramo | `NO_DATA_FOUND` en `SELECT VPR_TPO_VLOR` | "Error consultando el tipo del concepto." (`E`, `FALSE`) |
| RN-094 | Restricción de tipo | Un concepto de siniestro (`'S'`) en registro consultado no se puede modificar; se restaura el valor anterior | `:VPR_TPO_VLOR = 'S' AND :SYSTEM.RECORD_STATUS IN ('QUERY') AND ANT <> DRV AND ANT IS NOT NULL` | "El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado" |
| RN-095 | Cálculo condicional | Si `DRV_VLOR_AVSDO < DRV_ASGRDO` y `GLOBAL.ADICIONALES = 'N'` se actualiza el valor asegurado a uno menor mediante `PR_CAMBIO_SEGURO` (decisión de la compañía: se actualiza **siempre**; la pregunta al usuario está comentada) | `:DRV_VLOR_AVSDO < :DRV_ASGRDO` | Alerta "Actualizará el valor asegurado a un menor valor del que estaba." |
| RN-096 | Validación de estado | Si `PR_CAMBIO_SEGURO` devuelve mensaje (no nulo) no se iguala el constituido ni el asegurado | `MENSAJE IS NULL` | (el mensaje lo gestiona `PR_CAMBIO_SEGURO`) |
| RN-097 | Validación de campo | Valor avisado mayor o igual al asegurado solo informa | `ELSE` de `DRV_VLOR_AVSDO < DRV_ASGRDO` | "El valor que esta ingresando es mayor al valor asegurado." (`I`) |
| RN-098 | Validación de campo | Concepto de siniestro (`'S'`) con valor avisado > constituido exige concepto de recuperación mensual base (`VPR_VLOR_BSE`) | `:VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'` | "No Existe el Concepto de Recuperacion Mensual para <descripción>" (`TRUE`) |
| RN-099 | Validación de campo | Una recuperación (`'R'`) no puede ingresarse en cero | `:VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0` | "No puede ingresar la recuperación en cero" (también en `VERIFICAR_SIN_ANTERIOR`) |

##### Operaciones de Base de Datos

| Tabla | Operación | Detalle |
|-------|-----------|---------|
| `VLRES_PRDCTO` | SELECT | `VPR_TPO_VLOR` por `VPR_RAM_CDGO = :SNA_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR` |
| `RSGOS_VGNTES` | SELECT | `RVI_FCHA_DSDE_ACTUAL` por item/póliza/clase/ramo (mensaje "NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO" si no existe) |
| Operaciones de `PR_CAMBIO_SEGURO` (inserción de novedad) | — | ver detalle en la sección de `PR_CAMBIO_SEGURO` de F13 |

##### Integraciones

`PR_CAMBIO_SEGURO(OUT MENSAJE)` → `PKG_OPERACION.PRC_VALIDA_MANUAL` y `PKG_OPERACION.PRC_NOVEDADES` (cambio de valor asegurado en el módulo de operación; **código fuente no visible**, detalle de llamadas en esta misma funcionalidad).

##### Triggers y Procedimientos Participantes

```plsql
-- DRV_VLOR_AVSDO: PRE-TEXT-ITEM (7369)
:AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
:AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
:ANT_VLOR_AVSDO := :DRV_VLOR_AVSDO;

-- DRV_VLOR_AVSDO: WHEN-VALIDATE-ITEM (7377)
DECLARE
N_ALERTA NUMBER;
MENSAJE VARCHAR2(1000);
BEGIN
BEGIN
 SELECT VPR_TPO_VLOR INTO :VPR_TPO_VLOR
   FROM VLRES_PRDCTO
  WHERE VPR_RAM_CDGO = :SNA_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR;
EXCEPTION
  WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE('Error consultando el tipo del concepto.','E', FALSE);
END;
IF :VPR_TPO_VLOR = 'S' AND :SYSTEM.RECORD_STATUS IN ('QUERY') AND (:ANT_VLOR_AVSDO !=:DRV_VLOR_AVSDO) AND :ANT_VLOR_AVSDO IS NOT NULL THEN
  :DRV_VLOR_AVSDO := :ANT_VLOR_AVSDO;
  MOSTRAR_MENSAJE('El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado','E',TRUE);
ELSE
 IF :GLOBAL.GENERA = 'N' THEN
  IF :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS <> :AMS.SVE_VSN_VLOR_AVSDO THEN
       BEGIN
--          IF :DRV_VLOR_AVSDO <  :DRV_VLOR_CNSTTDO THEN    (comentado: antes se comparaba contra el constituido)
          IF :DRV_VLOR_AVSDO <  :DRV_ASGRDO THEN
           IF :GLOBAL.ADICIONALES = 'N' THEN
/* POR DECISION DE LA COMPAÑIA DEBE ACTUALIZAR SIEMPRE EL SEGURO DE ARRENDAMIENTO */
--             SET_ALERT_PROPERTY('MSG_PREGUNTA',ALERT_MESSAGE_TEXT,'Desea Actualizar el Valor Asegurado?');   (comentado)
--             N_ALERTA := SHOW_ALERT('MSG_PRECAUCION');                                                       (comentado)
               N_ALERTA := ALERT_BUTTON1;
             IF N_ALERTA = ALERT_BUTTON1 THEN
               IF :DRV_VLOR_AVSDO < :DRV_ASGRDO THEN
                 SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,'Actualizará el valor asegurado a un menor valor del que estaba.');
                 N_ALERTA := SHOW_ALERT('MSG_PRECAUCION');
                 N_ALERTA := ALERT_BUTTON1;                 -- se sobrescribe la respuesta: siempre continúa
                 IF N_ALERTA = ALERT_BUTTON2 THEN
                   NULL;
                 ELSE
                    PR_CAMBIO_SEGURO(MENSAJE);
                    IF MENSAJE IS NULL THEN
                      :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :VSN_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :DRV_ASGRDO := :DRV_VLOR_AVSDO;
                      BEGIN
                        :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                        :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                        :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                        :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) - nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                      END;
                    END IF;
                 END IF;
               ELSE
                  -- rama inalcanzable (la condición IF anterior ya es verdadera por el IF externo)
                  PR_CAMBIO_SEGURO(MENSAJE);
                  IF MENSAJE IS NOT NULL THEN
                    :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;  :DRV_ASGRDO :=:DRV_VLOR_AVSDO;
                    -- (recalcula VSN_VLOR_CNSTTDO y acumulados de constituido)
                  END IF;
               END IF;
             ELSE
               /* SE ADICIONO ESTA PARTE DEL ELSE */
               :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
               -- (recalcula VSN_VLOR_CNSTTDO y acumulados de constituido)
             END IF;
           END IF;
          ELSE
            MOSTRAR_MENSAJE('El valor que esta ingresando es mayor al valor asegurado.','I',FALSE);
            IF :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO THEN
              IF :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S' THEN
                 MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '|| :DSP_DSCRPCION ,'E',TRUE);
              END IF;
            END IF;
          END IF;
       END;
       /* Calcula las sumas a nivel de amparo, siniestro y deuda */
       BEGIN
          :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
          :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) - nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
            -- (recalcula también AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO y SUM_SNA_VLOR_CNSTTDO)
            NULL;
          END IF;
       END;
   END IF;

/* SI ESTAN ACTUALIZANDO EL VALOR AVISADO DEBE ACTUALIZAR DESDE LA FECHA DE INGRESO O DESDE LA FECHA DE MORA */
  IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_AVSDO != :DRV_VLOR_AVSDO THEN
   BEGIN
     SELECT RVI_FCHA_DSDE_ACTUAL INTO :DRV_FCHA_DSDE1
       FROM RSGOS_VGNTES
      WHERE RVI_NMRO_ITEM = :SNA_NMRO_ITEM AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA
        AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA AND RVI_RAM_CDGO = :SNA_RAM_CDGO;
   EXCEPTION
      WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE('NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO','E',FALSE);
   END;
   IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN :DRV_FCHA_DSDE1 := :DVA_FCHA_MRA; END IF;
   :DRV_FCHA_HSTA1 := ADD_MONTHS(:DRV_FCHA_DSDE1,:VSN_PRDOS)-1;
   MOSTRAR_MENSAJE('cambio la fecha hasta','E',true);       -- mensaje de depuración con raise TRUE
   :DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO;
  END IF;
  END IF;
END IF;

IF :VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN
  MOSTRAR_MENSAJE('No puede ingresar la recuperación en cero','E',TRUE);
END IF;
END;
```

**Variables locales:** `N_ALERTA NUMBER`, `MENSAJE VARCHAR2(1000)` (OUT de `PR_CAMBIO_SEGURO`).

**Inconsistencias / gotchas de F13:**

1. **Mensaje de depuración con `TRUE`:** `MOSTRAR_MENSAJE('cambio la fecha hasta','E',true)` se ejecuta siempre que cambia el valor avisado en registro `CHANGED`; con `TRUE` levanta `FORM_TRIGGER_FAILURE`, por lo que la línea `:DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO;` posterior queda sin ejecutar.
2. **Alerta inoperante:** la respuesta del usuario a `MSG_PRECAUCION` se descarta (`N_ALERTA := ALERT_BUTTON1` tras `SHOW_ALERT`); la rama `ALERT_BUTTON2 → NULL` es inalcanzable. El `SHOW_ALERT` solo informa. Por el mismo motivo (`N_ALERTA := ALERT_BUTTON1` fijo antes de evaluar `IF N_ALERTA = ALERT_BUTTON1`) el `ELSE` marcado "SE ADICIONO ESTA PARTE DEL ELSE" tampoco se ejecuta nunca. La sangría del fuente es engañosa: el `ELSE` que sigue a la rama `BUTTON2` pertenece a `IF :DRV_VLOR_AVSDO < :DRV_ASGRDO` (según el conteo de `END IF`).
3. **Código inalcanzable:** el `ELSE` interno que invoca `PR_CAMBIO_SEGURO` con `IF MENSAJE IS NOT NULL` (lógica invertida respecto a la rama principal) nunca se ejecuta porque la condición `DRV_VLOR_AVSDO < DRV_ASGRDO` ya se cumplió en el `IF` externo.
4. **Sin efecto cuando `GLOBAL.ADICIONALES <> 'N'`:** la condición externa de `ADICIONALES = 'N'` no tiene `ELSE`; con amparos adicionales el valor menor al asegurado no ejecuta `PR_CAMBIO_SEGURO` ni iguala el constituido (los `END IF` consecutivos delimitan esta estructura; confirmado por el conteo de bloques del trigger).
5. **Comentario heredado:** `DRV_VLOR_AVSDO` arrastra `ITEM NAME VSN_VLOR` / "Valor del siniestro" (ver F11).
6. La condición `AMS.SVE_VSN_VLOR_AVSDO` se compara con `DRV_VLOR_AVSDO × VSN_PRDOS` (valor total) mientras `ANT_VLOR_AVSDO` se compara con `DRV_VLOR_AVSDO` (mensual): dos referencias de "valor previo" distintas en el mismo trigger.

---


<!-- doc L6650-L7003 -->
### F14. Liquidación (Envío y Cambio) y Deducibles (`PR_ENVIA_LIQUIDACION`, `PR_CAMBIA_LIQUIDACION`, `INSERTA_CONCEPTO_DEDUCIBLE`, `FU_BORRA_LIQ`, `FU_BORRA_AMNTOS`, `PR_BORRA_VALOR`)

#### Descripción

Al insertar o actualizar un concepto de siniestro `'01'`/`'02'` (canon/cuota) en `VSN`, la forma genera la **liquidación** que paga al inmobiliario: calcula el valor diario, aplica el **deducible** (`DEDUCIBLES`), el número de días (base mes de 30, `FU_RESTA_MES30`) y crea los registros de liquidación (`INSERTA_CONCEPTO_LIQUIDACION`, tipo `'04'`, *código fuente no visible*) y de deducible (`INSERTA_CONCEPTO_DEDUCIBLE` → `VLRES_DDAS`). Hay dos variantes:

- `PR_ENVIA_LIQUIDACION` (línea 10899, ≈620 líneas): flujo normal. Se invoca desde `VSN` `POST-UPDATE` (si `SNA_DSCRPCION_ESTDO <> 'A'`) y `VSN` `POST-INSERT` (conceptos `'01'`/`'02'`).
- `PR_CAMBIA_LIQUIDACION` (línea 14212): flujo de **avisos con aumento entre meses** (`SNA_DSCRPCION_ESTDO = 'A'`). Primero **borra** las liquidaciones previas pendientes del siniestro y luego las regenera.

Los borrados auxiliares (`PR_BORRA_VALOR`, `FU_BORRA_AMNTOS`, `FU_BORRA_LIQ`) se disparan al eliminar un concepto (`VSN` `POST-DELETE`/`KEY-DELREC`, F11).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["VSN POST-UPDATE o POST-INSERT concepto 01 o 02"] --> B{"SNA_DSCRPCION_ESTDO = A?"}
    B -->|"Si"| C["PR_CAMBIA_LIQUIDACION"]
    B -->|"No"| D["PR_ENVIA_LIQUIDACION"]
    C --> C1["DELETE VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES pendientes tipo 04"]
    C1 --> E
    D --> D1{"DRV_VLOR1 = DRV_VLOR2?"}
    D1 -->|"Si"| D2["Unifica periodos: VLOR1 + VLOR2, DIAS1 + DIAS2, fechas"]
    D1 -->|"No"| E
    D2 --> E["Periodo 1: MENOR_VLOR = min VLOR1, VLOR_AVSDO"]
    E --> F{"TAP_TPO_TSA?"}
    F -->|"M"| G["MENOR_VLOR / 30, HSTA no mayor a DVA_FCHA_DSCPCION, DIAS = FU_RESTA_MES30"]
    F -->|"U"| H["HSTA1 = DSDE1"]
    G --> I["DEDUCIBLE = DEDUCIBLES ... "]
    H --> I
    I --> J["MENOR_VLOR = MENOR_VLOR - DEDUCIBLE"]
    J --> K{"MENOR_VLOR mayor a 0?"}
    K -->|"No"| X["Error: valor menor que deducible minimo"]
    K -->|"Si"| L["INSERTA_CONCEPTO_LIQUIDACION tipo 04"]
    L --> M["INSERTA_CONCEPTO_DEDUCIBLE: VLRES_DDAS"]
    M --> N["Repite para periodo 2 si DRV_FCHA_DSDE2 y DRV_VLOR2 mayor a 0"]
```

#### Campos Involucrados

| Bloque | Ítem | Uso |
|--------|------|-----|
| VSN | `DRV_VLOR1`, `DRV_VLOR2`, `DRV_FCHA_DSDE1/HSTA1`, `DRV_FCHA_DSDE2/HSTA2`, `DRV_DIAS1`, `DRV_DIAS2`, `DRV_VLOR_AVSDO`, `VSN_PRDOS`, `VSN_CNCPTO_VLOR` | Períodos, valores y fechas a liquidar |
| AMS | `TAP_TPO_TSA`, `AMS_CDGO_AMPRO` | Tipo de tarifa (`M` mensual, `U` única) y amparo |
| SNA | `SNA_NMRO_ITEM`, `SNA_PRDO`, `SNA_NMRO_SNSTRO`, `SNA_FCHA_PGO`, `SNA_FCHA_AVSO`, `SNA_DSCRPCION_ESTDO` | Clave de liquidación |
| DVA | `DVA_FCHA_MRA`, `DVA_FCHA_DSCPCION` | Mora y tope por fecha de desocupación |
| GLOBAL | `VLDO`, `CAMBIO_FECHA`, `RETIRO` | Control del cálculo de días y fechas |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-215 | Cálculo condicional | Tipo de liquidación fijo `'04'` | `TPO_LQDCION := '04'` | — |
| RN-216 | Cálculo condicional | Si ambos períodos tienen el mismo valor (`DRV_VLOR1 = DRV_VLOR2`) se unifican en un solo período (suma valores y días) y se reubican las fechas según el día de mora | `IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN :VSN.DRV_VLOR1 := … + …; DRV_DIAS1 := DIAS1 + DIAS2; … ` | — |
| RN-217 | Cálculo condicional | Siniestros fraccionados: si `DRV_DIAS1 = 30` y `DRV_DIAS2 = 0` pero el rango real supera 30 días y la mora es día `01`, se resta un día a `DRV_FCHA_HSTA1` (pruebas pagos anticipados GGM 04/02/2013) | `IF :VSN.DRV_DIAS1 = 30 AND :VSN.DRV_DIAS2 = 0 AND :VSN.DRV_FCHA_HSTA1 - :VSN.DRV_FCHA_DSDE1 > 30` | — |
| RN-218 | Cálculo condicional | El valor a liquidar es el **menor** entre el valor del período y el valor avisado (con ajuste por Mantis 1982 del 11/11/2011: si ambos períodos son distintos de cero toma el mayor de los dos) | `IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO ELSE MENOR_VLOR := :VSN.DRV_VLOR1` | — |
| RN-219 | Cálculo condicional | Tarifa mensual (`TAP_TPO_TSA = 'M'`): valor diario = valor/30 y la fecha hasta no puede exceder la fecha de desocupación; tarifa única (`'U'`): `DRV_FCHA_HSTA1 := DRV_FCHA_DSDE1` | `MENOR_VLOR := MENOR_VLOR/30; IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION` | — |
| RN-220 | Cálculo condicional | Días de liquidación con base de mes de 30 (`FU_RESTA_MES30`); si `VSN_PRDOS = 2` usa `DSDE1`; si `CAMBIO_FECHA = 'N'` y `RETIRO = 'S'` usa `DSDE1`; si `CAMBIO_FECHA = 'N'` y no es retiro y `HSTA1 < ADD_MONTHS(DSDE1,1)` con `SNA_DSCRPCION_ESTDO != 'A'` adelanta `DESDE` un mes | `ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN … ADD_MONTHS(:DRV_FCHA_DSDE1, 1)` | `MENSAJE` de `FU_RESTA_MES30` (`E`, `FALSE`, con `CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK)` y `PRESENTACION`) |
| RN-221 | Cálculo condicional | Deducible por `DEDUCIBLES(solicitud, póliza, amparo, clase, valor, sucursal, compañía, ramo, fecha de aviso, NULL, OUT mensaje)` y el valor liquidado es `MENOR_VLOR − DEDUCIBLE` | `MENOR_VLOR := MENOR_VLOR - DEDUCIBLE` | `MENSAJE` de `DEDUCIBLES` (`E`, raise TRUE) |
| RN-222 | Validación de estado | No se liquida si el valor neto es ≤ 0 | `ELSE MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E',TRUE)` | "El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro" |
| RN-223 | Validación de campo | No se pueden liquidar más de 60 días en una sola liquidación | `IF :DRV_DIAS1 > 60 THEN` | "Error va una liquidación pagando más de 60 días" (`E`, raise TRUE) |
| RN-224 | Cálculo condicional | Año bisiesto (Mantis 42975 GGM 26/02/2015-2016): si el fin del período cae en febrero bisiesto y la mora es día 29, se suma un día a la fecha hasta (período 1) o se resta un día a los días (período 2); si la mora es día 30 se suma un día a los días | `IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S'` | — |
| RN-225 | Integridad | La liquidación se inserta con `INSERTA_CONCEPTO_LIQUIDACION(…, MENOR_VLOR, MENOR_VLOR, 'G', :SNA_FCHA_PGO, MENSAJE)` y un `MENSAJE` no nulo aborta | `IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE('No se Realizo la Liquidacion ','E',TRUE)` | "No se Realizo la Liquidacion " |
| RN-226 | Integridad | El deducible calculado se registra como deuda del concepto de deducible asociado (`VPR_TPO_VLOR = 'D'` y `VPR_VLOR_BASE = concepto`) | `INSERTA_CONCEPTO_DEDUCIBLE` | "Error insertando valores deudas. "‖`SQLERRM` / "Error Actualizando en valores deudas. "‖`SQLERRM` |
| RN-227 | Cálculo condicional | `PR_CAMBIA_LIQUIDACION` borra antes las liquidaciones **pendientes** (estado `'01'`) del concepto y el período y fuerza `DRV_VLOR1 := DRV_VLOR_AVSDO × VSN_PRDOS`, `DRV_VLOR2 := 0`, `DRV_DIAS1 := VSN_PRDOS × 30` (mantis 5973 y 6400, 12/04/2012) | `DELETE VLRES_LQDCION … EXISTS (… LQT_ESTDO_LQDCION = '01')`; `DELETE LQDCNES_DTLLE`; `DELETE LQDCNES` | "Error borrando los valores de las liquidaciones." (`E`, raise TRUE); los otros dos `DELETE` ignoran errores |
| RN-228 | Validación de campo | En `PR_CAMBIA_LIQUIDACION` la fecha desde de cada período no puede ser menor a la fecha de mora (G.G.M. 17/08/2011 solicitud 4878494: se cambió la mora sin dar Enter y la liquidación quedó pagando julio y agosto) | `IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA` | "La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora.." (`E`, raise TRUE) |
| RN-229 | Integridad | Borrado de un concepto: `PR_BORRA_VALOR` elimina el concepto base de liquidación (`VSN_LQDCION = '02'`, Mantis G.G.M. 23/02/2011) y las filas pendientes de `VLRES_LQDCION`; `FU_BORRA_AMNTOS` borra los aumentos del concepto; `FU_BORRA_LIQ` borra liquidaciones pendientes (`LQDCNES_DTLLE`, `LQDCNES`) | ver código | "Error al borrar la tabla de aumentos "‖`sqlerrm` / "Error borrando los valores de la liquidación "‖`sqlerrm` |

#### Operaciones de Base de Datos

| Operación | Tabla | Detalle |
|-----------|-------|---------|
| INSERT | `VLRES_LQDCION` / `LQDCNES_DTLLE` / `LQDCNES` | Vía `INSERTA_CONCEPTO_LIQUIDACION` (*código fuente no visible*) |
| UPDATE / INSERT | `VLRES_DDAS` | `INSERTA_CONCEPTO_DEDUCIBLE`: deducible como deuda (`'G'`, `VLD_NMRO_PGOS=0`) |
| DELETE | `VLRES_LQDCION` | `PR_BORRA_VALOR`, `PR_CAMBIA_LIQUIDACION`, `FU_BORRA_LIQ` (con `EXISTS` sobre `LQDCNES_DTLLE` en estado `'01'`) |
| DELETE | `LQDCNES_DTLLE`, `LQDCNES` | `PR_CAMBIA_LIQUIDACION`, `FU_BORRA_LIQ` (errores ignorados con `NULL`) |
| DELETE | `VLRES_SNSTROS` | `PR_BORRA_VALOR`: concepto base `:VPR_VLOR_BSE` con `VSN_LQDCION='02'` |
| DELETE | `AMNTOS_SNSTROS` | `FU_BORRA_AMNTOS` |
| SELECT | `VLRES_PRDCTO` | cursor de `INSERTA_CONCEPTO_DEDUCIBLE` (`VPR_TPO_VLOR = 'D' AND VPR_VLOR_BASE = CONCEPTO`) |

#### Integraciones

`DEDUCIBLES`, `INSERTA_CONCEPTO_LIQUIDACION`, `FU_RESTA_MES30`, `F_ESBISIESTO`, `FECHA_RETIRO_SEG` (*todas código fuente no visible*; contratos por uso: `DEDUCIBLES(solicitud, póliza, amparo, clase, valor, sucursal, compañía, ramo, fecha_aviso, NULL, OUT mensaje) RETURN NUMBER`; `FECHA_RETIRO_SEG(solicitud, póliza, clase, ramo, '01') RETURN DATE`; `F_ESBISIESTO(fecha) RETURN 'S'/'N'`; `INSERTA_CONCEPTO_LIQUIDACION(solicitud, período, siniestro, desde, hasta, tipo_liq, usuario, días, mora, ramo, amparo, concepto, valor, valor_original, origen 'G'/'A', fecha_pago, OUT mensaje)`), `PRESENTACION`, `CLEAR_FORM`.

#### Código real — `PR_ENVIA_LIQUIDACION` (10899): bloque inicial y período 1 (rama `DRV_VLOR1 = DRV_VLOR2`)

```plsql
PROCEDURE PR_ENVIA_LIQUIDACION IS
BEGIN
  DECLARE
    MENSAJE     VARCHAR2(100);
    MENOR_VLOR  NUMBER(18, 2);
    DEDUCIBLE   NUMBER(18, 2);
    TPO_LQDCION VARCHAR2(4);
    DESDE       DATE;
  BEGIN
    TPO_LQDCION := '04';
    IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN
      :VSN.DRV_VLOR1 := :VSN.DRV_VLOR1 + :VSN.DRV_VLOR2;
      :VSN.DRV_VLOR2 := 0;
      :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 + :VSN.DRV_DIAS2;
      IF :GLOBAL.VLDO = 'N' THEN 
        IF TO_CHAR(:DVA_FCHA_MRA, 'DD') = '01' THEN
          :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2;
        ELSE
          IF :VSN.DRV_FCHA_DSDE1 != :VSN.DRV_FCHA_DSDE2 THEN
            IF :VSN.DRV_FCHA_HSTA2 < :VSN.DRV_FCHA_DSDE1 THEN
              :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2;
            ELSE
              :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA2;
            END IF;
          END IF;
        END IF;
      END IF;  
      :VSN.DRV_FCHA_HSTA2 := NULL;
      :VSN.DRV_FCHA_DSDE2 := NULL;
    END IF;
    -- Se incluye la validación para los fraccionados porque estaba tomado 59 dias. Pruebas pagos anticipados GGM. 04/02/2013
    IF :VSN.DRV_DIAS1 = 30 AND :VSN.DRV_DIAS2 = 0 AND :VSN.DRV_FCHA_HSTA1 - :VSN.DRV_FCHA_DSDE1 > 30 THEN
      IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN
        :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA1 - 1;
      END IF;
    END IF;
    IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN
      IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN
        IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO; ELSE MENOR_VLOR := :VSN.DRV_VLOR1; END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION; END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, :DRV_FCHA_DSDE1, MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE1;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, :DRV_FCHA_DSDE1, MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE); CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK); PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE1;
            ELSE
              IF :DRV_FCHA_HSTA1 < ADD_MONTHS(:DRV_FCHA_DSDE1, 1) AND :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE1, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE1;
              END IF;
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, DESDE, MENSAJE);
            END IF;
          ELSE
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, :DRV_FCHA_DSDE1, MENSAJE);
            DESDE      := :DRV_FCHA_DSDE1;
          END IF;
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO; ELSE MENOR_VLOR := :VSN.DRV_VLOR1; END IF;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM, :SNA.SNA_NMRO_PLZA, :AMS.AMS_CDGO_AMPRO, :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR, :PARAMETER.P_CODIGO_SUCURSAL, :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO, :SNA_FCHA_AVSO, NULL, MENSAJE);
        IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE); END IF;
        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;
        IF MENOR_VLOR > 0 THEN
          IF :DRV_DIAS1 > 60 THEN MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días','E', TRUE); END IF;
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM, :SNA_PRDO, :SNA_NMRO_SNSTRO, DESDE, :DRV_FCHA_HSTA1,
                                       TPO_LQDCION, :PARAMETER.P_CODIGO_USUARIO, :DRV_DIAS1, :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO, :AMS_CDGO_AMPRO, :VSN_CNCPTO_VLOR, MENOR_VLOR, MENOR_VLOR,
                                       'G', :SNA_FCHA_PGO, MENSAJE);
          IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE); END IF;
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM, :DVA_FCHA_MRA, :SNA_RAM_CDGO, :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO, :PARAMETER.P_CODIGO_USUARIO, :VSN_CNCPTO_VLOR, DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E', TRUE);
        END IF;
      END IF;
      -- (período 2: bloque simétrico con DRV_FCHA_DSDE2 / DRV_VLOR2 / DRV_DIAS2 / DRV_FCHA_HSTA2)
    ELSE
      -- Rama VLOR1 <> VLOR2: período 1 y período 2 se liquidan por separado (ver bloque siguiente)
      NULL;
    END IF;
  END;
END;
```

**Rama `DRV_VLOR1 <> DRV_VLOR2` (fraccionados) — diferencias reales respecto a la anterior:**

```plsql
-- Período 1: si VLOR1 >= VLOR_AVSDO y ambos períodos son distintos de cero se toma VLOR1, si no VLOR_AVSDO
IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
  IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN MENOR_VLOR := :VSN.DRV_VLOR1;
  ELSE MENOR_VLOR := :VSN.DRV_VLOR_AVSDO; END IF;
ELSE MENOR_VLOR := :VSN.DRV_VLOR1; END IF;
-- ... mismo cálculo de días/deducible ...
-- MANTIS 42975 GGM 26/02/2015
IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S' THEN
  IF TO_CHAR(:DVA_FCHA_MRA,'DD') IN ('29') THEN :DRV_FCHA_HSTA1 := :DRV_FCHA_HSTA1 + 1;
  ELSIF TO_CHAR(:DVA_FCHA_MRA,'DD') = '30' THEN :DRV_DIAS1 := :DRV_DIAS1 + 1; END IF;
END IF;
INSERTA_CONCEPTO_LIQUIDACION(… DESDE, :DRV_FCHA_HSTA1, … :DRV_DIAS1 …);

--RE OJO DAP. SOLO PARA LOS QUE SON RETIRADOS Y ADEMAS FRACCIONADOS.
IF :VSN.DRV_FCHA_DSDE2 IS NULL AND TO_CHAR(:DVA_FCHA_MRA, 'DD') <> '01' AND :GLOBAL.RETIRO = 'S' THEN
  :VSN.DRV_FCHA_DSDE2 := :DVA_FCHA_MRA;
  BEGIN
    :VSN.DRV_FCHA_HSTA2 := FECHA_RETIRO_SEG(:DVA_NMRO_SLCTUD, :DVA_NMRO_PLZA, :DVA_CLSE_PLZA, :DVA_RAM_CDGO, '01') - 1;
  EXCEPTION
    WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo ' || SQLERRM,'e',TRUE);
  END;
END IF; --HASTA AQUI DAP. REOJO.

-- SEGUN MANTIS 1982 (solicitud 4477859): ambas liquidaciones quedaban con el mismo valor; ahora toma el mayor
-- G.G.M. 11/11/2011
IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0 THEN
  IF :VSN.DRV_VLOR2 >= :VSN.DRV_VLOR_AVSDO THEN
    IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN
      IF :VSN.DRV_VLOR1 < :VSN.DRV_VLOR2 THEN MENOR_VLOR := :VSN.DRV_VLOR2; ELSE MENOR_VLOR := :VSN.DRV_VLOR1; END IF;
    ELSE MENOR_VLOR := :VSN.DRV_VLOR_AVSDO; END IF;
  ELSE MENOR_VLOR := :VSN.DRV_VLOR2; END IF;
  -- ... días, deducible ...
  BEGIN   
    -- MANTIS 42975 GGM 26/02/2016
    IF TO_CHAR(:DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA2) = 'S' THEN 
      IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '29' THEN :DRV_DIAS2 := :DRV_DIAS2 - 1; END IF;
    END IF;
    INSERTA_CONCEPTO_LIQUIDACION(… DESDE, :DRV_FCHA_HSTA2, … :DRV_DIAS2 …);
    IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE); END IF;
  EXCEPTION
    WHEN OTHERS THEN MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
  END;
  INSERTA_CONCEPTO_DEDUCIBLE(…);
END IF;
```

**Variables locales de `PR_ENVIA_LIQUIDACION`:** `MENSAJE VARCHAR2(100)`, `MENOR_VLOR NUMBER(18,2)`, `DEDUCIBLE NUMBER(18,2)`, `TPO_LQDCION VARCHAR2(4)`, `DESDE DATE`.

**Gotchas de `PR_ENVIA_LIQUIDACION` / `PR_CAMBIA_LIQUIDACION`:**

1. **Ramas duplicadas (≈4 veces)** del mismo cálculo (período 1/período 2 × `VLOR1 = VLOR2` / `VLOR1 <> VLOR2`); las diferencias efectivas son: la elección de `MENOR_VLOR`, el tratamiento bisiesto y la validación del `MENSAJE` devuelto por `FU_RESTA_MES30`, que **no se evalúa** en varias rutas (p. ej. la ruta `CAMBIO_FECHA = 'N'` sin retiro del período 1 en la rama `VLOR1 = VLOR2`, y la ruta `ELSE` de `CAMBIO_FECHA`).
2. **`DESDE` puede quedar sin asignar** si `TAP_TPO_TSA` no es `'M'` (ni `'U'`): en la rama `'U'` no se asigna `DESDE` y se pasa a `INSERTA_CONCEPTO_LIQUIDACION` con valor `NULL` (la rama `'U'` sólo fija `DRV_FCHA_HSTA1 := DRV_FCHA_DSDE1`).
3. **Período 2, rama `'U'`:** usa `DRV_VLOR1` / `DRV_FCHA_HSTA1 := DRV_FCHA_DSDE1` (copiado del período 1) en lugar de `DRV_VLOR2`/`HSTA2`; el comentario `-- MENOR_VLOR := :VSN.DRV_VLOR_AVSDO` indica una versión anterior.
4. **Validación de 60 días solo sobre `DRV_DIAS1`:** en los bloques de período 2 también se evalúa `:DRV_DIAS1 > 60` (no `DRV_DIAS2`).
5. **Validación `DESDE < DVA_FCHA_MRA` comentada** en `PR_ENVIA_LIQUIDACION` ("Se espera respuesta para saber si se quita esta condición") pero **activa** en `PR_CAMBIA_LIQUIDACION` y `PR_CORREGIR_LIQ_AUMENTOS`.
6. **Bloques `UP_VLDAR_RGSTRO_SNSTRO`/`GLOBAL.VLDO = 'S'` comentados** al inicio de `PR_ENVIA_LIQUIDACION`.
7. **`TIPO_LQDCION = '04'` fijo** en todas las variantes; el `DELETE LQDCNES … LQD_TPO_LQDCION = '04'` de `PR_CAMBIA_LIQUIDACION` y `FU_BORRA_LIQ` también (en los `DELETE` de `VLRES_LQDCION` el filtro por tipo está comentado: Mantis G.G.M. 23/02/2011, para borrar todos los tipos).
8. **Excepción silenciosa:** en `PR_CAMBIA_LIQUIDACION` los `DELETE` de `LQDCNES_DTLLE` y `LQDCNES` hacen `WHEN OTHERS THEN NULL` (errores ignorados; mensaje comentado).

#### Código real — `INSERTA_CONCEPTO_DEDUCIBLE` (13031)

```plsql
PROCEDURE INSERTA_CONCEPTO_DEDUCIBLE (NMRO_SLCTUD NUMBER, FCHA_MRA DATE, RAM_CDGO VARCHAR2, SNSTRO NUMBER,
                                      CDGO_AMPRO VARCHAR2, USUARIO VARCHAR2, CONCEPTO VARCHAR2, DEDUCIBLE NUMBER) IS
  CURSOR C_VLRES_PRDCTO IS
    SELECT VPR_CDGO,VPR_DSCRPCION FROM VLRES_PRDCTO
     WHERE VPR_RAM_CDGO = RAM_CDGO AND VPR_TPO_VLOR = 'D' AND VPR_VLOR_BASE = CONCEPTO;
  CODIGO      VARCHAR2(4);
  DESCRIPCION VARCHAR2(50);
BEGIN
  OPEN C_VLRES_PRDCTO;
  LOOP
    FETCH C_VLRES_PRDCTO INTO CODIGO, DESCRIPCION;
    IF C_VLRES_PRDCTO%NOTFOUND THEN EXIT;
    ELSE
      BEGIN
        UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = DEDUCIBLE
         WHERE VLD_CNCPTO_VLOR = CODIGO AND VLD_NMRO_SNSTRO = SNSTRO AND VLD_RAM_CDGO = RAM_CDGO
           AND VLD_FCHA_MRA = FCHA_MRA AND VLD_CDGO_AMPRO = CDGO_AMPRO;
        IF SQL%NOTFOUND THEN
          BEGIN
            INSERT INTO VLRES_DDAS
            VALUES(NMRO_SLCTUD, FCHA_MRA, RAM_CDGO, CODIGO, SNSTRO, CDGO_AMPRO, 0, DEDUCIBLE, 0, USUARIO, SYSDATE, 'G', 0);
            if sql%notfound then mostrar_mensaje('No inserto en valores deudas', 'e',false); end if;
          EXCEPTION
            WHEN OTHERS THEN MOSTRAR_MENSAJE('Error insertando valores deudas. '||sqlerrm, 'E', FALSE);
          END;            
        END IF;
      EXCEPTION
        WHEN OTHERS THEN MOSTRAR_MENSAJE('Error Actualizando en valores deudas. '||sqlerrm, 'E', FALSE);
      END;
    END IF;
  END LOOP;
  CLOSE C_VLRES_PRDCTO;
END;
```

**Gotcha:** `VPR_VLOR_BASE` (con `E`) en este cursor frente a `VPR_VLOR_BSE` (sin `E`) en el resto del código (`PR_DESCRIBE_CONCEPTO`, `PR_BORRA_VALOR`, LOV): **dos grafías de la misma columna** en el mismo fuente (una de ellas puede corresponder a una vista o ser un error; no verificable desde el `.fmt`).

#### Código real — `PR_BORRA_VALOR` (10832), `FU_BORRA_AMNTOS` (14498), `FU_BORRA_LIQ` (14517)

```plsql
PROCEDURE PR_BORRA_VALOR IS
BEGIN
  DELETE VLRES_SNSTROS
   WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE
     AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_LQDCION = '02';
-- SE ELIMINA EN EL WHERE EL TIPO DE LIQUIDACION YA QUE SOLO BORRABA LOS TIPOS 04 Y LOS DEMAS NO. G.G.M. 23/02/2011     
  DELETE FROM VLRES_LQDCION
   WHERE VLQ_NMRO_SLCTUD = :SNA_NMRO_ITEM
   -- AND VLQ_TPO_LQDCION = '04' 
     AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :VSN_RAM_CDGO AND VLQ_CDGO_AMPRO = :VSN_CDGO_AMPRO
     AND VLQ_CNCPTO_VLOR = :VSN_CNCPTO_VLOR
     AND EXISTS (SELECT * FROM LQDCNES_DTLLE
                  WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
                    AND LQT_PRDO = VLQ_PRDO AND LQT_SERIE = VLQ_SERIE
                    AND LQT_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND LQT_ESTDO_LQDCION = '01');
END;

PROCEDURE FU_BORRA_AMNTOS(RAMO VARCHAR2, SINIESTRO NUMBER, SOLICITUD NUMBER,CONCEPTO VARCHAR2) IS
BEGIN
  DELETE AMNTOS_SNSTROS
   WHERE AMN_NMRO_SNSTRO = SINIESTRO AND AMN_RAM_CDGO = RAMO AND AMN_SLCTUD = SOLICITUD AND AMN_CNCPTO = CONCEPTO;
EXCEPTION
  WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al borrar la tabla de aumentos '||sqlerrm,'E',TRUE);
END;

PROCEDURE FU_BORRA_LIQ(RAMO VARCHAR2,AMPARO VARCHAR2,SINIESTRO NUMBER, SOLICITUD NUMBER,CONCEPTO VARCHAR2) IS
BEGIN
  BEGIN
    DELETE VLRES_LQDCION
     WHERE VLQ_NMRO_SLCTUD = SOLICITUD
     --  AND VLQ_TPO_LQDCION = '04'
       AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = RAMO AND VLQ_CDGO_AMPRO = AMPARO AND VLQ_CNCPTO_VLOR = CONCEPTO
       AND EXISTS (SELECT * FROM LQDCNES_DTLLE
                    WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
                      AND LQT_PRDO = VLQ_PRDO AND LQT_SERIE = VLQ_SERIE
                      AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_ESTDO_LQDCION = '01');
  EXCEPTION
    WHEN OTHERS THEN MOSTRAR_MENSAJE('Error borrando los valores de la liquidación '||sqlerrm,'E',TRUE);
  END;
  BEGIN
    DELETE LQDCNES_DTLLE
     WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_TPO_LQDCION = '04' AND LQT_PRDO = :SNA_PRDO
       AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_RAM_CDGO = RAMO;
  EXCEPTION
    WHEN OTHERS THEN NULL;
  END;
  BEGIN
    DELETE LQDCNES
     WHERE LQD_NMRO_SLCTUD = SOLICITUD AND LQD_TPO_LQDCION = '04' AND LQD_PRDO = :SNA_PRDO;
  EXCEPTION
    WHEN OTHERS THEN NULL;
  END;   
END;
```

**Gotchas de los borrados:**

1. `PR_BORRA_VALOR` no tiene manejo de excepciones: cualquier error propaga ORA-xxxx al trigger `POST-DELETE` de `VSN`.
2. `FU_BORRA_LIQ` borra `LQDCNES_DTLLE` por (solicitud, tipo `'04'`, período, siniestro, ramo) **sin filtrar el estado** `'01'` (a diferencia de `VLRES_LQDCION`, que sólo borra si existe detalle pendiente `'01'`): puede borrar detalles ya pagados del período.
3. El nombre `FU_*` (función) pero son `PROCEDURE` y retornan nada: nomenclatura heredada.

---

