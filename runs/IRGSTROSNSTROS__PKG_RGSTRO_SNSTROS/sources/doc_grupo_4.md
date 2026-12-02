<!-- doc L3831-L4937 -->
### F10. Búsqueda de Riesgos Vigentes y Carga Automática de Conceptos / Valores

#### Descripción

Al digitar la solicitud y las fechas (F4), la forma reconstruye **automáticamente** el amparo básico (`'01'`) y todos sus conceptos de valor asegurado a partir del seguro, sin que el usuario los digite. La lógica decide **de qué foto del seguro** tomar los valores según la relación entre la **fecha de mora** (`DVA_FCHA_MRA`) y la vigencia del riesgo:

- **Riesgo vigente** (`RSGOS_VGNTES` / `RSGOS_VGNTES_AMPRO` / `RSGOS_VGNTES_AVLOR`): cuando la mora cae en o después del inicio de vigencia actual (`RVI_FCHA_DSDE_ACTUAL`).
- **Riesgo de recibos** (`RSGOS_RCBOS` / `RSGOS_RCBOS_AMPRO` / `RSGOS_RCBOS_AVLOR`): cuando la mora es anterior al inicio de la vigencia actual (el seguro tuvo otros valores en el período previo, p. ej. por un aumento de canon).
- **Mixto (`AMBOS = 'S'`)**: el siniestro cubre dos períodos (`GLOBAL.PERIODOS`, por defecto 2) y el primero se toma de recibos y el segundo de vigentes; el aviso queda marcado `SNA_DSCRPCION_ESTDO := 'A'` (marca de aumento entre meses).
- **Retirado**: no hay riesgo vigente; si el riesgo estaba en recibos a la fecha de mora se lee la novedad de retiro (`RSGOS_RCBOS_NVDAD`, tipo de novedad `'02'`), se calculan los períodos con `TRAER_PERIODOS` y, si son más de uno, se convierten los conceptos a **recuperación** (`RIESGO_PERIODO_ANTERIOR_R`) y se activa `GLOBAL.INSERTAR_RECUPERACION`.
- **Nunca asegurado pero estudiado**: `BUSCA_ESTUDIO` consulta `SLCTDES_ESTDIOS` y abre la ventana `PAGE_2` para capturar la dirección (bloque `DRC`).

Existen **dos variantes** del procedimiento principal: `PR_BUSCAR_RSGOS_VGNTES` (fecha de mora nueva, INSERT) y `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA` (cambio de fecha de mora en UPDATE; ver F10). Además, `PR_VALIDA_CONCEPTO` recalcula los valores de **un solo concepto** digitado por el usuario (F11).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["PR_BUSCAR_RSGOS_VGNTES"] --> B["IBUSCA_POLIZA: poliza, clase, ramo, SIMON"]
    B --> C["GLOBAL.GENERA = S, GLOBAL.YA_GENERO = S, RETIRADA = S, SUM_SNA = 0"]
    C --> D{"GLOBAL.ADICIONALES = N?"}
    D -->|"No"| Z["Sin carga automatica"]
    D -->|"Si"| E{"Existe fila en RSGOS_VGNTES para la solicitud?"}
    E -->|"Si"| F{"Mora mayor o igual a RVI_FCHA_DSDE_ACTUAL?"}
    F -->|"Si"| G["RIESGO_PERIODO_ACTUAL con GLOBAL.PERIODOS"]
    G --> H{"ENCONTRO = NO?"}
    H -->|"Si"| I["Busca recibos del mes siguiente: RIESGO_PERIODO_ACTUAL n-1 y RIESGO_PERIODO_ANTERIOR 1 - AMBOS = S, SNA_DSCRPCION_ESTDO = A"]
    F -->|"No, mora antes de vigencia"| J{"Hay recibo a la fecha de mora?"}
    J -->|"Si, mes siguiente en vigente"| K["ACTUAL n-1 mas ANTERIOR 1 - AMBOS = S"]
    J -->|"Si, mes siguiente no en vigente"| L["RIESGO_PERIODO_ANTERIOR con GLOBAL.PERIODOS"]
    J -->|"No hay recibo"| M["Mes siguiente en vigente: CAMBIO_FECHA = N, RETIRO = S, ACTUAL n-1"]
    J -->|"Ninguno"| N["BUSCA_ESTUDIO"]
    E -->|"No"| O["Mensaje: La solicitud se encuentra retirada"]
    O --> P{"Recibo a la fecha de mora?"}
    P -->|"Si"| Q["Lee fecha de retiro, TRAER_PERIODOS"]
    Q --> R{"NUM_PERIODOS = 1?"}
    R -->|"Si"| S["RIESGO_PERIODO_ANTERIOR"]
    R -->|"No"| T["RETIRADA = R, RIESGO_PERIODO_ANTERIOR_R, recorre VSN: desfase, INSERTAR_RECUPERACION = S"]
    P -->|"No"| N
    I --> U["Si DVA_FCHA_MRA menor que DRV_FCHA_DSDE1 y AMBOS = N: mora = DRV_FCHA_DSDE1"]
    S --> U
    T --> U
    U --> V{"V_RESUL?"}
    V -->|"Si"| W["UP_VLDAR_RGSTRO_SNSTRO"]
    V -->|"No"| X["GENERA = N, PRIMER = S, GO DVA_FCHA_MRA"]
    W --> X
```

#### Campos Involucrados

| Bloque | Ítem | Rol en el cálculo |
|--------|------|-------------------|
| DVA | `DVA_NMRO_SLCTUD`, `DVA_FCHA_MRA`, `DVA_NMRO_PLZA`, `DVA_CLSE_PLZA`, `DVA_RAM_CDGO` | Entrada (solicitud, mora) y salida (póliza, clase, ramo) |
| DVA | `SUM_SNA_VLOR_AVSDO`, `SUM_SNA_VLOR_CNSTTDO`, `SVE_SNA_VLOR_AVSDO`, `SVE_SNA_VLOR_CNSTTDO` | Acumulados del aviso (se reinician a 0 al iniciar) |
| DVA | `DRV_FCHA_AVISO`, `DVA_VLOR_DSFSE`, `DVA_DIAS_DSFSE` | Fecha de aviso y salida de desfase (sólo flujo de retiro) |
| SNA | `SNA_VLOR_AVSDO`, `SNA_VLOR_CNSTTDO`, `SNA_CAUSA_SNSTRO`, `SNA_FCHA_AVSO`, `SNA_DSCRPCION_ESTDO`, `SNA_NMRO_PLZA/CLSE_PLZA/RAM_CDGO` | Salida: valores totales del aviso, causa `'01'`, marca de aumento `'A'` |
| AMS | `AMS_CDGO_AMPRO`, `AMS_RAM_CDGO`, `AMS_ESTDO`, `AMS_VLOR_AVSDO`, `AMS_VLOR_CNSTTDO`, `DSP_APR_DSCRPCION`, `SVE_*` | Amparo básico creado en memoria |
| VSN | `VSN_CNCPTO_VLOR`, `VSN_PRDOS`, `DRV_ASGRDO`, `DRV_VLOR_AVSDO`, `DRV_VLOR_CNSTTDO`, `VSN_VLOR_AVSDO`, `VSN_VLOR_CNSTTDO`, `DRV_FCHA_DSDE1/HSTA1/DIAS1/VLOR1`, `DRV_FCHA_DSDE2/HSTA2/DIAS2/VLOR2` | Conceptos del amparo; las parejas `1` y `2` representan el período 1 (mes de mora) y período 2 (mes siguiente) |
| TOOLBAR | `RETIRADA` | `'S'` normal; `'R'` cuando es retiro con recuperación |
| GLOBAL | `GENERA`, `YA_GENERO`, `PRIMER`, `ADICIONALES`, `PERIODOS`, `CAMBIO_FECHA`, `RETIRO`, `INSERTAR_RECUPERACION`, `DIRECCION` | Control de flujo |

#### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-110 | Precondición | La carga automática sólo se ejecuta si no hay amparos adicionales en curso | `IF :GLOBAL.ADICIONALES = 'N' THEN` | — |
| RN-111 | Cálculo condicional | Si la mora es posterior o igual al inicio de la vigencia actual se usan los valores del riesgo vigente por `GLOBAL.PERIODOS` períodos | `trunc(:DVA.DVA_FCHA_MRA) >= trunc(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL)` → `RIESGO_PERIODO_ACTUAL(:GLOBAL.PERIODOS,:DVA_FCHA_MRA,ENCONTRO)` | — |
| RN-112 | Cálculo condicional | Si el riesgo vigente no tiene amparo básico a esa fecha (`ENCONTRO = 'NO'`) y el mes siguiente a la mora está en recibos, el siniestro se parte en 1 período de recibos + (n−1) de vigente y se marca el aviso como aumento | `FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31; DIAS := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE,'dd')); FCHA_SIGUIENTE := FCHA_SIGUIENTE - DIAS + 1;` (primer día del mes siguiente); `:SNA.SNA_DSCRPCION_ESTDO := 'A'; AMBOS := 'S'` | — |
| RN-113 | Cálculo condicional | Si la mora es anterior a la vigencia actual y hay recibo en la fecha de mora, y el mes siguiente ya está en el riesgo vigente → modo mixto (`AMBOS = 'S'`); si no → todos los períodos desde recibos | `IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL)` | — |
| RN-114 | Cálculo condicional | Si no hay recibo en la fecha de mora pero el mes siguiente está en el riesgo vigente → se interpreta como **retiro**: `GLOBAL.CAMBIO_FECHA := 'N'`, `GLOBAL.RETIRO := 'S'` y se cargan `n−1` períodos del vigente | `ELSE CLOSE C_SRSGOS_RCBOS; IF TRUNC(FCHA_SIGUIENTE) >= ...` | — |
| RN-115 | Validación de estado | Si la solicitud no está en riesgos vigentes se informa que está retirada y se busca en recibos | — | "La solicitud se encuentra retirada." (`I`) |
| RN-116 | Integridad | En retiro, la fecha de retiro se obtiene de la novedad `'02'` del amparo `'01'` para el certificado del recibo | `SELECT REN_FCHA_NVDAD ... FROM RSGOS_RCBOS_NVDAD WHERE REN_CDGO_AMPRO = '01' AND ... AND REN_TPO_NVDAD = '02'` | "No se encontro la fecha de retiro del riesgo" / "Error al consultar la fecha de retiro del riesgo" (`e`, raise TRUE) |
| RN-117 | Cálculo condicional | Retiro con más de un período: los conceptos pasan a recuperación (`RETIRADA = 'R'`, `PERIODOS := 2`), se calcula el desfase y se activa `GLOBAL.INSERTAR_RECUPERACION := 'S'` | `NUM_PERIODOS := TRAER_PERIODOS(FECHA_RETIRO,MENSAJE,V_PRDO); IF NUM_PERIODOS = 1 THEN ... ELSE ...` | — |
| RN-118 | Precondición | Si la solicitud nunca estuvo en el seguro, debe haber sido estudiada | `BUSCA_ESTUDIO`: `C_SSLCTDES_ESTDIOS%NOTFOUND` | "La Solicitud nunca se ha estudiado" (`E`, raise TRUE) |
| RN-119 | Cálculo condicional | Si la mora es menor al inicio del primer período calculado y no es modo mixto, la mora se ajusta al inicio del período | `IF :DVA_FCHA_MRA < :VSN.DRV_FCHA_DSDE1 AND AMBOS = 'N' THEN :DVA_FCHA_MRA := :VSN.DRV_FCHA_DSDE1` | — |
| RN-120 | Cálculo condicional | Período 1 = `DRV_FCHA_DSDE1 .. ADD_MONTHS(DSDE,P_PRDOS)-1`, `DRV_DIAS1 = P_PRDOS*30`; período 2 usa `DRV_*2` y los acumulados | `ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1`, `P_PRDOS *30` | — |

#### Operaciones de Base de Datos

| Tabla | Operación | Uso |
|-------|-----------|-----|
| `RSGOS_VGNTES` | SELECT (cursor `C_SRSGOS_VGNTES`: `RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD`) | Riesgo vigente de la solicitud |
| `RSGOS_VGNTES_AMPRO` + `AMPROS_PRDCTO` | SELECT (`APR_TPO_AMPRO = 'B'`, `TRUNC(RVA_FCHA_DSDE_ACTUAL) <= TRUNC(FCHA_DSDE)`) | Amparo básico vigente |
| `RSGOS_VGNTES_AVLOR` | SELECT (`ORDER BY RVL_CNCPTO_VLOR` — Mantis 25237 GGM 14/04/2014) | Valores por concepto |
| `RSGOS_RCBOS` | SELECT (cursor `C_SRSGOS_RCBOS(FECHA_RECIBO)` con `MAX(RIR_FCHA_MDFCCION)`) | Riesgo del recibo previo |
| `RSGOS_RCBOS_AMPRO` + `AMPROS_PRDCTO` / `RSGOS_RCBOS_AVLOR` (+ `VLRES_PRDCTO` en la variante `_R`) | SELECT | Amparo/valores del recibo |
| `RSGOS_RCBOS_NVDAD` | SELECT | Fecha de retiro (`REN_TPO_NVDAD = '02'`) |
| `SLCTDES_ESTDIOS` + `ARRNDTRIOS` | SELECT | `BUSCA_ESTUDIO` |

La unidad **no escribe en base de datos**: sólo llena ítems de los bloques `DVA/SNA/AMS/VSN`; la persistencia ocurre en el guardado (F15).

#### Integraciones

`IBUSCA_POLIZA` (*código fuente no visible*; contrato por uso: `(solicitud, OUT tpo_id, OUT nmro_id, OUT nombre, OUT BOOLEAN resultado, OUT póliza, OUT clase, OUT ramo, OUT póliza_simon)`), `TRAER_PERIODOS`, `UP_VLDAR_RGSTRO_SNSTRO` (llamada sólo `IF V_RESUL`), `MOSTRAR_MENSAJE`, ventana `PAGE_2` + canvas `cg$page_5` + bloque `DRC` (`BUSCA_ESTUDIO`).

#### Triggers y Procedimientos Participantes

**Código real — `PR_BUSCAR_RSGOS_VGNTES` (9723): cabecera, variables y proceso principal**

```plsql
/* Este procedimiento obtiene los valores asegurados para el amparo basico, cuando se digita
   la Solicitud */
PROCEDURE PR_BUSCAR_RSGOS_VGNTES IS
  V_TPO_IDNTFCCION  VARCHAR2(50);
  V_NMRO_IDNTFCCION NUMBER;
  V_NMBRE           VARCHAR2(250);
  V_RESUL           BOOLEAN;
  V_NMRO_PLZA       NUMBER;
  V_CLSE_PLZA       VARCHAR2(20);
  V_RAM_CDGO        VARCHAR2(20);
  V_POLIZA_SIMON    NUMBER;
BEGIN
  IBUSCA_POLIZA(:DVA_NMRO_SLCTUD, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, V_NMBRE, V_RESUL,
                V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO, V_POLIZA_SIMON);
  DECLARE 
    CURSOR C_SRSGOS_VGNTES IS 
      SELECT * FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
    CURSOR C_SRSGOS_RCBOS( FECHA_RECIBO DATE) IS 
      SELECT * FROM RSGOS_RCBOS 
       WHERE RIR_NMRO_ITEM          = :DVA.DVA_NMRO_SLCTUD
         AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= FECHA_RECIBO 
         AND RIR_FCHA_MDFCCION = (SELECT MAX(RIR_FCHA_MDFCCION) 
                                    FROM RSGOS_RCBOS
                                   WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
                                     AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= FECHA_RECIBO)
    ORDER BY RIR_FCHA_DSDE_ACTUAL DESC;
    P_RSGOS_VGNTES         C_SRSGOS_VGNTES%ROWTYPE;
    P_RSGOS_RCBOS          C_SRSGOS_RCBOS%ROWTYPE;
    VALOR_DESFASE          NUMBER(18,2); 
    PERIODOS               NUMBER(4);  
    REG_AMPARO             NUMBER(4);
    FCHA_SIGUIENTE         DATE; 
    DIAS                   NUMBER(4);  
    NUM_PERIODOS           NUMBER(4); 
    ENCONTRO               VARCHAR2(2):= 'SI';
    AMBOS                  VARCHAR2(1);
    fecha_retiro           DATE;
    MENSAJE                VARCHAR2(100);
    V_ENTRO                VARCHAR2(1):='N';
    VALOR_ANT              NUMBER;  VALOR_1_01 NUMBER;  VALOR_2_01 NUMBER;
    V_CANON                NUMBER;  V_CUOTA    NUMBER;  V_PRDO     VARCHAR2(10); 
    -- (4 subprocedimientos locales: ver más abajo)
  /* PROCESO PRINCIPAL */  
  BEGIN   
    :RETIRADA := 'S';
    :GLOBAL.GENERA   := 'S';
    :GLOBAL.YA_GENERO := 'S';
    AMBOS := 'N';
    :DVA.SUM_SNA_VLOR_AVSDO   := 0; 
    :DVA.SUM_SNA_VLOR_CNSTTDO := 0;
    IF :GLOBAL.ADICIONALES = 'N' THEN
      OPEN C_SRSGOS_VGNTES; 
      FETCH C_SRSGOS_VGNTES INTO P_RSGOS_VGNTES;  
      IF C_SRSGOS_VGNTES%FOUND THEN
        IF trunc(:DVA.DVA_FCHA_MRA) >= trunc(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN    
          RIESGO_PERIODO_ACTUAL(:GLOBAL.PERIODOS,:DVA_FCHA_MRA,ENCONTRO);         
          IF ENCONTRO = 'NO' THEN
            :SNA.SNA_DSCRPCION_ESTDO := 'A';
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
            DIAS  :=  TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
            FCHA_SIGUIENTE  := FCHA_SIGUIENTE -DIAS +1;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); 
            FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;   
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE  C_SRSGOS_RCBOS;
              NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
              ENCONTRO := 'SI';
              RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO); 
              GO_BLOCK('AMS');
              FIRST_RECORD;          
              RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA);            
              AMBOS := 'S';
            END IF;
          END IF;
        ELSE
          /* El Riesgo Vigente no corresponde a la fecha de Mora pero revisamos si estaba
             vigente en Riesgos Recibos */
          IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN 
            FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
            DIAS  :=  TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
            FCHA_SIGUIENTE  := FCHA_SIGUIENTE -DIAS +1;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); 
            FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE  C_SRSGOS_RCBOS;
              IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO);                
                RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA);               
                AMBOS := 'S';
                :SNA.SNA_DSCRPCION_ESTDO := 'A';
              ELSE            	
                RIESGO_PERIODO_ANTERIOR(:GLOBAL.PERIODOS,:DVA_FCHA_MRA);               
              END IF;
            ELSE
              CLOSE  C_SRSGOS_RCBOS;
              IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN
                :GLOBAL.CAMBIO_FECHA := 'N';
                :GLOBAL.RETIRO   := 'S';
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO);    
              ELSE
                OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); 
                FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
                IF C_SRSGOS_RCBOS%FOUND THEN
                  NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;                  
                  RIESGO_PERIODO_ANTERIOR(NUM_PERIODOS,FCHA_SIGUIENTE);                
                ELSE
                  :DVA_NMRO_PLZA        :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
                  :DVA_CLSE_PLZA        :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
                  :DVA.DVA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
                  BUSCA_ESTUDIO;
                END IF;
              END IF; 
            END IF;
          ELSE
            :DVA_NMRO_PLZA        :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
            :DVA_CLSE_PLZA        :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
            :DVA.DVA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
            BUSCA_ESTUDIO;
          END IF;
        END IF;
      ELSE
        /* Es Posible que este Retirado del Seguro. En ese caso revisamos si estaba en el seguro en la Fecha de Mora */
        mostrar_mensaje('La solicitud se encuentra retirada.','I',FALSE);
        OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); 
        FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
        IF C_SRSGOS_RCBOS%FOUND THEN
          BEGIN
            SELECT REN_FCHA_NVDAD 
              INTO FECHA_RETIRO
              FROM RSGOS_RCBOS_NVDAD
             WHERE REN_CDGO_AMPRO = '01'
               AND REN_NMRO_ITEM  = :DVA_NMRO_SLCTUD
               AND REN_NMRO_PLZA  = :DVA_NMRO_PLZA
               AND REN_CLSE_PLZA  = :DVA_CLSE_PLZA
               AND REN_RAM_CDGO   = :DVA_RAM_CDGO
               AND REN_TPO_NVDAD  = '02'
               AND REN_NMRO_CRTFCDO = P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('No se encontro la fecha de retiro del riesgo','e',TRUE);
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo','e',TRUE);    
          END;
          NUM_PERIODOS := TRAER_PERIODOS(FECHA_RETIRO,MENSAJE,V_PRDO);
          :GLOBAL.CAMBIO_FECHA := 'N';
          :GLOBAL.RETIRO   := 'S';
          IF NUM_PERIODOS =  1 THEN         	
            RIESGO_PERIODO_ANTERIOR(NUM_PERIODOS,:DVA_FCHA_MRA);             
          ELSE
            :RETIRADA := 'R';
            PERIODOS := 2;
            RIESGO_PERIODO_ANTERIOR_R(PERIODOS,:DVA_FCHA_MRA); 
            go_block('vsn');
            LOOP
              :VSN_PRDOS := PERIODOS;
              VALOR_DESFASE := (:VSN.VSN_VLOR_CNSTTDO/NUM_PERIODOS) * (PERIODOS);
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := (:VSN.VSN_VLOR_CNSTTDO/PERIODOS) * (PERIODOS);
                :DVA_DIAS_DSFSE := (PERIODOS) * 30;
                :GLOBAL.INSERTAR_RECUPERACION:= 'S';  
              END IF;
              :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + VALOR_DESFASE;
              :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + VALOR_DESFASE;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + VALOR_DESFASE;
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
          END IF;
        ELSE
          /* Si no se Encuentra en Riesgos Vigentes ni en Riesgos Recibos se revisa si la Solicitud
             fue Estudiada alguna vez, si es asi se recibe el siniestro */
          BUSCA_ESTUDIO;
        END IF;
      END IF; 
      IF :DVA_FCHA_MRA < :VSN.DRV_FCHA_DSDE1 AND AMBOS = 'N' THEN
        :DVA_FCHA_MRA  := :VSN.DRV_FCHA_DSDE1;
      END IF;
    END IF;
    IF V_RESUL THEN   
      UP_VLDAR_RGSTRO_SNSTRO;
    END IF;
  END;   
  :GLOBAL.GENERA   := 'N';
  :GLOBAL.PRIMER   := 'S';
  GO_BLOCK('DVA');
  GO_ITEM('DVA_FCHA_MRA');
END;
```

**Sub-procedimiento `RIESGO_PERIODO_ACTUAL(P_PRDOS NUMBER, FCHA_DSDE DATE, ENCONTRO IN OUT VARCHAR2)` (línea 10109) — cursores y bucles reales:**

```plsql
CURSOR C_SRSGOS_VGNTES_AMPRO(P_RVA_RAM_CDGO VARCHAR2, P_RVA_NMRO_PLZA NUMBER,
                             P_RVA_NMRO_ITEM NUMBER, P_RVA_CLSE_PLZA VARCHAR2) IS 
  SELECT a.*,b.APR_DSCRPCION 
    FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b
   WHERE b.APR_RAM_CDGO = a.RVA_RAM_CDGO 
     AND b.APR_CDGO_AMPRO =  a.RVA_CDGO_AMPRO 
     AND APR_TPO_AMPRO = 'B'
     AND RVA_RAM_CDGO  = P_RVA_RAM_CDGO
     AND RVA_NMRO_PLZA = P_RVA_NMRO_PLZA
     AND RVA_NMRO_ITEM = P_RVA_NMRO_ITEM 
     AND RVA_CLSE_PLZA = P_RVA_CLSE_PLZA 
     AND TRUNC(RVA_FCHA_DSDE_ACTUAL) <= TRUNC(FCHA_DSDE);

CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2, P_RVL_NMRO_PLZA NUMBER, P_RVL_NMRO_ITEM NUMBER,
                             P_RVL_CLSE_PLZA VARCHAR2, P_RVL_CDGO_AMPRO VARCHAR2) IS 
  SELECT * FROM RSGOS_VGNTES_AVLOR
   WHERE RVL_RAM_CDGO = P_RVL_RAM_CDGO AND RVL_NMRO_PLZA = P_RVL_NMRO_PLZA
     AND RVL_NMRO_ITEM = P_RVL_NMRO_ITEM AND RVL_CLSE_PLZA = P_RVL_CLSE_PLZA
     AND RVL_CDGO_AMPRO = P_RVL_CDGO_AMPRO
   ORDER BY RVL_CNCPTO_VLOR;  -- MANTIS 25237 GGM. 14/04/2014

BEGIN
  :DVA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA;  :DVA_CLSE_PLZA := P_RSGOS_VGNTES.RVI_CLSE_PLZA;
  :DVA.DVA_RAM_CDGO := P_RSGOS_VGNTES.RVI_RAM_CDGO;
  :SNA.SNA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA; :SNA.SNA_CLSE_PLZA := P_RSGOS_VGNTES.RVI_CLSE_PLZA;
  :SNA.SNA_RAM_CDGO := P_RSGOS_VGNTES.RVI_RAM_CDGO;
  ENCONTRO := 'NO';         
  OPEN C_SRSGOS_VGNTES_AMPRO(P_RSGOS_VGNTES.RVI_RAM_CDGO, P_RSGOS_VGNTES.RVI_NMRO_PLZA,  
                             P_RSGOS_VGNTES.RVI_NMRO_ITEM, P_RSGOS_VGNTES.RVI_CLSE_PLZA);
  GO_BLOCK('AMS');
  FIRST_RECORD;  
  LOOP
    FETCH C_SRSGOS_VGNTES_AMPRO INTO P_RSGOS_VGNTES_AMPRO; 
    IF C_SRSGOS_VGNTES_AMPRO%FOUND THEN        	
      :SNA.SNA_VLOR_AVSDO   := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS;
      :SNA.SNA_VLOR_CNSTTDO := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS;
      :DVA.SVE_SNA_VLOR_AVSDO := :SNA.SNA_VLOR_AVSDO;  :DVA.SVE_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
      :DVA.SUM_SNA_VLOR_AVSDO := :SNA.SNA_VLOR_AVSDO;  :DVA.SUM_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
      :SNA.SNA_CAUSA_SNSTRO := '01';  :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO;
      :AMS_ESTDO := '02';
      :AMS_CDGO_AMPRO := P_RSGOS_VGNTES_AMPRO.RVA_CDGO_AMPRO;  :AMS_RAM_CDGO := P_RSGOS_VGNTES_AMPRO.RVA_RAM_CDGO;
      :AMS_VLOR_AVSDO   := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS;
      :AMS_VLOR_CNSTTDO := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS;
      :DSP_APR_DSCRPCION := P_RSGOS_VGNTES_AMPRO.APR_DSCRPCION; 
      ENCONTRO := 'SI';
      NEXT_RECORD;
    ELSE      	
      IF ENCONTRO = 'SI' THEN EXIT; ELSE ENCONTRO := 'NO'; EXIT; END IF;
    END IF;
  END LOOP;   
  GO_RECORD(1);
  :SNA.SVE_AMS_VLOR_AVSDO := :AMS.AMS_VLOR_AVSDO;  :SNA.SVE_AMS_VLOR_CNSTTDO := :AMS.AMS_VLOR_CNSTTDO; 
  /* Trae todos los valores asegurados para los conceptos del amparo */         
  OPEN C_SRSGOS_VGNTES_AVlOR(P_RSGOS_VGNTES.RVI_RAM_CDGO, P_RSGOS_VGNTES.RVI_NMRO_PLZA,  
                             P_RSGOS_VGNTES.RVI_NMRO_ITEM, P_RSGOS_VGNTES.RVI_CLSE_PLZA, :AMS.AMS_CDGO_AMPRO);
  GO_BLOCK('VSN');
  FIRST_RECORD;
  LOOP
    FETCH C_SRSGOS_VGNTES_AVLOR INTO P_RSGOS_VGNTES_AVLOR; 
    IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
      :VSN_PRDOS := P_PRDOS; 
      :VSN.VSN_CNCPTO_VLOR := P_RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR;  
      :VSN.DRV_ASGRDO := P_RSGOS_VGNTES_AVLOR.RVL_VLOR; 
      :VSN.DRV_VLOR_AVSDO := P_RSGOS_VGNTES_AVLOR.RVL_VLOR; 
      :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
      :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO;   
      :VSN.DRV_VLOR_CNSTTDO := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;   
      :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
      :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO; 
      :VSN.DRV_FCHA_DSDE1 := FCHA_DSDE;
      :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
      :VSN.DRV_DIAS1 := P_PRDOS *30;
      :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO;           
      :VSN.DRV_FCHA_DSDE2 := null; :VSN.DRV_FCHA_HSTA2 := null;    
      :VSN.DRV_DIAS2 := 0;         :VSN.DRV_VLOR2 := 0;  
      NEXT_RECORD;                
    ELSE
      EXIT;
    END IF;
  END LOOP;   
  GO_RECORD(1);    
END; 
```

**Sub-procedimientos `RIESGO_PERIODO_ANTERIOR` (9787) y `RIESGO_PERIODO_ANTERIOR_R` (9933):** comparten la misma estructura (dos cursores parametrizados sobre `RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b WHERE APR_TPO_AMPRO = 'B'` y `RSGOS_RCBOS_AVLOR`; ambos llenan `AMS` y recorren `VSN` con `NEXT_RECORD`). Se muestra a continuación el cursor de valores de ambas variantes y la diferencia real entre ellas:

```plsql
-- RIESGO_PERIODO_ANTERIOR(P_PRDOS NUMBER, FCHA_DSDE DATE)  -- valores normales
CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO VARCHAR2, P_RAV_NMRO_ITEM NUMBER, P_RAV_NMRO_CRTFCDO NUMBER,
                            P_RAV_NMRO_PLZA NUMBER, P_RAV_CLSE_PLZA VARCHAR2, P_RAV_RAM_CDGO VARCHAR2) IS 
  SELECT * FROM RSGOS_RCBOS_AVLOR
   WHERE RAV_CDGO_AMPRO = P_RAV_CDGO_AMPRO AND RAV_NMRO_ITEM = P_RAV_NMRO_ITEM
     AND RAV_NMRO_CRTFCDO = P_RAV_NMRO_CRTFCDO AND RAV_NMRO_PLZA = P_RAV_NMRO_PLZA
     AND RAV_CLSE_PLZA = P_RAV_CLSE_PLZA AND RAV_RAM_CDGO = P_RAV_RAM_CDGO;

-- RIESGO_PERIODO_ANTERIOR_R(P_PRDOS NUMBER, FCHA_DSDE DATE)  -- convierte a conceptos de recuperación
CURSOR C_SRSGOS_RCBOS_AVLOR(...mismos parámetros...) IS 
  SELECT a.*, b.* 
    FROM RSGOS_RCBOS_AVLOR a, VLRES_PRDCTO b
   WHERE B.VPR_RAM_CDGO = P_RAV_RAM_CDGO AND A.RAV_CNCPTO_VLOR = B.VPR_CDGO
     AND RAV_CDGO_AMPRO = P_RAV_CDGO_AMPRO AND RAV_NMRO_ITEM = P_RAV_NMRO_ITEM
     AND RAV_NMRO_CRTFCDO = P_RAV_NMRO_CRTFCDO AND RAV_NMRO_PLZA = P_RAV_NMRO_PLZA
     AND RAV_CLSE_PLZA = P_RAV_CLSE_PLZA AND RAV_RAM_CDGO = P_RAV_RAM_CDGO;
```

| Aspecto | `RIESGO_PERIODO_ANTERIOR` | `RIESGO_PERIODO_ANTERIOR_R` |
|---------|--------------------------|----------------------------|
| Concepto asignado a `VSN_CNCPTO_VLOR` | `RAV_CNCPTO_VLOR` (concepto de siniestro) | `VPR_VLOR_RCPRCION` (concepto de recuperación asociado, vía `VLRES_PRDCTO`) |
| `SNA_VLOR_CNSTTDO` / `AMS_VLOR_CNSTTDO` | acumula `RRA_VLOR_ASGRDO_FLTNTE * P_PRDOS` | se fija en `0` |
| `DRV_VLOR_CNSTTDO` / `VSN_VLOR_CNSTTDO` | `RAV_VLOR` (× períodos) | `0` |
| `DRV_ASGRDO` | `RAV_VLOR` en la primera fila | no se asigna |
| Acumulación | los valores del recibo se **suman** a lo ya cargado (`SNA_VLOR_AVSDO + ...`) para soportar el modo mixto | ídem para el avisado |
| Cierre | `GO_RECORD(1)` en ambas; los cursores no se cierran | ídem |

Estructura de cada fila de `VSN` en las variantes de recibo cuando el concepto ya existe en el registro actual (`:VSN_CNCPTO_VLOR = RAV_CNCPTO_VLOR`): promedia el valor mensual ponderando por períodos:

```plsql
:VSN.DRV_VLOR_CNSTTDO := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS);
:VSN.DRV_VLOR_AVSDO   := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_AVSDO*:VSN_PRDOS);
:VSN_PRDOS            := :VSN_PRDOS + P_PRDOS; 
:VSN.DRV_VLOR_AVSDO   := :VSN.DRV_VLOR_AVSDO  / :VSN_PRDOS;   -- promedio por período
:VSN.DRV_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO / :VSN_PRDOS;
:VSN.VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO  + (P_RSGOS_RCBOS_AVLOR.RAV_VLOR * P_PRDOS);
:VSN.VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO + (P_RSGOS_RCBOS_AVLOR.RAV_VLOR * P_PRDOS);
:VSN.DRV_FCHA_DSDE2   := FCHA_DSDE;
:VSN.DRV_FCHA_HSTA2   := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;
:VSN.DRV_DIAS2        := P_PRDOS *30;
:VSN.DRV_VLOR2        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR; 
```

Si el concepto del registro actual es distinto, el procedimiento avanza con `LOOP NEXT_RECORD; IF :VSN_CNCPTO_VLOR IS NULL THEN ... EXIT;` hasta hallar un registro vacío y llena allí el nuevo concepto.

**Sub-procedimiento `BUSCA_ESTUDIO` (10079) — código real:**

```plsql
PROCEDURE BUSCA_ESTUDIO IS
  CURSOR C_SSLCTDES_ESTDIOS IS 
    SELECT a.*,b.ARR_NMRO_IDNTFCCION,b.ARR_TPO_IDNTFCCION    
      FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b 
     WHERE SES_NMRO = ARR_NMRO_SLCTUD
       AND SES_NMRO = :DVA.DVA_NMRO_SLCTUD;
  P_SLCTDES_ESTDIOS      C_SSLCTDES_ESTDIOS%ROWTYPE;
BEGIN
  OPEN C_SSLCTDES_ESTDIOS;    
  FETCH C_SSLCTDES_ESTDIOS INTO P_SLCTDES_ESTDIOS;
  IF C_SSLCTDES_ESTDIOS%NOTFOUND THEN
    MOSTRAR_MENSAJE ('La Solicitud nunca se ha estudiado','E',TRUE); 
  ELSE
    :GLOBAL.DIRECCION:='S';
    MOSTRAR_MENSAJE ('La Solicitud No esta en el Seguro, pero fue Estudiada','I',FALSE); 
    :DVA_NMRO_PLZA := P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;  :DVA_CLSE_PLZA := P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
    :DVA.DVA_RAM_CDGO := P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
    :SNA_NMRO_PLZA := P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;  :SNA_CLSE_PLZA := P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
    :SNA.SNA_RAM_CDGO := P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
    SHOW_window('PAGE_2');
    show_view('cg$page_5');
    go_block('DRC');
    GO_ITEM('DIRECCION');
  END IF;    
END;
```

| # | Variable / ítem | Valor / efecto |
|---|-----------------|---------------|
| 1 | `GLOBAL.DIRECCION := 'S'` | Marca que la dirección debe capturarse (bloque `DRC`, ventana `PAGE_2`) por ser una solicitud estudiada que no entró al seguro |
| 2 | `SES_NMRO_PLZA/CLSE/RAM` | Se usan como póliza de la solicitud mientras no haya riesgo |

**Variables locales de `PR_BUSCAR_RSGOS_VGNTES`:** `V_TPO_IDNTFCCION VARCHAR2(50)`, `V_NMRO_IDNTFCCION NUMBER`, `V_NMBRE VARCHAR2(250)`, `V_RESUL BOOLEAN`, `V_NMRO_PLZA NUMBER`, `V_CLSE_PLZA VARCHAR2(20)`, `V_RAM_CDGO VARCHAR2(20)`, `V_POLIZA_SIMON NUMBER`, `VALOR_DESFASE NUMBER(18,2)`, `PERIODOS NUMBER(4)`, `REG_AMPARO NUMBER(4)`, `FCHA_SIGUIENTE DATE`, `DIAS NUMBER(4)`, `NUM_PERIODOS NUMBER(4)`, `ENCONTRO VARCHAR2(2) := 'SI'`, `AMBOS VARCHAR2(1)`, `fecha_retiro DATE`, `MENSAJE VARCHAR2(100)`, `V_ENTRO VARCHAR2(1) := 'N'`, `VALOR_ANT`, `VALOR_1_01`, `VALOR_2_01`, `V_CANON`, `V_CUOTA NUMBER`, `V_PRDO VARCHAR2(10)`.

**Gotchas de `PR_BUSCAR_RSGOS_VGNTES`:**

1. **Variables declaradas y no usadas:** `REG_AMPARO`, `V_ENTRO`, `VALOR_ANT`, `VALOR_1_01`, `VALOR_2_01`, `V_CANON`, `V_CUOTA` (sin referencias en el código leído); de las variables `V_*` de `IBUSCA_POLIZA` sólo `V_RESUL` se usa después.
2. **`P_RSGOS_RCBOS` nunca se carga dentro de `RIESGO_PERIODO_ANTERIOR`/`_R`:** estos subprocedimientos usan el registro `P_RSGOS_RCBOS` del ámbito exterior, que sólo contiene datos si el llamador ya hizo `FETCH C_SRSGOS_RCBOS` (así ocurre en todas las ramas que los invocan).
3. **Cursores abiertos sin cerrar:** `C_SRSGOS_VGNTES` y los cursores de amparo/valor de las sub-PU nunca se cierran; en la rama `ELSE` de `FCHA_SIGUIENTE` se abre `C_SRSGOS_RCBOS` por segunda vez (con `FCHA_SIGUIENTE`) sin cerrarlo.
4. **`IF V_RESUL THEN UP_VLDAR_RGSTRO_SNSTRO` está fuera del `IF ADICIONALES = 'N'`:** se invoca incluso con amparos adicionales.
5. **Período reducido en la rama de retiro (RN-114):** `RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO)` se invoca con `NUM_PERIODOS = GLOBAL.PERIODOS - 1`, es decir, sólo se cargan los períodos posteriores al mes de la mora.
6. El 31 de `DVA_FCHA_MRA + 31` y `FCHA_SIGUIENTE - DIAS + 1` es la forma de calcular el primer día del mes siguiente (sin `ADD_MONTHS` ni `TRUNC(...,'MM')`).

---

#### F10. `PR_VALIDA_CONCEPTO`, `PR_DESCRIBE_CONCEPTO` y `PR_BUSCA_CONCEPTO_SNSTRO` (concepto digitado)

Cuando el usuario digita un concepto (`VSN_CNCPTO_VLOR`, ver F11) la forma (1) trae su descripción y bloquea/habilita los ítems de valor según el tipo (`PR_DESCRIBE_CONCEPTO`), (2) verifica que el concepto no esté ya en otro siniestro vigente del mismo ítem y fecha de mora (`PR_BUSCA_CONCEPTO_SNSTRO`) y (3) recalcula períodos, valores y fechas para ese único concepto (`PR_VALIDA_CONCEPTO`).

```mermaid
flowchart TD
    A["VSN_CNCPTO_VLOR validado"] --> B["PR_DESCRIBE_CONCEPTO"]
    B --> C{"VPR_TPO_VLOR = S?"}
    C -->|"Si"| D["DRV_VLOR_AVSDO y DRV_VLOR_CNSTTDO: no navegables, deshabilitados, no actualizables"]
    C -->|"No"| E["Ambos habilitados y editables"]
    D --> F["PR_BUSCA_CONCEPTO_SNSTRO"]
    E --> F
    F --> G{"Concepto ya registrado en otro siniestro del item y mora?"}
    G -->|"Si"| H["Mensaje E raise"]
    G -->|"No"| I["PR_VALIDA_CONCEPTO"]
    I --> J{"RSGOS_VGNTES existe?"}
    J -->|"Si, mora mayor o igual a vigencia"| K["CONCEPTO_PERIODO_ACTUAL: TAP_TPO_TSA = M ? PERIODOS : 1"]
    J -->|"Si, mora antes de vigencia"| L["Mes siguiente en vigente y recibo previo: ACTUAL n-1 + ANTERIOR 1"]
    J -->|"No existe vigente"| M["Recibo a la fecha de mora: CONCEPTO_PERIODO_ANTERIOR con VSN_PRDOS"]
```

**Reglas:**

| ID | Categoría | Descripción | Condición | Mensaje |
|----|-----------|-------------|-----------|---------|
| RN-121 | Integridad | El concepto debe existir en `VLRES_PRDCTO` para el ramo | `SELECT ... FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :VSN_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR` → `NO_DATA_FOUND` | "El Concepto No Existe" (`E`, raise TRUE) |
| RN-122 | Control de acceso (por tipo) | Los conceptos de siniestro (`VPR_TPO_VLOR = 'S'`) no permiten editar valor avisado ni constituido; los demás sí | `Set_Item_Property('DRV_VLOR_AVSDO'/'DRV_VLOR_CNSTTDO', NAVIGABLE/ENABLED/UPDATEABLE, PROPERTY_FALSE/TRUE)` | — |
| RN-123 | Integridad | Un concepto de un amparo no puede estar registrado en otro aviso vigente de la misma solicitud y fecha de mora (estados distintos de `'03'`,`'04'`,`'06'`) | `PR_BUSCA_CONCEPTO_SNSTRO`: `AVSOS_SNSTROS ... SNA_ESTDO_SNSTRO NOT IN ('03','04','06')` + `VLRES_SNSTROS` con mismo concepto, amparo y ramo | "El Concepto ya fue Registrado en otro Siniestro" (`E`, raise TRUE) |
| RN-124 | Precondición | Mensaje informativo de una rama lógicamente inalcanzable (el `IF` interno repite la condición `mora < RVI_FCHA_DSDE_ACTUAL` ya cumplida por el `ELSE` externo) | `ELSE MOSTRAR_MENSAJE('La Fecha de Mora es Mayor que el Riesgo Vigente','I',FALSE)` | "La Fecha de Mora es Mayor que el Riesgo Vigente" (`I`) |
| RN-125 | Validación de estado | Si en ningún caso el seguro estaba vigente en la mora | `'El seguro no esta Vigente en la Fecha de Mora'` | `I` |
| RN-126 | Cálculo condicional | Si el tipo de tarifa del amparo no es mensual (`TAP_TPO_TSA <> 'M'`) el concepto se calcula por 1 período y 1 día; si es `'M'`, por `GLOBAL.PERIODOS` períodos × 30 días | `IF :AMS.TAP_TPO_TSA = 'M' THEN ... DRV_DIAS1 := PRDOS*30 ELSE ... DRV_DIAS1 := 1` | — |

**Código real — `PR_DESCRIBE_CONCEPTO` (11951):**

```plsql
PROCEDURE PR_DESCRIBE_CONCEPTO IS
BEGIN
   BEGIN
      SELECT VPR_DSCRPCION,VPR_VLOR_BSE,VPR_TPO_VLOR  INTO :VSN.DSP_DSCRPCION,:VPR_VLOR_BSE,:VPR_TPO_VLOR
        FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :VSN_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR;
      IF :VPR_TPO_VLOR    = 'S' THEN
        Set_Item_Property('DRV_VLOR_AVSDO',NAVIGABLE,PROPERTY_FALSE);
        Set_Item_Property('DRV_VLOR_AVSDO',ENABLED,PROPERTY_FALSE);
        Set_Item_Property('DRV_VLOR_AVSDO',UPDATEABLE,PROPERTY_FALSE);
        Set_Item_Property('DRV_VLOR_CNSTTDO',NAVIGABLE,PROPERTY_FALSE);
        Set_Item_Property('DRV_VLOR_CNSTTDO',ENABLED,PROPERTY_FALSE);
        Set_Item_Property('DRV_VLOR_CNSTTDO',UPDATEABLE,PROPERTY_FALSE);
      ELSE
        Set_Item_Property('DRV_VLOR_AVSDO',ENABLED,PROPERTY_TRUE); 
        Set_Item_Property('DRV_VLOR_AVSDO',NAVIGABLE,PROPERTY_TRUE);
        Set_Item_Property('DRV_VLOR_AVSDO',UPDATEABLE,PROPERTY_TRUE);
        Set_Item_Property('DRV_VLOR_CNSTTDO',NAVIGABLE,PROPERTY_TRUE);
        Set_Item_Property('DRV_VLOR_CNSTTDO',ENABLED,PROPERTY_TRUE);
        Set_Item_Property('DRV_VLOR_CNSTTDO',UPDATEABLE,PROPERTY_TRUE);
      END IF;
   EXCEPTION
     WHEN NO_DATA_FOUND THEN
       MOSTRAR_MENSAJE ('El Concepto No Existe','E',TRUE);
     WHEN OTHERS THEN
       CGTE$OTHER_EXCEPTIONS;
   END; 
END;
```

**Código real — `PR_BUSCA_CONCEPTO_SNSTRO` (11987):**

```plsql
PROCEDURE PR_BUSCA_CONCEPTO_SNSTRO IS
   CURSOR C_VLRES_SNSTROS IS 
   SELECT SNA_NMRO_SNSTRO FROM AVSOS_SNSTROS 
    WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
      AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA
      AND SNA_ESTDO_SNSTRO NOT IN ('03','04','06');    
   x   VARCHAR2(4);        
   P_VLRES_SNSTROS C_VLRES_SNSTROS%ROWTYPE;   
BEGIN
  OPEN C_VLRES_SNSTROS;
  LOOP
    FETCH C_VLRES_SNSTROS INTO P_VLRES_SNSTROS;
    IF C_VLRES_SNSTROS%NOTFOUND THEN EXIT;
    ELSE
       BEGIN
         SELECT VSN_CNCPTO_VLOR INTO x FROM VLRES_SNSTROS 
          WHERE VSN_NMRO_SNSTRO = P_VLRES_SNSTROS.SNA_NMRO_SNSTRO
            AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR 
            AND VSN_CDGO_AMPRO  = :AMS_CDGO_AMPRO
            AND VSN_RAM_CDGO    = :VSN_RAM_CDGO;
         MOSTRAR_MENSAJE('El Concepto ya fue Registrado en otro Siniestro','E',TRUE);
       EXCEPTION
         WHEN NO_DATA_FOUND THEN null;  
       END;
    END IF;   
  END LOOP;
  CLOSE C_VLRES_SNSTROS;
END;
```

> Los significados de los estados `'03'`, `'04'`, `'06'` de `SNA_ESTDO_SNSTRO` provienen del dominio `ESTADO_SINIESTRO` de `CG_REF_CODES` y **no son visibles en el `.fmt`**; por uso, `'06'` se asigna al anular (F5).

**Código real — `PR_VALIDA_CONCEPTO` (10386): variables, cursores y sub-procedimientos**

```plsql
PROCEDURE PR_VALIDA_CONCEPTO IS
BEGIN
DECLARE
   CURSOR C_SRSGOS_VGNTES IS SELECT * FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
   CURSOR C_SRSGOS_RCBOS(FECHA_RECIBO DATE) IS SELECT * FROM RSGOS_RCBOS 
          WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD AND RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO;
   CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2,P_RVL_NMRO_PLZA NUMBER,P_RVL_NMRO_ITEM NUMBER,
          P_RVL_CLSE_PLZA VARCHAR2,P_RVL_CDGO_AMPRO VARCHAR2,P_RVL_CNCPTO_VLOR VARCHAR2 ) IS 
          SELECT * FROM RSGOS_VGNTES_AVLOR
           WHERE RVL_RAM_CDGO=P_RVL_RAM_CDGO AND RVL_NMRO_PLZA=P_RVL_NMRO_PLZA AND RVL_NMRO_ITEM=P_RVL_NMRO_ITEM
             AND RVL_CLSE_PLZA=P_RVL_CLSE_PLZA AND RVL_CDGO_AMPRO=P_RVL_CDGO_AMPRO AND RVL_CNCPTO_VLOR=P_RVL_CNCPTO_VLOR;
   CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO VARCHAR2,P_RAV_NMRO_ITEM NUMBER,P_RAV_NMRO_CRTFCDO NUMBER,
          P_RAV_NMRO_PLZA NUMBER,P_RAV_CLSE_PLZA VARCHAR2,P_RAV_RAM_CDGO VARCHAR2,P_RAV_CNCPTO_VLOR VARCHAR2 ) IS 
          SELECT * FROM RSGOS_RCBOS_AVLOR
           WHERE RAV_CDGO_AMPRO=P_RAV_CDGO_AMPRO AND RAV_NMRO_ITEM=P_RAV_NMRO_ITEM AND RAV_NMRO_CRTFCDO=P_RAV_NMRO_CRTFCDO
             AND RAV_NMRO_PLZA=P_RAV_NMRO_PLZA AND RAV_CLSE_PLZA=P_RAV_CLSE_PLZA AND RAV_RAM_CDGO=P_RAV_RAM_CDGO
             AND RAV_CNCPTO_VLOR=P_RAV_CNCPTO_VLOR;           
   -- variables: P_RSGOS_VGNTES_AVLOR, P_RSGOS_VGNTES, P_RSGOS_RCBOS, P_RSGOS_RCBOS_AVLOR (ROWTYPE de cada cursor),
   --            FCHA_SIGUIENTE DATE, DIAS NUMBER(4), NUM_PERIODOS NUMBER(4)

PROCEDURE CONCEPTO_PERIODO_ACTUAL(FCHA_DSDE DATE,PRDOS NUMBER) IS
BEGIN
  OPEN C_SRSGOS_VGNTES_AVlOR(:SNA_RAM_CDGO,:SNA_NMRO_PLZA,:DVA_NMRO_SLCTUD,:SNA_CLSE_PLZA,
                             :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR);
  FETCH C_SRSGOS_VGNTES_AVLOR INTO P_RSGOS_VGNTES_AVLOR; 
  IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
     :VSN_PRDOS            := PRDOS;
     :VSN.DRV_VLOR_CNSTTDO := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
     :VSN.DRV_ASGRDO       := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
     :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO*PRDOS;
     :AMS.SVE_VSN_VLOR_CNSTTDO := 0;
     :VSN.DRV_FCHA_DSDE1   := FCHA_DSDE;
     :VSN.DRV_FCHA_HSTA1   := ADD_MONTHS(FCHA_DSDE,PRDOS)-1;
     IF :AMS.TAP_TPO_TSA = 'M' THEN
        :VSN.DRV_DIAS1 := PRDOS *30;  :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO ; 
     ELSE
        :VSN.DRV_DIAS1 := 1;          :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO;  
     END IF; 
  END IF;
  CLOSE  C_SRSGOS_VGNTES_AVLOR;
END;

PROCEDURE CONCEPTO_PERIODO_ANTERIOR(FCHA_DSDE DATE,PRDOS NUMBER) IS
BEGIN
  OPEN C_SRSGOS_RCBOS_AVlOR(:AMS_CDGO_AMPRO, P_RSGOS_RCBOS.RIR_NMRO_ITEM, P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO,
                            P_RSGOS_RCBOS.RIR_NMRO_PLZA, P_RSGOS_RCBOS.RIR_CLSE_PLZA, P_RSGOS_RCBOS.RIR_RAM_CDGO, :VSN_CNCPTO_VLOR);
  FETCH C_SRSGOS_RCBOS_AVLOR INTO P_RSGOS_RCBOS_AVLOR; 
  IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
    :VSN.DRV_VLOR_CNSTTDO := (:VSN.DRV_VLOR_CNSTTDO *:VSN_PRDOS)+(P_RSGOS_RCBOS_AVLOR.RAV_VLOR*PRDOS); 
    :VSN_PRDOS            := :VSN_PRDOS + PRDOS;   
    :VSN.DRV_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO /:VSN_PRDOS;
    :VSN.VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR* PRDOS);
    :AMS.SVE_VSN_VLOR_CNSTTDO := 0;
    :VSN.DRV_FCHA_DSDE2   := FCHA_DSDE;
    :VSN.DRV_FCHA_HSTA2   := ADD_MONTHS(FCHA_DSDE,PRDOS)-1;  
    IF :AMS.TAP_TPO_TSA = 'M' THEN  
       :VSN.DRV_DIAS2 := PRDOS *30;  :VSN.DRV_VLOR2 := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;  
    ELSE
       :VSN.DRV_DIAS2 := 1;          :VSN.DRV_VLOR2 := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;   
    END IF;
  END IF;
  CLOSE  C_SRSGOS_RCBOS_AVLOR;
END;

/* PROCESO PRINCIPAL  */
BEGIN
  :AMS.SVE_VSN_VLOR_CNSTTDO := 0;
  OPEN C_SRSGOS_VGNTES; 
  FETCH C_SRSGOS_VGNTES INTO P_RSGOS_VGNTES;
  IF C_SRSGOS_VGNTES%FOUND THEN 
    IF :DVA.DVA_FCHA_MRA >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
      IF :AMS.TAP_TPO_TSA = 'M' THEN CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,:GLOBAL.PERIODOS); 
      ELSE CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1); END IF;
    ELSE
      IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN 
        FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
        DIAS := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
        FCHA_SIGUIENTE := FCHA_SIGUIENTE -DIAS +1;
        OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); 
        FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
        IF C_SRSGOS_RCBOS%FOUND THEN
          CLOSE  C_SRSGOS_RCBOS;
          IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
            IF :AMS.TAP_TPO_TSA = 'M' THEN
              NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
              CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS);     
              CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1);    
            ELSE
              CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1); 
            END IF; 
          ELSE
            IF :AMS.TAP_TPO_TSA = 'M' THEN CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:GLOBAL.PERIODOS);
            ELSE CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1); END IF;
          END IF;
        ELSE
          CLOSE  C_SRSGOS_RCBOS;
          IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
            IF :AMS.TAP_TPO_TSA = 'M' THEN
              NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
              CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS);
            ELSE
              CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1); 
            END IF;    
          ELSE
            OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); 
            FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
            IF C_SRSGOS_RCBOS%FOUND THEN
              IF :AMS.TAP_TPO_TSA = 'M' THEN
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                CONCEPTO_PERIODO_ANTERIOR(FCHA_SIGUIENTE,NUM_PERIODOS);
              END IF;
            ELSE 
              MOSTRAR_MENSAJE ('El seguro no esta Vigente en la Fecha de Mora','I',FALSE);
            END IF;  
            CLOSE  C_SRSGOS_RCBOS; 
          END IF;
        END IF; 
      ELSE
        MOSTRAR_MENSAJE ('La Fecha de Mora es Mayor que el Riesgo Vigente','I',FALSE); 
      END IF;
    END IF;
  ELSE
    /* Es Posible que este Retirado del Seguro. Se revisa si estaba en Riesgos Recibos en la Fecha de Mora */
    OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); 
    FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
    IF C_SRSGOS_RCBOS%FOUND THEN
      CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:VSN_PRDOS);    
    END IF;
  END IF;
END;
END;
```

**Diferencias frente a `PR_BUSCAR_RSGOS_VGNTES` (F10):**

| # | Aspecto | `PR_VALIDA_CONCEPTO` | `PR_BUSCAR_RSGOS_VGNTES` |
|---|---------|---------------------|--------------------------|
| 1 | Alcance | **Un solo concepto** (`:VSN_CNCPTO_VLOR`) | Todos los conceptos del amparo básico |
| 2 | Amparo | usa el amparo ya digitado (`:AMS.AMS_CDGO_AMPRO`) | selecciona amparo `APR_TPO_AMPRO = 'B'` |
| 3 | `AMS`/`SNA` | **no** actualiza totales de `AMS`/`SNA` | recalcula `SNA_VLOR_*` y `AMS_VLOR_*` |
| 4 | Períodos | `TAP_TPO_TSA = 'M'` → `GLOBAL.PERIODOS`; otro → 1 | siempre `GLOBAL.PERIODOS` (× 30 días) |
| 5 | Filtro de recibos | `RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO` (sin `MAX(RIR_FCHA_MDFCCION)`) | con subconsulta `MAX(RIR_FCHA_MDFCCION)` y `TRUNC` |
| 6 | Retirado | sólo `CONCEPTO_PERIODO_ANTERIOR(mora, VSN_PRDOS)`; **no** calcula retiro/recuperación | flujo completo de retiro (`TRAER_PERIODOS`, `_R`) |
| 7 | Cursores | `CLOSE` de `C_SRSGOS_VGNTES_AVLOR`/`C_SRSGOS_RCBOS_AVLOR` en cada sub-PU | no cierra |

**Gotcha:** en el `ELSE` más externo `OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA)` no se cierra y `C_SRSGOS_VGNTES` nunca se cierra. En el `ELSIF` de recibos con `TAP_TPO_TSA <> 'M'` y mes siguiente fuera del vigente **no se llama** a ningún sub-procedimiento (el concepto queda sin recalcular).


---

#### F10. `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA` (cambio de fecha de mora) y `TRAER_PERIODOS`

##### Descripción

`PR_BUSCAR_RSGOS_VGNTES_DIF_MRA` (línea 12026, ≈825 líneas) se invoca cuando el usuario **cambia la fecha de mora en modo actualización** (`DVA_FCHA_MRA` `KEY-NEXT-ITEM`, ver F4; se marca `GLOBAL.CAMBIO_FECHA := 'S'`). Rehace por completo la carga de períodos y valores, pero a diferencia de `PR_BUSCAR_RSGOS_VGNTES`:

- El **número de períodos no es el parámetro `GLOBAL.PERIODOS`** sino el calculado por `TRAER_PERIODOS(mora, mensaje, periodo)` (meses de 30 días transcurridos entre la mora y el último día del período contable de la póliza).
- Contempla el **desfase** (siniestros que superan el máximo de 2 meses indemnizables): reduce `VSN_PRDOS` a 2 (o 1 si `PERIODOS = 2` en fracciones) y calcula `DVA_VLOR_DSFSE` / `DVA_DIAS_DSFSE` (valor y días no indemnizados que luego se recuperan; ver F12).
- Reinicia explícitamente acumulados (`AMS_VLOR_*`, `SNA_VLOR_*`, `DRV_VLOR_*` en 0) y deja `GLOBAL.CAMBIO_FECHA := 'S'` al final.
- Cuando el siniestro es ingresado por un usuario con rol `'9'` (`GLOBAL.ROL = '9'`) y la solicitud está en el rango `1900000`–`1930000`, **omite** el recorte de períodos (excepción hardcodeada).

##### Diagrama de Flujo

```mermaid
flowchart TD
    A["DIF_MRA: cambio de fecha de mora"] --> B["retirada = N, limpia acumulados AMS SNA DRV"]
    B --> C{"GLOBAL.ADICIONALES = N?"}
    C -->|"Si"| D["PERIODOS = TRAER_PERIODOS de la mora"]
    D --> E{"Existe RSGOS_VGNTES?"}
    E -->|"Si, mora mayor o igual a vigencia"| F["RIESGO_PERIODO_ACTUAL PERIODOS"]
    F --> G{"ENCONTRO = NO?"}
    G -->|"Si"| H["Mes siguiente: TRAER_PERIODOS, ACTUAL n y ANTERIOR 1, DESFASE = N"]
    E -->|"Si, mora antes de vigencia"| I["FCHA_SIGUIENTE = RVI_FCHA_DSDE_ACTUAL, ACTUAL con TRAER_PERIODOS"]
    I --> J{"ENCONTRO = NO?"}
    J -->|"Si"| K["Fecha de aumento en RSGOS_VGNTES_AMPRO 01, recibo previo, ACTUAL n-1 + ANTERIOR 1, mora = inicio de vigencia"]
    E -->|"No existe"| L{"Recibo a la fecha de mora?"}
    L -->|"Si"| M["retirada = S, RIESGO_PERIODO_ANTERIOR PERIODOS"]
    L -->|"No"| N["BUSCA_ESTUDIO"]
    H --> O{"PERIODOS mayor o igual a 2 y dia de mora distinto de 1?"}
    K --> O
    M --> O
    O -->|"Si"| P["Siniestro fraccionado: recorta a 1 o 2 periodos, calcula desfase"]
    O -->|"No, PERIODOS mayor a 1"| Q["No fraccionado: PRDOS = 2, desfase = valor x PERIODOS-2"]
    P --> R["UP_VLDAR_RGSTRO_SNSTRO si V_RESUL"]
    Q --> R
    R --> S["GENERA = N, PRIMER = S, CAMBIO_FECHA = S, GO_ITEM VSN_CNCPTO_VLOR"]
```

##### Reglas de Negocio y Validaciones

| ID | Categoría | Descripción | Condición PL/SQL | Mensaje |
|----|-----------|-------------|------------------|---------|
| RN-127 | Cálculo condicional | Los períodos de un cambio de mora se calculan con `TRAER_PERIODOS` (mantis 67825) | `PERIODOS := TRAER_PERIODOS(:DVA_FCHA_MRA, MENSAJE, V_PRDO)` | — |
| RN-128 | Restricción de tipo | El máximo indemnizable es de 2 períodos: si `PERIODOS >= 2` y el día de la mora ≠ 1 (siniestro fraccionado) o `PERIODOS > 1` con día = 1, se recortan los períodos y se calcula desfase | `IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA,'DD')) != 1 ... ELSIF PERIODOS > 1` | — |
| RN-129 | Control de acceso | Excepción hardcodeada: solicitudes `1900000`–`1930000` con `GLOBAL.ROL = '9'` no se recortan | `(:dva_nmro_slctud >= 1900000 and :dva_nmro_slctud <= 1930000) and :GLOBAL.ROL = '9'` → `null` | — |
| RN-130 | Cálculo condicional | Desfase del concepto `'01'` si la mora es anterior al mismo día de hace dos meses: valor = `DRV_VLOR_AVSDO × (PERIODOS − VSN_PRDOS − 1)`, días = `((PERIODOS − VSN_PRDOS)×30) − 30`; en otro caso `0` | `:DVA_FCHA_MRA < TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY')` | — |
| RN-131 | Cálculo condicional | Cuando el siniestro es fraccionado y la mora es más antigua que hace dos meses, el período 1 se reubica a hace dos meses (mismo día) y el período 2 se desplaza un mes | `:VSN.DRV_FCHA_DSDE1 := TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY')` | — |
| RN-132 | Validación de estado | Si los períodos > 2 y el período contable ya cerró, se exige consultar al administrador | `IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM'))` → else | "Consulte al administrador del sistema # Periodos: "‖`periodos`‖" "‖`DRV_FCHA_DSDE1` (`E`, raise TRUE) |
| RN-133 | Cálculo condicional | Año bisiesto: si el fin del período 2 cae en febrero bisiesto, se suma un día (Mantis 42975 GGM 26/02/2016) | `IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S'` | — |
| RN-134 | Integridad | Si no se halla la fecha de aumento del riesgo (`RSGOS_VGNTES_AMPRO` amparo `'01'`) | `EXCEPTION WHEN OTHERS` | "Error buscando la fecha de aumento del riesgo" (`E`, raise TRUE) |

##### Operaciones de Base de Datos

Mismas tablas de lectura que `PR_BUSCAR_RSGOS_VGNTES` (`RSGOS_VGNTES`, `RSGOS_RCBOS`, `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_AVLOR`, `AMPROS_PRDCTO`, `SLCTDES_ESTDIOS`, `ARRNDTRIOS`) más lectura de `RSGOS_VGNTES_AMPRO.RVA_FCHA_DSDE_ACTUAL` (amparo `'01'`) para hallar la fecha de aumento del valor asegurado. No hay escrituras.

##### Código real — variables, cabecera y proceso principal (fragmentos representativos)

```plsql
PROCEDURE PR_BUSCAR_RSGOS_VGNTES_DIF_MRA IS
  V_TPO_IDNTFCCION VARCHAR2(50); V_NMRO_IDNTFCCION NUMBER; V_NMBRE VARCHAR2(250);
  V_RESUL BOOLEAN; V_NMRO_PLZA NUMBER; V_CLSE_PLZA VARCHAR2(20); V_RAM_CDGO VARCHAR2(20); V_POLIZA_SIMON NUMBER;
BEGIN
  IBUSCA_POLIZA(:DVA_NMRO_SLCTUD, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, V_NMBRE, V_RESUL,
                V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO, V_POLIZA_SIMON);
  DECLARE
    -- cursores C_SRSGOS_VGNTES / C_SRSGOS_RCBOS idénticos a PR_BUSCAR_RSGOS_VGNTES
    VALOR_DESFASE NUMBER(18,2); REG_AMPARO NUMBER(4); FCHA_SIGUIENTE DATE; DIAS NUMBER(4);
    NUM_PERIODOS NUMBER(4); PERIODOS NUMBER(4); MENSAJE VARCHAR2(100); ENCONTRO VARCHAR2(2) := 'SI';
    DESFASE VARCHAR2(1); ACTUAL DATE; MESES NUMBER(10); RETIRADA VARCHAR2(1); V_PRDO VARCHAR2(10);
    -- sub-PU: RIESGO_PERIODO_ANTERIOR (12090), BUSCA_ESTUDIO (12282), RIESGO_PERIODO_ACTUAL (12309)
  BEGIN
    retirada := 'N';
    :GLOBAL.GENERA := 'S';  :GLOBAL.YA_GENERO := 'S';
    :DVA.SUM_SNA_VLOR_AVSDO := 0;  :DVA.SUM_SNA_VLOR_CNSTTDO := 0;
    :AMS.AMS_VLOR_AVSDO := 0;      :AMS.AMS_VLOR_CNSTTDO := 0;
    :sna_vlor_avsdo := 0;          :sna_vlor_cnsttdo := 0;
    :drv_vlor_avsdo := 0;          :drv_vlor_cnsttdo := 0;
    IF :GLOBAL.ADICIONALES = 'N' THEN
      PERIODOS := TRAER_PERIODOS(:DVA_FCHA_MRA, MENSAJE,V_PRDO);--mantis 67825
      OPEN C_SRSGOS_VGNTES;
      FETCH C_SRSGOS_VGNTES INTO P_RSGOS_VGNTES;
      IF C_SRSGOS_VGNTES%FOUND THEN
        IF :DVA.DVA_FCHA_MRA >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
          RIESGO_PERIODO_ACTUAL(PERIODOS, :DVA_FCHA_MRA, ENCONTRO);
          IF ENCONTRO = 'NO' THEN
            FCHA_SIGUIENTE := ADD_MONTHS(:DVA.DVA_FCHA_MRA, 1);
            DIAS           := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE, 'dd'));
            IF DIAS = 1 THEN FCHA_SIGUIENTE := FCHA_SIGUIENTE - DIAS + 1; END IF;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA);
            FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE C_SRSGOS_RCBOS;
              NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
              ENCONTRO     := 'SI';
              IF NUM_PERIODOS = 2 THEN
                FCHA_SIGUIENTE := ADD_MONTHS(FCHA_SIGUIENTE, 1);
                RIESGO_PERIODO_ACTUAL(1, FCHA_SIGUIENTE, ENCONTRO);
              ELSE
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO);
              END IF;
              GO_BLOCK('AMS'); FIRST_RECORD;
              RIESGO_PERIODO_ANTERIOR(1, :DVA_FCHA_MRA);
              DESFASE := 'N';
            END IF;
          END IF;
        ELSE
          IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
            FCHA_SIGUIENTE := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL;
            NUM_PERIODOS   := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
            RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO);
            IF ENCONTRO = 'NO' THEN
              /* Trae los valores desde cuando se aumento el valor asegurado del riesgo*/
              BEGIN
                SELECT RVA_FCHA_DSDE_ACTUAL INTO FCHA_SIGUIENTE
                  FROM RSGOS_VGNTES_AMPRO
                 WHERE RVA_NMRO_PLZA = P_RSGOS_VGNTES.RVI_NMRO_PLZA AND RVA_CLSE_PLZA = P_RSGOS_VGNTES.RVI_CLSE_PLZA
                   AND RVA_RAM_CDGO = P_RSGOS_VGNTES.RVI_RAM_CDGO AND RVA_NMRO_ITEM = P_RSGOS_VGNTES.RVI_NMRO_ITEM
                   AND RVA_CDGO_AMPRO = '01';
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error buscando la fecha de aumento del riesgo','E',TRUE);
              END;
              OPEN C_SRSGOS_RCBOS(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL);
              FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
              IF C_SRSGOS_RCBOS%FOUND THEN
                CLOSE C_SRSGOS_RCBOS;
                NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;     -- sobrescribe el valor anterior
                ENCONTRO     := 'SI';
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO);
                GO_BLOCK('AMS'); FIRST_RECORD;
                RIESGO_PERIODO_ANTERIOR(1, P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL);
                DESFASE        := 'N';
                :DVA_FCHA_MRA  := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL;
              END IF;
            END IF;
          END IF;
        END IF;
      ELSE
        OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA);
        FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
        IF C_SRSGOS_RCBOS%FOUND THEN
          retirada := 'S';
          RIESGO_PERIODO_ANTERIOR(PERIODOS, :DVA_FCHA_MRA);
        ELSE
          BUSCA_ESTUDIO;
        END IF;
      END IF;
      -- VERIFICAR SI SOBREPASA LOS DOS MESES ESTIPULADOS COMO MAXIMO PARA INDEMNIZAR
      IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA, 'DD')) != 1 THEN
        if (:dva_nmro_slctud >= 1900000 and :dva_nmro_slctud <= 1930000) and :GLOBAL.ROL = '9' then
          null;
        else
          -- CASO PARA CUANDO SUPERA LOS DOS MESES LA FECHA DE MORA Y ES UN SINIESTRO FRACCIONADO
          if periodos >= 2 then
            if add_months(:dva_fcha_mra,2) >= to_date('15'||to_char(last_day(sysdate)+1,'mmyyyy'),'ddmmyyyy') then
              go_block('vsn');
              LOOP
                IF PERIODOS = 2 THEN
                  :VSN_PRDOS := 1;
                  :VSN.DRV_DIAS1 := 30;
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;
                  :VSN.DRV_DIAS2 := 0; :VSN.DRV_VLOR2 := 0; :VSN.DRV_FCHA_DSDE2 := null; :VSN.DRV_FCHA_HSTA2 := null;
                ELSE
                  -- MANTIS 67825 GGM 11/09/2018 CUANDO EL SNSTROS ES FRACCIONADO, LOS PERIODOS SON MAYORES A 2
                  --                              Y LAS FECHAS DEL MES ESTAN CERRADAS
                  IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM')) THEN
                    :VSN_PRDOS := 2; :VSN.DRV_DIAS1 := 60;
                    :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;
                    :VSN.DRV_DIAS2 := 0; :VSN.DRV_VLOR2 := 0; :VSN.DRV_FCHA_DSDE2 := null; :VSN.DRV_FCHA_HSTA2 := null; 
                  ELSE
                    MOSTRAR_MENSAJE('Consulte al administrador del sistema # Periodos: '||periodos||' '||:VSN.DRV_FCHA_DSDE1,'E',TRUE);                         
                  END IF;                         
                END IF;
                -- (ajuste de valores constituidos/avisados, desfase RN-130, reubicación de fechas RN-131 y NEXT_RECORD)
                IF :SYSTEM.LAST_RECORD = 'TRUE' THEN EXIT; ELSE NEXT_RECORD; END IF;
              END LOOP;
            else
              go_block('vsn');
              LOOP
                :VSN_PRDOS := 2;
                IF :SNA_DSCRPCION_ESTDO IS NULL OR :SNA_DSCRPCION_ESTDO != 'A' THEN
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;                	
                  :VSN.DRV_DIAS1 := 60;  :VSN.DRV_DIAS2 := 0;  :VSN.DRV_VLOR2 := 0;
                  :VSN.DRV_FCHA_DSDE2 := NULL;  :VSN.DRV_FCHA_HSTA2 := NULL;  		                 
                ELSE
                  :VSN.DRV_FCHA_DSDE1 := :DVA_FCHA_MRA;
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;                	
                  :VSN.DRV_DIAS1 := 30;  :VSN.DRV_DIAS2 := 30;                                 	
                END IF;
                -- (mismo ajuste de valores/desfase/fechas; bisiesto Mantis 42975 con F_ESBISIESTO)
                IF :SYSTEM.LAST_RECORD = 'TRUE' THEN EXIT; ELSE NEXT_RECORD; END IF;
              END LOOP;
            end if;
          end if; -- PERIODOS > 2 
        end if;
      ELSIF PERIODOS > 1 THEN
        -- CASO CUANDO SUPERA LOS DOS MESES LA FECHA DE MORA Y ES UN SINIESTRO NO FRACCIONADO
        if (:dva_nmro_slctud >= 1900000 and :dva_nmro_slctud <= 1930000) and :GLOBAL.ROL = '9' then
          null;
        else
          IF PERIODOS > 2 THEN
            go_block('vsn');
            LOOP
              :VSN_PRDOS := 2;
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :AMS_VLOR_CNSTTDO := 0; :SNA_VLOR_CNSTTDO := 0; :SUM_SNA_VLOR_CNSTTDO := 0;
              END IF;
              -- Se vuelve a dejar la asignacion del valor contituido porque no estaba tomado bien los valores
              -- en el registro de amntos_snstros, según pruebas pagos anticipados GGM. 04/02/2013
              IF :SNA_DSCRPCION_ESTDO IS NULL THEN
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO + (:DRV_ASGRDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO + (:DRV_ASGRDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO + (:DRV_ASGRDO * :VSN_PRDOS);
              ELSE
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO + (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO + (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO + (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
              END IF;
              VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS);
              IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_AVSDO := 0; ELSE VALOR_DESFASE := 0; END IF;
              :AMS_VLOR_AVSDO := :AMS_VLOR_CNSTTDO;  :SNA_VLOR_AVSDO := :SNA_VLOR_CNSTTDO;  :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_CNSTTDO;
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := VALOR_DESFASE;
                :DVA_DIAS_DSFSE := (PERIODOS - :VSN_PRDOS) * 30;
              END IF;
              :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE;
              IF :VSN.DRV_DIAS2 != 0 THEN :VSN.DRV_DIAS2 := :VSN.DRV_DIAS2 - 30; END IF;
              :VSN.DRV_FCHA_DSDE1 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA1, -2);
              :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE1 + 1;
              IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA2, -1); END IF;
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN EXIT; ELSE NEXT_RECORD; END IF;
            END LOOP;
          END IF;
        end if;
      END IF;
    END IF;
    IF V_RESUL THEN UP_VLDAR_RGSTRO_SNSTRO; END IF;
  END;
  :GLOBAL.GENERA := 'N';
  :GLOBAL.PRIMER := 'S';
  GO_ITEM('VSN_CNCPTO_VLOR');
  --  GO_ITEM('DVA_FCHA_MRA');
  :GLOBAL.CAMBIO_FECHA := 'S';
END;
```

> Los comentarios `-- (...)` dentro del código anterior resumen tramos del fuente que son repeticiones literales del mismo bloque (acumulados `AMS_/SNA_/SUM_SNA_VLOR_*`, desfase y reubicación de fechas) para no duplicar ≈120 líneas idénticas; el fuente completo está dentro del rango 12026–12850. Además, como `P_PERIODO` nunca se asigna en `TRAER_PERIODOS`, `V_PRDO` llega nulo a la comparación `TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > ...` (resultado nulo → se cae siempre en la rama `ELSE` de "Consulte al administrador del sistema").

##### Diferencias frente a `PR_BUSCAR_RSGOS_VGNTES`

| # | Sub-procedimiento | Diferencia en `DIF_MRA` |
|---|-------------------|-------------------------|
| 1 | `RIESGO_PERIODO_ANTERIOR` (12090) | Usa la variable local `RETIRADA`: con `'N'` suma al acumulado sólo si `:AMS_CDGO_AMPRO` ya es el mismo amparo; con `'S'` (retiro) asigna el valor mensual sin multiplicar por períodos (`VSN_PRDOS := 1`, `PERIODOS := 1`). Ordena `RSGOS_RCBOS_AVLOR` por `RAV_CNCPTO_VLOR` (**Mantis 75579, 20/08/2019 GGM**: evita duplicar conceptos). **No** tiene la variante `_R` |
| 2 | `RIESGO_PERIODO_ACTUAL` (12309) | `ENCONTRO` es `OUT` (no `IN OUT`), `TRUNC(RVA_FCHA_DSDE_ACTUAL) <= FCHA_DSDE` (sin `TRUNC` del parámetro), `NEXT_RECORD` del bucle de amparos comentado; mismo `ORDER BY RVL_CNCPTO_VLOR` (Mantis 75579) |
| 3 | `BUSCA_ESTUDIO` (12282) | No abre `PAGE_2` ni captura dirección (`DRC`) ni asigna `GLOBAL.DIRECCION`; sólo informa y asigna póliza |
| 4 | Principal | Usa `TRAER_PERIODOS`, no `GLOBAL.PERIODOS`; no maneja "retirada con recuperación" (`INSERTAR_RECUPERACION`) |

##### `TRAER_PERIODOS` (12851) — código real

```plsql
-- MANTIS 67825 SE ADICIONA EL PARAMETRO DE PERIODO
FUNCTION TRAER_PERIODOS(MORA DATE,MENSAJE OUT VARCHAR2,P_PERIODO  OUT VARCHAR2) RETURN NUMBER IS
 PERIODO_ACTUAL VARCHAR2(6);
 PERIODOS       NUMBER(4):=0;
 DIAS           NUMBER(4);
 FECHA_FINAL    DATE;
BEGIN
  -- GGM. 13/03/2011 PAGOS ANTICIPADOS
  --PERIODO_ACTUAL := BUSCAR_PERIODO(MENSAJE);
  BEGIN
    PERIODO_ACTUAL := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO);  
  EXCEPTION
    WHEN OTHERS THEN
      PERIODO_ACTUAL := NULL;
      MOSTRAR_MENSAJE('Error en la consulta del periodo..'||sqlerrm,'E',TRUE);
  END;
  IF PERIODO_ACTUAL IS NULL THEN
    RETURN(PERIODOS);
  ELSE
    FECHA_FINAL :=LAST_DAY(TO_DATE('01'||PERIODO_ACTUAL,'DDMMYYYY'));
    DIAS := FU_RESTA_MES30(FECHA_FINAL,MORA,MENSAJE);
    IF MENSAJE IS NOT NULL THEN
       RETURN(PERIODOS);
    ELSE
      PERIODOS := DIAS/30;
      IF PERIODOS = 0 AND MORA < :SNA_FCHA_AVSO AND (MORA - :SNA_FCHA_AVSO) >= 5 THEN
        PERIODOS := 1;
      END IF;
      RETURN(PERIODOS);
    END IF;
  END IF;
RETURN NULL; 
END;
```

| # | Aspecto | Detalle |
|---|---------|---------|
| 1 | Parámetros | `MORA DATE` (IN); `MENSAJE OUT VARCHAR2` (error de `FU_RESTA_MES30`); `P_PERIODO OUT VARCHAR2` (Mantis 67825: se declara, **pero la función nunca la asigna**; los llamadores `V_PRDO` quedan nulos) |
| 2 | Retorno | `NUMBER`: número de meses (de 30 días) entre la mora y el último día del período contable actual (`PKG_SINIESTROS.FUN_CONSULTA_PERIODO`, formato `MMYYYY`); 0 si no hay período o hay error |
| 3 | Gotcha | `PERIODOS := DIAS/30` asigna a `NUMBER(4)` (sin `TRUNC`/`ROUND`) → conserva decimales aunque el tipo declarado sea `NUMBER(4)` sin escala (Oracle redondea al entero más cercano al asignar a una variable PL/SQL `NUMBER(4)`) |
| 4 | Gotcha | `(MORA - :SNA_FCHA_AVSO) >= 5` junto con `MORA < :SNA_FCHA_AVSO` es siempre falso (si `MORA < AVSO` la resta es negativa) → la rama `PERIODOS := 1` es inalcanzable |
| 5 | Dependencia | `FU_RESTA_MES30(fecha_fin, fecha_inicio, OUT mensaje) RETURN NUMBER` — **código fuente no visible** (no hay definición en el `.fmt`; probable función de BD o librería adjunta). Contrato deducido por uso: devuelve días entre dos fechas con base de mes de 30 días y un mensaje de error en el 3.er parámetro |

**Gotchas generales de F10:**

1. El código del bloque fraccionado (`RN-128`) está duplicado casi literalmente (dos `LOOP` sobre `VSN` con las mismas líneas de valores) y los `IF` anidados `if periodos >= 2 then` repiten la condición ya evaluada.
2. `NUM_PERIODOS := TRAER_PERIODOS(...)` es inmediatamente sobreescrito por `NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1` (llamada inútil).
3. Comentarios `/* IF :DVA_FCHA_MRA BETWEEN ... */` dejan lógica comentada sobre el rango "hace dos meses" (no activa).
4. `GO_ITEM('VSN_CNCPTO_VLOR')` en lugar de `GO_ITEM('DVA_FCHA_MRA')` (comentado): tras un cambio de fecha el cursor salta al primer concepto, no a la fecha.

#### `UP_VLDAR_RGSTRO_SNSTRO` (15301) — código real


Se invoca desde `PR_BUSCAR_RSGOS_VGNTES` (y `_DIF_MRA`) cuando `IBUSCA_POLIZA` devolvió resultado (`V_RESUL`) y desde `VSN_PRDOS` `WHEN-NEW-RECORD-INSTANCE` si `GLOBAL.VLDO = 'S'` (F11). Para pólizas **individuales** (`TIPO_POLIZA = 'I'`) consulta la póliza vigente en SIMON a la fecha de mora y, si la mora cae después del inicio de vigencia y la fecha hasta del período 1 supera el fin de vigencia, **recorta el siniestro a un solo período** (mes de la mora) y activa `GLOBAL.VLDO := 'S'`.

```plsql
PROCEDURE UP_VLDAR_RGSTRO_SNSTRO IS
  V_POL_NMRO_PLZA PLZAS.POL_NMRO_PLZA%TYPE;
  V_ESTDO         PLZAS.POL_ESTADO_PLZA%TYPE;
  V_PLZA_SMON     PLZAS.POL_POLIZA_SIMON%TYPE;
  V_VLDO          VARCHAR2(1);
BEGIN
  :GLOBAL.VLDO := 'N'; 
  IF :TIPO_POLIZA = 'I' THEN
    V_PLZA_SMON := SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(IP_NUM_POL1 => :SNA.SNA_POLIZA_SIMON,
                                                                        IP_FECSINI  => :DVA.DVA_FCHA_MRA);
    BEGIN
      SELECT FECHA_INICIO_VIGENCIA, FECHA_FINAL_VIGENCIA 
        INTO :DVA.VIGENCIA_INICIAL, :DVA.FCHA_HSTA_ACTUAL
        FROM POLIZAS_SIMON A
       WHERE A.POLIZA_SIMON = V_PLZA_SMON
         AND A.SECUENCIA = (SELECT MAX(B.SECUENCIA) FROM POLIZAS_SIMON B WHERE B.POLIZA_SIMON = A.POLIZA_SIMON);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MOSTRAR_MENSAJE('No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal','E',TRUE);     
    END; 
    IF V_PLZA_SMON IS NOT NULL THEN
      :SNA.SNA_POLIZA_SIMON := V_PLZA_SMON;	
      --Para pagar el primer mes
      IF :DVA_FCHA_MRA > :DVA.VIGENCIA_INICIAL AND :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN	 
        :GLOBAL.VLDO := 'S';
        GO_BLOCK('VSN');
        FIRST_RECORD;
        LOOP
          :VSN.VSN_PRDOS := 1;
          :SNA.SNA_POLIZA_SIMON := V_PLZA_SMON;																				
          :DRV_FCHA_DSDE1       := :DVA_FCHA_MRA;
          :DRV_FCHA_HSTA1       := ADD_MONTHS(:DVA_FCHA_MRA,1) - 1;
          :VSN.DRV_DIAS1        := (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1;
          :VSN.DRV_FCHA_DSDE2   := NULL;
          :VSN.DRV_FCHA_HSTA2   := NULL;
          :VSN.DRV_DIAS2        := 0; 
          EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
          NEXT_RECORD;
        END LOOP;	
        GO_BLOCK('VSN');
        FIRST_RECORD;
      END IF;	
      -- (bloque comentado: variante anterior con TRUNC(:DVA_FCHA_MRA,'MM') y LAST_DAY)
    END IF;		
  END IF;
END;
```

| # | Aspecto | Detalle |
|---|---------|---------|
| 1 | Integración | `SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(IP_NUM_POL1, IP_FECSINI)` (paquete SIMON, *código fuente no visible*) y la tabla `POLIZAS_SIMON` |
| 2 | Variables | `V_POL_NMRO_PLZA`, `V_ESTDO`, `V_VLDO` (declaradas, **sin uso**), `V_PLZA_SMON` |
| 3 | Efecto | `GLOBAL.VLDO = 'S'` → `PR_ENVIA_LIQUIDACION` conserva fechas (`IF :GLOBAL.VLDO = 'N'`) y `KEY-COMMIT` omite la validación de Mantis 68851 |
| 4 | Gotcha | Usa `:DVA.VIGENCIA_FINAL` pero asigna `:DVA.FCHA_HSTA_ACTUAL`: el ítem de fin de vigencia leído y el escrito son distintos (`VIGENCIA_FINAL` lo carga `FU_VALIDA_SOLICITUD`) |
| 5 | Gotcha | `NO_DATA_FOUND` en `POLIZAS_SIMON` se informa como "pertenece a otra sucursal" aunque la causa real sea que SIMON no tiene la póliza |

---

