# Brief de la sección 5: ADMSISA.PKG_RGSTRO_SNSTROS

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

### PRC_ELIMINAR_DEUDA_HUERFANA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Borra la cabecera DVA vigente de esa mora si no tiene aviso; se ejecuta en persistencia, no en validacion.
- Reglas: RN-013
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_INSERTAR_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT DDAS_VGNTES_ARRNDMNTOS con lista de columnas: estado 01, desfase 0, defaults y usuario de entrada.
- Reglas: RN-NEW-37
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_ACTUALIZAR_DEUDA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de DVA_FCHA_MRA ubicando la fila por la mora anterior; advierte la actualizacion.
- Reglas: RN-NEW-38, RN-268
- Llama a: PRC_AGREGAR_ADVERTENCIA, PRC_MAPEAR_EXCEPCION

### PRC_ACTUALIZAR_DESFASE_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE por la clave solicitud y mora.
- Reglas: RN-NEW-87
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_INSERTAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT AVSOS_SNSTROS con lista de columnas; cualquier error devuelve error generico y el detalle va al log.
- Reglas: RN-NEW-51, RN-NEW-46
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_ACTUALIZAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON y SNA_FCHA_MDFCCION por SNA_PK; poliza y ramo no se tocan.
- Reglas: RN-NEW-52
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_INSERTAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT AMPROS_SNSTROS sin columnas de poliza e incluyendo AMS_VLOR_PGDO = 0.
- Reglas: RN-NEW-59
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_ACTUALIZAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO y AMS_ESTDO por siniestro, ramo y amparo.
- Reglas: RN-NEW-60
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_INSERTAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT VLRES_SNSTROS con lista de columnas (fechas VSN_FCHA_DSDE y HSTA solo si existen: D-09).
- Reglas: RN-NEW-93
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_ACTUALIZAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: UPDATE de VSN_PRDOS, avisado, constituido y fecha de modificacion por clave.
- Reglas: RN-NEW-94
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_ELIMINAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: DELETE de la fila del concepto en VLRES_SNSTROS.
- Reglas: RN-NEW-95
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: FU_BORRA_CONCEPTO_DEUDA; si FALSE rechaza; con RE01 reinicia desfase de la deuda; resta avisado y constituido del concepto en amparo y aviso.
- Reglas: RN-183-A
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_ANULAR_AVISO_Y_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Anulacion logica: aviso a 06 y pago 02; deuda a 04 con usuario y fecha; sin fila actualizada se corta.
- Reglas: RN-041, RN-234-A, RN-234-B
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Caso de cobranza a 03 y liquidaciones del siniestro a 02; los pasos previos se deshacen con el ROLLBACK de la operacion.
- Reglas: RN-234-C, RN-234-D, RN-047
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Upsert del concepto RE01 del amparo 01 con avisado = DVA_VLOR_DSFSE y periodos = dias/30 sin redondeo (UPDATE y luego INSERT).
- Reglas: RN-078-B, RN-202
- Llama a: PRC_ASIGNAR_CONSECUTIVO, PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_UPSERT_RECUPERACION_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Upsert de RE01 y RE02 calculados en VLRES_SNSTROS.
- Reglas: RN-079-B
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_REFLEJAR_RECUPERACION_EN_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Refleja RE01 y RE02 en VLRES_DDAS (origen G, pagos 0); el UPDATE incluye solicitud y mora en el WHERE.
- Reglas: RN-080
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_INSERTAR_AJUSTE_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT en AMNTOS_SNSTROS con lista de columnas del ajuste de canon (01) y de cuota (02) del ramo de configuracion.
- Reglas: RN-148, RN-149
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_AJUSTAR_DEUDA_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Suma a VLD_VLOR_CNSTTDO de los conceptos 01 y 02 la diferencia por VSN_PRDOS si se inserto ajuste.
- Reglas: RN-154
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_RECONSTRUIR_DEUDA_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: FU_ACTUALIZA_DEUDA: borra VLRES_DDAS sin recibo y upsert por concepto con usuario de entrada; INSERT con lista de columnas.
- Reglas: RN-NEW-96, RN-NEW-99
- Llama a: PRC_CALCULAR_DEUDA_POR_CONCEPTO, PRC_MAPEAR_EXCEPCION

### PRC_VERIFICAR_DEUDA_GENERADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Tras reconstruir debe haber al menos una fila en VLRES_DDAS de la solicitud y mora (parametros, no items).
- Reglas: RN-NEW-100, RN-152, RN-151
- Llama a: PRC_SET_ERROR

### PRC_VERIFICAR_AVISO_CREADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Tras persistir, la cabecera de la deuda y el aviso deben existir.
- Reglas: RN-150
- Llama a: PRC_SET_ERROR

### PRC_INSERTAR_VALORES_DEUDA_FALTANTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Inserta en VLRES_DDAS los conceptos del siniestro sin fila (constituido si estado de cuenta S, avisado en los demas; origen G, pagos 2).
- Reglas: RN-178
- Llama a: PRC_MAPEAR_EXCEPCION

### PRC_UPSERT_RECUPERACION_MENSUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Recuperacion mensual: upsert del concepto base VPR_VLOR_BSE (liquidacion 02) y AMN_VLOR_FRA del aumento.
- Reglas: RN-173-A, RN-173-B
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_INSERTAR_AUMENTOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Conceptos 01 y 02 se registran en AMNTOS_SNSTROS: aumento del mes 1, mes 2 si periodos = 2, o una fila.
- Reglas: RN-174-A, RN-175
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de avisado de 01 o 02: AMN_VLOR = menor de avisado y constituido por periodo; con marca A borra el aumento del mes siguiente.
- Reglas: RN-176-A, RN-176-B
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_ACTUALIZAR_RECUPERACION_RM(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: RM01 y RM02 actualizan AMN_VLOR_FRA del aumento del canon o la cuota en aviso normal.
- Reglas: RN-177
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_REGISTRAR_SINIESTRO_NUEVO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT SNSTROS_NUEVOS con lista de columnas (duplicado se ignora); sin conceptos 01 restantes marca tipo R.
- Reglas: RN-179, RN-180
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_COPIAR_RESPONSABLE_COBRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Lee responsable de cobro y alistamiento (tablas remotas) y actualiza CARPETA_UBICACION con usuario de entrada; ver D-06.
- Reglas: RN-155-A, RN-155-B
- Llama a: PRC_AGREGAR_ADVERTENCIA, PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Ciudad principal de PRMTROS y INSERT DIRECCIONES tipo R con lista de columnas, desde el primer principal o inquilino; duplicado se ignora.
- Reglas: RN-237-A, RN-237-B, RN-238-A, RN-238-B
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_ASOCIAR_ARRENDATARIOS_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT DDAS_ARRNDTRIOS con lista de columnas por arrendatario; debe quedar al menos uno.
- Reglas: RN-NEW-55, RN-239-B, RN-NEW-50
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_SOLICITAR_ARCHIVO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: INSERT SLCTDES_ENVIAR_AREAS area 14 por solicitud de arrendatario; duplicado se ignora; en aprobados sin verificar NMRO_SOL nulo.
- Reglas: RN-240-A, RN-240-B, RN-240-C
- Llama a: PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION

### PRC_OBJETAR_POR_LIMITE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Si vencimiento del limite <= mora advierte e invoca PKG_OBJETAR_SUBSANAR.PRC_OBJETAR; mensaje de salida rechaza.
- Reglas: RN-162, RN-163
- Llama a: PRC_AGREGAR_ADVERTENCIA, PRC_SET_ERROR, PRC_LOG

### PRC_INGRESAR_RESERVA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA; con mensaje rechaza (esa rutina hace ROLLBACK propio: va al final, ver D-07).
- Reglas: RN-167
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_INVOCAR_LIQUIDACION_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Tras insertar un concepto 01 o 02 invoca PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION con P_CONFIRMAR FALSE; rechazo se devuelve generico. Como la forma, sin un periodo con fecha desde y valor positivo no liquida y el siniestro se registra (DA-35, D-15).
- Reglas: RN-174-B
- Llama a: PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION, PRC_SET_ERROR, PRC_LOG

### PRC_INVOCAR_LIQUIDACION_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Cambio de avisado de 01 o 02 con un periodo de fecha desde y valor positivo (DA-35, DA-37): aviso A invoca PRC_CAMBIAR_LIQUIDACION y PRC_CAMBIAR_SEGURO; otro caso PRC_GENERAR_LIQUIDACION (P_CONFIRMAR FALSE).
- Reglas: RN-NEW-91
- Llama a: PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO, PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION, PRC_SET_ERROR, PRC_LOG

### PRC_INVOCAR_VALIDAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Antes de generar la deuda invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA (VALIDA_CNCPTO_SIN no se invoca: DA-06).
- Reglas: RN-NEW-102
- Llama a: PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA, PRC_SET_ERROR

### PRC_INVOCAR_BORRADO_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Despues de borrar la fila del concepto invoca PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO (aumentos, liquidaciones y PR_BORRA_VALOR).
- Reglas: RN-229
- Llama a: PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO, PRC_SET_ERROR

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
- [sección 5] PRC_ELIMINAR_DEUDA_HUERFANA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_DEUDA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_DESFASE_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ELIMINAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ANULAR_AVISO_Y_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_UPSERT_RECUPERACION_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_REFLEJAR_RECUPERACION_EN_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_AJUSTE_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_AJUSTAR_DEUDA_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_RECONSTRUIR_DEUDA_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_VERIFICAR_DEUDA_GENERADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_VERIFICAR_AVISO_CREADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_VALORES_DEUDA_FALTANTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_UPSERT_RECUPERACION_MENSUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_AUMENTOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ACTUALIZAR_RECUPERACION_RM(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_REGISTRAR_SINIESTRO_NUEVO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_COPIAR_RESPONSABLE_COBRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_ASOCIAR_ARRENDATARIOS_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_SOLICITAR_ARCHIVO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_OBJETAR_POR_LIMITE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INGRESAR_RESERVA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INVOCAR_LIQUIDACION_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INVOCAR_LIQUIDACION_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INVOCAR_VALIDAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 5] PRC_INVOCAR_BORRADO_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)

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
- D-06: RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION por enlace PSAI_PSAIJ.WORLD) dentro de la misma transaccion. PROPUESTA ACEPTADA: Un DBA debe confirmar que la escritura remota en CARPETA_UBICACION es aceptable y como queda el COMMIT distribuido. Tambien POLIZAS_SIMON se lee por otro enlace (RN-NEW-82).
- D-07: PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA y PKG_OPERACION.PRC_NOVEDADES hacen COMMIT o ROLLBACK sin bandera. PROPUESTA ACEPTADA: La reserva se invoca como ultimo paso. Si rechaza, ya se hizo ROLLBACK de todo lo pendiente y el resultado es C_ERR_RESERVA. Confirmar con el dueno del paquete.
- D-08: Triggers de la base que el diseno da por ciertos: AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIESTRO, TRG_ACTUALIZA_ESTADO, TRG_HSTRCO_VLRES, TRG_LIMITE_SNSTRO, TR_VLDAR_VLRES, TRG_VALDA_VLD, TR_DEUDAS_CLIENTES, TRG_DEUDOR_DEUDAS. PROPUESTA ACEPTADA: No se duplica su trabajo. Sus errores ORA-20xxx se traducen con PRC_MAPEAR_ERROR_USUARIO_BD. Una persona debe confirmar que ANULA_SINIESTRO y TRG_ACTUALIZA_ESTADO aceptan los UPDATE de la anulacion en el orden diseno.
- D-09: VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-93 no confirma que se escriban. PROPUESTA ACEPTADA: Se validan como entrada (RN-088 a RN-091) y se usan para los periodos; el INSERT las escribe solo si el aprobador confirma. Por defecto no se escriben.
- D-13: RN-NEW-91 en aviso con aumento: la lista de dependencias incluye PRC_CAMBIAR_SEGURO ademas de PRC_CAMBIAR_LIQUIDACION. PROPUESTA ACEPTADA: Se invoca PRC_CAMBIAR_SEGURO tras PRC_CAMBIAR_LIQUIDACION cuando cambia el avisado de 01 o 02 con aviso A. Confirmar con el equipo de liquidacion.
- D-14: RN-202: el UPDATE de RE01 usa ROUND(DIAS/30) y el INSERT DIAS/30 sin redondeo. PROPUESTA ACEPTADA: Se usa DIAS/30 sin redondeo en ambos (como RN-079-A y RN-078-B).
- D-15: Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38. PROPUESTA ACEPTADA: El UPDATE ubica la fila por la mora anterior leida del aviso (RN-NEW-30). Los VLRES_DDAS y las tablas hijas con la mora como clave deben revisarse con el DBA.
- D-17: Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-NEW-36, RN-NEW-101 (TOO_MANY_ROWS), RN-NEW-97 (VSN_CDGO_AMPRO <> 01), RN-NEW-99 (WHERE sin mora y VLD_NMRO_PGOS = 1), RN-NEW-100 (cuenta con items). PROPUESTA ACEPTADA: Se replican salvo lo que fijan DA-05 a DA-09, DA-11 y DA-17. RN-NEW-100 y RN-152 cuentan con los parametros de la operacion.

## Reglas a implementar

### RN-013 (directa, persistencia, F3)
- Descripción: Si la deuda '01' existente no tiene aviso asociado (NO_DATA_FOUND), FU_VALIDA_SOLICITUD borra la cabecera DDAS_VGNTES_ARRNDMNTOS de esa fecha de mora dentro de una validación. No hay COMMIT inmediato; queda en la transacción de la forma.
- Regla: DELETE DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = FECHA_MORA
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: FU_VALIDA_SOLICITUD (fmt:L10624-L10816)
- Nota del clasificador: Borra la cabecera DVA huérfana de esa mora dentro de una validación (efecto de escritura en validación); decisión de la persona si se replica.

### RN-041 (directa, persistencia, F5)
- Descripción: El borrado de un aviso SNA es lógico: ON-DELETE reemplaza el DELETE por un UPDATE a estado de siniestro '06' y estado de pago '02' (H-24).
- Regla: UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO = '06', SNA_ESTDO_PGO = '02' WHERE SNA_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
- Mensaje: -
- Tablas: AVSOS_SNSTROS
- Origen: ON-DELETE (SNA) (fmt:L3741-L3745)
- Nota del clasificador: DA-12 (H-24): el aviso se anula (UPDATE estado '06' y pago '02'), no se borra; borrar un concepto de valor sí borra la fila. Son dos operaciones distintas del paquete.

### RN-047 (directa, estado, F5)
- Descripción: La propagación es secuencial y condicionada: aviso, deuda, caso de cobranza y liquidaciones. Si la deuda o el caso de cobranza no actualizan filas, se corta con error y no se siguen los pasos posteriores. Los UPDATE previos no se deshacen (rollback de sesión).
- Regla: IF ESTADO_SINIESTRO = '02' ... ELSE UPDATE AVSOS_SNSTROS; UPDATE DDAS_VGNTES_ARRNDMNTOS; IF SQL%NOTFOUND ... ELSE UPDATE CASOS_CBRNZA; IF SQL%NOTFOUND ... ELSE UPDATE LQDCNES_DTLLE
- Mensaje: Error al anular el siniestro / Error al anular la deuda / Error al anular el caso en cobranza / Error al anular las liquidaciones
- Tablas: AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS, CASOS_CBRNZA, LQDCNES_DTLLE
- Origen: ANULAR_SINIESTRO (fmt:L12895-L13028)
- Nota del clasificador: Propagación secuencial y condicionada de la anulación. Hallazgo: los UPDATE previos no se deshacen ante un corte; decisión de la persona.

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

### RN-080 (directa, persistencia, F12)
- Descripción: Mantis 67821 (GGM 18/10/2018): CALCULAR_DESFASE tambien refleja cada concepto RE01/RE02 en VLRES_DDAS para que el recibo de caja lo despliegue. UPDATE de VLD_VLOR_CNSTTDO, VLD_USRIO y VLD_FCHA_MDFCCION con WHERE por concepto, siniestro y amparo '01' (sin solicitud ni fecha de mora); si SQL%NOTFOUND inserta con origen 'G', pagado compania 0, pagado afianzado 0 y VLD_NMRO_PGOS = 0.
- Regla: UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = V_VALOR, VLD_USRIO, VLD_FCHA_MDFCCION WHERE VLD_CNCPTO_VLOR = REC AND VLD_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VLD_CDGO_AMPRO = '01'; IF SQL%NOTFOUND INSERT INTO VLRES_DDAS (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO, VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION, VLD_ORGEN, VLD_NMRO_PGOS) VALUES (:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_RAM_CDGO,REC,:SNA_NMRO_SNSTRO,'01',0,V_VALOR,0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,'G',0)
- Mensaje: No se pudo actualizar el valor por recuperación EN VLRES_DDAS. / No se pudo ingresar el valor por recuperación. en vlres_ddas
- Tablas: VLRES_DDAS
- Origen: CALCULAR_DESFASE (fmt:L14749-L14836)
- Nota del clasificador: Mantis 67821: refleja RE01/RE02 en VLRES_DDAS (origen 'G'); UPDATE sin solicitud ni mora en el WHERE (hallazgo).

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

### RN-150 (directa, precondicion, F15)
- Descripción: Tras el POST, el aviso (cabecera DDAS_VGNTES_ARRNDMNTOS y AVSOS_SNSTROS) debe existir (VALIDAR_DVA = 'N'); si no, no se continúa. El mensaje usa SQLERRM de una sentencia anterior (normalmente ORA-0000).
- Regla: IF VALIDAR_DVA = 'N' THEN ... ELSE MOSTRAR_MENSAJE(...)
- Mensaje: Error creando el aviso del siniestro.<SQLERRM>
- Tablas: DDAS_VGNTES_ARRNDMNTOS, AVSOS_SNSTROS
- Origen: KEY-COMMIT (fmt:L359-L363)
- Nota del clasificador: Tras persistir, la cabecera de la deuda y el aviso deben existir; si no, error. Hallazgo: el mensaje usa SQLERRM de una sentencia anterior.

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

### RN-154 (directa, calculo, F15)
- Descripción: Si se insertó ajuste de canon, la deuda del concepto '01' aumenta en VR_DIF_CANON * VSN_PRDOS; igual para la cuota (concepto '02', VR_DIF_CUOTA) si INSERTA_CUOTA = 'S'. El WHERE usa :SNA_NMRO_ITEM y :SNA_FCHA_SNSTRO como solicitud y mora.
- Regla: IF INSERTA_CANON = 'S' THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS) WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO AND VLD_CNCPTO_VLOR = '01'; IF INSERTA_CUOTA = 'S' THEN (idéntico con VR_DIF_CUOTA y '02')
- Mensaje: Error actualizando la deuda .<sqlerrm>
- Tablas: VLRES_DDAS
- Origen: KEY-COMMIT (fmt:L437-L470)
- Nota del clasificador: Si se insertó ajuste de canon o cuota, la deuda '01'/'02' aumenta en diferencia * VSN_PRDOS. Confianza media; el WHERE usa SNA_NMRO_ITEM y SNA_FCHA_SNSTRO.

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

### RN-167 (adaptada, integracion, F17)
- Descripción: Si PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA devuelve mensaje, el siniestro no se crea (JRIO 26/06/2019, manejo de errores): mensaje E con FALSE, CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION; el flujo continúa hasta el COMMIT final con la forma limpiada. El COMMIT tras la llamada está comentado.
- Regla: Si PRC_INGRESO_RESERVA devuelve mensaje, deshacer la transacción, no crear el siniestro y devolver error 'Error al Ingresar Reserva del Siniestro. <mensaje> No Se Crea Siniestro.'.
- Mensaje: Error al Ingresar Reserva del Siniestro. <VMENSAJE> No se Crea Siniestro.
- Tablas: -
- Origen: KEY-COMMIT (tramo reservas MABO) (fmt:L627-L657)
- Nota del clasificador: CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION pasan a rollback y error; la forma usa 'E' con FALSE y continúa hasta el COMMIT final.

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

### RN-174-B (adaptada, integracion, F11)
- Descripción: Despues de insertar un concepto '01' o '02' se invoca PR_ENVIA_LIQUIDACION (sin manejador de excepcion propio; la excepcion general del trigger muestra ' 1 '||SQLERRM y aborta).
- Regla: Tras insertar un concepto '01' o '02', el paquete de registro invoca la generación de liquidación del paquete de liquidación (dueña de la lógica: R-G1-041 y R-G1-042 a R-G1-048). Registro no reimplementa PR_ENVIA_LIQUIDACION y propaga el error del paquete de liquidación como rechazo con mensaje genérico.
- Mensaje:  1 ‖SQLERRM
- Tablas: VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: DA-01: liquidación es dueña de PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION; registro solo las invoca.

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

### RN-178 (adaptada, persistencia, F11)
- Descripción: Mantis 55286 (GGM 13/06/2017): en POST-INSERT, todo concepto del siniestro en VLRES_SNSTROS debe tener su fila en VLRES_DDAS. Si falta (cuenta por solicitud, fecha de siniestro y concepto), se inserta desde VLRES_SNSTROS: valor constituido para conceptos con VPR_ESTDO_CNTA = 'S' y avisado en los demas; pagado compania 0, pagado afianzado 0, origen 'G' y VLD_NMRO_PGOS = 2. En error informa (tipo E, FALSE), hace CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION sin abortar. El POST-UPDATE visible no incluye este cursor.
- Regla: Todo concepto del siniestro debe tener fila en VLRES_DDAS (valor constituido si VPR_ESTDO_CNTA='S', avisado en los demás; origen 'G', VLD_NMRO_PGOS=2). Ante error, deshacer la transacción y devolver error.
- Mensaje: Error insertando en vlres_ddas.   ‖concepto‖' '‖sqlerrm
- Tablas: VLRES_DDAS, VLRES_SNSTROS, VLRES_PRDCTO
- Origen: POST-INSERT (VSN) (fmt:L6592-L6820)
- Nota del clasificador: CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) con mensaje 'E' y FALSE pasa a rollback y error (Mantis 55286). Constantes 'G' y 2 configurables.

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

### RN-183-A (adaptada, persistencia, F11)
- Descripción: Borrado de concepto VSN: se salvan los valores previos, se llama FU_BORRA_CONCEPTO_DEUDA (ramo, amparo, siniestro, solicitud, concepto; codigo no visible) y si devuelve TRUE se ejecutan en orden FU_BORRA_AMNTOS, FU_BORRA_LIQ y, si el concepto es 'RE01', se reinician DVA_DIAS_DSFSE y DVA_VLOR_DSFSE a 0; luego delete_record (DELETE de VLRES_SNSTROS) y se restan los valores previos de los acumulados AMS_, SNA_ y SUM_SNA_ (avisado y constituido). Si la funcion devuelve FALSE aborta.
- Regla: Al borrar un concepto de valor, registro valida con FU_BORRA_CONCEPTO_DEUDA (función de base de datos existente) e invoca la limpieza de aumentos y de liquidaciones del paquete de liquidación (dueña de la lógica: R-G1-069, R-G1-072, R-G1-073 y R-G1-074). Registro conserva el reinicio de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE a 0 si el concepto es 'RE01', el borrado de la fila de VLRES_SNSTROS y la resta del valor avisado y constituido del concepto en los totales persistidos del amparo (AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO) y del aviso (SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO). Los sumarios SUM_SNA_* son de pantalla y no aplican. Si la función devuelve FALSE se rechaza con 'No se Pudo Borrar la Deuda'.
- Mensaje: No se Pudo Borrar la Deuda
- Tablas: VLRES_SNSTROS, VLRES_DDAS, AMNTOS_SNSTROS, VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES
- Origen: KEY-DELREC (VSN) (fmt:L6946-L7018)
- Nota del clasificador: DA-01: liquidación es dueña de FU_BORRA_AMNTOS y FU_BORRA_LIQ; registro solo las invoca.

### RN-202 (directa, persistencia, F12)
- Descripción: INSERTAR_RECUPERACION(DIAS, VALOR): si el concepto RE01 (amparo '01') ya existe en VLRES_SNSTROS lo actualiza (valor avisado = VALOR, periodos = ROUND(DIAS/30), usuario, fecha de modificacion); si no, lo inserta con VSN_LQDCION '02', VSN_ESTDO '02', VSN_VLOR_CNSTTDO 0, VSN_FCHA_RPRTE SYSDATE y VSN_PRDOS = DIAS/30 sin redondeo.
- Regla: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = VALOR, VSN_PRDOS = ROUND(DIAS/30), VSN_USRIO, VSN_FCHA_MDFCCION = SYSDATE WHERE VSN_CNCPTO_VLOR = 'RE01' AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS) VALUES ('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,DIAS/30)
- Mensaje: No se pudo actualizar el valor por recuperación. / No se pudo ingresar el valor por recuperación.
- Tablas: VLRES_SNSTROS
- Origen: INSERTAR_RECUPERACION (fmt:L13532-L13569)
- Nota del clasificador: INSERTAR_RECUPERACION: upsert de RE01. Hallazgo (gotcha 2 F12, R-G5-014): UPDATE usa ROUND(DIAS/30) e INSERT usa DIAS/30 sin redondeo; decisión de la persona.

### RN-229 (adaptada, persistencia, F11)
- Descripción: POST-DELETE de VSN llama PR_BORRA_VALOR, que elimina de VLRES_SNSTROS el concepto base (VPR_VLOR_BSE) del amparo con VSN_LQDCION = '02' (Mantis G.G.M. 23/02/2011: se quito el filtro por tipo de liquidacion 04) y borra de VLRES_LQDCION las filas del periodo SNA_PRDO y concepto del valor cuando tienen detalle LQDCNES_DTLLE en estado '01'. El filtro VLQ_TPO_LQDCION = '04' esta comentado. Sin manejo de excepciones.
- Regla: Después de borrar un concepto de valor, registro invoca PR_BORRA_VALOR del paquete de liquidación (dueña de la lógica: R-G1-070 y R-G1-071: borra el concepto base de recuperación con VSN_LQDCION = '02' y las filas de VLRES_LQDCION del período). Registro no reimplementa esos DELETE.
- Mensaje: -
- Tablas: VLRES_SNSTROS, VLRES_LQDCION, LQDCNES_DTLLE
- Origen: POST-DELETE (VSN) | PR_BORRA_VALOR (fmt:L6389-L6390, fmt:L10834-L10859)
- Nota del clasificador: DA-01: liquidación es dueña de PR_BORRA_VALOR; registro solo la invoca.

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

### RN-268 (adaptada, estado, F4)
- Descripción: Al actualizar DVA con la fecha de mora cambiada se muestra un aviso previo; 'E' con FALSE, no bloquea.
- Regla: Si la mora cambió al actualizar, el resultado incluye advertencia 'VA A ACTUALIZAR LA FECHA DE MORA'.
- Mensaje: VA A ACTUALIZAR LA FECHA DE MORA
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: POST-UPDATE (DVA) (fmt:L2065-L2069)
- Nota del clasificador: Mensaje 'E' con FALSE: advertencia.

### RN-NEW-100 (directa, precondicion, F15)
- Descripción: FU_ACTUALIZA_DEUDA, verificación final (Mantis 24735, GGM 25/03/2014): si tras reconstruir no hay filas en VLRES_DDAS (cuenta con :DVA_NMRO_SLCTUD y :DVA_FCHA_MRA, no con los parámetros) retorna FALSE y muestra error con TRUE.
- Regla: SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(NUMERO,0) = 0 THEN RESUL := FALSE
- Mensaje: No se genero la deuda. Salga de la forma e ingrese nuevamente el siniestro <sqlerrm>
- Tablas: VLRES_DDAS
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: Mantis 24735: sin filas en VLRES_DDAS tras reconstruir devuelve FALSE y error. Hallazgo: cuenta con :DVA_* y no con los parámetros.

### RN-NEW-102 (adaptada, integracion, F15)
- Descripción: Antes de generar la deuda se ejecuta VALIDAR_CUOTA (reglas en liquidación). VALIDA_CNCPTO_SIN no se implementa: en la forma es inoperante (H-06) y se decidió replicar lo que hace hoy, que es no insertar nada.
- Regla: Antes de generar la deuda (FU_ACTUALIZA_DEUDA, R-G6-012), registro invoca VALIDAR_CUOTA del paquete de liquidación (dueña de la lógica: R-G1-034 y R-G1-036). No se invoca VALIDA_CNCPTO_SIN: se replica lo que hace hoy la forma (H-06, DA-06).
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (fmt:L359-L362)
- Nota del clasificador: DA-01: liquidación es dueña de VALIDAR_CUOTA; registro solo la invoca antes de la deuda. DA-06: VALIDA_CNCPTO_SIN no se implementa.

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

### RN-NEW-55 (directa, persistencia, F6)
- Descripción: Cada arrendatario obtenido de riesgo de recibos, riesgo vigente, aprobados o ARRNDTRIOS se asocia a la deuda con INSERT posicional en DDAS_ARRNDTRIOS (solicitud, fecha de siniestro, tipo NIT, tipo y número de identificación, póliza, clase, ramo). Si falla o no inserta fila se detiene.
- Regla: INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO); INSERTO := 1; IF SQL%NOTFOUND
- Mensaje: Error asociando los arrendatarios === a la deuda / Error asociando los arrendatarios +++ a la deuda||SQLERRM / error asociando los arrendatarios a la deuda / error asociando los arrendatarios a la deuda||SQLERRM / error asociando los arrendatarios === a la deuda / error asociando los arrendatarios +++ a la deuda||SQLERRM
- Tablas: DDAS_ARRNDTRIOS
- Origen: GUARDAR_ARRENDATARIOS (fmt:L13097-L13527)
- Nota del clasificador: Asociación de cada arrendatario a la deuda con INSERT posicional en DDAS_ARRNDTRIOS; error o sin fila detiene.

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

### RN-NEW-87 (directa, persistencia, F12)
- Descripción: Los ítems DVA_DIAS_DSFSE y DVA_VLOR_DSFSE pertenecen a la tabla base DDAS_VGNTES_ARRNDMNTOS (bloque DVA). Se guardan en el commit implicito del bloque cuando el usuario los modifica (el valor de desfase se calcula y edita en pantalla).
- Regla: UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_DIAS_DSFSE, DVA_VLOR_DSFSE WHERE clave (DVA_NMRO_SLCTUD, DVA_FCHA_MRA)
- Mensaje: -
- Tablas: DDAS_VGNTES_ARRNDMNTOS
- Origen: Commit implicito del bloque DVA (doc:L5664)
- Nota del clasificador: Persistencia de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE en la deuda. Confianza media.

### RN-NEW-91 (adaptada, integracion, F11)
- Descripción: En POST-UPDATE, si cambio el valor avisado y el concepto es '01' o '02', se invoca PR_CAMBIA_LIQUIDACION cuando el aviso es de aumento ('A') y PR_ENVIA_LIQUIDACION en otro caso. Cualquier excepcion se reemplaza por un mensaje generico y aborta.
- Regla: Si cambia el valor avisado de un concepto '01' o '02', registro invoca el cambio de liquidación del paquete de liquidación cuando el aviso es de aumento (SNA_DSCRPCION_ESTDO = 'A') y la generación de liquidación en otro caso (dueña de la lógica: R-G1-040). Registro no reimplementa PR_CAMBIA_LIQUIDACION ni PR_ENVIA_LIQUIDACION; cualquier error se devuelve como rechazo con mensaje genérico.
- Mensaje: ERROR EN PR_ENVIA_LIQUIDACION
- Tablas: -
- Origen: POST-UPDATE (VSN) (fmt:L6394-L6588)
- Nota del clasificador: DA-01: liquidación es dueña de PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION; registro solo las invoca.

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

### RN-NEW-96 (directa, persistencia, F15)
- Descripción: FU_ACTUALIZA_DEUDA, borrado previo: suma VLD_VLOR_PGDO_AFNZDO como total ya pagado y borra de VLRES_DDAS los conceptos cuyo VPR_ESTDO_CNTA no sea 'D' y que no tengan recibo en ESTADO_CTA_RCBOS/PRDCTO_RCDO. Un error pone el resultado en FALSE.
- Regla: DELETE FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_FCHA_MRA = FCHA_MRA AND VLD_CNCPTO_VLOR NOT IN (SELECT VPR_CDGO FROM VLRES_PRDCTO WHERE VPR_ESTDO_CNTA = 'D') AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO WHERE EST_SLCTUD = VLD_NMRO_SLCTUD AND EST_FCHA_MRA = VLD_FCHA_MRA AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = VLD_CNCPTO_VLOR)
- Mensaje: Error borrando la deuda <sqlerrm>
- Tablas: VLRES_DDAS, VLRES_PRDCTO, ESTADO_CTA_RCBOS, PRDCTO_RCDO
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: FU_ACTUALIZA_DEUDA: borra de VLRES_DDAS los conceptos sin recibo cuyo VPR_ESTDO_CNTA no es 'D'; suma lo pagado afianzado previo; un error devuelve FALSE.

### RN-NEW-99 (directa, persistencia, F15)
- Descripción: FU_ACTUALIZA_DEUDA, upsert (solo si VALOR > 0): UPDATE suma VALOR a VLD_VLOR_CNSTTDO (WHERE sin VLD_FCHA_MRA); si no existe fila, INSERT en VLRES_DDAS con pagado = VALOR_PGDO_AFNZDO, usuario de entrada (P_USUARIO; la forma guardaba USER de la base), SYSDATE, origen 'G' y VLD_NMRO_PGOS = 1 (otras unidades usan 0 y 2). INSERT posicional: en el diseño usar lista de columnas.
- Regla: IF VALOR > 0 THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + VALOR WHERE VLD_RAM_CDGO = VSN_RAM_CDGO AND VLD_CDGO_AMPRO = VSN_CDGO_AMPRO AND VLD_NMRO_SNSTRO = VSN_NMRO_SNSTRO AND VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_CNCPTO_VLOR = VSN_CNCPTO_VLOR; IF SQL%NOTFOUND THEN INSERT INTO VLRES_DDAS VALUES (NMRO_SLCTUD,FCHA_MRA,VSN_RAM_CDGO,VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,0,VALOR,VALOR_PGDO_AFNZDO,P_USUARIO,SYSDATE,'G',1)
- Mensaje: Error insertando la deuda para el concepto <concepto> <SQLERRM> / Error actualizando la deuda para el concepto <concepto> <SQLERRM>
- Tablas: VLRES_DDAS
- Origen: FU_ACTUALIZA_DEUDA (fmt:L14019-L14209)
- Nota del clasificador: DA-08 (H-23): se guarda el usuario de entrada en VLD_USRIO y no el usuario de la base. Pendientes de diseño: UPDATE sin VLD_FCHA_MRA en el WHERE y VLD_NMRO_PGOS = 1 frente a 0 y 2 en otras unidades.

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3741-L3745 | ON-DELETE (SNA)
UPDATE AVSOS_SNSTROS 
   SET SNA_ESTDO_SNSTRO = '06',
       SNA_ESTDO_PGO    = '02' 
 WHERE SNA_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;   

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6389-L6390 | POST-DELETE (VSN)
PR_BORRA_VALOR;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10834-L10859 | PR_BORRA_VALOR
PROCEDURE PR_BORRA_VALOR IS
BEGIN
  DELETE VLRES_SNSTROS
   WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
     AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE
     AND VSN_CDGO_AMPRO  = :VSN_CDGO_AMPRO
     AND VSN_RAM_CDGO    = :VSN_RAM_CDGO
     AND VSN_LQDCION     = '02';
-- SE ELIMINA EN EL WHERE EL TIPO DE LIQUIDACION YA QUE SOLO BORRABA LOS TIPOS 04 Y LOS DEMAS NO. G.G.M. 23/02/2011     
  DELETE FROM VLRES_LQDCION
   WHERE  VLQ_NMRO_SLCTUD   = :SNA_NMRO_ITEM
   -- AND  VLQ_TPO_LQDCION   = '04' 
     AND  VLQ_PRDO          = :SNA_PRDO
     AND  VLQ_RAM_CDGO     = :VSN_RAM_CDGO
     AND  VLQ_CDGO_AMPRO    = :VSN_CDGO_AMPRO
     AND  VLQ_CNCPTO_VLOR   = :VSN_CNCPTO_VLOR
     AND EXISTS (SELECT * FROM LQDCNES_DTLLE
                   WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
                     AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
                     AND LQT_PRDO = VLQ_PRDO
                     AND LQT_SERIE = VLQ_SERIE
                     AND LQT_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
                     AND LQT_ESTDO_LQDCION = '01');
  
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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2065-L2069 | POST-UPDATE (DVA)
IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN
  MOSTRAR_MENSAJE('VA A ACTUALIZAR LA FECHA DE MORA','E',FALSE);
END IF;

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3749-L3770 | POST-INSERT (SNA)
BEGIN
  GUARDAR_ARRENDATARIOS;
EXCEPTION
	WHEN OTHERS THEN
	   MOSTRAR_MENSAJE('ERROR GUARDANDO ARRENDATARIO '||SQLERRM,'e',true);
END;

-- SE QUITA  DE LA FORMA EL INSERT DEL LIMITE SE COLOCO TRIGGER EN VLRES_SNSTROS GGM. 17/03/2011
/*
BEGIN 
  INSERTAR_LIMITE(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO);
  
EXCEPTION
	WHEN OTHERS THEN
	   MOSTRAR_MENSAJE('ERROR INSERTANDO LIMITE '||SQLERRM,'e',true);
END;
*/
  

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
- CRTFCDOS: CER_NMRO_CRTFCDO!, CER_NMRO_PLZA!, CER_CLSE_PLZA!, CER_RAM_CDGO!, CER_CLSE_CRTFCDO!, CER_CDGO_CIASGRO!, CER_CDGO_MNDA!, CER_CDGO_CRTFCDO!, CER_NMRO_IDNTFCCION!, CER_TPO_IDNTFCCION!, CER_DIAS_VGNCIA_ACTUAL!, CER_FCHA_HSTA_ACTUAL!, CER_FCHA_EXPDCION!, CER_FCHA_DSDE_ACTUAL!, CER_TPO_PRDCCION!, CER_ESTDO_PRDCCION!, CER_CMBIO!, CER_PRTCPCION_CMPNIA!, CER_PRTCPCION_AGNTE!, CER_PRCNTJE_IVA!, CER_PRCNTJE_CMSION!, CER_TPO_MDFCCION!, CER_GSTOS_EXPDCION!, CER_VLOR_CMSION!, CER_VLOR_PRMA_NTA!, CER_VLOR_PRMA_TTAL!, CER_VLOR_SLDO!, CER_VLOR_SMA_ASGRDA!, CER_VLOR_IVA!, CER_USRIO!, CER_VLOR_CTA_PRMA, CER_VLOR_PPLRIA, CER_FCHA_MDFCCION!, CER_NMRO_APLCCION, CER_VLOR_CTA_FAX, CER_FCHA_PGO, CER_FCHA_PRDCCION, CER_VLOR_TTAL_CRTFCDO
- DDAS_ARRNDTRIOS: DAR_NMRO_SLCTUD!, DAR_FCHA_MRA!, DAR_TPO_ARRNDTRIO!, DAR_TPO_IDNTFCCION!, DAR_NMRO_IDNTFCCION!, DAR_NMRO_PLZA!, DAR_CLSE_PLZA!, DAR_RAM_CDGO!
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- ESTADO_CTA_RCBOS: EST_SLCTUD, EST_FCHA_MRA, EST_PLZA, EST_FCHA_MVTO, EST_TPO_RCBO, EST_VLOR_AFNZDO, EST_NMRO_RCBO, EST_CIA_CDGO, EST_TPO_RFRNCIA, EST_ORGEN_RCDO, EST_ESTDO_RCBO, EST_CDGO_CNCPTO, EST_FCHA_DSDE, EST_FCHA_HSTA
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LQDCNES: LQD_NMRO_SLCTUD!, LQD_TPO_LQDCION!, LQD_PRDO!, LQD_FCHA_PGO!, LQD_USER!, LQD_FCHA_MDFCCION!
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
- POLIZAS_SIMON: TABLA REMOTA (POLIZAS_SIMON@PSAI_PTRON_TRON.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)
- PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)
- PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_POLIZA_SIMON IN NUMBER) RETURN VARCHAR2
- PKG_OPERACION.PRC_NOVEDADES(SOLICITUD IN NUMBER, POLIZA IN NUMBER, CLASE_POLIZA IN VARCHAR2, RAMO IN VARCHAR2, SUCURSAL IN VARCHAR2, COMPANIA IN VARCHAR2, FECHA_NOVEDAD IN/OUT DATE, AMPARO IN VARCHAR2, CONCEPTO IN VARCHAR2, VALOR_ANT IN NUMBER, CERTIFICADO IN NUMBER, VALOR IN NUMBER, NOVEDAD IN VARCHAR2, ENTRO IN/OUT NUMBER, MODULO IN VARCHAR2, MENSAJE IN/OUT VARCHAR2, USUARIO IN VARCHAR2, CESION IN VARCHAR2, COBRAR IN VARCHAR2, PERIODO IN VARCHAR2, TIPO_TASA_P IN VARCHAR2, TASA_P IN NUMBER, P_NOVEDAD_WEB IN VARCHAR2)
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(P_SOLICITUD IN NUMBER) RETURN DATE
- PK_TERCEROS.CLIENTE_RESTRINGIDO(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)
- PK_TERCEROS.F_NOMBRES(P_NUMERO_DOCUMENTO IN NUMBER, P_TIPO_DOCUMENTO IN VARCHAR2) RETURN VARCHAR2
- ACT_CONSEC(MENSAJE OUT VARCHAR2) RETURN NUMBER
- BUSCAR_CERTIFICADO(POLIZA IN NUMBER, CLASE_POLIZA IN NUMBER, RAMO IN NUMBER, CERTIFICADO IN/OUT NUMBER)
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- IBUSCA_ARRENDATARIO(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN)
- IBUSCA_POLIZA(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)
- FECHA_INGRESO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
