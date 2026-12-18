# Brief de la sección 2: ADMSISA.PKG_RGSTRO_SNSTROS

## Decisiones del aprobador (PREVALECEN sobre el catálogo y las propuestas)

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
### DA-38: el filtro de estado de cuenta R de RN-NEW-90 aplica solo a los conceptos digitados (D-8)
- Aprobado por `jidiaz` el 2026-12-16 ("sí, se puede avisar canon y administración con riesgo vigente; el usuario aprobador es jidiaz; autorizo recompilar controladamente en DEV; sigue la receta"). Respuesta de negocio a la pregunta D-8 de `PROPUESTA_correcciones_exito_controlado_2026-12-02.md`.
- **D-8 (RN-NEW-90):** en `PRC_VALIDAR_CONCEPTO_PRODUCTO`, con solicitud no retirada, el rechazo por estado de cuenta distinto de `R` solo se evalúa si el concepto llega en la entrada (`P_CONCEPTOS`). Los conceptos 01 y 02 (estado `S`) que carga el seguro vigente ya no se rechazan con 1022. En la forma ese filtro es el de la lista de valores del campo (`Validate from List = Yes`), que solo valida lo que se digita. Un `01` o `02` digitado con solicitud no retirada sigue rechazando con 1022. El rechazo por concepto no permitido para el ramo y el amparo (`VLRES_AMPRO_PRDCTO`, concepto distinto de su base) no cambia.
- Efecto esperado: la rama de riesgo vigente deja de terminar en 1022 en la validación de conceptos y sigue hacia la liquidación y el cálculo, que no se habían alcanzado en DEV. Pueden aparecer otras reglas que estaban tapadas (desfase, reserva, límite, aumento).
### DA-39: el periodo 2 sin fecha desde no se envía a liquidación (D-23)
- Aprobado por `jidiaz` el 2026-12-16 ("apruebo la corrección propuesta, aplica la misma receta"; `PROPUESTA_D23_periodo2_liquidacion_2026-12-16.md`). Lo destapó DA-38 (D-8): al dejar de rechazar con 1022, el alta con riesgo vigente llega a liquidación.
- **D-23 (RN-174-B):** en `PRC_ARMAR_ENTRADA_LIQUIDACION`, los campos del periodo 2 (`P_FCHA_DSDE2`, `P_FCHA_HSTA2`, `P_VLOR2`, `P_DIAS2`) se envían solo si el concepto tiene fecha desde del periodo 2. La carga del riesgo vigente deja el periodo 2 con `DIAS2 = 0` y `VLOR2 = 0` sin fechas, y `PKG_LQDCN_SNSTROS.PRC_VALIDAR_ENTRADA` toma cualquier campo no nulo como un periodo informado que debe estar completo (1001). No cambia `PKG_LQDCN_SNSTROS` ni la carga de periodos.
- Efecto esperado: el alta con riesgo vigente supera la generación de liquidación y puede destapar la regla siguiente.
### DA-40: RE01 conserva el valor calculado por CALCULAR_DESFASE y no el desfase total (D-24)
- Aprobado por `jidiaz` el 2026-12-16 ("realiza la corrección en D-24"; `PROPUESTA_D24_re01_sobrescrito_por_desfase_total_2026-12-16.md`). Se tomó la opción de reordenar, que replica la forma.
- **D-24 (RN-078-B, RN-079-B, RN-200):** en `PRC_ORQ_PERSISTIR_DESFASE`, `PRC_UPSERT_RE01_DESDE_DESFASE` (RE01 = valor del desfase) corre al principio y no al final. En la forma, ese valor lo deja la validación del ítem del desfase, que ocurre antes del `POST-INSERT` del concepto, y `CALCULAR_DESFASE` (RE01 = días/30 por el canon y RE02 = días/30 por la cuota) deja el valor final. Con valores vigentes, RE01 queda en días/30 por el canon y la suma de `VLRES_SNSTROS` cuadra con el avisado del aviso. Sin valores vigentes (retirada), `CALCULAR_DESFASE` no encuentra filas y RE01 conserva el valor del desfase.
- Verificado en la forma (`IRGSTROSNSTROS_CLEAN.fmt`): `INSERTAR_RECUPERACION` solo se invoca desde el `POST-INSERT` de `AMPROS_SNSTROS` con `GLOBAL.INSERTAR_RECUPERACION = 'S'` (RN-105-A, que el paquete conserva en `PRC_ORQ_PERSISTIR_CABECERA_ALTA`), y el cambio de días llama a `CALCULAR_DESFASE`. No cambia el orden del resto de la cadena.
### DA-41: estado "Verificado por código" para los casos de falla de base que no se pueden provocar en DEV
- Aprobado por `jidiaz` el 2026-12-17 (punto 1 de `PEDIDOS_DESBLOQUEO/03_DECISIONES_aprobador.md`; "apruebo con usuario jidiaz"). Registra una decisión que la persona ya había tomado ese día. Aplica a las dos corridas de `IRGSTROSNSTROS` (registro y liquidación).
- **Qué es:** el caso espera una falla de la base (1111, 1112, 1204, 1301, 1308, 1309, 3001 a 3005 y similares) que no se puede provocar en DEV sin tocar datos u objetos ajenos. `tools/verificar_por_codigo.py` lee `output/<PAQUETE>.pkb` y comprueba que el código esperado es una constante del paquete, que una rutina ligada a la regla lo asigna en un manejador o en la rutina que mapea el error, y que esa rutina es alcanzable desde una operación pública del caso.
- **Qué no es:** una ejecución. No prueba que la base falle así; prueba que el paquete responde con ese código si falla. **No cuenta como caso ejecutado** en ninguna cifra de la guía, de `ESTADO.md` ni del plan.
- **Alcance a la fecha:** 56 casos de `PKG_RGSTRO_SNSTROS` y 13 de `PKG_LQDCN_SNSTROS` (69 en total), con su evidencia en `verificaciones_codigo.json` de cada corrida. Quedan 22 casos que el verificador no acepta (el paquete no tiene rama propia para el código del catálogo); su destino es el punto 2 del pedido y **no** lo cubre esta decisión.
- **Vigencia:** la verificación es estructural y lleva fecha. Si cambia el `.pkb`, se repite `tools/verificar_por_codigo.py` antes de confiar en la etiqueta.
- No cambia el diseño ni el código del paquete: los gates no se tocan.
### DA-42: resultado esperado de 20 casos de falla de base ajustado al comportamiento del paquete
- Aprobado por `jidiaz` el 2026-12-17 (punto 2 de `PEDIDOS_DESBLOQUEO/03_DECISIONES_aprobador.md`, opción a: "cambia el código esperado en el catálogo, que no afecte lo que ya hemos construido"). No cambia `design.json`, el código del paquete ni los gates.
- **Qué cambia:** el esperado de 20 casos de `casos_prueba.json` pasa a lo que el paquete devuelve hoy. El ajuste vive en `ajustes_catalogo.json` (lo aplica la fase `pruebas` y queda en cada caso como `reclasificado`, con el esperado anterior). Ningún caso ejecutado cambia: los 20 estaban en plantilla.
  - **9999 (`C_ERR_INTERNO`), 18 casos:** `TC-RN-148-1`, `149-1`, `154-1`, `173-A-1`, `173-B-1`, `174-A-1`, `175-1`, `176-A-1`, `176-B-1`, `177-1`, `178-1`, `179-1`, `180-1`, `NEW-99-1` (esperaban 1309), `238-A-1`, `238-B-1`, `239-A-1` (esperaban 1308) y `NEW-19-1` (esperaba 3005). La rutina de la regla no asigna un código propio: su `WHEN OTHERS` llama a `PRC_MAPEAR_EXCEPCION`, que traduce por familia (clave duplicada 1111, llave foránea conocida 1112, error de usuario de base 20xxx, dependencia 3114) y, para cualquier otro error, responde 9999.
  - **3005 (`C_ERR_PERSISTENCIA_GENERICA`), 2 casos:** `TC-RN-155-B-1` (esperaba 1309; la rama `TOO_MANY_ROWS` de `PRC_COPIAR_RESPONSABLE_COBRO` ya responde 3005) y `TC-RN-150-1` (esperaba 1204; `PRC_VERIFICAR_AVISO_CREADO` responde 3005 "Error creando el aviso del siniestro").
- **Qué no cambia:** `TC-RN-105-B-1` (3005) y `TC-RN-210-B-1` (1010, liquidación) conservan su esperado: el código lo asigna una rutina que llama la de la regla (`PRC_INSERTAR_AVISO`, `PRC_CORREGIR_LIQUIDACIONES`). El verificador no la veía porque esa rutina cita otra regla en su traza; ahora sigue las rutinas llamadas.
- **Verificación:** `tools/verificar_por_codigo.py` ya acepta esos tres caminos y deja los 22 casos como "Verificado por código" (no cuentan como ejecutados): registro pasa de 56 a 77 y liquidación de 13 a 14. La evidencia de los 69 anteriores no cambió.
- **Hallazgo para negocio:** en estos 20 casos el catálogo (1308, 1309, 1204) esperaba un código propio de persistencia que el paquete nunca asignó. Si negocio quiere esos códigos, es un cambio de código del paquete (opción b del pedido) y requeriría otra DA.
- `casos_prueba.json` se ajustó en el sitio y no se regeneró: la fase `pruebas` hoy cambiaría además 7 casos por cambios anteriores del diseño (operaciones de `TC-RN-270-1`, `081-1`, `263-A-1`, `263-B-1`, `NEW-07-1` y `NEW-62-1`, y la descripción del camino feliz de consulta), que son ajenos a esta decisión.
### DA-43: `TC-RN-208-B-1` se acepta con 1101 y queda ejecutado
- Aprobado por `jidiaz` el 2026-12-17 (punto 3 de `PEDIDOS_DESBLOQUEO/03_DECISIONES_aprobador.md`, opción a). El texto de la decisión y el ajuste están en `PKG_LQDCN_SNSTROS` (`decisiones_aprobador.md` y `ajustes_catalogo.json`); no afecta a esta corrida.
### DA-44: con aviso de aumento la modificación iguala el constituido de 01 y 02 al avisado (D-42)
- Aprobado por `jidiaz` el 2026-12-17 ("apruebo D-42 y D-37 con el usuario jidiaz"; `PROPUESTA_D42_aviso_aumento_constituido_2026-12-17.md`). Lo encontró el ensayo de `TC-RN-092-B-1`.
- **D-42 (RN-092-B):** en `PRC_CALCULAR_TOTALES_CONCEPTO`, cuando el concepto ya existe (`EXISTE = 'S'`), el aviso es de aumento (`A`) y el concepto es 01 o 02, el constituido total es `DRV_VLOR_AVSDO * PRDOS`, igual al avisado, y no el constituido digitado. En la forma, el `PRE-UPDATE` del bloque `VSN` con `SNA_DSCRPCION_ESTDO = 'A'` deja el aumento borrado y solo el valor inicial. Los demás conceptos conservan su cálculo.
- Efecto esperado: la modificación con aviso `A` ya no conserva un constituido digitado menor (en el ensayo, 1.000.000 contra 2.350.000 avisado). Desbloquea `TC-RN-092-B-1`.
- **No cambia** la observación relacionada de la propuesta (1111 en `PRC_INSERTAR_AJUSTE_CANON_CUOTA` al cambiar el avisado en la modificación): sigue sin confirmar con la forma y no entra en esta decisión.
- **Resultado (2026-12-18):** aplicado con la receta y compilado `VALID` a las 09:42:39, Gate 2 firmado por `jidiaz`, registro 104 de 104 OK, `verify` sin traza con 5 hallazgos (igual a la línea base), y disco igual a la base. **La corrección no actúa:** el ensayo con ROLLBACK de `TC-RN-092-B-1` sigue guardando el constituido digitado (1.000.000). `PRC_CALCULAR_TOTALES_CONCEPTO` corre en la validación, antes de `PRC_PREPARAR_DATOS_CONCEPTO`, que es la que marca `EXISTE = 'S'`. Las dos ramas de aviso `A` de la rutina (la original y la de DA-44) nunca se ejecutan en una modificación. Es un defecto nuevo, D-43 (`PROPUESTA_D43_orden_existe_totales_2026-12-18.md`), pendiente de aprobación. El código de DA-44 no cambia el comportamiento actual y se deja, porque actuará cuando se corrija D-43. `TC-RN-092-B-1` sigue bloqueado por defecto.
### DA-46: los totales y la edición de un concepto registrado se calculan con EXISTE ya marcado (D-43)
- Aprobado por `jidiaz` el 2026-12-18 ("D-43 lo apruebo"; `PROPUESTA_D43_orden_existe_totales_2026-12-18.md`). Lo destapó la regresión de DA-44.
- **D-43:** en `PRC_ORQ_VALIDAR_CONCEPTOS`, cada concepto llama a `PRC_PREPARAR_DATOS_CONCEPTO` antes de `PRC_CALCULAR_TOTALES_CONCEPTO`, para marcar `EXISTE`, y otra vez después, para recalcular `CAMBIO_AVSDO` con el total ya calculado. La rutina solo lee `VLRES_SNSTROS` y en el alta (sin siniestro) no hace nada. La llamada de la persistencia (`PRC_ORQ_PERSISTIR_CONCEPTOS`) se conserva.
- Efecto esperado en la modificación de un concepto registrado: se activan la rama de aviso `A` de los totales (DA-44, RN-092-B), el constituido de recuperación (`EXISTE = 'S'`: avisado entre periodos) y `PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO` (DA-19), que puede empezar a rechazar ediciones que hoy pasan. El alta no cambia.

## Convenciones del equipo

# Convenciones de paquetes PL/SQL por funcionalidades (estándar del equipo)

Estas convenciones describen la forma de los paquetes que consume una API cuando la forma de origen no se organiza por
novedades sino por funcionalidades. No contienen reglas de negocio: las reglas vienen del catálogo aprobado y las
operaciones públicas vienen de las decisiones del aprobador.

## Contrato público
- La capa pública NUNCA propaga excepciones. Toda operación retorna un record `T_RESULTADO` por parámetro OUT con:
  `CODIGO` (PLS_INTEGER), `ESTADO` (VARCHAR2), `CATEGORIA` (VARCHAR2), `MENSAJE` (VARCHAR2 500), `REGLA` (VARCHAR2).
- Las operaciones públicas son las que listan las decisiones del aprobador. No agregues ni quites operaciones.
- La entrada es un único record `T_ENTRADA` con un campo por cada dato que antes digitaba el usuario en la pantalla. Cada
  operación usa solo una parte de sus campos: la descripción de cada campo dice en qué operaciones se usa y cuáles son
  obligatorias en cada una. Los listados de la pantalla (amparos, conceptos de valor) se reciben como colecciones declaradas
  como tipos públicos adicionales (`tipos` del diseño), antes de `T_ENTRADA`.
- Las operaciones que consultan devuelven sus datos en colecciones o records OUT declarados como tipos públicos.
- El usuario que se guarda en las columnas de auditoría es siempre el de la entrada (`P_USUARIO`), nunca `USER` de la base.
- Toda entrada se valida primero (obligatorios, tipos, rangos) y se rechaza con un código de validación.

## Catálogo de códigos de resultado
- `0` = OK. Todo código `>0` es un resultado distinto de OK.
- Rangos: `1xxx` negocio (validación 400, no encontrado 404, conflicto de estado 409, no procesable 422),
  `2xxx` dependencia externa no disponible (503), `3xxx` y `9999` error interno (500).
- Cada código es una constante `C_ERR_*` o `C_NTF_*` (notificación) con un comentario que indica el HTTP sugerido y la
  regla `RN-xx` que lo origina.
- Categorías: OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO. Una función
  `FUN_CATEGORIA(codigo)` deriva la categoría; el mensaje al consumidor es saneado y el detalle técnico solo va al log.
- Donde la pantalla mostraba un mensaje con `raise` (rechazo) el resultado es un código de error; donde solo informaba
  (sin `raise`) el resultado es una notificación y la operación continúa.

## Transacción
- Primero se validan TODAS las reglas sin escribir; solo si el resultado es OK se ejecuta la persistencia. La forma
  original escribía antes de validar: aquí no.
- Las operaciones que escriben hacen `COMMIT` al final y `ROLLBACK` ante cualquier error, y reciben
  `P_CONFIRMAR IN BOOLEAN DEFAULT TRUE`. Con `FALSE` (cuando otro paquete las invoca dentro de su propia transacción) no
  hacen `COMMIT` ni `ROLLBACK`: solo devuelven el resultado y el llamador decide.
- Las operaciones de consulta no escriben ni hacen `COMMIT`.
- Los procedimientos privados de persistencia no hacen `COMMIT`.

## Organización del cuerpo (de privado a público)
1. Tipo de contexto (`T_CONTEXTO`) y utilidades de resultado y log (`PRC_SET_OK`, `PRC_SET_ERROR`, `PRC_LOG`).
2. Carga de datos y precondiciones comunes.
3. Validaciones de campo y cálculos.
4. Reglas que dependen de un discriminador (tipo de póliza, amparo, aviso con aumento, tipo de concepto).
5. Persistencia.
6. Orquestación por operación.
7. API pública (las operaciones de las decisiones del aprobador).
Un procedimiento solo puede llamar a otros de su misma sección o de secciones anteriores (número menor).

## Configuración
- Las constantes de negocio que las decisiones llaman `CNF_*` (ramo, clase de póliza, rol, rangos, datos de desempleo) se
  declaran en la especificación como constantes `C_CNF_*` con su valor actual. Es el único lugar donde se escribe ese valor.
  Propón en `decisiones_abiertas` leerlas de una tabla de parámetros.

## Estilo
- Nombres en MAYÚSCULAS. `PRC_` para procedimientos, `FUN_` para funciones, `P_` para parámetros, `V_` para variables,
  `C_` para constantes, `T_` para tipos.
- Una regla (o un grupo pequeño de reglas relacionadas) por procedimiento. Máximo ~60 líneas por procedimiento.
- Cada procedimiento lleva un comentario de bloque `/* ... */` con: la etiqueta `RN-xx` de las reglas que implementa,
  qué hace, `Origen:` (trigger o procedimiento de la forma) y `@param` por parámetro.
- Comentarios en español sin tildes. Sin código comentado.
- SQL siempre con variables enlazadas (sin concatenar valores). Nunca `SELECT *`. Los `INSERT` siempre con lista de
  columnas, nunca posicionales. Sin `WHEN OTHERS THEN NULL` fuera de la trazabilidad.
- Cada excepción esperada se captura con su nombre (`NO_DATA_FOUND`, `TOO_MANY_ROWS`, excepción de conexión `-3114`).
- Los números mágicos del negocio son constantes nombradas en la especificación.
- Las tablas del siniestro tienen triggers de base de datos (por ejemplo `AUT_ESTDOS_DVA`, `AUT_ESTDOS`, `ANULA_SINIESTRO`,
  `TRG_ACTUALIZA_ESTADO`, `TRG_HSTRCO_VLRES`, `TRG_LIMITE_SNSTRO`). No dupliques lo que hacen; si el diseño depende de uno,
  decláralo en `decisiones_abiertas` para que una persona lo confirme.

## Datos de ambiente y dependencias
- Los datos de ambiente que la pantalla leía de tablas de parámetros o variables globales se CONSULTAN en el paquete a
  partir de la solicitud y de las tablas de parámetros. No se piden al llamador de la API; la entrada solo contiene lo que
  decide el usuario o el consumidor.
- Solo se invocan objetos que existan en la base de datos. Los program units internos de la forma (definidos dentro del
  .fmt) no existen fuera de ella: su lógica se reimplementa en el paquete.
- Las operaciones de un paquete hermano (generado por otra corrida de la misma forma) se invocan con su nombre completo
  `PAQUETE.PROCEDIMIENTO`, sin reimplementarlas, y se declaran en `dependencias_externas` del diseño.
- La trazabilidad usa `DBMS_APPLICATION_INFO.SET_CLIENT_INFO`; nunca `DBMS_OUTPUT`.


## Tipos públicos adicionales (declarar en la especificación, antes de T_ENTRADA, en este orden)

- T_RESULTADO RECORD(CODIGO PLS_INTEGER, ESTADO VARCHAR2(20), CATEGORIA VARCHAR2(20), MENSAJE VARCHAR2(500), REGLA VARCHAR2(20)): Resultado de toda operacion publica.
- T_ADVERTENCIA RECORD(CODIGO PLS_INTEGER, MENSAJE VARCHAR2(500), REGLA VARCHAR2(20)): Notificacion que no detiene la operacion.
- T_LISTA_ADVERTENCIAS TABLE OF T_ADVERTENCIA INDEX BY PLS_INTEGER: Notificaciones de la operacion.
- T_CONCEPTO RECORD(CNCPTO_VLOR VARCHAR2(4), PRDOS NUMBER, VLOR_AVSDO NUMBER, VLOR_CNSTTDO NUMBER, FCHA_DSDE DATE, FCHA_HSTA DATE): Concepto de valor recibido. VLOR_AVSDO y VLOR_CNSTTDO son mensuales (DRV_*). Constituido se ignora en conceptos tipo S (RN-122).
- T_LISTA_CONCEPTOS TABLE OF T_CONCEPTO INDEX BY PLS_INTEGER: Conceptos del amparo.
- T_AVISO_CONSULTA RECORD(NMRO_SNSTRO NUMBER, RAM_CDGO VARCHAR2(2), NMRO_PLZA NUMBER, CLSE_PLZA VARCHAR2(2), FCHA_SNSTRO DATE, FCHA_AVSO DATE, FCHA_PGO DATE, PRDO VARCHAR2(6), CAUSA VARCHAR2(2), DSCRPCION_CAUSA VARCHAR2(100), ESTDO_SNSTRO VARCHAR2(2), SIGNIFICADO_ESTDO_SNSTRO VARCHAR2(100), ESTDO_PGO VARCHAR2(2), SIGNIFICADO_ESTDO_PGO VARCHAR2(100), VLOR_AVSDO NUMBER, VLOR_CNSTTDO NUMBER): Aviso listado en la consulta.
- T_LISTA_AVISOS TABLE OF T_AVISO_CONSULTA INDEX BY PLS_INTEGER: Avisos de la deuda.
- T_ARRENDATARIO_CONSULTA RECORD(TPO_IDNTFCCION VARCHAR2(2), NMRO_IDNTFCCION NUMBER, NMBRE VARCHAR2(200), TPO_NIT VARCHAR2(1), ORIGEN VARCHAR2(1)): Arrendatario vigente (V) o del ultimo retiro (R).
- T_LISTA_ARRENDATARIOS TABLE OF T_ARRENDATARIO_CONSULTA INDEX BY PLS_INTEGER: Arrendatarios de la solicitud.
- T_RIESGO_CONSULTA RECORD(NMRO_PLZA NUMBER, CLSE_PLZA VARCHAR2(2), RAM_CDGO VARCHAR2(2), CDGO_AMPRO VARCHAR2(2), VLOR_ASGRDO_FLTNTE NUMBER, FCHA_DSDE_ACTUAL DATE, FCHA_HSTA_ACTUAL DATE, ORIGEN VARCHAR2(1)): Riesgo vigente (V) o de recibos (R).
- T_LISTA_RIESGOS TABLE OF T_RIESGO_CONSULTA INDEX BY PLS_INTEGER: Riesgos de la solicitud.
- T_CONCEPTO_CONSULTA RECORD(CNCPTO_VLOR VARCHAR2(4), DSCRPCION VARCHAR2(100), TPO_VLOR VARCHAR2(1), CDGO_AMPRO VARCHAR2(2), PRDOS NUMBER, VLOR_AVSDO NUMBER, VLOR_CNSTTDO NUMBER, VLOR_AVSDO_MENSUAL NUMBER, VLOR_CNSTTDO_MENSUAL NUMBER, ASGRDO NUMBER, FCHA_DSDE1 DATE, FCHA_HSTA1 DATE, DIAS1 NUMBER, VLOR1 NUMBER, FCHA_DSDE2 DATE, FCHA_HSTA2 DATE, DIAS2 NUMBER, VLOR2 NUMBER, ORIGEN VARCHAR2(1)): Concepto existente (E) o sugerido (S).
- T_LISTA_CONCEPTOS_CONSULTA TABLE OF T_CONCEPTO_CONSULTA INDEX BY PLS_INTEGER: Conceptos de la consulta.
- T_CONSULTA_SOLICITUD RECORD(PRS_TPO_IDNTFCCION VARCHAR2(2), PRS_NMRO_IDNTFCCION NUMBER, PRS_NMBRE VARCHAR2(200), NMRO_PLZA NUMBER, CLSE_PLZA VARCHAR2(2), RAM_CDGO VARCHAR2(2), POLIZA_SIMON NUMBER, TIPO_POLIZA VARCHAR2(1), MARCA_POLIZA VARCHAR2(1), PRDO_CARENCIA VARCHAR2(2), FCHA_AVISO DATE, FCHA_MRA DATE, FCHA_DSDE_COBRO DATE, FCHA_HSTA_COBRO DATE, FCHA_PGO DATE, PRDO_PGO VARCHAR2(6), PERIODOS NUMBER, FCHA_DSCPCION DATE, PUEDE_DESOCUPAR VARCHAR2(1), REQUIERE_DIRECCION VARCHAR2(1), SUM_VLOR_AVSDO NUMBER, SUM_VLOR_CNSTTDO NUMBER, AVISOS T_LISTA_AVISOS, RIESGOS T_LISTA_RIESGOS, CONCEPTOS T_LISTA_CONCEPTOS_CONSULTA, ARRENDATARIOS T_LISTA_ARRENDATARIOS, ADVERTENCIAS T_LISTA_ADVERTENCIAS): Salida de PRC_CONSULTAR_SOLICITUD.
- T_SALIDA_REGISTRO RECORD(NMRO_SNSTRO NUMBER, RAM_CDGO VARCHAR2(2), FCHA_MRA DATE, ADVERTENCIAS T_LISTA_ADVERTENCIAS): Salida de PRC_REGISTRAR_SINIESTRO.

## Llamadas a otros paquetes (existen o los genera otra corrida; invócalas con estos nombres)

- PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO): Genera la liquidacion de un concepto 01 o 02. Se invoca con P_CONFIRMAR => FALSE.
- PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO): Cambia la liquidacion cuando cambia el avisado de un concepto en aviso con aumento.
- PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO): Borra aumentos y liquidaciones del concepto, despues de borrar la fila de VLRES_SNSTROS.
- PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO): Asegura el aumento 02 de cada aumento 01 antes de generar la deuda.
- PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO): Cambio de seguro por aumento al cambiar el avisado de un concepto 01 o 02 (no pasa por la validacion de edicion).
- PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO): Solo lectura. Rechaza la edicion directa de un concepto registrado con avisado distinto (DA-19).

## Procedimientos a generar en esta sección

### PRC_CARGAR_ARRENDATARIO_PRINCIPAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: IBUSCA_ARRENDATARIO: sin arrendatario la solicitud no ha sido estudiada; con arrendatario carga la persona titular.
- Reglas: RN-073, RN-014, RN-NEW-01
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_CARGAR_POLIZA_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: IBUSCA_POLIZA; si no resuelve toma poliza de SLCTDES_ESTDIOS con clase y ramo de configuracion y arrendatario de ARRNDTRIOS.
- Reglas: RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_CARGAR_DATOS_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Lee PLZAS por poliza, clase, ramo, sucursal y compania de entrada; carga tipo, estado, vigencias y poliza SIMON.
- Reglas: RN-015
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_RECONCILIAR_POLIZA_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si la poliza de RSGOS_VGNTES difiere se usa esa; luego lee POL_POLIZA_SIMON de PLZAS.
- Reglas: RN-NEW-27, RN-NEW-28
- Llama a: PRC_SET_ERROR

### PRC_CARGAR_MARCAS_DESEMPLEO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Poliza de desempleo vigente, periodo de carencia y arrendatario de referencia P o I; errores dejan POLDESEMPLEO en N.
- Reglas: RN-018, RN-019, RN-020-A, RN-020-B
- Llama a: PRC_AGREGAR_ADVERTENCIA, PRC_LOG

### PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Lee el aviso por SNA_PK y la deuda vigente; la mora almacenada es ANT_FCHA_MRA; poliza tomada del aviso.
- Reglas: RN-232, RN-NEW-30
- Llama a: PRC_SET_ERROR

### PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TRAER_PERIODOS: periodo contable y PERIODOS = ROUND(DIAS/30) con FU_RESTA_MES30; devuelve tambien V_PRDO.
- Reglas: RN-NEW-80, RN-NEW-81
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_CARGAR_FECHA_PAGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: PKG_SINIESTROS.FUN_FCHA_PAGO: fecha de pago y periodo; error o fecha nula rechaza.
- Reglas: RN-NEW-22, RN-030, RN-NEW-06
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_CARGAR_RIESGO_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Lee RSGOS_VGNTES; sin fila advierte retiro y busca el riesgo de recibos a la mora (MAX RIR_FCHA_MDFCCION).
- Reglas: RN-115
- Llama a: PRC_AGREGAR_ADVERTENCIA

### PRC_CARGAR_FECHA_AUMENTO_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fecha de aumento del valor asegurado del amparo 01 en RSGOS_VGNTES_AMPRO; cualquier error aborta.
- Reglas: RN-134
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_CARGAR_FECHA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fecha de retiro: REN_FCHA_NVDAD de la novedad 02 del amparo 01 del certificado del recibo.
- Reglas: RN-116-A, RN-116-B
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: BUSCA_ESTUDIO: SLCTDES_ESTDIOS con ARRNDTRIOS; sin fila rechaza; sin seguro toma poliza del estudio y marca direccion requerida.
- Reglas: RN-118, RN-NEW-65, RN-NEW-25
- Llama a: PRC_SET_ERROR, PRC_AGREGAR_ADVERTENCIA

### PRC_VERIFICAR_ESTUDIO_CABECERA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cabecera (WHEN-VALIDATE-ITEM SNA_FCHA_AVSO y decision de PR_BUSCAR_RSGOS_VGNTES): sin poliza, o con mora y sin riesgo vigente ni de recibos a la mora, usa PRC_CARGAR_ESTUDIO_SOLICITUD (fuera del seguro, exige direccion); en otro caso solo advierte si no hay estudio y no marca fuera del seguro (DA-30, D-7).
- Reglas: RN-NEW-25
- Llama a: PRC_CARGAR_ESTUDIO_SOLICITUD, PRC_AGREGAR_ADVERTENCIA

### PRC_CARGAR_TIPO_TARIFA_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: TAP_TPO_TSA del amparo, ramo, sucursal y compania de entrada; sin fila asume U y advierte.
- Reglas: RN-NEW-08
- Llama a: PRC_AGREGAR_ADVERTENCIA

### PRC_CARGAR_SIGNIFICADOS_ESTADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Significado de estado de siniestro, de pago y de amparo en CG_REF_CODES; inexistente queda NULL.
- Reglas: RN-075-A, RN-075-B, RN-075-C
- Llama a: -

### PRC_CARGAR_DEUDA_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Deudas de la solicitud recibida con DVA_ESTDO = 01 (la anulada no aparece).
- Reglas: RN-270, RN-071
- Llama a: -

### PRC_CARGAR_AVISOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Avisos con estado de pago 00 o 03, fecha de aviso del primero, poliza y sumarios de avisado y constituido.
- Reglas: RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13
- Llama a: PRC_CARGAR_FECHA_PAGO

### PRC_CARGAR_ARRENDATARIOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Arrendatarios vigentes si hay riesgo vigente; si no, los del ultimo retiro (fila mas reciente, RRN_TPO_NIT DESC); solo lectura.
- Reglas: RN-051-A, RN-051-B, RN-052, RN-053, RN-NEW-12
- Llama a: PRC_LOG

### PRC_CARGAR_DIRECCION_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Direccion de estudio (tipo E) cuando no se informa la del inmueble; sin fila advierte.
- Reglas: RN-NEW-53
- Llama a: PRC_AGREGAR_ADVERTENCIA

### PRC_CARGAR_CAMBIOS_ARRENDATARIOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Advierte cambios en RSGOS_SGMNTO y contrato revisado en DTLLE_DCMNTOS_SNSTRO.
- Reglas: RN-074, RN-NEW-18
- Llama a: PRC_AGREGAR_ADVERTENCIA

### PRC_CARGAR_AVISO_OBJETADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Advierte si hay aviso de la solicitud con estado 09 y pago 03 (fecha de aviso maxima).
- Reglas: RN-NEW-21
- Llama a: PRC_AGREGAR_ADVERTENCIA

### PRC_CARGAR_CONCEPTOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Conceptos del aviso con valor mensual = total / VSN_PRDOS (recuperacion R sin dividir el constituido) y asegurado con F_VALORES_ASEGURADOS.
- Reglas: RN-NEW-09, RN-NEW-10, RN-NEW-11
- Llama a: -

## Firmas de procedimientos de secciones anteriores y de esta (para llamarlos)

- [sección 1] PRC_SET_OK(P_MENSAJE IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 1] PRC_SET_ERROR(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 1] PRC_LOG(P_EVENTO IN VARCHAR2, P_DETALLE IN VARCHAR2)
- [sección 1] FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- [sección 1] PRC_AGREGAR_ADVERTENCIA(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- [sección 1] FUN_ES_AMPARO_ADICIONAL(P_CDGO_AMPRO IN VARCHAR2)
- [sección 1] PRC_INICIALIZAR_CONTEXTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- [sección 1] PRC_MAPEAR_PK_DUPLICADA(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 1] PRC_MAPEAR_FK_AVISO_HIJOS_1(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 1] PRC_MAPEAR_FK_AVISO_HIJOS_2(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 1] PRC_MAPEAR_FK_AMPARO_HIJOS(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 1] PRC_MAPEAR_ERROR_USUARIO_BD(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 1] PRC_MAPEAR_EXCEPCION(P_SQLCODE IN PLS_INTEGER, P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_ARRENDATARIO_PRINCIPAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_POLIZA_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_DATOS_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_RECONCILIAR_POLIZA_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_MARCAS_DESEMPLEO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_FECHA_PAGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_RIESGO_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_FECHA_AUMENTO_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_FECHA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_VERIFICAR_ESTUDIO_CABECERA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_TIPO_TARIFA_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_SIGNIFICADOS_ESTADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_DEUDA_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_AVISOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_ARRENDATARIOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_DIRECCION_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_CAMBIOS_ARRENDATARIOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_AVISO_OBJETADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 2] PRC_CARGAR_CONCEPTOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)

## Constantes y códigos disponibles (ya declarados en la especificación)

- C_CNF_RAMO VARCHAR2(2) := '12'
- C_CNF_CLASE_POLIZA VARCHAR2(2) := '00'
- C_CNF_DESEMPLEO_COMPANIA NUMBER := 3
- C_CNF_DESEMPLEO_SECCION NUMBER := 33
- C_CNF_DESEMPLEO_RAMO NUMBER := 506
- C_CNF_ROL_EXCEPCION VARCHAR2(2) := '9'
- C_CNF_SOLICITUD_EXCEPCION_DESDE NUMBER := 1900000
- C_CNF_SOLICITUD_EXCEPCION_HASTA NUMBER := 1930000
- C_AMPARO_BASICO VARCHAR2(2) := '01'
- C_AMPARO_ADICIONAL_04 VARCHAR2(2) := '04'
- C_AMPARO_ADICIONAL_05 VARCHAR2(2) := '05'
- C_AMPARO_NO_VIGENTE_02 VARCHAR2(2) := '02'
- C_AMPARO_NO_VIGENTE_03 VARCHAR2(2) := '03'
- C_TPO_AMPARO_BASICO VARCHAR2(1) := 'B'
- C_ESTDO_AMPARO_PRODUCTO_VIGENTE VARCHAR2(1) := 'V'
- C_CONCEPTO_CANON VARCHAR2(4) := '01'
- C_CONCEPTO_CUOTA VARCHAR2(4) := '02'
- C_CONCEPTO_RECUP_CANON VARCHAR2(4) := 'RE01'
- C_CONCEPTO_RECUP_CUOTA VARCHAR2(4) := 'RE02'
- C_CONCEPTO_RECUP_MENSUAL_CANON VARCHAR2(4) := 'RM01'
- C_CONCEPTO_RECUP_MENSUAL_CUOTA VARCHAR2(4) := 'RM02'
- C_TPO_VLOR_SINIESTRO VARCHAR2(1) := 'S'
- C_TPO_VLOR_RECUPERACION VARCHAR2(1) := 'R'
- C_ESTDO_DEUDA_VIGENTE VARCHAR2(2) := '01'
- C_ESTDO_DEUDA_ANULADA VARCHAR2(2) := '04'
- C_ESTDO_SNSTRO_INICIAL VARCHAR2(2) := '01'
- C_ESTDO_SNSTRO_PAGOS_EFECTUADOS VARCHAR2(2) := '02'
- C_ESTDO_SNSTRO_ANULADO VARCHAR2(2) := '06'
- C_ESTDO_PGO_INICIAL VARCHAR2(2) := '00'
- C_ESTDO_PGO_ANULADO VARCHAR2(2) := '02'
- C_ESTDO_PGO_OBJETADO VARCHAR2(2) := '03'
- C_ESTDO_SNSTRO_OBJETADO VARCHAR2(2) := '09'
- C_TPO_CBRNZA_INICIAL VARCHAR2(1) := 'C'
- C_CAUSA_DEFECTO VARCHAR2(2) := '01'
- C_ESTDO_AMPARO_INICIAL VARCHAR2(2) := '02'
- C_ESTDO_VALOR_INICIAL VARCHAR2(2) := '02'
- C_LQDCION_VALOR VARCHAR2(2) := '02'
- C_ESTDO_LQDCION_PAGADA VARCHAR2(2) := '03'
- C_ESTDO_LQDCION_ANULADA VARCHAR2(2) := '02'
- C_ESTDO_COBRANZA_ANULADA VARCHAR2(2) := '03'
- C_DSCRPCION_AUMENTO VARCHAR2(1) := 'A'
- C_MARCA_DESEMPLEO VARCHAR2(1) := 'D'
- C_TPO_POLIZA_INDIVIDUAL VARCHAR2(1) := 'I'
- C_TPO_POLIZA_RESERVA VARCHAR2(1) := 'C'
- C_TPO_TARIFA_MENSUAL VARCHAR2(1) := 'M'
- C_TPO_TARIFA_DEFECTO VARCHAR2(1) := 'U'
- C_TPO_NIT_PRINCIPAL VARCHAR2(1) := 'P'
- C_TPO_NIT_INQUILINO VARCHAR2(1) := 'I'
- C_TPO_DIRECCION_ESTUDIO VARCHAR2(1) := 'E'
- C_TPO_DIRECCION_RIESGO VARCHAR2(1) := 'R'
- C_AREA_ARCHIVO VARCHAR2(2) := '14'
- C_PARAM_MODULO_CIUDAD VARCHAR2(2) := '6'
- C_PARAM_CODIGO_CIUDAD VARCHAR2(2) := '3'
- C_FORMA_DESOCUPACION VARCHAR2(10) := 'IDSCPCION'
- C_ORIGEN_DEUDA_GENERADA VARCHAR2(1) := 'G'
- C_NMRO_PGOS_RECUPERACION NUMBER := 0
- C_NMRO_PGOS_CONCEPTO NUMBER := 1
- C_NMRO_PGOS_FALTANTE NUMBER := 2
- C_DIAS_MORA_MAXIMOS NUMBER := 180
- C_DIAS_MES_COMERCIAL NUMBER := 30
- C_MAX_PERIODOS_INDEMNIZABLES NUMBER := 2
- C_PERIODOS_DEFECTO NUMBER := 2
- C_MESES_MINIMOS_ENTRE_SINIESTROS_DESEMPLEO NUMBER := 6
- C_DIA_CORTE_FRACCIONADO NUMBER := 15
- C_PARAM_OBJECION_TIPO VARCHAR2(2) := '03'
- C_PARAM_OBJECION_OBJETA VARCHAR2(1) := 'S'
- C_OK := 0 (OK)
- C_ERR_ENTRADA_INVALIDA := 1001 (VALIDACION)
- C_ERR_SOLICITUD_INVALIDA := 1002 (VALIDACION)
- C_ERR_SOLICITUD_NO_ESTUDIADA := 1003 (VALIDACION)
- C_ERR_POLIZA_OTRA_SUCURSAL := 1004 (VALIDACION)
- C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE := 1005 (VALIDACION)
- C_ERR_POLIZA_INDIVIDUAL_SIN_PAGO := 1006 (VALIDACION)
- C_ERR_ARRENDATARIO_NO_EXISTE := 1007 (NO_ENCONTRADO)
- C_ERR_POLIZA_PROVISORIA := 1008 (VALIDACION)
- C_ERR_POLIZA_ANULADA := 1009 (VALIDACION)
- C_ERR_FECHA_AVISO_FUTURA := 1010 (VALIDACION)
- C_ERR_FECHA_VIGENCIA_INDIVIDUAL := 1011 (VALIDACION)
- C_ERR_MORA_MUY_ANTIGUA := 1012 (VALIDACION)
- C_ERR_MORA_MAYOR_AVISO := 1013 (VALIDACION)
- C_ERR_MORA_ANTERIOR_INGRESO := 1014 (VALIDACION)
- C_ERR_FECHA_PAGO_NO_ENCONTRADA := 1015 (VALIDACION)
- C_ERR_DIA_MORA_DIFERENTE_VIGENCIA := 1016 (VALIDACION)
- C_ERR_FECHA_AVISO_DIFERENTE := 1017 (VALIDACION)
- C_ERR_FECHA_DESDE_LIQUIDACION := 1018 (VALIDACION)
- C_ERR_AMPARO_NO_VIGENTE := 1019 (VALIDACION)
- C_ERR_AMPARO_NO_EXISTE := 1020 (NO_ENCONTRADO)
- C_ERR_INMUEBLE_NO_DESOCUPADO := 1021 (VALIDACION)
- C_ERR_CONCEPTO_NO_EXISTE := 1022 (NO_ENCONTRADO)
- C_ERR_CONCEPTO_YA_REGISTRADO := 1023 (CONFLICTO)
- C_ERR_RECUPERACION_POLIZA_NO_SIMON := 1024 (VALIDACION)
- C_ERR_RECUPERACION_DESEMPLEO := 1025 (VALIDACION)
- C_ERR_RECUPERACION_EN_CERO := 1026 (VALIDACION)
- C_ERR_FECHA_DESDE_CONCEPTO := 1027 (VALIDACION)
- C_ERR_FECHA_HASTA_CONCEPTO := 1028 (VALIDACION)
- C_ERR_SIN_RECUPERACION_MENSUAL := 1029 (VALIDACION)
- C_ERR_PERIODOS_INVALIDOS := 1030 (VALIDACION)
- C_ERR_VALORES_EN_CERO := 1031 (VALIDACION)
- C_ERR_CAUSA_NO_EXISTE := 1032 (NO_ENCONTRADO)
- C_ERR_DIRECCION_INMUEBLE := 1033 (VALIDACION)
- C_ERR_PERIODOS_FRACCIONADO := 1034 (VALIDACION)
- C_ERR_FECHA_RETIRO_NO_ENCONTRADA := 1035 (NO_ENCONTRADO)
- C_ERR_SIN_CONCEPTOS := 1036 (VALIDACION)
- C_ERR_SIN_VALOR_AVISADO_BASICO := 1037 (VALIDACION)
- C_ERR_AVISO_SIN_AMPARO_BASICO := 1038 (VALIDACION)
- C_ERR_CAMPOS_NO_MODIFICABLES := 1039 (VALIDACION)
- C_ERR_SINIESTRO_DOBLE := 1101 (CONFLICTO)
- C_ERR_SINIESTRO_YA_EXISTE := 1102 (CONFLICTO)
- C_ERR_MORA_MAS_RECIENTE := 1103 (CONFLICTO)
- C_ERR_RANGO_YA_PAGADO := 1104 (CONFLICTO)
- C_ERR_ABONOS_INQUILINO := 1105 (CONFLICTO)
- C_ERR_PAGOS_INMOBILIARIA := 1106 (CONFLICTO)
- C_ERR_PAGOS_EFECTUADOS := 1107 (CONFLICTO)
- C_ERR_SINIESTRO_OBJETADO := 1108 (CONFLICTO)
- C_ERR_CONCEPTO_EN_RECIBO := 1109 (CONFLICTO)
- C_ERR_SIN_ARRENDATARIOS_DEUDA := 1110 (CONFLICTO)
- C_ERR_REGISTRO_DUPLICADO := 1111 (CONFLICTO)
- C_ERR_BORRADO_CON_HIJOS := 1112 (CONFLICTO)
- C_ERR_RAMO_NO_EXISTE := 1113 (NO_ENCONTRADO)
- C_ERR_ERROR_BD_USUARIO := 1114 (CONFLICTO)
- C_ERR_SINIESTRO_NO_EXISTE := 1201 (NO_ENCONTRADO)
- C_ERR_FECHA_AUMENTO_RIESGO := 1202 (NO_ENCONTRADO)
- C_ERR_PARAMETRO_CIUDAD := 1203 (NO_ENCONTRADO)
- C_ERR_DEUDA_NO_GENERADA := 1204 (NO_ENCONTRADO)
- C_ERR_CONSULTA_PERIODO := 1205 (NO_ENCONTRADO)
- C_ERR_ANULACION_FALLIDA := 1301 (VALIDACION)
- C_ERR_CONSECUTIVO_SINIESTRO := 1302 (VALIDACION)
- C_ERR_RESERVA := 1303 (VALIDACION)
- C_ERR_OBJECION := 1304 (VALIDACION)
- C_ERR_LIQUIDACION := 1305 (VALIDACION)
- C_ERR_BORRAR_DEUDA_CONCEPTO := 1306 (VALIDACION)
- C_ERR_PERSISTENCIA_DESFASE := 1307 (VALIDACION)
- C_ERR_PERSISTENCIA_ARRENDATARIOS := 1308 (VALIDACION)
- C_ERR_PERSISTENCIA_VALORES := 1309 (VALIDACION)
- C_ERR_DEP_PAGO_POLIZA := 2001 (DEPENDENCIA)
- C_ERR_DEP_POLIZA_PROVISORIA := 2002 (DEPENDENCIA)
- C_ERR_DEP_CONEXION := 2003 (DEPENDENCIA)
- C_ERR_CONSULTA_PAGOS_INQUILINO := 3001 (INTERNO)
- C_ERR_CONSULTA_PAGOS_INMOBILIARIA := 3002 (INTERNO)
- C_ERR_CONSULTA_POLIZA := 3003 (INTERNO)
- C_ERR_CONSULTA_VALORES_SEGURO := 3004 (INTERNO)
- C_ERR_PERSISTENCIA_GENERICA := 3005 (INTERNO)
- C_ERR_INTERNO := 9999 (INTERNO)
- C_NTF_SOLICITUD_RETIRADA := 5001 (NOTIFICACION)
- C_NTF_CAMBIO_ARRENDATARIOS := 5002 (NOTIFICACION)
- C_NTF_CONTRATO_REVISADO := 5003 (NOTIFICACION)
- C_NTF_POLIZA_DESEMPLEO := 5004 (NOTIFICACION)
- C_NTF_PERIODO_CARENCIA := 5005 (NOTIFICACION)
- C_NTF_OBJETADO_EXISTENTE := 5006 (NOTIFICACION)
- C_NTF_MISMA_MORA := 5007 (NOTIFICACION)
- C_NTF_ACTUALIZA_MORA := 5008 (NOTIFICACION)
- C_NTF_TARIFA_NO_EXISTE := 5009 (NOTIFICACION)
- C_NTF_CAUSA_NO_EXISTE := 5010 (NOTIFICACION)
- C_NTF_DIRECCION_ESTUDIO_NO_ENCONTRADA := 5011 (NOTIFICACION)
- C_NTF_SOLICITUD_NO_EN_SEGURO := 5012 (NOTIFICACION)
- C_NTF_SEGURO_NO_VIGENTE_MORA := 5013 (NOTIFICACION)
- C_NTF_CAMBIO_PERIODOS_RETIRO := 5014 (NOTIFICACION)
- C_NTF_CLIENTE_RESTRINGIDO := 5015 (NOTIFICACION)
- C_NTF_OBJETACION_COBERTURA := 5016 (NOTIFICACION)
- C_NTF_INMUEBLE_DESOCUPADO := 5017 (NOTIFICACION)
- C_NTF_SIN_PERMISO_DESOCUPAR := 5018 (NOTIFICACION)
- C_NTF_SOLICITUD_SIN_ESTUDIO := 5019 (NOTIFICACION)
- C_NTF_RESPONSABLE_COBRO_ACTUALIZADO := 5020 (NOTIFICACION)

## Campos de T_ENTRADA (ya declarados en la especificación)

- P_USUARIO VARCHAR2(30)
- P_NMRO_SLCTUD NUMBER
- P_CDGO_SUCURSAL NUMBER
- P_CDGO_COMPANIA NUMBER
- P_ROL_USUARIO VARCHAR2(2)
- P_FCHA_AVISO DATE
- P_FCHA_MRA DATE
- P_NMRO_SNSTRO NUMBER
- P_RAM_CDGO VARCHAR2(2)
- P_CDGO_AMPRO VARCHAR2(2)
- P_CDGO_CAUSA VARCHAR2(2)
- P_VLOR_SLVMNTO_RCBRO NUMBER
- P_DIRECCION_INMUEBLE VARCHAR2(200)
- P_CNCPTO_VLOR VARCHAR2(4)
- P_DIAS_DSFSE NUMBER
- P_VLOR_DSFSE NUMBER
- P_CONCEPTOS T_LISTA_CONCEPTOS

## Decisiones aceptadas que afectan a esta sección

- D-01: Origen de las constantes C_CNF_*. PROPUESTA ACEPTADA: Quedan como constantes de la especificacion con su valor actual. Proponer leerlas de una tabla de parametros (PRMTROS u otra) en una version posterior.
- D-02: RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NEW-25, RN-235, RN-268, RN-NEW-33. PROPUESTA ACEPTADA: RN-021 se rechaza (C_ERR_FECHA_AVISO_FUTURA). RN-NEW-25, RN-235 y RN-NEW-33 solo advierten, como la forma. Confirmar con negocio.
- D-11: RN-232 filtra por poliza, que no se pide al llamador. PROPUESTA ACEPTADA: El aviso se ubica por SNA_PK (siniestro y ramo) y se verifica que la solicitud coincida; la poliza se toma del aviso.
- D-15: Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38. PROPUESTA ACEPTADA: El UPDATE ubica la fila por la mora anterior leida del aviso (RN-NEW-30). Los VLRES_DDAS y las tablas hijas con la mora como clave deben revisarse con el DBA.
- D-18: Tipos de P_CDGO_SUCURSAL, P_CDGO_COMPANIA, P_DIRECCION_INMUEBLE y VSN_CNCPTO_VLOR no figuran en el diccionario entregado. PROPUESTA ACEPTADA: Se declaran NUMBER, NUMBER, VARCHAR2(200) y VARCHAR2(4). Confirmar contra la base antes de generar.

## Reglas a implementar

### RN-014 (directa, estado, F3)
- Descripción: La solicitud debe haber sido estudiada: si IBUSCA_ARRENDATARIO no devuelve arrendatario, PRS_*1 queda NULL, P_VALIDA := FALSE y se informa con 'E' y FALSE (no levanta por sí mismo).
- Regla: IBUSCA_ARRENDATARIO(...,P_RESUL); IF NOT P_RESUL THEN :PRS_*1 := null; P_VALIDA := FALSE; MOSTRAR_MENSAJE(...,'E',FALSE)
- Mensaje: La Solicitud no ha sido Estudiada 
- Tablas: RSGOS_VGNTES, SLCTDES_ESTDIOS, ARRNDTRIOS, PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Solicitud debe estar estudiada; sin arrendatario es inválida.

### RN-015 (directa, seguridad, F3)
- Descripción: La póliza resuelta debe pertenecer a la sucursal y compañía de los parámetros de la forma. Además de validar, la lectura de PLZAS carga TIPO_POLIZA, VIGENCIA_FINAL (POL_FCHA_HSTA_INCIAL), VIGENCIA_INICIAL (POL_FCHA_DSDE_ACTUAL), SNA_POLIZA_SIMON y la vigencia actual. El nombre del parámetro incluye la Ñ.
- Regla: SELECT POL_NMRO_PLZA, POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL, POL_FCHA_HSTA_ACTUAL, POL_POLIZA_SIMON INTO ... FROM PLZAS WHERE POL_NMRO_PLZA = P_NMRO_PLZA AND POL_CDGO_CLSE = P_CLSE_PLZA AND POL_RAM_CDGO = P_RAM_CDGO AND POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA; WHEN NO_DATA_FOUND
- Mensaje: No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal
- Tablas: PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: La póliza debe pertenecer a la sucursal y compañía configuradas (hoy parámetros de forma; deben ser parámetro configurable). Carga tipo, vigencias y póliza SIMON.

### RN-018 (directa, calculo, F3)
- Descripción: Póliza de desempleo vigente (GGM 29/01/2018): marca POLIZA_DESEMPLEO = 'SI' y MARCA_POLIZA = 'D' e informa (no bloquea). MARCA_POLIZA se copia a SNA_MARCA_POLIZA en el alta.
- Regla: IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(:DVA_NMRO_SLCTUD) = 'S' THEN :POLIZA_DESEMPLEO := 'SI'; :MARCA_POLIZA := 'D'; MOSTRAR_MENSAJE(...,'I',FALSE)
- Mensaje: LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE (fmt:L2253-L2376)
- Nota del clasificador: Póliza de desempleo vigente marca MARCA_POLIZA='D' (se copia a SNA_MARCA_POLIZA); el mensaje pasa a advertencia.

### RN-019 (adaptada, calculo, F3)
- Descripción: Período de carencia: marca PRDO_CARENCIA = 'SI' e informa (no bloquea).
- Regla: Si FUN_TIENE_PERI_CARENCIA devuelve 'S', el resultado marca PRDO_CARENCIA='SI' y agrega la advertencia 'LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA'; continúa.
- Mensaje: LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA (fmt:L2253-L2376)
- Nota del clasificador: Marca e información de pantalla.

### RN-020-A (directa, calculo, F3)
- Descripción: Marca 23788 (MABO 21/03/2019): el arrendatario de referencia es el de tipo 'P'; si no existe se usa el de tipo 'I'; si tampoco existe (cualquier excepción) tipo y número quedan NULL. POLDESEMPLEO se reinicia a NULL al inicio.
- Regla: SELECT arr_tpo_idntfccion, arr_nmro_idntfccion INTO V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION FROM arrndtrios WHERE arr_nmro_slctud = :DVA.DVA_nmro_SLCTUD AND arr_tpo_arrndtrio IN ('P'); WHEN NO_DATA_FOUND -> idem con IN ('I'); WHEN OTHERS -> NULL
- Mensaje: -
- Tablas: ARRNDTRIOS
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) (fmt:L2253-L2376)
- Nota del clasificador: Arrendatario de referencia: tipo 'P', si no 'I', si no NULL (Marca 23788).

### RN-020-B (adaptada, integracion, F3)
- Descripción: Con arrendatario hallado se consulta PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo con la compañía, la sección y el ramo de desempleo de la configuración (CNF_DESEMPLEO_COMPANIA, CNF_DESEMPLEO_SECCION y CNF_DESEMPLEO_RAMO; la forma los tenía embebidos como 3, 33 y 506) y POLDESEMPLEO := V_ESTDO_VGNTE (V_ESTDO_VGNTE se inicia en 'N'). Ante cualquier excepción, o sin arrendatario, POLDESEMPLEO := 'N'.
- Regla: Misma regla, con compañía, sección y ramo de desempleo leídos de la configuración del paquete (CNF_DESEMPLEO_COMPANIA, hoy 3; CNF_DESEMPLEO_SECCION, hoy 33; CNF_DESEMPLEO_RAMO, hoy 506).
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo (fmt:L2253-L2376)
- Nota del clasificador: DA-14: constantes embebidas pasan a configuración. Valores actuales: 3, 33 y 506.

### RN-030 (directa, calculo, F4)
- Descripción: Si SNA_FCHA_PGO queda nula tras FUN_FCHA_PAGO se limpian DRV_FCHA_AVISO, DVA_FCHA_MRA, SNA_FCHA_PGO y SNA_PRDO y se aborta (raise TRUE). El texto del mensaje concatena SQLERRM.
- Regla: IF :SNA_FCHA_PGO IS NULL THEN :DRV_FCHA_AVISO := NULL; :DVA_FCHA_MRA := NULL; :SNA_FCHA_PGO := NULL; :SNA_PRDO := NULL; MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: Error en la  consulta de la fecha de pago.<sqlerrm>
- Tablas: -
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Fecha de pago nula tras FUN_FCHA_PAGO rechaza.

### RN-051-A (directa, estado, F6)
- Descripción: Botón ARRENDATARIOS: si existe riesgo vigente en RSGOS_VGNTES para la solicitud, póliza, clase y ramo del aviso, se abre WINDOW1 y se consulta el bloque ARR_VIG (arrendatarios vigentes).
- Regla: SELECT RVI_NMRO_ITEM INTO ITEM FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA AND RVI_RAM_CDGO = :SNA_RAM_CDGO; ITEM IS NOT NULL
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_VGNTES_NITS
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS) (fmt:L1181-L1201)
- Nota del clasificador: Consulta de arrendatarios: con riesgo vigente en RSGOS_VGNTES se devuelven los vigentes (ARR_VIG); la apertura de ventana es de pantalla.

### RN-051-B (directa, estado, F6)
- Descripción: Sin riesgo vigente (NO_DATA_FOUND) se abre WINDOW2 y se consulta ARR_RET (arrendatarios del último retiro). Un TOO_MANY_ROWS no tiene manejador.
- Regla: EXCEPTION WHEN NO_DATA_FOUND -> SHOW_WINDOW('WINDOW2'); GO_BLOCK('ARR_RET'); EXECUTE_QUERY
- Mensaje: -
- Tablas: RSGOS_RCBOS_NITS
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS) (fmt:L1181-L1201)
- Nota del clasificador: Sin riesgo vigente se devuelven los del último retiro (ARR_RET). TOO_MANY_ROWS sin manejador.

### RN-052 (directa, estado, F6)
- Descripción: ARR_RET muestra solo la fila más reciente de RSGOS_RCBOS_NITS (máximo RRN_FCHA_MDFCCION para la misma solicitud, póliza, clase y ramo), ordenada por RRN_TPO_NIT DESC.
- Regla: RRN_FCHA_MDFCCION = (SELECT MAX(RRN_FCHA_MDFCCION) FROM RSGOS_RCBOS_NITS WHERE RRN_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA AND RRN_RAM_CDGO = :SNA_RAM_CDGO) ORDER BY RRN_TPO_NIT DESC
- Mensaje: -
- Tablas: RSGOS_RCBOS_NITS
- Origen: WHERE / ORDER BY del bloque ARR_RET (fmt:L1877-L1901)
- Nota del clasificador: ARR_RET solo con la fila más reciente de RSGOS_RCBOS_NITS, orden RRN_TPO_NIT DESC.

### RN-053 (directa, seguridad, F6)
- Descripción: ARR_RET y ARR_VIG son de solo consulta: Insert, Update y Delete Allowed = No.
- Regla: Propiedades de bloque ARR_RET y ARR_VIG: Insert/Update/Delete Allowed = No
- Mensaje: -
- Tablas: RSGOS_RCBOS_NITS, RSGOS_VGNTES_NITS
- Origen: Propiedades de bloque ARR_RET / ARR_VIG (fmt:L1877-L1972)
- Nota del clasificador: Arrendatarios retirados y vigentes son de solo consulta: la API no expone DML sobre ellos.

### RN-071 (directa, precondicion, F2)
- Descripción: Solo se consultan deudas en estado '01'; la deuda anulada ('04' por ANULAR_SINIESTRO) deja de aparecer. El WHERE es propiedad del bloque DVA, no código de trigger.
- Regla: DDAS_VGNTES_ARRNDMNTOS WHERE DVA_ESTDO = '01'
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: Query WHERE del bloque DVA (doc:L1068-L1284)
- Nota del clasificador: Filtro de consulta: solo deudas DVA_ESTDO='01'.

### RN-072 (directa, precondicion, F2)
- Descripción: Los avisos del detalle SNA se limitan a estado de pago '00' o '03'; un siniestro anulado (SNA_ESTDO_PGO='02') no se lista. El WHERE es propiedad del bloque SNA.
- Regla: AVSOS_SNSTROS WHERE SNA_ESTDO_PGO IN ('00','03') ORDER BY SNA_RAM_CDGO, SNA_NMRO_SNSTRO
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: Query WHERE del bloque SNA (doc:L1068-L1284)
- Nota del clasificador: Filtro de consulta: solo avisos con SNA_ESTDO_PGO en ('00','03').

### RN-073 (directa, estado, F2)
- Descripción: Al recuperar una fila DVA, si IBUSCA_ARRENDATARIO no encuentra arrendatario se informa que la solicitud no ha sido estudiada y se aborta la carga (raise TRUE).
- Regla: IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD, ..., P_RESUL); IF NOT P_RESUL THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La Solicitud no ha sido Estudiada 
- Tablas: RSGOS_VGNTES, SLCTDES_ESTDIOS, ARRNDTRIOS, PLZAS
- Origen: POST-QUERY (DVA) (fmt:L2174-L2214)
- Nota del clasificador: Solicitud sin arrendatario (no estudiada) rechaza la consulta.

### RN-074 (adaptada, integracion, F2,F3)
- Descripción: Si la solicitud tiene filas en RSGOS_SGMNTO se informa que hubo cambios de arrendatarios en el módulo de operación (MANTIS 50163). Mensaje informativo, no bloquea. Se invoca desde POST-QUERY de DVA (F2) y WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD (F3). Si no hay filas (NO_DATA_FOUND) no hace nada.
- Regla: Si la solicitud tiene filas en RSGOS_SGMNTO, el resultado incluye la advertencia 'La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique'; la operación continúa.
- Mensaje: La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique
- Tablas: RSGOS_SGMNTO
- Origen: PR_CONSULTA_RSGOS_SGMNTO (fmt:L15268-L15288)
- Nota del clasificador: Mensaje informativo de pantalla que pasa a advertencia en el resultado (F2 y F3).

### RN-075-A (directa, validacion_campo, F2)
- Descripción: El significado de SNA_ESTDO_SNSTRO se resuelve en el dominio ESTADO_SINIESTRO de CG_REF_CODES; si el código no existe, el significado queda NULL.
- Regla: CGDV$CHK_CHAR_REF_CODES(:SNA.SNA_ESTDO_SNSTRO, :SNA.MEAN_SNA_ESTDO_SNSTRO, 'ESTADO_SINIESTRO'); WHEN NO_DATA_FOUND THEN :SNA.MEAN_SNA_ESTDO_SNSTRO := NULL
- Mensaje: -
- Tablas: CG_REF_CODES
- Origen: POST-QUERY (SNA) / CGDV$CHK_CHAR_REF_CODES (fmt:L4292-L4372)
- Nota del clasificador: Significado de SNA_ESTDO_SNSTRO desde CG_REF_CODES (ESTADO_SINIESTRO).

### RN-075-B (directa, validacion_campo, F2)
- Descripción: El significado de SNA_ESTDO_PGO se resuelve en el dominio ESTADO_SINIESPAGO; si el código no existe, el significado queda NULL.
- Regla: CGDV$CHK_CHAR_REF_CODES(:SNA.SNA_ESTDO_PGO, :SNA.MEAN_SNA_ESTDO_PGO, 'ESTADO_SINIESPAGO'); WHEN NO_DATA_FOUND THEN :SNA.MEAN_SNA_ESTDO_PGO := NULL
- Mensaje: -
- Tablas: CG_REF_CODES
- Origen: POST-QUERY (SNA) / CGDV$CHK_CHAR_REF_CODES (fmt:L4292-L4372)
- Nota del clasificador: Significado de SNA_ESTDO_PGO desde CG_REF_CODES (ESTADO_SINIESPAGO).

### RN-075-C (directa, validacion_campo, F2)
- Descripción: El significado de AMS_ESTDO se resuelve en el dominio ESTADO_SINIESTRO; si el código no existe, el significado queda NULL.
- Regla: CGDV$CHK_CHAR_REF_CODES(:AMS.AMS_ESTDO, :AMS.MEAN_AMS_ESTDO, 'ESTADO_SINIESTRO'); WHEN NO_DATA_FOUND THEN :AMS.MEAN_AMS_ESTDO := NULL
- Mensaje: -
- Tablas: CG_REF_CODES
- Origen: POST-QUERY (AMS) / CGDV$CHK_CHAR_REF_CODES (fmt:L5670-L5706)
- Nota del clasificador: Significado de AMS_ESTDO desde CG_REF_CODES (ESTADO_SINIESTRO).

### RN-115 (adaptada, estado, F10)
- Descripción: Si la solicitud no tiene fila en RSGOS_VGNTES se informa que está retirada y se busca el riesgo de recibos a la fecha de mora (C_SRSGOS_RCBOS con MAX(RIR_FCHA_MDFCCION)).
- Regla: Si la solicitud no tiene fila en RSGOS_VGNTES, el resultado incluye la advertencia 'La solicitud se encuentra retirada.' y se busca el riesgo de recibos a la fecha de mora.
- Mensaje: La solicitud se encuentra retirada.
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10308-L10313)
- Nota del clasificador: Mensaje 'I' con FALSE pasa a advertencia.

### RN-116-A (directa, validacion_campo, F10)
- Descripción: Para una solicitud retirada con riesgo de recibos, la fecha de retiro es REN_FCHA_NVDAD de la novedad tipo '02' del amparo '01' para el certificado del recibo. Si no existe se informa error y se aborta (FORM_TRIGGER_FAILURE).
- Regla: SELECT REN_FCHA_NVDAD INTO FECHA_RETIRO FROM RSGOS_RCBOS_NVDAD WHERE REN_CDGO_AMPRO = '01' AND REN_NMRO_ITEM = :DVA_NMRO_SLCTUD AND REN_NMRO_PLZA = :DVA_NMRO_PLZA AND REN_CLSE_PLZA = :DVA_CLSE_PLZA AND REN_RAM_CDGO = :DVA_RAM_CDGO AND REN_TPO_NVDAD = '02' AND REN_NMRO_CRTFCDO = P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO; EXCEPTION WHEN NO_DATA_FOUND
- Mensaje: No se encontro la fecha de retiro del riesgo
- Tablas: RSGOS_RCBOS_NVDAD
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10314-L10328)
- Nota del clasificador: Fecha de retiro = REN_FCHA_NVDAD de novedad '02' del amparo '01'; sin fila, error. Constantes '01' y '02' configurables.

### RN-116-B (directa, validacion_campo, F10)
- Descripción: Cualquier otro error al consultar la fecha de retiro se informa con mensaje genérico de error y aborta (tipo 'e' minúscula, raise TRUE).
- Regla: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo','e',TRUE)
- Mensaje: Error al consultar la fecha de retiro del riesgo
- Tablas: RSGOS_RCBOS_NVDAD
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10328-L10330)
- Nota del clasificador: Otro error al consultar la fecha de retiro es bloqueante (la forma usa tipo 'e' minúscula).

### RN-118 (directa, precondicion, F10)
- Descripción: Si la solicitud no está en el seguro, debe existir en SLCTDES_ESTDIOS (unida a ARRNDTRIOS por número de solicitud). Si no se encuentra se informa error y se aborta.
- Regla: SELECT a.*,b.ARR_NMRO_IDNTFCCION,b.ARR_TPO_IDNTFCCION FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b WHERE SES_NMRO = ARR_NMRO_SLCTUD AND SES_NMRO = :DVA.DVA_NMRO_SLCTUD; IF C_SSLCTDES_ESTDIOS%NOTFOUND THEN
- Mensaje: La Solicitud nunca se ha estudiado
- Tablas: SLCTDES_ESTDIOS, ARRNDTRIOS
- Origen: BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10079-L10091)
- Nota del clasificador: Si la solicitud no está en el seguro debe existir en SLCTDES_ESTDIOS; si no, 'La Solicitud nunca se ha estudiado'.

### RN-134 (directa, validacion_campo, F10)
- Descripción: Se busca la fecha de aumento del valor asegurado en RSGOS_VGNTES_AMPRO del amparo '01' (RVA_FCHA_DSDE_ACTUAL). Cualquier error (incluido no encontrarla o varias filas) se informa y aborta.
- Regla: SELECT RVA_FCHA_DSDE_ACTUAL INTO FCHA_SIGUIENTE FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_PLZA = ... AND RVA_CDGO_AMPRO = '01'; EXCEPTION WHEN OTHERS
- Mensaje: Error buscando la fecha de aumento del riesgo
- Tablas: RSGOS_VGNTES_AMPRO
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12483-L12495)
- Nota del clasificador: Fecha de aumento desde RSGOS_VGNTES_AMPRO del amparo '01'; cualquier error aborta. Amparo '01' configurable.

### RN-232 (directa, estado, F5)
- Descripción: El siniestro debe existir en AVSOS_SNSTROS por solicitud, siniestro, póliza y ramo (no filtra por fecha de mora).
- Regla: SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_NMRO_SNSTRO = SINIESTRO AND SNA_NMRO_PLZA = POLIZA AND SNA_RAM_CDGO = RAMO; WHEN NO_DATA_FOUND
- Mensaje: El siniestro no existe.
- Tablas: AVSOS_SNSTROS
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: El siniestro debe existir (solicitud, siniestro, póliza y ramo); no filtra por mora.

### RN-270 (adaptada, calculo, F2)
- Descripción: Retorno desde una forma llamada: si GLOBAL.SOLICITUD trae valor se carga en DVA_NMRO_SLCTUD antes de consultar y se limpia.
- Regla: La solicitud llega como parámetro de entrada (p_nmro_slctud) y se usa como criterio de consulta; no existe estado GLOBAL.SOLICITUD.
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: PRE-QUERY (DVA) (fmt:L2073-L2077)
- Nota del clasificador: Retorno desde forma llamada: estado de pantalla que pasa a parámetro.

### RN-NEW-01 (directa, integracion, F2)
- Descripción: Con arrendatario encontrado, POST-QUERY de DVA carga PRS_TPO_IDNTFCCION1, PRS_NMRO_IDNTFCCION1 y PRS_NMBRE1 con el arrendatario principal. Código fuente de IBUSCA_ARRENDATARIO no visible.
- Regla: IF P_RESUL THEN :PRS_TPO_IDNTFCCION1 := P_TPO_IDNTFCCION; :PRS_NMRO_IDNTFCCION1 := P_NMRO_IDNTFCCION; :PRS_NMBRE1 := P_NMBRE;
- Mensaje: -
- Tablas: RSGOS_VGNTES, SLCTDES_ESTDIOS, ARRNDTRIOS, PLZAS
- Origen: POST-QUERY (DVA) (fmt:L2174-L2214)
- Nota del clasificador: Carga del arrendatario principal; IBUSCA_ARRENDATARIO sin código visible.

### RN-NEW-02 (directa, integracion, F2)
- Descripción: Tras encontrar el arrendatario se invoca IBUSCA_POLIZA; si resuelve, PRS_* recibe la persona titular de la póliza; si no, PRS_* queda NULL. Los valores P_NMRO_PLZA, P_CLSE_PLZA, P_RAM_CDGO y V_POLIZA_SIMON recibidos no se usan después (la póliza efectiva la fija FU_VALIDA_SOLICITUD). No asigna TIPO_POLIZA, VIGENCIA_FINAL ni SNA_POLIZA_SIMON, que quedan NULL en una consulta.
- Regla: IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,...,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON); IF P_RESUL THEN :PRS_* := P_* ELSE :PRS_* := null
- Mensaje: -
- Tablas: PLZAS
- Origen: POST-QUERY (DVA) (fmt:L2174-L2214)
- Nota del clasificador: Resolución de la persona titular de la póliza con IBUSCA_POLIZA; sin resolver, queda NULL.

### RN-NEW-04 (adaptada, calculo, F2)
- Descripción: POST-QUERY de SNA sincroniza fechas de aviso: si DRV_FCHA_AVISO es nulo toma SNA_FCHA_AVSO; si no, sobrescribe SNA_FCHA_AVSO con DRV_FCHA_AVISO (con varios avisos, los posteriores al primero heredan la fecha de aviso del primero).
- Regla: En la consulta, la fecha de aviso mostrada (DRV_FCHA_AVISO) es la del aviso; si hay varios avisos se devuelve la fecha del primero para los siguientes.
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: POST-QUERY (SNA) (fmt:L4292-L4372)
- Nota del clasificador: Campo derivado de pantalla (DRV_*). Hallazgo de comportamiento: sobrescribe SNA_FCHA_AVSO de los avisos posteriores; decisión pendiente de la persona.

### RN-NEW-05 (adaptada, calculo, F2)
- Descripción: POST-QUERY de SNA copia las llaves de póliza y ramo del aviso a DVA (DVA_CLSE_PLZA se asigna dos veces, código duplicado inocuo).
- Regla: La consulta devuelve póliza, clase y ramo del aviso en los datos de la deuda.
- Mensaje: -
- Tablas: AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS
- Origen: POST-QUERY (SNA) (fmt:L4292-L4372)
- Nota del clasificador: Copia entre bloques de pantalla; DVA_CLSE_PLZA se asigna dos veces (inocuo).

### RN-NEW-06 (directa, integracion, F2)
- Descripción: POST-QUERY de SNA recalcula en cada fila SNA_FCHA_PGO y SNA_PRDO con PKG_SINIESTROS.FUN_FCHA_PAGO (impacto de rendimiento). Un error de la función se informa y aborta; si la fecha queda nula también se aborta. Ambos mensajes con tipo 'e' y raise TRUE.
- Regla: :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); :SNA_PRDO := PRDO; IF :SNA_FCHA_PGO IS NULL THEN MOSTRAR_MENSAJE(...,'e',true)
- Mensaje: Error en la  consulta de la fecha de pago. | No encontro fecha de pago.
- Tablas: AVSOS_SNSTROS
- Origen: POST-QUERY (SNA) (fmt:L4292-L4372)
- Nota del clasificador: Fecha de pago y período con PKG_SINIESTROS.FUN_FCHA_PAGO; error o fecha nula rechazan. Impacto de rendimiento por fila.

### RN-NEW-08 (adaptada, calculo, F2)
- Descripción: POST-QUERY de AMS obtiene el tipo de tarifa TAP_TPO_TSA del amparo/ramo/sucursal/compañía del parámetro; si no existe informa (tipo 'I', no bloquea) y asigna 'U'.
- Regla: Obtener TAP_TPO_TSA por amparo, ramo, sucursal y compañía; si no existe, asumir 'U' y agregar advertencia 'La Tarifa No Existe'.
- Mensaje: La Tarifa No Existe
- Tablas: TRFA_AMPROS_PRDCTO
- Origen: POST-QUERY (AMS) / PR_TIPO_DE_PRIMA (fmt:L10569-L10589)
- Nota del clasificador: Sucursal y compañía vienen de parámetros de forma: deben ser parámetro configurable.

### RN-NEW-09 (directa, calculo, F2)
- Descripción: POST-QUERY de VSN: con períodos mayores a cero, el valor mensual avisado y constituido es el valor total dividido por VSN_PRDOS. Guarda además los valores previos en AMS.SVE_VSN_*.
- Regla: IF :VSN_PRDOS > 0 THEN :VSN.DRV_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO/:VSN_PRDOS; :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO/:VSN_PRDOS; END IF; :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO; :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: POST-QUERY (VSN) (fmt:L6824-L6840)
- Nota del clasificador: Valor mensual avisado y constituido = total / VSN_PRDOS cuando períodos > 0.

### RN-NEW-10 (directa, calculo, F2)
- Descripción: POST-QUERY de VSN: para conceptos de recuperación (VPR_TPO_VLOR = 'R') el valor constituido mostrado es el total sin dividir por períodos.
- Regla: IF :VPR_TPO_VLOR = 'R' THEN :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO; END IF;
- Mensaje: -
- Tablas: VLRES_SNSTROS, VLRES_PRDCTO
- Origen: POST-QUERY (VSN) (fmt:L6824-L6840)
- Nota del clasificador: Para conceptos 'R' el constituido mostrado es el total sin dividir.

### RN-NEW-11 (directa, integracion, F2)
- Descripción: POST-QUERY de VSN invoca BUSCAR_ASEGURADO (documentada en F10) para completar DRV_ASGRDO. PR_DESCRIBE_CONCEPTO está comentada.
- Regla: BUSCAR_ASEGURADO; --PR_DESCRIBE_CONCEPTO;
- Mensaje: -
- Tablas: -
- Origen: POST-QUERY (VSN) (fmt:L6824-L6840)
- Nota del clasificador: BUSCAR_ASEGURADO completa el asegurado (documentada en F10); confianza media.

### RN-NEW-12 (directa, integracion, F2)
- Descripción: POST-QUERY de ARR_RET y ARR_VIG resuelve el nombre del arrendatario con PK_TERCEROS.F_NOMBRES(numero, tipo). Código de PK_TERCEROS no visible.
- Regla: :ARR_RET.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RRN_PRS_NMRO_IDNTFCCION,:RRN_PRS_TPO_IDNTFCCION); :ARR_VIG.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RVN_PRS_NMRO_IDNTFCCION,:RVN_PRS_TPO_IDNTFCCION);
- Mensaje: -
- Tablas: -
- Origen: POST-QUERY (ARR_RET) | POST-QUERY (ARR_VIG) (fmt:L1896-L1901; fmt:L1967-L1972)
- Nota del clasificador: Nombre del arrendatario con PK_TERCEROS.F_NOMBRES (retirados y vigentes).

### RN-NEW-13 (directa, calculo, F2)
- Descripción: PRE-QUERY de SNA recalcula los sumarios DVA.SUM_SNA_VLOR_AVSDO y SUM_SNA_VLOR_CNSTTDO como suma de AVSOS_SNSTROS por solicitud y fecha de mora; si algún criterio de SNA está lleno advierte que los sumarios no son exactos en consultas restringidas (message, no bloquea).
- Regla: SELECT sum(SNA_VLOR_AVSDO), sum(SNA_VLOR_CNSTTDO) FROM AVSOS_SNSTROS WHERE SNA_FCHA_SNSTRO = :DVA.DVA_FCHA_MRA AND SNA_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
- Mensaje: Warning: Summary data not accurate on restricted queries
- Tablas: AVSOS_SNSTROS
- Origen: PRE-QUERY (SNA) / CGSD$GET_SUM_ON_QUERY (fmt:L4205-L4288)
- Nota del clasificador: Sumarios de avisado y constituido por solicitud y fecha de mora; la advertencia de consultas restringidas es de pantalla y no se replica.

### RN-NEW-14 (directa, integracion, F3)
- Descripción: Con solicitud válida y arrendatario hallado, se llama IBUSCA_POLIZA para resolver póliza, clase, ramo y póliza SIMON. Si P_VALIDA ya es FALSE no se ejecutan los pasos de arrendatario ni póliza.
- Regla: IF P_VALIDA THEN IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION1,P_NMRO_IDNTFCCION1,P_NMBRE1,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON)
- Mensaje: -
- Tablas: PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Resolución de póliza, clase, ramo y póliza SIMON con IBUSCA_POLIZA.

### RN-NEW-16 (adaptada, calculo, F3)
- Descripción: Si IBUSCA_POLIZA resolvió, FU_VALIDA_SOLICITUD asigna PRS_* con la persona de la póliza y la póliza, clase y ramo a DVA_* y SNA_*.
- Regla: Los datos de la persona de la póliza y de póliza, clase y ramo resueltos se devuelven como salida y se usan para el aviso (SNA_*).
- Mensaje: -
- Tablas: PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Asignación entre ítems de pantalla pasa a valores calculados por el paquete.

### RN-NEW-17 (adaptada, calculo, F3)
- Descripción: Si IBUSCA_POLIZA no resolvió, la póliza se obtiene de SLCTDES_ESTDIOS por la solicitud, con la clase de póliza y el ramo de la configuración (CNF_CLASE_POLIZA y CNF_RAMO; la forma los tenía embebidos como '00' y '12') y la persona de ARRNDTRIOS (nombre vía PK_TERCEROS.F_NOMBRES); asigna DVA_* y SNA_*. Sin fila: error bloqueante; otro error: error bloqueante con SQLERRM.
- Regla: Misma regla, con la clase de póliza y el ramo leídos de la configuración del paquete (CNF_CLASE_POLIZA, hoy '00'; CNF_RAMO, hoy '12') y no escritos en el cuerpo.
- Mensaje: El arrendatario no existe. | Error obteniendo el arrendatario <sqlerrm>
- Tablas: ARRNDTRIOS, SLCTDES_ESTDIOS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: DA-14: constantes embebidas pasan a configuración. Valores actuales: clase '00' y ramo '12'.

### RN-NEW-18 (adaptada, integracion, F3)
- Descripción: FU_VALIDA_SOLICITUD retorna P_VALIDA; WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD cuenta DTLLE_DCMNTOS_SNSTRO de la solicitud y, si hay filas, informa que el contrato ya fue revisado y aprobado (tipo 'I', no bloquea).
- Regla: Si existen filas en DTLLE_DCMNTOS_SNSTRO para la solicitud, el resultado incluye la advertencia 'El contrato ya fue revisado y aprobado'; la operación continúa.
- Mensaje: El contrato ya fue revisado y aprobado.. 
- Tablas: DTLLE_DCMNTOS_SNSTRO
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) (fmt:L2253-L2376)
- Nota del clasificador: Mensaje informativo 'I' pasa a advertencia.

### RN-NEW-21 (adaptada, estado, F4)
- Descripción: Al pasar de DRV_FCHA_AVISO, si existe un siniestro de la solicitud en estado objetado ('09') con pago objetado ('03'), se informa la fecha de aviso máxima. Mensaje 'I', no bloquea.
- Regla: Si existe aviso de la solicitud con estado '09' y pago '03', el resultado incluye advertencia con la fecha de aviso máxima; continúa.
- Mensaje: Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso  <fecha>
- Tablas: AVSOS_SNSTROS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Mensaje informativo 'I'.

### RN-NEW-22 (directa, calculo, F4)
- Descripción: Fecha de pago y período (pagos anticipados, GGM 13/03/2012): SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(póliza, clase, ramo, OUT PRDO) y SNA_PRDO := PRDO. Una excepción de la función se informa y aborta (tipo 'e', raise TRUE). La versión anterior FU_BUSCAR_FCHA_PGO está comentada.
- Regla: :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); :SNA_PRDO := PRDO; EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(...,'e',true)
- Mensaje: Error en la  consulta de la fecha de pago.<sqlerrm>
- Tablas: -
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Fecha de pago y período con FUN_FCHA_PAGO (pagos anticipados); error aborta. Misma función que R-G1-015.

### RN-NEW-25 (directa, calculo, F4)
- Descripción: Al validar SNA_FCHA_AVSO, si SNA_NMRO_PLZA es nulo se toman póliza, clase y ramo de SLCTDES_ESTDIOS por la solicitud y se copian a DVA_*; sin fila se informa que la solicitud no existe (tipo 'E', FALSE, no bloquea).
- Regla: IF :SNA_NMRO_PLZA IS NULL THEN SELECT SES_NMRO_PLZA, SES_CLSE_PLZA, SES_RAM_CDGO INTO :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO FROM SLCTDES_ESTDIOS WHERE SES_NMRO = :DVA_NMRO_SLCTUD; WHEN NO_DATA_FOUND
- Mensaje: La solicitud digitada no existe.
- Tablas: SLCTDES_ESTDIOS
- Origen: WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO) (fmt:L4578-L4614)
- Nota del clasificador: Si falta póliza se toma de SLCTDES_ESTDIOS; sin fila la solicitud no existe (mensaje 'E' con FALSE: hallazgo de no bloqueo, decisión de la persona).

### RN-NEW-27 (directa, calculo, F4)
- Descripción: Reconciliación de póliza tras cesión (SPPC 19/01/2008): si la póliza de RSGOS_VGNTES por solicitud difiere de DVA_NMRO_PLZA se reemplazan DVA_NMRO_PLZA y SNA_NMRO_PLZA por la de RSGOS_VGNTES. El SELECT INTO sin filtro adicional puede producir TOO_MANY_ROWS (no controlado). Sin fila no hace nada.
- Regla: SELECT RVI_NMRO_PLZA INTO V_POLIZA FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD; IF V_POLIZA != :DVA_NMRO_PLZA THEN :DVA_NMRO_PLZA := V_POLIZA; :SNA_NMRO_PLZA := V_POLIZA;
- Mensaje: -
- Tablas: RSGOS_VGNTES
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Reconciliación de póliza tras cesión (SPPC 2008): usa la de RSGOS_VGNTES. Riesgo TOO_MANY_ROWS no controlado.

### RN-NEW-28 (directa, calculo, F4)
- Descripción: Se obtiene SNA_POLIZA_SIMON desde PLZAS por el número de póliza resuelto (V_POLIZA); sin fila no hace nada.
- Regla: SELECT POL_POLIZA_SIMON INTO :SNA_POLIZA_SIMON FROM PLZAS WHERE POL_NMRO_PLZA = V_POLIZA
- Mensaje: -
- Tablas: PLZAS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: SNA_POLIZA_SIMON desde PLZAS por póliza resuelta.

### RN-NEW-30 (adaptada, calculo, F4)
- Descripción: PRE-TEXT-ITEM de DVA_FCHA_MRA guarda el valor previo de la fecha de mora en ANT_FCHA_MRA, usado después para detectar cambio de fecha.
- Regla: La fecha de mora anterior (ANT_FCHA_MRA) es la almacenada en DDAS_VGNTES_ARRNDMNTOS antes de la modificación; se usa para detectar cambio de fecha.
- Mensaje: -
- Tablas: -
- Origen: PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2662-L2664)
- Nota del clasificador: Estado de pantalla pasa a valor leído de BD.

### RN-NEW-53 (adaptada, integracion, F6)
- Descripción: Al entrar al bloque DRC se carga la dirección de estudio (DI_TPO_DRCCION = 'E') de la solicitud; si no existe, informa con tipo E y FALSE.
- Regla: Si no se informa dirección del inmueble, se consulta DIRECCIONES con tipo 'E' (estudio) de la solicitud; si no existe se devuelve la advertencia 'No se encontró dirección de estudio'.
- Mensaje: No se encontró dirección de estudio
- Tablas: DIRECCIONES
- Origen: WHEN-NEW-BLOCK-INSTANCE (DRC) (fmt:L8470)
- Nota del clasificador: Precarga de pantalla (DRC) que pasa a valor por defecto de la API; confianza media.

### RN-NEW-65 (adaptada, estado, F10)
- Descripción: Solicitud estudiada pero no ingresada al seguro: se marca GLOBAL.DIRECCION = 'S' (exige capturar la dirección del inmueble en el bloque DRC), se informa y se asignan póliza, clase y ramo desde SLCTDES_ESTDIOS (SES_*) a DVA y SNA. Se abre la ventana PAGE_2 y la vista cg$page_5 y se navega a DRC.DIRECCION. En PR_BUSCAR_RSGOS_VGNTES_DIF_MRA la variante de BUSCA_ESTUDIO no abre PAGE_2 ni asigna GLOBAL.DIRECCION.
- Regla: Solicitud estudiada y no ingresada al seguro: tomar póliza, clase y ramo de SLCTDES_ESTDIOS, exigir la dirección del inmueble como parámetro obligatorio y agregar la advertencia 'La Solicitud No esta en el Seguro, pero fue Estudiada'.
- Mensaje: La Solicitud No esta en el Seguro, pero fue Estudiada
- Tablas: SLCTDES_ESTDIOS
- Origen: BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10092-L10104)
- Nota del clasificador: GLOBAL.DIRECCION y apertura de PAGE_2/DRC son pantalla. La variante DIF_MRA no abre PAGE_2 ni asigna DIRECCION.

### RN-NEW-80 (directa, calculo, F10)
- Descripción: Número de períodos (TRAER_PERIODOS): meses de 30 días entre la mora y el último día del período contable vigente (PKG_SINIESTROS.FUN_CONSULTA_PERIODO(póliza, clase, ramo), formato MMYYYY): DIAS = FU_RESTA_MES30(último día del período, mora, MENSAJE) y PERIODOS = ROUND(DIAS / 30), entero. Si no hay período devuelve 0. Si FU_RESTA_MES30 devuelve MENSAJE no nulo devuelve 0. CORRECCIÓN (H-11): además devuelve el período contable consultado (MMYYYY) como salida V_PRDO, que la forma nunca asignaba; lo usa R-G4-050.
- Regla: PERIODO_ACTUAL := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); V_PRDO := PERIODO_ACTUAL; FECHA_FINAL := LAST_DAY(TO_DATE('01'||PERIODO_ACTUAL,'DDMMYYYY')); DIAS := FU_RESTA_MES30(FECHA_FINAL,MORA,MENSAJE); PERIODOS := ROUND(DIAS/30)
- Mensaje: -
- Tablas: -
- Origen: TRAER_PERIODOS (fmt:L12865-L12880)
- Nota del clasificador: DA-11 y DA-17 (H-11): el redondeo a entero queda explícito (la forma lo hacía al asignar a NUMBER(4)) y se asigna el período contable en la salida V_PRDO.

### RN-NEW-81 (directa, validacion_campo, F10)
- Descripción: Si falla la consulta del período contable en TRAER_PERIODOS se informa error con el texto de SQLERRM y se aborta.
- Regla: EXCEPTION WHEN OTHERS THEN PERIODO_ACTUAL := NULL; MOSTRAR_MENSAJE('Error en la consulta del periodo..'||sqlerrm,'E',TRUE)
- Mensaje: Error en la consulta del periodo..
- Tablas: -
- Origen: TRAER_PERIODOS (fmt:L12866-L12871)
- Nota del clasificador: Error al consultar el período contable es bloqueante.

## Código fuente de la forma citado por las reglas

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10624-L10816 | FU_VALIDA_SOLICITUD
FUNCTION FU_VALIDA_SOLICITUD RETURN BOOLEAN IS
BEGIN
  DECLARE
    P_TPO_IDNTFCCION   VARCHAR2(2);
    P                  PLZAS.POL_NMRO_PLZA%TYPE;
    P_NMRO_IDNTFCCION  NUMBER(12);
    P_NMBRE            VARCHAR(100);
    P_RESUL            BOOLEAN;
    P_TPO_IDNTFCCION1  VARCHAR2(2);
    P_NMRO_IDNTFCCION1 NUMBER(12);
    P_NMBRE1           VARCHAR(100);
    P_VALIDA           BOOLEAN;
    x                  DATE;
    Y                  NUMBER(10);
    P_NMRO_PLZA        NUMBER(10);
    P_CLSE_PLZA        VARCHAR2(2);
    P_RAM_CDGO         VARCHAR2(2);
   -- TIPO               PLZAS.POL_TPOPLZA%TYPE;
    ESTADO             PLZAS.POL_ESTADO_PLZA%TYPE;
    SALDO              CRTFCDOS.CER_VLOR_SLDO%TYPE;
    FECHA_MORA         DATE;
    SIN                NUMBER;
    V_PAGO             VARCHAR2(1);
    V_POLIZA_SIMON     NUMBER;
    V_POL_FCHA_HSTA_ACTUAL DATE;
  
    CURSOR C_DDAS_VGNTES IS
      SELECT DVA_FCHA_DSCPCION, DVA_FCHA_MRA
        FROM DDAS_VGNTES_ARRNDMNTOS, AMPROS_SNSTROS
       WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_ESTDO = '01' AND
             DVA_NMRO_SLCTUD = AMS_NMRO_ITEM(+) AND
             DVA_FCHA_MRA = AMS_FCHA_MRA(+) AND AMS_CDGO_AMPRO(+) = '01';
  BEGIN
    P_VALIDA := TRUE;
    BEGIN
      OPEN C_DDAS_VGNTES;
      FETCH C_DDAS_VGNTES
        INTO x, fecha_mora;
      IF C_DDAS_VGNTES%FOUND THEN
        BEGIN
          SELECT SNA_NMRO_SNSTRO
            INTO SIN
            FROM AVSOS_SNSTROS
           WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND
                 SNA_FCHA_SNSTRO = FECHA_MORA;
          P_VALIDA := FALSE;
          MOSTRAR_MENSAJE('Ya existe un Siniestro Vigente para la Solicitud'||' FECHA MORA: '|| FECHA_MORA,
                          'E',
                          FALSE);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            DELETE DDAS_VGNTES_ARRNDMNTOS
             WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND
                   DVA_FCHA_MRA = FECHA_MORA;
        END;
      ELSE
        --       message('No encontro siniestro');
        NULL;
      END IF;
      CLOSE C_DDAS_VGNTES;
    END;
    BEGIN
      IF P_VALIDA THEN
        IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD,
                            P_TPO_IDNTFCCION,
                            P_NMRO_IDNTFCCION,
                            P_NMBRE,
                            P_RESUL);
        IF P_RESUL THEN
          :PRS_TPO_IDNTFCCION1  := P_TPO_IDNTFCCION;
          :PRS_NMRO_IDNTFCCION1 := P_NMRO_IDNTFCCION;
          :PRS_NMBRE1           := P_NMBRE;
        ELSE
          :PRS_TPO_IDNTFCCION1  := null;
          :PRS_NMRO_IDNTFCCION1 := null;
          :PRS_NMBRE1           := null;
          P_VALIDA              := FALSE;
          --     :GLOBAL.DIRECCION:= 'S';
          MOSTRAR_MENSAJE('La Solicitud no ha sido Estudiada ', 'E', FALSE);
        END IF;
      END IF;
    END;
    BEGIN
      IF P_VALIDA THEN
        IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,
                      P_TPO_IDNTFCCION1,
                      P_NMRO_IDNTFCCION1,
                      P_NMBRE1,
                      P_RESUL,
                      P_NMRO_PLZA,
                      P_CLSE_PLZA,
                      P_RAM_CDGO,
                      V_POLIZA_SIMON);
        IF P_RESUL THEN
          BEGIN
            SELECT POL_NMRO_PLZA, POL_TPOPLZA,  POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL,  POL_FCHA_HSTA_ACTUAL, POL_POLIZA_SIMON
              INTO P            , :TIPO_POLIZA, ESTADO         , :VIGENCIA_FINAL     , :DVA.VIGENCIA_INICIAL, V_POL_FCHA_HSTA_ACTUAL, :SNA.SNA_POLIZA_SIMON
              FROM PLZAS
             WHERE POL_NMRO_PLZA = P_NMRO_PLZA AND
                   POL_CDGO_CLSE = P_CLSE_PLZA AND
                   POL_RAM_CDGO = P_RAM_CDGO AND
                   POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                   POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA;
            IF :TIPO_POLIZA = 'I' THEN
              IF ESTADO NOT IN ('V','P') THEN
                --MOSTRAR_MENSAJE('La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.','E',TRUE);
                null;
              ELSIF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN
              	MOSTRAR_MENSAJE('La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.','E',TRUE);
              
              END IF;
   
              -- VERIFICAR SALDO DE LA POLIZA INDIVIDUAL
              /*BEGIN
                SELECT SUM(CER_VLOR_SLDO)
                  INTO SALDO
                  FROM CRTFCDOS
                 WHERE CER_NMRO_PLZA = P_NMRO_PLZA AND
                       CER_CLSE_PLZA = P_CLSE_PLZA AND
                       CER_RAM_CDGO = P_RAM_CDGO;
                IF NVL(SALDO, 0) > 0 THEN
                  MOSTRAR_MENSAJE('No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas. El saldo es ' ||to_char(saldo),'E',TRUE);
                END IF;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE);
              END;*/
              
              IF :SNA_POLIZA_SIMON IS NULL THEN
              	NULL;
              ELSE
	              BEGIN
	                V_PAGO := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(:SNA_POLIZA_SIMON);
	                IF V_PAGO = 'N' THEN
	              	  MOSTRAR_MENSAJE('No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas. ','E',TRUE);
	              	END IF;
	              EXCEPTION
	                WHEN OTHERS THEN  	
	              	  MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE);
	              END;
              END IF;
              
              
            END IF;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal','E',TRUE);
          END;
        END IF;
        IF P_RESUL THEN
          :PRS_TPO_IDNTFCCION  := P_TPO_IDNTFCCION1;
          :PRS_NMRO_IDNTFCCION := P_NMRO_IDNTFCCION1;
          :PRS_NMBRE           := P_NMBRE1;
          :DVA_NMRO_PLZA       := P_NMRO_PLZA;
          :DVA_CLSE_PLZA       := P_CLSE_PLZA;
          :DVA.DVA_RAM_CDGO    := P_RAM_CDGO;
          :SNA_NMRO_PLZA       := P_NMRO_PLZA;
          :SNA_CLSE_PLZA       := P_CLSE_PLZA;
          :SNA_RAM_CDGO        := P_RAM_CDGO;
        ELSE
          BEGIN
            SELECT ARR_NMRO_IDNTFCCION,
                   ARR_TPO_IDNTFCCION,
                   PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION)PRS_NMBRE,
                   SES_NMRO_PLZA,
                   '00',
                   '12'
              INTO :PRS_NMRO_IDNTFCCION,
                   :PRS_TPO_IDNTFCCION,
                   :PRS_NMBRE,
                   :DVA_NMRO_PLZA,
                   :DVA_CLSE_PLZA,
                   :DVA.DVA_RAM_CDGO
              FROM ARRNDTRIOS,SLCTDES_ESTDIOS
             WHERE ARR_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND
                   ARR_NMRO_SLCTUD = SES_NMRO;
            :SNA_NMRO_PLZA := :DVA_NMRO_PLZA;
            :SNA_CLSE_PLZA := :DVA.DVA_CLSE_PLZA;
            :SNA_RAM_CDGO  := :DVA.DVA_RAM_CDGO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('El arrendatario no existe.', 'E', TRUE);
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error obteniendo el arrendatario ' ||sqlerrm,'E',TRUE);
          END;
        END IF;
      END IF;
    END;
    RETURN(P_VALIDA);
  END;
  RETURN NULL;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2253-L2376 | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
DECLARE
	EXISTE  NUMBER;
  l_paso  VARCHAR2(4000);
  l_prog  VARCHAR2(500);
  l_obsr  VARCHAR2(4000);
  l_linea NUMBER;
  l_vig   NUMBER;
  l_exc   EXCEPTION;
	
  -- uriel garcia 28042010. genera alerta cuando la solicitud tiene limite especial
--	v_ValorLimite number :=pkg_analisis.fun_ValorLmteSlctud (:dva.dva_nmro_slctud,'I');
  BEGIN
	:POLIZA_DESEMPLEO := NULL;
	:PRDO_CARENCIA    := NULL;	
	:MARCA_POLIZA     := NULL;
	
	----------------> MANTIS 50163 <----------------
	PR_CONSULTA_RSGOS_SGMNTO;
	-------------------------------------------------  	
  l_prog := 'DVA_NMRO_SLCTUD-WHENVALIDATE';  	
  IF NOT FU_VALIDA_SOLICITUD THEN
    MOSTRAR_MENSAJE('La Solicitud Es Invalida ','E',TRUE);
  END IF ;

  SELECT COUNT(8)
    INTO EXISTE
    FROM DTLLE_DCMNTOS_SNSTRO
   WHERE DDS_NMRO_ITEM = :DVA_NMRO_SLCTUD;
  IF NVL(EXISTE,0) > 0 THEN  
 	  MOSTRAR_MENSAJE('El contrato ya fue revisado y aprobado.. ','I',FALSE);
  END IF;
  
  -- POLIZA DE DESEMPLEO 29/01/2018  GGM
  IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(:DVA_NMRO_SLCTUD) = 'S' THEN
    :POLIZA_DESEMPLEO := 'SI';
    :MARCA_POLIZA := 'D';
  	MOSTRAR_MENSAJE('LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO','I',FALSE);
  END IF;
  
  IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(:DVA_NMRO_SLCTUD) = 'S' THEN
    :PRDO_CARENCIA := 'SI';
  	MOSTRAR_MENSAJE('LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA','I',FALSE);
  END IF;
  
  
-- uriel garcia 28042010. genera alerta cuando la solicitud tiene limite especial
/*if v_ValorLimite not in (0,-1) then
   MOSTRAR_MENSAJE
   ('La Solicitud Tiene Limite Especial de Indemnizacion de: '||rpad(v_valorlimite,3,' ')||'Meses','I',FALSE);
end if;*/
-- 23788_SAI_marca_desempleo MABO 21/03/2019
  --INICIO 
  -- 23788_SAI_marca_desempleo MABO 21/03/2019
  --INICIO
  DECLARE
  V_TPO_IDNTFCCION VARCHAR2(3); 
  V_NMRO_IDNTFCCION NUMBER; 
  V_MNRO_PLZA_SMON    NUMBER;
  V_FCHA_INCIO_VGNCIA DATE;
  V_FCHA_FNAL_VGNCIA  DATE;
  V_ESTDO_PLZA_SMON   VARCHAR2(50);
  V_ESTDO_CRNCIA      VARCHAR2(50);
  V_ESTDO_VGNTE       VARCHAR2(50);
  V_MNSJE             VARCHAR2(50);
 -- 23788_SAI_marca_desempleo MABO 21/03/2019
 -- FINAL
  BEGIN
  	BEGIN
  	  :DVA.POLDESEMPLEO := NULL;
  	  select arr.arr_tpo_idntfccion,arr.arr_nmro_idntfccion 
           into  V_TPO_IDNTFCCION,V_NMRO_IDNTFCCION  
      from arrndtrios arr
      where arr.arr_nmro_slctud  = :DVA.DVA_nmro_SLCTUD
      and arr.arr_tpo_arrndtrio in ('P');
  	
  	EXCEPTION WHEN NO_DATA_FOUND THEN
  	  BEGIN
  		   select arr.arr_tpo_idntfccion,arr.arr_nmro_idntfccion 
           into  V_TPO_IDNTFCCION,V_NMRO_IDNTFCCION  
           from arrndtrios arr
          where arr.arr_nmro_slctud  = :DVA.DVA_nmro_SLCTUD
            and arr.arr_tpo_arrndtrio in ('I');
      EXCEPTION WHEN OTHERS THEN
  		  V_TPO_IDNTFCCION := NULL;
  		  V_NMRO_IDNTFCCION := NULL;
  	  END;
  	END;
  	
  	IF V_TPO_IDNTFCCION IS NOT NULL THEN
  		 
  	  BEGIN
  		   V_ESTDO_VGNTE := 'N';
  		   PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo(3, ---P_CMPNIA            
                         33,-- P_SCCION
                         506,--P_RMO
                         V_TPO_IDNTFCCION ,
                         V_NMRO_IDNTFCCION,
                         :DVA.DVA_nmro_SLCTUD,
                         V_MNRO_PLZA_SMON,
                         V_FCHA_INCIO_VGNCIA,
                         V_FCHA_FNAL_VGNCIA,
                         V_ESTDO_PLZA_SMON,
                         V_ESTDO_CRNCIA,
                         V_ESTDO_VGNTE,
                         V_MNSJE);   

        :DVA.POLDESEMPLEO := V_ESTDO_VGNTE; 
         
      EXCEPTION WHEN OTHERS THEN
  		  :DVA.POLDESEMPLEO := 'N';
  	  END;
  	ELSE
  		:DVA.POLDESEMPLEO := 'N';
    END IF;
  END;
  -- 23788_SAI_marca_desempleo MABO 21/03/2019
  --FINAL

exception
  when others then
    mostrar_mensaje('Error en dva_nmro_slctud  '||sqlerrm,'e',true);  	
end;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2432-L2626 | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
		  	
	DECLARE
		V_POLIZA	        NUMBER;
		FECHA             DATE;
		V_PROVISORIA      VARCHAR2(1);
	  V_TERMOK          VARCHAR2(1);
	  V_ANUPOL          VARCHAR2(1);
		
	BEGIN
		BEGIN
	
	   IF :DRV_FCHA_AVISO IS NOT NULL THEN 
	     BEGIN
	        DECLARE 
	        DIAS NUMBER(2);
	        FECHA   DATE;
	        MENSAJE VARCHAR2(50); 
	        PRDO    VARCHAR2(6);  
	    
	        BEGIN
	        	  BEGIN
	        	    SELECT MAX(SNA_FCHA_AVSO)
	        	      INTO FECHA
	        	      FROM AVSOS_SNSTROS
	        	     WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
	        	       AND SNA_ESTDO_SNSTRO = '09'
	        	       AND SNA_ESTDO_PGO = '03';
	        	    IF FECHA IS NOT NULL THEN
	        	  	  MOSTRAR_MENSAJE('Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso  '||fecha,'I',FALSE);
	        	    END IF; 	   
	        	  EXCEPTION
	        	    WHEN NO_DATA_FOUND THEN
	        	      NULL;
	        	  END;
	            -- GGM. 13/03/2012 PAGOS ANTICIPADOS
	            --:SNA_FCHA_PGO :=  FU_BUSCAR_FCHA_PGO(:DRV_FCHA_AVISO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO ,MENSAJE,PRDO );
	            BEGIN
	              :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
	            EXCEPTION
	   	          WHEN OTHERS THEN
	   	            MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
	            END;
	            :SNA_PRDO := PRDO;
	
	           IF :GLOBAL.ADICIONALES = 'N' THEN
	            :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO);  --:SNA_FCHA_PGO);  -- PARA SUBSANACIONES 11/03/2014  GGM.
	            :DVA_FCHA_DSDE := :DVA_FCHA_HSTA -31;
	            FECHA := :DVA_FCHA_DSDE ;
	            DIAS  :=  TO_NUMBER(TO_CHAR(FECHA,'dd'));
	            :DVA_FCHA_DSDE := FECHA-DIAS+1;
	            IF :DVA_FCHA_MRA IS NULL THEN 
	              :DVA_FCHA_MRA  := :DVA_FCHA_DSDE; 
	            END IF;
	           ELSE
	              :DVA_FCHA_MRA := :DRV_FCHA_AVISO;
	              GO_BLOCK('SNA');
		            FIRST_RECORD;
	              :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
	  	          GO_BLOCK('AMS');
	              GO_ITEM('AMS_CDGO_AMPRO');
	           END IF;
	           IF :SNA_FCHA_PGO IS NULL THEN
	               :DRV_FCHA_AVISO := NULL;
	               :DVA_FCHA_MRA := NULL;
	               :SNA_FCHA_PGO := NULL;
		             :SNA_PRDO := NULL;
	               MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'E',TRUE);
	            END IF;
	         END;
	   END;
	END IF;
	   IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N'  THEN
	
	      PR_BUSCAR_RSGOS_VGNTES;
	
	      --TRAER_ULTIMO_AUMENTO;
	
	      -- se debe incluir validación para la cesión porque cuando se presentaba y la fecha de mora era menor a la fecha de la
	      -- novedad se iba la histórico y traía todos los valores incluyendo la póliza que estaba antes de la cesión. SPPC. 19/01/2008.
	      BEGIN
	   	    SELECT RVI_NMRO_PLZA 
	   	      INTO V_POLIZA
	   	      FROM RSGOS_VGNTES
	   	     WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD;
	   	     IF V_POLIZA != :DVA_NMRO_PLZA THEN
	   	     	  :DVA_NMRO_PLZA := V_POLIZA;
	   	     	  :SNA_NMRO_PLZA := V_POLIZA;
	   	     END IF;
	      EXCEPTION
	      	WHEN NO_DATA_FOUND THEN
	      	  NULL;
	      END;
	      
	      BEGIN
	   	    SELECT POL_POLIZA_SIMON 
	   	      INTO :SNA_POLIZA_SIMON
	   	      FROM PLZAS
	   	     WHERE POL_NMRO_PLZA = V_POLIZA;
	   	    
	   	    IF :SNA_POLIZA_SIMON IS NOT NULL THEN
	       	  V_PROVISORIA := F_POLIZA_PROVISORIA(3,37,486,:SNA_POLIZA_SIMON ,V_TERMOK,V_ANUPOL);
	       	  IF V_PROVISORIA = 'S' THEN
	       	    MOSTRAR_MENSAJE('La Póliza esta provisoria no puede ingresar el siniestro. Verifique con Emisión ','E',TRUE);
	       	  END IF;
	       	  IF V_ANUPOL = 'S' THEN
	       	  	MOSTRAR_MENSAJE('La Póliza esta Anulada no puede ingresar el siniestro. Verifique con Emisión ','E',TRUE);
	       	  END IF;
	       	END IF;
	      EXCEPTION
	      	WHEN NO_DATA_FOUND THEN
	      	  NULL;
	   	  END;
	
	      NEXT_ITEM;
	     ELSE
	       NEXT_ITEM;
	     END IF;
	  END;
	  
	  IF :TIPO_POLIZA = 'I' THEN
	  --	MOSTRAR_MENSAJE('DATOS  '||:VIGENCIA_FINAL||' '||:DVA_FCHA_DSDE||' '||:DVA_FCHA_HSTA||' '||:DRV_FCHA_AVISO||' '||:SNA_PRDO,'I',FALSE);
	  	-- Se ingresa validación de la fecha hasta de la póliza individual según ajuste de pagos anticipados GGM. 05/12/2012
	    IF TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') = TO_CHAR(:VIGENCIA_FINAL,'MMYYYY')  THEN
	       MOSTRAR_MENSAJE('La fecha de terminación de la vigencia de la póliza es : '||:VIGENCIA_FINAL,'E',TRUE);
	    ELSE
	    	IF TRUNC(:DVA_FCHA_HSTA) < TRUNC(:VIGENCIA_FINAL)  THEN
	    		MOSTRAR_MENSAJE('La fecha de terminación de la vigencia de la póliza es : '||:VIGENCIA_FINAL,'E',TRUE);
	      END IF;
	    END IF;  
	  END IF;							
	END;
	
	BEGIN
	   IF :DRV_FCHA_AVISO IS NOT NULL THEN 
	   BEGIN
	        DECLARE 
	        DIAS NUMBER(2);
	        FECHA   DATE;
	        MENSAJE VARCHAR2(50); 
	        PRDO    VARCHAR2(6);
	    
	         BEGIN
	           IF :GLOBAL.ADICIONALES = 'N' THEN
	            :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO);
	            :DVA_FCHA_DSDE := :DVA_FCHA_HSTA -31;
	            FECHA := :DVA_FCHA_DSDE ;
	            DIAS  :=  TO_NUMBER(TO_CHAR(FECHA,'dd'));
	            :DVA_FCHA_DSDE := FECHA-DIAS+1;
	            IF :DVA_FCHA_MRA IS NULL THEN 
	               :DVA_FCHA_MRA  := :DVA_FCHA_DSDE; 
	            END IF;
	           ELSE
	              :DVA_FCHA_MRA := :DRV_FCHA_AVISO;
	              GO_BLOCK('SNA');
		            FIRST_RECORD;
	              :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
	  	          GO_BLOCK('AMS');
	              GO_ITEM('AMS_CDGO_AMPRO');
	           END IF;
	           -- GGM. 13/03/2012 PAGOS ANTICIPADOS
	            --:SNA_FCHA_PGO :=  FU_BUSCAR_FCHA_PGO(:DRV_FCHA_AVISO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO ,MENSAJE,PRDO );
	            BEGIN
	              :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
	            EXCEPTION
	   	          WHEN OTHERS THEN
	   	            MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
	            END;
	            :SNA_PRDO := PRDO;
	            IF :SNA_FCHA_PGO IS NULL THEN
	               :DRV_FCHA_AVISO := NULL;
	               :DVA_FCHA_MRA := NULL;
	               :SNA_FCHA_PGO := NULL;
		             :SNA_PRDO := NULL;
	               MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'E',TRUE);
	            END IF;
	         END;
	   END;
	END IF;
	   IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N'  THEN
	  
	      PR_BUSCAR_RSGOS_VGNTES; 
	      
	  -- se quita provisional porque esta la consulta demorada GGM. 09/10/2014
	    --  TRAER_ULTIMO_AUMENTO;
	     
	      NEXT_ITEM;
	   ELSE
	      NEXT_ITEM;
	   END IF;
	END;	
		 	

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L1181-L1201 | WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS)
DECLARE
 ITEM NUMBER(10);
BEGIN
 SELECT RVI_NMRO_ITEM INTO ITEM
  FROM RSGOS_VGNTES
 WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD
   AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA
   AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA
   AND RVI_RAM_CDGO  = :SNA_RAM_CDGO;
 IF ITEM IS NOT NULL THEN
  SHOW_WINDOW('WINDOW1'); 
  GO_BLOCK('ARR_VIG');
  EXECUTE_QUERY;
 END IF;
EXCEPTION
WHEN NO_DATA_FOUND THEN
  SHOW_WINDOW('WINDOW2');
  GO_BLOCK('ARR_RET');    
  EXECUTE_QUERY;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L1896-L1901 | POST-QUERY (ARR_RET)
/*TRAER EL NOMBRE DE LA PERSONA*/
:ARR_RET.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RRN_PRS_NMRO_IDNTFCCION,:RRN_PRS_TPO_IDNTFCCION);

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L1967-L1972 | POST-QUERY (ARR_VIG)
/*TRAER EL NOMBRE DE LA PERSONA*/
:ARR_VIG.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RVN_PRS_NMRO_IDNTFCCION,:RVN_PRS_TPO_IDNTFCCION);

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2174-L2214 | POST-QUERY (DVA)
BEGIN
   DECLARE 
   P_TPO_IDNTFCCION  VARCHAR2(2);
   P_NMRO_IDNTFCCION NUMBER(12);
   P_NMBRE           VARCHAR(100);
   P_RESUL           BOOLEAN;
   P_NMRO_PLZA       NUMBER(10);
   P_CLSE_PLZA       VARCHAR2(2);
   P_RAM_CDGO        VARCHAR2(2);
   V_POLIZA_SIMON    NUMBER;
   
   BEGIN
   		----------------> MANTIS 50163 <----------------
   	PR_CONSULTA_RSGOS_SGMNTO;
	   -------------------------------------------------
      --TRAER_ULTIMO_AUMENTO;
      IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION,P_NMRO_IDNTFCCION,P_NMBRE,P_RESUL);
      IF P_RESUL THEN 
         :PRS_TPO_IDNTFCCION1   :=  P_TPO_IDNTFCCION;
         :PRS_NMRO_IDNTFCCION1  :=  P_NMRO_IDNTFCCION;
         :PRS_NMBRE1            :=  P_NMBRE;
         IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION,P_NMRO_IDNTFCCION,P_NMBRE,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON);
            IF P_RESUL THEN 
               :PRS_TPO_IDNTFCCION   :=  P_TPO_IDNTFCCION;
               :PRS_NMRO_IDNTFCCION  :=  P_NMRO_IDNTFCCION;
               :PRS_NMBRE            :=  P_NMBRE;
         
            ELSE
               :PRS_TPO_IDNTFCCION   :=  null;
               :PRS_NMRO_IDNTFCCION  :=  null;
               :PRS_NMBRE            :=  null;
         END IF;

      ELSE
         MOSTRAR_MENSAJE('La Solicitud no ha sido Estudiada ', 'E',TRUE); 
      END IF; 
   END;
END;   

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L15268-L15288 | PR_CONSULTA_RSGOS_SGMNTO
PROCEDURE PR_CONSULTA_RSGOS_SGMNTO IS
l_existe NUMBER;

BEGIN
  
  SELECT 1
  INTO   l_existe
  FROM   RSGOS_SGMNTO rsm
  WHERE  rsm.rsg_slctd = :DVA.DVA_NMRO_SLCTUD
  AND    ROWNUM = 1;
  
  
  IF l_existe = 1 THEN
    MOSTRAR_MENSAJE('La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique', 'I',FALSE);
  END IF;
  
EXCEPTION  
  WHEN NO_DATA_FOUND THEN
    NULL;
END PR_CONSULTA_RSGOS_SGMNTO;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4292-L4372 | POST-QUERY (SNA)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SNA.SNA_ESTDO_SNSTRO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                    /* MOD: Value to be validated      */
     ,:SNA.MEAN_SNA_ESTDO_SNSTRO    /* MOD: Domain meaning             */
     ,'ESTADO_SINIESTRO'        );  /* IN : Reference codes domain     */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :SNA.MEAN_SNA_ESTDO_SNSTRO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SNA.SNA_ESTDO_PGO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                    /* MOD: Value to be validated      */
     ,:SNA.MEAN_SNA_ESTDO_PGO    /* MOD: Domain meaning             */
     ,'ESTADO_SINIESPAGO'        );  /* IN : Reference codes domain     */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :SNA.MEAN_SNA_ESTDO_PGO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  BEGIN
    CGFK$CHK_SNA_SNA_CAS_FK(
      TRUE);  /* IN : Is the trigger item level?                       */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      message('Error: This Causa,Ramo does not exist');
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
IF :DRV_FCHA_AVISO IS NULL THEN
   :DRV_FCHA_AVISO := :SNA_FCHA_AVSO;
ELSE
   :SNA_FCHA_AVSO :=   :DRV_FCHA_AVISO; 
END IF;
:DVA_CLSE_PLZA  := :SNA_CLSE_PLZA;
:DVA_CLSE_PLZA  := :SNA_CLSE_PLZA;
:DVA_NMRO_PLZA  := :SNA_NMRO_PLZA;
:DVA_RAM_CDGO   := :SNA_RAM_CDGO;

BEGIN
  DECLARE
   MENSAJE VARCHAR2(50); 
   PRDO    VARCHAR2(6);
   BEGIN
	  -- GGM. 13/03/2012 PAGOS ANTICIPADOS
    -- :SNA_FCHA_PGO :=  FU_BUSCAR_FCHA_PGO(:SNA_FCHA_AVSO,:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO ,MENSAJE,PRDO );
     BEGIN
       :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
     EXCEPTION
   	   WHEN OTHERS THEN
   	     MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
     END;
     :SNA_PRDO := PRDO;
     IF :SNA_FCHA_PGO IS NULL THEN
        MOSTRAR_MENSAJE('No encontro fecha de pago.'||sqlerrm,'e',true);
     END IF;
   END;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5670-L5706 | POST-QUERY (AMS)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :AMS.AMS_ESTDO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value             /* MOD: Value to be validated             */
     ,:AMS.MEAN_AMS_ESTDO    /* MOD: Domain meaning                    */
     ,'ESTADO_SINIESTRO' );  /* IN : Reference codes domain            */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :AMS.MEAN_AMS_ESTDO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
  CGFK$CHK_AMS_AMS_APR_FK(
      TRUE);  /* IN : Is the trigger item level?                       */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('EL Codigo de Amparo no Existe','E', TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;

  
END;


PR_TIPO_DE_PRIMA;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9725-L10383 | PR_BUSCAR_RSGOS_VGNTES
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
  	IBUSCA_POLIZA(:DVA_NMRO_SLCTUD
                , V_TPO_IDNTFCCION  
							  , V_NMRO_IDNTFCCION 
							  , V_NMBRE           
							  , V_RESUL           
							  , V_NMRO_PLZA       
							  , V_CLSE_PLZA       
							  , V_RAM_CDGO        
							  , V_POLIZA_SIMON);
  	
    DECLARE 
      CURSOR C_SRSGOS_VGNTES IS 
        SELECT * 
          FROM RSGOS_VGNTES 
         WHERE RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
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
  VALOR_ANT              NUMBER;
  VALOR_1_01             NUMBER;
  VALOR_2_01             NUMBER;
  V_CANON                NUMBER;
  V_CUOTA                NUMBER;
  V_PRDO                 VARCHAR2(10); 

  /* El Proceso Obtiene los Valores de Riesgos Recibos */
  PROCEDURE RIESGO_PERIODO_ANTERIOR(P_PRDOS NUMBER,FCHA_DSDE DATE) IS
    CURSOR C_SRSGOS_RCBOS_AMPRO(P_RRA_NMRO_CRTFCDO NUMBER,
                                P_RRA_NMRO_ITEM    NUMBER,
                                P_RRA_NMRO_PLZA    NUMBER,
                                P_RRA_CLSE_PLZA    VARCHAR2,
                                P_RRA_RAM_CDGO     VARCHAR2) IS 
      SELECT a.*,b.APR_DSCRPCION 
        FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b
       WHERE b.APR_RAM_CDGO = a.RRA_RAM_CDGO 
         AND b.APR_CDGO_AMPRO = a.RRA_CDGO_AMPRO 
         AND APR_TPO_AMPRO = 'B'
         AND RRA_NMRO_CRTFCDO  = P_RRA_NMRO_CRTFCDO      
         AND RRA_NMRO_ITEM     = P_RRA_NMRO_ITEM     
         AND RRA_NMRO_PLZA     = P_RRA_NMRO_PLZA       
         AND RRA_CLSE_PLZA     = P_RRA_CLSE_PLZA     
         AND RRA_RAM_CDGO      = P_RRA_RAM_CDGO;

    CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO   VARCHAR2,
                                P_RAV_NMRO_ITEM    NUMBER,
                                P_RAV_NMRO_CRTFCDO NUMBER,
                                P_RAV_NMRO_PLZA    NUMBER,
                                P_RAV_CLSE_PLZA    VARCHAR2,
                                P_RAV_RAM_CDGO     VARCHAR2 ) IS 
      SELECT * 
        FROM RSGOS_RCBOS_AVLOR
       WHERE RAV_CDGO_AMPRO     = P_RAV_CDGO_AMPRO             
         AND RAV_NMRO_ITEM      = P_RAV_NMRO_ITEM                  
         AND RAV_NMRO_CRTFCDO   = P_RAV_NMRO_CRTFCDO            
         AND RAV_NMRO_PLZA      = P_RAV_NMRO_PLZA             
         AND RAV_CLSE_PLZA      = P_RAV_CLSE_PLZA            
         AND RAV_RAM_CDGO       = P_RAV_RAM_CDGO ;           
                 
  P_RSGOS_RCBOS_AMPRO   C_SRSGOS_RCBOS_AMPRO%ROWTYPE;
  P_RSGOS_RCBOS_AVLOR   C_SRSGOS_RCBOS_AVLOR%ROWTYPE;
  BEGIN
    IF :DVA_NMRO_PLZA IS NULL THEN
      :DVA_NMRO_PLZA        :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :DVA_CLSE_PLZA        :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA    :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA    :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
    END IF;      
    OPEN  C_SRSGOS_RCBOS_AMPRO(P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS.RIR_NMRO_ITEM,
                               P_RSGOS_RCBOS.RIR_NMRO_PLZA,
                               P_RSGOS_RCBOS.RIR_CLSE_PLZA,
                               P_RSGOS_RCBOS.RIR_RAM_CDGO );     
    GO_BLOCK('AMS');  
    LOOP
      FETCH C_SRSGOS_RCBOS_AMPRO INTO P_RSGOS_RCBOS_AMPRO; 
      IF C_SRSGOS_RCBOS_AMPRO%FOUND THEN
        :SNA.SNA_VLOR_AVSDO           := :SNA.SNA_VLOR_AVSDO+
                                         P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *P_PRDOS ;
        :SNA.SNA_VLOR_CNSTTDO         := :SNA.SNA_VLOR_CNSTTDO +
                                         P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :AMS_VLOR_AVSDO               := :AMS_VLOR_AVSDO  + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE 
                                         * P_PRDOS;
        :AMS_VLOR_CNSTTDO             := :AMS_VLOR_CNSTTDO  + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE
                                         * P_PRDOS;
        :DVA.SVE_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SVE_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :DVA.SUM_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SUM_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :SNA.SNA_CAUSA_SNSTRO         := '01';
        :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
        :AMS_ESTDO                    := '02';
        :AMS_CDGO_AMPRO               := P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO;
        :AMS_RAM_CDGO                 := P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO;
        :DSP_APR_DSCRPCION            := P_RSGOS_RCBOS_AMPRO.APR_DSCRPCION;  
      ELSE
        EXIT;     
      END IF;
    END LOOP;   
    :SNA.SVE_AMS_VLOR_AVSDO               := :AMS.AMS_VLOR_AVSDO;
    :SNA.SVE_AMS_VLOR_CNSTTDO             := :AMS.AMS_VLOR_CNSTTDO;
    /* Trae todos los valores asegurados para los conceptos del amparo */
    OPEN  C_SRSGOS_RCBOS_AVlOR(P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_ITEM,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_CLSE_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO);
    GO_BLOCK('VSN');
    LOOP
      FETCH C_SRSGOS_RCBOS_AVLOR INTO P_RSGOS_RCBOS_AVLOR; 
      IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
        IF :VSN_CNCPTO_VLOR IS NULL THEN
          :VSN_PRDOS                 := P_PRDOS;            
          :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;
          :VSN.DRV_ASGRDO            := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
          :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
          :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
          :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;
          :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
          :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO * P_PRDOS;
          :AMS.SVE_VSN_VLOR_CNSTTDO  := :VSN.VSN_VLOR_CNSTTDO;
          :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
          :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;
          :VSN.DRV_DIAS2             := P_PRDOS *30;
          :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO;
        ELSE       
          IF :VSN_CNCPTO_VLOR        =  P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR THEN             
            :VSN.DRV_VLOR_CNSTTDO    := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS);
            :VSN.DRV_VLOR_AVSDO      := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_AVSDO*:VSN_PRDOS);
            :VSN_PRDOS               := :VSN_PRDOS   + P_PRDOS; 
            :VSN.DRV_VLOR_AVSDO      := :VSN.DRV_VLOR_AVSDO /:VSN_PRDOS;
            :VSN.DRV_VLOR_CNSTTDO    := :VSN.DRV_VLOR_CNSTTDO/:VSN_PRDOS;
            :VSN.VSN_VLOR_AVSDO      := :VSN.VSN_VLOR_AVSDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR * P_PRDOS);
            :AMS.SVE_VSN_VLOR_AVSDO  := :VSN.VSN_VLOR_AVSDO;
            :VSN.VSN_VLOR_CNSTTDO    := :VSN.VSN_VLOR_CNSTTDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR* P_PRDOS);
            :AMS.SVE_VSN_VLOR_CNSTTDO:= :VSN.VSN_VLOR_CNSTTDO;
            :VSN.DRV_FCHA_DSDE2      := FCHA_DSDE;
            :VSN.DRV_FCHA_HSTA2      := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;
            :VSN.DRV_DIAS2           := P_PRDOS *30;
            :VSN.DRV_VLOR2           := P_RSGOS_RCBOS_AVLOR.RAV_VLOR; 
          ELSE
            LOOP 
              NEXT_RECORD;
              IF :VSN_CNCPTO_VLOR  IS NULL THEN
                :VSN_PRDOS                 := P_PRDOS; 
                :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;  
                :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR; 
                :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
                :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
                :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;   
                :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO * P_PRDOS;
                :AMS.SVE_VSN_VLOR_CNSTTDO  := :VSN.VSN_VLOR_CNSTTDO;   
                :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
                :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
                :VSN.DRV_DIAS2             := P_PRDOS *30;
                :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO;  
                EXIT;
              END IF; 
            END LOOP;
          END IF;
        END IF;                                   
        NEXT_RECORD;               
      ELSE
        EXIT;
      END IF;
    END LOOP;    
    GO_RECORD(1);     
  END ;

/* El Proceso Obtiene los Valores de Riesgos Recibos y los convierte a conceptos de recuperacion */
  PROCEDURE RIESGO_PERIODO_ANTERIOR_R(P_PRDOS NUMBER,FCHA_DSDE DATE) IS
    CURSOR C_SRSGOS_RCBOS_AMPRO(P_RRA_NMRO_CRTFCDO  NUMBER,
                                P_RRA_NMRO_ITEM     NUMBER,
                                P_RRA_NMRO_PLZA     NUMBER,
                                P_RRA_CLSE_PLZA     VARCHAR2,
                                P_RRA_RAM_CDGO      VARCHAR2) IS 
      SELECT  a.*,b.APR_DSCRPCION 
        FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b
       WHERE  b.APR_RAM_CDGO = a.RRA_RAM_CDGO 
         AND b.APR_CDGO_AMPRO =  a.RRA_CDGO_AMPRO 
         AND APR_TPO_AMPRO = 'B'
         AND RRA_NMRO_CRTFCDO  = P_RRA_NMRO_CRTFCDO      
         AND RRA_NMRO_ITEM     = P_RRA_NMRO_ITEM     
         AND RRA_NMRO_PLZA     = P_RRA_NMRO_PLZA       
         AND RRA_CLSE_PLZA     = P_RRA_CLSE_PLZA     
         AND RRA_RAM_CDGO      = P_RRA_RAM_CDGO;

    CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO   VARCHAR2,
                                P_RAV_NMRO_ITEM    NUMBER,
                                P_RAV_NMRO_CRTFCDO NUMBER,
                                P_RAV_NMRO_PLZA    NUMBER,
                                P_RAV_CLSE_PLZA    VARCHAR2,
                                P_RAV_RAM_CDGO     VARCHAR2 ) IS 
      SELECT a.*, b.* 
        FROM RSGOS_RCBOS_AVLOR a,VLRES_PRDCTO b
       WHERE B.VPR_RAM_CDGO   = P_RAV_RAM_CDGO
         AND A.RAV_CNCPTO_VLOR   = B.VPR_CDGO
         AND RAV_CDGO_AMPRO     = P_RAV_CDGO_AMPRO             
         AND RAV_NMRO_ITEM      = P_RAV_NMRO_ITEM                  
         AND RAV_NMRO_CRTFCDO   = P_RAV_NMRO_CRTFCDO            
         AND RAV_NMRO_PLZA      = P_RAV_NMRO_PLZA             
         AND RAV_CLSE_PLZA      = P_RAV_CLSE_PLZA            
         AND RAV_RAM_CDGO       = P_RAV_RAM_CDGO;
             
  P_RSGOS_RCBOS_AMPRO   C_SRSGOS_RCBOS_AMPRO%ROWTYPE;
  P_RSGOS_RCBOS_AVLOR   C_SRSGOS_RCBOS_AVLOR%ROWTYPE;

  BEGIN
    IF :DVA_NMRO_PLZA IS NULL THEN
      :DVA_NMRO_PLZA        :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :DVA_CLSE_PLZA        :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA    :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA    :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
    END IF;      
    OPEN  C_SRSGOS_RCBOS_AMPRO(P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS.RIR_NMRO_ITEM,
                               P_RSGOS_RCBOS.RIR_NMRO_PLZA,
                               P_RSGOS_RCBOS.RIR_CLSE_PLZA,
                               P_RSGOS_RCBOS.RIR_RAM_CDGO);     
    GO_BLOCK('AMS');  
    LOOP
      FETCH C_SRSGOS_RCBOS_AMPRO INTO P_RSGOS_RCBOS_AMPRO; 
      IF C_SRSGOS_RCBOS_AMPRO%FOUND THEN
        :SNA.SNA_VLOR_AVSDO           := :SNA.SNA_VLOR_AVSDO+
                                         P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *P_PRDOS ;
        :SNA.SNA_VLOR_CNSTTDO         := 0;
        :AMS_VLOR_AVSDO               := :AMS_VLOR_AVSDO  + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE 
                                         * P_PRDOS;
        :AMS_VLOR_CNSTTDO             := 0;  
        :DVA.SVE_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SVE_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :DVA.SUM_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SUM_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :SNA.SNA_CAUSA_SNSTRO         := '01';
        :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
        :AMS_ESTDO                    := '02';
        :AMS_CDGO_AMPRO               := P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO;
        :AMS_RAM_CDGO                 := P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO;
        :DSP_APR_DSCRPCION            := P_RSGOS_RCBOS_AMPRO.APR_DSCRPCION;    
      ELSE
        EXIT;     
      END IF;
    END LOOP;     
    :SNA.SVE_AMS_VLOR_AVSDO           := :AMS.AMS_VLOR_AVSDO;
    :SNA.SVE_AMS_VLOR_CNSTTDO         := :AMS.AMS_VLOR_CNSTTDO; 
      /* Trae todos los valores asegurados para los conceptos del amparo */  
    OPEN  C_SRSGOS_RCBOS_AVlOR(P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_ITEM,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_CLSE_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO);
    GO_BLOCK('VSN');
    LOOP
      FETCH C_SRSGOS_RCBOS_AVLOR INTO P_RSGOS_RCBOS_AVLOR; 
      IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
        IF :VSN_CNCPTO_VLOR IS NULL THEN 
          :VSN_PRDOS                 := P_PRDOS; 
          :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.VPR_VLOR_RCPRCION;  
          :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;   
          :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
          :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
          :VSN.DRV_VLOR_CNSTTDO      := 0;   
          :VSN.VSN_VLOR_CNSTTDO      := 0;
          :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;   
          :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
          :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
          :VSN.DRV_DIAS2             := P_PRDOS *30;
          :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO ;    
        ELSE
          IF :VSN_CNCPTO_VLOR  = P_RSGOS_RCBOS_AVLOR.VPR_VLOR_RCPRCION THEN
            :VSN.DRV_VLOR_CNSTTDO      := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS) ;
            :VSN.DRV_VLOR_AVSDO        := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_AVSDO*:VSN_PRDOS) ;               
            :VSN_PRDOS                 := :VSN_PRDOS   + P_PRDOS; 
            :VSN.DRV_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO /:VSN_PRDOS;            
            :VSN.DRV_VLOR_CNSTTDO      := 0; 
            :VSN.VSN_VLOR_AVSDO        := :VSN.VSN_VLOR_AVSDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR * P_PRDOS);
            :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
            :VSN.VSN_VLOR_CNSTTDO      := 0;
            :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
            :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
            :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
            :VSN.DRV_DIAS2             := P_PRDOS *30;
            :VSN.DRV_VLOR2             := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;  
          ELSE
            LOOP 
              NEXT_RECORD;
              IF :VSN_CNCPTO_VLOR  IS NULL THEN
                :VSN_PRDOS                 := P_PRDOS; 
                :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.VPR_VLOR_RCPRCION;  
                :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;                    
                :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
                :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
                :VSN.DRV_VLOR_CNSTTDO      := 0;   
                :VSN.VSN_VLOR_CNSTTDO      := 0;
                :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;   
                :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
                :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
                :VSN.DRV_DIAS2             := P_PRDOS *30;
                :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO;  
                EXIT;
              END IF; 
            END LOOP;
          END IF;
        END IF;                                   
        NEXT_RECORD;
      ELSE
        EXIT;
      END IF;
    END LOOP;    
    GO_RECORD(1);     
  END ;

/* Se Busca si la Solicitud fue estudiada alguna Vez  */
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
      :DVA_NMRO_PLZA        :=  P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
      :DVA_CLSE_PLZA        :=  P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO     :=  P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
      :SNA_NMRO_PLZA        :=  P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
      :SNA_CLSE_PLZA        :=  P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO     :=  P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
      SHOW_window('PAGE_2');
      show_view('cg$page_5');
      go_block('DRC');
      GO_ITEM('DIRECCION');
    END IF;    
  END;

/* El Proceso Obtiene los Valores de Riesgos Vigentes */
  PROCEDURE RIESGO_PERIODO_ACTUAL(P_PRDOS NUMBER,FCHA_DSDE DATE,ENCONTRO IN OUT VARCHAR2) IS
    CURSOR C_SRSGOS_VGNTES_AMPRO(P_RVA_RAM_CDGO  VARCHAR2,
                                 P_RVA_NMRO_PLZA NUMBER,
                                 P_RVA_NMRO_ITEM NUMBER,
                                 P_RVA_CLSE_PLZA VARCHAR2) IS 
      SELECT a.*,b.APR_DSCRPCION 
        FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b
       WHERE b.APR_RAM_CDGO = a.RVA_RAM_CDGO 
         AND b.APR_CDGO_AMPRO =  a.RVA_CDGO_AMPRO 
         AND APR_TPO_AMPRO = 'B'
         AND RVA_RAM_CDGO  = P_RVA_RAM_CDGO
         AND RVA_NMRO_PLZA = P_RVA_NMRO_PLZA
         AND RVA_NMRO_ITEM = P_RVA_NMRO_ITEM 
         AND RVA_CLSE_PLZA = P_RVA_CLSE_PLZA 
          AND TRUNC(RVA_FCHA_DSDE_ACTUAL) <=TRUNC(FCHA_DSDE);

    CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2,
                                 P_RVL_NMRO_PLZA NUMBER,
                                 P_RVL_NMRO_ITEM NUMBER,
                                 P_RVL_CLSE_PLZA VARCHAR2,
                                 P_RVL_CDGO_AMPRO VARCHAR2) IS 
      SELECT *
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_RAM_CDGO    =P_RVL_RAM_CDGO 
         AND RVL_NMRO_PLZA   =P_RVL_NMRO_PLZA 
         AND RVL_NMRO_ITEM   =P_RVL_NMRO_ITEM
         AND RVL_CLSE_PLZA   =P_RVL_CLSE_PLZA
         AND RVL_CDGO_AMPRO  =P_RVL_CDGO_AMPRO
       ORDER BY RVL_CNCPTO_VLOR;  -- MANTIS 25237 GGM. 14/04/2014
       
       
     P_RSGOS_VGNTES_AMPRO   C_SRSGOS_VGNTES_AMPRO%ROWTYPE;
     P_RSGOS_VGNTES_AVLOR   C_SRSGOS_VGNTES_AVLOR%ROWTYPE;

  BEGIN
    :DVA_NMRO_PLZA        :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
    :DVA_CLSE_PLZA        :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
    :DVA.DVA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
    :SNA.SNA_NMRO_PLZA    :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
    :SNA.SNA_CLSE_PLZA    :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
    :SNA.SNA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
    ENCONTRO := 'NO';         
    OPEN  C_SRSGOS_VGNTES_AMPRO(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                P_RSGOS_VGNTES.RVI_NMRO_PLZA,  
                                P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                P_RSGOS_VGNTES.RVI_CLSE_PLZA);
    GO_BLOCK('AMS');
    FIRST_RECORD;  
    LOOP
      FETCH C_SRSGOS_VGNTES_AMPRO INTO P_RSGOS_VGNTES_AMPRO; 
      IF C_SRSGOS_VGNTES_AMPRO%FOUND THEN        	
        :SNA.SNA_VLOR_AVSDO           := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :SNA.SNA_VLOR_CNSTTDO         := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE*P_PRDOS;
        :DVA.SVE_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SVE_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :DVA.SUM_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SUM_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :SNA.SNA_CAUSA_SNSTRO         := '01';
        :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
        :AMS_ESTDO                    := '02';
        :AMS_CDGO_AMPRO               := P_RSGOS_VGNTES_AMPRO.RVA_CDGO_AMPRO;
        :AMS_RAM_CDGO                 := P_RSGOS_VGNTES_AMPRO.RVA_RAM_CDGO;
        :AMS_VLOR_AVSDO               := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :AMS_VLOR_CNSTTDO             := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :DSP_APR_DSCRPCION            := P_RSGOS_VGNTES_AMPRO.APR_DSCRPCION; 
        ENCONTRO := 'SI';
        NEXT_RECORD;
      ELSE      	
        IF ENCONTRO = 'SI' THEN
          EXIT;
        ELSE
          ENCONTRO := 'NO';
          EXIT;     
        END IF;
      END IF;
    END LOOP;   
    GO_RECORD(1);

    :SNA.SVE_AMS_VLOR_AVSDO               := :AMS.AMS_VLOR_AVSDO;
    :SNA.SVE_AMS_VLOR_CNSTTDO             := :AMS.AMS_VLOR_CNSTTDO; 
    /* Trae todos los valores asegurados para los conceptos del amparo */         
    OPEN  C_SRSGOS_VGNTES_AVlOR(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                P_RSGOS_VGNTES.RVI_NMRO_PLZA,  
                                P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                P_RSGOS_VGNTES.RVI_CLSE_PLZA,
                                :AMS.AMS_CDGO_AMPRO);
    GO_BLOCK('VSN');
    FIRST_RECORD;
    LOOP
      FETCH C_SRSGOS_VGNTES_AVLOR INTO P_RSGOS_VGNTES_AVLOR; 
      IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
        :VSN_PRDOS                 := P_PRDOS; 
        :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR;  
        :VSN.DRV_ASGRDO            := P_RSGOS_VGNTES_AVLOR.RVL_VLOR; 
        :VSN.DRV_VLOR_AVSDO        := P_RSGOS_VGNTES_AVLOR.RVL_VLOR; 
        :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
        :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
        :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;   
        :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
        :AMS.SVE_VSN_VLOR_CNSTTDO  := :VSN.VSN_VLOR_CNSTTDO; 
        :VSN.DRV_FCHA_DSDE1        := FCHA_DSDE;
        :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
        :VSN.DRV_DIAS1             := P_PRDOS *30;
        :VSN.DRV_VLOR1             := :VSN.DRV_VLOR_CNSTTDO ;           
        :VSN.DRV_FCHA_DSDE2        := null;
        :VSN.DRV_FCHA_HSTA2        := null;    
        :VSN.DRV_DIAS2             := 0;
        :VSN.DRV_VLOR2             := 0;  
        NEXT_RECORD;                
      ELSE
        EXIT;
      END IF;
    END LOOP;   
    GO_RECORD(1);    
  END; 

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
        IF trunc(:DVA.DVA_FCHA_MRA)  >= trunc(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN    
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
          /* El Riesgo Vigente no corresponde a la fecha de Mora  pero revisamos si estaba
                        vigente en Riesgos Recibos */
          IF :DVA.DVA_FCHA_MRA  < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN 
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
            DIAS  :=  TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
            FCHA_SIGUIENTE  := FCHA_SIGUIENTE -DIAS +1;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); 
            FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE  C_SRSGOS_RCBOS;
              IF TRUNC(FCHA_SIGUIENTE)  >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN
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
              IF TRUNC(FCHA_SIGUIENTE)  >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN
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
        /* Es Posible que este Retirado del Seguro. En ese caso revisamos si estaba en el seguro en la 
           Fecha de Mora */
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
          /* Si no se Encuentra en Riesgos Vigentes ni en Riesgos Recibos se revisa si la Solicitud fue Estudiada 
             alguna vez, si es asi se recibe el siniestro */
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

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L12028-L12848 | PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
/* Este procedimiento obtiene los valores asegurados para el amparo basico, cuando se digita
   la Solicitud */
PROCEDURE PR_BUSCAR_RSGOS_VGNTES_DIF_MRA IS

	V_TPO_IDNTFCCION  VARCHAR2(50);
  V_NMRO_IDNTFCCION NUMBER;
  V_NMBRE           VARCHAR2(250);
  V_RESUL           BOOLEAN;
  V_NMRO_PLZA       NUMBER;
  V_CLSE_PLZA       VARCHAR2(20);
  V_RAM_CDGO        VARCHAR2(20);
  V_POLIZA_SIMON    NUMBER;

BEGIN
	
	IBUSCA_POLIZA(:DVA_NMRO_SLCTUD
              , V_TPO_IDNTFCCION  
						  , V_NMRO_IDNTFCCION 
						  , V_NMBRE           
						  , V_RESUL           
						  , V_NMRO_PLZA       
						  , V_CLSE_PLZA       
						  , V_RAM_CDGO        
						  , V_POLIZA_SIMON);
	
  DECLARE
    CURSOR C_SRSGOS_VGNTES IS
      SELECT *
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
  
    CURSOR C_SRSGOS_RCBOS(FECHA_RECIBO DATE) IS
      SELECT *
        FROM RSGOS_RCBOS
       WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD AND
             RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO AND
             RIR_FCHA_MDFCCION =
             (SELECT MAX(RIR_FCHA_MDFCCION)
                FROM RSGOS_RCBOS
               WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD AND
                     RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO)
       ORDER BY RIR_FCHA_DSDE_ACTUAL DESC;
  
    P_RSGOS_VGNTES C_SRSGOS_VGNTES%ROWTYPE;
    P_RSGOS_RCBOS  C_SRSGOS_RCBOS%ROWTYPE;
  
    VALOR_DESFASE  NUMBER(18, 2);
    REG_AMPARO     NUMBER(4);
    FCHA_SIGUIENTE DATE;
    DIAS           NUMBER(4);
    NUM_PERIODOS   NUMBER(4);
    PERIODOS       NUMBER(4);
    MENSAJE        VARCHAR2(100);
    ENCONTRO       VARCHAR2(2) := 'SI';
    DESFASE        VARCHAR2(1);
    ACTUAL         DATE;
    MESES          NUMBER(10);
    RETIRADA       VARCHAR2(1);
    V_PRDO         VARCHAR2(10);
  
    /* El Proceso Obtiene los Valores de Riesgos Recibos */
    PROCEDURE RIESGO_PERIODO_ANTERIOR(P_PRDOS NUMBER, FCHA_DSDE DATE) IS
      CURSOR C_SRSGOS_RCBOS_AMPRO(P_RRA_NMRO_CRTFCDO NUMBER, P_RRA_NMRO_ITEM NUMBER, P_RRA_NMRO_PLZA NUMBER, P_RRA_CLSE_PLZA VARCHAR2, P_RRA_RAM_CDGO VARCHAR2) IS
        SELECT a.*, b.APR_DSCRPCION
          FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b
         WHERE b.APR_RAM_CDGO = a.RRA_RAM_CDGO AND
               b.APR_CDGO_AMPRO = a.RRA_CDGO_AMPRO AND APR_TPO_AMPRO = 'B' AND
               RRA_NMRO_CRTFCDO = P_RRA_NMRO_CRTFCDO AND
               RRA_NMRO_ITEM = P_RRA_NMRO_ITEM AND
               RRA_NMRO_PLZA = P_RRA_NMRO_PLZA AND
               RRA_CLSE_PLZA = P_RRA_CLSE_PLZA AND
               RRA_RAM_CDGO = P_RRA_RAM_CDGO;
    
      CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO VARCHAR2, P_RAV_NMRO_ITEM NUMBER, P_RAV_NMRO_CRTFCDO NUMBER, P_RAV_NMRO_PLZA NUMBER, P_RAV_CLSE_PLZA VARCHAR2, P_RAV_RAM_CDGO VARCHAR2) IS
        SELECT *
          FROM RSGOS_RCBOS_AVLOR
         WHERE RAV_CDGO_AMPRO = P_RAV_CDGO_AMPRO AND
               RAV_NMRO_ITEM = P_RAV_NMRO_ITEM AND
               RAV_NMRO_CRTFCDO = P_RAV_NMRO_CRTFCDO AND
               RAV_NMRO_PLZA = P_RAV_NMRO_PLZA AND
               RAV_CLSE_PLZA = P_RAV_CLSE_PLZA AND
               RAV_RAM_CDGO = P_RAV_RAM_CDGO
         ORDER BY RAV_CNCPTO_VLOR; -- MANTIS 75579 20/08/2019 GGM SE DEBE ORDENAR LOS CONCEPTOS PARA QUE NO DUPLIQUE LOS CONCEPTOS
      P_RSGOS_RCBOS_AMPRO C_SRSGOS_RCBOS_AMPRO%ROWTYPE;
      P_RSGOS_RCBOS_AVLOR C_SRSGOS_RCBOS_AVLOR%ROWTYPE;
    
    BEGIN
      :DVA_NMRO_PLZA     := P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :DVA_CLSE_PLZA     := P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO  := P_RSGOS_RCBOS.RIR_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA := P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA := P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO  := P_RSGOS_RCBOS.RIR_RAM_CDGO;
    
      OPEN C_SRSGOS_RCBOS_AMPRO(P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO,
                                P_RSGOS_RCBOS.RIR_NMRO_ITEM,
                                P_RSGOS_RCBOS.RIR_NMRO_PLZA,
                                P_RSGOS_RCBOS.RIR_CLSE_PLZA,
                                P_RSGOS_RCBOS.RIR_RAM_CDGO);
    
      GO_BLOCK('AMS');
      LOOP
        FETCH C_SRSGOS_RCBOS_AMPRO
          INTO P_RSGOS_RCBOS_AMPRO;
        IF C_SRSGOS_RCBOS_AMPRO%FOUND THEN
          IF RETIRADA = 'N' THEN
            IF :AMS_CDGO_AMPRO = P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO THEN
              :SNA.SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :SNA.SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_AVSDO       := :AMS_VLOR_AVSDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
            ELSE
              :SNA.SNA_VLOR_AVSDO   := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :SNA.SNA_VLOR_CNSTTDO := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_AVSDO       := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
            END IF;
          ELSE
            :SNA.SNA_VLOR_AVSDO   := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
            :SNA.SNA_VLOR_CNSTTDO := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
            :AMS_VLOR_AVSDO       := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
            :AMS_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
          END IF;
          :DVA.SVE_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SVE_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :DVA.SUM_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SUM_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :SNA.SNA_CAUSA_SNSTRO     := '01';
          :SNA.SNA_FCHA_AVSO        := :DRV_FCHA_AVISO;
          :AMS_ESTDO                := '02';
          :AMS_CDGO_AMPRO           := P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO;
          :AMS_RAM_CDGO             := P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO;
          :DSP_APR_DSCRPCION        := P_RSGOS_RCBOS_AMPRO.APR_DSCRPCION;
        
        ELSE
          EXIT;
        END IF;
      END LOOP;
    
      :SNA.SVE_AMS_VLOR_AVSDO   := :AMS.AMS_VLOR_AVSDO;
      :SNA.SVE_AMS_VLOR_CNSTTDO := :AMS.AMS_VLOR_CNSTTDO;
    
      /* Trae todos los valores asegurados para los conceptos del amparo */
      OPEN C_SRSGOS_RCBOS_AVlOR(P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO,
                                P_RSGOS_RCBOS_AMPRO.RRA_NMRO_ITEM,
                                P_RSGOS_RCBOS_AMPRO.RRA_NMRO_CRTFCDO,
                                P_RSGOS_RCBOS_AMPRO.RRA_NMRO_PLZA,
                                P_RSGOS_RCBOS_AMPRO.RRA_CLSE_PLZA,
                                P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO);
      GO_BLOCK('VSN');
    
      LOOP
        FETCH C_SRSGOS_RCBOS_AVLOR
          INTO P_RSGOS_RCBOS_AVLOR;
        IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
          IF :VSN_CNCPTO_VLOR IS NULL THEN
            :VSN_PRDOS              := P_PRDOS;
            :VSN.VSN_CNCPTO_VLOR    := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;
            :VSN.DRV_VLOR_AVSDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
            :VSN.VSN_VLOR_AVSDO     := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
            :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO;
          
            :VSN.DRV_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
            :VSN.VSN_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO * P_PRDOS;
            :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
            :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
            :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE, P_PRDOS) - 1;
            :VSN.DRV_DIAS2            := P_PRDOS * 30;
            :VSN.DRV_VLOR2            := :VSN.DRV_VLOR_CNSTTDO;
          ELSE
            IF RETIRADA = 'N' THEN
              IF :VSN_CNCPTO_VLOR = P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR THEN
                :VSN.DRV_VLOR_CNSTTDO     := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS) + (:VSN.DRV_VLOR_CNSTTDO *
                                             :VSN_PRDOS);
                :VSN.DRV_VLOR_AVSDO       := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS) + (:VSN.DRV_VLOR_AVSDO *
                                             :VSN_PRDOS);
                :VSN_PRDOS                := :VSN_PRDOS + P_PRDOS;
                :VSN.DRV_VLOR_AVSDO       := :VSN.DRV_VLOR_AVSDO /
                                             :VSN_PRDOS;
                :VSN.DRV_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO /
                                             :VSN_PRDOS;
                :VSN.VSN_VLOR_AVSDO       := :VSN.VSN_VLOR_AVSDO + (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS);
                :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
                :VSN.VSN_VLOR_CNSTTDO     := :VSN.VSN_VLOR_CNSTTDO +
                                             (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS);
                :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
                :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
                :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE, P_PRDOS) - 1;
                :VSN.DRV_DIAS2            := P_PRDOS * 30;
                :VSN.DRV_VLOR2            := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
              ELSE
                LOOP
                  NEXT_RECORD;
                  IF :VSN_CNCPTO_VLOR IS NULL THEN
                    :VSN_PRDOS              := P_PRDOS;
                    :VSN.VSN_CNCPTO_VLOR    := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;
                    :VSN.DRV_VLOR_AVSDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
                    :VSN.VSN_VLOR_AVSDO     := :VSN.DRV_VLOR_AVSDO *
                                               P_PRDOS;
                    :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO;
                  
                    :VSN.DRV_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
                    :VSN.VSN_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO *
                                                 P_PRDOS;
                    :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
                    :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
                    :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE,
                                                            P_PRDOS) - 1;
                    :VSN.DRV_DIAS2            := P_PRDOS * 30;
                    :VSN.DRV_VLOR2            := :VSN.DRV_VLOR_CNSTTDO;
                    EXIT;
                  END IF;
                END LOOP;
              END IF;
            ELSE
              :VSN.DRV_VLOR_CNSTTDO     := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR);
              :VSN.DRV_VLOR_AVSDO       := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR);
              :VSN_PRDOS                := 1;
              PERIODOS                  := 1;
              :VSN.DRV_VLOR_AVSDO       := :VSN.DRV_VLOR_AVSDO / :VSN_PRDOS;
              :VSN.DRV_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO /
                                           :VSN_PRDOS;
              :VSN.VSN_VLOR_AVSDO       := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
              :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
              :VSN.VSN_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
              :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
              :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
              :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE, 1) - 1;
              :VSN.DRV_DIAS2            := P_PRDOS * 30;
              :VSN.DRV_VLOR2            := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
            END IF;
          END IF;
          NEXT_RECORD;
        ELSE
          EXIT;
        END IF;
      END LOOP;
      GO_RECORD(1);
    END;
  
    /* Se Busca si la Solicitud fue estudiada alguna Vez  */
    PROCEDURE BUSCA_ESTUDIO IS
      CURSOR C_SSLCTDES_ESTDIOS IS
        SELECT a.*, b.ARR_NMRO_IDNTFCCION, b.ARR_TPO_IDNTFCCION
          FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b
         WHERE SES_NMRO = ARR_NMRO_SLCTUD AND
               SES_NMRO = :DVA.DVA_NMRO_SLCTUD;
      P_SLCTDES_ESTDIOS C_SSLCTDES_ESTDIOS%ROWTYPE;
    
    BEGIN
      OPEN C_SSLCTDES_ESTDIOS;
      FETCH C_SSLCTDES_ESTDIOS
        INTO P_SLCTDES_ESTDIOS;
      IF C_SSLCTDES_ESTDIOS%NOTFOUND THEN
        MOSTRAR_MENSAJE('La Solicitud nunca se ha estudiado', 'E', TRUE);
      ELSE
        MOSTRAR_MENSAJE('La Solicitud No esta en el Seguro, pero fue Estudiada','I',FALSE);
        :DVA_NMRO_PLZA    := P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
        :DVA_CLSE_PLZA    := P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
        :DVA.DVA_RAM_CDGO := P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
        :SNA_NMRO_PLZA    := P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
        :SNA_CLSE_PLZA    := P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
        :SNA.SNA_RAM_CDGO := P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
      END IF;
    END;
  
    /* El Proceso Obtiene los Valores de Riesgos Vigentes */
    
    PROCEDURE RIESGO_PERIODO_ACTUAL(P_PRDOS   NUMBER,FCHA_DSDE DATE,ENCONTRO  OUT VARCHAR2) IS
      CURSOR C_SRSGOS_VGNTES_AMPRO(P_RVA_RAM_CDGO VARCHAR2, P_RVA_NMRO_PLZA NUMBER, P_RVA_NMRO_ITEM NUMBER, P_RVA_CLSE_PLZA VARCHAR2) IS
        SELECT a.*, b.APR_DSCRPCION
          FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b
         WHERE b.APR_RAM_CDGO = a.RVA_RAM_CDGO AND
               b.APR_CDGO_AMPRO = a.RVA_CDGO_AMPRO AND APR_TPO_AMPRO = 'B' AND
               RVA_RAM_CDGO = P_RVA_RAM_CDGO AND
               RVA_NMRO_PLZA = P_RVA_NMRO_PLZA AND
               RVA_NMRO_ITEM = P_RVA_NMRO_ITEM AND
               RVA_CLSE_PLZA = P_RVA_CLSE_PLZA AND
               trunc(RVA_FCHA_DSDE_ACTUAL) <= FCHA_DSDE;
    
      CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2, P_RVL_NMRO_PLZA NUMBER, P_RVL_NMRO_ITEM NUMBER, P_RVL_CLSE_PLZA VARCHAR2, P_RVL_CDGO_AMPRO VARCHAR2) IS
        SELECT *
          FROM RSGOS_VGNTES_AVLOR
         WHERE RVL_RAM_CDGO = P_RVL_RAM_CDGO AND
               RVL_NMRO_PLZA = P_RVL_NMRO_PLZA AND
               RVL_NMRO_ITEM = P_RVL_NMRO_ITEM AND
               RVL_CLSE_PLZA = P_RVL_CLSE_PLZA AND
               RVL_CDGO_AMPRO = P_RVL_CDGO_AMPRO
          ORDER BY RVL_CNCPTO_VLOR; -- MANTIS 75579 20/08/2019 GGM SE DEBE ORDENAR LOS CONCEPTOS PARA QUE NO DUPLIQUE LOS CONCEPTOS
          
      P_RSGOS_VGNTES_AMPRO C_SRSGOS_VGNTES_AMPRO%ROWTYPE;
      P_RSGOS_VGNTES_AVLOR C_SRSGOS_VGNTES_AVLOR%ROWTYPE;
    
    BEGIN
      ENCONTRO           := 'NO';
      :DVA_NMRO_PLZA     := P_RSGOS_VGNTES.RVI_NMRO_PLZA;
      :DVA_CLSE_PLZA     := P_RSGOS_VGNTES.RVI_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO  := P_RSGOS_VGNTES.RVI_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA := P_RSGOS_VGNTES.RVI_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO  := P_RSGOS_VGNTES.RVI_RAM_CDGO;
    
      OPEN C_SRSGOS_VGNTES_AMPRO(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                 P_RSGOS_VGNTES.RVI_NMRO_PLZA,
                                 P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                 P_RSGOS_VGNTES.RVI_CLSE_PLZA);
      GO_BLOCK('AMS');
      FIRST_RECORD;
      LOOP
        FETCH C_SRSGOS_VGNTES_AMPRO
          INTO P_RSGOS_VGNTES_AMPRO;
        IF C_SRSGOS_VGNTES_AMPRO%FOUND THEN
          :SNA.SNA_VLOR_AVSDO       := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :SNA.SNA_VLOR_CNSTTDO     := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :DVA.SVE_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SVE_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :DVA.SUM_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SUM_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :SNA.SNA_CAUSA_SNSTRO     := '01';
          :SNA.SNA_FCHA_AVSO        := :DRV_FCHA_AVISO;
          :AMS_ESTDO                := '02';
          :AMS_CDGO_AMPRO           := P_RSGOS_VGNTES_AMPRO.RVA_CDGO_AMPRO;
          :AMS_RAM_CDGO             := P_RSGOS_VGNTES_AMPRO.RVA_RAM_CDGO;
          :AMS_VLOR_AVSDO           := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :AMS_VLOR_CNSTTDO         := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :DSP_APR_DSCRPCION        := P_RSGOS_VGNTES_AMPRO.APR_DSCRPCION;
          ENCONTRO                  := 'SI';
          --  NEXT_RECORD;
        ELSE
          IF ENCONTRO = 'SI' THEN
            EXIT;
          ELSE
            ENCONTRO := 'NO';
            EXIT;
          END IF;
        END IF;
      END LOOP;
      :SNA.SVE_AMS_VLOR_AVSDO   := :AMS.AMS_VLOR_AVSDO;
      :SNA.SVE_AMS_VLOR_CNSTTDO := :AMS.AMS_VLOR_CNSTTDO;
    
      /* Trae todos los valores asegurados para los conceptos del amparo */
      OPEN C_SRSGOS_VGNTES_AVlOR(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                 P_RSGOS_VGNTES.RVI_NMRO_PLZA,
                                 P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                 P_RSGOS_VGNTES.RVI_CLSE_PLZA,
                                 :AMS.AMS_CDGO_AMPRO);
    
      GO_BLOCK('VSN');
      FIRST_RECORD;
      LOOP
        FETCH C_SRSGOS_VGNTES_AVLOR
          INTO P_RSGOS_VGNTES_AVLOR;
        IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
          :VSN_PRDOS                := P_PRDOS;
          :VSN.VSN_CNCPTO_VLOR      := P_RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR;
          :VSN.DRV_VLOR_AVSDO       := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
          :VSN.DRV_ASGRDO           := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
          :VSN.VSN_VLOR_AVSDO       := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
          :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
          :VSN.DRV_VLOR_CNSTTDO     := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
          :VSN.VSN_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
          :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
          :VSN.DRV_FCHA_DSDE1       := FCHA_DSDE;
          :VSN.DRV_FCHA_HSTA1       := ADD_MONTHS(FCHA_DSDE, P_PRDOS) - 1;
          :VSN.DRV_DIAS1            := P_PRDOS * 30;
          :VSN.DRV_VLOR1            := :VSN.DRV_VLOR_CNSTTDO;
          :VSN.DRV_FCHA_DSDE2       := null;
          :VSN.DRV_FCHA_HSTA2       := null;
          :VSN.DRV_DIAS2            := 0;
          :VSN.DRV_VLOR2            := 0;
          NEXT_RECORD;
        ELSE
          EXIT;
        END IF;
      END LOOP;
      GO_RECORD(1);
    END RIESGO_PERIODO_ACTUAL;
  
    /* PROCESO PRINCIPAL */
  BEGIN
    retirada                  := 'N';
    :GLOBAL.GENERA            := 'S';
    :GLOBAL.YA_GENERO         := 'S';
    :DVA.SUM_SNA_VLOR_AVSDO   := 0;
    :DVA.SUM_SNA_VLOR_CNSTTDO := 0;
    :AMS.AMS_VLOR_AVSDO       := 0;
    :AMS.AMS_VLOR_CNSTTDO     := 0;
    :sna_vlor_avsdo           := 0;
    :sna_vlor_cnsttdo         := 0;
    :drv_vlor_avsdo           := 0;
    :drv_vlor_cnsttdo         := 0;
  
    IF :GLOBAL.ADICIONALES = 'N' THEN
      PERIODOS := TRAER_PERIODOS(:DVA_FCHA_MRA, MENSAJE,V_PRDO);--mantis 67825
      OPEN C_SRSGOS_VGNTES;
      FETCH C_SRSGOS_VGNTES
        INTO P_RSGOS_VGNTES;
      IF C_SRSGOS_VGNTES%FOUND THEN
        IF :DVA.DVA_FCHA_MRA >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
          RIESGO_PERIODO_ACTUAL(PERIODOS, :DVA_FCHA_MRA, ENCONTRO);
          IF ENCONTRO = 'NO' THEN
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := ADD_MONTHS(:DVA.DVA_FCHA_MRA, 1);
            DIAS           := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE, 'dd'));
            IF DIAS = 1 THEN
              FCHA_SIGUIENTE := FCHA_SIGUIENTE - DIAS + 1;
            END IF;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA);
            FETCH C_SRSGOS_RCBOS
              INTO P_RSGOS_RCBOS;
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE C_SRSGOS_RCBOS;
              NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
              ENCONTRO     := 'SI';
              IF NUM_PERIODOS = 2 THEN
                FCHA_SIGUIENTE := ADD_MONTHS(FCHA_SIGUIENTE, 1);
                RIESGO_PERIODO_ACTUAL(1, FCHA_SIGUIENTE, ENCONTRO);
              ELSE
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,
                                      FCHA_SIGUIENTE,
                                      ENCONTRO);
              END IF;
              GO_BLOCK('AMS');
              FIRST_RECORD;
              RIESGO_PERIODO_ANTERIOR(1, :DVA_FCHA_MRA);
              DESFASE := 'N';
            END IF;
          END IF;
        ELSE
          /* El Riesgo Vigente no corresponde a la fecha de Mora  pero revisamos si estaba
          vigente en Riesgos Recibos */
          IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL;
            NUM_PERIODOS   := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
            RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO);
            IF ENCONTRO = 'NO' THEN
              /* Trae los valores desde cuando se aumento el valor asegurado del riesgo*/
              BEGIN
                SELECT RVA_FCHA_DSDE_ACTUAL
                  INTO FCHA_SIGUIENTE
                  FROM RSGOS_VGNTES_AMPRO
                 WHERE RVA_NMRO_PLZA = P_RSGOS_VGNTES.RVI_NMRO_PLZA AND
                       RVA_CLSE_PLZA = P_RSGOS_VGNTES.RVI_CLSE_PLZA AND
                       RVA_RAM_CDGO = P_RSGOS_VGNTES.RVI_RAM_CDGO AND
                       RVA_NMRO_ITEM = P_RSGOS_VGNTES.RVI_NMRO_ITEM AND
                       RVA_CDGO_AMPRO = '01';
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error buscando la fecha de aumento del riesgo','E',TRUE);
              END;
              OPEN C_SRSGOS_RCBOS(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL);
              FETCH C_SRSGOS_RCBOS
                INTO P_RSGOS_RCBOS;
              IF C_SRSGOS_RCBOS%FOUND THEN
                CLOSE C_SRSGOS_RCBOS;
                NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                ENCONTRO     := 'SI';
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,
                                      FCHA_SIGUIENTE,
                                      ENCONTRO);
                GO_BLOCK('AMS');
                FIRST_RECORD;
                RIESGO_PERIODO_ANTERIOR(1,
                                        P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL);
                DESFASE        := 'N';
                :DVA_FCHA_MRA  := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL;
              END IF;
            END IF;
          END IF;
        END IF;
      ELSE
        /* Es Posible que este Retirado del Seguro. En ese caso revisamos si estaba en el seguro en la 
        Fecha de Mora */
        OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA);
        FETCH C_SRSGOS_RCBOS
          INTO P_RSGOS_RCBOS;
        IF C_SRSGOS_RCBOS%FOUND THEN
          retirada := 'S';
          RIESGO_PERIODO_ANTERIOR(PERIODOS, :DVA_FCHA_MRA);
        ELSE
          /* Si no se Encuentra en Riesgos Vigentes ni en Riesgos Recibos se revisa si la Solicitud fue Estudiada 
          alguna vez, si es asi se recibe el siniestro */
          BUSCA_ESTUDIO;
        END IF;
      END IF;
    
      -- VERIFICAR SI SOBREPASA LOS DOS MESES ESTIPULADOS COMO MAXIMO PARA INDEMNIZAR
    
      IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA, 'DD')) != 1 THEN
        if (:dva_nmro_slctud >= 1900000 and :dva_nmro_slctud <= 1930000) and
           :GLOBAL.ROL = '9' then
          null;
        else
          -- CASO PARA CUANDO SUPERA LOS DOS MESES LA FECHA DE MORA Y ES UN SINIESTRO FRACCIONADO
          if periodos >= 2 then
          
           if add_months(:dva_fcha_mra,2) >= to_date('15'||to_char(last_day(sysdate)+1,'mmyyyy'),'ddmmyyyy') then
            go_block('vsn');
            LOOP
            	IF PERIODOS = 2 THEN

            		:VSN_PRDOS := 1;
            		:VSN.DRV_DIAS1            := 30;
                :VSN.DRV_FCHA_HSTA1       := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;
                :VSN.DRV_DIAS2            := 0;
                :VSN.DRV_VLOR2            := 0;
                :VSN.DRV_FCHA_DSDE2       := null;
                :VSN.DRV_FCHA_HSTA2       := null;  		
            	ELSE
            		 -- MANTIS 67825 GGM 11/09/2018 CUANDO EL SNSTROS ES FRACCIONADO , LOS PERIODOS SON MAYORES A 2 Y LAS FECHAS DEL MES ESTAN CERRADAS
                	IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM')) THEN
            		  :VSN_PRDOS                := 2;
            		  :VSN.DRV_DIAS1            := 60;
                  :VSN.DRV_FCHA_HSTA1       := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;
                  :VSN.DRV_DIAS2            := 0;
                  :VSN.DRV_VLOR2            := 0;
                  :VSN.DRV_FCHA_DSDE2       := null;
                  :VSN.DRV_FCHA_HSTA2       := null; 
            		ELSE
                  MOSTRAR_MENSAJE('Consulte al administrador del sistema # Periodos: '||periodos||' '||:VSN.DRV_FCHA_DSDE1,'E',TRUE);                         
                END IF;                         
            	END IF;
            	
              IF :SNA_DSCRPCION_ESTDO != 'A' THEN
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
              ELSE
                IF :VSN_CNCPTO_VLOR = '01' THEN
                  :AMS_VLOR_CNSTTDO     := 0;
                  :SNA_VLOR_CNSTTDO     := 0;
                  :SUM_SNA_VLOR_CNSTTDO := 0;
                END IF;
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
              
              END IF;
              :AMS_VLOR_AVSDO     := :AMS_VLOR_CNSTTDO;
              :SNA_VLOR_AVSDO     := :SNA_VLOR_CNSTTDO;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_CNSTTDO;
              IF :VSN_CNCPTO_VLOR = '01' AND
                 :DVA_FCHA_MRA <
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                VALOR_DESFASE   := (:DRV_VLOR_AVSDO) *
                                   (PERIODOS - :VSN_PRDOS - 1);
                :DVA_VLOR_DSFSE := VALOR_DESFASE;
                :DVA_DIAS_DSFSE := ((PERIODOS - :VSN_PRDOS) * 30) - 30;
              ELSIF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := 0;
                :DVA_DIAS_DSFSE := 0;
                VALOR_DESFASE   := 0;
              ELSE
                VALOR_DESFASE := 0;
              END IF;
              :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE;
              IF :DVA_FCHA_MRA <=
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                :VSN.DRV_FCHA_DSDE1 := TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                                               TO_CHAR(add_months(SYSDATE,
                                                                  -2),
                                                       'MM/YYYY'),
                                               'DD/MM/YYYY');
                IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                  :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1);
                  --:VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1);
                  :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1) - 1;
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;
                ELSE
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;
                END IF;
                /*            IF :DVA_FCHA_MRA BETWEEN TO_DATE('01'||TO_CHAR(ADD_MONTHS(SYSDATE,-2),'MMYYYY'),'DDMMYYYY') AND LAST_DAY(ADD_MONTHS(SYSDATE,-2)) THEN
                  IF ADD_MONTHS(:DVA_FCHA_MRA,1) > :SNA_FCHA_AVSO THEN
                   :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1);
                   :VSN.DRV_FCHA_HSTA2 := NULL;
                   :VSN.DRV_FCHA_HSTA1 := NULL;
                  END IF;              
                END IF;              */
              END IF;
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
           
         else
          
            go_block('vsn');
            
            LOOP
               :VSN_PRDOS := 2;
                IF :SNA_DSCRPCION_ESTDO IS NULL OR :SNA_DSCRPCION_ESTDO != 'A'  THEN
                  :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;                	
                  :VSN.DRV_DIAS1             := 60;
                  :VSN.DRV_DIAS2             := 0;
                  :VSN.DRV_VLOR2             := 0;
                  :VSN.DRV_FCHA_DSDE2        := NULL;
                  :VSN.DRV_FCHA_HSTA2        := NULL;  		                 
                ELSE
                  :VSN.DRV_FCHA_DSDE1        := :DVA_FCHA_MRA;
                  :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;                	
                  :VSN.DRV_DIAS1             := 30;
                  :VSN.DRV_DIAS2             := 30;                                 	
                END IF;
                IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL THEN
                  :VSN.DRV_FCHA_DSDE2       := :VSN.DRV_FCHA_HSTA1 + 1;
                  :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1) - 1;  
                  -- MANTIS 42975 GGM 26/02/2016
                  IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN
                  	:VSN.DRV_FCHA_HSTA2     := :VSN.DRV_FCHA_HSTA2 + 1; 
                  END IF;		
                END IF;
              IF :SNA_DSCRPCION_ESTDO != 'A' THEN
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
              ELSE
                IF :VSN_CNCPTO_VLOR = '01' THEN
                  :AMS_VLOR_CNSTTDO     := 0;
                  :SNA_VLOR_CNSTTDO     := 0;
                  :SUM_SNA_VLOR_CNSTTDO := 0;
                END IF;
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
              
              END IF;
              :AMS_VLOR_AVSDO     := :AMS_VLOR_CNSTTDO;
              :SNA_VLOR_AVSDO     := :SNA_VLOR_CNSTTDO;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_CNSTTDO;
              IF :VSN_CNCPTO_VLOR = '01' AND
                 :DVA_FCHA_MRA <
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                VALOR_DESFASE   := (:DRV_VLOR_AVSDO) *
                                   (PERIODOS - :VSN_PRDOS - 1);
                :DVA_VLOR_DSFSE := VALOR_DESFASE;
                :DVA_DIAS_DSFSE := ((PERIODOS - :VSN_PRDOS) * 30) - 30;
              ELSIF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := 0;
                :DVA_DIAS_DSFSE := 0;
                VALOR_DESFASE   := 0;
              ELSE
                VALOR_DESFASE := 0;
              END IF;
              :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE;
              IF :DVA_FCHA_MRA <=
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                :VSN.DRV_FCHA_DSDE1 := TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                                               TO_CHAR(add_months(SYSDATE,
                                                                  -2),
                                                       'MM/YYYY'),
                                               'DD/MM/YYYY');
                IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                  :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1);
                  --:VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1);
                  :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1) - 1;
                  -- MANTIS 42975 GGM 26/02/2016
                  IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN
                  	:VSN.DRV_FCHA_HSTA2 := :VSN.DRV_FCHA_HSTA2  + 1;
                  END IF;
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;
                ELSE
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;
                END IF;
                /*            IF :DVA_FCHA_MRA BETWEEN TO_DATE('01'||TO_CHAR(ADD_MONTHS(SYSDATE,-2),'MMYYYY'),'DDMMYYYY') AND LAST_DAY(ADD_MONTHS(SYSDATE,-2)) THEN
                  IF ADD_MONTHS(:DVA_FCHA_MRA,1) > :SNA_FCHA_AVSO THEN
                   :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1);
                   :VSN.DRV_FCHA_HSTA2 := NULL;
                   :VSN.DRV_FCHA_HSTA1 := NULL;
                  END IF;              
                END IF;              */
              END IF;
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
           end if;
          end if; -- PERIODOS > 2 
        end if; -- DVA_NMRO_SLCTUD NO ESTA EN EL RANGO 
      ELSIF PERIODOS > 1 THEN
      	
        -- PERIODOS >= 2 AND DIAS = 1
        if (:dva_nmro_slctud >= 1900000 and :dva_nmro_slctud <= 1930000) and
           :GLOBAL.ROL = '9' then
          null;
        else
          -- CASO CUANDO SUPERA LOS DOS MESES LA FECHA DE MORA Y ES UN SINIESTRO NO FRACCIONADO
          IF PERIODOS > 2 THEN
        
            go_block('vsn');
            LOOP
              :VSN_PRDOS := 2;
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :AMS_VLOR_CNSTTDO     := 0;
                :SNA_VLOR_CNSTTDO     := 0;
                :SUM_SNA_VLOR_CNSTTDO := 0;
              END IF;
              -- Se vuelve a dejar la asignacion del valor contituido porque no estaba tomado bien los valores en el registro de amntos_snstros.
              -- según pruebas pagos anticipados GGM. 04/02/2013              
              IF :SNA_DSCRPCION_ESTDO IS NULL THEN
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_ASGRDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_ASGRDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_ASGRDO * :VSN_PRDOS);
              ELSE
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
              
              END IF;
              VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS);
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :AMS_VLOR_AVSDO := 0;
              ELSE
                VALOR_DESFASE := 0;
              END IF;
              :AMS_VLOR_AVSDO     := :AMS_VLOR_CNSTTDO;
              :SNA_VLOR_AVSDO     := :SNA_VLOR_CNSTTDO;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_CNSTTDO;
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := VALOR_DESFASE;
                :DVA_DIAS_DSFSE := (PERIODOS - :VSN_PRDOS) * 30;
              END IF;
              :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE;
              IF :VSN.DRV_DIAS2 != 0 THEN
                :VSN.DRV_DIAS2 := :VSN.DRV_DIAS2 - 30;
              END IF;
              :VSN.DRV_FCHA_DSDE1 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA1, -2);
              :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE1 + 1;
              IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA2, -1);
              END IF;
              /*            IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1);
                :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA1,1);
                :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1)-1;
              ELSE
                :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,2)-1;
              END IF;*/
            
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
          END IF;
        end if;
      END IF;
    END IF;
    
    IF V_RESUL THEN   
		    UP_VLDAR_RGSTRO_SNSTRO;
		 END IF;
    
  END;
  :GLOBAL.GENERA := 'N';
  :GLOBAL.PRIMER := 'S';
  GO_ITEM('VSN_CNCPTO_VLOR');
  --  GO_ITEM('DVA_FCHA_MRA');
  :GLOBAL.CAMBIO_FECHA := 'S';
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L12895-L13028 | ANULAR_SINIESTRO
PROCEDURE ANULAR_SINIESTRO(RAMO       VARCHAR2, 
                           POLIZA     IN NUMBER, 
                           SOLICITUD  IN NUMBER,
                           SINIESTRO  IN NUMBER,
                           FECHA_MORA DATE,
                           FECHA_PAGO IN DATE,
                           USUARIO    VARCHAR2,
                           MENSAJE    OUT VARCHAR2)IS
  ESTADO_SINIESTRO VARCHAR2(2);
  RECIBO           NUMBER(1);
  VALOR            NUMBER(18,2);
  PAGOS_AGENCIA    NUMBER;
  
BEGIN
  BEGIN
    SELECT SUM(EST_VLOR_AFNZDO)
      INTO VALOR
      FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO
     WHERE EST_SLCTUD = SOLICITUD
       AND EST_FCHA_MRA = FECHA_MORA
       AND EST_ESTDO_RCBO != 'A'
       AND EST_CDGO_CNCPTO = VPR_CDGO
       AND VPR_ESTDO_CNTA IN ('S','R');  -- mantis 49429 GGM. 12/10/2016
    IF VALOR  >0 THEN
      mostrar_mensaje('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);      
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
    WHEN TOO_MANY_ROWS THEN
      MOSTRAR_MENSAJE('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);      
    WHEN OTHERS THEN
	    MOSTRAR_MENSAJE( 'Error consultando los pagos efectuados '||sqlerrm,'E',TRUE);
  END;
  
  -- Mantis 87936 10/08/2020 GGM.
  BEGIN
    SELECT NVL(SUM(EST_VLOR_CIA),0)
      INTO PAGOS_AGENCIA
      FROM V_ABRESTDCUENTASTT
     WHERE EST_SLCTUD = SOLICITUD
       AND EST_FCHA_MRA = FECHA_MORA
       AND EST_CRTRIO_CNSLTA = 'S'
       AND EST_ESTADO LIKE 'PAGADO%';
     IF NVL(PAGOS_AGENCIA,0)  > 0 THEN
      mostrar_mensaje('Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.','E',TRUE);      
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      null;
    WHEN OTHERS THEN
      mostrar_mensaje('Error consultando los pagos a la inmobiliaria.','E',TRUE);
  END;



  BEGIN
    SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM   = SOLICITUD
       AND SNA_NMRO_SNSTRO = SINIESTRO
       AND SNA_NMRO_PLZA   = POLIZA
       AND SNA_RAM_CDGO    = RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('El siniestro no existe.','E',TRUE);
  END;
  IF ESTADO_SINIESTRO = '02' THEN
    MOSTRAR_MENSAJE('Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.','E',TRUE);
  ELSE
    BEGIN
      UPDATE AVSOS_SNSTROS
         SET SNA_ESTDO_SNSTRO = '06',
             SNA_ESTDO_PGO    = '02'
       WHERE SNA_NMRO_ITEM = SOLICITUD
         AND SNA_NMRO_SNSTRO = SINIESTRO
         AND SNA_NMRO_PLZA   = POLIZA
         AND SNA_RAM_CDGO    = RAMO;
     IF SQL%NOTFOUND THEN
       MOSTRAR_MENSAJE('Error al anular el siniestro','E',TRUE);
     END IF;
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('Error al anular el siniestro','E',TRUE);
    END;
    
      BEGIN
        UPDATE DDAS_VGNTES_ARRNDMNTOS
           SET DVA_ESTDO = '04',
               DVA_USRIO = USUARIO,
               DVA_FCHA_MDFCCION = SYSDATE
         WHERE DVA_NMRO_SLCTUD   = SOLICITUD
           AND DVA_FCHA_MRA  = FECHA_MORA;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al anular la deuda','E',TRUE);
      END;
      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE('Error al anular la deuda','E',TRUE);
      ELSE
        BEGIN 
          UPDATE CASOS_CBRNZA
             SET CSC_ESTDO_CBRANZA = '03',
                 CSC_USRIO = USUARIO,
                 CSC_FCHA_MDFCCION = SYSDATE
           WHERE CSC_NMRO_SLCTUD  = SOLICITUD
             AND CSC_FCHA_MRA     = FECHA_MORA;
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error al anular el caso en cobranza','E',TRUE);
        END;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE( 'Error al anular el caso en cobranza','E',TRUE);
        ELSE
          --TERMINAR LAS LIQUIDACIONES
          BEGIN 
            UPDATE LQDCNES_DTLLE
               SET LQT_ESTDO_LQDCION = '02',
                   LQT_USER          = USUARIO,
                   LQT_FCHA_MDFCCION = SYSDATE
             WHERE LQT_NMRO_SLCTUD  = SOLICITUD
               AND LQT_FCHA_MRA     = FECHA_MORA
               AND LQT_NMRO_SNSTRO  = SINIESTRO
               AND LQT_RAM_CDGO     = RAMO;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al anular las liquidaciones','E',TRUE);           
          END;
        END IF;          
      END IF;
  
  END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2073-L2077 | PRE-QUERY (DVA)
IF :GLOBAL.SOLICITUD IS NOT NULL THEN 
  :DVA_NMRO_SLCTUD := TO_NUMBER(:GLOBAL.SOLICITUD);
  :GLOBAL.SOLICITUD := null; 
END IF;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10569-L10589 | PR_TIPO_DE_PRIMA
PROCEDURE PR_TIPO_DE_PRIMA IS

BEGIN
   DECLARE CURSOR C_trfa_ampros_prdcto  IS SELECT  TAP_TPO_TSA 
           FROM  trfa_ampros_prdcto 
           WHERE TAP_CDGO_AMPRO  = :AMS_CDGO_AMPRO AND        
           TAP_RAM_CDGO          = :AMS_RAM_CDGO   AND       
           TAP_SUC_CDGO          = :parameter.p_codigo_sucursal AND       
           TAP_CIA_CDGO          = :parameter.p_codigo_compañia;
   BEGIN
  
     OPEN C_trfa_ampros_prdcto;  
     FETCH  C_trfa_ampros_prdcto    INTO :AMS.TAP_TPO_TSA;
     IF  C_trfa_ampros_prdcto%NOTFOUND THEN 
        MOSTRAR_MENSAJE('La Tarifa No Existe','I',FALSE);
         :AMS.TAP_TPO_TSA := 'U';
     END IF ;    
   END;

END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6824-L6840 | POST-QUERY (VSN)
BEGIN	

	IF :VSN_PRDOS  > 0 THEN  
	   :VSN.DRV_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO/:VSN_PRDOS;
	   :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO/:VSN_PRDOS;
	END IF;
	:AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
	:AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
	--PR_DESCRIBE_CONCEPTO;
	IF :VPR_TPO_VLOR = 'R' THEN
	 :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
	END IF;
	
	BUSCAR_ASEGURADO;
	
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4205-L4288 | PRE-QUERY (SNA)
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table */
/*   items                                                            */
/* and/or if there are items which may contain nulls as valid values. */
/*    Code to                                                         */
/* restrict the query is added to the default where clause of the     */
/*   block.                                                           */
BEGIN
  DECLARE
    block_id Block := find_block('SNA');
    sub_where VARCHAR2(512);
    def_where VARCHAR2(512);
 
    FUNCTION add_and(
      P_WHERE IN VARCHAR2
    ) RETURN VARCHAR2 IS
    BEGIN
      IF (nvl( NVL(length(P_WHERE), 0), 0) != 0) THEN
        RETURN( P_WHERE || ' AND ');
      ELSE
        RETURN( P_WHERE );
      END IF;
    RETURN NULL; END;
 
  BEGIN
 
    sub_where := NULL;
    IF (:SNA.DSP_CAS_DSCRPCION IS NOT NULL) THEN
      sub_where := add_and( sub_where ) || '(CAS_DSCRPCION LIKE '''||
          :SNA.DSP_CAS_DSCRPCION || ''')';
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((SNA_CAUSA_SNSTRO,
          SNA_RAM_CDGO) IN '||'(SELECT CAS_CDGO_CAUSA, CAS_RAM_CDGO
          '||'FROM CAUSAS_SNSTRO WHERE '|| sub_where || '))';
    END IF;
 
    set_block_property(block_id, DEFAULT_WHERE, def_where);
 
  END;
END;

/* CGSD$GET_SUM_ON_QUERY */
/* This first checks if any of the items contain values, and warns    */
/* the user that the calculated summary will not be accurate. Then it */
/* actually calculates the summary.                                   */
BEGIN
  /* Warn the use if a restrictive query is being executed */
  IF (    :SNA.SNA_NMRO_SNSTRO IS NOT NULL
      OR :SNA.SNA_RAM_CDGO IS NOT NULL
      OR :SNA.SNA_CLSE_PLZA IS NOT NULL
      OR :SNA.SNA_NMRO_PLZA IS NOT NULL
      OR :SNA.SNA_CAUSA_SNSTRO IS NOT NULL
      OR :SNA.DSP_CAS_DSCRPCION IS NOT NULL
      OR :SNA.SNA_FCHA_AVSO IS NOT NULL
      OR :SNA.SNA_VLOR_AVSDO IS NOT NULL
      OR :SNA.SNA_VLOR_CNSTTDO IS NOT NULL
      OR :SNA.SNA_VLOR_SLVMNTO_RCBRO IS NOT NULL) THEN
    message('Warning: Summary data not accurate on restricted queries');
  END IF;

  DECLARE
    CURSOR C IS
      SELECT  sum(SNA_VLOR_AVSDO)
             ,sum(SNA_VLOR_CNSTTDO)
      FROM    AVSOS_SNSTROS
      WHERE   SNA_FCHA_SNSTRO = :DVA.DVA_FCHA_MRA
      AND     SNA_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    :DVA.SUM_SNA_VLOR_AVSDO
           ,:DVA.SUM_SNA_VLOR_CNSTTDO;
    IF C%NOTFOUND THEN
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4578-L4614 | WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO)
BEGIN
DECLARE
MENSAJE VARCHAR2(50); 
PRDO    VARCHAR2(6);
   BEGIN
    IF :SNA_NMRO_PLZA IS NULL THEN
      BEGIN
        SELECT SES_NMRO_PLZA, SES_CLSE_PLZA,SES_RAM_CDGO 
          INTO :SNA_NMRO_PLZA, :SNA_CLSE_PLZA,:SNA_RAM_CDGO
          FROM SLCTDES_ESTDIOS
         WHERE SES_NMRO = :DVA_NMRO_SLCTUD;
        :DVA_NMRO_PLZA := :SNA_NMRO_PLZA;
        :DVA_CLSE_PLZA := :SNA_CLSE_PLZA;
        :DVA_RAM_CDGO  := :SNA_RAM_CDGO;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          MOSTRAR_MENSAJE('La solicitud digitada no existe.','E',FALSE);
      END;
    END IF;
     -- GGM. 13/03/2012 PAGOS ANTICIPADOS
     --:SNA_FCHA_PGO :=  FU_BUSCAR_FCHA_PGO(:SNA_FCHA_AVSO,:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO ,MENSAJE,PRDO );
     BEGIN
       :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
     EXCEPTION
   	   WHEN OTHERS THEN
   	     MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
     END;
     :SNA_PRDO := PRDO;
     IF :SNA_FCHA_PGO IS NULL THEN
        MOSTRAR_MENSAJE('No encontro fecha de pago ..'||sqlerrm,'E',TRUE);
     END IF;
   END;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2662-L2664 | PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA)
:ANT_FCHA_MRA := :DVA_FCHA_MRA;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L12853-L12890 | TRAER_PERIODOS
-- MANTIS 67825 SE ADICIONA EL PARAMETRO DE PERIODO
FUNCTION TRAER_PERIODOS(MORA DATE,MENSAJE OUT VARCHAR2,P_PERIODO  OUT VARCHAR2) RETURN NUMBER IS

 PERIODO_ACTUAL VARCHAR2(6);
 PERIODOS       NUMBER(4):=0;
 DIAS 	      	NUMBER(4);
 FECHA_FINAL  	DATE;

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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CASOS_CBRNZA: CSC_CDGO_CBRDOR!, CSC_NMRO_SLCTUD!, CSC_FCHA_MRA!, CSC_FCHA_ASGNCION!, CSC_FCHA_APRTRA!, CSC_ESTDO_CBRANZA!, CSC_TPO_CBRNZA!, CSC_USRIO!, CSC_FCHA_MDFCCION!
- CAUSAS_SNSTRO: CAS_CDGO_CAUSA!, CAS_RAM_CDGO!, CAS_DSCRPCION!, CAS_USRIO!, CAS_FCHA_MDFCCION!
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- DTLLE_DCMNTOS_SNSTRO: DDS_NMRO_ITEM!, DDS_CODIGO_DOCUMENTO!, DDS_NMRO_PLZA!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- ESTADO_CTA_RCBOS: EST_SLCTUD, EST_FCHA_MRA, EST_PLZA, EST_FCHA_MVTO, EST_TPO_RCBO, EST_VLOR_AFNZDO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_TPO_RFRNCIA, EST_ORGEN_RCDO, EST_ESTDO_RCBO, EST_CDGO_CNCPTO, EST_FCHA_DSDE, EST_FCHA_HSTA
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AMPRO: RRA_CDGO_AMPRO!, RRA_NMRO_CRTFCDO!, RRA_NMRO_ITEM!, RRA_NMRO_PLZA!, RRA_CLSE_PLZA!, RRA_RAM_CDGO!, RRA_NMRO_IDNTFCCION!, RRA_TPO_IDNTFCCION!, RRA_VLOR_ASGRDO_TTAL!, RRA_VLOR_ASGRDO_FLTNTE!, RRA_VLOR_PRMA_NTA!, RRA_VLOR_PRMA_ANUAL!, RRA_FCHA_DSDE_ACTUAL!, RRA_FCHA_HSTA_ACTUAL!, RRA_DIAS_VGNCIA_ACTUAL!, RRA_TPO_TSA!, RRA_TSA_AMPRO!, RRA_PRCNTJE_DDCBLE!, RRA_TPO_DDCBLE!, RRA_MNMO_DDCBLE!, RRA_PRCNTJE_INDCE!, RRA_VLOR_BSE_INDCE!, RRA_USRIO!, RRA_FCHA_MDFCCION!, RRA_PRCNTJE_DSCNTO, RRA_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR: RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NITS: RRN_NMRO_IDNTFCCION!, RRN_TPO_IDNTFCCION!, RRN_NMRO_ITEM!, RRN_NMRO_CRTFCDO!, RRN_NMRO_PLZA!, RRN_CLSE_PLZA!, RRN_RAM_CDGO!, RRN_TPO_NIT!, RRN_USRIO!, RRN_FCHA_MDFCCION!
- RSGOS_RCBOS_NVDAD: REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_SGMNTO: RSG_CODIGO, RSG_SLCTD, RSG_NMRO_IDNTFCCION, RSG_TPO_IDNTFCCION, RSG_TPO_NIT, RSG_ESTADO, RSG_FCHA_MDFCCION, RSG_OBSERVACION
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_NITS: RVN_PRS_NMRO_IDNTFCCION!, RVN_PRS_TPO_IDNTFCCION!, RVN_NMRO_ITEM!, RVN_NMRO_PLZA!, RVN_CLSE_PLZA!, RVN_RAM_CDGO!, RVN_TPO_NIT!, RVN_USRIO!, RVN_FCHA_MDFCCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
- VLRES_AMPRO_PRDCTO: VAR_RAM_CDGO!, VAR_CDGO_AMPRO!, VAR_CNCPTO_VLOR!, VAR_USRIO!, VAR_FCHA_MDFCCION!, VAR_INCLUIR_CRTLA, VAR_TXTO_LMTE_CBRTRA
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- V_ABRESTDCUENTASTT: ID, EST_DSCRPCION, EST_SLCTUD, EST_FCHA_MRA, EST_FCHA_MVTO, EST_FECHA_DESDE, EST_FECHA_HASTA, EST_PRDO, EST_CNCPTO_VLOR, EST_CRTRIO_CNSLTA, EST_VLOR_DDA, EST_VLOR_CIA, EST_VLOR_AFNZDO, EST_ESTADO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_CBRDOR, RCC_TPO_LQDCION
- PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_POLIZA_SIMON IN NUMBER) RETURN VARCHAR2
- PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO(P_CMPNIA IN NUMBER, P_SCCION IN NUMBER, P_RMO IN NUMBER, P_TPO_IDTF_TMDOR IN VARCHAR2, P_IDTFCCION_TMDOR IN NUMBER, P_MNRO_SLCTUD IN NUMBER, P_MNRO_PLZA_SMON OUT NUMBER, P_FCHA_INCIO_VGNCIA OUT DATE, P_FCHA_FNAL_VGNCIA OUT DATE, P_ESTDO_PLZA_SMON OUT VARCHAR2, P_ESTDO_CRNCIA OUT VARCHAR2, P_ESTDO_VGNTE OUT VARCHAR2, P_MNSJE OUT VARCHAR2)
- PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2) RETURN VARCHAR2
- PKG_SINIESTROS.FUN_FCHA_PAGO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(P_SOLICITUD IN NUMBER) RETURN VARCHAR2
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(P_SOLICITUD IN NUMBER) RETURN VARCHAR2
- PK_TERCEROS.CLIENTE_RESTRINGIDO(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)
- PK_TERCEROS.F_NOMBRES(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FU_RESTA_MES30(FECHAFF IN DATE, FECHAII IN DATE, MENSAJE OUT VARCHAR2) RETURN NUMBER
- F_ESBISIESTO(FECHA IN DATE) RETURN VARCHAR2
- F_VALORES_ASEGURADOS(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_AMPARO IN VARCHAR2, P_RAMO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_ASEG OUT VARCHAR2) RETURN NUMBER
- IBUSCA_ARRENDATARIO(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN)
- IBUSCA_POLIZA(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)
