<!-- doc L427-L483 -->
### F1. Inicialización de la Forma

#### Descripción
Al abrir la forma, se configuran las variables globales con los códigos de cada tipo de novedad, se maximizan las ventanas, se ejecuta la presentación corporativa y se cargan los datos iniciales de clases de póliza y amparos del producto.

#### Diagrama de Flujo

```mermaid
flowchart TD
    A[WHEN-NEW-FORM-INSTANCE] --> B[Inicializa variables GLOBAL]
    B --> B1["GLOBAL.SOLICITUD = NULL"]
    B --> B2["GLOBAL.NOVEDAD_INGRESO = 01"]
    B --> B3["GLOBAL.NOVEDAD_RETIRO = 02"]
    B --> B4["GLOBAL.NOVEDAD_AUMENTO = 04"]
    B --> B5["GLOBAL.NOVEDAD_REINGRESO = 05"]
    B --> B6["GLOBAL.NOVEDAD_DEVOLUCION = 09"]
    B --> B7["GLOBAL.NOVEDAD_CAMBIO = 07"]
    B --> B8["GLOBAL.NOVEDAD_MODIFICACION = 03"]
    B --> B9["GLOBAL.NOVEDAD_CESION = 06"]
    B --> B10["GLOBAL.VALOR_RYR = 0"]
    B1 --> C[DEFAULT_VALUE 0 en GLOBAL.SOLICITUD]
    C --> D[Maximiza ventanas MDI y ROOT_WINDOW]
    D --> E["PRESENTACION: Muestra encabezado corporativo"]
    E --> F["GO_BLOCK CPL → EXECUTE_QUERY"]
    F --> G["GO_BLOCK AMP → EXECUTE_QUERY"]
    G --> H["GO_ITEM NOVEDADES"]
    H --> I["Oculta CHK_IVA"]
    I --> J["CG$WHEN_NEW_FORM_INSTANCE framework"]
```

#### Campos Involucrados

| Bloque | Campo | Tipo | Propósito |
|--------|-------|------|-----------|
| CONTROL | NOVEDADES | Radio Group | Selección de tipo de novedad |
| SLC | CHK_IVA | Checkbox | Canón Arrendamiento - IVA (se oculta al inicio) |
| B_PRESENTACION | PRESENTACION_COMPANIA | Display | Nombre compañía |
| B_PRESENTACION | PRESENTACION_SUCURSAL | Display | Nombre sucursal |
| B_PRESENTACION | PRESENTACION_USUARIO | Display | Usuario |
| B_PRESENTACION | PRESENTACION_FECHA | Display | Fecha/hora actual |

#### Reglas de Negocio

- Cuando P_CODIGO_MODULO = '3' (Indemnización): se deshabilitan las novedades 01, 02, 05, 06, 07, 09 del radio group CONTROL.NOVEDADES (ver RN-001)
- El valor inicial de NOVEDADES es '01' (Ingreso al Seguro)

#### Triggers y Procedimientos Participantes

| Componente | Tipo | Rol |
|-----------|------|-----|
| WHEN-NEW-FORM-INSTANCE | Trigger forma | Inicialización principal |
| CONTROL.WHEN-NEW-BLOCK-INSTANCE | Trigger bloque | Habilita/deshabilita radio buttons según módulo |
| PRESENTACION | Procedimiento | Configura encabezado corporativo |
| BOTON_BARRA | Procedimiento | Oculta botones del menú |

---


<!-- doc L484-L578 -->
### F2. Despliegue de Datos de Solicitud (DESPLEGAR_DATOS)

#### Descripción
Procedimiento central que carga toda la información de un riesgo/solicitud para su visualización y posterior operación. Se invoca cuando el usuario digita un número de solicitud y presiona Tab (KEY-NEXT-ITEM en SLC.SOLICITUD).

#### Diagrama de Flujo

```mermaid
flowchart TD
    A["Usuario digita solicitud y Tab"] --> B["Verifica NOVEDADES no nulo"]
    B -->|Nulo| B1["Mensaje: Ingrese la novedad"]
    B -->|OK| C["DESPLEGAR_DATOS"]
    C --> D["Consulta CLSE_PLZAS"]
    D --> E["Limpia bloques RAV y SES"]
    E --> F["Consulta SLCTDES_ESTDIOS + ARRNDTRIOS + DIRECCIONES"]
    F -->|No encontrado| F1["Busca en RSGOS_VGNTES"]
    F -->|No encontrado| F2["Busca en RSGOS_RCBOS"]
    F -->|No encontrado| F3["Mensaje: Solicitud no existe"]
    F -->|Encontrado| G["Asigna SES_NMRO_PLZA, SES_DSTNO_INMBLE, SES_TPO_INMBLE"]
    G --> G1["Verifica NIT Aseguradora 860005412"]
    G1 -->|Es póliza Libertador| G2["Mensaje: No puede registrar novedades"]
    G1 -->|OK| H["Consulta dirección de riesgo tipo R"]
    H -->|No encontrada| H1["Busca dirección tipo E"]
    H1 -->|No encontrada| H2["Busca por ARRNDTRIOS"]
    H2 -->|No encontrada novedad 17| H3["Abre ventana DIR"]
    H -->|Encontrada| I["Asigna GLOBAL.DIRECCION"]
    I --> J["Popula MEAN_TPO_INMBLE y MEAN_DSTNO_INMBLE"]
    J --> K["Consulta inquilino en RSGOS_VGNTES"]
    K -->|Vigente| L["Asigna SES_INQUILINO, SES_FCHA_INGRSO"]
    K -->|No vigente| L1["Busca en RSGOS_RCBOS histórico"]
    L --> M["Valida estado póliza: tipo C, no Individual, no CUM"]
    M --> N["Consulta fechas ingreso canon y cuota"]
    N --> O["Verifica si es Convenio"]
    O -->|Convenio| O1["Mensaje: Solicitud ingresó por Convenio"]
    O --> P["Carga valores en bloque RAV según tipo novedad"]
    P -->|Ingreso 01| P1["Carga CONCEPTOS no asegurados"]
    P -->|Otras| P2["Carga VALORES vigentes o anteriores"]
```

#### Campos Involucrados

| Bloque | Campo | Tipo | Propósito |
|--------|-------|------|-----------|
| SLC | SOLICITUD | Number | Número de solicitud ingresado por usuario |
| SLC | TIENE_CUOTA | Char | Flag S/N si solicitud tiene cuota asegurada |
| SLC | TIENE_SEGURO | Char | Flag S/N si solicitud está asegurada |
| SES | SES_NMRO_PLZA | Number | Número de póliza asociada |
| SES | SES_DSTNO_INMBLE | Char | Destino del inmueble (C=Comercial, R=Residencial) |
| SES | SES_TPO_INMBLE | Char | Tipo de inmueble |
| SES | SES_INQUILINO | Char | Nombre del inquilino vigente |
| SES | SES_DRCCION | Char | Dirección de riesgo |
| SES | SES_FCHA_INGRSO | Date | Fecha de ingreso al seguro |
| SES | DIV_PLTCA | Number | Código CODAZZI de ciudad |
| SES | ESTRTO | Number | Estrato del inmueble |
| SES | DI_AREA | Number | Área del inmueble (m²) |
| SES | NOM_CDAD | Char | Nombre de la ciudad |
| SES | LMTE_CBRTRA | Display | Límite de cobertura |
| SES | LMTE_INDMNZCON | Display | Límite de indemnización |
| SES | ESTADO_POLIZA | Char | Estado de la póliza |
| RAV | RVL_CNCPTO_VLOR | Char | Código concepto de valor |
| RAV | MEAN_DSP_CNCPTO | Char | Descripción del concepto |
| RAV | RVL_VLOR | Number | Valor actual asegurado |
| RAV | NUEVO_VALOR | Number | Nuevo valor (editable por usuario) |
| RAV | FECHA_NVDAD | Date | Fecha de la novedad |

#### Operaciones de Base de Datos

| Operación | Tabla | Condición |
|-----------|-------|-----------|
| SELECT | SLCTDES_ESTDIOS + DIRECCIONES + ARRNDTRIOS | SES_NMRO = ARR_SES_NMRO, DI_SOLICITUD = SES_NMRO, DI_TPO_DRCCION = 'E' |
| SELECT | RSGOS_VGNTES | RVI_NMRO_ITEM = :SOLICITUD |
| SELECT | RSGOS_RCBOS | RIR_NMRO_ITEM = :SOLICITUD (histórico) |
| SELECT | DIRECCIONES + V_DIVISION_POLITICAS | DI_SOLICITUD, DI_TPO_DRCCION = 'R' |
| SELECT | PLZAS | POL_NMRO_PLZA, POL_TPOPLZA = 'C' |
| SELECT | RSGOS_VGNTES_NVDDES | Fecha ingreso canon |
| SELECT | RSGOS_RCBOS_NVDAD | Fecha ingreso cuota (histórico) |
| SELECT | RSGOS_VGNTES_AVLOR + VLRES_PRDCTO | Valores vigentes por concepto |
| SELECT | CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR | Verificación de convenio |

#### Integraciones

| Paquete | Función | Propósito |
|---------|---------|-----------|
| PK_TERCEROS | F_NOMBRES | Obtener nombre del inquilino |
| CGDV$CHK_CHAR_REF_CODES | — | Obtener meanings de dominios |

#### Reglas de Negocio

- Si la póliza es tipo 'I' (Individual): mensaje error, no permite operar (ver RN-002)
- Si la póliza es tipo riesgo 'CUM' (Garantía 820): mensaje error, no permite operar (ver RN-003)
- Si la póliza tiene NIT 860005412 (El Libertador): no permite registrar novedades (ver RN-004)
- Si no encuentra dirección de riesgo y novedad=17: abre ventana DIR para ingreso (ver RN-005)

---


<!-- doc L628-L700 -->
### F3. Ingreso al Seguro (Novedad 01)

#### Descripción
Ingresa una solicitud al seguro registrando los valores asegurados por concepto para el amparo seleccionado. Es la novedad más completa: valida reglas de negocio, ejecuta la novedad mediante PKG_OPERACION.PRC_NOVEDADES, inserta dirección de riesgo, crea datos de contrato si no existen, y registra cuotas de administración.

#### Flujo Resumido

```mermaid
flowchart TD
    A["INGRESO_SEGURO"] --> B["PRC_VALIDA_FECHA: Valida cuota no duplicada"]
    B --> C["Recorre RAV registro por registro"]
    C --> D["PKG_OPERACION.PRC_VALIDA_MANUAL"]
    D -->|Rechazo| E{"Tipo rechazo E/W?"}
    E -->|Error| E1["Mensaje error, detiene"]
    E -->|Warning| E2["Pregunta: Desea rechazar?"]
    E2 -->|Sí| E3["INSERTA_RECHAZO, detiene"]
    E2 -->|No| F["Continúa"]
    D -->|Sin rechazo| F
    F --> G["PKG_OPERACION.PRC_NOVEDADES con GLOBAL.NOVEDAD_INGRESO"]
    G -->|Concepto 02| H["INSERT/UPDATE NVDDES_CTA"]
    G --> I["Siguiente registro RAV"]
    I --> C
    C -->|Último registro| J["Actualiza SLCTDES_ESTDIOS destino/tipo si cambió"]
    J --> K["INSERT/UPDATE DIRECCIONES tipo R"]
    K --> L["PRC_GRABA_NOVEDAD '01'"]
    L --> M{"Amparo 01 y no existe en DATOS_CONTRATOS?"}
    M -->|Sí| N["PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO por concepto"]
    M -->|No| O["COMMIT"]
    N --> O
    O --> P["Mensaje: Amparo ingresado al Seguro"]
```

#### Campos Habilitados para Novedad 01

| Campo | Habilitado | Notas |
|-------|-----------|-------|
| SES_DRCCION | Sí | Se habilita al seleccionar novedad 01 |
| SES_DSTNO_INMBLE | Sí | Se habilita al seleccionar novedad 01 |
| SES_TPO_INMBLE | Sí | Se habilita al seleccionar novedad 01 |
| RAV.NUEVO_VALOR | Sí | Usuario digita valor para cada concepto |
| RAV.FECHA_NVDAD | Sí | Fecha de la novedad |
| SLC.CHK_IVA | Condicional | Se muestra para amparo 13 (Cláusula Penal) |

#### Operaciones de BD

| Operación | Tabla | Condición/Datos |
|-----------|-------|-----------------|
| INSERT/UPDATE | DIRECCIONES | DI_SOLICITUD = solicitud, DI_TPO_DRCCION = 'R' |
| UPDATE | SLCTDES_ESTDIOS | SES_DSTNO_INMBLE, SES_TPO_INMBLE si cambiaron |
| DELETE + INSERT/UPDATE | NVDDES_CTA | Para concepto '02' (cuota administración) |
| INSERT | PD_NOVEDADES_SEGURO | Registro de novedad para interfaz |
| Llamada | PKG_OPERACION.PRC_NOVEDADES | Ejecuta la novedad en motor |
| Llamada | PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO | Crea datos de contrato si no existen |
| Llamada | PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL | Para amparo 13, guarda IVA |

#### Integraciones

- **PKG_OPERACION.PRC_VALIDA_MANUAL**: Valida la novedad antes de ejecutar
- **PKG_OPERACION.PRC_NOVEDADES**: Ejecuta la novedad (ingreso valores, creación de registros vigentes)
- **PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO**: Crea registro de contrato con tipo aumento y porcentaje según destino
- **PRC_GRABA_NOVEDAD**: Registra en PD_NOVEDADES_SEGURO

#### Reglas de Negocio Específicas

| ID | Descripción | Condición |
|----|-------------|-----------|
| RN-006 | Fechas de novedades deben ser iguales para ingreso | `V_FNOV_01 <> :RAV.FECHA_NVDAD AND :RAV.NUEVO_VALOR > 0` |
| RN-007 | No puede ingresar cuota si ya está asegurada | `:TIENE_CUOTA = 'S'` y concepto '02' |
| RN-008 | Para destino Comercial se parametriza tipo aumento y porcentaje | `SES_DSTNO_INMBLE = 'C'` → consulta PRMTROS |
| RN-009 | Si amparo 13, se invoca lógica IVA cláusula penal | `:AMP.APR_CDGO_AMPRO = 13` |

---


<!-- doc L701-L719 -->
### F4. Retiro del Seguro (Novedad 02)

#### Descripción
Retira un riesgo del seguro eliminando sus registros vigentes. Ejecuta `RETIRO_SEGURO` que invoca `PKG_OPERACION.PRC_NOVEDADES` con tipo '02', y luego `VALIDA_RETIRO` que limpia todas las tablas de vigentes.

#### Flujo Resumido

El procedimiento `RETIRO_SEGURO` (similar al ingreso pero con novedad retiro) recorre los registros RAV, valida mediante PRC_VALIDA_MANUAL, ejecuta PRC_NOVEDADES con GLOBAL.NOVEDAD_RETIRO, y al finalizar ejecuta `VALIDA_RETIRO` que elimina registros de:
- RSGOS_VGNTES_NITS
- RSGOS_VGNTES_NVLOR
- RSGOS_VGNTES_NVDDES
- RSGOS_VGNTES_VLRES
- RSGOS_VGNTES_AVLOR
- RSGOS_VGNTES_AMPRO
- SLCTDES_VGNTES
- RSGOS_VGNTES

---


<!-- doc L720-L763 -->
### F6. Aumento de Valor Asegurado (Novedad 04)

#### Descripción
Permite modificar los valores asegurados de los conceptos de un amparo vigente. Valida que la solicitud no esté siniestrada (módulo 3/Indemnización), que el canon no supere el 40% del valor actual (si no está en jurídico), y registra auditoría de los cambios.

#### Flujo Resumido

```mermaid
flowchart TD
    A["AUMENTO_VALOR"] --> B{"Amparo tiene APR_MDFCA_VLRES = S?"}
    B -->|No| B1["RVL_VLOR deshabilitado, no permite edición"]
    B -->|Sí| C["Recorre RAV con valores modificados"]
    C --> D["PKG_OPERACION.PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO"]
    D -->|Rechazo| E["Manejo rechazo similar a ingreso"]
    D -->|Sin rechazo| F{"Solicitud en jurídico?"}
    F -->|Sí| G{"Concepto 01 y nuevo > actual?"}
    G -->|Sí| G1["Error: Canon no puede ser mayor estando siniestrada"]
    G -->|No| G2["PR_CORREGIR_LIQUIDACION"]
    F -->|No| H{"Canon aumenta > 40%?"}
    H -->|Sí| H1["Pregunta: Necesita Reestudio. Continuar?"]
    H1 -->|No| H2["RETURN"]
    H1 -->|Sí| I["insertar_auditoria + continúa"]
    H -->|No| I
    I --> J["PKG_OPERACION.PRC_NOVEDADES con NOVEDAD_AUMENTO"]
    J --> K{"Módulo 3 Indemnización?"}
    K -->|Sí| L["PR_CORREGIR_LIQUIDACION + UPDATE AJSTES_SNSTROS"]
    K -->|No| M["Siguiente registro"]
    M --> C
    C -->|Fin| N{"V_AUMENTO = S?"}
    N -->|Sí| O["PRC_GRABA_NOVEDAD '04' + COMMIT"]
    N -->|No| P["ROLLBACK + Mensaje: No se registraron cambios"]
```

#### Reglas de Negocio Específicas

| ID | Descripción | Condición |
|----|-------------|-----------|
| RN-010 | Canon no puede ser mayor al actual si solicitud siniestrada | `juridico = 1 AND :RVL_CNCPTO_VLOR = '01' AND :NUEVO_VALOR > :RVL_VLOR` |
| RN-011 | Canon puede aumentar solo 40% sin reestudio | `PORCENTAJE := :RVL_VLOR + (:RVL_VLOR * 40 / 100); :NUEVO_VALOR > PORCENTAJE` |
| RN-012 | No se procesa si no hay cambios en valores | `V_AUMENTO = 'N'` → ROLLBACK |
| RN-013 | Siniestro no puede estar objetado/suspendido para aumento desde indemnización | `ESTADO IN ('02','03') AND ESTADO_SINIESTRO != '03'` |

---


<!-- doc L764-L789 -->
### F7. Reingreso al Seguro (Novedad 05)

#### Descripción
Reingresa una solicitud previamente retirada al seguro. Es el procedimiento más complejo: valida que el riesgo esté retirado (`VALIDAR_SEGURO`), busca las tasas aplicables, recorre todos los amparos (01, 04, 05, 06, 07, 08, 11), y para cada uno ejecuta PRC_NOVEDADES con tipo reingreso. Si la solicitud tiene siniestro con suspensión, genera orden de pago para liquidaciones pendientes.

#### Flujo General

1. Valida que el amparo sea '01' (básico) — solo desde básico se puede reingresar
2. Ejecuta `VALIDAR_SEGURO` para verificar que el riesgo esté retirado
3. Recorre amparos del producto (01, 04, 05, 06, 07, 08, 11)
4. Para cada amparo: carga conceptos/valores, busca tasas, ejecuta PRC_VALIDA_MANUAL
5. Si hay rechazo tipo Error: detiene. Si tipo Warning: pregunta si continuar
6. Ejecuta `PKG_OPERACION.PRC_NOVEDADES` con GLOBAL.NOVEDAD_REINGRESO
7. Si tiene siniestro suspendido por retiro (código 21): `PK_LIQUIDACION_ORDEN_PAGO.PR_ORDEN_PAGO`
8. Registra en PD_NOVEDADES_SEGURO y COMMIT

#### Reglas de Negocio Específicas

| ID | Descripción | Condición |
|----|-------------|-----------|
| RN-014 | Solo desde amparo básico (01) se puede reingresar | `:AMP.APR_CDGO_AMPRO = '01'` |
| RN-015 | Debe estar retirado para poder reingresar | Validado por VALIDAR_SEGURO |
| RN-016 | Si fecha retiro del básico > adicional, no reingresa adicional | `:GLOBAL.FECHA_RETIRO_BASICO > :FECHA_RETIRO_ADICIONAL` |

---


<!-- doc L790-L856 -->
### F8. Cesión de Contratos (Novedad 06)

#### Descripción
Transfiere una solicitud de una póliza origen a una póliza destino. Es un proceso complejo que: retira de la póliza actual, ingresa en la nueva póliza, transfiere amparos adicionales, maneja siniestros y deudas, actualiza límites de indemnización, y verifica facturas negativas.

#### Flujo General

```mermaid
flowchart TD
    A["Botón APLICAR_CESION"] --> B{"Nueva póliza digitada?"}
    B -->|No| B1["Error: Debe digitar póliza destino"]
    B -->|Sí| C["Verifica fecha expedición vs periodo"]
    C --> D{"Retiro y expedición en mismo mes?"}
    D -->|Sí y nueva póliza| E["OK, continúa"]
    D -->|No, retroactivo| F["Error: No puede ceder con anterioridad"]
    E --> G["CESION_CONTRATO"]
    G --> H["Verifica retiro previo de la solicitud"]
    H -->|No retirada| H1["Error: Retiro no registrado"]
    H -->|Retirada| I["Busca certificado nueva póliza"]
    I --> J["Recorre RAV: PRC_NOVEDADES ingreso en nueva póliza"]
    J --> K["CESION_CON: Registra novedad cesión + retroactividad"]
    K --> L["Transfiere amparos adicionales"]
    L --> M["Maneja siniestros y deudas"]
    M --> N["Actualiza SLCTDES_ESTDIOS.SES_NMRO_PLZA"]
    N --> O["PRC_GRABA_NOVEDAD '06' + COMMIT"]
```

#### Validaciones de la Ventana de Cesión (Bloque POL)

| Campo | Validación |
|-------|-----------|
| POL.NUEVA_AGENCIA | No puede ser la misma póliza (`ANT_AGENCIA = NUEVA_AGENCIA` → error) |
| POL.NUEVA_AGENCIA | Póliza debe existir en PLZAS |
| POL.NUEVA_AGENCIA | Póliza destino debe estar vigente (`POL_ESTADO_PLZA = 'V'`) |

#### Reglas de Negocio Específicas

| ID | Descripción | Condición |
|----|-------------|-----------|
| RN-017 | No puede ceder a la misma póliza | `:ANT_AGENCIA = :NUEVA_AGENCIA` |
| RN-018 | Póliza destino debe estar vigente | `ESTADO_POLIZA != 'V'` |
| RN-019 | Retiro debe estar registrado previamente | `WHEN NO_DATA_FOUND` en consulta REN_TPO_NVDAD = '02' |
| RN-020 | No puede ceder a póliza nueva en mismo periodo de retiro si expedición es misma fecha | Validación Mantis 58027 |
| RN-021 | Solicitud no debe estar asegurada (vigente) al momento de cesión | `EXISTE_ASEG > 0` → error |
| RN-022 | Si póliza es tipo 'C' y estrategia '3', cambia a '5' | `V_TPOPLZA = 'C' AND :SES_ESTRATEGIA = '3'` |

#### Operaciones de BD

| Operación | Tabla | Detalle |
|-----------|-------|---------|
| SELECT | RSGOS_RCBOS_NVDAD | Busca fecha retiro (MAX) |
| SELECT | PLZAS | Fecha expedición nueva póliza |
| INSERT | RSGOS_VGNTES_NVDDES | Novedad de cesión |
| UPDATE | RSGOS_VGNTES_NVDDES | Suma retroactividad |
| UPDATE | CRTFCDOS | Suma prima retroactiva |
| UPDATE | LMTES_IND_RSGOS | Cambia póliza en límites |
| UPDATE | AVSOS_SNSTROS | Actualiza estado pago si aplica |
| UPDATE | LQDCNES_DTLLE | Reactiva liquidaciones suspendidas |
| UPDATE | SLCTDES_ESTDIOS | Cambia SES_NMRO_PLZA a nueva póliza |
| INSERT | PD_NOVEDADES_SEGURO | Registro novedad |
| Llamada | VERIFICAR_FACTURA_N | Verifica factura negativa |
| Llamada | BORRAR_LIQUIDACION_NEG | Borra liquidación de factura negativa |
| Llamada | INGRESA_CUOTAS_AMPARO | Transfiere cuotas del amparo |
| Llamada | COBRO | Cobra primas retroactivas |

---


<!-- doc L857-L883 -->
### F9. Cambio de Inmueble (Novedad 07)

#### Descripción
Cambia la dirección de riesgo de una solicitud. Retira el amparo de hogar si tiene uno (por cambio de zona), ejecuta la novedad de aumento/cambio para cada concepto del amparo básico, valida que no esté siniestrada (si es concepto canon y está en jurídico no permite aumento), y registra la nueva dirección.

#### Flujo General

1. Valida que el amparo sea '01' (básico)
2. Verifica si el riesgo tiene amparo de hogar (tarifación externa = 'S')
3. Si tiene hogar: retira el hogar y re-evalúa si la nueva ciudad tiene cobertura
4. Recorre RAV con valores modificados: ejecuta PRC_VALIDA_MANUAL y PRC_NOVEDADES con NOVEDAD_CAMBIO
5. Si está en jurídico y es canon: no permite que nuevo valor > actual
6. Si no está en jurídico y canon aumenta >40%: pide confirmación (reestudio)
7. Actualiza dirección, destino inmueble, tipo inmueble
8. PRC_GRABA_NOVEDAD + COMMIT

#### Reglas de Negocio Específicas

| ID | Descripción | Condición |
|----|-------------|-----------|
| RN-023 | Solo puede cambiarse desde amparo básico (01) | `:AMP.APR_CDGO_AMPRO != '01'` → error |
| RN-024 | Valor Asegurado no puede ser cero | `:NUEVO_VALOR = 0` → error |
| RN-025 | Dirección obligatoria para cambio de inmueble | `:DRC.DIRECCION IS NULL` → error |
| RN-026 | Si riesgo tiene hogar y nueva ciudad no tiene asistencia, retira hogar | `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA = 'N'` |

---


<!-- doc L884-L900 -->
### F10. Devolución de Primas (Novedad 09)

#### Descripción
Registra una devolución de primas a nivel de solicitud. Valida el valor mediante `VALIDAR_DEVOLUCION`, y si el amparo es 13 (Cláusula Penal) ejecuta validaciones adicionales mediante `UP_VLDAR_DVLCION_PRMAS`.

#### Reglas de Negocio Específicas (Cláusula Penal - Amparo 13)

| ID | Descripción | Condición |
|----|-------------|-----------|
| RN-027 | Valor devolución no puede ser menor a 1 peso | `:DEV.DEVOLUCION < 1` |
| RN-028 | Valor devolución no puede superar prima neta | `:DEV.DEVOLUCION > V_VLOR_PRMA` |
| RN-029 | No puede devolver si fue ingresado hace más de 12 meses | `SYSDATE >= ADD_MONTHS(V_FCHA_INGRSO_CP, 12)` |
| RN-030 | No puede devolver si presenta siniestro en amparo | `V_TNE_SNSTRO_CP > 0` |
| RN-031 | Amparo debe estar retirado para devolución | `V_FCHA_RTRO_CP IS NULL` → error |

---


<!-- doc L901-L914 -->
### F11. Devolución de Primas a Póliza (Novedad 10)

#### Descripción
Similar a F10 pero a nivel de póliza. Se ejecuta desde la ventana PAGE_7 (bloque DEVO). Valida la póliza destino, el valor de devolución, y ejecuta `DEVOLUCION_PRIMAS_POLIZA`.

#### Validaciones del bloque DEVO

| Campo | Validación |
|-------|-----------|
| DEVO.AGENCIA | Póliza debe existir y pertenecer a la misma sucursal/compañía |
| DEVO.DEVOLUCION_POL | Validado por función `VALIDAR_DEVOLUCION` |

---


<!-- doc L915-L921 -->
### F5. Modificación de Datos (Novedad 03)

#### Descripción
Permite modificar solo la dirección de riesgo sin afectar valores asegurados. Se ejecuta `CAMBIO_DATOS` que actualiza la dirección y datos relacionados.

---


<!-- doc L922-L928 -->
### F12. Retiro Seguro Cuota de Admon (Novedad 15)

#### Descripción
Retiro específico que solo afecta la cuota de administración (concepto '02') del amparo. Flujo similar al retiro general pero limitado al concepto de cuota.

---


<!-- doc L929-L959 -->
### F13. Ingreso de Dirección de Riesgo (Novedad 17)

#### Descripción
Permite ingresar una dirección de riesgo cuando la solicitud no tiene ninguna. Abre la ventana PAGE_8 con el bloque DIR (DIRECCIONES). Solo disponible desde módulo '2' (Operación).

#### Flujo

```mermaid
flowchart TD
    A["Novedad 17 seleccionada"] --> B["DESPLEGAR_DATOS detecta no hay dirección"]
    B --> C["SHOW_WINDOW PAGE_8"]
    C --> D["GO_BLOCK DIR"]
    D --> E["Usuario digita: ciudad, dirección, teléfono, estrato, área"]
    E --> F["Botón Grabar y Salir"]
    F --> G["PRE-INSERT: Asigna usuario y fecha"]
    G --> H["Valida cobertura hogar si aplica"]
    H --> I["INSERT DIRECCIONES tipo R"]
    I --> J["PRC_GRABA_NOVEDAD '17'"]
```

#### Validaciones del Bloque DIR

| Campo | Validación |
|-------|-----------|
| DIR.DI_DIVPOL_CODIGO | FUN_CIUDADES_AUTORIZADAS debe retornar 'S' |
| DIR.DI_DIRECCION | Pk_Terceros.PRC_VALIDAR_DIRECCION (estandarización) |
| DIR.DI_ESTRTO | Debe estar entre 1 y 7 |
| DIR.DI_AREA | Debe estar entre 1 y 400 m² |

---


<!-- doc L960-L976 -->
### Validaciones Comunes a Todas las Novedades (Fecha de Novedad - F19)

El campo `RAV.FECHA_NVDAD` tiene un trigger WHEN-VALIDATE-ITEM extenso que aplica a todas las novedades:

| ID | Validación | Condición |
|----|-----------|-----------|
| RN-032 | Fecha no puede ser nula | `:FECHA_NVDAD IS NULL` |
| RN-033 | Fecha no puede ser menor a la del canon vigente | `:FECHA_NVDAD < :SES.SES_FCHA_INGRSO` |
| RN-034 | Si no es concepto canon, fecha no puede ser retroactiva al canon | `trunc(:rav.FECHA_NVDAD) < to_date(:global.fecha_canon)` |
| RN-035 | El día de la fecha debe ser 01 | `DIA != '01'` |
| RN-036 | Año no puede ser menor a (año actual - 1) | `TO_NUMBER(TO_CHAR(:FECHA_NVDAD,'YYYY')) < (año_actual - 1)` |
| RN-037 | Mes no puede ser mayor al mes siguiente del actual | `MES_N > MES_N1` (YYYYMM de novedad > YYYYMM de mes siguiente) |
| RN-038 | Fecha no puede ser menor a 12 meses atrás | `:FECHA_NVDAD < ADD_MONTHS(SYSDATE,-12)` |
| RN-039 | Para ingreso cuota (01+'02'), fecha debe ser igual al periodo | `:CONTROL.NOVEDADES = '01' AND concepto = '02' AND fecha != GLOBAL.FECHA_PERIODO` |

---


<!-- doc L977-L1018 -->
### Validaciones Comunes: Ciudades y Direcciones (F20, F21)

#### Validación de Ciudad (F20)

Se repite en múltiples bloques (DRC, DRC2, DIR, SES.DIV_PLTCA):

```plsql
EXISTE := FUN_CIUDADES_AUTORIZADAS(:DIV_PLTCA_INMBLE, :PARAMETER.P_CODIGO_SUCURSAL);
IF EXISTE = 'N' THEN
    MOSTRAR_MENSAJE('Inmueble Ubicado fuera de las zonas de cobertura...','E',TRUE);
END IF;
```

#### Estandarización de Dirección (F21)

Se ejecuta en los campos de dirección de todos los bloques:

```plsql
Pk_Terceros.PRC_VALIDAR_DIRECCION(:DIRECCION, V_DIRECCION_ESTANDAR, V_MENSAJE_SALIDA, V_CODIGO_SALIDA);
:DIRECCION := V_DIRECCION_ESTANDAR;
IF :DIRECCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL THEN
    MOSTRAR_MENSAJE(V_MENSAJE_SALIDA,'E',TRUE);
END IF;
```

#### Validación de Estrato

Aplica en todos los bloques con estrato (DRC, DRC2, DIR, SES):

| ID | Validación | Condición |
|----|-----------|-----------|
| RN-040 | Estrato debe estar entre 1 y 7 | `:ESTRTO NOT IN (1,2,3,4,5,6,7)` |

#### Validación de Área

| ID | Validación | Condición |
|----|-----------|-----------|
| RN-041 | Área debe estar entre 1 y 400 m² | `NVL(:DI_AREA,0) < 1 OR NVL(:DI_AREA,0) > 400` |


---


<!-- doc L1021-L1109 -->
### F17. Gestión de Direcciones (Bloque DIR)

#### Descripción
El bloque DIR es el único bloque de base de datos con operaciones de escritura directa (INSERT) en la forma. Permite al usuario ingresar una nueva dirección de riesgo (tipo 'R') cuando la solicitud no tiene ninguna asociada. Se accede mediante la novedad 17 o cuando DESPLEGAR_DATOS detecta que no existe dirección.

#### Tabla Base
- **DIRECCIONES** — con filtro `DI_TPO_DRCCION = 'R'`
- Permisos: INSERT=Sí, UPDATE=Sí, DELETE=No, QUERY=No

#### Inserción (PRE-INSERT)

Antes de insertar un registro en DIRECCIONES, el trigger PRE-INSERT ejecuta:

1. Asigna usuario y fecha:
```plsql
:DIR.DI_USRIO := :PARAMETER.P_CODIGO_USUARIO;
:DIR.DI_FCHA_MDFCCION := SYSDATE;
```

2. Valida si el riesgo tiene cobertura de hogar:
```plsql
SELECT 1 INTO V_ASEGURADO
  FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A
 WHERE R.RVA_NMRO_ITEM = :DIR.DI_SOLICITUD
   AND R.RVA_CDGO_AMPRO = A.APR_CDGO_AMPRO
   AND A.APR_TRFCION_EXTRNA = 'S';
```

3. Si tiene hogar, verifica si la nueva ciudad tiene servicio de asistencia:
```plsql
IF PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(:DIR.DI_DIVPOL_CODIGO) = 'N' THEN
    MOSTRAR_MENSAJE('No puede realizar el ingreso de esta dirección...','E',TRUE);
END IF;
```

#### Campos del Bloque DIR

| Campo | Tipo | Columna BD | Editable | Propósito |
|-------|------|-----------|----------|-----------|
| DI_DIVPOL_CODIGO | Number | DI_DIVPOL_CODIGO | Sí | Código CODAZZI de ciudad |
| DSP_CIU_NMBRE | Char | — (display) | No | Nombre ciudad |
| DI_DIRECCION | Char | DI_DIRECCION | Sí | Dirección estandarizada |
| DI_TLFNO | Number | DI_TLFNO | Sí | Teléfono |
| DI_ESTRTO | Number | DI_ESTRTO | Sí | Estrato (1-7) |
| DI_AREA | Number | DI_AREA | Sí | Área en m² (1-400) |
| DI_USRIO | Char | DI_USRIO | No (auto) | Usuario que registra |
| DI_SOLICITUD | Number | DI_SOLICITUD | No (copy) | Copiado de SLC.SOLICITUD |
| DI_TPO_DRCCION | Char | DI_TPO_DRCCION | No | Fijo 'R' (Riesgo) |
| DI_FCHA_MDFCCION | Date | DI_FCHA_MDFCCION | No (auto) | SYSDATE al insertar |
| DI_EXTNSION | Char | DI_EXTNSION | Sí | Extensión telefónica |
| L_CIUDAD | Push Button | — | — | Abre LOV de ciudades |
| SALIR_DIR | Push Button | — | — | Graba y sale de ventana |

#### Validaciones por Campo

**DI_DIVPOL_CODIGO:**
- Usa LOV L_CIUDAD (V_DIVISION_POLITICAS)
- WHEN-VALIDATE-ITEM: `FUN_CIUDADES_AUTORIZADAS` verifica cobertura
- Si no tiene cobertura: "Inmueble Ubicado fuera de las zonas de cobertura"
- Obtiene nombre de ciudad de V_DIVISION_POLITICAS

**DI_DIRECCION:**
- WHEN-VALIDATE-ITEM: `Pk_Terceros.PRC_VALIDAR_DIRECCION` estandariza
- KEY-NEXT-ITEM: Misma validación + navega a DI_TLFNO si OK

**DI_ESTRTO:**
- WHEN-VALIDATE-ITEM: Debe estar entre 1 y 7

**DI_AREA:**
- WHEN-VALIDATE-ITEM: También valida estrato (redundante) + área entre 1 y 400

#### Botón "Grabar y Salir" (SALIR_DIR)

```plsql
IF :DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL THEN
    PRC_GRABA_NOVEDAD(17);
    COMMIT;
    MOSTRAR_MENSAJE('El ingreso de la dirección fue realizada.','E',false);
    HIDE_WINDOW('PAGE_8');
    GO_BLOCK('SLC');
ELSE
    GO_BLOCK('DIR');
    GO_ITEM('DIR.DI_DIVPOL_CODIGO');
    MOSTRAR_MENSAJE('Debe digitar la dirección del riesgo.','E',true);
END IF;
```

---


<!-- doc L1405-L1458 -->
### F14. Búsqueda y Resolución de Tasas (BUSCAR_TASA / BUSCAR_TASA_REINGRESO)

#### Descripción
Determina la tasa aplicable a un amparo evaluando tres niveles de prioridad: tasa global del amparo (TRFA_AMPROS_PRDCTO), tasa especial de la póliza (RSGOS_RCBOS_AMPRO/RSGOS_VGNTES_AMPRO con item=0), y tasa específica del riesgo (RSGOS_RCBOS_AMPRO con item=solicitud). La más específica prevalece.

#### Flujo de Resolución de Tasas

```mermaid
flowchart TD
    A["BUSCAR_TASA"] --> B["1. Consulta TRFA_AMPROS_PRDCTO"]
    B --> B1["Obtiene: TASA, TIPO_TASA, DESCUENTO, CUOTAS, IVA"]
    B1 --> C["2. Consulta tasa póliza ORIGEN"]
    C --> C1["RSGOS_RCBOS_AMPRO con RRA_NMRO_ITEM = 0"]
    C1 --> D{"Tasa póliza ≠ tasa global?"}
    D -->|Sí| D1["TASA := tasa póliza"]
    D -->|No| E["3. Consulta tasa RIESGO"]
    D1 --> E
    E --> E1["RSGOS_RCBOS_AMPRO con RRA_NMRO_ITEM = :SOLICITUD"]
    E1 --> F{"Tasa riesgo ≠ tasa actual?"}
    F -->|Sí| F1["TASA := tasa riesgo"]
    F -->|No| G["4. Solo cesión: Consulta tasa póliza DESTINO"]
    F1 --> G
    G --> G1["RSGOS_VGNTES_AMPRO con RVA_NMRO_ITEM = 0, póliza nueva"]
    G1 --> H{"Tasa nueva ≠ tasa actual?"}
    H -->|Sí| H1["Pregunta: Usar tasa nueva póliza?"]
    H1 -->|Sí| H2["TASA := tasa nueva, marca CAMBIO_TIPO_TASA"]
    H1 -->|No| I["Conserva tasa original del riesgo"]
    H -->|No| I
```

#### Entradas y Salidas

| Parámetro | Dirección | Propósito |
|-----------|-----------|-----------|
| TASA | IN OUT | Tasa básica resuelta |
| TIPO_TASA | IN OUT | M=Mensual, U=Única, etc. |
| PORC_DESCUENTO | IN OUT | Porcentaje descuento tomador |
| VALOR_ASEGURADO | IN OUT | Valor asegurado flotante |
| CUOTAS | OUT | Número de cuotas |
| INCLUYE_IVA | IN OUT | S/N si incluye IVA |
| POLIZA | IN | Póliza donde buscar tasa (nueva para cesión) |
| MENSAJE | IN OUT | Mensaje de error |

#### Tablas Consultadas

| Tabla | Nivel | Condición |
|-------|-------|-----------|
| TRFA_AMPROS_PRDCTO | Global | TAP_CDGO_AMPRO, TAP_RAM_CDGO, TAP_SUC_CDGO, TAP_CIA_CDGO, TAP_TPO_PLZA='C' |
| RSGOS_RCBOS_AMPRO (item=0) | Póliza | RRA_NMRO_ITEM=0, RRA_NMRO_PLZA=póliza, MAX(FCHA_MDFCCION) |
| RSGOS_RCBOS_AMPRO (item=sol) | Riesgo | RRA_NMRO_ITEM=solicitud, MAX(FCHA_MDFCCION) |
| RSGOS_VGNTES_AMPRO (item=0) | Póliza destino | RVA_NMRO_ITEM=0, RVA_NMRO_PLZA=nueva póliza |

---


<!-- doc L1459-L1499 -->
### F16. Registro de Novedades — PKG_OPERACION.PRC_NOVEDADES

#### Descripción
Paquete externo de base de datos que ejecuta la novedad propiamente dicha. Recibe todos los parámetros de la operación y realiza las inserciones/actualizaciones en las tablas de vigentes y cobros.

#### Firma de la Llamada

```plsql
PKG_OPERACION.PRC_NOVEDADES(
    SOLICITUD,           -- Número solicitud
    POLIZA,              -- Número póliza
    CLASE_POLIZA,        -- Clase póliza
    RAMO,                -- Código ramo
    SUCURSAL,            -- Código sucursal
    COMPAÑIA,            -- Código compañía
    FECHA,               -- Fecha de la novedad
    AMPARO,              -- Código amparo
    CONCEPTO,            -- Concepto de valor
    VALOR_ANTERIOR,      -- Valor anterior (0 para ingreso)
    CERTIFICADO,         -- Número certificado
    VALOR_NUEVO,         -- Nuevo valor
    TIPO_NOVEDAD,        -- 01, 02, 04, 05, 06, 07
    ENTRO,               -- 0=primer registro, 1=siguientes
    MODULO,              -- Código módulo
    MENSAJE,             -- OUT: mensaje error
    USUARIO,             -- Código usuario
    'NO'/'SI',           -- Tasa especial (NO=sin tasa, SI=usa tasa)
    'SI',                -- Calcular prima (SI siempre)
    PERIODO,             -- Periodo actual (MMYYYY)
    TIPO_TASA,           -- NULL o tipo tasa especial
    TASA,                -- NULL o tasa especial
    'N'                  -- Flag reingreso liquidación
);
```

#### Comportamiento del parámetro ENTRO
- `ENTRO = 0`: Es el primer registro del loop (se crean registros maestros)
- `ENTRO = 1`: Registros siguientes (solo se agregan valores)

---


<!-- doc L1500-L1552 -->
### F15. Validación Manual — PKG_OPERACION.PRC_VALIDA_MANUAL

#### Descripción
Valida una novedad contra las reglas de negocio del motor antes de ejecutarla. Retorna un código de rechazo y mensaje. Si el rechazo es NULL, la novedad puede proceder.

#### Firma de la Llamada

```plsql
PKG_OPERACION.PRC_VALIDA_MANUAL(
    'N',                 -- Manual (N=no, S=sí)
    TIPO_NOVEDAD,        -- Tipo novedad a validar
    SOLICITUD,           -- Número solicitud
    POLIZA,              -- Número póliza
    CLASE,               -- Clase póliza
    RAMO,                -- Código ramo
    AMPARO,              -- Código amparo
    FECHA,               -- Fecha novedad
    CERTIFICADO,         -- OUT: certificado
    CONCEPTO,            -- Concepto de valor
    VALOR,               -- Valor a validar
    COMPAÑIA,            -- Código compañía
    SUCURSAL,            -- Código sucursal
    TIPO_AMPARO,         -- B=Básico, A=Adicional
    RECHAZO,             -- OUT: código rechazo (NULL=OK)
    MENSAJE,             -- OUT: mensaje error
    MODULO,              -- Código módulo
    USUARIO,             -- Código usuario
    MENSAJE_INF,         -- OUT: mensaje informativo
    V_ASEGURADO,         -- OUT: valor asegurado resultante
    'N',                 -- Flag
    DESTINO_INMUEBLE,    -- Destino inmueble
    DIV_POLITICA,        -- Ciudad
    'S',                 -- Validar
    NULL, NULL           -- Reservados
);
```

#### Manejo de Rechazos en la Forma

El rechazo se procesa consultando `RCHZOS_NVDDES`:
```plsql
SELECT RCN_TPO_CDGO, RCN_DSCRPCION
  FROM RCHZOS_NVDDES
 WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
```

| Tipo | Comportamiento |
|------|---------------|
| 'E' (Error) | Muestra mensaje, detiene operación |
| Otro (Warning) | Pregunta "Desea Rechazar?" → Si=INSERTA_RECHAZO, No=Continúa |

---


<!-- doc L1553-L1582 -->
### F18. Grabación de Novedad (PRC_GRABA_NOVEDAD)

#### Descripción
Procedimiento que registra la novedad ejecutada en la tabla `PD_NOVEDADES_SEGURO` para sincronización con sistemas externos. Fue agregado en enero 2018 por Asesoftware (Ing. Javier A. Paez Cruz).

#### Lógica por Tipo de Novedad

| Tipo Novedad | Comportamiento |
|-------------|---------------|
| 01 (Ingreso), 05 (Reingreso) | Inserta un registro por cada concepto con NUEVO_VALOR > 0 |
| 02 (Retiro), 04 (Aumento), 06 (Cesión), 07 (Cambio) | Inserta registro por cada concepto donde RVL_VLOR ≠ NUEVO_VALOR. Para 06/02/07 inserta registro adicional con póliza destino/actual |
| 03 (Modificación), 09 (Devolución), 10 (Dev.Póliza), 17 (Dirección) | Inserta un solo registro con concepto '01' y valor 0 (o valor devolución) |

#### Tabla Destino: PD_NOVEDADES_SEGURO

| Columna | Origen |
|---------|--------|
| SECUENCIA | SEQ_NVDDES_SEGURO.NEXTVAL |
| SOLICITUD | :SOLICITUD |
| POLIZA | :SES_NMRO_PLZA (o :NUEVA_AGENCIA para cesión) |
| NOVEDAD | P_NOVEDAD (parámetro) |
| CONCEPTO | :RVL_CNCPTO_VLOR |
| VALOR_NUEVO | :NUEVO_VALOR |
| FECHA_NOVEDAD | :FECHA_NVDAD |
| FECHA_CREACION | SYSDATE |
| USUARIO_CREACION | :PARAMETER.P_CODIGO_USUARIO |
| ESTADO | 'A' (Activo) |

---

