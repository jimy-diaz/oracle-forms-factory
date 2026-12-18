# Brief de diseño: PKG_RGSTRO_SNSTROS

Funcionalidades: F2, F3, F4, F5, F6, F8, F9, F10, F11, F12, F15, F16, F17. Reglas que aplican: 307.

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

## Paquetes hermanos

### Paquete hermano PKG_LQDCN_SNSTROS (ya diseñado; se invoca, no se reimplementa)

- PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 1 (PR_ENVIA_LIQUIDACION). Genera la liquidacion de un concepto 01 o 02. Nunca propaga excepciones: las captura por nombre, las mapea y devuelve T_RESULTADO. Con P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; con FALSE solo devuelve el resultado.
- PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 2 (PR_CAMBIA_LIQUIDACION). Cambia la liquidacion al cambiar el avisado. Misma politica de excepciones y de P_CONFIRMAR.
- PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 3 (FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR). Borra aumentos y liquidaciones de un concepto. Registro la invoca despues de borrar la fila del concepto. Misma politica de excepciones y de P_CONFIRMAR.
- PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 4 (VALIDAR_CUOTA). Asegura el aumento 02 de cada aumento 01 de la solicitud, siniestro y mora. Misma politica de excepciones y de P_CONFIRMAR.
- PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO): Operacion publica 5 (PR_CAMBIO_SEGURO y PR_CORREGIR_LIQ_AUMENTOS, con la correccion DA-05: devuelve exito o error). No aplica el rechazo de edicion de concepto registrado (DA-19). Misma politica de excepciones y de P_CONFIRMAR.
- PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): Operacion publica 6, solo lectura, sin COMMIT ni ROLLBACK (DA-19). Recibe el concepto y el avisado nuevo, y devuelve el rechazo de RN-094 o RN-NEW-06, o OK. Registro la usa en la edicion directa de un concepto ya registrado.
- Tipos públicos del paquete hermano: -

Campos de PKG_LQDCN_SNSTROS.T_ENTRADA (los que debes llenar al invocarlo; cada campo dice en qué operaciones se usa):
- P_USUARIO VARCHAR2(30) obligatorio=True: Usuario que se guarda en las columnas de auditoria (DA-08). Todas las operaciones.
- P_NMRO_SLCTUD NUMBER obligatorio=True: Numero de solicitud (DVA_NMRO_SLCTUD). Se cruza con AVSOS_SNSTROS.SNA_NMRO_ITEM (DA-23). Todas las operaciones, obligatorio.
- P_NMRO_SNSTRO NUMBER obligatorio=True: Numero de siniestro. Todas las operaciones, obligatorio.
- P_RAM_CDGO VARCHAR2(2) obligatorio=True: Ramo del siniestro. Todas las operaciones, obligatorio. Se usa junto a solicitud y siniestro para ubicar el aviso.
- P_FCHA_MRA DATE obligatorio=True: Fecha de mora (DVA_FCHA_MRA). Todas las operaciones, obligatorio.
- P_CDGO_AMPRO VARCHAR2(2) obligatorio=True: Codigo de amparo. Obligatorio en generar liquidacion, cambiar liquidacion, borrar liquidacion de concepto, cambiar seguro y validar edicion de concepto. No se usa en validar cuota.
- P_CNCPTO_VLOR VARCHAR2(4) obligatorio=True: Concepto de valor. Obligatorio en generar liquidacion, cambiar liquidacion (solo se liquidan los conceptos 01 y 02, con otro concepto la operacion termina OK sin hacer nada), borrar liquidacion de concepto, cambiar seguro y validar edicion de concepto. No se usa en validar cuota.
- P_VLOR_AVSDO NUMBER obligatorio=True: Valor avisado mensual digitado (DRV_VLOR_AVSDO). Obligatorio en generar liquidacion, cambiar liquidacion, cambiar seguro y validar edicion de concepto.
- P_VLOR_AVSDO_PREVIO NUMBER obligatorio=True: Valor avisado total previo del concepto antes del cambio (SVE_VSN_VLOR_AVSDO, mensual por periodos). Lo envia el paquete de registro (DA-19). Obligatorio en cambiar liquidacion y cambiar seguro; no se usa en las demas.
- P_GENERA VARCHAR2(1) obligatorio=False: GLOBAL.GENERA: S si es carga automatica. Solo cambiar seguro: con S se omiten el cambio de seguro y los acumulados (RN-NEW-02).
- P_ADICIONALES VARCHAR2(1) obligatorio=True: GLOBAL.ADICIONALES. Solo cambiar seguro, obligatorio: con N y avisado menor al asegurado se ejecuta el cambio de seguro (RN-095).
- P_RETIRO VARCHAR2(1) obligatorio=False: GLOBAL.RETIRO: S si la solicitud esta retirada. Generar liquidacion (RN-NEW-20, RN-220-B, RN-220-C) y cambiar liquidacion.
- P_CAMBIO_FECHA VARCHAR2(1) obligatorio=False: GLOBAL.CAMBIO_FECHA: N si no hubo cambio de fecha de mora. Generar liquidacion y cambiar liquidacion (RN-220-B, RN-220-C).
- P_VLDO VARCHAR2(1) obligatorio=False: GLOBAL.VLDO. Solo generar liquidacion: con N se reubican las fechas tras unificar periodos (RN-216-B).
- P_FCHA_DSDE1 DATE obligatorio=False: DRV_FCHA_DSDE1, fecha desde del periodo 1. Generar liquidacion, y cambiar liquidacion con aviso distinto de A (D-20, D-36). Nula significa que el periodo 1 no se liquida (RN-NEW-21).
- P_FCHA_HSTA1 DATE obligatorio=False: DRV_FCHA_HSTA1, fecha hasta del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatoria si hay periodo 1.
- P_VLOR1 NUMBER obligatorio=False: DRV_VLOR1, valor del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatorio si hay periodo 1.
- P_DIAS1 NUMBER obligatorio=False: DRV_DIAS1, dias del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatorio si hay periodo 1.
- P_FCHA_DSDE2 DATE obligatorio=False: DRV_FCHA_DSDE2, fecha desde del periodo 2. Solo generar liquidacion. Nula significa que no hay periodo 2 (RN-NEW-20, RN-NEW-21).
- P_FCHA_HSTA2 DATE obligatorio=False: DRV_FCHA_HSTA2, fecha hasta del periodo 2. Generar liquidacion; en cambiar liquidacion solo la usa RN-216-A cuando el avisado es 0.
- P_VLOR2 NUMBER obligatorio=False: DRV_VLOR2, valor del periodo 2. Solo generar liquidacion.
- P_DIAS2 NUMBER obligatorio=False: DRV_DIAS2, dias del periodo 2. Solo generar liquidacion.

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



## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AJSTES_SNSTROS: AJS_FCHA_AJSTE!, AJS_CDGO_AJSTDOR!, AJS_RAM_CDGO!, AJS_NMRO_SNSTRO!, AJS_VLOR_AJSTE!, AJS_VLOR_HNRRIOS!, AJS_USRIO!, AJS_FCHA_MDFCCION!
- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- ARRENDATARIOS_APROBADOS: ARR_TPO_IDNTFCCION!, ARR_NMRO_IDNTFCCION!, ARR_TPO_ARRNDTRIO!, ARR_NMBRE, ARR_SES_NMRO!
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CASOS_CBRNZA: CSC_CDGO_CBRDOR!, CSC_NMRO_SLCTUD!, CSC_FCHA_MRA!, CSC_FCHA_ASGNCION!, CSC_FCHA_APRTRA!, CSC_ESTDO_CBRANZA!, CSC_TPO_CBRNZA!, CSC_USRIO!, CSC_FCHA_MDFCCION!
- CAUSAS_SNSTRO: CAS_CDGO_CAUSA!, CAS_RAM_CDGO!, CAS_DSCRPCION!, CAS_USRIO!, CAS_FCHA_MDFCCION!
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CNTRTOS_DVLVER: CND_CDGO_DVLCION!, CND_FCHA_DVLCION!, CND_NMRO_SNSTRO!, CND_RAM_CDGO!, CND_USRIO!, CND_FCHA_MDFCCION!, CND_TXTO, CND_MDLO_RLZA
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DDAS_ARRNDTRIOS: DAR_NMRO_SLCTUD!, DAR_FCHA_MRA!, DAR_TPO_ARRNDTRIO!, DAR_TPO_IDNTFCCION!, DAR_NMRO_IDNTFCCION!, DAR_NMRO_PLZA!, DAR_CLSE_PLZA!, DAR_RAM_CDGO!
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- DTLLE_DCMNTOS_SNSTRO: DDS_NMRO_ITEM!, DDS_CODIGO_DOCUMENTO!, DDS_NMRO_PLZA!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- ESTADO_CTA_RCBOS: EST_SLCTUD, EST_FCHA_MRA, EST_PLZA, EST_FCHA_MVTO, EST_TPO_RCBO, EST_VLOR_AFNZDO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_TPO_RFRNCIA, EST_ORGEN_RCDO, EST_ESTDO_RCBO, EST_CDGO_CNCPTO, EST_FCHA_DSDE, EST_FCHA_HSTA
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LQDCNES: LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER!, LQD_FCHA_MDFCCION!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- LQDCNES_SNSTROS: LQS_NMRO_SNSTRO!, LQS_RAM_CDGO!, LQS_TPO_LQDCION!, LQS_FCHA_DSDE!, LQS_FCHA_HSTA!, LQS_FCHA_PGO!, LQS_NMRO_DIAS, LQS_USRIO!, LQS_FCHA_MDFCCION!
- OBJCNES_SNSTROS: OBS_CDGO_OBJCION!, OBS_CDGO_AMPRO!, OBS_NMRO_SNSTRO!, OBS_RAM_CDGO!, OBS_USRIO!, OBS_FCHA_MDFCCION!, OBS_FCHA_OBJCION, OBS_FCHA_SBSNCION, OBS_SUBSANA!, OBS_TXTO, OBS_TPO!
- PGOS_EFCTDOS_SNSTROS: PES_FCHA_PGO!, PES_NMRO_PLZA!, PES_CLSE_PLZA!, PES_RAM_CDGO!, PES_NMRO_SNSTRO!, PES_VLOR_PGDO!, PES_VLOR_SNSTRO!, PES_VLOR_RCPRCNES!, PES_FCHA_DSDE!, PES_FCHA_HSTA!, PES_NMRO_DIAS!, PES_TPO_PAGO!, PES_USRIO!, PES_FCHA_MDFCCION!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRDCTO_RCDO: PRC_RAM_CDGO!, PRC_CNCPTO_VLOR!, PRC_CNCPTO_RCDO!
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RCHZOS_NVDDES: RCN_RAM_CDGO!, RCN_CDGO!, RCN_DSCRPCION!, RCN_USRIO!, RCN_FCHA_MDFCCION!, RCN_TPO_CDGO, RCN_DSCRPCION_WEB!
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
- RSGOS_VGNTES_NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!
- SLCTDES_ENVIAR_AREAS: SEA_CDGO_AREA!, SEA_CIA_CDGO!, SEA_NMRO_SLCTUD!, SEA_USRIO_PIDE!, SEA_USRIO!, SEA_FCHA_ACTLZCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SNSTROS_ALTRA: SAL_CDGO_AMPRO!, SAL_NMRO_SNSTRO!, SAL_NMRO_PLZA!, SAL_CLSE_PLZA!, SAL_RAM_CDGO!, SAL_PRDO_PGO!, SAL_ALTRA!, SAL_PRDO_AVSO!, SAL_VLOR_PGDO!, SAL_USRIO!, SAL_FCHA_MDFCCION!
- SNSTROS_NUEVOS: SNV_FCHA_PGO!, SNA_NMRO_PLZA!, SNV_NMRO_ITEM!, SNV_FCHA_MRA!, SNV_NMRO_SNSTRO!, SNV_RAM_CDGO!, SNV_CDGO_AMPRO!, SNV_TIPO_SNSTRO!, SNV_USRIO_CREACION!, SNV_FCHA_CREACION!
- TRFA_AMPROS_PRDCTO: TAP_CDGO_AMPRO!, TAP_RAM_CDGO!, TAP_SUC_CDGO!, TAP_CIA_CDGO!, TAP_TPO_PLZA!, TAP_DSCRPCION!, TAP_TPO_TSA!, TAP_TSA_BSCA!, TAP_TPO_PRCNTJE_TSA!, TAP_DSCNTO_TMDOR!, TAP_LMTE_PRDO_INDMNZCION!, TAP_USRIO!, TAP_FCHA_MDFCCION!, TAP_PRMA_MNMA_NGCIO, TAP_PRMA_MNMA_CRTFCDO, TAP_VLOR_ASGRDO_DSDE, TAP_VLOR_ASGRDO_HSTA, TAP_TSA_MNIMA, TAP_GSTS_EXPDCION, TAP_VLOR_ASGRDO_MNMO, TAP_VLOR_ASGRDO_MXMO, TAP_NMRO_CUOTAS, TAP_INCLYE_IVA!, TAP_VLOR_FJO, TAP_INGRSO_WEB!, TAP_ASEGURADO_DESDEWEB, TAP_ASEGURADO_HASTAWEB
- VLRES_AJSTDOS: VAJ_RAM_CDGO!, VAJ_CDGO_AMPRO!, VAJ_CDGO_AJSTDOR!, VAJ_NMRO_SNSTRO!, VAJ_CNCPTO_VLOR!, VAJ_FCHA_AJSTE!, VAJ_VLOR!, VAJ_USRIO!, VAJ_FCHA_MDFCCION!
- VLRES_AMPRO_PRDCTO: VAR_RAM_CDGO!, VAR_CDGO_AMPRO!, VAR_CNCPTO_VLOR!, VAR_USRIO!, VAR_FCHA_MDFCCION!, VAR_INCLUIR_CRTLA, VAR_TXTO_LMTE_CBRTRA
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_LQDCION: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_PGO_EFCTDOS: VPE_RAM_CDGO!, VPE_CDGO_AMPRO!, VPE_NMRO_SNSTRO!, VPE_CNCPTO_VLOR!, VPE_VLOR!, VPE_FCHA_PGO!, VPE_USRIO!, VPE_FCHA_MDFCCION!
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- CNV_RADICACIONES: POLIZA!, CLASE!, RAMO!, SOLICITUD!, FECHA!, TIPO_SOLICITUD!, CODIGO_CONVENIO!
- DATOS_CONTRATOS: SECUENCIA_CONTRATO!, SOLICITUD!, POLIZA!, CLASE!, RAMO!, FECHA_INICIO_CONTRATO!, PERIODO_INICIAL!, PERIODO_PORROGA!, CANON_INICIAL!, TIPO_AUMENTO_CANON!, MONTO_AUMENTO_CANON!, USUARIO_CREACION!, FECHA_CREACION!, CUOTA_INICIAL, TIPO_AUMENTO_CUOTA, MONTO_AUMENTO_CUOTA, FECHA_INICIO_CUOTA, USUARIO_MODIFICACION, FECHA_MODIFICACION, INCLUYE_IVA_COMERCIAL, DATOS_REALES
- LMTES_IND_RSGOS: LIR_NMRO_ITEM!, LIR_FCHA_MRA!, LIR_NMRO_PLZA!, LIR_CLSE_PLZA!, LIR_RAM_CDGO!, LIR_LMTE_INDMNZCION!, LIR_USRIO!, LIR_FCHA_MDFCCION!, LIR_FCHA_RTRO, LIR_FCHA_INGRSO, LIR_FCHA_AMNTO, LIR_CNTDAD_PGOS, LIR_ULTMA_FCHA_HSTA, LIR_OBSRVCNES, LIR_CNTDAD_AUMNTO
- NVDDES: RIVN_FCHA_NVDAD!, RIVN_CDGO_AMPRO!, RIVN_RAM_CDGO!, RIVN_NMRO_ITEM!, RIVN_NMRO_PLZA!, RIVN_CLSE_PLZA!, RIVN_TPO_NVDAD!, RIVN_VLOR_DFRNCIA!, RIVN_FCHA_MDFCCION!, RIVN_USRIO!, RIVN_NMRO_CRTFCDO!
- ORDNES_PGO: OPG_NMRO_SLCTUD, OPG_TPO_LQDCION, OPG_PRDO, OPG_SERIE, OPG_RAM_CDGO, OPG_CDGO_AMPRO, OPG_CNCPTO_VLOR, OPG_FCHA_DSDE, OPG_FCHA_HSTA, OPG_NMRO_SNSTRO, OPG_ESTDO_SNSTRO, OPG_ESTDO_PGO, OPG_FCHA_ESTDO, OPG_VLOR_CNSTTDO, OPG_NMRO_PGOS, OPG_USER, OPG_FCHA_MDFCCION, OPG_ESTDO_ORD_PGO, OPG_OBSRVCNES
- RSGOS_RCBOS_NVLOR: RNV_FCHA_NVDAD!, RNV_CDGO_AMPRO!, RNV_NMRO_ITEM!, RNV_NMRO_CRTFCDO!, RNV_NMRO_PLZA!, RNV_CLSE_PLZA!, RNV_RAM_CDGO!, RNV_CNCPTO_VLOR!, RNV_VLOR!, RNV_USRIO!, RNV_FCHA_MDFCCION!
- RSGOS_VGNTES_NVLOR: RVNV_FCHA_NVDAD!, RVNV_CDGO_AMPRO!, RVNV_RAM_CDGO!, RVNV_NMRO_ITEM!, RVNV_NMRO_PLZA!, RVNV_CLSE_PLZA!, RVNV_CNCPTO_VLOR!, RVNV_VLOR!, RVNV_USRIO!, RVNV_FCH_MDFCCION!
- RSGOS_VGNTES_VLRES: RVV_NMRO_ITEM!, RVV_NMRO_PLZA!, RVV_CLSE_PLZA!, RVV_RAM_CDGO!, RVV_CNCPTO_VLOR!, RVV_VLOR!, RVV_USRIO!, RVV_FCHA_MDFCCION!
- SLCTDES_VGNTES: SVI_NMRO_IDNTFCCION!, SVI_TPO_IDNTFCCION!, SVI_NMRO_ITEM!, SVI_NMRO_PLZA!, SVI_CLSE_PLZA!, SVI_RAM_CDGO!, SVI_USRIO!, SVI_FCHA_MDFCCION
- ACMLDOS_AMPRO: ACA_NMRO_CRTFCDO!, ACA_NMRO_PLZA!, ACA_CLSE_PLZA!, ACA_RAM_CDGO!, ACA_CDGO_AMPRO!, ACA_NMRO_RSGOS!, ACA_VLOR_ASGRDO!, ACA_PRMA_NTA!, ACA_USRIO!, ACA_FCHA_ACTLZCION!
- ADTRIAS: ADT_NMBRE_TBLA!, ADT_LLVE1!, ADT_LLVE2, ADT_LLVE3, ADT_LLVE4, ADT_LLVE5, ADT_LLVE6, ADT_LLVE7, ADT_LLVE8, ADT_LLVE9, ADT_LLVE10, ADT_CMPO, ADT_VLOR_ANTRIOR, ADT_VLOR_NVO, ADT_MDLO, ADT_USRIO!, ADT_FCHA!, ADT_RZON_ACTLZCION
- ADTRIA_CMBIO_TSA: ACT_CDGO_AMPRO!, ACT_NMRO_ITEM!, ACT_NMRO_PLZA!, ACT_NMRO_CRTFCDO!, ACT_PRMA_NTA!, ACT_VLOR_ASGRDO!, ACT_TSA_AMPRO!, ACT_USRIO!, ACT_FCHA_MDFCCION!
- ADTRIA_CNTRLES: ADC_SCNCIA!, ADC_NMRO_SLCTUD!, ADC_FCHA_MRA!, ADC_CDGO!, ADC_USRIO!, ADC_FCHA_MDFCCION!
- AUDITORIA_RESTRING: AUR_NMRO_IDNTFCCION!, AUR_TPO_IDNTFCCION!, AUR_TPO_RESTRICCION!, AUR_OPERACION!, AUR_USUARIO!, AUR_FECHA_REG!
- AUMENTOS_CONTRATOS: SECUENCIA_AUMENTO!, SECUENCIA_CONTRATO!, SOLICITUD!, CONCEPTO!, FECHA_AUMENTO!, VALOR_SIN_IVA!, VALOR_IVA!, TOTAL_VALOR!, PORCENTAJE_LIQ!, MARCA_INGRESO!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- CMPRMSOS_RNTGROS: CMR_SECUENCIA!, CMR_NMRO_SLCTUD!, CMR_FCHA_MRA!, CMR_NMRO_PLZA!, CMR_CNCPTO!, CMR_FCHA_DSDE!, CMR_FCHA_HSTA!, CMR_VLOR_DDA!, CMR_ESTDO!, CMR_OBSRVCION, CMR_USRIO!, CMR_FCHA_MDFCCION!, CMR_MRCA_RNTGRO!, CMR_MRCA_RCDO!, CMR_MRCA_IMPRMIR!, CMR_MRCA_IMPRSA!, CMR_CDGO_FCHA!, CMR_CDGO_CNCPTO!, CMR_FCHA_DE_SLCTUD, CMR_FCHA_VNCMNTO, CMR_MRCA_CMPSCION_AUTMTCA, CMR_FCHA_CMPSCION, CMR_CDGO_MNSJE
- CNV_ASEGURADOS: POLIZA!, CLASE!, RAMO!, SOLICITUD!, FECHA!, TIPO_SOLICITUD!, AMPARO!
- CO532_AUD_DIST: HIST_DISTR_COD_HIS_DIS!, SINIESTRO_COD_SIN, COD_AUD!, PASO!, FECHA!, FUNCION!, OBSERVACION!
- DATOS_CONTRATOS_HISTORICO: SECUENCIA_HISTORICO!, SECUENCIA_CONTRATO!, SOLICITUD!, POLIZA!, CLASE!, RAMO!, FECHA_INICIO_CONTRATO!, PERIODO_INICIAL!, PERIODO_PORROGA!, CANON_INICIAL!, TIPO_AUMENTO_CANON!, MONTO_AUMENTO_CANON!, USUARIO_CREACION!, FECHA_CREACION!, CUOTA_INICIAL, TIPO_AUMENTO_CUOTA, MONTO_AUMENTO_CUOTA, FECHA_INICIO_CUOTA, USUARIO_MODIFICACION, FECHA_MODIFICACION, INCLUYE_IVA_COMERCIAL, DATOS_REALES, OPERACION, USUARIO_ACTUALIZACION, FECHA_ACTUALIZACION
- DDAS_PLZAS: DDP_NMRO_PLZA!, DDP_CLSE_PLZA!, DDP_RAM_CDGO!, DDP_SERIE!, DDP_NMRO_SLCTUD!, DDP_FCHA_MRA!, DDP_FCHA_DSDE!, DDP_FCHA_HSTA!, DDP_CNCPTO!, DDP_VLOR_DDA!, DDP_VLOR_PGDO!, DDP_ORGEN!, DDP_USRIO!, DDP_FCHA_MDFCCION!, DDP_PGDO!, DDP_CAUSAL, DDP_DSCRPCION
- DDAS_PLZAS_IMG: DDP_NMRO_PLZA!, DDP_CLSE_PLZA!, DDP_RAM_CDGO!, DDP_SERIE!, DDP_NMRO_SLCTUD!, DDP_FCHA_MRA!, DDP_FCHA_DSDE!, DDP_FCHA_HSTA!, DDP_CNCPTO!, DDP_VLOR_DDA!, DDP_VLOR_PGDO!, DDP_ORGEN!, DDP_USRIO!, DDP_FCHA_MDFCCION!, DDP_PGDO!, DDP_CAUSAL, DDP_DSCRPCION, DDP_FCHA_BRRDO, DDP_USRIO_BRRDO, DDP_OPRCION!
- DETALLE_CASOS_COBRAR: SECUENCIA!, SECUENCIA_COBRADOR!, PERIODO_DISTRIBUCION, COBRADOR!, NUMERO_SINIESTRO!, RAMO!, GESTION!, TIPO_CARTERA!, ESTADO_CASO!, FECHA_ASIGNACION!, VALOR_DEUDA_INICIAL!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION, SOLICITUD!
- DTLLE_CNTRLES: DTC_SECUENCIA!, DTC_NMRO_SLCTUD!, DTC_FCHA_MRA!, DTC_CDGO!, DTC_NMBRE_TBLA!, DTC_NMBRE_CMPO!, DTC_VLOR_CMPO!, DTC_VLOR_ANT!
- ESTDOS_PLZAS: ESP_NMRO_PLZA!, ESP_CLSE_PLZA!, ESP_RAM_CDGO!, ESP_ESTDO_PLZA!, ESP_FCHA_MDFCCION!, ESP_USRIO!, ESP_CDGO_SUC!, ESP_CDGO_CIA!, ESP_OBSRVCION
- ESTDOS_SNSTROS: ESN_SCNCIA!, ESN_NMRO_SLCTUD!, ESN_FCHA_SNSTRO!, ESN_ESTDO_SNSTRO!, ESN_ESTDO_PGO!, ESN_USRIO!, ESN_FCHA_MDFCCION!
- HSTRCOS_PLZAS: HPO_RAM_CDGO!, HPO_NMRO_PLZA!, HPO_CLSE_PLZA!, HPO_NMRO_CRTFCDO!, HPO_DIAS_VGNCIA_ACTUAL!, HPO_ESTDO_PLZA!, HPO_NMRO_SLCTUD, HPO_FCHA_ESTDO!, HPO_FCHA_DSDE_INCIAL!, HPO_FCHA_EXPDCIONION!, HPO_FCHA_HSTA_INCIAL!, HPO_DIAS_VGNCIA_INCIAL!, HPO_FCHA_DSDE_ACTUAL!, HPO_FCHA_HSTA_ACTUAL!, HPO_NUM_CRTFCO!, HPO_VLOR_ASGRDO_FLTNTE!, HPO_VLOR_ASGRDO_TTAL!, HPO_FCHA_MDFCCION!, HPO_TPO_PRDCCION!, HPO_USRIO!, HPO_NMRO_RSGOS!, HPO_TPO_PLZO!, HPO_NMRO_RSGOS_VGNTES!, HPO_PRCNTJE_IVA!, HPO_VLOR_IVA!, HPO_PRCNTJE_CMSION!, HPO_VLOR_CMSION!, HPO_NMRO_APLCCION!, HPO_GSTOS_EXPDCION!, HPO_VLOR_PRMA_TTAL!, HPO_VLOR_PRMA_ANUAL!, HPO_VLOR_PRMA_NTA!, HPO_CMBIO!, HPO_NMRO_PLZA_BAS!, HPO_PRS_NMRO_IDNTFCCION!, HPO_PRS_TPO_IDNTFCCION!, HPO_TSA_PRMDIO_ANUAL!, HPO_TSA_PRMDIO_FNAL!, HPO_PRCNTJE_DSCNTO, HPO_PRCNTJE_RCRGO, HPO_PRTCPCION_AGNTE, HPO_PRTCPCION_CMPNIA, HPO_CLSE_CRTFCDO!, HPO_CLVE_AGNTE!, HPO_CDGO_CIASGRO!, HPO_CDGO_MNDA!, HPO_CDGO_TPOPLZA!, HPO_SUC_CDGO!, HPO_SUC_CIA_CDGO!, HPO_VLOR_ASGRBLE!, HPO_PLZA_BSCA!, HPO_TPO_RSGO!, HPO_SSTMA_PLZA!, HPO_SPZ_PRDO!, HPO_CDGO_ZNARSLTDO!, HPO_CDGO_CRRSPNDNCIA!, HPO_FRMA_PGO!, HPO_PLZO_DIAS_PGO, HPO_LMTE_INDMNZCION!, HPO_EMBRGO, HPO_FCHAS_PGO, HPO_FCTRA_MNSUAL, HPO_DIV_CDGO, HPO_SUC_TRCRO, HPO_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, HPO_PAGO_ANTICIPADO, HPO_FRMA_GIRO
- HSTRCO_DETALLE_CASOS: SECUENCIA_HSTRCO!, SECUENCIA!, SECUENCIA_COBRADOR!, PERIODO_DISTRIBUCION, COBRADOR!, NUMERO_SINIESTRO!, RAMO!, GESTION!, TIPO_CARTERA!, ESTADO_CASO!, FECHA_ASIGNACION!, VALOR_DEUDA_INICIAL!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION, USUARIO_HISTORICO, FECHA_HISTORICO, OPERACION
- HSTRCO_LMTES_IND: HLI_SECUENCIA!, HLI_NMRO_ITEM!, HLI_FCHA_MRA!, HLI_NMRO_PLZA!, HLI_CLSE_PLZA!, HLI_RAM_CDGO!, HLI_LMTE_INDMNZCION!, HLI_USRIO!, HLI_FCHA_MDFCCION!, HLI_FCHA_RTRO, HLI_FCHA_INGRSO, HLI_FCHA_AMNTO, HLI_CNTDAD_PGOS, HLI_ULTMA_FCHA_HSTA, HLI_OBSRVCNES, HLI_CNTDAD_AUMNTO, HLI_FCHA_HSTRCO, HLI_USUARIO, HLI_OPERACION
- INCONSISTENCIAS_DEUDAS: SECUENCIA!, SOLICITUD!, FECHA_MORA!, OBSERVACIONES, USUARIO!, FECHA_CREACION!
- LQDCNES_BK: LQD_SECUENCIA!, LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER, LQD_FCHA_MDFCCION
- LQDCNES_DTLLE_BK: LQT_SECUENCIA!, LQT_NMRO_SLCTUD!, LQT_TPO_LQDCION!, LQT_PRDO!, LQT_SERIE!, LQT_FCHA_DSDE, LQT_FCHA_HSTA, LQT_NMRO_DIAS, LQT_ESTDO_LQDCION, LQT_USER, LQT_FCHA_MDFCCION, LQT_FCHA_MRA, LQT_NMRO_SNSTRO, LQT_RAM_CDGO
- LQDCNES_DTLLE_IMG: LQT_NMRO_SLCTUD!, LQT_TPO_LQDCION!, LQT_PRDO!, LQT_SERIE!, LQT_FCHA_DSDE, LQT_FCHA_HSTA, LQT_NMRO_DIAS, LQT_ESTDO_LQDCION, LQT_USER, LQT_FCHA_MDFCCION, LQT_FCHA_MRA, LQT_NMRO_SNSTRO, LQT_RAM_CDGO, LQT_USER_ACTLZCION, LQT_FCHA_ACTLZCION, LQT_OPRCION
- MIG_AVSOS_SNSTROS: SECUENCIA!, SNA_NMRO_SNSTRO!, SNA_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_DDAS_PLZAS: SECUENCIA!, DDP_NMRO_PLZA!, DDP_CLSE_PLZA!, DDP_RAM_CDGO!, DDP_SERIE!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_LMTES_IND_RSGOS: SECUENCIA!, LIR_NMRO_ITEM!, LIR_FCHA_MRA!, LIR_NMRO_PLZA!, LIR_CLSE_PLZA!, LIR_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_LQDCNES: SECUENCIA!, LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_NMRO_SNSTRO, LQD_RAM_CDGO, COD_RIGHTNOW, FCREA!, FMOD
- MIG_LQDCNES_DTLLE: SECUENCIA!, LQT_NMRO_SLCTUD!, LQT_TPO_LQDCION!, LQT_PRDO!, LQT_SERIE!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_MOVIMIENTOS_CRM: ID_MOV!, ID_MIG!, NOMBRE_TABLA!, OPERACION!, COD_RIGHTNOW, ESTADO!, FECHA_TRANSMISION, FECHA!, FECHA_INSERT!
- MIG_PLZAS: SECUENCIA!, POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_VLRES_DDAS: SECUENCIA!, VLD_NMRO_SLCTUD!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_VLRES_LQDCION: SECUENCIA!, VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, COD_RIGHTNOW, FCREA!, FMOD
- NVDDES_DTCRDTO: NVD_NMRO_SLCTUD!, NVD_FCHA_MRA!, NVD_TPO_IDNTFCCION!, NVD_NMRO_IDNTFCCION!, NVD_NMRO_PLZA!, NVD_CLSE_PLZA!, NVD_CDGO_RMO!, NVD_TPO_NVDAD!, NVD_USRIO!, NVD_FCHA_ACTLZCION!, NVD_ESTDO_RPRTE!, NVD_OBSRVCION
- RSGOS_CON_SNSTROS: RCS_NMRO_SLCTUD!, RCS_NMRO_PLZA!, RCS_CLSE_PLZA!, RCS_RAM_CDGO!, RCS_CDGO_AMPRO!, RCS_USRIO!, RCS_FCHA_MDFCCION!
- RSGOS_RCBOS_AMPRO_AUX_POL_IND: RRA_TIP_MOVIMIENTO!, RRA_TIP_EJECUCION!, RRA_CDGO_AMPRO!, RRA_NMRO_CRTFCDO!, RRA_NMRO_ITEM!, RRA_NMRO_PLZA!, RRA_CLSE_PLZA!, RRA_RAM_CDGO!, RRA_NMRO_IDNTFCCION!, RRA_TPO_IDNTFCCION!, RRA_VLOR_ASGRDO_TTAL!, RRA_VLOR_ASGRDO_FLTNTE!, RRA_VLOR_PRMA_NTA!, RRA_VLOR_PRMA_ANUAL!, RRA_FCHA_DSDE_ACTUAL!, RRA_FCHA_HSTA_ACTUAL!, RRA_DIAS_VGNCIA_ACTUAL!, RRA_TPO_TSA!, RRA_TSA_AMPRO!, RRA_PRCNTJE_DDCBLE!, RRA_TPO_DDCBLE!, RRA_MNMO_DDCBLE!, RRA_PRCNTJE_INDCE!, RRA_VLOR_BSE_INDCE!, RRA_USRIO!, RRA_FCHA_MDFCCION!, RRA_PRCNTJE_DSCNTO, RRA_PRCNTJE_RCRGO
- RSGOS_RCBOS_AUX_POL_IND: RIR_TIP_MOVIMIENTO!, RIR_TIP_EJECUCION!, RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR_AUX_POL_IND: RAV_TIP_MOVIMIENTO!, RAV_TIP_EJECUCION!, RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NITS_AUX_POL_IND: RRN_TIP_MOVIMIENTO!, RRN_TIP_EJECUCION!, RRN_NMRO_IDNTFCCION!, RRN_TPO_IDNTFCCION!, RRN_NMRO_ITEM!, RRN_NMRO_CRTFCDO!, RRN_NMRO_PLZA!, RRN_CLSE_PLZA!, RRN_RAM_CDGO!, RRN_TPO_NIT!, RRN_USRIO!, RRN_FCHA_MDFCCION!
- RSGOS_RCBOS_NVDAD_AUX_POL_IND: REN_TIP_MOVIMIENTO!, REN_TIP_EJECUCION!, REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_RCBOS_NVLOR_AUX_POL_IND: RNV_TIP_MOVIMIENTO!, RNV_TIP_EJECUCION!, RNV_FCHA_NVDAD!, RNV_CDGO_AMPRO!, RNV_NMRO_ITEM!, RNV_NMRO_CRTFCDO!, RNV_NMRO_PLZA!, RNV_CLSE_PLZA!, RNV_RAM_CDGO!, RNV_CNCPTO_VLOR!, RNV_VLOR!, RNV_USRIO!, RNV_FCHA_MDFCCION!
- RSGOS_RCBO_VLOR: RHV_NMRO_CRTFCDO!, RHV_NMRO_ITEM!, RHV_CNCPTO_VLOR!, RHV_RAM_CDGO!, RHV_CDGO_AMPRO!, RHV_NMRO_PLZA!, RHV_CLSE_PLZA!, RHV_VLOR!, RHV_FCHA_MDFCCION!, RHV_USRIO!
- RSGOS_RCBO_VLOR_AUX_POL_IND: RHV_TIP_MOVIMIENTO!, RHV_TIP_EJECUCION!, RHV_NMRO_CRTFCDO!, RHV_NMRO_ITEM!, RHV_CNCPTO_VLOR!, RHV_RAM_CDGO!, RHV_CDGO_AMPRO!, RHV_NMRO_PLZA!, RHV_CLSE_PLZA!, RHV_VLOR!, RHV_FCHA_MDFCCION!, RHV_USRIO!
- RSMEN_NVDDES_CRTFCDO: RNC_NMRO_PLZA!, RNC_CLSE_PLZA!, RNC_RAM_CDGO!, RNC_CDGO_AMPRO!, RNC_TPO_NVDAD!, RNC_NMRO_CRTFCDO!, RNC_VLOR_PRMA!, RNC_VLOR_ASGRDO!, RNC_NMERO_NVDDES!, RNC_USRIO!, RNC_FCH_MDFCCION!
- VLRES_DDAS_IMG: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!, VLD_USRIO_BOR!, VLD_FCHA_BORRADO!, VLD_OPRCION!
- VLRES_LQDCION_BK: VLQ_SECUENCIA!, VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION
- VLRES_LQDCION_IMG: VLQ_NMRO_SLCTUD!, VLQ_TPO_LQDCION!, VLQ_PRDO!, VLQ_SERIE!, VLQ_RAM_CDGO!, VLQ_CDGO_AMPRO!, VLQ_CNCPTO_VLOR!, VLQ_USER!, VLQ_VLOR!, VLQ_VLOR_ORGNAL!, VLQ_FCHA_MDFCCION!, VLQ_ORGEN!, VLQ_DSCRPCION, USUARIO, FECHA_BORRADO, OPERACION
- AMNTOS_SNSTROS_BK: AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, OPERACION
- CASOS_CBRNZA_BK: CSC_CDGO_CBRDOR!, CSC_NMRO_SLCTUD!, CSC_FCHA_MRA!, CSC_FCHA_ASGNCION!, CSC_FCHA_APRTRA!, CSC_ESTDO_CBRANZA!, CSC_TPO_CBRNZA!, CSC_USRIO!, CSC_FCHA_MDFCCION!, USRIO_HSTRICO, FCHA_HSTRICO
- CAUSALES_CLASIFICACION_CASO: SECUENCIA!, NUMERO_SINIESTRO!, RAMO!, SOLICITUD!, FECHA_MORA!, SECUENCIA_CAUSAL!, ESTADO!, FECHA_ASIGNACION_CAUSAL!, USUARIO_CREACION!, FECHA_CREACION!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- DDCCNES_AUTMTCAS: DAU_NMRO_SLCTUD!, DAU_FCHA_MRA!, DAU_FCHA_DDCCION!, DAU_CDGO_AMPRO!, DAU_RAM_CDGO!, DAU_CNCPTO_VLOR!, DAU_VLOR!, DAU_DSCRPCION, DAU_USRIO!, DAU_FCHA_MDFCCION!, DAU_FCHA_DSDE, DAU_FCHA_HSTA
- DDCCNES_AUTMTCAS_IMG: DAU_SECUENCIA!, DAU_NMRO_SLCTUD!, DAU_FCHA_MRA!, DAU_FCHA_DDCCION!, DAU_CDGO_AMPRO!, DAU_RAM_CDGO!, DAU_CNCPTO_VLOR!, DAU_VLOR!, DAU_DSCRPCION, DAU_USRIO!, DAU_FCHA_MDFCCION!, DAU_FCHA_DSDE, DAU_FCHA_HSTA, DAU_USRIO_HSTRCO, DAU_FCHA_HSTRCO, DAU_OPRCION
- DETALLE_PROCESOS_BATCH: DPB_CODIGO!, DPB_EJECUCION!, DPB_PRS_PROCESO, DPB_TIPO_OBJETO!, DPB_OBJETO!, DPB_OPERACION!, DPB_FEC_INI, DPB_FEC_FIN, DPB_ESTADO, DPB_USUARIO_CREA, DPB_FECHA_CREA, DPB_USUARIO_MOD, DPB_FECHA_MOD
- DTLLE_MVNTOS_RSRVA: DMR_COD_DLLERES!, DMR_COD_RSRVA, DMR_FECHA_CIERRE, DMR_VAL_CONT_RSRVA, DMR_VAL_CONT_LBRCION, DMR_USU_CREA, DMR_FEC_CREA, DMR_USU_MOD, DMR_FEC_MOD, DMR_VAL_CONT_PAGO, DMR_TPO_OPER
- ERRORES_PROCESO_BATCH: ERP_CODIGO!, ERP_DPB_COD_PROCESO, ERP_DPB_EJECUCION, ERP_CODIGO_ERROR, ERP_ERROR, ERP_USUARIO_CREA, ERP_FECHA_CREA, ERP_USUARIO_MOD, ERP_FECHA_MOD
- ESTDOS_DDAS_VGNTES: EDV_SCNCIA!, EDV_NMRO_SLCTUD!, EDV_FCHA_MRA!, EDV_ESTDO!, EDV_USRIO!, EDV_FCHA_MDFCCION!
- HSTRCO_VLRES_SNSTROS: HVS_CNCPTO_VLOR!, HVS_NMRO_SNSTRO!, HVS_CDGO_AMPRO!, HVS_RAM_CDGO!, HVS_LQDCION!, HVS_VLOR_AVSDO!, HVS_VLOR_CNSTTDO!, HVS_FCHA_RPRTE!, HVS_ESTDO!, HVS_USRIO!, HVS_FCHA_MDFCCION!, HVS_PRDOS!, HVS_USRIO_HSTRCO!, HVS_FCHA_HSTRCO, HVS_OPRCION
- INTRFAZ_CNTBLE: INC_CMPNIA!, INC_AGNCIA!, INC_ASNTO!, INC_FCHA_CNTBLE!, INC_CNTA_CNTBLE!, INC_DCMNTO!, INC_RMO!, INC_BNFCRIO!, INC_CMPRBNTE!, INC_CNSCTVO!, INC_INFLCION!, INC_BNCOS!, INC_AGRPCION!, INC_DBTO!, INC_CRDTO!, INC_ORGEN!, INC_NIT_BNFCRIO, INC_ACTVDAD_BNFCRIO, INC_PRDCTOR, INC_FCHA_MVMNTO, INC_FCHA_MDFCCION, INC_NMRO_CPON, INC_TPO_BNFCRIO
- MIG_AMNTOS_SNSTROS: SECUENCIA!, AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_CNCPTO!, AMN_FCHA_ACTLZCION!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_AMPROS_SNSTROS: SECUENCIA!, AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_DDCCNES_AUTMTCAS: SECUENCIA!, DAU_NMRO_SLCTUD!, DAU_FCHA_MRA!, DAU_FCHA_DDCCION!, DAU_CDGO_AMPRO!, DAU_RAM_CDGO!, DAU_CNCPTO_VLOR!, COD_RIGHTNOW, FCREA!, FMOD
- MIG_VLRES_SNSTROS: SECUENCIA!, VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, COD_RIGHTNOW, FCREA!, FMOD
- MVNTOS_RSRVA: MRE_CDGO_RSRVA!, MRE_NMRO_SNSTRO, MRE_NMRO_ITEM, MRE_RAM_CDGO, MRE_NMRO_PLZA, MRE_FCHA_MRA, MRE_MSES_RSRVA, MRE_VLOR_CNON, MRE_VLOR_ADMON, MRE_VLOR_RSRVA, MRE_SBRPSO_RSRVA, MRE_VLOR_LBRDO, MRE_ESTDO_SNSTRO, MRE_ESTDO_RSRVA, MRE_OBSRVCNES, MRE_USRIO_CREA, MRE_FCHA_CREA, MRE_USRIO_MDFCCION, MRE_FCHA_MDFCCION, MRE_MSES_LBRDOS
- NMRCION_PLZAS_IND: NPI_ULTMO_PLZA_ASGNDO!, NPI_USRIO!, NPI_FCHA_MDFCCION!
- NMRCION_SNSTROS: NMS_ULTMO_SNSTRO_ASGNDO!, NMS_RAM_CDGO!, NMS_USRIO!, NMS_FCHA_MDFCCION!
- PARAMETROS_PROCESO_BATCH: PRP_CODIGO!, PRP_DPB_COD_PROCESO, PRP_DPB_EJECUCION, PRP_NOMBRE_PARAM, PRP_VALOR, PRP_USUARIO_CREA, PRP_FECHA_CREA, PRP_USUARIO_MOD, PRP_FECHA_MOD
- PROCESOS_BATCH_SAI: PRS_CODIGO!, PRS_NOMBRE!, PRS_DESCRIPCION, PRS_ESTADO!, PRS_PROC_ANTECESOR, PRS_FECHA_EJEC, PRS_USUARIO_CREA, PRS_FECHA_CREA, PRS_USUARIO_MOD, PRS_FECHA_MOD
- RECAUDO_FIJO_N: PERIODO_FOTO!, SCRSAL_POL!, SCRSAL!, MES_ASGNCION!, SLCTUD!, FCHA_MRA!, NOMBRE_INQ, CANON!, NRO_CANON!, COD_ABO!, ABGDO, VR_DDA, VR_RECAUDO, VR_SLDO, FECHA_DEV, ESTADO, NUM_SIN, ESTADO_PRO, ESTADO_UBI, FECHA_UBI!
- VLRES_DDAS_TMP: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- V_ABRESTDCUENTASTT: ID, EST_DSCRPCION, EST_SLCTUD, EST_FCHA_MRA, EST_FCHA_MVTO, EST_FECHA_DESDE, EST_FECHA_HASTA, EST_PRDO, EST_CNCPTO_VLOR, EST_CRTRIO_CNSLTA, EST_VLOR_DDA, EST_VLOR_CIA, EST_VLOR_AFNZDO, EST_ESTADO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_CBRDOR, RCC_TPO_LQDCION
- CBRDRES: CBR_CDGO!, CBR_ALIAS!, CBR_ESTDO!, CBR_RNGO_DSDE, CBR_RNGO_HSTA, CBR_CDGO_GUION!, CBR_CDGO_SSION!, CBR_CDGO_USRIO!, CBR_USRIO!, CBR_FCHA_MDFCCION!, CBR_GRUPO, CBR_CIA_CDGO!, CBR_SUC_CDGO!, CBR_TPO_CBRDOR, CBR_TPO_EXTRNO!, CBR_NMRO_IDNTFCCION, CBR_TPO_IDNTFCCION, CBR_TPO_AXLIAR, CBR_TPO_AMPRO, CBR_CMSNA, CBR_FCHA_ESTDO!, CBR_TPO_CNTRTO!, CBR_TPO_CRTRA, CBR_CORREO, CBR_CDGO_EMPLDO
- CDGOS_RCDO_RTGRO: CRR_ORGEN_RCDO!, CRR_CDGO_RCDO!, CRR_RTGRO_SN!, CRR_USRIO, CRR_FCHA_CRCION
- COLAS_MRCCINES: CLM_SCNCIA!, CLM_NMRO_SLCTUD!, CLM_FCHA_MRA!, CLM_CDGO_CBRDOR!, CLM_TPO_LLMDA, CLM_USRIO!, CLM_FCHA_MDFCCION!
- PLZAS_CBRDRES: POC_CDGO_CBRDOR!, POC_CDGO_CLSE!, POC_RAM_CDGO!, POC_PRDO!, POC_NMRO_PLZA_HSTA!, POC_NMRO_PLZA_DSDE!, POC_VLOR!, POC_USRIO!, POC_FCHA_MDFCCION!
- PRMTROS_DLGCION: PRD_ROL!, PRD_VLOR_DSDE!, PRD_VLOR_HSTA!, PRD_USRIO_CREACION!, PRD_FCHA_CREACION!, PRD_USRIO_MDFCCION, PRD_FCHA_MDFCCION
- ROLES_USRIOS: RUS_CDGO_ROL!, RUS_CDGO_USRIO!, RUS_USRIO, RUS_FCHA_ACTLZCION
- DEUDAS_CLIENTES: TABLA REMOTA (ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- CARPETA_UBICACION: TABLA REMOTA (ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- OBLIGACIONES_ALISTAMIENTO: TABLA REMOTA (ADMSISA.OBLIGACIONES_ALISTAMIENTO@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- POLIZAS_SIMON: TABLA REMOTA (POLIZAS_SIMON@PSAI_PTRON_TRON.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)
- PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)
- PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_POLIZA_SIMON IN NUMBER) RETURN VARCHAR2
- PKG_OPERACION.PRC_NOVEDADES(SOLICITUD IN NUMBER, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN/OUT DATE, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, VALOR_ANT IN NUMBER, CERTIFICADO IN NUMBER, VALOR IN NUMBER, NOVEDAD IN VARCHAR2, ENTRO IN/OUT NUMBER, MODULO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, CESION IN VARCHAR2, COBRAR IN VARCHAR2, PERIODO IN VARCHAR2, TIPO_TASA_P IN VARCHAR2, TASA_P IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2)
- PKG_OPERACION.PRC_VALIDA_MANUAL(AUTOMATICO IN VARCHAR2, TIPO_NOVEDAD IN VARCHAR2, NMRO_SLCTUD IN NUMBER, NMRO_POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, AMPARO IN VARCHAR2, FECHA_NOVEDAD IN DATE, CERTIFICADO IN/OUT NUMBER, CONCEPTO IN VARCHAR2, VALOR IN NUMBER, COMPANIA IN VARCHAR2, SUCURSAL IN VARCHAR2, TIPO_AMPARO IN VARCHAR2, RESULTADO OUT NUMBER, MENSAJE IN/OUT VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, MENSAJE_INF IN/OUT VARCHAR2, TTAL_ASGRADO IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2, P_DESTINO_INMUEBLE IN VARCHAR2, P_DVSION_POLITICA IN NUMBER, P_SINPRIMA IN VARCHAR2, P_IVA IN VARCHAR2, P_TA_EXCEPCIONES IN VARRAY)
- PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO(P_CMPNIA IN NUMBER, P_SCCION IN NUMBER, P_RMO IN NUMBER, P_TPO_IDTF_TMDOR IN VARCHAR2, P_IDTFCCION_TMDOR IN NUMBER, P_MNRO_SLCTUD IN NUMBER, P_MNRO_PLZA_SMON OUT NUMBER, P_FCHA_INCIO_VGNCIA OUT DATE, P_FCHA_FNAL_VGNCIA OUT DATE, P_ESTDO_PLZA_SMON OUT VARCHAR2, P_ESTDO_CRNCIA OUT VARCHAR2, P_ESTDO_VGNTE OUT VARCHAR2, P_MNSJE OUT VARCHAR2)
- PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2) RETURN VARCHAR2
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
- FECHA_RETIRO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FUN_FCHA_INGRSO(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FUN_PERMISO_USUARIO(P_USUARIO IN VARCHAR2, N_ARCHIVO IN VARCHAR2) RETURN VARCHAR2
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- FU_RESTA_MES30(FECHAFF IN DATE, FECHAII IN DATE, MENSAJE OUT VARCHAR2) RETURN NUMBER
- F_ESBISIESTO(FECHA IN DATE) RETURN VARCHAR2
- F_NMRCION_SNSTROS(RAMO IN VARCHAR2) RETURN NUMBER
- F_VALORES_ASEGURADOS(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_AMPARO IN VARCHAR2, P_RAMO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_ASEG OUT VARCHAR2) RETURN NUMBER
- IBUSCA_ARRENDATARIO(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN)
- IBUSCA_POLIZA(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)
- INSERTAR_AUDITORIA(TABLA IN VARCHAR2, LLAVE1 IN VARCHAR2, LLAVE2 IN VARCHAR2, LLAVE3 IN VARCHAR2, LLAVE4 IN VARCHAR2, LLAVE5 IN VARCHAR2, LLAVE6 IN VARCHAR2, LLAVE7 IN VARCHAR2, LLAVE8 IN VARCHAR2, LLAVE9 IN VARCHAR2, LLAVE10 IN VARCHAR2, CAMPO IN VARCHAR2, VALOR_ANT IN VARCHAR2, VALOR IN VARCHAR2, MODULO IN VARCHAR2, USUARIO IN VARCHAR2, FECHA IN DATE, RAZON IN VARCHAR2, MENSAJE OUT VARCHAR2)
- INSERTA_CONCEPTO_LIQUIDACION(NMRO_SLCTUD IN NUMBER, PRDO IN VARCHAR2, SNSTRO IN NUMBER, DSDE IN DATE, HSTA IN DATE, TPO_LQDCION IN/OUT VARCHAR2, USUARIO IN VARCHAR2, DIAS IN NUMBER, FCHA_MRA IN DATE, RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, CNCPTO_VLOR IN VARCHAR2, VLOR IN NUMBER, VLOR_ORGNAL IN NUMBER, ORGEN IN VARCHAR2, FCHA_PGO IN DATE, MENSAJE OUT VARCHAR2)
- FECHA_INGRESO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE

## Lo que ya hace la base de datos (triggers y rutinas existentes)

Estos objetos se ejecutan solos o cuando los invocas. No repitas su trabajo ni escribas lo que ellos escriben; traduce a códigos de resultado los errores que lanzan.

### Triggers que se disparan con las escrituras del paquete

- AMNTOS_SNSTROS (DELETE, INSERT, UPDATE) -> `AUD_AMNTOS_SNSTROS` (BEFORE DELETE, UPDATE): escribe AMNTOS_SNSTROS_BK; registra USER (no la persona)
- AMNTOS_SNSTROS (DELETE, INSERT, UPDATE) -> `TRG_AMNTOS_SNSTROS_CRM` (BEFORE INSERT, UPDATE, DELETE): escribe MIG_AMNTOS_SNSTROS, MIG_MOVIMIENTOS_CRM
- AMPROS_SNSTROS (DELETE, INSERT, UPDATE) -> `CO532_TR_INSERTA_SINIESTRO` (AFTER INSERT): sin escrituras ni errores
- AMPROS_SNSTROS (DELETE, INSERT, UPDATE) -> `TRG_AMPROS_SNSTROS_CRM` (BEFORE INSERT, UPDATE, DELETE): escribe MIG_AMPROS_SNSTROS, MIG_MOVIMIENTOS_CRM
- AMPROS_SNSTROS (DELETE, INSERT, UPDATE) -> `TR_DEUDAS_CLIENTES` (AFTER INSERT): escribe DEUDAS_CLIENTES, RECAUDO_FIJO_N; lanza -20500 ''; -20500 ''; -20500 ''; registra USER (no la persona)
- AVSOS_SNSTROS (INSERT, UPDATE) -> `ANULA_SINIESTRO` (BEFORE UPDATE): lanza -20501 'Error anulando el siniestro, el estado de pago es '; -20501 'Error en el estado del siniestro. Esta intentando '
- AVSOS_SNSTROS (INSERT, UPDATE) -> `AUT_ESTDOS` (BEFORE INSERT, UPDATE): escribe ESTDOS_SNSTROS; sobrescribe CLASIFICACION_CASO, FECHA_CLASIFICACION; lanza -20001 'Error insertando auditoria de los estados de sinie'; registra USER (no la persona)
- AVSOS_SNSTROS (INSERT, UPDATE) -> `CO532_TR_SINCRONIZA_SINIESTRO` (AFTER UPDATE): escribe CO532_AUD_DIST
- AVSOS_SNSTROS (INSERT, UPDATE) -> `TRG_ACTUALIZA_ESTADO` (BEFORE UPDATE): escribe DETALLE_CASOS_COBRAR, DEUDAS_CLIENTES, INCONSISTENCIAS_DEUDAS; registra USER (no la persona)
- AVSOS_SNSTROS (INSERT, UPDATE) -> `TRG_AVSOS_SNSTROS_CRM` (BEFORE INSERT, UPDATE, DELETE): escribe MIG_AVSOS_SNSTROS, MIG_MOVIMIENTOS_CRM
- AVSOS_SNSTROS (INSERT, UPDATE) -> `TRG_CLASIFICACION_SINIESTRO` (AFTER INSERT): escribe CAUSALES_CLASIFICACION_CASO; lanza -20501 ''; registra USER (no la persona)
- AVSOS_SNSTROS (INSERT, UPDATE) -> `TRG_NVDES_MVNTOS_RESERVA` (COMPOUND UPDATE): sin escrituras ni errores
- AVSOS_SNSTROS (INSERT, UPDATE) -> `TRG_VALDA_VLD` (BEFORE UPDATE): escribe VLRES_DDAS; lanza -20501 'Error insertando los conceptos en vlres_ddas al de'; registra USER (no la persona)
- CASOS_CBRNZA (UPDATE) -> `TRG_ACTLZA_AVSOS` (AFTER INSERT, UPDATE, DELETE): escribe CASOS_CBRNZA_BK; registra USER (no la persona)
- DDAS_ARRNDTRIOS (INSERT) -> `TRG_DEUDOR_DEUDAS` (BEFORE INSERT, UPDATE): escribe DEUDAS_CLIENTES, DEUDORES; lanza -20501 'Error al actualizar la tabla de deudas_clientes en'; -20502 'Error al consultar la secuencia de la deuda en TRG'; -20503 'Error al actualizar la tabla de Deudores en TRG_DE'; registra USER (no la persona)
- DDAS_ARRNDTRIOS (INSERT) -> `TRG_INDUCCIONES_DDAS` (BEFORE INSERT, UPDATE): escribe NVDDES_DTCRDTO; lanza -20501 'Error insertando la solicitud en novedades datacr�'; -20501 'Error consultando la solicitud '; registra USER (no la persona)
- DDAS_VGNTES_ARRNDMNTOS (DELETE, INSERT, UPDATE) -> `AUT_ESTDOS_DVA` (BEFORE INSERT, UPDATE): escribe ESTDOS_DDAS_VGNTES; lanza -20001 'Error insertando auditoria de los estados de ddas_'; registra USER (no la persona)
- LQDCNES_DTLLE (UPDATE) -> `TRG_LQDCNES_DTLLE_CRM` (BEFORE UPDATE, INSERT, DELETE): escribe MIG_LQDCNES_DTLLE, MIG_MOVIMIENTOS_CRM
- LQDCNES_DTLLE (UPDATE) -> `TRG_LQDCNES_DTLLE_SNSTROS_RN` (AFTER UPDATE): escribe MIG_MOVIMIENTOS_CRM
- LQDCNES_DTLLE (UPDATE) -> `TRG_VALIDA_FECHA` (BEFORE UPDATE, INSERT): lanza -20500 'Error en trigger TRG_VALIDA_FECHA, en la consulta '; -20501 'Error en trigger TRG_VALIDA_FECHA, en la consulta '; -20502 'Error en trigger TRG_VALIDA_FECHA, en la consulta '
- LQDCNES_DTLLE (UPDATE) -> `TR_AUD_ACTLZCION` (BEFORE UPDATE, INSERT, DELETE): escribe ADTRIAS, LQDCNES_DTLLE_BK, LQDCNES_DTLLE_IMG; lanza -20500 'Error en trigger TR_AUD_ACTLZCION, La fecha hasta '; -20501 'Error en trigger TR_AUD_ACTLZCION..'; -20501 'Error en trigger TR_AUD_ACTLZCION..'; registra USER (no la persona)
- VLRES_DDAS (DELETE, INSERT, UPDATE) -> `B_VLRES_DDAS` (BEFORE DELETE, UPDATE): escribe VLRES_DDAS_IMG; registra USER (no la persona)
- VLRES_DDAS (DELETE, INSERT, UPDATE) -> `TRG_VLRES_DDAS` (BEFORE DELETE): lanza -20500 'El concepto '
- VLRES_DDAS (DELETE, INSERT, UPDATE) -> `TRG_VLRES_DDAS_CRM` (BEFORE INSERT, UPDATE, DELETE): escribe MIG_MOVIMIENTOS_CRM, MIG_VLRES_DDAS
- VLRES_LQDCION (DELETE) -> `TRG_VLRES_LQDCION_CRM` (BEFORE UPDATE, INSERT, DELETE): escribe MIG_MOVIMIENTOS_CRM, MIG_VLRES_LQDCION
- VLRES_LQDCION (DELETE) -> `TRI_ACT_LIQUI` (BEFORE UPDATE, INSERT, DELETE): escribe VLRES_LQDCION_BK, VLRES_LQDCION_IMG; lanza -20501 'El concepto para la liquidacion no es valido.'; -20020 'Error en el trigger TRI_ACT_LIQUI '; -20020 'Error en el trigger TRI_ACT_LIQUI '; registra USER (no la persona)
- VLRES_SNSTROS (DELETE, INSERT, UPDATE) -> `TRG_HSTRCO_VLRES` (AFTER UPDATE, DELETE): escribe HSTRCO_VLRES_SNSTROS; lanza -20500 'Error en trigger TRG_HSTRCO_VLRES. insertando los '; registra USER (no la persona)
- VLRES_SNSTROS (DELETE, INSERT, UPDATE) -> `TRG_LIMITE_SNSTRO` (AFTER INSERT): escribe LMTES_IND_RSGOS; lanza -20500 'Error en la consulta del siniestro en trigger TRG_'; -20500 'Error en trigger TRG_LIMITE_SNSTRO. Obteniendo l�m'; -20501 'Error insertando el limite de indemnizacion del si'; registra USER (no la persona)
- VLRES_SNSTROS (DELETE, INSERT, UPDATE) -> `TRG_VLRES_SNSTROS_CRM` (BEFORE INSERT, UPDATE, DELETE): escribe MIG_MOVIMIENTOS_CRM, MIG_VLRES_SNSTROS
- VLRES_SNSTROS (DELETE, INSERT, UPDATE) -> `TR_VLDAR_VLRES` (BEFORE INSERT, UPDATE): lanza -20500 'Error en trigger TR_VLDAR_VLRES. El valor avisado '; -20500 'Error en trigger TR_VLDAR_VLRES. El valor constitu'

### Rutinas externas que confirman o deshacen la transacción

- `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA`: ROLLBACK sin bandera (primera en PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA L194)
- `PKG_OPERACION.PRC_NOVEDADES`: COMMIT, ROLLBACK sin bandera (primera en PKG_OPERACION.PRC_NOVEDADES L11773)

## Catálogo aprobado (orden de ejecución)

### RN-270 (adaptada, calculo, F2)
- Descripción: Retorno desde una forma llamada: si GLOBAL.SOLICITUD trae valor se carga en DVA_NMRO_SLCTUD antes de consultar y se limpia.
- Regla: La solicitud llega como parámetro de entrada (p_nmro_slctud) y se usa como criterio de consulta; no existe estado GLOBAL.SOLICITUD.
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: PRE-QUERY (DVA) (fmt:L2073-L2077)
- Nota del clasificador: Retorno desde forma llamada: estado de pantalla que pasa a parámetro.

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

### RN-NEW-03 (adaptada, validacion_campo, F2)
- Descripción: POST-QUERY de SNA consulta la causa del siniestro (CAUSAS_SNSTRO por causa y ramo) para DSP_CAS_DSCRPCION; si no existe solo emite un mensaje message() en inglés y no aborta.
- Regla: Consultar la descripción de la causa por causa y ramo en CAUSAS_SNSTRO; si no existe, la descripción queda NULL y se agrega una advertencia (no aborta).
- Mensaje: Error: This Causa,Ramo does not exist
- Tablas: CAUSAS_SNSTRO
- Origen: POST-QUERY (SNA) / CGFK$CHK_SNA_SNA_CAS_FK (fmt:L4292-L4372)
- Nota del clasificador: Mensaje message() en inglés de pantalla pasa a advertencia.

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

### RN-NEW-07 (directa, validacion_campo, F2)
- Descripción: POST-QUERY de AMS: el código de amparo debe existir en AMPROS_PRDCTO (CGFK$CHK_AMS_AMS_APR_FK); si no existe se informa y se aborta la carga de la fila con FORM_TRIGGER_FAILURE.
- Regla: CGFK$CHK_AMS_AMS_APR_FK(TRUE); WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE); RAISE FORM_TRIGGER_FAILURE
- Mensaje: EL Codigo de Amparo no Existe
- Tablas: AMPROS_PRDCTO
- Origen: POST-QUERY (AMS) / CGFK$CHK_AMS_AMS_APR_FK (fmt:L5670-L5706)
- Nota del clasificador: El amparo debe existir en AMPROS_PRDCTO; si no, error.

### RN-NEW-08 (adaptada, calculo, F2)
- Descripción: POST-QUERY de AMS obtiene el tipo de tarifa TAP_TPO_TSA del amparo/ramo/sucursal/compañía del parámetro; si no existe informa (tipo 'I', no bloquea) y asigna 'U'.
- Regla: Obtener TAP_TPO_TSA por amparo, ramo, sucursal y compañía; si no existe, asumir 'U' y agregar advertencia 'La Tarifa No Existe'.
- Mensaje: La Tarifa No Existe
- Tablas: TRFA_AMPROS_PRDCTO
- Origen: POST-QUERY (AMS) / PR_TIPO_DE_PRIMA (fmt:L10569-L10589)
- Nota del clasificador: Sucursal y compañía vienen de parámetros de forma: deben ser parámetro configurable.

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

### RN-NEW-53 (adaptada, integracion, F6)
- Descripción: Al entrar al bloque DRC se carga la dirección de estudio (DI_TPO_DRCCION = 'E') de la solicitud; si no existe, informa con tipo E y FALSE.
- Regla: Si no se informa dirección del inmueble, se consulta DIRECCIONES con tipo 'E' (estudio) de la solicitud; si no existe se devuelve la advertencia 'No se encontró dirección de estudio'.
- Mensaje: No se encontró dirección de estudio
- Tablas: DIRECCIONES
- Origen: WHEN-NEW-BLOCK-INSTANCE (DRC) (fmt:L8470)
- Nota del clasificador: Precarga de pantalla (DRC) que pasa a valor por defecto de la API; confianza media.

### RN-074 (adaptada, integracion, F2,F3)
- Descripción: Si la solicitud tiene filas en RSGOS_SGMNTO se informa que hubo cambios de arrendatarios en el módulo de operación (MANTIS 50163). Mensaje informativo, no bloquea. Se invoca desde POST-QUERY de DVA (F2) y WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD (F3). Si no hay filas (NO_DATA_FOUND) no hace nada.
- Regla: Si la solicitud tiene filas en RSGOS_SGMNTO, el resultado incluye la advertencia 'La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique'; la operación continúa.
- Mensaje: La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique
- Tablas: RSGOS_SGMNTO
- Origen: PR_CONSULTA_RSGOS_SGMNTO (fmt:L15268-L15288)
- Nota del clasificador: Mensaje informativo de pantalla que pasa a advertencia en el resultado (F2 y F3).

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

### RN-013 (directa, persistencia, F3)
- Descripción: Si la deuda '01' existente no tiene aviso asociado (NO_DATA_FOUND), FU_VALIDA_SOLICITUD borra la cabecera DDAS_VGNTES_ARRNDMNTOS de esa fecha de mora dentro de una validación. No hay COMMIT inmediato; queda en la transacción de la forma.
- Regla: DELETE DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = FECHA_MORA
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Borra la cabecera DVA huérfana de esa mora dentro de una validación (efecto de escritura en validación); decisión de la persona si se replica.

### RN-014 (directa, estado, F3)
- Descripción: La solicitud debe haber sido estudiada: si IBUSCA_ARRENDATARIO no devuelve arrendatario, PRS_*1 queda NULL, P_VALIDA := FALSE y se informa con 'E' y FALSE (no levanta por sí mismo).
- Regla: IBUSCA_ARRENDATARIO(...,P_RESUL); IF NOT P_RESUL THEN :PRS_*1 := null; P_VALIDA := FALSE; MOSTRAR_MENSAJE(...,'E',FALSE)
- Mensaje: La Solicitud no ha sido Estudiada 
- Tablas: RSGOS_VGNTES, SLCTDES_ESTDIOS, ARRNDTRIOS, PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Solicitud debe estar estudiada; sin arrendatario es inválida.

### RN-NEW-14 (directa, integracion, F3)
- Descripción: Con solicitud válida y arrendatario hallado, se llama IBUSCA_POLIZA para resolver póliza, clase, ramo y póliza SIMON. Si P_VALIDA ya es FALSE no se ejecutan los pasos de arrendatario ni póliza.
- Regla: IF P_VALIDA THEN IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION1,P_NMRO_IDNTFCCION1,P_NMBRE1,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON)
- Mensaje: -
- Tablas: PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Resolución de póliza, clase, ramo y póliza SIMON con IBUSCA_POLIZA.

### RN-015 (directa, seguridad, F3)
- Descripción: La póliza resuelta debe pertenecer a la sucursal y compañía de los parámetros de la forma. Además de validar, la lectura de PLZAS carga TIPO_POLIZA, VIGENCIA_FINAL (POL_FCHA_HSTA_INCIAL), VIGENCIA_INICIAL (POL_FCHA_DSDE_ACTUAL), SNA_POLIZA_SIMON y la vigencia actual. El nombre del parámetro incluye la Ñ.
- Regla: SELECT POL_NMRO_PLZA, POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL, POL_FCHA_HSTA_ACTUAL, POL_POLIZA_SIMON INTO ... FROM PLZAS WHERE POL_NMRO_PLZA = P_NMRO_PLZA AND POL_CDGO_CLSE = P_CLSE_PLZA AND POL_RAM_CDGO = P_RAM_CDGO AND POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA; WHEN NO_DATA_FOUND
- Mensaje: No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal
- Tablas: PLZAS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: La póliza debe pertenecer a la sucursal y compañía configuradas (hoy parámetros de forma; deben ser parámetro configurable). Carga tipo, vigencias y póliza SIMON.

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

### RN-NEW-15 (directa, integracion, F3)
- Descripción: Cualquier excepción al consultar el pago de la póliza individual se convierte en error bloqueante (raise TRUE).
- Regla: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE)
- Mensaje: Error consultando el saldo de la póliza Individual.
- Tablas: -
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Error al consultar pago de póliza individual se convierte en error bloqueante.

### RN-NEW-18 (adaptada, integracion, F3)
- Descripción: FU_VALIDA_SOLICITUD retorna P_VALIDA; WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD cuenta DTLLE_DCMNTOS_SNSTRO de la solicitud y, si hay filas, informa que el contrato ya fue revisado y aprobado (tipo 'I', no bloquea).
- Regla: Si existen filas en DTLLE_DCMNTOS_SNSTRO para la solicitud, el resultado incluye la advertencia 'El contrato ya fue revisado y aprobado'; la operación continúa.
- Mensaje: El contrato ya fue revisado y aprobado.. 
- Tablas: DTLLE_DCMNTOS_SNSTRO
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) (fmt:L2253-L2376)
- Nota del clasificador: Mensaje informativo 'I' pasa a advertencia.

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

### RN-NEW-19 (adaptada, validacion_campo, F3)
- Descripción: Cualquier excepción no controlada en WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD se informa con el texto de SQLERRM y se aborta (raise TRUE).
- Regla: Cualquier excepción no controlada en la validación de la solicitud devuelve error con código de resultado; el detalle (SQLERRM) solo se registra internamente.
- Mensaje: Error en dva_nmro_slctud  <sqlerrm>
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) (fmt:L2253-L2376)
- Nota del clasificador: Manejador genérico de pantalla.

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

### RN-NEW-29 (directa, integracion, F4)
- Descripción: Error al consultar si la póliza es provisoria se convierte en error bloqueante.
- Regla: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando si la póliza es Provisoria','E',TRUE)
- Mensaje: Error consultando si la póliza es Provisoria
- Tablas: -
- Origen: F_POLIZA_PROVISORIA (fmt:L15247-L15263)
- Nota del clasificador: Error al consultar póliza provisoria es bloqueante.

### RN-043 (directa, estado, F5)
- Descripción: Anular: no se anula si la suma de valores afianzados de recibos no anulados de conceptos con VPR_ESTDO_CNTA S o R es mayor que 0 (mantis 49429, GGM 12/10/2016).
- Regla: SELECT SUM(EST_VLOR_AFNZDO) INTO VALOR FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_ESTDO_RCBO != 'A' AND EST_CDGO_CNCPTO = VPR_CDGO AND VPR_ESTDO_CNTA IN ('S','R'); IF VALOR > 0
- Mensaje: El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.
- Tablas: ESTADO_CTA_RCBOS, VLRES_PRDCTO
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anular: bloquea si hay abonos de recibos no anulados de conceptos S o R (mantis 49429).

### RN-NEW-47 (directa, validacion_campo, F5)
- Descripción: Cualquier otro error al consultar los pagos del inquilino detiene la anulación.
- Regla: EXCEPTION WHEN OTHERS (consulta de abonos)
- Mensaje: Error consultando los pagos efectuados ||SQLERRM
- Tablas: ESTADO_CTA_RCBOS, VLRES_PRDCTO
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Error al consultar los pagos del inquilino detiene la anulación.

### RN-044 (directa, estado, F5)
- Descripción: Anular: no se anula si ya se pagó a la inmobiliaria (Mantis 87936, GGM 10/08/2020). Suma EST_VLOR_CIA en V_ABRESTDCUENTASTT con criterio de consulta 'S' y estado que empieza por 'PAGADO'.
- Regla: SELECT NVL(SUM(EST_VLOR_CIA),0) INTO PAGOS_AGENCIA FROM V_ABRESTDCUENTASTT WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_CRTRIO_CNSLTA = 'S' AND EST_ESTADO LIKE 'PAGADO%'; IF NVL(PAGOS_AGENCIA,0) > 0
- Mensaje: Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.
- Tablas: V_ABRESTDCUENTASTT
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anular: bloquea si hay pagos a la inmobiliaria (Mantis 87936).

### RN-NEW-48 (directa, validacion_campo, F5)
- Descripción: Un error al consultar pagos a la inmobiliaria detiene la anulación; NO_DATA_FOUND se ignora (inalcanzable con NVL(SUM)).
- Regla: EXCEPTION WHEN OTHERS (consulta a inmobiliaria)
- Mensaje: Error consultando los pagos a la inmobiliaria.
- Tablas: V_ABRESTDCUENTASTT
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Error al consultar pagos a la inmobiliaria detiene la anulación.

### RN-232 (directa, estado, F5)
- Descripción: El siniestro debe existir en AVSOS_SNSTROS por solicitud, siniestro, póliza y ramo (no filtra por fecha de mora).
- Regla: SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_NMRO_SNSTRO = SINIESTRO AND SNA_NMRO_PLZA = POLIZA AND SNA_RAM_CDGO = RAMO; WHEN NO_DATA_FOUND
- Mensaje: El siniestro no existe.
- Tablas: AVSOS_SNSTROS
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: El siniestro debe existir (solicitud, siniestro, póliza y ramo); no filtra por mora.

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

### RN-048 (adaptada, seguridad, F5)
- Descripción: El botón ANULAR no consulta FUN_PERMISO_USUARIO. Solo lo condiciona P_PERMISOS/PERMISOS (el bloque TOOLBAR no tiene DML).
- Regla: La anulación no consulta FUN_PERMISO_USUARIO; la autorización queda a cargo de la capa que invoca la API.
- Mensaje: -
- Tablas: -
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) (fmt:L1141-L1154)
- Nota del clasificador: Hallazgo de seguridad: el botón ANULAR no valida permiso de usuario; decisión pendiente de la persona (replicar o exigir permiso).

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

### RN-115 (adaptada, estado, F10)
- Descripción: Si la solicitud no tiene fila en RSGOS_VGNTES se informa que está retirada y se busca el riesgo de recibos a la fecha de mora (C_SRSGOS_RCBOS con MAX(RIR_FCHA_MDFCCION)).
- Regla: Si la solicitud no tiene fila en RSGOS_VGNTES, el resultado incluye la advertencia 'La solicitud se encuentra retirada.' y se busca el riesgo de recibos a la fecha de mora.
- Mensaje: La solicitud se encuentra retirada.
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10308-L10313)
- Nota del clasificador: Mensaje 'I' con FALSE pasa a advertencia.

### RN-118 (directa, precondicion, F10)
- Descripción: Si la solicitud no está en el seguro, debe existir en SLCTDES_ESTDIOS (unida a ARRNDTRIOS por número de solicitud). Si no se encuentra se informa error y se aborta.
- Regla: SELECT a.*,b.ARR_NMRO_IDNTFCCION,b.ARR_TPO_IDNTFCCION FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b WHERE SES_NMRO = ARR_NMRO_SLCTUD AND SES_NMRO = :DVA.DVA_NMRO_SLCTUD; IF C_SSLCTDES_ESTDIOS%NOTFOUND THEN
- Mensaje: La Solicitud nunca se ha estudiado
- Tablas: SLCTDES_ESTDIOS, ARRNDTRIOS
- Origen: BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10079-L10091)
- Nota del clasificador: Si la solicitud no está en el seguro debe existir en SLCTDES_ESTDIOS; si no, 'La Solicitud nunca se ha estudiado'.

### RN-NEW-65 (adaptada, estado, F10)
- Descripción: Solicitud estudiada pero no ingresada al seguro: se marca GLOBAL.DIRECCION = 'S' (exige capturar la dirección del inmueble en el bloque DRC), se informa y se asignan póliza, clase y ramo desde SLCTDES_ESTDIOS (SES_*) a DVA y SNA. Se abre la ventana PAGE_2 y la vista cg$page_5 y se navega a DRC.DIRECCION. En PR_BUSCAR_RSGOS_VGNTES_DIF_MRA la variante de BUSCA_ESTUDIO no abre PAGE_2 ni asigna GLOBAL.DIRECCION.
- Regla: Solicitud estudiada y no ingresada al seguro: tomar póliza, clase y ramo de SLCTDES_ESTDIOS, exigir la dirección del inmueble como parámetro obligatorio y agregar la advertencia 'La Solicitud No esta en el Seguro, pero fue Estudiada'.
- Mensaje: La Solicitud No esta en el Seguro, pero fue Estudiada
- Tablas: SLCTDES_ESTDIOS
- Origen: BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10092-L10104)
- Nota del clasificador: GLOBAL.DIRECCION y apertura de PAGE_2/DRC son pantalla. La variante DIF_MRA no abre PAGE_2 ni asigna DIRECCION.

### RN-031 (adaptada, estado, F5)
- Descripción: Antes de insertar un aviso SNA fuera de modo QUERY se rechaza el siniestro doblemente reportado (SNSTRO_DOBLE='S').
- Regla: Antes de insertar cualquier registro del aviso (deuda, aviso, amparos, valores), si se detectó doble reporte (R-G1-077/078), rechazar con 'El siniestro esta siendo doblemente reportado'. En la API siempre es alta (no hay modo QUERY).
- Mensaje: El siniestro esta siendo doblemente reportado
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Depende de SYSTEM.FORM_STATUS y SNSTRO_DOBLE; RN-031 aplica a PRE-INSERT de DVA, SNA, AMS y VSN.

### RN-021 (adaptada, validacion_campo, F4)
- Descripción: La fecha de aviso no puede ser futura. El mensaje es 'E' con FALSE: informa pero no bloquea.
- Regla: Si fecha de aviso > SYSDATE se rechaza con 'La Fecha de Aviso no Puede ser Mayor a la Fecha Actual'.
- Mensaje: La Fecha de Aviso no Puede ser  Mayor a la Fecha Actual
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2412-L2428)
- Nota del clasificador: Hallazgo: la forma usa 'E' con FALSE y no bloquea; decisión pendiente de la persona si se replica (aviso) o se corrige (bloqueo).

### RN-NEW-20 (adaptada, integracion, F4)
- Descripción: Al validar la fecha de aviso, si el estado del formulario no es QUERY se invoca VERIFICAR_SIN_ANTERIOR con la solicitud y la fecha de mora.
- Regla: Al registrar (siempre alta, nunca modo consulta) se ejecuta la verificación VERIFICAR_SIN_ANTERIOR con solicitud y fecha de mora.
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2412-L2428)
- Nota del clasificador: Depende de SYSTEM.FORM_STATUS.

### RN-NEW-21 (adaptada, estado, F4)
- Descripción: Al pasar de DRV_FCHA_AVISO, si existe un siniestro de la solicitud en estado objetado ('09') con pago objetado ('03'), se informa la fecha de aviso máxima. Mensaje 'I', no bloquea.
- Regla: Si existe aviso de la solicitud con estado '09' y pago '03', el resultado incluye advertencia con la fecha de aviso máxima; continúa.
- Mensaje: Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso  <fecha>
- Tablas: AVSOS_SNSTROS
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Mensaje informativo 'I'.

### RN-NEW-25 (directa, calculo, F4)
- Descripción: Al validar SNA_FCHA_AVSO, si SNA_NMRO_PLZA es nulo se toman póliza, clase y ramo de SLCTDES_ESTDIOS por la solicitud y se copian a DVA_*; sin fila se informa que la solicitud no existe (tipo 'E', FALSE, no bloquea).
- Regla: IF :SNA_NMRO_PLZA IS NULL THEN SELECT SES_NMRO_PLZA, SES_CLSE_PLZA, SES_RAM_CDGO INTO :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO FROM SLCTDES_ESTDIOS WHERE SES_NMRO = :DVA_NMRO_SLCTUD; WHEN NO_DATA_FOUND
- Mensaje: La solicitud digitada no existe.
- Tablas: SLCTDES_ESTDIOS
- Origen: WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO) (fmt:L4578-L4614)
- Nota del clasificador: Si falta póliza se toma de SLCTDES_ESTDIOS; sin fila la solicitud no existe (mensaje 'E' con FALSE: hallazgo de no bloqueo, decisión de la persona).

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

### RN-NEW-30 (adaptada, calculo, F4)
- Descripción: PRE-TEXT-ITEM de DVA_FCHA_MRA guarda el valor previo de la fecha de mora en ANT_FCHA_MRA, usado después para detectar cambio de fecha.
- Regla: La fecha de mora anterior (ANT_FCHA_MRA) es la almacenada en DDAS_VGNTES_ARRNDMNTOS antes de la modificación; se usa para detectar cambio de fecha.
- Mensaje: -
- Tablas: -
- Origen: PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2662-L2664)
- Nota del clasificador: Estado de pantalla pasa a valor leído de BD.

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

### RN-268 (adaptada, estado, F4)
- Descripción: Al actualizar DVA con la fecha de mora cambiada se muestra un aviso previo; 'E' con FALSE, no bloquea.
- Regla: Si la mora cambió al actualizar, el resultado incluye advertencia 'VA A ACTUALIZAR LA FECHA DE MORA'.
- Mensaje: VA A ACTUALIZAR LA FECHA DE MORA
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: POST-UPDATE (DVA) (fmt:L2065-L2069)
- Nota del clasificador: Mensaje 'E' con FALSE: advertencia.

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

### RN-032 (directa, validacion_campo, F5)
- Descripción: No se crea un aviso cuando el valor avisado y el constituido son ambos cero.
- Regla: :SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO = 0
- Mensaje: No Puede Crear un Siniestro con Valores en Cero
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: No se crea aviso con valor avisado y constituido ambos en cero.

### RN-038 (directa, estado, F5)
- Descripción: Un aviso SNA no se borra si tiene amparos hijos (AMS_CDGO_AMPRO con valor).
- Regla: :AMS.AMS_CDGO_AMPRO IS NOT NULL
- Mensaje: Debe Borrar Primero los Amparos 
- Tablas: AMPROS_SNSTROS
- Origen: ON-CHECK-DELETE-MASTER (SNA) (fmt:L3785-L3789)
- Nota del clasificador: El aviso no se borra con amparos hijos.

### RN-039 (directa, estado, F5)
- Descripción: Un amparo AMS no se borra si tiene conceptos hijos (VSN_CNCPTO_VLOR con valor).
- Regla: :VSN.VSN_CNCPTO_VLOR IS NOT NULL
- Mensaje: Debe Borrar Primero los Conceptos 
- Tablas: VLRES_SNSTROS
- Origen: ON-CHECK-DELETE-MASTER (AMS) (fmt:L5531-L5535)
- Nota del clasificador: El amparo no se borra con conceptos hijos.

### RN-040 (directa, estado, F5)
- Descripción: La deuda DVA no se borra si hay aviso. El trigger evalúa :SNA.SNA_CAUSA_SNSTRO (no un ítem de amparos) y el mensaje habla de amparos.
- Regla: :SNA.SNA_CAUSA_SNSTRO IS NOT NULL
- Mensaje: Debe Borrar Primero los Amparos 
- Tablas: AVSOS_SNSTROS
- Origen: ON-CHECK-DELETE-MASTER (DVA) (fmt:L2090-L2093)
- Nota del clasificador: H: evalúa SNA_CAUSA_SNSTRO y el mensaje habla de amparos (la deuda con aviso no se borra); decisión pendiente de la persona.

### RN-042-A (directa, estado, F5)
- Descripción: Al borrar un registro SNA (tecla de borrado) se verifica la integridad referencial con CGRI$CHK_AVSOS_SNSTROS(TRUE, siniestro, ramo); luego se suma y se hace delete_record.
- Regla: CGRI$CHK_AVSOS_SNSTROS(TRUE,:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO)
- Mensaje: -
- Tablas: AJSTES_SNSTROS
- Origen: KEY-DELREC (SNA) (fmt:L4112-L4168)
- Nota del clasificador: Integridad referencial del aviso antes de borrar (hijos AJSTES_SNSTROS y demás).

### RN-042-B (directa, estado, F5)
- Descripción: Al borrar una deuda DVA se verifica CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(TRUE, solicitud, fecha de mora) antes de delete_record.
- Regla: CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(TRUE,:DVA.DVA_NMRO_SLCTUD,:DVA.DVA_FCHA_MRA)
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: KEY-DELREC (DVA) (fmt:L2122-L2150)
- Nota del clasificador: Integridad referencial de la deuda antes de borrar (ver R-G2-026: la forma no permite borrar deudas).

### RN-042-C (directa, seguridad, F5)
- Descripción: El bloque DVA tiene Delete Allowed = No, por lo que no se permite borrar deudas por pantalla.
- Regla: Propiedad de bloque DVA: Delete Allowed = No
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: Propiedades de bloque DVA (doc:L2098-L2631)
- Nota del clasificador: El bloque DVA tiene Delete Allowed=No: la API no expone borrado de deudas. Confianza media.

### RN-250 (adaptada, estado, F5)
- Descripción: ORA-02291 con la constraint SNA_RMO_FK: el ramo del aviso no existe.
- Regla: Validar que el ramo del aviso exista; si no, rechazar con 'Este Ramo no Existe' (en la forma lo detecta ORA-02291 SNA_RMO_FK).
- Mensaje: Este Ramo no Existe
- Tablas: AVSOS_SNSTROS
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de error de base de datos a mensaje.

### RN-252-A (adaptada, estado, F5)
- Descripción: ORA-02292 (hijo encontrado, err_code 40510) con SAL_SNA_FK: no se borra el aviso si hay siniestros Altra.
- Regla: No se anula/borra el aviso si existen siniestros Altra (SAL_SNA_FK); devolver 'No puede Borrar Avisos Siniestros mientras existan Siniestros Altra'.
- Mensaje: No puede Borrar Avisos Siniestros mientras existan
Siniestros Altra 
- Tablas: SNSTROS_ALTRA
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de ORA-02292 a mensaje.

### RN-252-B (adaptada, estado, F5)
- Descripción: ORA-02292 con PES_SNA_FK: no se borra el aviso si hay pagos efectuados.
- Regla: No se borra el aviso si existen pagos efectuados (PES_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Pagos Efectuados Siniestros'.
- Mensaje: No puede Borrar Avisos Siniestros mientras existan
Pagos Efectuados Siniestros 
- Tablas: PGOS_EFCTDOS_SNSTROS
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de ORA-02292 a mensaje.

### RN-252-C (adaptada, estado, F5)
- Descripción: ORA-02292 con OBS_SNA_FK: no se borra el aviso si hay objeciones.
- Regla: No se borra el aviso si existen objeciones (OBS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Objeciones Siniestros'.
- Mensaje: No puede Borrar Avisos Siniestros mientras existan
Objeciones Siniestros 
- Tablas: OBJCNES_SNSTROS
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de ORA-02292 a mensaje.

### RN-252-D (adaptada, estado, F5)
- Descripción: ORA-02292 con LQS_SNA_FK: no se borra el aviso si hay liquidaciones.
- Regla: No se borra el aviso si existen liquidaciones (LQS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Liquidaciones Siniestros'.
- Mensaje: No puede Borrar Avisos Siniestros mientras existan
Liquidaciones Siniestros 
- Tablas: LQDCNES_SNSTROS
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de ORA-02292 a mensaje.

### RN-252-E (adaptada, estado, F5)
- Descripción: ORA-02292 con CND_SNA_FK: no se borra el aviso si hay contratos por devolver.
- Regla: No se borra el aviso si existen contratos por devolver (CND_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Contratos por Devolver'.
- Mensaje: No puede Borrar Avisos Siniestros mientras existan
Contratos por Devolver 
- Tablas: CNTRTOS_DVLVER
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de ORA-02292 a mensaje.

### RN-252-F (adaptada, estado, F5)
- Descripción: ORA-02292 con AMS_SNA_FK: no se borra el aviso si hay amparos.
- Regla: No se borra el aviso si existen amparos (AMS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Amparos Siniestros'.
- Mensaje: No puede Borrar Avisos Siniestros mientras existan
Amparos Siniestros 
- Tablas: AMPROS_SNSTROS
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de ORA-02292 a mensaje; coincide en efecto con R-G2-018.

### RN-252-G (adaptada, estado, F5)
- Descripción: ORA-02292 con AJS_SNA_FK: no se borra el aviso si hay ajustes.
- Regla: No se borra el aviso si existen ajustes (AJS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Ajustes Siniestros'.
- Mensaje: No puede Borrar Avisos Siniestros mientras existan
Ajustes Siniestros 
- Tablas: AJSTES_SNSTROS
- Origen: ON-ERROR (SNA) (fmt:L3793-L3888)
- Nota del clasificador: Mapeo de ORA-02292 a mensaje.

### RN-254-A (adaptada, estado, F5)
- Descripción: ORA-00001 con SNA_PK: aviso duplicado para el mismo siniestro y ramo.
- Regla: Si ya existe aviso para el mismo siniestro y ramo (SNA_PK), rechazar con 'Existe un Registro para el mismo Siniestro y Ramo'.
- Mensaje: Existe un Registro para el mismo Siniestro y Ramo
- Tablas: AVSOS_SNSTROS
- Origen: CGTE$CHECK_CONSTRAINT_VIO (fmt:L9479-L9524)
- Nota del clasificador: Mapeo de ORA-00001 a mensaje.

### RN-254-B (adaptada, estado, F5)
- Descripción: ORA-00001 con AMS_PK: amparo duplicado (el bloque de AMS lo atiende la llamada de F9).
- Regla: Si ya existe el amparo para el mismo siniestro (AMS_PK), rechazar con 'Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro'.
- Mensaje: Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro
- Tablas: AMPROS_SNSTROS
- Origen: CGTE$CHECK_CONSTRAINT_VIO (fmt:L9479-L9524)
- Nota del clasificador: Mapeo de ORA-00001 a mensaje (bloque AMS, F9).

### RN-254-C (adaptada, estado, F5)
- Descripción: ORA-00001 con VSN_PK: además de mostrar el mensaje, pone :V_ERROR := 'S'. Antes de clasificar, la rutina deja :V_ERROR := 'N'.
- Regla: Si ya existe el valor del concepto para el amparo, ramo y siniestro (VSN_PK), rechazar con 'Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto'; V_ERROR='S' pasa a código de resultado.
- Mensaje: Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto
- Tablas: VLRES_SNSTROS
- Origen: CGTE$CHECK_CONSTRAINT_VIO (fmt:L9479-L9524)
- Nota del clasificador: Mapeo de ORA-00001; V_ERROR es estado de pantalla.

### RN-256-A (adaptada, estado, F5)
- Descripción: ORA-00001 con una llave primaria distinta de las cuatro conocidas, o ORA-02290 (check): se muestra el texto del servidor con message(). La función retorna TRUE.
- Regla: Violación de PK no conocida o de check (ORA-02290) devuelve error con código de resultado; el texto del servidor solo se registra internamente.
- Mensaje: message(P_SERVER_MSG) (texto del servidor)
- Tablas: -
- Origen: CGTE$CHECK_CONSTRAINT_VIO (fmt:L9479-L9524)
- Nota del clasificador: En la forma se muestra el texto del servidor al usuario (fuga de información).

### RN-256-B (adaptada, estado, F5)
- Descripción: Errores definidos por el usuario ORA-20000 a ORA-20999: se muestra 'Error: ' más el primer error del servidor y la función retorna TRUE.
- Regla: Errores ORA-20000..20999 de las rutinas invocadas se propagan como error de negocio con su primer mensaje.
- Mensaje: Error: ||CGTE$STRIP_FIRST_ERROR(P_SERVER_MSG)
- Tablas: -
- Origen: CGTE$CHECK_CONSTRAINT_VIO (fmt:L9479-L9524)
- Nota del clasificador: Errores definidos por el usuario.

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

### RN-236 (adaptada, validacion_campo, F6)
- Descripción: Si GLOBAL.DIRECCION = 'S' (solicitud sin seguro y estudiada), la dirección del inmueble de DRC es obligatoria.
- Regla: Si la solicitud no tiene seguro y está estudiada (hoy GLOBAL.DIRECCION='S'), la dirección del inmueble es parámetro obligatorio; si falta, rechazar con 'La dirección del inmueble no ha sido ingresada.'.
- Mensaje: La dirección del inmueble no ha sido ingresada.
- Tablas: DIRECCIONES
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: GLOBAL.DIRECCION pasa a condición calculada por el paquete.

### RN-069 (directa, precondicion, F8)
- Descripción: Los amparos 02, 03, 04 y 05 exigen inmueble desocupado. Además, al validarlos GLOBAL.ADICIONALES pasa a 'S'. Después se llama PR_TIPO_DE_PRIMA.
- Regla: :AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL
- Mensaje: El Inmueble debe estar Desocupado para Recibir este Amparo
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) (fmt:L5821-L5845)
- Nota del clasificador: Amparos '02' a '05' exigen inmueble desocupado (DVA_FCHA_DSCPCION no nula). Cubre también R-G3-005.

### RN-081 (directa, validacion_campo, F9)
- Descripción: Al validar AMS_CDGO_AMPRO, si la descripcion del amparo (DSP_APR_DSCRPCION) no fue traida por la LOV, se valida que el amparo exista invocando CGFK$CHK_AMS_AMS_APR_FK; NO_DATA_FOUND levanta error. Otras excepciones van a CGTE$OTHER_EXCEPTIONS.
- Regla: IF :AMS.DSP_APR_DSCRPCION IS NULL THEN CGFK$CHK_AMS_AMS_APR_FK(TRUE); EXCEPTION WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: EL Codigo de Amparo no Existe
- Tablas: AMPROS_PRDCTO
- Origen: WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) (fmt:L5821-L5845)
- Nota del clasificador: El código de amparo debe existir en AMPROS_PRDCTO; si no, error.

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

### RN-082 (adaptada, estado, F9)
- Descripción: Los amparos adicionales '02','03','04','05' marcan GLOBAL.ADICIONALES := 'S' (cambia el modo de calculo de fechas y evita la carga automatica de riesgos). GLOBAL.ADICIONALES solo vuelve a 'N' en WHEN-NEW-FORM-INSTANCE, por lo que se mantiene el resto de la sesion.
- Regla: Un amparo es adicional si su código está en '02'..'05'; el paquete lo deduce del amparo recibido (no existe GLOBAL.ADICIONALES) y omite la carga automática de riesgos.
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) (fmt:L5821-L5845)
- Nota del clasificador: GLOBAL.ADICIONALES pasa a valor calculado.

### RN-107-A (adaptada, integracion, F9)
- Descripción: Al borrar un amparo (ORA-02292 con codigo de forma 40510) la FK VSN_AMS_FK impide el borrado si existen valores siniestros hijos. Mensaje con raise TRUE.
- Regla: No se borra el amparo si existen valores de siniestro (VSN_AMS_FK); mensaje 'No Puede borrar Amparos Siniestros mientras existan Valores Siniestros'.
- Mensaje: No Puede borrar Amparos Siniestros mientras existan Valores Siniestros
- Tablas: VLRES_SNSTROS, AMPROS_SNSTROS
- Origen: ON-ERROR (AMS) (fmt:L5554-L5639)
- Nota del clasificador: Mapeo de ORA-02292; coincide en efecto con R-G2-019.

### RN-107-B (adaptada, integracion, F9)
- Descripción: Al borrar un amparo (ORA-02292, codigo 40510) la FK VPE_AMS_FK impide el borrado si existen valores pagos efectuados. El mensaje conserva un espacio final.
- Regla: No se borra el amparo si existen valores pagos efectuados (VPE_AMS_FK).
- Mensaje: No Puede borrar Amparos Siniestros mientras existan Valores Pagos Efectuados 
- Tablas: VLRES_PGO_EFCTDOS, AMPROS_SNSTROS
- Origen: ON-ERROR (AMS) (fmt:L5554-L5639)
- Nota del clasificador: Mapeo de ORA-02292.

### RN-107-C (adaptada, integracion, F9)
- Descripción: Al borrar un amparo (ORA-02292, codigo 40510) la FK VLD_AMS_FK impide el borrado si existen valores deudas. El mensaje conserva un espacio final.
- Regla: No se borra el amparo si existen valores deudas (VLD_AMS_FK).
- Mensaje: No Puede borrar Amparos Siniestros mientras existan Valores Deudas 
- Tablas: VLRES_DDAS, AMPROS_SNSTROS
- Origen: ON-ERROR (AMS) (fmt:L5554-L5639)
- Nota del clasificador: Mapeo de ORA-02292.

### RN-107-D (adaptada, integracion, F9)
- Descripción: Al borrar un amparo (ORA-02292, codigo 40510) la FK VAJ_AMS_FK impide el borrado si existen valores ajustados. El mensaje conserva un espacio final.
- Regla: No se borra el amparo si existen valores ajustados (VAJ_AMS_FK).
- Mensaje: No Puede borrar Amparos Siniestros mientras existan Valores Ajustados 
- Tablas: VLRES_AJSTDOS, AMPROS_SNSTROS
- Origen: ON-ERROR (AMS) (fmt:L5554-L5639)
- Nota del clasificador: Mapeo de ORA-02292.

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

### RN-134 (directa, validacion_campo, F10)
- Descripción: Se busca la fecha de aumento del valor asegurado en RSGOS_VGNTES_AMPRO del amparo '01' (RVA_FCHA_DSDE_ACTUAL). Cualquier error (incluido no encontrarla o varias filas) se informa y aborta.
- Regla: SELECT RVA_FCHA_DSDE_ACTUAL INTO FCHA_SIGUIENTE FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_PLZA = ... AND RVA_CDGO_AMPRO = '01'; EXCEPTION WHEN OTHERS
- Mensaje: Error buscando la fecha de aumento del riesgo
- Tablas: RSGOS_VGNTES_AMPRO
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12483-L12495)
- Nota del clasificador: Fecha de aumento desde RSGOS_VGNTES_AMPRO del amparo '01'; cualquier error aborta. Amparo '01' configurable.

### RN-078-A (adaptada, precondicion, F12)
- Descripción: Para registrar manualmente el valor de recuperacion (cambio de DVA_VLOR_DSFSE en registro CHANGED) el siniestro debe tener valor avisado del amparo basico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01', ramo del aviso). Si no existe, informa (no bloquea) y revierte DVA_DIAS_DSFSE al valor previo.
- Regla: Para registrar manualmente el valor de recuperación debe existir valor avisado del amparo básico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01'); si no, rechazar con 'El Siniestro No Tiene el Valor Avisado para el Amparo Basico' y conservar los días previos.
- Mensaje: El Siniestro No Tiene el Valor Avisado para el Amparo Basico
- Tablas: RSGOS_VGNTES_AVLOR
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) (fmt:L2853-L2926)
- Nota del clasificador: La forma informa y revierte DVA_DIAS_DSFSE sin bloquear; decisión de la persona entre aviso y bloqueo.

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

### RN-NEW-88 (adaptada, integracion, F11)
- Descripción: Despues de las restricciones de tipo de poliza, el WHEN-VALIDATE-ITEM de VSN_CNCPTO_VLOR describe el concepto (PR_DESCRIBE_CONCEPTO). Si GLOBAL.GENERA = 'N' (captura manual) ejecuta ademas PR_BUSCA_CONCEPTO_SNSTRO y PR_VALIDA_CONCEPTO (el detalle esta en F10/F13). Con GENERA = 'S' (carga automatica) se omiten. KEY-NEXT-ITEM tambien llama PR_DESCRIBE_CONCEPTO y next_item. Cualquier error no controlado: mensaje con prefijo y aborta.
- Regla: En captura manual de conceptos se describe el concepto y se ejecutan PR_BUSCA_CONCEPTO_SNSTRO y PR_VALIDA_CONCEPTO; en la carga automática se omiten.
- Mensaje: Error en vsn_cncpto_vlor  ‖SQLERRM
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) | KEY-NEXT-ITEM (VSN.VSN_CNCPTO_VLOR) (fmt:L7175-L7230, fmt:L7169-L7171)
- Nota del clasificador: Depende de GLOBAL.GENERA (pantalla); pasa a parámetro de modo.

### RN-NEW-90 (adaptada, validacion_campo, F11)
- Descripción: La LOV CGFK$VSN_CNCPTO_VLOR lista los conceptos permitidos por ramo y amparo (VLRES_AMPRO_PRDCTO con VLRES_PRDCTO), excluye el concepto igual a su concepto base (vpr_cdgo <> vpr_vlor_base) y filtra por estado de cuenta: con TOOLBAR.RETIRADA = 'S' lista todos y en otro caso solo los 'R'. El concepto no se puede cambiar una vez creado (Update Allowed = No). En el fuente aparece vpr_vlor_base en el WHERE y vpr_vlor_bse en el SELECT (H-13).
- Regla: El concepto debe estar permitido para el ramo y amparo (VLRES_AMPRO_PRDCTO), distinto de su concepto base; si la solicitud no está retirada solo se aceptan conceptos con VPR_ESTDO_CNTA 'R'.
- Mensaje: -
- Tablas: VLRES_AMPRO_PRDCTO, VLRES_PRDCTO
- Origen: LOV CGFK$VSN_CNCPTO_VLOR (fmt:L15415)
- Nota del clasificador: Nace de la LOV; H-13: WHERE usa vpr_vlor_base y SELECT vpr_vlor_bse. Confianza media.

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

### RN-NEW-22 (directa, calculo, F4)
- Descripción: Fecha de pago y período (pagos anticipados, GGM 13/03/2012): SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(póliza, clase, ramo, OUT PRDO) y SNA_PRDO := PRDO. Una excepción de la función se informa y aborta (tipo 'e', raise TRUE). La versión anterior FU_BUSCAR_FCHA_PGO está comentada.
- Regla: :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); :SNA_PRDO := PRDO; EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(...,'e',true)
- Mensaje: Error en la  consulta de la fecha de pago.<sqlerrm>
- Tablas: -
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Fecha de pago y período con FUN_FCHA_PAGO (pagos anticipados); error aborta. Misma función que R-G1-015.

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

### RN-030 (directa, calculo, F4)
- Descripción: Si SNA_FCHA_PGO queda nula tras FUN_FCHA_PAGO se limpian DRV_FCHA_AVISO, DVA_FCHA_MRA, SNA_FCHA_PGO y SNA_PRDO y se aborta (raise TRUE). El texto del mensaje concatena SQLERRM.
- Regla: IF :SNA_FCHA_PGO IS NULL THEN :DRV_FCHA_AVISO := NULL; :DVA_FCHA_MRA := NULL; :SNA_FCHA_PGO := NULL; :SNA_PRDO := NULL; MOSTRAR_MENSAJE(...,'E',TRUE)
- Mensaje: Error en la  consulta de la fecha de pago.<sqlerrm>
- Tablas: -
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Fecha de pago nula tras FUN_FCHA_PAGO rechaza.

### RN-NEW-26 (adaptada, integracion, F4)
- Descripción: En fila nueva (RECORD_STATUS = 'INSERT') y GLOBAL.YA_GENERO = 'N', KEY-NEXT-ITEM de DRV_FCHA_AVISO invoca PR_BUSCAR_RSGOS_VGNTES (F10) y avanza. En otro caso solo avanza (NEXT_ITEM). El trigger contiene un segundo bloque BEGIN..END casi idéntico que repite el cálculo de fechas, FUN_FCHA_PAGO y PR_BUSCAR_RSGOS_VGNTES (ejecución doble por tecla, sin repetir las validaciones de objetado, póliza provisoria/anulada ni póliza individual).
- Regla: Al registrar un aviso nuevo, el paquete ejecuta una sola vez la carga automática de riesgos vigentes (PR_BUSCAR_RSGOS_VGNTES, F10).
- Mensaje: -
- Tablas: RSGOS_VGNTES
- Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) (fmt:L2432-L2626)
- Nota del clasificador: Depende de RECORD_STATUS y YA_GENERO. Hallazgo: el trigger contiene un segundo bloque casi idéntico (ejecución doble); decisión de la persona.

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

### RN-NEW-31 (adaptada, integracion, F4)
- Descripción: En fila nueva (RECORD_STATUS = 'INSERT') y YA_GENERO = 'N', al salir de la fecha de mora se ejecuta PR_BUSCAR_RSGOS_VGNTES con GLOBAL.SUMAR = 'N' (restaurado a 'S') y GLOBAL.CAMBIO_FECHA := 'N'.
- Regla: Al registrar un aviso nuevo, tras validar la fecha de mora se ejecuta la carga automática de riesgos sin sumar (SUMAR='N').
- Mensaje: -
- Tablas: RSGOS_VGNTES
- Origen: KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2685-L2755)
- Nota del clasificador: Depende de globals SUMAR, CAMBIO_FECHA, YA_GENERO.

### RN-NEW-32 (adaptada, integracion, F4)
- Descripción: En registro existente, si la fecha de mora cambió (ANT_FCHA_MRA != DVA_FCHA_MRA) se marca GLOBAL.CAMBIO_FECHA := 'S' y se ejecuta PR_BUSCAR_RSGOS_VGNTES_DIF_MRA con SUMAR = 'N' (restaurado a 'S').
- Regla: Si la fecha de mora recibida difiere de la almacenada, ejecutar PR_BUSCAR_RSGOS_VGNTES_DIF_MRA sin sumar.
- Mensaje: -
- Tablas: RSGOS_VGNTES
- Origen: KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) (fmt:L2685-L2755)
- Nota del clasificador: CAMBIO_FECHA y ANT_FCHA_MRA pasan a comparación con BD.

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

### RN-110 (adaptada, precondicion, F10)
- Descripción: La carga automática de riesgos, amparo básico y conceptos de PR_BUSCAR_RSGOS_VGNTES solo se ejecuta si no hay amparos adicionales ('02'-'05') en curso. Con GLOBAL.ADICIONALES = 'S' no se carga nada (el IF abarca toda la carga, no la llamada final a UP_VLDAR_RGSTRO_SNSTRO).
- Regla: La carga automática de riesgos, amparo básico y conceptos solo se ejecuta si el amparo recibido no es adicional ('02'..'05'); con amparo adicional no se carga nada.
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10233)
- Nota del clasificador: Depende de GLOBAL.ADICIONALES.

### RN-NEW-62 (adaptada, estado, F10)
- Descripción: Al iniciar la carga automática se inicializan las banderas y acumulados del aviso: RETIRADA = 'S', GLOBAL.GENERA = 'S' (omite validaciones de VSN_CNCPTO_VLOR y DRV_VLOR_AVSDO), GLOBAL.YA_GENERO = 'S', AMBOS = 'N' y los acumulados SUM_SNA_VLOR_AVSDO / SUM_SNA_VLOR_CNSTTDO en 0.
- Regla: La carga automática se ejecuta en modo generación: sin validar VSN_CNCPTO_VLOR ni valor avisado, tratando la solicitud como retirada y con los acumulados de sumarios de la deuda en cero.
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10227-L10232)
- Nota del clasificador: Banderas RETIRADA, GENERA, YA_GENERO y AMBOS son estado de pantalla.

### RN-111 (directa, calculo, F10)
- Descripción: Si existe riesgo vigente y la fecha de mora es mayor o igual al inicio de la vigencia actual, el amparo básico y los conceptos se cargan desde el riesgo vigente por GLOBAL.PERIODOS períodos (por defecto 2).
- Regla: IF trunc(:DVA.DVA_FCHA_MRA) >= trunc(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN RIESGO_PERIODO_ACTUAL(:GLOBAL.PERIODOS, :DVA_FCHA_MRA, ENCONTRO)
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10237-L10238)
- Nota del clasificador: Con riesgo vigente y mora >= inicio de vigencia actual, amparo básico y conceptos se cargan desde el riesgo vigente por GLOBAL.PERIODOS períodos (2 por defecto, parámetro configurable).

### RN-112 (directa, calculo, F10)
- Descripción: Si el riesgo vigente no tiene amparo básico a la fecha de mora (ENCONTRO = 'NO'), se marca el aviso como aumento (SNA_DSCRPCION_ESTDO = 'A') y se calcula el primer día del mes siguiente a la mora (mora + 31 días, menos el día del mes, más 1). Si hay riesgo de recibos a la fecha de mora, el siniestro se parte en GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente más 1 período de recibos desde la mora, y AMBOS = 'S'. Si no hay recibo, no se carga nada adicional.
- Regla: IF ENCONTRO = 'NO' THEN :SNA.SNA_DSCRPCION_ESTDO := 'A'; FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31; DIAS := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE,'dd')); FCHA_SIGUIENTE := FCHA_SIGUIENTE - DIAS + 1; IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO); RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA); AMBOS := 'S'
- Mensaje: -
- Tablas: RSGOS_VGNTES_AMPRO, RSGOS_RCBOS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10239-L10257)
- Nota del clasificador: Sin amparo básico vigente a la mora: marca aviso 'A' (aumento), calcula primer día del mes siguiente y, si hay recibo, parte el siniestro (GLOBAL.PERIODOS-1 vigente + 1 recibo, AMBOS='S').

### RN-113-A (directa, calculo, F10)
- Descripción: Mora anterior a la vigencia actual, con riesgo de recibos a la fecha de mora y primer día del mes siguiente dentro del riesgo vigente: modo mixto. Se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente, 1 período de recibos desde la mora, AMBOS = 'S' y SNA_DSCRPCION_ESTDO = 'A'.
- Regla: IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO); RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA); AMBOS := 'S'; :SNA.SNA_DSCRPCION_ESTDO := 'A'
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10261-L10275)
- Nota del clasificador: Modo mixto: mora anterior a la vigencia, recibo a la mora y mes siguiente dentro del vigente.

### RN-113-B (directa, calculo, F10)
- Descripción: Mora anterior a la vigencia actual, con recibo a la fecha de mora y el mes siguiente fuera del riesgo vigente: todos los GLOBAL.PERIODOS períodos se toman de recibos desde la mora.
- Regla: ELSE RIESGO_PERIODO_ANTERIOR(:GLOBAL.PERIODOS,:DVA_FCHA_MRA)
- Mensaje: -
- Tablas: RSGOS_RCBOS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10276-L10278)
- Nota del clasificador: Mora anterior a la vigencia, recibo a la mora y mes siguiente fuera del vigente: todos los períodos desde recibos.

### RN-114 (directa, calculo, F10)
- Descripción: Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el primer día del mes siguiente dentro del riesgo vigente: se interpreta como retiro. Se fija GLOBAL.CAMBIO_FECHA = 'N' y GLOBAL.RETIRO = 'S' y solo se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente (no se carga el mes de la mora). Hallazgo: el período reducido no incluye el mes de la mora.
- Regla: ELSE CLOSE C_SRSGOS_RCBOS; IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN :GLOBAL.CAMBIO_FECHA := 'N'; :GLOBAL.RETIRO := 'S'; NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO)
- Mensaje: -
- Tablas: RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, RSGOS_RCBOS
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10279-L10285)
- Nota del clasificador: H: en el retiro interpretado se cargan PERIODOS-1 períodos y no se incluye el mes de la mora; decisión pendiente de la persona. GLOBAL.CAMBIO_FECHA/RETIRO pasan a valores calculados.

### RN-NEW-63 (directa, calculo, F10)
- Descripción: Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el mes siguiente tampoco en el riesgo vigente: se busca recibo a la fecha del mes siguiente (FCHA_SIGUIENTE) y, si existe, se cargan GLOBAL.PERIODOS - 1 períodos de recibos desde esa fecha (no se carga el mes de la mora).
- Regla: ELSE OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ANTERIOR(NUM_PERIODOS,FCHA_SIGUIENTE)
- Mensaje: -
- Tablas: RSGOS_RCBOS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10286-L10291)
- Nota del clasificador: Sin recibo a la mora ni mes siguiente en el vigente: busca recibo del mes siguiente y carga PERIODOS-1 desde recibos.

### RN-NEW-64 (directa, estado, F10)
- Descripción: Si ni la mora ni el mes siguiente están en riesgos vigentes o recibos, se toman póliza, clase y ramo del riesgo vigente (RVI_*) y se invoca BUSCA_ESTUDIO para verificar que la solicitud haya sido estudiada. El cursor C_SRSGOS_RCBOS abierto con FCHA_SIGUIENTE no se cierra.
- Regla: ELSE :DVA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA; :DVA_CLSE_PLZA := P_RSGOS_VGNTES.RVI_CLSE_PLZA; :DVA.DVA_RAM_CDGO := P_RSGOS_VGNTES.RVI_RAM_CDGO; BUSCA_ESTUDIO
- Mensaje: -
- Tablas: RSGOS_RCBOS, SLCTDES_ESTDIOS, ARRNDTRIOS
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10292-L10297)
- Nota del clasificador: Ni mora ni mes siguiente en vigentes/recibos: toma póliza del riesgo vigente y verifica estudio con BUSCA_ESTUDIO; cursor sin cerrar.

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

### RN-117-A (adaptada, calculo, F10)
- Descripción: En el retiro, el número de períodos se calcula con TRAER_PERIODOS(FECHA_RETIRO). Se fijan GLOBAL.CAMBIO_FECHA = 'N' y GLOBAL.RETIRO = 'S'. Si NUM_PERIODOS = 1 se cargan los conceptos desde recibos con ese número de períodos a la fecha de mora (RIESGO_PERIODO_ANTERIOR). Nota: TRAER_PERIODOS no asigna el parámetro de salida V_PRDO (H-11).
- Regla: En el retiro, períodos = TRAER_PERIODOS(fecha retiro); el paquete fija internamente CAMBIO_FECHA='N' y RETIRO='S'. Si períodos = 1 se cargan los conceptos desde recibos a la fecha de mora.
- Mensaje: -
- Tablas: RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10331-L10338)
- Nota del clasificador: DA-11 y DA-17 (H-11): los períodos usan el cálculo explícito de R-G4-059, que ahora devuelve también el período contable V_PRDO.

### RN-117-B (adaptada, calculo, F10)
- Descripción: Retiro con más de un período: los conceptos pasan a recuperación (RETIRADA = 'R', PERIODOS = 2, RIESGO_PERIODO_ANTERIOR_R) y se recorren los registros VSN. En cada uno VSN_PRDOS = 2 y VALOR_DESFASE = (VSN_VLOR_CNSTTDO / NUM_PERIODOS) * PERIODOS. Para el concepto '01' se asigna DVA_VLOR_DSFSE = (VSN_VLOR_CNSTTDO / PERIODOS) * PERIODOS, DVA_DIAS_DSFSE = PERIODOS * 30 y GLOBAL.INSERTAR_RECUPERACION = 'S'. VALOR_DESFASE se suma a AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO.
- Regla: Retiro con más de un período: conceptos en recuperación (RETIRADA='R', PERIODOS=2), VSN_PRDOS=2, VALOR_DESFASE=(constituido/NUM_PERIODOS)*PERIODOS; para concepto '01' DVA_VLOR_DSFSE y DVA_DIAS_DSFSE=PERIODOS*30 y activa la recuperación; VALOR_DESFASE se suma a avisado de amparo, aviso y sumario.
- Mensaje: -
- Tablas: RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10339-L10359)
- Nota del clasificador: Banderas de pantalla (RETIRADA, INSERTAR_RECUPERACION) pasan a valores calculados.

### RN-119 (directa, calculo, F10)
- Descripción: Si la fecha de mora es menor al inicio del primer período calculado (DRV_FCHA_DSDE1) y no es modo mixto, la mora se ajusta al inicio del período. El IF queda dentro de IF GLOBAL.ADICIONALES = 'N'.
- Regla: IF :DVA_FCHA_MRA < :VSN.DRV_FCHA_DSDE1 AND AMBOS = 'N' THEN :DVA_FCHA_MRA := :VSN.DRV_FCHA_DSDE1
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10367-L10369)
- Nota del clasificador: Si la mora es anterior a DRV_FCHA_DSDE1 y no es modo mixto, la mora se ajusta al inicio del período.

### RN-NEW-66 (directa, integracion, F10)
- Descripción: Al terminar la carga, si IBUSCA_POLIZA devolvió resultado (V_RESUL), se invoca UP_VLDAR_RGSTRO_SNSTRO. La llamada está fuera del IF GLOBAL.ADICIONALES = 'N', por lo que también se ejecuta con amparos adicionales.
- Regla: IF V_RESUL THEN UP_VLDAR_RGSTRO_SNSTRO; END IF
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10372-L10374)
- Nota del clasificador: Al terminar la carga, si IBUSCA_POLIZA resolvió se ejecuta UP_VLDAR_RGSTRO_SNSTRO (también con amparos adicionales).

### RN-120-A (directa, calculo, F10)
- Descripción: Cálculo del período 1 de cada concepto cargado desde el riesgo vigente: DRV_FCHA_DSDE1 = fecha desde, DRV_FCHA_HSTA1 = ADD_MONTHS(desde, P_PRDOS) - 1, DRV_DIAS1 = P_PRDOS * 30, DRV_VLOR1 = DRV_VLOR_CNSTTDO. El período 2 queda vacío (DRV_FCHA_DSDE2/HSTA2 = NULL, DRV_DIAS2 = 0, DRV_VLOR2 = 0). El período 2 se llena en las cargas desde recibos (ver RIESGO_PERIODO_ANTERIOR) con los acumulados.
- Regla: :VSN.DRV_FCHA_DSDE1 := FCHA_DSDE; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1; :VSN.DRV_DIAS1 := P_PRDOS *30; :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO; :VSN.DRV_FCHA_DSDE2 := null; :VSN.DRV_FCHA_HSTA2 := null; :VSN.DRV_DIAS2 := 0; :VSN.DRV_VLOR2 := 0
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR
- Origen: RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10209-L10216)
- Nota del clasificador: Período 1 desde el vigente: DSDE1, HSTA1=ADD_MONTHS-1, DIAS1=P_PRDOS*30, VLOR1; período 2 vacío.

### RN-120-B (directa, calculo, F10)
- Descripción: Período 2 y acumulados cuando el concepto ya existe en el registro VSN (carga desde recibos, modo mixto): el valor mensual se promedia ponderando por períodos ((RAV_VLOR*P_PRDOS + DRV_VLOR_*·VSN_PRDOS) / (VSN_PRDOS + P_PRDOS)), VSN_PRDOS se incrementa en P_PRDOS, VSN_VLOR_* se suma RAV_VLOR*P_PRDOS, DRV_FCHA_DSDE2 = FCHA_DSDE, DRV_FCHA_HSTA2 = ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1, DRV_DIAS2 = P_PRDOS*30, DRV_VLOR2 = RAV_VLOR. Si el concepto del registro es otro, se avanza con NEXT_RECORD hasta un registro con VSN_CNCPTO_VLOR nulo y se llena el nuevo concepto allí. Detalle tomado de la documentación; el fuente RIESGO_PERIODO_ANTERIOR está en las líneas indicadas.
- Regla: :VSN.DRV_VLOR_CNSTTDO := (RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS); :VSN_PRDOS := :VSN_PRDOS + P_PRDOS; :VSN.DRV_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO / :VSN_PRDOS; :VSN.DRV_FCHA_DSDE2 := FCHA_DSDE; :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1; :VSN.DRV_DIAS2 := P_PRDOS *30; :VSN.DRV_VLOR2 := RAV_VLOR
- Mensaje: -
- Tablas: RSGOS_RCBOS_AVLOR
- Origen: RIESGO_PERIODO_ANTERIOR (PR_BUSCAR_RSGOS_VGNTES) (fmt:L9787-L9930)
- Nota del clasificador: Período 2 y promedio ponderado desde recibos (modo mixto). Confianza media; detalle tomado de la documentación.

### RN-NEW-67 (directa, calculo, F10)
- Descripción: Amparo básico del riesgo vigente: se lee RSGOS_VGNTES_AMPRO unido a AMPROS_PRDCTO con APR_TPO_AMPRO = 'B' y RVA_FCHA_DSDE_ACTUAL <= fecha de cálculo (con TRUNC). Se carga en memoria el amparo (AMS_CDGO_AMPRO, AMS_RAM_CDGO, DSP_APR_DSCRPCION), y SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO = RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS (más sus copias SVE_* y SUM_*). También se asignan póliza, clase y ramo del riesgo vigente a DVA y SNA. Si no hay amparo básico a esa fecha ENCONTRO = 'NO'.
- Regla: SELECT a.*,b.APR_DSCRPCION FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b WHERE APR_TPO_AMPRO = 'B' AND TRUNC(RVA_FCHA_DSDE_ACTUAL) <= TRUNC(FCHA_DSDE); :SNA.SNA_VLOR_AVSDO := RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS; :AMS_VLOR_CNSTTDO := RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS; ENCONTRO := 'SI' / 'NO'
- Mensaje: -
- Tablas: RSGOS_VGNTES_AMPRO, AMPROS_PRDCTO
- Origen: RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10110-L10123, fmt:L10144-L10183)
- Nota del clasificador: Amparo básico (APR_TPO_AMPRO='B') del riesgo vigente y valores = RVA_VLOR_ASGRDO_FLTNTE*P_PRDOS; sin amparo ENCONTRO='NO'.

### RN-NEW-68 (directa, calculo, F10)
- Descripción: Valores por defecto del aviso y amparo cargados automáticamente desde el riesgo vigente: causa del siniestro SNA_CAUSA_SNSTRO = '01', fecha de aviso SNA_FCHA_AVSO = DRV_FCHA_AVISO y estado del amparo AMS_ESTDO = '02'.
- Regla: :SNA.SNA_CAUSA_SNSTRO := '01'; :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO; :AMS_ESTDO := '02'
- Mensaje: -
- Tablas: -
- Origen: RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10166-L10168)
- Nota del clasificador: Defaults de la carga automática: causa '01', fecha de aviso, estado del amparo '02' (constantes configurables). Coincide con R-G2-006 y R-G3-010.

### RN-NEW-69 (directa, calculo, F10)
- Descripción: Valores por concepto del riesgo vigente: se leen todos los conceptos de RSGOS_VGNTES_AVLOR del amparo básico ordenados por RVL_CNCPTO_VLOR (Mantis 25237, GGM 14/04/2014). Por cada concepto: VSN_PRDOS = P_PRDOS, DRV_ASGRDO = DRV_VLOR_AVSDO = DRV_VLOR_CNSTTDO = RVL_VLOR, VSN_VLOR_AVSDO = DRV_VLOR_AVSDO * VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS.
- Regla: SELECT * FROM RSGOS_VGNTES_AVLOR WHERE RVL_RAM_CDGO = ... AND RVL_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO ORDER BY RVL_CNCPTO_VLOR; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS; :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR
- Origen: RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) (fmt:L10125-L10137, fmt:L10190-L10208)
- Nota del clasificador: Valores por concepto del amparo básico vigente (Mantis 25237), ordenados por concepto.

### RN-NEW-70 (directa, calculo, F10)
- Descripción: Carga desde el riesgo de recibos (RIESGO_PERIODO_ANTERIOR): se toma el amparo básico (APR_TPO_AMPRO = 'B') del recibo y sus valores RSGOS_RCBOS_AVLOR por certificado. En modo mixto los valores del recibo se suman a lo ya cargado del vigente (SNA_VLOR_AVSDO + ...) y SNA_VLOR_CNSTTDO / AMS_VLOR_CNSTTDO acumulan RRA_VLOR_ASGRDO_FLTNTE * P_PRDOS. DRV_ASGRDO se asigna con RAV_VLOR en la primera fila. Los cursores no se cierran. Detalle tomado de la documentación.
- Regla: SELECT a.*,b.APR_DSCRPCION FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b WHERE APR_TPO_AMPRO = 'B' AND RRA_NMRO_CRTFCDO = ...; SELECT * FROM RSGOS_RCBOS_AVLOR WHERE RAV_CDGO_AMPRO = ... AND RAV_NMRO_CRTFCDO = ...
- Mensaje: -
- Tablas: RSGOS_RCBOS_AMPRO, AMPROS_PRDCTO, RSGOS_RCBOS_AVLOR
- Origen: RIESGO_PERIODO_ANTERIOR (PR_BUSCAR_RSGOS_VGNTES) (fmt:L9787-L9930)
- Nota del clasificador: Carga desde riesgo de recibos (amparo básico y valores por certificado); en modo mixto se suman a lo del vigente. Confianza media; cursores sin cerrar.

### RN-NEW-71 (directa, calculo, F10)
- Descripción: Variante de recuperación (RIESGO_PERIODO_ANTERIOR_R): el concepto asignado a VSN_CNCPTO_VLOR es VPR_VLOR_RCPRCION (concepto de recuperación asociado, vía join RSGOS_RCBOS_AVLOR con VLRES_PRDCTO por ramo y VPR_CDGO = RAV_CNCPTO_VLOR). SNA_VLOR_CNSTTDO, AMS_VLOR_CNSTTDO, DRV_VLOR_CNSTTDO y VSN_VLOR_CNSTTDO se fijan en 0; solo se acumula el valor avisado. DRV_ASGRDO no se asigna. Detalle tomado de la documentación.
- Regla: SELECT a.*,b.* FROM RSGOS_RCBOS_AVLOR a, VLRES_PRDCTO b WHERE B.VPR_RAM_CDGO = P_RAV_RAM_CDGO AND A.RAV_CNCPTO_VLOR = B.VPR_CDGO ...; :VSN_CNCPTO_VLOR := VPR_VLOR_RCPRCION; :SNA_VLOR_CNSTTDO := 0; :AMS_VLOR_CNSTTDO := 0; :VSN.DRV_VLOR_CNSTTDO := 0; :VSN.VSN_VLOR_CNSTTDO := 0
- Mensaje: -
- Tablas: RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR, VLRES_PRDCTO, AMPROS_PRDCTO
- Origen: RIESGO_PERIODO_ANTERIOR_R (PR_BUSCAR_RSGOS_VGNTES) (fmt:L9933-L10076)
- Nota del clasificador: Variante de recuperación: concepto = VPR_VLOR_RCPRCION, constituidos en 0, solo avisado. Confianza media.

### RN-NEW-72 (directa, calculo, F10)
- Descripción: PR_VALIDA_CONCEPTO recalcula un solo concepto (VSN_CNCPTO_VLOR) del amparo ya digitado. Con riesgo vigente y mora >= inicio de vigencia, usa el vigente: GLOBAL.PERIODOS períodos si TAP_TPO_TSA = 'M', 1 período en otro caso. No actualiza totales de AMS/SNA y siempre inicia AMS.SVE_VSN_VLOR_CNSTTDO = 0.
- Regla: IF :DVA.DVA_FCHA_MRA >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN IF :AMS.TAP_TPO_TSA = 'M' THEN CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,:GLOBAL.PERIODOS) ELSE CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1)
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_VGNTES_AVLOR
- Origen: PR_VALIDA_CONCEPTO (fmt:L10487-L10499)
- Nota del clasificador: PR_VALIDA_CONCEPTO recalcula un concepto: vigente con GLOBAL.PERIODOS si TAP_TPO_TSA='M', 1 período en otro caso.

### RN-126-A (directa, calculo, F10)
- Descripción: Período 1 de un concepto desde el vigente: DRV_FCHA_DSDE1 = fecha, DRV_FCHA_HSTA1 = ADD_MONTHS(fecha, PRDOS) - 1, VSN_PRDOS = PRDOS, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * PRDOS, DRV_ASGRDO = RVL_VLOR. Si TAP_TPO_TSA = 'M' (tarifa mensual) DRV_DIAS1 = PRDOS * 30; en otro caso DRV_DIAS1 = 1. DRV_VLOR1 = DRV_VLOR_CNSTTDO en ambos casos.
- Regla: IF :AMS.TAP_TPO_TSA = 'M' THEN :VSN.DRV_DIAS1 := PRDOS *30; :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO ELSE :VSN.DRV_DIAS1 := 1; :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR
- Origen: CONCEPTO_PERIODO_ACTUAL (PR_VALIDA_CONCEPTO) (fmt:L10433-L10455)
- Nota del clasificador: Período 1 de un concepto del vigente; DRV_DIAS1=PRDOS*30 si tarifa 'M', 1 en otro caso.

### RN-126-B (directa, calculo, F10)
- Descripción: Período 2 de un concepto desde recibos (modo mixto): DRV_VLOR_CNSTTDO se promedia ponderando por períodos, VSN_PRDOS se incrementa en PRDOS, VSN_VLOR_CNSTTDO suma RAV_VLOR * PRDOS, DRV_FCHA_DSDE2 = fecha, DRV_FCHA_HSTA2 = ADD_MONTHS(fecha, PRDOS) - 1. Si TAP_TPO_TSA = 'M' DRV_DIAS2 = PRDOS * 30; en otro caso DRV_DIAS2 = 1. DRV_VLOR2 = RAV_VLOR en ambos casos. Cierra el cursor de recibos.
- Regla: IF :AMS.TAP_TPO_TSA = 'M' THEN :VSN.DRV_DIAS2 := PRDOS *30 ELSE :VSN.DRV_DIAS2 := 1; :VSN.DRV_VLOR2 := P_RSGOS_RCBOS_AVLOR.RAV_VLOR
- Mensaje: -
- Tablas: RSGOS_RCBOS_AVLOR
- Origen: CONCEPTO_PERIODO_ANTERIOR (PR_VALIDA_CONCEPTO) (fmt:L10458-L10483)
- Nota del clasificador: Período 2 de un concepto desde recibos (modo mixto); DRV_DIAS2 según tarifa.

### RN-NEW-73 (directa, calculo, F10)
- Descripción: PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y recibo a la fecha de mora: si el primer día del mes siguiente está en el vigente, con tarifa mensual (TAP_TPO_TSA = 'M') se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente más 1 de recibos desde la mora; con otra tarifa solo 1 período del vigente desde la mora. Si el mes siguiente no está en el vigente, con 'M' todos los GLOBAL.PERIODOS períodos desde recibos; con otra tarifa 1 período desde recibos.
- Regla: IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN IF :AMS.TAP_TPO_TSA = 'M' THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS); CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1) ELSE CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1) ELSE (M: CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:GLOBAL.PERIODOS); otra: CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1))
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS, RSGOS_VGNTES_AVLOR, RSGOS_RCBOS_AVLOR
- Origen: PR_VALIDA_CONCEPTO (fmt:L10504-L10525)
- Nota del clasificador: PR_VALIDA_CONCEPTO con mora anterior a la vigencia y recibo a la mora: reparto vigente/recibos según tarifa 'M' o no.

### RN-NEW-74 (directa, calculo, F10)
- Descripción: PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y sin recibo a la fecha de mora: si el mes siguiente está en el vigente, con 'M' se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente y con otra tarifa 1 período desde la mora. Si no, se busca recibo a la fecha del mes siguiente: con 'M' se cargan GLOBAL.PERIODOS - 1 períodos de recibos; con otra tarifa no se llama a ningún subprocedimiento y el concepto queda sin recalcular. Si no hay recibo tampoco, se informa que el seguro no está vigente.
- Regla: ELSE CLOSE C_SRSGOS_RCBOS; IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN (M: CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS) / otra: CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1)) ELSE OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE) ... IF C_SRSGOS_RCBOS%FOUND THEN IF :AMS.TAP_TPO_TSA = 'M' THEN CONCEPTO_PERIODO_ANTERIOR(FCHA_SIGUIENTE,NUM_PERIODOS)
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS, RSGOS_VGNTES_AVLOR, RSGOS_RCBOS_AVLOR
- Origen: PR_VALIDA_CONCEPTO (fmt:L10527-L10547)
- Nota del clasificador: PR_VALIDA_CONCEPTO sin recibo a la mora. Hallazgo: con tarifa distinta de 'M' y mes siguiente con recibo, el concepto queda sin recalcular; decisión de la persona.

### RN-125 (adaptada, estado, F10)
- Descripción: Si la mora es anterior a la vigencia actual, no hay recibo a la fecha de mora, el mes siguiente no está en el vigente y tampoco hay recibo en el mes siguiente, se informa que el seguro no estaba vigente en la mora (mensaje informativo, no aborta).
- Regla: Si ni la mora ni el mes siguiente tienen vigencia ni recibo, el resultado incluye la advertencia 'El seguro no esta Vigente en la Fecha de Mora'; continúa.
- Mensaje: El seguro no esta Vigente en la Fecha de Mora
- Tablas: RSGOS_RCBOS
- Origen: PR_VALIDA_CONCEPTO (fmt:L10544-L10546)
- Nota del clasificador: Mensaje 'I' con FALSE pasa a advertencia.

### RN-NEW-75 (directa, calculo, F10)
- Descripción: PR_VALIDA_CONCEPTO para solicitud sin riesgo vigente (posible retiro): si hay recibo a la fecha de mora se carga el concepto desde recibos con VSN_PRDOS períodos. No calcula retiro ni recuperación (diferencia con PR_BUSCAR_RSGOS_VGNTES). El cursor de recibos no se cierra.
- Regla: ELSE OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:VSN_PRDOS)
- Mensaje: -
- Tablas: RSGOS_RCBOS, RSGOS_RCBOS_AVLOR
- Origen: PR_VALIDA_CONCEPTO (fmt:L10554-L10560)
- Nota del clasificador: PR_VALIDA_CONCEPTO sin riesgo vigente: con recibo a la mora carga el concepto desde recibos con VSN_PRDOS; no calcula retiro ni recuperación. Cursor sin cerrar.

### RN-127 (adaptada, calculo, F10)
- Descripción: En el cambio de fecha de mora (modo actualización) el número de períodos no es GLOBAL.PERIODOS sino el calculado con TRAER_PERIODOS(mora) (Mantis 67825). El cálculo solo se hace si GLOBAL.ADICIONALES = 'N'. Antes se reinician GLOBAL.GENERA = 'S', GLOBAL.YA_GENERO = 'S', retirada = 'N' y los acumulados AMS_VLOR_*, SNA_VLOR_*, DRV_VLOR_*, SUM_SNA_VLOR_* en 0.
- Regla: En el cambio de fecha de mora los períodos son TRAER_PERIODOS(mora), no el valor por defecto; solo para amparo no adicional. El modo generación y los acumulados en 0 son estado interno del paquete.
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12425-L12438)
- Nota del clasificador: GLOBAL.ADICIONALES, GENERA y YA_GENERO son estado de pantalla (Mantis 67825).

### RN-NEW-76 (directa, calculo, F10)
- Descripción: Cambio de mora con mora >= inicio de vigencia y riesgo vigente sin amparo básico a la fecha (ENCONTRO = 'NO'): el mes siguiente es ADD_MONTHS(mora,1) (si el día es 1 no se ajusta). Si hay recibo a la fecha de mora, NUM_PERIODOS = TRAER_PERIODOS(mes siguiente). Con NUM_PERIODOS = 2 se carga 1 período del vigente desde el mes siguiente + 1 mes; en otro caso NUM_PERIODOS períodos desde el mes siguiente. Luego 1 período de recibos desde la mora y DESFASE = 'N'. A diferencia de PR_BUSCAR_RSGOS_VGNTES, no marca SNA_DSCRPCION_ESTDO = 'A' ni AMBOS.
- Regla: IF ENCONTRO = 'NO' THEN FCHA_SIGUIENTE := ADD_MONTHS(:DVA.DVA_FCHA_MRA, 1); ... IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE, V_PRDO); IF NUM_PERIODOS = 2 THEN FCHA_SIGUIENTE := ADD_MONTHS(FCHA_SIGUIENTE, 1); RIESGO_PERIODO_ACTUAL(1, FCHA_SIGUIENTE, ENCONTRO) ELSE RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO); RIESGO_PERIODO_ANTERIOR(1, :DVA_FCHA_MRA); DESFASE := 'N'
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS, RSGOS_VGNTES_AMPRO, RSGOS_RCBOS_AMPRO
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12443-L12471)
- Nota del clasificador: Cambio de mora con mora >= vigencia y sin amparo básico: mes siguiente ADD_MONTHS(mora,1); no marca aviso 'A' ni AMBOS, a diferencia de R-G4-005.

### RN-NEW-77 (directa, calculo, F10)
- Descripción: Cambio de mora con mora anterior a la vigencia actual: FCHA_SIGUIENTE = RVI_FCHA_DSDE_ACTUAL y los períodos se calculan con TRAER_PERIODOS sobre esa fecha, cargando el vigente. Si no hay amparo básico (ENCONTRO = 'NO') y hay recibo a la fecha de inicio de la vigencia actual, se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde la fecha de aumento y 1 período de recibos desde RVI_FCHA_DSDE_ACTUAL, DESFASE = 'N', y la mora se mueve al inicio de la vigencia actual. La llamada a TRAER_PERIODOS para NUM_PERIODOS se sobrescribe de inmediato con GLOBAL.PERIODOS - 1.
- Regla: IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN FCHA_SIGUIENTE := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL; ... IF ENCONTRO = 'NO' THEN ... NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO); RIESGO_PERIODO_ANTERIOR(1, P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL); DESFASE := 'N'; :DVA_FCHA_MRA := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL
- Mensaje: -
- Tablas: RSGOS_VGNTES, RSGOS_RCBOS, RSGOS_VGNTES_AMPRO
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12476-L12516)
- Nota del clasificador: Cambio de mora con mora anterior a la vigencia: FCHA_SIGUIENTE = inicio de vigencia actual; la llamada a TRAER_PERIODOS se sobrescribe de inmediato (hallazgo); la mora se mueve al inicio de vigencia.

### RN-NEW-78 (directa, calculo, F10)
- Descripción: Cambio de mora de una solicitud sin riesgo vigente: si hay recibo a la fecha de mora se marca retirada = 'S' y se cargan PERIODOS (de TRAER_PERIODOS) períodos desde recibos; si no hay recibo se invoca BUSCA_ESTUDIO (variante que solo informa, asigna póliza y no abre PAGE_2). No se informa 'La solicitud se encuentra retirada.' ni se calcula la recuperación.
- Regla: ELSE OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN retirada := 'S'; RIESGO_PERIODO_ANTERIOR(PERIODOS, :DVA_FCHA_MRA) ELSE BUSCA_ESTUDIO
- Mensaje: -
- Tablas: RSGOS_RCBOS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR, SLCTDES_ESTDIOS
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12517-L12531)
- Nota del clasificador: Cambio de mora sin riesgo vigente: con recibo se marca retirada='S' y carga PERIODOS desde recibos; sin recibo, BUSCA_ESTUDIO (sin PAGE_2). No informa 'retirada' ni calcula recuperación.

### RN-NEW-79 (directa, calculo, F10)
- Descripción: Variantes de los subprocedimientos en DIF_MRA: RIESGO_PERIODO_ANTERIOR usa la variable local RETIRADA; con 'N' suma al acumulado solo si AMS_CDGO_AMPRO ya es el mismo amparo y con 'S' (retiro) asigna el valor mensual sin multiplicar por períodos (VSN_PRDOS = 1, PERIODOS = 1); ordena RSGOS_RCBOS_AVLOR por RAV_CNCPTO_VLOR (Mantis 75579, GGM 20/08/2019, evita duplicar conceptos); no tiene variante _R. RIESGO_PERIODO_ACTUAL declara ENCONTRO como OUT, usa TRUNC(RVA_FCHA_DSDE_ACTUAL) <= FCHA_DSDE (sin TRUNC del parámetro), el NEXT_RECORD del bucle de amparos está comentado y ordena por RVL_CNCPTO_VLOR (Mantis 75579). Detalle tomado de la documentación.
- Regla: retirada = 'S' → VSN_PRDOS := 1; PERIODOS := 1; ORDER BY RAV_CNCPTO_VLOR / ORDER BY RVL_CNCPTO_VLOR
- Mensaje: -
- Tablas: RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AVLOR, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, AMPROS_PRDCTO
- Origen: RIESGO_PERIODO_ANTERIOR / RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES_DIF_MRA) (fmt:L12090-L12281, fmt:L12309-L12421)
- Nota del clasificador: Variantes de RIESGO_PERIODO_ANTERIOR/ACTUAL en DIF_MRA (retirada local, orden por concepto, Mantis 75579). Confianza media; detalle tomado de la documentación.

### RN-128-A (directa, calculo, F10)
- Descripción: El máximo indemnizable es de 2 períodos. Si PERIODOS >= 2 y el día de la mora es distinto de 1 (siniestro fraccionado) se recortan los períodos de los conceptos VSN y se calcula el desfase; si no, con PERIODOS > 1 (mora día 1) se recortan solo cuando PERIODOS > 2. Ambas ramas se omiten para las solicitudes exceptuadas (RN-129).
- Regla: IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA,'DD')) != 1 THEN ... ELSIF PERIODOS > 1 THEN ... IF PERIODOS > 2 THEN
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12535-L12537, fmt:L12759-L12768)
- Nota del clasificador: Máximo indemnizable de 2 períodos; recorte según siniestro fraccionado (mora día distinto de 1) o no.

### RN-129 (adaptada, seguridad, F10)
- Descripción: Excepción hardcodeada: las solicitudes del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE a CNF_SOLICITUD_EXCEPCION_HASTA; en la forma 1900000 a 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION; en la forma GLOBAL.ROL = '9') no se recortan (rama null). La excepción aparece dos veces, en la rama de siniestro fraccionado y en la de no fraccionado.
- Regla: Las solicitudes dentro del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE y CNF_SOLICITUD_EXCEPCION_HASTA, hoy 1900000 y 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION, hoy '9') no se recortan a 2 períodos. El rol viene del usuario de entrada.
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12536-L12538, fmt:L12762-L12764)
- Nota del clasificador: DA-14: rol y rango de solicitudes pasan a configuración. Valores actuales: rol '9', rango 1900000 a 1930000.

### RN-128-B (directa, calculo, F10)
- Descripción: Siniestro fraccionado cuyo vencimiento a 2 meses cae en o después del día 15 del mes siguiente al actual (ADD_MONTHS(mora,2) >= 15 del mes de SYSDATE+1): se recorren los conceptos VSN. Con PERIODOS = 2 se deja 1 período de 30 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,1)-1) y se vacía el período 2. Con PERIODOS mayor se deja 2 períodos de 60 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,2)-1), también sin período 2, solo si el período contable no ha cerrado (regla RN-132).
- Regla: if add_months(:dva_fcha_mra,2) >= to_date('15'||to_char(last_day(sysdate)+1,'mmyyyy'),'ddmmyyyy') then LOOP IF PERIODOS = 2 THEN :VSN_PRDOS := 1; :VSN.DRV_DIAS1 := 30; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1; :VSN.DRV_DIAS2 := 0; :VSN.DRV_VLOR2 := 0 ELSE ... :VSN_PRDOS := 2; :VSN.DRV_DIAS1 := 60; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12543-L12567)
- Nota del clasificador: Fraccionado con vencimiento a 2 meses en o después del día 15 del mes siguiente: 1 período de 30 días (PERIODOS=2) o 2 de 60 días.

### RN-132 (directa, estado, F10)
- Descripción: En el siniestro fraccionado con PERIODOS > 2, si el período contable (V_PRDO, formato MMYYYY, devuelto por TRAER_PERIODOS) es posterior al mes actual se recortan a 2 períodos; en otro caso se rechaza pidiendo consultar al administrador. CORRECCIÓN (H-11): en la forma V_PRDO nunca se asignaba, la comparación era nula y siempre se rechazaba; ahora se asigna y el recorte funciona como la forma pretendía. El mensaje concatena PERIODOS y DRV_FCHA_DSDE1.
- Regla: IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM')) THEN ... ELSE MOSTRAR_MENSAJE('Consulte al administrador del sistema # Periodos: '||periodos||' '||:VSN.DRV_FCHA_DSDE1,'E',TRUE)
- Mensaje: Consulte al administrador del sistema # Periodos: <periodos> <DRV_FCHA_DSDE1>
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12557-L12567)
- Nota del clasificador: DA-17 (H-11): decisión del aprobador: asignar el período contable para activar el recorte a 2 períodos. Cambia el comportamiento actual (hoy siempre rechaza con PERIODOS > 2 en fraccionados).

### RN-128-C (directa, calculo, F10)
- Descripción: Ajuste de acumulados en el recorte del siniestro fraccionado (ambas ramas): si SNA_DSCRPCION_ESTDO != 'A', VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO se reducen en DRV_VLOR_CNSTTDO * (PERIODOS - 2). Con aumento ('A'), si el concepto es '01' los acumulados constituidos se ponen en 0 y luego se suman DRV_VLOR_CNSTTDO * VSN_PRDOS. En ambos casos AMS_/SNA_/SUM_SNA_VLOR_AVSDO = su valor constituido. El código está duplicado literalmente en las dos ramas del fraccionado.
- Regla: IF :SNA_DSCRPCION_ESTDO != 'A' THEN :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO - (:DRV_VLOR_CNSTTDO * (PERIODOS - 2)) ELSE IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_CNSTTDO := 0 END IF; :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO + (:DRV_VLOR_CNSTTDO * :VSN_PRDOS); :AMS_VLOR_AVSDO := :AMS_VLOR_CNSTTDO
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12570-L12597)
- Nota del clasificador: Ajuste de acumulados del recorte fraccionado según marca 'A'; código duplicado literalmente en dos ramas.

### RN-130 (directa, calculo, F10)
- Descripción: Desfase del concepto '01' en el siniestro fraccionado: si la mora es anterior al mismo día de hace dos meses, DVA_VLOR_DSFSE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS - 1) y DVA_DIAS_DSFSE = ((PERIODOS - VSN_PRDOS) * 30) - 30; en otro caso con concepto '01' ambos en 0. Para los demás conceptos VALOR_DESFASE = 0. Luego DRV_DIAS1 = DRV_DIAS1 - DVA_DIAS_DSFSE.
- Regla: IF :VSN_CNCPTO_VLOR = '01' AND :DVA_FCHA_MRA < TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY') THEN VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS - 1); :DVA_VLOR_DSFSE := VALOR_DESFASE; :DVA_DIAS_DSFSE := ((PERIODOS - :VSN_PRDOS) * 30) - 30; ELSIF :VSN_CNCPTO_VLOR = '01' THEN :DVA_VLOR_DSFSE := 0; :DVA_DIAS_DSFSE := 0
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12599-L12615)
- Nota del clasificador: Desfase del concepto '01' en fraccionado (resta 1 período y 30 días).

### RN-131 (directa, calculo, F10)
- Descripción: Si en el siniestro fraccionado la mora es menor o igual al mismo día de hace dos meses, el período 1 se reubica a ese día de hace dos meses (DRV_FCHA_DSDE1). Con período 2 presente, DRV_FCHA_DSDE2 = DSDE1 + 1 mes, HSTA2 = DSDE2 + 1 mes - 1 y HSTA1 = DSDE1 + 1 mes - 1; sin período 2, HSTA1 = DSDE1 + 2 meses - 1.
- Regla: IF :DVA_FCHA_MRA <= TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY') THEN :VSN.DRV_FCHA_DSDE1 := TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY'); IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1); ...
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12616-L12632)
- Nota del clasificador: Reubicación del período 1 al mismo día de hace dos meses si la mora es menor o igual.

### RN-128-D (directa, calculo, F10)
- Descripción: Siniestro fraccionado cuyo vencimiento a 2 meses es anterior al día 15 del mes siguiente (ELSE de la regla de cierre): se recorren los conceptos con VSN_PRDOS = 2. Sin aumento (SNA_DSCRPCION_ESTDO nulo o distinto de 'A'): DRV_FCHA_HSTA1 = DSDE1 + 2 meses - 1, DRV_DIAS1 = 60 y período 2 vacío. Con aumento ('A'): DRV_FCHA_DSDE1 = mora, HSTA1 = DSDE1 + 1 mes - 1, DRV_DIAS1 = 30, DRV_DIAS2 = 30. Si existe período 2, DSDE2 = HSTA1 + 1 y HSTA2 = DSDE2 + 1 mes - 1. Aplican después los ajustes de acumulados (RN-128), desfase (RN-130) y reubicación (RN-131).
- Regla: else go_block('vsn'); LOOP :VSN_PRDOS := 2; IF :SNA_DSCRPCION_ESTDO IS NULL OR :SNA_DSCRPCION_ESTDO != 'A' THEN :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1; :VSN.DRV_DIAS1 := 60 ELSE :VSN.DRV_FCHA_DSDE1 := :DVA_FCHA_MRA; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1; :VSN.DRV_DIAS1 := 30; :VSN.DRV_DIAS2 := 30
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12648-L12756)
- Nota del clasificador: Fraccionado con vencimiento anterior al día 15 del mes siguiente: 2 períodos de 60 días (o 30+30 con aumento 'A'). Confianza media.

### RN-133 (directa, calculo, F10)
- Descripción: Año bisiesto (Mantis 42975, GGM 26/02/2016): si el fin del período 2 (DRV_FCHA_HSTA2) cae en febrero y F_ESBISIESTO devuelve 'S', se suma un día. Aparece en dos puntos de la rama del fraccionado sin cierre cercano (al calcular DSDE2/HSTA2 y al reubicar el período).
- Regla: IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN :VSN.DRV_FCHA_HSTA2 := :VSN.DRV_FCHA_HSTA2 + 1
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12671-L12673, fmt:L12735-L12737)
- Nota del clasificador: Año bisiesto (Mantis 42975): suma un día si HSTA2 cae en febrero y F_ESBISIESTO='S'.

### RN-128-E (directa, calculo, F10)
- Descripción: Siniestro no fraccionado (mora día 1) con PERIODOS > 2: se recortan a VSN_PRDOS = 2 por concepto. Con SNA_DSCRPCION_ESTDO nulo, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * 2 y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO suman DRV_ASGRDO * VSN_PRDOS (Mantis/GGM 04/02/2013); si no es nulo, suman DRV_VLOR_CNSTTDO * VSN_PRDOS. Para el concepto '01' los acumulados constituidos se ponen primero en 0. AMS_/SNA_/SUM_SNA_VLOR_AVSDO toman el valor constituido. Después se recalculan DRV_FCHA_DSDE1 = ADD_MONTHS(HSTA1,-2)+1 y se reducen DRV_DIAS2 en 30 (si <> 0) y HSTA2 en 1 mes (si no es nulo).
- Regla: IF PERIODOS > 2 THEN LOOP :VSN_PRDOS := 2; IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_CNSTTDO := 0; ... END IF; IF :SNA_DSCRPCION_ESTDO IS NULL THEN :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO + (:DRV_ASGRDO * :VSN_PRDOS) ELSE ... (:DRV_VLOR_CNSTTDO * :VSN_PRDOS); :VSN.DRV_FCHA_DSDE1 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA1, -2) + 1
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12767-L12833)
- Nota del clasificador: No fraccionado (mora día 1) con PERIODOS>2: recorte a 2 y ajuste de acumulados (DRV_ASGRDO si no hay marca 'A').

### RN-128-F (directa, calculo, F10)
- Descripción: Desfase del siniestro no fraccionado con PERIODOS > 2: VALOR_DESFASE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS), válido solo para el concepto '01' (para el resto 0 y AMS_VLOR_AVSDO se reinicia a 0 para el '01'). Para el concepto '01' DVA_VLOR_DSFSE = VALOR_DESFASE y DVA_DIAS_DSFSE = (PERIODOS - VSN_PRDOS) * 30. DRV_DIAS1 = DRV_DIAS1 - DVA_DIAS_DSFSE. A diferencia del fraccionado (RN-130), no resta 1 período ni 30 días.
- Regla: VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS); IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_AVSDO := 0 ELSE VALOR_DESFASE := 0 END IF; IF :VSN_CNCPTO_VLOR = '01' THEN :DVA_VLOR_DSFSE := VALOR_DESFASE; :DVA_DIAS_DSFSE := (PERIODOS - :VSN_PRDOS) * 30 END IF; :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12797-L12810)
- Nota del clasificador: Desfase del no fraccionado; no resta 1 período ni 30 días, a diferencia de RN-130 (hallazgo de diferencia).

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

### RN-NEW-82 (directa, integracion, F10)
- Descripción: UP_VLDAR_RGSTRO_SNSTRO, solo para pólizas individuales (TIPO_POLIZA = 'I'): consulta la póliza vigente en SIMON a la fecha de mora (SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR) y lee inicio y fin de vigencia de POLIZAS_SIMON (última SECUENCIA) en DVA.VIGENCIA_INICIAL y DVA.FCHA_HSTA_ACTUAL. Si no hay fila, aborta con error (aunque la causa real sea que SIMON no tenga la póliza). Si la póliza se encuentra se asigna SNA_POLIZA_SIMON. Al inicio se pone GLOBAL.VLDO = 'N'.
- Regla: IF :TIPO_POLIZA = 'I' THEN V_PLZA_SMON := SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(IP_NUM_POL1 => :SNA.SNA_POLIZA_SIMON, IP_FECSINI => :DVA.DVA_FCHA_MRA); SELECT FECHA_INICIO_VIGENCIA, FECHA_FINAL_VIGENCIA INTO :DVA.VIGENCIA_INICIAL, :DVA.FCHA_HSTA_ACTUAL FROM POLIZAS_SIMON A WHERE A.POLIZA_SIMON = V_PLZA_SMON AND A.SECUENCIA = (SELECT MAX(B.SECUENCIA) ...); EXCEPTION WHEN NO_DATA_FOUND
- Mensaje: No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal
- Tablas: POLIZAS_SIMON
- Origen: UP_VLDAR_RGSTRO_SNSTRO (fmt:L15312-L15334)
- Nota del clasificador: UP_VLDAR_RGSTRO_SNSTRO para pólizas 'I': vigencia desde SIMON a la mora; sin fila aborta con mensaje de otra sucursal (hallazgo: mensaje no corresponde a la causa).

### RN-NEW-83 (directa, calculo, F10)
- Descripción: UP_VLDAR_RGSTRO_SNSTRO recorta el siniestro a un solo período (mes de la mora) cuando la mora es posterior al inicio de vigencia de la póliza individual y la fecha hasta del período 1 supera VIGENCIA_FINAL: GLOBAL.VLDO = 'S', y por cada concepto VSN_PRDOS = 1, DRV_FCHA_DSDE1 = mora, DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1) - 1, DRV_DIAS1 = HSTA1 - DSDE1 + 1 y período 2 vacío. Hallazgo: lee DVA.VIGENCIA_FINAL pero asigna DVA.FCHA_HSTA_ACTUAL (ítems distintos). Con VLDO = 'S' se omite la validación de Mantis 68851 en KEY-COMMIT.
- Regla: IF :DVA_FCHA_MRA > :DVA.VIGENCIA_INICIAL AND :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN :GLOBAL.VLDO := 'S'; LOOP :VSN.VSN_PRDOS := 1; :DRV_FCHA_DSDE1 := :DVA_FCHA_MRA; :DRV_FCHA_HSTA1 := ADD_MONTHS(:DVA_FCHA_MRA,1) - 1; :VSN.DRV_DIAS1 := (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1; :VSN.DRV_DIAS2 := 0
- Mensaje: -
- Tablas: POLIZAS_SIMON
- Origen: UP_VLDAR_RGSTRO_SNSTRO (fmt:L15335-L15355)
- Nota del clasificador: Recorte a un período cuando HSTA1 supera VIGENCIA_FINAL (VLDO='S'). Hallazgo: lee DVA.VIGENCIA_FINAL y asigna DVA.FCHA_HSTA_ACTUAL (ítems distintos); GLOBAL.VLDO pasa a valor calculado.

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

### RN-NEW-84 (directa, calculo, F12)
- Descripción: Tras el upsert de RE01 se ajustan los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO: si ANT_DIAS_DSFSE = 0 se suma DVA_VLOR_DSFSE; si no, solo cuando el valor de desfase cambió (ANT_VLOR_DSFSE distinto de DVA_VLOR_DSFSE) se resta (ANT_DIAS_DSFSE/30)*ANT_VLOR_DSFSE y se suma DVA_VLOR_DSFSE. CORRECCIÓN (H-26): la forma comparaba ANT_DIAS_DSFSE (días) contra DVA_VLOR_DSFSE (valor), lo que casi siempre era verdadero. Se aplica tanto en la rama INSERT como en la rama UPDATE exitoso.
- Regla: IF :ANT_DIAS_DSFSE = 0 THEN acum := acum + :DVA_VLOR_DSFSE ELSIF :ANT_VLOR_DSFSE != :DVA_VLOR_DSFSE THEN acum := acum - ((:ANT_DIAS_DSFSE/30) * :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) (fmt:L2853-L2926)
- Nota del clasificador: DA-09 (H-26): corregida la comparación a valor contra valor, decisión del aprobador. Cambia los totales que se guardan frente a la forma original; validar con negocio.

### RN-079-A (directa, calculo, F12)
- Descripción: CALCULAR_DESFASE recorre los valores asegurados vigentes (conceptos '01' y '02', amparo '01', ramo del aviso) y fija como concepto de recuperacion RE01 para el canon y RE02 para la cuota. Cada fila de VLRES_SNSTROS lleva VSN_LQDCION '02', VSN_ESTDO '02', valor constituido 0 y VSN_PRDOS = DVA_DIAS_DSFSE/30 (sin redondeo).
- Regla: SELECT RVL_CNCPTO_VLOR, RVL_VLOR, DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02') REC FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVL_CNCPTO_VLOR IN ('01','02') AND RVL_CDGO_AMPRO = '01' AND RVL_RAM_CDGO = :SNA_RAM_CDGO
- Mensaje: -
- Tablas: RSGOS_VGNTES_AVLOR, VLRES_SNSTROS
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: CALCULAR_DESFASE: RE01 para canon '01' y RE02 para cuota; VSN_PRDOS = DIAS/30 sin redondeo.

### RN-NEW-85 (directa, calculo, F12)
- Descripción: CALCULAR_DESFASE suma V_VALOR por cada concepto procesado a los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO sin restar el valor previo. Si luego se valida DVA_VLOR_DSFSE en la misma edicion se puede duplicar el efecto (gotcha 2 de F12).
- Regla: :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + V_VALOR; :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + V_VALOR; :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + V_VALOR
- Mensaje: -
- Tablas: -
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: Hallazgo: suma V_VALOR a acumulados sin restar el previo; combinado con RN-078 puede duplicar el efecto (gotcha 2 de F12). Decisión de la persona.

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

### RN-NEW-89 (adaptada, calculo, F11)
- Descripción: En captura manual (GLOBAL.GENERA = 'N') al validar el concepto se actualizan los acumulados: SVE_VSN_VLOR_AVSDO pasa a 0 y AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO, SUM_SNA_VLOR_CNSTTDO y AMS_VLOR_AVSDO se ajustan restando el valor previo SVE_* y sumando el valor nuevo VSN_*. GLOBAL.PRIMER pasa a 'N'. Fidelidad: SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO no se actualizan en este punto.
- Regla: Los acumulados constituido y avisado de amparo, aviso y deuda se recalculan a partir de los valores de los conceptos recibidos, sin valores previos de pantalla (SVE_*).
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) (fmt:L7175-L7230)
- Nota del clasificador: Estado de pantalla pasa a valores calculados. SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO no se actualizan en este punto (fidelidad). Confianza media.

### RN-085 (directa, calculo, F11)
- Descripción: Al validar VSN_PRDOS, si el concepto es distinto de '01' los totales son valor mensual por periodos (VSN_VLOR_AVSDO = DRV_VLOR_AVSDO x VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO x VSN_PRDOS). AMS, SNA y DVA (SUM_SNA) se ajustan restando el valor previo (SVE_VSN_*, guardado en PRE-TEXT-ITEM) y sumando el nuevo.
- Regla: :VSN_CNCPTO_VLOR != '01'
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) (fmt:L7283-L7326)
- Nota del clasificador: Concepto distinto de '01': totales = valor mensual x VSN_PRDOS; acumulados se ajustan con el valor previo.

### RN-087 (directa, calculo, F11)
- Descripción: Con cambio de fecha de mora (CAMBIO_FECHA = 'S'), un periodo (VSN_PRDOS = 1) y VLDO = 'N', si la mora es mayor o igual al dia 15 del mes anterior y su dia no es '01' (fraccionados que pagan un solo mes): primer mes DRV_FCHA_DSDE1 = mora, DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1)-1, DRV_DIAS1 = 30; segundo mes DRV_FCHA_DSDE2 y DRV_FCHA_HSTA2 NULL y DRV_DIAS2 = 0.
- Regla: :GLOBAL.CAMBIO_FECHA = 'S' AND :VSN_PRDOS = 1 AND :GLOBAL.VLDO = 'N' AND :DVA_FCHA_MRA >= TO_DATE('15/'||TO_CHAR(add_months(SYSDATE,-1),'MM/YYYY'),'DD/MM/YYYY') AND TO_CHAR(:DVA_FCHA_MRA,'DD') != '01'
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) (fmt:L7283-L7326)
- Nota del clasificador: Cambio de mora con 1 período y VLDO='N' con mora >= día 15 del mes anterior y día distinto de '01': primer mes de 30 días y segundo vacío.

### RN-NEW-103 (adaptada, validacion_campo, F11)
- Descripción: Los períodos de un concepto de valor (VSN_PRDOS) deben ser mayores que cero. La forma divide por VSN_PRDOS en POST-INSERT, POST-UPDATE, PRE-UPDATE y PRE-INSERT sin proteger el cero y falla con ORA-01476 (ver R-G5-036 y R-G5-039). El valor inicial del ítem es 1.
- Regla: Antes de calcular o persistir un concepto de valor, se rechaza con el mensaje 'El número de períodos debe ser mayor que cero' si VSN_PRDOS es nulo o menor o igual a cero. Es una regla nueva que reemplaza el error ORA-01476 de la forma; el texto del mensaje es propuesto (no existe en la forma).
- Mensaje: El número de períodos debe ser mayor que cero
- Tablas: -
- Origen: POST-UPDATE (VSN) | POST-INSERT (VSN) | PRE-UPDATE (VSN) | PRE-INSERT (VSN) (fmt:L6394-L6588, fmt:L6592-L6820)
- Nota del clasificador: DA-05: reclasificada de nota de hallazgo a validación para evitar la división por cero.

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

### RN-171 (directa, calculo, F11)
- Descripción: Conceptos de recuperacion (VPR_TPO_VLOR = 'R'): el valor constituido es el avisado dividido por los periodos. En PRE-UPDATE se aplica siempre que el tipo sea 'R'; en PRE-INSERT solo si el concepto existe como VPR_VLOR_BSE (R-G5-036). Sin proteccion de VSN_PRDOS = 0 (ORA-01476).
- Regla: IF :VPR_TPO_VLOR = 'R' THEN :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS
- Mensaje: -
- Tablas: -
- Origen: PRE-UPDATE (VSN) | PRE-INSERT (VSN) (fmt:L6376-L6385, fmt:L7022-L7056)
- Nota del clasificador: Concepto 'R': constituido = avisado / períodos en PRE-UPDATE siempre. Hallazgo: sin protección de VSN_PRDOS=0 (ORA-01476).

### RN-NEW-92 (adaptada, persistencia, F11)
- Descripción: PRE-INSERT de VSN asigna los valores por defecto de la fila: claves heredadas del amparo (VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_NMRO_SNSTRO), tipo de liquidacion '02', fecha de reporte = SNA_FCHA_AVSO, estado '02' y usuario = P_CODIGO_USUARIO. VSN_FCHA_MDFCCION := SYSDATE esta comentado.
- Regla: Valores por defecto de la fila VSN: claves del amparo, liquidación '02', fecha de reporte = fecha de aviso, estado '02' y usuario recibido como parámetro de entrada.
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: PRE-INSERT (VSN) (fmt:L7022-L7056)
- Nota del clasificador: El usuario viene de P_CODIGO_USUARIO; constantes '02' configurables.

### RN-148 (adaptada, calculo, F15)
- Descripción: Si el canon ('01') indemnizado difiere del canon del seguro (ambos > 0), se inserta en AMNTOS_SNSTROS un ajuste del ramo de configuración (CNF_RAMO, hoy '12'), amparo '01' y concepto '01', valor VR_SEGURO - VR_SINIESTRO, fecha DD/MM/YYYY 09:08:06 de la mora, usuario de entrada y observación fija. Activa INSERTA_CANON. Un error inserta mensaje, CLEAR_FORM y PRESENTACION sin abortar el trigger. El '12' del INSERT posicional es el ramo (AMN_RAM_CDGO), no una novedad.
- Regla: Si el canon '01' indemnizado difiere del del seguro (ambos > 0), insertar en AMNTOS_SNSTROS (con lista de columnas) un ajuste del ramo CNF_RAMO, amparo '01', concepto '01', valor VR_SEGURO - VR_SINIESTRO, fecha de la mora; ante error deshacer la transacción y devolver error.
- Mensaje: Error insertando el registro en amntos_snstros .<sqlerrm>
- Tablas: AMNTOS_SNSTROS
- Origen: KEY-COMMIT (fmt:L290-L319)
- Nota del clasificador: DA-14: el ramo '12' pasa a configuración. Corrección de lectura: el '12' es el ramo (AMN_RAM_CDGO), no una novedad.

### RN-149 (adaptada, calculo, F15)
- Descripción: Ídem para la cuota/administración (concepto '02'): si VR_SINIADMON > 0 y difiere de VR_SEGURO_ADMON, se inserta en AMNTOS_SNSTROS el ajuste del ramo CNF_RAMO (hoy '12'), amparo '01' y concepto '02', valor VR_SEGURO_ADMON - VR_SINIADMON; activa INSERTA_CUOTA. El mismo mensaje se usa en el error del INSERT y en la excepción general del bloque de validación. El '12' del INSERT posicional es el ramo, no una novedad.
- Regla: Ídem para cuota '02': si VR_SINIADMON > 0 y difiere de VR_SEGURO_ADMON, insertar (con lista de columnas) un ajuste del ramo CNF_RAMO, amparo '01', concepto '02', valor VR_SEGURO_ADMON - VR_SINIADMON.
- Mensaje: Error consultando los valores del seguro e indemnizaciones .<sqlerrm>
- Tablas: AMNTOS_SNSTROS
- Origen: KEY-COMMIT (fmt:L290-L319)
- Nota del clasificador: DA-14: el ramo '12' pasa a configuración. Corrección de lectura: el '12' es el ramo (AMN_RAM_CDGO), no una novedad.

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

### RN-NEW-101 (directa, calculo, F15)
- Descripción: VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) de AMNTOS_SNSTROS del concepto y VR_SEGURO = RVL_VLOR vigente, por solicitud y mora; si no hay datos ambos son 0. No filtra por ramo ni póliza; con varios RVL_VLOR distintos produce TOO_MANY_ROWS y cae al error con TRUE.
- Regla: SELECT SUM(AMN_VLOR), RVL_VLOR INTO VR_SINIESTRO, VR_SEGURO FROM AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_FCHA_SNSTRO = FECHA AND SNA_NMRO_SNSTRO = AMN_NMRO_SNSTRO AND RVL_NMRO_ITEM = SNA_NMRO_ITEM AND RVL_CNCPTO_VLOR = CONCEPTO AND AMN_CNCPTO = RVL_CNCPTO_VLOR GROUP BY RVL_VLOR
- Mensaje: Error en la consulta de los valores del seguro e indemnizaciones. <SQLERRM>
- Tablas: AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR
- Origen: VALIDA_SEGURO_INDEMNIZA (fmt:L14994)
- Nota del clasificador: VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) y VR_SEGURO = RVL_VLOR por solicitud y mora; sin datos, 0. Hallazgo: no filtra ramo ni póliza y puede dar TOO_MANY_ROWS.

### RN-NEW-37 (directa, persistencia, F3,F4)
- Descripción: Commit implícito del bloque DVA: INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS con la solicitud, la mora, el estado inicial '01', desfase en 0 y los defaults de PRE-INSERT (usuario del parámetro P_CODIGO_USUARIO, fecha de modificación SYSDATE, reportado a cobranza 'N', demás fechas nulas). El rango de cobro (DVA_FCHA_DSDE, DVA_FCHA_HSTA) y la póliza (DVA_NMRO_PLZA, DVA_CLSE_PLZA, DVA_RAM_CDGO) son ítems de pantalla y NO son columnas de esta tabla: la póliza se guarda en AVSOS_SNSTROS. Si SNSTRO_DOBLE = 'S' y el estado del formulario no es QUERY, PRE-INSERT bloquea (raise TRUE) con 'El siniestro esta siendo doblemente reportado'.
- Regla: INSERT INTO DDAS_VGNTES_ARRNDMNTOS (DVA_NMRO_SLCTUD, DVA_FCHA_MRA, DVA_ESTDO, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA, DVA_USRIO, DVA_FCHA_MDFCCION, DVA_FCHA_ULTMO_PGO, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2) con DVA_ESTDO = '01', DVA_DIAS_DSFSE = 0 y DVA_VLOR_DSFSE = 0 (valores iniciales de los ítems; las columnas son NOT NULL y no tienen default en la base)
- Mensaje: El siniestro esta siendo doblemente reportado
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: Commit implicito del bloque DVA (fmt:L2097-L2118)
- Nota del clasificador: DA-02: corregida contra la base real. Se quitaron DVA_FCHA_DSDE, DVA_FCHA_HSTA, DVA_NMRO_PLZA, DVA_CLSE_PLZA y DVA_RAM_CDGO (no existen en la tabla) y se agregaron DVA_ESTDO, DVA_DIAS_DSFSE y DVA_VLOR_DSFSE (NOT NULL sin default). La base tiene el trigger AUT_ESTDOS_DVA sobre INSERT/UPDATE de esta tabla.

### RN-NEW-38 (directa, persistencia, F4)
- Descripción: Commit implícito del bloque DVA: UPDATE de la deuda cuando cambia la fecha de mora. DVA_NMRO_SLCTUD no es actualizable (Update No). El rango de cobro y la póliza no son columnas de DDAS_VGNTES_ARRNDMNTOS: no se actualizan aquí.
- Regla: UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_FCHA_MRA WHERE DVA_NMRO_SLCTUD = <solicitud>
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: Commit implicito del bloque DVA (doc:L1550-L2097)
- Nota del clasificador: DA-02: corregida contra la base real. Se quitaron DVA_FCHA_DSDE, DVA_FCHA_HSTA, DVA_NMRO_PLZA, DVA_CLSE_PLZA y DVA_RAM_CDGO (no existen en la tabla). Pendiente de diseño: la clave de la deuda es solicitud más fecha de mora, así que el UPDATE debe ubicar la fila por la mora anterior.

### RN-NEW-46 (adaptada, validacion_campo, F5)
- Descripción: Cualquier error no manejado en el PRE-INSERT de SNA se informa con el prefijo del trigger y cancela el guardado.
- Regla: Cualquier error al insertar el aviso deshace la transacción y devuelve error genérico; el SQLERRM solo se registra internamente.
- Mensaje: Error en pre-insert SNA  ||SQLERRM
- Tablas: AVSOS_SNSTROS
- Origen: PRE-INSERT (SNA) (fmt:L3912-L3991)
- Nota del clasificador: Manejador genérico de PRE-INSERT.

### RN-041 (directa, persistencia, F5)
- Descripción: El borrado de un aviso SNA es lógico: ON-DELETE reemplaza el DELETE por un UPDATE a estado de siniestro '06' y estado de pago '02' (H-24).
- Regla: UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO = '06', SNA_ESTDO_PGO = '02' WHERE SNA_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: ON-DELETE (SNA) (fmt:L3741-L3745)
- Nota del clasificador: DA-12 (H-24): el aviso se anula (UPDATE estado '06' y pago '02'), no se borra; borrar un concepto de valor sí borra la fila. Son dos operaciones distintas del paquete.

### RN-234-A (directa, persistencia, F5)
- Descripción: Anulación en cascada, paso 1: el aviso pasa a estado de siniestro '06' y de pago '02'. Si no actualiza fila o falla, se detiene.
- Regla: UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO='06', SNA_ESTDO_PGO='02' WHERE SNA_NMRO_ITEM=SOLICITUD AND SNA_NMRO_SNSTRO=SINIESTRO AND SNA_NMRO_PLZA=POLIZA AND SNA_RAM_CDGO=RAMO; IF SQL%NOTFOUND
- Mensaje: Error al anular el siniestro
- Tablas: AVSOS_SNSTROS
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anulación paso 1: aviso a estado '06' y pago '02'; sin fila actualizada, error.

### RN-234-B (directa, persistencia, F5)
- Descripción: Anulación en cascada, paso 2: la deuda queda con DVA_ESTDO '04', usuario y fecha de modificación. SQL%NOTFOUND se evalúa tras el bloque y cancela.
- Regla: UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_ESTDO='04', DVA_USRIO=USUARIO, DVA_FCHA_MDFCCION=SYSDATE WHERE DVA_NMRO_SLCTUD=SOLICITUD AND DVA_FCHA_MRA=FECHA_MORA; IF SQL%NOTFOUND
- Mensaje: Error al anular la deuda
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anulación paso 2: deuda a DVA_ESTDO '04' con usuario y fecha.

### RN-234-C (directa, persistencia, F5)
- Descripción: Anulación en cascada, paso 3: el caso de cobranza pasa a CSC_ESTDO_CBRANZA '03' con usuario y fecha. Solo se ejecuta si el paso de la deuda actualizó filas.
- Regla: UPDATE CASOS_CBRNZA SET CSC_ESTDO_CBRANZA='03', CSC_USRIO=USUARIO, CSC_FCHA_MDFCCION=SYSDATE WHERE CSC_NMRO_SLCTUD=SOLICITUD AND CSC_FCHA_MRA=FECHA_MORA; IF SQL%NOTFOUND
- Mensaje: Error al anular el caso en cobranza
- Tablas: CASOS_CBRNZA
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anulación paso 3: caso de cobranza a '03'.

### RN-234-D (directa, persistencia, F5)
- Descripción: Anulación en cascada, paso 4: las liquidaciones del siniestro pasan a LQT_ESTDO_LQDCION '02' con usuario y fecha. Solo falla por excepción; no valida SQL%NOTFOUND.
- Regla: UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION='02', LQT_USER=USUARIO, LQT_FCHA_MDFCCION=SYSDATE WHERE LQT_NMRO_SLCTUD=SOLICITUD AND LQT_FCHA_MRA=FECHA_MORA AND LQT_NMRO_SNSTRO=SINIESTRO AND LQT_RAM_CDGO=RAMO
- Mensaje: Error al anular las liquidaciones
- Tablas: LQDCNES_DTLLE
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Anulación paso 4: liquidaciones a '02'; no valida SQL%NOTFOUND.

### RN-047 (directa, estado, F5)
- Descripción: La propagación es secuencial y condicionada: aviso, deuda, caso de cobranza y liquidaciones. Si la deuda o el caso de cobranza no actualizan filas, se corta con error y no se siguen los pasos posteriores. Los UPDATE previos no se deshacen (rollback de sesión).
- Regla: IF ESTADO_SINIESTRO = '02' ... ELSE UPDATE AVSOS_SNSTROS; UPDATE DDAS_VGNTES_ARRNDMNTOS; IF SQL%NOTFOUND ... ELSE UPDATE CASOS_CBRNZA; IF SQL%NOTFOUND ... ELSE UPDATE LQDCNES_DTLLE
- Mensaje: Error al anular el siniestro / Error al anular la deuda / Error al anular el caso en cobranza / Error al anular las liquidaciones
- Tablas: AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS, CASOS_CBRNZA, LQDCNES_DTLLE
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Propagación secuencial y condicionada de la anulación. Hallazgo: los UPDATE previos no se deshacen ante un corte; decisión de la persona.

### RN-NEW-50 (directa, integracion, F5)
- Descripción: Al insertar un aviso, SNA POST-INSERT invoca GUARDAR_ARRENDATARIOS; cualquier excepción detiene el guardado con el mensaje de error y el SQLERRM.
- Regla: BEGIN GUARDAR_ARRENDATARIOS; EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('ERROR GUARDANDO ARRENDATARIO '||SQLERRM,'e',true)
- Mensaje: ERROR GUARDANDO ARRENDATARIO ||SQLERRM
- Tablas: DDAS_ARRNDTRIOS
- Origen: POST-INSERT (SNA) (fmt:L3749-L3770)
- Nota del clasificador: Tras insertar el aviso se ejecuta GUARDAR_ARRENDATARIOS; cualquier excepción detiene (H-22: en la forma ocurre antes de las validaciones de la deuda; en la API van antes).

### RN-NEW-51 (directa, persistencia, F5)
- Descripción: Commit implícito del bloque SNA: INSERT de un aviso nuevo. Columnas asignadas por PRE-INSERT y por captura (SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_POLIZA_SIMON).
- Regla: INSERT INTO AVSOS_SNSTROS (SNA_NMRO_SNSTRO, SNA_RAM_CDGO, SNA_CLSE_PLZA, SNA_NMRO_PLZA, SNA_NMRO_ITEM, SNA_FCHA_SNSTRO, SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_VLOR_GSTOS, SNA_VLOR_SLVMNTO_RCBRO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_FCHA_ESTDO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, SNA_NMRO_CRTFCDO, SNA_USRIO, SNA_FCHA_MDFCCION, SNA_FCHA_ULTMO_PGO, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_POLIZA_SIMON)
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: Commit implicito del bloque SNA (fmt:L3912-L3991)
- Nota del clasificador: INSERT del aviso con todas las columnas asignadas por PRE-INSERT y captura. Confianza media.

### RN-NEW-52 (directa, persistencia, F5)
- Descripción: Commit implícito del bloque SNA: UPDATE de un aviso ya registrado (el paquete permite modificarlo). Columnas actualizables según el .fmt (Update Allowed): SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON y SNA_FCHA_MDFCCION. La póliza (SNA_NMRO_PLZA, SNA_CLSE_PLZA) y el ramo (SNA_RAM_CDGO) NO son actualizables (Update Allowed = No): una vez creado el aviso no se pueden cambiar. SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR y SNA_NMROID_CBRDOR también son actualizables pero no las edita el usuario; si otra regla las asigna, esa regla las escribe. Los estados y el ítem son de otras reglas.
- Regla: UPDATE AVSOS_SNSTROS SET SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON, SNA_FCHA_MDFCCION WHERE SNA_NMRO_SNSTRO = <siniestro> AND SNA_RAM_CDGO = <ramo>
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: Commit implicito del bloque SNA (doc:L2098-L2631)
- Nota del clasificador: DA-04: el aprobador decide que el paquete permite modificar un aviso registrado. Columnas tomadas de las propiedades de los ítems del .fmt y clave de SNA_PK (SNA_NMRO_SNSTRO, SNA_RAM_CDGO) verificada en la base. Absorbe R-G1-084.

### RN-235-A (adaptada, seguridad, F6)
- Descripción: Cliente restringido en la fuente de riesgo de recibos (NITS_RET): se invoca PK_TERCEROS.CLIENTE_RESTRINGIDO por cada arrendatario antes de insertarlo en la deuda. Si ESTA = '1' se muestra el mensaje (E, FALSE) y el proceso sigue. Ante excepción se muestra MENSAJE con raise TRUE (puede ser nulo).
- Regla: Por cada arrendatario del riesgo de recibos se invoca PK_TERCEROS.CLIENTE_RESTRINGIDO; si ESTA='1' el resultado incluye el mensaje devuelto como advertencia y continúa.
- Mensaje: Mensaje devuelto por PK_TERCEROS.CLIENTE_RESTRINGIDO (MENSAJE)
- Tablas: RSGOS_RCBOS_NITS
- Origen: GUARDAR_ARRENDATARIOS (cursor NITS_RET) (fmt:L13097-L13527)
- Nota del clasificador: Hallazgo: 'E' con FALSE no bloquea; decisión pendiente de la persona. Código de módulo 'AS' y 'S' deben ser parámetro configurable.

### RN-235-B (adaptada, seguridad, F6)
- Descripción: Cliente restringido en la fuente de riesgo vigente (NITS): misma verificación que en NITS_RET, con la misma lógica de mensaje y excepción.
- Regla: Misma verificación de cliente restringido para el riesgo vigente (NITS).
- Mensaje: Mensaje devuelto por PK_TERCEROS.CLIENTE_RESTRINGIDO (MENSAJE)
- Tablas: RSGOS_VGNTES_NITS
- Origen: GUARDAR_ARRENDATARIOS (cursor NITS) (fmt:L13097-L13527)
- Nota del clasificador: Igual que R-G2-102.

### RN-235-C (adaptada, seguridad, F6)
- Descripción: Cliente restringido en los arrendatarios aprobados (solicitud sin seguro y estudiada). Aquí la verificación va antes de NRO_SOL. El fallback ARRNDTRIOS (C_ARRNDTRIOS) no verifica clientes restringidos.
- Regla: Misma verificación para arrendatarios aprobados (solicitud sin seguro y estudiada). El fallback ARRNDTRIOS no verifica restringidos.
- Mensaje: Mensaje devuelto por PK_TERCEROS.CLIENTE_RESTRINGIDO (MENSAJE)
- Tablas: ARRENDATARIOS_APROBADOS
- Origen: GUARDAR_ARRENDATARIOS (cursor ARRENDATARIOS) (fmt:L13097-L13527)
- Nota del clasificador: Igual que R-G2-102; el fallback sin verificación es un hallazgo.

### RN-237-A (directa, integracion, F6)
- Descripción: Para el primer arrendatario principal ('P') se lee la ciudad principal en PRMTROS (módulo '6', código '3', sucursal y compañía del parámetro) y se toma RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) como código Codazzi. Si falla la lectura, se detiene.
- Regla: SELECT RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) INTO COD_CODAZZI FROM PRMTROS WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA; EXCEPTION WHEN OTHERS
- Mensaje: No Se Encontro el Parametro de Ciudad Principal
- Tablas: PRMTROS
- Origen: GUARDAR_ARRENDATARIOS (TPO_NIT = 'P') (fmt:L13097-L13527)
- Nota del clasificador: Para el primer arrendatario 'P', ciudad principal de PRMTROS (módulo '6', código '3', sucursal y compañía de parámetros: configurables); COD_CODAZZI = RTRIM(SUBSTR(...,1,6)).

### RN-237-B (directa, integracion, F6)
- Descripción: Para el primer inquilino ('I') la misma lectura de ciudad principal pero sin RTRIM ni SUBSTR: COD_CODAZZI recibe PAR_RFRNCIA completo.
- Regla: SELECT PAR_RFRNCIA INTO COD_CODAZZI FROM PRMTROS WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA; EXCEPTION WHEN OTHERS
- Mensaje: No Se Encontro el Parametro de Ciudad Principal
- Tablas: PRMTROS
- Origen: GUARDAR_ARRENDATARIOS (TPO_NIT = 'I') (fmt:L13097-L13527)
- Nota del clasificador: Para el primer inquilino 'I', COD_CODAZZI = PAR_RFRNCIA completo (sin RTRIM ni SUBSTR). Hallazgo: difiere de R-G2-106; decisión de la persona.

### RN-238-A (directa, persistencia, F6)
- Descripción: Solo el primer arrendatario principal ('P', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo (tipo 'R') con la dirección de DRC; después PRINCIPAL := 'S'. Un duplicado se ignora; si no inserta fila, falla.
- Regla: IF TPO_NIT = 'P' AND PRINCIPAL = 'N' -> INSERT INTO DIRECCIONES (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO, DI_USRIO, DI_FCHA_MDFCCION, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA) VALUES (:SNA_NMRO_ITEM, 'R', :DRC.DIRECCION, COD_CODAZZI, :PARAMETER.P_CODIGO_USUARIO, SYSDATE, NULL, NULL, null, null); WHEN DUP_VAL_ON_INDEX THEN NULL
- Mensaje: No insertó la dirección de riesgo
- Tablas: DIRECCIONES
- Origen: GUARDAR_ARRENDATARIOS (TPO_NIT = 'P') (fmt:L13097-L13527)
- Nota del clasificador: El primer principal 'P' inserta la dirección de riesgo (tipo 'R') en DIRECCIONES; duplicado ignorado.

### RN-238-B (directa, persistencia, F6)
- Descripción: Si no hay principal, el primer inquilino ('I', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo, con INSERT posicional sin lista de columnas; luego PRINCIPAL := 'S'.
- Regla: ELSIF TPO_NIT = 'I' AND PRINCIPAL = 'N' -> INSERT INTO DIRECCIONES VALUES (:SNA_NMRO_ITEM, 'R', :DRC.DIRECCION, COD_CODAZZI, :PARAMETER.P_CODIGO_USUARIO, SYSDATE, NULL, NULL, null, null)
- Mensaje: No insertó la dirección de riesgo
- Tablas: DIRECCIONES
- Origen: GUARDAR_ARRENDATARIOS (TPO_NIT = 'I') (fmt:L13097-L13527)
- Nota del clasificador: Sin principal, el primer inquilino 'I' inserta la dirección de riesgo; INSERT posicional sin lista de columnas (hallazgo).

### RN-239-A (directa, estado, F6)
- Descripción: Fallback: si INSERTO = 0 tras todas las fuentes, se insertan en DDAS_ARRNDTRIOS los arrendatarios de ARRNDTRIOS por ARR_SES_NMRO = SNA_NMRO_ITEM. También se llega aquí cuando las fuentes anteriores tuvieron filas pero todas fallaron antes de INSERTO := 1.
- Regla: IF INSERTO = 0 THEN OPEN C_ARRNDTRIOS ... INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO)
- Mensaje: Error insertanto los arrendatarios a la deuda / Error1. Insertando los arrendatarios a la deuda ||SQLERRM
- Tablas: ARRNDTRIOS, DDAS_ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (C_ARRNDTRIOS) (fmt:L13097-L13527)
- Nota del clasificador: Fallback: sin inserciones previas, se insertan en DDAS_ARRNDTRIOS los de ARRNDTRIOS.

### RN-239-B (directa, validacion_campo, F6)
- Descripción: Debe quedar al menos un arrendatario en DDAS_ARRNDTRIOS para la solicitud y fecha de mora; si no, el siniestro no puede grabarse. Si la consulta del conteo falla, se informa otro error.
- Regla: SELECT COUNT(8) INTO NUMERO FROM DDAS_ARRNDTRIOS WHERE DAR_NMRO_SLCTUD = :SNA_NMRO_ITEM AND DAR_FCHA_MRA = :SNA_FCHA_SNSTRO; IF NVL(NUMERO,0) = 0
- Mensaje: No insertó registros en la tabla deudas de arrendatarios. Verificar Cargue.
- Tablas: DDAS_ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: Debe quedar al menos un arrendatario en DDAS_ARRNDTRIOS; si no, no se graba el siniestro.

### RN-240-A (directa, integracion, F6)
- Descripción: Petición de la solicitud a archivo (área '14') en el tramo de riesgo de recibos (NITS_RET): solo si NMRO_SOL no es nulo. Un duplicado se ignora; otro error detiene con el mensaje sin prefijo.
- Regla: INSERT INTO SLCTDES_ENVIAR_AREAS (SEA_CDGO_AREA, SEA_CIA_CDGO, SEA_NMRO_SLCTUD, SEA_USRIO_PIDE, SEA_USRIO, SEA_FCHA_ACTLZCION) VALUES ('14', :PARAMETER.P_CODIGO_COMPAÑIA, NMRO_SOL, :PARAMETER.P_CODIGO_USUARIO, :PARAMETER.P_CODIGO_USUARIO, SYSDATE); WHEN DUP_VAL_ON_INDEX THEN NULL
- Mensaje: Error al hacer la petición de la solicitud a archivo.||SQLERRM
- Tablas: SLCTDES_ENVIAR_AREAS
- Origen: GUARDAR_ARRENDATARIOS (cursor NITS_RET) (fmt:L13097-L13527)
- Nota del clasificador: Petición a archivo (área '14', constante configurable) en SLCTDES_ENVIAR_AREAS en el tramo de riesgo de recibos; solo si NMRO_SOL no es nulo.

### RN-240-B (directa, integracion, F6)
- Descripción: Petición a archivo (área '14') en el tramo de riesgo vigente (NITS): solo si NMRO_SOL no es nulo; duplicado ignorado; otro error con prefijo '1'.
- Regla: INSERT INTO SLCTDES_ENVIAR_AREAS ... VALUES ('14', ...); WHEN DUP_VAL_ON_INDEX THEN NULL
- Mensaje: 1Error al hacer la petición de la solicitud a archivo.||SQLERRM
- Tablas: SLCTDES_ENVIAR_AREAS
- Origen: GUARDAR_ARRENDATARIOS (cursor NITS) (fmt:L13097-L13527)
- Nota del clasificador: Petición a archivo en el tramo de riesgo vigente; solo si NMRO_SOL no es nulo.

### RN-240-C (directa, integracion, F6)
- Descripción: Petición a archivo (área '14') en el tramo de arrendatarios aprobados: se inserta sin comprobar que NMRO_SOL no sea nulo; duplicado ignorado; otro error con prefijo '2'.
- Regla: INSERT INTO SLCTDES_ENVIAR_AREAS ... VALUES ('14', ...); WHEN DUP_VAL_ON_INDEX THEN NULL
- Mensaje: 2Error al hacer la petición de la solicitud a archivo.||SQLERRM
- Tablas: SLCTDES_ENVIAR_AREAS
- Origen: GUARDAR_ARRENDATARIOS (cursor ARRENDATARIOS) (fmt:L13097-L13527)
- Nota del clasificador: Petición a archivo en el tramo de aprobados. Hallazgo: se inserta sin comprobar NMRO_SOL nulo; decisión de la persona.

### RN-NEW-54 (directa, validacion_campo, F6)
- Descripción: Errores al resolver el número de solicitud del arrendatario con NRO_SOL, según el tramo: NITS_RET '11Error consultando el último número radicado...', NITS 'Error consultando el último número radicado2', ARRENDATARIOS 'Error consultando el último número radicado1'. Todos con raise TRUE.
- Regla: EXCEPTION WHEN OTHERS en NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM)
- Mensaje: 11Error consultando el último número radicado...||sqlerrm / Error consultando el último número radicado2||sqlerrm / Error consultando el último número radicado1||sqlerrm
- Tablas: ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: Error al resolver el número de solicitud con NRO_SOL es bloqueante; los textos difieren por tramo (hallazgo cosmético).

### RN-NEW-55 (directa, persistencia, F6)
- Descripción: Cada arrendatario obtenido de riesgo de recibos, riesgo vigente, aprobados o ARRNDTRIOS se asocia a la deuda con INSERT posicional en DDAS_ARRNDTRIOS (solicitud, fecha de siniestro, tipo NIT, tipo y número de identificación, póliza, clase, ramo). Si falla o no inserta fila se detiene.
- Regla: INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO); INSERTO := 1; IF SQL%NOTFOUND
- Mensaje: Error asociando los arrendatarios === a la deuda / Error asociando los arrendatarios +++ a la deuda||SQLERRM / error asociando los arrendatarios a la deuda / error asociando los arrendatarios a la deuda||SQLERRM / error asociando los arrendatarios === a la deuda / error asociando los arrendatarios +++ a la deuda||SQLERRM
- Tablas: DDAS_ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: Asociación de cada arrendatario a la deuda con INSERT posicional en DDAS_ARRNDTRIOS; error o sin fila detiene.

### RN-NEW-56 (adaptada, estado, F6)
- Descripción: Prioridad de fuentes de arrendatarios: primero riesgo vigente (RSGOS_VGNTES_NITS); si el cursor no trae filas y INSERTO = 0, riesgo de recibos del certificado más reciente (RSGOS_RCBOS_NITS con CRTFCDOS por MAX(CER_FCHA_DSDE_ACTUAL)); luego, con GLOBAL.DIRECCION = 'S', ARRENDATARIOS_APROBADOS por ARR_SES_NMRO; por último ARRNDTRIOS.
- Regla: Prioridad de fuentes de arrendatarios: riesgo vigente, riesgo de recibos del certificado más reciente, aprobados (si la solicitud no tiene seguro y está estudiada), y por último ARRNDTRIOS.
- Mensaje: -
- Tablas: RSGOS_VGNTES_NITS, RSGOS_RCBOS_NITS, CRTFCDOS, ARRENDATARIOS_APROBADOS, ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: Depende de GLOBAL.DIRECCION; pasa a condición calculada.

### RN-NEW-57 (directa, calculo, F6)
- Descripción: NRO_SOL resuelve la solicitud del arrendatario en ARRNDTRIOS: si la solicitud del siniestro no es su propia principal (PRINCIPAL != SES) busca con ARR_SES_NMRO = principal y ARR_ESTDO = 'A'; si es la misma, con ARR_SES_NMRO = SES y ARR_ESTDO = 'V'. Si no halla, informa (I, FALSE) y devuelve NULL. Con principal nula, PRINCIPAL != SES es desconocido y cae al ELSE.
- Regla: SELECT ARR_SES_NMRO INTO PRINCIPAL FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = SES; IF PRINCIPAL != SES ... ARR_ESTDO = 'A' ELSE ... arr_estdo = 'V'
- Mensaje: No encontro arrendatario principal / No encontro arrendatario cuando son diferentes / No encontro arrendatario cuando son iguales
- Tablas: ARRNDTRIOS
- Origen: NRO_SOL (fmt:L13574-L13617)
- Nota del clasificador: NRO_SOL resuelve la solicitud del arrendatario con ARR_ESTDO 'A' o 'V' según principal; si no halla, advierte y devuelve NULL (hallazgo con principal nula).

### RN-NEW-87 (directa, persistencia, F12)
- Descripción: Los ítems DVA_DIAS_DSFSE y DVA_VLOR_DSFSE pertenecen a la tabla base DDAS_VGNTES_ARRNDMNTOS (bloque DVA). Se guardan en el commit implicito del bloque cuando el usuario los modifica (el valor de desfase se calcula y edita en pantalla).
- Regla: UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_DIAS_DSFSE, DVA_VLOR_DSFSE WHERE clave (DVA_NMRO_SLCTUD, DVA_FCHA_MRA)
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: Commit implicito del bloque DVA (doc:L5664)
- Nota del clasificador: Persistencia de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE en la deuda. Confianza media.

### RN-150 (directa, precondicion, F15)
- Descripción: Tras el POST, el aviso (cabecera DDAS_VGNTES_ARRNDMNTOS y AVSOS_SNSTROS) debe existir (VALIDAR_DVA = 'N'); si no, no se continúa. El mensaje usa SQLERRM de una sentencia anterior (normalmente ORA-0000).
- Regla: IF VALIDAR_DVA = 'N' THEN ... ELSE MOSTRAR_MENSAJE(...)
- Mensaje: Error creando el aviso del siniestro.<SQLERRM>
- Tablas: DDAS_VGNTES_ARRNDMNTOS, AVSOS_SNSTROS
- Origen: KEY-COMMIT (fmt:L359-L363)
- Nota del clasificador: Tras persistir, la cabecera de la deuda y el aviso deben existir; si no, error. Hallazgo: el mensaje usa SQLERRM de una sentencia anterior.

### RN-NEW-59 (directa, persistencia, F9)
- Descripción: Alta de amparo por el commit implícito del bloque AMS. Columnas INS según TABLE USAGES: las de clave y herencia las fija PRE-INSERT (R-G3-008 a R-G3-011); AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO y AMS_ESTDO también se insertan. AMS_VLOR_PGDO se fija en 0 en PRE-INSERT y la columna es NOT NULL, así que se inserta. AMS_CLSE_PLZA y AMS_NMRO_PLZA son ítems del bloque y NO son columnas de AMPROS_SNSTROS: la póliza se guarda en AVSOS_SNSTROS.
- Regla: INSERT INTO AMPROS_SNSTROS (AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_NMRO_CRTFCDO, AMS_CDGO_CAUSA, AMS_NMRO_ITEM, AMS_USRIO, AMS_FCHA_MDFCCION, AMS_FCHA_MRA, AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO, AMS_VLOR_PGDO, AMS_ESTDO)
- Mensaje: -
- Tablas: AMPROS_SNSTROS
- Origen: Commit implicito del bloque AMS (doc:L3470-L3830)
- Nota del clasificador: DA-02: corregida contra la base real. Se quitaron AMS_CLSE_PLZA y AMS_NMRO_PLZA (no existen en la tabla) y se agregó AMS_VLOR_PGDO (NOT NULL, valor 0).

### RN-NEW-60 (directa, persistencia, F9)
- Descripción: Actualizacion de amparo por el commit implicito del bloque AMS: solo se actualizan valor avisado, valor constituido y estado (TABLE USAGES: SEL INS UPD). Clave inferida de los globals CG$AMS_* (siniestro, ramo, codigo de amparo).
- Regla: UPDATE AMPROS_SNSTROS SET AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO, AMS_ESTDO WHERE AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_CDGO_AMPRO
- Mensaje: -
- Tablas: AMPROS_SNSTROS
- Origen: Commit implicito del bloque AMS (doc:L3470-L3830)
- Nota del clasificador: UPDATE del amparo: solo valor avisado, constituido y estado. Confianza media.

### RN-NEW-61 (directa, persistencia, F9)
- Descripción: Borrado de amparo por el commit implicito del bloque AMS (Delete Allowed = Yes, permiso DEL en TABLE USAGES). Restringido por RN-104 (conceptos VSN) y por las FK VSN_AMS_FK, VPE_AMS_FK, VLD_AMS_FK y VAJ_AMS_FK (RN-107). AMS no define KEY-DELREC propio.
- Regla: DELETE FROM AMPROS_SNSTROS WHERE AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_CDGO_AMPRO
- Mensaje: -
- Tablas: AMPROS_SNSTROS
- Origen: Commit implicito del bloque AMS (doc:L3470-L3830)
- Nota del clasificador: DELETE del amparo (Delete Allowed=Yes), restringido por RN-039 y las FK de RN-107. Confianza media.

### RN-105-A (adaptada, integracion, F9)
- Descripción: Despues de insertar el amparo, si GLOBAL.INSERTAR_RECUPERACION = 'S' (la activa PR_BUSCAR_RSGOS_VGNTES en retiro con mas de un periodo) se invoca INSERTAR_RECUPERACION con los dias y el valor de desfase de DVA (detalle de la unidad en F12).
- Regla: Tras insertar el amparo, si la carga automática activó la recuperación (retiro con más de un período), se invoca INSERTAR_RECUPERACION con los días y el valor de desfase de la deuda (detalle en F12).
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: POST-INSERT (AMS) (fmt:L5518-L5527)
- Nota del clasificador: Depende de GLOBAL.INSERTAR_RECUPERACION; pasa a condición calculada. Confianza media.

### RN-105-B (adaptada, validacion_campo, F9)
- Descripción: Cualquier excepcion en el POST-INSERT de AMS (incluida INSERTAR_RECUPERACION) se captura con WHEN OTHERS y se muestra como error con raise, con el prefijo ' 2 ' antes de SQLERRM.
- Regla: Cualquier error al insertar el amparo (incluida la recuperación) deshace la transacción y devuelve error genérico; SQLERRM solo se registra internamente.
- Mensaje:  2 ||SQLERRM
- Tablas: -
- Origen: POST-INSERT (AMS) (fmt:L5518-L5527)
- Nota del clasificador: Manejador genérico con prefijo ' 2 ' de la forma.

### RN-078-B (directa, persistencia, F12)
- Descripción: Edicion manual de DVA_VLOR_DSFSE: se hace upsert solo del concepto RE01 (amparo '01') en VLRES_SNSTROS con valor avisado = DVA_VLOR_DSFSE y periodos = DVA_DIAS_DSFSE/30. Si el UPDATE no encuentra fila se inserta con VSN_LQDCION '02', VSN_ESTDO '02', constituido 0 y fecha de reporte SYSDATE. Esta lógica se implementa una sola vez, aquí: los triggers copiados en SNA_POLIZA_SIMON no se portan (H-05).
- Regla: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = :DVA_VLOR_DSFSE, VSN_PRDOS = :DVA_DIAS_DSFSE/30, VSN_USRIO, VSN_FCHA_MDFCCION = SYSDATE WHERE VSN_CNCPTO_VLOR = 'RE01' AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
- Mensaje: No se pudo actualizar el valor por recuperación. / No se pudo ingresar el valor por recuperación.
- Tablas: VLRES_SNSTROS
- Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) (fmt:L2853-L2926)
- Nota del clasificador: DA-10 (H-05): el upsert de RE01 vive solo en DVA_VLOR_DSFSE; no se porta la copia de SNA_POLIZA_SIMON.

### RN-079-B (directa, persistencia, F12)
- Descripción: CALCULAR_DESFASE hace upsert de cada concepto de recuperacion en VLRES_SNSTROS: UPDATE de VSN_VLOR_AVSDO, VSN_PRDOS, VSN_USRIO y VSN_FCHA_MDFCCION; si SQL%NOTFOUND inserta la fila completa.
- Regla: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = V_VALOR, VSN_PRDOS = :DVA_DIAS_DSFSE/30, VSN_USRIO, VSN_FCHA_MDFCCION WHERE VSN_CNCPTO_VLOR = REC AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS) VALUES (REC,:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',V_VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,:DVA_DIAS_DSFSE/30)
- Mensaje: No se pudo actualizar el valor por recuperación. / No se pudo ingresar el valor por recuperación.
- Tablas: VLRES_SNSTROS
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: Upsert de cada concepto de recuperación en VLRES_SNSTROS. Usuario por parámetro de entrada.

### RN-202 (directa, persistencia, F12)
- Descripción: INSERTAR_RECUPERACION(DIAS, VALOR): si el concepto RE01 (amparo '01') ya existe en VLRES_SNSTROS lo actualiza (valor avisado = VALOR, periodos = ROUND(DIAS/30), usuario, fecha de modificacion); si no, lo inserta con VSN_LQDCION '02', VSN_ESTDO '02', VSN_VLOR_CNSTTDO 0, VSN_FCHA_RPRTE SYSDATE y VSN_PRDOS = DIAS/30 sin redondeo.
- Regla: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = VALOR, VSN_PRDOS = ROUND(DIAS/30), VSN_USRIO, VSN_FCHA_MDFCCION = SYSDATE WHERE VSN_CNCPTO_VLOR = 'RE01' AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS) VALUES ('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,DIAS/30)
- Mensaje: No se pudo actualizar el valor por recuperación. / No se pudo ingresar el valor por recuperación.
- Tablas: VLRES_SNSTROS
- Origen: INSERTAR_RECUPERACION (fmt:L13532-L13569)
- Nota del clasificador: INSERTAR_RECUPERACION: upsert de RE01. Hallazgo (gotcha 2 F12, R-G5-014): UPDATE usa ROUND(DIAS/30) e INSERT usa DIAS/30 sin redondeo; decisión de la persona.

### RN-NEW-86 (directa, integracion, F11,F12)
- Descripción: Despues de insertar un concepto VSN, si hay valor de desfase en la deuda (DVA_VLOR_DSFSE distinto de 0) se invoca CALCULAR_DESFASE.
- Regla: IF :DVA_VLOR_DSFSE != 0 THEN CALCULAR_DESFASE
- Mensaje: -
- Tablas: VLRES_SNSTROS, VLRES_DDAS
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: Tras insertar un concepto VSN, si DVA_VLOR_DSFSE <> 0 se ejecuta CALCULAR_DESFASE.

### RN-173-A (directa, persistencia, F11)
- Descripción: Recuperacion mensual en POST-UPDATE: para conceptos 'S' con avisado mayor al constituido y concepto base definido, se actualiza el concepto base (VPR_VLOR_BSE) del amparo en VLRES_SNSTROS con liquidacion '02': avisado = avisado - constituido y constituido = avisado - constituido. Si no existe fila (SQL%NOTFOUND) se inserta con VSN_LQDCION '02', VSN_ESTDO '02', constituido = (avisado - constituido)/VSN_PRDOS, fecha de reporte = SNA_FCHA_AVSO y VSN_PRDOS del concepto actual. Luego se guarda el valor mensual en AMNTOS_SNSTROS.AMN_VLOR_FRA = (avisado - constituido)/VSN_PRDOS del aumento del concepto en SNA_FCHA_SNSTRO.
- Regla: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO, VSN_VLOR_CNSTTDO = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO) WHERE VSN_NMRO_SNSTRO = :AMS_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE AND VSN_CDGO_AMPRO = :AMS_CDGO_AMPRO AND VSN_RAM_CDGO = :AMS_RAM_CDGO AND VSN_LQDCION = '02'; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS); UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
- Mensaje: No inserto el registro para la recuperación mensual. / Error insertando el registro para la recuperación mensual.‖SQLERRM / Error actualizando el registro para la recuperación mensual en amntos_snstros.‖SQLERRM
- Tablas: VLRES_SNSTROS, AMNTOS_SNSTROS
- Origen: POST-UPDATE (VSN) (fmt:L6394-L6588)
- Nota del clasificador: Recuperación mensual en actualización: upsert del concepto base con liquidación '02' y AMN_VLOR_FRA en AMNTOS_SNSTROS.

### RN-173-B (directa, persistencia, F11)
- Descripción: Recuperacion mensual en POST-INSERT: el INSERT de VLRES_SNSTROS con VPR_VLOR_BSE es incondicional (no hace UPDATE previo) y el valor mensual se guarda con UPDATE de AMNTOS_SNSTROS.AMN_VLOR_FRA = (avisado - constituido)/VSN_PRDOS en el aumento del concepto. Doc indica las mismas condiciones que POST-UPDATE (concepto 'S', avisado mayor que constituido, aviso normal).
- Regla: INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS) VALUES (:VPR_VLOR_BSE, ..., '02', :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO, ...); UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
- Mensaje: No inserto el registro para la recuperación mensual. / Error insertando el registro para la recuperación mensual.‖SQLERRM / Error actualizando el registro para la recuperación mensual en amntos_snstros.‖SQLERRM
- Tablas: VLRES_SNSTROS, AMNTOS_SNSTROS
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: Recuperación mensual en inserción: INSERT incondicional del concepto base y AMN_VLOR_FRA. Confianza media.

### RN-174-A (directa, persistencia, F11)
- Descripción: Los conceptos de canon ('01') y cuota ('02') se registran en AMNTOS_SNSTROS (aumentos) en POST-INSERT para manejar los casos antiguos con valores distintos en Indemnizaciones y Seguro. Valores: siniestro, ramo, amparo, fecha de aumento = SNA_FCHA_SNSTRO, solicitud = SNA_NMRO_ITEM, fecha de mora, concepto, AMN_VLOR, AMN_VLOR_FRA = 0, usuario y fecha de actualizacion. Si falla, aborta.
- Regla: IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN INSERT INTO AMNTOS_SNSTROS (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
- Mensaje: Error insertando en amntos_snstros ‖sqlerrm
- Tablas: AMNTOS_SNSTROS
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: Conceptos '01' y '02' se registran en AMNTOS_SNSTROS en el alta (casos antiguos con valores distintos en Indemnizaciones y Seguro).

### RN-175 (directa, calculo, F11)
- Descripción: Si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos y ninguno es cero, el siniestro se marca como aumento (SNA_DSCRPCION_ESTDO = 'A') y se inserta el aumento del mes 1 con DRV_VLOR2 en SNA_FCHA_SNSTRO con AMN_VLOR_FRA 0. Si VSN_PRDOS = 2 se inserta tambien el mes 2 con DRV_VLOR1 - DRV_VLOR2 en ADD_MONTHS(SNA_FCHA_SNSTRO,1). En otro caso se inserta una sola fila con VSN_VLOR_CNSTTDO / VSN_PRDOS. Todo dentro de conceptos '01'/'02'.
- Regla: (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) AND (:DRV_VLOR1<>0 AND :DRV_VLOR2<>0) => :SNA.SNA_DSCRPCION_ESTDO := 'A'; mes 2 si :VSN.VSN_PRDOS = 2
- Mensaje: Error insertando en amntos_snstros ‖sqlerrm
- Tablas: AMNTOS_SNSTROS
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: Si DRV_VLOR1 y DRV_VLOR2 son distintos y no cero, aviso con marca 'A' y aumentos de mes 1 y mes 2 (si PRDOS=2); en otro caso una fila.

### RN-176-A (directa, calculo, F11)
- Descripción: En POST-UPDATE, si cambio el valor avisado (AMS.SVE_VSN_VLOR_AVSDO != VSN_VLOR_AVSDO) y el concepto es '01' o '02' con aviso de aumento ('A'), el usuario decidio no pagar el aumento: se actualiza el aumento inicial (SNA_FCHA_SNSTRO) con AMN_VLOR = el menor de avisado y constituido dividido por VSN_PRDOS (avisado si es menor o igual al constituido; constituido en otro caso) y se elimina el aumento del mes siguiente (ADD_MONTHS(SNA_FCHA_SNSTRO,1)). Sin verificar SQL%NOTFOUND (gotcha 2).
- Regla: :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') AND :SNA.SNA_DSCRPCION_ESTDO = 'A' => UPDATE AMNTOS_SNSTROS SET AMN_VLOR = (VSN_VLOR_AVSDO o VSN_VLOR_CNSTTDO)/VSN_PRDOS; DELETE AMNTOS_SNSTROS WHERE AMN_FCHA_AMNTO = ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1) AND AMN_CNCPTO = :VSN.VSN_CNCPTO_VLOR
- Mensaje: Error actualizando el registro en amntos_snstros. / Error eliminando el registro en amntos_snstros.
- Tablas: AMNTOS_SNSTROS
- Origen: POST-UPDATE (VSN) (fmt:L6394-L6588)
- Nota del clasificador: Al cambiar el avisado con marca 'A', se actualiza el aumento inicial con el menor entre avisado y constituido y se borra el del mes siguiente. Sin verificar SQL%NOTFOUND.

### RN-176-B (directa, calculo, F11)
- Descripción: Rama sin aumento (SNA_DSCRPCION_ESTDO distinto de 'A') de POST-UPDATE para conceptos '01'/'02' con cambio de valor avisado: solo actualiza AMNTOS_SNSTROS.AMN_VLOR del aumento inicial con el menor entre avisado y constituido dividido por VSN_PRDOS (avisado si es menor o igual al constituido). No borra el mes siguiente.
- Regla: :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') AND NVL(:SNA.SNA_DSCRPCION_ESTDO,'x') != 'A' => UPDATE AMNTOS_SNSTROS SET AMN_VLOR = ...
- Mensaje: Error actualizando el registro en amntos_snstros.
- Tablas: AMNTOS_SNSTROS
- Origen: POST-UPDATE (VSN) (fmt:L6394-L6588)
- Nota del clasificador: Sin marca 'A': solo se actualiza AMN_VLOR del aumento inicial; no borra el mes siguiente.

### RN-177 (directa, persistencia, F11)
- Descripción: Los conceptos de recuperacion mensual RM01 / RM02 actualizan AMN_VLOR_FRA del aumento del canon ('01') / cuota ('02') cuando el aviso es normal (SNA_DSCRPCION_ESTDO NULL). En POST-UPDATE el valor es VSN_VLOR_AVSDO; en POST-INSERT es VSN_VLOR_AVSDO - VSN_VLOR_CNSTTDO. El mensaje dice 'insertando' aunque es un UPDATE.
- Regla: IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = ... WHERE AMN_CNCPTO = '01' AND AMN_FCHA_AMNTO = :SNA.SNA_FCHA_SNSTRO (RM02 igual con AMN_CNCPTO = '02')
- Mensaje: Error insertando el registro para la recuperación mensual en amntos_snstros.
- Tablas: AMNTOS_SNSTROS
- Origen: POST-UPDATE (VSN) | POST-INSERT (VSN) (fmt:L6394-L6588, fmt:L6592-L6820)
- Nota del clasificador: RM01/RM02 actualizan AMN_VLOR_FRA del aumento del canon o cuota en aviso normal; el mensaje dice 'insertando' pero es UPDATE.

### RN-183-A (adaptada, persistencia, F11)
- Descripción: Borrado de concepto VSN: se salvan los valores previos, se llama FU_BORRA_CONCEPTO_DEUDA (ramo, amparo, siniestro, solicitud, concepto; codigo no visible) y si devuelve TRUE se ejecutan en orden FU_BORRA_AMNTOS, FU_BORRA_LIQ y, si el concepto es 'RE01', se reinician DVA_DIAS_DSFSE y DVA_VLOR_DSFSE a 0; luego delete_record (DELETE de VLRES_SNSTROS) y se restan los valores previos de los acumulados AMS_, SNA_ y SUM_SNA_ (avisado y constituido). Si la funcion devuelve FALSE aborta.
- Regla: Al borrar un concepto de valor, registro valida con FU_BORRA_CONCEPTO_DEUDA (función de base de datos existente) e invoca la limpieza de aumentos y de liquidaciones del paquete de liquidación (dueña de la lógica: R-G1-069, R-G1-072, R-G1-073 y R-G1-074). Registro conserva el reinicio de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE a 0 si el concepto es 'RE01', el borrado de la fila de VLRES_SNSTROS y la resta del valor avisado y constituido del concepto en los totales persistidos del amparo (AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO) y del aviso (SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO). Los sumarios SUM_SNA_* son de pantalla y no aplican. Si la función devuelve FALSE se rechaza con 'No se Pudo Borrar la Deuda'.
- Mensaje: No se Pudo Borrar la Deuda
- Tablas: VLRES_SNSTROS, VLRES_DDAS, AMNTOS_SNSTROS, VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES
- Origen: KEY-DELREC (VSN) (fmt:L6946-L7018)
- Nota del clasificador: DA-01: liquidación es dueña de FU_BORRA_AMNTOS y FU_BORRA_LIQ; registro solo las invoca.

### RN-229 (adaptada, persistencia, F11)
- Descripción: POST-DELETE de VSN llama PR_BORRA_VALOR, que elimina de VLRES_SNSTROS el concepto base (VPR_VLOR_BSE) del amparo con VSN_LQDCION = '02' (Mantis G.G.M. 23/02/2011: se quito el filtro por tipo de liquidacion 04) y borra de VLRES_LQDCION las filas del periodo SNA_PRDO y concepto del valor cuando tienen detalle LQDCNES_DTLLE en estado '01'. El filtro VLQ_TPO_LQDCION = '04' esta comentado. Sin manejo de excepciones.
- Regla: Después de borrar un concepto de valor, registro invoca PR_BORRA_VALOR del paquete de liquidación (dueña de la lógica: R-G1-070 y R-G1-071: borra el concepto base de recuperación con VSN_LQDCION = '02' y las filas de VLRES_LQDCION del período). Registro no reimplementa esos DELETE.
- Mensaje: -
- Tablas: VLRES_SNSTROS, VLRES_LQDCION, LQDCNES_DTLLE
- Origen: POST-DELETE (VSN) | PR_BORRA_VALOR (fmt:L6389-L6390, fmt:L10834-L10859)
- Nota del clasificador: DA-01: liquidación es dueña de PR_BORRA_VALOR; registro solo la invoca.

### RN-NEW-93 (directa, persistencia, F11)
- Descripción: Commit implicito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): INSERT de la fila nueva con las claves heredadas de AMS, concepto, periodos, valores avisado y constituido, tipo de liquidacion, fecha de reporte, estado, usuario y fecha de modificacion; UPDATE de la fila existente por su clave (ramo, amparo, siniestro, concepto); DELETE al borrar el registro (KEY-DELREC). Las columnas de fechas VSN_FCHA_DSDE y VSN_FCHA_HSTA del bloque no se confirman como columnas de base de datos en la documentacion.
- Regla: INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION)
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: Commit implicito del bloque VSN (doc:L4938)
- Nota del clasificador: INSERT de VLRES_SNSTROS con claves del amparo, períodos, valores, liquidación, estado y auditoría. VSN_FCHA_DSDE/HSTA no se confirman como columnas. Confianza media.

### RN-NEW-94 (directa, persistencia, F11)
- Descripción: Commit implicito del bloque VSN: UPDATE VLRES_SNSTROS de los totales y periodos del concepto editado.
- Regla: UPDATE VLRES_SNSTROS SET VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_MDFCCION WHERE VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_NMRO_SNSTRO = :VSN_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: Commit implicito del bloque VSN (doc:L4938)
- Nota del clasificador: UPDATE de períodos y totales del concepto editado. Confianza media.

### RN-NEW-95 (directa, persistencia, F11)
- Descripción: Commit implicito del bloque VSN: DELETE VLRES_SNSTROS de la fila del concepto al borrar el registro (delete_record en KEY-DELREC), que se ejecuta al guardar.
- Regla: DELETE FROM VLRES_SNSTROS WHERE VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_NMRO_SNSTRO = :VSN_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR
- Mensaje: -
- Tablas: VLRES_SNSTROS
- Origen: Commit implicito del bloque VSN (doc:L4938)
- Nota del clasificador: DELETE de la fila del concepto al borrar; precedido por las validaciones de R-G5-053 a R-G5-056. Confianza media.

### RN-080 (directa, persistencia, F12)
- Descripción: Mantis 67821 (GGM 18/10/2018): CALCULAR_DESFASE tambien refleja cada concepto RE01/RE02 en VLRES_DDAS para que el recibo de caja lo despliegue. UPDATE de VLD_VLOR_CNSTTDO, VLD_USRIO y VLD_FCHA_MDFCCION con WHERE por concepto, siniestro y amparo '01' (sin solicitud ni fecha de mora); si SQL%NOTFOUND inserta con origen 'G', pagado compania 0, pagado afianzado 0 y VLD_NMRO_PGOS = 0.
- Regla: UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = V_VALOR, VLD_USRIO, VLD_FCHA_MDFCCION WHERE VLD_CNCPTO_VLOR = REC AND VLD_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VLD_CDGO_AMPRO = '01'; IF SQL%NOTFOUND INSERT INTO VLRES_DDAS (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO, VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION, VLD_ORGEN, VLD_NMRO_PGOS) VALUES (:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_RAM_CDGO,REC,:SNA_NMRO_SNSTRO,'01',0,V_VALOR,0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,'G',0)
- Mensaje: No se pudo actualizar el valor por recuperación EN VLRES_DDAS. / No se pudo ingresar el valor por recuperación. en vlres_ddas
- Tablas: VLRES_DDAS
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: Mantis 67821: refleja RE01/RE02 en VLRES_DDAS (origen 'G'); UPDATE sin solicitud ni mora en el WHERE (hallazgo).

### RN-178 (adaptada, persistencia, F11)
- Descripción: Mantis 55286 (GGM 13/06/2017): en POST-INSERT, todo concepto del siniestro en VLRES_SNSTROS debe tener su fila en VLRES_DDAS. Si falta (cuenta por solicitud, fecha de siniestro y concepto), se inserta desde VLRES_SNSTROS: valor constituido para conceptos con VPR_ESTDO_CNTA = 'S' y avisado en los demas; pagado compania 0, pagado afianzado 0, origen 'G' y VLD_NMRO_PGOS = 2. En error informa (tipo E, FALSE), hace CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION sin abortar. El POST-UPDATE visible no incluye este cursor.
- Regla: Todo concepto del siniestro debe tener fila en VLRES_DDAS (valor constituido si VPR_ESTDO_CNTA='S', avisado en los demás; origen 'G', VLD_NMRO_PGOS=2). Ante error, deshacer la transacción y devolver error.
- Mensaje: Error insertando en vlres_ddas.   ‖concepto‖' '‖sqlerrm
- Tablas: VLRES_DDAS, VLRES_SNSTROS, VLRES_PRDCTO
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) con mensaje 'E' y FALSE pasa a rollback y error (Mantis 55286). Constantes 'G' y 2 configurables.

### RN-NEW-102 (adaptada, integracion, F15)
- Descripción: Antes de generar la deuda se ejecuta VALIDAR_CUOTA (reglas en liquidación). VALIDA_CNCPTO_SIN no se implementa: en la forma es inoperante (H-06) y se decidió replicar lo que hace hoy, que es no insertar nada.
- Regla: Antes de generar la deuda (FU_ACTUALIZA_DEUDA, R-G6-012), registro invoca VALIDAR_CUOTA del paquete de liquidación (dueña de la lógica: R-G1-034 y R-G1-036). No se invoca VALIDA_CNCPTO_SIN: se replica lo que hace hoy la forma (H-06, DA-06).
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (fmt:L359-L362)
- Nota del clasificador: DA-01: liquidación es dueña de VALIDAR_CUOTA; registro solo la invoca antes de la deuda. DA-06: VALIDA_CNCPTO_SIN no se implementa.

### RN-151 (directa, integracion, F15)
- Descripción: Tras VALIDAR_CUOTA y VALIDA_CNCPTO_SIN (F13) la deuda debe generarse correctamente: FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) debe retornar TRUE; si no, se limpia la forma. Si VALIDAR_DEUDA <> 'N' se muestra 'Error creando deuda.'||SQLERRM.
- Regla: IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN IF VALIDAR_DEUDA = 'N' ... ELSE
- Mensaje: La Deuda no se Genero, Intente Salvar Nuevamente
- Tablas: VLRES_DDAS
- Origen: KEY-COMMIT (fmt:L360-L364)
- Nota del clasificador: FU_ACTUALIZA_DEUDA debe retornar TRUE tras VALIDAR_CUOTA y VALIDA_CNCPTO_SIN (F13); si no, 'La Deuda no se Genero'.

### RN-152 (directa, precondicion, F15)
- Descripción: Debe existir al menos un registro en VLRES_DDAS de la solicitud y fecha de mora. El mensaje concatena sqlerrm que no corresponde a un error en ese punto. Cualquier excepción del bloque muestra 'error consultando valores deudas de la solicitud '||sqlerrm.
- Regla: SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(NUMERO,0) = 0
- Mensaje: No se creó la deuda del siniestro. Consulte al administrador del sistema. <sqlerrm>
- Tablas: VLRES_DDAS
- Origen: KEY-COMMIT (fmt:L365-L376)
- Nota del clasificador: Debe existir al menos un registro en VLRES_DDAS de la solicitud y mora. Hallazgo: el mensaje concatena sqlerrm sin error.

### RN-NEW-104 (adaptada, precondicion, F15)
- Descripción: Un siniestro debe tener al menos un concepto de valor. En la forma, VALIDAR_DEUDA devuelve 'S' cuando no hay filas en VLRES_SNSTROS del siniestro y el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique' (GGM 15/02/2011) nunca se mostraba porque está después del RETURN. Hoy el usuario recibe 'Error la deuda del siniestro no fue creada' y se borra la deuda.
- Regla: Al guardar, si el siniestro no tiene ningún concepto en VLRES_SNSTROS se rechaza la operación con el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique'. Es el resultado que la forma produce hoy (la deuda no se crea y se descarta), con el mensaje de la intención original.
- Mensaje: No puede borrar todos los conceptos del siniestro. Verifique
- Tablas: DDAS_VGNTES_ARRNDMNTOS, VLRES_SNSTROS, VLRES_DDAS
- Origen: VALIDAR_DEUDA (fmt:L14619-L14663)
- Nota del clasificador: DA-07: decisión del aprobador (H-07): rechazar el siniestro sin conceptos con el mensaje original.

### RN-154 (directa, calculo, F15)
- Descripción: Si se insertó ajuste de canon, la deuda del concepto '01' aumenta en VR_DIF_CANON * VSN_PRDOS; igual para la cuota (concepto '02', VR_DIF_CUOTA) si INSERTA_CUOTA = 'S'. El WHERE usa :SNA_NMRO_ITEM y :SNA_FCHA_SNSTRO como solicitud y mora.
- Regla: IF INSERTA_CANON = 'S' THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS) WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO AND VLD_CNCPTO_VLOR = '01'; IF INSERTA_CUOTA = 'S' THEN (idéntico con VR_DIF_CUOTA y '02')
- Mensaje: Error actualizando la deuda .<sqlerrm>
- Tablas: VLRES_DDAS
- Origen: KEY-COMMIT (fmt:L437-L470)
- Nota del clasificador: Si se insertó ajuste de canon o cuota, la deuda '01'/'02' aumenta en diferencia * VSN_PRDOS. Confianza media; el WHERE usa SNA_NMRO_ITEM y SNA_FCHA_SNSTRO.

### RN-NEW-96 (directa, persistencia, F15)
- Descripción: FU_ACTUALIZA_DEUDA, borrado previo: suma VLD_VLOR_PGDO_AFNZDO como total ya pagado y borra de VLRES_DDAS los conceptos cuyo VPR_ESTDO_CNTA no sea 'D' y que no tengan recibo en ESTADO_CTA_RCBOS/PRDCTO_RCDO. Un error pone el resultado en FALSE.
- Regla: DELETE FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_FCHA_MRA = FCHA_MRA AND VLD_CNCPTO_VLOR NOT IN (SELECT VPR_CDGO FROM VLRES_PRDCTO WHERE VPR_ESTDO_CNTA = 'D') AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO WHERE EST_SLCTUD = VLD_NMRO_SLCTUD AND EST_FCHA_MRA = VLD_FCHA_MRA AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = VLD_CNCPTO_VLOR)
- Mensaje: Error borrando la deuda <sqlerrm>
- Tablas: VLRES_DDAS, VLRES_PRDCTO, ESTADO_CTA_RCBOS, PRDCTO_RCDO
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: FU_ACTUALIZA_DEUDA: borra de VLRES_DDAS los conceptos sin recibo cuyo VPR_ESTDO_CNTA no es 'D'; suma lo pagado afianzado previo; un error devuelve FALSE.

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

### RN-NEW-99 (directa, persistencia, F15)
- Descripción: FU_ACTUALIZA_DEUDA, upsert (solo si VALOR > 0): UPDATE suma VALOR a VLD_VLOR_CNSTTDO (WHERE sin VLD_FCHA_MRA); si no existe fila, INSERT en VLRES_DDAS con pagado = VALOR_PGDO_AFNZDO, usuario de entrada (P_USUARIO; la forma guardaba USER de la base), SYSDATE, origen 'G' y VLD_NMRO_PGOS = 1 (otras unidades usan 0 y 2). INSERT posicional: en el diseño usar lista de columnas.
- Regla: IF VALOR > 0 THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + VALOR WHERE VLD_RAM_CDGO = VSN_RAM_CDGO AND VLD_CDGO_AMPRO = VSN_CDGO_AMPRO AND VLD_NMRO_SNSTRO = VSN_NMRO_SNSTRO AND VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_CNCPTO_VLOR = VSN_CNCPTO_VLOR; IF SQL%NOTFOUND THEN INSERT INTO VLRES_DDAS VALUES (NMRO_SLCTUD,FCHA_MRA,VSN_RAM_CDGO,VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,0,VALOR,VALOR_PGDO_AFNZDO,P_USUARIO,SYSDATE,'G',1)
- Mensaje: Error insertando la deuda para el concepto <concepto> <SQLERRM> / Error actualizando la deuda para el concepto <concepto> <SQLERRM>
- Tablas: VLRES_DDAS
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: DA-08 (H-23): se guarda el usuario de entrada en VLD_USRIO y no el usuario de la base. Pendientes de diseño: UPDATE sin VLD_FCHA_MRA en el WHERE y VLD_NMRO_PGOS = 1 frente a 0 y 2 en otras unidades.

### RN-NEW-100 (directa, precondicion, F15)
- Descripción: FU_ACTUALIZA_DEUDA, verificación final (Mantis 24735, GGM 25/03/2014): si tras reconstruir no hay filas en VLRES_DDAS (cuenta con :DVA_NMRO_SLCTUD y :DVA_FCHA_MRA, no con los parámetros) retorna FALSE y muestra error con TRUE.
- Regla: SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(NUMERO,0) = 0 THEN RESUL := FALSE
- Mensaje: No se genero la deuda. Salga de la forma e ingrese nuevamente el siniestro <sqlerrm>
- Tablas: VLRES_DDAS
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: Mantis 24735: sin filas en VLRES_DDAS tras reconstruir devuelve FALSE y error. Hallazgo: cuenta con :DVA_* y no con los parámetros.

### RN-174-B (adaptada, integracion, F11)
- Descripción: Despues de insertar un concepto '01' o '02' se invoca PR_ENVIA_LIQUIDACION (sin manejador de excepcion propio; la excepcion general del trigger muestra ' 1 '||SQLERRM y aborta).
- Regla: Tras insertar un concepto '01' o '02', el paquete de registro invoca la generación de liquidación del paquete de liquidación (dueña de la lógica: R-G1-041 y R-G1-042 a R-G1-048). Registro no reimplementa PR_ENVIA_LIQUIDACION y propaga el error del paquete de liquidación como rechazo con mensaje genérico.
- Mensaje:  1 ‖SQLERRM
- Tablas: VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: DA-01: liquidación es dueña de PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION; registro solo las invoca.

### RN-NEW-91 (adaptada, integracion, F11)
- Descripción: En POST-UPDATE, si cambio el valor avisado y el concepto es '01' o '02', se invoca PR_CAMBIA_LIQUIDACION cuando el aviso es de aumento ('A') y PR_ENVIA_LIQUIDACION en otro caso. Cualquier excepcion se reemplaza por un mensaje generico y aborta.
- Regla: Si cambia el valor avisado de un concepto '01' o '02', registro invoca el cambio de liquidación del paquete de liquidación cuando el aviso es de aumento (SNA_DSCRPCION_ESTDO = 'A') y la generación de liquidación en otro caso (dueña de la lógica: R-G1-040). Registro no reimplementa PR_CAMBIA_LIQUIDACION ni PR_ENVIA_LIQUIDACION; cualquier error se devuelve como rechazo con mensaje genérico.
- Mensaje: ERROR EN PR_ENVIA_LIQUIDACION
- Tablas: -
- Origen: POST-UPDATE (VSN) (fmt:L6394-L6588)
- Nota del clasificador: DA-01: liquidación es dueña de PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION; registro solo las invoca.

### RN-179 (adaptada, persistencia, F11)
- Descripción: Mantis 70916 (GGM 02/01/2019): en POST-INSERT el siniestro nuevo se registra en SNSTROS_NUEVOS (sin esta fila no se generaba el pago en SIMON). Insert posicional: fecha de pago, poliza, item, fecha de siniestro, numero de siniestro, ramo, '01', 'S', usuario, SYSDATE. El duplicado (DUP_VAL_ON_INDEX) se ignora. Otro error: informa (E, FALSE), CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION. El COMMIT esta comentado (JRIO 20/06/2019). Se intenta en cada concepto insertado.
- Regla: El siniestro nuevo se registra en SNSTROS_NUEVOS (fecha de pago, póliza, item, mora, siniestro, ramo, '01', 'S', usuario de entrada, SYSDATE); duplicado se ignora; otro error deshace la transacción y devuelve error.
- Mensaje: Error insertando en snstros nuevos.‖sqlerrm
- Tablas: SNSTROS_NUEVOS
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: CLEAR_FORM y PRESENTACION pasan a rollback y error (Mantis 70916). Se intenta por cada concepto insertado y el COMMIT está comentado (JRIO 2019).

### RN-180 (directa, calculo, F11)
- Descripción: Al final de POST-UPDATE, si el siniestro ya no tiene ningun concepto '01' en VLRES_SNSTROS, el siniestro nuevo se marca como tipo 'R' (recuperacion) en SNSTROS_NUEVOS.
- Regla: SELECT COUNT(8) INTO TIPO_SNSTRO FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = '01'; IF NVL(TIPO_SNSTRO,0) = 0 THEN UPDATE SNSTROS_NUEVOS SET SNV_TIPO_SNSTRO = 'R' WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
- Mensaje: Error actualizando el tipo de siniestro.‖sqlerrm
- Tablas: VLRES_SNSTROS, SNSTROS_NUEVOS
- Origen: POST-UPDATE (VSN) (fmt:L6394-L6588)
- Nota del clasificador: Sin conceptos '01' restantes, el siniestro nuevo pasa a tipo 'R' en SNSTROS_NUEVOS.

### RN-155-A (directa, integracion, F15)
- Descripción: Se obtiene el responsable de cobro del siniestro (SNA_NMROID_CBRDOR, SNA_TPOID_CBRDOR) y el número de alistamiento, uniendo AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO y DEUDAS_CLIENTES (GGM 23/06/2011). NO_DATA_FOUND y otros errores limpian la forma.
- Regla: SELECT SNA_NMROID_CBRDOR,SNA_TPOID_CBRDOR,NUMERO_ALISTAMIENTO INTO V_ID_RESPONSABLE,V_TIPO_ID_RESPONSABLE,V_ALISTA FROM AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO OA, DEUDAS_CLIENTES DE WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA AND DE.NUMERO_OBLIGACION = SNA_NMRO_ITEM AND DE.FECHA_INICIO_SINIESTRO = SNA_FCHA_SNSTRO AND DE.SECUENCIA_DEUDA = OA.SECUENCIA_DEUDA
- Mensaje: No existe el siniestro  / Error Trayendo los datos del cobrador en SAI.<sqlerrm>
- Tablas: AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO, DEUDAS_CLIENTES
- Origen: KEY-COMMIT (fmt:L471-L489)
- Nota del clasificador: Responsable de cobro y número de alistamiento (AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO, DEUDAS_CLIENTES); errores limpian la forma en el original.

### RN-155-B (directa, persistencia, F15)
- Descripción: El responsable de cobro se copia a CARPETA_UBICACION (tipo e id responsable, usuario y fecha de modificación) por número de alistamiento. Si V_ERROR = 'N' informa éxito. Esta actualización se hace aquí porque dejarla en el paquete de ubicación exige un rollback (GGM 23/06/2011).
- Regla: UPDATE CARPETA_UBICACION SET TIPO_ID_RESPONSABLE = V_TIPO_ID_RESPONSABLE, ID_RESPONSABLE = V_ID_RESPONSABLE, USUARIO_MODIFICACION = :PARAMETER.P_CODIGO_USUARIO, FECHA_MODIFICACION = SYSDATE WHERE NUMERO_ALISTAMIENTO = V_ALISTA; IF :V_ERROR = 'N' THEN MOSTRAR_MENSAJE('INFORMACION ACTUALIZADA','I',FALSE)
- Mensaje: INFORMACION ACTUALIZADA (I) / Error actualizando la ubicación del siniestro.<sqlerrm>
- Tablas: CARPETA_UBICACION
- Origen: KEY-COMMIT (fmt:L490-L508)
- Nota del clasificador: UPDATE de CARPETA_UBICACION con el responsable de cobro; usuario por parámetro; el aviso 'INFORMACION ACTUALIZADA' pasa a resultado exitoso.

### RN-162 (adaptada, estado, F16)
- Descripción: El siniestro queda objetado por cobertura de indemnización si el vencimiento del límite es menor o igual a la fecha de mora (si es el mismo día también se objeta). Mensaje informativo con FALSE: no detiene el guardado.
- Regla: Si el vencimiento del límite <= mora, el resultado incluye la advertencia 'El siniestro quedara Objetado por Cobertura de Indemnización.. <fecha>' y se procede a objetar.
- Mensaje: El siniestro quedara Objetado por Cobertura de Indemnización..  <FCHA_VENC_LIM>
- Tablas: -
- Origen: KEY-COMMIT (tramo límites de cobertura) (fmt:L399-L414)
- Nota del clasificador: Mensaje 'I' con FALSE; igual día también objeta.

### RN-163 (adaptada, integracion, F16)
- Descripción: La objeción se hace con PKG_OBJETAR_SUBSANAR.PRC_OBJETAR (solicitud, siniestro, mora, amparo '01', ramo de configuración CNF_RAMO (hoy '12'), estado del siniestro, deducción 0, '03', 'S', OUT VMENSAJE). Un VMENSAJE no nulo cancela el guardado (CLEAR_FORM y PRESENTACION). El mensaje de error concatena sqlerrm en lugar de VMENSAJE. Significado de los parámetros '03' y 'S' no visible.
- Regla: Invocar PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(solicitud, siniestro, mora, amparo '01', ramo CNF_RAMO, estado, 0, '03', 'S', OUT VMENSAJE); si VMENSAJE no es nulo, deshacer la transacción y devolver error.
- Mensaje: Error al Objetar el Siniestro. <sqlerrm>
- Tablas: -
- Origen: KEY-COMMIT (tramo límites de cobertura) (fmt:L399-L414)
- Nota del clasificador: DA-14: el ramo '12' pasa a configuración.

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

### RN-167 (adaptada, integracion, F17)
- Descripción: Si PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA devuelve mensaje, el siniestro no se crea (JRIO 26/06/2019, manejo de errores): mensaje E con FALSE, CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION; el flujo continúa hasta el COMMIT final con la forma limpiada. El COMMIT tras la llamada está comentado.
- Regla: Si PRC_INGRESO_RESERVA devuelve mensaje, deshacer la transacción, no crear el siniestro y devolver error 'Error al Ingresar Reserva del Siniestro. <mensaje> No Se Crea Siniestro.'.
- Mensaje: Error al Ingresar Reserva del Siniestro. <VMENSAJE> No se Crea Siniestro.
- Tablas: -
- Origen: KEY-COMMIT (tramo reservas MABO) (fmt:L627-L657)
- Nota del clasificador: CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION pasan a rollback y error; la forma usa 'E' con FALSE y continúa hasta el COMMIT final.

### RN-NEW-49 (adaptada, persistencia, F5)
- Descripción: Tras ANULAR_SINIESTRO el botón ejecuta COMMIT inmediato, sin confirmación, y luego muestra el mensaje de éxito con tipo 'E' y FALSE (solo informa). El OUT MENSAJE nunca se consulta y se pasa :SNA_FCHA_PGO como FECHA_PAGO, que ANULAR_SINIESTRO no usa.
- Regla: La API de anulación ejecuta ANULAR_SINIESTRO y confirma la transacción sin pedir confirmación; devuelve código de resultado exitoso con 'El siniestro ha sido anulado'. No usa FECHA_PAGO ni consulta el OUT MENSAJE.
- Mensaje: El siniestro ha sido anulado
- Tablas: -
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) (fmt:L1141-L1154)
- Nota del clasificador: Hallazgo: la forma muestra el éxito con tipo 'E'. COMMIT inmediato, decisión de la persona.

### RN-158 (adaptada, integracion, F15)
- Descripción: Único COMMIT activo al final de KEY-COMMIT (los internos fueron comentados por JRIO 26/06/2019); después GO_BLOCK('DVA') y GO_ITEM('DVA_NMRO_SLCTUD'). Tras errores con MOSTRAR_MENSAJE(...,FALSE) el flujo continúa hasta este COMMIT con la forma ya limpiada.
- Regla: La API confirma la transacción una sola vez al final; ante errores previos deshace y no confirma.
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (fmt:L658-L666)
- Nota del clasificador: COMMIT final y navegación de pantalla (JRIO 26/06/2019 comentó los internos).

Código fuente de la forma (solo para aclarar un detalle puntual): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS\sources\pack_index.md
