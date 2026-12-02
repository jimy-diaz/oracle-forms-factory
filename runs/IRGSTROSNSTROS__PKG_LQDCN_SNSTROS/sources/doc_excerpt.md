<!-- doc L22-L100 -->
### 1.1 Información General

| Campo | Valor |
|-------|-------|
| **Nombre del Módulo (Form Name)** | IRGSTROSNSTROS |
| **FORMS MODULE NAME (Comments)** | IND_RGSTRO_SNSTRO |
| **Título de ventana principal (`Title`)** | IND_RGSTRO_SNSTRO |
| **Fecha de creación** | 07/09/98 19:39 (generado por Oracle Forms Generator 4.5.9.0.0) |
| **Aplicación / Repositorio** | SISA Version 1 |
| **Propósito (`PURPOSE`)** | `.` — campo vacío en el encabezado del `.fmt`; no se declaró un propósito textual explícito. El propósito real se infiere del nombre de la forma, del título de la ventana `ROOT_WINDOW` ("REGISTRO DE SINIESTROS") y de las tablas base: registrar avisos de siniestro (`AVSOS_SNSTROS`) sobre una deuda vigente de arrendamiento (`DDAS_VGNTES_ARRNDMNTOS`), junto con los amparos afectados (`AMPROS_SNSTROS`) y los valores asociados a cada amparo (`VLRES_SNSTROS`) |
| **Menú Asociado (`Menu Module`)** | menudef |
| **Initial Menu / Menu Role** | (vacíos) |
| **Ventana principal (`Console Window`)** | ROOT_WINDOW |
| **Mouse Navigation Limit** | Form |
| **First Navigation Data Block** | DVA |
| **Validation Unit** | Item |
| **Sistema de Coordenadas** | Real, Real Unit = Inch, Default Font Scaling = No, Character Cell Height = 225, Character Cell Width = 100 |
| **Form Horizontal Toolbar Canvas** | C_ENCABEZADO_NEGOCIO |

**Bibliotecas PL/SQL Adjuntas (`Attached PL/SQL Libraries`):**

| Biblioteca | Ubicación |
|-----------|-----------|
| OFG4BSL | OFG4BSL |
| SEGURO | SEGURO |
| OFG4TEL | OFG4TEL |
| OFG4MES | Ofg4mes |

**`TABLE USAGES` declaradas en el encabezado del `.fmt`:**

| Tipo | Tabla | Permisos declarados |
|------|-------|----------------------|
| BASE | DDAS_VGNTES_ARRNDMNTOS | SEL INS UPD DEL |
| BASE | AVSOS_SNSTROS | SEL INS UPD DEL |
| LOOKUP | CAUSAS_SNSTRO | (sin permisos, solo lectura) |
| BASE | AMPROS_SNSTROS | SEL INS UPD DEL |
| LOOKUP | AMPROS_PRDCTO | (sin permisos, solo lectura) |
| BASE | VLRES_SNSTROS | SEL INS UPD DEL |

**`REFERENTIAL INTEGRITY RULES` declaradas en el encabezado (impiden borrado del maestro si existen hijos):**

| Bloque maestro | Tabla hija que bloquea el borrado | Foreign key |
|---|---|---|
| DVA (`DDAS_VGNTES_ARRNDMNTOS`) | CASOS_CBRNZA | CSC_DVA_FK |
| DVA | DCMNTOS_ANXOS_CBRO | DAX_DVA_FK |
| DVA | PRCSOS_JDCLES | PRJ_DVA_FK |
| DVA | AVSOS_SNSTROS | SNA_DVA_FK |
| DVA | TLGRMAS_ENVDOS | TLE_DVA_FK |
| DVA | VLRES_DDAS | VLD_DVA_FK |
| SNA (`AVSOS_SNSTROS`) | AJSTES_SNSTROS | AJS_SNA_FK |
| SNA | AMPROS_SNSTROS | AMS_SNA_FK |
| SNA | CNTRTOS_DVLVER | CND_SNA_FK |
| SNA | LQDCNES_SNSTROS | LQS_SNA_FK |
| SNA | OBJCNES_SNSTROS | OBS_SNA_FK |
| SNA | PGOS_EFCTDOS_SNSTROS | PES_SNA_FK |
| SNA | SNSTROS_ALTRA | SAL_SNA_FK |
| AMS (`AMPROS_SNSTROS`) | VLRES_AJSTDOS | VAJ_AMS_FK |
| AMS | VLRES_DDAS | VLD_AMS_FK |
| AMS | VLRES_PGO_EFCTDOS | VPE_AMS_FK |
| AMS | VLRES_SNSTROS | VSN_AMS_FK |

> **Nota de diseño:** estas reglas de integridad referencial son generadas automáticamente por el Oracle Forms Generator a partir de las foreign keys definidas en la base de datos; no son lógica de negocio escrita a mano, sino restricciones declarativas que Forms reproduce para impedir el borrado en cascada no deseado.

**`WARNINGS` del generador (07/09/98 19:39) — relevantes para el analista de migración:**

| Código | Advertencia | Implicación |
|---|---|---|
| 01196 | `DVA_FCHA_MRA`, `DVA_FCHA_DSCPCION`, `DVA_FCHA_MDFCCION`, `SNA_FCHA_AVSO`, `SNA_FCHA_SNSTRO`, `SNA_FCHA_MDFCCION`, `AMS_FCHA_MDFCCION` tienen longitud de despliegue 11 pero formato de longitud 10 | Desajuste cosmético entre máscara de fecha y ancho de columna; no afecta la lógica |
| 01318 | Formato `999,999,999,999,999.99` para `DVA_VLOR_DSFSE`, `SNA_VLOR_AVSDO`, `SNA_VLOR_CNSTTDO`, `SNA_VLOR_SLVMNTO_RCBRO`, `AMS_VLOR_AVSDO`, `AMS_VLOR_CNSTTDO`, `VSN_VLOR` es más largo que la longitud de despliegue; **no se aplicó** | Los valores numéricos grandes pueden mostrarse sin separador de miles en el `.fmb` compilado |
| 01243 | `DVA.DVA_USRIO` — el tipo del ítem no coincide con el tipo de la expresión (6 repeticiones) | El generador detectó incompatibilidad de tipo entre el ítem `DVA_USRIO` (Char 30) y la expresión asignada; no se especifica cuál en el `.fmt` |
| 01014 | `'Validate in LOV'` no disponible para `SNA.SNA_RAM_CDGO` — Forms generó el trigger en código en vez de usar validación nativa de LOV | Explica por qué la validación del amparo/ramo se hace vía triggers manuales (`WHEN-VALIDATE-ITEM`) en lugar de lista de valores nativa |
| 01198 | Ítem auto-generado `SNA.SNA_NMRO_SNSTRO` no debería ser "enterable" | Es un número de secuencia generado por base de datos; el .fmt permite su ingreso por diseño heredado, pero conceptualmente es de solo lectura |
| 01179 | Columna `AVSOS_SNSTROS.SNA_NMRO_ITEM`, definida como "seq within parent", no está en una clave única/primaria | Puede generar duplicados lógicos si no se valida externamente |
| 01318 (repetido) | Igual que arriba para `AMS_VLOR_AVSDO`, `AMS_VLOR_CNSTTDO` | — |
| 01157 | Ítems de clave foránea en `AMPROS_SNSTROS` no son "enterable"; los de la tabla de lookup no son clave única (`APR_DSCRPCION - Descripcion`) | El campo `DSP_APR_DSCRPCION` de AMS es de solo visualización, alimentado por LOV/record group, no editable directamente |
| 01014 | `'Validate in LOV'` no disponible para `AMS.DSP_APR_DSCRPCION` | Mismo patrón: validación por trigger, no por LOV nativo |
| 01280 | `VLRES_SNSTROS.VSN_CNCPTO_VLOR` (alias DTU VSN / DCU Seq:2): longitud de despliegue = 70, longitud de ítem = 4 | Desajuste entre el ítem base (4 caracteres) y el LOV que lo alimenta (hasta 70 caracteres de descripción combinada) |
| 01318 (repetido) | Igual que arriba para `VLRES_SNSTROS.VSN_VLOR` | — |


<!-- doc L324-L603 -->
### 1.3 Parámetros de Entrada y Globals

**Parámetros de la forma (`* Form Parameters`):**

| Parámetro | Tipo | Valor Inicial | Propósito inferido del código |
|-----------|------|---------------|-----------|
| `P_CODIGO_CLASE` | Char (por defecto) | *(sin valor)* | Clase de póliza; declarado en el `.fmt` (línea 8566) sin valor inicial. No se referencia en ningún trigger ni unidad de programa (verificado por búsqueda en todo el fuente) y tampoco se envía a ningún `CALL_FORM` |
| `P_CODIGO_RAMO` | Char (por defecto) | `12` | Ramo de seguro (12 = Arrendamiento); usado implícitamente como contexto de todo el ramo de la forma |
| `P_CODIGO_COMPAÑIA` | Char (por defecto) | `40` | Código de compañía (Aseguradora El Libertador); se reenvía como parámetro `p_codigo_compañia` a los `CALL_FORM` de navegación (botones del TOOLBAR) |
| `P_NOMBRE_COMPANIA` | Char (por defecto) | `Aseguradora El Libertador S.A.` | Texto para encabezado (`PRESENTACION`: `:b_presentacion.presentacion_compania := :parameter.p_nombre_compania`) |
| `P_CODIGO_SUCURSAL` | Char (por defecto) | `2501` | Código de sucursal (Bogotá); reenviado a formas hijas vía `CALL_FORM` |
| `P_NOMBRE_SUCURSAL` | Char (por defecto) | `Bogotá` | Texto para encabezado (`:b_presentacion.presentacion_sucursal`) |
| `P_CODIGO_MODULO` | Char | `3` | Código de módulo; reenviado como `p_codigo_modulo` en todos los `CALL_FORM`. El valor por defecto de diseño es `3`; el significado funcional del módulo no se confirma en el código leído (no hay lógica condicionada a este parámetro en ningún trigger de la forma; su único uso es reenviarlo en los `CALL_FORM`) |
| `P_NOMBRE_MODULO` | Char (por defecto) | *(sin valor)* | Nombre del módulo para presentación (`:b_presentacion.presentacion_forma := :parameter.p_nombre_modulo`) |
| `P_CODIGO_USUARIO` | Char (por defecto) | `5241****` (enmascarado) | Código del usuario logueado; usado extensivamente: `FUN_PERMISO_USUARIO(:PARAMETER.P_CODIGO_USUARIO, '<forma>')`, `BUSCAR_ROL` (`LOWER(:parameter.p_codigo_usuario)`), auditoría (`DVA_USRIO`, `SNA_USRIO`, `AMS_USRIO`, `VSN_USRIO`, `USUARIO_MODIFICACION`). **Nota de seguridad (Habeas Data / PII):** el valor inicial es un valor por defecto quemado en el diseño de la forma que parece un identificador personal (el `.fmt` no indica qué es; confirmar con el equipo); se espera que el llamador lo sobrescriba al abrir la forma (no verificable desde este `.fmt`); debe tratarse como dato sensible y no replicarse |
| `P_CODIGO_TRANSACCION` | Number | *(sin valor)* | Código de la transacción de menú que originó la apertura de la forma |
| `P_NOMBRE_TRANSACCION` | Char (por defecto) | *(sin valor)* | Nombre de la transacción, usado para titular la ventana: `SET_WINDOW_PROPERTY('ROOT_WINDOW', TITLE, :parameter.p_nombre_transaccion)` en `PRESENTACION` |
| `P_PERMISOS` | Char (por defecto) | `1` | Permiso del usuario sobre la forma; se pasa directamente a `PERMISOS(:PARAMETER.P_PERMISOS)` en `WHEN-NEW-FORM-INSTANCE`. `'1'` habilita INSERT/UPDATE/QUERY/DELETE bloque por bloque; `'2'` fuerza solo consulta (ver Parte 3, control de acceso) |

**Variables globales (`:GLOBAL.*`) relevantes identificadas por uso en el código de la forma:**

| Global | Dónde se inicializa | Propósito inferido |
|---|---|---|
| `GLOBAL.CAMBIO_FECHA` | `PRE-FORM` (`'N'`), `DVA.WHEN-CREATE-RECORD` (`'N'`) | Bandera que indica si el usuario cambió la fecha de mora (`DVA_FCHA_MRA`) en el registro actual; controla si se recalculan riesgos vigentes "a la fecha" vs. "en la fecha de mora anterior" |
| `GLOBAL.SOLICITUD` | `PRE-FORM` (`DEFAULT_VALUE(null, …)`), asignado por botones del TOOLBAR antes de `CALL_FORM` | Transporta el número de solicitud (`:DVA_NMRO_SLCTUD`) hacia otra forma invocada, y es leído de vuelta en `DVA.PRE-QUERY` para refrescar la consulta al regresar |
| `GLOBAL.FCHA_DSCPCION` | `PRE-FORM` (`DEFAULT_VALUE(null, …)`) | Recibe la fecha de desocupación devuelta por la forma `IDSCPCION` tras el botón `DESOCUPA`; se convierte con `TO_DATE(…, 'DD/MM/YYYY')` y se asigna a `:DVA_FCHA_DSCPCION` |
| `GLOBAL.ROL` | `BUSCAR_ROL` (llamado desde `PRE-FORM`) | Código de rol del usuario (`RUS_CDGO_ROL`), prioriza el rol `'9'` sobre cualquier otro rol asignado |
| `GLOBAL.YA_GENERO` | `WHEN-NEW-FORM-INSTANCE` (`'N'`), `DVA.WHEN-CREATE-RECORD` (`'N'`) | Bandera de control para evitar regenerar/recalcular riesgos vigentes más de una vez por registro |
| `GLOBAL.GENERA` | `WHEN-NEW-FORM-INSTANCE` (`'N'`) | Bandera que habilita (`'S'`) la generación automática de valores en los triggers de VSN (`PRE-INSERT`, `PRE-UPDATE`) |
| `GLOBAL.ADICIONALES` | `WHEN-NEW-FORM-INSTANCE` (`'N'`); se pone en `'S'` en `AMS_CDGO_AMPRO.WHEN-VALIDATE-ITEM` cuando el amparo es `'02'`–`'05'` | Indica si el amparo en curso es un amparo adicional (código `'02'..'05'`), lo que exige que el inmueble esté desocupado (`DVA_FCHA_DSCPCION` no nulo) |
| `GLOBAL.SUMAR` | `WHEN-NEW-FORM-INSTANCE` (`'S'`) | Controla si `PR_BUSCAR_RSGOS_VGNTES` suma o no valores al acumulado de la solicitud |
| `GLOBAL.PRIMER` | `WHEN-NEW-FORM-INSTANCE` (`'N'`) | Bandera de "primera vez" usada en el recálculo de valores avisados del amparo (bloque VSN) |
| `GLOBAL.INSERTAR_RECUPERACION` | `WHEN-NEW-FORM-INSTANCE` (`'N'`), `DVA.WHEN-CREATE-RECORD` (`'N'`) | Si es `'S'`, dispara `INSERTAR_RECUPERACION(:DVA_DIAS_DSFSE, :DVA_VLOR_DSFSE)` en `AMS.POST-INSERT` |
| `GLOBAL.VLDO` | `WHEN-NEW-FORM-INSTANCE` (`'N'`) | Bandera de validación especial que, cuando es `'S'`, dispara `UP_VLDAR_RGSTRO_SNSTRO` desde `VSN_PRDOS.WHEN-NEW-RECORD-INSTANCE` y altera el comportamiento de validación de períodos |
| `GLOBAL.PERIODOS` | `WHEN-NEW-FORM-INSTANCE` (`= 2`) | Número de períodos (meses) por defecto que se asume para la liquidación del siniestro |
| `GLOBAL.RETIRO` | `DVA.WHEN-CREATE-RECORD` (`'N'`) | Bandera que indica si la operación en curso corresponde a un retiro del seguro; condiciona mensajes y validaciones de cambio de períodos en `VSN_PRDOS` |
| `GLOBAL.DIRECCION` | `DVA.WHEN-CREATE-RECORD` (`'N'`), `SNA.WHEN-CREATE-RECORD` (`'N'`) | Bandera de control sobre si ya se gestionó la dirección del inmueble para el registro en curso |
| `GLOBAL.NOVEDAD_AUMENTO` | `WHEN-NEW-FORM-INSTANCE` (`= '04'`) | Código de novedad fijo usado al interactuar con el módulo de aumentos de valor asegurado |
| `GLOBAL.FECHA` | Asignado por varios botones del TOOLBAR antes de `CALL_FORM` (p. ej. `:GLOBAL.FECHA := :SNA_FCHA_PGO` / `:SNA_FCHA_SNSTRO`) | Transporta una fecha de contexto (de pago o de siniestro) hacia las formas invocadas (`ILIQUIDACION_CNSLTA`, `IAMNTOSVLOR`, `ARRENCED`, `CESTDOCNCTA_JURIDICO`, `ILIQUIDACION`) |
| `GLOBAL.CG$DVA_DVA_NMRO_SLCTUD`, `GLOBAL.CG$DVA_DVA_FCHA_MRA`, `GLOBAL.CG$SNA_SNA_NMRO_SNSTRO`, `GLOBAL.CG$SNA_SNA_RAM_CDGO`, `GLOBAL.CG$AMS_AMS_CDGO_AMPRO`, `GLOBAL.CG$AMS_AMS_RAM_CDGO`, `GLOBAL.CG$AMS_AMS_NMRO_SNSTRO`, `GLOBAL.CG$VSN_VSN_CDGO_AMPRO`, `GLOBAL.CG$VSN_VSN_RAM_CDGO`, `GLOBAL.CG$VSN_VSN_NMRO_SNSTRO`, `GLOBAL.CG$VSN_VSN_CNCPTO_VLOR` | `POST-FORM` (`/* CGPR$SAVE_CTX_ON_EXIT */`) | Framework del generador: guarda las claves primarias del registro actual de cada bloque antes de salir de la forma, para poder restaurar el contexto si se reabre |
| `GLOBAL.CG$QUERY_MODE` | `CG$WHEN_NEW_FORM_INSTANCE` (Default `'A'`) | Framework del generador: modo de sincronización de bloques maestro-detalle (alternado por `CGBS$TOGGLE` en `KEY-MENU`) |

```plsql
-- PRE-FORM (línea 166) — inicialización de globals antes de mostrar la forma
DECLARE
   Mensaje VARCHAR(600);
BEGIN
  /*Mensaje := NEGARING;
  IF Mensaje <> 'N' THEN
     RAISE FORM_TRIGGER_FAILURE;
  END IF;*/
  DEFAULT_VALUE(null,'GLOBAL.FCHA_DSCPCION');
  DEFAULT_VALUE(null,'GLOBAL.SOLICITUD');
  :GLOBAL.CAMBIO_FECHA := 'N';
  BUSCAR_ROL;
EXCEPTION
WHEN OTHERS THEN
   MOSTRAR_MENSAJE(Mensaje,'I',TRUE);
END;
```

> **Observación técnica:** el bloque `/*Mensaje := NEGARING; …*/` está comentado (código muerto). `NEGARING` no está definida en este `.fmt` (código fuente no visible); de estar activo, podría abortar la apertura de la forma (`RAISE FORM_TRIGGER_FAILURE`) según alguna condición externa de negación de ingreso. El manejador `EXCEPTION WHEN OTHERS` referencia la variable `Mensaje`, que en el flujo activo (sin la asignación comentada) siempre queda `NULL`; si `BUSCAR_ROL` o `DEFAULT_VALUE` lanzaran una excepción no capturada internamente, se invocaría `MOSTRAR_MENSAJE(NULL, 'I', TRUE)`.

```plsql
-- BUSCAR_ROL (línea 14720) — resuelve el rol del usuario, priorizando el rol '9'
PROCEDURE BUSCAR_ROL IS
BEGIN
  SELECT RUS_CDGO_ROL
     INTO :GLOBAL.ROL
     FROM ROLES_USRIOS
     WHERE RUS_CDGO_USRIO = LOWER(:parameter.p_codigo_usuario)
        AND RUS_CDGO_ROL = '9';
EXCEPTION
  WHEN NO_DATA_FOUND THEN
     BEGIN
        SELECT RUS_CDGO_ROL
           INTO :GLOBAL.ROL
           FROM ROLES_USRIOS
           WHERE RUS_CDGO_USRIO = LOWER(:parameter.p_codigo_usuario)
              AND ROWNUM = 1;
     EXCEPTION
     WHEN others THEN
        MOSTRAR_MENSAJE('Erro en <<BUSCAR_ROL>>. '||SQLERRM,'E',TRUE);
     END;
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error consultando el rol asignado al usuario.','E',TRUE);
END;
```

> **Nota histórica / observación técnica:** el mensaje de error interno `'Erro en <<BUSCAR_ROL>>. '` contiene un error de tipeo ("Erro" en lugar de "Error"), preservado tal como aparece en el código fuente.

```plsql
-- WHEN-NEW-FORM-INSTANCE (línea 913) — inicialización de la forma al abrir
DECLARE
 MENSAJE VARCHAR2(100);
BEGIN
  CGBS2$.SET_COORD_STYLE( 'P' );
  CGBS2$.SET_QRY_ON_ENTRY( 'Y' );
   SET_WINDOW_PROPERTY(FORMS_MDI_WINDOW,TITLE,'SOFT BOLIVAR');
   SET_WINDOW_PROPERTY(FORMS_MDI_WINDOW,WINDOW_STATE,MAXIMIZE);
   SET_WINDOW_PROPERTY('ROOT_WINDOW',WINDOW_STATE,MAXIMIZE);
   PRESENTACION;
   PERMISOS(:PARAMETER.P_PERMISOS);
   :GLOBAL.NOVEDAD_AUMENTO := '04';
   :GLOBAL.ADICIONALES := 'N';
   :GLOBAL.SUMAR := 'S';
   :GLOBAL.PRIMER := 'N';
   :GLOBAL.INSERTAR_RECUPERACION := 'N';
   :GLOBAL.VLDO := 'N';
   -- GGM. 13/03/2012 PAGOS ANTICIPADOS
   -- SE RETIRA DE ESTE EVENTO Y SE CONSULTA EN EL CAMBIO AL SEGURO QUE ES DONDE SE UTILIZA
  /* :GLOBAL.PERIODO := BUSCAR_PERIODO(MENSAJE);
   IF MENSAJE IS NOT NULL THEN
     MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
   END IF;*/
END;

/* CGGN$CALL_GENERATOR_CODE */
BEGIN
  BEGIN
   CG$WHEN_NEW_FORM_INSTANCE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
:GLOBAL.PERIODOS := 2;
:GLOBAL.GENERA   := 'N';
:GLOBAL.YA_GENERO := 'N';
```

> **Nota histórica:** comentario de autoría **GGM** (13/03/2012) documenta que el cálculo de `GLOBAL.PERIODO` (vía `BUSCAR_PERIODO`, código fuente no visible) fue retirado deliberadamente de este evento y trasladado al punto donde se cambia el seguro, dejando el bloque `/* … */` como código muerto con fines de trazabilidad histórica.

```plsql
-- PERMISOS (línea 9142) — habilita o restringe operaciones DML en todos los bloques de la forma
PROCEDURE PERMISOS (
 P_PERMISO IN VARCHAR2)
 IS
  FORMA     VARCHAR2(20);
  BLOQUE    VARCHAR2(50);
  CREAR     VARCHAR2(5);
  ACTUALIZA VARCHAR2(5);
  CONSULTA  VARCHAR2(5);
  BORRAR    VARCHAR2(5);
BEGIN
  FORMA:=GET_APPLICATION_PROPERTY(FORM_NAME);
  BLOQUE:=GET_FORM_PROPERTY(FORMA,FIRST_NAVIGATION_BLOCK);
  LOOP
   CREAR:=GET_BLOCK_PROPERTY(BLOQUE,INSERT_ALLOWED);
   ACTUALIZA:=GET_BLOCK_PROPERTY(BLOQUE,UPDATE_ALLOWED);
   CONSULTA:=GET_BLOCK_PROPERTY(BLOQUE,QUERY_ALLOWED);
   BORRAR:=GET_BLOCK_PROPERTY(BLOQUE,DELETE_ALLOWED);

   IF P_PERMISO='1' THEN
      IF CREAR='FALSE'THEN
         SET_BLOCK_PROPERTY(BLOQUE,INSERT_ALLOWED,PROPERTY_TRUE);
      ELSIF ACTUALIZA='FALSE'THEN
         SET_BLOCK_PROPERTY(BLOQUE,UPDATE_ALLOWED,PROPERTY_TRUE);
      ELSIF CONSULTA='FALSE'THEN
         SET_BLOCK_PROPERTY(BLOQUE,QUERY_ALLOWED,PROPERTY_TRUE);
      ELSIF BORRAR='FALSE'THEN
         SET_BLOCK_PROPERTY(BLOQUE,DELETE_ALLOWED,PROPERTY_TRUE);
      END IF;
   ELSIF P_PERMISO='2'THEN
         SET_BLOCK_PROPERTY(BLOQUE,INSERT_ALLOWED,PROPERTY_FALSE);
         SET_BLOCK_PROPERTY(BLOQUE,UPDATE_ALLOWED,PROPERTY_FALSE);
         SET_BLOCK_PROPERTY(BLOQUE,DELETE_ALLOWED,PROPERTY_FALSE);
         SET_BLOCK_PROPERTY(BLOQUE,QUERY_ALLOWED,PROPERTY_TRUE);
   END IF;

   IF GET_FORM_PROPERTY(FORMA,LAST_BLOCK)=BLOQUE THEN
      EXIT;
   ELSE
      NEXT_BLOCK;
      BLOQUE:=:SYSTEM.CURSOR_BLOCK;
   END IF;
 END LOOP;
      BLOQUE:=GET_FORM_PROPERTY(FORMA,FIRST_NAVIGATION_BLOCK);
      GO_BLOCK(BLOQUE);
END;
```

> **Observación técnica — bug potencial:** la rama `P_PERMISO='1'` usa `ELSIF` encadenados entre `CREAR`, `ACTUALIZA`, `CONSULTA` y `BORRAR`. Esto significa que, por cada bloque, **solo se activa la primera propiedad que esté en `FALSE`** en ese orden (insert → update → query → delete); si un bloque tiene varias propiedades en `FALSE` simultáneamente, solo la primera se corrige en esa pasada del `LOOP` (que recorre bloques, no propiedades), dejando las demás sin habilitar. Es el mismo patrón de diseño documentado en `ORGSNVDDES_DOC.md` para su propia `PERMISOS`.

```plsql
-- PRESENTACION (override de TEMPLATESAI.fmb, línea 14866) — construye el encabezado visual
PROCEDURE presentacion IS
BEGIN
BOTON_BARRA('resends','AYUDA.OPCION1','Devolución',FALSE);
BOTON_BARRA('assallib','AYUDA.OPCION2','Contrato de Arrendamiento',FALSE);
BOTON_BARRA('money','AYUDA.OPCION3','Liquidación',FALSE);
BOTON_BARRA('hrdatrak','AYUDA.OPCION4','Desocupación',FALSE);
BOTON_BARRA('afsumdtl','AYUDA.OPCION5','Aumentos de Valor Asegurado',FALSE);
BOTON_BARRA('assign','AYUDA.OPCION6','Consulta de cédulas',FALSE);

:b_presentacion.presentacion_compania		  := :parameter.p_nombre_compania;
:b_presentacion.presentacion_fecha      	:= TO_CHAR(SYSDATE,'DD-MM-YYYY    HH:MI PM');
:b_presentacion.presentacion_forma    		:= :parameter.p_nombre_modulo;
:b_presentacion.presentacion_fecha      	:= TO_CHAR(SYSDATE,'DD-MM-YYYY    HH:MI PM');
:b_presentacion.presentacion_sucursal  		:= :parameter.p_nombre_sucursal;
:b_presentacion.presentacion_usuario   		:= user;
 SET_WINDOW_PROPERTY('ROOT_WINDOW',TITLE,:parameter.p_nombre_transaccion);
END;
```

> **Observación técnica:** `:b_presentacion.presentacion_fecha` se asigna dos veces de forma idéntica (líneas consecutivas); es redundante pero no incorrecto. Nótese que `BOTON_BARRA` asigna 6 botones de ayuda contextual (iconos `resends`, `assallib`, `money`, `hrdatrak`, `afsumdtl`, `assign`) cuyos textos de ayuda (`AYUDA.OPCION1`…`OPCION6`) corresponden exactamente a las 6 primeras opciones de navegación del `TOOLBAR` (Devolución, Contrato de Arrendamiento, Liquidación, Desocupación, Aumentos de Valor Asegurado, Consulta de Cédulas) — ver Parte 2 para el detalle de cada botón.

```plsql
-- DVA.PRE-QUERY (línea 2071) — recupera el número de solicitud transportado desde otra forma
IF :GLOBAL.SOLICITUD IS NOT NULL THEN
  :DVA_NMRO_SLCTUD := TO_NUMBER(:GLOBAL.SOLICITUD);
  :GLOBAL.SOLICITUD := null;
END IF;
```

```plsql
-- DVA.WHEN-CREATE-RECORD (línea 2079) — reinicia banderas globales al crear un nuevo registro en DVA
:GLOBAL.YA_GENERO := 'N';
:GLOBAL.INSERTAR_RECUPERACION := 'N';
:GLOBAL.DIRECCION:='N';
:GLOBAL.CAMBIO_FECHA := 'N';
:GLOBAL.RETIRO := 'N';
```

```plsql
-- DVA.POST-UPDATE (línea 2063) — advierte si cambió la fecha de mora
IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN
  MOSTRAR_MENSAJE('VA A ACTUALIZAR LA FECHA DE MORA','E',FALSE);
END IF;
```

```plsql
-- ARR_RET.POST-QUERY (línea 1894) y ARR_VIG.POST-QUERY (línea 1965) — resuelven el nombre del arrendatario
/*TRAER EL NOMBRE DE LA PERSONA*/
:ARR_RET.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RRN_PRS_NMRO_IDNTFCCION,:RRN_PRS_TPO_IDNTFCCION);

/*TRAER EL NOMBRE DE LA PERSONA*/
:ARR_VIG.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RVN_PRS_NMRO_IDNTFCCION,:RVN_PRS_TPO_IDNTFCCION);
```

> **Código fuente no visible:** `PK_TERCEROS.F_NOMBRES(numero, tipo)` es un paquete de base de datos externo (no definido en este `.fmt`); por convención documentada en otras formas de SISA, el primer parámetro es el número de identificación y el segundo el tipo de identificación, retornando el nombre completo de la persona.

```plsql
-- DRC.WHEN-NEW-BLOCK-INSTANCE (línea 8470) — carga la dirección del estudio al entrar al bloque de control DRC
BEGIN
  SELECT DI_DIRECCION
    INTO :DRC.DIRECCION
    FROM DIRECCIONES
   WHERE DI_SOLICITUD = :DVA_NMRO_SLCTUD
     AND DI_TPO_DRCCION = 'E';
  GO_ITEM('DRC.DIRECCION');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('No se encontró dirección de estudio','E',FALSE);
END;
```

```plsql
-- DRC.SALIR (botón, WHEN-BUTTON-PRESSED, línea 8500) — valida la dirección antes de continuar al bloque SNA
IF :DRC.DIRECCION IS NULL THEN
   MOSTRAR_MENSAJE('Digite la direccion del inmueble.','E',FALSE);
ELSE
   HIDE_VIEW('CG$PAGE_5');
   HIDE_WINDOW('PAGE_2');
   go_block('sna');
END IF;
```

**Variables locales del procedimiento `BUSCAR_ROL` (ya mostrado arriba) — resumen:** sin parámetros, procedimiento sin variables locales declaradas; opera directamente sobre `:GLOBAL.ROL` y `:parameter.p_codigo_usuario`.

**Variables locales del procedimiento `PERMISOS` — resumen:**

| Variable | Tipo | Uso |
|---|---|---|
| `FORMA` | `VARCHAR2(20)` | Nombre de la forma actual (`GET_APPLICATION_PROPERTY(FORM_NAME)`) |
| `BLOQUE` | `VARCHAR2(50)` | Nombre del bloque en iteración, recorre todos los bloques de navegación de la forma |
| `CREAR`, `ACTUALIZA`, `CONSULTA`, `BORRAR` | `VARCHAR2(5)` | Estado textual (`'TRUE'`/`'FALSE'`) de las propiedades `INSERT_ALLOWED`, `UPDATE_ALLOWED`, `QUERY_ALLOWED`, `DELETE_ALLOWED` del bloque en curso |

---


<!-- doc L8873-L8940 -->
### 3.3 Restricciones por Tipo de Operación y Modo

Los discriminadores de esta forma no son un único campo de tipo de novedad: hay varios indicadores que cambian el comportamiento. Los significados de los códigos que el `.fmt` no define se marcan "no visible".

#### 3.3.1 Catálogo de discriminadores

| Discriminador | Origen | Valores observados | Efecto principal | Reglas |
|---------------|--------|--------------------|------------------|--------|
| `SNA_DSCRPCION_ESTDO` | `SNA` (columna) | `NULL` / `'A'` | `'A'` = aumento de valor asegurado detectado entre la mora y la fecha actual | RN-036, RN-086, RN-092, RN-112, RN-170, RN-175, RN-176, RN-209, RN-220 |
| `VPR_TPO_VLOR` | `VLRES_PRDCTO` por concepto | `'S'`, `'R'`, `'D'` | `'S'` concepto de siniestro, `'R'` recuperación, `'D'` deducible | RN-094, RN-098, RN-099, RN-122, RN-171, RN-172, RN-226 |
| `VPR_ESTDO_CNTA` | `VLRES_PRDCTO` por concepto | `'S'`, `'R'`, `'D'` | `'S'` concepto cuyo período se rige por la mora; `'R'` concepto de recuperación; `'D'` concepto que `FU_ACTUALIZA_DEUDA` no borra de `VLRES_DDAS` (significado inferido por uso) | RN-083, RN-084, RN-088, RN-090, RN-147, RN-156, RN-230 |
| `TIPO_POLIZA` | `PLZAS.POL_TPOPLZA` (cargado en `FU_VALIDA_SOLICITUD`) | `'I'`, `'C'` | `'I'` póliza individual (vigencia, pago de primas, `VLDO`); `'C'` genera reserva en `KEY-COMMIT`. Otros valores: no visible | RN-016, RN-017, RN-029, RN-142, RN-147, RN-164 |
| `MARCA_POLIZA` | `DVA` (no BD) | `'D'` / `NULL` | `'D'` póliza de desempleo | RN-018, RN-037, RN-084 |
| `GLOBAL.ADICIONALES` | global | `'N'` / `'S'` | `'S'` tras elegir amparo `'02'`–`'05'`: no se hace la carga automática de riesgos | RN-006, RN-082, RN-095, RN-110 |
| `GLOBAL.CAMBIO_FECHA` | global | `'N'` / `'S'` | `'S'` cuando se cambia la fecha de mora de un registro existente | RN-003, RN-086, RN-087, RN-145, RN-220 |
| `GLOBAL.RETIRO` / `TOOLBAR.RETIRADA` | global / ítem (Initial `'S'`) | `'N'` / `'S'` | `'S'` solicitud retirada del seguro: conceptos desde recibos; filtra la LOV de conceptos | RN-086, RN-114, RN-117, RN-220 |
| `GLOBAL.GENERA` | global | `'N'` / `'S'` | `'S'` durante la carga automática: se omiten las validaciones de `VSN_CNCPTO_VLOR` y `DRV_VLOR_AVSDO` y se ejecutan los cálculos de `DRV_VLOR1/2` y `DRV_DIAS1/2` | RN-007 |
| `GLOBAL.VLDO` | global | `'N'` / `'S'` | `'S'` cuando `UP_VLDAR_RGSTRO_SNSTRO` recorta a un período | RN-009, RN-087, RN-147, RN-216 |
| `AMS_CDGO_AMPRO` | `AMS` | `'01'` / `'02'`–`'05'` | `'01'` amparo básico; `'02'`–`'05'` requieren inmueble desocupado | RN-026, RN-069, RN-078, RN-081, RN-082, RN-263 |
| `P_PERMISOS` | parámetro | `'1'` / `'2'` | `'1'` habilita DML por bloque; `'2'` solo consulta | RN-001, RN-002 |
| `SYSTEM.FORM_STATUS` / `RECORD_STATUS` | Forms | `QUERY`, `INSERT`, `CHANGED` | Doble reporte solo fuera de `QUERY`; conceptos `'S'` no editables en `QUERY`; confirmación al navegar si `CHANGED` | RN-031, RN-061, RN-077, RN-094, RN-103, RN-186, RN-267 |

#### 3.3.2 Comportamiento por tipo de concepto (`VPR_TPO_VLOR`)

| Comportamiento | `'S'` Siniestro | `'R'` Recuperación | `'D'` Deducible |
|----------------|-----------------|--------------------|-----------------|
| `DRV_VLOR_AVSDO` / `DRV_VLOR_CNSTTDO` editables (RN-122) | No (`NAVIGABLE`, `ENABLED`, `UPDATEABLE` en `FALSE`) | Sí | Sí |
| Cambio de valor en registro consultado (RN-094) | Se restaura el valor anterior y se rechaza | Sin restricción visible | Sin restricción visible |
| Valor constituido (RN-092, RN-171) | Se ingresa o calcula por períodos | `VSN_VLOR_AVSDO / VSN_PRDOS` | No visible |
| Cero (RN-099) | Sin regla | No puede ingresarse en cero | Sin regla |
| Concepto base de recuperación (RN-098, RN-172) | Obligatorio (`VPR_VLOR_BSE`) si avisado > constituido y `SNA_DSCRPCION_ESTDO` es `NULL` | No aplica | No aplica |
| Alta del registro | Carga automática (F10) | Manual o por desfase (`RE01` / `RE02`) | `INSERTA_CONCEPTO_DEDUCIBLE` (`VPR_VLOR_BASE = concepto`) |

#### 3.3.3 Comportamiento por estado de cuenta del concepto (`VPR_ESTDO_CNTA`)

| Comportamiento | `'S'` | `'R'` | `'D'` |
|----------------|-------|-------|-------|
| `VSN_FCHA_DSDE` / `VSN_FCHA_HSTA` (RN-088 a RN-091) | Desde = mora; hasta ≤ mora + períodos − 1 | Desde y hasta no futuras | Desde y hasta no futuras |
| Póliza no SIMON (RN-083) | Sin regla | Rechazado | Sin regla |
| Póliza de desempleo (RN-084) | Sin regla | Rechazado | Sin regla |
| Valor llevado a `VLRES_DDAS` (RN-156) | Valor constituido | Valor avisado | Valor avisado |
| Anulación (RN-230) | Cuenta para abonos | Cuenta para abonos | No cuenta |
| Validación de liquidación (RN-147) | `MIN(LQT_FCHA_DSDE)` frente a la mora | Sin regla | Sin regla |
| `FU_ACTUALIZA_DEUDA` (borrado previo de `VLRES_DDAS`) | Se borra si no tiene recibo y se vuelve a generar | Se borra si no tiene recibo y se vuelve a generar | No se borra de `VLRES_DDAS` |
| LOV `CGFK$VSN_CNCPTO_VLOR` | Solo si `RETIRADA = 'S'` | Siempre | Solo si `RETIRADA = 'S'` |

La LOV filtra con `vpr.vpr_estdo_cnta LIKE DECODE(:retirada,'S','%','R')`: con `RETIRADA = 'S'` lista todos y con otro valor solo los `'R'`. La celda "Valor llevado a `VLRES_DDAS`" reproduce el comportamiento de `C_DEUDA` ("constituido si `'S'`, avisado en los demás"); la columna `'D'` se infiere de ese "en los demás".

#### 3.3.4 Aviso normal frente a aviso con aumento (`SNA_DSCRPCION_ESTDO`)

| Aspecto | `NULL` (normal) | `'A'` (aumento) |
|---------|-----------------|-----------------|
| Origen de la marca | — | `PRE-INSERT` de `SNA` (RN-036) y `PR_BUSCAR_RSGOS_VGNTES` (RN-112) |
| Cambio de períodos del canon sin cambio de fecha (RN-086) | Informa si hay retiro | No hace nada si `RETIRO = 'N'` |
| Recuperación mensual (RN-172, RN-173, RN-177) | Se crea la recuperación mensual (`RM01` / `RM02`) | No se crea; el aumento se borra y queda solo el valor inicial (RN-092, RN-170) |
| Aumentos en `AMNTOS_SNSTROS` (RN-175, RN-176) | Una fila por período | Dos filas (mes 1 con `DRV_VLOR2`, mes 2 con la diferencia) |
| Novedad de aumento (RN-209) | Valor constituido (`DRV_VLOR_CNSTTDO`) | Valor asegurado (`DRV_ASGRDO`) |
| Liquidación (RN-220) | Puede adelantar `DESDE` un mes | No adelanta |

#### 3.3.5 Amparo básico frente a amparos adicionales

| Aspecto | `AMS_CDGO_AMPRO = '01'` | `'02'` a `'05'` |
|---------|------------------------|-----------------|
| Inmueble desocupado (RN-069, RN-082) | No requerido | Requerido (`DVA_FCHA_DSCPCION` no nula) |
| `GLOBAL.ADICIONALES` (RN-006, RN-082) | Permanece `'N'` | Pasa a `'S'` y no se repite la carga automática (RN-110) |
| Validación por FK del generador (RN-263) | Busca en `AMPROS_PRDCTO` | `'02'` y `'03'` rechazados como no vigentes; `'04'` y `'05'` se buscan en `AMPROS_PRDCTO` |
| Fecha de mora frente a siniestros previos (RN-026) | Es el amparo que se compara (último siniestro con `AMS_CDGO_AMPRO = '01'`) | No intervienen en esa comparación |


<!-- doc L8941-L9017 -->
### 3.4 Validaciones de Estado y Precondiciones por Operación

#### Operación: Consultar solicitud (`ENTER-QUERY` / `EXECUTE-QUERY` de `DVA`)
1. **RN-270**: si `GLOBAL.SOLICITUD` trae valor, se carga en `DVA_NMRO_SLCTUD` y se limpia (`PRE-QUERY`).
2. **RN-071**: solo deudas con `DVA_ESTDO = '01'`; **RN-072**: solo avisos con `SNA_ESTDO_PGO IN ('00','03')`.
3. **RN-073**: debe existir arrendatario (`IBUSCA_ARRENDATARIO`); **RN-074**: informa cambios en `RSGOS_SGMNTO`.
4. **RN-075**: los dominios `ESTADO_SINIESTRO` / `ESTADO_SINIESPAGO` se resuelven con `CG_REF_CODES`.
5. **RN-106**: el código de amparo consultado debe existir en `AMPROS_PRDCTO`.

#### Operación: Ingresar solicitud nueva (`DVA_NMRO_SLCTUD`)
1. **RN-011** a **RN-017**: solicitud válida, sin aviso previo para la misma mora, estudiada, de la sucursal, con póliza individual vigente y con primas pagadas.
2. **RN-018** a **RN-020**: marcas de desempleo y carencia.

#### Operación: Ingresar fecha de aviso y fecha de mora
1. **RN-021** (aviso no futuro) y **RN-030** (fecha de pago resuelta).
2. **RN-022** a **RN-027**: mora dentro de 6 meses, no posterior al aviso, posterior al ingreso al seguro, sin duplicado, posterior al último siniestro con amparo `'01'` y rango no pagado.
3. **RN-028** y **RN-029**: póliza SIMON no provisoria ni anulada y vigencia de la póliza individual.
4. **RN-110** a **RN-126** (alta) o **RN-127** a **RN-134** (cambio de mora): carga automática de amparo, conceptos y períodos.

#### Operación: Crear el aviso (`SNA` `PRE-INSERT`)
1. **RN-031** (doble reporte), **RN-032** (valores no en cero).
2. **RN-033** (consecutivo), **RN-034**, **RN-035**, **RN-036**, **RN-037** (valores por defecto, marca de aumento y de desempleo).

#### Operación: Ingresar un amparo (`AMS`)
1. **RN-081** y **RN-082**: existencia del amparo y desocupación para `'02'`–`'05'`.
2. **RN-100** a **RN-103**: clave heredada, causa, estado inicial y doble reporte.
3. **RN-105**: si `GLOBAL.INSERTAR_RECUPERACION = 'S'` se inserta la recuperación en `POST-INSERT`.

#### Operación: Ingresar un concepto y sus valores (`VSN`)
1. **RN-083**, **RN-084**, **RN-121** a **RN-123**: tipo de póliza, desempleo, concepto existente y no duplicado.
2. **RN-085** a **RN-091**: períodos, fechas desde / hasta y cálculo de valores.
3. **RN-093** a **RN-099**: valor avisado frente al asegurado, concepto de siniestro y recuperación en cero.
4. **RN-186**: doble reporte.

#### Operación: Guardar (`KEY-COMMIT`, 186)
Orden de ejecución verificado en el fuente:
1. **RN-140**, **RN-141** (231): día de la mora igual al día de vigencia inicial en pólizas SIMON.
2. **RN-142** (244): póliza individual vigente.
3. **RN-143**, **RN-144** (249–250): `VERIFICAR_SIN_ANTERIOR` y `PR_VALIDA_PAGO_ANTERIOR`.
4. **RN-145**, **RN-146** (257–260): fecha de mora confirmada con Enter y fecha de aviso coherente; luego `POST` (262), que dispara `GUARDAR_ARRENDATARIOS` (RN-235 a RN-240) y los `POST-INSERT`.
5. **RN-147** (274): Mantis 68851, fecha desde mínima de la liquidación igual a la mora (solo si `GLOBAL.VLDO = 'N'` y póliza individual).
6. **RN-148**, **RN-149** (290–319): ajustes de canon y cuota con `AMNTOS_SNSTROS`.
7. **RN-150** (359): `VALIDAR_DVA = 'N'`; luego `VALIDAR_CUOTA`, `VALIDA_CNCPTO_SIN` y **RN-151** `FU_ACTUALIZA_DEUDA` (362).
8. **RN-152** (365): al menos una fila en `VLRES_DDAS`.
9. **RN-153** (380): `SNSTROS_NUEVOS`.
10. **RN-160** a **RN-163** (399–414): límite de cobertura y objeción con `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR`.
11. **RN-154** (437, 452): actualización de deuda por ajustes.
12. **RN-155** (490): responsable de cobro en `CARPETA_UBICACION`.
13. **RN-156**, **RN-157** (509–595): deudas faltantes y tipo `'R'` en `SNSTROS_NUEVOS`.
14. **RN-164** a **RN-167** (627–656): reservas para pólizas `'C'`.
15. **RN-158** (658): `COMMIT` único; luego `GO_BLOCK('DVA')` y `GO_ITEM('DVA_NMRO_SLCTUD')`.

Los bloques de `VALIDAR_INGRESO_SINIESTRO` (estado `'09'` / `'02'` y `ENVIAR_CORREO_ELEC`) están comentados y no forman parte de la secuencia activa.

#### Operación: Anular siniestro (botón `ANULAR`)
1. **RN-046**: solicitud y fecha de mora cargadas.
2. **RN-230**: sin abonos del inquilino. **RN-231**: sin pagos a la inmobiliaria. **RN-232**: el siniestro existe. **RN-233**: estado distinto de `'02'`.
3. **RN-234**: cascada de actualizaciones (aviso, deuda, caso de cobranza, liquidaciones).

#### Operación: Borrar (tecla de borrar registro)
| Registro | Reglas | Condición |
|----------|--------|-----------|
| Deuda `DVA` | RN-040, RN-042, RN-264 | Sin aviso asociado; `Delete Allowed = No` en el bloque |
| Aviso `SNA` | RN-038, RN-041, RN-042, RN-252, RN-265 | Sin amparos ni hijos; el borrado es lógico (`'06'` / `'02'`) |
| Amparo `AMS` | RN-039, RN-104, RN-107 | Sin conceptos ni valores hijos |
| Concepto `VSN` | RN-181 a RN-183, RN-229 | Siniestro no objetado y sin recibo de caja `I`, `M` o `T` |

#### Operación: Navegar a otras formas (`CALL_FORM`)
1. **RN-056**: permiso por forma destino (`FUN_PERMISO_USUARIO`), salvo `LIQUIDACION`, `ESTADO_CUENTA` y `CNSLTA_LQDCION` (este último decide por el rol `'9'`, RN-059).
2. **RN-061**: `PR_COMMIT(0)` si hay cambios pendientes (en los botones indicados).
3. **RN-062**, **RN-063**: `GLOBAL.SOLICITUD` y `GLOBAL.FECHA`.
4. **RN-064**, **RN-065**: modo de llamada fijo y restauración de encabezado y foco.

#### Operación: Salir de la forma
1. `KEY-EXIT`: `EXIT_FORM(NO_COMMIT,FULL_ROLLBACK)` sin confirmar (RN-010).
2. `POST-FORM` (**RN-266**): guarda el contexto `GLOBAL.CG$*`, borra la cabecera huérfana o informa la deuda no creada.


<!-- doc L9065-L9086 -->
### 3.6 Variables `GLOBAL.*` de la Forma

| Variable | Valor inicial / asignaciones | Dónde se lee | Propósito |
|----------|------------------------------|--------------|-----------|
| `GLOBAL.CAMBIO_FECHA` | `'N'` en `PRE-FORM` y `DVA` `WHEN-CREATE-RECORD`; `'S'` al cambiar la mora (`DVA_FCHA_MRA` KEY-NEXT-ITEM y `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA`); `'N'` en retiro | `VSN_PRDOS` WVI, `KEY-COMMIT`, `PR_ENVIA_LIQUIDACION`, `PR_CAMBIA_LIQUIDACION` | Indica un cambio de fecha de mora en curso |
| `GLOBAL.ADICIONALES` | `'N'` en `WHEN-NEW-FORM-INSTANCE`; `'S'` en `AMS_CDGO_AMPRO` WVI (amparos `'02'`–`'05'`). No se restablece a `'N'` al crear otra deuda en la misma sesión | `DRV_FCHA_AVISO` KEY-NEXT-ITEM, `PR_BUSCAR_RSGOS_VGNTES`, `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA`, `DRV_VLOR_AVSDO` WVI | Distingue el siniestro normal del de amparos adicionales |
| `GLOBAL.SUMAR` | `'S'` en `WHEN-NEW-FORM-INSTANCE`; `'N'` mientras se ejecuta `PR_BUSCAR_RSGOS_VGNTES*` y `'S'` al terminar | No se lee en el `.fmt` (solo se asigna) | Bandera de acumulación de sumarios (consumo no visible) |
| `GLOBAL.PRIMER` | `'N'` en `WHEN-NEW-FORM-INSTANCE` y en `VSN_CNCPTO_VLOR` WVI; `'S'` al terminar `PR_BUSCAR_RSGOS_VGNTES*` | No se lee en el `.fmt` | Bandera de "primer registro cargado" (consumo no visible) |
| `GLOBAL.INSERTAR_RECUPERACION` | `'N'` en `WHEN-NEW-FORM-INSTANCE` y `DVA` `WHEN-CREATE-RECORD`; `'S'` en `PR_BUSCAR_RSGOS_VGNTES` (retiro con más de un período) | `AMS` `POST-INSERT` | Pide insertar el concepto de recuperación al grabar el amparo |
| `GLOBAL.VLDO` | `'N'` en `WHEN-NEW-FORM-INSTANCE` y al inicio de `UP_VLDAR_RGSTRO_SNSTRO`; `'S'` cuando recorta el siniestro a un período | `KEY-COMMIT` (Mantis 68851), `VSN_PRDOS` WVI y `WHEN-NEW-RECORD-INSTANCE`, `PR_ENVIA_LIQUIDACION` | Indica un siniestro recortado por vigencia de póliza SIMON |
| `GLOBAL.PERIODOS` | `2` en `WHEN-NEW-FORM-INSTANCE`; no se reasigna | `PR_BUSCAR_RSGOS_VGNTES`, `PR_VALIDA_CONCEPTO`, `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA` | Máximo de períodos indemnizables (2) |
| `GLOBAL.GENERA` | `'N'` en `WHEN-NEW-FORM-INSTANCE`; `'S'` mientras se construyen los conceptos; `'N'` al terminar | `VSN_CNCPTO_VLOR` WVI, `DRV_VLOR_AVSDO` WVI, `DRV_VLOR1/2` y `DRV_DIAS1/2` | Con `'S'` (carga automática) se omiten las validaciones de `VSN_CNCPTO_VLOR` y `DRV_VLOR_AVSDO` y se ejecutan los cálculos de `DRV_VLOR1/2` y `DRV_DIAS1/2` |
| `GLOBAL.YA_GENERO` | `'N'` en `WHEN-NEW-FORM-INSTANCE` y `DVA` `WHEN-CREATE-RECORD`; `'S'` en `PR_BUSCAR_RSGOS_VGNTES*` | `DRV_FCHA_AVISO` KEY-NEXT-ITEM, `DVA_FCHA_MRA` KEY-NEXT-ITEM | Evita volver a generar conceptos |
| `GLOBAL.RETIRO` | `'N'` en `DVA` `WHEN-CREATE-RECORD`; `'S'` cuando la solicitud está retirada | `VSN_PRDOS` WVI, `PR_ENVIA_LIQUIDACION` | Solicitud retirada del seguro |
| `GLOBAL.DIRECCION` | `'N'` en `DVA` y `SNA` `WHEN-CREATE-RECORD`; `'S'` en `BUSCA_ESTUDIO` (solicitud sin seguro y estudiada) | `GUARDAR_ARRENDATARIOS` | Exige la dirección del inmueble desde el bloque `DRC` |
| `GLOBAL.NOVEDAD_AUMENTO` | `'04'` en `WHEN-NEW-FORM-INSTANCE` | `PR_CAMBIO_SEGURO` (`PRC_VALIDA_MANUAL`, `PRC_NOVEDADES`, `insertar_auditoria`) | Código de la novedad de aumento de valor asegurado |
| `GLOBAL.ROL` | `BUSCAR_ROL`: `'9'` o el primer rol asignado | `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA` (excepción 1900000–1930000) | Rol del usuario |
| `GLOBAL.SOLICITUD` | `DEFAULT_VALUE(null)` en `PRE-FORM`; `:= :DVA_NMRO_SLCTUD` antes de cada `CALL_FORM`; `DVA` `PRE-QUERY` lo consume y lo limpia | `DVA` `PRE-QUERY` | Solicitud de contexto compartida con las formas llamadas |
| `GLOBAL.FECHA` | Se asigna en `LIQUIDACION`, `ESTADO_CUENTA`, `CNSLTA_LQDCION` (`SNA_FCHA_PGO`) y en `AUMENTOS`, `CONSULTACEDULA` (`SNA_FCHA_SNSTRO`) | No se lee en el `.fmt` | Fecha de contexto para las formas llamadas |
| `GLOBAL.FCHA_DSCPCION` | `DEFAULT_VALUE(null)` en `PRE-FORM`; lo asigna la forma `IDSCPCION` | Botón `DESOCUPA` | Fecha de desocupación devuelta (`DD/MM/YYYY`) |
| `GLOBAL.CG$DVA_*`, `CG$SNA_*`, `CG$AMS_*`, `CG$VSN_*` | `POST-FORM` guarda las claves de las filas actuales | No se leen en el `.fmt` | Contexto del generador (`CGPR$SAVE_CTX_ON_EXIT`) |


<!-- doc L8309-L8361 -->
## Observaciones consolidadas de la Parte 2

### Observaciones A (F1–F8)

| # | Hallazgo | Ubicación | Impacto para migración |
|---|----------|-----------|------------------------|
| 1 | Comentarios/`ITEM NAME` heredados incorrectos: `DRV_FCHA_AVISO` (dice `DVA_FCHA_MDFCCION`), `SNA_POLIZA_SIMON` (dice `DVA_VLOR_DSFSE`), `VSN_PRDOS` y `DRV_VLOR_AVSDO` (dicen `VSN_VLOR`) | 2378, 5329, 7240, 7335 | No confiar en el comentario del generador; usar el nombre del ítem y el código |
| 2 | **Trigger duplicado:** `SNA_POLIZA_SIMON` contiene copia exacta de `PRE-TEXT-ITEM` y `WHEN-VALIDATE-ITEM` de `DVA_VLOR_DSFSE` (5363/5368) | 5329–5445 | Eliminar al migrar; verificar con el negocio si `SNA_POLIZA_SIMON` debía tener lógica propia |
| 3 | Inconsistencia evidente `ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE` (días vs valor), 4 apariciones | 2851, 5368 | Corregir la comparación al reimplementar el ajuste de acumulados |
| 4 | Doble ejecución del `BEGIN` en `DRV_FCHA_AVISO` `KEY-NEXT-ITEM` | 2430–2627 | Implementar una sola vez; conservar validaciones del primer bloque |
| 5 | `FU_VALIDA_SOLICITUD` borra `DDAS_VGNTES_ARRNDMNTOS` huérfana dentro de una validación | 10622 | Aislar como operación explícita transaccional |
| 6 | `CLEAR_FORM(no_commit, full_rollback)` sin excepción posterior; el trigger continúa | 2683, 13620 | Usar excepciones de negocio en el servicio |
| 7 | Mensajes `E` para éxito (`ANULAR`) y mensaje de depuración con `TRUE` (`DRV_VLOR_AVSDO`) | 1139, 7377 | Normalizar tipos de mensaje |
| 8 | Valores hardcodeados: `3/33/506` (desempleo), `3/37/486` (póliza provisoria SIMON), ramo `'12'`/clase `'00'`, rol `'9'`, `P_CODIGO_RAMO` | varios | Externalizar a configuración |
| 9 | Variables que dependen de `FU_VALIDA_SOLICITUD` (`TIPO_POLIZA`, `VIGENCIA_FINAL`, `SNA_POLIZA_SIMON`) y no se cargan en consulta | 10721, 2172 | Cargar de forma explícita en el servicio de consulta |
| 10 | `WHEN-WINDOW-CLOSED` solo muestra `message ('voy a cerrar')` (mensaje de depuración) | 890 | No migrar; definir cierre real |
| 11 | `P_CODIGO_USUARIO` con valor de diseño por defecto en la definición de parámetros y remitente fijo en `ENVIAR_CORREO_ELEC` (F18, 5.2) | 8589, 14904 | Tratar como configuración, no como regla de negocio |
| 12 | Bloque `ARR` / `WINDOW3` sin navegación; `PR_VALIDA_AMPARO` sin invocadores | 1812, 10592 | Candidatos a código muerto |

### Observaciones B (F9–F18 y complementos)

| # | Hallazgo | Ubicación | Impacto para migración |
|---|----------|-----------|------------------------|
| 1 | **Único `COMMIT`** al final de `KEY-COMMIT`; los internos se comentaron (JRIO 26/06/2019) | 186–667 | Diseñar la operación de guardado como **una sola transacción** (aviso, amparos, valores, deuda, objeción, reserva) con rollback total |
| 2 | `CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK)` + `PRESENTACION` **no abortan** el trigger; sólo `MOSTRAR_MENSAJE(…,TRUE)` levanta `FORM_TRIGGER_FAILURE`; tras un error con `FALSE` el flujo puede llegar a reservas y `COMMIT` con la forma limpiada | `KEY-COMMIT` | Reemplazar por excepciones de negocio que cancelen la transacción |
| 3 | Mensaje de depuración activo `'cambio la fecha hasta'` (tipo `E`, `TRUE`) en `DRV_VLOR_AVSDO`, y `message('voy a cerrar')` en `WHEN-WINDOW-CLOSED` | 7377, 890 | No migrar |
| 4 | `ASIGNA_CASO`, `PR_ASIGNA_CASO`, `ENVIAR_CORREO_ELEC`, `PR_VALIDA_AMPARO`, `F_VALIDA_VLRES_DDAS`, `TRAER_ULTIMO_AUMENTO` sin invocadores activos en el `.fmt` | 15047, 11519, 14904, 10592, 15026, 13917 | Candidatos a código muerto; confirmar con el negocio si la asignación de caso ocurre en otro proceso (el caso de cobranza y su responsable llegan ya cargados a `KEY-COMMIT`) |
| 5 | `PR_ASIGNA_CASO`: `EXIT;` antes de `ACTUALIZA_CASO` tras `INSERT INTO CASOS_CBRNZA` (código inalcanzable) y cursor `C_CSOS_CBRNZA` reabierto sin cerrar | 11659 | No portar; usar `ASIGNA_CASO` (versión de 2014) como referencia |
| 6 | `VALIDA_CNCPTO_SIN` es inoperante: `SELECT SUM(...)` nunca produce `NO_DATA_FOUND`, por lo que el `INSERT` de relleno no se ejecuta | 14666 | Reescribir con `NOT EXISTS` |
| 7 | `VALIDAR_DEUDA`: `RETURN('S')` antes de `MOSTRAR_MENSAJE('No puede borrar todos los conceptos…')` | 14617 | Reimplementar la regla (no se puede dejar un siniestro sin conceptos) |
| 8 | `TRAER_PERIODOS`: el parámetro `OUT P_PERIODO` nunca se asigna; `PERIODOS := DIAS/30` se redondea implícitamente; rama `PERIODOS := 1` inalcanzable | 12851 | Definir explícitamente el cálculo de períodos (meses de 30 días) |
| 9 | `PR_ENVIA_LIQUIDACION` / `PR_CAMBIA_LIQUIDACION` repiten ≈4 veces el cálculo período 1 / período 2 con pequeñas diferencias | 10899, 14212 | Extraer una función única "liquidar período" parametrizada |
| 10 | Dependencias externas no visibles: `DEDUCIBLES`, `INSERTA_CONCEPTO_LIQUIDACION`, `FU_RESTA_MES30`, `F_ESBISIESTO`, `FECHA_RETIRO_SEG`, `FECHA_INGRESO_SEG`, `FU_BORRA_CONCEPTO_DEUDA`, `FUN_PERMISO_USUARIO`, `IBUSCA_*`, `ENVIAR_CORREO`, `insertar_auditoria`, `PKG_OPERACION.*`, `PKG_OBJETAR_SUBSANAR`, `PKG_CNTROL_RESERVA`, `PK_TERCEROS`, `SIM_PCK_CONSULTA_SINIESTRO`, `PKG_SINIESTROS` | varios | Inventariar y documentar en la BD/librerías antes de migrar |
| 11 | Parámetros posicionales opacos (`PRC_VALIDA_MANUAL` 28 params, `PRC_NOVEDADES`, `PRC_OBJETAR`) con literales `'N'`,`'S'`,`'NO'`,`'SI'`,`0` | 11816, 186 | Documentar su contrato en los paquetes |
| 12 | Hardcodeos: sucursal `'6612'` (Pereira), ramo `'12'`, amparo `'01'`, conceptos `'01'`/`'02'`, rol `'9'`, rango de solicitudes `1900000–1930000`, `3/33/506`, parámetro `PRMTROS` (`'4'/'11'`, `'6'/'3'`), `GLOBAL.NOVEDAD_AUMENTO = '04'`, tipo de liquidación `'04'`, novedad de ajuste `'12'`, remitente de correo | varios | Externalizar a configuración |
| 13 | Dos grafías de una misma columna: `VPR_VLOR_BSE` (mayoría) vs `VPR_VLOR_BASE` (`INSERTA_CONCEPTO_DEDUCIBLE`) | 13031 | Verificar contra el esquema real antes de portar |
| 14 | `VLD_NMRO_PGOS` se escribe con 3 valores distintos (`0`, `1`, `2`) según la unidad | 14017, 186, 6590, 13031, 14747 | Aclarar el significado (no visible) |
| 15 | `INSERT` posicionales sin lista de columnas (`AMNTOS_SNSTROS`, `VLRES_DDAS`, `SNSTROS_NUEVOS`, `CASOS_CBRNZA`, `COLAS_MRCCINES`, `DDAS_ARRNDTRIOS`) | varios | Sensibles al orden físico de columnas; documentar el esquema destino |
| 16 | Paquete `DLL` con `Ora_Ffi` y rutas `c:\windows\system\USER.EXE` / `GDI.EXE` | 8720 | Eliminar; sin invocadores visibles |
| 17 | Mensajes con erratas conservadas del fuente: "Regostro", "consualtar", "Erro en <<BUSCAR_ROL>>" | 7058, 15109, 14720 | Corregir al reescribir mensajes |
| 18 | Datos personales/credenciales de configuración en código: remitente `gloria.rodriguez@bolnet.com.co` (`ENVIAR_CORREO_ELEC`); referencia al correo `#27189136` y a una persona en comentarios | 14904, 186 | No replicar; tratar como configuración (Habeas Data) |
| 19 | `FU_ACTUALIZA_DEUDA` inserta `USER` (usuario de BD) y no `P_CODIGO_USUARIO`; `PRESENTACION` también usa `user` | 14017, 14866 | En la migración usar la identidad autenticada |
| 20 | `VALIDA_SEGURO_INDEMNIZA` no filtra por póliza ni ramo y con varios `RVL_VLOR` produce `TOO_MANY_ROWS` | 14994 | Reescribir con filtros completos |
| 21 | `KEY-COMMIT` hace `POST` (que ejecuta `GUARDAR_ARRENDATARIOS` y todos los `POST-INSERT` de `VSN`) antes de las validaciones de deuda: errores posteriores dependen de `CLEAR_FORM`/rollback | 186–667 | La validación debe hacerse antes de insertar |
| 22 | Dos `ACTUALIZA_CASO` homónimos con comportamiento distinto | 11561, 15066 | No fusionar sin revisar |
| 23 | Objeción por cobertura: error al consultar el límite → no se objeta (silencioso); mensaje de error usa `sqlerrm` en vez de `VMENSAJE` | 396–418 (aprox.) | Tratar el fallo como error real |
| 24 | Reservas: suma `DRV_ASGRDO` de la grilla `VSN`, dependiente de la navegación UI | KEY-COMMIT 625–660 (aprox.) | Calcular desde los datos persistidos |
| 25 | Bloques comentados históricos útiles: `VALIDAR_INGRESO_SINIESTRO` (delegación por valor), `INSERTAR_LIMITE`, variante de `UP_VLDAR_RGSTRO_SNSTRO`, distribución de cobradores tipo `'I'` | 186, 3752, 15301, 11760 | Documentan reglas descartadas; no implementar sin confirmación |

**Notas históricas (resumen):** Mantis 1982 (GGM 11/11/2011, mayor de dos períodos), 4263 (22/12/2011), 5151 (20/02/2012), 5973 y 6400 (12/04/2012, borrar liquidaciones al cambiar), 10205 (SPPC 17/10/2012), 11626 (GGM 26/11/2012), 24735 (GGM 25/03/2014), 25237 (GGM 14/04/2014), 29697 (GGM 12/09/2014), 42975 (GGM 26/02/2015–2016, bisiesto), 49429 (GGM 12/10/2016), 55286 (GGM 13/06/2017), 67821 (GGM 18/10/2018), 67825 (GGM 11/09/2018), 68851 (GGM 19/10/2018), 70916 (GGM 02/01/2019), 75579 (GGM 20/08/2019), 87936 (GGM 10/08/2020); proyecto de límites de cobertura e indemnización (JRIO 11/12/2017); manejo de errores y comentarios de `COMMIT` (JRIO 26/06/2019); reservas (MABO); correo #27189136 del 01/06/2006 (SPPC); GGM 15/02/2011 (`VALIDAR_DEUDA`), 23/02/2011 (`PR_BORRA_VALOR`), 17/03/2011 (`INSERTAR_LIMITE` movido a trigger de BD), 27/07/2011 (reintegro en asignación), 17/08/2011 (validación fecha desde vs mora), 23/06/2011 (ubicación), 03/08/2012 (`SNSTROS_NUEVOS`), 04/02/2013 (fraccionados).

---


<!-- doc L10226-L10263 -->
## Hallazgos e inconsistencias del .fmt

Los hallazgos están numerados H-01…H-27 y complementan las "Observaciones consolidadas" de la Parte 2 (A y B). La columna *Acción para la migración* es una recomendación; el comportamiento se describe tal como está en el fuente.

| ID | Hallazgo | Ubicación | Severidad | Acción para la migración |
|----|----------|-----------|-----------|---------------------------|
| H-01 | `WHEN-WINDOW-CLOSED` contiene solo `message ('voy a cerrar');`: rastro de depuración; cerrar una ventana (`WINDOW1/2/3`) no ejecuta validación ni cierre explícito | 890 | Media | No migrar; definir el cierre de diálogos en la UI |
| H-02 | `DRV_VLOR_AVSDO` WVI emite un mensaje de depuración `'cambio la fecha hasta'` (tipo `E`, `TRUE`) que **aborta** el trigger | 7377 | Alta | No migrar; revisar si la validación subyacente es obligatoria |
| H-03 | Comentario heredado incorrecto en la cabecera: `FORMS MODULE NAME` = `IND_RGSTRO_SNSTRO` y `Title` = `IND_RGSTRO_SNSTRO`, mientras el nombre del módulo es `IRGSTROSNSTROS`; `PURPOSE` es `.` (vacío) | 4, 15, 147 | Baja | Ignorar; el propósito real está en Parte 1/2 |
| H-04 | Unidades sin invocadores activos: `PR_ASIGNA_CASO`, `ASIGNA_CASO` (+ las dos `ACTUALIZA_CASO`), `ENVIAR_CORREO_ELEC` (única llamada dentro del bloque deshabilitado 337–356), `PR_VALIDA_AMPARO`, `F_VALIDA_VLRES_DDAS`, `TRAER_ULTIMO_AUMENTO` (llamadas comentadas), `CENTRAR_VENTANA`, `BUTTON_PROC`, `ACTIVA_MULTI_LISTAS`, `LIMPIA_FORM`, `DLL`, y el trigger `BARRA` | varias | Media | Candidatos a no migrar; confirmar con el negocio la asignación de casos |
| H-05 | `SNA_POLIZA_SIMON` (ítem **no** de base de datos) tiene triggers `PRE-TEXT-ITEM`/`WHEN-VALIDATE-ITEM` copiados de `DVA_VLOR_DSFSE` (usan `:ANT_VLOR_DSFSE` y `:DVA_VLOR_DSFSE`) y su `Comments` heredado habla de otro campo; su validación real no corresponde al nombre del ítem | 5329, 5363, 5368 | Media | Verificar si la lógica de desfase debe estar en `DVA_VLOR_DSFSE`; no portar por nombre |
| H-06 | `VALIDA_CNCPTO_SIN` es inoperante: `SELECT SUM(...)` no produce `NO_DATA_FOUND`, por lo que el `INSERT` de relleno nunca se ejecuta | 14666 | Media | Reescribir con `NOT EXISTS` |
| H-07 | `VALIDAR_DEUDA`: `RETURN('S')` antes del `MOSTRAR_MENSAJE('No puede borrar todos los conceptos…')` → mensaje inalcanzable | 14617 | Media | Reimplementar la regla |
| H-08 | `ACTIVA_MULTI_LISTAS` referencia `B_CONSECUTIVO_TIPO_COMPROBANTE.TIPO_COMPROBANTE` y `B_PALETA_BOTONES.BOTON_LISTAS`: bloques que **no existen** en esta forma (código copiado de otra) | 9045 | Baja | Eliminar |
| H-09 | Trigger `BARRA` (nombre definido por el usuario) solo llama `PRESENTACION`; el fuente no contiene `EXECUTE_TRIGGER('BARRA')` ni referencia equivalente | 974 | Baja | Eliminar o confirmar uso desde el menú |
| H-10 | Teclas anuladas con `null;`: `KEY-CLRBLK`, `KEY-DUPREC`, `KEY-DUP-ITEM` en `AMS` y `VSN`; `KEY-NXTKEY` global bloqueada | 5537–5547, 6929–6939, 701 | Baja | Equivale a "no permitido"; definir en la UI |
| H-11 | `TRAER_PERIODOS`: el parámetro `OUT P_PERIODO` nunca se asigna; `PERIODOS := DIAS/30` se redondea implícitamente; rama `PERIODOS := 1` inalcanzable | 12851 | Media | Definir explícitamente el cálculo de períodos |
| H-12 | Paquete `DLL` con `Ora_Ffi` y rutas `c:\windows\system\USER.EXE` / `GDI.EXE` | 8720, 8805 | Baja | Eliminar |
| H-13 | Dos grafías de una columna: `VPR_VLOR_BSE` (mayoría, incluida la LOV) vs. `vpr_vlor_base` (en el `WHERE` de la LOV y en `INSERTA_CONCEPTO_DEDUCIBLE`) | 8632, 15415, 13031 | Media | Verificar contra el esquema real |
| H-14 | Erratas en mensajes: "Regostro", "consualtar", "Erro en <<BUSCAR_ROL>>", `'Error: This Causa,Ramo does not exist'` (inglés) en `SNA` `POST-QUERY`, `'Error: Key not valid in this context'` / `'Error: Query not allowed in this block'` / `'Auto-query mode off'` (generador, en inglés) | 7058, 15109, 14720, 4334, 704, 735, 9706 | Baja | Normalizar a español |
| H-15 | `CG$CHK_PACKAGE_FAILURE` (con `$`) se invoca en `KEY-DELREC`/`KEY-CLRREC`/`KEY-DUPREC` de `DVA`, `SNA`, `VSN`, pero la unidad definida en el fuente se llama `CHECK_PACKAGE_FAILURE` (sin `CG$`); la primera debe venir de `OFG4BSL` | 2144, 4003–4153, 6861 / 8968 | Baja | No portar; el patrón equivale a "verificar éxito de la operación" |
| H-16 | `CGBS$SET_QUERY_MODE` está vacío (`NULL;`) y `CGBS$MESSAGE_QUERY_MODE` solo emite `'Auto-query mode off'` cuando el modo no es `'A'` | 9693, 9706 | Baja | No migrar |
| H-17 | Hardcodeos: sucursal `'6612'`, ramo `'12'`, amparo `'01'`, conceptos `'01'`/`'02'`/`'RE01'`, rol `'9'`, `GLOBAL.NOVEDAD_AUMENTO='04'`, `GLOBAL.PERIODOS=2`, parámetros iniciales `P_CODIGO_RAMO=12`, `P_CODIGO_COMPAÑIA=40`, `P_CODIGO_SUCURSAL=2501`, `P_CODIGO_USUARIO=5241****` (enmascarado) | varios; 8568–8597 | Alta (el valor de usuario parece un identificador personal) | Externalizar a configuración; no replicar el usuario |
| H-18 | `PR_ASIGNA_CASO`: `EXIT;` antes de `ACTUALIZA_CASO` (código inalcanzable) y cursor `C_CSOS_CBRNZA` reabierto sin cerrar; dos `ACTUALIZA_CASO` homónimos con comportamiento distinto | 11659, 11561, 15066 | Media | No portar; usar `ASIGNA_CASO` (2014) como referencia |
| H-19 | Bloques de código comentado con reglas históricas: `NEGARING` en `PRE-FORM`, `VALIDAR_INGRESO_SINIESTRO` (delegación por valor, deshabilitada a petición de Gloria Rodríguez, correo #27189136 del 01/06/2006, SPPC), `INSERTAR_LIMITE` en `SNA` `POST-INSERT` (movido a trigger de BD, GGM 17/03/2011), `BUSCAR_PERIODO` en `WHEN-NEW-FORM-INSTANCE` (GGM 13/03/2012), `GO_BLOCK('VSN')…` en `DVA` `PRE-INSERT`, variante anterior de `UP_VLDAR_RGSTRO_SNSTRO` | 172, 337–356, 3752, 947, 2108, 15301 | Baja | No implementar sin confirmación del negocio |
| H-20 | Ítems/parámetros calculados con nombre heredado incorrecto: `DRV_FCHA_AVISO` tiene `ITEM NAME` heredado `DVA_FCHA_MDFCCION` | 2378 | Baja | Ignorar el nombre heredado |
| H-21 | El generador advierte (WARNINGS del encabezado): formatos `999,999,999,999,999.99` no aplicados; `SNA_RAM_CDGO` "Validate in LOV" no disponible (01014); `SNA_NMRO_SNSTRO` "auto-generated should not be enterable" (01198); `SNA_NMRO_ITEM` seq-within-parent (01179); `VSN_CNCPTO_VLOR` display 70 vs ítem 4 (01280) | 81–143 | Baja | Informativo |
| H-22 | `KEY-COMMIT` hace `POST` (que ejecuta `GUARDAR_ARRENDATARIOS` y todos los `POST-INSERT`) antes de las validaciones de deuda; errores posteriores dependen de `CLEAR_FORM`/rollback | 186–667 | Alta | Validar antes de insertar; usar una única transacción |
| H-23 | `FU_ACTUALIZA_DEUDA` inserta `USER` (usuario de BD) y no `P_CODIGO_USUARIO`; `PRESENTACION` también usa `user` | 14017, 14866 | Media | Usar la identidad autenticada |
| H-24 | `SNA` `ON-DELETE` no borra: marca el aviso como anulado (`SNA_ESTDO_SNSTRO='06'`, `SNA_ESTDO_PGO='02'`); en cambio `KEY-DELREC` de `VSN` sí borra con `delete_record`. Semántica de "borrar" distinta según el bloque | 3739, 6944 | Media | Modelar anulación vs. borrado como operaciones distintas |
| H-25 | LOV `CGFK$SNA_SNA_RAM_CDGO` sin `Record Group Type` explícito y sin filtro por ramo; LOV `CGFK$AMS_DSP_APR_DSCRPCION` repite columna y no filtra por vigencia | 15441, 15390 | Baja | Filtrar por ramo/vigencia en el servicio |
| H-26 | Comparación `ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE` (días contra valor) en `DVA_VLOR_DSFSE` y `SNA_POLIZA_SIMON`; 4 apariciones | 2899, 2914, 5416, 5431 | Media | Corregir la comparación al reimplementar (ver F12 y Observaciones A, #3) |
| H-27 | `KEY-NEXT-ITEM` de `DRV_FCHA_AVISO` contiene un segundo bloque `BEGIN…END` duplicado | 2441–2442 | Baja | Implementar una sola vez (ver F4 y Observaciones A, #4) |

> **Reconciliación con las Observaciones B:** H-02, H-04, H-06, H-07, H-11, H-12, H-13, H-18, H-22, H-23 amplían las observaciones 3, 4, 5, 6, 7, 8, 12/13, 16, 21 y 19 respectivamente; no las reemplazan.

---

