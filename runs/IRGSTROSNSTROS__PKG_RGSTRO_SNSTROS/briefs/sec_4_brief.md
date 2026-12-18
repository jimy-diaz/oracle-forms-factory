# Brief de la sección 4: ADMSISA.PKG_RGSTRO_SNSTROS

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

### PRC_CARGAR_PERIODO_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: RIESGO_PERIODO_ACTUAL: amparo basico B del riesgo vigente, valores por concepto y periodo 1; defaults causa 01 y estado 02.
- Reglas: RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A
- Llama a: PRC_SET_ERROR

### PRC_CARGAR_PERIODO_RECIBOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: RIESGO_PERIODO_ANTERIOR: amparo basico y valores del riesgo de recibos; en modo mixto promedia ponderado y llena el periodo 2.
- Reglas: RN-NEW-70, RN-120-B
- Llama a: PRC_SET_ERROR

### PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Variante R: concepto de recuperacion VPR_VLOR_RCPRCION, constituidos en 0, solo avisado.
- Reglas: RN-NEW-71
- Llama a: PRC_SET_ERROR

### PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Mora anterior a la vigencia sin recibo: retiro interpretado, recibo del mes siguiente, o estudio de la solicitud.
- Reglas: RN-114, RN-NEW-63, RN-NEW-64
- Llama a: PRC_CARGAR_PERIODO_VIGENTE, PRC_CARGAR_PERIODO_RECIBOS, PRC_CARGAR_ESTUDIO_SOLICITUD

### PRC_RESOLVER_CARGA_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Con riesgo vigente: carga del vigente si la mora >= vigencia; sin amparo basico marca A y reparte vigente y recibos; mixto o todo de recibos.
- Reglas: RN-111, RN-112, RN-113-A, RN-113-B
- Llama a: PRC_CARGAR_PERIODO_VIGENTE, PRC_CARGAR_PERIODO_RECIBOS, PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO

### PRC_RESOLVER_CARGA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Retiro: periodos = TRAER_PERIODOS(fecha de retiro); con mas de uno pasa a recuperacion, VSN_PRDOS 2 y desfase del concepto 01.
- Reglas: RN-117-A, RN-117-B
- Llama a: PRC_CARGAR_FECHA_RETIRO, PRC_CARGAR_PERIODO_CONTABLE, PRC_CARGAR_PERIODO_RECIBOS, PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION

### PRC_AJUSTAR_MORA_A_PERIODO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si la mora es anterior al inicio del primer periodo y no es modo mixto, la mora pasa al inicio del periodo.
- Reglas: RN-119
- Llama a: -

### PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UP_VLDAR_RGSTRO_SNSTRO en polizas individuales: vigencia SIMON a la mora (lectura de POLIZAS_SIMON); recorta a un periodo si HSTA1 supera la vigencia final.
- Reglas: RN-NEW-82, RN-NEW-83, RN-NEW-66
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_RECALCULAR_CONCEPTO_UNICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: PR_VALIDA_CONCEPTO: recalcula un concepto manual segun vigente o recibos y tarifa M u otra; advierte seguro no vigente.
- Reglas: RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75
- Llama a: PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO, PRC_AGREGAR_ADVERTENCIA

### PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: CONCEPTO_PERIODO_ACTUAL y CONCEPTO_PERIODO_ANTERIOR: periodo 1 y 2 de un concepto; dias = periodos x 30 si tarifa M, 1 en otro caso.
- Reglas: RN-126-A, RN-126-B
- Llama a: PRC_SET_ERROR

### PRC_RECARGAR_POR_CAMBIO_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA: periodos con TRAER_PERIODOS(mora) solo en amparo no adicional; reparto vigente y recibos; variantes del cambio de mora.
- Reglas: RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79
- Llama a: PRC_CARGAR_PERIODO_CONTABLE, PRC_CARGAR_FECHA_AUMENTO_RIESGO, PRC_CARGAR_PERIODO_VIGENTE, PRC_CARGAR_PERIODO_RECIBOS, PRC_CARGAR_ESTUDIO_SOLICITUD

### PRC_AJUSTAR_PRIMER_MES_FRACCIONADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de mora con 1 periodo, VLDO N, mora >= dia 15 del mes anterior y dia distinto de 01: primer mes de 30 dias y segundo vacio.
- Reglas: RN-087
- Llama a: -

### PRC_DECIDIR_RECORTE_PERIODOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Maximo 2 periodos: fraccionado (dia de mora <> 1) o no; excepcion por rango de solicitud y rol; con PERIODOS > 2 compara el periodo contable.
- Reglas: RN-128-A, RN-129, RN-132
- Llama a: PRC_RECORTAR_FRACCIONADO_CIERRE, PRC_RECORTAR_FRACCIONADO_ANTERIOR, PRC_RECORTAR_NO_FRACCIONADO, PRC_SET_ERROR

### PRC_AJUSTAR_ACUMULADOS_RECORTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ajuste de acumulados constituido y avisado en el recorte fraccionado segun marca A (una sola vez para las dos ramas).
- Reglas: RN-128-C
- Llama a: -

### PRC_RECORTAR_FRACCIONADO_CIERRE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fraccionado con vencimiento a 2 meses en o despues del dia 15 del mes siguiente: 1 periodo de 30 dias o 2 de 60.
- Reglas: RN-128-B
- Llama a: PRC_AJUSTAR_ACUMULADOS_RECORTE

### PRC_RECORTAR_FRACCIONADO_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Fraccionado con vencimiento anterior al dia 15: 2 periodos de 60 dias o 30+30 con aumento; bisiesto, desfase y reubicacion.
- Reglas: RN-128-D, RN-130, RN-131, RN-133
- Llama a: PRC_AJUSTAR_ACUMULADOS_RECORTE

### PRC_RECORTAR_NO_FRACCIONADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: No fraccionado (mora dia 1) con mas de 2 periodos: recorte a 2, acumulados y desfase del concepto 01.
- Reglas: RN-128-E, RN-128-F
- Llama a: -

### PRC_CARGAR_ARRENDATARIOS_FUENTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Prioridad de fuentes: riesgo vigente, riesgo de recibos del certificado mas reciente, aprobados si no tiene seguro y fue estudiada.
- Reglas: RN-NEW-56
- Llama a: PRC_LOG

### PRC_CARGAR_ARRENDATARIOS_FALLBACK(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si ninguna fuente inserto, usa ARRNDTRIOS por ARR_SES_NMRO (sin verificar restringidos).
- Reglas: RN-239-A
- Llama a: PRC_LOG

### PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: PK_TERCEROS.CLIENTE_RESTRINGIDO por arrendatario de riesgo de recibos, vigente y aprobados; ESTA = 1 advierte y continua.
- Reglas: RN-235-A, RN-235-B, RN-235-C
- Llama a: PRC_AGREGAR_ADVERTENCIA, PRC_LOG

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
- [sección 4] PRC_CARGAR_PERIODO_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_CARGAR_PERIODO_RECIBOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RESOLVER_CARGA_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RESOLVER_CARGA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_AJUSTAR_MORA_A_PERIODO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RECALCULAR_CONCEPTO_UNICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RECARGAR_POR_CAMBIO_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_AJUSTAR_PRIMER_MES_FRACCIONADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_DECIDIR_RECORTE_PERIODOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_AJUSTAR_ACUMULADOS_RECORTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RECORTAR_FRACCIONADO_CIERRE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RECORTAR_FRACCIONADO_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_RECORTAR_NO_FRACCIONADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_CARGAR_ARRENDATARIOS_FUENTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_CARGAR_ARRENDATARIOS_FALLBACK(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 4] PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)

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
- D-06: RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION por enlace PSAI_PSAIJ.WORLD) dentro de la misma transaccion. PROPUESTA ACEPTADA: Un DBA debe confirmar que la escritura remota en CARPETA_UBICACION es aceptable y como queda el COMMIT distribuido. Tambien POLIZAS_SIMON se lee por otro enlace (RN-NEW-82).
- D-10: Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA), SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR, CGDV$ y CGFK$ (de la forma). PROPUESTA ACEPTADA: F_POLIZA_PROVISORIA es unidad interna de la forma: reimplementar con la rutina SIM_* solo si existe en la base; confirmar nombre y firma antes de generar.

## Reglas a implementar

### RN-087 (directa, calculo, F11)
- Descripción: Con cambio de fecha de mora (CAMBIO_FECHA = 'S'), un periodo (VSN_PRDOS = 1) y VLDO = 'N', si la mora es mayor o igual al dia 15 del mes anterior y su dia no es '01' (fraccionados que pagan un solo mes): primer mes DRV_FCHA_DSDE1 = mora, DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1)-1, DRV_DIAS1 = 30; segundo mes DRV_FCHA_DSDE2 y DRV_FCHA_HSTA2 NULL y DRV_DIAS2 = 0.
- Regla: :GLOBAL.CAMBIO_FECHA = 'S' AND :VSN_PRDOS = 1 AND :GLOBAL.VLDO = 'N' AND :DVA_FCHA_MRA >= TO_DATE('15/'||TO_CHAR(add_months(SYSDATE,-1),'MM/YYYY'),'DD/MM/YYYY') AND TO_CHAR(:DVA_FCHA_MRA,'DD') != '01'
- Mensaje: -
- Tablas: -
- Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) (fmt:L7283-L7326)
- Nota del clasificador: Cambio de mora con 1 período y VLDO='N' con mora >= día 15 del mes anterior y día distinto de '01': primer mes de 30 días y segundo vacío.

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

### RN-125 (adaptada, estado, F10)
- Descripción: Si la mora es anterior a la vigencia actual, no hay recibo a la fecha de mora, el mes siguiente no está en el vigente y tampoco hay recibo en el mes siguiente, se informa que el seguro no estaba vigente en la mora (mensaje informativo, no aborta).
- Regla: Si ni la mora ni el mes siguiente tienen vigencia ni recibo, el resultado incluye la advertencia 'El seguro no esta Vigente en la Fecha de Mora'; continúa.
- Mensaje: El seguro no esta Vigente en la Fecha de Mora
- Tablas: RSGOS_RCBOS
- Origen: PR_VALIDA_CONCEPTO (fmt:L10544-L10546)
- Nota del clasificador: Mensaje 'I' con FALSE pasa a advertencia.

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

### RN-127 (adaptada, calculo, F10)
- Descripción: En el cambio de fecha de mora (modo actualización) el número de períodos no es GLOBAL.PERIODOS sino el calculado con TRAER_PERIODOS(mora) (Mantis 67825). El cálculo solo se hace si GLOBAL.ADICIONALES = 'N'. Antes se reinician GLOBAL.GENERA = 'S', GLOBAL.YA_GENERO = 'S', retirada = 'N' y los acumulados AMS_VLOR_*, SNA_VLOR_*, DRV_VLOR_*, SUM_SNA_VLOR_* en 0.
- Regla: En el cambio de fecha de mora los períodos son TRAER_PERIODOS(mora), no el valor por defecto; solo para amparo no adicional. El modo generación y los acumulados en 0 son estado interno del paquete.
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12425-L12438)
- Nota del clasificador: GLOBAL.ADICIONALES, GENERA y YA_GENERO son estado de pantalla (Mantis 67825).

### RN-128-A (directa, calculo, F10)
- Descripción: El máximo indemnizable es de 2 períodos. Si PERIODOS >= 2 y el día de la mora es distinto de 1 (siniestro fraccionado) se recortan los períodos de los conceptos VSN y se calcula el desfase; si no, con PERIODOS > 1 (mora día 1) se recortan solo cuando PERIODOS > 2. Ambas ramas se omiten para las solicitudes exceptuadas (RN-129).
- Regla: IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA,'DD')) != 1 THEN ... ELSIF PERIODOS > 1 THEN ... IF PERIODOS > 2 THEN
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12535-L12537, fmt:L12759-L12768)
- Nota del clasificador: Máximo indemnizable de 2 períodos; recorte según siniestro fraccionado (mora día distinto de 1) o no.

### RN-128-B (directa, calculo, F10)
- Descripción: Siniestro fraccionado cuyo vencimiento a 2 meses cae en o después del día 15 del mes siguiente al actual (ADD_MONTHS(mora,2) >= 15 del mes de SYSDATE+1): se recorren los conceptos VSN. Con PERIODOS = 2 se deja 1 período de 30 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,1)-1) y se vacía el período 2. Con PERIODOS mayor se deja 2 períodos de 60 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,2)-1), también sin período 2, solo si el período contable no ha cerrado (regla RN-132).
- Regla: if add_months(:dva_fcha_mra,2) >= to_date('15'||to_char(last_day(sysdate)+1,'mmyyyy'),'ddmmyyyy') then LOOP IF PERIODOS = 2 THEN :VSN_PRDOS := 1; :VSN.DRV_DIAS1 := 30; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1; :VSN.DRV_DIAS2 := 0; :VSN.DRV_VLOR2 := 0 ELSE ... :VSN_PRDOS := 2; :VSN.DRV_DIAS1 := 60; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12543-L12567)
- Nota del clasificador: Fraccionado con vencimiento a 2 meses en o después del día 15 del mes siguiente: 1 período de 30 días (PERIODOS=2) o 2 de 60 días.

### RN-128-C (directa, calculo, F10)
- Descripción: Ajuste de acumulados en el recorte del siniestro fraccionado (ambas ramas): si SNA_DSCRPCION_ESTDO != 'A', VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO se reducen en DRV_VLOR_CNSTTDO * (PERIODOS - 2). Con aumento ('A'), si el concepto es '01' los acumulados constituidos se ponen en 0 y luego se suman DRV_VLOR_CNSTTDO * VSN_PRDOS. En ambos casos AMS_/SNA_/SUM_SNA_VLOR_AVSDO = su valor constituido. El código está duplicado literalmente en las dos ramas del fraccionado.
- Regla: IF :SNA_DSCRPCION_ESTDO != 'A' THEN :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO - (:DRV_VLOR_CNSTTDO * (PERIODOS - 2)) ELSE IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_CNSTTDO := 0 END IF; :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO + (:DRV_VLOR_CNSTTDO * :VSN_PRDOS); :AMS_VLOR_AVSDO := :AMS_VLOR_CNSTTDO
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12570-L12597)
- Nota del clasificador: Ajuste de acumulados del recorte fraccionado según marca 'A'; código duplicado literalmente en dos ramas.

### RN-128-D (directa, calculo, F10)
- Descripción: Siniestro fraccionado cuyo vencimiento a 2 meses es anterior al día 15 del mes siguiente (ELSE de la regla de cierre): se recorren los conceptos con VSN_PRDOS = 2. Sin aumento (SNA_DSCRPCION_ESTDO nulo o distinto de 'A'): DRV_FCHA_HSTA1 = DSDE1 + 2 meses - 1, DRV_DIAS1 = 60 y período 2 vacío. Con aumento ('A'): DRV_FCHA_DSDE1 = mora, HSTA1 = DSDE1 + 1 mes - 1, DRV_DIAS1 = 30, DRV_DIAS2 = 30. Si existe período 2, DSDE2 = HSTA1 + 1 y HSTA2 = DSDE2 + 1 mes - 1. Aplican después los ajustes de acumulados (RN-128), desfase (RN-130) y reubicación (RN-131).
- Regla: else go_block('vsn'); LOOP :VSN_PRDOS := 2; IF :SNA_DSCRPCION_ESTDO IS NULL OR :SNA_DSCRPCION_ESTDO != 'A' THEN :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1; :VSN.DRV_DIAS1 := 60 ELSE :VSN.DRV_FCHA_DSDE1 := :DVA_FCHA_MRA; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1; :VSN.DRV_DIAS1 := 30; :VSN.DRV_DIAS2 := 30
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12648-L12756)
- Nota del clasificador: Fraccionado con vencimiento anterior al día 15 del mes siguiente: 2 períodos de 60 días (o 30+30 con aumento 'A'). Confianza media.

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

### RN-129 (adaptada, seguridad, F10)
- Descripción: Excepción hardcodeada: las solicitudes del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE a CNF_SOLICITUD_EXCEPCION_HASTA; en la forma 1900000 a 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION; en la forma GLOBAL.ROL = '9') no se recortan (rama null). La excepción aparece dos veces, en la rama de siniestro fraccionado y en la de no fraccionado.
- Regla: Las solicitudes dentro del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE y CNF_SOLICITUD_EXCEPCION_HASTA, hoy 1900000 y 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION, hoy '9') no se recortan a 2 períodos. El rol viene del usuario de entrada.
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12536-L12538, fmt:L12762-L12764)
- Nota del clasificador: DA-14: rol y rango de solicitudes pasan a configuración. Valores actuales: rol '9', rango 1900000 a 1930000.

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

### RN-132 (directa, estado, F10)
- Descripción: En el siniestro fraccionado con PERIODOS > 2, si el período contable (V_PRDO, formato MMYYYY, devuelto por TRAER_PERIODOS) es posterior al mes actual se recortan a 2 períodos; en otro caso se rechaza pidiendo consultar al administrador. CORRECCIÓN (H-11): en la forma V_PRDO nunca se asignaba, la comparación era nula y siempre se rechazaba; ahora se asigna y el recorte funciona como la forma pretendía. El mensaje concatena PERIODOS y DRV_FCHA_DSDE1.
- Regla: IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM')) THEN ... ELSE MOSTRAR_MENSAJE('Consulte al administrador del sistema # Periodos: '||periodos||' '||:VSN.DRV_FCHA_DSDE1,'E',TRUE)
- Mensaje: Consulte al administrador del sistema # Periodos: <periodos> <DRV_FCHA_DSDE1>
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12557-L12567)
- Nota del clasificador: DA-17 (H-11): decisión del aprobador: asignar el período contable para activar el recorte a 2 períodos. Cambia el comportamiento actual (hoy siempre rechaza con PERIODOS > 2 en fraccionados).

### RN-133 (directa, calculo, F10)
- Descripción: Año bisiesto (Mantis 42975, GGM 26/02/2016): si el fin del período 2 (DRV_FCHA_HSTA2) cae en febrero y F_ESBISIESTO devuelve 'S', se suma un día. Aparece en dos puntos de la rama del fraccionado sin cierre cercano (al calcular DSDE2/HSTA2 y al reubicar el período).
- Regla: IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN :VSN.DRV_FCHA_HSTA2 := :VSN.DRV_FCHA_HSTA2 + 1
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA (fmt:L12671-L12673, fmt:L12735-L12737)
- Nota del clasificador: Año bisiesto (Mantis 42975): suma un día si HSTA2 cae en febrero y F_ESBISIESTO='S'.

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

### RN-239-A (directa, estado, F6)
- Descripción: Fallback: si INSERTO = 0 tras todas las fuentes, se insertan en DDAS_ARRNDTRIOS los arrendatarios de ARRNDTRIOS por ARR_SES_NMRO = SNA_NMRO_ITEM. También se llega aquí cuando las fuentes anteriores tuvieron filas pero todas fallaron antes de INSERTO := 1.
- Regla: IF INSERTO = 0 THEN OPEN C_ARRNDTRIOS ... INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO)
- Mensaje: Error insertanto los arrendatarios a la deuda / Error1. Insertando los arrendatarios a la deuda ||SQLERRM
- Tablas: ARRNDTRIOS, DDAS_ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (C_ARRNDTRIOS) (fmt:L13097-L13527)
- Nota del clasificador: Fallback: sin inserciones previas, se insertan en DDAS_ARRNDTRIOS los de ARRNDTRIOS.

### RN-NEW-56 (adaptada, estado, F6)
- Descripción: Prioridad de fuentes de arrendatarios: primero riesgo vigente (RSGOS_VGNTES_NITS); si el cursor no trae filas y INSERTO = 0, riesgo de recibos del certificado más reciente (RSGOS_RCBOS_NITS con CRTFCDOS por MAX(CER_FCHA_DSDE_ACTUAL)); luego, con GLOBAL.DIRECCION = 'S', ARRENDATARIOS_APROBADOS por ARR_SES_NMRO; por último ARRNDTRIOS.
- Regla: Prioridad de fuentes de arrendatarios: riesgo vigente, riesgo de recibos del certificado más reciente, aprobados (si la solicitud no tiene seguro y está estudiada), y por último ARRNDTRIOS.
- Mensaje: -
- Tablas: RSGOS_VGNTES_NITS, RSGOS_RCBOS_NITS, CRTFCDOS, ARRENDATARIOS_APROBADOS, ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: Depende de GLOBAL.DIRECCION; pasa a condición calculada.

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

### RN-NEW-66 (directa, integracion, F10)
- Descripción: Al terminar la carga, si IBUSCA_POLIZA devolvió resultado (V_RESUL), se invoca UP_VLDAR_RGSTRO_SNSTRO. La llamada está fuera del IF GLOBAL.ADICIONALES = 'N', por lo que también se ejecuta con amparos adicionales.
- Regla: IF V_RESUL THEN UP_VLDAR_RGSTRO_SNSTRO; END IF
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10372-L10374)
- Nota del clasificador: Al terminar la carga, si IBUSCA_POLIZA resolvió se ejecuta UP_VLDAR_RGSTRO_SNSTRO (también con amparos adicionales).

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

### RN-NEW-75 (directa, calculo, F10)
- Descripción: PR_VALIDA_CONCEPTO para solicitud sin riesgo vigente (posible retiro): si hay recibo a la fecha de mora se carga el concepto desde recibos con VSN_PRDOS períodos. No calcula retiro ni recuperación (diferencia con PR_BUSCAR_RSGOS_VGNTES). El cursor de recibos no se cierra.
- Regla: ELSE OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:VSN_PRDOS)
- Mensaje: -
- Tablas: RSGOS_RCBOS, RSGOS_RCBOS_AVLOR
- Origen: PR_VALIDA_CONCEPTO (fmt:L10554-L10560)
- Nota del clasificador: PR_VALIDA_CONCEPTO sin riesgo vigente: con recibo a la mora carga el concepto desde recibos con VSN_PRDOS; no calcula retiro ni recuperación. Cursor sin cerrar.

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

## Código fuente de la forma citado por las reglas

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10388-L10564 | PR_VALIDA_CONCEPTO
PROCEDURE PR_VALIDA_CONCEPTO IS
BEGIN
DECLARE
   CURSOR C_SRSGOS_VGNTES IS SELECT * FROM 
          RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
    
   CURSOR C_SRSGOS_RCBOS(FECHA_RECIBO DATE) IS SELECT * FROM 
          RSGOS_RCBOS WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
          AND  RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO ;
      

   CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2,P_RVL_NMRO_PLZA NUMBER,
                 P_RVL_NMRO_ITEM NUMBER,P_RVL_CLSE_PLZA VARCHAR2,P_RVL_CDGO_AMPRO VARCHAR2,
                 P_RVL_CNCPTO_VLOR VARCHAR2 ) IS 
                 SELECT  * FROM RSGOS_VGNTES_AVLOR
                  WHERE RVL_RAM_CDGO    =P_RVL_RAM_CDGO   AND
                        RVL_NMRO_PLZA   =P_RVL_NMRO_PLZA  AND 
                        RVL_NMRO_ITEM   =P_RVL_NMRO_ITEM  AND
                        RVL_CLSE_PLZA   =P_RVL_CLSE_PLZA  AND
                        RVL_CDGO_AMPRO  =P_RVL_CDGO_AMPRO AND 
                        RVL_CNCPTO_VLOR =P_RVL_CNCPTO_VLOR ;

   CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO VARCHAR2,P_RAV_NMRO_ITEM  NUMBER,
                 P_RAV_NMRO_CRTFCDO  NUMBER,P_RAV_NMRO_PLZA NUMBER,P_RAV_CLSE_PLZA VARCHAR2,
                 P_RAV_RAM_CDGO VARCHAR2,P_RAV_CNCPTO_VLOR VARCHAR2 ) IS 
                 SELECT * FROM RSGOS_RCBOS_AVLOR
                  WHERE RAV_CDGO_AMPRO   = P_RAV_CDGO_AMPRO             
                  AND RAV_NMRO_ITEM      = P_RAV_NMRO_ITEM                  
                  AND RAV_NMRO_CRTFCDO   = P_RAV_NMRO_CRTFCDO            
                  AND RAV_NMRO_PLZA      = P_RAV_NMRO_PLZA             
                  AND RAV_CLSE_PLZA      = P_RAV_CLSE_PLZA            
                  AND RAV_RAM_CDGO       = P_RAV_RAM_CDGO 
                  AND RAV_CNCPTO_VLOR    = P_RAV_CNCPTO_VLOR;           
   
   P_RSGOS_VGNTES_AVLOR C_SRSGOS_VGNTES_AVLOR%ROWTYPE;  
   P_RSGOS_VGNTES       C_SRSGOS_VGNTES%ROWTYPE;  
   P_RSGOS_RCBOS        C_SRSGOS_RCBOS%ROWTYPE; 
   P_RSGOS_RCBOS_AVLOR  C_SRSGOS_RCBOS_AVLOR%ROWTYPE; 
   FCHA_SIGUIENTE       DATE;
   DIAS                 NUMBER(4);
   NUM_PERIODOS         NUMBER(4);

PROCEDURE  CONCEPTO_PERIODO_ACTUAL(FCHA_DSDE DATE,PRDOS NUMBER) IS
BEGIN

  OPEN  C_SRSGOS_VGNTES_AVlOR(:SNA_RAM_CDGO,:SNA_NMRO_PLZA,:DVA_NMRO_SLCTUD,:SNA_CLSE_PLZA,
                                    :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR);
  FETCH C_SRSGOS_VGNTES_AVLOR INTO P_RSGOS_VGNTES_AVLOR; 
  IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
     :VSN_PRDOS                 := PRDOS;
     :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
     :VSN.DRV_ASGRDO            := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
     :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO*PRDOS;
     :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
     :VSN.DRV_FCHA_DSDE1        := FCHA_DSDE;
     :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(FCHA_DSDE,PRDOS)-1;

     IF :AMS.TAP_TPO_TSA = 'M' THEN
        :VSN.DRV_DIAS1             := PRDOS *30;
        :VSN.DRV_VLOR1             := :VSN.DRV_VLOR_CNSTTDO ; 
     ELSE
        :VSN.DRV_DIAS1             := 1;
        :VSN.DRV_VLOR1             := :VSN.DRV_VLOR_CNSTTDO;  
     END IF; 
  END IF;
  CLOSE  C_SRSGOS_VGNTES_AVLOR;
END;


PROCEDURE  CONCEPTO_PERIODO_ANTERIOR(FCHA_DSDE DATE,PRDOS NUMBER) IS
BEGIN
    OPEN  C_SRSGOS_RCBOS_AVlOR(:AMS_CDGO_AMPRO ,P_RSGOS_RCBOS.RIR_NMRO_ITEM ,
                 P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO ,P_RSGOS_RCBOS.RIR_NMRO_PLZA ,
                 P_RSGOS_RCBOS.RIR_CLSE_PLZA ,
                 P_RSGOS_RCBOS.RIR_RAM_CDGO,:VSN_CNCPTO_VLOR);
     FETCH C_SRSGOS_RCBOS_AVLOR INTO P_RSGOS_RCBOS_AVLOR; 
     IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
        :VSN.DRV_VLOR_CNSTTDO      := (:VSN.DRV_VLOR_CNSTTDO *:VSN_PRDOS)+(P_RSGOS_RCBOS_AVLOR.RAV_VLOR*PRDOS); 
        :VSN_PRDOS  := :VSN_PRDOS   + PRDOS;   
        :VSN.DRV_VLOR_CNSTTDO  := :VSN.DRV_VLOR_CNSTTDO /:VSN_PRDOS;
        :VSN.VSN_VLOR_CNSTTDO      := :VSN.VSN_VLOR_CNSTTDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR* PRDOS);
        :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
        :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
        :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,PRDOS)-1;  
        IF :AMS.TAP_TPO_TSA = 'M' THEN  
           :VSN.DRV_DIAS2             := PRDOS *30;
           :VSN.DRV_VLOR2             := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;  
        ELSE
           :VSN.DRV_DIAS2             := 1;
           :VSN.DRV_VLOR2             := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;   
        END IF;
     END IF;
     CLOSE  C_SRSGOS_RCBOS_AVLOR;
END;



/* PROCESO PRINCIPAL  */
    BEGIN
         :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
         OPEN C_SRSGOS_VGNTES; 
         FETCH C_SRSGOS_VGNTES INTO P_RSGOS_VGNTES;
         IF C_SRSGOS_VGNTES%FOUND THEN 
             IF :DVA.DVA_FCHA_MRA  >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
                IF :AMS.TAP_TPO_TSA = 'M'THEN
--mostrar_mensaje('en concepto ','e',false);
                   CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,:GLOBAL.PERIODOS); 
                ELSE
                   CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1);  
                END IF;
             ELSE
          /* El Riesgo Vigente no corresponde a la fecha de Mora  pero revisamos si estaba
             vigente en Riesgos Recibos */
                IF :DVA.DVA_FCHA_MRA  < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN 
                /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
                   FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
                   DIAS  :=  TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
                   FCHA_SIGUIENTE  := FCHA_SIGUIENTE -DIAS +1;
                   OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); 
                   FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
                   IF C_SRSGOS_RCBOS%FOUND THEN
                      CLOSE  C_SRSGOS_RCBOS;
                      IF FCHA_SIGUIENTE  >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
                         IF :AMS.TAP_TPO_TSA = 'M'THEN
                            NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                            CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS);     
                            CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1);    
                         ELSE
                            CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1); 
                         END IF; 
                      ELSE
                          IF :AMS.TAP_TPO_TSA = 'M'THEN
                             CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:GLOBAL.PERIODOS);
                          ELSE
                             CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1);
                          END IF;
                      END IF;
                    ELSE
                        CLOSE  C_SRSGOS_RCBOS;
                        IF FCHA_SIGUIENTE  >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
                           IF :AMS.TAP_TPO_TSA = 'M'THEN
                              NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                              CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS);
                           ELSE
                               CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1); 
                           END IF;    
                        ELSE
                           OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); 
                           FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
                           IF C_SRSGOS_RCBOS%FOUND THEN
                              IF :AMS.TAP_TPO_TSA = 'M'THEN
                                 NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                                 CONCEPTO_PERIODO_ANTERIOR(FCHA_SIGUIENTE,NUM_PERIODOS);
                              END IF;
                           ELSE 
                              MOSTRAR_MENSAJE ('El seguro no esta Vigente en la Fecha de Mora','I',FALSE);
                           END IF;  
                           CLOSE  C_SRSGOS_RCBOS; 
                        END IF;
                     END IF; 
                  ELSE
                    MOSTRAR_MENSAJE ('La Fecha de Mora es Mayor que el Riesgo Vigente','I',FALSE); 
                  END IF;
              END IF;
        ELSE
 /* Es Posible que este Retirado del Seguro. En ese caso revisamos si estaba en el seguro en la 
          Fecha de Mora */
          OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); 
          FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
          IF C_SRSGOS_RCBOS%FOUND THEN
             CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:VSN_PRDOS);    
          END IF;
        END IF;
     
      END;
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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L15303-L15385 | UP_VLDAR_RGSTRO_SNSTRO
PROCEDURE UP_VLDAR_RGSTRO_SNSTRO IS
																 
	V_POL_NMRO_PLZA PLZAS.POL_NMRO_PLZA%TYPE;
	V_ESTDO				  PLZAS.POL_ESTADO_PLZA%TYPE;
	V_PLZA_SMON     PLZAS.POL_POLIZA_SIMON%TYPE;
	V_VLDO					VARCHAR2(1);

BEGIN
	:GLOBAL.VLDO := 'N'; 
  
	 IF :TIPO_POLIZA = 'I' THEN
  	--V_PLZA_SMON
	  V_PLZA_SMON := SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(IP_NUM_POL1 => :SNA.SNA_POLIZA_SIMON,
		                                                                    IP_FECSINI  => :DVA.DVA_FCHA_MRA);
	  
	  	BEGIN
		     SELECT FECHA_INICIO_VIGENCIA, FECHA_FINAL_VIGENCIA 
				   INTO :DVA.VIGENCIA_INICIAL, :DVA.FCHA_HSTA_ACTUAL
				   FROM POLIZAS_SIMON A
  				WHERE A.POLIZA_SIMON = V_PLZA_SMON
			      AND A.SECUENCIA = (SELECT MAX(B.SECUENCIA)
			                           FROM POLIZAS_SIMON B
			                          WHERE B.POLIZA_SIMON = A.POLIZA_SIMON);
		  EXCEPTION
		    WHEN NO_DATA_FOUND THEN
		      MOSTRAR_MENSAJE('No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal','E',TRUE);     
		  END; 
		  
	  	IF V_PLZA_SMON IS NOT NULL THEN
	  	:SNA.SNA_POLIZA_SIMON := V_PLZA_SMON;	
	  	--Para pagar el primer mes
	  	 IF :DVA_FCHA_MRA > :DVA.VIGENCIA_INICIAL AND :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN	 
				:GLOBAL.VLDO 				  := 'S';
				GO_BLOCK('VSN');
				FIRST_RECORD;
		   	LOOP
		   		
					:VSN.VSN_PRDOS := 1;
					:SNA.SNA_POLIZA_SIMON := V_PLZA_SMON;																				
				  :DRV_FCHA_DSDE1       := :DVA_FCHA_MRA;
				  :DRV_FCHA_HSTA1       := ADD_MONTHS(:DVA_FCHA_MRA,1) - 1;
				  :VSN.DRV_DIAS1 			  := (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1;
		      :VSN.DRV_FCHA_DSDE2   := NULL;
		      :VSN.DRV_FCHA_HSTA2   := NULL;
		      :VSN.DRV_DIAS2 		    := 0; 
					
				EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
					NEXT_RECORD;
		   	END LOOP;	
				GO_BLOCK('VSN');
				FIRST_RECORD;
	  	 END IF;	
	  	 
		 /* IF :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN	 
				GO_BLOCK('VSN');
				FIRST_RECORD;
		   	LOOP
					:VSN.VSN_PRDOS := 1;
				EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
					NEXT_RECORD;
		   	END LOOP;	

				:DRV_FCHA_DSDE1       := TRUNC(:DVA_FCHA_MRA, 'MM');
	
				IF TO_CHAR(:DVA_FCHA_MRA, 'DD') = '01' THEN			
					:DRV_FCHA_HSTA1       := TRUNC(LAST_DAY(:DVA_FCHA_MRA));
				ELSE			
					:DRV_FCHA_HSTA1       := :DVA_FCHA_MRA;
				END IF;	
				:GLOBAL.VLDO 				:= 'S';
			--	:VSN.DRV_DIAS1 			:= (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1;
		  /*  :VSN.DRV_FCHA_DSDE2 := NULL;
		    :VSN.DRV_FCHA_HSTA2 := NULL;
		    :VSN.DRV_DIAS2 := 0; 
		  END IF;*/
		--	MOSTRAR_MENSAJE('La póliza está vigente hasta ' || :DVA.VIGENCIA_INICIAL,'E',FALSE);
		END IF;		
  END IF;
  
  --:VSN.VLDO := V_VLDO;
  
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
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DDAS_ARRNDTRIOS: DAR_NMRO_SLCTUD!, DAR_FCHA_MRA!, DAR_TPO_ARRNDTRIO!, DAR_TPO_IDNTFCCION!, DAR_NMRO_IDNTFCCION!, DAR_NMRO_PLZA!, DAR_CLSE_PLZA!, DAR_RAM_CDGO!
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AMPRO: RRA_CDGO_AMPRO!, RRA_NMRO_CRTFCDO!, RRA_NMRO_ITEM!, RRA_NMRO_PLZA!, RRA_CLSE_PLZA!, RRA_RAM_CDGO!, RRA_NMRO_IDNTFCCION!, RRA_TPO_IDNTFCCION!, RRA_VLOR_ASGRDO_TTAL!, RRA_VLOR_ASGRDO_FLTNTE!, RRA_VLOR_PRMA_NTA!, RRA_VLOR_PRMA_ANUAL!, RRA_FCHA_DSDE_ACTUAL!, RRA_FCHA_HSTA_ACTUAL!, RRA_DIAS_VGNCIA_ACTUAL!, RRA_TPO_TSA!, RRA_TSA_AMPRO!, RRA_PRCNTJE_DDCBLE!, RRA_TPO_DDCBLE!, RRA_MNMO_DDCBLE!, RRA_PRCNTJE_INDCE!, RRA_VLOR_BSE_INDCE!, RRA_USRIO!, RRA_FCHA_MDFCCION!, RRA_PRCNTJE_DSCNTO, RRA_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR: RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NITS: RRN_NMRO_IDNTFCCION!, RRN_TPO_IDNTFCCION!, RRN_NMRO_ITEM!, RRN_NMRO_CRTFCDO!, RRN_NMRO_PLZA!, RRN_CLSE_PLZA!, RRN_RAM_CDGO!, RRN_TPO_NIT!, RRN_USRIO!, RRN_FCHA_MDFCCION!
- RSGOS_RCBOS_NVDAD: REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- RSGOS_VGNTES_NITS: RVN_PRS_NMRO_IDNTFCCION!, RVN_PRS_TPO_IDNTFCCION!, RVN_NMRO_ITEM!, RVN_NMRO_PLZA!, RVN_CLSE_PLZA!, RVN_RAM_CDGO!, RVN_TPO_NIT!, RVN_USRIO!, RVN_FCHA_MDFCCION!
- SLCTDES_ENVIAR_AREAS: SEA_CDGO_AREA!, SEA_CIA_CDGO!, SEA_NMRO_SLCTUD!, SEA_USRIO_PIDE!, SEA_USRIO!, SEA_FCHA_ACTLZCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- VLRES_AMPRO_PRDCTO: VAR_RAM_CDGO!, VAR_CDGO_AMPRO!, VAR_CNCPTO_VLOR!, VAR_USRIO!, VAR_FCHA_MDFCCION!, VAR_INCLUIR_CRTLA, VAR_TXTO_LMTE_CBRTRA
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- DEUDAS_CLIENTES: TABLA REMOTA (ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- CARPETA_UBICACION: TABLA REMOTA (ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- OBLIGACIONES_ALISTAMIENTO: TABLA REMOTA (ADMSISA.OBLIGACIONES_ALISTAMIENTO@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- POLIZAS_SIMON: TABLA REMOTA (POLIZAS_SIMON@PSAI_PTRON_TRON.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- PK_TERCEROS.CLIENTE_RESTRINGIDO(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- F_ESBISIESTO(FECHA IN DATE) RETURN VARCHAR2
- IBUSCA_POLIZA(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)
