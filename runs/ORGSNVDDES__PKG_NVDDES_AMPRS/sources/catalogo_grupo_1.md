| ID | Categoría | Descripción | Condición PL/SQL | Mensaje de error | Trigger / Unidad origen | Func. |
|----|-----------|-------------|------------------|------------------|-------------------------|-------|
| RN-001 | Control de acceso | Módulo 3 deshabilita novedades 01,02,05,06,07,09 | `P_CODIGO_MODULO = '3'` | (sin mensaje, deshabilita radio) | CONTROL.WHEN-NEW-BLOCK-INSTANCE | F1 |
| RN-002 | Precondición | Póliza no puede ser Individual | `POL_TPOPLZA = 'I'` | "La póliza es Individual no puede grabar la novedad" | DESPLEGAR_DATOS | F2 |
| RN-003 | Precondición | Póliza no puede ser Garantía 820 (CUM) | `POL_TPORSGO = 'CUM'` | "La póliza es de Garantía 820 no puede grabar la novedad" | DESPLEGAR_DATOS | F2 |
| RN-004 | Precondición | Póliza con NIT 860005412 no permite novedades | `POL_PRS_NMRO_IDNTFCCION = 860005412` | "No puede registrar ninguna novedad" | DESPLEGAR_DATOS | F2 |
| RN-005 | Precondición | Si no hay dirección y novedad=17, debe ingresarla | `NO_DATA_FOUND en DIRECCIONES AND :NOVEDADES = 17` | "Debe digitar la dirección del riesgo" | DESPLEGAR_DATOS | F13 |
| RN-006 | Validación de campo | Fechas de novedades deben ser iguales en ingreso | `V_FNOV_01 <> :RAV.FECHA_NVDAD AND :RAV.NUEVO_VALOR > 0` | "Las Fechas de las Novedades No Pueden Ser Diferentes" | KEY-COMMIT | F3 |
| RN-007 | Precondición | No puede ingresar cuota si ya está asegurada | `:TIENE_CUOTA = 'S' AND concepto = '02'` | "La cuota de Admon esta asegurada en la Solicitud" | PRC_VALIDA_FECHA | F3 |
| RN-008 | Cálculo condicional | Para destino Comercial: tipo aumento y porcentaje de PRMTROS | `SES_DSTNO_INMBLE = 'C'` | — | INGRESO_SEGURO | F3 |
| RN-009 | Restricción de tipo | Para amparo 13, se guarda IVA cláusula penal | `:AMP.APR_CDGO_AMPRO = 13` | — | INGRESO_SEGURO | F3 |
| RN-010 | Validación de estado | Canon no puede aumentar si solicitud siniestrada | `juridico=1 AND concepto='01' AND nuevo>actual` | "La solicitud está siniestrada. El canon no puede ser mayor" | CAMBIO_INMUEBLE/AUMENTO | F6, F9 |
| RN-011 | Restricción de tipo | Canon puede aumentar solo 40% sin reestudio | `NUEVO_VALOR > RVL_VLOR + (RVL_VLOR * 40 / 100)` | "Canon puede aumentar sólo un 40%...necesita Reestudio" | CAMBIO_INMUEBLE/AUMENTO | F6, F9 |
| RN-012 | Precondición | No se procesa aumento si no hay cambios | `V_AUMENTO = 'N'` | "No se registraron cambios en los valores" | AUMENTO_VALOR | F6 |
| RN-013 | Validación de estado | Siniestro objetado/suspendido no permite aumento | `ESTADO IN ('02','03') AND ESTADO_SINIESTRO != '03'` | "El siniestro se encuentra objetado o suspendido" | AUMENTO_VALOR | F6 |
| RN-014 | Restricción de tipo | Solo desde amparo básico (01) se puede reingresar | `:AMP.APR_CDGO_AMPRO != '01'` | — | REINGRESO_SEGURO | F7 |
| RN-015 | Precondición | Debe estar retirado para reingresar | Validado por VALIDAR_SEGURO | — | REINGRESO_SEGURO | F7 |
| RN-016 | Restricción de tipo | Si fecha retiro básico > adicional, no reingresa adicional | `FECHA_RETIRO_BASICO > FECHA_RETIRO_ADICIONAL` | — | REINGRESO_SEGURO | F7 |
| RN-017 | Validación de campo | No puede ceder a la misma póliza | `:ANT_AGENCIA = :NUEVA_AGENCIA` | "No puede realizar la cesión a la misma agencia" | POL.NUEVA_AGENCIA WVI | F8 |
| RN-018 | Validación de estado | Póliza destino de cesión debe estar vigente | `ESTADO_POLIZA != 'V'` | "La póliza no se encuentra vigente. No se puede realizar" | POL.NUEVA_AGENCIA WVI | F8 |
| RN-019 | Precondición | Retiro debe estar registrado antes de cesión | `WHEN NO_DATA_FOUND` en REN_TPO_NVDAD='02' | "El Retiro no se encuentra registrado" | CESION_CONTRATO | F8 |
| RN-020 | Restricción de tipo | No puede ceder a póliza nueva retroactivamente | `FCHA_EXP = PERIODO AND RETIRO != PERIODO` | "No se puede realizar cesiones con anterioridad..." | APLICAR_CESION | F8 |
| RN-021 | Precondición | Solicitud no debe estar vigente para cesión | `EXISTE_ASEG > 0` en RSGOS_VGNTES | "El retiro NO se encuentra registrado" | CESION_CONTRATO | F8 |
| RN-022 | Cálculo condicional | Póliza tipo C + estrategia 3 → cambia a 5 | `V_TPOPLZA = 'C' AND SES_ESTRATEGIA = '3'` | — | CESION_CONTRATO | F8 |
| RN-023 | Restricción de tipo | Cambio inmueble solo desde amparo básico | `:AMP.APR_CDGO_AMPRO != '01'` | "Solo puede realizarse para el Amparo Básico" | CAMBIO_INMUEBLE | F9 |
| RN-024 | Validación de campo | Valor asegurado no puede ser cero en cambio | `:NUEVO_VALOR = 0` | "El Valor Asegurado no puede ser cero" | CAMBIO_INMUEBLE | F9 |
| RN-025 | Precondición | Dirección obligatoria para cambio de inmueble | `:DRC.DIRECCION IS NULL` | "Debe digitar la Dirección del Nuevo Inmueble" | DRC.APLICAR | F9 |
| RN-026 | Integridad | Si riesgo tiene hogar y nueva ciudad sin asistencia | `FUN_SERVICIO_ASISTENCIA = 'N'` | "No puede realizar el ingreso de esta dirección" | DIR.PRE-INSERT | F17 |
| RN-027 | Validación de campo | Devolución CP no puede ser < 1 peso | `:DEV.DEVOLUCION < 1` | "El valor ingresado es menor a 1 peso" | UP_VLDAR_DVLCION_PRMAS | F10 |
| RN-028 | Validación de campo | Devolución no puede superar prima neta | `:DEV.DEVOLUCION > V_VLOR_PRMA` | "El valor ingresado supera el valor de la prima" | UP_VLDAR_DVLCION_PRMAS | F10 |
| RN-029 | Validación de estado | No puede devolver CP si > 12 meses desde ingreso | `SYSDATE >= ADD_MONTHS(FCHA_INGRSO, 12)` | "El amparo fue ingresado hace mas de un año" | UP_VLDAR_DVLCION_PRMAS | F10 |
| RN-030 | Validación de estado | No puede devolver CP si presenta siniestro | `V_TNE_SNSTRO_CP > 0` | "La solicitud presenta siniestro" | UP_VLDAR_DVLCION_PRMAS | F10 |
| RN-031 | Precondición | Amparo CP debe estar retirado para devolución | `V_FCHA_RTRO_CP IS NULL` | "No se encuentra retirado, no puede realizar la devolución" | UP_VLDAR_DVLCION_PRMAS | F10 |
| RN-032 | Validación de campo | Fecha de novedad obligatoria | `:FECHA_NVDAD IS NULL` | "Ingrese la fecha de la Novedad" | RAV.FECHA_NVDAD WVI | F19 |
| RN-033 | Validación de campo | Fecha no puede ser menor a fecha canon vigente | `:FECHA_NVDAD < :SES.SES_FCHA_INGRSO` | "La fecha no puede ser menor a la del canón" | RAV.FECHA_NVDAD WVI | F19 |
| RN-034 | Validación de campo | Si no es canon, fecha no retroactiva al canon | `FECHA_NVDAD < global.fecha_canon` | "La fecha no debe ser menor a la del canón" | RAV.FECHA_NVDAD WVI | F19 |
| RN-035 | Validación de campo | Día de la fecha debe ser 01 | `DIA != '01'` | "El día de la fecha de la novedad debe ser 01" | RAV.FECHA_NVDAD WVI | F19 |
| RN-036 | Validación de campo | Año no menor a (actual - 1) | `YYYY < (año_actual - 1)` | "La fecha es menor a la permitida para el período" | RAV.FECHA_NVDAD WVI | F19 |
| RN-037 | Validación de campo | Mes no mayor al mes siguiente | `YYYYMM > YYYYMM(ADD_MONTHS(SYSDATE,1))` | "La fecha es mayor a la permitida para el período" | RAV.FECHA_NVDAD WVI | F19 |
| RN-038 | Validación de campo | Fecha no menor a 12 meses atrás | `:FECHA_NVDAD < ADD_MONTHS(SYSDATE,-12)` | "La fecha no puede ser menor a doce meses" | RAV.FECHA_NVDAD WVI | F19 |
| RN-039 | Validación de campo | Ingreso cuota: fecha = periodo | `NOVEDADES='01' AND concepto='02' AND fecha != FECHA_PERIODO` | "La Fecha de Novedad No Puede Ser Diferente a la del Periodo" | RAV.FECHA_NVDAD WVI | F19 |
| RN-040 | Validación de campo | Estrato debe estar entre 1 y 7 | `:ESTRTO NOT IN (1,2,3,4,5,6,7)` | "El código del estrato no está dentro de los valores definidos" | Múltiples bloques WVI | F20 |
| RN-041 | Validación de campo | Área debe estar entre 1 y 400 m² | `DI_AREA < 1 OR DI_AREA > 400` | "El Valor Digitado Supera el Limite de Metraje. Max(400)" | Múltiples bloques WVI | F20 |
| RN-042 | Integridad | Ciudad debe estar en zonas de cobertura | `FUN_CIUDADES_AUTORIZADAS = 'N'` | "Inmueble Ubicado fuera de las zonas de cobertura" | Múltiples bloques WVI | F20 |
| RN-043 | Validación de campo | Dirección debe ser válida y estandarizada | `PRC_VALIDAR_DIRECCION retorna error` | (mensaje de Pk_Terceros) | Múltiples bloques WVI | F21 |
| RN-044 | Precondición | Novedad obligatoria antes de buscar solicitud | `:NOVEDADES IS NULL` | "Ingrese la novedad que desea realizar" | SLC.SOLICITUD KEY-NEXT | F2 |
| RN-045 | Precondición | Solicitud obligatoria antes de operar | `:SOLICITUD IS NULL` | "Digite el número de la solicitud" | SES.WHEN-NEW-BLOCK | F2 |
| RN-046 | Validación de campo | Póliza de devolución a póliza debe existir | `WHEN NO_DATA_FOUND` en PLZAS | "La Póliza digitada no existe" | DEVO.AGENCIA WVI | F11 |
| RN-047 | Precondición | Tasa del riesgo no puede ser cero para devolución | `NVL(TASA,0) = 0` | "La tasa del riesgo es cero, No puede realizar devoluciones" | DEV.APLICAR_DEV | F10 |
| RN-048 | Precondición | Valor de devolución obligatorio | `:DEV.DEVOLUCION IS NULL` | "Debe digitar el valor de la devolución" | DEV.APLICAR_DEV | F10 |
| RN-049 | Precondición | Póliza obligatoria para devolución a póliza | `:DEVO.AGENCIA IS NULL` | "Por favor ingrese la póliza" | DEVO.APLICAR_DEV_POL | F11 |
