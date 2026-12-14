Estas decisiones prevalecen sobre el catálogo y sobre las propuestas del diseño cuando se contradicen. Se aplican a las
reglas con `ajustes_aprobador.json`. Origen: revisión del Gate 1 (2026-11-17), con verificación contra la base PSAI.

### DA-01: el paquete de liquidación es dueño de la lógica de liquidación y aumentos
- `PKG_LQDCN_SNSTROS` (nombre provisional) es dueño de `PR_ENVIA_LIQUIDACION`, `PR_CAMBIA_LIQUIDACION`, `FU_BORRA_LIQ`,
  `FU_BORRA_AMNTOS`, `PR_BORRA_VALOR`, `VALIDAR_CUOTA` y `VALIDA_CNCPTO_SIN` (reglas R-G1-034 a R-G1-048 y R-G1-069 a
  R-G1-074 de ese paquete).
- Este paquete (registro) solo los invoca. Reglas afectadas: R-G5-045, R-G5-048, R-G5-055, R-G5-057 y R-G6-029 pasan a
  `adaptada` (invocación); R-G5-056 queda descartada por duplicada.
- El diseño de registro debe declarar la firma de cada invocación; el diseño de liquidación debe exponer esos
  procedimientos como públicos.

### DA-02: columnas que no existen en las tablas
- `DDAS_VGNTES_ARRNDMNTOS` no tiene `DVA_FCHA_DSDE`, `DVA_FCHA_HSTA`, `DVA_NMRO_PLZA`, `DVA_CLSE_PLZA` ni `DVA_RAM_CDGO`.
  Son ítems de pantalla. La póliza se guarda en `AVSOS_SNSTROS` (`SNA_NMRO_PLZA`, `SNA_CLSE_PLZA`, `SNA_RAM_CDGO`).
- `AMPROS_SNSTROS` no tiene `AMS_CLSE_PLZA` ni `AMS_NMRO_PLZA`.
- El INSERT de la deuda lleva además las columnas NOT NULL sin default `DVA_ESTDO` ('01'), `DVA_DIAS_DSFSE` (0) y
  `DVA_VLOR_DSFSE` (0). El INSERT del amparo lleva `AMS_VLOR_PGDO` (0).
- Reglas corregidas: R-G1-081, R-G1-082 y R-G3-029. Las demás reglas que nombran esos ítems son cálculos y lecturas de
  pantalla (R-G1-014, R-G1-036, R-G1-049, R-G2-013, R-G4-010 y otras): el diseño no debe usarlos como columnas.

### DA-03: la fecha de desocupación no la escribe este paquete
- `DVA_FCHA_DSCPCION` la escribe `PKG_NVDDES_INDMNZCNES.PRC_DESOCUPA` (también cambia el aviso a estado '05'), invocado por
  la forma `IDSCPCION`. `IRGSTROSNSTROS` solo abre esa forma desde el botón `DESOCUPA` y vuelve a consultar.
- Este paquete deja `DVA_FCHA_DSCPCION` en NULL al crear la deuda (R-G2-084) y puede leerla. R-G2-126 queda descartada.

### DA-04: el paquete permite modificar un aviso ya registrado
- R-G2-091 queda como la regla de UPDATE de `AVSOS_SNSTROS` con confianza alta. Columnas actualizables (propiedad Update Allowed
  del .fmt): `SNA_FCHA_AVSO`, `SNA_CAUSA_SNSTRO`, `SNA_VLOR_AVSDO`, `SNA_VLOR_CNSTTDO`, `SNA_VLOR_SLVMNTO_RCBRO`,
  `SNA_POLIZA_SIMON` y `SNA_FCHA_MDFCCION`. Clave: `SNA_PK` (`SNA_NMRO_SNSTRO`, `SNA_RAM_CDGO`).
- La póliza (`SNA_NMRO_PLZA`, `SNA_CLSE_PLZA`) y el ramo no se pueden cambiar en un aviso creado (Update Allowed = No).
  R-G1-084 los incluía y queda descartada como duplicada de R-G2-091.
- Modificar el valor avisado de un concepto (VSN) no está decidido: ver el hallazgo H-02 en la revisión.

### DA-05: división por cero en `VSN_PRDOS`
- `VSN_PRDOS` debe ser mayor que 0 (R-G5-070, ahora `adaptada`, `RN-NEW-103`, antes de R-G5-036). El mensaje es propuesto.
- El diseño debe poner esta validación antes de cualquier cálculo que divida por períodos.

### DA-06: `VALIDA_CNCPTO_SIN` no se implementa (H-06)
- Se replica lo que hace hoy la forma: la validación nunca inserta el concepto '01' de relleno. En los últimos 24 meses 5.947 de
  198.637 aumentos '02' (3,0%) no tienen '01' el mismo día. El paquete invoca solo `VALIDAR_CUOTA` (R-G6-029).

### DA-07: siniestro sin conceptos (H-07)
- Se rechaza con el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique' (R-G6-033, `RN-NEW-104`).

### DA-08: usuario de entrada (H-23)
- `VLD_USRIO` guarda el usuario de entrada del paquete y no `USER` de la base (R-G6-038).

### DA-09: comparación valor contra valor (H-26)
- En R-G5-006 la rama compara `ANT_VLOR_DSFSE` con `DVA_VLOR_DSFSE`. Cambia los totales que se guardan frente a la forma original:
  validar con negocio.

### DA-10 a DA-12: hallazgos cerrados con la propuesta
- DA-10 (H-05): el upsert de `RE01` vive solo en `DVA_VLOR_DSFSE`; no se porta la copia de `SNA_POLIZA_SIMON`.
- DA-11 (H-11): `PERIODOS = ROUND(DIAS/30)` explícito y sin parámetro OUT. Como `V_PRDO` nunca se asignaba, R-G4-050 sigue
  rechazando el siniestro fraccionado con más de 2 períodos; asignarlo activaría el recorte a 2 períodos (decisión pendiente).
- DA-12 (H-24): anular un aviso y borrar un concepto son operaciones distintas.
- H-04, H-10, H-19, H-22 y H-25 se cierran sin cambios en las reglas.

### H-13: dos columnas distintas (decisión de uso)
- `VPR_VLOR_BSE` es el concepto de recuperación mensual; se usa en R-G1-009, R-G5-036, R-G5-039, R-G5-041, R-G5-042 y R-G5-057.
  `VPR_VLOR_BASE` se usa en la exclusión de la LOV de conceptos (R-G5-024) y en deducibles.
- Deducibles: pendiente de decisión (ver la revisión de Gate 1, sección 6).

### DA-13: los deducibles no se implementan (H-13)
- Decidido en el paquete de liquidación (R-G1-053, R-G1-067 y R-G1-068 descartadas). Este paquete no tiene reglas de deducibles.

### DA-14: constantes de negocio como configuración
- Dejan de estar embebidas en el cuerpo y pasan a una configuración del paquete, con los valores actuales por defecto. El origen de
  la configuración (tabla de parámetros o entrada de la API) lo define el diseño.

| Parámetro | Valor actual | Reglas |
|---|---|---|
| `CNF_RAMO` | '12' | R-G1-037, R-G6-009, R-G6-010, R-G6-024 |
| `CNF_CLASE_POLIZA` | '00' | R-G1-037 |
| `CNF_DESEMPLEO_COMPANIA`, `CNF_DESEMPLEO_SECCION`, `CNF_DESEMPLEO_RAMO` | 3, 33, 506 | R-G1-042 |
| `CNF_ROL_EXCEPCION` | '9' | R-G4-048 |
| `CNF_SOLICITUD_EXCEPCION_DESDE`, `CNF_SOLICITUD_EXCEPCION_HASTA` | 1900000, 1930000 | R-G4-048 |

- Corrección de lectura: en R-G6-009 y R-G6-010 el '12' del INSERT posicional en `AMNTOS_SNSTROS` es el ramo (`AMN_RAM_CDGO`) y no una
  novedad; el amparo es '01'. El diseño debe usar la lista de columnas.

### DA-15: R-G1-083 descartada
- Era un INSERT parcial en `AVSOS_SNSTROS` (6 columnas, faltaban 13 NOT NULL). R-G2-090 es el INSERT completo.

### DA-17: período contable asignado (H-11, supersede parcialmente DA-11)
- `TRAER_PERIODOS` devuelve también el período contable consultado (`V_PRDO`, MMYYYY). Con eso R-G4-050 recorta a 2 períodos cuando el
  período contable es posterior al mes actual, como la forma pretendía. Hoy la forma siempre rechaza ese caso: es un cambio de
  comportamiento decidido por el aprobador.

### DA-18: operaciones públicas de este paquete (sección 7)
La sección 7 tiene exactamente estas operaciones (los nombres son una propuesta; el diseño puede ajustarlos). Todas devuelven
`T_RESULTADO` por parámetro OUT. Las que escriben llevan `P_CONFIRMAR IN BOOLEAN DEFAULT TRUE`.
1. `PRC_CONSULTAR_SOLICITUD`: solo lectura. Valida la solicitud y la póliza (desempleo, carencia), calcula las fechas de aviso,
   mora y pago y los períodos, y devuelve los riesgos vigentes y los conceptos sugeridos (F2, F3, F4, F10).
2. `PRC_REGISTRAR_SINIESTRO`: alta o modificación del siniestro en una sola transacción: deuda, aviso, amparos, valores,
   desfase y recuperación, deuda de valores, objeción y reserva (F5, F6, F8, F9, F11, F12, F15, F16, F17). Valida todo antes
   de escribir. Invoca al paquete de liquidación con `P_CONFIRMAR => FALSE`.
3. `PRC_ANULAR_SINIESTRO`: anula el aviso (estado '06' y pago '02') y la deuda (F5).
4. `PRC_BORRAR_CONCEPTO`: borra un concepto de valor y deja que liquidación limpie aumentos y liquidaciones (F11).

Este paquete invoca las operaciones públicas de `PKG_LQDCN_SNSTROS` (paquete hermano, se diseña primero) y las declara en
`dependencias_externas`. No reimplementa su lógica (DA-01).

### DA-19: decisiones del Gate 2 (revisión del diseño 1)
- **Edición directa de un concepto registrado:** cuando `PRC_REGISTRAR_SINIESTRO` modifica un aviso y recibe un concepto que ya existe con
  un valor avisado distinto del guardado, antes de escribir invoca `PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO` (operación pública de
  solo lectura del paquete de liquidación, que implementa RN-094 y RN-NEW-06) y rechaza si esa validación rechaza. Declárala en
  `dependencias_externas`. El cambio de seguro por aumento no pasa por esta validación.
- **Un amparo por llamada.** Los amparos adicionales se registran con llamadas sucesivas sobre el aviso existente: se informa
  `P_NMRO_SNSTRO` y `P_RAM_CDGO` y se envía el amparo adicional en `P_CDGO_AMPRO` ('04' o '05': '02' y '03' se rechazan por no vigentes),
  con sus conceptos en `P_CONCEPTOS` (sin carga automática). Requisitos: el aviso ya tiene el amparo '01' y la deuda tiene
  `DVA_FCHA_DSCPCION` (la escribe `PKG_NVDDES_INDMNZCNES.PRC_DESOCUPA`). Agregar un amparo adicional a un aviso existente NO debe modificar
  la mora ni la deuda del aviso (la mora es parte de la clave de la deuda). Si RN-NEW-23 o RN-NEW-24 (mora igual a la fecha de aviso en
  amparos adicionales) obliga a otra cosa, regístralo en `decisiones_abiertas`: está pendiente de verificar con datos.
- **Sucursal, compañía y rol** quedan como entrada del consumidor (`P_CDGO_SUCURSAL`, `P_CDGO_COMPANIA`, `P_ROL_USUARIO`).
- **Desocupación:** no hay operación pública. `PRC_CONSULTAR_SOLICITUD` devuelve `PUEDE_DESOCUPAR` y no rechaza.
- **Borrar concepto:** el orden es borrar la fila de `VLRES_SNSTROS` y después invocar a liquidación; liquidación no depende de que la fila exista.
- **Liquidación:** solo se invoca para los conceptos '01' y '02'. Registro envía el valor avisado previo (`P_VLOR_AVSDO_PREVIO`).
- Las constantes `C_CNF_*` quedan como constantes con su valor actual (D-01).

### DA-28: correcciones de las pruebas por regla (D-1 y D-2)
Aprobado por `jidiaz` el 2026-12-01. Origen: `PROPUESTA_correcciones_pruebas_2026-12-01.md` y `PRUEBAS_EJECUTADAS.md`. Ya están aplicadas
a mano en `output/PKG_RGSTRO_SNSTROS.pkb` y compiladas en dev (`VALID`); el próximo `design` o `generate` debe conservarlas.
- **D-1, el contexto se inicia una sola vez.** Lo inicia la operación pública antes de validar la entrada.
  `PRC_ORQ_CONSULTAR_CABECERA` no vuelve a llamar a `PRC_INICIALIZAR_CONTEXTO`, para no borrar la fecha de aviso ni la mora
  informadas. RN-022, RN-023, RN-024 y RN-026 validan la mora que envía el consumidor; solo si no la envía se usa la mora
  propuesta a partir del aviso.
- **D-2, la consulta devuelve lo que calcula.** `PRC_CONSULTAR_SOLICITUD` invoca una rutina privada `PRC_ARMAR_SALIDA_CONSULTA`
  (sección 7, sin SQL), tanto en el camino normal como en el de excepción. Esa rutina copia a `T_CONSULTA_SOLICITUD`:
  - los datos del contexto con el mismo nombre: titular, póliza, fechas, período, períodos y banderas;
  - el riesgo, como una fila en `RIESGOS`: origen `V` si hay riesgo vigente y `R` si es de recibos, con amparo `01`;
  - los conceptos sugeridos de `P_CTX.CONCEPTOS` con origen `S`, después de los conceptos existentes (origen `E`).
- El hallazgo "Estructura" de `verify` sobre `PRC_ARMAR_SALIDA_CONSULTA` queda aceptado por esta decisión hasta que el diseño
  incluya la rutina.
### DA-29: correcciones de las pruebas por regla del registro (D-3, D-4 y D-5)
Aprobado por `jidiaz` el 2026-12-02. Origen: `PROPUESTA_correcciones_pruebas_2026-12-02.md` y `PRUEBAS_EJECUTADAS.md`. Ya estan aplicadas
a mano en `output/PKG_RGSTRO_SNSTROS.pkb`; el proximo `design` o `generate` debe conservarlas.
- **D-3, el concepto unico de la carga automatica.** `PRC_ORQ_CARGAR_CONCEPTOS_ALTA` asigna `P_CTX.IDX_CONCEPTO := P_CTX.CONCEPTOS.FIRST` antes de
  llamar a `PRC_RECALCULAR_CONCEPTO_UNICO` cuando la carga deja un solo concepto. Antes llegaba con 0 y rechazaba con 1022.
  Pendiente de confirmar con negocio que la forma recalcula el concepto unico en la carga automatica; si no lo hace, la correccion
  sera no llamar a esa rutina, no fijar el indice.
- **D-4, RN-032 se valida con los totales ya calculados.** `PRC_VALIDAR_VALORES_AVISO` sale de `PRC_ORQ_VALIDAR_CABECERA_ALTA` y se invoca al final de
  `PRC_ORQ_VALIDAR_CONCEPTOS`, despues de los acumulados y del desfase y antes de `PRC_VALIDAR_CONCEPTOS_MINIMOS`. Sigue rechazando solo en el
  alta (modo `A`) con avisado y constituido en cero (codigo 1031). En la validacion de cabecera `SNA_VLOR_AVSDO` y `SNA_VLOR_CNSTTDO` valian siempre cero,
  asi que el alta nunca podia completarse.
- **D-5, `T_CONCEPTO_CTX.VLOR_BSE` es `VARCHAR2(4)`.** La columna `VPR_VLOR_BSE` guarda el codigo del concepto de recuperacion mensual (`RM01`, `RM02`...).
  Con `NUMBER`, la captura manual de los conceptos con base de recuperacion fallaba con ORA-06502 (9999).
- No se decide D-6 (amparos 06 a 13): queda abierto para negocio.

### DA-30: correcciones del caso de éxito controlado (D-7 y D-9)
- Aprobado por `jidiaz` el 2026-12-02 (`PROPUESTA_correcciones_exito_controlado_2026-12-02.md`). Va junto con DA-25 de `PKG_LQDCN_SNSTROS` (D-10, `P_CNCPTO_VLOR VARCHAR2(4)`).
- **D-7.** La cabecera de la consulta llama `PRC_VERIFICAR_ESTUDIO_CABECERA` (nuevo, sección 2) en vez de `PRC_CARGAR_ESTUDIO_SOLICITUD`.
  - Con la póliza ya resuelta, el nuevo procedimiento solo advierte 5019 si no hay estudio. No marca `ESTUDIADA`/`SIN_SEGURO`/`REQUIERE_DIRECCION`, no agrega 5012 y no reemplaza la póliza con la del estudio.
  - Esas banderas quedan solo en las ramas sin riesgo vigente ni de recibos, como `BUSCA_ESTUDIO` en la forma. El nuevo procedimiento toma esa misma decisión en la cabecera (sin póliza, o con mora y sin `RSGOS_VGNTES` ni `RSGOS_RCBOS` a la mora → carga completa del estudio). Así RN-236 sigue aplicando en el alta con conceptos digitados, que no pasa por la carga automática.
  - Efecto: las solicitudes estudiadas que están en el seguro ya no exigen dirección ni agregan los aprobados encima de los arrendatarios de vigentes o recibos (antes: 1111 por `DAR_PK`).
- **D-9.** Las cuatro llamadas a liquidación (generar, cambiar, validar cuota, borrar) envían `G_ENTRADA_LIQUIDACION`, la entrada armada. Antes enviaban una variable local vacía. `PRC_ARMAR_ENTRADA_LIQUIDACION` cambia así:
  - Se limpia al empezar.
  - Llena siempre los datos del aviso y las banderas `P_GENERA`, `P_ADICIONALES`, `P_RETIRO` (`S` si `RETIRADA` es `S` o `R`; la `R` es el retiro con recuperación y en la forma ambas ramas ponen `GLOBAL.RETIRO = 'S'`. Liquidación solo acepta S/N y con `R` rechazaba 1001), `P_CAMBIO_FECHA` (← `CAMBIO_MORA`) y `P_VLDO`.
  - Con concepto en curso llena además el concepto, `P_VLOR_AVSDO` con el avisado **mensual** `DRV_VLOR_AVSDO` (contrato de `T_ENTRADA`; antes iba el total `VSN_VLOR_AVSDO`), el avisado previo y los periodos 1 y 2.

### DA-31: carga automática de una solicitud sin riesgo vigente ni de recibos (D-11)
- Aprobado por `jidiaz` el 2026-12-02 ("realizar la corrección del defecto nuevo"; `PROPUESTA_correcciones_exito_controlado_2026-12-02.md`, D-11).
- En `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`, la carga automática sin riesgo vigente:
  - llama `PRC_RESOLVER_CARGA_RETIRO` (fecha de retiro) solo si hay riesgo de recibos a la mora (`HAY_RIESGO_RECIBOS = 'S'`), o si no se informó la mora, para conservar el comportamiento anterior;
  - si no hay recibos, hace lo que `BUSCA_ESTUDIO` en `PR_BUSCAR_RSGOS_VGNTES`: no busca fecha de retiro ni carga conceptos (se digitan) y marca la solicitud como estudiada y fuera del seguro, con dirección requerida. Llama `PRC_CARGAR_ESTUDIO_SOLICITUD` solo si la cabecera no lo hizo ya (`ESTUDIADA`), para no repetir la advertencia 5012.
- Antes: 1035 RN-116-A "No se encontro la fecha de retiro del riesgo" en solicitudes estudiadas que nunca estuvieron aseguradas (969696963, 2342797101, 949494948).

### DA-32: el borrado de concepto envía el concepto a liquidación (D-12)
- Aprobado por `jidiaz` el 2026-12-02 (`PROPUESTA_correcciones_exito_controlado_2026-12-02.md`, D-12).
- En `PRC_ARMAR_ENTRADA_LIQUIDACION`, cuando no hay concepto en curso, `P_CNCPTO_VLOR` toma `P_CTX.CONCEPTO_BORRADO`. Ese campo es nulo fuera del borrado, y validar cuota no usa el concepto.
- Antes, `PRC_BORRAR_CONCEPTO` rechazaba siempre con 1305 RN-229, porque liquidación devolvía 1001 "El concepto de valor es obligatorio" (E3 real sobre el siniestro 2026101488, sin escritura).
### DA-33: un concepto digitado en el alta llega a los totales del aviso (D-13)
- Aprobado por `jidiaz` el 2026-12-03 ("aplica la corrección propuesta"; `PROPUESTA_D13_conceptos_digitados_2026-12-03.md`).
- En `PRC_CALCULAR_TOTALES_CONCEPTO`, un concepto digitado (trae valor mensual `DRV_*` y sus totales `VSN_*` siguen en 0, que es el valor inicial del registro de contexto; la primera versión de la condición miraba `VSN_VLOR_AVSDO IS NULL` y nunca se cumplía) recibe `VSN_VLOR_AVSDO = DRV_VLOR_AVSDO × PRDOS` y `VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO × PRDOS`, también para `01`, `RE01` y `RE02`, que antes salían sin calcular. Los conceptos que carga el paquete ya traen `VSN_*` y no cambian.
- Interpretación aplicada (**pendiente de confirmar con negocio**): el valor avisado que se digita es el **valor mensual (por periodo)**, igual que el resto de los conceptos y que el contrato de `PKG_LQDCN_SNSTROS.T_ENTRADA` (`P_VLOR_AVSDO` mensual, DA-32). Si negocio dice que es el total, se cambia a `VSN = DRV`.
- Antes: un `01`, `RE01` o `RE02` digitado dejaba los totales del aviso en cero y el alta rechazaba siempre con 1031 RN-032 (solicitudes 969696963 y 11209572 del lote de ramas del 2026-12-03).
- Validación de la interpretación (2026-12-03, solo lectura): **el valor digitado es mensual.** En la forma, el operador digita `DRV_VLOR_AVSDO` (ítem que no es de base) y `WHEN-VALIDATE-ITEM` calcula `VSN_VLOR_AVSDO := DRV_VLOR_AVSDO * VSN_PRDOS` (`IRGSTROSNSTROS_CLEAN.fmt`, línea ~7485); la documentación de la forma define `DRV_VLOR_AVSDO` como "valor mensual = valor total / períodos". En DEV, de los conceptos 01 de 2026 con más de un periodo y valor de recibo, 37.027 guardan avisado = valor mensual del recibo × periodos y solo 7 guardan el valor mensual sin multiplicar (02: 10.213 contra 3). DA-33 queda como está.
### DA-34: el alta con conceptos digitados fija y valida el amparo (D-14)
- Aprobado por `jidiaz` el 2026-12-03 ("apruebo la corrección D-14"; `PROPUESTA_D14_amparo_alta_digitada_2026-12-03.md`).
- En `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`, cuando el alta no usa la carga automática (conceptos digitados), llama `PRC_VALIDAR_AMPARO_ENTRADA` antes de salir: fija `AMS_CDGO_AMPRO` (01 si no se informa) y lo valida contra `AMPROS_PRDCTO` (RN-263-A, RN-263-B), como en el amparo adicional.
- Antes: el amparo quedaba nulo y el INSERT de `AMPROS_SNSTROS` fallaba con ORA-01400; la operación devolvía 9999. Estaba tapado por D-13 hasta DA-33.
### DA-35: un canon o cuota digitados sin periodos se registran sin liquidación (D-15)
- Aprobado por `jidiaz` el 2026-12-03 ("aprueba el D-15, registremos el canon digitado sin liquidación como indica la forma"; `PROPUESTA_D15_liquidacion_sin_periodos_2026-12-03.md`).
- En `PRC_INVOCAR_LIQUIDACION_ALTA`, un concepto `01` o `02` solo se envía a `PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION` si tiene un periodo con fecha desde y valor positivo (periodo 1 o 2), como el `POST-INSERT` de `VSN` de la forma (`IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0`). Sin periodo, deja traza en `CLIENT_INFO` (`LIQ_ALTA: sin periodos`) y el alta sigue.
- Antes: un `01` digitado (solicitud 969696963, nunca asegurada) rechazaba con 1305 RN-174-B porque liquidación exigía un periodo completo (1001).
- La carga automática no cambia: sus conceptos 01 y 02 traen los periodos del riesgo.

### DA-36: reglas evaluadas con los datos ya cargados en la modificación y en los conceptos (D-16, D-18 y D-20)
- Aprobado por `jidiaz` el 2026-12-11 ("apruebo las correcciones D16-D20 con el usuario jidiaz"; `PROPUESTA_correcciones_pruebas_2026-12-11.md`). D-17 y D-19 tienen dos opciones abiertas y quedan para una decisión aparte.
- **D-16 (RN-146):** en `PRC_ORQ_VALIDAR_MODIFICACION`, después de `PRC_CARGAR_AVISO_EXISTENTE`, se rechaza con 1017 si la fecha de aviso del aviso registrado es distinta de la recibida. Antes la comprobación corría en la coherencia de fechas de la cabecera, cuando el aviso aún no estaba cargado, y nunca se cumplía. En el alta no aplica (el aviso es nuevo).
- **D-18 (RN-NEW-33 y RN-NEW-34):** `PRC_ORQ_VALIDAR_CONCEPTOS` llama a `PRC_VERIFICAR_MISMA_MORA` por cada concepto, después de validar el concepto en el producto, en el alta o con cambio de mora. Antes solo se llamaba en las fechas del alta, sin conceptos cargados, y salía sin evaluar. El aviso 5007 se agrega una sola vez aunque haya varios conceptos. La llamada de las fechas del alta se conserva (reinicia `SNSTRO_DOBLE` antes de las comprobaciones de doble reporte).
- **D-20 (RN-NEW-94):** en `PRC_ORQ_VALIDAR_MODIFICACION`, con el aviso cargado, `P_CTX.AMS_CDGO_AMPRO := NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO)`. Antes quedaba nulo en la modificación sin cambio de mora y el `UPDATE` de `PRC_ACTUALIZAR_CONCEPTO_VALOR` no encontraba el concepto (1022). Se limita a la modificación: anular, borrar concepto y amparo adicional no cambian.
### DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)
- Aprobado por `jidiaz` el 2026-12-14 ("apruebo D-22, D-17, D-19 y D-21 con usuario jidiaz"; `PROPUESTA_correcciones_pruebas_2026-12-11.md` y `PROPUESTA_D22_consulta_siniestro_existente_2026-12-14.md`). Donde la propuesta tenía dos opciones, se tomó la que replica la forma.
- **D-22 (RN-270, RN-071):** en `PRC_CALCULAR_RANGO_COBRO`, en la consulta (modo nulo) sin mora informada, la mora es la de la deuda vigente más reciente de la solicitud (`DVA_ESTDO = '01'`), como el bloque DVA de la forma. Solo si no hay deuda se propone el inicio del rango de cobro. Antes la mora quedaba siempre en el inicio del cobro y la consulta no mostraba el aviso existente. La consulta con una mora que ya tiene aviso sigue rechazando con 1102, como hasta ahora.
- **D-17 (RN-NEW-52):** se quita de `PRC_ORQ_VALIDAR_MODIFICACION` la comparación de póliza y ramo, que nunca se cumplía. En la forma esos campos son `Update Allowed = No` y no hay rechazo; el `UPDATE` del aviso del paquete tampoco los incluye, así que la regla se cumple por construcción.
- **D-19 (RN-NEW-38, RN-268):** en `PRC_ORQ_VALIDAR_MODIFICACION`, un cambio de mora de un siniestro registrado rechaza con 1039 ("La fecha de mora de un siniestro registrado no se puede cambiar. Anule el siniestro y regístrelo con la nueva fecha de mora"). La mora es la llave del aviso (`SNA_DVA_FK`, no diferible) y en la forma `SNA_FCHA_SNSTRO` no es actualizable: el cambio de mora de la forma (`PR_BUSCAR_RSGOS_VGNTES_DIF_MRA`) recalcula antes de grabar el aviso por primera vez. En la API eso es un alta con la mora final. Antes el cambio terminaba en 9999 por `ORA-02292`.
- **D-21 (RN-NEW-91):** en `PRC_INVOCAR_LIQUIDACION_CAMBIO`, la misma condición de DA-35: un `01` o `02` sin un periodo con fecha desde y valor positivo no se envía a liquidación y la modificación sigue (`CLIENT_INFO`: `LIQ_CAMBIO: sin periodos`). Antes rechazaba con 1305.
