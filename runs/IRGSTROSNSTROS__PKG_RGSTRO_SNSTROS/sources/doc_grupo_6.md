<!-- doc L7004-L7768 -->
### F15. Guardado de la Forma — `KEY-COMMIT`: Validaciones, Deuda (`VLRES_DDAS`), `SNSTROS_NUEVOS`, Responsable de Cobro y `COMMIT`

#### Descripción

El trigger de forma `KEY-COMMIT` (líneas 186–667, ≈480 líneas) reemplaza la acción estándar "Guardar" de Oracle Forms. Antes de que el `POST` del bloque (que inserta `AVSOS_SNSTROS` → `AMPROS_SNSTROS` → `VLRES_SNSTROS` y dispara `GUARDAR_ARRENDATARIOS`, F6, y los `POST-INSERT` de F11) y del `COMMIT` final se ejecuten, `KEY-COMMIT`:

1. Valida la **fecha de mora contra la vigencia de la póliza** (día del mes) y que la póliza **individual** esté vigente.
2. Verifica que no haya otro siniestro cercano o ya pagado (`VERIFICAR_SIN_ANTERIOR`, `PR_VALIDA_PAGO_ANTERIOR`).
3. Exige que el usuario confirme cambios de fecha de mora/aviso (`ANT_FCHA_MRA`, `GLOBAL.CAMBIO_FECHA`).
4. Ejecuta `POST;` (envía a la BD los cambios del formulario) y, ya con el siniestro insertado, valida la fecha desde de la liquidación (Mantis 68851).
5. **Iguala el canon y la cuota** entre el seguro y las indemnizaciones (`VALIDA_SEGURO_INDEMNIZA` → inserts en `AMNTOS_SNSTROS` con novedad `'12'`).
6. Si el aviso fue realmente creado (`VALIDAR_DVA = 'N'`): `VALIDAR_CUOTA`, `VALIDA_CNCPTO_SIN`, `FU_ACTUALIZA_DEUDA`, y si la deuda existe: `SNSTROS_NUEVOS`, **límite de cobertura** con objeción (F16), ajuste de deuda por la diferencia, **responsable del caso** en `CARPETA_UBICACION`, completar `VLRES_DDAS`, tipo de siniestro.
7. **Reservas** (F17) para pólizas tipo `'C'`.
8. `COMMIT` único y regreso a `DVA_NMRO_SLCTUD`.

Los `COMMIT` internos fueron comentados por JRIO el 26/06/2019 ("manejo de errores"): **el único `COMMIT` activo es el final**.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["KEY-COMMIT"] --> B{"SNA_POLIZA_SIMON no nulo?"}
    B -->|"Si"| C["SELECT PLZAS: POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL"]
    C --> D{"Dia de DVA_FCHA_MRA distinto del dia de la vigencia?"}
    D -->|"Si"| E["Error dia de mora diferente + CLEAR_FORM"]
    D -->|"No"| F
    B -->|"No"| F{"TIPO_POLIZA = I y POL_FCHA_HSTA_ACTUAL menor o igual a mora?"}
    F -->|"Si"| G["Error: poliza Individual no vigente"]
    F -->|"No"| H["VERIFICAR_SIN_ANTERIOR"]
    H --> I["PR_VALIDA_PAGO_ANTERIOR = S?"]
    I -->|"Si"| J["Error: rango ya pagado + CLEAR_FORM"]
    I -->|"No"| K{"Cambio la fecha de mora sin Enter?"}
    K -->|"Si"| L["Error: digite enter"]
    K -->|"No"| M{"SNA_FCHA_AVSO distinto de DRV_FCHA_AVISO?"}
    M -->|"Si"| N["Error: fecha de aviso diferente"]
    M -->|"No"| O["POST"]
    O --> P["Mantis 68851: fecha desde de la liquidacion vs mora (poliza I, VLDO = N)"]
    P --> Q["VALIDA_SEGURO_INDEMNIZA 01 y 02, INSERT AMNTOS_SNSTROS novedad 12"]
    Q --> R{"VALIDAR_DVA = N?"}
    R -->|"No"| ERR1["Error creando el aviso del siniestro + CLEAR_FORM + PRESENTACION"]
    R -->|"Si"| S["VALIDAR_CUOTA, VALIDA_CNCPTO_SIN"]
    S --> T{"FU_ACTUALIZA_DEUDA?"}
    T -->|"No"| ERR2["La Deuda no se Genero + CLEAR_FORM"]
    T -->|"Si"| U{"VALIDAR_DEUDA = N?"}
    U -->|"Si"| V["COUNT VLRES_DDAS = 0 ? error : SNSTROS_NUEVOS, limite cobertura, ajuste deuda, CARPETA_UBICACION, C_DEUDA, tipo R"]
    V --> W["Reservas poliza C"]
    W --> X["COMMIT; GO_BLOCK DVA; GO_ITEM DVA_NMRO_SLCTUD"]
```

#### Campos Involucrados

| Bloque | Ítem | Uso en `KEY-COMMIT` |
|--------|------|---------------------|
| SNA | `SNA_POLIZA_SIMON`, `SNA_NMRO_PLZA`, `SNA_NMRO_SNSTRO`, `SNA_RAM_CDGO`, `SNA_NMRO_ITEM`, `SNA_FCHA_SNSTRO`, `SNA_FCHA_PGO`, `SNA_FCHA_AVSO`, `SNA_ESTDO_SNSTRO` | Clave y fechas del aviso |
| DVA | `DVA_FCHA_MRA`, `DVA_NMRO_SLCTUD`, `DRV_FCHA_AVISO`, `ANT_FCHA_MRA`, `TIPO_POLIZA` | Validaciones de fecha |
| VSN | `VSN_PRDOS`, `VSN_CNCPTO_VLOR`, `DRV_ASGRDO` | Ajuste de deuda y reserva |
| GLOBAL | `CAMBIO_FECHA`, `VLDO` | Banderas |
| TOOLBAR | `V_ERROR` (inicial `'N'`) | Controla el mensaje "INFORMACION ACTUALIZADA" |
| PARAMETER | `P_CODIGO_USUARIO` | Auditoría de los inserts |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-140 | Validación de campo | En pólizas SIMON el **día** de la fecha de mora debe coincidir con el día de inicio de vigencia inicial de la póliza (`POL_FCHA_DSDE_INCIAL`) | `IF :SNA_POLIZA_SIMON IS NOT NULL THEN … IF TO_CHAR(:DVA_FCHA_MRA,'DD') != TO_CHAR(V_FECHA,'DD')` | "El día de la fecha mora es diferente al día de la fecha de vigencia de la póliza. "‖`V_FECHA`‖"  Verifique y cambie la fecha mora" (`E`, raise TRUE) + `CLEAR_FORM(no_commit, full_rollback)` |
| RN-141 | Integridad | Cualquier error al consultar la póliza detiene el guardado | `EXCEPTION WHEN OTHERS` | "Error en la consulta de la Póliza" (`E`, raise TRUE) |
| RN-142 | Validación de estado | Una póliza **individual** (`TIPO_POLIZA = 'I'`) no puede registrar siniestros si su vigencia final actual es menor o igual a la mora | `IF :TIPO_POLIZA = 'I' THEN IF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA` | "La póliza Individual no se encuentra vigente. No se pueden registrar siniestros." (`E`, raise TRUE) |
| RN-143 | Validación de estado | No debe existir otro siniestro cercano/doble (`VERIFICAR_SIN_ANTERIOR`, ver F4) | `VERIFICAR_SIN_ANTERIOR(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA)` | según `VERIFICAR_SIN_ANTERIOR` |
| RN-144 | Validación de estado | El rango de la fecha de mora no puede estar ya pagado en otro siniestro | `ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); IF ESTA = 'S'` | "El rango de la fecha ya ha sido pagado en otro siniestro" (`E`, raise TRUE) + `CLEAR_FORM` |
| RN-145 | Precondición | Si se cambió la fecha de mora (`ANT_FCHA_MRA` distinta) sin confirmar con Enter (`GLOBAL.CAMBIO_FECHA = 'N'`) no se guarda | `IF (:ANT_FCHA_MRA != :DVA_FCHA_MRA) AND :GLOBAL.CAMBIO_FECHA = 'N' AND :ANT_FCHA_MRA IS NOT NULL` | "Ha cambiado la fecha de mora. Por favor después de cambiar la fecha digite enter." (`E`, raise TRUE) |
| RN-146 | Validación de campo | La fecha de aviso del siniestro debe coincidir con la fecha de aviso digitada | `IF :SNA.SNA_FCHA_AVSO != :DVA.DRV_FCHA_AVISO` | "La fecha de aviso siniestro es diferente a la fecha de aviso" (`E`, raise TRUE) |
| RN-147 | Validación de campo | **Mantis 68851 (GGM 19/10/2018):** si el siniestro tiene conceptos con `VPR_ESTDO_CNTA = 'S'`, la póliza es individual y `GLOBAL.VLDO = 'N'`, la **fecha desde mínima** de la liquidación (`MIN(LQT_FCHA_DSDE)`) debe ser igual a la fecha de mora | `IF V_FECHA_DESDE != :DVA_FCHA_MRA` | "La fecha desde de la liquidacion es : "‖`V_FECHA_DESDE`‖" y es diferente a la fecha de mora..Si cambió la fecha de mora dé enter para confirmarla" (`E`, raise TRUE) |
| RN-148 | Cálculo condicional | Si el canon (`'01'`) del siniestro difiere del canon del seguro, se inserta un aumento de ajuste (novedad `'12'`) por la diferencia `VR_SEGURO − VR_SINIESTRO` | `IF VR_SINIESTRO > 0 AND VR_SEGURO > 0 THEN IF VR_SINIESTRO != VR_SEGURO` | "Error insertando el registro en amntos_snstros ."‖`sqlerrm` (`E`, `FALSE`) + `CLEAR_FORM` + `PRESENTACION` |
| RN-149 | Cálculo condicional | Ídem para la cuota/administración (`'02'`) | `IF VR_SINIADMON > 0 AND VR_SINIADMON != VR_SEGURO_ADMON` | "Error consultando los valores del seguro e indemnizaciones ."‖`sqlerrm` |
| RN-150 | Precondición | El aviso (`DDAS_VGNTES_ARRNDMNTOS` + `AVSOS_SNSTROS`) debe existir tras el `POST`; si no, no se continúa | `IF VALIDAR_DVA = 'N' … ELSE` | "Error creando el aviso del siniestro."‖`SQLERRM` (`E`, `FALSE`) + `CLEAR_FORM` + `PRESENTACION` |
| RN-151 | Integridad | La deuda debe generarse correctamente (`FU_ACTUALIZA_DEUDA` verdadero) | `IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA)` | "La Deuda no se Genero, Intente Salvar Nuevamente" (`E`, `FALSE`) + `CLEAR_FORM` + `PRESENTACION` |
| RN-152 | Integridad | Debe existir al menos un registro en `VLRES_DDAS` | `SELECT COUNT(9) … IF NVL(NUMERO,0) = 0` | "No se creó la deuda del siniestro. Consulte al administrador del sistema. "‖`sqlerrm` |
| RN-153 | Integridad | El siniestro se registra en `SNSTROS_NUEVOS` (telegramas y cartas — GGM 03/08/2012); un duplicado se ignora | `INSERT INTO SNSTROS_NUEVOS VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO, SYSDATE)` | "Error insertando en snstros nuevos."‖`sqlerrm` |
| RN-154 | Cálculo condicional | Si se insertó un ajuste de canon/cuota, la **deuda** de ese concepto aumenta en `diferencia × VSN_PRDOS` | `UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS) … VLD_CNCPTO_VLOR = '01'` (y `'02'` con `VR_DIF_CUOTA`) | "Error actualizando la deuda ."‖`sqlerrm` |
| RN-155 | Integridad | El responsable de cobro del siniestro (`SNA_NMROID_CBRDOR`, `SNA_TPOID_CBRDOR`) debe copiarse a `CARPETA_UBICACION.ID_RESPONSABLE/TIPO_ID_RESPONSABLE` (GGM 23/06/2011: si se deja en el paquete de ubicación exige un rollback) | `SELECT … FROM AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO OA, DEUDAS_CLIENTES DE … ; UPDATE CARPETA_UBICACION … WHERE NUMERO_ALISTAMIENTO = V_ALISTA` | "No existe el siniestro " / "Error Trayendo los datos del cobrador en SAI."‖`sqlerrm` / "Error actualizando la ubicación del siniestro."‖`sqlerrm`; informativo "INFORMACION ACTUALIZADA" si `:V_ERROR = 'N'` |
| RN-156 | Integridad | Toda fila de `VLRES_SNSTROS` sin deuda se inserta en `VLRES_DDAS` (Mantis 11626 GGM 26/11/2012 y Mantis 55286 GGM 13/06/2017): valor constituido si `VPR_ESTDO_CNTA = 'S'`, avisado en los demás; origen `'G'`, `VLD_NMRO_PGOS = 2` | cursor `C_DEUDA` | "Error insertando en vlres_ddas.   "‖concepto‖" "‖`sqlerrm` |
| RN-157 | Cálculo condicional | Si el siniestro no tiene concepto `'01'`, su tipo en `SNSTROS_NUEVOS` pasa a `'R'` (recuperación) | `SELECT COUNT(8) … VSN_CNCPTO_VLOR = '01'; IF NVL(TIPO_SNSTRO,0) = 0 THEN UPDATE SNSTROS_NUEVOS SET SNV_TIPO_SNSTRO = 'R'` | "Error actualizando el tipo de siniestro."‖`sqlerrm` |
| RN-158 | Integridad | Un único `COMMIT` al final (los internos están comentados por JRIO 26/06/2019) | `COMMIT;` | — |

#### Operaciones de Base de Datos

| # | Operación | Tabla | Condición / Columnas |
|---|-----------|-------|----------------------|
| 1 | SELECT | `PLZAS` | `POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL` por `POL_NMRO_PLZA = :SNA_NMRO_PLZA` |
| 2 | SELECT | `VLRES_SNSTROS`, `VLRES_PRDCTO` | `COUNT(8)` conceptos `VPR_ESTDO_CNTA = 'S'` |
| 3 | SELECT | `LQDCNES_DTLLE` | `MIN(LQT_FCHA_DSDE)` por solicitud y mora |
| 4 | SELECT | `AVSOS_SNSTROS`, `AMNTOS_SNSTROS`, `RSGOS_VGNTES_AVLOR` | `VALIDA_SEGURO_INDEMNIZA` |
| 5 | INSERT | `AMNTOS_SNSTROS` | Ajuste de canon (`'01'`) y cuota (`'02'`), novedad `'12'`, fecha `DD/MM/YYYY 09:08:06` |
| 6 | SELECT | `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS` | `VALIDAR_DVA` |
| 7 | SELECT/DELETE/UPDATE/INSERT | `VLRES_DDAS` | `FU_ACTUALIZA_DEUDA` |
| 8 | SELECT | `VLRES_DDAS` | `COUNT(9)` por solicitud y mora |
| 9 | INSERT | `SNSTROS_NUEVOS` | Un registro por siniestro |
| 10 | SELECT | `HIST_LIMITES_COB_INDEM` | F16 |
| 11 | EXEC | `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR` | F16 |
| 12 | UPDATE | `VLRES_DDAS` | Suma `VR_DIF_* × VSN_PRDOS` a `'01'`/`'02'` |
| 13 | SELECT | `AVSOS_SNSTROS`, `OBLIGACIONES_ALISTAMIENTO`, `DEUDAS_CLIENTES` | Responsable y número de alistamiento |
| 14 | UPDATE | `CARPETA_UBICACION` | `TIPO_ID_RESPONSABLE`, `ID_RESPONSABLE`, `USUARIO_MODIFICACION`, `FECHA_MODIFICACION` |
| 15 | SELECT / INSERT | `VLRES_SNSTROS` → `VLRES_DDAS` | Cursor `C_DEUDA` |
| 16 | UPDATE | `SNSTROS_NUEVOS` | Tipo `'R'` |
| 17 | SELECT | `PLZAS` | `POL_TPOPLZA` (reservas, F17) |
| 18 | EXEC | `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` | F17 |
| 19 | COMMIT | — | Final |

#### Integraciones

`MOSTRAR_MENSAJE`, `VERIFICAR_SIN_ANTERIOR`, `PR_VALIDA_PAGO_ANTERIOR`, `VALIDA_SEGURO_INDEMNIZA`, `VALIDAR_DVA`, `VALIDAR_CUOTA`, `VALIDA_CNCPTO_SIN`, `FU_ACTUALIZA_DEUDA`, `VALIDAR_DEUDA`, `FECHA_INGRESO_SEG` (*código fuente no visible*; contrato por uso: `(solicitud, póliza, '00', '12', '01') RETURN DATE` = fecha de ingreso al seguro), `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR`, `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA`, `PRESENTACION`, `CLEAR_FORM`.

#### Código real — `KEY-COMMIT` (declaraciones y validaciones iniciales)

```plsql
DECLARE
  CURSOR C_DEUDA IS
    SELECT * FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
  R_DEUDA                 C_DEUDA%ROWTYPE;
  EXISTE_S                NUMBER;			
  NUMERO                  NUMBER;
  V_PERMITIDO             VARCHAR2(1):= 'N';
  ESTA                    VARCHAR2(1);
  EXISTE                  NUMBER;
  EXISTE_CASO             NUMBER;
  V_ID_RESPONSABLE        NUMBER;
  V_TIPO_ID_RESPONSABLE   VARCHAR2(4);
  V_ALISTA                NUMBER;
  VR_SINIESTRO            NUMBER;
  VR_SEGURO               NUMBER;
  VR_DIF_CANON            NUMBER;
  VR_DIF_CUOTA            NUMBER;
  FECHA                   DATE;
  VR_SEGURO_ADMON         NUMBER;
  VR_SINIADMON            NUMBER;
  TIPO_SNSTRO             NUMBER;
  VALOR_C                 NUMBER;
  V_TIPO                  PLZAS.POL_TPOPLZA%TYPE;
  SUCURSAL                PLZAS.POL_SUC_CDGO%TYPE;
  INSERTA_CANON           VARCHAR2(1):='N';
  INSERTA_CUOTA           VARCHAR2(1):='N';
  V_FECHA                 DATE;
  l_obsr                  VARCHAR2(4000);
  EXISTE_SNSTRO           NUMBER;
  V_FECHA_DESDE           DATE;
  FCHA_VENC_LIM           DATE;
  VMENSAJE                VARCHAR2(500);
  V_DRV_VLOR_CNSTTDO      NUMBER; --MABO
  V_POL_FCHA_HSTA_ACTUAL  DATE;
BEGIN
  IF :SNA_POLIZA_SIMON IS NOT NULL THEN
    BEGIN
      SELECT POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL
        INTO V_FECHA, V_POL_FCHA_HSTA_ACTUAL
        FROM PLZAS
       WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
      IF TO_CHAR(:DVA_FCHA_MRA,'DD') != TO_CHAR(V_FECHA,'DD') THEN
        MOSTRAR_MENSAJE('El día de la fecha mora es diferente al día de la fecha de vigencia de la póliza. '||V_FECHA||'  Verifique y cambie la fecha mora','E',TRUE);
        CLEAR_FORM(no_commit, full_rollback);
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('Error en la consulta de la Póliza','E',TRUE);
    END;
  END IF;
  IF :TIPO_POLIZA = 'I' THEN
    IF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN
      MOSTRAR_MENSAJE('La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.','E',TRUE);     
    END IF;
  END IF;	
  VERIFICAR_SIN_ANTERIOR(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA);
  ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  IF ESTA = 'S' THEN
    MOSTRAR_MENSAJE('El rango de la fecha ya ha sido pagado en otro siniestro','E',TRUE);
    CLEAR_FORM(no_commit, full_rollback);
  END IF;

  IF (:ANT_FCHA_MRA != :DVA_FCHA_MRA) AND :GLOBAL.CAMBIO_FECHA = 'N' AND :ANT_FCHA_MRA IS NOT NULL THEN
    MOSTRAR_MENSAJE('Ha cambiado la fecha de mora. Por favor después de cambiar la fecha digite enter.','E',TRUE);
  ELSE
    IF :SNA.SNA_FCHA_AVSO != :DVA.DRV_FCHA_AVISO THEN
      MOSTRAR_MENSAJE('La fecha de aviso siniestro es diferente a la fecha de aviso','E',TRUE);
    ELSE
      post;
      -- mantis 68851 GGM. 19/10/2018 se valida que la fecha desde de la liquidacion y la fecha de mora sean iguales
      SELECT COUNT(8) INTO EXISTE_SNSTRO
        FROM VLRES_SNSTROS, VLRES_PRDCTO
       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = VPR_CDGO AND VPR_ESTDO_CNTA = 'S';
      IF NVL(EXISTE_SNSTRO,0) > 0 THEN 
        IF :GLOBAL.VLDO = 'N' AND :TIPO_POLIZA = 'I' THEN
          BEGIN
            SELECT MIN(LQT_FCHA_DSDE) INTO V_FECHA_DESDE
              FROM LQDCNES_DTLLE
             WHERE LQT_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND LQT_FCHA_MRA = :DVA_FCHA_MRA;
            IF V_FECHA_DESDE != :DVA_FCHA_MRA THEN
              MOSTRAR_MENSAJE('La fecha desde de la liquidacion es : '||V_FECHA_DESDE||' y es diferente a la fecha de mora..Si cambió la fecha de mora dé enter para confirmarla','E',TRUE);
            END IF; 
          EXCEPTION
            WHEN NO_DATA_FOUND THEN V_FECHA_DESDE := NULL;
          END;
        END IF;
      END IF; 	    
```

#### Código real — `KEY-COMMIT` (igualación canon/cuota con `AMNTOS_SNSTROS`)

```plsql
      -- Se valida que el valor del canon en el seguro y en indemnizaciones queden iguales
      BEGIN
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'01',VR_SEGURO,VR_SINIESTRO);
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'02',VR_SEGURO_ADMON,VR_SINIADMON);
        FECHA := TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
        IF VR_SINIESTRO > 0 AND VR_SEGURO > 0 THEN        
          IF VR_SINIESTRO != VR_SEGURO THEN            
            VR_DIF_CANON := VR_SEGURO - VR_SINIESTRO;
            BEGIN
              INSERT INTO AMNTOS_SNSTROS
              VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'01',VR_DIF_CANON,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,
                     :PARAMETER.P_CODIGO_USUARIO,FECHA,
                     'Se inserta este registro para que el valor indemnizado por canon quede igual al asegurado.'); 
              INSERTA_CANON := 'S';
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error insertando el registro en amntos_snstros .'||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
            END;  
          END IF;
        END IF;
        -- Se valida que el valor de la admon en el seguro y en indemnizaciones queden iguales
        IF VR_SINIADMON > 0 AND VR_SINIADMON != VR_SEGURO_ADMON THEN            
          VR_DIF_CUOTA := VR_SEGURO_ADMON - VR_SINIADMON;
          BEGIN
            INSERT INTO AMNTOS_SNSTROS
            VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'02',VR_DIF_CUOTA,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,
                   :PARAMETER.P_CODIGO_USUARIO,FECHA,
                   'Se inserta este registro para que el valor indemnizado de la cuota quede igual a la asegurada.'); 
            INSERTA_CUOTA := 'S';
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error consultando los valores del seguro e indemnizaciones .'||sqlerrm,'E',FALSE);
              CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
              PRESENTACION;
          END;  
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error consultando los valores del seguro e indemnizaciones .'||sqlerrm,'E',FALSE);
          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
          PRESENTACION;
      END;  
```

**Bloque deshabilitado (no activo):** a continuación el fuente contiene un bloque comentado `VALIDAR_INGRESO_SINIESTRO(:SNA_NMRO_SNSTRO,USER,V_PERMITIDO)` que, si `V_PERMITIDO = 'N'`, mostraba "El siniestro ha quedado pendiente de autorización. El usuario no tiene la delegación para este valor de siniestro", llamaba `ENVIAR_CORREO_ELEC(:sna_nmro_snstro)` y asignaba `SNA_ESTDO_SNSTRO := '09'`, `SNA_ESTDO_PGO := '02'`. El comentario dice: *"el desarrollo se deshabilita a petición de Gloria Rodriguez. Hasta nueva orden o ajustes a la definición. Correo #27189136 del 1 de junio de 2006. SPPC."* **No es parte del flujo activo**; `ENVIAR_CORREO_ELEC` queda como unidad sin invocadores activos (ver F18).

#### Código real — `KEY-COMMIT` (deuda, `SNSTROS_NUEVOS`, límites, ajuste de deuda, responsable, `C_DEUDA`, tipo de siniestro)

```plsql
      IF VALIDAR_DVA = 'N' THEN
        VALIDAR_CUOTA;
        VALIDA_CNCPTO_SIN;
        IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN
          -- VERIFICA SI LA DEUDA FUE CREADA
          IF VALIDAR_DEUDA = 'N' THEN
            BEGIN
              SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS
               WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA;
              IF NVL(NUMERO,0) = 0 THEN
                MOSTRAR_MENSAJE('No se creó la deuda del siniestro. Consulte al administrador del sistema. '||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
              ELSE
                -- PAGOS ANTICIPADOS
                -- SE CREO LA TABLA DE SNSTROS_NUEVOS PARA EL MANEJO DE TELEGRAMAS Y CARTAS GGM. 03/08/2012
                BEGIN
                  INSERT INTO SNSTROS_NUEVOS
                  VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,
                         :SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO, SYSDATE);
                  --COMMIT;  JRIO 26/06/2019
                EXCEPTION 
                  WHEN DUP_VAL_ON_INDEX THEN NULL;	
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error insertando en snstros nuevos.'||sqlerrm,'E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                END;
```

(El tramo de **límites de cobertura y objeción** que sigue en este punto se documenta en **F16**.)

```plsql
                -- SE SUMA A LA DEUDA EL VALOR DE LA DIFERENCIA SI LA HUBO CUANDO ES FRACCIONADO, PORQUE
                -- ESTABA QUEDANDO LOS DOS MESES CON EL PRIMER VALOR  
                IF INSERTA_CANON = 'S' THEN
                  BEGIN
                    UPDATE VLRES_DDAS
                       SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS)
                     WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM
                       AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO
                       AND VLD_CNCPTO_VLOR = '01';
                  EXCEPTION
                    WHEN OTHERS THEN
                      MOSTRAR_MENSAJE('Error actualizando la deuda .'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
                  END;   
                END IF;
                IF INSERTA_CUOTA = 'S' THEN
                  -- idéntico con VR_DIF_CUOTA y VLD_CNCPTO_VLOR = '02'
                  NULL;
                END IF;
                --  COMMIT;
                -- Se incluye esta actualización para que actualice el responsable del caso en ubicación G.G.M. 23/06/2011
                -- Porque si se deja en el paquete de ubicación exige un rollback requerido
                BEGIN
                  SELECT SNA_NMROID_CBRDOR,SNA_TPOID_CBRDOR, NUMERO_ALISTAMIENTO
                    INTO V_ID_RESPONSABLE, V_TIPO_ID_RESPONSABLE, V_ALISTA
                    FROM AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO OA, DEUDAS_CLIENTES DE
                   WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA
                     AND DE.NUMERO_OBLIGACION = SNA_NMRO_ITEM
                     AND DE.FECHA_INICIO_SINIESTRO = SNA_FCHA_SNSTRO
                     AND DE.SECUENCIA_DEUDA = OA.SECUENCIA_DEUDA;
                EXCEPTION
                  WHEN NO_DATA_FOUND THEN
                    MOSTRAR_MENSAJE('No existe el siniestro ','E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error Trayendo los datos del cobrador en SAI.'||sqlerrm,'E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                END;
                BEGIN
                  UPDATE CARPETA_UBICACION
                     SET TIPO_ID_RESPONSABLE = V_TIPO_ID_RESPONSABLE,
                         ID_RESPONSABLE = V_ID_RESPONSABLE,
                         USUARIO_MODIFICACION = :PARAMETER.P_CODIGO_USUARIO,
                         FECHA_MODIFICACION = SYSDATE
                   WHERE NUMERO_ALISTAMIENTO = V_ALISTA;
                  --COMMIT; JRIO 26/06/2019
                  IF :V_ERROR = 'N' THEN
                    mostrar_mensaje('INFORMACION ACTUALIZADA','I',FALSE);
                  END IF;
                EXCEPTION 
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error actualizando la ubicación del siniestro.'||sqlerrm,'E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                END;
                -- Mantis # 11626 donde no genero los registros en vlres_ddas GGM. 26/11/2012
                -- MANTIS 55286 GGM 13/06/2017 SI NO INSERTA LOS CONCEPTOS SE VALIDA Y SE INSERTAN
                OPEN C_DEUDA;
                LOOP
                  FETCH C_DEUDA INTO R_DEUDA;
                  IF C_DEUDA%NOTFOUND THEN EXIT; END IF;
                  SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS
                   WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA
                     AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
                  IF NVL(NUMERO,0) = 0 THEN
                    SELECT COUNT(8) INTO EXISTE_S FROM VLRES_PRDCTO
                     WHERE VPR_CDGO = R_DEUDA.VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'S';
                    IF NVL(EXISTE_S,0) > 0 THEN 
                      BEGIN
                        INSERT INTO VLRES_DDAS
                          SELECT :DVA_NMRO_SLCTUD, :DVA_FCHA_MRA, VSN_RAM_CDGO, VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO,
                                 VSN_CDGO_AMPRO, 0, VSN_VLOR_CNSTTDO, 0, VSN_USRIO, VSN_FCHA_MDFCCION, 'G', 2
                            FROM VLRES_SNSTROS
                           WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
                      EXCEPTION
                        WHEN OTHERS THEN
                          MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
                          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                          PRESENTACION;
                      END;
                    ELSE
                      BEGIN
                        INSERT INTO VLRES_DDAS
                          SELECT :DVA_NMRO_SLCTUD, :DVA_FCHA_MRA, VSN_RAM_CDGO, VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO,
                                 VSN_CDGO_AMPRO, 0, VSN_VLOR_AVSDO, 0, VSN_USRIO, VSN_FCHA_MDFCCION, 'G', 2
                            FROM VLRES_SNSTROS
                           WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
                      EXCEPTION
                        WHEN OTHERS THEN
                          MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
                          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                          PRESENTACION;
                      END;
                    END IF;
                  END IF;
                END LOOP;
                CLOSE C_DEUDA;
                SELECT COUNT(8) INTO TIPO_SNSTRO FROM VLRES_SNSTROS
                 WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = '01';
                IF NVL(TIPO_SNSTRO,0) = 0 THEN
                  BEGIN
                    UPDATE SNSTROS_NUEVOS SET SNV_TIPO_SNSTRO = 'R' WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
                    --COMMIT;  JRIO 26/06/2019
                  EXCEPTION 
                    WHEN OTHERS THEN
                      MOSTRAR_MENSAJE('Error actualizando el tipo de siniestro.'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
                  END;
                END IF;
              END IF;    
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('error consultando valores deudas de la solicitud '||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
            END;
          ELSE
            MOSTRAR_MENSAJE('Error creando deuda.'||SQLERRM,'E',FALSE);
            CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
            PRESENTACION;
          END IF;
        ELSE
          MOSTRAR_MENSAJE ('La Deuda no se Genero, Intente Salvar Nuevamente','E',FALSE); 
          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
          PRESENTACION;
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Error creando el aviso del siniestro.'||SQLERRM,'E',FALSE);
        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
        PRESENTACION;
      END IF;
    END IF;
  END IF;
```

#### Código real — `KEY-COMMIT` (cierre: reservas y `COMMIT`)

```plsql
  --MABO RESERVAS INICIO
  GO_BLOCK('VSN');
  FIRST_RECORD;  
  BEGIN
    SELECT POL_TPOPLZA INTO V_TIPO FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
    IF V_TIPO = 'C' THEN
      LOOP
        IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN	
          V_DRV_VLOR_CNSTTDO := nvl(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO;
        END IF;
        EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
        NEXT_RECORD;
      END LOOP;
      IF NVL(V_DRV_VLOR_CNSTTDO,0) <> 0 THEN
        pkg_cntrol_reserva.prc_ingreso_reserva(:SNA.SNA_NMRO_SNSTRO, :SNA.SNA_RAM_CDGO, V_DRV_VLOR_CNSTTDO, VMENSAJE);
        --commit;
        IF VMENSAJE IS NOT NULL THEN --  JRIO 26/06/2019 Manejo de Errores
          MOSTRAR_MENSAJE('Error al Ingresar Reserva del Siniestro. '||VMENSAJE||' No se Crea Siniestro.','E',FALSE);
          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
          PRESENTACION;
        END IF;
      END IF;
    END IF;
  END; 
  --MABO RESERVAS FINAL
  COMMIT;
  GO_BLOCK('DVA');
  GO_ITEM('DVA_NMRO_SLCTUD');
END;
```

**Variables locales de `KEY-COMMIT` (resumen):** `C_DEUDA`/`R_DEUDA`; contadores `EXISTE_S`, `NUMERO`, `EXISTE`, `EXISTE_CASO`, `EXISTE_SNSTRO`, `TIPO_SNSTRO`; banderas `V_PERMITIDO := 'N'`, `ESTA`, `INSERTA_CANON := 'N'`, `INSERTA_CUOTA := 'N'`; responsable `V_ID_RESPONSABLE NUMBER`, `V_TIPO_ID_RESPONSABLE VARCHAR2(4)`, `V_ALISTA NUMBER`; valores `VR_SINIESTRO`, `VR_SEGURO`, `VR_DIF_CANON`, `VR_DIF_CUOTA`, `VR_SEGURO_ADMON`, `VR_SINIADMON`, `VALOR_C`; fechas `FECHA`, `V_FECHA`, `V_FECHA_DESDE`, `FCHA_VENC_LIM`, `V_POL_FCHA_HSTA_ACTUAL`; `V_TIPO PLZAS.POL_TPOPLZA%TYPE`; `SUCURSAL PLZAS.POL_SUC_CDGO%TYPE`; `l_obsr VARCHAR2(4000)`; `VMENSAJE VARCHAR2(500)`; `V_DRV_VLOR_CNSTTDO NUMBER` (MABO). **Sin uso:** `V_PERMITIDO` (sólo en bloque comentado), `EXISTE_CASO`, `SUCURSAL`, `VALOR_C`, `l_obsr`.

**Notas históricas del trigger:** Mantis **68851** (GGM 19/10/2018, fecha desde de la liquidación = mora), **11626** (GGM 26/11/2012) y **55286** (GGM 13/06/2017, completar `VLRES_DDAS`), GGM 03/08/2012 (`SNSTROS_NUEVOS`), GGM 23/06/2011 (responsable en `CARPETA_UBICACION`), JRIO 11/12/2017 (proyecto de límites de cobertura e indemnización), JRIO 26/06/2019 (comentar `COMMIT` internos y manejo de errores), MABO (reservas), SPPC 01/06/2006 (delegación de ingreso deshabilitada, correo #27189136).

**Gotchas del `KEY-COMMIT`:**

1. **`CLEAR_FORM(no_commit, full_rollback)` no detiene el trigger.** Tras `CLEAR_FORM` el flujo **continúa** salvo que `MOSTRAR_MENSAJE(...,TRUE)` haya levantado `FORM_TRIGGER_FAILURE` antes (en RN-140 y RN-144 el mensaje con `TRUE` precede al `CLEAR_FORM`, por lo que el `CLEAR_FORM` es **inalcanzable**). En las ramas con `FALSE` (RN-148, RN-150…) el flujo continúa tras `PRESENTACION` y llega a las reservas y al `COMMIT` final con el formulario ya limpiado.
2. **`V_POL_FCHA_HSTA_ACTUAL` solo se asigna si `SNA_POLIZA_SIMON` no es nulo** (RN-142 compara una variable nula si no hay póliza SIMON → condición `UNKNOWN`, no bloquea).
3. **Fecha `FECHA`:** `TO_DATE(..., 'DD/MM/YYYY HH:MI:SS')` con formato de 12 horas y hora fija `09:08:06`: legal por ser 09 < 12, pero distinto del `H24:MI:SS` usado en `PR_CAMBIO_SEGURO` (`12:01:06`).
4. **Si `VALIDAR_DVA <> 'N'`** (el aviso no existe tras el `POST`), el mensaje usa `SQLERRM` (de una sentencia anterior, normalmente "ORA-0000: normal, successful completion").
5. **El mensaje "No se creó la deuda del siniestro…" concatena `sqlerrm`** que no corresponde a un error en ese punto.
6. **Cursor `C_DEUDA`:** el bucle se ejecuta sobre `VLRES_SNSTROS` del siniestro; la inserción por `INSERT … SELECT` incluye `VSN_USRIO`/`VSN_FCHA_MDFCCION` como auditoría de la deuda (no `P_CODIGO_USUARIO`).
7. **Orden de `POST` y triggers:** `post;` se invoca **antes** de leer `VALIDAR_DVA`; el `POST` dispara `PRE-INSERT`/`POST-INSERT` de `SNA` (→ `GUARDAR_ARRENDATARIOS`), `AMS`, `VSN` (→ liquidación y `AMNTOS_SNSTROS`, `VLRES_DDAS`, `SNSTROS_NUEVOS`). Por eso, para cuando `KEY-COMMIT` inserta en `SNSTROS_NUEVOS`, el `VSN` `POST-INSERT` ya intentó el mismo `INSERT` (se tolera con `DUP_VAL_ON_INDEX`).
8. **Validación de reservas:** el `LOOP` de reservas recorre todos los registros `VSN` sin importar el amparo (`:VSN.VSN_CNCPTO_VLOR IN ('01','02')`).

#### Triggers y Procedimientos Participantes

`KEY-COMMIT` (forma), `VALIDAR_DVA`, `VALIDAR_DEUDA`, `F_VALIDA_VLRES_DDAS`, `FU_ACTUALIZA_DEUDA`, `VALIDA_SEGURO_INDEMNIZA`, `PR_COMMIT`, `VALIDAR_CUOTA` / `VALIDA_CNCPTO_SIN` (F13), `VERIFICAR_SIN_ANTERIOR`, `PR_VALIDA_PAGO_ANTERIOR` (F4).

#### Código real — `VALIDAR_DVA` (14565), `BORRAR_DVA` (14602), `VALIDAR_DEUDA` (14617), `F_VALIDA_VLRES_DDAS` (15026)

```plsql
FUNCTION VALIDAR_DVA RETURN VARCHAR2 IS
 SOLICITUD AVSOS_SNSTROS.SNA_NMRO_ITEM%TYPE;
BEGIN
  SELECT DVA_NMRO_SLCTUD INTO SOLICITUD FROM DDAS_VGNTES_ARRNDMNTOS
   WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = :DVA_FCHA_MRA;
  BEGIN
    SELECT SNA_NMRO_ITEM INTO SOLICITUD FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA;
    RETURN('N');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN('S');
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error validando ddas_vgntes_arrndmntos','e',FALSE);
      RETURN('S');
  END;
RETURN NULL; 
EXCEPTION
  WHEN NO_DATA_FOUND THEN RETURN('S');
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error1. validando ddas_vgntes_arrndmntos','e',FALSE);
    RETURN('S');
END;

PROCEDURE BORRAR_DVA IS
BEGIN
  DELETE DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = :DVA_FCHA_MRA;
  --COMMIT;
EXCEPTION
  WHEN OTHERS THEN MOSTRAR_MENSAJE('ERROR BORRANDO LA CABEZA','E',TRUE);
END;

FUNCTION VALIDAR_DEUDA RETURN VARCHAR2 IS
 SOLICITUD AVSOS_SNSTROS.SNA_NMRO_ITEM%TYPE;
 EXISTE     NUMBER;
BEGIN
  SELECT DVA_NMRO_SLCTUD INTO SOLICITUD FROM DDAS_VGNTES_ARRNDMNTOS
   WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = :DVA_FCHA_MRA;
  -- SE INGRESA VALIDACION DE QUE EXISTA VLRES_SNSTROS PORQUE NO PUEDEN BORRAR TODOS LOS CONCEPTOS G.G.M. 15/02/2011
  SELECT COUNT(8) INTO EXISTE FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :AMS_NMRO_SNSTRO;
  IF NVL(EXISTE,0) = 0 THEN
    RETURN('S');
    MOSTRAR_MENSAJE('No puede borrar todos los conceptos del siniestro. Verifique ','E',TRUE);
  END IF;  
  BEGIN
    SELECT VLD_NMRO_SLCTUD INTO SOLICITUD FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA;
    RETURN('N');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN('S');
    WHEN too_many_rows THEN RETURN('N');
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error validando vlres_ddas','e',FALSE);
      RETURN('S');
  END;
RETURN NULL; 
EXCEPTION
  WHEN NO_DATA_FOUND THEN RETURN('S');
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error1. validando vlres_ddas','e',FALSE);
    RETURN('S');
END;

FUNCTION F_VALIDA_VLRES_DDAS RETURN VARCHAR2 IS
 EXISTE   NUMBER;
BEGIN	       
  SELECT COUNT(8) INTO EXISTE FROM VLRES_DDAS
   WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA;
  IF NVL(EXISTE,0) > 0 THEN RETURN('S'); ELSE RETURN('N'); END IF;
END;
```

| Función | Retorno | Significado |
|---------|---------|-------------|
| `VALIDAR_DVA` | `'N'` | Existe cabecera `DDAS_VGNTES_ARRNDMNTOS` **y** aviso `AVSOS_SNSTROS` (flujo normal de guardado) |
| `VALIDAR_DVA` | `'S'` | Falta el aviso o la cabecera, o hubo error → en `POST-FORM` implica borrar la cabecera huérfana (`BORRAR_DVA`) |
| `VALIDAR_DEUDA` | `'N'` | Existe cabecera y deuda en `VLRES_DDAS` (una o varias filas) |
| `VALIDAR_DEUDA` | `'S'` | No existe deuda, o el siniestro no tiene ningún `VLRES_SNSTROS`, o error |
| `F_VALIDA_VLRES_DDAS` | `'S'`/`'N'` | Existe al menos una fila en `VLRES_DDAS` (sin invocadores visibles en el fuente leído) |

**Gotchas:** (a) en `VALIDAR_DEUDA` el `RETURN('S')` precede a `MOSTRAR_MENSAJE('No puede borrar todos los conceptos…')`: el mensaje (G.G.M. 15/02/2011) es **código inalcanzable**; (b) en `VALIDAR_DEUDA` el `SELECT … INTO` de `VLRES_DDAS` captura `TOO_MANY_ROWS` como estado normal `'N'`; (c) `RETURN NULL;` tras bloques que ya retornan es inalcanzable; (d) `VALIDAR_DEUDA` usa `:AMS_NMRO_SNSTRO` (bloque `AMS`) para contar conceptos, no `:SNA_NMRO_SNSTRO`.

#### Código real — `FU_ACTUALIZA_DEUDA` (14017)

Función `BOOLEAN` que **reconstruye** la deuda del siniestro (`VLRES_DDAS`) a partir de `VLRES_SNSTROS`: primero **borra** los conceptos de deuda que no sean de tipo `'D'` (deducible) y no tengan recibo de caja asociado; luego recorre los avisos y sus conceptos (sin recibo) y calcula el **valor de deuda** por concepto, distribuyendo el total ya pagado/afianzado (`VLD_VLOR_PGDO_AFNZDO`).

```plsql
FUNCTION FU_ACTUALIZA_DEUDA(NMRO_SLCTUD NUMBER, FCHA_MRA DATE) RETURN BOOLEAN IS
  RESUL             BOOLEAN;
  VALOR_PGDO_AFNZDO NUMBER(18, 2);
  TOTAL_PGDO_AFNZDO NUMBER(18, 2);
  RECUPERACION      NUMBER(18, 2);
  NUMERO            NUMBER;
BEGIN
  DECLARE
    VALOR     NUMBER(18, 2);
    DEDUCIBLE VARCHAR2(4);
    CURSOR C_AVSOS_SNSTROS IS
      SELECT SNA_NMRO_SNSTRO, SNA_NMRO_ITEM, SNA_FCHA_SNSTRO FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = NMRO_SLCTUD AND SNA_FCHA_SNSTRO = FCHA_MRA;
    CURSOR C_VLRES_SNSTROS(P_NMRO_SNSTRO NUMBER, P_SOLICITUD NUMBER, P_FECHA DATE) IS
      SELECT VSN_NMRO_SNSTRO, VSN_CNCPTO_VLOR, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_VLOR_CNSTTDO, VSN_VLOR_AVSDO,
             VPR_VLOR_RCPRCION, VPR_TPO_VLOR, VSN_PRDOS
        FROM VLRES_SNSTROS, VLRES_PRDCTO
       WHERE VPR_RAM_CDGO = VSN_RAM_CDGO AND VPR_CDGO = VSN_CNCPTO_VLOR AND VSN_NMRO_SNSTRO = P_NMRO_SNSTRO
         AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO 
                          WHERE EST_SLCTUD = P_SOLICITUD AND EST_FCHA_MRA = P_FECHA
                            AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = VSN_CNCPTO_VLOR)
       ORDER BY VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR;
    CURSOR C_VLRES_DDAS IS
      SELECT SUM(VLD_VLOR_PGDO_AFNZDO) FROM VLRES_DDAS
       WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_FCHA_MRA = FCHA_MRA;
    P_VLRES_SNSTROS C_VLRES_SNSTROS%ROWTYPE;
    P_AVSOS_SNSTROS C_AVSOS_SNSTROS%ROWTYPE;
  BEGIN
    RESUL := TRUE;
    OPEN C_VLRES_DDAS;
    FETCH C_VLRES_DDAS INTO TOTAL_PGDO_AFNZDO;
    IF TOTAL_PGDO_AFNZDO IS NULL THEN TOTAL_PGDO_AFNZDO := 0; END IF;
    BEGIN
      DELETE FROM VLRES_DDAS
       WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_FCHA_MRA = FCHA_MRA
         AND VLD_CNCPTO_VLOR NOT IN (SELECT VPR_CDGO FROM VLRES_PRDCTO WHERE VPR_ESTDO_CNTA = 'D')
         AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO 
                          WHERE EST_SLCTUD = VLD_NMRO_SLCTUD AND EST_FCHA_MRA = VLD_FCHA_MRA
                            AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = VLD_CNCPTO_VLOR);
    EXCEPTION
      WHEN OTHERS THEN
        RESUL := FALSE;
        MOSTRAR_MENSAJE('Error borrando la deuda ' || sqlerrm, 'E', FALSE);
    END;
    OPEN C_AVSOS_SNSTROS;
    LOOP
      FETCH C_AVSOS_SNSTROS INTO P_AVSOS_SNSTROS;
      IF C_AVSOS_SNSTROS%NOTFOUND THEN EXIT; END IF;
      OPEN C_VLRES_SNSTROS(P_AVSOS_SNSTROS.SNA_NMRO_SNSTRO, P_AVSOS_SNSTROS.SNA_NMRO_ITEM, P_AVSOS_SNSTROS.SNA_FCHA_SNSTRO);
      LOOP
        FETCH C_VLRES_SNSTROS INTO P_VLRES_SNSTROS;
        IF C_VLRES_SNSTROS%NOTFOUND THEN EXIT;
        ELSE
          IF P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO <> 0 THEN
            IF P_VLRES_SNSTROS.VSN_CDGO_AMPRO != '01' THEN
              IF P_VLRES_SNSTROS.VSN_VLOR_AVSDO > P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO THEN
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO;
              ELSE
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
              END IF;
            ELSE
              IF P_VLRES_SNSTROS.VPR_TPO_VLOR = 'R' THEN
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
              ELSE
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO;
              END IF;
            END IF;
          ELSE
            IF P_VLRES_SNSTROS.VPR_TPO_VLOR = 'R' THEN VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO; ELSE VALOR := 0; END IF;
          END IF;
          VALOR_PGDO_AFNZDO := 0;
          IF TOTAL_PGDO_AFNZDO > 0 THEN
            IF TOTAL_PGDO_AFNZDO >= VALOR THEN VALOR_PGDO_AFNZDO := VALOR; ELSE VALOR_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO; END IF;
            TOTAL_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO - VALOR_PGDO_AFNZDO;
          END IF;
          IF VALOR > 0 THEN
            BEGIN
              UPDATE VLRES_DDAS
                 SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + VALOR
               WHERE VLD_RAM_CDGO = P_VLRES_SNSTROS.VSN_RAM_CDGO AND VLD_CDGO_AMPRO = P_VLRES_SNSTROS.VSN_CDGO_AMPRO
                 AND VLD_NMRO_SNSTRO = P_VLRES_SNSTROS.VSN_NMRO_SNSTRO AND VLD_NMRO_SLCTUD = NMRO_SLCTUD
                 AND VLD_CNCPTO_VLOR = P_VLRES_SNSTROS.VSN_CNCPTO_VLOR;
              IF SQL%NOTFOUND THEN
                BEGIN
                  INSERT INTO VLRES_DDAS
                  VALUES (NMRO_SLCTUD, FCHA_MRA, P_VLRES_SNSTROS.VSN_RAM_CDGO, P_VLRES_SNSTROS.VSN_CNCPTO_VLOR,
                          P_VLRES_SNSTROS.VSN_NMRO_SNSTRO, P_VLRES_SNSTROS.VSN_CDGO_AMPRO, 0, VALOR,
                          VALOR_PGDO_AFNZDO, USER, SYSDATE, 'G', 1);
                  IF SQL%NOTFOUND THEN
                    MOSTRAR_MENSAJE('Error insertando la deuda para el concepto ' || P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
                  END IF;
                EXCEPTION
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error insertando la deuda para el concepto ' || P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
                END;
              END IF;
            EXCEPTION
              WHEN OTHERS THEN
                RESUL := FALSE;
                MOSTRAR_MENSAJE('Error actualizando la deuda para el concepto ' || P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
            END;
          END IF;
        END IF;
      END LOOP;
      CLOSE C_VLRES_SNSTROS;
    END LOOP;
    CLOSE C_AVSOS_SNSTROS;
    -- Mantis # 24735 No genero los registros en la tabla VLD  GGM. 25/03/2014 
    SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA;
    IF NVL(NUMERO,0) = 0 THEN
      RESUL := FALSE;
      mostrar_mensaje('No se genero la deuda. Salga de la forma e ingrese nuevamente el siniestro '||sqlerrm,'E',TRUE);
    ELSE
      RETURN(RESUL);
    END IF;
    RETURN(RESUL);
  END;
  RETURN NULL;
END;
```

| # | Paso | Descripción |
|---|------|-------------|
| 1 | Total pagado | Suma `VLD_VLOR_PGDO_AFNZDO` de la deuda existente → `TOTAL_PGDO_AFNZDO` |
| 2 | Borrado selectivo | Borra de `VLRES_DDAS` los conceptos que **no** son de estado de cuenta `'D'` y que **no** tienen recibo en `ESTADO_CTA_RCBOS`/`PRDCTO_RCDO` |
| 3 | Valor por concepto | Amparo ≠ `'01'`: el menor entre avisado y constituido; amparo `'01'`: recuperación (`VPR_TPO_VLOR='R'`) → avisado, resto → constituido; si constituido = 0 → avisado sólo para recuperación, `0` en otros casos |
| 4 | Reparto de pagos | El total ya afianzado se asigna secuencialmente por concepto (orden `VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR`) |
| 5 | Upsert | `UPDATE … SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + VALOR`; si no existe, `INSERT` con origen `'G'` y `VLD_NMRO_PGOS = 1` y `USER` (usuario de BD, no el parámetro) |
| 6 | Verificación | `COUNT(9)` en `VLRES_DDAS`: si es 0 → `RESUL := FALSE` y error |

**Gotchas de `FU_ACTUALIZA_DEUDA`:** variables sin uso `RECUPERACION`, `DEDUCIBLE`; cursores `C_VLRES_DDAS` nunca cerrado; el `UPDATE … SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + VALOR` **suma** el valor a una fila que podría provenir de una llamada anterior (se compensa borrando antes, excepto conceptos con recibo); el `INSERT` guarda `USER` (usuario de BD) en lugar de `:PARAMETER.P_CODIGO_USUARIO`; el `UPDATE` no incluye `VLD_FCHA_MRA` en el `WHERE`; en el `INSERT` `VLD_NMRO_PGOS = 1` frente a `2` de `KEY-COMMIT`/`VSN POST-INSERT` y `0` de `INSERTA_CONCEPTO_DEDUCIBLE`/`CALCULAR_DESFASE` — tres valores distintos para la misma columna (significado no visible); usa `:DVA_NMRO_SLCTUD`/`:DVA_FCHA_MRA` en el conteo final en lugar de los parámetros `NMRO_SLCTUD`/`FCHA_MRA`.

#### Código real — `VALIDA_SEGURO_INDEMNIZA` (14994) y `PR_COMMIT` (10862)

```plsql
PROCEDURE VALIDA_SEGURO_INDEMNIZA(SOLICITUD NUMBER, FECHA DATE, CONCEPTO VARCHAR2,
                                  VR_SEGURO OUT NUMBER, VR_SINIESTRO OUT NUMBER) IS
-- Se consulta que el valor en el seguro y en indemnizaciones sean iguales
BEGIN
   SELECT SUM(AMN_VLOR) SINI, RVL_VLOR ASEG
     INTO VR_SINIESTRO, VR_SEGURO
     FROM AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR
    WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_FCHA_SNSTRO = FECHA AND SNA_NMRO_SNSTRO = AMN_NMRO_SNSTRO
      AND RVL_NMRO_ITEM = SNA_NMRO_ITEM AND RVL_CNCPTO_VLOR = CONCEPTO AND AMN_CNCPTO = RVL_CNCPTO_VLOR
   GROUP BY RVL_VLOR;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    VR_SINIESTRO := 0;
    VR_SEGURO    := 0;
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error en la consulta de los valores del seguro e indemnizaciones. '||SQLERRM,'E',TRUE);
END;

PROCEDURE PR_COMMIT(BORRA NUMBER) IS
alert_button number;
BEGIN
  IF :SYSTEM.FORM_STATUS = 'CHANGED' THEN 
    BEGIN
      alert_button := Show_Alert('CG$ASK_COMMIT'); 
      IF alert_button = ALERT_BUTTON1 THEN 
        COMMIT;
        IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN
          COMMIT;
          NULL;
        ELSE
          MOSTRAR_MENSAJE ('La Deuda no se Genero, Intente Salvar Nuevamente','E',FALSE); 
          ROLLBACK;
        END IF;
        IF BORRA = 1 THEN Clear_Block(NO_VALIDATE); END IF;
      ELSE
        IF BORRA = 1 THEN
          IF alert_button = ALERT_BUTTON2 THEN Clear_Block(NO_VALIDATE); END IF;
        END IF;
      END IF;
    END;
  ELSE
    IF BORRA = 1 THEN Clear_Block(NO_VALIDATE); END IF;
  END IF;
END;
```

| # | Aspecto | `VALIDA_SEGURO_INDEMNIZA` | `PR_COMMIT` |
|---|---------|--------------------------|------------|
| 1 | Parámetros | `SOLICITUD` (IN), `FECHA` (IN, mora), `CONCEPTO` (IN, `'01'`/`'02'`), `VR_SEGURO OUT`, `VR_SINIESTRO OUT` | `BORRA NUMBER` (1 = limpiar bloque tras guardar) |
| 2 | Semántica | `VR_SINIESTRO` = suma de `AMNTOS_SNSTROS.AMN_VLOR` del concepto; `VR_SEGURO` = valor asegurado vigente `RVL_VLOR` del concepto | Pregunta con la alerta `CG$ASK_COMMIT`; si SÍ: `COMMIT`, `FU_ACTUALIZA_DEUDA`, `COMMIT` o `ROLLBACK` |
| 3 | Orden de OUT | La llamada pasa `(…, VR_SEGURO, VR_SINIESTRO)` pero la firma es `(…, VR_SEGURO OUT, VR_SINIESTRO OUT)` y el `SELECT` hace `INTO VR_SINIESTRO, VR_SEGURO` — coherente | — |
| 4 | Gotcha | `SELECT … SUM(AMN_VLOR), RVL_VLOR … GROUP BY RVL_VLOR` retorna **una fila por valor asegurado distinto**; si hay más de un `RVL_VLOR` para el concepto (varias coberturas), produce `TOO_MANY_ROWS` → cae en `WHEN OTHERS` y muestra el error con `TRUE` | Es invocada desde botones de navegación (F7) antes de `CALL_FORM` con `PR_COMMIT(0)` y desde `CGBS$` limpiar bloque con `PR_COMMIT(1)` (línea 8908) |

> `VALIDA_SEGURO_INDEMNIZA` **no filtra por ramo ni por póliza** (`RVL_NMRO_ITEM` solamente): si la solicitud tuvo varias pólizas, los valores asegurados se mezclan.

---


<!-- doc L7769-L7876 -->
### F16. Objeción por Cobertura de Indemnización y Límites (`HIST_LIMITES_COB_INDEM` / `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR`)

#### Descripción

Tramo del `KEY-COMMIT` (proyecto *"LÍMITES DE COBERTURA E INDEMNIZACIÓN"*, **JRIO 11/12/2017**) que se ejecuta **después de crear la deuda y registrar el siniestro nuevo**. Calcula la **fecha de vencimiento del límite de cobertura** de la solicitud: último registro del histórico de límites de tipo cobertura (`HST_TIPO_LIMITE = 'C'`) con meses de límite distinto de cero; esa fecha es `ADD_MONTHS(FECHA_INGRESO_SEG(...), HST_LIMITE_MESES)`. Si la **fecha de mora** es **igual o posterior** al vencimiento, informa que el siniestro "quedará objetado por cobertura de indemnización" e invoca `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR` para marcarlo como objetado.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Tras INSERT SNSTROS_NUEVOS"] --> B["SELECT TRUNC ADD_MONTHS FECHA_INGRESO_SEG ... HST_LIMITE_MESES en HIST_LIMITES_COB_INDEM"]
    B --> C{"Excepcion al consultar?"}
    C -->|"Si"| D["FCHA_VENC_LIM = NULL"]
    C -->|"No"| E{"TRUNC FCHA_VENC_LIM menor o igual a TRUNC DVA_FCHA_MRA?"}
    D --> E
    E -->|"No"| F["Continua: ajuste de deuda"]
    E -->|"Si"| G["Mensaje I: El siniestro quedara Objetado por Cobertura de Indemnizacion"]
    G --> H["PKG_OBJETAR_SUBSANAR.PRC_OBJETAR solicitud, siniestro, mora, 01, 12, estado, 0, 03, S, OUT VMENSAJE"]
    H --> I{"VMENSAJE no nulo?"}
    I -->|"Si"| J["Error al Objetar el Siniestro + CLEAR_FORM + PRESENTACION"]
    I -->|"No"| F
```

#### Campos Involucrados

| Fuente | Elemento | Uso |
|--------|----------|-----|
| DVA | `DVA_NMRO_SLCTUD`, `DVA_FCHA_MRA` | Solicitud y mora a comparar |
| SNA | `SNA_NMRO_SNSTRO`, `SNA_ESTDO_SNSTRO` | Siniestro y su estado actual (se envía al paquete) |
| BD | `HST_SOLICITUD`, `HST_NMRO_PLZA`, `HST_TIPO_LIMITE`, `HST_FCHA_ACT`, `HST_LIMITE_MESES` | Histórico de límites |
| Local | `FCHA_VENC_LIM DATE`, `VMENSAJE VARCHAR2(500)` | Vencimiento y mensaje de salida |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-160 | Cálculo condicional | El vencimiento del límite de cobertura es `TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HST_SOLICITUD, HST_NMRO_PLZA, '00','12','01'), HST_LIMITE_MESES))` del **último** registro (`MAX(HST_FCHA_ACT)`) de tipo `'C'` con `NVL(HST_LIMITE_MESES,0) <> 0` para la solicitud | `SELECT … FROM HIST_LIMITES_COB_INDEM HL WHERE HL.HST_TIPO_LIMITE = 'C' AND HL.HST_FCHA_ACT = (SELECT MAX(HL1.HST_FCHA_ACT) …)` | — |
| RN-161 | Integridad | Cualquier error o ausencia de límite deja `FCHA_VENC_LIM := NULL` (no objeta) | `EXCEPTION WHEN OTHERS THEN FCHA_VENC_LIM := NULL` | — |
| RN-162 | Validación de estado | El siniestro queda objetado por cobertura si el vencimiento es ≤ fecha de mora | `IF TRUNC(FCHA_VENC_LIM) <= TRUNC(:DVA_FCHA_MRA) THEN` | "El siniestro quedara Objetado por Cobertura de Indemnización..  "‖`FCHA_VENC_LIM` (`I`, `FALSE`) |
| RN-163 | Integridad | La objeción se realiza con el paquete corporativo; un mensaje de retorno no nulo cancela el guardado | `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(:DVA_NMRO_SLCTUD, :SNA_NMRO_SNSTRO, :DVA_FCHA_MRA, '01', '12', :SNA.SNA_ESTDO_SNSTRO, 0, '03', 'S', VMENSAJE); IF VMENSAJE IS NOT NULL` | "Error al Objetar el Siniestro. "‖`sqlerrm` (`E`, `FALSE`) + `CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK)` + `PRESENTACION` |

#### Operaciones de Base de Datos

| Operación | Objeto | Detalle |
|-----------|--------|---------|
| SELECT | `HIST_LIMITES_COB_INDEM` | Último límite de cobertura de la solicitud |
| EXEC | `FECHA_INGRESO_SEG` | Función (*código fuente no visible*) |
| EXEC | `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR` | Paquete (*código fuente no visible*); efecto esperado: marcar el siniestro como objetado. En el `.fmt` sólo se ve la firma por uso |

#### Código real

```plsql
-- JRIO INICIO
/* PROYECTO LIMITES DE COBERTURA E INDEMNIZACION 11/12/2017 JRIO */
--validar los meses del limite
BEGIN
  SELECT TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HL.HST_SOLICITUD,HL.HST_NMRO_PLZA,'00','12','01'),
                          HL.HST_LIMITE_MESES)) FCHA_VENC
    INTO FCHA_VENC_LIM
    FROM HIST_LIMITES_COB_INDEM HL
   WHERE HL.HST_TIPO_LIMITE = 'C'
     AND HL.HST_FCHA_ACT = (SELECT MAX(HL1.HST_FCHA_ACT)
                              FROM HIST_LIMITES_COB_INDEM HL1
                             WHERE HL1.HST_TIPO_LIMITE = 'C'
                               AND NVL(HL1.HST_LIMITE_MESES,0) <> 0
                               AND HL1.HST_SOLICITUD = HL.HST_SOLICITUD
                               AND HL1.HST_NMRO_PLZA = HL.HST_NMRO_PLZA
                               AND HL1.HST_SOLICITUD = :DVA_NMRO_SLCTUD);
EXCEPTION WHEN OTHERS THEN
  FCHA_VENC_LIM := NULL;
END;
IF TRUNC(FCHA_VENC_LIM) <= TRUNC(:DVA_FCHA_MRA) THEN
  MOSTRAR_MENSAJE('El siniestro quedara Objetado por Cobertura de Indemnización..  '||FCHA_VENC_LIM,'I',FALSE);
  -- llamar paquete pkg_objetar_subsanar.prc_objetar.
  PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(
                       :DVA_NMRO_SLCTUD,
                       :SNA_NMRO_SNSTRO,
                       :DVA_FCHA_MRA,
                       '01',
                       '12',
                       :SNA.SNA_ESTDO_SNSTRO,
                       0, --DEDUCCION
                       '03',
                       'S',
                       VMENSAJE);
  IF VMENSAJE IS NOT NULL THEN
    MOSTRAR_MENSAJE('Error al Objetar el Siniestro. '||sqlerrm,'E',FALSE);
    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
    PRESENTACION;
  END IF;
END IF;
--- JRIO FIN 	
```

> En el `.fmt` el `END IF` de `IF VMENSAJE IS NOT NULL` y el del `IF TRUNC(FCHA_VENC_LIM)…` están mal sangrados (en el original aparecen alineados con el cuerpo del `IF` externo); la estructura mostrada es la lógica real según el balance de `IF`/`END IF`.

**Parámetros de `PRC_OBJETAR` por posición (deducidos del uso):** (1) solicitud; (2) número de siniestro; (3) fecha de mora; (4) `'01'` (amparo básico); (5) `'12'` (ramo); (6) estado actual del siniestro; (7) `0` (comentario del fuente: `--DEDUCCION`); (8) `'03'`; (9) `'S'`; (10) `OUT VMENSAJE`. El significado de (8) y (9) **no es visible** en el `.fmt`: por consistencia con otros usos, `'03'` coincide con el valor de `SNA_ESTDO_PGO` que `KEY-DELREC` de `VSN` interpreta como "objetado" (`SNA_ESTDO_PGO = '03'`), pero esto es una inferencia y no una afirmación.

**Gotchas de F16:**

1. **Mensaje de error erróneo:** `MOSTRAR_MENSAJE('Error al Objetar el Siniestro. '||sqlerrm,...)` concatena `sqlerrm` (último error de la sesión) en lugar de `VMENSAJE`, que es el mensaje real devuelto por el paquete.
2. **Valores literales:** `'00'`, `'12'`, `'01'` para `FECHA_INGRESO_SEG` y `PRC_OBJETAR` están hardcodeados (ramo `'12'`, amparo `'01'`).
3. **Sin límite → sin objeción:** el `WHEN OTHERS` convierte cualquier fallo de la consulta en "sin límite" (el siniestro se guarda sin objetar), incluso errores técnicos.
4. **Condición `<=`:** si la mora es exactamente el día del vencimiento, se objeta.
5. **Mensaje informativo con `FALSE`:** no detiene el guardado; la objeción ocurre dentro del mismo guardado y el `COMMIT` final la confirma junto con el resto.

---


<!-- doc L7877-L7934 -->
### F17. Reservas de Siniestro para Pólizas Tipo `'C'` (`PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA`)

#### Descripción

Tramo final de `KEY-COMMIT` (marcado `--MABO RESERVAS INICIO / FINAL`). Para pólizas tipo `'C'` (`PLZAS.POL_TPOPLZA = 'C'`; el significado del código de tipo no es visible, la forma sólo distingue `'I'` = individual de `'C'`) suma el **valor asegurado** (`DRV_ASGRDO`) de los conceptos `'01'` y `'02'` de todos los registros del bloque `VSN` y registra la **reserva** del siniestro con ese total.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Fin de la logica de deuda"] --> B["GO_BLOCK VSN; FIRST_RECORD"]
    B --> C["SELECT POL_TPOPLZA de PLZAS por SNA_NMRO_PLZA"]
    C --> D{"Tipo = C?"}
    D -->|"No"| H["COMMIT"]
    D -->|"Si"| E["LOOP VSN: suma DRV_ASGRDO de conceptos 01 y 02 hasta LAST_RECORD"]
    E --> F{"Total distinto de 0?"}
    F -->|"No"| H
    F -->|"Si"| G["PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA siniestro, ramo, total, OUT VMENSAJE"]
    G --> I{"VMENSAJE no nulo?"}
    I -->|"Si"| J["Error: Error al Ingresar Reserva del Siniestro. No se Crea Siniestro + CLEAR_FORM + PRESENTACION"]
    I -->|"No"| H
    H --> K["GO_BLOCK DVA; GO_ITEM DVA_NMRO_SLCTUD"]
```

#### Campos Involucrados

| Bloque | Ítem | Uso |
|--------|------|-----|
| VSN | `VSN_CNCPTO_VLOR`, `DRV_ASGRDO` | Conceptos `'01'`,`'02'` y valor asegurado a sumar |
| SNA | `SNA_NMRO_PLZA`, `SNA_NMRO_SNSTRO`, `SNA_RAM_CDGO` | Póliza, siniestro y ramo de la reserva |
| Local | `V_TIPO`, `V_DRV_VLOR_CNSTTDO`, `VMENSAJE` | Tipo de póliza, acumulado, mensaje |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-164 | Restricción de tipo | Sólo las pólizas tipo `'C'` generan reserva | `IF V_TIPO = 'C' THEN` | — |
| RN-165 | Cálculo condicional | La reserva es la suma de `DRV_ASGRDO` (valor **asegurado**, no avisado ni constituido) de todos los conceptos `'01'`,`'02'` del bloque `VSN` | `IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN V_DRV_VLOR_CNSTTDO := nvl(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO` | — |
| RN-166 | Precondición | Sólo se registra si el total es distinto de cero | `IF NVL(V_DRV_VLOR_CNSTTDO,0) <> 0` | — |
| RN-167 | Integridad | Si el paquete devuelve un mensaje, el siniestro **no se crea** (JRIO 26/06/2019: "Manejo de Errores") | `IF VMENSAJE IS NOT NULL THEN … CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK)` | "Error al Ingresar Reserva del Siniestro. "‖`VMENSAJE`‖" No se Crea Siniestro." (`E`, `FALSE`) |

#### Operaciones de Base de Datos

| Operación | Objeto | Detalle |
|-----------|--------|---------|
| SELECT | `PLZAS` | `POL_TPOPLZA` por `POL_NMRO_PLZA = :SNA_NMRO_PLZA` (sin filtrar clase ni ramo) |
| EXEC | `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(siniestro, ramo, valor, OUT mensaje)` | Paquete externo (*código fuente no visible*); `--commit;` comentado tras la llamada |

**Gotchas de F17:**

1. La variable se llama `V_DRV_VLOR_CNSTTDO` ("constituido") pero acumula `DRV_ASGRDO` (valor **asegurado**).
2. **Exceso de `FIRST_RECORD`/`NEXT_RECORD`:** el bucle depende de la navegación del bloque `VSN` (UI); en una reimplementación debe ser una suma de los conceptos del siniestro.
3. **Sin filtro por amparo:** suma los conceptos `'01'`/`'02'` de **todos los amparos** cargados en el bloque `VSN` visible (el bloque muestra los conceptos del amparo actual del registro `AMS`; con más de un amparo en `AMS` sólo se suman los del amparo posicionado — comportamiento dependiente de la UI).
4. **La excepción interna** (`NO_DATA_FOUND` si la póliza no existe) no está manejada: el `BEGIN … END` no tiene `EXCEPTION`, por lo que un error se propaga al trigger y aborta el guardado.
5. **Después de `CLEAR_FORM` en el bloque de error el flujo continúa hasta `COMMIT;`** (ver gotcha 1 de F15).

---

