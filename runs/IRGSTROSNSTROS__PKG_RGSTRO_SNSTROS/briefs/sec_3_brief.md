# Brief de la sección 3: ADMSISA.PKG_RGSTRO_SNSTROS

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

### PRC_VALIDAR_ENTRADA_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Obligatorios, tipos y rangos de la consulta.
- Reglas: -
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_ENTRADA_REGISTRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Obligatorios del alta, modificacion o amparo adicional; deduce el modo de la operacion.
- Reglas: -
- Llama a: PRC_SET_ERROR, FUN_ES_AMPARO_ADICIONAL

### PRC_VALIDAR_ENTRADA_ANULACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: La anulacion exige solicitud, mora y siniestro cargados.
- Reglas: RN-046
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_ENTRADA_BORRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Borrar concepto exige siniestro, ramo, amparo, concepto, solicitud y mora.
- Reglas: -
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: FU_VALIDA_SOLICITUD: solicitud valida y sin aviso con la misma solicitud y mora.
- Reglas: RN-011, RN-012
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_POLIZA_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Poliza individual: vigente a la mora y primas pagadas (FUN_VALIDA_PAGO_PLZA <> N).
- Reglas: RN-016, RN-017, RN-NEW-15
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_VALIDAR_POLIZA_NO_PROVISORIA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con poliza SIMON: ni provisoria ni anulada; el error de consulta es bloqueante.
- Reglas: RN-028-A, RN-028-B, RN-NEW-29
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_VALIDAR_FECHA_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: La fecha de aviso no puede ser futura (se rechaza; decision D-02).
- Reglas: RN-021
- Llama a: PRC_SET_ERROR

### PRC_CALCULAR_RANGO_COBRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Rango de cobro: HSTA = ultimo dia del mes de aviso, DSDE = primer dia del mes anterior; en la consulta sin mora, la mora de la deuda vigente mas reciente (DA-37); si no hay, la mora propuesta es DSDE; en amparo adicional mora = aviso.
- Reglas: RN-NEW-23, RN-NEW-24, RN-270
- Llama a: FUN_ES_AMPARO_ADICIONAL

### PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Poliza individual: el mes de HSTA no coincide con el fin de vigencia y HSTA no es anterior a la vigencia final.
- Reglas: RN-029-A, RN-029-B
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_RANGO_FECHA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Mora no anterior a 180 dias, no posterior al aviso y no anterior al ingreso al seguro (FUN_FCHA_INGRSO, amparo 01).
- Reglas: RN-022, RN-023, RN-024
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_VALIDAR_MORA_UNICA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Sin aviso previo con solicitud y mora; mora posterior a la del ultimo siniestro con amparo 01.
- Reglas: RN-025, RN-026
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_PAGO_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: PR_VALIDA_PAGO_ANTERIOR: la mora no cae en un rango ya liquidado en estado 03 (cuenta la ultima coincidencia).
- Reglas: RN-027-A, RN-027-B
- Llama a: PRC_SET_ERROR

### PRC_VERIFICAR_MISMA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: VERIFICAR_SIN_ANTERIOR: reinicia SNSTRO_DOBLE, advierte misma mora (una sola vez) y rechaza recuperacion en cero. Se llama tambien por cada concepto en PRC_ORQ_VALIDAR_CONCEPTOS (DA-36, D-18).
- Reglas: RN-NEW-33, RN-NEW-34
- Llama a: PRC_AGREGAR_ADVERTENCIA, PRC_SET_ERROR

### PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Marca SNSTRO_DOBLE si el aviso del mes anterior tiene mas de 1 periodo en el amparo 01 tipo S.
- Reglas: RN-NEW-35
- Llama a: PRC_SET_ERROR

### PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Marca SNSTRO_DOBLE si hay liquidacion 03 de otra mora, concepto S, origen distinto de N y E, que cubre la mora.
- Reglas: RN-NEW-36
- Llama a: PRC_SET_ERROR

### PRC_RECHAZAR_DOBLE_REPORTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si SNSTRO_DOBLE = S rechaza antes de escribir deuda, aviso, amparos o valores.
- Reglas: RN-031
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_AMPARO_ENTRADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Amparo 02 y 03 no vigentes; el amparo debe existir en AMPROS_PRDCTO con estado V.
- Reglas: RN-263-A, RN-081, RN-263-B, RN-NEW-07
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Amparos adicionales: el aviso ya tiene el amparo 01 y la deuda tiene fecha de desocupacion.
- Reglas: RN-069
- Llama a: PRC_SET_ERROR, FUN_ES_AMPARO_ADICIONAL

### PRC_VALIDAR_CAUSA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Causa por defecto 01; debe existir en CAUSAS_SNSTRO para el ramo (rechaza; D-03).
- Reglas: RN-034, RN-262-A, RN-262-B, RN-NEW-03
- Llama a: PRC_SET_ERROR, PRC_AGREGAR_ADVERTENCIA

### PRC_VALIDAR_VALORES_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: No se crea aviso con avisado y constituido ambos en cero.
- Reglas: RN-032
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_DIRECCION_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solicitud estudiada y sin seguro exige direccion del inmueble.
- Reglas: RN-236
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_DESOCUPACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Calcula PUEDE_DESOCUPAR: N si ya desocupado o sin permiso IDSCPCION (FUN_PERMISO_USUARIO); notifica sin rechazar (DA-19).
- Reglas: RN-067, RN-068
- Llama a: PRC_AGREGAR_ADVERTENCIA

### PRC_VALIDAR_CONCEPTO_PRODUCTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: El concepto existe en VLRES_PRDCTO, esta permitido para ramo y amparo (VLRES_AMPRO_PRDCTO) y define quien provee los valores. Con solicitud no retirada, el filtro de estado de cuenta R aplica solo a los conceptos digitados, no a los que carga el seguro vigente (DA-38).
- Reglas: RN-121, RN-NEW-90, RN-122
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Poliza no SIMON y poliza de desempleo no admiten conceptos de recuperacion R.
- Reglas: RN-083, RN-084
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_CONCEPTO_NO_REGISTRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: El concepto no esta en otro aviso vigente de la misma solicitud y mora (estados 03, 04, 06 excluidos).
- Reglas: RN-123
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_FECHAS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fechas desde y hasta del concepto segun estado de cuenta S u otro.
- Reglas: RN-088, RN-089, RN-090, RN-091-A, RN-091-B
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_PERIODOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: VSN_PRDOS mayor que 0 antes de cualquier division; advierte cambio de periodos del canon en retiro.
- Reglas: RN-NEW-103, RN-086
- Llama a: PRC_SET_ERROR, PRC_AGREGAR_ADVERTENCIA

### PRC_VALIDAR_RECUPERACION_MENSUAL_BASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Concepto S con avisado mensual > constituido en aviso normal exige VPR_VLOR_BSE.
- Reglas: RN-172
- Llama a: PRC_SET_ERROR

### PRC_CALCULAR_TOTALES_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Totales = mensual x periodos; constituido de R = avisado / periodos; con aviso A solo queda el valor inicial: en los conceptos 01 y 02 el constituido es el avisado mensual por los periodos y no el constituido digitado (DA-44, D-42). Un concepto digitado en la entrada (sin VSN) recibe sus totales aqui, tambien 01, RE01 y RE02 (DA-33, D-13).
- Reglas: RN-085, RN-092-A, RN-092-B, RN-171
- Llama a: PRC_SET_ERROR

### PRC_CALCULAR_ACUMULADOS_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Acumulados de amparo, aviso y deuda desde los conceptos recibidos (sin valores previos de pantalla).
- Reglas: RN-NEW-89
- Llama a: -

### PRC_VALIDAR_BORRADO_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: No se borra el concepto de un siniestro objetado ni si existe en recibo de caja I, M o T.
- Reglas: RN-181, RN-182
- Llama a: PRC_SET_ERROR

### PRC_VALIDAR_PAGOS_ANULACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: No se anula con abonos del inquilino, pagos a inmobiliaria o estado de siniestro 02.
- Reglas: RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_VALIDAR_DESFASE_MANUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valor de desfase = (dias/30) x (asegurado 01 + 02); exige valor avisado basico; detecta cambio de dias.
- Reglas: RN-078-A, RN-076, RN-077
- Llama a: PRC_SET_ERROR

### PRC_CALCULAR_ACUMULADOS_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ajusta acumulados de avisado: suma el desfase; si cambio, resta el previo (valor contra valor).
- Reglas: RN-NEW-84
- Llama a: -

### PRC_VALIDAR_COHERENCIA_FECHAS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fecha de aviso del aviso igual a la recibida; en poliza SIMON el dia de mora coincide con el de vigencia inicial.
- Reglas: RN-146, RN-140, RN-141
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_VALIDAR_FECHA_DESDE_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Mantis 68851: con conceptos S, VLDO = N y poliza individual, MIN(LQT_FCHA_DSDE) igual a la mora.
- Reglas: RN-147
- Llama a: PRC_SET_ERROR

### PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: SNA_MARCA_POLIZA y SNA_MARCA_OPERA_SNSTRO con FUN_TIENE_FECHA_SINIDES y mas de 6 meses redondeados.
- Reglas: RN-037-A, RN-037-B
- Llama a: -

### PRC_MARCAR_AVISO_AUMENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: SNA_DSCRPCION_ESTDO = A si VLOR1 y VLOR2 son no nulos, distintos y distintos de cero.
- Reglas: RN-036
- Llama a: -

### PRC_VALIDAR_CONCEPTOS_MINIMOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: El siniestro debe quedar con al menos un concepto (cuenta VLRES_SNSTROS al borrar).
- Reglas: RN-NEW-104
- Llama a: PRC_SET_ERROR

### PRC_ASIGNAR_CONSECUTIVO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Numero de siniestro por ramo con F_NMRCION_SNSTROS si el aviso no lo tiene.
- Reglas: RN-033, RN-204
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_PREPARAR_DATOS_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Defaults del aviso: estados 01 y 00, tipo de cobranza C, valores en cero, herencia de solicitud, mora y poliza; cobrador NULL.
- Reglas: RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45
- Llama a: -

### PRC_PREPARAR_AUDITORIA_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Certificado con BUSCAR_CERTIFICADO; usuario de entrada y SYSDATE; ultimo pago NULL.
- Reglas: RN-NEW-43, RN-NEW-44
- Llama a: PRC_LOG

### PRC_PREPARAR_DATOS_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Defaults de la deuda: desocupacion, ultimo pago y cartas NULL; reportado N; usuario de entrada y SYSDATE.
- Reglas: RN-269-A, RN-269-B
- Llama a: -

### PRC_PREPARAR_DATOS_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: El amparo hereda la clave del aviso; causa del aviso por defecto; pagado 0 y estado 02; auditoria con usuario de entrada.
- Reglas: RN-100, RN-101, RN-102-A, RN-102-B
- Llama a: -

### PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Defaults de VLRES_SNSTROS: claves del amparo, liquidacion 02, fecha de reporte = aviso, estado 02, usuario de entrada.
- Reglas: RN-NEW-92
- Llama a: -

### PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: NRO_SOL: solicitud del arrendatario en ARRNDTRIOS con estado A o V segun principal; error es bloqueante.
- Reglas: RN-NEW-57, RN-NEW-54
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Arma PKG_LQDCN_SNSTROS.T_ENTRADA en G_ENTRADA_LIQUIDACION: usuario, solicitud, siniestro, ramo, mora, amparo y banderas (genera, adicionales, retiro = S si RETIRADA es S o R, cambio de fecha, vldo) siempre; concepto, avisado mensual (DRV), avisado previo y periodo 1, y periodo 2 solo si tiene fecha desde (DA-39), si hay concepto; sin concepto en curso envia CONCEPTO_BORRADO (borrado, DA-32, D-12). Se limpia al empezar. Quien invoca liquidacion envia esta variable (DA-30, D-9).
- Reglas: -
- Llama a: -

### PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si el concepto existe con avisado distinto, invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO (solo lectura) y rechaza si rechaza.
- Reglas: -
- Llama a: PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO, PRC_SET_ERROR

### PRC_CALCULAR_VENCIMIENTO_LIMITE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Vencimiento del limite de cobertura (HIST_LIMITES_COB_INDEM tipo C, ultimo); error o ausencia dejan NULL y se registra en el log.
- Reglas: RN-160, RN-161
- Llama a: PRC_LOG

### PRC_CALCULAR_AJUSTE_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: VALIDA_SEGURO_INDEMNIZA: SUM(AMN_VLOR) contra RVL_VLOR para canon y cuota; decide si hay ajuste.
- Reglas: RN-NEW-101
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_CALCULAR_DEUDA_POR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Valor de deuda por concepto y reparto secuencial de lo pagado afianzado previo.
- Reglas: RN-NEW-97, RN-NEW-98
- Llama a: PRC_LOG

### PRC_CALCULAR_RESERVA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Solo polizas tipo C; reserva = suma de asegurado de conceptos 01 y 02; solo si es distinta de cero.
- Reglas: RN-164, RN-165, RN-166
- Llama a: -

### PRC_CALCULAR_CONCEPTOS_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: CALCULAR_DESFASE: por concepto 01 y 02 del riesgo vigente, RE01 o RE02, valor = (dias/30) x RVL_VLOR y periodos = dias/30.
- Reglas: RN-079-A, RN-200, RN-201, RN-NEW-85
- Llama a: PRC_SET_ERROR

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
- [sección 3] PRC_VALIDAR_ENTRADA_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_ENTRADA_REGISTRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_ENTRADA_ANULACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_ENTRADA_BORRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_POLIZA_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_POLIZA_NO_PROVISORIA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_FECHA_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_RANGO_COBRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_RANGO_FECHA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_MORA_UNICA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_PAGO_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VERIFICAR_MISMA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_RECHAZAR_DOBLE_REPORTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_AMPARO_ENTRADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_CAUSA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_VALORES_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_DIRECCION_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_DESOCUPACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_CONCEPTO_PRODUCTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_CONCEPTO_NO_REGISTRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_FECHAS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_PERIODOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_RECUPERACION_MENSUAL_BASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_TOTALES_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_ACUMULADOS_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_BORRADO_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_PAGOS_ANULACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_DESFASE_MANUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_ACUMULADOS_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_COHERENCIA_FECHAS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_FECHA_DESDE_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_MARCAR_AVISO_AUMENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_CONCEPTOS_MINIMOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_ASIGNAR_CONSECUTIVO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_PREPARAR_DATOS_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_PREPARAR_AUDITORIA_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_PREPARAR_DATOS_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_PREPARAR_DATOS_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_VENCIMIENTO_LIMITE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_AJUSTE_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_DEUDA_POR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_RESERVA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 3] PRC_CALCULAR_CONCEPTOS_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)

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

- D-02: RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NEW-25, RN-235, RN-268, RN-NEW-33. PROPUESTA ACEPTADA: RN-021 se rechaza (C_ERR_FECHA_AVISO_FUTURA). RN-NEW-25, RN-235 y RN-NEW-33 solo advierten, como la forma. Confirmar con negocio.
- D-03: RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo. PROPUESTA ACEPTADA: Se rechaza (C_ERR_CAUSA_NO_EXISTE). En la consulta solo advierte (RN-NEW-03).
- D-04: Mora en amparos adicionales: RN-NEW-23 y RN-NEW-24 piden mora = fecha de aviso, pero DA-19 prohibe cambiar mora y deuda del aviso al agregar un amparo. PROPUESTA ACEPTADA: Se conserva la mora del aviso existente y la fecha de aviso del amparo adicional se informa en P_FCHA_AVISO sin tocar la deuda. Pendiente de verificar con datos.
- D-09: VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-93 no confirma que se escriban. PROPUESTA ACEPTADA: Se validan como entrada (RN-088 a RN-091) y se usan para los periodos; el INSERT las escribe solo si el aprobador confirma. Por defecto no se escriben.
- D-10: Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA), SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR, CGDV$ y CGFK$ (de la forma). PROPUESTA ACEPTADA: F_POLIZA_PROVISORIA es unidad interna de la forma: reimplementar con la rutina SIM_* solo si existe en la base; confirmar nombre y firma antes de generar.
- D-17: Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-NEW-36, RN-NEW-101 (TOO_MANY_ROWS), RN-NEW-97 (VSN_CDGO_AMPRO <> 01), RN-NEW-99 (WHERE sin mora y VLD_NMRO_PGOS = 1), RN-NEW-100 (cuenta con items). PROPUESTA ACEPTADA: Se replican salvo lo que fijan DA-05 a DA-09, DA-11 y DA-17. RN-NEW-100 y RN-152 cuentan con los parametros de la operacion.

## Reglas a implementar

### RN-011 (directa, validacion_campo, F3)
- Descripción: Al salir de DVA_NMRO_SLCTUD la solicitud debe ser válida según FU_VALIDA_SOLICITUD; si no, se informa y se aborta (raise TRUE).
- Regla: IF NOT FU_VALIDA_SOLICITUD THEN MOSTRAR_MENSAJE('La Solicitud Es Invalida ','E',TRUE)
- Mensaje: La Solicitud Es Invalida 
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) (fmt:L2253-L2376)
- Nota del clasificador: La solicitud debe ser válida según FU_VALIDA_SOLICITUD.

### RN-012 (directa, estado, F3)
- Descripción: Si la deuda '01' existente ya tiene un aviso con la misma solicitud y fecha de mora, la solicitud es inválida (P_VALIDA := FALSE). El mensaje es 'E' con FALSE, no levanta excepción por sí mismo; el rechazo lo produce el retorno FALSE de la función.
- Regla: SELECT SNA_NMRO_SNSTRO INTO SIN FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = FECHA_MORA (fila encontrada) -> P_VALIDA := FALSE
- Mensaje: Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: <fecha>
- Tablas: DDAS_VGNTES_ARRNDMNTOS, AVSOS_SNSTROS, AMPROS_SNSTROS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Ya existe aviso con la misma solicitud y fecha de mora: solicitud inválida. Mensaje 'E' con FALSE, el rechazo lo da el retorno FALSE.

### RN-016 (directa, estado, F3)
- Descripción: Póliza individual ('I') cuya vigencia actual termina en o antes de la fecha de mora no admite siniestros (raise TRUE). La rama previa ESTADO NOT IN ('V','P') quedó en NULL con el mensaje comentado, por lo que el estado de la póliza no bloquea.
- Regla: IF :TIPO_POLIZA = 'I' THEN IF ESTADO NOT IN ('V','P') THEN null; ELSIF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.
- Tablas: PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Póliza individual con vigencia terminada a la fecha de mora no admite siniestro.

### RN-017 (directa, estado, F3)
- Descripción: Póliza individual con póliza SIMON no nula: PKG_OPERACION.FUN_VALIDA_PAGO_PLZA debe devolver distinto de 'N' (primas pagadas); con 'N' se bloquea (raise TRUE). Con SNA_POLIZA_SIMON nula no se valida. Código del paquete no visible.
- Regla: IF :SNA_POLIZA_SIMON IS NOT NULL THEN V_PAGO := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(:SNA_POLIZA_SIMON); IF V_PAGO = 'N' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas. 
- Tablas: PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Póliza individual con SIMON: primas pagadas (FUN_VALIDA_PAGO_PLZA <> 'N'). Paquete externo sin código visible.

### RN-021 (adaptada, validacion_campo, F4)
- Descripción: La fecha de aviso no puede ser futura. El mensaje es 'E' con FALSE: informa pero no bloquea.
- Regla: Si fecha de aviso > SYSDATE se rechaza con 'La Fecha de Aviso no Puede ser Mayor a la Fecha Actual'.
- Mensaje: La Fecha de Aviso no Puede ser  Mayor a la Fecha Actual
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2412-L2428)
- Nota del clasificador: Hallazgo: la forma usa 'E' con FALSE y no bloquea; decisión pendiente de la persona si se replica (aviso) o se corrige (bloqueo).

### RN-022 (directa, validacion_campo, F4)
- Descripción: La fecha de mora no puede ser anterior a SYSDATE - 180 días (el mensaje dice 6 meses). Raise TRUE.
- Regla: IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La Fecha de Mora no Puede ser menor a 6 meses
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2668-L2681)
- Nota del clasificador: H: compara SYSDATE-180 días y el mensaje dice 6 meses; decisión pendiente de la persona.

### RN-023 (directa, validacion_campo, F4)
- Descripción: La fecha de mora no puede ser posterior a la fecha de aviso (raise TRUE). Si no lo es, se invoca VERIFICAR_SIN_ANTERIOR. Cualquier excepción del trigger se informa con SQLERRM y aborta.
- Regla: IF :DVA_FCHA_MRA > :DRV_FCHA_AVISO THEN MOSTRAR_MENSAJE(...,'E',TRUE) ELSE VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(SQLERRM,'E',TRUE)
- Mensaje: La Fecha de Mora no Puede ser  Mayor a la Fecha de Aviso
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2668-L2681)
- Nota del clasificador: Fecha de mora no puede ser posterior a la de aviso; luego VERIFICAR_SIN_ANTERIOR.

### RN-024 (directa, validacion_campo, F4)
- Descripción: La fecha de mora no puede ser anterior a la fecha de ingreso al seguro (Mantis 5151, GGM 20/02/2012). FUN_FCHA_INGRSO se invoca con solicitud, :SNA.SNA_NMRO_PLZA, :DVA_CLSE_PLZA, :PARAMETER.P_CODIGO_RAMO y amparo '01'. Código de FUN_FCHA_INGRSO no visible. Raise TRUE.
- Regla: FECHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(:DVA.DVA_NMRO_SLCTUD,:SNA.SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:PARAMETER.P_CODIGO_RAMO,'01')); IF TRUNC(:DVA_FCHA_MRA) < FECHA_INGRESO THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro
- Tablas: -
- Origen: KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2685-L2755)
- Nota del clasificador: Fecha de mora no menor a la fecha de ingreso al seguro (Mantis 5151); amparo '01' y ramo del parámetro deben ser configurables.

### RN-025 (directa, estado, F4)
- Descripción: No puede existir ya un aviso con la misma solicitud y fecha de mora (raise TRUE).
- Regla: SELECT 'S' INTO EXISTE FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA (fila encontrada)
- Mensaje: El siniestro ya ha sido ingresado. Existe el número de la solicitud y la fecha de mora creados.
- Tablas: AVSOS_SNSTROS
- Origen: KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2685-L2755)
- Nota del clasificador: No puede existir aviso con la misma solicitud y fecha de mora.

### RN-026 (adaptada, estado, F4)
- Descripción: SPPC 31/10/2023: la fecha de mora debe ser posterior a la del último siniestro de la solicitud con amparo básico '01' (join AVSOS_SNSTROS y AMPROS_SNSTROS). Si no, informa con FALSE y ejecuta EXIT_FORM(NO_COMMIT,FULL_ROLLBACK).
- Regla: Si la fecha de mora <= última mora de siniestros con amparo '01' de la solicitud, rechazar con 'Existe un siniestro con fecha de mora mas reciente <fecha>. No se puede grabar este siniestro.' y deshacer la transacción.
- Mensaje: Existe un siniestro con fecha de mora  mas reciente <ultima_fecha_mora>. No se puede grabar este siniestro.
- Tablas: AVSOS_SNSTROS, AMPROS_SNSTROS
- Origen: KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2685-L2755)
- Nota del clasificador: EXIT_FORM(NO_COMMIT,FULL_ROLLBACK) pasa a rollback y error. Mensaje 'E' con FALSE.

### RN-027-A (adaptada, estado, F4)
- Descripción: El rango de la fecha de mora no puede estar ya pagado por un siniestro anterior: PR_VALIDA_PAGO_ANTERIOR = 'S' bloquea (raise TRUE) y CLEAR_FORM(no_commit, full_rollback), que no levanta excepción.
- Regla: Si PR_VALIDA_PAGO_ANTERIOR = 'S' rechazar con 'El rango de la fecha ya ha sido pagado en otro siniestro' y deshacer la transacción.
- Mensaje: El rango de la fecha ya ha sido pagado en otro siniestro
- Tablas: -
- Origen: KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2685-L2755)
- Nota del clasificador: CLEAR_FORM pasa a rollback y error.

### RN-027-B (directa, calculo, F4)
- Descripción: PR_VALIDA_PAGO_ANTERIOR recorre liquidaciones con estado '03' de la solicitud con fecha de mora anterior a la dada y origen de valor no en ('V','E','N','A','R'), ordenadas por LQT_FCHA_DSDE. Si la fecha cae en el rango [DSDE,HSTA] devuelve 'S', salvo que el valor sea menor o igual a 0 (entonces 'N'). Cada coincidencia posterior sobrescribe la anterior, por lo que solo cuenta la última.
- Regla: select lqt_fcha_dsde,lqt_fcha_hsta,vlq_vlor from lqdcnes_dtlle,vlres_lqdcion where lqt_nmro_slctud = solicitud and lqt_fcha_mra < fecha_snstro and lqt_estdo_lqdcion = '03' and vlq_orgen not in ('V','E','N','A','R') order by lqt_fcha_dsde; IF trunc(fecha_snstro) between trunc(fechad) and trunc(fechah) THEN esta := 'S'; IF valor <= 0 THEN esta := 'N'
- Mensaje: -
- Tablas: LQDCNES_DTLLE, VLRES_LQDCION
- Origen: PR_VALIDA_PAGO_ANTERIOR (fmt:L14952-L14991)
- Nota del clasificador: PR_VALIDA_PAGO_ANTERIOR: solo cuenta la última coincidencia (sobrescritura); decisión de la persona.

### RN-028-A (directa, estado, F4)
- Descripción: Si hay póliza SIMON, F_POLIZA_PROVISORIA(3,37,486,...) no debe devolver 'S': la póliza provisoria no admite siniestro (raise TRUE). Constantes 3/37/486 embebidas. F_POLIZA_PROVISORIA llama SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA; ante cualquier excepción informa y aborta.
- Regla: V_PROVISORIA := F_POLIZA_PROVISORIA(3,37,486,:SNA_POLIZA_SIMON,V_TERMOK,V_ANUPOL); IF V_PROVISORIA = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La Póliza esta provisoria no puede ingresar el siniestro. Verifique con Emisión 
- Tablas: PLZAS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) / F_POLIZA_PROVISORIA (fmt:L2432-L2626; fmt:L15247-L15263)
- Nota del clasificador: Póliza provisoria no admite siniestro. Constantes 3/37/486 deben ser parámetro configurable.

### RN-028-B (directa, estado, F4)
- Descripción: Si hay póliza SIMON, la marca V_ANUPOL devuelta por F_POLIZA_PROVISORIA no debe ser 'S': la póliza anulada no admite siniestro (raise TRUE).
- Regla: IF V_ANUPOL = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La Póliza esta Anulada no puede ingresar el siniestro. Verifique con Emisión 
- Tablas: PLZAS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) / F_POLIZA_PROVISORIA (fmt:L2432-L2626; fmt:L15247-L15263)
- Nota del clasificador: Póliza anulada no admite siniestro.

### RN-029-A (directa, estado, F4)
- Descripción: Póliza individual (TIPO_POLIZA = 'I'), pagos anticipados (GGM 05/12/2012): el mes de DVA_FCHA_HSTA no puede coincidir con el mes de fin de vigencia (raise TRUE). TIPO_POLIZA y VIGENCIA_FINAL solo se cargan en FU_VALIDA_SOLICITUD (F3); en una consulta están NULL y la regla no aplica.
- Regla: IF :TIPO_POLIZA = 'I' AND TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') = TO_CHAR(:VIGENCIA_FINAL,'MMYYYY') THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La fecha de terminación de la vigencia de la póliza es : <VIGENCIA_FINAL>
- Tablas: PLZAS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Póliza individual: mes de HSTA no puede coincidir con mes de fin de vigencia. Solo aplica con TIPO_POLIZA/VIGENCIA_FINAL cargados (registro).

### RN-029-B (directa, estado, F4)
- Descripción: Póliza individual: si el mes de DVA_FCHA_HSTA no coincide con el de fin de vigencia, DVA_FCHA_HSTA no puede ser anterior a VIGENCIA_FINAL (raise TRUE).
- Regla: IF :TIPO_POLIZA = 'I' AND TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') != TO_CHAR(:VIGENCIA_FINAL,'MMYYYY') AND TRUNC(:DVA_FCHA_HSTA) < TRUNC(:VIGENCIA_FINAL) THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: La fecha de terminación de la vigencia de la póliza es : <VIGENCIA_FINAL>
- Tablas: PLZAS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Póliza individual: HSTA no anterior a VIGENCIA_FINAL.

### RN-031 (adaptada, estado, F5)
- Descripción: Antes de insertar un aviso SNA fuera de modo QUERY se rechaza el siniestro doblemente reportado (SNSTRO_DOBLE='S').
- Regla: Antes de insertar cualquier registro del aviso (deuda, aviso, amparos, valores), si se detectó doble reporte (R-G1-077/078), rechazar con 'El siniestro esta siendo doblemente reportado'. En la API siempre es alta (no hay modo QUERY).
- Mensaje: El siniestro esta siendo doblemente reportado
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Depende de SYSTEM.FORM_STATUS y SNSTRO_DOBLE; RN-031 aplica a PRE-INSERT de DVA, SNA, AMS y VSN.

### RN-032 (directa, validacion_campo, F5)
- Descripción: No se crea un aviso cuando el valor avisado y el constituido son ambos cero.
- Regla: :SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO = 0
- Mensaje: No Puede Crear un Siniestro con Valores en Cero
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: No se crea aviso con valor avisado y constituido ambos en cero.

### RN-033 (directa, calculo, F5)
- Descripción: El número de siniestro se asigna por ramo con la función de numeración f_nmrcion_snstros. Si falla, se informa el error del consecutivo y se detiene.
- Regla: :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)
- Mensaje: 	Error en el consecutivo del siniestro..||SQLERRM
- Tablas: -
- Origen: ACT_CONSEC (fmt:L10821-L10829)
- Nota del clasificador: Número de siniestro por ramo con f_nmrcion_snstros; error del consecutivo detiene.

### RN-034 (directa, calculo, F5)
- Descripción: La causa del siniestro toma el valor por defecto '01' si viene nula.
- Regla: :SNA_CAUSA_SNSTRO IS NULL -> :SNA_CAUSA_SNSTRO := '01'
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Causa por defecto '01' si viene nula; el valor debe ser parámetro configurable.

### RN-035-A (directa, estado, F5)
- Descripción: Estados y tipo de cobranza iniciales del aviso nuevo.
- Regla: :SNA_ESTDO_SNSTRO := '01'; :SNA_ESTDO_PGO := '00'; :SNA_TPO_CBRNZA := 'C'
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Estados iniciales '01', '00' y tipo de cobranza 'C'; son constantes embebidas, configurables.

### RN-035-B (directa, calculo, F5)
- Descripción: Valores pagado, gastos y salvamento/recobro inician en cero.
- Regla: :SNA_VLOR_PGDO := 0; :SNA_VLOR_GSTOS := 0; :SNA_VLOR_SLVMNTO_RCBRO := 0
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Valores pagado, gastos y salvamento inician en cero.

### RN-036 (directa, calculo, F5)
- Descripción: Marca de aumento de valor asegurado: SNA_DSCRPCION_ESTDO se pone 'A' si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos entre sí y distintos de cero; si no, queda NULL.
- Regla: (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) AND (:DRV_VLOR1<>0 AND :DRV_VLOR2<>0) -> :SNA.SNA_DSCRPCION_ESTDO := 'A'; antes se asigna NULL
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Marca 'A' de aumento si DRV_VLOR1 y DRV_VLOR2 son no nulos, distintos y distintos de cero. DRV_VLOR1/2 pasan a valores calculados por el paquete.

### RN-037-A (directa, calculo, F5)
- Descripción: Póliza de desempleo (GGM 29/01/2018): SNA_MARCA_POLIZA copia :MARCA_POLIZA. Se consulta la fecha del último siniestro de desempleo de la solicitud.
- Regla: :SNA_MARCA_POLIZA := :MARCA_POLIZA; V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(:DVA_NMRO_SLCTUD)
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: SNA_MARCA_POLIZA = MARCA_POLIZA y fecha del último siniestro de desempleo.

### RN-037-B (directa, calculo, F5)
- Descripción: SNA_MARCA_OPERA_SNSTRO = 'S' solo si la póliza es de desempleo, el período de carencia es 'SI' y no hay siniestro de desempleo previo o han pasado más de 6 meses (redondeados) entre la fecha de aviso y el previo. En cualquier otro caso 'N'.
- Regla: :SNA_MARCA_POLIZA = 'D' AND :PRDO_CARENCIA = 'SI' AND (V_FECHA IS NULL OR ROUND(MONTHS_BETWEEN(:DRV_FCHA_AVISO,V_FECHA),0) > 6) -> 'S' ELSE 'N'
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: SNA_MARCA_OPERA_SNSTRO='S' con póliza 'D', carencia 'SI' y más de 6 meses redondeados. El ROUND puede dejar 6,4 meses fuera.

### RN-043 (directa, estado, F5)
- Descripción: Anular: no se anula si la suma de valores afianzados de recibos no anulados de conceptos con VPR_ESTDO_CNTA S o R es mayor que 0 (mantis 49429, GGM 12/10/2016).
- Regla: SELECT SUM(EST_VLOR_AFNZDO) INTO VALOR FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_ESTDO_RCBO != 'A' AND EST_CDGO_CNCPTO = VPR_CDGO AND VPR_ESTDO_CNTA IN ('S','R'); IF VALOR > 0
- Mensaje: El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.
- Tablas: ESTADO_CTA_RCBOS, VLRES_PRDCTO
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anular: bloquea si hay abonos de recibos no anulados de conceptos S o R (mantis 49429).

### RN-044 (directa, estado, F5)
- Descripción: Anular: no se anula si ya se pagó a la inmobiliaria (Mantis 87936, GGM 10/08/2020). Suma EST_VLOR_CIA en V_ABRESTDCUENTASTT con criterio de consulta 'S' y estado que empieza por 'PAGADO'.
- Regla: SELECT NVL(SUM(EST_VLOR_CIA),0) INTO PAGOS_AGENCIA FROM V_ABRESTDCUENTASTT WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_CRTRIO_CNSLTA = 'S' AND EST_ESTADO LIKE 'PAGADO%'; IF NVL(PAGOS_AGENCIA,0) > 0
- Mensaje: Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.
- Tablas: V_ABRESTDCUENTASTT
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anular: bloquea si hay pagos a la inmobiliaria (Mantis 87936).

### RN-045 (directa, estado, F5)
- Descripción: Anular: no se anula si el estado del siniestro es '02' (el código asociado a pagos efectuados; su significado vive en CG_REF_CODES).
- Regla: ESTADO_SINIESTRO = '02'
- Mensaje: Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.
- Tablas: AVSOS_SNSTROS
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anular: bloquea si el estado del siniestro es '02' (pagos efectuados).

### RN-046 (directa, precondicion, F5)
- Descripción: El botón ANULAR exige solicitud y fecha de mora cargadas; si no, informa y detiene.
- Regla: :DVA_NMRO_SLCTUD IS NOT NULL AND :DVA_FCHA_MRA IS NOT NULL
- Mensaje: Debe escoger primero el siniestro que desea anular.
- Tablas: -
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) (fmt:L1141-L1154)
- Nota del clasificador: Anular exige solicitud y fecha de mora informadas.

### RN-067 (adaptada, estado, F8)
- Descripción: No se puede desocupar un inmueble ya desocupado; solo informa (I, FALSE) y no abre IDSCPCION.
- Regla: Si DVA_FCHA_DSCPCION no es nula, rechazar la desocupación con 'El Inmueble Ya Fue Desocupado'.
- Mensaje: El Inmueble Ya Fue Desocupado 
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) (fmt:L1351-L1403)
- Nota del clasificador: Mensaje 'I' con FALSE y no abre IDSCPCION; en la API pasa a rechazo o advertencia, decisión de la persona.

### RN-068 (adaptada, seguridad, F8)
- Descripción: El botón DESOCUPA exige permiso sobre la forma IDSCPCION. Sin permiso se restaura el encabezado, el foco va a DVA_NMRO_SLCTUD y se detiene.
- Regla: Si FUN_PERMISO_USUARIO(usuario de entrada,'IDSCPCION') devuelve 'N', rechazar con 'No existe permiso asignados para esta opción'.
- Mensaje: No existe permiso asignados para esta opción
- Tablas: -
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) (fmt:L1351-L1403)
- Nota del clasificador: Usuario viene de P_CODIGO_USUARIO (parámetro de la API); nombre de forma 'IDSCPCION' embebido.

### RN-069 (directa, precondicion, F8)
- Descripción: Los amparos 02, 03, 04 y 05 exigen inmueble desocupado. Además, al validarlos GLOBAL.ADICIONALES pasa a 'S'. Después se llama PR_TIPO_DE_PRIMA.
- Regla: :AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL
- Mensaje: El Inmueble debe estar Desocupado para Recibir este Amparo
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) (fmt:L5821-L5845)
- Nota del clasificador: Amparos '02' a '05' exigen inmueble desocupado (DVA_FCHA_DSCPCION no nula). Cubre también R-G3-005.

### RN-076 (directa, calculo, F12)
- Descripción: Al validar los dias de desfase se calcula el valor de desfase como (DVA_DIAS_DSFSE/30) por la suma del valor asegurado del canon ('01') y de la cuota ('02'), obtenidos con F_VALORES_ASEGURADOS (amparo '01'). El nombre dice dias pero el comentario de columna dice meses (gotcha 5 de F12).
- Regla: :DVA_VLOR_DSFSE := (:DVA_DIAS_DSFSE/30) * (F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'01',ASEG) + F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'02',ASEG))
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) (fmt:L2797-L2810)
- Nota del clasificador: Valor de desfase = (DIAS_DSFSE/30) * (valor asegurado '01' + '02') con F_VALORES_ASEGURADOS. Hallazgo: el nombre dice días y el comentario de columna dice meses; decisión de la persona.

### RN-077 (adaptada, estado, F12)
- Descripción: Solo si el registro DVA esta CHANGED y los dias de desfase cambiaron respecto del valor previo (ANT_DIAS_DSFSE, guardado en PRE-TEXT-ITEM) se recalculan los conceptos de recuperacion llamando CALCULAR_DESFASE.
- Regla: Si los días de desfase recibidos difieren de los almacenados, se recalculan los conceptos de recuperación con CALCULAR_DESFASE.
- Mensaje: -
- Tablas: VLRES_SNSTROS, VLRES_DDAS
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) (fmt:L2797-L2810)
- Nota del clasificador: RECORD_STATUS y ANT_DIAS_DSFSE pasan a comparación con el valor guardado en BD.

### RN-078-A (adaptada, precondicion, F12)
- Descripción: Para registrar manualmente el valor de recuperacion (cambio de DVA_VLOR_DSFSE en registro CHANGED) el siniestro debe tener valor avisado del amparo basico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01', ramo del aviso). Si no existe, informa (no bloquea) y revierte DVA_DIAS_DSFSE al valor previo.
- Regla: Para registrar manualmente el valor de recuperación debe existir valor avisado del amparo básico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01'); si no, rechazar con 'El Siniestro No Tiene el Valor Avisado para el Amparo Basico' y conservar los días previos.
- Mensaje: El Siniestro No Tiene el Valor Avisado para el Amparo Basico
- Tablas: RSGOS_VGNTES_AVLOR
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) (fmt:L2853-L2926)
- Nota del clasificador: La forma informa y revierte DVA_DIAS_DSFSE sin bloquear; decisión de la persona entre aviso y bloqueo.

### RN-079-A (directa, calculo, F12)
- Descripción: CALCULAR_DESFASE recorre los valores asegurados vigentes (conceptos '01' y '02', amparo '01', ramo del aviso) y fija como concepto de recuperacion RE01 para el canon y RE02 para la cuota. Cada fila de VLRES_SNSTROS lleva VSN_LQDCION '02', VSN_ESTDO '02', valor constituido 0 y VSN_PRDOS = DVA_DIAS_DSFSE/30 (sin redondeo).
- Regla: SELECT RVL_CNCPTO_VLOR, RVL_VLOR, DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02') REC FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVL_CNCPTO_VLOR IN ('01','02') AND RVL_CDGO_AMPRO = '01' AND RVL_RAM_CDGO = :SNA_RAM_CDGO
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR, VLRES_SNSTROS
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: CALCULAR_DESFASE: RE01 para canon '01' y RE02 para cuota; VSN_PRDOS = DIAS/30 sin redondeo.

### RN-081 (directa, validacion_campo, F9)
- Descripción: Al validar AMS_CDGO_AMPRO, si la descripcion del amparo (DSP_APR_DSCRPCION) no fue traida por la LOV, se valida que el amparo exista invocando CGFK$CHK_AMS_AMS_APR_FK; NO_DATA_FOUND levanta error. Otras excepciones van a CGTE$OTHER_EXCEPTIONS.
- Regla: IF :AMS.DSP_APR_DSCRPCION IS NULL THEN CGFK$CHK_AMS_AMS_APR_FK(TRUE); EXCEPTION WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: EL Codigo de Amparo no Existe
- Tablas: AMPROS_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) (fmt:L5821-L5845)
- Nota del clasificador: El código de amparo debe existir en AMPROS_PRDCTO; si no, error.

### RN-083 (directa, validacion_campo, F11)
- Descripción: Al validar el concepto VSN, si la poliza no es SIMON (cuenta de PLZAS con NVL(POL_POLIZA_SIMON,0) = 0 devuelve 0 filas) y el concepto es de recuperacion (VPR_ESTDO_CNTA = 'R'), se rechaza. Nota (gotcha 2): EXISTE solo se asigna dentro del IF EXISTE_P = 0.
- Regla: SELECT COUNT(8) INTO EXISTE_P FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA AND NVL(POL_POLIZA_SIMON,0) = 0; IF NVL(EXISTE_P,0) = 0 THEN SELECT COUNT(8) INTO EXISTE FROM VLRES_PRDCTO WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'R'; IF NVL(EXISTE,0) > 0
- Mensaje: La póliza fue expedida en SIMON, no le puede ingresar conceptos de recuperación
- Tablas: PLZAS, VLRES_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) (fmt:L7175-L7230)
- Nota del clasificador: Póliza no SIMON no admite conceptos de recuperación 'R'. Hallazgo: EXISTE solo se asigna dentro del IF (gotcha 2).

### RN-084 (directa, validacion_campo, F11)
- Descripción: Poliza de desempleo (MARCA_POLIZA = 'D') no admite conceptos de recuperacion. EXISTE se asigna solo cuando EXISTE_P = 0, por lo que en la practica el bloqueo aplica unicamente a polizas sin SIMON; si EXISTE queda NULL el chequeo nunca dispara (gotchas 2 y 3 de F11).
- Regla: :MARCA_POLIZA = 'D' AND NVL(EXISTE,0) > 0
- Mensaje: La Solicitud tiene póliza de Desempleo, no le puede ingresar conceptos de recuperación
- Tablas: VLRES_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) (fmt:L7175-L7230)
- Nota del clasificador: Póliza de desempleo ('D') no admite conceptos de recuperación. Hallazgo: EXISTE puede quedar NULL y el chequeo no dispara (gotchas 2 y 3 de F11).

### RN-085 (directa, calculo, F11)
- Descripción: Al validar VSN_PRDOS, si el concepto es distinto de '01' los totales son valor mensual por periodos (VSN_VLOR_AVSDO = DRV_VLOR_AVSDO x VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO x VSN_PRDOS). AMS, SNA y DVA (SUM_SNA) se ajustan restando el valor previo (SVE_VSN_*, guardado en PRE-TEXT-ITEM) y sumando el nuevo.
- Regla: :VSN_CNCPTO_VLOR != '01'
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) (fmt:L7283-L7326)
- Nota del clasificador: Concepto distinto de '01': totales = valor mensual x VSN_PRDOS; acumulados se ajustan con el valor previo.

### RN-086 (adaptada, validacion_campo, F11)
- Descripción: El canon ('01') normalmente se paga en 2 periodos. Cambiar los periodos a un valor distinto de 2 y de 0 sin cambio de fecha de mora (CAMBIO_FECHA = 'N') solo informa: con RETIRO = 'S' y SNA_DSCRPCION_ESTDO NULL muestra mensaje informativo (tipo I, FALSE, no bloquea); con RETIRO = 'N' y SNA_DSCRPCION_ESTDO = 'A' no hace nada. La rama antigua que pedia cambiar la fecha de mora esta comentada.
- Regla: Si el canon '01' se informa con períodos distintos de 2 y 0, sin cambio de fecha de mora, retiro y sin marca 'A', el resultado incluye la advertencia 'No puede cambiar los períodos. El sistema ha detectado un retiro del seguro.'; con RETIRO='N' y marca 'A' no hace nada.
- Mensaje: No puede cambiar los períodos. El sistema ha detectado un retiro del seguro.
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) (fmt:L7283-L7326)
- Nota del clasificador: Mensaje 'I' con FALSE; depende de CAMBIO_FECHA y RETIRO (pantalla).

### RN-088 (directa, validacion_campo, F11)
- Descripción: Para conceptos cuyo estado de cuenta es 'S' (VLRES_PRDCTO.VPR_ESTDO_CNTA), VSN_FCHA_DSDE debe ser igual a la fecha de mora.
- Regla: :VSN_FCHA_DSDE IS NOT NULL AND EXISTE > 0 (SELECT COUNT(8) FROM VLRES_PRDCTO WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'S') AND :VSN_FCHA_DSDE != :DVA_FCHA_MRA
- Mensaje: La fecha desde no puede ser diferente a la fecha mora
- Tablas: VLRES_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE) (fmt:L7678-L7699)
- Nota del clasificador: Para conceptos con estado de cuenta 'S', VSN_FCHA_DSDE debe ser igual a la mora.

### RN-089 (directa, validacion_campo, F11)
- Descripción: Para los demas conceptos (estado de cuenta distinto de 'S'), VSN_FCHA_DSDE no puede ser futura.
- Regla: :VSN_FCHA_DSDE IS NOT NULL AND NVL(EXISTE,0) = 0 AND :VSN_FCHA_DSDE > trunc(SYSDATE)
- Mensaje: La fecha desde no puede ser mayor a la fecha actual
- Tablas: VLRES_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE) (fmt:L7678-L7699)
- Nota del clasificador: Para los demás conceptos VSN_FCHA_DSDE no puede ser futura.

### RN-090 (directa, validacion_campo, F11)
- Descripción: Conceptos con estado de cuenta 'S': VSN_FCHA_HSTA no puede superar la fecha de mora mas los periodos menos un dia.
- Regla: :VSN_FCHA_HSTA IS NOT NULL AND EXISTE > 0 AND :VSN_FCHA_HSTA > ADD_MONTHS(:DVA_FCHA_MRA,:VSN_PRDOS)-1
- Mensaje: La fecha hasta no puede ser mayor a la mora mas los periodos
- Tablas: VLRES_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) (fmt:L7711-L7735)
- Nota del clasificador: Conceptos con estado de cuenta 'S': VSN_FCHA_HSTA <= mora + períodos - 1.

### RN-091-A (directa, validacion_campo, F11)
- Descripción: Otros conceptos: VSN_FCHA_HSTA no puede ser futura.
- Regla: :VSN_FCHA_HSTA IS NOT NULL AND NVL(EXISTE,0) = 0 AND :VSN_FCHA_HSTA > TRUNC(SYSDATE)
- Mensaje: La fecha hasta no puede ser mayor a la fecha actual
- Tablas: VLRES_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) (fmt:L7711-L7735)
- Nota del clasificador: Otros conceptos: VSN_FCHA_HSTA no puede ser futura.

### RN-091-B (directa, validacion_campo, F11)
- Descripción: En todos los conceptos, VSN_FCHA_HSTA no puede ser menor que VSN_FCHA_DSDE.
- Regla: :VSN_FCHA_HSTA IS NOT NULL AND :VSN_FCHA_HSTA < :VSN_FCHA_DSDE
- Mensaje: La fecha hasta no puede ser menor a la fecha desde
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) (fmt:L7711-L7735)
- Nota del clasificador: En todos los conceptos VSN_FCHA_HSTA no puede ser menor que VSN_FCHA_DSDE.

### RN-092-A (directa, calculo, F11)
- Descripción: En PRE-INSERT, si el concepto es de recuperacion (VPR_TPO_VLOR = 'R') y existe en VLRES_PRDCTO como concepto base (VPR_VLOR_BSE = :VSN_CNCPTO_VLOR), el valor constituido pasa a ser VSN_VLOR_AVSDO / VSN_PRDOS para que el cierre sume mensualmente estos conceptos. Si el SELECT no encuentra fila no hace nada; cualquier otro error (incluido TOO_MANY_ROWS) informa sin abortar. La variable VALOR solo es destino del SELECT.
- Regla: :VPR_TPO_VLOR = 'R' AND SELECT VPR_VLOR_BSE INTO VALOR FROM VLRES_PRDCTO WHERE VPR_VLOR_BSE = :VSN_CNCPTO_VLOR => :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS
- Mensaje: ERROR AL CAPTURAR EL CONCEPTO
- Tablas: VLRES_PRDCTO
- Origen: PRE-INSERT (VSN) (fmt:L7022-L7056)
- Nota del clasificador: PRE-INSERT: concepto 'R' que existe como VPR_VLOR_BSE: constituido = avisado / VSN_PRDOS. Hallazgos: TOO_MANY_ROWS sin control y división por cero con VSN_PRDOS=0.

### RN-092-B (directa, calculo, F11)
- Descripción: En PRE-UPDATE, con aviso de aumento (SNA_DSCRPCION_ESTDO = 'A') el aumento se borra y queda solo el valor inicial: tanto el constituido como el avisado totales pasan a ser el valor mensual avisado por los periodos.
- Regla: :SNA.SNA_DSCRPCION_ESTDO = 'A' => :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS
- Mensaje: -
- Tablas: -
- Origen: PRE-UPDATE (VSN) (fmt:L6376-L6385)
- Nota del clasificador: PRE-UPDATE con aviso de aumento 'A': avisado y constituido totales = valor mensual avisado x períodos (queda solo el valor inicial).

### RN-100 (directa, validacion_campo, F9)
- Descripción: Al insertar el amparo, el bloque AMS hereda siempre la clave del aviso padre SNA: ramo, item, fecha de mora (= SNA_FCHA_SNSTRO), numero de siniestro y certificado, sobrescribiendo lo digitado.
- Regla: :AMS_RAM_CDGO := :SNA_RAM_CDGO; :AMS_NMRO_ITEM := :SNA_NMRO_ITEM; :AMS_FCHA_MRA := :SNA_FCHA_SNSTRO; :AMS_NMRO_SNSTRO := :SNA_NMRO_SNSTRO; :AMS_NMRO_CRTFCDO := :SNA_NMRO_CRTFCDO
- Mensaje: -
- Tablas: AMPROS_SNSTROS, AVSOS_SNSTROS
- Origen: PRE-INSERT (AMS) (fmt:L5643-L5666)
- Nota del clasificador: El amparo hereda la clave del aviso padre (ramo, item, mora, siniestro y certificado).

### RN-101 (directa, calculo, F9)
- Descripción: Si el amparo no tiene causa digitada, se usa la causa del aviso padre.
- Regla: IF :AMS_CDGO_CAUSA IS NULL THEN :AMS_CDGO_CAUSA := :SNA_CAUSA_SNSTRO
- Mensaje: -
- Tablas: AMPROS_SNSTROS
- Origen: PRE-INSERT (AMS) (fmt:L5643-L5666)
- Nota del clasificador: Sin causa digitada se usa la causa del aviso.

### RN-102-A (directa, estado, F9)
- Descripción: Estado inicial del amparo en el alta: valor pagado 0 y estado '02'.
- Regla: :AMS_VLOR_PGDO := 0; :AMS_ESTDO := '02'
- Mensaje: -
- Tablas: AMPROS_SNSTROS
- Origen: PRE-INSERT (AMS) (fmt:L5643-L5666)
- Nota del clasificador: Estado inicial del amparo: pagado 0 y estado '02' (constantes configurables).

### RN-102-B (adaptada, auditoria, F9)
- Descripción: Auditoria del alta: usuario = parametro P_CODIGO_USUARIO; fecha de modificacion = SYSDATE solo si viene nula.
- Regla: AMS_USRIO = usuario recibido como parámetro de entrada; AMS_FCHA_MDFCCION = SYSDATE si viene nula.
- Mensaje: -
- Tablas: AMPROS_SNSTROS
- Origen: PRE-INSERT (AMS) (fmt:L5643-L5666)
- Nota del clasificador: El usuario viene de P_CODIGO_USUARIO de la forma.

### RN-121 (directa, validacion_campo, F10)
- Descripción: El concepto digitado debe existir en VLRES_PRDCTO para el ramo. Si existe, se cargan su descripción (DSP_DSCRPCION), VPR_VLOR_BSE y VPR_TPO_VLOR. Si no existe se informa error y se aborta. Cualquier otra excepción se delega en CGTE$OTHER_EXCEPTIONS.
- Regla: SELECT VPR_DSCRPCION,VPR_VLOR_BSE,VPR_TPO_VLOR INTO :VSN.DSP_DSCRPCION,:VPR_VLOR_BSE,:VPR_TPO_VLOR FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :VSN_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR; EXCEPTION WHEN NO_DATA_FOUND
- Mensaje: El Concepto No Existe
- Tablas: VLRES_PRDCTO
- Origen: PR_DESCRIBE_CONCEPTO (fmt:L11953-L11984)
- Nota del clasificador: El concepto debe existir en VLRES_PRDCTO para el ramo; carga descripción, VPR_VLOR_BSE y VPR_TPO_VLOR.

### RN-122 (adaptada, validacion_campo, F10)
- Descripción: Los conceptos de siniestro (VPR_TPO_VLOR = 'S') no permiten editar DRV_VLOR_AVSDO ni DRV_VLOR_CNSTTDO (NAVIGABLE, ENABLED y UPDATEABLE en FALSE). Los demás tipos ('R' recuperación, 'D' deducible) los habilitan.
- Regla: Para conceptos de siniestro (VPR_TPO_VLOR='S') los valores avisado y constituido los calcula el paquete y se ignoran si el llamador los informa; para 'R' y 'D' se reciben como parámetro.
- Mensaje: -
- Tablas: VLRES_PRDCTO
- Origen: PR_DESCRIBE_CONCEPTO (fmt:L11953-L11984)
- Nota del clasificador: Habilitar/deshabilitar ítems es pantalla; su efecto de negocio es quién provee el valor.

### RN-123 (directa, validacion_campo, F10)
- Descripción: Un concepto de un amparo no puede estar registrado en otro aviso de la misma solicitud y fecha de mora. Se recorren los avisos con SNA_NMRO_ITEM = DVA_NMRO_SLCTUD, SNA_FCHA_SNSTRO = DVA_FCHA_MRA y SNA_ESTDO_SNSTRO NOT IN ('03','04','06') y se busca el concepto (mismo amparo y ramo) en VLRES_SNSTROS. Si existe se informa error y se aborta. Los significados de los estados '03', '04' y '06' no son visibles en el .fmt (dominio ESTADO_SINIESTRO).
- Regla: SELECT SNA_NMRO_SNSTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA AND SNA_ESTDO_SNSTRO NOT IN ('03','04','06'); SELECT VSN_CNCPTO_VLOR INTO x FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = ... AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR AND VSN_CDGO_AMPRO = :AMS_CDGO_AMPRO AND VSN_RAM_CDGO = :VSN_RAM_CDGO
- Mensaje: El Concepto ya fue Registrado en otro Siniestro
- Tablas: AVSOS_SNSTROS, VLRES_SNSTROS
- Origen: PR_BUSCA_CONCEPTO_SNSTRO (fmt:L11989-L12023)
- Nota del clasificador: Un concepto del amparo no puede estar en otro aviso de la misma solicitud y mora (estados excluidos '03','04','06', significado no visible).

### RN-140 (directa, validacion_campo, F15)
- Descripción: En pólizas SIMON el día de la fecha de mora debe coincidir con el día de inicio de vigencia inicial de la póliza (POL_FCHA_DSDE_INCIAL). Como el mensaje se levanta con TRUE, el CLEAR_FORM posterior es inalcanzable.
- Regla: IF :SNA_POLIZA_SIMON IS NOT NULL THEN SELECT POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL INTO V_FECHA, V_POL_FCHA_HSTA_ACTUAL FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA; IF TO_CHAR(:DVA_FCHA_MRA,'DD') != TO_CHAR(V_FECHA,'DD')
- Mensaje: El día de la fecha mora es diferente al día de la fecha de vigencia de la póliza. <V_FECHA>  Verifique y cambie la fecha mora
- Tablas: PLZAS
- Origen: KEY-COMMIT (fmt:L231-L243)
- Nota del clasificador: En pólizas SIMON el día de la mora debe coincidir con el día de inicio de vigencia inicial. CLEAR_FORM posterior inalcanzable.

### RN-141 (directa, validacion_campo, F15)
- Descripción: Cualquier error al consultar la póliza (incluido NO_DATA_FOUND) detiene el guardado con FORM_TRIGGER_FAILURE.
- Regla: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: Error en la consulta de la Póliza
- Tablas: PLZAS
- Origen: KEY-COMMIT (fmt:L231-L243)
- Nota del clasificador: Cualquier error al consultar la póliza detiene el guardado.

### RN-146 (adaptada, validacion_campo, F15)
- Descripción: La fecha de aviso del siniestro (SNA_FCHA_AVSO) debe coincidir con la fecha de aviso digitada (DRV_FCHA_AVISO). Si es válida se ejecuta POST.
- Regla: La fecha de aviso del aviso (SNA_FCHA_AVSO) debe ser igual a la fecha de aviso recibida; si no, rechazar con 'La fecha de aviso siniestro es diferente a la fecha de aviso'.
- Mensaje: La fecha de aviso siniestro es diferente a la fecha de aviso
- Tablas: AVSOS_SNSTROS
- Origen: KEY-COMMIT (fmt:L260-L262)
- Nota del clasificador: DRV_FCHA_AVISO es campo derivado de pantalla; en la API es un solo parámetro.

### RN-147 (directa, validacion_campo, F15)
- Descripción: Mantis 68851 (GGM 19/10/2018): si el siniestro tiene conceptos con VPR_ESTDO_CNTA='S', GLOBAL.VLDO='N' y la póliza es individual, MIN(LQT_FCHA_DSDE) de la liquidación debe ser igual a la fecha de mora. NO_DATA_FOUND deja V_FECHA_DESDE nulo y no bloquea.
- Regla: SELECT COUNT(8) FROM VLRES_SNSTROS, VLRES_PRDCTO WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = VPR_CDGO AND VPR_ESTDO_CNTA = 'S'; IF :GLOBAL.VLDO = 'N' AND :TIPO_POLIZA = 'I' THEN SELECT MIN(LQT_FCHA_DSDE) FROM LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND LQT_FCHA_MRA = :DVA_FCHA_MRA; IF V_FECHA_DESDE != :DVA_FCHA_MRA
- Mensaje: La fecha desde de la liquidacion es : <V_FECHA_DESDE> y es diferente a la fecha de mora..Si cambió la fecha de mora dé enter para confirmarla
- Tablas: VLRES_SNSTROS, VLRES_PRDCTO, LQDCNES_DTLLE
- Origen: KEY-COMMIT (fmt:L264-L288)
- Nota del clasificador: Mantis 68851: con conceptos 'S', VLDO='N' y póliza individual, MIN(LQT_FCHA_DSDE) debe ser igual a la mora; NO_DATA_FOUND no bloquea. GLOBAL.VLDO pasa a valor calculado (R-G4-063).

### RN-160 (directa, calculo, F16)
- Descripción: Vencimiento del límite de cobertura = TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HST_SOLICITUD,HST_NMRO_PLZA,'00','12','01'),HST_LIMITE_MESES)) del último registro (MAX(HST_FCHA_ACT)) de tipo 'C' con NVL(HST_LIMITE_MESES,0) <> 0 de la solicitud. Proyecto Límites de cobertura e indemnización, JRIO 11/12/2017. Literales '00','12','01' fijos.
- Regla: SELECT TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HL.HST_SOLICITUD,HL.HST_NMRO_PLZA,'00','12','01'),HL.HST_LIMITE_MESES)) INTO FCHA_VENC_LIM FROM HIST_LIMITES_COB_INDEM HL WHERE HL.HST_TIPO_LIMITE = 'C' AND HL.HST_FCHA_ACT = (SELECT MAX(HL1.HST_FCHA_ACT) FROM HIST_LIMITES_COB_INDEM HL1 WHERE HL1.HST_TIPO_LIMITE = 'C' AND NVL(HL1.HST_LIMITE_MESES,0) <> 0 AND HL1.HST_SOLICITUD = HL.HST_SOLICITUD AND HL1.HST_NMRO_PLZA = HL.HST_NMRO_PLZA AND HL1.HST_SOLICITUD = :DVA_NMRO_SLCTUD)
- Mensaje: -
- Tablas: HIST_LIMITES_COB_INDEM
- Origen: KEY-COMMIT (tramo límites de cobertura) (fmt:L396-L414)
- Nota del clasificador: Vencimiento del límite de cobertura = ADD_MONTHS(FECHA_INGRESO_SEG, HST_LIMITE_MESES) del último límite 'C'. Literales '00','12','01' deben ser configurables.

### RN-161 (directa, validacion_campo, F16)
- Descripción: Cualquier error o ausencia de límite deja FCHA_VENC_LIM en NULL, con lo que no se objeta (fallo silencioso incluso ante errores técnicos).
- Regla: EXCEPTION WHEN OTHERS THEN FCHA_VENC_LIM := NULL
- Mensaje: -
- Tablas: HIST_LIMITES_COB_INDEM
- Origen: KEY-COMMIT (tramo límites de cobertura) (fmt:L396-L414)
- Nota del clasificador: Hallazgo: cualquier error o ausencia de límite deja FCHA_VENC_LIM NULL (fallo silencioso incluso ante errores técnicos); decisión de la persona.

### RN-164 (directa, precondicion, F17)
- Descripción: Solo las pólizas de tipo 'C' (PLZAS.POL_TPOPLZA) generan reserva. Antes se hace GO_BLOCK('VSN') y FIRST_RECORD. Sin EXCEPTION: NO_DATA_FOUND de la póliza aborta el trigger.
- Regla: SELECT POL_TPOPLZA INTO V_TIPO FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA; IF V_TIPO = 'C' THEN
- Mensaje: -
- Tablas: PLZAS
- Origen: KEY-COMMIT (tramo reservas MABO) (fmt:L627-L657)
- Nota del clasificador: Solo pólizas tipo 'C' generan reserva. Sin EXCEPTION: NO_DATA_FOUND aborta el trigger (hallazgo). Tipo 'C' configurable.

### RN-165 (directa, calculo, F17)
- Descripción: La reserva es la suma de DRV_ASGRDO (valor asegurado) de los conceptos '01' y '02' de los registros del bloque VSN, recorridos con NEXT_RECORD hasta LAST_RECORD, sin filtro por amparo. La variable se llama V_DRV_VLOR_CNSTTDO pero acumula el valor asegurado.
- Regla: LOOP IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN V_DRV_VLOR_CNSTTDO := NVL(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO; END IF; EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE'; NEXT_RECORD; END LOOP
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (tramo reservas MABO) (fmt:L627-L657)
- Nota del clasificador: Reserva = suma de DRV_ASGRDO (valor asegurado) de los conceptos '01' y '02' sin filtro por amparo. Hallazgo: la variable se llama V_DRV_VLOR_CNSTTDO pero acumula el asegurado.

### RN-166 (directa, precondicion, F17)
- Descripción: Solo se registra la reserva si el total acumulado es distinto de cero.
- Regla: IF NVL(V_DRV_VLOR_CNSTTDO,0) <> 0 THEN pkg_cntrol_reserva.prc_ingreso_reserva(:SNA.SNA_NMRO_SNSTRO, :SNA.SNA_RAM_CDGO, V_DRV_VLOR_CNSTTDO, VMENSAJE)
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (tramo reservas MABO) (fmt:L627-L657)
- Nota del clasificador: Solo se registra la reserva si el total acumulado es distinto de cero (pkg_cntrol_reserva.prc_ingreso_reserva).

### RN-171 (directa, calculo, F11)
- Descripción: Conceptos de recuperacion (VPR_TPO_VLOR = 'R'): el valor constituido es el avisado dividido por los periodos. En PRE-UPDATE se aplica siempre que el tipo sea 'R'; en PRE-INSERT solo si el concepto existe como VPR_VLOR_BSE (R-G5-036). Sin proteccion de VSN_PRDOS = 0 (ORA-01476).
- Regla: IF :VPR_TPO_VLOR = 'R' THEN :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS
- Mensaje: -
- Tablas: -
- Origen: PRE-UPDATE (VSN) | PRE-INSERT (VSN) (fmt:L6376-L6385, fmt:L7022-L7056)
- Nota del clasificador: Concepto 'R': constituido = avisado / períodos en PRE-UPDATE siempre. Hallazgo: sin protección de VSN_PRDOS=0 (ORA-01476).

### RN-172 (directa, precondicion, F11)
- Descripción: Un concepto de siniestro (VPR_TPO_VLOR = 'S') cuyo valor avisado mensual supera al constituido, en aviso normal (SNA_DSCRPCION_ESTDO NULL), exige que tenga concepto de recuperacion mensual base (VPR_VLOR_BSE). Si no lo tiene, aborta. La regla vive en POST-UPDATE; el doc la ubica tambien en POST-INSERT, donde el codigo de la rama inicial no se pudo leer completo.
- Regla: IF :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN IF :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'
- Mensaje: No Existe el Concepto de Recuperacion Mensual para ‖:DSP_DSCRPCION
- Tablas: -
- Origen: POST-UPDATE (VSN) | POST-INSERT (VSN) (fmt:L6394-L6588, fmt:L6592-L6820)
- Nota del clasificador: Concepto 'S' con avisado mensual > constituido en aviso normal exige concepto de recuperación mensual base (VPR_VLOR_BSE); si no, error.

### RN-181 (directa, estado, F11)
- Descripción: No se puede borrar un concepto de un siniestro objetado (cuenta de AVSOS_SNSTROS con SNA_ESTDO_PGO = '03' para el item y la fecha de siniestro). El mensaje cambia si ademas el concepto existe en un recibo de caja.
- Regla: SELECT COUNT(9) INTO OBJETADO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :SNA_NMRO_ITEM AND SNA_FCHA_SNSTRO = :SNA_FCHA_SNSTRO AND SNA_ESTDO_PGO = '03'; IF NVL(OBJETADO,0) > 0
- Mensaje: El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja.. / El siniestro se encuentra Objetado, no puede borrar el concepto.
- Tablas: AVSOS_SNSTROS, ESTADO_CTA_RCBOS, PRDCTO_RCDO, VLRES_PRDCTO
- Origen: KEY-DELREC (VSN) (fmt:L6946-L7018)
- Nota del clasificador: No se borra concepto de siniestro objetado (SNA_ESTDO_PGO='03'); el mensaje cambia si el concepto existe en recibo de caja.

### RN-182 (directa, estado, F11)
- Descripción: Si el siniestro no esta objetado y el concepto existe en un recibo de caja con estado 'I', 'M' o 'T' (ESTADO_CTA_RCBOS por solicitud y fecha de siniestro, unido por PRDCTO_RCDO y VLRES_PRDCTO), no se puede borrar. El filtro por VPR_ESTDO_CNTA = 'S' esta comentado. Se evalua en la rama sin objecion; el mensaje levanta FORM_TRIGGER_FAILURE (raise TRUE).
- Regla: SELECT COUNT(8) INTO EXISTE FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO, VLRES_PRDCTO WHERE EST_SLCTUD = :SNA_NMRO_ITEM AND EST_FCHA_MRA = :SNA_FCHA_SNSTRO AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR AND EST_ESTDO_RCBO IN ('I','M','T') AND VPR_CDGO = PRC_CNCPTO_VLOR; IF NVL(EXISTE,0) > 0
- Mensaje: Existe un recibo de Caja o liquidación para este concepto..
- Tablas: ESTADO_CTA_RCBOS, PRDCTO_RCDO, VLRES_PRDCTO
- Origen: KEY-DELREC (VSN) (fmt:L6946-L7018)
- Nota del clasificador: Sin objeción, no se borra concepto existente en recibo de caja con estado 'I','M' o 'T'.

### RN-200 (directa, calculo, F12)
- Descripción: El valor de recuperacion de cada concepto es (DVA_DIAS_DSFSE/30) por el valor asegurado RVL_VLOR del concepto. Este calculo esta en CALCULAR_DESFASE. INSERTAR_RECUPERACION no lo calcula: recibe el valor ya calculado como parametro VALOR y los dias como DIAS. El catalogo la atribuye a INSERTAR_RECUPERACION; gana el codigo.
- Regla: V_VALOR := (:DVA_DIAS_DSFSE/30) * (P_VLRES_SNSTRO.RVL_VLOR); VSN_PRDOS = :DVA_DIAS_DSFSE/30
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: CALCULAR_DESFASE | INSERTAR_RECUPERACION (fmt:L14749-L14836, fmt:L13532-L13569)
- Nota del clasificador: Valor de recuperación = (DIAS/30) * RVL_VLOR; el cálculo vive en CALCULAR_DESFASE, no en INSERTAR_RECUPERACION (gana el código).

### RN-201 (directa, calculo, F12)
- Descripción: Mapeo de concepto asegurado a concepto de recuperacion: '01' pasa a 'RE01' y cualquier otro valor (en la practica '02') pasa a 'RE02'. INSERTAR_RECUPERACION usa 'RE01' fijo.
- Regla: DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02')
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: Mapeo '01' a 'RE01' y otro a 'RE02' (constantes configurables).

### RN-204 (directa, integracion, F12)
- Descripción: INSERTAR_RECUPERACION genera el consecutivo del siniestro con ACT_CONSEC (que asigna :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)) si el aviso aun no tiene numero de siniestro. Si falla, el mensaje del codigo lleva una tabulacion inicial y levanta FORM_TRIGGER_FAILURE.
- Regla: IF :SNA_NMRO_SNSTRO IS NULL THEN ACT_CONSEC; ACT_CONSEC: :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)
- Mensaje: Error en el consecutivo del siniestro..
- Tablas: -
- Origen: INSERTAR_RECUPERACION | ACT_CONSEC (fmt:L13532-L13569, fmt:L10821-L10829)
- Nota del clasificador: INSERTAR_RECUPERACION asigna el consecutivo con ACT_CONSEC si el aviso no tiene número; misma función que R-G2-004.

### RN-236 (adaptada, validacion_campo, F6)
- Descripción: Si GLOBAL.DIRECCION = 'S' (solicitud sin seguro y estudiada), la dirección del inmueble de DRC es obligatoria.
- Regla: Si la solicitud no tiene seguro y está estudiada (hoy GLOBAL.DIRECCION='S'), la dirección del inmueble es parámetro obligatorio; si falta, rechazar con 'La dirección del inmueble no ha sido ingresada.'.
- Mensaje: La dirección del inmueble no ha sido ingresada.
- Tablas: DIRECCIONES
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: GLOBAL.DIRECCION pasa a condición calculada por el paquete.

### RN-262-A (adaptada, validacion_campo, F5)
- Descripción: Validación de ítem de la causa: llama a CGFK$CHK_SNA_SNA_CAS_FK(TRUE). Si la causa no existe para el ramo solo informa (I, FALSE) y no bloquea; cualquier otra excepción va a CGTE$OTHER_EXCEPTIONS.
- Regla: Causa inexistente para el ramo: 'Esta Causa no Existe para el Ramo'.
- Mensaje: Esta Causa no Existe para el Ramo
- Tablas: CAUSAS_SNSTRO
- Origen: WHEN-VALIDATE-ITEM (SNA.SNA_CAUSA_SNSTRO) (fmt:L4652-L4664)
- Nota del clasificador: Hallazgo: la forma informa (I, FALSE) y no bloquea, mientras R-G2-081 bloquea; decisión pendiente de la persona.

### RN-262-B (directa, validacion_campo, F5)
- Descripción: La rutina de FK del generador busca la causa por código y ramo en CAUSAS_SNSTRO y llena DSP_CAS_DSCRPCION; si no la encuentra bloquea (E, TRUE). Un NO_DATA_FOUND nunca sale de esta rutina porque ya se maneja con el cursor.
- Regla: SELECT CAS_DSCRPCION FROM CAUSAS_SNSTRO WHERE CAS_CDGO_CAUSA = :SNA.SNA_CAUSA_SNSTRO AND CAS_RAM_CDGO = :SNA.SNA_RAM_CDGO; C%NOTFOUND
- Mensaje: La Causa No Existe para el Ramo
- Tablas: CAUSAS_SNSTRO
- Origen: CGFK$CHK_SNA_SNA_CAS_FK (fmt:L9329-L9355)
- Nota del clasificador: Causa y ramo deben existir en CAUSAS_SNSTROS; si no, 'La Causa No Existe para el Ramo' (E, TRUE).

### RN-263-A (directa, validacion_campo, F9)
- Descripción: CGFK$CHK_AMS_AMS_APR_FK rechaza los amparos '02' y '03' como no vigentes para generar siniestro. Solo se ejecuta desde WVI cuando DSP_APR_DSCRPCION esta vacio y desde POST-QUERY, por lo que un '02'/'03' elegido por LOV no pasa por este rechazo en WVI (asimetria inferida del flujo). Dentro de la unidad el mensaje usa MOSTRAR_MENSAJE con raise TRUE.
- Regla: IF :AMS.AMS_CDGO_AMPRO IN ('02','03') THEN MOSTRAR_MENSAJE('Este amparo no se encuentra vigente para generar siniestro','E',TRUE)
- Mensaje: Este amparo no se encuentra vigente para generar siniestro
- Tablas: -
- Origen: CGFK$CHK_AMS_AMS_APR_FK (fmt:L9360-L9396)
- Nota del clasificador: Amparos '02' y '03' no están vigentes para generar siniestro. Hallazgo: asimetría de la forma (solo se ejecuta si DSP_APR_DSCRPCION está vacío); decisión de la persona.

### RN-263-B (directa, validacion_campo, F9)
- Descripción: Para amparos distintos de '02'/'03' se busca el amparo en AMPROS_PRDCTO por codigo de amparo, ramo del amparo y APR_ESTDO_AMPRO = 'V' (vigente). Si existe se cargan DSP_APR_TPO_AMPRO, DSP_APR_DSCRPCION y TPO_AMPRO; si no existe se limpia AMS_CDGO_AMPRO y se levanta error. Nota: la tabla de estados vigentes 'V' filtra, a diferencia de la LOV (H-25).
- Regla: SELECT APR_TPO_AMPRO, APR_DSCRPCION, APR_TPO_AMPRO FROM AMPROS_PRDCTO WHERE APR_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND APR_RAM_CDGO = :AMS.AMS_RAM_CDGO AND APR_ESTDO_AMPRO = 'V'; IF C%NOTFOUND THEN :AMS.AMS_CDGO_AMPRO := NULL; MOSTRAR_MENSAJE('El Amparo no Existe','E',TRUE)
- Mensaje: El Amparo no Existe
- Tablas: AMPROS_PRDCTO
- Origen: CGFK$CHK_AMS_AMS_APR_FK (fmt:L9360-L9396)
- Nota del clasificador: Amparo debe existir en AMPROS_PRDCTO con APR_ESTDO_AMPRO='V'; H-25: la LOV no filtra por estado.

### RN-269-A (directa, estado, F5)
- Descripción: Valores por defecto al insertar DVA: fecha de desocupación, último pago y cartas 1 y 2 en NULL; DVA_RPRTDO_CBRNZA = 'N'.
- Regla: :DVA_FCHA_DSCPCION := null; :DVA_RPRTDO_CBRNZA := 'N'; :DVA_FCHA_ULTMO_PGO := null; :DVA_FCHA_CRTA1 := NULL; :DVA_FCHA_CRTA2 := NULL
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: PRE-INSERT (DVA) (fmt:L2097-L2118)
- Nota del clasificador: Defaults de la deuda: desocupación, último pago y cartas NULL; reportado a cobranza 'N'.

### RN-269-B (adaptada, auditoria, F5)
- Descripción: Auditoría del alta de DVA: usuario del parámetro y fecha del sistema.
- Regla: Auditoría del alta de la deuda: DVA_USRIO = usuario recibido como parámetro de entrada; DVA_FCHA_MDFCCION = SYSDATE.
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: PRE-INSERT (DVA) (fmt:L2097-L2118)
- Nota del clasificador: El usuario viene de P_CODIGO_USUARIO de la forma (valor por defecto con PII enmascarado); pasa a parámetro.

### RN-270 (adaptada, calculo, F2)
- Descripción: Retorno desde una forma llamada: si GLOBAL.SOLICITUD trae valor se carga en DVA_NMRO_SLCTUD antes de consultar y se limpia.
- Regla: La solicitud llega como parámetro de entrada (p_nmro_slctud) y se usa como criterio de consulta; no existe estado GLOBAL.SOLICITUD.
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: PRE-QUERY (DVA) (fmt:L2073-L2077)
- Nota del clasificador: Retorno desde forma llamada: estado de pantalla que pasa a parámetro.

### RN-NEW-03 (adaptada, validacion_campo, F2)
- Descripción: POST-QUERY de SNA consulta la causa del siniestro (CAUSAS_SNSTRO por causa y ramo) para DSP_CAS_DSCRPCION; si no existe solo emite un mensaje message() en inglés y no aborta.
- Regla: Consultar la descripción de la causa por causa y ramo en CAUSAS_SNSTRO; si no existe, la descripción queda NULL y se agrega una advertencia (no aborta).
- Mensaje: Error: This Causa,Ramo does not exist
- Tablas: CAUSAS_SNSTRO
- Origen: POST-QUERY (SNA) / CGFK$CHK_SNA_SNA_CAS_FK (fmt:L4292-L4372)
- Nota del clasificador: Mensaje message() en inglés de pantalla pasa a advertencia.

### RN-NEW-07 (directa, validacion_campo, F2)
- Descripción: POST-QUERY de AMS: el código de amparo debe existir en AMPROS_PRDCTO (CGFK$CHK_AMS_AMS_APR_FK); si no existe se informa y se aborta la carga de la fila con FORM_TRIGGER_FAILURE.
- Regla: CGFK$CHK_AMS_AMS_APR_FK(TRUE); WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE); RAISE FORM_TRIGGER_FAILURE
- Mensaje: EL Codigo de Amparo no Existe
- Tablas: AMPROS_PRDCTO
- Origen: POST-QUERY (AMS) / CGFK$CHK_AMS_AMS_APR_FK (fmt:L5670-L5706)
- Nota del clasificador: El amparo debe existir en AMPROS_PRDCTO; si no, error.

### RN-NEW-101 (directa, calculo, F15)
- Descripción: VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) de AMNTOS_SNSTROS del concepto y VR_SEGURO = RVL_VLOR vigente, por solicitud y mora; si no hay datos ambos son 0. No filtra por ramo ni póliza; con varios RVL_VLOR distintos produce TOO_MANY_ROWS y cae al error con TRUE.
- Regla: SELECT SUM(AMN_VLOR), RVL_VLOR INTO VR_SINIESTRO, VR_SEGURO FROM AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_FCHA_SNSTRO = FECHA AND SNA_NMRO_SNSTRO = AMN_NMRO_SNSTRO AND RVL_NMRO_ITEM = SNA_NMRO_ITEM AND RVL_CNCPTO_VLOR = CONCEPTO AND AMN_CNCPTO = RVL_CNCPTO_VLOR GROUP BY RVL_VLOR
- Mensaje: Error en la consulta de los valores del seguro e indemnizaciones. <SQLERRM>
- Tablas: AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR
- Origen: VALIDA_SEGURO_INDEMNIZA (fmt:L14994)
- Nota del clasificador: VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) y VR_SEGURO = RVL_VLOR por solicitud y mora; sin datos, 0. Hallazgo: no filtra ramo ni póliza y puede dar TOO_MANY_ROWS.

### RN-NEW-103 (adaptada, validacion_campo, F11)
- Descripción: Los períodos de un concepto de valor (VSN_PRDOS) deben ser mayores que cero. La forma divide por VSN_PRDOS en POST-INSERT, POST-UPDATE, PRE-UPDATE y PRE-INSERT sin proteger el cero y falla con ORA-01476 (ver R-G5-036 y R-G5-039). El valor inicial del ítem es 1.
- Regla: Antes de calcular o persistir un concepto de valor, se rechaza con el mensaje 'El número de períodos debe ser mayor que cero' si VSN_PRDOS es nulo o menor o igual a cero. Es una regla nueva que reemplaza el error ORA-01476 de la forma; el texto del mensaje es propuesto (no existe en la forma).
- Mensaje: El número de períodos debe ser mayor que cero
- Tablas: -
- Origen: POST-UPDATE (VSN) | POST-INSERT (VSN) | PRE-UPDATE (VSN) | PRE-INSERT (VSN) (fmt:L6394-L6588, fmt:L6592-L6820)
- Nota del clasificador: DA-05: reclasificada de nota de hallazgo a validación para evitar la división por cero.

### RN-NEW-104 (adaptada, precondicion, F15)
- Descripción: Un siniestro debe tener al menos un concepto de valor. En la forma, VALIDAR_DEUDA devuelve 'S' cuando no hay filas en VLRES_SNSTROS del siniestro y el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique' (GGM 15/02/2011) nunca se mostraba porque está después del RETURN. Hoy el usuario recibe 'Error la deuda del siniestro no fue creada' y se borra la deuda.
- Regla: Al guardar, si el siniestro no tiene ningún concepto en VLRES_SNSTROS se rechaza la operación con el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique'. Es el resultado que la forma produce hoy (la deuda no se crea y se descarta), con el mensaje de la intención original.
- Mensaje: No puede borrar todos los conceptos del siniestro. Verifique
- Tablas: DDAS_VGNTES_ARRNDMNTOS, VLRES_SNSTROS, VLRES_DDAS
- Origen: VALIDAR_DEUDA (fmt:L14619-L14663)
- Nota del clasificador: DA-07: decisión del aprobador (H-07): rechazar el siniestro sin conceptos con el mensaje original.

### RN-NEW-15 (directa, integracion, F3)
- Descripción: Cualquier excepción al consultar el pago de la póliza individual se convierte en error bloqueante (raise TRUE).
- Regla: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE)
- Mensaje: Error consultando el saldo de la póliza Individual.
- Tablas: -
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Error al consultar pago de póliza individual se convierte en error bloqueante.

### RN-NEW-23 (directa, calculo, F4)
- Descripción: Con GLOBAL.ADICIONALES = 'N' se calcula el rango de cobro: DVA_FCHA_HSTA = último día del mes de la fecha de aviso; DVA_FCHA_DSDE = primer día del mes anterior (HSTA - 31 días, retrocediendo al día 1). Si DVA_FCHA_MRA es nula se propone DVA_FCHA_MRA = DVA_FCHA_DSDE. Ejemplo: aviso 15/03 -> HSTA 31/03, DSDE 01/02.
- Regla: IF :GLOBAL.ADICIONALES = 'N' THEN :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO); :DVA_FCHA_DSDE := :DVA_FCHA_HSTA - 31; FECHA := :DVA_FCHA_DSDE; DIAS := TO_NUMBER(TO_CHAR(FECHA,'dd')); :DVA_FCHA_DSDE := FECHA - DIAS + 1; IF :DVA_FCHA_MRA IS NULL THEN :DVA_FCHA_MRA := :DVA_FCHA_DSDE; END IF;
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Rango de cobro: HSTA = último día del mes de aviso; DSDE = primer día del mes anterior; mora = DSDE si es nula. Aplica con ADICIONALES='N' (amparo básico).

### RN-NEW-24 (adaptada, calculo, F4)
- Descripción: Con GLOBAL.ADICIONALES distinto de 'N' (amparos adicionales) la fecha de mora es la fecha de aviso, el primer registro SNA recibe SNA_FCHA_AVSO = DRV_FCHA_AVISO y el cursor salta a AMS_CDGO_AMPRO.
- Regla: Si el amparo es adicional ('02'..'05'), fecha de mora = fecha de aviso y SNA_FCHA_AVSO = fecha de aviso; sin navegación de cursor.
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Depende de GLOBAL.ADICIONALES y navegación; el paquete lo deduce del amparo.

### RN-NEW-29 (directa, integracion, F4)
- Descripción: Error al consultar si la póliza es provisoria se convierte en error bloqueante.
- Regla: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando si la póliza es Provisoria','E',TRUE)
- Mensaje: Error consultando si la póliza es Provisoria
- Tablas: -
- Origen: F_POLIZA_PROVISORIA (fmt:L15247-L15263)
- Nota del clasificador: Error al consultar póliza provisoria es bloqueante.

### RN-NEW-33 (adaptada, estado, F4)
- Descripción: VERIFICAR_SIN_ANTERIOR reinicia SNSTRO_DOBLE a 'N' y, si ya existe un aviso con la misma fecha de mora (trunc), informa que existe un siniestro con la misma fecha de mora cuando el concepto VSN_CNCPTO_VLOR no es de recuperación (VPR_ESTDO_CNTA != 'S') y no es nulo. Mensaje 'E' con FALSE (Mantis 4263, 22/12/2011).
- Regla: Si existe aviso con la misma fecha de mora (trunc) y el concepto no es de recuperación, el resultado indica '1.Existe un siniestro con la misma fecha de mora.'; SNSTRO_DOBLE='N' al inicio.
- Mensaje: 1.Existe un siniestro con la misma fecha de mora.
- Tablas: AVSOS_SNSTROS, VLRES_PRDCTO
- Origen: VERIFICAR_SIN_ANTERIOR (fmt:L13622-L13765)
- Nota del clasificador: Mensaje 'E' con FALSE: decisión pendiente si bloquea.

### RN-NEW-34 (directa, validacion_campo, F4)
- Descripción: Un concepto distinto de siniestro (VPR_ESTDO_CNTA != 'S', recuperación) no puede ingresarse con valor avisado en cero (raise TRUE).
- Regla: IF :VSN_CNCPTO_VLOR IS NOT NULL AND NVL(EXISTE_RECUP,0) > 0 AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: No puede ingresar la recuperación en cero
- Tablas: VLRES_PRDCTO
- Origen: VERIFICAR_SIN_ANTERIOR (fmt:L13622-L13765)
- Nota del clasificador: Concepto de recuperación no puede ingresarse con valor avisado en cero.

### RN-NEW-35 (adaptada, estado, F4)
- Descripción: Doble reporte con el mes anterior: si existe un aviso de la solicitud con fecha de mora igual a ADD_MONTHS(mora,-1) y estado no en ('04','06'), y el máximo de períodos de sus valores del amparo '01' con VPR_TPO_VLOR = 'S' es mayor que 1, se informa (FALSE) y SNSTRO_DOBLE := 'S'. Un error en la consulta de períodos informa y hace CLEAR_FORM; otro error en el bloque informa, CLEAR_FORM y EXIT_FORM.
- Regla: Si existe aviso de la solicitud con mora = ADD_MONTHS(mora,-1), estado no en ('04','06') y MAX(VSN_PRDOS) del amparo '01' con VPR_TPO_VLOR='S' > 1, marcar doble reporte (SNSTRO_DOBLE='S') y devolver 'El siniestro está siendo doblemente reportado.'; errores de consulta deshacen la transacción.
- Mensaje: El siniestro está siendo doblemente reportado. | error consultando si el siniestro está reportado doblemente.<sqlerrm>
- Tablas: AVSOS_SNSTROS, VLRES_SNSTROS, VLRES_PRDCTO
- Origen: VERIFICAR_SIN_ANTERIOR (fmt:L13622-L13765)
- Nota del clasificador: Mensaje 'E' con FALSE y CLEAR_FORM; el rechazo efectivo ocurre en la inserción (R-G2-001). Amparo '01' embebido.

### RN-NEW-36 (adaptada, estado, F4)
- Descripción: Solicitud 4093604 (GGM 13/03/2009): doble reporte por liquidaciones pagadas. Si existe una liquidación con estado '03' de otra fecha de mora (LQT_FCHA_MRA != FECHA_MORA), con valor de concepto de siniestro ('S'), origen no en ('N','E'), del amparo '01' y la fecha de mora cae dentro de su rango, se marca SNSTRO_DOBLE := 'S', se informa (FALSE) y CLEAR_FORM(no_commit, full_rollback), sin excepción.
- Regla: Si existe liquidación '03' de otra mora, concepto 'S', origen no en ('N','E'), amparo '01', y la mora cae en su rango, marcar doble reporte y rechazar con 'El siniestro está siendo doblemente reportado.' deshaciendo la transacción.
- Mensaje: El siniestro está siendo doblemente reportado.
- Tablas: LQDCNES_DTLLE, VLRES_LQDCION, VLRES_PRDCTO, AMPROS_SNSTROS
- Origen: VERIFICAR_SIN_ANTERIOR (fmt:L13622-L13765)
- Nota del clasificador: CLEAR_FORM(no_commit, full_rollback) pasa a rollback y error (Solicitud 4093604).

### RN-NEW-41 (directa, calculo, F5)
- Descripción: El aviso hereda la solicitud, la fecha de siniestro (fecha de mora) y la fecha de estado (fecha de aviso) de DVA/SNA.
- Regla: :SNA_NMRO_ITEM := :DVA_NMRO_SLCTUD; :SNA_FCHA_SNSTRO := :DVA_FCHA_MRA; :SNA_FCHA_ESTDO := :SNA_FCHA_AVSO
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: El aviso hereda solicitud, fecha de siniestro (mora) y fecha de estado (aviso).

### RN-NEW-42 (directa, calculo, F5)
- Descripción: Si la deuda tiene póliza, el aviso hereda número, clase y ramo de la póliza de DVA al insertar.
- Regla: :DVA_NMRO_PLZA IS NOT NULL -> :SNA_NMRO_PLZA := :DVA_NMRO_PLZA; :SNA_CLSE_PLZA := :DVA_CLSE_PLZA; :SNA_RAM_CDGO := :DVA_RAM_CDGO
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: El aviso hereda póliza, clase y ramo de la deuda.

### RN-NEW-43 (directa, integracion, F5)
- Descripción: El número de certificado del aviso se obtiene con BUSCAR_CERTIFICADO(póliza, clase, ramo, OUT certificado). Código fuente no visible.
- Regla: BUSCAR_CERTIFICADO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,CERTIFICADO); :SNA_NMRO_CRTFCDO := CERTIFICADO
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Certificado con BUSCAR_CERTIFICADO; código no visible.

### RN-NEW-44 (adaptada, auditoria, F5)
- Descripción: Auditoría del alta del aviso: usuario del parámetro y fecha de sistema. Fecha de último pago queda NULL.
- Regla: Auditoría del alta: SNA_USRIO = usuario recibido como parámetro de entrada (p_usuario), SNA_FCHA_MDFCCION = SYSDATE, fecha de último pago NULL.
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: El usuario viene de P_CODIGO_USUARIO de la forma; pasa a parámetro de la API.

### RN-NEW-45 (directa, calculo, F5)
- Descripción: Al alta, el tipo e identificación del cobrador del aviso quedan en NULL.
- Regla: :SNA_TPOID_CBRDOR := NULL; :SNA_NMROID_CBRDOR := NULL
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Tipo e identificación del cobrador quedan NULL en el alta.

### RN-NEW-47 (directa, validacion_campo, F5)
- Descripción: Cualquier otro error al consultar los pagos del inquilino detiene la anulación.
- Regla: EXCEPTION WHEN OTHERS (consulta de abonos)
- Mensaje: Error consultando los pagos efectuados ||SQLERRM
- Tablas: ESTADO_CTA_RCBOS, VLRES_PRDCTO
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Error al consultar los pagos del inquilino detiene la anulación.

### RN-NEW-48 (directa, validacion_campo, F5)
- Descripción: Un error al consultar pagos a la inmobiliaria detiene la anulación; NO_DATA_FOUND se ignora (inalcanzable con NVL(SUM)).
- Regla: EXCEPTION WHEN OTHERS (consulta a inmobiliaria)
- Mensaje: Error consultando los pagos a la inmobiliaria.
- Tablas: V_ABRESTDCUENTASTT
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Error al consultar pagos a la inmobiliaria detiene la anulación.

### RN-NEW-54 (directa, validacion_campo, F6)
- Descripción: Errores al resolver el número de solicitud del arrendatario con NRO_SOL, según el tramo: NITS_RET '11Error consultando el último número radicado...', NITS 'Error consultando el último número radicado2', ARRENDATARIOS 'Error consultando el último número radicado1'. Todos con raise TRUE.
- Regla: EXCEPTION WHEN OTHERS en NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM)
- Mensaje: 11Error consultando el último número radicado...||sqlerrm / Error consultando el último número radicado2||sqlerrm / Error consultando el último número radicado1||sqlerrm
- Tablas: ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: Error al resolver el número de solicitud con NRO_SOL es bloqueante; los textos difieren por tramo (hallazgo cosmético).

### RN-NEW-57 (directa, calculo, F6)
- Descripción: NRO_SOL resuelve la solicitud del arrendatario en ARRNDTRIOS: si la solicitud del siniestro no es su propia principal (PRINCIPAL != SES) busca con ARR_SES_NMRO = principal y ARR_ESTDO = 'A'; si es la misma, con ARR_SES_NMRO = SES y ARR_ESTDO = 'V'. Si no halla, informa (I, FALSE) y devuelve NULL. Con principal nula, PRINCIPAL != SES es desconocido y cae al ELSE.
- Regla: SELECT ARR_SES_NMRO INTO PRINCIPAL FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = SES; IF PRINCIPAL != SES ... ARR_ESTDO = 'A' ELSE ... arr_estdo = 'V'
- Mensaje: No encontro arrendatario principal / No encontro arrendatario cuando son diferentes / No encontro arrendatario cuando son iguales
- Tablas: ARRNDTRIOS
- Origen: NRO_SOL (fmt:L13574-L13617)
- Nota del clasificador: NRO_SOL resuelve la solicitud del arrendatario con ARR_ESTDO 'A' o 'V' según principal; si no halla, advierte y devuelve NULL (hallazgo con principal nula).

### RN-NEW-84 (directa, calculo, F12)
- Descripción: Tras el upsert de RE01 se ajustan los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO: si ANT_DIAS_DSFSE = 0 se suma DVA_VLOR_DSFSE; si no, solo cuando el valor de desfase cambió (ANT_VLOR_DSFSE distinto de DVA_VLOR_DSFSE) se resta (ANT_DIAS_DSFSE/30)*ANT_VLOR_DSFSE y se suma DVA_VLOR_DSFSE. CORRECCIÓN (H-26): la forma comparaba ANT_DIAS_DSFSE (días) contra DVA_VLOR_DSFSE (valor), lo que casi siempre era verdadero. Se aplica tanto en la rama INSERT como en la rama UPDATE exitoso.
- Regla: IF :ANT_DIAS_DSFSE = 0 THEN acum := acum + :DVA_VLOR_DSFSE ELSIF :ANT_VLOR_DSFSE != :DVA_VLOR_DSFSE THEN acum := acum - ((:ANT_DIAS_DSFSE/30) * :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) (fmt:L2853-L2926)
- Nota del clasificador: DA-09 (H-26): corregida la comparación a valor contra valor, decisión del aprobador. Cambia los totales que se guardan frente a la forma original; validar con negocio.

### RN-NEW-85 (directa, calculo, F12)
- Descripción: CALCULAR_DESFASE suma V_VALOR por cada concepto procesado a los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO sin restar el valor previo. Si luego se valida DVA_VLOR_DSFSE en la misma edicion se puede duplicar el efecto (gotcha 2 de F12).
- Regla: :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + V_VALOR; :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + V_VALOR; :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + V_VALOR
- Mensaje: -
- Tablas: -
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: Hallazgo: suma V_VALOR a acumulados sin restar el previo; combinado con RN-078 puede duplicar el efecto (gotcha 2 de F12). Decisión de la persona.

### RN-NEW-89 (adaptada, calculo, F11)
- Descripción: En captura manual (GLOBAL.GENERA = 'N') al validar el concepto se actualizan los acumulados: SVE_VSN_VLOR_AVSDO pasa a 0 y AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO, SUM_SNA_VLOR_CNSTTDO y AMS_VLOR_AVSDO se ajustan restando el valor previo SVE_* y sumando el valor nuevo VSN_*. GLOBAL.PRIMER pasa a 'N'. Fidelidad: SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO no se actualizan en este punto.
- Regla: Los acumulados constituido y avisado de amparo, aviso y deuda se recalculan a partir de los valores de los conceptos recibidos, sin valores previos de pantalla (SVE_*).
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) (fmt:L7175-L7230)
- Nota del clasificador: Estado de pantalla pasa a valores calculados. SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO no se actualizan en este punto (fidelidad). Confianza media.

### RN-NEW-90 (adaptada, validacion_campo, F11)
- Descripción: La LOV CGFK$VSN_CNCPTO_VLOR lista los conceptos permitidos por ramo y amparo (VLRES_AMPRO_PRDCTO con VLRES_PRDCTO), excluye el concepto igual a su concepto base (vpr_cdgo <> vpr_vlor_base) y filtra por estado de cuenta: con TOOLBAR.RETIRADA = 'S' lista todos y en otro caso solo los 'R'. El concepto no se puede cambiar una vez creado (Update Allowed = No). En el fuente aparece vpr_vlor_base en el WHERE y vpr_vlor_bse en el SELECT (H-13).
- Regla: El concepto debe estar permitido para el ramo y amparo (VLRES_AMPRO_PRDCTO), distinto de su concepto base; si la solicitud no está retirada solo se aceptan conceptos con VPR_ESTDO_CNTA 'R'.
- Mensaje: -
- Tablas: VLRES_AMPRO_PRDCTO, VLRES_PRDCTO
- Origen: LOV CGFK$VSN_CNCPTO_VLOR (fmt:L15415)
- Nota del clasificador: Nace de la LOV; H-13: WHERE usa vpr_vlor_base y SELECT vpr_vlor_bse. Confianza media.

### RN-NEW-92 (adaptada, persistencia, F11)
- Descripción: PRE-INSERT de VSN asigna los valores por defecto de la fila: claves heredadas del amparo (VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_NMRO_SNSTRO), tipo de liquidacion '02', fecha de reporte = SNA_FCHA_AVSO, estado '02' y usuario = P_CODIGO_USUARIO. VSN_FCHA_MDFCCION := SYSDATE esta comentado.
- Regla: Valores por defecto de la fila VSN: claves del amparo, liquidación '02', fecha de reporte = fecha de aviso, estado '02' y usuario recibido como parámetro de entrada.
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: PRE-INSERT (VSN) (fmt:L7022-L7056)
- Nota del clasificador: El usuario viene de P_CODIGO_USUARIO; constantes '02' configurables.

### RN-NEW-97 (directa, calculo, F15)
- Descripción: FU_ACTUALIZA_DEUDA, valor de deuda por concepto de VLRES_SNSTROS (sin recibo, orden VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR). Si constituido <> 0: amparo <> '01' => menor entre avisado y constituido; amparo '01' => avisado si VPR_TPO_VLOR='R', constituido en otro caso. Si constituido = 0: avisado si 'R', 0 en otro caso.
- Regla: IF VSN_VLOR_CNSTTDO <> 0 THEN IF VSN_CDGO_AMPRO != '01' THEN VALOR := LEAST(VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO) ELSE IF VPR_TPO_VLOR = 'R' THEN VALOR := VSN_VLOR_AVSDO ELSE VALOR := VSN_VLOR_CNSTTDO; ELSE IF VPR_TPO_VLOR = 'R' THEN VALOR := VSN_VLOR_AVSDO ELSE VALOR := 0
- Mensaje: -
- Tablas: VLRES_SNSTROS, VLRES_PRDCTO, AVSOS_SNSTROS
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: Valor de deuda por concepto: menor entre avisado y constituido si amparo <> '01'; en '01' avisado si 'R', constituido en otro caso. Amparo '01' configurable.

### RN-NEW-98 (directa, calculo, F15)
- Descripción: FU_ACTUALIZA_DEUDA, reparto de lo ya pagado/afianzado: el total previo se asigna secuencialmente por concepto, hasta el valor de cada concepto, y se descuenta del saldo por repartir.
- Regla: IF TOTAL_PGDO_AFNZDO > 0 THEN IF TOTAL_PGDO_AFNZDO >= VALOR THEN VALOR_PGDO_AFNZDO := VALOR ELSE VALOR_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO; TOTAL_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO - VALOR_PGDO_AFNZDO
- Mensaje: -
- Tablas: VLRES_DDAS
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: Reparto secuencial de lo pagado/afianzado por concepto hasta el valor de cada uno.

## Código fuente de la forma citado por las reglas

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2412-L2428 | WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO)
DECLARE
	V_FECHA DATE;
	l_fecha DATE;
	l_obsr  VARCHAR2(4000);
	
BEGIN
  IF :DRV_FCHA_AVISO > SYSDATE THEN 
    MOSTRAR_MENSAJE('La Fecha de Aviso no Puede ser  Mayor a la Fecha Actual','E',FALSE);
  END IF;
  IF NOT :System.Form_Status = 'QUERY' THEN
    VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  END IF;
 
END;	                                       
	                                       

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2668-L2681 | WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA)
BEGIN
  IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a 6 meses','E',TRUE);
  END IF;
  IF :DVA_FCHA_MRA  > :DRV_FCHA_AVISO THEN 
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser  Mayor a la Fecha de Aviso','E',TRUE);
  ELSE
    VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  END IF; 
EXCEPTION
  	WHEN OTHERS THEN
  	  MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2685-L2755 | KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
DECLARE
	EXISTE          VARCHAR2(1);
	ESTA            VARCHAR2(1);
	FECHA_INGRESO   DATE;
	ultima_fecha_mora DATE;
	

BEGIN
	-- Se ingresa validación para dar solución al mantis Nol 5151 para que la fecha de mora no sea menor a la fecha de ingreso GGM. 20/02/2012
	FECHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(:DVA.DVA_NMRO_SLCTUD,:SNA.SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:PARAMETER.P_CODIGO_RAMO,'01'));
	IF TRUNC(:DVA_FCHA_MRA) < FECHA_INGRESO THEN
	  MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro','E',TRUE);
	END IF;
	
	IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a 6 meses','E',TRUE);
  END IF;
  
  BEGIN
  	 SELECT 'S'
  	   INTO EXISTE
  	  FROM AVSOS_SNSTROS
  	  WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
  	    AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA;
  	 MOSTRAR_MENSAJE('El siniestro ya ha sido ingresado. Existe el número de la solicitud y la fecha de mora creados.' ,'E',TRUE);
  EXCEPTION
  	 WHEN NO_DATA_FOUND THEN
  	   null;   
  END;
  
  -- SE DEBE VALIDAR QUE NO PUEDAN INSERTAR UN SINIESTRO CON FECHA DE MORA ANTERIOR. SPPC. 31/10/2023
    select max(a.sna_fcha_snstro)
     into ultima_fecha_mora
      from avsos_snstros a, ampros_snstros m
     where a.sna_nmro_item = :DVA_NMRO_SLCTUD
       and a.sna_nmro_snstro=m.ams_nmro_snstro
       and m.ams_cdgo_ampro='01';
       
    if :DVA_FCHA_MRA <= ultima_fecha_mora then
    	  --:snstro_doble := 'S';
    		MOSTRAR_MENSAJE('Existe un siniestro con fecha de mora  mas reciente '||ultima_fecha_mora ||'. No se puede grabar este siniestro.','E',False);
    		--CLEAR_FORM(no_commit, full_rollback);
    		EXIT_FORM(NO_COMMIT,FULL_ROLLBACK);
    end if; 
    
  
  ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  IF ESTA = 'S' THEN
    MOSTRAR_MENSAJE('El rango de la fecha ya ha sido pagado en otro siniestro','E',TRUE);
    CLEAR_FORM(no_commit, full_rollback);
  END IF;		
  	
  IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN
    :GLOBAL.SUMAR := 'N';
    PR_BUSCAR_RSGOS_VGNTES; 
    :GLOBAL.SUMAR := 'S';
    :GLOBAL.CAMBIO_FECHA := 'N';
    NEXT_ITEM;
  ELSE
    IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN
      :GLOBAL.SUMAR := 'N';
      :GLOBAL.CAMBIO_FECHA := 'S';
      
      PR_BUSCAR_RSGOS_VGNTES_DIF_MRA; 
      :GLOBAL.SUMAR := 'S';
      END IF;
      NEXT_ITEM;
   END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14952-L14991 | PR_VALIDA_PAGO_ANTERIOR
Function pr_valida_pago_anterior(solicitud number,fecha_snstro date) return varchar2 IS

  cursor c_lqdcnes is
      select lqt_fcha_dsde,lqt_fcha_hsta,vlq_vlor
        from lqdcnes_dtlle,vlres_lqdcion
       where lqt_nmro_slctud = solicitud
         and lqt_fcha_mra < fecha_snstro
         and lqt_estdo_lqdcion = '03'
         and lqt_nmro_slctud = vlq_nmro_slctud
         and lqt_tpo_lqdcion = vlq_tpo_lqdcion
         and lqt_prdo  = vlq_prdo
         and lqt_serie = vlq_serie
         and vlq_orgen not in ('V','E','N','A','R')
         order by lqt_fcha_dsde;
       
fechad   date;
fechah   date;
valor    number;
esta     varchar2(1):='N';

begin
   open  c_lqdcnes;
   loop
     fetch c_lqdcnes into fechad,fechah,valor;
     if c_lqdcnes%notfound  then
         exit;
     end if;
     if trunc(fecha_snstro) between trunc(fechad) and trunc(fechah) then
       esta := 'S';
       if valor <= 0 then
         esta := 'N';
       end if;
     end if;
   end loop;
   close c_lqdcnes;
   Return esta;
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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L15247-L15263 | F_POLIZA_PROVISORIA
FUNCTION F_POLIZA_PROVISORIA(P_CIA       NUMBER,
                             P_SECCION   NUMBER,
                             P_RAMO      NUMBER,
                             P_POLIZA    PLZAS.POL_POLIZA_SIMON%TYPE,
                             P_TERMOK    OUT VARCHAR2,
                             P_ANUPOL    OUT VARCHAR2) RETURN VARCHAR2 IS
  V_PROVISORIA VARCHAR2(3);

BEGIN
  SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA(P_CIA,P_SECCION,P_RAMO,P_POLIZA,V_PROVISORIA,P_TERMOK,P_ANUPOL);

  RETURN(V_PROVISORIA);
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('Error consultando si la póliza es Provisoria','E',TRUE);
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3912-L3991 | PRE-INSERT (SNA)
DECLARE
	
	V_FECHA     DATE;
	CERTIFICADO NUMBER(10);
	
BEGIN
  IF NOT :System.Form_Status = 'QUERY' THEN
    IF :SNSTRO_DOBLE = 'S' THEN
  	  MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
    END IF;
  END IF;

  IF :SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO= 0 THEN 
    MOSTRAR_MENSAJE('No Puede Crear un Siniestro con Valores en Cero','E',TRUE); 
  END IF;   

  IF :SNA_NMRO_SNSTRO IS NULL THEN
   	BEGIN
     ACT_CONSEC;
   	EXCEPTION
   		WHEN OTHERS THEN
   		 MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
   	END;

   END IF;

   :SNA_NMRO_ITEM        := :DVA_NMRO_SLCTUD;              
   IF :SNA_CAUSA_SNSTRO IS NULL THEN
      :SNA_CAUSA_SNSTRO  := '01';
   END IF ;                
   
  IF :DVA_NMRO_PLZA IS NOT NULL THEN
    :SNA_NMRO_PLZA        := :DVA_NMRO_PLZA;          
    :SNA_CLSE_PLZA        := :DVA_CLSE_PLZA;               
    :SNA_RAM_CDGO         := :DVA_RAM_CDGO;           
  END IF; 
  :SNA_FCHA_ESTDO       := :SNA_FCHA_AVSO;          
  :SNA_FCHA_SNSTRO      := :DVA_FCHA_MRA;           
  :SNA_VLOR_PGDO        := 0;             
  :SNA_ESTDO_SNSTRO     := '01';   
  :SNA_ESTDO_PGO        := '00';           
  :SNA_VLOR_GSTOS       := 0;          
  :SNA_VLOR_SLVMNTO_RCBRO := 0;        
  :SNA_NMRO_ITEM        := :DVA_NMRO_SLCTUD;   

   BUSCAR_CERTIFICADO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,CERTIFICADO);        
   :SNA_NMRO_CRTFCDO     := CERTIFICADO ;      
   :SNA_USRIO            := :parameter.p_codigo_usuario;         
   :SNA_FCHA_MDFCCION    := SYSDATE;           
   :SNA_FCHA_ULTMO_PGO   := null;          
   :SNA_DSCRPCION_ESTDO  := null;       
   IF (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL ) AND (:DRV_VLOR1<>:DRV_VLOR2)
    and (:DRV_VLOR1<>0 and :DRV_VLOR2<>0) THEN
    /*SI ENTRA POR ACA QUIERE DECIR QUE HUBO AUMENTO DE VALOR ASEGURADO Y PRIMERO INSERTA EL*/
    /*VALOR DEL PRIMER MES*/
     :SNA.SNA_DSCRPCION_ESTDO := 'A';
   END IF;
   :SNA_TPO_CBRNZA    := 'C';
   :SNA_TPOID_CBRDOR  := NULL;
   :SNA_NMROID_CBRDOR := NULL;

   -- POLIZA DE DESEMPLEO 29/01/2018  GGM
   :SNA_MARCA_POLIZA := :MARCA_POLIZA;
   V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(:DVA_NMRO_SLCTUD);
  
   IF :SNA_MARCA_POLIZA = 'D' AND  :PRDO_CARENCIA = 'SI' THEN
     IF V_FECHA IS NULL OR ROUND(MONTHS_BETWEEN(:DRV_FCHA_AVISO,V_FECHA),0) > 6 THEN
   	   :SNA_MARCA_OPERA_SNSTRO := 'S'; -- SI OPERA PARA SINIESTRO DE DESEMPLEO
   	 ELSE
   	   :SNA_MARCA_OPERA_SNSTRO := 'N';
   	 END IF;
   ELSE
  	 :SNA_MARCA_OPERA_SNSTRO := 'N'; 
   END IF;
   
exception
  when others then
    mostrar_mensaje('Error en pre-insert SNA  '||sqlerrm,'e',true);  
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10821-L10829 | ACT_CONSEC
PROCEDURE ACT_CONSEC IS
BEGIN
	:SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO);
EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('	Error en el consecutivo del siniestro..'||SQLERRM,'E',TRUE);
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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L1141-L1154 | WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR)
DECLARE 
  MENSAJE VARCHAR2(100);
BEGIN
  IF :DVA_NMRO_SLCTUD IS NOT NULL AND :DVA_FCHA_MRA IS NOT NULL THEN
     ANULAR_SINIESTRO(:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_NMRO_SLCTUD,:SNA_NMRO_SNSTRO,
     :DVA_FCHA_MRA,:SNA_FCHA_PGO,:PARAMETER.P_CODIGO_USUARIO,MENSAJE);
       COMMIT;
       MOSTRAR_MENSAJE('El siniestro ha sido anulado','E',FALSE);
  ELSE
     MOSTRAR_MENSAJE('Debe escoger primero el siniestro que desea anular.','E',TRUE);
  END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L1351-L1403 | WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA)
DECLARE

LISTA_PARAM ParamList;
AUX_FECHA   DATE; 
PERMISO     VARCHAR2(1);

BEGIN
	PERMISO := FUN_PERMISO_USUARIO(:PARAMETER.P_CODIGO_USUARIO,'IDSCPCION');
	IF PERMISO = 'N' THEN
		presentacion;	
	  GO_ITEM('DVA_NMRO_SLCTUD');
		MOSTRAR_MENSAJE('No existe permiso asignados para esta opción','E',TRUE);
	ELSE
    IF :DVA_FCHA_DSCPCION IS  NOT NULL THEN 
       MOSTRAR_MENSAJE('El Inmueble Ya Fue Desocupado ','I',FALSE);
    ELSE
      LISTA_PARAM:= Get_Parameter_List('LISTA'); 
      IF NOT Id_Null(LISTA_PARAM) THEN 
        Destroy_Parameter_List(LISTA_PARAM); 
      END IF; 
      LISTA_PARAM:= Create_Parameter_List('LISTA');
      Add_Parameter(LISTA_PARAM,'p_codigo_modulo',TEXT_PARAMETER,:PARAMETER.p_codigo_modulo);
      Add_Parameter(LISTA_PARAM,'p_codigo_usuario',TEXT_PARAMETER,:PARAMETER.p_codigo_usuario);
      Add_Parameter(LISTA_PARAM,'p_nombre_modulo',TEXT_PARAMETER,:PARAMETER.p_nombre_modulo);
      Add_Parameter(LISTA_PARAM,'p_codigo_compañia',TEXT_PARAMETER,:PARAMETER.p_codigo_compañia);
      Add_Parameter(LISTA_PARAM,'p_codigo_sucursal',TEXT_PARAMETER,:PARAMETER.p_codigo_sucursal);
      Add_Parameter(LISTA_PARAM,'p_nombre_compania',TEXT_PARAMETER,:PARAMETER.p_nombre_compania);
      Add_Parameter(LISTA_PARAM,'p_nombre_sucursal',TEXT_PARAMETER,:PARAMETER.p_nombre_sucursal);
      Add_Parameter(LISTA_PARAM,'p_permisos',TEXT_PARAMETER,PERMISO);
      IF :SYSTEM.FORM_STATUS = 'CHANGED' THEN
        PR_COMMIT(0);
      END IF;  
      :GLOBAL.SOLICITUD:= :DVA_NMRO_SLCTUD;
      CALL_FORM('IDSCPCION',hide,no_replace,no_query_only,LISTA_PARAM);	
      PRESENTACION;
      GO_ITEM('DVA_NMRO_SLCTUD');
      IF :GLOBAL.FCHA_DSCPCION IS NOT NULL THEN
         AUX_FECHA := TO_DATE(:GLOBAL.FCHA_DSCPCION, 'DD/MM/YYYY');
         :SYSTEM.MESSAGE_LEVEL:= 20;
         :DVA_FCHA_DSCPCION :=AUX_FECHA;
         :SYSTEM.MESSAGE_LEVEL:= 0;
          GO_BLOCK('DVA');
         EXECUTE_QUERY;
       
      END IF;
    END IF;
  END IF;
END;


 

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5821-L5845 | WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO)
/* CGFK$VALDIDATE_FK */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (:AMS.DSP_APR_DSCRPCION IS NULL) THEN
  BEGIN
    
CGFK$CHK_AMS_AMS_APR_FK(TRUE);  /* IN : Is the trigger item level?                       */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('EL Codigo de Amparo no Existe','E', TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
END;
IF :AMS_CDGO_AMPRO IN ('02','03','04','05') THEN
   :GLOBAL.ADICIONALES := 'S';
   IF :DVA_FCHA_DSCPCION IS NULL THEN
      MOSTRAR_MENSAJE('El Inmueble debe estar Desocupado para Recibir este Amparo','E', TRUE);
   END IF; 
END IF;
PR_TIPO_DE_PRIMA;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2797-L2810 | WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE)
DECLARE
	VALOR_CANON    NUMBER;
	VALOR_CUOTA    NUMBER;
	ASEG           VARCHAR2(2);
	
BEGIN
	VALOR_CANON := F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'01',ASEG);
	VALOR_CUOTA := F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'02',ASEG);
  :DVA_VLOR_DSFSE  := (:DVA_DIAS_DSFSE/30) * (VALOR_CANON + VALOR_CUOTA);
  IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_DIAS_DSFSE!=:DVA_DIAS_DSFSE  THEN
    CALCULAR_DESFASE;
  END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2853-L2926 | WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE)
IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_DSFSE!=:DVA_VLOR_DSFSE  THEN

   DECLARE CURSOR C_VLRES_SNSTRO IS
           SELECT RVL_VLOR 
             FROM RSGOS_VGNTES_AVLOR 
            WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD 
              AND RVL_CNCPTO_VLOR = '01' 
              AND RVL_CDGO_AMPRO  = '01'
              AND RVL_RAM_CDGO    = :SNA_RAM_CDGO;

   P_VLRES_SNSTRO   C_VLRES_SNSTRO%ROWTYPE;
   BEGIN
      OPEN C_VLRES_SNSTRO;
      FETCH C_VLRES_SNSTRO INTO P_VLRES_SNSTRO;
      IF C_VLRES_SNSTRO%FOUND THEN     
        BEGIN
        UPDATE VLRES_SNSTROS
           SET VSN_VLOR_AVSDO    = :DVA_VLOR_DSFSE,
               VSN_PRDOS         = :DVA_DIAS_DSFSE/30,
               VSN_USRIO         = :PARAMETER.P_CODIGO_USUARIO,
               VSN_FCHA_MDFCCION = SYSDATE
         WHERE VSN_CNCPTO_VLOR   = 'RE01'
           AND VSN_NMRO_SNSTRO   = :SNA_NMRO_SNSTRO
           AND VSN_CDGO_AMPRO    = '01'
           AND VSN_RAM_CDGO      = :SNA_RAM_CDGO;
        EXCEPTION
          WHEN OTHERS THEN 
            MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación.','E',TRUE); 
        END;
        IF SQL%NOTFOUND THEN
          BEGIN 
           INSERT INTO VLRES_SNSTROS
           (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
           VALUES('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
           :DVA_VLOR_DSFSE,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,
           SYSDATE,(:DVA_DIAS_DSFSE/30));
           IF SQL%NOTFOUND THEN
             MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
           ELSE
            IF :ANT_DIAS_DSFSE = 0 THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + :DVA_VLOR_DSFSE;
	     :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
            ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE)+ :DVA_VLOR_DSFSE;
             :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE )+ :DVA_VLOR_DSFSE;
            END IF;
           END IF;
          EXCEPTION
            WHEN OTHERS THEN
             MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
          END;
        ELSE
          IF :ANT_DIAS_DSFSE = 0 THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + :DVA_VLOR_DSFSE;
	     :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
          ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
          END IF;
        END IF;
      ELSE
         MOSTRAR_MENSAJE('El Siniestro No Tiene el Valor Avisado para el 
                          Amparo Basico ', 'I',FALSE);
         :DVA_DIAS_DSFSE := :ANT_DIAS_DSFSE; 
      END IF;
   END;
END IF;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14749-L14836 | CALCULAR_DESFASE
PROCEDURE CALCULAR_DESFASE IS
     CURSOR C_VLRES_SNSTRO IS
           SELECT RVL_CNCPTO_VLOR, RVL_VLOR ,DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02') REC
             FROM RSGOS_VGNTES_AVLOR 
            WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD 
              AND RVL_CNCPTO_VLOR IN ( '01' ,'02')
              AND RVL_CDGO_AMPRO  = '01'
              AND RVL_RAM_CDGO    = :SNA_RAM_CDGO;

   P_VLRES_SNSTRO   C_VLRES_SNSTRO%ROWTYPE;
   V_VALOR NUMBER;
BEGIN
    OPEN C_VLRES_SNSTRO;
    LOOP
      FETCH C_VLRES_SNSTRO INTO P_VLRES_SNSTRO;
      IF C_VLRES_SNSTRO%NOTFOUND THEN     
        EXIT;
      ELSE
        V_VALOR := (:DVA_DIAS_DSFSE/30) *  (P_VLRES_SNSTRO.RVL_VLOR);
        BEGIN
        UPDATE VLRES_SNSTROS
           SET VSN_VLOR_AVSDO    = V_VALOR,
               VSN_PRDOS         = :DVA_DIAS_DSFSE/30,
               VSN_USRIO         = :PARAMETER.P_CODIGO_USUARIO,
               VSN_FCHA_MDFCCION = SYSDATE
         WHERE VSN_CNCPTO_VLOR   = P_VLRES_SNSTRO.REC
           AND VSN_NMRO_SNSTRO   = :SNA_NMRO_SNSTRO
           AND VSN_CDGO_AMPRO    = '01'
           AND VSN_RAM_CDGO      = :SNA_RAM_CDGO;
        EXCEPTION
          WHEN OTHERS THEN 
            MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación. '||SQLERRM,'E',TRUE); 
        END;
        IF SQL%NOTFOUND THEN
          BEGIN 
           INSERT INTO VLRES_SNSTROS
           (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
           VALUES(P_VLRES_SNSTRO.REC,:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
           V_VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,
           SYSDATE,(:DVA_DIAS_DSFSE/30));
           IF SQL%NOTFOUND THEN
             MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.'||SQLERRM,'E',TRUE);
           END IF;
          EXCEPTION
            WHEN OTHERS THEN
             MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
          END;
        END IF;
        :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + V_VALOR;
        :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + V_VALOR;
        :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + V_VALOR;
      END IF;

      --- mantis 67821 GGM. 18/10/2018 TIENE QUE INSERTAR EN LA TABLA VLRES_DDAS PARA CUANDO INGRESEN EL RECIBO EL SUSTEMA LAS DESPLIEGUE
      BEGIN
        UPDATE VLRES_DDAS
           SET VLD_VLOR_CNSTTDO    = V_VALOR,
               VLD_USRIO         = :PARAMETER.P_CODIGO_USUARIO,
               VLD_FCHA_MDFCCION = SYSDATE
         WHERE VLD_CNCPTO_VLOR   = P_VLRES_SNSTRO.REC
           AND VLD_NMRO_SNSTRO   = :SNA_NMRO_SNSTRO
           AND VLD_CDGO_AMPRO    = '01';
      EXCEPTION
        WHEN OTHERS THEN 
          MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación EN VLRES_DDAS.  ','E',TRUE); 
      END;
      IF SQL%NOTFOUND THEN
        BEGIN 
          INSERT INTO VLRES_DDAS
              (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO, 
               VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION, VLD_ORGEN, VLD_NMRO_PGOS)
            VALUES(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_RAM_CDGO,P_VLRES_SNSTRO.REC,:SNA_NMRO_SNSTRO,'01',0,V_VALOR,
                   0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,'G',0);
          IF SQL%NOTFOUND THEN
            MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación. en vlres_ddas  '||SQLERRM,'E',TRUE);
          END IF;
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación. en vlres_ddas  '||SQLERRM,'E',TRUE);
        END;
      END IF; 

    END LOOP;
    CLOSE C_VLRES_SNSTRO;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7175-L7230 | WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR)
DECLARE
	EXISTE        NUMBER;
	EXISTE_P      NUMBER;
	
BEGIN  
	-- POLIZA DE DESEMPLEO 29/01/2018  GGM
  SELECT COUNT(8)
    INTO EXISTE_P
    FROM PLZAS
   WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA
     AND NVL(POL_POLIZA_SIMON,0) = 0;
  IF NVL(EXISTE_P,0) = 0 THEN
    SELECT COUNT(8)
      INTO EXISTE
      FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
       AND VPR_ESTDO_CNTA = 'R';       
     
	  IF NVL(EXISTE,0) > 0 THEN 
	    MOSTRAR_MENSAJE('La póliza fue expedida en SIMON, no le puede ingresar conceptos de recuperación  ','E',TRUE);
	  END IF;
  END IF;

  IF :MARCA_POLIZA = 'D' THEN
    IF NVL(EXISTE,0) > 0 THEN 
	    MOSTRAR_MENSAJE('La Solicitud tiene póliza de Desempleo, no le puede ingresar conceptos de recuperación  ','E',TRUE);
	  END IF;
  END IF;  
  
   
  PR_DESCRIBE_CONCEPTO;
  IF :GLOBAL.GENERA   = 'N' THEN 
    PR_BUSCA_CONCEPTO_SNSTRO;
    PR_VALIDA_CONCEPTO;
    BEGIN

		  :AMS.SVE_VSN_VLOR_AVSDO :=0;
		  :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
		
		  :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
		
		  :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
		
		  :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
		  :GLOBAL.PRIMER := 'N';
    END;
  END IF;
exception
  when others then
    mostrar_mensaje('Error en vsn_cncpto_vlor  '||sqlerrm,'e',true);  
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7283-L7326 | WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS)
BEGIN

IF :VSN_CNCPTO_VLOR != '01' THEN
  :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
  :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
  :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
   nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0); 
  :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) -
   nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
  :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
   nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
  :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0); 
  :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
  :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
ELSIF :VSN_CNCPTO_VLOR = '01' AND :VSN_PRDOS !=2 AND :VSN_PRDOS !=0 AND :GLOBAL.CAMBIO_FECHA = 'N' THEN
--MOSTRAR_MENSAJE(:GLOBAL.RETIRO,'E',FALSE);
--MOSTRAR_MENSAJE(:SNA_DSCRPCION_ESTDO,'E',FALSE);
 IF :GLOBAL.RETIRO = 'N' AND :SNA_DSCRPCION_ESTDO = 'A' THEN
  NULL;
 ELSIF :GLOBAL.RETIRO = 'S' AND :SNA_DSCRPCION_ESTDO IS NULL THEN
  mostrar_mensaje('No puede cambiar los períodos. El sistema ha detectado un retiro del seguro.','I',FALSE);
 /*ELSE
 	IF :GLOBAL.VLDO = 'N' THEN
  	MOSTRAR_MENSAJE('Si desea cambiar los períodos al canon de arrendamiento, debe hacerlo cambiando la fecha de mora.','E',FALSE);
 	END IF;*/
 END IF;
END IF;
 IF :GLOBAL.CAMBIO_FECHA = 'S' AND :VSN_PRDOS =1 AND :GLOBAL.VLDO = 'N' THEN
  -- PARA LOS CASOS DE FRACCIONADOS CON PERIODO = 2, PERO QUE SE DEBE PAGAR SOLO UN MES.
  IF :DVA_FCHA_MRA >= TO_DATE('15/'||TO_CHAR(add_months(SYSDATE,-1),'MM/YYYY'),'DD/MM/YYYY') AND TO_CHAR(:DVA_FCHA_MRA,'DD') != '01' THEN
    :VSN.DRV_FCHA_DSDE1 := :DVA_FCHA_MRA;
    :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:DVA_FCHA_MRA,1)-1;
    :VSN.DRV_DIAS1 := 30;
    :VSN.DRV_FCHA_DSDE2 := NULL;
    :VSN.DRV_FCHA_HSTA2 := NULL;
    :VSN.DRV_DIAS2 := 0;   
  END IF;
 END IF;

END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7678-L7699 | WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE)
DECLARE
	EXISTE  NUMBER;
	
BEGIN
	IF :VSN_FCHA_DSDE IS NOT NULL THEN
    SELECT COUNT(8)
      INTO EXISTE
      FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
       AND VPR_ESTDO_CNTA = 'S';
    IF NVL(EXISTE,0) > 0 THEN
      IF :VSN_FCHA_DSDE != :DVA_FCHA_MRA THEN
	      MOSTRAR_MENSAJE('La fecha desde no puede ser diferente a la fecha mora','E',TRUE);
      END IF;
    ELSE
      IF :VSN_FCHA_DSDE > trunc(SYSDATE) THEN
  	    MOSTRAR_MENSAJE('La fecha desde no puede ser mayor a la fecha actual','E',TRUE);
      END IF;  	
    END IF;
  END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7711-L7735 | WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA)
DECLARE
	EXISTE  NUMBER;
	
BEGIN
	IF :VSN_FCHA_HSTA IS NOT NULL THEN
    SELECT COUNT(8)
      INTO EXISTE
      FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
       AND VPR_ESTDO_CNTA = 'S';
    IF NVL(EXISTE,0) > 0 THEN
      IF :VSN_FCHA_HSTA > ADD_MONTHS(:DVA_FCHA_MRA,:VSN_PRDOS)-1 THEN
	      MOSTRAR_MENSAJE('La fecha hasta no puede ser mayor a la mora mas los periodos','E',TRUE);
      END IF;
    ELSE
      IF :VSN_FCHA_HSTA > TRUNC(SYSDATE) THEN
	      MOSTRAR_MENSAJE('La fecha hasta no puede ser mayor a la fecha actual','E',TRUE);
      END IF;  	
    END IF;
    IF :VSN_FCHA_HSTA < :VSN_FCHA_DSDE THEN
	    MOSTRAR_MENSAJE('La fecha hasta no puede ser menor a la fecha desde','E',TRUE);
    END IF;
  END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7022-L7056 | PRE-INSERT (VSN)
DECLARE 
 VALOR VARCHAR2(4);
BEGIN
/* SI ES UN CONCEPTO DE RECUPERACION MENSUAL DEBE TENER VALOR CONSTITUIDO PARA QUE EL */
/* PROCESO DE CIERRE SUME MENSUAL ESTOS CONCEPTOS*/
IF :VPR_TPO_VLOR = 'R' THEN
  BEGIN
   SELECT VPR_VLOR_BSE INTO VALOR
     FROM VLRES_PRDCTO
    WHERE VPR_VLOR_BSE = :VSN_CNCPTO_VLOR;
    :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN 
       NULL;
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('ERROR AL CAPTURAR EL CONCEPTO','E',FALSE);
  END;
END IF;

 :VSN_CDGO_AMPRO    := :AMS_CDGO_AMPRO;        
 :VSN_RAM_CDGO      := :AMS_RAM_CDGO;       
 :VSN_NMRO_SNSTRO   := :AMS_NMRO_SNSTRO;        
 :VSN_LQDCION       := '02';      
 :VSN_FCHA_RPRTE    := :SNA.SNA_FCHA_AVSO;                
 :VSN_ESTDO         := '02';      
 :VSN_USRIO         := :parameter.p_codigo_usuario;      
-- :VSN_FCHA_MDFCCION :=SYSDATE;
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
    	MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF;

END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6376-L6385 | PRE-UPDATE (VSN)
/* HAY QUE MODIFICAR LOS VALORES PARA QUE EL AUMENTO SE BORRE Y QUEDE SOLAMENTE EL INICIAL*/
 IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
   :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
   :VSN.VSN_VLOR_AVSDO   := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
 END IF;

IF :VPR_TPO_VLOR = 'R' THEN
  :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS;
END IF;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5643-L5666 | PRE-INSERT (AMS)
/* CGFK$CLR_FK_ON_INS */
/* Clear foreign key columns if any optional columns are null */

 :AMS_RAM_CDGO     := :SNA_RAM_CDGO;               
 :AMS_NMRO_ITEM    := :SNA_NMRO_ITEM;                
 :AMS_FCHA_MRA     := :SNA_FCHA_SNSTRO;              
 :AMS_NMRO_SNSTRO  := :SNA_NMRO_SNSTRO;               
 IF  :AMS_CDGO_CAUSA  IS NULL THEN
  :AMS_CDGO_CAUSA :=  :SNA_CAUSA_SNSTRO;  
 END IF;               
 :AMS_NMRO_CRTFCDO  := :SNA_NMRO_CRTFCDO;          
 :AMS_VLOR_PGDO     := 0;              
 :AMS_ESTDO         := '02';              
 :AMS_USRIO         := :parameter.p_codigo_usuario;             
 IF :AMS_FCHA_MDFCCION IS NULL THEN 
    :AMS_FCHA_MDFCCION := SYSDATE;             
 END IF;
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
   	MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L11953-L11984 | PR_DESCRIBE_CONCEPTO
PROCEDURE PR_DESCRIBE_CONCEPTO IS
   
BEGIN
   BEGIN
      SELECT VPR_DSCRPCION,VPR_VLOR_BSE,VPR_TPO_VLOR  INTO :VSN.DSP_DSCRPCION,:VPR_VLOR_BSE,:VPR_TPO_VLOR
      FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :VSN_RAM_CDGO AND
                              VPR_CDGO     = :VSN_CNCPTO_VLOR;
   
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

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L11989-L12023 | PR_BUSCA_CONCEPTO_SNSTRO
PROCEDURE PR_BUSCA_CONCEPTO_SNSTRO IS

   CURSOR C_VLRES_SNSTROS IS 
   SELECT SNA_NMRO_SNSTRO 
     FROM AVSOS_SNSTROS 
    WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
      AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA
      AND SNA_ESTDO_SNSTRO NOT IN ('03','04','06');    
   x   VARCHAR2(4);        
   P_VLRES_SNSTROS C_VLRES_SNSTROS%ROWTYPE;   
BEGIN
  OPEN C_VLRES_SNSTROS;
  LOOP
    FETCH C_VLRES_SNSTROS INTO P_VLRES_SNSTROS;
    IF C_VLRES_SNSTROS%NOTFOUND THEN 
       EXIT;
    ELSE
       BEGIN
         SELECT VSN_CNCPTO_VLOR 
           INTO x 
           FROM VLRES_SNSTROS 
          WHERE VSN_NMRO_SNSTRO = P_VLRES_SNSTROS.SNA_NMRO_SNSTRO
            AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR 
            AND VSN_CDGO_AMPRO  = :AMS_CDGO_AMPRO
            AND VSN_RAM_CDGO    = :VSN_RAM_CDGO;
            MOSTRAR_MENSAJE('El Concepto ya fue Registrado en otro Siniestro','E',TRUE);
       EXCEPTION
         WHEN NO_DATA_FOUND THEN
              null;  
       END;
    END IF;   
  END LOOP;
  CLOSE C_VLRES_SNSTROS;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L188-L666 | KEY-COMMIT
DECLARE
  CURSOR C_DEUDA IS
	  SELECT *
      FROM VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
       
                	    
R_DEUDA         	    C_DEUDA%ROWTYPE;
EXISTE_S              NUMBER;			
NUMERO		            NUMBER;
V_PERMITIDO	          VARCHAR2(1):= 'N';
ESTA                  VARCHAR2(1);
EXISTE                NUMBER;
EXISTE_CASO           NUMBER;
V_ID_RESPONSABLE      NUMBER;
V_TIPO_ID_RESPONSABLE VARCHAR2(4);
V_ALISTA              NUMBER;
VR_SINIESTRO          NUMBER;
VR_SEGURO             NUMBER;
VR_DIF_CANON          NUMBER;
VR_DIF_CUOTA          NUMBER;
FECHA                 DATE;
VR_SEGURO_ADMON       NUMBER;
VR_SINIADMON          NUMBER;
TIPO_SNSTRO           NUMBER;
VALOR_C               NUMBER;
V_TIPO                PLZAS.POL_TPOPLZA%TYPE;
SUCURSAL              PLZAS.POL_SUC_CDGO%TYPE;
INSERTA_CANON         VARCHAR2(1):='N';
INSERTA_CUOTA         VARCHAR2(1):='N';
V_FECHA               DATE;
l_obsr                VARCHAR2(4000);
EXISTE_SNSTRO         NUMBER;
V_FECHA_DESDE         DATE;
FCHA_VENC_LIM         DATE;
VMENSAJE							VARCHAR2(500);
V_DRV_VLOR_CNSTTDO NUMBER; --MABO
V_POL_FCHA_HSTA_ACTUAL	DATE;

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
 	    SELECT COUNT(8)
 	      INTO EXISTE_SNSTRO
        FROM VLRES_SNSTROS, VLRES_PRDCTO
       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
         AND VSN_CNCPTO_VLOR = VPR_CDGO
         AND VPR_ESTDO_CNTA = 'S';
 	    IF NVL(EXISTE_SNSTRO,0) > 0 THEN 
 	    	IF :GLOBAL.VLDO = 'N' AND :TIPO_POLIZA = 'I' THEN
		      BEGIN
		        SELECT MIN(LQT_FCHA_DSDE)
		          INTO V_FECHA_DESDE
		          FROM LQDCNES_DTLLE
		         WHERE LQT_NMRO_SLCTUD = :DVA_NMRO_SLCTUD
		           AND LQT_FCHA_MRA = :DVA_FCHA_MRA;
		        IF V_FECHA_DESDE != :DVA_FCHA_MRA THEN
		      	  MOSTRAR_MENSAJE('La fecha desde de la liquidacion es : '||V_FECHA_DESDE||' y es diferente a la fecha de mora..Si cambió la fecha de mora dé enter para confirmarla','E',TRUE);
		        END IF; 
		      EXCEPTION
		      	WHEN NO_DATA_FOUND THEN
		      	  V_FECHA_DESDE := NULL;
		      END;
	      END IF;
    END IF; 	    
      -- Se valida que el valor del canon en el seguro y en indemnizaciones queden iguales
      BEGIN
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'01',VR_SEGURO,VR_SINIESTRO);
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'02',VR_SEGURO_ADMON,VR_SINIADMON);
                
        FECHA  := TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
             
        IF VR_SINIESTRO > 0 AND VR_SEGURO > 0 THEN        
          IF VR_SINIESTRO != VR_SEGURO THEN            
            VR_DIF_CANON  := VR_SEGURO - VR_SINIESTRO;

            BEGIN
     	        INSERT INTO AMNTOS_SNSTROS
                 VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'01',VR_DIF_CANON,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,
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
          VR_DIF_CUOTA  := VR_SEGURO_ADMON - VR_SINIADMON;
            
          BEGIN
     	      INSERT INTO AMNTOS_SNSTROS
               VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'02',VR_DIF_CUOTA,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,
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
   
      /* el desarrollo se deshabilita a petición de Gloria Rodriguez. Hasta nueva orden o
         ajustes a la definición.Correo #27189136 del 1 de junio de 2006. SPPC.
    
      BEGIN
 	
 	      -- VERIFICA SI EL SUARIO TIENE DELEGACION PARA INGRESAR EL SINIESTRO POR EL VALOR 
 	      -- RECLAMADO
        VALIDAR_INGRESO_SINIESTRO(:SNA_NMRO_SNSTRO,USER,V_PERMITIDO);
        IF V_PERMITIDO = 'N' THEN
     	    MOSTRAR_MENSAJE('El siniestro ha quedado pendiente de autorización. El usuario no tiene la delegación para este valor de siniestro','E',FALSE);
     	    ENVIAR_CORREO_ELEC(:sna_nmro_snstro);
     	    :SNA_ESTDO_SNSTRO := '09';
     	    :SNA_ESTDO_PGO    := '02';
        END IF;     
      EXCEPTION
   	    WHEN OTHERS THEN
   	      MOSTRAR_MENSAJE(SQLERRM,'E',FALSE);
   	      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
      END;	   
      */
      --mostrar_mensaje('validar dva '||validar_dva,'e',false);
      
      IF VALIDAR_DVA = 'N' THEN
        VALIDAR_CUOTA;
        VALIDA_CNCPTO_SIN;
        IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN
          -- VERIFICA SI LA DEUDA FUE CREADA
          ---mostrar_mensaje('despues validar dva '||validar_dva,'e',false);
          IF VALIDAR_DEUDA = 'N' THEN
       	    BEGIN
              SELECT COUNT(9)
                INTO NUMERO
                FROM VLRES_DDAS
               WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
                 AND VLD_FCHA_MRA    = :DVA_FCHA_MRA;
              IF NVL(NUMERO,0) = 0 THEN
                MOSTRAR_MENSAJE('No se creó la deuda del siniestro. Consulte al administrador del sistema. '||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
              ELSE
              	-- PAGOS ANTICIPADOS
              	-- SE CREO LA TABLA DE SNSTROS_NUEVOS PARA EL MANEJO DE TELEGRAMAS Y CARTAS GGM. 03/08/2012
              	BEGIN
          	      INSERT INTO SNSTROS_NUEVOS
          	        VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO, SYSDATE);
          	        --COMMIT;  JRIO 26/06/2019
              	EXCEPTION 
              	 WHEN DUP_VAL_ON_INDEX THEN
              	   NULL;	
                 WHEN OTHERS THEN
                   MOSTRAR_MENSAJE('Error insertando en snstros nuevos.'||sqlerrm,'E',FALSE);
                   CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                   PRESENTACION;
              	END;
              	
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

              
                -- SE SUMA A LA DEUDA EL VALOR DE LA DIFERENCIA SI LA HUBO CUANDO ES FRACCIONADO, PORQUE ESTABA QUEDANDO LOS DOS MESES CON EL PRIMER VALOR  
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
                  BEGIN
            	      UPDATE VLRES_DDAS
            	         SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CUOTA * :VSN_PRDOS)
            	       WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM
            	         AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO
            	         AND VLD_CNCPTO_VLOR = '02';
            	    EXCEPTION
                    WHEN OTHERS THEN
         	            MOSTRAR_MENSAJE('Error actualizando la deuda .'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
                  END;                    	           
                END IF;
            	
              --  COMMIT;
                -- Se incluye esta actualización para que actualice el responsable del caso en ubicación G.G.M. 23/06/2011
                -- Porque si se deja en el paquete de ubicación exige un rollback requerido
            
                BEGIN
                  SELECT SNA_NMROID_CBRDOR,SNA_TPOID_CBRDOR, NUMERO_ALISTAMIENTO
                    INTO V_ID_RESPONSABLE, V_TIPO_ID_RESPONSABLE, V_ALISTA
                    FROM AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO OA, DEUDAS_CLIENTES DE
                   WHERE SNA_NMRO_ITEM   = :DVA_NMRO_SLCTUD 
                     AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA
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
                         FECHA_MODIFICACION	= SYSDATE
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
                	IF C_DEUDA%NOTFOUND THEN
                		EXIT;
                	END IF;
                 	
                  SELECT COUNT(9)
                    INTO NUMERO
                    FROM VLRES_DDAS
                   WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
                     AND VLD_FCHA_MRA    = :DVA_FCHA_MRA
                     AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
                  IF NVL(NUMERO,0) = 0 THEN
                  	SELECT COUNT(8)
                  	  INTO EXISTE_S
                  	  FROM VLRES_PRDCTO
                  	 WHERE VPR_CDGO = R_DEUDA.VSN_CNCPTO_VLOR
                  	   AND VPR_ESTDO_CNTA = 'S';
                  	   
                  	IF NVL(EXISTE_S,0) > 0 THEN 
                  		BEGIN
	                	    INSERT INTO VLRES_DDAS
	                	      SELECT :DVA_NMRO_SLCTUD,
	                	             :DVA_FCHA_MRA,
	                	             VSN_RAM_CDGO,
	                	             VSN_CNCPTO_VLOR,
	                	             VSN_NMRO_SNSTRO,
	                	             VSN_CDGO_AMPRO,
	                	             0,
	                	             VSN_VLOR_CNSTTDO,
	                	             0,
	                	             VSN_USRIO,
	                	             VSN_FCHA_MDFCCION,
	                	             'G',2
	                	        FROM VLRES_SNSTROS
	                	       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
	                	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
	                	    --COMMIT;  JRIO 26/06/2019
	                	  EXCEPTION
	                		  WHEN OTHERS THEN
	                        MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	                        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	                        PRESENTACION;
	                    END;
                  	ELSE
	                	  BEGIN
	                	    INSERT INTO VLRES_DDAS
	                	      SELECT :DVA_NMRO_SLCTUD,
	                	             :DVA_FCHA_MRA,
	                	             VSN_RAM_CDGO,
	                	             VSN_CNCPTO_VLOR,
	                	             VSN_NMRO_SNSTRO,
	                	             VSN_CDGO_AMPRO,
	                	             0,
	                	             VSN_VLOR_AVSDO,
	                	             0,
	                	             VSN_USRIO,
	                	             VSN_FCHA_MDFCCION,
	                	             'G',2
	                	        FROM VLRES_SNSTROS
	                	       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
	                	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
	                	    --COMMIT;  JRIO 26/06/2019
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
                                
                SELECT COUNT(8)
                  INTO TIPO_SNSTRO
                  FROM VLRES_SNSTROS
                 WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
                   AND VSN_CNCPTO_VLOR = '01';
                IF NVL(TIPO_SNSTRO,0) = 0 THEN
                	BEGIN
                	  UPDATE SNSTROS_NUEVOS
                	     SET SNV_TIPO_SNSTRO = 'R'
                	   WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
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
  --MABO RESERVAS INICIO
    GO_BLOCK('VSN');
    FIRST_RECORD;  
    BEGIN
    	SELECT POL_TPOPLZA
    	  INTO V_TIPO
    	  FROM PLZAS
    	 WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
      IF V_TIPO = 'C' THEN
		    LOOP
		      IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN	
			      V_DRV_VLOR_CNSTTDO := nvl(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO;
			    END IF;
			    EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
		      NEXT_RECORD;
		    END LOOP;
		    IF NVL(V_DRV_VLOR_CNSTTDO,0 ) <> 0 THEN
		       pkg_cntrol_reserva.prc_ingreso_reserva(:SNA.SNA_NMRO_SNSTRO,
		                          :SNA.SNA_RAM_CDGO,V_DRV_VLOR_CNSTTDO,VMENSAJE);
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

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6394-L6588 | POST-UPDATE (VSN)
DECLARE 
 VALOR_INI        NUMBER(18,2);
 TIPO_SNSTRO      NUMBER;
BEGIN
IF :AMS.SVE_VSN_VLOR_AVSDO   != :VSN.VSN_VLOR_AVSDO THEN
 IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN
   BEGIN
    IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
      PR_CAMBIA_LIQUIDACION;
    ELSE
     PR_ENVIA_LIQUIDACION;
    END IF;
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('ERROR EN PR_ENVIA_LIQUIDACION','E',TRUE);
   END;
 END IF;
 IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN
  IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
   /* DETECTA AUMENTO ENTRE LA FECHA DE MORA Y LA FECHA ACTUAL Y EL USUARIO DECIDE NO */
   /*PAGAR ESE AUMENTO REALIZADO POR EL SEGURO. POR TANTO SE DEBE BORRAR EL REGISTRO QUE */
   /*SE CREA EN LA TABLA DE AUMENTOS DE SINIESTROS Y ACTUALIZAR EL INICIAL AL VALOR QUE */
   /*EL USUARIO DIGITO*/
   IF :VSN.VSN_VLOR_AVSDO <= :VSN.VSN_VLOR_CNSTTDO THEN
     BEGIN
       UPDATE AMNTOS_SNSTROS
          SET AMN_VLOR        = :VSN.VSN_VLOR_AVSDO/:VSN.VSN_PRDOS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
          AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
          AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
          AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
   ELSE
     BEGIN
       UPDATE AMNTOS_SNSTROS
          SET AMN_VLOR        = :VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
          AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
          AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
          AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
   END IF;
     BEGIN
       DELETE AMNTOS_SNSTROS
        WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
          AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
          AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
          AND AMN_FCHA_AMNTO  = ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1)
          AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error eliminando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;  
  ELSE
   IF :VSN.VSN_VLOR_AVSDO <= :VSN.VSN_VLOR_CNSTTDO THEN
     BEGIN
       UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR        = :VSN.VSN_VLOR_AVSDO/:VSN.VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;
    ELSE
     BEGIN
       UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR        = :VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error actualizando el registro en amntos_snstros.'||SQLERRM,'E',TRUE);
     END;     
    END IF;
   END IF;
 END IF;   
END IF;

IF :DRV_VLOR_AVSDO >  :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO is null THEN
  IF :VPR_VLOR_BSE IS NULL AND  :VPR_TPO_VLOR = 'S' THEN
    MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '||
                     :DSP_DSCRPCION ,'E',TRUE);
 ELSE
  IF :VPR_TPO_VLOR = 'S' THEN
   BEGIN
    UPDATE VLRES_SNSTROS
       SET VSN_VLOR_AVSDO=:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,
           VSN_VLOR_CNSTTDO = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
     WHERE VSN_NMRO_SNSTRO = :AMS_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE
       AND VSN_CDGO_AMPRO  = :AMS_CDGO_AMPRO
       AND VSN_RAM_CDGO    = :AMS_RAM_CDGO
       AND VSN_LQDCION     = '02';
   IF SQL%NOTFOUND THEN
     /*CREA EL REGISTRO EN VALORES SINIESTROS PARA LA RECUPERACION MENSUAL*/
     INSERT INTO VLRES_SNSTROS
     (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
     VALUES(:VPR_VLOR_BSE, :AMS_NMRO_SNSTRO,:AMS_CDGO_AMPRO,:AMS_RAM_CDGO,          
 	   '02',:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,(:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS,:SNA.SNA_FCHA_AVSO,         
	    '02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,:VSN_PRDOS);
     IF SQL%NOTFOUND THEN
       MOSTRAR_MENSAJE('No inserto el registro para la recuperación mensual.','E',TRUE);
    END IF; 
   END IF;             
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual.'||SQLERRM,'E',TRUE);
   END;
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error actualizando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

  END IF;
 END IF; 
END IF;


IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '01';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;

IF :VSN.VSN_CNCPTO_VLOR = 'RM02' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN

   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '02';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;

SELECT COUNT(8)
  INTO TIPO_SNSTRO
  FROM VLRES_SNSTROS
 WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
   AND VSN_CNCPTO_VLOR = '01';
IF NVL(TIPO_SNSTRO,0) = 0 THEN
 	BEGIN
 	  UPDATE SNSTROS_NUEVOS
 	     SET SNV_TIPO_SNSTRO = 'R'
	   WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
  EXCEPTION 
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error actualizando el tipo de siniestro.'||sqlerrm,'E',TRUE);
  END;
END IF;


END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6592-L6820 | POST-INSERT (VSN)
DECLARE
	 CURSOR C_DEUDA IS
	   SELECT * FROM VLRES_SNSTROS
	     WHERE VSN_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO;

R_DEUDA      C_DEUDA%ROWTYPE;
NUMERO       NUMBER;
EXISTE       NUMBER;

BEGIN
IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN
  PR_ENVIA_LIQUIDACION;
END IF;
/* GUARDAR EL CONCEPTO DE CANON Y CUOTA EN LA TABLA DE AUMENTOS DE SINIESTROS*/
/* PARA MANEJAR LOS CASOS ANTIGUOS QUE LLEVAN VALORES DIFERENTES EN INDEMNIZACIONES Y SEGURO*/

IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN
 IF (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL ) AND (:DRV_VLOR1<>:DRV_VLOR2) 
    AND (:DRV_VLOR1<> 0 and :DRV_VLOR2<> 0) THEN
  /*SI ENTRA POR ACA QUIERE DECIR QUE HUBO AUMENTO DE VALOR ASEGURADO Y PRIMERO INSERTA EL*/
  /*VALOR DEL PRIMER MES*/
   :SNA.SNA_DSCRPCION_ESTDO := 'A';
   BEGIN
    INSERT INTO AMNTOS_SNSTROS
      (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
       AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
    VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,:SNA.SNA_FCHA_SNSTRO,:SNA.SNA_NMRO_ITEM,
       :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.DRV_VLOR2,0,:PARAMETER.P_CODIGO_USUARIO,
       :SNA.SNA_FCHA_SNSTRO);
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
   END;   
   IF :VSN.VSN_PRDOS = 2 THEN
     /* AHORA INGRESA LA DIFERENCIA DEL SEGUNDO MES */
     BEGIN
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
         AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
      VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1),:SNA.SNA_NMRO_ITEM,
         :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.DRV_VLOR1-:VSN.DRV_VLOR2,0,:PARAMETER.P_CODIGO_USUARIO,
         ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1));
     EXCEPTION
       WHEN OTHERS THEN
         MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
     END;   
   END IF;
 ELSE
   BEGIN
    INSERT INTO AMNTOS_SNSTROS
      (AMN_NMRO_SNSTRO,AMN_RAM_CDGO,AMN_CDGO_AMPRO,AMN_FCHA_AMNTO,AMN_SLCTUD,
       AMN_FCHA_MRA,AMN_CNCPTO,AMN_VLOR,AMN_VLOR_FRA,AMN_USRIO,AMN_FCHA_ACTLZCION)
    VALUES(:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO,:AMS.AMS_CDGO_AMPRO,:SNA.SNA_FCHA_SNSTRO,:SNA.SNA_NMRO_ITEM,
       :DVA.DVA_FCHA_MRA,:VSN.VSN_CNCPTO_VLOR,:VSN.VSN_VLOR_CNSTTDO/:VSN.VSN_PRDOS,0,:PARAMETER.P_CODIGO_USUARIO,
       :SNA.SNA_FCHA_SNSTRO);
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando en amntos_snstros '||sqlerrm,'E',TRUE);
   END;
 END IF;  
END IF;

IF :DRV_VLOR_AVSDO >  :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO is null THEN
 IF :VPR_VLOR_BSE IS NULL AND  :VPR_TPO_VLOR = 'S' THEN
    MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '||
                     :DSP_DSCRPCION ,'E',TRUE);
 ELSE
  IF :VPR_TPO_VLOR = 'S' THEN
   BEGIN
    /*CREA EL REGISTRO EN VALORES SINIESTROS PARA LA RECUPERACION MENSUAL*/
    INSERT INTO VLRES_SNSTROS
    (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
    VALUES(:VPR_VLOR_BSE, :AMS_NMRO_SNSTRO,:AMS_CDGO_AMPRO,:AMS_RAM_CDGO,          
	   '02',:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO,(:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS,
	   :SNA.SNA_FCHA_AVSO,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,:VSN_PRDOS);
    IF SQL%NOTFOUND THEN
      MOSTRAR_MENSAJE('No inserto el registro para la recuperación mensual.','E',TRUE);
   END IF;              
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual.'||SQLERRM,'E',TRUE);
   END;
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = :VSN.VSN_CNCPTO_VLOR;
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error actualizando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;
  END IF;
 END IF; 
END IF;

IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '01';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;

IF :VSN.VSN_CNCPTO_VLOR = 'RM02' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN
   BEGIN
     UPDATE AMNTOS_SNSTROS
        SET AMN_VLOR_FRA    = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)
      WHERE AMN_NMRO_SNSTRO = :VSN.VSN_NMRO_SNSTRO
        AND AMN_RAM_CDGO    = :VSN.VSN_RAM_CDGO
        AND AMN_CDGO_AMPRO  = :VSN.VSN_CDGO_AMPRO
        AND AMN_FCHA_AMNTO  = :SNA.SNA_FCHA_SNSTRO
        AND AMN_CNCPTO      = '02';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error insertando el registro para la recuperación mensual en amntos_snstros.'||SQLERRM,'E',TRUE);
   END;

END IF;
IF :DVA_VLOR_DSFSE != 0 THEN
 CALCULAR_DESFASE;
END IF;

  -- MANTIS 55286 GGM 13/06/2017 SI NO INSERTA LOS CONCEPTOS SE VALIDA Y SE INSERTAN -- CUANDO EL USUARIO SALE DE LA FORMA Y GRABA
  OPEN C_DEUDA;
  LOOP
  	FETCH C_DEUDA INTO R_DEUDA;
  	IF C_DEUDA%NOTFOUND THEN
  		EXIT;
  	END IF;
   	
    SELECT COUNT(9)
      INTO NUMERO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM
       AND VLD_FCHA_MRA    = :SNA.SNA_FCHA_SNSTRO
       AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
    IF NVL(NUMERO,0) = 0 THEN
  		SELECT COUNT(8)
    	  INTO EXISTE
    	  FROM VLRES_PRDCTO
    	 WHERE VPR_CDGO = R_DEUDA.VSN_CNCPTO_VLOR
    	   AND VPR_ESTDO_CNTA = 'S';
    	IF NVL(EXISTE,0) > 0 THEN
	  	  BEGIN
	  	    INSERT INTO VLRES_DDAS
	  	      SELECT :SNA.SNA_NMRO_ITEM,
	  	             :SNA.SNA_FCHA_SNSTRO,
	  	             VSN_RAM_CDGO,
	  	             VSN_CNCPTO_VLOR,
	  	             VSN_NMRO_SNSTRO,
	  	             VSN_CDGO_AMPRO,
	  	             0,
	  	             VSN_VLOR_CNSTTDO,
	  	             0,
	  	             VSN_USRIO,
	  	             VSN_FCHA_MDFCCION,
	  	             'G',2
	  	        FROM VLRES_SNSTROS
	  	       WHERE VSN_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO
	  	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR; 	         
	  	  EXCEPTION
	  		  WHEN OTHERS THEN
	          MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	          PRESENTACION;
	  	  END;
    	ELSE
    	  BEGIN
	  	    INSERT INTO VLRES_DDAS
	  	      SELECT :SNA.SNA_NMRO_ITEM,
	  	             :SNA.SNA_FCHA_SNSTRO,
	  	             VSN_RAM_CDGO,
	  	             VSN_CNCPTO_VLOR,
	  	             VSN_NMRO_SNSTRO,
	  	             VSN_CDGO_AMPRO,
	  	             0,
	  	             VSN_VLOR_AVSDO,
	  	             0,
	  	             VSN_USRIO,
	  	             VSN_FCHA_MDFCCION,
	  	             'G',2
	  	        FROM VLRES_SNSTROS
	  	       WHERE VSN_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO
	  	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR; 	         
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
  
  -- MANTIS 70916 GGM 02/01/2019 NO GENERO EL PAGO EN SIMON PORQUE NO INSERTO EN LA TABLA DE SNSTROS_NUEVOS
  BEGIN
    INSERT INTO SNSTROS_NUEVOS
      VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO, SYSDATE);
    --COMMIT;
    -- JRIO GENERA ERROR EN LA FORMA 20/06/2019
	EXCEPTION 
	 WHEN DUP_VAL_ON_INDEX THEN
	   NULL;	
   WHEN OTHERS THEN
     MOSTRAR_MENSAJE('Error insertando en snstros nuevos.'||sqlerrm,'E',FALSE);
     CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
     PRESENTACION;
	END;

EXCEPTION
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE(' 1 '||SQLERRM,'E',TRUE);
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6946-L7018 | KEY-DELREC (VSN)
DECLARE
	
	OBJETADO   NUMBER;
	EXISTE     NUMBER;
	
BEGIN
	SELECT COUNT(9)
    INTO OBJETADO
    FROM AVSOS_SNSTROS
   WHERE SNA_NMRO_ITEM = :SNA_NMRO_ITEM
     AND SNA_FCHA_SNSTRO = :SNA_FCHA_SNSTRO
     AND SNA_ESTDO_PGO = '03';
     
  SELECT COUNT(8)
    INTO EXISTE
    FROM ESTADO_CTA_RCBOS ,PRDCTO_RCDO , VLRES_PRDCTO
   WHERE EST_SLCTUD = :SNA_NMRO_ITEM
     AND EST_FCHA_MRA = :SNA_FCHA_SNSTRO
     AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO
     AND PRC_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR
     AND EST_ESTDO_RCBO IN ('I','M','T')
     AND VPR_CDGO = PRC_CNCPTO_VLOR;
     --AND VPR_ESTDO_CNTA = 'S';
 
  IF NVL(OBJETADO,0) > 0 THEN
  	IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja..','E',TRUE);
    ELSE
      MOSTRAR_MENSAJE('El siniestro se encuentra Objetado, no puede borrar el concepto.','E',TRUE);
    END IF;
  ELSE
  	IF NVL(EXISTE,0) > 0 THEN
      MOSTRAR_MENSAJE('Existe un recibo de Caja o liquidación para este concepto..','E',TRUE);
    END IF;
    :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
    :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;

    IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN
      FU_BORRA_AMNTOS(:AMS_RAM_CDGO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR);
      FU_BORRA_LIQ(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR);
      IF :VSN_CNCPTO_VLOR = 'RE01' THEN
        :DVA_DIAS_DSFSE:=0;
        :DVA_VLOR_DSFSE:=0;
      END IF;
      delete_record;

      :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) ;

      :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);

      :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
  
      :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) ;
 
      :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) ;

      :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) ;
    ELSE
      MOSTRAR_MENSAJE('No se Pudo Borrar la Deuda','E', TRUE);
    END IF;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(sqlerrm,'E',TRUE);  	
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13532-L13569 | INSERTAR_RECUPERACION
PROCEDURE INSERTAR_RECUPERACION (DIAS NUMBER, VALOR NUMBER) IS

BEGIN
  IF :SNA_NMRO_SNSTRO IS NULL THEN
    ACT_CONSEC;
  END IF;
  BEGIN
    UPDATE VLRES_SNSTROS
       SET VSN_VLOR_AVSDO    = VALOR,
           VSN_PRDOS         = ROUND(DIAS/30),
           VSN_USRIO         = :PARAMETER.P_CODIGO_USUARIO,
           VSN_FCHA_MDFCCION = SYSDATE
     WHERE VSN_CNCPTO_VLOR   = 'RE01'
       AND VSN_NMRO_SNSTRO   = :SNA_NMRO_SNSTRO
       AND VSN_CDGO_AMPRO    = '01'
       AND VSN_RAM_CDGO      = :SNA_RAM_CDGO;
  EXCEPTION
    WHEN OTHERS THEN 
      MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación.','E',TRUE); 
  END;
  IF SQL%NOTFOUND THEN
    BEGIN 
      INSERT INTO VLRES_SNSTROS
              (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
               VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
               VSN_FCHA_MDFCCION,VSN_PRDOS)
        VALUES('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
               VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,(DIAS/30));
      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.'||SQLERRM,'E',TRUE);
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.'||SQLERRM,'E',TRUE);
    END;
  END IF;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13097-L13527 | GUARDAR_ARRENDATARIOS
PROCEDURE GUARDAR_ARRENDATARIOS IS

  CURSOR NITS IS
    SELECT RVN_PRS_NMRO_IDNTFCCION, RVN_PRS_TPO_IDNTFCCION, RVN_TPO_NIT
      FROM RSGOS_VGNTES_NITS
     WHERE RVN_NMRO_ITEM = :SNA_NMRO_ITEM 
       AND RVN_NMRO_PLZA = :SNA_NMRO_PLZA 
       AND RVN_CLSE_PLZA = :SNA_CLSE_PLZA
       AND RVN_RAM_CDGO = :SNA_RAM_CDGO;
  CURSOR NITS_RET IS
    SELECT RRN_NMRO_IDNTFCCION, RRN_TPO_IDNTFCCION, RRN_TPO_NIT
      FROM RSGOS_RCBOS_NITS, CRTFCDOS
     WHERE RRN_NMRO_ITEM = :SNA_NMRO_ITEM
       AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA
       AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA 
       AND RRN_RAM_CDGO = :SNA_RAM_CDGO
       AND RRN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO
       AND RRN_NMRO_PLZA = CER_NMRO_PLZA
       AND RRN_CLSE_PLZA = CER_CLSE_PLZA
       AND RRN_RAM_CDGO = CER_RAM_CDGO 
       AND CER_FCHA_DSDE_ACTUAL =
           (SELECT MAX(CER_FCHA_DSDE_ACTUAL)
              FROM RSGOS_RCBOS_NITS, CRTFCDOS
             WHERE RRN_NMRO_ITEM = :SNA_NMRO_ITEM
               AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA
               AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA
               AND RRN_RAM_CDGO = :SNA_RAM_CDGO
               AND RRN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO
               AND RRN_NMRO_PLZA = CER_NMRO_PLZA
               AND RRN_CLSE_PLZA = CER_CLSE_PLZA
               AND RRN_RAM_CDGO = CER_RAM_CDGO);
  CURSOR ARRENDATARIOS IS
    SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
      FROM ARRENDATARIOS_APROBADOS
     WHERE ARR_SES_NMRO = :SNA_NMRO_ITEM;

  CURSOR C_ARRNDTRIOS IS
    SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
      FROM ARRNDTRIOS
     WHERE ARR_SES_NMRO = :SNA_NMRO_ITEM;

  NMRO_IDEN NUMBER(12);
  TPO_IDEN  VARCHAR2(2);
  TPO_NIT   VARCHAR2(1);
  INSERTO   NUMBER(1):= 0;
  PRINCIPAL VARCHAR2(1);
  COD_CODAZZI  NUMBER;
  NMRO_SOL  NUMBER(10);
  NUMERO    NUMBER;
  ESTA		  VARCHAR2(1);

BEGIN
  --mostrar_mensaje('entra a guardar arrendatarioss','e',false);
  OPEN NITS;
  LOOP
    FETCH NITS
      INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
    IF NITS%NOTFOUND THEN
      IF INSERTO = 0 THEN
        OPEN NITS_RET;
        LOOP
          FETCH NITS_RET
            INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
          IF NITS_RET%NOTFOUND THEN
            EXIT;
          ELSE
            /*buscar el numero de radicacion del siniestro*/
            /*buscar el último número radicado de la persona*/
            /*insertar el número en la tabla solicitudes a enviar a las areas*/
            BEGIN
              NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM);
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('11Error consultando el último número radicado...' ||sqlerrm,'E',TRUE);
            END;
            
            IF NMRO_SOL IS NOT NULL THEN     
              BEGIN
                INSERT INTO SLCTDES_ENVIAR_AREAS
                  (SEA_CDGO_AREA,
                   SEA_CIA_CDGO,
                   SEA_NMRO_SLCTUD,
                   SEA_USRIO_PIDE,
                   SEA_USRIO,
                   SEA_FCHA_ACTLZCION)
                VALUES
                  ('14',
                   :PARAMETER.P_CODIGO_COMPAÑIA,
                   NMRO_SOL,
                   :PARAMETER.P_CODIGO_USUARIO,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE);
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                  --                MOSTRAR_MENSAJE('Petición de la solicitud a archivo ya existe.','I',FALSE);
                  NULL;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error al hacer la petición de la solicitud a archivo.' ||SQLERRM,'E',TRUE);
              END;
            END IF;
        
            -- VERIFICAR SI ES CLIENTE RESTRINGIDO Y GUARDAR EL LOG DE REGISTRO
            BEGIN
        	   DECLARE
        	   	 ESTA VARCHAR2(1);
        	   	 TIPO_RES NUMBER;
        	   	 MENSAJE VARCHAR2(1000);
        	   BEGIN
              ESTA:='0';
              MENSAJE := NULL;
              PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S');
              IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF;
              EXCEPTION
              	WHEN OTHERS THEN
              	  MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
              END;
        	  END;
        	   

            BEGIN
              INSERT INTO DDAS_ARRNDTRIOS
              VALUES
                (:SNA_NMRO_ITEM,
                 :SNA_FCHA_SNSTRO,
                 TPO_NIT,
                 TPO_IDEN,
                 NMRO_IDEN,
                 :SNA_NMRO_PLZA,
                 :SNA_CLSE_PLZA,
                 :SNA_RAM_CDGO);
              INSERTO := 1;
              IF SQL%NOTFOUND THEN
                MOSTRAR_MENSAJE('Error asociando los arrendatarios === a la deuda','E',TRUE);
              END IF;
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error asociando los arrendatarios +++ a la deuda' ||SQLERRM,'E',TRUE);
            END;
          END IF;
        END LOOP;
        CLOSE NITS_RET;
        EXIT;
      ELSE
        EXIT;
      END IF;
    ELSE
      /*buscar el numero de radicacion del siniestro*/
      /*buscar el último númrero radicado de la persona*/
      /*insertar el número en la tabla solicitudes a enviar a las areas*/
      BEGIN
        NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM);
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error consultando el último número radicado2' ||sqlerrm,'E',TRUE);
      END;
    
      IF NMRO_SOL IS NOT NULL THEN
        BEGIN
          INSERT INTO SLCTDES_ENVIAR_AREAS
            (SEA_CDGO_AREA,
             SEA_CIA_CDGO,
             SEA_NMRO_SLCTUD,
             SEA_USRIO_PIDE,
             SEA_USRIO,
             SEA_FCHA_ACTLZCION)
          VALUES
            ('14',
             :PARAMETER.P_CODIGO_COMPAÑIA,
             NMRO_SOL,
             :PARAMETER.P_CODIGO_USUARIO,
             :PARAMETER.P_CODIGO_USUARIO,
             SYSDATE);
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
            --MOSTRAR_MENSAJE('Petición de la solicitud a archivo ya existe.','I',FALSE);
            NULL;
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('1Error al hacer la petición de la solicitud a archivo.' ||SQLERRM,'E',TRUE);
        END;
      END IF;

            -- VERIFICAR SI ES CLIENTE RESTRINGIDO Y GUARDAR EL LOG DE REGISTRO
            BEGIN
        	   DECLARE
        	   	 ESTA VARCHAR2(1);
        	   	 TIPO_RES NUMBER;
        	   	 MENSAJE VARCHAR2(1000);
        	   BEGIN
              ESTA:='0';
              MENSAJE := NULL;
              PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S');
              IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF;
              EXCEPTION
              	WHEN OTHERS THEN
              	  MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
              END;
        	  END;

      BEGIN
        INSERT INTO DDAS_ARRNDTRIOS
        VALUES
          (:SNA_NMRO_ITEM,
           :SNA_FCHA_SNSTRO,
           TPO_NIT,
           TPO_IDEN,
           NMRO_IDEN,
           :SNA_NMRO_PLZA,
           :SNA_CLSE_PLZA,
           :SNA_RAM_CDGO);
        INSERTO := 1;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('error asociando los arrendatarios a la deuda','E',TRUE);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('error asociando los arrendatarios a la deuda' ||SQLERRM,'E',TRUE);
      END;
      --   null;
    END IF;
  END LOOP;
  CLOSE NITS;
  IF :GLOBAL.DIRECCION = 'S' THEN
    IF :DRC.DIRECCION IS NULL THEN
      MOSTRAR_MENSAJE('La dirección del inmueble no ha sido ingresada.','E',TRUE);
    ELSE
      PRINCIPAL := 'N';
      OPEN ARRENDATARIOS;
      LOOP
        FETCH ARRENDATARIOS
          INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
        IF ARRENDATARIOS%NOTFOUND THEN
          EXIT;
        ELSE
          /*buscar el último número radicado de la persona*/
          /*inserTar el número en la tabla solicitudes a enviar a las areas*/
            -- VERIFICAR SI ES CLIENTE RESTRINGIDO Y GUARDAR EL LOG DE REGISTRO
            BEGIN
        	   DECLARE
        	   	 ESTA VARCHAR2(1);
        	   	 TIPO_RES NUMBER;
        	   	 MENSAJE VARCHAR2(1000);
        	   BEGIN
              ESTA:='0';
              MENSAJE := NULL;
              PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S');
              IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF;
              EXCEPTION
              	WHEN OTHERS THEN
              	  MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
              END;
        	  END;
          
          BEGIN
            NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM);
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error consultando el último número radicado1' ||sqlerrm,'E',TRUE);
          END;
          BEGIN
            INSERT INTO SLCTDES_ENVIAR_AREAS
              (SEA_CDGO_AREA,
               SEA_CIA_CDGO,
               SEA_NMRO_SLCTUD,
               SEA_USRIO_PIDE,
               SEA_USRIO,
               SEA_FCHA_ACTLZCION)
            VALUES
              ('14',
               :PARAMETER.P_CODIGO_COMPAÑIA,
               NMRO_SOL,
               :PARAMETER.P_CODIGO_USUARIO,
               :PARAMETER.P_CODIGO_USUARIO,
               SYSDATE);
          EXCEPTION
            WHEN DUP_VAL_ON_INDEX THEN
              --              MOSTRAR_MENSAJE('Petición de la solicitud a archivo ya existe.','I',FALSE);
              NULL;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('2Error al hacer la petición de la solicitud a archivo.' ||SQLERRM,'E',TRUE);
          END;
          BEGIN
            IF TPO_NIT = 'P' AND PRINCIPAL = 'N' THEN
              BEGIN
                SELECT RTRIM(SUBSTR(PAR_RFRNCIA,1,6))
                  INTO COD_CODAZZI
                  FROM PRMTROS
                 WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND
                       PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                       PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
              END;
              BEGIN
                INSERT INTO DIRECCIONES
                  (DI_SOLICITUD,
                   DI_TPO_DRCCION,
                   DI_DIRECCION,
                   DI_DIVPOL_CODIGO,       
                   DI_USRIO,
                   DI_FCHA_MDFCCION,
                   DI_TLFNO,       
                   DI_EXTNSION,
                   DI_ESTRTO,
									 DI_AREA)
                VALUES
                  (:SNA_NMRO_ITEM,
                   'R',
                   :DRC.DIRECCION,
                   COD_CODAZZI,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE,NULL,NULL,null,null);
                IF SQL%NOTFOUND THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo','E',TRUE);
                END IF;
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                  NULL;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo ' ||sqlerrm,'E',TRUE);
              END;
              PRINCIPAL := 'S';
            ELSIF TPO_NIT = 'I' AND PRINCIPAL = 'N' THEN
              BEGIN
                SELECT PAR_RFRNCIA
                  INTO COD_CODAZZI
                  FROM PRMTROS
                 WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND
                       PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                       PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
                
              END;
              BEGIN
                INSERT INTO DIRECCIONES
                VALUES
                  (:SNA_NMRO_ITEM,
                   'R',
                   :DRC.DIRECCION,
                   COD_CODAZZI,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE,NULL,NULL,null,null);
                IF SQL%NOTFOUND THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo','E',TRUE);
                END IF;
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                  NULL;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo ' ||sqlerrm,'E',TRUE);
              END;
              PRINCIPAL := 'S';
            END IF;
            INSERT INTO DDAS_ARRNDTRIOS
            VALUES
              (:SNA_NMRO_ITEM,
               :SNA_FCHA_SNSTRO,
               TPO_NIT,
               TPO_IDEN,
               NMRO_IDEN,
               :SNA_NMRO_PLZA,
               :SNA_CLSE_PLZA,
               :SNA_RAM_CDGO);
            INSERTO := 1;
            IF SQL%NOTFOUND THEN
              MOSTRAR_MENSAJE('error asociando los arrendatarios === a la deuda','E',TRUE);
            END IF;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('error asociando los arrendatarios +++ a la deuda' ||SQLERRM,'E',TRUE);
          END;
        END IF;
      END LOOP;
      CLOSE ARRENDATARIOS;
    END IF;
  END IF;
  -- VERIFICA SI ENCONTRO DATOS PARA PODER POBLAR LA TABLA DDAS_ARRNDTRIOS
  -- DE LO CONTRARIO NO DEJA GRABAR EL SINIESTRO.
  IF INSERTO = 0 THEN
    OPEN C_ARRNDTRIOS;
    LOOP
      FETCH C_ARRNDTRIOS
        INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
      IF C_ARRNDTRIOS%NOTFOUND THEN
        EXIT;
      END IF;
      BEGIN
        INSERT INTO DDAS_ARRNDTRIOS
        VALUES
          (:SNA_NMRO_ITEM,
           :SNA_FCHA_SNSTRO,
           TPO_NIT,
           TPO_IDEN,
           NMRO_IDEN,
           :SNA_NMRO_PLZA,
           :SNA_CLSE_PLZA,
           :SNA_RAM_CDGO);
        INSERTO := 1;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error insertanto los arrendatarios a la deuda','E',TRUE);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error1. Insertando los arrendatarios a la deuda' ||SQLERRM,'E',TRUE);
      END;
    END LOOP;
    CLOSE C_ARRNDTRIOS;
  END IF;
  BEGIN
    SELECT COUNT(8)
      INTO NUMERO
      FROM DDAS_ARRNDTRIOS
     WHERE DAR_NMRO_SLCTUD = :SNA_NMRO_ITEM AND
           DAR_FCHA_MRA = :SNA_FCHA_SNSTRO;
    IF NVL(NUMERO, 0) = 0 THEN
      MOSTRAR_MENSAJE('No insertó registros en la tabla deudas de arrendatarios. Verificar Cargue.','E',TRUE);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error consultando en la tabla deudas de arrendatarios. ' ||sqlerrm,'E',TRUE);
  END;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4652-L4664 | WHEN-VALIDATE-ITEM (SNA.SNA_CAUSA_SNSTRO)
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  CGFK$CHK_SNA_SNA_CAS_FK(
    TRUE);  /* IN : Is the trigger item level?                       */
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    MOSTRAR_MENSAJE('Esta Causa no Existe para el Ramo','I',FALSE);
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9329-L9355 | CGFK$CHK_SNA_SNA_CAS_FK
/* CGFK$CHK_SNA_SNA_CAS_FK */
PROCEDURE CGFK$CHK_SNA_SNA_CAS_FK(
   P_FIELD_LEVEL IN BOOLEAN) IS  /* Is the trigger item level? */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT CAS.CAS_DSCRPCION
      FROM   CAUSAS_SNSTRO CAS
      WHERE  CAS.CAS_CDGO_CAUSA = :SNA.SNA_CAUSA_SNSTRO
      AND    CAS.CAS_RAM_CDGO = :SNA.SNA_RAM_CDGO;
  BEGIN
    OPEN C;
    FETCH C
    INTO   :SNA.DSP_CAS_DSCRPCION;
    IF C%NOTFOUND THEN
      MOSTRAR_MENSAJE('La Causa No Existe para el Ramo','E', TRUE);
     
    END IF;
    CLOSE C;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9360-L9396 | CGFK$CHK_AMS_AMS_APR_FK
/* CGFK$CHK_AMS_AMS_APR_FK */
PROCEDURE CGFK$CHK_AMS_AMS_APR_FK(
   P_FIELD_LEVEL IN BOOLEAN) IS  /* Is the trigger item level? */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT APR.APR_TPO_AMPRO
            ,APR.APR_DSCRPCION,
             APR.APR_TPO_AMPRO
      FROM   AMPROS_PRDCTO APR
      WHERE  APR.APR_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO
      AND    APR.APR_RAM_CDGO = :AMS.AMS_RAM_CDGO
      AND    APR.APR_ESTDO_AMPRO = 'V';
  BEGIN
    IF :AMS.AMS_CDGO_AMPRO IN ('02','03') THEN
      MOSTRAR_MENSAJE('Este amparo no se encuentra vigente para generar siniestro','E',TRUE);
    ELSE
      OPEN C;
      FETCH C
      INTO   :AMS.DSP_APR_TPO_AMPRO
            ,:AMS.DSP_APR_DSCRPCION
            ,:AMS.TPO_AMPRO;
      IF C%NOTFOUND THEN
         :AMS.AMS_CDGO_AMPRO := NULL;
         MOSTRAR_MENSAJE('El Amparo no Existe','E',TRUE); 
      END IF;
      CLOSE C;
    END IF;
  EXCEPTION
  
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2097-L2118 | PRE-INSERT (DVA)
 :DVA_FCHA_DSCPCION  := null;              
 :DVA_RPRTDO_CBRNZA  := 'N';
 :DVA_USRIO          := :parameter.p_codigo_usuario;                   
 :DVA_FCHA_MDFCCION  := SYSDATE;             
 :DVA_FCHA_ULTMO_PGO := null;   
 :DVA_FCHA_CRTA1     := NULL;
 :DVA_FCHA_CRTA2     := NULL;   
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
   	MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF; 

--GO_BLOCK('VSN');
--IF :VSN_CNCPTO_VLOR IS NULL THEN
--  MOSTRAR_MENSAJE('No se ha ingresado los conceptos para el siniestro.','E',TRUE);
--END IF;
--GO_BLOCK('DVA');

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2073-L2077 | PRE-QUERY (DVA)
IF :GLOBAL.SOLICITUD IS NOT NULL THEN 
  :DVA_NMRO_SLCTUD := TO_NUMBER(:GLOBAL.SOLICITUD);
  :GLOBAL.SOLICITUD := null; 
END IF;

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14619-L14663 | VALIDAR_DEUDA
FUNCTION VALIDAR_DEUDA RETURN VARCHAR2 IS
 SOLICITUD AVSOS_SNSTROS.SNA_NMRO_ITEM%TYPE;
 EXISTE     NUMBER;

BEGIN
  SELECT DVA_NMRO_SLCTUD 
    INTO SOLICITUD
    FROM DDAS_VGNTES_ARRNDMNTOS
   WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
     AND DVA_FCHA_MRA    = :DVA_FCHA_MRA;
  
  -- SE INGRESA VALIDACION DE QUE EXISTA VLRES_SNSTROS PORQUE NO PUEDEN BORRAR TODOS LOS CONCEPTOS G.G.M. 15/02/2011
  SELECT COUNT(8)
	  INTO EXISTE
	  FROM VLRES_SNSTROS
	 WHERE VSN_NMRO_SNSTRO = :AMS_NMRO_SNSTRO;
	IF NVL(EXISTE,0) = 0 THEN
		RETURN('S');
	  MOSTRAR_MENSAJE('No puede borrar todos los conceptos del siniestro. Verifique ','E',TRUE);
	END IF;  
	       
  BEGIN
    SELECT VLD_NMRO_SLCTUD
      INTO SOLICITUD
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
       AND VLD_FCHA_MRA = :DVA_FCHA_MRA;
    RETURN('N');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN('S');
    WHEN too_many_rows THEN
      RETURN('N');
  WHEN OTHERS THEN
     MOSTRAR_MENSAJE('Error validando vlres_ddas','e',FALSE);
     RETURN('S');
  END;
RETURN NULL; EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RETURN('S');
  WHEN OTHERS THEN
     MOSTRAR_MENSAJE('Error1. validando vlres_ddas','e',FALSE);
     RETURN('S');
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13622-L13765 | VERIFICAR_SIN_ANTERIOR
PROCEDURE VERIFICAR_SIN_ANTERIOR (SOLICITUD NUMBER, FECHA_MORA DATE) IS
 SINIESTRO AVSOS_SNSTROS.SNA_NMRO_SNSTRO%TYPE;
 FECHA        DATE;
 CANT_MESES   NUMBER;
 EXISTE_SIN   NUMBER;
 EXISTE       NUMBER;
 EXISTE_RECUP NUMBER;
 EXISTE_DOBLE NUMBER;
 V_CONCEPTO   VARCHAR2(6);
 ultima_fecha_mora DATE;
 
BEGIN

	:snstro_doble := 'N';
	-- Se había quitado esta validación pero se tiene que dejar ambas tanto el siniestro anterior como verificar en las liquidaciones porque se dio
	-- el caso de la solicitud No. 4697620 Mnatis No.4263. 22/12/2011
	
 SELECT COUNT(8)
   INTO EXISTE_SIN
   FROM AVSOS_SNSTROS
  WHERE SNA_NMRO_ITEM = SOLICITUD
    AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA_MORA);
  
 SELECT COUNT(8)
   INTO EXISTE_RECUP
   FROM VLRES_PRDCTO
  WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
    AND VPR_ESTDO_CNTA != 'S';
     
 IF NVL(EXISTE_SIN,0) > 0 THEN
 	 IF NVL(EXISTE_RECUP,0) = 0 AND :VSN_CNCPTO_VLOR IS NOT NULL THEN 
     MOSTRAR_MENSAJE('1.Existe un siniestro con la misma fecha de mora.','E',FALSE);
   END IF;
 END IF;
 
 IF :VSN_CNCPTO_VLOR IS NOT NULL AND NVL(EXISTE_RECUP,0) > 0 AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN
	  MOSTRAR_MENSAJE('No puede ingresar la recuperación en cero','E',TRUE);
 END IF;
 
 FECHA := ADD_MONTHS(FECHA_MORA,-1);
 SINIESTRO := NULL;
 BEGIN
   SELECT SNA_NMRO_SNSTRO 
     INTO SINIESTRO
     FROM AVSOS_SNSTROS
    WHERE SNA_NMRO_ITEM = SOLICITUD
      AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA)
      AND SNA_ESTDO_SNSTRO NOT IN ('04','06');
      IF SQL%FOUND OR SINIESTRO IS NOT NULL THEN 
         BEGIN 
      	   SELECT MAX(VSN_PRDOS)  INTO CANT_MESES
      	   FROM VLRES_SNSTROS,VLRES_PRDCTO
      	   WHERE VSN_NMRO_SNSTRO = SINIESTRO 
      	     AND VSN_CDGO_AMPRO = '01'
      	     AND VSN_CNCPTO_VLOR = VPR_CDGO
      	     AND VPR_TPO_VLOR = 'S';
         EXCEPTION
         	WHEN OTHERS THEN
            MOSTRAR_MENSAJE('error consultando si el siniestro está reportado doblemente.'||SQLERRM,'E',FALSE);
            CLEAR_FORM(no_commit, full_rollback);
      	 END;
      	 IF CANT_MESES > 1 THEN
            MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',false);
            :snstro_doble := 'S';
            --CLEAR_FORM(no_commit, full_rollback);
      	 END IF;
     END IF;
 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     NULL;
   WHEN OTHERS THEN
     MOSTRAR_MENSAJE('error consultando si el siniestro está reportado doblemente.'||SQLERRM,'E',false);
      CLEAR_FORM(no_commit, full_rollback);
      EXIT_FORM;
 END;  
 
   -- Se ingreso esta validación ya que el sistema estaba consultando solo un mes atras de la nueva fecha de mora 
   -- y si no encontraba no validaba en las liquidaciones si ya se había pagada meses del nuevo siniestro
   -- Caso de la solicitud # 4093604  G.G.M.  13/03/2009
     SELECT COUNT(8)
       INTO EXISTE
     	 FROM LQDCNES_DTLLE,VLRES_LQDCION,VLRES_PRDCTO,AMPROS_SNSTROS
     	WHERE LQT_NMRO_SLCTUD = SOLICITUD
     	  AND LQT_FCHA_MRA != FECHA_MORA
     	  AND LQT_ESTDO_LQDCION = '03'
     	  AND VLQ_NMRO_SLCTUD = LQT_NMRO_SLCTUD
     	  AND VLQ_TPO_LQDCION = LQT_TPO_LQDCION
     	  AND VLQ_PRDO = LQT_PRDO
     	  AND VLQ_SERIE = LQT_SERIE
     	  AND VLQ_CNCPTO_VLOR = VPR_CDGO
      	AND VPR_TPO_VLOR = 'S'
      	AND VLQ_ORGEN NOT IN ('N','E')
      	AND LQT_NMRO_SNSTRO = AMS_NMRO_SNSTRO
      	AND AMS_CDGO_AMPRO = '01'
        AND AMS_RAM_CDGO = LQT_RAM_CDGO           
     	  AND FECHA_MORA BETWEEN LQT_FCHA_DSDE AND LQT_FCHA_HSTA;
     IF EXISTE > 0 THEN
     	 :snstro_doble := 'S';
       MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',FALSE);
       CLEAR_FORM(no_commit, full_rollback);
     END IF;


 -- validar si hay otro siniestro nuevo. Sadith. 31/08/2023
/*		SELECT COUNT(8)
     INTO EXISTE
   	 FROM LQDCNES_DTLLE,VLRES_LQDCION,VLRES_PRDCTO,AMPROS_SNSTROS
   	WHERE LQT_NMRO_SLCTUD = SOLICITUD
   	  AND LQT_FCHA_MRA != FECHA_MORA
   	  AND LQT_ESTDO_LQDCION = '01'
   	  AND VLQ_NMRO_SLCTUD = LQT_NMRO_SLCTUD
   	  AND VLQ_TPO_LQDCION = LQT_TPO_LQDCION
   	  AND VLQ_PRDO = LQT_PRDO
   	  AND VLQ_SERIE = LQT_SERIE
   	  AND VLQ_CNCPTO_VLOR = VPR_CDGO
    	AND VPR_TPO_VLOR = 'S'
    	AND VLQ_ORGEN NOT IN ('N','E')
    	AND LQT_NMRO_SNSTRO = AMS_NMRO_SNSTRO
    	AND AMS_CDGO_AMPRO = '01'
      AND AMS_RAM_CDGO = LQT_RAM_CDGO;

   IF EXISTE > 0 THEN
     	 :snstro_doble := 'S';
       MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',FALSE);
       CLEAR_FORM(no_commit, full_rollback);
     END IF;*/

 
 -- no dejar indemnizar siniestros con fechas de mora hacia atrás de un siniestro vigente.  Sadith. 31/08/2023
    select max(a.sna_fcha_snstro)
     into ultima_fecha_mora
      from avsos_snstros a, ampros_snstros m
     where a.sna_nmro_item = SOLICITUD
       and a.sna_nmro_snstro=m.ams_nmro_snstro
       and m.ams_cdgo_ampro='01';
       
    if fecha_mora<= ultima_fecha_mora then
    	  --:snstro_doble := 'S';
    		MOSTRAR_MENSAJE('Existe un siniestro con fecha de mora  mas reciente '||ultima_fecha_mora ||'. No se puede grabar este siniestro.','E',False);
    		--CLEAR_FORM(no_commit, full_rollback);
    		EXIT_FORM(NO_COMMIT,FULL_ROLLBACK);
    end if; 
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13574-L13617 | NRO_SOL
FUNCTION NRO_SOL (NIT NUMBER, TIP VARCHAR, SES NUMBER) RETURN NUMBER IS
NUMSOL NUMBER(10);
PRINCIPAL NUMBER(10);
BEGIN
   BEGIN
   SELECT  ARR_SES_NMRO
     INTO  PRINCIPAL
     FROM  ARRNDTRIOS
    WHERE  ARR_NMRO_SLCTUD = SES;	
EXCEPTION
     WHEN  NO_DATA_FOUND 
     THEN mostrar_mensaje('No encontro arrendatario principal','I',FALSE);
   END;

  IF PRINCIPAL != SES THEN
   BEGIN
   SELECT  ARR_NMRO_SLCTUD
     INTO  NUMSOL
     FROM  ARRNDTRIOS
    WHERE  ARR_NMRO_IDNTFCCION = NIT
      AND  ARR_TPO_IDNTFCCION = TIP
      AND  ARR_SES_NMRO = PRINCIPAL
      AND  ARR_ESTDO = 'A';	
   EXCEPTION
     WHEN  NO_DATA_FOUND 
     THEN mostrar_mensaje('No encontro arrendatario cuando son diferentes','I',FALSE);
   END;    
  ELSE
   BEGIN
   SELECT  ARR_NMRO_SLCTUD
     INTO  NUMSOL
     FROM  ARRNDTRIOS
    WHERE  ARR_NMRO_IDNTFCCION = NIT
      AND  ARR_TPO_IDNTFCCION = TIP
      AND  ARR_SES_NMRO = SES
      and  arr_estdo = 'V';
   EXCEPTION
     WHEN  NO_DATA_FOUND 
     THEN mostrar_mensaje('No encontro arrendatario cuando son iguales','I',FALSE);
   END;    
  END IF;     
   RETURN NUMSOL;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14019-L14209 | FU_ACTUALIZA_DEUDA
FUNCTION FU_ACTUALIZA_DEUDA(NMRO_SLCTUD NUMBER, FCHA_MRA DATE)
  
  RETURN BOOLEAN IS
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
      SELECT SNA_NMRO_SNSTRO, SNA_NMRO_ITEM,SNA_FCHA_SNSTRO
        FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = NMRO_SLCTUD 
         AND SNA_FCHA_SNSTRO = FCHA_MRA;
  
    CURSOR C_VLRES_SNSTROS(P_NMRO_SNSTRO NUMBER,P_SOLICITUD NUMBER, P_FECHA DATE) IS
      SELECT VSN_NMRO_SNSTRO,
             VSN_CNCPTO_VLOR,
             VSN_CDGO_AMPRO,
             VSN_RAM_CDGO,
             VSN_VLOR_CNSTTDO,
             VSN_VLOR_AVSDO,
             VPR_VLOR_RCPRCION,
             VPR_TPO_VLOR,
             VSN_PRDOS
        FROM VLRES_SNSTROS, VLRES_PRDCTO
       WHERE VPR_RAM_CDGO = VSN_RAM_CDGO 
         AND VPR_CDGO = VSN_CNCPTO_VLOR
         AND VSN_NMRO_SNSTRO = P_NMRO_SNSTRO
         AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS,PRDCTO_RCDO 
                           WHERE EST_SLCTUD = P_SOLICITUD
                             AND EST_FCHA_MRA = P_FECHA
                             AND EST_CDGO_CNCPTO =  PRC_CNCPTO_RCDO
                             AND PRC_CNCPTO_VLOR = VSN_CNCPTO_VLOR)
       ORDER BY VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR;
  
    CURSOR C_VLRES_DDAS IS
      SELECT SUM(VLD_VLOR_PGDO_AFNZDO)
        FROM VLRES_DDAS
       WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD 
         AND VLD_FCHA_MRA = FCHA_MRA;
  
    P_VLRES_SNSTROS C_VLRES_SNSTROS%ROWTYPE;
    P_AVSOS_SNSTROS C_AVSOS_SNSTROS%ROWTYPE;
  
  BEGIN
    RESUL := TRUE;
    OPEN C_VLRES_DDAS;
    FETCH C_VLRES_DDAS
      INTO TOTAL_PGDO_AFNZDO;
    IF TOTAL_PGDO_AFNZDO IS NULL THEN
      TOTAL_PGDO_AFNZDO := 0;
    END IF;
    
    BEGIN
      DELETE FROM VLRES_DDAS
       WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD
         AND VLD_FCHA_MRA = FCHA_MRA
         AND VLD_CNCPTO_VLOR NOT IN (SELECT VPR_CDGO FROM VLRES_PRDCTO WHERE VPR_ESTDO_CNTA = 'D')
         AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS,PRDCTO_RCDO 
                           WHERE EST_SLCTUD = VLD_NMRO_SLCTUD
                             AND EST_FCHA_MRA = VLD_FCHA_MRA
                             AND EST_CDGO_CNCPTO =  PRC_CNCPTO_RCDO
                             AND PRC_CNCPTO_VLOR = VLD_CNCPTO_VLOR);
    EXCEPTION
      WHEN OTHERS THEN
        RESUL := FALSE;
        MOSTRAR_MENSAJE('Error borrando la deuda ' || sqlerrm, 'E', FALSE);
    END;
  
    OPEN C_AVSOS_SNSTROS;
    LOOP
      FETCH C_AVSOS_SNSTROS
        INTO P_AVSOS_SNSTROS;
      IF C_AVSOS_SNSTROS%NOTFOUND THEN
        EXIT;
      END IF;
      OPEN C_VLRES_SNSTROS(P_AVSOS_SNSTROS.SNA_NMRO_SNSTRO,P_AVSOS_SNSTROS.SNA_NMRO_ITEM,P_AVSOS_SNSTROS.SNA_FCHA_SNSTRO);
      LOOP
        FETCH C_VLRES_SNSTROS
          INTO P_VLRES_SNSTROS;
        IF C_VLRES_SNSTROS%NOTFOUND THEN
          EXIT;
        ELSE
          IF P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO <> 0 THEN
            /*ESTO FUE LO QUE INGRESE */
            IF P_VLRES_SNSTROS.VSN_CDGO_AMPRO != '01' THEN
              IF P_VLRES_SNSTROS.VSN_VLOR_AVSDO >
                 P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO THEN
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO;
              ELSE
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
              END IF;
            ELSE
              /*ESTE VALOR ESTABA UNICAMENTE*/
              IF P_VLRES_SNSTROS.VPR_TPO_VLOR = 'R' THEN
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
              ELSE
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO;
              END IF;
            END IF;
          ELSE
            IF P_VLRES_SNSTROS.VPR_TPO_VLOR = 'R' THEN
              VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
            ELSE
              VALOR := 0;
            END IF;
          END IF;
          VALOR_PGDO_AFNZDO := 0;
          IF TOTAL_PGDO_AFNZDO > 0 THEN
            IF TOTAL_PGDO_AFNZDO >= VALOR THEN
              VALOR_PGDO_AFNZDO := VALOR;
            ELSE
              VALOR_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO;
            END IF;
            TOTAL_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO - VALOR_PGDO_AFNZDO;
          END IF;
          IF VALOR > 0 THEN
            BEGIN
              UPDATE VLRES_DDAS
                 SET VLD_VLOR_CNSTTDO     = VLD_VLOR_CNSTTDO + VALOR
                   --  VLD_VLOR_PGDO_AFNZDO = VLD_VLOR_PGDO_AFNZDO +
                                    --        VALOR_PGDO_AFNZDO
               WHERE VLD_RAM_CDGO = P_VLRES_SNSTROS.VSN_RAM_CDGO
                 AND VLD_CDGO_AMPRO = P_VLRES_SNSTROS.VSN_CDGO_AMPRO
                 AND VLD_NMRO_SNSTRO = P_VLRES_SNSTROS.VSN_NMRO_SNSTRO
                 AND VLD_NMRO_SLCTUD = NMRO_SLCTUD
                 AND VLD_CNCPTO_VLOR = P_VLRES_SNSTROS.VSN_CNCPTO_VLOR;
              IF SQL%NOTFOUND THEN
                BEGIN
                  INSERT INTO VLRES_DDAS
                  VALUES
                    (NMRO_SLCTUD,
                     FCHA_MRA,
                     P_VLRES_SNSTROS.VSN_RAM_CDGO,
                     P_VLRES_SNSTROS.VSN_CNCPTO_VLOR,
                     P_VLRES_SNSTROS.VSN_NMRO_SNSTRO,
                     P_VLRES_SNSTROS.VSN_CDGO_AMPRO,
                     0,
                     VALOR,
                     VALOR_PGDO_AFNZDO,
                     USER,
                     SYSDATE,
                     'G',
                     1);
                  IF SQL%NOTFOUND THEN
                    MOSTRAR_MENSAJE('Error insertando la deuda para el concepto ' ||
                                    P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
                  END IF;
                EXCEPTION
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error insertando la deuda para el concepto ' ||
                                    P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
                END;
              END IF;
            EXCEPTION
              WHEN OTHERS THEN
                RESUL := FALSE;
                MOSTRAR_MENSAJE('Error actualizando la deuda para el concepto ' ||
                                P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
            END;
          END IF;
        END IF;
      END LOOP;
      CLOSE C_VLRES_SNSTROS;
    END LOOP;
    CLOSE C_AVSOS_SNSTROS;
    
    -- Mantis # 24735 No genero los registros en la tabla VLD  GGM. 25/03/2014 
    SELECT COUNT(9)
      INTO NUMERO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
       AND VLD_FCHA_MRA    = :DVA_FCHA_MRA;
    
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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- ARRENDATARIOS_APROBADOS: ARR_TPO_IDNTFCCION!, ARR_NMRO_IDNTFCCION!, ARR_TPO_ARRNDTRIO!, ARR_NMBRE, ARR_SES_NMRO!
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CASOS_CBRNZA: CSC_CDGO_CBRDOR!, CSC_NMRO_SLCTUD!, CSC_FCHA_MRA!, CSC_FCHA_ASGNCION!, CSC_FCHA_APRTRA!, CSC_ESTDO_CBRANZA!, CSC_TPO_CBRNZA!, CSC_USRIO!, CSC_FCHA_MDFCCION!
- CAUSAS_SNSTRO: CAS_CDGO_CAUSA!, CAS_RAM_CDGO!, CAS_DSCRPCION!, CAS_USRIO!, CAS_FCHA_MDFCCION!
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DDAS_ARRNDTRIOS: DAR_NMRO_SLCTUD!, DAR_FCHA_MRA!, DAR_TPO_ARRNDTRIO!, DAR_TPO_IDNTFCCION!, DAR_NMRO_IDNTFCCION!, DAR_NMRO_PLZA!, DAR_CLSE_PLZA!, DAR_RAM_CDGO!
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- DTLLE_DCMNTOS_SNSTRO: DDS_NMRO_ITEM!, DDS_CODIGO_DOCUMENTO!, DDS_NMRO_PLZA!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- ESTADO_CTA_RCBOS: EST_SLCTUD, EST_FCHA_MRA, EST_PLZA, EST_FCHA_MVTO, EST_TPO_RCBO, EST_VLOR_AFNZDO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_TPO_RFRNCIA, EST_ORGEN_RCDO, EST_ESTDO_RCBO, EST_CDGO_CNCPTO, EST_FCHA_DSDE, EST_FCHA_HSTA
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRDCTO_RCDO: PRC_RAM_CDGO!, PRC_CNCPTO_VLOR!, PRC_CNCPTO_RCDO!
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_NITS: RRN_NMRO_IDNTFCCION!, RRN_TPO_IDNTFCCION!, RRN_NMRO_ITEM!, RRN_NMRO_CRTFCDO!, RRN_NMRO_PLZA!, RRN_CLSE_PLZA!, RRN_RAM_CDGO!, RRN_TPO_NIT!, RRN_USRIO!, RRN_FCHA_MDFCCION!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_NITS: RVN_PRS_NMRO_IDNTFCCION!, RVN_PRS_TPO_IDNTFCCION!, RVN_NMRO_ITEM!, RVN_NMRO_PLZA!, RVN_CLSE_PLZA!, RVN_RAM_CDGO!, RVN_TPO_NIT!, RVN_USRIO!, RVN_FCHA_MDFCCION!
- SLCTDES_ENVIAR_AREAS: SEA_CDGO_AREA!, SEA_CIA_CDGO!, SEA_NMRO_SLCTUD!, SEA_USRIO_PIDE!, SEA_USRIO!, SEA_FCHA_ACTLZCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SNSTROS_NUEVOS: SNV_FCHA_PGO!, SNA_NMRO_PLZA!, SNV_NMRO_ITEM!, SNV_FCHA_MRA!, SNV_NMRO_SNSTRO!, SNV_RAM_CDGO!, SNV_CDGO_AMPRO!, SNV_TIPO_SNSTRO!, SNV_USRIO_CREACION!, SNV_FCHA_CREACION!
- VLRES_AMPRO_PRDCTO: VAR_RAM_CDGO!, VAR_CDGO_AMPRO!, VAR_CNCPTO_VLOR!, VAR_USRIO!, VAR_FCHA_MDFCCION!, VAR_INCLUIR_CRTLA, VAR_TXTO_LMTE_CBRTRA
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_LQDCION: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- V_ABRESTDCUENTASTT: ID, EST_DSCRPCION, EST_SLCTUD, EST_FCHA_MRA, EST_FCHA_MVTO, EST_FECHA_DESDE, EST_FECHA_HASTA, EST_PRDO, EST_CNCPTO_VLOR, EST_CRTRIO_CNSLTA, EST_VLOR_DDA, EST_VLOR_CIA, EST_VLOR_AFNZDO, EST_ESTADO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_CBRDOR, RCC_TPO_LQDCION
- DEUDAS_CLIENTES: TABLA REMOTA (ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- CARPETA_UBICACION: TABLA REMOTA (ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- OBLIGACIONES_ALISTAMIENTO: TABLA REMOTA (ADMSISA.OBLIGACIONES_ALISTAMIENTO@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)
- PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)
- PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_POLIZA_SIMON IN NUMBER) RETURN VARCHAR2
- PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO(P_CMPNIA IN NUMBER, P_SCCION IN NUMBER, P_RMO IN NUMBER, P_TPO_IDTF_TMDOR IN VARCHAR2, P_IDTFCCION_TMDOR IN NUMBER, P_MNRO_SLCTUD IN NUMBER, P_MNRO_PLZA_SMON OUT NUMBER, P_FCHA_INCIO_VGNCIA OUT DATE, P_FCHA_FNAL_VGNCIA OUT DATE, P_ESTDO_PLZA_SMON OUT VARCHAR2, P_ESTDO_CRNCIA OUT VARCHAR2, P_ESTDO_VGNTE OUT VARCHAR2, P_MNSJE OUT VARCHAR2)
- PKG_SINIESTROS.FUN_FCHA_PAGO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(P_SOLICITUD IN NUMBER) RETURN DATE
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(P_SOLICITUD IN NUMBER) RETURN VARCHAR2
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(P_SOLICITUD IN NUMBER) RETURN VARCHAR2
- PK_TERCEROS.CLIENTE_RESTRINGIDO(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)
- PK_TERCEROS.F_NOMBRES(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2
- ACT_CONSEC(MENSAJE OUT VARCHAR2) RETURN NUMBER
- BUSCAR_CERTIFICADO(POLIZA IN NUMBER, CLASE_POLIZA IN NUMBER, RAMO IN NUMBER, CERTIFICADO IN/OUT NUMBER)
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FUN_FCHA_INGRSO(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FUN_PERMISO_USUARIO(P_USUARIO IN VARCHAR2, N_ARCHIVO IN VARCHAR2) RETURN VARCHAR2
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- F_NMRCION_SNSTROS(RAMO IN VARCHAR2) RETURN NUMBER
- F_VALORES_ASEGURADOS(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_AMPARO IN VARCHAR2, P_RAMO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_ASEG OUT VARCHAR2) RETURN NUMBER
- IBUSCA_ARRENDATARIO(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN)
- IBUSCA_POLIZA(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)
- FECHA_INGRESO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
