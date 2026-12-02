# Análisis comparativo: `PKG_INTERFACES_SINIESTROS.PRC_REGISTRA_SINIESTRO` vs reglas y paquete de la corrida `IRGSTROSNSTROS`

**Fecha del análisis:** 2026-12-01
**Alcance:** solo lectura. No se modificó ningún objeto de la base ni del repositorio `psai-admsisa-oracle-db`.

## 0. Fuentes revisadas

| Fuente | Qué se leyó |
|---|---|
| Base de datos (esquema ADMSISA, desarrollo) | Fuente de `PKG_INTERFACES_SINIESTROS` (cuerpo con fecha DDL 2026-04-23), tipos `TY_RPRTE_SNSTRO`, `TY_DTOS_BSCOS_SNSTRO`, `TY_REPTE_CNCEPTOS`, `AMPROS_PRDCTO`, `VLRES_PRDCTO`, `PLZAS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `DDAS_VGNTES_ARRNDMNTOS`, `PKG_CNTROL_RESERVA`, trigger `TRG_VALDA_VLD` |
| Repositorio `psai-admsisa-oracle-db` | `PKG_INTERFACES_SINIESTROS.pks/.pkb`. Coincide con la base: las marcas `MDSB-994207` aparecen en ambos |
| Corrida `IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` | `rules.json` (417 reglas), `decisiones_aprobador.md`, `report.md`, `RESUMEN_CORRIDA.md`, `output/PKG_RGSTRO_SNSTROS.pks` y `.pkb` (7.265 líneas) |

**No verifiqué:** ejecución real de ninguno de los dos paquetes, los consumidores externos de `PRC_REGISTRA_SINIESTRO` (no hay llamadas en `comunes-adapter-sai-ms`, `comunes-arrendamientos-ms` ni `novedades-sai-ms`), el cuerpo de `PKG_CNTROL_RESERVA` más allá de su filtro de póliza, ni el cuerpo de `PKG_LQDCN_SNSTROS`, `Inserta_Concepto_Liquidacion`, `Fun_fecha_desocupacion` y `F_Valor_Asegurado`.

---

## 1. Conclusión

1. **No son dos implementaciones de lo mismo.** `PRC_REGISTRA_SINIESTRO` es la interfaz de reporte para sistemas externos: recibe conceptos con valores ya calculados y los graba. `PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO` replica la forma Oracle `IRGSTROSNSTROS`: consulta la solicitud, carga y calcula conceptos, aplica topes de períodos y desfase, y delega la liquidación. Las reglas del catálogo salen de la forma, no de la interfaz.
2. **El catálogo cubre bien lo que hace la forma y deja sin cubrir lo que solo hace la interfaz.** De 20 reglas de validación del procedimiento legacy, 10 tienen equivalente claro, 6 tienen equivalente con diferencias y 4 no tienen equivalente en el catálogo.
3. **Hay tres diferencias de alcance entre los dos paquetes.** No son defectos del paquete generado: los paquetes no se reemplazan, se compararon para medir similitud y robustez. Por orden de relevancia:
   - **Amparos.** El paquete nuevo solo acepta `01`, `04` y `05`. En la base, el legacy sigue registrando `08` (52.024 amparos, último 2026-11-09), `12` (43.386, último 2026-09-01) y `13` (89, último 2026-11-09). El nuevo rechaza esos tres con "El codigo de amparo informado no es valido".
   - **Estado de la póliza.** El legacy bloquea el amparo básico si la póliza no está en estado `V` o `P` (código -48). El catálogo descartó esa rama (R-G1-032) porque en la forma estaba anulada. El nuevo no la aplica.
   - **Firma.** El legacy usa tipos SQL (`TY_RPRTE_SNSTRO`) y se puede llamar desde JDBC. El nuevo usa registros PL/SQL y `BOOLEAN`, que no se pueden enlazar desde JDBC sin un envoltorio.
4. **Hay reglas del nuevo que el legacy no tiene** y que cambiarían el resultado para el mismo consumidor: objeción por límite de cobertura, doble reporte con el mes anterior, rechazo de más de 2 períodos, validación de causa y exigencia de dirección del inmueble.
5. **El legacy tiene defectos que no conviene replicar** (sección 7), entre ellos un `ROLLBACK` interno que en el proceso masivo deshace siniestros ya reportados como exitosos.

---

## 2. Qué es cada procedimiento

### 2.1 Firma y modelo de entrada

| Aspecto | `PRC_REGISTRA_SINIESTRO` (legacy) | `PRC_REGISTRAR_SINIESTRO` (nuevo) |
|---|---|---|
| Parámetros | 5: `pi_siniestro ty_rprte_snstro`, `pi_repoSini VARCHAR2`, `po_nmro_snstro`, `po_codigo`, `po_mensaje` | 4: `P_ENTRADA T_ENTRADA`, `P_CONFIRMAR BOOLEAN`, `P_SALIDA`, `P_RESULTADO` |
| Tipos | Objetos SQL (invocables desde JDBC) | Registros PL/SQL y `BOOLEAN` (no invocables desde JDBC) |
| Identifica la póliza por | `nro_poliza` + `nit_tercero` | La solicitud: póliza, clase, ramo y póliza SIMON se resuelven por el arrendatario (RN-014, RN-NEW-14) |
| Conceptos | Los envía el consumidor con `valor_reportado` y fechas | Los envía el consumidor (períodos, avisado, constituido, fechas) o se cargan solos para el amparo básico si no vienen |
| Fecha de aviso | Siempre `SYSDATE` | Parámetro `P_FCHA_AVISO` (obligatorio en el alta) |
| Causa | Siempre `'01'` | `P_CDGO_CAUSA`, por defecto `'01'`, validada contra `CAUSAS_SNSTRO` |
| Usuario de auditoría | `SNA_USRIO` = `nit_tercero` | `P_USUARIO` (DA-08) |
| Transacción | Nunca hace `COMMIT`; hace `ROLLBACK` ante error | `P_CONFIRMAR`: `COMMIT` único al final o decisión del llamador |
| Resultado | `po_codigo` mezcla `SQLCODE` y códigos propios; `po_mensaje` con prefijo de posición | `T_RESULTADO` con código, estado, categoría y regla; catálogo 1001 a 9999 |
| Alta de amparo adicional | Crea **otro siniestro** con otro número (llama a `F_Nmrcion_Snstros` en cada invocación) | Agrega el amparo al **siniestro existente** (modo `D`) |

### 2.2 Datos que el legacy recibe y el nuevo no tiene

| Campo legacy | Qué hace | Equivalente nuevo |
|---|---|---|
| `datos_b.fecha_ini_contr`, `fecha_fin_contr` | Inserta o actualiza `RSGOS_VGNTES_CNTRTOS` | Ninguno |
| `datos_b.observaciones`, `tipo_registro`, `tipo_poliza` | Se leen pero no se usan en `PRC_REGISTRA_SINIESTRO` | No aplica |
| `T_Servicios` | Detalle de servicios del amparo integral `08`; escribe `FCTRAS_AFCTDAS_SNSTRO` | Ninguno |
| `T_Doctos` | `prc_rgstro_doctos_siniestro` tiene el `INSERT` comentado: no hace nada | Ninguno (equivalente en efecto) |
| `pi_repoSini` (`'S'`/`'N'`) | Con `'N'` excluye la cuota de administración (`%02`) del avisado, del constituido y de la reserva, y crea el monto en cero | Ninguno |

---

## 3. Flujo del legacy, paso a paso

Las posiciones (`vg_pos`) son las que el procedimiento devuelve en el mensaje de error.

| Paso | Pos. | Qué hace | Código de error |
|---|---|---|---|
| 1 | 000 | Copia la entrada a variables de paquete (`vg_datos`, `vg_conceptos`, `vg_servicios`, `vg_doctos`). En febrero y marzo, si la mora no coincide con la fecha inicial del primer concepto, reescribe la fecha inicial de **todos** los conceptos con la mora (MDSB-756762 y MDSB-994207) | - |
| 2 | 000 | Normaliza el formato de `fecha_mora` (Mantis 66337). Ejecuta `ALTER SESSION SET NLS_LANGUAGE='SPANISH'` y `NLS_TERRITORY='SPAIN'` y no los restaura | - |
| 3 | 001 | Lee la póliza en `PLZAS` por número y NIT del tercero. Obtiene póliza SIMON, tipo, vigencia inicial, estado y vigencia final | `SQLCODE` 100 (sin datos); `SQLCODE` -1422 (varias filas) |
| 4 | - | Sin conceptos | -02 |
| 5 | - | Fecha de desocupación (`Pkg_Consulta_Indemnizacion.Fun_fecha_desocupacion`) y tipo de amparo (`AMPROS_PRDCTO.APR_TPO_AMPRO`) | -35 si no hay tipo |
| 6 | - | Amparo adicional (`A`): `ABS(TRUNC(MONTHS_BETWEEN(mora, desocupación)))` mayor que 3 | 49 |
| 7 | - | Amparo básico (`B`): exige concepto `01` y que los conceptos de siniestro tengan las mismas fechas | 50, 10 |
| 8 | 101 | Antigüedad del concepto de siniestro: colectiva con amparo `01` hasta 5 meses; colectiva con otro amparo, 2; individual, 5 | 51 |
| 9 | 102 | Antigüedad de conceptos de recuperación: hasta 5 meses | 52 |
| 10 | 002 | Con póliza SIMON y tipo `I`: provisoria, anulada, o conceptos de recuperación | -32, -33, -34 |
| 11 | 003 | Ya existe una deuda vigente (`DVA_ESTDO='01'`) con amparo `01` para la solicitud, y el amparo es básico | -35 |
| 12 | 004 | `ROUND(MONTHS_BETWEEN(TRUNC(SYSDATE), mora)) > 5`; mora mayor que `SYSDATE` | -36, -37 |
| 13 | 005 | Colectiva: vigencia inicial = `Fecha_Ingreso_Seg(...,'01')` truncada al día. La mora no puede ser anterior | -38 |
| 14 | 007 | Doble reporte por liquidación en estado `03` de otra mora que cubre esta mora | -42 |
| 15 | 008 | Ya hay un aviso de la solicitud con la misma fecha de mora | -44 |
| 16 | 009 | Amparo básico: estado de la póliza no está en (`V`, `P`) | -48 |
| 17 | 010 | Individual con póliza SIMON: `Pkg_Operacion.FUN_VALIDA_PAGO_PLZA` igual a `'N'` | -46 |
| 18 | 030 a 046 | `prc_rgstro_gral_siniestro`: consecutivo, `DDAS_VGNTES_ARRNDMNTOS`, validaciones de amparo adicional, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `DDAS_ARRNDTRIOS`, `RSGOS_VGNTES_CNTRTOS` | -96, -77, -78, -79, -80, -85, 3321 |
| 19 | 050 a 071 | `prc_rgstro_cnceptos_siniestro`: por cada concepto valida fechas y períodos, escribe `VLRES_SNSTROS` y `VLRES_DDAS`, liquida (`Inserta_Concepto_Liquidacion`), escribe `AMNTOS_SNSTROS`, ingresa la reserva y escribe `SNSTROS_NUEVOS` | -234, -236, -237, -96 a -106, -230, -240, -241 |
| 20 | 068 | `prc_rgstro_doctos_siniestro` (no hace nada) | - |

---

## 4. Matriz de comparación de validaciones

**Leyenda:** ✅ equivalente · ⚠️ equivalente con diferencias · ❌ sin equivalente en el catálogo ni en el código nuevo · ➕ existe solo en el nuevo.

### 4.1 Precondiciones y fechas

| # | Legacy | Equivalente en la corrida | Estado | Diferencia |
|---|---|---|---|---|
| V-01 | Póliza por número y NIT del tercero; si no existe, SQLCODE 100 | RN-014, RN-015, RN-NEW-14 (códigos 1002 a 1004, 1007) | ⚠️ | Cambia la forma de identificar: el nuevo parte de la solicitud y valida sucursal y compañía (RN-015). El legacy no verifica que la solicitud exista, esté estudiada ni pertenezca a la póliza (no encontré esa validación en el cuerpo) |
| V-02 | Sin conceptos (-02) | Código 1036, RN-NEW-104 | ⚠️ | El nuevo aplica 1036 al borrar el último concepto; en el alta, un amparo básico sin conceptos dispara la carga automática |
| V-03 | Tipo de amparo no recuperable (-35) | RN-081, RN-263-B (1020) | ✅ | |
| V-04 | Amparo `02` y `03` | RN-263-A (1019) | ⚠️ | El legacy no verifica el estado del amparo en el producto. El nuevo rechaza `02` y `03` y exige estado `V`. En la base, `02` y `03` tienen estado `R` y no se usan desde 2006 y 2004 |
| V-05 | Cualquier amparo tipo `A` | RN-069, DA-19 (solo `04` y `05`) | ❌ | Ver hallazgo H-01 |
| V-06 | Mora a máximo 3 meses de la desocupación (49) | RN-069 (1021) | ⚠️ | El nuevo exige que el inmueble esté desocupado, pero no valida la ventana de 3 meses. Ninguna regla del catálogo la contiene |
| V-07 | Amparo básico exige concepto `01` (50) | Código 1037 | ✅ | |
| V-08 | Conceptos de siniestro con fechas iguales (10) | RN-088, RN-090, RN-091 (1027, 1028) | ⚠️ | El nuevo valida cada concepto contra la mora; el legacy los compara entre sí |
| V-09 | Antigüedad por concepto: 5 meses, y 2 meses en colectiva con amparo distinto de `01` (51, 52) | RN-022 (1012) | ⚠️ | El nuevo solo tiene el tope de mora de 180 días. La regla de 2 meses para colectivas con amparo adicional no está en el catálogo |
| V-10 | SIMON tipo `I`: provisoria, anulada, recuperación (-32, -33, -34) | RN-028-A, RN-028-B, RN-083 (1008, 1009, 1024) | ⚠️ | El legacy aplica solo a tipo `I`; el nuevo aplica a toda póliza con número SIMON. El nuevo consulta `SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA` (D-10 pendiente de confirmar) y el legacy usa `Pkg_Consulta_Operacion.FUN_POLIZA_PROVISORIA`. No verifiqué que ambas den el mismo resultado |
| V-11 | Ya existe un siniestro vigente con amparo básico (-35) | RN-026 (1103) | ⚠️ | El legacy bloquea cualquier deuda vigente con amparo `01`. El nuevo permite otro siniestro si la mora es posterior a la del último. En datos desde 2026-06, solo 1 solicitud tiene más de una deuda vigente con amparo `01`; no puedo afirmar si es la forma o la práctica la que lo evita |
| V-12 | Mora mayor que 5 meses redondeados (-36) | RN-022 (1012) | ⚠️ | `ROUND(MONTHS_BETWEEN) > 5` rechaza desde unos 5,5 meses (unos 167 días). El nuevo rechaza desde 180 días. El nuevo acepta unas 2 semanas más de antigüedad |
| V-13 | Mora mayor que la fecha actual (-37) | RN-021, RN-023 (1010, 1013) | ⚠️ | Equivalente si el aviso es hoy. El nuevo acepta un aviso con fecha pasada, el legacy no |
| V-14 | Mora anterior a la vigencia o ingreso (-38) | RN-024 (1014) | ⚠️ | Colectiva: mismo origen (`Fecha_Ingreso_Seg`). Individual: el legacy usa `POL_FCHA_DSDE_INCIAL`; el nuevo usa `FUN_FCHA_INGRSO` |
| V-15 | Doble reporte por liquidación `03` (-42) | RN-NEW-36, RN-031 (1101) | ✅ | |
| V-16 | Misma fecha de mora (-44) | RN-025 (1102) | ✅ | `PRC_VALIDAR_MORA_UNICA` compara `SNA_FCHA_SNSTRO = V_MORA` sin `TRUNC`; `PRC_VERIFICAR_MISMA_MORA` sí usa `TRUNC`. Con una mora con hora el rechazo no se dispara |
| V-17 | Estado de póliza distinto de `V` o `P` en amparo básico (-48) | RN-016 (rama descartada R-G1-032) | ❌ | Ver hallazgo H-02 |
| V-18 | Individual SIMON sin primas pagadas (-46) | RN-017 (1006) | ✅ | |
| V-19 | Concepto con fecha final mayor que la vigencia final (-237) | RN-029-A, RN-029-B (1011) | ⚠️ | |
| V-20 | Más de 2 períodos (-234) | RN-128, RN-129 (1034) | ⚠️ | Ver hallazgo H-04 |
| V-21 | Valor asegurado nulo (-77), avisado mayor que asegurado (-78, excepto amparo `13`) | Ninguna | ❌ | El nuevo no valida que el avisado supere el valor asegurado |
| V-22 | Fecha de retiro del riesgo nula en amparo adicional (-79) | Código 1035 (carga de conceptos) | ⚠️ | El nuevo solo la usa al cargar conceptos del amparo básico |
| V-23 | Amparo `08`: servicios obligatorios, suma igual al avisado, suma menor que el asegurado, fechas (-77 a -106) | Ninguna | ❌ | Ver hallazgo H-01 |

### 4.2 Escrituras

| # | Tabla | Legacy | Nuevo | Estado |
|---|---|---|---|---|
| E-01 | `DDAS_VGNTES_ARRNDMNTOS` | Estado `01`, días y valor de desfase de los conceptos `RE%` | Estado `01`, desfase digitado o calculado (RN-076 a RN-078, RN-NEW-85, RN-NEW-86) | ⚠️ El legacy recibe los `RE%` ya calculados; el nuevo los calcula |
| E-02 | `AVSOS_SNSTROS` | 34 columnas posicionales: causa `01`, estado `01`, pago `00`, cobranza `C`, `SNA_USRIO` = NIT del tercero, `SNA_POLIZA_SIMON` nulo | Columnas por nombre; usuario de entrada; póliza SIMON informada | ⚠️ |
| E-03 | Certificado | Colectiva: máximo del mes actual por fecha de producción. Individual: máximo | `BUSCAR_CERTIFICADO` (RN-NEW-43) | ⚠️ No verifiqué que den el mismo número |
| E-04 | `AMPROS_SNSTROS` | Estado `02`, pagado 0 | Igual (`C_ESTDO_AMPARO_INICIAL`) | ✅ |
| E-05 | `DDAS_ARRNDTRIOS` | `RSGOS_VGNTES_NITS`; si no hay, `RSGOS_RCBOS_NITS` del último certificado; si no hay, error 3321 | Varias fuentes con respaldo y verificación de arrendatarios restringidos (RN-239, RN-NEW-55) | ➕ |
| E-06 | `RSGOS_VGNTES_CNTRTOS` | Inserta; si existe, actualiza fechas de inicio y fin del contrato | No toca la tabla | ❌ |
| E-07 | `VLRES_SNSTROS` | Siniestro: avisado = constituido = valor reportado. `RM%`: constituido = valor / períodos. `RE%`: constituido 0 | Avisado y constituido calculados (RN-085, RN-092, RN-171) | ⚠️ |
| E-08 | `VLRES_DDAS` | Insert con origen `G` | Igual | ✅ |
| E-09 | `FCTRAS_AFCTDAS_SNSTRO` | Una fila por servicio del amparo `08` | No existe | ❌ |
| E-10 | Liquidación | `Inserta_Concepto_Liquidacion` para todo concepto con estado de cuenta `S` | `PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION` solo para `01` y `02` | ⚠️ |
| E-11 | `AMNTOS_SNSTROS` | Montos por diferencia de canon y cuota entre meses con `PRC_CONSULTAR_ASEGURADOS_MES` | Aumentos delegados al paquete de liquidación (RN-NEW-91) | ⚠️ Núcleo de mayor riesgo; necesita prueba con datos |
| E-12 | Reserva | `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` con la suma de `RSGOS_VGNTES_AVLOR.RVL_VLOR` de canon y cuota. La rutina solo procesa pólizas de tipo `C` | Misma rutina, solo tipo `C`, valor de `DRV_ASGRDO` (RN-164 a RN-167) | ✅ El resultado es equivalente; verificar que `RVL_VLOR` y `DRV_ASGRDO` coincidan |
| E-13 | `SNSTROS_NUEVOS` | Siempre tipo `S` y amparo `01`, también para amparos adicionales | Solo en el alta; tipo `R` si no hay concepto `01` (RN-179, RN-180) | ⚠️ |
| E-14 | `DIRECCIONES`, `SLCTDES_ENVIAR_AREAS`, `CARPETA_UBICACION` (remota) | No | Sí (RN-155, RN-240) | ➕ |
| E-15 | Objeción por límite de cobertura | No | `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR` (RN-162, RN-163) | ➕ |
| E-16 | Documentos | `INSERT` comentado: no hace nada | No existe | ✅ |

---

## 5. Hallazgos priorizados

### Críticos (bloquean reemplazar el legacy)

**H-01. Los amparos más usados por el legacy no están soportados.**
`FUN_ES_AMPARO_ADICIONAL` solo reconoce `02`, `03`, `04` y `05`, y `PRC_VALIDAR_ENTRADA_REGISTRO` rechaza cualquier otro con código 1001. Conteo en `AMPROS_SNSTROS`, ramo 12:

| Amparo | Descripción | Registros | Último |
|---|---|---|---|
| `01` | Básico | 1.594.119 | - |
| `08` | Amparo integral | 52.024 | 2026-11-09 |
| `12` | Cuotas de administración copropiedades | 43.386 | 2026-09-01 |
| `04` | Amparo integral servicios públicos | 19.275 | 2026-09-05 |
| `13` | Cláusula penal | 89 | 2026-11-09 |
| `05` | Daños y faltantes | 399 | 2026-07-22 |

La forma `IRGSTROSNSTROS` solo maneja `04` y `05` (RN-069). Los amparos `08`, `12` y `13` entran únicamente por la interfaz de reporte. El nuevo paquete no cubre ese canal.

**H-02. Estado de la póliza.**
El legacy rechaza el amparo básico si `POL_ESTADO_PLZA` no está en (`V`, `P`). En la base, para el ramo 12 el estado `P` no existe (la `P` aparece como tipo de póliza). La condición equivale a exigir `V`. Distribución por estado: `C` 43.625, `V` 11.712, `R` 4.450, `A` 3.087, `T` 9.
El catálogo descartó esa rama (R-G1-032, RN-016) porque en la forma tenía el mensaje comentado. El nuevo solo valida la vigencia para tipo `I`. Una póliza colectiva fuera de estado `V` pasa sin validación.
**Decisión requerida:** confirmar con negocio si el estado debe bloquear en el paquete nuevo.

**H-03. Contrato de llamada.**
Los registros PL/SQL y `BOOLEAN` no se pueden enlazar desde JDBC. Si el consumidor es un microservicio Java, hace falta un envoltorio con tipos SQL. Además cambian los parámetros de entrada: el consumidor deberá enviar solicitud, sucursal, compañía y usuario, y dejar de enviar póliza y NIT.

### Altos

**H-04. Tope de períodos.**
El legacy permite hasta 5 períodos para colectivas con amparo `01` (GD933-2363), 2 para colectivas con otro amparo, y no valida tope para pólizas individuales. El nuevo aplica máximo 2 en todos los casos (RN-128, 1034), con recorte para el siniestro fraccionado. El mismo reporte puede aceptarse en uno y rechazarse en el otro.

**H-05. Cálculo de períodos y de liquidación.**
El legacy calcula `TRUNC(Fu_Resta_Mes30(fin, ini) / 30)`. La decisión DA-11 del nuevo usa `ROUND(DIAS/30)`. Con 45 días el legacy da 1 y el nuevo da 2. Los cortes de día para el mes de liquidación (mora entre el día 2 y 10, y día 11 o mayor) y el umbral de pago fraccionado (legacy: día mayor que 20; nuevo: `C_DIA_CORTE_FRACCIONADO = 15`) pueden dar resultados distintos. Falta una prueba A/B con los mismos datos.

**H-06. Liquidación de conceptos distintos de `01` y `02`.**
El legacy liquida todo concepto con estado de cuenta `S` (servicios públicos, daños, expensas, cláusula penal y otros). El nuevo liquida solo `01` y `02` (DA-19). Es consecuencia de H-01, pero hay que decidirlo aparte porque `04` y `05` sí están soportados por el nuevo.

**H-07. Ventana de desocupación y valor asegurado.**
La ventana de 3 meses (código 49) y la comparación del avisado contra el valor asegurado (-77, -78, -80) no tienen regla en el catálogo. Ambas protegen contra reportes por encima de la cobertura.

### Medios

**H-08. Amparo adicional con otra semántica.**
En el legacy, un amparo adicional crea un siniestro nuevo. La llave de `DDAS_VGNTES_ARRNDMNTOS` es (`DVA_NMRO_SLCTUD`, `DVA_FCHA_MRA`), así que no puede repetir la mora de un siniestro existente. En el nuevo, el amparo se agrega al siniestro existente y no cambia la mora (DA-19). Los datos que ya existen en la base siguen el modelo del legacy.

**H-09. Parámetro `pi_repoSini`.**
No hay equivalente. Con `'N'`, el legacy excluye la cuota de administración del avisado, del constituido y de la reserva (Mantis 83037). Hay que averiguar quién lo envía con `'N'`.

**H-10. Contrato del siniestro y servicios.**
Las fechas de contrato (`RSGOS_VGNTES_CNTRTOS`) y los servicios del amparo `08` (`FCTRAS_AFCTDAS_SNSTRO`) no los escribe el nuevo.

**H-11. Códigos de resultado.**
El legacy devuelve `SQLCODE` en algunos casos (100, -1422, ORA) y códigos propios positivos y negativos (10, 49 a 52, -02, -32 a -48, -77 a -106, -234 a -241). El nuevo devuelve 1001 a 9999 con categoría. Cualquier consumidor actual debe traducir.

### Bajos

- **H-12.** `RN-NEW-35` (doble reporte con el mes anterior) solo está en el nuevo. Rechaza reportes que el legacy acepta.
- **H-13.** El nombre de la constante `C_ERR_RECUPERACION_POLIZA_NO_SIMON` y su comentario ("poliza no SIMON no admite recuperacion") dicen lo contrario de lo que hace `PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA`: rechaza cuando la póliza **sí** tiene número SIMON, igual que el legacy (-34). El mensaje es correcto; el nombre de la constante confunde.
- **H-14.** El tope de mora usa mensajes distintos: legacy "menor a 5 meses" (-36), nuevo "menor a 6 meses" (1012).

### Observación sobre un hallazgo del `report.md`

**OBJ-01** advertía que el trigger `TRG_VALDA_VLD` también escribe `VLRES_DDAS`. El trigger es `BEFORE UPDATE` sobre `AVSOS_SNSTROS` y solo escribe cuando `SNA_ESTDO_SNSTRO` pasa a `'04'` (desistimiento). El alta y la anulación a `'06'` del nuevo no lo disparan. El legacy también escribe `VLRES_DDAS` a mano y funciona hace años. Se puede cerrar OBJ-01 con esta evidencia.

---

## 6. Reglas del catálogo que el legacy no respalda

Reglas del nuevo que el legacy no aplica. Si el nuevo paquete va a atender al mismo consumidor, son cambios de comportamiento que negocio debe aprobar.

| Regla | Efecto |
|---|---|
| RN-NEW-35 | Rechaza si el mes anterior tiene más de 1 período |
| RN-128, RN-130 | Recorta o rechaza más de 2 períodos |
| RN-162, RN-163 | Objeta el siniestro si el límite de cobertura venció |
| RN-NEW-03, RN-034 | Valida la causa contra `CAUSAS_SNSTRO` |
| RN-236 | Exige dirección del inmueble si no está en el seguro |
| RN-037-B | Seis meses mínimos entre siniestros de desempleo |
| RN-155 | Escribe en `CARPETA_UBICACION` por enlace remoto |
| RN-240 | Solicita el archivo de la solicitud |

---

## 7. Defectos del legacy (por lectura del código, sin ejecutar)

No conviene portarlos.

| # | Defecto | Efecto probable |
|---|---|---|
| D-L1 | Cada fallo ejecuta `ROLLBACK`. `PRC_REGISTRA_SINIESTROS_MASIVO` llama al procedimiento en un ciclo sin `COMMIT` entre siniestros y marca `po_codigo := 0` al final | Un fallo deshace los siniestros anteriores del lote que ya figuran como exitosos en la respuesta |
| D-L2 | `ALTER SESSION SET NLS_LANGUAGE/NLS_TERRITORY` sin restaurar | La configuración queda en la sesión; en un pool de conexiones afecta a otros usos |
| D-L3 | `prc_calc_rango_serv` lee solo `vg_servicios`. Para amparos distintos de `08` no vienen servicios, así que `v_fini` y `v_ffin` quedan nulos y la comparación `TRUNC(v_fini) <> TRUNC(...)` nunca es verdadera | La validación -96 no se ejecuta en la práctica |
| D-L4 | `f_calc_diff_conceptos` sobrescribe la diferencia en cada vuelta y devuelve la última | Solo es correcta con dos montos |
| D-L5 | La validación `vg_conceptos Is Null` va después del bloque de febrero y marzo que lee `T_Conceptos(1)` | Con conceptos vacíos en febrero o marzo falla con una excepción distinta del -02 |
| D-L6 | `po_codigo := Sqlcode` dentro de un manejador de `NO_DATA_FOUND` | El consumidor recibe 100, que parece un código de éxito parcial |
| D-L7 | `SNA_USRIO` se llena con `nit_tercero` | Se pierde quién registró. Los usuarios internos también son numéricos (por ejemplo `APR_USRIO` = `52550584`), por eso los datos no distinguen el caso |
| D-L8 | `DBMS_OUTPUT.PUT_LINE` de depuración en el flujo de inserción | Costo innecesario por llamada |
| D-L9 | Código muerto: bloque comentado de `PRUEBA_DATOS`, `INSERT` de documentos comentado | Ruido |

---

## 8. Recomendaciones

### 8.1 Decisión de alcance (antes de seguir)

El nuevo paquete puede ser una de dos cosas:

- **A. Reemplazo de la forma `IRGSTROSNSTROS`** (lo que hoy es). Entonces no sustituye a `PRC_REGISTRA_SINIESTRO`, que es otro canal. Hay que dejar escrito que ambos conviven y qué consumidores usan cada uno.
- **B. Reemplazo también de la interfaz de reporte.** Entonces el catálogo está incompleto: faltan las reglas de la sección 4 marcadas ❌ y los amparos `08`, `12`, `13`.

### 8.2 Si se elige B

1. Extraer las reglas de `PKG_INTERFACES_SINIESTROS` como una fuente nueva. La fábrica tiene la fase `extract_req` para requerimientos; ese procedimiento no es un requerimiento, pero se puede tratar como documento de especificación.
2. Agregar al catálogo: V-05, V-06, V-09 (2 meses), V-17, V-21, V-23, E-06, E-09 y `pi_repoSini`.
3. Decidir con negocio H-02, H-04 y H-05 (estado de póliza, tope de períodos, redondeo).
4. Diseñar un envoltorio con tipos SQL para la firma del consumidor (H-03).
5. Prueba A/B: tomar un conjunto de siniestros ya registrados por el legacy (por ejemplo del último mes, por tipo de póliza y amparo), reconstruir la entrada y comparar contra lo que escribiría el nuevo en `AVSOS_SNSTROS`, `VLRES_SNSTROS`, `AMNTOS_SNSTROS` y la liquidación.

### 8.3 En cualquier caso

- Preguntar al responsable del legacy quiénes lo invocan y con qué valor de `pi_repoSini`. No encontré llamadas en los tres microservicios del workspace.
- Cerrar OBJ-01 con la evidencia de la sección 5.
- Renombrar la constante `C_ERR_RECUPERACION_POLIZA_NO_SIMON` (H-13). Cambia el código generado y por regla de la fábrica requiere regenerar y recompilar; no lo toqué.
- Corregir `PRC_VALIDAR_MORA_UNICA` para comparar con `TRUNC` (V-16). Mismo comentario: es cambio del código generado.

---

## 9. Procedimientos relacionados que no analicé

`PRC_REGISTRA_SINIESTRO_CP` (cláusula penal, GD527), `PRC_REGISTRA_SINIESTROS_MASIVO`, `PRC_REGISTRA_OBJECION`, `PRC_REGISTRA_SUBSANACION`, `PRC_CALCULA_CUPO_AMP_INT` y las funciones de contingencia COVID-19. `PRC_REGISTRA_SINIESTRO_CP` repite el flujo con una validación propia de cláusula penal ya reportada; conviene incluirlo si el alcance es B.

---

## 10. Prueba de consistencia con datos reales (2026-12-01)

### 10.1 Método y límites

Se reprodujeron como consultas `SELECT` las reglas del paquete generado sobre los siniestros que ya existen en la base de desarrollo (ramo 12, avisos desde 2026-06-01, sin anulados). Si una regla rechaza un porcentaje alto de registros reales válidos, hay una divergencia entre la regla y la operación.

Límites:
- No se ejecutó `PRC_REGISTRAR_SINIESTRO`: el MCP es de solo lectura y el paquete escribe. Es una reproducción estática de predicados, no una ejecución.
- Los datos reflejan el estado actual. Una póliza o deuda pudo cambiar después del registro.
- No se sabe qué canal (forma o interfaz) creó cada registro. `AVSOS_SNSTROS` no tiene esa marca.
- El número de registros no ha sido contrastado con una segunda fuente.

Población: 52.084 avisos con amparo `01` (29.653 solicitudes). El 99,8 % son pólizas colectivas (51.955) y el 0,2 % individuales (129).

### 10.2 Resultados

| Regla del paquete generado | Registros reales que rechazaría | Lectura |
|---|---|---|
| RN-022 mora de más de 180 días | 0 de 52.084 | Consistente. La diferencia con el legacy (unos 167 días) no se manifiesta en los datos |
| RN-023 mora posterior al aviso | 0 | Consistente |
| RN-016 vigencia vencida (individuales) | 0 de 129 | Consistente |
| RN-034 causa inexistente | 0 | Consistente |
| RN-128 más de 2 períodos | 0. Máximo observado: 2 en colectivas y en individuales | Consistente. El legacy permite hasta 5 en colectivas, pero en la práctica no se usa |
| Legacy -36 (mora mayor de 5 meses) | 0 | Consistente |
| RN-088 fecha desde del concepto distinta de la mora | 1.022 de 51.945 colectivas (2,0 %). En la mayoría el desde cae 30 o 31 días después de la mora | **Divergencia.** La regla es más estricta que la operación real |
| RN-090 fecha hasta mayor que mora más períodos | 982 de 51.945 colectivas (1,9 %) | **Divergencia**, probablemente del mismo origen que RN-088 |
| RN-NEW-35 mes anterior con más de 1 período | 23 de 55.292 (0,04 %) | Casi sin impacto |
| RN-026 ya había un aviso con mora igual o posterior | 48 de 55.292 (0,09 %) | Casi sin impacto |
| Legacy -35 (deuda anterior vigente con amparo `01`) | 1.091 de 55.292 (2,0 %) | La operación sí admite avisos con otra deuda abierta; el nuevo es coherente con eso, el legacy no |
| Legacy -48 (estado de póliza distinto de `V` hoy) | 12 colectivas y 26 individuales (0,07 %) | Impacto bajo, pero el estado actual puede haber cambiado desde el registro |

El resumen: **el núcleo del paquete generado es consistente con la operación real.** Ninguna de las reglas de fechas de mora, vigencia, causa ni tope de períodos rechazaría un registro existente.

### 10.3 Hallazgo importante: amparos adicionales

Se midió cuántos amparos adicionales comparten aviso con el amparo `01` en todo el histórico del ramo 12:

| Amparo | Registros | Con `01` en el mismo aviso |
|---|---|---|
| `04` | 19.275 | 4 |
| `05` | 399 | 0 |
| `02`, `03`, `06`, `07`, `09`, `10` | 125 | 0 |
| `08` (desde 2026-06) | 2.215 | 0 |
| `12` (desde 2026-06) | 942 | 0 |
| `13` (desde 2026-06) | 20 | 0 |

En producción, **cada amparo adicional es su propio aviso**, no una ampliación del aviso del amparo básico. El paquete generado (DA-19, `PRC_VALIDAR_AMPARO_ADICIONAL`) exige que el aviso ya tenga el amparo `01` y agrega el adicional al mismo aviso. Con los datos actuales, ese camino rechazaría casi todos los casos reales de `04` y `05` con el código 1038.

Esto no depende del legacy: es una diferencia entre lo que asumió el diseño y lo que muestran los datos. Conviene revisarlo con el aprobador antes de dar por válido el modo `D` del paquete.

Otros hechos de la misma consulta (desde 2026-06):
- El amparo `04` tiene desocupación informada en 28 de 29 casos y el `05` en 2 de 2, lo que respalda RN-069.
- El amparo `08` no tiene desocupación en 1.993 de 2.215 casos y el `13` en 15 de 20. RN-069 no aplica a esos amparos en el legacy.
- Hay moras con hasta 229 días entre mora y aviso en amparos distintos del `01`. Las reglas de 180 días del paquete generado también los rechazarían.

### 10.4 Qué queda sin probar

- La reserva: solo verifiqué que 1.882 de 2.000 colectivas recientes tienen movimiento en `MVNTOS_RSRVA`. No se comparó el valor contra `DRV_ASGRDO`.
- La liquidación y los aumentos (`AMNTOS_SNSTROS`): requieren ejecutar `PKG_LQDCN_SNSTROS`.
- Qué canal creó cada registro, para atribuir las divergencias de RN-088 y RN-090 a la forma o a la interfaz.

---

## 11. Ejecución de los pasos de la consulta contra avisos reales (2026-12-01)

### 11.1 Por qué no se ejecutó `PRC_CONSULTAR_SOLICITUD` completo

En una transacción `READ ONLY` las 6 solicitudes probadas devolvieron 1114 (`RN-256-B`). La causa: `IBUSCA_ARRENDATARIO` e `IBUSCA_POLIZA` llaman a `PK_TERCEROS.F_NOMBRES`, que llama a `PKG_API.Prc_Retorna_Nombres` por el DB link `PSAI_DBAUTO_TERCEROS.WORLD`, y esa rutina escribe (`ORA-01456`). La consulta del paquete no es de solo lectura en la práctica.

### 11.2 Método

`tools/consistencia_consulta_rgstro.py` ejecuta, por cada aviso real, un bloque anónimo que reproduce los pasos de `PRC_ORQ_CONSULTAR_CABECERA`, `PRC_ORQ_CONSULTAR_FECHAS` y la carga del riesgo vigente con el mismo SQL y las mismas funciones externas del paquete, sin el nombre del tercero. La fecha de referencia es la fecha de aviso real, y las comprobaciones de mora única excluyen el propio aviso, para simular el día del registro. La sesión es `READ ONLY` y termina con `ROLLBACK`.

- **Muestra:** los 150 avisos colectivos más recientes y todos los individuales de noviembre de 2026 (10), amparo `01`. Total 160.
- **Detalle por caso:** `validacion_consistencia_2026-12-01/consistencia_consulta.json`.
- **Límites:** el período contable, la fecha de pago y los valores del riesgo se leen con su estado de hoy, no del día del aviso. Todos los avisos son de noviembre y el período contable vigente sigue siendo `112026`, así que la deriva es baja, salvo en valores con aumento posterior. No se sabe qué canal creó cada aviso.

### 11.3 Resultados por regla

| Paso o regla | Resultado en 160 avisos |
|---|---|
| Arrendatario (RN-073) | 160 OK |
| Póliza resuelta igual a la del aviso (RN-NEW-14, RN-NEW-27) | 160 de 160 |
| Sucursal y compañía (RN-015) | 160 OK |
| Fecha de pago (RN-NEW-22, RN-030) | 160 OK; igual a la registrada en `SNSTROS_NUEVOS` en 160 de 160 |
| Mora: 180 días, posterior al aviso, ingreso al seguro (RN-022, RN-023, RN-024) | 160 OK |
| Mora única, mora más reciente, rango pagado (RN-025, RN-026, RN-027-A) | 160 OK |
| Desempleo (no bloquea) | 160 sin error |
| Vigencia individual (RN-016) | 10 de 10 OK |
| **Vigencia de cobro individual (RN-029-B)** | **10 de 10 rechazados (1011)** |
| Primas pagadas, individual (RN-017) | 10 de 10 con error `ORA-20502` de `FUN_VALIDA_PAGO_PLZA`: el paquete devolvería 2001 |
| Póliza provisoria o anulada (RN-028) | 10 de 10 sin evaluar: `SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA` escribe (`ORA-01456`) |

### 11.4 Comparación de lo calculado contra lo registrado

| Dato | Coincide | Lectura |
|---|---|---|
| Valor mensual del canon (riesgo vigente contra `VSN_VLOR_AVSDO / VSN_PRDOS`) | 151 de 159 | 4 colectivas tienen hoy un canon mayor que el registrado, probablemente por un aumento posterior. En 4 individuales lo registrado es 1,5 o 2 veces el canon mensual: el avisado guarda más períodos que `VSN_PRDOS` (ver 11.5) |
| Valor mensual de la cuota de administración | 34 de 34 con cuota | Consistente |
| Períodos con `ROUND(días/30)` (DA-11) | 144 de 160 (90 %) | |
| Períodos con `TRUNC(días/30)` | 151 de 160 (94 %) | Las 7 diferencias extra de `ROUND` son siniestros fraccionados (mora día 3 a 15) donde `ROUND` da 3 y lo registrado es 2. El recorte a 2 períodos (RN-128) los iguala en las colectivas. Quedan unos 7 avisos con 1 período registrado y 2 calculados, que parecen ajustes manuales |
| Mora propuesta (primer día del mes anterior al aviso, RN-NEW-23 y RN-NEW-24) | 84 de 160 | En 51 casos la mora real es un mes después de la propuesta (aviso en noviembre con mora del 1 de noviembre). Es solo una propuesta: en el registro la mora llega como entrada |

### 11.5 Hallazgos

1. **RN-029-B rechaza toda póliza individual vigente.** La condición es `TRUNC(fecha hasta del cobro) < TRUNC(POL_FCHA_HSTA_INCIAL)`. La fecha hasta del cobro es el último día del mes del aviso, y las 10 pólizas tienen vigencia hasta 2027, así que siempre se cumple. El paquete copió la forma de forma literal (`.fmt`, líneas 2555 a 2561, ajuste de pagos anticipados de 2012). Hay dos explicaciones posibles: la forma también bloquea estos casos (y entonces los avisos individuales entran por otro canal), o en la forma `DVA_FCHA_HSTA` no es la fecha que calcula el paquete. Hay que confirmarlo con negocio antes de usar el paquete con pólizas individuales.
2. **La consulta escribe por dos dependencias.** `PK_TERCEROS.F_NOMBRES` (por `PKG_API` remoto) y `SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA` (D-10). `PRC_CONSULTAR_SOLICITUD` no se puede exponer como operación de solo lectura ni ejecutar en una réplica de lectura. Hay que registrarlo en el diseño y en la sección "No verificable" de `verify`.
3. **`FUN_VALIDA_PAGO_PLZA` falla en desarrollo** con `ORA-20502` (no encuentra la secuencia de la póliza SIMON) para las 10 individuales. Es un problema de datos del ambiente: el legacy llama a la misma función. Pero significa que en desarrollo ninguna póliza individual con número SIMON pasaría la consulta (código 2001).
4. **Individuales con avisado mayor que los períodos.** En 4 de 10 individuales, `VSN_VLOR_AVSDO` equivale a 3 cánones con `VSN_PRDOS = 2`, o a 2 con `VSN_PRDOS = 1`. Concuerda con un recorte de períodos que conserva el avisado completo y pasa la diferencia a desfase (RN-128, RN-130). El cálculo de acumulados de recorte del paquete (`PRC_AJUSTAR_ACUMULADOS_RECORTE`) debe dar el mismo resultado. Queda pendiente probarlo.
5. **El núcleo de cabecera y fechas es consistente.** Póliza, sucursal, fecha de pago, validaciones de mora y valores del canon coinciden con lo registrado en el 94 % a 100 % de los casos colectivos, que son el 99,8 % del volumen.

### 11.6 Qué sigue sin probar

- El registro completo (escribe) y la liquidación delegada a `PKG_LQDCN_SNSTROS`.
- La carga desde recibos y los casos de retiro: en la muestra, 159 de 160 resolvieron la póliza por riesgo vigente.
- Los amparos adicionales `04` y `05` (ver 10.3).
