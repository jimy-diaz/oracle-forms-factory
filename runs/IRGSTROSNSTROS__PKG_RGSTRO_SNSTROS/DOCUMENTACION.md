# Documentación: PKG_RGSTRO_SNSTROS

**Paquete:** `ADMSISA.PKG_RGSTRO_SNSTROS`  
**Origen funcional:** forma Oracle Forms `IRGSTROSNSTROS`  
**Novedades:** F2, F3, F4, F5, F6, F8, F9, F10, F11, F12, F15, F16, F17  
**Generado por la fábrica de reglas:** 2026-11-26

> Documento generado automáticamente a partir del catálogo de reglas, el diseño, el código y el diccionario de la
> base de datos. No reemplaza la revisión de negocio: los puntos pendientes están en la sección de decisiones.

---

## 1. Visión general

El paquete valida y ejecuta las novedades F2, F3, F4, F5, F6, F8, F9, F10, F11, F12, F15, F16, F17 sobre solicitudes de estudio.

| Medida | Valor |
|---|---|
| Reglas que aplican | 307 |
|   de la forma | 307 |
|   del requerimiento | 0 |
| Procedimientos | 168 |
| Operaciones públicas | 4 |
| Códigos de resultado | 97 |
| Líneas del cuerpo | 7445 |
| COMMIT en el cuerpo | 3 |

---

## 2. API pública

| Procedimiento | Parámetros |
|---|---|
| `PRC_CONSULTAR_SOLICITUD` | `P_ENTRADA IN T_ENTRADA, P_CONSULTA OUT T_CONSULTA_SOLICITUD, P_RESULTADO OUT T_RESULTADO` |
| `PRC_REGISTRAR_SINIESTRO` | `P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_SALIDA OUT T_SALIDA_REGISTRO, P_RESULTADO OUT T_RESULTADO` |
| `PRC_ANULAR_SINIESTRO` | `P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO` |
| `PRC_BORRAR_CONCEPTO` | `P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO` |

### Estructura de salida `T_RESULTADO`

| Campo | Tipo | Comentario |
|---|---|---|
| CODIGO | PLS_INTEGER | - |
| ESTADO | VARCHAR2(20) | - |
| CATEGORIA | VARCHAR2(20) | - |
| MENSAJE | VARCHAR2(500) | - |
| REGLA | VARCHAR2(20) | - |

---

## 3. Parámetros de entrada (`T_ENTRADA`)

| Campo | Tipo | Obligatorio | Por defecto | Descripción |
|---|---|---|---|---|
| `P_USUARIO` | `VARCHAR2(30)` | Sí | - | Todas las operaciones. Usuario de auditoria (DA-08). |
| `P_NMRO_SLCTUD` | `NUMBER` | Sí | - | Todas las operaciones. Numero de solicitud. |
| `P_CDGO_SUCURSAL` | `NUMBER` | Sí | - | Consultar y registrar (DA-19). Sucursal del consumidor para validar la poliza. |
| `P_CDGO_COMPANIA` | `NUMBER` | Sí | - | Consultar y registrar (DA-19). Compania del consumidor. |
| `P_ROL_USUARIO` | `VARCHAR2(2)` | No | - | Registrar (DA-19). Rol del usuario para la excepcion de recorte de periodos (RN-129). |
| `P_FCHA_AVISO` | `DATE` | No | - | Consultar (si es nula solo valida solicitud y poliza) y registrar alta (obligatoria). |
| `P_FCHA_MRA` | `DATE` | No | - | Consultar: opcional. Registrar alta y modificacion: obligatoria. Anular y borrar concepto: obligatoria. |
| `P_NMRO_SNSTRO` | `NUMBER` | No | - | Nulo en alta. Obligatorio en modificacion, amparo adicional, anular y borrar concepto. |
| `P_RAM_CDGO` | `VARCHAR2(2)` | No | - | Obligatorio en modificacion, amparo adicional, anular y borrar concepto. En el alta se resuelve de la poliza. |
| `P_CDGO_AMPRO` | `VARCHAR2(2)` | No | - | Registrar: nulo o '01' = amparo basico; '04' o '05' = adicional; '02' y '03' se rechazan (DA-19). Borrar concepto: obligatorio. |
| `P_CDGO_CAUSA` | `VARCHAR2(2)` | No | - | Registrar. Nulo = '01' (RN-034). |
| `P_VLOR_SLVMNTO_RCBRO` | `NUMBER` | No | - | Registrar. Valor de salvamento o recobro; nulo = 0 en el alta. |
| `P_DIRECCION_INMUEBLE` | `VARCHAR2(200)` | No | - | Registrar alta. Obligatoria si la solicitud no esta en el seguro y fue estudiada (RN-236). |
| `P_CNCPTO_VLOR` | `VARCHAR2(4)` | No | - | Borrar concepto: obligatorio. |
| `P_DIAS_DSFSE` | `NUMBER` | No | - | Registrar. Dias de desfase digitados (RN-076, RN-077). |
| `P_VLOR_DSFSE` | `NUMBER` | No | - | Registrar. Valor de desfase digitado (RN-078-A). |
| `P_CONCEPTOS` | `T_LISTA_CONCEPTOS` | No | - | Registrar. Conceptos del amparo. Amparo basico con lista vacia = carga automatica; adicional = siempre manual. |

---

## 4. Inventario de reglas

Origen: **Forma** = extraída del código o la documentación de la forma; **Requerimiento** = agregada por el documento de requerimiento.

| RN | Origen | Modo | Tipo | Descripción | Implementada en |
|---|---|---|---|---|---|
| RN-270 | Forma | adaptada | calculo | La solicitud llega como parámetro de entrada (p_nmro_slctud) y se usa como criterio de consulta; no existe estado GLOBAL.SOLICITUD. | PRC_CARGAR_DEUDA_CONSULTA |
| RN-071 | Forma | directa | precondicion | Solo se consultan deudas en estado '01'; la deuda anulada ('04' por ANULAR_SINIESTRO) deja de aparecer. El WHERE es propiedad del bloque DVA, no código de trigger. | PRC_CARGAR_DEUDA_CONSULTA |
| RN-072 | Forma | directa | precondicion | Los avisos del detalle SNA se limitan a estado de pago '00' o '03'; un siniestro anulado (SNA_ESTDO_PGO='02') no se lista. El WHERE es propiedad del bloque SNA. | PRC_CARGAR_AVISOS_CONSULTA |
| RN-073 | Forma | directa | estado | Al recuperar una fila DVA, si IBUSCA_ARRENDATARIO no encuentra arrendatario se informa que la solicitud no ha sido estudiada y se aborta la carga (raise TRUE). | PRC_CARGAR_ARRENDATARIO_PRINCIPAL |
| RN-NEW-01 | Forma | directa | integracion | Con arrendatario encontrado, POST-QUERY de DVA carga PRS_TPO_IDNTFCCION1, PRS_NMRO_IDNTFCCION1 y PRS_NMBRE1 con el arrendatario principal. Código fuente de IBUSCA_ARRENDATARIO no visible. | PRC_CARGAR_ARRENDATARIO_PRINCIPAL |
| RN-NEW-02 | Forma | directa | integracion | Tras encontrar el arrendatario se invoca IBUSCA_POLIZA; si resuelve, PRS_* recibe la persona titular de la póliza; si no, PRS_* queda NULL. Los valores P_NMRO_PLZA, P_CLSE_PLZA, P_RAM_CDGO y V_POLIZA_SIMON recibidos no se usan después (la póliza efectiva la fija FU_VALIDA_SOLICITUD). No asigna TIPO_POLIZA, VIGENCIA_FINAL ni SNA_POLIZA_SIMON, que quedan NULL en una consulta. | PRC_CARGAR_POLIZA_SOLICITUD |
| RN-075-A | Forma | directa | validacion_campo | El significado de SNA_ESTDO_SNSTRO se resuelve en el dominio ESTADO_SINIESTRO de CG_REF_CODES; si el código no existe, el significado queda NULL. | PRC_CARGAR_SIGNIFICADOS_ESTADO |
| RN-075-B | Forma | directa | validacion_campo | El significado de SNA_ESTDO_PGO se resuelve en el dominio ESTADO_SINIESPAGO; si el código no existe, el significado queda NULL. | PRC_CARGAR_SIGNIFICADOS_ESTADO |
| RN-075-C | Forma | directa | validacion_campo | El significado de AMS_ESTDO se resuelve en el dominio ESTADO_SINIESTRO; si el código no existe, el significado queda NULL. | PRC_CARGAR_SIGNIFICADOS_ESTADO |
| RN-NEW-03 | Forma | adaptada | validacion_campo | Consultar la descripción de la causa por causa y ramo en CAUSAS_SNSTRO; si no existe, la descripción queda NULL y se agrega una advertencia (no aborta). | PRC_VALIDAR_CAUSA |
| RN-NEW-04 | Forma | adaptada | calculo | En la consulta, la fecha de aviso mostrada (DRV_FCHA_AVISO) es la del aviso; si hay varios avisos se devuelve la fecha del primero para los siguientes. | PRC_CARGAR_AVISOS_CONSULTA |
| RN-NEW-05 | Forma | adaptada | calculo | La consulta devuelve póliza, clase y ramo del aviso en los datos de la deuda. | PRC_CARGAR_AVISOS_CONSULTA |
| RN-NEW-06 | Forma | directa | integracion | POST-QUERY de SNA recalcula en cada fila SNA_FCHA_PGO y SNA_PRDO con PKG_SINIESTROS.FUN_FCHA_PAGO (impacto de rendimiento). Un error de la función se informa y aborta; si la fecha queda nula también se aborta. Ambos mensajes con tipo 'e' y raise TRUE. | PRC_CARGAR_FECHA_PAGO |
| RN-NEW-07 | Forma | directa | validacion_campo | POST-QUERY de AMS: el código de amparo debe existir en AMPROS_PRDCTO (CGFK$CHK_AMS_AMS_APR_FK); si no existe se informa y se aborta la carga de la fila con FORM_TRIGGER_FAILURE. | PRC_VALIDAR_AMPARO_ENTRADA |
| RN-NEW-08 | Forma | adaptada | calculo | Obtener TAP_TPO_TSA por amparo, ramo, sucursal y compañía; si no existe, asumir 'U' y agregar advertencia 'La Tarifa No Existe'. | PRC_CARGAR_TIPO_TARIFA_AMPARO |
| RN-NEW-12 | Forma | directa | integracion | POST-QUERY de ARR_RET y ARR_VIG resuelve el nombre del arrendatario con PK_TERCEROS.F_NOMBRES(numero, tipo). Código de PK_TERCEROS no visible. | PRC_CARGAR_ARRENDATARIOS_CONSULTA |
| RN-NEW-13 | Forma | directa | calculo | PRE-QUERY de SNA recalcula los sumarios DVA.SUM_SNA_VLOR_AVSDO y SUM_SNA_VLOR_CNSTTDO como suma de AVSOS_SNSTROS por solicitud y fecha de mora; si algún criterio de SNA está lleno advierte que los sumarios no son exactos en consultas restringidas (message, no bloquea). | PRC_CARGAR_AVISOS_CONSULTA |
| RN-051-A | Forma | directa | estado | Botón ARRENDATARIOS: si existe riesgo vigente en RSGOS_VGNTES para la solicitud, póliza, clase y ramo del aviso, se abre WINDOW1 y se consulta el bloque ARR_VIG (arrendatarios vigentes). | PRC_CARGAR_ARRENDATARIOS_CONSULTA |
| RN-051-B | Forma | directa | estado | Sin riesgo vigente (NO_DATA_FOUND) se abre WINDOW2 y se consulta ARR_RET (arrendatarios del último retiro). Un TOO_MANY_ROWS no tiene manejador. | PRC_CARGAR_ARRENDATARIOS_CONSULTA |
| RN-052 | Forma | directa | estado | ARR_RET muestra solo la fila más reciente de RSGOS_RCBOS_NITS (máximo RRN_FCHA_MDFCCION para la misma solicitud, póliza, clase y ramo), ordenada por RRN_TPO_NIT DESC. | PRC_CARGAR_ARRENDATARIOS_CONSULTA |
| RN-053 | Forma | directa | seguridad | ARR_RET y ARR_VIG son de solo consulta: Insert, Update y Delete Allowed = No. | PRC_CARGAR_ARRENDATARIOS_CONSULTA |
| RN-NEW-53 | Forma | adaptada | integracion | Si no se informa dirección del inmueble, se consulta DIRECCIONES con tipo 'E' (estudio) de la solicitud; si no existe se devuelve la advertencia 'No se encontró dirección de estudio'. | PRC_CARGAR_DIRECCION_ESTUDIO |
| RN-074 | Forma | adaptada | integracion | Si la solicitud tiene filas en RSGOS_SGMNTO, el resultado incluye la advertencia 'La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique'; la operación continúa. | PRC_CARGAR_CAMBIOS_ARRENDATARIOS |
| RN-011 | Forma | directa | validacion_campo | Al salir de DVA_NMRO_SLCTUD la solicitud debe ser válida según FU_VALIDA_SOLICITUD; si no, se informa y se aborta (raise TRUE). | PRC_VALIDAR_SOLICITUD |
| RN-012 | Forma | directa | estado | Si la deuda '01' existente ya tiene un aviso con la misma solicitud y fecha de mora, la solicitud es inválida (P_VALIDA := FALSE). El mensaje es 'E' con FALSE, no levanta excepción por sí mismo; el rechazo lo produce el retorno FALSE de la función. | PRC_VALIDAR_SOLICITUD |
| RN-013 | Forma | directa | persistencia | Si la deuda '01' existente no tiene aviso asociado (NO_DATA_FOUND), FU_VALIDA_SOLICITUD borra la cabecera DDAS_VGNTES_ARRNDMNTOS de esa fecha de mora dentro de una validación. No hay COMMIT inmediato; queda en la transacción de la forma. | PRC_ELIMINAR_DEUDA_HUERFANA |
| RN-014 | Forma | directa | estado | La solicitud debe haber sido estudiada: si IBUSCA_ARRENDATARIO no devuelve arrendatario, PRS_*1 queda NULL, P_VALIDA := FALSE y se informa con 'E' y FALSE (no levanta por sí mismo). | PRC_CARGAR_ARRENDATARIO_PRINCIPAL |
| RN-NEW-14 | Forma | directa | integracion | Con solicitud válida y arrendatario hallado, se llama IBUSCA_POLIZA para resolver póliza, clase, ramo y póliza SIMON. Si P_VALIDA ya es FALSE no se ejecutan los pasos de arrendatario ni póliza. | PRC_CARGAR_POLIZA_SOLICITUD |
| RN-015 | Forma | directa | seguridad | La póliza resuelta debe pertenecer a la sucursal y compañía de los parámetros de la forma. Además de validar, la lectura de PLZAS carga TIPO_POLIZA, VIGENCIA_FINAL (POL_FCHA_HSTA_INCIAL), VIGENCIA_INICIAL (POL_FCHA_DSDE_ACTUAL), SNA_POLIZA_SIMON y la vigencia actual. El nombre del parámetro incluye la Ñ. | PRC_CARGAR_DATOS_POLIZA |
| RN-016 | Forma | directa | estado | Póliza individual ('I') cuya vigencia actual termina en o antes de la fecha de mora no admite siniestros (raise TRUE). La rama previa ESTADO NOT IN ('V','P') quedó en NULL con el mensaje comentado, por lo que el estado de la póliza no bloquea. | PRC_VALIDAR_POLIZA_INDIVIDUAL |
| RN-017 | Forma | directa | estado | Póliza individual con póliza SIMON no nula: PKG_OPERACION.FUN_VALIDA_PAGO_PLZA debe devolver distinto de 'N' (primas pagadas); con 'N' se bloquea (raise TRUE). Con SNA_POLIZA_SIMON nula no se valida. Código del paquete no visible. | PRC_VALIDAR_POLIZA_INDIVIDUAL |
| RN-NEW-15 | Forma | directa | integracion | Cualquier excepción al consultar el pago de la póliza individual se convierte en error bloqueante (raise TRUE). | PRC_VALIDAR_POLIZA_INDIVIDUAL |
| RN-NEW-18 | Forma | adaptada | integracion | Si existen filas en DTLLE_DCMNTOS_SNSTRO para la solicitud, el resultado incluye la advertencia 'El contrato ya fue revisado y aprobado'; la operación continúa. | PRC_CARGAR_CAMBIOS_ARRENDATARIOS |
| RN-018 | Forma | directa | calculo | Póliza de desempleo vigente (GGM 29/01/2018): marca POLIZA_DESEMPLEO = 'SI' y MARCA_POLIZA = 'D' e informa (no bloquea). MARCA_POLIZA se copia a SNA_MARCA_POLIZA en el alta. | PRC_CARGAR_MARCAS_DESEMPLEO |
| RN-019 | Forma | adaptada | calculo | Si FUN_TIENE_PERI_CARENCIA devuelve 'S', el resultado marca PRDO_CARENCIA='SI' y agrega la advertencia 'LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA'; continúa. | PRC_CARGAR_MARCAS_DESEMPLEO |
| RN-020-A | Forma | directa | calculo | Marca 23788 (MABO 21/03/2019): el arrendatario de referencia es el de tipo 'P'; si no existe se usa el de tipo 'I'; si tampoco existe (cualquier excepción) tipo y número quedan NULL. POLDESEMPLEO se reinicia a NULL al inicio. | PRC_CARGAR_MARCAS_DESEMPLEO |
| RN-020-B | Forma | adaptada | integracion | Misma regla, con compañía, sección y ramo de desempleo leídos de la configuración del paquete (CNF_DESEMPLEO_COMPANIA, hoy 3; CNF_DESEMPLEO_SECCION, hoy 33; CNF_DESEMPLEO_RAMO, hoy 506). | PRC_CARGAR_MARCAS_DESEMPLEO |
| RN-NEW-19 | Forma | adaptada | validacion_campo | Cualquier excepción no controlada en la validación de la solicitud devuelve error con código de resultado; el detalle (SQLERRM) solo se registra internamente. | PRC_ORQ_CONSULTAR_CABECERA |
| RN-028-A | Forma | directa | estado | Si hay póliza SIMON, F_POLIZA_PROVISORIA(3,37,486,...) no debe devolver 'S': la póliza provisoria no admite siniestro (raise TRUE). Constantes 3/37/486 embebidas. F_POLIZA_PROVISORIA llama SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA; ante cualquier excepción informa y aborta. | PRC_VALIDAR_POLIZA_NO_PROVISORIA |
| RN-028-B | Forma | directa | estado | Si hay póliza SIMON, la marca V_ANUPOL devuelta por F_POLIZA_PROVISORIA no debe ser 'S': la póliza anulada no admite siniestro (raise TRUE). | PRC_VALIDAR_POLIZA_NO_PROVISORIA |
| RN-NEW-29 | Forma | directa | integracion | Error al consultar si la póliza es provisoria se convierte en error bloqueante. | PRC_VALIDAR_POLIZA_NO_PROVISORIA |
| RN-043 | Forma | directa | estado | Anular: no se anula si la suma de valores afianzados de recibos no anulados de conceptos con VPR_ESTDO_CNTA S o R es mayor que 0 (mantis 49429, GGM 12/10/2016). | PRC_VALIDAR_PAGOS_ANULACION |
| RN-NEW-47 | Forma | directa | validacion_campo | Cualquier otro error al consultar los pagos del inquilino detiene la anulación. | PRC_VALIDAR_PAGOS_ANULACION |
| RN-044 | Forma | directa | estado | Anular: no se anula si ya se pagó a la inmobiliaria (Mantis 87936, GGM 10/08/2020). Suma EST_VLOR_CIA en V_ABRESTDCUENTASTT con criterio de consulta 'S' y estado que empieza por 'PAGADO'. | PRC_VALIDAR_PAGOS_ANULACION |
| RN-NEW-48 | Forma | directa | validacion_campo | Un error al consultar pagos a la inmobiliaria detiene la anulación; NO_DATA_FOUND se ignora (inalcanzable con NVL(SUM)). | PRC_VALIDAR_PAGOS_ANULACION |
| RN-232 | Forma | directa | estado | El siniestro debe existir en AVSOS_SNSTROS por solicitud, siniestro, póliza y ramo (no filtra por fecha de mora). | PRC_CARGAR_AVISO_EXISTENTE |
| RN-045 | Forma | directa | estado | Anular: no se anula si el estado del siniestro es '02' (el código asociado a pagos efectuados; su significado vive en CG_REF_CODES). | PRC_VALIDAR_PAGOS_ANULACION |
| RN-046 | Forma | directa | precondicion | El botón ANULAR exige solicitud y fecha de mora cargadas; si no, informa y detiene. | PRC_VALIDAR_ENTRADA_ANULACION |
| RN-048 | Forma | adaptada | seguridad | La anulación no consulta FUN_PERMISO_USUARIO; la autorización queda a cargo de la capa que invoca la API. | PRC_ORQ_ANULAR |
| RN-067 | Forma | adaptada | estado | Si DVA_FCHA_DSCPCION no es nula, rechazar la desocupación con 'El Inmueble Ya Fue Desocupado'. | PRC_VALIDAR_DESOCUPACION |
| RN-068 | Forma | adaptada | seguridad | Si FUN_PERMISO_USUARIO(usuario de entrada,'IDSCPCION') devuelve 'N', rechazar con 'No existe permiso asignados para esta opción'. | PRC_VALIDAR_DESOCUPACION |
| RN-115 | Forma | adaptada | estado | Si la solicitud no tiene fila en RSGOS_VGNTES, el resultado incluye la advertencia 'La solicitud se encuentra retirada.' y se busca el riesgo de recibos a la fecha de mora. | PRC_CARGAR_RIESGO_VIGENTE |
| RN-118 | Forma | directa | precondicion | Si la solicitud no está en el seguro, debe existir en SLCTDES_ESTDIOS (unida a ARRNDTRIOS por número de solicitud). Si no se encuentra se informa error y se aborta. | PRC_CARGAR_ESTUDIO_SOLICITUD |
| RN-NEW-65 | Forma | adaptada | estado | Solicitud estudiada y no ingresada al seguro: tomar póliza, clase y ramo de SLCTDES_ESTDIOS, exigir la dirección del inmueble como parámetro obligatorio y agregar la advertencia 'La Solicitud No esta en el Seguro, pero fue Estudiada'. | PRC_CARGAR_ESTUDIO_SOLICITUD |
| RN-031 | Forma | adaptada | estado | Antes de insertar cualquier registro del aviso (deuda, aviso, amparos, valores), si se detectó doble reporte (R-G1-077/078), rechazar con 'El siniestro esta siendo doblemente reportado'. En la API siempre es alta (no hay modo QUERY). | PRC_RECHAZAR_DOBLE_REPORTE |
| RN-021 | Forma | adaptada | validacion_campo | Si fecha de aviso > SYSDATE se rechaza con 'La Fecha de Aviso no Puede ser Mayor a la Fecha Actual'. | PRC_VALIDAR_FECHA_AVISO |
| RN-NEW-20 | Forma | adaptada | integracion | Al registrar (siempre alta, nunca modo consulta) se ejecuta la verificación VERIFICAR_SIN_ANTERIOR con solicitud y fecha de mora. | PRC_ORQ_VALIDAR_FECHAS_ALTA |
| RN-NEW-21 | Forma | adaptada | estado | Si existe aviso de la solicitud con estado '09' y pago '03', el resultado incluye advertencia con la fecha de aviso máxima; continúa. | PRC_CARGAR_AVISO_OBJETADO |
| RN-NEW-25 | Forma | directa | calculo | Al validar SNA_FCHA_AVSO, si SNA_NMRO_PLZA es nulo se toman póliza, clase y ramo de SLCTDES_ESTDIOS por la solicitud y se copian a DVA_*; sin fila se informa que la solicitud no existe (tipo 'E', FALSE, no bloquea). | PRC_CARGAR_ESTUDIO_SOLICITUD |
| RN-029-A | Forma | directa | estado | Póliza individual (TIPO_POLIZA = 'I'), pagos anticipados (GGM 05/12/2012): el mes de DVA_FCHA_HSTA no puede coincidir con el mes de fin de vigencia (raise TRUE). TIPO_POLIZA y VIGENCIA_FINAL solo se cargan en FU_VALIDA_SOLICITUD (F3); en una consulta están NULL y la regla no aplica. | PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL |
| RN-029-B | Forma | directa | estado | Póliza individual: si el mes de DVA_FCHA_HSTA no coincide con el de fin de vigencia, DVA_FCHA_HSTA no puede ser anterior a VIGENCIA_FINAL (raise TRUE). | PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL |
| RN-NEW-30 | Forma | adaptada | calculo | La fecha de mora anterior (ANT_FCHA_MRA) es la almacenada en DDAS_VGNTES_ARRNDMNTOS antes de la modificación; se usa para detectar cambio de fecha. | PRC_CARGAR_AVISO_EXISTENTE |
| RN-022 | Forma | directa | validacion_campo | La fecha de mora no puede ser anterior a SYSDATE - 180 días (el mensaje dice 6 meses). Raise TRUE. | PRC_VALIDAR_RANGO_FECHA_MORA |
| RN-023 | Forma | directa | validacion_campo | La fecha de mora no puede ser posterior a la fecha de aviso (raise TRUE). Si no lo es, se invoca VERIFICAR_SIN_ANTERIOR. Cualquier excepción del trigger se informa con SQLERRM y aborta. | PRC_VALIDAR_RANGO_FECHA_MORA |
| RN-024 | Forma | directa | validacion_campo | La fecha de mora no puede ser anterior a la fecha de ingreso al seguro (Mantis 5151, GGM 20/02/2012). FUN_FCHA_INGRSO se invoca con solicitud, :SNA.SNA_NMRO_PLZA, :DVA_CLSE_PLZA, :PARAMETER.P_CODIGO_RAMO y amparo '01'. Código de FUN_FCHA_INGRSO no visible. Raise TRUE. | PRC_VALIDAR_RANGO_FECHA_MORA |
| RN-025 | Forma | directa | estado | No puede existir ya un aviso con la misma solicitud y fecha de mora (raise TRUE). | PRC_VALIDAR_MORA_UNICA |
| RN-026 | Forma | adaptada | estado | Si la fecha de mora <= última mora de siniestros con amparo '01' de la solicitud, rechazar con 'Existe un siniestro con fecha de mora mas reciente <fecha>. No se puede grabar este siniestro.' y deshacer la transacción. | PRC_VALIDAR_MORA_UNICA |
| RN-027-A | Forma | adaptada | estado | Si PR_VALIDA_PAGO_ANTERIOR = 'S' rechazar con 'El rango de la fecha ya ha sido pagado en otro siniestro' y deshacer la transacción. | PRC_VALIDAR_PAGO_ANTERIOR |
| RN-027-B | Forma | directa | calculo | PR_VALIDA_PAGO_ANTERIOR recorre liquidaciones con estado '03' de la solicitud con fecha de mora anterior a la dada y origen de valor no en ('V','E','N','A','R'), ordenadas por LQT_FCHA_DSDE. Si la fecha cae en el rango [DSDE,HSTA] devuelve 'S', salvo que el valor sea menor o igual a 0 (entonces 'N'). Cada coincidencia posterior sobrescribe la anterior, por lo que solo cuenta la última. | PRC_VALIDAR_PAGO_ANTERIOR |
| RN-268 | Forma | adaptada | estado | Si la mora cambió al actualizar, el resultado incluye advertencia 'VA A ACTUALIZAR LA FECHA DE MORA'. | PRC_ACTUALIZAR_DEUDA_MORA |
| RN-NEW-33 | Forma | adaptada | estado | Si existe aviso con la misma fecha de mora (trunc) y el concepto no es de recuperación, el resultado indica '1.Existe un siniestro con la misma fecha de mora.'; SNSTRO_DOBLE='N' al inicio. | PRC_VERIFICAR_MISMA_MORA |
| RN-NEW-34 | Forma | directa | validacion_campo | Un concepto distinto de siniestro (VPR_ESTDO_CNTA != 'S', recuperación) no puede ingresarse con valor avisado en cero (raise TRUE). | PRC_VERIFICAR_MISMA_MORA |
| RN-NEW-35 | Forma | adaptada | estado | Si existe aviso de la solicitud con mora = ADD_MONTHS(mora,-1), estado no en ('04','06') y MAX(VSN_PRDOS) del amparo '01' con VPR_TPO_VLOR='S' > 1, marcar doble reporte (SNSTRO_DOBLE='S') y devolver 'El siniestro está siendo doblemente reportado.'; errores de consulta deshacen la transacción. | PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR |
| RN-NEW-36 | Forma | adaptada | estado | Si existe liquidación '03' de otra mora, concepto 'S', origen no en ('N','E'), amparo '01', y la mora cae en su rango, marcar doble reporte y rechazar con 'El siniestro está siendo doblemente reportado.' deshaciendo la transacción. | PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO |
| RN-032 | Forma | directa | validacion_campo | No se crea un aviso cuando el valor avisado y el constituido son ambos cero. | PRC_VALIDAR_VALORES_AVISO |
| RN-038 | Forma | directa | estado | Un aviso SNA no se borra si tiene amparos hijos (AMS_CDGO_AMPRO con valor). | PRC_ORQ_ANULAR |
| RN-039 | Forma | directa | estado | Un amparo AMS no se borra si tiene conceptos hijos (VSN_CNCPTO_VLOR con valor). | PRC_ORQ_ANULAR |
| RN-040 | Forma | directa | estado | La deuda DVA no se borra si hay aviso. El trigger evalúa :SNA.SNA_CAUSA_SNSTRO (no un ítem de amparos) y el mensaje habla de amparos. | PRC_ORQ_ANULAR |
| RN-042-A | Forma | directa | estado | Al borrar un registro SNA (tecla de borrado) se verifica la integridad referencial con CGRI$CHK_AVSOS_SNSTROS(TRUE, siniestro, ramo); luego se suma y se hace delete_record. | PRC_ORQ_ANULAR |
| RN-042-B | Forma | directa | estado | Al borrar una deuda DVA se verifica CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(TRUE, solicitud, fecha de mora) antes de delete_record. | PRC_ORQ_ANULAR |
| RN-042-C | Forma | directa | seguridad | El bloque DVA tiene Delete Allowed = No, por lo que no se permite borrar deudas por pantalla. | PRC_ORQ_ANULAR |
| RN-250 | Forma | adaptada | estado | Validar que el ramo del aviso exista; si no, rechazar con 'Este Ramo no Existe' (en la forma lo detecta ORA-02291 SNA_RMO_FK). | PRC_MAPEAR_FK_AVISO_HIJOS_2 |
| RN-252-A | Forma | adaptada | estado | No se anula/borra el aviso si existen siniestros Altra (SAL_SNA_FK); devolver 'No puede Borrar Avisos Siniestros mientras existan Siniestros Altra'. | PRC_MAPEAR_FK_AVISO_HIJOS_1 |
| RN-252-B | Forma | adaptada | estado | No se borra el aviso si existen pagos efectuados (PES_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Pagos Efectuados Siniestros'. | PRC_MAPEAR_FK_AVISO_HIJOS_1 |
| RN-252-C | Forma | adaptada | estado | No se borra el aviso si existen objeciones (OBS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Objeciones Siniestros'. | PRC_MAPEAR_FK_AVISO_HIJOS_1 |
| RN-252-D | Forma | adaptada | estado | No se borra el aviso si existen liquidaciones (LQS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Liquidaciones Siniestros'. | PRC_MAPEAR_FK_AVISO_HIJOS_1 |
| RN-252-E | Forma | adaptada | estado | No se borra el aviso si existen contratos por devolver (CND_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Contratos por Devolver'. | PRC_MAPEAR_FK_AVISO_HIJOS_1 |
| RN-252-F | Forma | adaptada | estado | No se borra el aviso si existen amparos (AMS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Amparos Siniestros'. | PRC_MAPEAR_FK_AVISO_HIJOS_2 |
| RN-252-G | Forma | adaptada | estado | No se borra el aviso si existen ajustes (AJS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Ajustes Siniestros'. | PRC_MAPEAR_FK_AVISO_HIJOS_2 |
| RN-254-A | Forma | adaptada | estado | Si ya existe aviso para el mismo siniestro y ramo (SNA_PK), rechazar con 'Existe un Registro para el mismo Siniestro y Ramo'. | PRC_MAPEAR_PK_DUPLICADA |
| RN-254-B | Forma | adaptada | estado | Si ya existe el amparo para el mismo siniestro (AMS_PK), rechazar con 'Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro'. | PRC_MAPEAR_PK_DUPLICADA |
| RN-254-C | Forma | adaptada | estado | Si ya existe el valor del concepto para el amparo, ramo y siniestro (VSN_PK), rechazar con 'Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto'; V_ERROR='S' pasa a código de resultado. | PRC_MAPEAR_PK_DUPLICADA |
| RN-256-A | Forma | adaptada | estado | Violación de PK no conocida o de check (ORA-02290) devuelve error con código de resultado; el texto del servidor solo se registra internamente. | PRC_MAPEAR_PK_DUPLICADA |
| RN-256-B | Forma | adaptada | estado | Errores ORA-20000..20999 de las rutinas invocadas se propagan como error de negocio con su primer mensaje. | PRC_MAPEAR_ERROR_USUARIO_BD |
| RN-262-A | Forma | adaptada | validacion_campo | Causa inexistente para el ramo: 'Esta Causa no Existe para el Ramo'. | PRC_VALIDAR_CAUSA |
| RN-262-B | Forma | directa | validacion_campo | La rutina de FK del generador busca la causa por código y ramo en CAUSAS_SNSTRO y llena DSP_CAS_DSCRPCION; si no la encuentra bloquea (E, TRUE). Un NO_DATA_FOUND nunca sale de esta rutina porque ya se maneja con el cursor. | PRC_VALIDAR_CAUSA |
| RN-236 | Forma | adaptada | validacion_campo | Si la solicitud no tiene seguro y está estudiada (hoy GLOBAL.DIRECCION='S'), la dirección del inmueble es parámetro obligatorio; si falta, rechazar con 'La dirección del inmueble no ha sido ingresada.'. | PRC_VALIDAR_DIRECCION_INMUEBLE |
| RN-069 | Forma | directa | precondicion | Los amparos 02, 03, 04 y 05 exigen inmueble desocupado. Además, al validarlos GLOBAL.ADICIONALES pasa a 'S'. Después se llama PR_TIPO_DE_PRIMA. | PRC_VALIDAR_AMPARO_ADICIONAL |
| RN-081 | Forma | directa | validacion_campo | Al validar AMS_CDGO_AMPRO, si la descripcion del amparo (DSP_APR_DSCRPCION) no fue traida por la LOV, se valida que el amparo exista invocando CGFK$CHK_AMS_AMS_APR_FK; NO_DATA_FOUND levanta error. Otras excepciones van a CGTE$OTHER_EXCEPTIONS. | PRC_VALIDAR_AMPARO_ENTRADA |
| RN-263-A | Forma | directa | validacion_campo | CGFK$CHK_AMS_AMS_APR_FK rechaza los amparos '02' y '03' como no vigentes para generar siniestro. Solo se ejecuta desde WVI cuando DSP_APR_DSCRPCION esta vacio y desde POST-QUERY, por lo que un '02'/'03' elegido por LOV no pasa por este rechazo en WVI (asimetria inferida del flujo). Dentro de la unidad el mensaje usa MOSTRAR_MENSAJE con raise TRUE. | PRC_VALIDAR_AMPARO_ENTRADA |
| RN-263-B | Forma | directa | validacion_campo | Para amparos distintos de '02'/'03' se busca el amparo en AMPROS_PRDCTO por codigo de amparo, ramo del amparo y APR_ESTDO_AMPRO = 'V' (vigente). Si existe se cargan DSP_APR_TPO_AMPRO, DSP_APR_DSCRPCION y TPO_AMPRO; si no existe se limpia AMS_CDGO_AMPRO y se levanta error. Nota: la tabla de estados vigentes 'V' filtra, a diferencia de la LOV (H-25). | PRC_VALIDAR_AMPARO_ENTRADA |
| RN-082 | Forma | adaptada | estado | Un amparo es adicional si su código está en '02'..'05'; el paquete lo deduce del amparo recibido (no existe GLOBAL.ADICIONALES) y omite la carga automática de riesgos. | FUN_ES_AMPARO_ADICIONAL |
| RN-107-A | Forma | adaptada | integracion | No se borra el amparo si existen valores de siniestro (VSN_AMS_FK); mensaje 'No Puede borrar Amparos Siniestros mientras existan Valores Siniestros'. | PRC_MAPEAR_FK_AMPARO_HIJOS |
| RN-107-B | Forma | adaptada | integracion | No se borra el amparo si existen valores pagos efectuados (VPE_AMS_FK). | PRC_MAPEAR_FK_AMPARO_HIJOS |
| RN-107-C | Forma | adaptada | integracion | No se borra el amparo si existen valores deudas (VLD_AMS_FK). | PRC_MAPEAR_FK_AMPARO_HIJOS |
| RN-107-D | Forma | adaptada | integracion | No se borra el amparo si existen valores ajustados (VAJ_AMS_FK). | PRC_MAPEAR_FK_AMPARO_HIJOS |
| RN-121 | Forma | directa | validacion_campo | El concepto digitado debe existir en VLRES_PRDCTO para el ramo. Si existe, se cargan su descripción (DSP_DSCRPCION), VPR_VLOR_BSE y VPR_TPO_VLOR. Si no existe se informa error y se aborta. Cualquier otra excepción se delega en CGTE$OTHER_EXCEPTIONS. | PRC_VALIDAR_CONCEPTO_PRODUCTO |
| RN-122 | Forma | adaptada | validacion_campo | Para conceptos de siniestro (VPR_TPO_VLOR='S') los valores avisado y constituido los calcula el paquete y se ignoran si el llamador los informa; para 'R' y 'D' se reciben como parámetro. | PRC_VALIDAR_CONCEPTO_PRODUCTO |
| RN-123 | Forma | directa | validacion_campo | Un concepto de un amparo no puede estar registrado en otro aviso de la misma solicitud y fecha de mora. Se recorren los avisos con SNA_NMRO_ITEM = DVA_NMRO_SLCTUD, SNA_FCHA_SNSTRO = DVA_FCHA_MRA y SNA_ESTDO_SNSTRO NOT IN ('03','04','06') y se busca el concepto (mismo amparo y ramo) en VLRES_SNSTROS. Si existe se informa error y se aborta. Los significados de los estados '03', '04' y '06' no son visibles en el .fmt (dominio ESTADO_SINIESTRO). | PRC_VALIDAR_CONCEPTO_NO_REGISTRADO |
| RN-134 | Forma | directa | validacion_campo | Se busca la fecha de aumento del valor asegurado en RSGOS_VGNTES_AMPRO del amparo '01' (RVA_FCHA_DSDE_ACTUAL). Cualquier error (incluido no encontrarla o varias filas) se informa y aborta. | PRC_CARGAR_FECHA_AUMENTO_RIESGO |
| RN-078-A | Forma | adaptada | precondicion | Para registrar manualmente el valor de recuperación debe existir valor avisado del amparo básico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01'); si no, rechazar con 'El Siniestro No Tiene el Valor Avisado para el Amparo Basico' y conservar los días previos. | PRC_VALIDAR_DESFASE_MANUAL |
| RN-083 | Forma | directa | validacion_campo | Al validar el concepto VSN, si la poliza no es SIMON (cuenta de PLZAS con NVL(POL_POLIZA_SIMON,0) = 0 devuelve 0 filas) y el concepto es de recuperacion (VPR_ESTDO_CNTA = 'R'), se rechaza. Nota (gotcha 2): EXISTE solo se asigna dentro del IF EXISTE_P = 0. | PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA |
| RN-084 | Forma | directa | validacion_campo | Poliza de desempleo (MARCA_POLIZA = 'D') no admite conceptos de recuperacion. EXISTE se asigna solo cuando EXISTE_P = 0, por lo que en la practica el bloqueo aplica unicamente a polizas sin SIMON; si EXISTE queda NULL el chequeo nunca dispara (gotchas 2 y 3 de F11). | PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA |
| RN-NEW-88 | Forma | adaptada | integracion | En captura manual de conceptos se describe el concepto y se ejecutan PR_BUSCA_CONCEPTO_SNSTRO y PR_VALIDA_CONCEPTO; en la carga automática se omiten. | PRC_ORQ_CARGAR_CONCEPTOS_ALTA |
| RN-NEW-90 | Forma | adaptada | validacion_campo | El concepto debe estar permitido para el ramo y amparo (VLRES_AMPRO_PRDCTO), distinto de su concepto base; si la solicitud no está retirada solo se aceptan conceptos con VPR_ESTDO_CNTA 'R'. | PRC_VALIDAR_CONCEPTO_PRODUCTO |
| RN-086 | Forma | adaptada | validacion_campo | Si el canon '01' se informa con períodos distintos de 2 y 0, sin cambio de fecha de mora, retiro y sin marca 'A', el resultado incluye la advertencia 'No puede cambiar los períodos. El sistema ha detectado un retiro del seguro.'; con RETIRO='N' y marca 'A' no hace nada. | PRC_VALIDAR_PERIODOS_CONCEPTO |
| RN-088 | Forma | directa | validacion_campo | Para conceptos cuyo estado de cuenta es 'S' (VLRES_PRDCTO.VPR_ESTDO_CNTA), VSN_FCHA_DSDE debe ser igual a la fecha de mora. | PRC_VALIDAR_FECHAS_CONCEPTO |
| RN-089 | Forma | directa | validacion_campo | Para los demas conceptos (estado de cuenta distinto de 'S'), VSN_FCHA_DSDE no puede ser futura. | PRC_VALIDAR_FECHAS_CONCEPTO |
| RN-090 | Forma | directa | validacion_campo | Conceptos con estado de cuenta 'S': VSN_FCHA_HSTA no puede superar la fecha de mora mas los periodos menos un dia. | PRC_VALIDAR_FECHAS_CONCEPTO |
| RN-091-A | Forma | directa | validacion_campo | Otros conceptos: VSN_FCHA_HSTA no puede ser futura. | PRC_VALIDAR_FECHAS_CONCEPTO |
| RN-091-B | Forma | directa | validacion_campo | En todos los conceptos, VSN_FCHA_HSTA no puede ser menor que VSN_FCHA_DSDE. | PRC_VALIDAR_FECHAS_CONCEPTO |
| RN-172 | Forma | directa | precondicion | Un concepto de siniestro (VPR_TPO_VLOR = 'S') cuyo valor avisado mensual supera al constituido, en aviso normal (SNA_DSCRPCION_ESTDO NULL), exige que tenga concepto de recuperacion mensual base (VPR_VLOR_BSE). Si no lo tiene, aborta. La regla vive en POST-UPDATE; el doc la ubica tambien en POST-INSERT, donde el codigo de la rama inicial no se pudo leer completo. | PRC_VALIDAR_RECUPERACION_MENSUAL_BASE |
| RN-181 | Forma | directa | estado | No se puede borrar un concepto de un siniestro objetado (cuenta de AVSOS_SNSTROS con SNA_ESTDO_PGO = '03' para el item y la fecha de siniestro). El mensaje cambia si ademas el concepto existe en un recibo de caja. | PRC_VALIDAR_BORRADO_CONCEPTO |
| RN-182 | Forma | directa | estado | Si el siniestro no esta objetado y el concepto existe en un recibo de caja con estado 'I', 'M' o 'T' (ESTADO_CTA_RCBOS por solicitud y fecha de siniestro, unido por PRDCTO_RCDO y VLRES_PRDCTO), no se puede borrar. El filtro por VPR_ESTDO_CNTA = 'S' esta comentado. Se evalua en la rama sin objecion; el mensaje levanta FORM_TRIGGER_FAILURE (raise TRUE). | PRC_VALIDAR_BORRADO_CONCEPTO |
| RN-140 | Forma | directa | validacion_campo | En pólizas SIMON el día de la fecha de mora debe coincidir con el día de inicio de vigencia inicial de la póliza (POL_FCHA_DSDE_INCIAL). Como el mensaje se levanta con TRUE, el CLEAR_FORM posterior es inalcanzable. | PRC_VALIDAR_COHERENCIA_FECHAS |
| RN-141 | Forma | directa | validacion_campo | Cualquier error al consultar la póliza (incluido NO_DATA_FOUND) detiene el guardado con FORM_TRIGGER_FAILURE. | PRC_VALIDAR_COHERENCIA_FECHAS |
| RN-146 | Forma | adaptada | validacion_campo | La fecha de aviso del aviso (SNA_FCHA_AVSO) debe ser igual a la fecha de aviso recibida; si no, rechazar con 'La fecha de aviso siniestro es diferente a la fecha de aviso'. | PRC_VALIDAR_COHERENCIA_FECHAS |
| RN-147 | Forma | directa | validacion_campo | Mantis 68851 (GGM 19/10/2018): si el siniestro tiene conceptos con VPR_ESTDO_CNTA='S', GLOBAL.VLDO='N' y la póliza es individual, MIN(LQT_FCHA_DSDE) de la liquidación debe ser igual a la fecha de mora. NO_DATA_FOUND deja V_FECHA_DESDE nulo y no bloquea. | PRC_VALIDAR_FECHA_DESDE_LIQUIDACION |
| RN-NEW-09 | Forma | directa | calculo | POST-QUERY de VSN: con períodos mayores a cero, el valor mensual avisado y constituido es el valor total dividido por VSN_PRDOS. Guarda además los valores previos en AMS.SVE_VSN_*. | PRC_CARGAR_CONCEPTOS_CONSULTA |
| RN-NEW-10 | Forma | directa | calculo | POST-QUERY de VSN: para conceptos de recuperación (VPR_TPO_VLOR = 'R') el valor constituido mostrado es el total sin dividir por períodos. | PRC_CARGAR_CONCEPTOS_CONSULTA |
| RN-NEW-11 | Forma | directa | integracion | POST-QUERY de VSN invoca BUSCAR_ASEGURADO (documentada en F10) para completar DRV_ASGRDO. PR_DESCRIBE_CONCEPTO está comentada. | PRC_CARGAR_CONCEPTOS_CONSULTA |
| RN-NEW-16 | Forma | adaptada | calculo | Los datos de la persona de la póliza y de póliza, clase y ramo resueltos se devuelven como salida y se usan para el aviso (SNA_*). | PRC_CARGAR_POLIZA_SOLICITUD |
| RN-NEW-17 | Forma | adaptada | calculo | Misma regla, con la clase de póliza y el ramo leídos de la configuración del paquete (CNF_CLASE_POLIZA, hoy '00'; CNF_RAMO, hoy '12') y no escritos en el cuerpo. | PRC_CARGAR_POLIZA_SOLICITUD |
| RN-NEW-22 | Forma | directa | calculo | Fecha de pago y período (pagos anticipados, GGM 13/03/2012): SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(póliza, clase, ramo, OUT PRDO) y SNA_PRDO := PRDO. Una excepción de la función se informa y aborta (tipo 'e', raise TRUE). La versión anterior FU_BUSCAR_FCHA_PGO está comentada. | PRC_CARGAR_FECHA_PAGO |
| RN-NEW-23 | Forma | directa | calculo | Con GLOBAL.ADICIONALES = 'N' se calcula el rango de cobro: DVA_FCHA_HSTA = último día del mes de la fecha de aviso; DVA_FCHA_DSDE = primer día del mes anterior (HSTA - 31 días, retrocediendo al día 1). Si DVA_FCHA_MRA es nula se propone DVA_FCHA_MRA = DVA_FCHA_DSDE. Ejemplo: aviso 15/03 -> HSTA 31/03, DSDE 01/02. | PRC_CALCULAR_RANGO_COBRO |
| RN-NEW-24 | Forma | adaptada | calculo | Si el amparo es adicional ('02'..'05'), fecha de mora = fecha de aviso y SNA_FCHA_AVSO = fecha de aviso; sin navegación de cursor. | PRC_CALCULAR_RANGO_COBRO |
| RN-030 | Forma | directa | calculo | Si SNA_FCHA_PGO queda nula tras FUN_FCHA_PAGO se limpian DRV_FCHA_AVISO, DVA_FCHA_MRA, SNA_FCHA_PGO y SNA_PRDO y se aborta (raise TRUE). El texto del mensaje concatena SQLERRM. | PRC_CARGAR_FECHA_PAGO |
| RN-NEW-26 | Forma | adaptada | integracion | Al registrar un aviso nuevo, el paquete ejecuta una sola vez la carga automática de riesgos vigentes (PR_BUSCAR_RSGOS_VGNTES, F10). | PRC_ORQ_CARGAR_CONCEPTOS_ALTA |
| RN-NEW-27 | Forma | directa | calculo | Reconciliación de póliza tras cesión (SPPC 19/01/2008): si la póliza de RSGOS_VGNTES por solicitud difiere de DVA_NMRO_PLZA se reemplazan DVA_NMRO_PLZA y SNA_NMRO_PLZA por la de RSGOS_VGNTES. El SELECT INTO sin filtro adicional puede producir TOO_MANY_ROWS (no controlado). Sin fila no hace nada. | PRC_RECONCILIAR_POLIZA_CESION |
| RN-NEW-28 | Forma | directa | calculo | Se obtiene SNA_POLIZA_SIMON desde PLZAS por el número de póliza resuelto (V_POLIZA); sin fila no hace nada. | PRC_RECONCILIAR_POLIZA_CESION |
| RN-NEW-31 | Forma | adaptada | integracion | Al registrar un aviso nuevo, tras validar la fecha de mora se ejecuta la carga automática de riesgos sin sumar (SUMAR='N'). | PRC_ORQ_CARGAR_CONCEPTOS_ALTA |
| RN-NEW-32 | Forma | adaptada | integracion | Si la fecha de mora recibida difiere de la almacenada, ejecutar PR_BUSCAR_RSGOS_VGNTES_DIF_MRA sin sumar. | PRC_ORQ_CARGAR_CONCEPTOS_ALTA |
| RN-033 | Forma | directa | calculo | El número de siniestro se asigna por ramo con la función de numeración f_nmrcion_snstros. Si falla, se informa el error del consecutivo y se detiene. | PRC_ASIGNAR_CONSECUTIVO |
| RN-034 | Forma | directa | calculo | La causa del siniestro toma el valor por defecto '01' si viene nula. | PRC_VALIDAR_CAUSA |
| RN-035-A | Forma | directa | estado | Estados y tipo de cobranza iniciales del aviso nuevo. | PRC_PREPARAR_DATOS_AVISO |
| RN-035-B | Forma | directa | calculo | Valores pagado, gastos y salvamento/recobro inician en cero. | PRC_PREPARAR_DATOS_AVISO |
| RN-036 | Forma | directa | calculo | Marca de aumento de valor asegurado: SNA_DSCRPCION_ESTDO se pone 'A' si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos entre sí y distintos de cero; si no, queda NULL. | PRC_MARCAR_AVISO_AUMENTO |
| RN-037-A | Forma | directa | calculo | Póliza de desempleo (GGM 29/01/2018): SNA_MARCA_POLIZA copia :MARCA_POLIZA. Se consulta la fecha del último siniestro de desempleo de la solicitud. | PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO |
| RN-037-B | Forma | directa | calculo | SNA_MARCA_OPERA_SNSTRO = 'S' solo si la póliza es de desempleo, el período de carencia es 'SI' y no hay siniestro de desempleo previo o han pasado más de 6 meses (redondeados) entre la fecha de aviso y el previo. En cualquier otro caso 'N'. | PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO |
| RN-NEW-41 | Forma | directa | calculo | El aviso hereda la solicitud, la fecha de siniestro (fecha de mora) y la fecha de estado (fecha de aviso) de DVA/SNA. | PRC_PREPARAR_DATOS_AVISO |
| RN-NEW-42 | Forma | directa | calculo | Si la deuda tiene póliza, el aviso hereda número, clase y ramo de la póliza de DVA al insertar. | PRC_PREPARAR_DATOS_AVISO |
| RN-NEW-43 | Forma | directa | integracion | El número de certificado del aviso se obtiene con BUSCAR_CERTIFICADO(póliza, clase, ramo, OUT certificado). Código fuente no visible. | PRC_PREPARAR_AUDITORIA_AVISO |
| RN-NEW-44 | Forma | adaptada | auditoria | Auditoría del alta: SNA_USRIO = usuario recibido como parámetro de entrada (p_usuario), SNA_FCHA_MDFCCION = SYSDATE, fecha de último pago NULL. | PRC_PREPARAR_AUDITORIA_AVISO |
| RN-NEW-45 | Forma | directa | calculo | Al alta, el tipo e identificación del cobrador del aviso quedan en NULL. | PRC_PREPARAR_DATOS_AVISO |
| RN-269-A | Forma | directa | estado | Valores por defecto al insertar DVA: fecha de desocupación, último pago y cartas 1 y 2 en NULL; DVA_RPRTDO_CBRNZA = 'N'. | PRC_PREPARAR_DATOS_DEUDA |
| RN-269-B | Forma | adaptada | auditoria | Auditoría del alta de la deuda: DVA_USRIO = usuario recibido como parámetro de entrada; DVA_FCHA_MDFCCION = SYSDATE. | PRC_PREPARAR_DATOS_DEUDA |
| RN-100 | Forma | directa | validacion_campo | Al insertar el amparo, el bloque AMS hereda siempre la clave del aviso padre SNA: ramo, item, fecha de mora (= SNA_FCHA_SNSTRO), numero de siniestro y certificado, sobrescribiendo lo digitado. | PRC_PREPARAR_DATOS_AMPARO |
| RN-101 | Forma | directa | calculo | Si el amparo no tiene causa digitada, se usa la causa del aviso padre. | PRC_PREPARAR_DATOS_AMPARO |
| RN-102-A | Forma | directa | estado | Estado inicial del amparo en el alta: valor pagado 0 y estado '02'. | PRC_PREPARAR_DATOS_AMPARO |
| RN-102-B | Forma | adaptada | auditoria | AMS_USRIO = usuario recibido como parámetro de entrada; AMS_FCHA_MDFCCION = SYSDATE si viene nula. | PRC_PREPARAR_DATOS_AMPARO |
| RN-110 | Forma | adaptada | precondicion | La carga automática de riesgos, amparo básico y conceptos solo se ejecuta si el amparo recibido no es adicional ('02'..'05'); con amparo adicional no se carga nada. | PRC_ORQ_CARGAR_CONCEPTOS_ALTA |
| RN-NEW-62 | Forma | adaptada | estado | La carga automática se ejecuta en modo generación: sin validar VSN_CNCPTO_VLOR ni valor avisado, tratando la solicitud como retirada y con los acumulados de sumarios de la deuda en cero. | PRC_INICIALIZAR_CONTEXTO |
| RN-111 | Forma | directa | calculo | Si existe riesgo vigente y la fecha de mora es mayor o igual al inicio de la vigencia actual, el amparo básico y los conceptos se cargan desde el riesgo vigente por GLOBAL.PERIODOS períodos (por defecto 2). | PRC_RESOLVER_CARGA_VIGENTE |
| RN-112 | Forma | directa | calculo | Si el riesgo vigente no tiene amparo básico a la fecha de mora (ENCONTRO = 'NO'), se marca el aviso como aumento (SNA_DSCRPCION_ESTDO = 'A') y se calcula el primer día del mes siguiente a la mora (mora + 31 días, menos el día del mes, más 1). Si hay riesgo de recibos a la fecha de mora, el siniestro se parte en GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente más 1 período de recibos desde la mora, y AMBOS = 'S'. Si no hay recibo, no se carga nada adicional. | PRC_RESOLVER_CARGA_VIGENTE |
| RN-113-A | Forma | directa | calculo | Mora anterior a la vigencia actual, con riesgo de recibos a la fecha de mora y primer día del mes siguiente dentro del riesgo vigente: modo mixto. Se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente, 1 período de recibos desde la mora, AMBOS = 'S' y SNA_DSCRPCION_ESTDO = 'A'. | PRC_RESOLVER_CARGA_VIGENTE |
| RN-113-B | Forma | directa | calculo | Mora anterior a la vigencia actual, con recibo a la fecha de mora y el mes siguiente fuera del riesgo vigente: todos los GLOBAL.PERIODOS períodos se toman de recibos desde la mora. | PRC_RESOLVER_CARGA_VIGENTE |
| RN-114 | Forma | directa | calculo | Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el primer día del mes siguiente dentro del riesgo vigente: se interpreta como retiro. Se fija GLOBAL.CAMBIO_FECHA = 'N' y GLOBAL.RETIRO = 'S' y solo se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente (no se carga el mes de la mora). Hallazgo: el período reducido no incluye el mes de la mora. | PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO |
| RN-NEW-63 | Forma | directa | calculo | Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el mes siguiente tampoco en el riesgo vigente: se busca recibo a la fecha del mes siguiente (FCHA_SIGUIENTE) y, si existe, se cargan GLOBAL.PERIODOS - 1 períodos de recibos desde esa fecha (no se carga el mes de la mora). | PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO |
| RN-NEW-64 | Forma | directa | estado | Si ni la mora ni el mes siguiente están en riesgos vigentes o recibos, se toman póliza, clase y ramo del riesgo vigente (RVI_*) y se invoca BUSCA_ESTUDIO para verificar que la solicitud haya sido estudiada. El cursor C_SRSGOS_RCBOS abierto con FCHA_SIGUIENTE no se cierra. | PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO |
| RN-116-A | Forma | directa | validacion_campo | Para una solicitud retirada con riesgo de recibos, la fecha de retiro es REN_FCHA_NVDAD de la novedad tipo '02' del amparo '01' para el certificado del recibo. Si no existe se informa error y se aborta (FORM_TRIGGER_FAILURE). | PRC_CARGAR_FECHA_RETIRO |
| RN-116-B | Forma | directa | validacion_campo | Cualquier otro error al consultar la fecha de retiro se informa con mensaje genérico de error y aborta (tipo 'e' minúscula, raise TRUE). | PRC_CARGAR_FECHA_RETIRO |
| RN-117-A | Forma | adaptada | calculo | En el retiro, períodos = TRAER_PERIODOS(fecha retiro); el paquete fija internamente CAMBIO_FECHA='N' y RETIRO='S'. Si períodos = 1 se cargan los conceptos desde recibos a la fecha de mora. | PRC_RESOLVER_CARGA_RETIRO |
| RN-117-B | Forma | adaptada | calculo | Retiro con más de un período: conceptos en recuperación (RETIRADA='R', PERIODOS=2), VSN_PRDOS=2, VALOR_DESFASE=(constituido/NUM_PERIODOS)*PERIODOS; para concepto '01' DVA_VLOR_DSFSE y DVA_DIAS_DSFSE=PERIODOS*30 y activa la recuperación; VALOR_DESFASE se suma a avisado de amparo, aviso y sumario. | PRC_RESOLVER_CARGA_RETIRO |
| RN-119 | Forma | directa | calculo | Si la fecha de mora es menor al inicio del primer período calculado (DRV_FCHA_DSDE1) y no es modo mixto, la mora se ajusta al inicio del período. El IF queda dentro de IF GLOBAL.ADICIONALES = 'N'. | PRC_AJUSTAR_MORA_A_PERIODO |
| RN-NEW-66 | Forma | directa | integracion | Al terminar la carga, si IBUSCA_POLIZA devolvió resultado (V_RESUL), se invoca UP_VLDAR_RGSTRO_SNSTRO. La llamada está fuera del IF GLOBAL.ADICIONALES = 'N', por lo que también se ejecuta con amparos adicionales. | PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL |
| RN-120-A | Forma | directa | calculo | Cálculo del período 1 de cada concepto cargado desde el riesgo vigente: DRV_FCHA_DSDE1 = fecha desde, DRV_FCHA_HSTA1 = ADD_MONTHS(desde, P_PRDOS) - 1, DRV_DIAS1 = P_PRDOS * 30, DRV_VLOR1 = DRV_VLOR_CNSTTDO. El período 2 queda vacío (DRV_FCHA_DSDE2/HSTA2 = NULL, DRV_DIAS2 = 0, DRV_VLOR2 = 0). El período 2 se llena en las cargas desde recibos (ver RIESGO_PERIODO_ANTERIOR) con los acumulados. | PRC_CARGAR_PERIODO_VIGENTE |
| RN-120-B | Forma | directa | calculo | Período 2 y acumulados cuando el concepto ya existe en el registro VSN (carga desde recibos, modo mixto): el valor mensual se promedia ponderando por períodos ((RAV_VLOR*P_PRDOS + DRV_VLOR_*·VSN_PRDOS) / (VSN_PRDOS + P_PRDOS)), VSN_PRDOS se incrementa en P_PRDOS, VSN_VLOR_* se suma RAV_VLOR*P_PRDOS, DRV_FCHA_DSDE2 = FCHA_DSDE, DRV_FCHA_HSTA2 = ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1, DRV_DIAS2 = P_PRDOS*30, DRV_VLOR2 = RAV_VLOR. Si el concepto del registro es otro, se avanza con NEXT_RECORD hasta un registro con VSN_CNCPTO_VLOR nulo y se llena el nuevo concepto allí. Detalle tomado de la documentación; el fuente RIESGO_PERIODO_ANTERIOR está en las líneas indicadas. | PRC_CARGAR_PERIODO_RECIBOS |
| RN-NEW-67 | Forma | directa | calculo | Amparo básico del riesgo vigente: se lee RSGOS_VGNTES_AMPRO unido a AMPROS_PRDCTO con APR_TPO_AMPRO = 'B' y RVA_FCHA_DSDE_ACTUAL <= fecha de cálculo (con TRUNC). Se carga en memoria el amparo (AMS_CDGO_AMPRO, AMS_RAM_CDGO, DSP_APR_DSCRPCION), y SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO = RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS (más sus copias SVE_* y SUM_*). También se asignan póliza, clase y ramo del riesgo vigente a DVA y SNA. Si no hay amparo básico a esa fecha ENCONTRO = 'NO'. | PRC_CARGAR_PERIODO_VIGENTE |
| RN-NEW-68 | Forma | directa | calculo | Valores por defecto del aviso y amparo cargados automáticamente desde el riesgo vigente: causa del siniestro SNA_CAUSA_SNSTRO = '01', fecha de aviso SNA_FCHA_AVSO = DRV_FCHA_AVISO y estado del amparo AMS_ESTDO = '02'. | PRC_CARGAR_PERIODO_VIGENTE |
| RN-NEW-69 | Forma | directa | calculo | Valores por concepto del riesgo vigente: se leen todos los conceptos de RSGOS_VGNTES_AVLOR del amparo básico ordenados por RVL_CNCPTO_VLOR (Mantis 25237, GGM 14/04/2014). Por cada concepto: VSN_PRDOS = P_PRDOS, DRV_ASGRDO = DRV_VLOR_AVSDO = DRV_VLOR_CNSTTDO = RVL_VLOR, VSN_VLOR_AVSDO = DRV_VLOR_AVSDO * VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS. | PRC_CARGAR_PERIODO_VIGENTE |
| RN-NEW-70 | Forma | directa | calculo | Carga desde el riesgo de recibos (RIESGO_PERIODO_ANTERIOR): se toma el amparo básico (APR_TPO_AMPRO = 'B') del recibo y sus valores RSGOS_RCBOS_AVLOR por certificado. En modo mixto los valores del recibo se suman a lo ya cargado del vigente (SNA_VLOR_AVSDO + ...) y SNA_VLOR_CNSTTDO / AMS_VLOR_CNSTTDO acumulan RRA_VLOR_ASGRDO_FLTNTE * P_PRDOS. DRV_ASGRDO se asigna con RAV_VLOR en la primera fila. Los cursores no se cierran. Detalle tomado de la documentación. | PRC_CARGAR_PERIODO_RECIBOS |
| RN-NEW-71 | Forma | directa | calculo | Variante de recuperación (RIESGO_PERIODO_ANTERIOR_R): el concepto asignado a VSN_CNCPTO_VLOR es VPR_VLOR_RCPRCION (concepto de recuperación asociado, vía join RSGOS_RCBOS_AVLOR con VLRES_PRDCTO por ramo y VPR_CDGO = RAV_CNCPTO_VLOR). SNA_VLOR_CNSTTDO, AMS_VLOR_CNSTTDO, DRV_VLOR_CNSTTDO y VSN_VLOR_CNSTTDO se fijan en 0; solo se acumula el valor avisado. DRV_ASGRDO no se asigna. Detalle tomado de la documentación. | PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION |
| RN-NEW-72 | Forma | directa | calculo | PR_VALIDA_CONCEPTO recalcula un solo concepto (VSN_CNCPTO_VLOR) del amparo ya digitado. Con riesgo vigente y mora >= inicio de vigencia, usa el vigente: GLOBAL.PERIODOS períodos si TAP_TPO_TSA = 'M', 1 período en otro caso. No actualiza totales de AMS/SNA y siempre inicia AMS.SVE_VSN_VLOR_CNSTTDO = 0. | PRC_RECALCULAR_CONCEPTO_UNICO |
| RN-126-A | Forma | directa | calculo | Período 1 de un concepto desde el vigente: DRV_FCHA_DSDE1 = fecha, DRV_FCHA_HSTA1 = ADD_MONTHS(fecha, PRDOS) - 1, VSN_PRDOS = PRDOS, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * PRDOS, DRV_ASGRDO = RVL_VLOR. Si TAP_TPO_TSA = 'M' (tarifa mensual) DRV_DIAS1 = PRDOS * 30; en otro caso DRV_DIAS1 = 1. DRV_VLOR1 = DRV_VLOR_CNSTTDO en ambos casos. | PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO |
| RN-126-B | Forma | directa | calculo | Período 2 de un concepto desde recibos (modo mixto): DRV_VLOR_CNSTTDO se promedia ponderando por períodos, VSN_PRDOS se incrementa en PRDOS, VSN_VLOR_CNSTTDO suma RAV_VLOR * PRDOS, DRV_FCHA_DSDE2 = fecha, DRV_FCHA_HSTA2 = ADD_MONTHS(fecha, PRDOS) - 1. Si TAP_TPO_TSA = 'M' DRV_DIAS2 = PRDOS * 30; en otro caso DRV_DIAS2 = 1. DRV_VLOR2 = RAV_VLOR en ambos casos. Cierra el cursor de recibos. | PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO |
| RN-NEW-73 | Forma | directa | calculo | PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y recibo a la fecha de mora: si el primer día del mes siguiente está en el vigente, con tarifa mensual (TAP_TPO_TSA = 'M') se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente más 1 de recibos desde la mora; con otra tarifa solo 1 período del vigente desde la mora. Si el mes siguiente no está en el vigente, con 'M' todos los GLOBAL.PERIODOS períodos desde recibos; con otra tarifa 1 período desde recibos. | PRC_RECALCULAR_CONCEPTO_UNICO |
| RN-NEW-74 | Forma | directa | calculo | PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y sin recibo a la fecha de mora: si el mes siguiente está en el vigente, con 'M' se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente y con otra tarifa 1 período desde la mora. Si no, se busca recibo a la fecha del mes siguiente: con 'M' se cargan GLOBAL.PERIODOS - 1 períodos de recibos; con otra tarifa no se llama a ningún subprocedimiento y el concepto queda sin recalcular. Si no hay recibo tampoco, se informa que el seguro no está vigente. | PRC_RECALCULAR_CONCEPTO_UNICO |
| RN-125 | Forma | adaptada | estado | Si ni la mora ni el mes siguiente tienen vigencia ni recibo, el resultado incluye la advertencia 'El seguro no esta Vigente en la Fecha de Mora'; continúa. | PRC_RECALCULAR_CONCEPTO_UNICO |
| RN-NEW-75 | Forma | directa | calculo | PR_VALIDA_CONCEPTO para solicitud sin riesgo vigente (posible retiro): si hay recibo a la fecha de mora se carga el concepto desde recibos con VSN_PRDOS períodos. No calcula retiro ni recuperación (diferencia con PR_BUSCAR_RSGOS_VGNTES). El cursor de recibos no se cierra. | PRC_RECALCULAR_CONCEPTO_UNICO |
| RN-127 | Forma | adaptada | calculo | En el cambio de fecha de mora los períodos son TRAER_PERIODOS(mora), no el valor por defecto; solo para amparo no adicional. El modo generación y los acumulados en 0 son estado interno del paquete. | PRC_RECARGAR_POR_CAMBIO_MORA |
| RN-NEW-76 | Forma | directa | calculo | Cambio de mora con mora >= inicio de vigencia y riesgo vigente sin amparo básico a la fecha (ENCONTRO = 'NO'): el mes siguiente es ADD_MONTHS(mora,1) (si el día es 1 no se ajusta). Si hay recibo a la fecha de mora, NUM_PERIODOS = TRAER_PERIODOS(mes siguiente). Con NUM_PERIODOS = 2 se carga 1 período del vigente desde el mes siguiente + 1 mes; en otro caso NUM_PERIODOS períodos desde el mes siguiente. Luego 1 período de recibos desde la mora y DESFASE = 'N'. A diferencia de PR_BUSCAR_RSGOS_VGNTES, no marca SNA_DSCRPCION_ESTDO = 'A' ni AMBOS. | PRC_RECARGAR_POR_CAMBIO_MORA |
| RN-NEW-77 | Forma | directa | calculo | Cambio de mora con mora anterior a la vigencia actual: FCHA_SIGUIENTE = RVI_FCHA_DSDE_ACTUAL y los períodos se calculan con TRAER_PERIODOS sobre esa fecha, cargando el vigente. Si no hay amparo básico (ENCONTRO = 'NO') y hay recibo a la fecha de inicio de la vigencia actual, se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde la fecha de aumento y 1 período de recibos desde RVI_FCHA_DSDE_ACTUAL, DESFASE = 'N', y la mora se mueve al inicio de la vigencia actual. La llamada a TRAER_PERIODOS para NUM_PERIODOS se sobrescribe de inmediato con GLOBAL.PERIODOS - 1. | PRC_RECARGAR_POR_CAMBIO_MORA |
| RN-NEW-78 | Forma | directa | calculo | Cambio de mora de una solicitud sin riesgo vigente: si hay recibo a la fecha de mora se marca retirada = 'S' y se cargan PERIODOS (de TRAER_PERIODOS) períodos desde recibos; si no hay recibo se invoca BUSCA_ESTUDIO (variante que solo informa, asigna póliza y no abre PAGE_2). No se informa 'La solicitud se encuentra retirada.' ni se calcula la recuperación. | PRC_RECARGAR_POR_CAMBIO_MORA |
| RN-NEW-79 | Forma | directa | calculo | Variantes de los subprocedimientos en DIF_MRA: RIESGO_PERIODO_ANTERIOR usa la variable local RETIRADA; con 'N' suma al acumulado solo si AMS_CDGO_AMPRO ya es el mismo amparo y con 'S' (retiro) asigna el valor mensual sin multiplicar por períodos (VSN_PRDOS = 1, PERIODOS = 1); ordena RSGOS_RCBOS_AVLOR por RAV_CNCPTO_VLOR (Mantis 75579, GGM 20/08/2019, evita duplicar conceptos); no tiene variante _R. RIESGO_PERIODO_ACTUAL declara ENCONTRO como OUT, usa TRUNC(RVA_FCHA_DSDE_ACTUAL) <= FCHA_DSDE (sin TRUNC del parámetro), el NEXT_RECORD del bucle de amparos está comentado y ordena por RVL_CNCPTO_VLOR (Mantis 75579). Detalle tomado de la documentación. | PRC_RECARGAR_POR_CAMBIO_MORA |
| RN-128-A | Forma | directa | calculo | El máximo indemnizable es de 2 períodos. Si PERIODOS >= 2 y el día de la mora es distinto de 1 (siniestro fraccionado) se recortan los períodos de los conceptos VSN y se calcula el desfase; si no, con PERIODOS > 1 (mora día 1) se recortan solo cuando PERIODOS > 2. Ambas ramas se omiten para las solicitudes exceptuadas (RN-129). | PRC_DECIDIR_RECORTE_PERIODOS |
| RN-129 | Forma | adaptada | seguridad | Las solicitudes dentro del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE y CNF_SOLICITUD_EXCEPCION_HASTA, hoy 1900000 y 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION, hoy '9') no se recortan a 2 períodos. El rol viene del usuario de entrada. | PRC_DECIDIR_RECORTE_PERIODOS |
| RN-128-B | Forma | directa | calculo | Siniestro fraccionado cuyo vencimiento a 2 meses cae en o después del día 15 del mes siguiente al actual (ADD_MONTHS(mora,2) >= 15 del mes de SYSDATE+1): se recorren los conceptos VSN. Con PERIODOS = 2 se deja 1 período de 30 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,1)-1) y se vacía el período 2. Con PERIODOS mayor se deja 2 períodos de 60 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,2)-1), también sin período 2, solo si el período contable no ha cerrado (regla RN-132). | PRC_RECORTAR_FRACCIONADO_CIERRE |
| RN-132 | Forma | directa | estado | En el siniestro fraccionado con PERIODOS > 2, si el período contable (V_PRDO, formato MMYYYY, devuelto por TRAER_PERIODOS) es posterior al mes actual se recortan a 2 períodos; en otro caso se rechaza pidiendo consultar al administrador. CORRECCIÓN (H-11): en la forma V_PRDO nunca se asignaba, la comparación era nula y siempre se rechazaba; ahora se asigna y el recorte funciona como la forma pretendía. El mensaje concatena PERIODOS y DRV_FCHA_DSDE1. | PRC_DECIDIR_RECORTE_PERIODOS |
| RN-128-C | Forma | directa | calculo | Ajuste de acumulados en el recorte del siniestro fraccionado (ambas ramas): si SNA_DSCRPCION_ESTDO != 'A', VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO se reducen en DRV_VLOR_CNSTTDO * (PERIODOS - 2). Con aumento ('A'), si el concepto es '01' los acumulados constituidos se ponen en 0 y luego se suman DRV_VLOR_CNSTTDO * VSN_PRDOS. En ambos casos AMS_/SNA_/SUM_SNA_VLOR_AVSDO = su valor constituido. El código está duplicado literalmente en las dos ramas del fraccionado. | PRC_AJUSTAR_ACUMULADOS_RECORTE |
| RN-130 | Forma | directa | calculo | Desfase del concepto '01' en el siniestro fraccionado: si la mora es anterior al mismo día de hace dos meses, DVA_VLOR_DSFSE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS - 1) y DVA_DIAS_DSFSE = ((PERIODOS - VSN_PRDOS) * 30) - 30; en otro caso con concepto '01' ambos en 0. Para los demás conceptos VALOR_DESFASE = 0. Luego DRV_DIAS1 = DRV_DIAS1 - DVA_DIAS_DSFSE. | PRC_RECORTAR_FRACCIONADO_ANTERIOR |
| RN-131 | Forma | directa | calculo | Si en el siniestro fraccionado la mora es menor o igual al mismo día de hace dos meses, el período 1 se reubica a ese día de hace dos meses (DRV_FCHA_DSDE1). Con período 2 presente, DRV_FCHA_DSDE2 = DSDE1 + 1 mes, HSTA2 = DSDE2 + 1 mes - 1 y HSTA1 = DSDE1 + 1 mes - 1; sin período 2, HSTA1 = DSDE1 + 2 meses - 1. | PRC_RECORTAR_FRACCIONADO_ANTERIOR |
| RN-128-D | Forma | directa | calculo | Siniestro fraccionado cuyo vencimiento a 2 meses es anterior al día 15 del mes siguiente (ELSE de la regla de cierre): se recorren los conceptos con VSN_PRDOS = 2. Sin aumento (SNA_DSCRPCION_ESTDO nulo o distinto de 'A'): DRV_FCHA_HSTA1 = DSDE1 + 2 meses - 1, DRV_DIAS1 = 60 y período 2 vacío. Con aumento ('A'): DRV_FCHA_DSDE1 = mora, HSTA1 = DSDE1 + 1 mes - 1, DRV_DIAS1 = 30, DRV_DIAS2 = 30. Si existe período 2, DSDE2 = HSTA1 + 1 y HSTA2 = DSDE2 + 1 mes - 1. Aplican después los ajustes de acumulados (RN-128), desfase (RN-130) y reubicación (RN-131). | PRC_RECORTAR_FRACCIONADO_ANTERIOR |
| RN-133 | Forma | directa | calculo | Año bisiesto (Mantis 42975, GGM 26/02/2016): si el fin del período 2 (DRV_FCHA_HSTA2) cae en febrero y F_ESBISIESTO devuelve 'S', se suma un día. Aparece en dos puntos de la rama del fraccionado sin cierre cercano (al calcular DSDE2/HSTA2 y al reubicar el período). | PRC_RECORTAR_FRACCIONADO_ANTERIOR |
| RN-128-E | Forma | directa | calculo | Siniestro no fraccionado (mora día 1) con PERIODOS > 2: se recortan a VSN_PRDOS = 2 por concepto. Con SNA_DSCRPCION_ESTDO nulo, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * 2 y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO suman DRV_ASGRDO * VSN_PRDOS (Mantis/GGM 04/02/2013); si no es nulo, suman DRV_VLOR_CNSTTDO * VSN_PRDOS. Para el concepto '01' los acumulados constituidos se ponen primero en 0. AMS_/SNA_/SUM_SNA_VLOR_AVSDO toman el valor constituido. Después se recalculan DRV_FCHA_DSDE1 = ADD_MONTHS(HSTA1,-2)+1 y se reducen DRV_DIAS2 en 30 (si <> 0) y HSTA2 en 1 mes (si no es nulo). | PRC_RECORTAR_NO_FRACCIONADO |
| RN-128-F | Forma | directa | calculo | Desfase del siniestro no fraccionado con PERIODOS > 2: VALOR_DESFASE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS), válido solo para el concepto '01' (para el resto 0 y AMS_VLOR_AVSDO se reinicia a 0 para el '01'). Para el concepto '01' DVA_VLOR_DSFSE = VALOR_DESFASE y DVA_DIAS_DSFSE = (PERIODOS - VSN_PRDOS) * 30. DRV_DIAS1 = DRV_DIAS1 - DVA_DIAS_DSFSE. A diferencia del fraccionado (RN-130), no resta 1 período ni 30 días. | PRC_RECORTAR_NO_FRACCIONADO |
| RN-NEW-80 | Forma | directa | calculo | Número de períodos (TRAER_PERIODOS): meses de 30 días entre la mora y el último día del período contable vigente (PKG_SINIESTROS.FUN_CONSULTA_PERIODO(póliza, clase, ramo), formato MMYYYY): DIAS = FU_RESTA_MES30(último día del período, mora, MENSAJE) y PERIODOS = ROUND(DIAS / 30), entero. Si no hay período devuelve 0. Si FU_RESTA_MES30 devuelve MENSAJE no nulo devuelve 0. CORRECCIÓN (H-11): además devuelve el período contable consultado (MMYYYY) como salida V_PRDO, que la forma nunca asignaba; lo usa R-G4-050. | PRC_CARGAR_PERIODO_CONTABLE |
| RN-NEW-81 | Forma | directa | validacion_campo | Si falla la consulta del período contable en TRAER_PERIODOS se informa error con el texto de SQLERRM y se aborta. | PRC_CARGAR_PERIODO_CONTABLE |
| RN-NEW-82 | Forma | directa | integracion | UP_VLDAR_RGSTRO_SNSTRO, solo para pólizas individuales (TIPO_POLIZA = 'I'): consulta la póliza vigente en SIMON a la fecha de mora (SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR) y lee inicio y fin de vigencia de POLIZAS_SIMON (última SECUENCIA) en DVA.VIGENCIA_INICIAL y DVA.FCHA_HSTA_ACTUAL. Si no hay fila, aborta con error (aunque la causa real sea que SIMON no tenga la póliza). Si la póliza se encuentra se asigna SNA_POLIZA_SIMON. Al inicio se pone GLOBAL.VLDO = 'N'. | PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL |
| RN-NEW-83 | Forma | directa | calculo | UP_VLDAR_RGSTRO_SNSTRO recorta el siniestro a un solo período (mes de la mora) cuando la mora es posterior al inicio de vigencia de la póliza individual y la fecha hasta del período 1 supera VIGENCIA_FINAL: GLOBAL.VLDO = 'S', y por cada concepto VSN_PRDOS = 1, DRV_FCHA_DSDE1 = mora, DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1) - 1, DRV_DIAS1 = HSTA1 - DSDE1 + 1 y período 2 vacío. Hallazgo: lee DVA.VIGENCIA_FINAL pero asigna DVA.FCHA_HSTA_ACTUAL (ítems distintos). Con VLDO = 'S' se omite la validación de Mantis 68851 en KEY-COMMIT. | PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL |
| RN-076 | Forma | directa | calculo | Al validar los dias de desfase se calcula el valor de desfase como (DVA_DIAS_DSFSE/30) por la suma del valor asegurado del canon ('01') y de la cuota ('02'), obtenidos con F_VALORES_ASEGURADOS (amparo '01'). El nombre dice dias pero el comentario de columna dice meses (gotcha 5 de F12). | PRC_VALIDAR_DESFASE_MANUAL |
| RN-077 | Forma | adaptada | estado | Si los días de desfase recibidos difieren de los almacenados, se recalculan los conceptos de recuperación con CALCULAR_DESFASE. | PRC_VALIDAR_DESFASE_MANUAL |
| RN-NEW-84 | Forma | directa | calculo | Tras el upsert de RE01 se ajustan los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO: si ANT_DIAS_DSFSE = 0 se suma DVA_VLOR_DSFSE; si no, solo cuando el valor de desfase cambió (ANT_VLOR_DSFSE distinto de DVA_VLOR_DSFSE) se resta (ANT_DIAS_DSFSE/30)*ANT_VLOR_DSFSE y se suma DVA_VLOR_DSFSE. CORRECCIÓN (H-26): la forma comparaba ANT_DIAS_DSFSE (días) contra DVA_VLOR_DSFSE (valor), lo que casi siempre era verdadero. Se aplica tanto en la rama INSERT como en la rama UPDATE exitoso. | PRC_CALCULAR_ACUMULADOS_DESFASE |
| RN-079-A | Forma | directa | calculo | CALCULAR_DESFASE recorre los valores asegurados vigentes (conceptos '01' y '02', amparo '01', ramo del aviso) y fija como concepto de recuperacion RE01 para el canon y RE02 para la cuota. Cada fila de VLRES_SNSTROS lleva VSN_LQDCION '02', VSN_ESTDO '02', valor constituido 0 y VSN_PRDOS = DVA_DIAS_DSFSE/30 (sin redondeo). | PRC_CALCULAR_CONCEPTOS_DESFASE |
| RN-NEW-85 | Forma | directa | calculo | CALCULAR_DESFASE suma V_VALOR por cada concepto procesado a los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO sin restar el valor previo. Si luego se valida DVA_VLOR_DSFSE en la misma edicion se puede duplicar el efecto (gotcha 2 de F12). | PRC_CALCULAR_CONCEPTOS_DESFASE |
| RN-200 | Forma | directa | calculo | El valor de recuperacion de cada concepto es (DVA_DIAS_DSFSE/30) por el valor asegurado RVL_VLOR del concepto. Este calculo esta en CALCULAR_DESFASE. INSERTAR_RECUPERACION no lo calcula: recibe el valor ya calculado como parametro VALOR y los dias como DIAS. El catalogo la atribuye a INSERTAR_RECUPERACION; gana el codigo. | PRC_CALCULAR_CONCEPTOS_DESFASE |
| RN-201 | Forma | directa | calculo | Mapeo de concepto asegurado a concepto de recuperacion: '01' pasa a 'RE01' y cualquier otro valor (en la practica '02') pasa a 'RE02'. INSERTAR_RECUPERACION usa 'RE01' fijo. | PRC_CALCULAR_CONCEPTOS_DESFASE |
| RN-204 | Forma | directa | integracion | INSERTAR_RECUPERACION genera el consecutivo del siniestro con ACT_CONSEC (que asigna :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)) si el aviso aun no tiene numero de siniestro. Si falla, el mensaje del codigo lleva una tabulacion inicial y levanta FORM_TRIGGER_FAILURE. | PRC_ASIGNAR_CONSECUTIVO |
| RN-NEW-89 | Forma | adaptada | calculo | Los acumulados constituido y avisado de amparo, aviso y deuda se recalculan a partir de los valores de los conceptos recibidos, sin valores previos de pantalla (SVE_*). | PRC_CALCULAR_ACUMULADOS_CONCEPTOS |
| RN-085 | Forma | directa | calculo | Al validar VSN_PRDOS, si el concepto es distinto de '01' los totales son valor mensual por periodos (VSN_VLOR_AVSDO = DRV_VLOR_AVSDO x VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO x VSN_PRDOS). AMS, SNA y DVA (SUM_SNA) se ajustan restando el valor previo (SVE_VSN_*, guardado en PRE-TEXT-ITEM) y sumando el nuevo. | PRC_CALCULAR_TOTALES_CONCEPTO |
| RN-087 | Forma | directa | calculo | Con cambio de fecha de mora (CAMBIO_FECHA = 'S'), un periodo (VSN_PRDOS = 1) y VLDO = 'N', si la mora es mayor o igual al dia 15 del mes anterior y su dia no es '01' (fraccionados que pagan un solo mes): primer mes DRV_FCHA_DSDE1 = mora, DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1)-1, DRV_DIAS1 = 30; segundo mes DRV_FCHA_DSDE2 y DRV_FCHA_HSTA2 NULL y DRV_DIAS2 = 0. | PRC_AJUSTAR_PRIMER_MES_FRACCIONADO |
| RN-NEW-103 | Forma | adaptada | validacion_campo | Antes de calcular o persistir un concepto de valor, se rechaza con el mensaje 'El número de períodos debe ser mayor que cero' si VSN_PRDOS es nulo o menor o igual a cero. Es una regla nueva que reemplaza el error ORA-01476 de la forma; el texto del mensaje es propuesto (no existe en la forma). | PRC_VALIDAR_PERIODOS_CONCEPTO |
| RN-092-A | Forma | directa | calculo | En PRE-INSERT, si el concepto es de recuperacion (VPR_TPO_VLOR = 'R') y existe en VLRES_PRDCTO como concepto base (VPR_VLOR_BSE = :VSN_CNCPTO_VLOR), el valor constituido pasa a ser VSN_VLOR_AVSDO / VSN_PRDOS para que el cierre sume mensualmente estos conceptos. Si el SELECT no encuentra fila no hace nada; cualquier otro error (incluido TOO_MANY_ROWS) informa sin abortar. La variable VALOR solo es destino del SELECT. | PRC_CALCULAR_TOTALES_CONCEPTO |
| RN-092-B | Forma | directa | calculo | En PRE-UPDATE, con aviso de aumento (SNA_DSCRPCION_ESTDO = 'A') el aumento se borra y queda solo el valor inicial: tanto el constituido como el avisado totales pasan a ser el valor mensual avisado por los periodos. | PRC_CALCULAR_TOTALES_CONCEPTO |
| RN-171 | Forma | directa | calculo | Conceptos de recuperacion (VPR_TPO_VLOR = 'R'): el valor constituido es el avisado dividido por los periodos. En PRE-UPDATE se aplica siempre que el tipo sea 'R'; en PRE-INSERT solo si el concepto existe como VPR_VLOR_BSE (R-G5-036). Sin proteccion de VSN_PRDOS = 0 (ORA-01476). | PRC_CALCULAR_TOTALES_CONCEPTO |
| RN-NEW-92 | Forma | adaptada | persistencia | Valores por defecto de la fila VSN: claves del amparo, liquidación '02', fecha de reporte = fecha de aviso, estado '02' y usuario recibido como parámetro de entrada. | PRC_PREPARAR_DATOS_CONCEPTO |
| RN-148 | Forma | adaptada | calculo | Si el canon '01' indemnizado difiere del del seguro (ambos > 0), insertar en AMNTOS_SNSTROS (con lista de columnas) un ajuste del ramo CNF_RAMO, amparo '01', concepto '01', valor VR_SEGURO - VR_SINIESTRO, fecha de la mora; ante error deshacer la transacción y devolver error. | PRC_INSERTAR_AJUSTE_CANON_CUOTA |
| RN-149 | Forma | adaptada | calculo | Ídem para cuota '02': si VR_SINIADMON > 0 y difiere de VR_SEGURO_ADMON, insertar (con lista de columnas) un ajuste del ramo CNF_RAMO, amparo '01', concepto '02', valor VR_SEGURO_ADMON - VR_SINIADMON. | PRC_INSERTAR_AJUSTE_CANON_CUOTA |
| RN-160 | Forma | directa | calculo | Vencimiento del límite de cobertura = TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HST_SOLICITUD,HST_NMRO_PLZA,'00','12','01'),HST_LIMITE_MESES)) del último registro (MAX(HST_FCHA_ACT)) de tipo 'C' con NVL(HST_LIMITE_MESES,0) <> 0 de la solicitud. Proyecto Límites de cobertura e indemnización, JRIO 11/12/2017. Literales '00','12','01' fijos. | PRC_CALCULAR_VENCIMIENTO_LIMITE |
| RN-161 | Forma | directa | validacion_campo | Cualquier error o ausencia de límite deja FCHA_VENC_LIM en NULL, con lo que no se objeta (fallo silencioso incluso ante errores técnicos). | PRC_CALCULAR_VENCIMIENTO_LIMITE |
| RN-NEW-101 | Forma | directa | calculo | VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) de AMNTOS_SNSTROS del concepto y VR_SEGURO = RVL_VLOR vigente, por solicitud y mora; si no hay datos ambos son 0. No filtra por ramo ni póliza; con varios RVL_VLOR distintos produce TOO_MANY_ROWS y cae al error con TRUE. | PRC_CALCULAR_AJUSTE_CANON_CUOTA |
| RN-NEW-37 | Forma | directa | persistencia | Commit implícito del bloque DVA: INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS con la solicitud, la mora, el estado inicial '01', desfase en 0 y los defaults de PRE-INSERT (usuario del parámetro P_CODIGO_USUARIO, fecha de modificación SYSDATE, reportado a cobranza 'N', demás fechas nulas). El rango de cobro (DVA_FCHA_DSDE, DVA_FCHA_HSTA) y la póliza (DVA_NMRO_PLZA, DVA_CLSE_PLZA, DVA_RAM_CDGO) son ítems de pantalla y NO son columnas de esta tabla: la póliza se guarda en AVSOS_SNSTROS. Si SNSTRO_DOBLE = 'S' y el estado del formulario no es QUERY, PRE-INSERT bloquea (raise TRUE) con 'El siniestro esta siendo doblemente reportado'. | PRC_INSERTAR_DEUDA |
| RN-NEW-38 | Forma | directa | persistencia | Commit implícito del bloque DVA: UPDATE de la deuda cuando cambia la fecha de mora. DVA_NMRO_SLCTUD no es actualizable (Update No). El rango de cobro y la póliza no son columnas de DDAS_VGNTES_ARRNDMNTOS: no se actualizan aquí. | PRC_ACTUALIZAR_DEUDA_MORA |
| RN-NEW-46 | Forma | adaptada | validacion_campo | Cualquier error al insertar el aviso deshace la transacción y devuelve error genérico; el SQLERRM solo se registra internamente. | PRC_INSERTAR_AVISO |
| RN-041 | Forma | directa | persistencia | El borrado de un aviso SNA es lógico: ON-DELETE reemplaza el DELETE por un UPDATE a estado de siniestro '06' y estado de pago '02' (H-24). | PRC_ANULAR_AVISO_Y_DEUDA |
| RN-234-A | Forma | directa | persistencia | Anulación en cascada, paso 1: el aviso pasa a estado de siniestro '06' y de pago '02'. Si no actualiza fila o falla, se detiene. | PRC_ANULAR_AVISO_Y_DEUDA |
| RN-234-B | Forma | directa | persistencia | Anulación en cascada, paso 2: la deuda queda con DVA_ESTDO '04', usuario y fecha de modificación. SQL%NOTFOUND se evalúa tras el bloque y cancela. | PRC_ANULAR_AVISO_Y_DEUDA |
| RN-234-C | Forma | directa | persistencia | Anulación en cascada, paso 3: el caso de cobranza pasa a CSC_ESTDO_CBRANZA '03' con usuario y fecha. Solo se ejecuta si el paso de la deuda actualizó filas. | PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES |
| RN-234-D | Forma | directa | persistencia | Anulación en cascada, paso 4: las liquidaciones del siniestro pasan a LQT_ESTDO_LQDCION '02' con usuario y fecha. Solo falla por excepción; no valida SQL%NOTFOUND. | PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES |
| RN-047 | Forma | directa | estado | La propagación es secuencial y condicionada: aviso, deuda, caso de cobranza y liquidaciones. Si la deuda o el caso de cobranza no actualizan filas, se corta con error y no se siguen los pasos posteriores. Los UPDATE previos no se deshacen (rollback de sesión). | PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES |
| RN-NEW-50 | Forma | directa | integracion | Al insertar un aviso, SNA POST-INSERT invoca GUARDAR_ARRENDATARIOS; cualquier excepción detiene el guardado con el mensaje de error y el SQLERRM. | PRC_ASOCIAR_ARRENDATARIOS_DEUDA |
| RN-NEW-51 | Forma | directa | persistencia | Commit implícito del bloque SNA: INSERT de un aviso nuevo. Columnas asignadas por PRE-INSERT y por captura (SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_POLIZA_SIMON). | PRC_INSERTAR_AVISO |
| RN-NEW-52 | Forma | directa | persistencia | Commit implícito del bloque SNA: UPDATE de un aviso ya registrado (el paquete permite modificarlo). Columnas actualizables según el .fmt (Update Allowed): SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON y SNA_FCHA_MDFCCION. La póliza (SNA_NMRO_PLZA, SNA_CLSE_PLZA) y el ramo (SNA_RAM_CDGO) NO son actualizables (Update Allowed = No): una vez creado el aviso no se pueden cambiar. SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR y SNA_NMROID_CBRDOR también son actualizables pero no las edita el usuario; si otra regla las asigna, esa regla las escribe. Los estados y el ítem son de otras reglas. | PRC_ACTUALIZAR_AVISO |
| RN-235-A | Forma | adaptada | seguridad | Por cada arrendatario del riesgo de recibos se invoca PK_TERCEROS.CLIENTE_RESTRINGIDO; si ESTA='1' el resultado incluye el mensaje devuelto como advertencia y continúa. | PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE |
| RN-235-B | Forma | adaptada | seguridad | Misma verificación de cliente restringido para el riesgo vigente (NITS). | PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE |
| RN-235-C | Forma | adaptada | seguridad | Misma verificación para arrendatarios aprobados (solicitud sin seguro y estudiada). El fallback ARRNDTRIOS no verifica restringidos. | PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE |
| RN-237-A | Forma | directa | integracion | Para el primer arrendatario principal ('P') se lee la ciudad principal en PRMTROS (módulo '6', código '3', sucursal y compañía del parámetro) y se toma RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) como código Codazzi. Si falla la lectura, se detiene. | PRC_INSERTAR_DIRECCION_RIESGO |
| RN-237-B | Forma | directa | integracion | Para el primer inquilino ('I') la misma lectura de ciudad principal pero sin RTRIM ni SUBSTR: COD_CODAZZI recibe PAR_RFRNCIA completo. | PRC_INSERTAR_DIRECCION_RIESGO |
| RN-238-A | Forma | directa | persistencia | Solo el primer arrendatario principal ('P', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo (tipo 'R') con la dirección de DRC; después PRINCIPAL := 'S'. Un duplicado se ignora; si no inserta fila, falla. | PRC_INSERTAR_DIRECCION_RIESGO |
| RN-238-B | Forma | directa | persistencia | Si no hay principal, el primer inquilino ('I', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo, con INSERT posicional sin lista de columnas; luego PRINCIPAL := 'S'. | PRC_INSERTAR_DIRECCION_RIESGO |
| RN-239-A | Forma | directa | estado | Fallback: si INSERTO = 0 tras todas las fuentes, se insertan en DDAS_ARRNDTRIOS los arrendatarios de ARRNDTRIOS por ARR_SES_NMRO = SNA_NMRO_ITEM. También se llega aquí cuando las fuentes anteriores tuvieron filas pero todas fallaron antes de INSERTO := 1. | PRC_CARGAR_ARRENDATARIOS_FALLBACK |
| RN-239-B | Forma | directa | validacion_campo | Debe quedar al menos un arrendatario en DDAS_ARRNDTRIOS para la solicitud y fecha de mora; si no, el siniestro no puede grabarse. Si la consulta del conteo falla, se informa otro error. | PRC_ASOCIAR_ARRENDATARIOS_DEUDA |
| RN-240-A | Forma | directa | integracion | Petición de la solicitud a archivo (área '14') en el tramo de riesgo de recibos (NITS_RET): solo si NMRO_SOL no es nulo. Un duplicado se ignora; otro error detiene con el mensaje sin prefijo. | PRC_SOLICITAR_ARCHIVO_SOLICITUD |
| RN-240-B | Forma | directa | integracion | Petición a archivo (área '14') en el tramo de riesgo vigente (NITS): solo si NMRO_SOL no es nulo; duplicado ignorado; otro error con prefijo '1'. | PRC_SOLICITAR_ARCHIVO_SOLICITUD |
| RN-240-C | Forma | directa | integracion | Petición a archivo (área '14') en el tramo de arrendatarios aprobados: se inserta sin comprobar que NMRO_SOL no sea nulo; duplicado ignorado; otro error con prefijo '2'. | PRC_SOLICITAR_ARCHIVO_SOLICITUD |
| RN-NEW-54 | Forma | directa | validacion_campo | Errores al resolver el número de solicitud del arrendatario con NRO_SOL, según el tramo: NITS_RET '11Error consultando el último número radicado...', NITS 'Error consultando el último número radicado2', ARRENDATARIOS 'Error consultando el último número radicado1'. Todos con raise TRUE. | PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO |
| RN-NEW-55 | Forma | directa | persistencia | Cada arrendatario obtenido de riesgo de recibos, riesgo vigente, aprobados o ARRNDTRIOS se asocia a la deuda con INSERT posicional en DDAS_ARRNDTRIOS (solicitud, fecha de siniestro, tipo NIT, tipo y número de identificación, póliza, clase, ramo). Si falla o no inserta fila se detiene. | PRC_ASOCIAR_ARRENDATARIOS_DEUDA |
| RN-NEW-56 | Forma | adaptada | estado | Prioridad de fuentes de arrendatarios: riesgo vigente, riesgo de recibos del certificado más reciente, aprobados (si la solicitud no tiene seguro y está estudiada), y por último ARRNDTRIOS. | PRC_CARGAR_ARRENDATARIOS_FUENTES |
| RN-NEW-57 | Forma | directa | calculo | NRO_SOL resuelve la solicitud del arrendatario en ARRNDTRIOS: si la solicitud del siniestro no es su propia principal (PRINCIPAL != SES) busca con ARR_SES_NMRO = principal y ARR_ESTDO = 'A'; si es la misma, con ARR_SES_NMRO = SES y ARR_ESTDO = 'V'. Si no halla, informa (I, FALSE) y devuelve NULL. Con principal nula, PRINCIPAL != SES es desconocido y cae al ELSE. | PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO |
| RN-NEW-87 | Forma | directa | persistencia | Los ítems DVA_DIAS_DSFSE y DVA_VLOR_DSFSE pertenecen a la tabla base DDAS_VGNTES_ARRNDMNTOS (bloque DVA). Se guardan en el commit implicito del bloque cuando el usuario los modifica (el valor de desfase se calcula y edita en pantalla). | PRC_ACTUALIZAR_DESFASE_DEUDA |
| RN-150 | Forma | directa | precondicion | Tras el POST, el aviso (cabecera DDAS_VGNTES_ARRNDMNTOS y AVSOS_SNSTROS) debe existir (VALIDAR_DVA = 'N'); si no, no se continúa. El mensaje usa SQLERRM de una sentencia anterior (normalmente ORA-0000). | PRC_VERIFICAR_AVISO_CREADO |
| RN-NEW-59 | Forma | directa | persistencia | Alta de amparo por el commit implícito del bloque AMS. Columnas INS según TABLE USAGES: las de clave y herencia las fija PRE-INSERT (R-G3-008 a R-G3-011); AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO y AMS_ESTDO también se insertan. AMS_VLOR_PGDO se fija en 0 en PRE-INSERT y la columna es NOT NULL, así que se inserta. AMS_CLSE_PLZA y AMS_NMRO_PLZA son ítems del bloque y NO son columnas de AMPROS_SNSTROS: la póliza se guarda en AVSOS_SNSTROS. | PRC_INSERTAR_AMPARO |
| RN-NEW-60 | Forma | directa | persistencia | Actualizacion de amparo por el commit implicito del bloque AMS: solo se actualizan valor avisado, valor constituido y estado (TABLE USAGES: SEL INS UPD). Clave inferida de los globals CG$AMS_* (siniestro, ramo, codigo de amparo). | PRC_ACTUALIZAR_AMPARO |
| RN-NEW-61 | Forma | directa | persistencia | Borrado de amparo por el commit implicito del bloque AMS (Delete Allowed = Yes, permiso DEL en TABLE USAGES). Restringido por RN-104 (conceptos VSN) y por las FK VSN_AMS_FK, VPE_AMS_FK, VLD_AMS_FK y VAJ_AMS_FK (RN-107). AMS no define KEY-DELREC propio. | PRC_ORQ_ANULAR |
| RN-105-A | Forma | adaptada | integracion | Tras insertar el amparo, si la carga automática activó la recuperación (retiro con más de un período), se invoca INSERTAR_RECUPERACION con los días y el valor de desfase de la deuda (detalle en F12). | PRC_ORQ_PERSISTIR_CABECERA_ALTA |
| RN-105-B | Forma | adaptada | validacion_campo | Cualquier error al insertar el amparo (incluida la recuperación) deshace la transacción y devuelve error genérico; SQLERRM solo se registra internamente. | PRC_ORQ_PERSISTIR_CABECERA_ALTA |
| RN-078-B | Forma | directa | persistencia | Edicion manual de DVA_VLOR_DSFSE: se hace upsert solo del concepto RE01 (amparo '01') en VLRES_SNSTROS con valor avisado = DVA_VLOR_DSFSE y periodos = DVA_DIAS_DSFSE/30. Si el UPDATE no encuentra fila se inserta con VSN_LQDCION '02', VSN_ESTDO '02', constituido 0 y fecha de reporte SYSDATE. Esta lógica se implementa una sola vez, aquí: los triggers copiados en SNA_POLIZA_SIMON no se portan (H-05). | PRC_UPSERT_RE01_DESDE_DESFASE |
| RN-079-B | Forma | directa | persistencia | CALCULAR_DESFASE hace upsert de cada concepto de recuperacion en VLRES_SNSTROS: UPDATE de VSN_VLOR_AVSDO, VSN_PRDOS, VSN_USRIO y VSN_FCHA_MDFCCION; si SQL%NOTFOUND inserta la fila completa. | PRC_UPSERT_RECUPERACION_CONCEPTOS |
| RN-202 | Forma | directa | persistencia | INSERTAR_RECUPERACION(DIAS, VALOR): si el concepto RE01 (amparo '01') ya existe en VLRES_SNSTROS lo actualiza (valor avisado = VALOR, periodos = ROUND(DIAS/30), usuario, fecha de modificacion); si no, lo inserta con VSN_LQDCION '02', VSN_ESTDO '02', VSN_VLOR_CNSTTDO 0, VSN_FCHA_RPRTE SYSDATE y VSN_PRDOS = DIAS/30 sin redondeo. | PRC_UPSERT_RE01_DESDE_DESFASE |
| RN-NEW-86 | Forma | directa | integracion | Despues de insertar un concepto VSN, si hay valor de desfase en la deuda (DVA_VLOR_DSFSE distinto de 0) se invoca CALCULAR_DESFASE. | PRC_ORQ_PERSISTIR_DESFASE |
| RN-173-A | Forma | directa | persistencia | Recuperacion mensual en POST-UPDATE: para conceptos 'S' con avisado mayor al constituido y concepto base definido, se actualiza el concepto base (VPR_VLOR_BSE) del amparo en VLRES_SNSTROS con liquidacion '02': avisado = avisado - constituido y constituido = avisado - constituido. Si no existe fila (SQL%NOTFOUND) se inserta con VSN_LQDCION '02', VSN_ESTDO '02', constituido = (avisado - constituido)/VSN_PRDOS, fecha de reporte = SNA_FCHA_AVSO y VSN_PRDOS del concepto actual. Luego se guarda el valor mensual en AMNTOS_SNSTROS.AMN_VLOR_FRA = (avisado - constituido)/VSN_PRDOS del aumento del concepto en SNA_FCHA_SNSTRO. | PRC_UPSERT_RECUPERACION_MENSUAL |
| RN-173-B | Forma | directa | persistencia | Recuperacion mensual en POST-INSERT: el INSERT de VLRES_SNSTROS con VPR_VLOR_BSE es incondicional (no hace UPDATE previo) y el valor mensual se guarda con UPDATE de AMNTOS_SNSTROS.AMN_VLOR_FRA = (avisado - constituido)/VSN_PRDOS en el aumento del concepto. Doc indica las mismas condiciones que POST-UPDATE (concepto 'S', avisado mayor que constituido, aviso normal). | PRC_UPSERT_RECUPERACION_MENSUAL |
| RN-174-A | Forma | directa | persistencia | Los conceptos de canon ('01') y cuota ('02') se registran en AMNTOS_SNSTROS (aumentos) en POST-INSERT para manejar los casos antiguos con valores distintos en Indemnizaciones y Seguro. Valores: siniestro, ramo, amparo, fecha de aumento = SNA_FCHA_SNSTRO, solicitud = SNA_NMRO_ITEM, fecha de mora, concepto, AMN_VLOR, AMN_VLOR_FRA = 0, usuario y fecha de actualizacion. Si falla, aborta. | PRC_INSERTAR_AUMENTOS_CONCEPTO |
| RN-175 | Forma | directa | calculo | Si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos y ninguno es cero, el siniestro se marca como aumento (SNA_DSCRPCION_ESTDO = 'A') y se inserta el aumento del mes 1 con DRV_VLOR2 en SNA_FCHA_SNSTRO con AMN_VLOR_FRA 0. Si VSN_PRDOS = 2 se inserta tambien el mes 2 con DRV_VLOR1 - DRV_VLOR2 en ADD_MONTHS(SNA_FCHA_SNSTRO,1). En otro caso se inserta una sola fila con VSN_VLOR_CNSTTDO / VSN_PRDOS. Todo dentro de conceptos '01'/'02'. | PRC_INSERTAR_AUMENTOS_CONCEPTO |
| RN-176-A | Forma | directa | calculo | En POST-UPDATE, si cambio el valor avisado (AMS.SVE_VSN_VLOR_AVSDO != VSN_VLOR_AVSDO) y el concepto es '01' o '02' con aviso de aumento ('A'), el usuario decidio no pagar el aumento: se actualiza el aumento inicial (SNA_FCHA_SNSTRO) con AMN_VLOR = el menor de avisado y constituido dividido por VSN_PRDOS (avisado si es menor o igual al constituido; constituido en otro caso) y se elimina el aumento del mes siguiente (ADD_MONTHS(SNA_FCHA_SNSTRO,1)). Sin verificar SQL%NOTFOUND (gotcha 2). | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO |
| RN-176-B | Forma | directa | calculo | Rama sin aumento (SNA_DSCRPCION_ESTDO distinto de 'A') de POST-UPDATE para conceptos '01'/'02' con cambio de valor avisado: solo actualiza AMNTOS_SNSTROS.AMN_VLOR del aumento inicial con el menor entre avisado y constituido dividido por VSN_PRDOS (avisado si es menor o igual al constituido). No borra el mes siguiente. | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO |
| RN-177 | Forma | directa | persistencia | Los conceptos de recuperacion mensual RM01 / RM02 actualizan AMN_VLOR_FRA del aumento del canon ('01') / cuota ('02') cuando el aviso es normal (SNA_DSCRPCION_ESTDO NULL). En POST-UPDATE el valor es VSN_VLOR_AVSDO; en POST-INSERT es VSN_VLOR_AVSDO - VSN_VLOR_CNSTTDO. El mensaje dice 'insertando' aunque es un UPDATE. | PRC_ACTUALIZAR_RECUPERACION_RM |
| RN-183-A | Forma | adaptada | persistencia | Al borrar un concepto de valor, registro valida con FU_BORRA_CONCEPTO_DEUDA (función de base de datos existente) e invoca la limpieza de aumentos y de liquidaciones del paquete de liquidación (dueña de la lógica: R-G1-069, R-G1-072, R-G1-073 y R-G1-074). Registro conserva el reinicio de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE a 0 si el concepto es 'RE01', el borrado de la fila de VLRES_SNSTROS y la resta del valor avisado y constituido del concepto en los totales persistidos del amparo (AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO) y del aviso (SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO). Los sumarios SUM_SNA_* son de pantalla y no aplican. Si la función devuelve FALSE se rechaza con 'No se Pudo Borrar la Deuda'. | PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES |
| RN-229 | Forma | adaptada | persistencia | Después de borrar un concepto de valor, registro invoca PR_BORRA_VALOR del paquete de liquidación (dueña de la lógica: R-G1-070 y R-G1-071: borra el concepto base de recuperación con VSN_LQDCION = '02' y las filas de VLRES_LQDCION del período). Registro no reimplementa esos DELETE. | PRC_INVOCAR_BORRADO_LIQUIDACION |
| RN-NEW-93 | Forma | directa | persistencia | Commit implicito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): INSERT de la fila nueva con las claves heredadas de AMS, concepto, periodos, valores avisado y constituido, tipo de liquidacion, fecha de reporte, estado, usuario y fecha de modificacion; UPDATE de la fila existente por su clave (ramo, amparo, siniestro, concepto); DELETE al borrar el registro (KEY-DELREC). Las columnas de fechas VSN_FCHA_DSDE y VSN_FCHA_HSTA del bloque no se confirman como columnas de base de datos en la documentacion. | PRC_INSERTAR_CONCEPTO_VALOR |
| RN-NEW-94 | Forma | directa | persistencia | Commit implicito del bloque VSN: UPDATE VLRES_SNSTROS de los totales y periodos del concepto editado. | PRC_ACTUALIZAR_CONCEPTO_VALOR |
| RN-NEW-95 | Forma | directa | persistencia | Commit implicito del bloque VSN: DELETE VLRES_SNSTROS de la fila del concepto al borrar el registro (delete_record en KEY-DELREC), que se ejecuta al guardar. | PRC_ELIMINAR_CONCEPTO_VALOR |
| RN-080 | Forma | directa | persistencia | Mantis 67821 (GGM 18/10/2018): CALCULAR_DESFASE tambien refleja cada concepto RE01/RE02 en VLRES_DDAS para que el recibo de caja lo despliegue. UPDATE de VLD_VLOR_CNSTTDO, VLD_USRIO y VLD_FCHA_MDFCCION con WHERE por concepto, siniestro y amparo '01' (sin solicitud ni fecha de mora); si SQL%NOTFOUND inserta con origen 'G', pagado compania 0, pagado afianzado 0 y VLD_NMRO_PGOS = 0. | PRC_REFLEJAR_RECUPERACION_EN_DEUDA |
| RN-178 | Forma | adaptada | persistencia | Todo concepto del siniestro debe tener fila en VLRES_DDAS (valor constituido si VPR_ESTDO_CNTA='S', avisado en los demás; origen 'G', VLD_NMRO_PGOS=2). Ante error, deshacer la transacción y devolver error. | PRC_INSERTAR_VALORES_DEUDA_FALTANTES |
| RN-NEW-102 | Forma | adaptada | integracion | Antes de generar la deuda (FU_ACTUALIZA_DEUDA, R-G6-012), registro invoca VALIDAR_CUOTA del paquete de liquidación (dueña de la lógica: R-G1-034 y R-G1-036). No se invoca VALIDA_CNCPTO_SIN: se replica lo que hace hoy la forma (H-06, DA-06). | PRC_INVOCAR_VALIDAR_CUOTA |
| RN-151 | Forma | directa | integracion | Tras VALIDAR_CUOTA y VALIDA_CNCPTO_SIN (F13) la deuda debe generarse correctamente: FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) debe retornar TRUE; si no, se limpia la forma. Si VALIDAR_DEUDA <> 'N' se muestra 'Error creando deuda.'\|\|SQLERRM. | PRC_VERIFICAR_DEUDA_GENERADA |
| RN-152 | Forma | directa | precondicion | Debe existir al menos un registro en VLRES_DDAS de la solicitud y fecha de mora. El mensaje concatena sqlerrm que no corresponde a un error en ese punto. Cualquier excepción del bloque muestra 'error consultando valores deudas de la solicitud '\|\|sqlerrm. | PRC_VERIFICAR_DEUDA_GENERADA |
| RN-NEW-104 | Forma | adaptada | precondicion | Al guardar, si el siniestro no tiene ningún concepto en VLRES_SNSTROS se rechaza la operación con el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique'. Es el resultado que la forma produce hoy (la deuda no se crea y se descarta), con el mensaje de la intención original. | PRC_VALIDAR_CONCEPTOS_MINIMOS |
| RN-154 | Forma | directa | calculo | Si se insertó ajuste de canon, la deuda del concepto '01' aumenta en VR_DIF_CANON * VSN_PRDOS; igual para la cuota (concepto '02', VR_DIF_CUOTA) si INSERTA_CUOTA = 'S'. El WHERE usa :SNA_NMRO_ITEM y :SNA_FCHA_SNSTRO como solicitud y mora. | PRC_AJUSTAR_DEUDA_CANON_CUOTA |
| RN-NEW-96 | Forma | directa | persistencia | FU_ACTUALIZA_DEUDA, borrado previo: suma VLD_VLOR_PGDO_AFNZDO como total ya pagado y borra de VLRES_DDAS los conceptos cuyo VPR_ESTDO_CNTA no sea 'D' y que no tengan recibo en ESTADO_CTA_RCBOS/PRDCTO_RCDO. Un error pone el resultado en FALSE. | PRC_RECONSTRUIR_DEUDA_VALORES |
| RN-NEW-97 | Forma | directa | calculo | FU_ACTUALIZA_DEUDA, valor de deuda por concepto de VLRES_SNSTROS (sin recibo, orden VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR). Si constituido <> 0: amparo <> '01' => menor entre avisado y constituido; amparo '01' => avisado si VPR_TPO_VLOR='R', constituido en otro caso. Si constituido = 0: avisado si 'R', 0 en otro caso. | PRC_CALCULAR_DEUDA_POR_CONCEPTO |
| RN-NEW-98 | Forma | directa | calculo | FU_ACTUALIZA_DEUDA, reparto de lo ya pagado/afianzado: el total previo se asigna secuencialmente por concepto, hasta el valor de cada concepto, y se descuenta del saldo por repartir. | PRC_CALCULAR_DEUDA_POR_CONCEPTO |
| RN-NEW-99 | Forma | directa | persistencia | FU_ACTUALIZA_DEUDA, upsert (solo si VALOR > 0): UPDATE suma VALOR a VLD_VLOR_CNSTTDO (WHERE sin VLD_FCHA_MRA); si no existe fila, INSERT en VLRES_DDAS con pagado = VALOR_PGDO_AFNZDO, usuario de entrada (P_USUARIO; la forma guardaba USER de la base), SYSDATE, origen 'G' y VLD_NMRO_PGOS = 1 (otras unidades usan 0 y 2). INSERT posicional: en el diseño usar lista de columnas. | PRC_RECONSTRUIR_DEUDA_VALORES |
| RN-NEW-100 | Forma | directa | precondicion | FU_ACTUALIZA_DEUDA, verificación final (Mantis 24735, GGM 25/03/2014): si tras reconstruir no hay filas en VLRES_DDAS (cuenta con :DVA_NMRO_SLCTUD y :DVA_FCHA_MRA, no con los parámetros) retorna FALSE y muestra error con TRUE. | PRC_VERIFICAR_DEUDA_GENERADA |
| RN-174-B | Forma | adaptada | integracion | Tras insertar un concepto '01' o '02', el paquete de registro invoca la generación de liquidación del paquete de liquidación (dueña de la lógica: R-G1-041 y R-G1-042 a R-G1-048). Registro no reimplementa PR_ENVIA_LIQUIDACION y propaga el error del paquete de liquidación como rechazo con mensaje genérico. | PRC_INVOCAR_LIQUIDACION_ALTA |
| RN-NEW-91 | Forma | adaptada | integracion | Si cambia el valor avisado de un concepto '01' o '02', registro invoca el cambio de liquidación del paquete de liquidación cuando el aviso es de aumento (SNA_DSCRPCION_ESTDO = 'A') y la generación de liquidación en otro caso (dueña de la lógica: R-G1-040). Registro no reimplementa PR_CAMBIA_LIQUIDACION ni PR_ENVIA_LIQUIDACION; cualquier error se devuelve como rechazo con mensaje genérico. | PRC_INVOCAR_LIQUIDACION_CAMBIO |
| RN-179 | Forma | adaptada | persistencia | El siniestro nuevo se registra en SNSTROS_NUEVOS (fecha de pago, póliza, item, mora, siniestro, ramo, '01', 'S', usuario de entrada, SYSDATE); duplicado se ignora; otro error deshace la transacción y devuelve error. | PRC_REGISTRAR_SINIESTRO_NUEVO |
| RN-180 | Forma | directa | calculo | Al final de POST-UPDATE, si el siniestro ya no tiene ningun concepto '01' en VLRES_SNSTROS, el siniestro nuevo se marca como tipo 'R' (recuperacion) en SNSTROS_NUEVOS. | PRC_REGISTRAR_SINIESTRO_NUEVO |
| RN-155-A | Forma | directa | integracion | Se obtiene el responsable de cobro del siniestro (SNA_NMROID_CBRDOR, SNA_TPOID_CBRDOR) y el número de alistamiento, uniendo AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO y DEUDAS_CLIENTES (GGM 23/06/2011). NO_DATA_FOUND y otros errores limpian la forma. | PRC_COPIAR_RESPONSABLE_COBRO |
| RN-155-B | Forma | directa | persistencia | El responsable de cobro se copia a CARPETA_UBICACION (tipo e id responsable, usuario y fecha de modificación) por número de alistamiento. Si V_ERROR = 'N' informa éxito. Esta actualización se hace aquí porque dejarla en el paquete de ubicación exige un rollback (GGM 23/06/2011). | PRC_COPIAR_RESPONSABLE_COBRO |
| RN-162 | Forma | adaptada | estado | Si el vencimiento del límite <= mora, el resultado incluye la advertencia 'El siniestro quedara Objetado por Cobertura de Indemnización.. <fecha>' y se procede a objetar. | PRC_OBJETAR_POR_LIMITE |
| RN-163 | Forma | adaptada | integracion | Invocar PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(solicitud, siniestro, mora, amparo '01', ramo CNF_RAMO, estado, 0, '03', 'S', OUT VMENSAJE); si VMENSAJE no es nulo, deshacer la transacción y devolver error. | PRC_OBJETAR_POR_LIMITE |
| RN-164 | Forma | directa | precondicion | Solo las pólizas de tipo 'C' (PLZAS.POL_TPOPLZA) generan reserva. Antes se hace GO_BLOCK('VSN') y FIRST_RECORD. Sin EXCEPTION: NO_DATA_FOUND de la póliza aborta el trigger. | PRC_CALCULAR_RESERVA |
| RN-165 | Forma | directa | calculo | La reserva es la suma de DRV_ASGRDO (valor asegurado) de los conceptos '01' y '02' de los registros del bloque VSN, recorridos con NEXT_RECORD hasta LAST_RECORD, sin filtro por amparo. La variable se llama V_DRV_VLOR_CNSTTDO pero acumula el valor asegurado. | PRC_CALCULAR_RESERVA |
| RN-166 | Forma | directa | precondicion | Solo se registra la reserva si el total acumulado es distinto de cero. | PRC_CALCULAR_RESERVA |
| RN-167 | Forma | adaptada | integracion | Si PRC_INGRESO_RESERVA devuelve mensaje, deshacer la transacción, no crear el siniestro y devolver error 'Error al Ingresar Reserva del Siniestro. <mensaje> No Se Crea Siniestro.'. | PRC_INGRESAR_RESERVA |
| RN-NEW-49 | Forma | adaptada | persistencia | La API de anulación ejecuta ANULAR_SINIESTRO y confirma la transacción sin pedir confirmación; devuelve código de resultado exitoso con 'El siniestro ha sido anulado'. No usa FECHA_PAGO ni consulta el OUT MENSAJE. | PRC_ANULAR_SINIESTRO |
| RN-158 | Forma | adaptada | integracion | La API confirma la transacción una sola vez al final; ante errores previos deshace y no confirma. | PRC_REGISTRAR_SINIESTRO |

### Reglas descartadas (110)

| Id | Descripción | Motivo |
|---|---|---|
| R-G1-008 | TRAER_ULTIMO_AUMENTO está comentada en DVA POST-QUERY por lentitud (GGM 09/10/2014); no se ejecuta. | vigente=false: TRAER_ULTIMO_AUMENTO comentada por lentitud. |
| R-G1-023 | PRE-QUERY de SNA: si el usuario digita DSP_CAS_DSCRPCION en ENTER-QUERY, restringe SNA por subconsulta sobre CAUSAS_SNSTRO (CAS_DSCRPCION LIKE). | ui: restricción de ENTER-QUERY por descripción de causa. |
| R-G1-025 | Al validar DVA_NMRO_SLCTUD se reinician las marcas POLIZA_DESEMPLEO, PRDO_CARENCIA y MARCA_POLIZA antes de revalidar. | Reinicio de variables de pantalla; el paquete calcula las marcas en cada llamada. |
| R-G1-032 | Rama ESTADO NOT IN ('V','P') de póliza individual: el MOSTRAR_MENSAJE está comentado y la rama ejecuta null; el estado de la póliza no genera bloqueo. | vigente=false: rama con mensaje comentado que ejecuta null. |
| R-G1-035 | Verificación anterior del saldo de la póliza individual por CRTFCDOS.CER_VLOR_SLDO (SUM > 0 bloquea) comentada; reemplazada por FUN_VALIDA_PAGO_PLZA. | vigente=false: verificación por CRTFCDOS comentada, reemplazada por FUN_VALIDA_PAGO_PLZA. |
| R-G1-044 | Alerta de límite especial de la solicitud (uriel garcia 28/04/2010) con pkg_analisis.fun_ValorLmteSlctud comentada; no está activa. | vigente=false: alerta de límite especial comentada. |
| R-G1-052 | Al validar SNA_FCHA_AVSO se recalcula SNA_FCHA_PGO y SNA_PRDO con PKG_SINIESTROS.FUN_FCHA_PAGO; error de la función aborta (tipo 'e', TRUE); fecha nula aborta con 'No encontro fecha de pago ..' (tipo 'E', TRUE). | duplicada de R-G1-048 y R-G1-051 (mismo cálculo y rechazo en otro trigger). |
| R-G1-066 | Repetición de la regla de 180 días de la fecha de mora al salir con KEY-NEXT-ITEM (el mensaje dice 'a 6 meses' en lugar de 'que 6 meses'). | duplicada de R-G1-063 (misma regla de 180 días en otro trigger). |
| R-G1-069 | Sadith 31/08/2023: la misma validación de 'mora más reciente' se duplica en VERIFICAR_SIN_ANTERIOR (mismas consultas, sin indemnizar con fecha de mora hacia atrás de un siniestro vigente). Informa con FALSE y EXIT_FORM(NO_COMMIT,FULL_ROLLBACK). | duplicada de R-G1-068 (misma validación en VERIFICAR_SIN_ANTERIOR). |
| R-G1-079 | Variante de la validación de liquidaciones con LQT_ESTDO_LQDCION = '01' (validar si hay otro siniestro nuevo, Sadith 31/08/2023) comentada; no se ejecuta. | vigente=false: variante comentada. |
| R-G1-080 | TRAER_PERIODOS (MANTIS 67825) calcula períodos de mora como días (FU_RESTA_MES30 hasta el fin del período actual de PKG_SINIESTROS.FUN_CONSULTA_PERIODO) / 30. No se invoca desde los triggers de la forma; el parámetro OUT P_PERIODO nunca se asigna y la rama PERIODOS := 1 es inalcanzable (H-11). | vigente=false: TRAER_PERIODOS no se invoca y su salida nunca se asigna (H-11). |
| R-G1-083 | Commit implícito del bloque SNA: INSERT del aviso con la solicitud (SNA_NMRO_ITEM), la fecha de mora (SNA_FCHA_SNSTRO) heredadas del maestro DVA, la fecha de aviso copiada de DRV_FCHA_AVISO y la póliza, clase y ramo asignados en FU_VALIDA_SOLICITUD. El resto de columnas y defaults del aviso (PRE-INSERT SNA) las extrae la llamada de F5. | DA-15: duplicada de R-G2-090, que es el INSERT completo de AVSOS_SNSTROS. Este era un INSERT parcial (6 columnas) y faltaban 13 columnas NOT NULL. |
| R-G1-084 | Commit implícito del bloque SNA: UPDATE del aviso cuando cambia la fecha de aviso (SNA_FCHA_AVSO, Copy Value from Item DRV_FCHA_AVISO) o la póliza. | DA-04: duplicada de R-G2-091. Además incluía SNA_NMRO_PLZA, SNA_CLSE_PLZA y SNA_RAM_CDGO, que en el .fmt tienen Update Allowed = No y no se pueden actualizar. |
| R-G2-002 | Misma validación de doble reporte al insertar la deuda DVA (RN-031 aplica a PRE-INSERT de DVA, SNA, AMS y VSN; aquí la rama DVA). | duplicada de R-G2-001 (misma validación RN-031 en PRE-INSERT de DVA). |
| R-G2-005 | ACT_CONSEC solo se invoca en PRE-INSERT cuando SNA_NMRO_SNSTRO es nulo. Cualquier excepción se muestra con el SQLERRM tal cual (doble manejo con el de ACT_CONSEC). | duplicada de R-G2-004 (condición de invocación y doble manejo de errores del mismo consecutivo). |
| R-G2-023 | PRE-DELETE de SNA llama CGRI$CHK_AVSOS_SNSTROS con P_CHECK_BOTH = FALSE; como la rutina solo valida cuando el parámetro es TRUE, en PRE-DELETE no ejecuta ninguna comprobación. | Sin efecto: CGRI$CHK_AVSOS_SNSTROS con P_CHECK_BOTH=FALSE no comprueba nada; cubierta por R-G2-022. |
| R-G2-025 | PRE-DELETE de DVA llama la verificación con P_CHECK_BOTH = FALSE; sin efecto porque la rutina solo valida con TRUE. | Sin efecto: verificación con P_CHECK_BOTH=FALSE; cubierta por R-G2-024. |
| R-G2-028 | Mismo control de abonos (RN-043) con la rama TOO_MANY_ROWS, que también bloquea la anulación. Un SUM sin GROUP BY nunca produce TOO_MANY_ROWS ni NO_DATA_FOUND, así que estas ramas no se alcanzan; con VALOR nulo la condición VALOR > 0 no bloquea. | duplicada de R-G2-027 (RN-230): rama TOO_MANY_ROWS inalcanzable con SUM sin GROUP BY. |
| R-G2-031 | Entrada duplicada del catálogo para el mismo control de pagos a la inmobiliaria (equivale a RN-044). | duplicada de R-G2-030 (RN-231 es entrada duplicada del catálogo). |
| R-G2-035 | Entrada duplicada del catálogo para el mismo control de estado '02' (equivale a RN-045). | duplicada de R-G2-034 (RN-233 es entrada duplicada del catálogo). |
| R-G2-044 | Al duplicar un SNA el sumario SUM_SNA_* se ajusta restando el valor previo guardado (SVE_*). | ui: ajuste de sumario de pantalla al duplicar registro (KEY-DUPREC). |
| R-G2-045 | Al limpiar un SNA: si la fila era nueva se resta el valor previo; si existía en BD (ROWID) se vuelve a sumar el valor de BD al sumario. Si la fila ya no existe, avisa. | ui: ajuste de sumario de pantalla al limpiar registro (KEY-CLRREC). |
| R-G2-046 | Al borrar un SNA se guarda el valor previo en SVE_* y luego el sumario se reduce por ese valor. | ui: ajuste de sumario de pantalla al borrar registro (KEY-DELREC); los sumarios los calcula R-G1-022. |
| R-G2-047 | Al limpiar el bloque SNA se aborta si el bloque queda CHANGED y se recalculan los sumarios con SUM sobre AVSOS_SNSTROS por fecha de mora y solicitud. | ui: limpiar bloque y recalcular sumarios de pantalla (KEY-CLRBLK). |
| R-G2-048 | Al consultar SNA se calculan los sumarios con SUM sobre los avisos de la solicitud y fecha de mora; avisa que no son exactos si la consulta es restrictiva. | ui: advertencia de sumarios en consulta restringida; duplicada de R-G1-022. |
| R-G2-049 | Si DVA_CLSE_PLZA ya está cargada, un registro SNA nuevo hereda clase, número de póliza y ramo y pone GLOBAL.DIRECCION en 'N'. | duplicada de R-G2-013 (herencia de póliza, clase y ramo al aviso); GLOBAL.DIRECCION es estado de pantalla. |
| R-G2-051 | ORA-02291 con SNA_CAS_FK: la combinación causa y ramo no existe. | duplicada de R-G2-081 (causa y ramo deben existir); aquí solo es el mapeo de ORA-02291 SNA_CAS_FK. |
| R-G2-059 | Error de Forms 41105: para buscar avisos debe existir un registro de deuda. | Error de Forms 41105 de navegación (buscar avisos sin registro de deuda); en la API deuda y aviso se registran juntos. |
| R-G2-060 | Error de Forms 41106: para insertar avisos debe existir un registro de deuda (el mensaje no lleva espacio tras los dos puntos). | Error de Forms 41106 de navegación (insertar aviso sin registro de deuda); en la API se registran juntos. |
| R-G2-061 | ORA-00001 con DVA_PK: muestra el mensaje con tipo E y FALSE; la función retorna TRUE y el ON-ERROR cancela con FORM_TRIGGER_FAILURE. | duplicada de R-G1-067 (RN-025: ya existe deuda con la misma solicitud y mora); aquí es el mapeo de DVA_PK. |
| R-G2-067 | Para cualquier otro código de error del servidor la función retorna FALSE y el ON-ERROR del bloque sigue con las llaves propias del bloque. | Control de flujo interno del manejador de errores de la forma (RETURN FALSE); sin efecto de negocio. |
| R-G2-068 | Antes de clasificar el error se descartan los errores recursivos ORA-00604 de la pila. Solo aplica cuando err_type = 'FRM' y err_code es 40506, 40508, 40509 o 40510. | Manejo de pila de errores de Forms (ORA-00604); sin efecto de negocio. |
| R-G2-069 | ORA-02291 cuya constraint no es SNA_RMO_FK ni SNA_CAS_FK: se muestra el texto del servidor y se cancela con FORM_TRIGGER_FAILURE. Después del bloque ORA-02291 el flujo continúa a la evaluación de ORA-02292. | Manejo genérico de ORA-02291 de Forms; cubierto por R-G2-065. |
| R-G2-070 | ORA-02292 con err_code 40510 y una constraint distinta de las siete conocidas, o con err_code 40509: se muestra el texto del servidor y se cancela. | Manejo genérico de ORA-02292 de Forms; cubierto por R-G2-065. |
| R-G2-071 | Error de Forms no clasificado: se muestra tipo, código y texto de Forms y se cancela. MENSAJE_INFORMATIVOS, que sigue al bloque, es inalcanzable porque todas las ramas terminan en RAISE (inferido). | Error de Forms no clasificado; pantalla pura. |
| R-G2-072 | MENSAJE_ERRORES (primera línea del ON-ERROR) con error de Forms 40100 (solo si NOT FORM_SUCCESS): alerta MSG_PRECAUCION y cancela. | Código de error de Forms 40100 (primer registro); pantalla pura. |
| R-G2-073 | MENSAJE_ERRORES con ERROR_CODE 40102. | Código de error de Forms 40102; pantalla pura. |
| R-G2-074 | MENSAJE_ERRORES con ERROR_CODE 40103. | Código de error de Forms 40103; pantalla pura. |
| R-G2-075 | MENSAJE_ERRORES con ERROR_CODE 40202. | Código de error de Forms 40202 (campo obligatorio digitado); pantalla pura, la API valida con parámetros obligatorios. |
| R-G2-076 | MENSAJE_ERRORES con ERROR_CODE 41000. | Código de error de Forms 41000; pantalla pura. |
| R-G2-077 | MENSAJE_ERRORES con ERROR_CODE 41004. | Código de error de Forms 41004; pantalla pura. |
| R-G2-078 | MENSAJE_ERRORES con ERROR_CODE 41045. | Código de error de Forms 41045; pantalla pura. |
| R-G2-079 | MENSAJE_ERRORES con ERROR_CODE 41830. | Código de error de Forms 41830 (LOV sin datos); pantalla pura. |
| R-G2-082 | No se puede borrar la deuda DVA si existen avisos para esa solicitud y fecha de mora. Solo valida con P_CHECK_BOTH = TRUE (desde KEY-DELREC). | duplicada de R-G2-024 y R-G2-020 (no borrar deuda con avisos). |
| R-G2-083 | No se puede borrar un aviso si existen ajustes para ese ramo y siniestro. Solo valida con P_CHECK_BOTH = TRUE. | duplicada de R-G2-058 (aviso con ajustes AJSTES_SNSTROS no se borra); RN-265 es la rutina CGRI de la misma comprobación. |
| R-G2-086 | Bloque comentado del PRE-INSERT de DVA que exigía conceptos en VSN antes de guardar. No está activo. | vigente=false: bloque comentado del PRE-INSERT de DVA. |
| R-G2-088 | INSERTAR_LIMITE en SNA POST-INSERT está comentado (GGM 17/03/2011): el insert del límite pasó a un trigger de BD sobre VLRES_SNSTROS. | vigente=false: INSERTAR_LIMITE comentado (pasó a un trigger de BD). |
| R-G2-089 | KEY-COMMIT ejecuta POST antes de las validaciones de deuda; POST dispara los POST-INSERT, entre ellos SNA POST-INSERT que llama GUARDAR_ARRENDATARIOS (H-22). | Orden de ejecución de pantalla (POST antes de validaciones, H-22); en la API las validaciones van antes de cualquier persistencia. |
| R-G2-092 | Commit implícito del bloque DVA: INSERT de una deuda nueva con los valores por defecto de PRE-INSERT. | duplicada de R-G1-081 (INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS). |
| R-G2-097 | El bloque ARR (ARRNDTRIOS) también es de solo consulta según la documentación. La documentación aclara que ningún trigger abre WINDOW3 ni navega a ARR (posible resto de una versión anterior). | El bloque ARR no se usa: ningún trigger abre WINDOW3 ni navega a él (posible resto de versión anterior). |
| R-G2-098 | El nombre del arrendatario retirado no se guarda: se obtiene con PK_TERCEROS.F_NOMBRES(número, tipo de identificación) en el POST-QUERY. | duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; retirados). |
| R-G2-099 | El nombre del arrendatario vigente se obtiene con PK_TERCEROS.F_NOMBRES(número, tipo de identificación) en el POST-QUERY. | duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; vigentes). |
| R-G2-100 | Desde DRC, el botón SALIR exige la dirección del inmueble. Con dirección oculta la vista y la ventana y va al bloque SNA. El mensaje es E con FALSE, de modo que no levanta FORM_TRIGGER_FAILURE. | duplicada de R-G2-105 (dirección del inmueble obligatoria); aquí es el botón SALIR de DRC (navegación). |
| R-G2-119 | Commit implícito: DDAS_ARRNDTRIOS, DIRECCIONES y SLCTDES_ENVIAR_AREAS no son tablas base de la forma. Sus INSERT los hace GUARDAR_ARRENDATARIOS (ver reglas de arrendatarios); no hay UPDATE ni DELETE en este flujo. | duplicada de R-G2-116, R-G2-108 y R-G2-112 (resumen de sus INSERT). |
| R-G2-123 | Al insertar una deuda nueva la fecha de desocupación se inicializa en NULL. | duplicada de R-G2-084 (fecha de desocupación NULL al insertar la deuda). |
| R-G2-124 | Al volver de IDSCPCION, si GLOBAL.FCHA_DSCPCION trae fecha se convierte con TO_DATE(...,'DD/MM/YYYY'), se asigna a DVA_FCHA_DSCPCION con MESSAGE_LEVEL 20 (luego se fuerza 0) y se re-ejecuta la consulta de DVA, que descarta la asignación de pantalla. | Retorno de la forma llamada IDSCPCION por GLOBAL.FCHA_DSCPCION; la reconsulta descarta la asignación de pantalla. |
| R-G2-125 | Antes de llamar IDSCPCION, si el formulario está CHANGED se hace PR_COMMIT(0). Luego GLOBAL.SOLICITUD := :DVA_NMRO_SLCTUD y CALL_FORM('IDSCPCION', hide, no_replace, no_query_only) con 8 parámetros: módulo, usuario, nombre de módulo, compañía, sucursal, nombre de compañía, nombre de sucursal y permisos (el valor de PERMISO). | Navegación: PR_COMMIT y CALL_FORM('IDSCPCION'). |
| R-G2-126 | Commit implícito del bloque DVA: UPDATE de DVA_FCHA_DSCPCION (columna con UPD NUL en TABLE USAGES). La persistencia real de la fecha la hace la forma IDSCPCION (no visible) o el UPDATE automático de la forma al guardar. | DA-03: la fecha de desocupación la escribe PKG_NVDDES_INDMNZCNES.PRC_DESOCUPA (UPDATE de DVA_FCHA_DSCPCION y del estado del aviso a '05'), que invoca la forma IDSCPCION. IRGSTROSNSTROS solo abre esa forma y vuelve a consultar. Este paquete no la escribe; al crear la deuda queda NULL (R-G2-084). |
| R-G3-005 | Los amparos adicionales '02'-'05' requieren que el inmueble este desocupado (DVA_FCHA_DSCPCION no nula); si no, error con raise. Se evalua despues de marcar GLOBAL.ADICIONALES. | duplicada de R-G2-122 (misma condición de desocupación para amparos '02'..'05'). |
| R-G3-006 | PR_TIPO_DE_PRIMA obtiene el tipo de tarifa (TAP_TPO_TSA) del amparo desde TRFA_AMPROS_PRDCTO filtrando por amparo, ramo del amparo, sucursal y compania de los parametros. Se invoca al final de WHEN-VALIDATE-ITEM de AMS_CDGO_AMPRO y en POST-QUERY de AMS. 'M' significa mensual (periodos x 30 dias) en PR_VALIDA_CONCEPTO. El cursor C_trfa_ampros_prdcto nunca se cierra (CLOSE ausente) y usa P_CODIGO_SUCURSAL del parametro (por defecto 2501). | duplicada de R-G1-017 (PR_TIPO_DE_PRIMA). |
| R-G3-007 | Si no hay tarifa para el amparo, PR_TIPO_DE_PRIMA informa (no levanta error) y asigna el tipo de tarifa 'U' por defecto. | duplicada de R-G1-017 (tarifa 'U' por defecto). |
| R-G3-012 | No se puede insertar un amparo si el siniestro esta reportado en doble (SNSTRO_DOBLE = 'S'). Solo se evalua si el formulario no esta en modo consulta (System.Form_Status distinto de 'QUERY'). Error con raise TRUE. | duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar). |
| R-G3-013 | No se puede borrar el registro padre AMS mientras exista un concepto en el bloque detalle VSN. | duplicada de R-G2-019 (amparo no se borra con conceptos hijos). |
| R-G3-016 | En cada fila de amparo consultada se re-valida que el codigo de amparo exista en AMPROS_PRDCTO (CGFK$CHK_AMS_AMS_APR_FK); NO_DATA_FOUND levanta error con FORM_TRIGGER_FAILURE. Las excepciones propias de la unidad (amparo '02'/'03', amparo no existente) se manejan dentro de CGFK$CHK_AMS_AMS_APR_FK con CGTE$OTHER_EXCEPTIONS. | duplicada de R-G3-001 y R-G1-016 (re-validación del amparo existente al consultar). |
| R-G3-017 | En POST-QUERY de AMS se resuelve el significado del estado del amparo (MEAN_AMS_ESTDO) con el dominio ESTADO_SINIESTRO de CG_REF_CODES; si no se encuentra queda nulo. Referenciado en 3.4 como RN-075 (otra funcionalidad). | duplicada de R-G1-011 (significado de AMS_ESTDO). |
| R-G3-018 | En POST-QUERY de AMS, tras validar el amparo, se invoca PR_TIPO_DE_PRIMA para cargar el tipo de tarifa del amparo consultado. | duplicada de R-G1-017 (PR_TIPO_DE_PRIMA al consultar). |
| R-G3-023 | FK AMS_APR_FK: si el insert/update viola la clave padre (ORA-02291) por constraint AMS_APR_FK, se muestra mensaje propio con message (no MOSTRAR_MENSAJE) y se levanta FORM_TRIGGER_FAILURE. Para otras constraints se muestra el texto del servidor. | duplicada de R-G3-003 (el amparo debe existir); aquí es el mapeo de ORA-02291 AMS_APR_FK. |
| R-G3-024 | Para buscar amparos (codigo de forma 41105) debe existir un registro de aviso de siniestro en SNA. | Error de Forms 41105 de navegación (buscar amparos sin aviso). |
| R-G3-025 | Para insertar amparos (codigo de forma 41106) debe existir un registro en avisos de siniestros. El texto del mensaje en el codigo es 'en Avisos Siniestros' (el catalogo lo resume). | Error de Forms 41106 (insertar amparos sin aviso); en la API los amparos se registran con el aviso. |
| R-G3-026 | El ON-ERROR de AMS invoca MENSAJE_ERRORES al inicio y MENSAJE_INFORMATIVOS al final (plantilla). Para errores no reconocidos muestra el mensaje por defecto 'tipo-codigo: texto' con message y levanta FORM_TRIGGER_FAILURE. Los errores 40506, 40508, 40509 y 40510 pasan por CGTE$CHECK_CONSTRAINT_VIO y CGTE$POP_ERROR_STACK (librerias del generador; no visibles). | ui: manejador de errores de Forms del bloque AMS. |
| R-G3-027 | Teclas anuladas en el bloque AMS (cuerpo solo null;): KEY-CLRBLK (limpiar bloque), KEY-DUPREC (duplicar registro) y KEY-DUP-ITEM (duplicar item) no permiten la operacion (H-10). | ui: teclas anuladas en AMS (H-10). |
| R-G3-028 | PR_VALIDA_AMPARO duplica la validacion de AMS_CDGO_AMPRO (RN-081/RN-082 y PR_TIPO_DE_PRIMA) sin asignar GLOBAL.ADICIONALES := 'S'. No tiene invocadores en el fuente (H-04, Observaciones B #4): codigo muerto probable. | vigente=false: PR_VALIDA_AMPARO sin invocadores (H-04). |
| R-G4-003 | Se resuelve la póliza, clase, ramo y póliza SIMON de la solicitud con IBUSCA_POLIZA (código no visible). Solo V_RESUL se usa después (decide si se invoca UP_VLDAR_RGSTRO_SNSTRO); las demás salidas V_* quedan sin uso. La misma llamada existe en PR_BUSCAR_RSGOS_VGNTES_DIF_MRA. | duplicada de R-G1-029 (IBUSCA_POLIZA); solo V_RESUL se usa después. |
| R-G4-011 | Rama lógicamente inalcanzable: el ELSE externo ya implica que la mora es menor que RVI_FCHA_DSDE_ACTUAL, por lo que el IF interno 'mora < RVI_FCHA_DSDE_ACTUAL' siempre se cumple y su ELSE (asignar póliza del riesgo vigente y BUSCA_ESTUDIO) nunca se ejecuta. | Rama inalcanzable: el IF interno 'mora < RVI_FCHA_DSDE_ACTUAL' siempre se cumple dentro del ELSE externo. |
| R-G4-017 | Si la solicitud no está en riesgos vigentes ni tiene recibo a la fecha de mora, se invoca BUSCA_ESTUDIO para verificar si fue estudiada alguna vez; si sí, se recibe el siniestro. | duplicada de R-G4-018 (invocación de BUSCA_ESTUDIO cuando no hay riesgo vigente ni recibo). |
| R-G4-022 | Al finalizar PR_BUSCAR_RSGOS_VGNTES se restablecen GLOBAL.GENERA = 'N' (se reactivan las validaciones de VSN) y GLOBAL.PRIMER = 'S', y el foco regresa al ítem DVA_FCHA_MRA. | Restablecimiento de banderas y foco de pantalla (GENERA, PRIMER, GO_ITEM). |
| R-G4-039 | Mensaje informativo en el ELSE del IF interno 'mora < RVI_FCHA_DSDE_ACTUAL', que repite la condición ya implícita en el ELSE externo; la rama es lógicamente inalcanzable. | Rama inalcanzable: repite la condición implícita del ELSE externo (mensaje informativo). |
| R-G4-058 | Al terminar el cambio de mora, si IBUSCA_POLIZA devolvió resultado (V_RESUL) se invoca UP_VLDAR_RGSTRO_SNSTRO. Luego se restablecen GLOBAL.GENERA = 'N' y GLOBAL.PRIMER = 'S', el foco va a VSN_CNCPTO_VLOR (no a DVA_FCHA_MRA, comentado) y GLOBAL.CAMBIO_FECHA = 'S'. | duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO al terminar la carga); el resto es restablecimiento de banderas y foco de pantalla. |
| R-G4-061 | Rama inalcanzable de TRAER_PERIODOS: con PERIODOS = 0 y mora menor que SNA_FCHA_AVSO, la condición adicional (MORA - SNA_FCHA_AVSO) >= 5 es siempre falsa (la resta es negativa), por lo que PERIODOS := 1 nunca se asigna. | Rama inalcanzable de TRAER_PERIODOS (resta negativa >= 5 es siempre falsa). |
| R-G5-003 | PRE-TEXT-ITEM de DVA_DIAS_DSFSE y de DVA_VLOR_DSFSE guarda el valor previo en ANT_DIAS_DSFSE / ANT_VLOR_DSFSE, que luego se usan para detectar el cambio y ajustar acumulados. | ui: guarda valores previos en variables de pantalla (ANT_*); el paquete los lee de BD. |
| R-G5-014 | Incoherencia de redondeo en INSERTAR_RECUPERACION: el UPDATE usa ROUND(DIAS/30) y el INSERT usa DIAS/30 sin redondeo (gotcha 2 de F12). Se registra tal cual. | duplicada de R-G5-013 (hallazgo de redondeo registrado allí). |
| R-G5-015 | La recuperacion debe quedar tambien en VLRES_DDAS para que el recibo la despliegue (Mantis 67821). El catalogo atribuye esta regla a INSERTAR_RECUPERACION, pero el codigo de INSERTAR_RECUPERACION no toca VLRES_DDAS: solo lo hace CALCULAR_DESFASE (ver R-G5-010). Gana el codigo. | duplicada de R-G5-010 (RN-203: el código está en CALCULAR_DESFASE, no en INSERTAR_RECUPERACION). |
| R-G5-017 | Despues de insertar el amparo (AMS), si GLOBAL.INSERTAR_RECUPERACION = 'S' (lo activa PR_BUSCAR_RSGOS_VGNTES en retiro con mas de un periodo) se invoca INSERTAR_RECUPERACION con los dias y el valor de desfase de la deuda (ver RN-105 en otro grupo). Cualquier error se muestra con prefijo ' 2 ' y aborta. | duplicada de R-G3-014 (RN-105: INSERTAR_RECUPERACION tras insertar el amparo). |
| R-G5-026 | PRE-TEXT-ITEM de VSN_PRDOS guarda en AMS.SVE_VSN_VLOR_AVSDO y AMS.SVE_VSN_VLOR_CNSTTDO los totales actuales del concepto, para restarlos al recalcular los acumulados. | ui: guarda valores previos en SVE_VSN_* de pantalla. |
| R-G5-028 | Rama comentada de RN-086: si GLOBAL.VLDO = 'N' pedia cambiar los periodos del canon cambiando la fecha de mora (MOSTRAR_MENSAJE tipo E). Esta deshabilitada en el fuente. | vigente=false: rama comentada de RN-086. |
| R-G5-030 | Al entrar a un registro VSN (WHEN-NEW-RECORD-INSTANCE de VSN_PRDOS), si GLOBAL.VLDO = 'S' (siniestro recortado a un periodo por vigencia SIMON) se ejecuta UP_VLDAR_RGSTRO_SNSTRO. | duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO); aquí es el disparo al entrar a un registro de pantalla. |
| R-G5-038 | En aviso con aumento (SNA_DSCRPCION_ESTDO = 'A'), antes de actualizar se recalculan los totales constituido y avisado como DRV_VLOR_AVSDO x VSN_PRDOS (el aumento se borra y queda solo el inicial). El constituido se calcula con el valor avisado mensual, no con DRV_VLOR_CNSTTDO. | duplicada de R-G5-037 (RN-170 es el mismo cálculo del PRE-UPDATE con marca 'A'). |
| R-G5-056 | Borrado en cascada de las tablas de aumentos y liquidacion al borrar un concepto: FU_BORRA_AMNTOS borra AMNTOS_SNSTROS por siniestro, ramo, solicitud y concepto (error aborta). FU_BORRA_LIQ borra VLRES_LQDCION del periodo SNA_PRDO y concepto cuando existe detalle LQDCNES_DTLLE en estado '01' para el siniestro (error aborta); luego borra LQDCNES_DTLLE y LQDCNES de tipo de liquidacion '04' del periodo, ignorando errores (WHEN OTHERS THEN NULL). El filtro VLQ_TPO_LQDCION = '04' esta comentado en el primer DELETE. | DA-01: duplicada de R-G1-072, R-G1-073 y R-G1-074 del paquete de liquidación, que es dueña del borrado en cascada de aumentos y liquidaciones. Registro la invoca desde R-G5-055. |
| R-G5-058 | RN-229 asigna a F14 el borrado de liquidacion (FU_BORRA_LIQ) y a F11 el disparo desde KEY-DELREC / POST-DELETE. FU_BORRA_AMNTOS, FU_BORRA_LIQ y PR_BORRA_VALOR se invocan solo desde el borrado de VSN. | duplicada de R-G5-055 y R-G5-057 (descripción de la secuencia de borrado). |
| R-G5-059 | Violacion de la FK VSN_VAR_FK (ORA-02291, concepto inexistente en VLRES_AMPRO_PRDCTO) en el ON-ERROR del bloque VSN. Para cualquier otra FK 2291 solo se muestra el mensaje del servidor y se aborta. Para 2292 (hijo encontrado) se muestra el mensaje del servidor y se aborta. | duplicada de R-G5-024 y R-G4-030 (el concepto debe existir y estar permitido); aquí es el mapeo de ORA-02291 VSN_VAR_FK. |
| R-G5-060 | Para buscar o insertar valores del siniestro debe existir un registro en el bloque AMS (errores de Forms 41105 y 41106). El mensaje conserva el error de tipeo 'Regostro'. El tramo posterior con message(...) en ingles es inalcanzable tras MOSTRAR_MENSAJE con raise TRUE. | Error de Forms 41105/41106 de navegación (amparo requerido para buscar o insertar valores); en la API se registran juntos. |
| R-G5-061 | No se permite insertar un concepto VSN cuando el siniestro esta reportado doblemente, salvo que el formulario este en estado QUERY. | duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar). |
| R-G5-062 | CGTE$CHECK_CONSTRAINT_VIO: en toda violacion de unicidad (ORA-00001) o de check (ORA-02290) reinicia :V_ERROR a 'N' y solo la violacion de VSN_PK lo deja en 'S' (KEY-COMMIT lo consulta para decidir si informa 'INFORMACION ACTUALIZADA'; RN-155 en otro grupo). Para VSN_PK muestra mensaje tipo E sin abortar. Otros nombres de PK (DVA_PK, SNA_PK, AMS_PK) tienen sus propios mensajes, fuera de este grupo. Errores 20000-20999 muestran el mensaje del servidor y devuelven TRUE. | duplicada de R-G2-064 (mapeo de ORA-00001 VSN_PK); V_ERROR es bandera de pantalla. |
| R-G5-067 | POST-QUERY de VSN: si VSN_PRDOS > 0 calcula los valores mensuales (DRV_VLOR_AVSDO y DRV_VLOR_CNSTTDO = total / VSN_PRDOS); guarda los totales en AMS.SVE_VSN_VLOR_AVSDO y SVE_VSN_VLOR_CNSTTDO; para conceptos de recuperacion (VPR_TPO_VLOR = 'R') el constituido mensual es el total sin dividir (coherente con RN-171); llama BUSCAR_ASEGURADO para llenar DRV_ASGRDO desde RSGOS_VGNTES_AVLOR. PR_DESCRIBE_CONCEPTO esta comentado: en consulta no se bloquean items por tipo de concepto. | duplicada de R-G1-018, R-G1-019 y R-G1-020 (POST-QUERY de VSN). |
| R-G5-068 | KEY-CLRREC de VSN (limpiar registro): guarda el ROWID (nulo si el registro esta en INSERT) y los valores SVE_VSN_*; ejecuta clear_record con CG$CHK_PACKAGE_FAILURE; si el registro era nuevo resta SVE_VSN_* de AMS_, SNA_ y SUM_SNA_ (avisado y constituido); si ya existia, lee de VLRES_SNSTROS por ROWID y suma a AMS_VLOR_* los valores de BD, y resta los salvados de SNA_ y SUM_SNA_. Si la fila no existe informa (tipo I, FALSE). | ui: KEY-CLRREC de VSN ajusta acumulados de pantalla al limpiar un registro. |
| R-G5-069 | KEY-CLRBLK, KEY-DUPREC y KEY-DUP-ITEM de VSN estan anuladas con null; (H-10). Equivale a operacion no permitida. | ui: teclas anuladas en VSN (H-10). |
| R-G6-003 | Póliza individual (TIPO_POLIZA='I') no puede registrar siniestros si su vigencia final actual es menor o igual a la mora. V_POL_FCHA_HSTA_ACTUAL solo se asigna si SNA_POLIZA_SIMON no es nulo; si es nulo la comparación es UNKNOWN y no bloquea. | duplicada de R-G1-031 (RN-016: póliza individual con vigencia terminada). Hallazgo: aquí V_POL_FCHA_HSTA_ACTUAL solo se asigna si SNA_POLIZA_SIMON no es nulo y la comparación no bloquea. |
| R-G6-004 | No debe existir otro siniestro cercano o doble; se delega en VERIFICAR_SIN_ANTERIOR (reglas en F4). | duplicada de R-G1-064 (invocación de VERIFICAR_SIN_ANTERIOR; sus reglas están en R-G1-068, R-G1-075, R-G1-077 y R-G1-078). |
| R-G6-005 | El rango de la fecha de mora no puede estar ya pagado en otro siniestro. El CLEAR_FORM posterior es inalcanzable porque el mensaje usa TRUE. | duplicada de R-G1-070 y R-G1-071 (rango de mora ya pagado). |
| R-G6-006 | Si se cambió la fecha de mora sin confirmar con Enter (GLOBAL.CAMBIO_FECHA = 'N') no se guarda. | Confirmación con Enter y GLOBAL.CAMBIO_FECHA son de pantalla; el recálculo por cambio de mora lo cubre R-G1-073. |
| R-G6-014 | Se registra el siniestro en SNSTROS_NUEVOS (telegramas y cartas, GGM 03/08/2012) con tipo '01', marca 'S', usuario y SYSDATE. Un duplicado (DUP_VAL_ON_INDEX) se ignora (el POST-INSERT de VSN ya intentó el mismo INSERT). INSERT posicional. | duplicada de R-G5-051 (mismo INSERT en SNSTROS_NUEVOS que ya intenta el POST-INSERT de VSN). |
| R-G6-018 | Cada fila de VLRES_SNSTROS del siniestro sin fila en VLRES_DDAS para su concepto se inserta en VLRES_DDAS (Mantis 11626 GGM 26/11/2012; Mantis 55286 GGM 13/06/2017): valor constituido si el concepto tiene VPR_ESTDO_CNTA = 'S', valor avisado en los demás; origen 'G', VLD_NMRO_PGOS = 2, auditoría VSN_USRIO/VSN_FCHA_MDFCCION. INSERT ... SELECT sin lista de columnas. | duplicada de R-G5-050 (RN-178: inserción en VLRES_DDAS desde VLRES_SNSTROS con origen 'G' y VLD_NMRO_PGOS=2). |
| R-G6-019 | Si el siniestro no tiene concepto '01', su tipo en SNSTROS_NUEVOS pasa a 'R' (recuperación). | duplicada de R-G5-052 (siniestro nuevo de tipo 'R' sin concepto '01'). |
| R-G6-030 | POST de los bloques con tabla base (Commit implícito): al ejecutar POST antes de validar la deuda se insertan los registros de DDAS_VGNTES_ARRNDMNTOS, AVSOS_SNSTROS, AMPROS_SNSTROS y VLRES_SNSTROS y se disparan GUARDAR_ARRENDATARIOS y los POST-INSERT (F6, F11). Las columnas de cada INSERT están en las funcionalidades de esos bloques, no en F15-F17. Regla no listada en el catálogo. | duplicada de R-G1-081, R-G1-083, R-G3-029, R-G5-064 y R-G2-087 (orden de persistencia del POST; en la API las validaciones van antes de persistir, H-22). |
| R-G6-031 | VALIDAR_DVA retorna 'N' si existen cabecera DDAS_VGNTES_ARRNDMNTOS y aviso AVSOS_SNSTROS para la solicitud y mora; 'S' si falta el aviso o la cabecera, o hay error (los errores muestran mensaje con FALSE). | duplicada de R-G6-011 (RN-150: existencia de cabecera y aviso). |
| R-G6-032 | BORRAR_DVA borra la cabecera DDAS_VGNTES_ARRNDMNTOS de la solicitud y mora (cabecera huérfana, usada desde POST-FORM). El COMMIT está comentado. | duplicada de R-G1-027 (borrado de la cabecera DVA huérfana). |
| R-G6-034 | F_VALIDA_VLRES_DDAS retorna 'S' si existe al menos una fila en VLRES_DDAS de la solicitud y mora, 'N' si no. Sin invocadores activos (H-04). | vigente=false: F_VALIDA_VLRES_DDAS sin invocadores activos (H-04). |
| R-G6-041 | PR_COMMIT(BORRA): si SYSTEM.FORM_STATUS = 'CHANGED' pregunta con la alerta CG$ASK_COMMIT; con el botón 1 hace COMMIT, FU_ACTUALIZA_DEUDA y COMMIT (si FALSE: mensaje y ROLLBACK). Con BORRA = 1 limpia el bloque (botón 1 tras guardar, botón 2 sin guardar). Invocada desde botones de navegación (PR_COMMIT(0)) y al limpiar bloque (PR_COMMIT(1)). | ui: PR_COMMIT con alerta CG$ASK_COMMIT y limpieza de bloque; el cálculo de deuda lo cubre R-G6-012. |
| R-G6-042 | Bloque VALIDAR_INGRESO_SINIESTRO(:SNA_NMRO_SNSTRO,USER,V_PERMITIDO) comentado (SPPC, correo #27189136 del 01/06/2006): si V_PERMITIDO='N' mostraba que el siniestro queda pendiente de autorización por falta de delegación, llamaba ENVIAR_CORREO_ELEC y asignaba SNA_ESTDO_SNSTRO='09' y SNA_ESTDO_PGO='02'. Deshabilitado a petición de Gloria Rodriguez; ENVIAR_CORREO_ELEC queda sin invocadores activos (H-04, H-19). | vigente=false: VALIDAR_INGRESO_SINIESTRO comentado y deshabilitado (H-04, H-19). |
| R-G6-043 | Mensaje de error de FU_ACTUALIZA_DEUDA al fallar: 'Error creando deuda.' cuando VALIDAR_DEUDA <> 'N' (no hay deuda tras reconstruirla): limpia la forma sin abortar. | duplicada de R-G6-012 (RN-151: la deuda debe generarse). |

---

## 5. Códigos de resultado

| Código | Constante | Categoría | HTTP | Reglas | Significado |
|---|---|---|---|---|---|
| 0 | C_OK | OK | 200 | RN-NEW-49 | Operacion exitosa. |
| 1001 | C_ERR_ENTRADA_INVALIDA | VALIDACION | 400 | RN-046 | Campo obligatorio ausente o fuera de rango. |
| 1002 | C_ERR_SOLICITUD_INVALIDA | VALIDACION | 400 | RN-011 | La solicitud es invalida. |
| 1003 | C_ERR_SOLICITUD_NO_ESTUDIADA | VALIDACION | 400 | RN-073, RN-014, RN-118 | Solicitud sin arrendatario o nunca estudiada. |
| 1004 | C_ERR_POLIZA_OTRA_SUCURSAL | VALIDACION | 400 | RN-015, RN-NEW-82 | Poliza de otra sucursal o sin vigencia en SIMON. |
| 1005 | C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE | VALIDACION | 400 | RN-016 | Poliza individual no vigente. |
| 1006 | C_ERR_POLIZA_INDIVIDUAL_SIN_PAGO | VALIDACION | 400 | RN-017 | Poliza individual sin primas canceladas. |
| 1007 | C_ERR_ARRENDATARIO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-17 | El arrendatario no existe. |
| 1008 | C_ERR_POLIZA_PROVISORIA | VALIDACION | 400 | RN-028-A | Poliza provisoria. |
| 1009 | C_ERR_POLIZA_ANULADA | VALIDACION | 400 | RN-028-B | Poliza anulada. |
| 1010 | C_ERR_FECHA_AVISO_FUTURA | VALIDACION | 400 | RN-021 | Fecha de aviso mayor a la actual. |
| 1011 | C_ERR_FECHA_VIGENCIA_INDIVIDUAL | VALIDACION | 400 | RN-029-A, RN-029-B | Rango de cobro incompatible con fin de vigencia. |
| 1012 | C_ERR_MORA_MUY_ANTIGUA | VALIDACION | 400 | RN-022 | Mora anterior a 180 dias. |
| 1013 | C_ERR_MORA_MAYOR_AVISO | VALIDACION | 400 | RN-023 | Mora posterior a la fecha de aviso. |
| 1014 | C_ERR_MORA_ANTERIOR_INGRESO | VALIDACION | 400 | RN-024 | Mora anterior al ingreso al seguro. |
| 1015 | C_ERR_FECHA_PAGO_NO_ENCONTRADA | VALIDACION | 400 | RN-030, RN-NEW-06, RN-NEW-22 | Fecha de pago no encontrada. |
| 1016 | C_ERR_DIA_MORA_DIFERENTE_VIGENCIA | VALIDACION | 400 | RN-140 | Dia de mora distinto al de vigencia SIMON. |
| 1017 | C_ERR_FECHA_AVISO_DIFERENTE | VALIDACION | 400 | RN-146 | Fecha de aviso del siniestro distinta a la digitada. |
| 1018 | C_ERR_FECHA_DESDE_LIQUIDACION | VALIDACION | 400 | RN-147 | Fecha desde de liquidacion distinta a la mora. |
| 1019 | C_ERR_AMPARO_NO_VIGENTE | VALIDACION | 400 | RN-263-A | Amparo 02 o 03 no vigente para siniestro. |
| 1020 | C_ERR_AMPARO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-081, RN-263-B, RN-NEW-07 | Amparo inexistente o no vigente en producto. |
| 1021 | C_ERR_INMUEBLE_NO_DESOCUPADO | VALIDACION | 400 | RN-069 | Amparo adicional exige inmueble desocupado. |
| 1022 | C_ERR_CONCEPTO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-121, RN-NEW-90 | Concepto inexistente o no permitido para el amparo. |
| 1023 | C_ERR_CONCEPTO_YA_REGISTRADO | CONFLICTO | 409 | RN-123 | Concepto registrado en otro aviso de la misma mora. |
| 1024 | C_ERR_RECUPERACION_POLIZA_NO_SIMON | VALIDACION | 400 | RN-083 | Poliza no SIMON no admite recuperacion. |
| 1025 | C_ERR_RECUPERACION_DESEMPLEO | VALIDACION | 400 | RN-084 | Poliza de desempleo no admite recuperacion. |
| 1026 | C_ERR_RECUPERACION_EN_CERO | VALIDACION | 400 | RN-NEW-34 | Recuperacion con avisado en cero. |
| 1027 | C_ERR_FECHA_DESDE_CONCEPTO | VALIDACION | 400 | RN-088, RN-089 | Fecha desde del concepto invalida. |
| 1028 | C_ERR_FECHA_HASTA_CONCEPTO | VALIDACION | 400 | RN-090, RN-091-A, RN-091-B | Fecha hasta del concepto invalida. |
| 1029 | C_ERR_SIN_RECUPERACION_MENSUAL | VALIDACION | 400 | RN-172 | Concepto sin recuperacion mensual base. |
| 1030 | C_ERR_PERIODOS_INVALIDOS | VALIDACION | 400 | RN-NEW-103 | Periodos deben ser mayores que cero. |
| 1031 | C_ERR_VALORES_EN_CERO | VALIDACION | 400 | RN-032 | Aviso con avisado y constituido en cero. |
| 1032 | C_ERR_CAUSA_NO_EXISTE | NO_ENCONTRADO | 404 | RN-262-A, RN-262-B | Causa inexistente para el ramo. |
| 1033 | C_ERR_DIRECCION_INMUEBLE | VALIDACION | 400 | RN-236 | Direccion del inmueble requerida. |
| 1034 | C_ERR_PERIODOS_FRACCIONADO | VALIDACION | 422 | RN-132 | Periodos no recortables en siniestro fraccionado. |
| 1035 | C_ERR_FECHA_RETIRO_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-116-A, RN-116-B | Sin fecha de retiro del riesgo. |
| 1036 | C_ERR_SIN_CONCEPTOS | VALIDACION | 400 | RN-NEW-104 | El siniestro no puede quedar sin conceptos. |
| 1037 | C_ERR_SIN_VALOR_AVISADO_BASICO | VALIDACION | 400 | RN-078-A | Sin valor avisado del amparo basico. |
| 1038 | C_ERR_AVISO_SIN_AMPARO_BASICO | VALIDACION | 400 | RN-069 | El aviso no tiene el amparo 01 o la deuda no tiene fecha de desocupacion. |
| 1039 | C_ERR_CAMPOS_NO_MODIFICABLES | VALIDACION | 400 | RN-NEW-52 | Poliza o ramo de un aviso no se modifican. |
| 1101 | C_ERR_SINIESTRO_DOBLE | CONFLICTO | 409 | RN-031, RN-NEW-35, RN-NEW-36 | Siniestro doblemente reportado. |
| 1102 | C_ERR_SINIESTRO_YA_EXISTE | CONFLICTO | 409 | RN-012, RN-025 | Ya existe siniestro con la solicitud y mora. |
| 1103 | C_ERR_MORA_MAS_RECIENTE | CONFLICTO | 409 | RN-026 | Existe siniestro con mora mas reciente. |
| 1104 | C_ERR_RANGO_YA_PAGADO | CONFLICTO | 409 | RN-027-A | Rango de mora pagado en otro siniestro. |
| 1105 | C_ERR_ABONOS_INQUILINO | CONFLICTO | 409 | RN-043 | Inquilino con abonos, no se anula. |
| 1106 | C_ERR_PAGOS_INMOBILIARIA | CONFLICTO | 409 | RN-044 | Pagos a la inmobiliaria, no se anula. |
| 1107 | C_ERR_PAGOS_EFECTUADOS | CONFLICTO | 409 | RN-045 | Siniestro con pagos efectuados. |
| 1108 | C_ERR_SINIESTRO_OBJETADO | CONFLICTO | 409 | RN-181 | Siniestro objetado, no se borra el concepto. |
| 1109 | C_ERR_CONCEPTO_EN_RECIBO | CONFLICTO | 409 | RN-182 | Concepto en recibo de caja. |
| 1110 | C_ERR_SIN_ARRENDATARIOS_DEUDA | CONFLICTO | 409 | RN-239-B | Sin arrendatarios asociados a la deuda. |
| 1111 | C_ERR_REGISTRO_DUPLICADO | CONFLICTO | 409 | RN-254-A, RN-254-B, RN-254-C, RN-256-A | Violacion de llave primaria. |
| 1112 | C_ERR_BORRADO_CON_HIJOS | CONFLICTO | 409 | RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E, RN-252-F, RN-252-G, RN-107-A, RN-107-B, RN-107-C, RN-107-D | Registro con dependientes. |
| 1113 | C_ERR_RAMO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-250 | El ramo no existe. |
| 1114 | C_ERR_ERROR_BD_USUARIO | CONFLICTO | 409 | RN-256-B | Error de negocio lanzado por un trigger o rutina (ORA-20000 a 20999). |
| 1201 | C_ERR_SINIESTRO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-232 | El siniestro no existe. |
| 1202 | C_ERR_FECHA_AUMENTO_RIESGO | NO_ENCONTRADO | 404 | RN-134 | Sin fecha de aumento del riesgo. |
| 1203 | C_ERR_PARAMETRO_CIUDAD | NO_ENCONTRADO | 404 | RN-237-A, RN-237-B | Sin parametro de ciudad principal. |
| 1204 | C_ERR_DEUDA_NO_GENERADA | NO_ENCONTRADO | 404 | RN-151, RN-152, RN-NEW-100, RN-150 | La deuda no se genero. |
| 1205 | C_ERR_CONSULTA_PERIODO | NO_ENCONTRADO | 404 | RN-NEW-81 | Error consultando el periodo contable. |
| 1301 | C_ERR_ANULACION_FALLIDA | VALIDACION | 422 | RN-041, RN-234-A, RN-234-B, RN-234-C, RN-234-D, RN-047 | Fallo un paso de la anulacion. |
| 1302 | C_ERR_CONSECUTIVO_SINIESTRO | VALIDACION | 422 | RN-033, RN-204 | Error en el consecutivo del siniestro. |
| 1303 | C_ERR_RESERVA | VALIDACION | 422 | RN-167 | Error al ingresar la reserva. |
| 1304 | C_ERR_OBJECION | VALIDACION | 422 | RN-163 | Error al objetar el siniestro. |
| 1305 | C_ERR_LIQUIDACION | VALIDACION | 422 | RN-174-B, RN-NEW-91, RN-NEW-102, RN-229 | Rechazo del paquete de liquidacion. |
| 1306 | C_ERR_BORRAR_DEUDA_CONCEPTO | VALIDACION | 422 | RN-183-A | No se pudo borrar la deuda del concepto. |
| 1307 | C_ERR_PERSISTENCIA_DESFASE | VALIDACION | 422 | RN-078-B, RN-079-B, RN-202, RN-080 | Error guardando recuperacion por desfase. |
| 1308 | C_ERR_PERSISTENCIA_ARRENDATARIOS | VALIDACION | 422 | RN-NEW-55, RN-238-A, RN-238-B, RN-240-A, RN-240-B, RN-240-C, RN-NEW-50, RN-239-A, RN-NEW-54 | Error asociando arrendatarios o direccion. |
| 1309 | C_ERR_PERSISTENCIA_VALORES | VALIDACION | 422 | RN-173-A, RN-173-B, RN-174-A, RN-175, RN-176-A, RN-176-B, RN-177, RN-178, RN-148, RN-149, RN-154, RN-NEW-99, RN-179, RN-180, RN-155-B | Error guardando valores, aumentos o deuda. |
| 2001 | C_ERR_DEP_PAGO_POLIZA | DEPENDENCIA | 503 | RN-NEW-15 | Error consultando el pago de la poliza individual. |
| 2002 | C_ERR_DEP_POLIZA_PROVISORIA | DEPENDENCIA | 503 | RN-NEW-29 | Error consultando si la poliza es provisoria. |
| 2003 | C_ERR_DEP_CONEXION | DEPENDENCIA | 503 | - | Conexion perdida (ORA-03114). |
| 3001 | C_ERR_CONSULTA_PAGOS_INQUILINO | INTERNO | 500 | RN-NEW-47 | Error consultando pagos del inquilino. |
| 3002 | C_ERR_CONSULTA_PAGOS_INMOBILIARIA | INTERNO | 500 | RN-NEW-48 | Error consultando pagos a la inmobiliaria. |
| 3003 | C_ERR_CONSULTA_POLIZA | INTERNO | 500 | RN-141 | Error en la consulta de la poliza. |
| 3004 | C_ERR_CONSULTA_VALORES_SEGURO | INTERNO | 500 | RN-NEW-101 | Error consultando valores del seguro e indemnizaciones. |
| 3005 | C_ERR_PERSISTENCIA_GENERICA | INTERNO | 500 | RN-NEW-19, RN-NEW-46, RN-105-B | Error no esperado al validar o guardar. |
| 5001 | C_NTF_SOLICITUD_RETIRADA | NOTIFICACION | 200 | RN-115 | La solicitud se encuentra retirada. |
| 5002 | C_NTF_CAMBIO_ARRENDATARIOS | NOTIFICACION | 200 | RN-074 | Cambios de arrendatarios en operacion. |
| 5003 | C_NTF_CONTRATO_REVISADO | NOTIFICACION | 200 | RN-NEW-18 | Contrato ya revisado y aprobado. |
| 5004 | C_NTF_POLIZA_DESEMPLEO | NOTIFICACION | 200 | RN-018 | Solicitud con poliza de desempleo. |
| 5005 | C_NTF_PERIODO_CARENCIA | NOTIFICACION | 200 | RN-019 | Solicitud en periodo de carencia. |
| 5006 | C_NTF_OBJETADO_EXISTENTE | NOTIFICACION | 200 | RN-NEW-21 | Existe siniestro objetado. |
| 5007 | C_NTF_MISMA_MORA | NOTIFICACION | 200 | RN-NEW-33 | Existe siniestro con la misma mora. |
| 5008 | C_NTF_ACTUALIZA_MORA | NOTIFICACION | 200 | RN-268 | Se actualizara la fecha de mora. |
| 5009 | C_NTF_TARIFA_NO_EXISTE | NOTIFICACION | 200 | RN-NEW-08 | La tarifa no existe; se asume U. |
| 5010 | C_NTF_CAUSA_NO_EXISTE | NOTIFICACION | 200 | RN-NEW-03 | Causa sin descripcion para el ramo. |
| 5011 | C_NTF_DIRECCION_ESTUDIO_NO_ENCONTRADA | NOTIFICACION | 200 | RN-NEW-53 | Sin direccion de estudio. |
| 5012 | C_NTF_SOLICITUD_NO_EN_SEGURO | NOTIFICACION | 200 | RN-NEW-65 | Solicitud estudiada, no esta en el seguro. |
| 5013 | C_NTF_SEGURO_NO_VIGENTE_MORA | NOTIFICACION | 200 | RN-125 | Seguro no vigente en la mora. |
| 5014 | C_NTF_CAMBIO_PERIODOS_RETIRO | NOTIFICACION | 200 | RN-086 | No puede cambiar periodos por retiro. |
| 5015 | C_NTF_CLIENTE_RESTRINGIDO | NOTIFICACION | 200 | RN-235-A, RN-235-B, RN-235-C | Arrendatario restringido. |
| 5016 | C_NTF_OBJETACION_COBERTURA | NOTIFICACION | 200 | RN-162 | Siniestro objetado por cobertura de indemnizacion. |
| 5017 | C_NTF_INMUEBLE_DESOCUPADO | NOTIFICACION | 200 | RN-067 | El inmueble ya fue desocupado. |
| 5018 | C_NTF_SIN_PERMISO_DESOCUPAR | NOTIFICACION | 200 | RN-068 | Sin permiso para desocupar. |
| 5019 | C_NTF_SOLICITUD_SIN_ESTUDIO | NOTIFICACION | 200 | RN-NEW-25 | La solicitud digitada no existe en estudios. |
| 5020 | C_NTF_RESPONSABLE_COBRO_ACTUALIZADO | NOTIFICACION | 200 | RN-155-A | Informacion de ubicacion actualizada. |
| 9999 | C_ERR_INTERNO | INTERNO | 500 | - | Error interno no clasificado. |

---

## 6. Diagramas de funcionamiento

### `PRC_CONSULTAR_SOLICITUD`

```mermaid
flowchart TD
    PRC_CONSULTAR_SOLICITUD --> PRC_VALIDAR_ENTRADA_CONSULTA
    PRC_CONSULTAR_SOLICITUD --> PRC_ORQ_CONSULTAR_CABECERA
    PRC_CONSULTAR_SOLICITUD --> PRC_ORQ_CONSULTAR_FECHAS
    PRC_CONSULTAR_SOLICITUD --> PRC_ORQ_CARGAR_CONCEPTOS_ALTA
    PRC_CONSULTAR_SOLICITUD --> PRC_ORQ_CONSULTAR_LISTADOS
    PRC_CONSULTAR_SOLICITUD --> PRC_SET_OK
    PRC_CONSULTAR_SOLICITUD --> PRC_MAPEAR_EXCEPCION
    PRC_VALIDAR_ENTRADA_CONSULTA --> PRC_SET_ERROR
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_INICIALIZAR_CONTEXTO
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_CARGAR_ARRENDATARIO_PRINCIPAL
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_CARGAR_POLIZA_SOLICITUD
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_CARGAR_DATOS_POLIZA
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_RECONCILIAR_POLIZA_CESION
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_VALIDAR_SOLICITUD
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_VALIDAR_POLIZA_INDIVIDUAL
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_VALIDAR_POLIZA_NO_PROVISORIA
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_CARGAR_MARCAS_DESEMPLEO
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_CARGAR_CAMBIOS_ARRENDATARIOS
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_CARGAR_ESTUDIO_SOLICITUD
    PRC_ORQ_CONSULTAR_CABECERA --> PRC_MAPEAR_EXCEPCION
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_VALIDAR_FECHA_AVISO
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_CALCULAR_RANGO_COBRO
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_CARGAR_FECHA_PAGO
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_CARGAR_AVISO_OBJETADO
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_VALIDAR_RANGO_FECHA_MORA
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_CARGAR_PERIODO_CONTABLE
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_VALIDAR_MORA_UNICA
    PRC_ORQ_CONSULTAR_FECHAS --> PRC_VALIDAR_PAGO_ANTERIOR
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> FUN_ES_AMPARO_ADICIONAL
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_CARGAR_RIESGO_VIGENTE
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RESOLVER_CARGA_VIGENTE
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RESOLVER_CARGA_RETIRO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RECARGAR_POR_CAMBIO_MORA
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_AJUSTAR_PRIMER_MES_FRACCIONADO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_AJUSTAR_MORA_A_PERIODO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_DECIDIR_RECORTE_PERIODOS
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RECALCULAR_CONCEPTO_UNICO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_CARGAR_PERIODO_CONTABLE
    PRC_ORQ_CONSULTAR_LISTADOS --> PRC_CARGAR_DEUDA_CONSULTA
```

### `PRC_REGISTRAR_SINIESTRO`

```mermaid
flowchart TD
    PRC_REGISTRAR_SINIESTRO --> PRC_ORQ_REGISTRAR
    PRC_REGISTRAR_SINIESTRO --> PRC_SET_OK
    PRC_REGISTRAR_SINIESTRO --> PRC_MAPEAR_EXCEPCION
    PRC_REGISTRAR_SINIESTRO --> PRC_LOG
    PRC_ORQ_REGISTRAR --> PRC_VALIDAR_ENTRADA_REGISTRO
    PRC_ORQ_REGISTRAR --> PRC_ORQ_CARGAR_CONCEPTOS_ALTA
    PRC_ORQ_REGISTRAR --> PRC_ORQ_VALIDAR_CABECERA_ALTA
    PRC_ORQ_REGISTRAR --> PRC_ORQ_VALIDAR_FECHAS_ALTA
    PRC_ORQ_REGISTRAR --> PRC_ORQ_VALIDAR_CONCEPTOS
    PRC_ORQ_REGISTRAR --> PRC_ORQ_VALIDAR_MODIFICACION
    PRC_ORQ_REGISTRAR --> PRC_ORQ_VALIDAR_AMPARO_ADICIONAL
    PRC_ORQ_REGISTRAR --> PRC_ORQ_PERSISTIR_CABECERA_ALTA
    PRC_ORQ_REGISTRAR --> PRC_ACTUALIZAR_AVISO
    PRC_ORQ_REGISTRAR --> PRC_ACTUALIZAR_DEUDA_MORA
    PRC_ORQ_REGISTRAR --> PRC_ORQ_PERSISTIR_CONCEPTOS
    PRC_ORQ_REGISTRAR --> PRC_ORQ_PERSISTIR_DESFASE
    PRC_ORQ_REGISTRAR --> PRC_ORQ_PERSISTIR_ARRENDATARIOS
    PRC_ORQ_REGISTRAR --> PRC_ORQ_CERRAR_DEUDA
    PRC_ORQ_REGISTRAR --> PRC_ORQ_INTEGRACIONES_FINALES
    PRC_ORQ_REGISTRAR --> PRC_VALIDAR_ENTRADA_CONSULTA
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_PK_DUPLICADA
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AVISO_HIJOS_1
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AVISO_HIJOS_2
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AMPARO_HIJOS
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_ERROR_USUARIO_BD
    PRC_MAPEAR_EXCEPCION --> PRC_SET_ERROR
    PRC_MAPEAR_EXCEPCION --> PRC_LOG
    PRC_VALIDAR_ENTRADA_REGISTRO --> PRC_SET_ERROR
    PRC_VALIDAR_ENTRADA_REGISTRO --> FUN_ES_AMPARO_ADICIONAL
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> FUN_ES_AMPARO_ADICIONAL
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_CARGAR_RIESGO_VIGENTE
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RESOLVER_CARGA_VIGENTE
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RESOLVER_CARGA_RETIRO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RECARGAR_POR_CAMBIO_MORA
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_AJUSTAR_PRIMER_MES_FRACCIONADO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_AJUSTAR_MORA_A_PERIODO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_DECIDIR_RECORTE_PERIODOS
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_RECALCULAR_CONCEPTO_UNICO
    PRC_ORQ_CARGAR_CONCEPTOS_ALTA --> PRC_CARGAR_PERIODO_CONTABLE
    PRC_ORQ_VALIDAR_CABECERA_ALTA --> PRC_ORQ_CONSULTAR_CABECERA
    PRC_ORQ_VALIDAR_CABECERA_ALTA --> PRC_VALIDAR_CAUSA
```

### `PRC_ANULAR_SINIESTRO`

```mermaid
flowchart TD
    PRC_ANULAR_SINIESTRO --> PRC_ORQ_ANULAR
    PRC_ANULAR_SINIESTRO --> PRC_SET_OK
    PRC_ANULAR_SINIESTRO --> PRC_MAPEAR_EXCEPCION
    PRC_ANULAR_SINIESTRO --> PRC_LOG
    PRC_ORQ_ANULAR --> PRC_VALIDAR_ENTRADA_ANULACION
    PRC_ORQ_ANULAR --> PRC_CARGAR_AVISO_EXISTENTE
    PRC_ORQ_ANULAR --> PRC_VALIDAR_PAGOS_ANULACION
    PRC_ORQ_ANULAR --> PRC_ANULAR_AVISO_Y_DEUDA
    PRC_ORQ_ANULAR --> PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_PK_DUPLICADA
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AVISO_HIJOS_1
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AVISO_HIJOS_2
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AMPARO_HIJOS
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_ERROR_USUARIO_BD
    PRC_MAPEAR_EXCEPCION --> PRC_SET_ERROR
    PRC_MAPEAR_EXCEPCION --> PRC_LOG
    PRC_VALIDAR_ENTRADA_ANULACION --> PRC_SET_ERROR
    PRC_CARGAR_AVISO_EXISTENTE --> PRC_SET_ERROR
    PRC_VALIDAR_PAGOS_ANULACION --> PRC_SET_ERROR
    PRC_VALIDAR_PAGOS_ANULACION --> PRC_LOG
    PRC_ANULAR_AVISO_Y_DEUDA --> PRC_SET_ERROR
    PRC_ANULAR_AVISO_Y_DEUDA --> PRC_MAPEAR_EXCEPCION
    PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES --> PRC_SET_ERROR
    PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES --> PRC_MAPEAR_EXCEPCION
    PRC_MAPEAR_PK_DUPLICADA --> PRC_SET_ERROR
    PRC_MAPEAR_PK_DUPLICADA --> PRC_LOG
    PRC_MAPEAR_FK_AVISO_HIJOS_1 --> PRC_SET_ERROR
    PRC_MAPEAR_FK_AVISO_HIJOS_2 --> PRC_SET_ERROR
    PRC_MAPEAR_FK_AMPARO_HIJOS --> PRC_SET_ERROR
    PRC_MAPEAR_ERROR_USUARIO_BD --> PRC_SET_ERROR
    PRC_MAPEAR_ERROR_USUARIO_BD --> PRC_LOG
    PRC_SET_ERROR --> FUN_CATEGORIA
```

### `PRC_BORRAR_CONCEPTO`

```mermaid
flowchart TD
    PRC_BORRAR_CONCEPTO --> PRC_ORQ_BORRAR_CONCEPTO
    PRC_BORRAR_CONCEPTO --> PRC_SET_OK
    PRC_BORRAR_CONCEPTO --> PRC_MAPEAR_EXCEPCION
    PRC_BORRAR_CONCEPTO --> PRC_LOG
    PRC_ORQ_BORRAR_CONCEPTO --> PRC_VALIDAR_ENTRADA_BORRADO
    PRC_ORQ_BORRAR_CONCEPTO --> PRC_CARGAR_AVISO_EXISTENTE
    PRC_ORQ_BORRAR_CONCEPTO --> PRC_VALIDAR_BORRADO_CONCEPTO
    PRC_ORQ_BORRAR_CONCEPTO --> PRC_VALIDAR_CONCEPTOS_MINIMOS
    PRC_ORQ_BORRAR_CONCEPTO --> PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES
    PRC_ORQ_BORRAR_CONCEPTO --> PRC_ELIMINAR_CONCEPTO_VALOR
    PRC_ORQ_BORRAR_CONCEPTO --> PRC_INVOCAR_BORRADO_LIQUIDACION
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_PK_DUPLICADA
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AVISO_HIJOS_1
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AVISO_HIJOS_2
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_FK_AMPARO_HIJOS
    PRC_MAPEAR_EXCEPCION --> PRC_MAPEAR_ERROR_USUARIO_BD
    PRC_MAPEAR_EXCEPCION --> PRC_SET_ERROR
    PRC_MAPEAR_EXCEPCION --> PRC_LOG
    PRC_VALIDAR_ENTRADA_BORRADO --> PRC_SET_ERROR
    PRC_CARGAR_AVISO_EXISTENTE --> PRC_SET_ERROR
    PRC_VALIDAR_BORRADO_CONCEPTO --> PRC_SET_ERROR
    PRC_VALIDAR_CONCEPTOS_MINIMOS --> PRC_SET_ERROR
    PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES --> PRC_SET_ERROR
    PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES --> PRC_MAPEAR_EXCEPCION
    PRC_ELIMINAR_CONCEPTO_VALOR --> PRC_MAPEAR_EXCEPCION
    PRC_INVOCAR_BORRADO_LIQUIDACION --> PRC_ARMAR_ENTRADA_LIQUIDACION
    PRC_INVOCAR_BORRADO_LIQUIDACION --> PRC_SET_ERROR
    PRC_MAPEAR_PK_DUPLICADA --> PRC_SET_ERROR
    PRC_MAPEAR_PK_DUPLICADA --> PRC_LOG
    PRC_MAPEAR_FK_AVISO_HIJOS_1 --> PRC_SET_ERROR
    PRC_MAPEAR_FK_AVISO_HIJOS_2 --> PRC_SET_ERROR
    PRC_MAPEAR_FK_AMPARO_HIJOS --> PRC_SET_ERROR
    PRC_MAPEAR_ERROR_USUARIO_BD --> PRC_SET_ERROR
    PRC_MAPEAR_ERROR_USUARIO_BD --> PRC_LOG
    PRC_SET_ERROR --> FUN_CATEGORIA
```


---

## 7. Dependencias

**Tablas que escribe:** AMNTOS_SNSTROS, AMPROS_SNSTROS, AVSOS_SNSTROS, CASOS_CBRNZA, DDAS_ARRNDTRIOS, DDAS_VGNTES_ARRNDMNTOS, DIRECCIONES, LQDCNES_DTLLE, SLCTDES_ENVIAR_AREAS, SNSTROS_NUEVOS, VLRES_DDAS, VLRES_SNSTROS

**Tablas que lee:** ADMSISA.DEUDAS_CLIENTES, ADMSISA.OBLIGACIONES_ALISTAMIENTO, AMNTOS_SNSTROS, AMPROS_PRDCTO, AMPROS_SNSTROS, ARRENDATARIOS_APROBADOS, ARRNDTRIOS, AVSOS_SNSTROS, CAUSAS_SNSTRO, CG_REF_CODES, CRTFCDOS, DDAS_ARRNDTRIOS, DDAS_VGNTES_ARRNDMNTOS, DIRECCIONES, DTLLE_DCMNTOS_SNSTRO, ESTADO_CTA_RCBOS, HIST_LIMITES_COB_INDEM, LQDCNES_DTLLE, PLZAS, POLIZAS_SIMON, PRDCTO_RCDO, PRMTROS, RSGOS_RCBOS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR, RSGOS_RCBOS_NITS, RSGOS_RCBOS_NVDAD, RSGOS_SGMNTO, RSGOS_VGNTES, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_NITS, SLCTDES_ESTDIOS, TRFA_AMPROS_PRDCTO, VLRES_AMPRO_PRDCTO, VLRES_DDAS, VLRES_LQDCION, VLRES_PRDCTO, VLRES_SNSTROS, V_ABRESTDCUENTASTT

| Rutina externa | Firma |
|---|---|
| `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` | `(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)` |
| `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR` | `(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)` |
| `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` | `(P_POLIZA_SIMON IN NUMBER) RETURN VARCHAR2` |
| `PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO` | `(P_CMPNIA IN NUMBER, P_SCCION IN NUMBER, P_RMO IN NUMBER, P_TPO_IDTF_TMDOR IN VARCHAR2, P_IDTFCCION_TMDOR IN NUMBER, P_MNRO_SLCTUD IN NUMBER, P_MNRO_PLZA_SMON OUT NUMBER, P_FCHA_INCIO_VGNCIA OUT DATE, P_FCHA_FNAL_VGNCIA OUT DATE, P_ESTDO_PLZA_SMON OUT VARCHAR2, P_ESTDO_CRNCIA OUT VARCHAR2, P_ESTDO_VGNTE OUT VARCHAR2, P_MNSJE OUT VARCHAR2)` |
| `PKG_SINIESTROS.FUN_CONSULTA_PERIODO` | `(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2) RETURN VARCHAR2` |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | `(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE` |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES` | `(P_SOLICITUD IN NUMBER) RETURN DATE` |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA` | `(P_SOLICITUD IN NUMBER) RETURN VARCHAR2` |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` | `(P_SOLICITUD IN NUMBER) RETURN VARCHAR2` |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | `(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)` |
| `PK_TERCEROS.F_NOMBRES` | `(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2` |
| `ACT_CONSEC` | `(MENSAJE OUT VARCHAR2) RETURN NUMBER` |
| `BUSCAR_CERTIFICADO` | `(POLIZA IN NUMBER, CLASE_POLIZA IN NUMBER, RAMO IN NUMBER, CERTIFICADO IN/OUT NUMBER)` |
| `CLIENTE_RESTRINGIDO` | `(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)` |
| `DEUDA` | `(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN` |
| `FUN_FCHA_INGRSO` | `(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE` |
| `FUN_PERMISO_USUARIO` | `(P_USUARIO IN VARCHAR2, N_ARCHIVO IN VARCHAR2) RETURN VARCHAR2` |
| `FU_ACTUALIZA_DEUDA` | `(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN` |
| `FU_BORRA_CONCEPTO_DEUDA` | `(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN` |
| `FU_RESTA_MES30` | `(FECHAFF IN DATE, FECHAII IN DATE, MENSAJE OUT VARCHAR2) RETURN NUMBER` |
| `F_ESBISIESTO` | `(FECHA IN DATE) RETURN VARCHAR2` |
| `F_NMRCION_SNSTROS` | `(RAMO IN VARCHAR2) RETURN NUMBER` |
| `F_VALORES_ASEGURADOS` | `(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_AMPARO IN VARCHAR2, P_RAMO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_ASEG OUT VARCHAR2) RETURN NUMBER` |
| `IBUSCA_ARRENDATARIO` | `(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN)` |
| `IBUSCA_POLIZA` | `(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)` |
| `FECHA_INGRESO_SEG` | `(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE` |

**Secuencias:** -

---

## 8. Decisiones y aspectos a tener en cuenta

### Decisiones del aprobador

- DA-01: el paquete de liquidación es dueño de la lógica de liquidación y aumentos
- DA-02: columnas que no existen en las tablas
- DA-03: la fecha de desocupación no la escribe este paquete
- DA-04: el paquete permite modificar un aviso ya registrado
- DA-05: división por cero en `VSN_PRDOS`
- DA-06: `VALIDA_CNCPTO_SIN` no se implementa (H-06)
- DA-07: siniestro sin conceptos (H-07)
- DA-08: usuario de entrada (H-23)
- DA-09: comparación valor contra valor (H-26)
- DA-13: los deducibles no se implementan (H-13)
- DA-14: constantes de negocio como configuración
- DA-15: R-G1-083 descartada
- DA-17: período contable asignado (H-11, supersede parcialmente DA-11)
- DA-18: operaciones públicas de este paquete (sección 7)
- DA-19: decisiones del Gate 2 (revisión del diseño 1)

### Decisiones abiertas del diseño (18)

| Id | Pregunta | Propuesta | Reglas |
|---|---|---|---|
| D-01 | Origen de las constantes C_CNF_*. | Quedan como constantes de la especificacion con su valor actual. Proponer leerlas de una tabla de parametros (PRMTROS u otra) en una version posterior. | RN-NEW-17, RN-020-B, RN-129, RN-148, RN-163 |
| D-02 | RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NEW-25, RN-235, RN-268, RN-NEW-33. | RN-021 se rechaza (C_ERR_FECHA_AVISO_FUTURA). RN-NEW-25, RN-235 y RN-NEW-33 solo advierten, como la forma. Confirmar con negocio. | RN-021, RN-NEW-25, RN-235-A, RN-NEW-33 |
| D-03 | RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo. | Se rechaza (C_ERR_CAUSA_NO_EXISTE). En la consulta solo advierte (RN-NEW-03). | RN-262-A, RN-262-B, RN-NEW-03 |
| D-04 | Mora en amparos adicionales: RN-NEW-23 y RN-NEW-24 piden mora = fecha de aviso, pero DA-19 prohibe cambiar mora y deuda del aviso al agregar un amparo. | Se conserva la mora del aviso existente y la fecha de aviso del amparo adicional se informa en P_FCHA_AVISO sin tocar la deuda. Pendiente de verificar con datos. | RN-NEW-23, RN-NEW-24 |
| D-05 | La anulacion no consulta permiso del usuario (RN-048) y confirma sin pedir confirmacion (RN-NEW-49). | Se replica; la autorizacion queda a cargo de la capa que invoca la API. Decision de seguridad pendiente de la persona. | RN-048, RN-NEW-49 |
| D-06 | RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION por enlace PSAI_PSAIJ.WORLD) dentro de la misma transaccion. | Un DBA debe confirmar que la escritura remota en CARPETA_UBICACION es aceptable y como queda el COMMIT distribuido. Tambien POLIZAS_SIMON se lee por otro enlace (RN-NEW-82). | RN-155-A, RN-155-B, RN-NEW-82 |
| D-07 | PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA y PKG_OPERACION.PRC_NOVEDADES hacen COMMIT o ROLLBACK sin bandera. | La reserva se invoca como ultimo paso. Si rechaza, ya se hizo ROLLBACK de todo lo pendiente y el resultado es C_ERR_RESERVA. Confirmar con el dueno del paquete. | RN-167 |
| D-08 | Triggers de la base que el diseno da por ciertos: AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIESTRO, TRG_ACTUALIZA_ESTADO, TRG_HSTRCO_VLRES, TRG_LIMITE_SNSTRO, TR_VLDAR_VLRES, TRG_VALDA_VLD, TR_DEUDAS_CLIENTES, TRG_DEUDOR_DEUDAS. | No se duplica su trabajo. Sus errores ORA-20xxx se traducen con PRC_MAPEAR_ERROR_USUARIO_BD. Una persona debe confirmar que ANULA_SINIESTRO y TRG_ACTUALIZA_ESTADO aceptan los UPDATE de la anulacion en el orden diseno. | RN-234-A, RN-NEW-51, RN-NEW-93 |
| D-09 | VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-93 no confirma que se escriban. | Se validan como entrada (RN-088 a RN-091) y se usan para los periodos; el INSERT las escribe solo si el aprobador confirma. Por defecto no se escriben. | RN-NEW-93, RN-088, RN-090 |
| D-10 | Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA), SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR, CGDV$ y CGFK$ (de la forma). | F_POLIZA_PROVISORIA es unidad interna de la forma: reimplementar con la rutina SIM_* solo si existe en la base; confirmar nombre y firma antes de generar. | RN-028-A, RN-028-B, RN-NEW-82 |
| D-11 | RN-232 filtra por poliza, que no se pide al llamador. | El aviso se ubica por SNA_PK (siniestro y ramo) y se verifica que la solicitud coincida; la poliza se toma del aviso. | RN-232 |
| D-12 | Modo de carga de conceptos en el amparo basico. | Lista P_CONCEPTOS vacia = carga automatica (RN-110 a RN-NEW-66); lista informada = modo manual con PR_VALIDA_CONCEPTO (RN-NEW-88). Amparos adicionales siempre manual (DA-19). | RN-110, RN-NEW-88 |
| D-13 | RN-NEW-91 en aviso con aumento: la lista de dependencias incluye PRC_CAMBIAR_SEGURO ademas de PRC_CAMBIAR_LIQUIDACION. | Se invoca PRC_CAMBIAR_SEGURO tras PRC_CAMBIAR_LIQUIDACION cuando cambia el avisado de 01 o 02 con aviso A. Confirmar con el equipo de liquidacion. | RN-NEW-91 |
| D-14 | RN-202: el UPDATE de RE01 usa ROUND(DIAS/30) y el INSERT DIAS/30 sin redondeo. | Se usa DIAS/30 sin redondeo en ambos (como RN-079-A y RN-078-B). | RN-202, RN-078-B |
| D-15 | Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38. | El UPDATE ubica la fila por la mora anterior leida del aviso (RN-NEW-30). Los VLRES_DDAS y las tablas hijas con la mora como clave deben revisarse con el DBA. | RN-NEW-38, RN-NEW-30 |
| D-16 | Operaciones publicas con 4 parametros. | PRC_REGISTRAR_SINIESTRO lleva P_ENTRADA, P_CONFIRMAR, P_SALIDA y P_RESULTADO para devolver el numero de siniestro y las advertencias. | - |
| D-17 | Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-NEW-36, RN-NEW-101 (TOO_MANY_ROWS), RN-NEW-97 (VSN_CDGO_AMPRO <> 01), RN-NEW-99 (WHERE sin mora y VLD_NMRO_PGOS = 1), RN-NEW-100 (cuenta con items). | Se replican salvo lo que fijan DA-05 a DA-09, DA-11 y DA-17. RN-NEW-100 y RN-152 cuentan con los parametros de la operacion. | RN-022, RN-NEW-101, RN-NEW-97, RN-NEW-99, RN-NEW-100 |
| D-18 | Tipos de P_CDGO_SUCURSAL, P_CDGO_COMPANIA, P_DIRECCION_INMUEBLE y VSN_CNCPTO_VLOR no figuran en el diccionario entregado. | Se declaran NUMBER, NUMBER, VARCHAR2(200) y VARCHAR2(4). Confirmar contra la base antes de generar. | RN-015, RN-NEW-53 |

---

## 9. Estado de verificación

| Comprobación | Hallazgos | Estado |
|---|---|---|
| Estructura | 0 | OK |
| Dependencias | 0 | OK |
| Cobertura de escritura | 1 | FALLA |
| Campos de contexto y entrada | 0 | OK |
| Trazabilidad | 0 | OK |
| Granularidad | 4 | FALLA |
| Orden de definición | 0 | OK |
| Longitud de constantes | 0 | OK |
| Orden de declaración | 0 | OK |
| Tamaño de campos | 0 | OK |
| Transacción | 0 | OK |
| Estilo y seguridad | 0 | OK |
| Llamadas a paquetes hermanos | 0 | OK |
| Existencia en base de datos | 7 | FALLA |
| Compilación en Oracle | - | VALID (2026-11-26, host 10.1.2.76) |
