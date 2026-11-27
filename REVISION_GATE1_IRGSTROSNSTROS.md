> **Documento histórico** (conservado como registro del Gate 1 del 2026-11-17). No refleja el estado actual: ver `ESTADO.md`. No se edita su contenido.

# Revisión del Gate 1: IRGSTROSNSTROS (2026-11-17)

Alcance de la revisión: `runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` (417 reglas, 308 aplican) y
`runs\IRGSTROSNSTROS__PKG_LQDCN_SNSTROS` (74 reglas, 70 aplican). El Gate 1 NO está aprobado: este documento lista lo que
hay que decidir antes de aprobar. Nombres de paquete provisionales.

## 1. Comprobaciones automáticas

| Comprobación | Registro | Liquidación |
|---|---|---|
| Descartes "duplicada de X" cuyo destino no existe o también está descartado | 0 | 0 |
| `rn_propuesto` repetidos entre reglas que aplican | 0 | 0 |
| `orden` único entre reglas que aplican | 308 de 308 | 70 de 70 |
| Reglas que aplican con `vigente: false` o "sin invocadores" | 0 | 0 |
| Reglas `adaptada` con `regla_api` vacía o muy corta | 0 | 0 |
| Reglas con fuente `fmt:` cuyo rango de líneas contiene algún identificador de su condición | 288 de 289 | 69 de 69 |
| Tablas base con regla de INSERT y UPDATE (`TABLE USAGES`) | 4 de 4 (con DELETE en 3) | no aplica |
| RN del catálogo con regla que aplica | 150 de 186 (81%) | 32 de 32 (100%) |
| RN sin ninguna regla | 0 | 0 |
| Columnas de las reglas de persistencia contra la base real (MCP, `USER_TAB_COLUMNS`) | 3 reglas con columnas que no existen | sin observaciones |

Notas:
- La única regla con rango que no calza es R-G5-057, que cita dos rangos. Es un falso positivo del método.
- `AVSOS_SNSTROS` no tiene regla de DELETE y es lo correcto: `ON-DELETE` de SNA marca el aviso como anulado (H-24).
- `CARPETA_UBICACION` existe en la base como sinónimo público, no como tabla del esquema.
- Las 36 RN de registro que quedaron solo con reglas descartadas son duplicados de reglas que sí aplican, mapeos de
  errores de Forms y una rama inalcanzable (RN-124). Conviene mirar RN-049, RN-145, RN-109, RN-185 y RN-253.

## 2. Decisiones que hay que tomar

### D1. Quién es dueño de la lógica compartida entre los dos paquetes
Registro invoca, y también tiene reglas propias sobre, funciones que pertenecen a F13 y F14:
`PR_ENVIA_LIQUIDACION` (R-G5-045, R-G5-048), `PR_CAMBIA_LIQUIDACION` (R-G5-048), `FU_BORRA_LIQ` y `FU_BORRA_AMNTOS`
(R-G5-055, R-G5-056), `PR_BORRA_VALOR` (R-G5-057), `VALIDAR_CUOTA` y `VALIDA_CNCPTO_SIN` (R-G6-012). Liquidación ya tiene
reglas para las mismas funciones (9, 14, 3, 2, 3 y 1 reglas respectivamente). Además R-G6-029 se descartó de registro con
el motivo "pertenece a F13, fuera del alcance". Con dos paquetes se arriesga implementar lo mismo dos veces.
Recomendación: liquidación es dueña de todo eso; registro solo lo invoca y esas reglas de registro pasan a `adaptada`
("invoca al paquete de liquidación"). R-G6-029 vuelve a aplicar como invocación.

### D2. Reglas de persistencia con columnas que no existen en la tabla
- R-G1-081 y R-G1-082 (INSERT y UPDATE de `DDAS_VGNTES_ARRNDMNTOS`) incluyen `DVA_FCHA_DSDE`, `DVA_FCHA_HSTA`,
  `DVA_NMRO_PLZA`, `DVA_CLSE_PLZA` y `DVA_RAM_CDGO`. La tabla real tiene 13 columnas y ninguna de esas.
- R-G3-029 (INSERT de `AMPROS_SNSTROS`) incluye `AMS_CLSE_PLZA` y `AMS_NMRO_PLZA`, que tampoco existen.
Son ítems de pantalla, no columnas: la póliza se guarda en `AVSOS_SNSTROS` (`SNA_NMRO_PLZA`, `SNA_CLSE_PLZA`, `SNA_RAM_CDGO`).
Recomendación: corregir las tres reglas quitando esas columnas, como decisión de aprobador. Si no, `verify` las marcará.

### D3. Persistencia implícita con confianza baja
- R-G1-084: UPDATE de `AVSOS_SNSTROS` al cambiar la fecha de aviso o la póliza; "clave del aviso por confirmar".
- R-G2-091: UPDATE de los ítems editables del aviso consultado (fecha de aviso, causa, valores avisado y constituido,
  póliza SIMON); las columnas se infirieron de los ítems.
- R-G2-126: UPDATE de `DVA_FCHA_DSCPCION`; el propio extractor dice que la persistencia real la hace la forma
  `IDSCPCION`, que no está visible.
Decisión: ¿el paquete debe permitir modificar un aviso ya registrado (R-G1-084, R-G2-091)? ¿Quién escribe la fecha de
desocupación (R-G2-126), este paquete o `IDSCPCION`? Si la respuesta es "no", se descartan las tres.

### D4. División por cero en `VSN_PRDOS`
R-G5-070 (confianza baja) quedó descartada como "nota de hallazgo". Es un comportamiento real: con `VSN_PRDOS = 0` la
forma falla con ORA-01476 en `POST-INSERT`, `POST-UPDATE`, `PRE-UPDATE` y `PRE-INSERT`. Ninguna regla de F11 exige
períodos mayores que cero.
Recomendación: reclasificarla como `adaptada`: "`VSN_PRDOS` debe ser mayor que 0; si no, rechazo con mensaje".

### D5. Comportamiento defectuoso que hoy se replicaría
R-G1-027 (liquidación, regla `ui` que aplica como `adaptada`): `PR_CAMBIO_SEGURO` nunca asigna su parámetro `MENSAJE1`,
así que el llamador iguala constituido y asegurado incluso cuando hubo un rechazo tipo `E`. La regla deja abierta la
decisión: replicar o hacer que el resultado del cambio de seguro condicione la igualación.

### D6. Constantes embebidas que deben ser parámetros
R-G4-048 (rol `'9'`), R-G1-037 y R-G6-024 (ramo `'12'`), R-G1-042 (parámetros `3/33/506` de desempleo) y R-G6-038
(`USER` en lugar del usuario autenticado, H-23). Confirmar que se implementan con parámetro configurable y de dónde sale
cada valor. Las demás constantes (sucursal, compañía) no aparecen en las reglas que aplican.

### D7. Hallazgos (a revisar uno por uno, como se acordó)
El clasificador solo los cita en `motivo`; ninguna regla se corrigió ni se descartó por un hallazgo.

| Hallazgo | Reglas | Qué dice el hallazgo |
|---|---|---|
| H-04 | R-G3-028, R-G6-034, R-G6-042 (registro), R-G1-038 (liquidación) | Unidades sin invocadores; las 4 reglas están descartadas |
| H-05 | R-G5-005 | Triggers de `SNA_POLIZA_SIMON` copiados de `DVA_VLOR_DSFSE` |
| H-06 | R-G6-029; R-G1-035 | `VALIDA_CNCPTO_SIN` es inoperante (el `SUM` nunca da `NO_DATA_FOUND`) |
| H-07 | R-G6-033 | `VALIDAR_DEUDA` retorna antes de mostrar "No puede borrar todos los conceptos" |
| H-10 | R-G3-027, R-G5-069 | Teclas anuladas con `null;` |
| H-11 | R-G1-080, R-G4-015, R-G4-050, R-G4-059 | `TRAER_PERIODOS` no asigna su parámetro OUT y redondea |
| H-13 | R-G5-024; R-G1-009, R-G1-067 | Dos grafías `VPR_VLOR_BSE` y `VPR_VLOR_BASE`. Ambas existen en `VLRES_PRDCTO`, así que no es un error de ortografía y hay que decidir cuál usar en cada caso |
| H-19 | R-G6-042 | Código comentado con reglas históricas |
| H-22 | R-G2-087, R-G2-089, R-G6-030; R-G1-036 | `KEY-COMMIT` hace `POST` antes de las validaciones: en la API se valida primero |
| H-24 | R-G2-021 | `ON-DELETE` de SNA anula; `KEY-DELREC` de VSN sí borra |
| H-25 | R-G3-003 | LOV de amparos sin filtro de vigencia |
| H-26 | R-G5-006 | Compara días con valor en el desfase |
| H-02 | R-G1-013 (liquidación) | Mensaje de depuración que aborta el trigger; descartada |
| H-23 | R-G1-068 (liquidación) | Inserta `USER` y no el usuario autenticado |

## 3. Qué haría tras tus respuestas
1. Registrar D1 a D6 en `decisiones_aprobador.md` de cada corrida (como DA-xx), con la regla que cambia y por qué.
2. Reclasificar las reglas afectadas con la fábrica, sin volver a extraer, y regenerar `rules.md`.
3. Aprobar el Gate 1 con el nombre real de quien lo apruebe.
4. Pasar al diseño, que todavía hay que generalizar para esta forma.

## 4. Estado tras la primera ronda de decisiones (2026-11-17)

Aplicado con `ajustes_aprobador.json` (por corrida) y registrado en `decisiones_aprobador.md`. Registro queda con 307 reglas
que aplican y 110 descartadas.

- **D1 (resuelta):** liquidación es dueña. En registro, R-G5-045, R-G5-048, R-G5-055, R-G5-057 y R-G6-029 pasan a `adaptada`
  (solo invocan); R-G5-056 queda descartada por duplicada de R-G1-072 a R-G1-074. R-G6-012 se queda en registro porque
  `FU_ACTUALIZA_DEUDA` es de F15.
- **D2 (resuelta y ampliada):** corregidas R-G1-081, R-G1-082 y R-G3-029. Al comparar con las columnas NOT NULL de la base
  aparecieron faltantes que también se corrigieron: el INSERT de la deuda no tenía `DVA_ESTDO` ('01'), `DVA_DIAS_DSFSE` (0) ni
  `DVA_VLOR_DSFSE` (0), y el de amparos no tenía `AMS_VLOR_PGDO` (0).
- **D3, fecha de desocupación (resuelta por evidencia):** la escribe `PKG_NVDDES_INDMNZCNES.PRC_DESOCUPA`, llamado desde la
  forma `IDSCPCION` (la forma de registro solo la abre). R-G2-126 queda descartada. Las otras dos reglas de D3
  (R-G1-084 y R-G2-091, modificar un aviso ya registrado) siguen pendientes.
- **Pendientes:** D3 (modificar avisos), D4, D5, D6 y D7. Además, R-G1-083 es un INSERT parcial en `AVSOS_SNSTROS` (6 columnas,
  faltan 13 NOT NULL) y R-G2-090 es el INSERT completo: probablemente R-G1-083 es duplicada y conviene descartarla.

## 5. Segunda ronda (2026-11-17): D3, D4, D5 aplicadas y revisión de hallazgos

Registro queda con 307 reglas que aplican y 110 descartadas; liquidación, con 70 y 4. Cobertura del catálogo RN: sin cambios.

### 5.1 Decisiones aplicadas
- **D3, modificar un aviso registrado (DA-04):** R-G2-091 queda con confianza alta. Columnas actualizables según el `.fmt` (propiedad
  Update Allowed): `SNA_FCHA_AVSO`, `SNA_CAUSA_SNSTRO`, `SNA_VLOR_AVSDO`, `SNA_VLOR_CNSTTDO`, `SNA_VLOR_SLVMNTO_RCBRO`, `SNA_POLIZA_SIMON`
  y `SNA_FCHA_MDFCCION`. Clave `SNA_PK` (`SNA_NMRO_SNSTRO`, `SNA_RAM_CDGO`), verificada en la base. La póliza y el ramo no se pueden
  cambiar en un aviso creado (Update Allowed = No). R-G1-084 pedía actualizar la póliza y el ramo, así que se descartó como duplicada.
- **D4, división por cero (DA-05 de registro):** R-G5-070 pasa a validación `VSN_PRDOS > 0` (`RN-NEW-103`, mensaje propuesto).
- **D5, `PR_CAMBIO_SEGURO` (DA-05 de liquidación):** el cambio de seguro devuelve su resultado y la igualación de constituido y
  asegurado (R-G1-006) solo ocurre sin error. Ajustadas R-G1-027, R-G1-006 y R-G1-021.
- Todas las claves primarias se confirmaron en la base: `DVA_PK` (solicitud, mora), `SNA_PK` (siniestro, ramo), `AMS_PK`
  (amparo, ramo, siniestro) y `VSN_PK` (siniestro, concepto, amparo, ramo, liquidación). Como la mora es parte de la clave de la
  deuda, R-G1-082 (UPDATE de `DVA_FCHA_MRA`) debe ubicar la fila por la mora anterior en el diseño.

### 5.2 Hallazgos que propongo cerrar sin decisión de negocio
| Hallazgo | Evidencia | Propuesta |
|---|---|---|
| H-04 (código sin invocadores) | Las 4 reglas están descartadas y ninguna regla que aplica depende de ellas | Cerrado |
| H-05 (triggers copiados en `SNA_POLIZA_SIMON`) | R-G5-005 ya implementa el upsert de `RE01` en `DVA_VLOR_DSFSE`; el trigger copiado no tiene lógica propia | Implementar solo en `DVA_VLOR_DSFSE`; no portar la copia |
| H-10 (teclas anuladas) | Pantalla | Cerrado |
| H-11 (`TRAER_PERIODOS`) | `PERIODOS NUMBER(4) := DIAS/30` redondea al entero; el parámetro OUT no se asigna | Calcular `ROUND(días/30)` explícito y eliminar el OUT |
| H-19 (código comentado) | Reglas históricas ya descartadas | Cerrado |
| H-22 (`POST` antes de validar) | Ya resuelto: la API valida antes de escribir (R-G2-087, R-G2-089, R-G6-030, R-G1-036) | Cerrado |
| H-24 (anular frente a borrar) | `ON-DELETE` de SNA hace UPDATE a estado '06' y pago '02'; `KEY-DELREC` de VSN borra | Modelar anulación del aviso y borrado de concepto como operaciones distintas |
| H-25 (LOV de amparos sin filtro) | R-G3-003 ya filtra `APR_ESTDO_AMPRO = 'V'` en el código | Cerrado |

### 5.3 Hallazgos que necesitan tu decisión
**H-02, mensaje de depuración que aborta (R-G1-013).** Se ejecuta cuando se edita el valor avisado de un registro ya guardado
(`RECORD_STATUS = 'CHANGED'` y `ANT_VLOR_AVSDO != DRV_VLOR_AVSDO`). Hoy el usuario recibe el error 'cambio la fecha hasta' y no puede
salir del campo, así que en la práctica editar el avisado de un concepto existente está bloqueado. Quitar el mensaje habilitaría un
flujo que hoy no funciona. Pregunta: ¿se permite modificar el valor avisado de un concepto ya registrado? Si sí, se ejecuta la
asignación posterior y se llega a R-G1-040; si no, se rechaza con un mensaje claro.

**H-06, `VALIDA_CNCPTO_SIN` inoperante (R-G1-035 y R-G6-029).** Debería insertar un concepto '01' con valor 0 cuando un aumento '02'
no tiene '01' el mismo día, pero nunca lo hace. En los últimos 24 meses hay 198.637 aumentos '02' y 5.947 (3,0%) no tienen '01' ese día.
Propuesta: replicar el comportamiento real y no implementar el relleno, porque implementarlo cambiaría datos que hoy se aceptan.
Alternativa: reescribirlo con `NOT EXISTS`.

**H-07, mensaje inalcanzable en `VALIDAR_DEUDA` (R-G6-033).** Hoy un siniestro sin conceptos termina en 'Error la deuda del siniestro
no fue creada' y se borra la deuda (`BORRAR_DVA`). Propuesta: rechazarlo con el mensaje de la intención original, 'No puede borrar todos
los conceptos del siniestro'. El resultado es el mismo y el texto es claro.

**H-13, dos columnas `VPR_VLOR_BSE` y `VPR_VLOR_BASE`.** No es una errata. En `VLRES_PRDCTO` (77 filas) `VPR_VLOR_BSE` está en 9 y
guarda el concepto de recuperación mensual (por ejemplo '01' tiene 'RM01', '15' y '16' tienen 'RE15', '32' tiene 'RECP');
`VPR_VLOR_BASE` está en las 77 y es otro código ('07', '08', '27'...), igual al propio concepto en 33 filas. Propuesta: usar `BSE`
donde la forma lo hace (R-G1-009, R-G5-036, R-G5-039, R-G5-041, R-G5-042, R-G5-057) y `BASE` en la exclusión de la LOV y en deducibles.
Hallazgo adicional: la consulta de deducibles (R-G1-067) filtra `VPR_TPO_VLOR = 'D'` y en la tabla no hay ninguna fila con ese tipo (la
'D' solo aparece en `VPR_ESTDO_CNTA` de 4 conceptos de recuperación). Con los datos actuales `INSERTA_CONCEPTO_DEDUCIBLE` no
encuentra nada. Pregunta: ¿los deducibles siguen vigentes? Si no, se descarta R-G1-067.

**H-23, `USER` de la base frente al usuario autenticado (R-G6-038, R-G1-068).** La forma escribe el usuario de la base en
`VLD_USRIO`. Propuesta: usar el usuario de entrada del paquete. Cambia el valor que se guarda; confirma que ningún proceso
posterior depende de que sea el usuario de la base.

**H-26, comparación de días contra valor en el desfase (R-G5-006).** `ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE` casi siempre es
verdadero. La intención es comparar `ANT_VLOR_DSFSE` con `DVA_VLOR_DSFSE`. No pude comprobar el efecto con datos porque los totales
`AMS_VLOR_AVSDO` no coinciden con una suma simple de los valores. Propuesta: corregir la comparación; necesita confirmación de
negocio porque cambia los totales que se guardan.

### 5.4 Pendientes del Gate 1
D6 (constantes que pasan a parámetros), R-G1-083 (INSERT parcial, probable duplicada de R-G2-090), y los seis hallazgos de 5.3.

## 6. Tercera ronda (2026-11-17): hallazgos cerrados y evidencia sobre deducibles

Registro queda con 308 reglas que aplican y 109 descartadas; liquidación, con 69 y 5. En liquidación, RN-212 (R-G1-035) queda solo con
una regla descartada a propósito (DA-06), por eso el recall del catálogo baja a 31 de 32.

### 6.1 Hallazgos cerrados
| Hallazgo | Decisión | Regla(s) |
|---|---|---|
| H-04, H-10, H-19, H-22, H-25 | Cerrados sin cambios | — |
| H-05 | El upsert de `RE01` solo en `DVA_VLOR_DSFSE` | R-G5-005 |
| H-06 | Replicar lo que hace hoy: no se implementa `VALIDA_CNCPTO_SIN` | R-G1-035 descartada; R-G1-036 y R-G6-029 invocan solo `VALIDAR_CUOTA` |
| H-07 | Rechazar el siniestro sin conceptos con el mensaje original | R-G6-033, ahora `adaptada` (`RN-NEW-104`) |
| H-11 | `ROUND(días/30)` explícito y sin parámetro OUT | R-G4-059, R-G4-015, R-G4-050 |
| H-23 | Guardar el usuario de entrada | R-G6-038, R-G1-068 |
| H-24 | Anular el aviso y borrar un concepto son operaciones distintas | R-G2-021 |
| H-26 | Comparar `ANT_VLOR_DSFSE` con `DVA_VLOR_DSFSE` | R-G5-006 |

Dos consecuencias a tener presentes:
- **H-11 y R-G4-050:** `V_PRDO` nunca se asignaba. Al quitar el parámetro de salida, el siniestro fraccionado con más de 2 períodos
  sigue rechazándose siempre, como hoy. Si se asignara el período contable, se activaría el recorte a 2 períodos que la forma
  pretendía. Es un cambio de comportamiento que no está decidido.
- **H-26:** el cambio de comparación modifica los totales que se guardan frente a la forma original. Validar con negocio.

### 6.2 Deducibles (H-13): evidencia
Qué encontré en la base PSAI:
1. **Configuración.** `DEDUCIBLES` solo considera amparos adicionales (`APR_TPO_AMPRO = 'A'`) con `APR_TNE_DDCBLE_SN = 'S'`, porcentaje
   distinto de 0 y mínimo distinto de 0. Solo los amparos '02' y '03' lo cumplen (10% y 2 salarios mínimos diarios), y ambos están
   en estado 'R', que la forma rechaza como no vigentes (RN-263). Los amparos vigentes '04', '05', '07' y '08' tienen porcentaje 0 y
   mínimo 0. El amparo básico '01' no es adicional. Resultado: el deducible calculado es 0 en todos los casos que la forma admite.
   Además la función lo fuerza a 0 para las sucursales 0513, 6612 y 6811.
2. **Conceptos.** Existen cuatro conceptos de deducible en el ramo 12: '10' (servicios públicos), '11' (reconexiones), '12' (daños y
   faltantes) y '24' (amparo integral), todos con `VPR_TPO_VLOR = 'R'` y `VPR_ESTDO_CNTA = 'D'`. La consulta que trae la forma
   (`INSERTA_CONCEPTO_DEDUCIBLE` local, R-G1-067) filtra `VPR_TPO_VLOR = 'D'` y no coincide con ninguno. La versión de ese procedimiento
   que existe en la base filtra `VPR_ESTDO_CNTA = 'D'`, que sí coincide.
3. **Uso.** En `VLRES_SNSTROS` el último registro de esos conceptos es de 2018 (1 fila) y antes 2014, con 23 filas en 2013. En
   `VLRES_DDAS` el concepto '24' aparece hasta 2026 (6 filas en 2026, 3 en 2025, 20 en 2024), pero esta forma no puede escribirlo
   por el punto 2, así que lo escribe otro proceso.

Conclusión: en esta forma los deducibles no producen nada hoy. Propongo no implementar la rama de deducibles en liquidación
(R-G1-053, R-G1-054, R-G1-067 y R-G1-068) y dejar `DEDUCIBLES` fuera. Riesgo: si negocio activa un deducible en un amparo adicional
vigente, el paquete no lo calcularía. La alternativa es implementarlo con la consulta de la base (`VPR_ESTDO_CNTA = 'D'`), lo que
activaría una función que hoy no actúa. Pendiente de tu decisión.

### 6.3 Pendientes del Gate 1
Deducibles (6.2), constantes a parametrizar (D6), R-G1-083 (probable duplicada de R-G2-090), H-02 (¿se permite modificar el valor
avisado de un concepto registrado?) y la confirmación de R-G4-050 (recorte a 2 períodos).

## 7. Deducibles descartados (2026-11-17)

Decisión DA-13: los deducibles no se implementan. En liquidación quedan descartadas R-G1-053, R-G1-067 y R-G1-068. R-G1-054 se
conserva sin deducible: el valor a liquidar es `MENOR_VLOR`; al generar la liquidación se rechaza si es menor o igual a cero con el
mensaje original, y al cambiarla no se rechaza. Liquidación queda con 66 reglas que aplican y 8 descartadas.

Tres RN del catálogo quedan sin regla que aplique, a propósito: RN-212 (relleno de `VALIDA_CNCPTO_SIN`, DA-06), RN-221 y RN-226
(deducibles, DA-13). Por eso el recall de liquidación es 29 de 32 (91%).

Pendientes del Gate 1: constantes a parametrizar (D6), R-G1-083, H-02 y R-G4-050.

## 8. Última ronda (2026-11-17): constantes, R-G1-083, H-02 y R-G4-050

Registro queda con 307 reglas que aplican y 110 descartadas; liquidación, con 67 y 7. Recall del catálogo RN: registro 150 de 186
(81%), liquidación 29 de 32 (91%; las tres RN sin regla que aplique son a propósito: RN-212, RN-221 y RN-226).

- **D6, constantes (DA-14):** pasan a configuración con los valores actuales por defecto: ramo '12' (R-G1-037, R-G6-009, R-G6-010,
  R-G6-024), clase de póliza '00' (R-G1-037), desempleo 3/33/506 (R-G1-042), rol '9' y rango de solicitudes 1900000 a 1930000
  (R-G4-048). Al hacerlo apareció una lectura errónea: en R-G6-009 y R-G6-010 el '12' del INSERT en `AMNTOS_SNSTROS` es el ramo
  (`AMN_RAM_CDGO`), no una novedad. Se corrigió. El origen de la configuración lo define el diseño.
- **R-G1-083 (DA-15):** descartada, duplicada de R-G2-090.
- **H-02 (DA-16, provisional):** el aprobador no conoce la regla. Se adopta el comportamiento efectivo de hoy: rechazar la
  modificación del valor avisado de un concepto ya registrado (R-G1-013, mensaje propuesto). Evidencia: las modificaciones de
  conceptos de recuperación en `HSTRCO_VLRES_SNSTROS` pasan de 205 en 2021 a 39, 22, 12 y 4 entre 2022 y 2025; las de los conceptos
  '01' y '02' vienen del flujo de aumentos. Confirmar con negocio.
- **R-G4-050 (DA-17):** `TRAER_PERIODOS` devuelve el período contable (`V_PRDO`) y el recorte a 2 períodos queda activo. Es un cambio
  de comportamiento frente a la forma, que hoy siempre rechaza ese caso.

Con esto no quedan pendientes de decisión en el Gate 1. Falta la aprobación humana con nombre real (`--fase aprobar --aprobador`).
Decisiones provisionales o con cambio de comportamiento que negocio debe confirmar: H-02 (DA-16), H-26 (DA-09) y R-G4-050 (DA-17).
