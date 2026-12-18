# Brief de la sección 1: ADMSISA.PKG_RGSTRO_SNSTROS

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

### PRC_SET_OK(P_MENSAJE IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Deja T_RESULTADO en OK con mensaje.
- Reglas: -
- Llama a: -

### PRC_SET_ERROR(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Deja T_RESULTADO con codigo, categoria derivada, mensaje saneado y regla.
- Reglas: -
- Llama a: FUN_CATEGORIA

### PRC_LOG(P_EVENTO IN VARCHAR2, P_DETALLE IN VARCHAR2)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Trazabilidad con DBMS_APPLICATION_INFO.SET_CLIENT_INFO; detalle tecnico solo al log.
- Reglas: -
- Llama a: -

### FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Deriva la categoria del codigo de resultado.
- Reglas: -
- Llama a: -

### PRC_AGREGAR_ADVERTENCIA(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Agrega una notificacion a la lista del contexto; la operacion continua.
- Reglas: -
- Llama a: -

### FUN_ES_AMPARO_ADICIONAL(P_CDGO_AMPRO IN VARCHAR2)
- Tipo: FUN. Visibilidad: privado.
- Descripción: Un amparo es adicional si su codigo esta en 02 a 05; reemplaza GLOBAL.ADICIONALES.
- Reglas: RN-082
- Llama a: -

### PRC_INICIALIZAR_CONTEXTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Inicia el contexto: modo generacion, solicitud tratada como retirada y acumulados de sumarios en cero.
- Reglas: RN-NEW-62
- Llama a: -

### PRC_MAPEAR_PK_DUPLICADA(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Traduce ORA-00001 por constraint (SNA_PK, AMS_PK, VSN_PK, otra) y ORA-02290 a codigo de resultado.
- Reglas: RN-254-A, RN-254-B, RN-254-C, RN-256-A
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_MAPEAR_FK_AVISO_HIJOS_1(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Traduce ORA-02292 de SAL_SNA_FK, PES_SNA_FK, OBS_SNA_FK, LQS_SNA_FK y CND_SNA_FK.
- Reglas: RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E
- Llama a: PRC_SET_ERROR

### PRC_MAPEAR_FK_AVISO_HIJOS_2(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Traduce ORA-02292 de AMS_SNA_FK y AJS_SNA_FK y ORA-02291 de SNA_RMO_FK.
- Reglas: RN-252-F, RN-252-G, RN-250
- Llama a: PRC_SET_ERROR

### PRC_MAPEAR_FK_AMPARO_HIJOS(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Traduce ORA-02292 de VSN_AMS_FK, VPE_AMS_FK, VLD_AMS_FK y VAJ_AMS_FK.
- Reglas: RN-107-A, RN-107-B, RN-107-C, RN-107-D
- Llama a: PRC_SET_ERROR

### PRC_MAPEAR_ERROR_USUARIO_BD(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Errores ORA-20000 a ORA-20999 de triggers y rutinas se devuelven como error de negocio con su primer mensaje saneado.
- Reglas: RN-256-B
- Llama a: PRC_SET_ERROR, PRC_LOG

### PRC_MAPEAR_EXCEPCION(P_SQLCODE IN PLS_INTEGER, P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: privado.
- Descripción: Despacha una excepcion Oracle al mapeo por familia; -3114 a dependencia; resto a error interno generico.
- Reglas: -
- Llama a: PRC_MAPEAR_PK_DUPLICADA, PRC_MAPEAR_FK_AVISO_HIJOS_1, PRC_MAPEAR_FK_AVISO_HIJOS_2, PRC_MAPEAR_FK_AMPARO_HIJOS, PRC_MAPEAR_ERROR_USUARIO_BD, PRC_SET_ERROR, PRC_LOG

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

## Procedimientos de las demás secciones (para decidir los campos de T_CONTEXTO)

Declara en T_CONTEXTO todos los campos que estos procedimientos necesitan leer o escribir:
- [sección 2] PRC_CARGAR_ARRENDATARIO_PRINCIPAL: IBUSCA_ARRENDATARIO: sin arrendatario la solicitud no ha sido estudiada; con arrendatario carga la persona titular.
- [sección 2] PRC_CARGAR_POLIZA_SOLICITUD: IBUSCA_POLIZA; si no resuelve toma poliza de SLCTDES_ESTDIOS con clase y ramo de configuracion y arrendatario de ARRNDTRIOS.
- [sección 2] PRC_CARGAR_DATOS_POLIZA: Lee PLZAS por poliza, clase, ramo, sucursal y compania de entrada; carga tipo, estado, vigencias y poliza SIMON.
- [sección 2] PRC_RECONCILIAR_POLIZA_CESION: Si la poliza de RSGOS_VGNTES difiere se usa esa; luego lee POL_POLIZA_SIMON de PLZAS.
- [sección 2] PRC_CARGAR_MARCAS_DESEMPLEO: Poliza de desempleo vigente, periodo de carencia y arrendatario de referencia P o I; errores dejan POLDESEMPLEO en N.
- [sección 2] PRC_CARGAR_AVISO_EXISTENTE: Lee el aviso por SNA_PK y la deuda vigente; la mora almacenada es ANT_FCHA_MRA; poliza tomada del aviso.
- [sección 2] PRC_CARGAR_PERIODO_CONTABLE: TRAER_PERIODOS: periodo contable y PERIODOS = ROUND(DIAS/30) con FU_RESTA_MES30; devuelve tambien V_PRDO.
- [sección 2] PRC_CARGAR_FECHA_PAGO: PKG_SINIESTROS.FUN_FCHA_PAGO: fecha de pago y periodo; error o fecha nula rechaza.
- [sección 2] PRC_CARGAR_RIESGO_VIGENTE: Lee RSGOS_VGNTES; sin fila advierte retiro y busca el riesgo de recibos a la mora (MAX RIR_FCHA_MDFCCION).
- [sección 2] PRC_CARGAR_FECHA_AUMENTO_RIESGO: Fecha de aumento del valor asegurado del amparo 01 en RSGOS_VGNTES_AMPRO; cualquier error aborta.
- [sección 2] PRC_CARGAR_FECHA_RETIRO: Fecha de retiro: REN_FCHA_NVDAD de la novedad 02 del amparo 01 del certificado del recibo.
- [sección 2] PRC_CARGAR_ESTUDIO_SOLICITUD: BUSCA_ESTUDIO: SLCTDES_ESTDIOS con ARRNDTRIOS; sin fila rechaza; sin seguro toma poliza del estudio y marca direccion requerida.
- [sección 2] PRC_VERIFICAR_ESTUDIO_CABECERA: Cabecera (WHEN-VALIDATE-ITEM SNA_FCHA_AVSO y decision de PR_BUSCAR_RSGOS_VGNTES): sin poliza, o con mora y sin riesgo vigente ni de recibos a la mora, usa PRC_CARGAR_ESTUDIO_SOLICITUD (fuera del seguro, exige direccion); en otro caso solo advierte si no hay estudio y no marca fuera del seguro (DA-30, D-7).
- [sección 2] PRC_CARGAR_TIPO_TARIFA_AMPARO: TAP_TPO_TSA del amparo, ramo, sucursal y compania de entrada; sin fila asume U y advierte.
- [sección 2] PRC_CARGAR_SIGNIFICADOS_ESTADO: Significado de estado de siniestro, de pago y de amparo en CG_REF_CODES; inexistente queda NULL.
- [sección 2] PRC_CARGAR_DEUDA_CONSULTA: Deudas de la solicitud recibida con DVA_ESTDO = 01 (la anulada no aparece).
- [sección 2] PRC_CARGAR_AVISOS_CONSULTA: Avisos con estado de pago 00 o 03, fecha de aviso del primero, poliza y sumarios de avisado y constituido.
- [sección 2] PRC_CARGAR_ARRENDATARIOS_CONSULTA: Arrendatarios vigentes si hay riesgo vigente; si no, los del ultimo retiro (fila mas reciente, RRN_TPO_NIT DESC); solo lectura.
- [sección 2] PRC_CARGAR_DIRECCION_ESTUDIO: Direccion de estudio (tipo E) cuando no se informa la del inmueble; sin fila advierte.
- [sección 2] PRC_CARGAR_CAMBIOS_ARRENDATARIOS: Advierte cambios en RSGOS_SGMNTO y contrato revisado en DTLLE_DCMNTOS_SNSTRO.
- [sección 2] PRC_CARGAR_AVISO_OBJETADO: Advierte si hay aviso de la solicitud con estado 09 y pago 03 (fecha de aviso maxima).
- [sección 2] PRC_CARGAR_CONCEPTOS_CONSULTA: Conceptos del aviso con valor mensual = total / VSN_PRDOS (recuperacion R sin dividir el constituido) y asegurado con F_VALORES_ASEGURADOS.
- [sección 3] PRC_VALIDAR_ENTRADA_CONSULTA: Obligatorios, tipos y rangos de la consulta.
- [sección 3] PRC_VALIDAR_ENTRADA_REGISTRO: Obligatorios del alta, modificacion o amparo adicional; deduce el modo de la operacion.
- [sección 3] PRC_VALIDAR_ENTRADA_ANULACION: La anulacion exige solicitud, mora y siniestro cargados.
- [sección 3] PRC_VALIDAR_ENTRADA_BORRADO: Borrar concepto exige siniestro, ramo, amparo, concepto, solicitud y mora.
- [sección 3] PRC_VALIDAR_SOLICITUD: FU_VALIDA_SOLICITUD: solicitud valida y sin aviso con la misma solicitud y mora.
- [sección 3] PRC_VALIDAR_POLIZA_INDIVIDUAL: Poliza individual: vigente a la mora y primas pagadas (FUN_VALIDA_PAGO_PLZA <> N).
- [sección 3] PRC_VALIDAR_POLIZA_NO_PROVISORIA: Con poliza SIMON: ni provisoria ni anulada; el error de consulta es bloqueante.
- [sección 3] PRC_VALIDAR_FECHA_AVISO: La fecha de aviso no puede ser futura (se rechaza; decision D-02).
- [sección 3] PRC_CALCULAR_RANGO_COBRO: Rango de cobro: HSTA = ultimo dia del mes de aviso, DSDE = primer dia del mes anterior; en la consulta sin mora, la mora de la deuda vigente mas reciente (DA-37); si no hay, la mora propuesta es DSDE; en amparo adicional mora = aviso.
- [sección 3] PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL: Poliza individual: el mes de HSTA no coincide con el fin de vigencia y HSTA no es anterior a la vigencia final.
- [sección 3] PRC_VALIDAR_RANGO_FECHA_MORA: Mora no anterior a 180 dias, no posterior al aviso y no anterior al ingreso al seguro (FUN_FCHA_INGRSO, amparo 01).
- [sección 3] PRC_VALIDAR_MORA_UNICA: Sin aviso previo con solicitud y mora; mora posterior a la del ultimo siniestro con amparo 01.
- [sección 3] PRC_VALIDAR_PAGO_ANTERIOR: PR_VALIDA_PAGO_ANTERIOR: la mora no cae en un rango ya liquidado en estado 03 (cuenta la ultima coincidencia).
- [sección 3] PRC_VERIFICAR_MISMA_MORA: VERIFICAR_SIN_ANTERIOR: reinicia SNSTRO_DOBLE, advierte misma mora (una sola vez) y rechaza recuperacion en cero. Se llama tambien por cada concepto en PRC_ORQ_VALIDAR_CONCEPTOS (DA-36, D-18).
- [sección 3] PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR: Marca SNSTRO_DOBLE si el aviso del mes anterior tiene mas de 1 periodo en el amparo 01 tipo S.
- [sección 3] PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO: Marca SNSTRO_DOBLE si hay liquidacion 03 de otra mora, concepto S, origen distinto de N y E, que cubre la mora.
- [sección 3] PRC_RECHAZAR_DOBLE_REPORTE: Si SNSTRO_DOBLE = S rechaza antes de escribir deuda, aviso, amparos o valores.
- [sección 3] PRC_VALIDAR_AMPARO_ENTRADA: Amparo 02 y 03 no vigentes; el amparo debe existir en AMPROS_PRDCTO con estado V.
- [sección 3] PRC_VALIDAR_AMPARO_ADICIONAL: Amparos adicionales: el aviso ya tiene el amparo 01 y la deuda tiene fecha de desocupacion.
- [sección 3] PRC_VALIDAR_CAUSA: Causa por defecto 01; debe existir en CAUSAS_SNSTRO para el ramo (rechaza; D-03).
- [sección 3] PRC_VALIDAR_VALORES_AVISO: No se crea aviso con avisado y constituido ambos en cero.
- [sección 3] PRC_VALIDAR_DIRECCION_INMUEBLE: Solicitud estudiada y sin seguro exige direccion del inmueble.
- [sección 3] PRC_VALIDAR_DESOCUPACION: Calcula PUEDE_DESOCUPAR: N si ya desocupado o sin permiso IDSCPCION (FUN_PERMISO_USUARIO); notifica sin rechazar (DA-19).
- [sección 3] PRC_VALIDAR_CONCEPTO_PRODUCTO: El concepto existe en VLRES_PRDCTO, esta permitido para ramo y amparo (VLRES_AMPRO_PRDCTO) y define quien provee los valores. Con solicitud no retirada, el filtro de estado de cuenta R aplica solo a los conceptos digitados, no a los que carga el seguro vigente (DA-38).
- [sección 3] PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA: Poliza no SIMON y poliza de desempleo no admiten conceptos de recuperacion R.
- [sección 3] PRC_VALIDAR_CONCEPTO_NO_REGISTRADO: El concepto no esta en otro aviso vigente de la misma solicitud y mora (estados 03, 04, 06 excluidos).
- [sección 3] PRC_VALIDAR_FECHAS_CONCEPTO: Fechas desde y hasta del concepto segun estado de cuenta S u otro.
- [sección 3] PRC_VALIDAR_PERIODOS_CONCEPTO: VSN_PRDOS mayor que 0 antes de cualquier division; advierte cambio de periodos del canon en retiro.
- [sección 3] PRC_VALIDAR_RECUPERACION_MENSUAL_BASE: Concepto S con avisado mensual > constituido en aviso normal exige VPR_VLOR_BSE.
- [sección 3] PRC_CALCULAR_TOTALES_CONCEPTO: Totales = mensual x periodos; constituido de R = avisado / periodos; con aviso A solo queda el valor inicial: en los conceptos 01 y 02 el constituido es el avisado mensual por los periodos y no el constituido digitado (DA-44, D-42). Un concepto digitado en la entrada (sin VSN) recibe sus totales aqui, tambien 01, RE01 y RE02 (DA-33, D-13).
- [sección 3] PRC_CALCULAR_ACUMULADOS_CONCEPTOS: Acumulados de amparo, aviso y deuda desde los conceptos recibidos (sin valores previos de pantalla).
- [sección 3] PRC_VALIDAR_BORRADO_CONCEPTO: No se borra el concepto de un siniestro objetado ni si existe en recibo de caja I, M o T.
- [sección 3] PRC_VALIDAR_PAGOS_ANULACION: No se anula con abonos del inquilino, pagos a inmobiliaria o estado de siniestro 02.
- [sección 3] PRC_VALIDAR_DESFASE_MANUAL: Valor de desfase = (dias/30) x (asegurado 01 + 02); exige valor avisado basico; detecta cambio de dias.
- [sección 3] PRC_CALCULAR_ACUMULADOS_DESFASE: Ajusta acumulados de avisado: suma el desfase; si cambio, resta el previo (valor contra valor).
- [sección 3] PRC_VALIDAR_COHERENCIA_FECHAS: Fecha de aviso del aviso igual a la recibida; en poliza SIMON el dia de mora coincide con el de vigencia inicial.
- [sección 3] PRC_VALIDAR_FECHA_DESDE_LIQUIDACION: Mantis 68851: con conceptos S, VLDO = N y poliza individual, MIN(LQT_FCHA_DSDE) igual a la mora.
- [sección 3] PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO: SNA_MARCA_POLIZA y SNA_MARCA_OPERA_SNSTRO con FUN_TIENE_FECHA_SINIDES y mas de 6 meses redondeados.
- [sección 3] PRC_MARCAR_AVISO_AUMENTO: SNA_DSCRPCION_ESTDO = A si VLOR1 y VLOR2 son no nulos, distintos y distintos de cero.
- [sección 3] PRC_VALIDAR_CONCEPTOS_MINIMOS: El siniestro debe quedar con al menos un concepto (cuenta VLRES_SNSTROS al borrar).
- [sección 3] PRC_ASIGNAR_CONSECUTIVO: Numero de siniestro por ramo con F_NMRCION_SNSTROS si el aviso no lo tiene.
- [sección 3] PRC_PREPARAR_DATOS_AVISO: Defaults del aviso: estados 01 y 00, tipo de cobranza C, valores en cero, herencia de solicitud, mora y poliza; cobrador NULL.
- [sección 3] PRC_PREPARAR_AUDITORIA_AVISO: Certificado con BUSCAR_CERTIFICADO; usuario de entrada y SYSDATE; ultimo pago NULL.
- [sección 3] PRC_PREPARAR_DATOS_DEUDA: Defaults de la deuda: desocupacion, ultimo pago y cartas NULL; reportado N; usuario de entrada y SYSDATE.
- [sección 3] PRC_PREPARAR_DATOS_AMPARO: El amparo hereda la clave del aviso; causa del aviso por defecto; pagado 0 y estado 02; auditoria con usuario de entrada.
- [sección 3] PRC_PREPARAR_DATOS_CONCEPTO: Defaults de VLRES_SNSTROS: claves del amparo, liquidacion 02, fecha de reporte = aviso, estado 02, usuario de entrada.
- [sección 3] PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO: NRO_SOL: solicitud del arrendatario en ARRNDTRIOS con estado A o V segun principal; error es bloqueante.
- [sección 3] PRC_ARMAR_ENTRADA_LIQUIDACION: Arma PKG_LQDCN_SNSTROS.T_ENTRADA en G_ENTRADA_LIQUIDACION: usuario, solicitud, siniestro, ramo, mora, amparo y banderas (genera, adicionales, retiro = S si RETIRADA es S o R, cambio de fecha, vldo) siempre; concepto, avisado mensual (DRV), avisado previo y periodo 1, y periodo 2 solo si tiene fecha desde (DA-39), si hay concepto; sin concepto en curso envia CONCEPTO_BORRADO (borrado, DA-32, D-12). Se limpia al empezar. Quien invoca liquidacion envia esta variable (DA-30, D-9).
- [sección 3] PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO: Si el concepto existe con avisado distinto, invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO (solo lectura) y rechaza si rechaza.
- [sección 3] PRC_CALCULAR_VENCIMIENTO_LIMITE: Vencimiento del limite de cobertura (HIST_LIMITES_COB_INDEM tipo C, ultimo); error o ausencia dejan NULL y se registra en el log.
- [sección 3] PRC_CALCULAR_AJUSTE_CANON_CUOTA: VALIDA_SEGURO_INDEMNIZA: SUM(AMN_VLOR) contra RVL_VLOR para canon y cuota; decide si hay ajuste.
- [sección 3] PRC_CALCULAR_DEUDA_POR_CONCEPTO: Valor de deuda por concepto y reparto secuencial de lo pagado afianzado previo.
- [sección 3] PRC_CALCULAR_RESERVA: Solo polizas tipo C; reserva = suma de asegurado de conceptos 01 y 02; solo si es distinta de cero.
- [sección 3] PRC_CALCULAR_CONCEPTOS_DESFASE: CALCULAR_DESFASE: por concepto 01 y 02 del riesgo vigente, RE01 o RE02, valor = (dias/30) x RVL_VLOR y periodos = dias/30.
- [sección 4] PRC_CARGAR_PERIODO_VIGENTE: RIESGO_PERIODO_ACTUAL: amparo basico B del riesgo vigente, valores por concepto y periodo 1; defaults causa 01 y estado 02.
- [sección 4] PRC_CARGAR_PERIODO_RECIBOS: RIESGO_PERIODO_ANTERIOR: amparo basico y valores del riesgo de recibos; en modo mixto promedia ponderado y llena el periodo 2.
- [sección 4] PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION: Variante R: concepto de recuperacion VPR_VLOR_RCPRCION, constituidos en 0, solo avisado.
- [sección 4] PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO: Mora anterior a la vigencia sin recibo: retiro interpretado, recibo del mes siguiente, o estudio de la solicitud.
- [sección 4] PRC_RESOLVER_CARGA_VIGENTE: Con riesgo vigente: carga del vigente si la mora >= vigencia; sin amparo basico marca A y reparte vigente y recibos; mixto o todo de recibos.
- [sección 4] PRC_RESOLVER_CARGA_RETIRO: Retiro: periodos = TRAER_PERIODOS(fecha de retiro); con mas de uno pasa a recuperacion, VSN_PRDOS 2 y desfase del concepto 01.
- [sección 4] PRC_AJUSTAR_MORA_A_PERIODO: Si la mora es anterior al inicio del primer periodo y no es modo mixto, la mora pasa al inicio del periodo.
- [sección 4] PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL: UP_VLDAR_RGSTRO_SNSTRO en polizas individuales: vigencia SIMON a la mora (lectura de POLIZAS_SIMON); recorta a un periodo si HSTA1 supera la vigencia final.
- [sección 4] PRC_RECALCULAR_CONCEPTO_UNICO: PR_VALIDA_CONCEPTO: recalcula un concepto manual segun vigente o recibos y tarifa M u otra; advierte seguro no vigente.
- [sección 4] PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO: CONCEPTO_PERIODO_ACTUAL y CONCEPTO_PERIODO_ANTERIOR: periodo 1 y 2 de un concepto; dias = periodos x 30 si tarifa M, 1 en otro caso.
- [sección 4] PRC_RECARGAR_POR_CAMBIO_MORA: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA: periodos con TRAER_PERIODOS(mora) solo en amparo no adicional; reparto vigente y recibos; variantes del cambio de mora.
- [sección 4] PRC_AJUSTAR_PRIMER_MES_FRACCIONADO: Cambio de mora con 1 periodo, VLDO N, mora >= dia 15 del mes anterior y dia distinto de 01: primer mes de 30 dias y segundo vacio.
- [sección 4] PRC_DECIDIR_RECORTE_PERIODOS: Maximo 2 periodos: fraccionado (dia de mora <> 1) o no; excepcion por rango de solicitud y rol; con PERIODOS > 2 compara el periodo contable.
- [sección 4] PRC_AJUSTAR_ACUMULADOS_RECORTE: Ajuste de acumulados constituido y avisado en el recorte fraccionado segun marca A (una sola vez para las dos ramas).
- [sección 4] PRC_RECORTAR_FRACCIONADO_CIERRE: Fraccionado con vencimiento a 2 meses en o despues del dia 15 del mes siguiente: 1 periodo de 30 dias o 2 de 60.
- [sección 4] PRC_RECORTAR_FRACCIONADO_ANTERIOR: Fraccionado con vencimiento anterior al dia 15: 2 periodos de 60 dias o 30+30 con aumento; bisiesto, desfase y reubicacion.
- [sección 4] PRC_RECORTAR_NO_FRACCIONADO: No fraccionado (mora dia 1) con mas de 2 periodos: recorte a 2, acumulados y desfase del concepto 01.
- [sección 4] PRC_CARGAR_ARRENDATARIOS_FUENTES: Prioridad de fuentes: riesgo vigente, riesgo de recibos del certificado mas reciente, aprobados si no tiene seguro y fue estudiada.
- [sección 4] PRC_CARGAR_ARRENDATARIOS_FALLBACK: Si ninguna fuente inserto, usa ARRNDTRIOS por ARR_SES_NMRO (sin verificar restringidos).
- [sección 4] PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE: PK_TERCEROS.CLIENTE_RESTRINGIDO por arrendatario de riesgo de recibos, vigente y aprobados; ESTA = 1 advierte y continua.
- [sección 5] PRC_ELIMINAR_DEUDA_HUERFANA: Borra la cabecera DVA vigente de esa mora si no tiene aviso; se ejecuta en persistencia, no en validacion.
- [sección 5] PRC_INSERTAR_DEUDA: INSERT DDAS_VGNTES_ARRNDMNTOS con lista de columnas: estado 01, desfase 0, defaults y usuario de entrada.
- [sección 5] PRC_ACTUALIZAR_DEUDA_MORA: UPDATE de DVA_FCHA_MRA ubicando la fila por la mora anterior; advierte la actualizacion.
- [sección 5] PRC_ACTUALIZAR_DESFASE_DEUDA: UPDATE de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE por la clave solicitud y mora.
- [sección 5] PRC_INSERTAR_AVISO: INSERT AVSOS_SNSTROS con lista de columnas; cualquier error devuelve error generico y el detalle va al log.
- [sección 5] PRC_ACTUALIZAR_AVISO: UPDATE de SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON y SNA_FCHA_MDFCCION por SNA_PK; poliza y ramo no se tocan.
- [sección 5] PRC_INSERTAR_AMPARO: INSERT AMPROS_SNSTROS sin columnas de poliza e incluyendo AMS_VLOR_PGDO = 0.
- [sección 5] PRC_ACTUALIZAR_AMPARO: UPDATE de AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO y AMS_ESTDO por siniestro, ramo y amparo.
- [sección 5] PRC_INSERTAR_CONCEPTO_VALOR: INSERT VLRES_SNSTROS con lista de columnas (fechas VSN_FCHA_DSDE y HSTA solo si existen: D-09).
- [sección 5] PRC_ACTUALIZAR_CONCEPTO_VALOR: UPDATE de VSN_PRDOS, avisado, constituido y fecha de modificacion por clave.
- [sección 5] PRC_ELIMINAR_CONCEPTO_VALOR: DELETE de la fila del concepto en VLRES_SNSTROS.
- [sección 5] PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES: FU_BORRA_CONCEPTO_DEUDA; si FALSE rechaza; con RE01 reinicia desfase de la deuda; resta avisado y constituido del concepto en amparo y aviso.
- [sección 5] PRC_ANULAR_AVISO_Y_DEUDA: Anulacion logica: aviso a 06 y pago 02; deuda a 04 con usuario y fecha; sin fila actualizada se corta.
- [sección 5] PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES: Caso de cobranza a 03 y liquidaciones del siniestro a 02; los pasos previos se deshacen con el ROLLBACK de la operacion.
- [sección 5] PRC_UPSERT_RE01_DESDE_DESFASE: Upsert del concepto RE01 del amparo 01 con avisado = DVA_VLOR_DSFSE y periodos = dias/30 sin redondeo (UPDATE y luego INSERT).
- [sección 5] PRC_UPSERT_RECUPERACION_CONCEPTOS: Upsert de RE01 y RE02 calculados en VLRES_SNSTROS.
- [sección 5] PRC_REFLEJAR_RECUPERACION_EN_DEUDA: Refleja RE01 y RE02 en VLRES_DDAS (origen G, pagos 0); el UPDATE incluye solicitud y mora en el WHERE.
- [sección 5] PRC_INSERTAR_AJUSTE_CANON_CUOTA: INSERT en AMNTOS_SNSTROS con lista de columnas del ajuste de canon (01) y de cuota (02) del ramo de configuracion.
- [sección 5] PRC_AJUSTAR_DEUDA_CANON_CUOTA: Suma a VLD_VLOR_CNSTTDO de los conceptos 01 y 02 la diferencia por VSN_PRDOS si se inserto ajuste.
- [sección 5] PRC_RECONSTRUIR_DEUDA_VALORES: FU_ACTUALIZA_DEUDA: borra VLRES_DDAS sin recibo y upsert por concepto con usuario de entrada; INSERT con lista de columnas.
- [sección 5] PRC_VERIFICAR_DEUDA_GENERADA: Tras reconstruir debe haber al menos una fila en VLRES_DDAS de la solicitud y mora (parametros, no items).
- [sección 5] PRC_VERIFICAR_AVISO_CREADO: Tras persistir, la cabecera de la deuda y el aviso deben existir.
- [sección 5] PRC_INSERTAR_VALORES_DEUDA_FALTANTES: Inserta en VLRES_DDAS los conceptos del siniestro sin fila (constituido si estado de cuenta S, avisado en los demas; origen G, pagos 2).
- [sección 5] PRC_UPSERT_RECUPERACION_MENSUAL: Recuperacion mensual: upsert del concepto base VPR_VLOR_BSE (liquidacion 02) y AMN_VLOR_FRA del aumento.
- [sección 5] PRC_INSERTAR_AUMENTOS_CONCEPTO: Conceptos 01 y 02 se registran en AMNTOS_SNSTROS: aumento del mes 1, mes 2 si periodos = 2, o una fila.
- [sección 5] PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO: Cambio de avisado de 01 o 02: AMN_VLOR = menor de avisado y constituido por periodo; con marca A borra el aumento del mes siguiente.
- [sección 5] PRC_ACTUALIZAR_RECUPERACION_RM: RM01 y RM02 actualizan AMN_VLOR_FRA del aumento del canon o la cuota en aviso normal.
- [sección 5] PRC_REGISTRAR_SINIESTRO_NUEVO: INSERT SNSTROS_NUEVOS con lista de columnas (duplicado se ignora); sin conceptos 01 restantes marca tipo R.
- [sección 5] PRC_COPIAR_RESPONSABLE_COBRO: Lee responsable de cobro y alistamiento (tablas remotas) y actualiza CARPETA_UBICACION con usuario de entrada; ver D-06.
- [sección 5] PRC_INSERTAR_DIRECCION_RIESGO: Ciudad principal de PRMTROS y INSERT DIRECCIONES tipo R con lista de columnas, desde el primer principal o inquilino; duplicado se ignora.
- [sección 5] PRC_ASOCIAR_ARRENDATARIOS_DEUDA: INSERT DDAS_ARRNDTRIOS con lista de columnas por arrendatario; debe quedar al menos uno.
- [sección 5] PRC_SOLICITAR_ARCHIVO_SOLICITUD: INSERT SLCTDES_ENVIAR_AREAS area 14 por solicitud de arrendatario; duplicado se ignora; en aprobados sin verificar NMRO_SOL nulo.
- [sección 5] PRC_OBJETAR_POR_LIMITE: Si vencimiento del limite <= mora advierte e invoca PKG_OBJETAR_SUBSANAR.PRC_OBJETAR; mensaje de salida rechaza.
- [sección 5] PRC_INGRESAR_RESERVA: PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA; con mensaje rechaza (esa rutina hace ROLLBACK propio: va al final, ver D-07).
- [sección 5] PRC_INVOCAR_LIQUIDACION_ALTA: Tras insertar un concepto 01 o 02 invoca PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION con P_CONFIRMAR FALSE; rechazo se devuelve generico. Como la forma, sin un periodo con fecha desde y valor positivo no liquida y el siniestro se registra (DA-35, D-15).
- [sección 5] PRC_INVOCAR_LIQUIDACION_CAMBIO: Cambio de avisado de 01 o 02 con un periodo de fecha desde y valor positivo (DA-35, DA-37): aviso A invoca PRC_CAMBIAR_LIQUIDACION y PRC_CAMBIAR_SEGURO; otro caso PRC_GENERAR_LIQUIDACION (P_CONFIRMAR FALSE).
- [sección 5] PRC_INVOCAR_VALIDAR_CUOTA: Antes de generar la deuda invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA (VALIDA_CNCPTO_SIN no se invoca: DA-06).
- [sección 5] PRC_INVOCAR_BORRADO_LIQUIDACION: Despues de borrar la fila del concepto invoca PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO (aumentos, liquidaciones y PR_BORRA_VALOR).
- [sección 6] PRC_ORQ_CONSULTAR_CABECERA: Consulta: arrendatario, poliza, vigencia, desempleo y carencia, validaciones de solicitud y poliza; excepcion no controlada devuelve error generico. No reinicia el contexto: lo inicia la operacion publica antes de validar la entrada, asi se conservan la fecha de aviso y la mora informadas (DA-28, D-1).
- [sección 6] PRC_ORQ_CONSULTAR_FECHAS: Consulta: fecha de aviso, rango de cobro, mora propuesta, fecha de pago, periodos y avisos objetados.
- [sección 6] PRC_ORQ_CONSULTAR_LISTADOS: Consulta: deuda, avisos con significados, conceptos, arrendatarios, direccion de estudio y bandera de desocupacion.
- [sección 6] PRC_ORQ_CARGAR_CONCEPTOS_ALTA: Decide carga automatica (amparo basico sin conceptos, no adicional) o manual (RN-NEW-88); alta ejecuta una sola vez la carga de riesgos; en la automatica: vigente, retiro solo si hay riesgo de recibos a la mora, y si no hay ninguno el estudio sin conceptos ni fecha de retiro (BUSCA_ESTUDIO, DA-31, D-11); cambio de mora usa la recarga; aplica recorte y vigencia SIMON. Con conceptos digitados fija y valida el amparo (PRC_VALIDAR_AMPARO_ENTRADA, DA-34, D-14).
- [sección 6] PRC_ORQ_VALIDAR_CABECERA_ALTA: Alta: cabecera, poliza, causa, direccion y desocupacion, sin escribir.
- [sección 6] PRC_ORQ_VALIDAR_FECHAS_ALTA: Alta: fechas y VERIFICAR_SIN_ANTERIOR (doble reporte) antes de escribir.
- [sección 6] PRC_ORQ_VALIDAR_CONCEPTOS: Valida y calcula cada concepto del amparo, la edicion directa de registrados, el desfase y los acumulados; en el alta o con cambio de mora verifica misma mora y recuperacion en cero por concepto (DA-36); antes y despues de los totales de cada concepto marca EXISTE y CAMBIO_AVSDO con PRC_PREPARAR_DATOS_CONCEPTO, que leen los totales y la edicion de registrados (DA-46, D-43); despues rechaza el alta con avisado y constituido en cero (RN-032).
- [sección 6] PRC_ORQ_VALIDAR_MODIFICACION: Modificacion: carga el aviso, con el aviso cargado rechaza la fecha de aviso distinta (RN-146, DA-36) y fija el amparo de los conceptos (entrada o basico, DA-36), rechaza el cambio de mora de un siniestro registrado (RN-NEW-38, DA-37; la poliza y el ramo no se escriben, RN-NEW-52) y valida conceptos.
- [sección 6] PRC_ORQ_VALIDAR_AMPARO_ADICIONAL: Amparo adicional 04 o 05: requisitos del aviso y la deuda, validacion del amparo y de sus conceptos manuales; no toca mora ni deuda.
- [sección 6] PRC_ORQ_PERSISTIR_CABECERA_ALTA: Alta: arrendatarios, consecutivo, deuda, aviso, amparo y, si hay desfase activado, recuperacion tras el amparo.
- [sección 6] PRC_ORQ_PERSISTIR_CONCEPTOS: Por concepto: inserta o actualiza, aumentos, recuperacion mensual y liquidacion 01 y 02; registra el siniestro nuevo.
- [sección 6] PRC_ORQ_PERSISTIR_DESFASE: Con DVA_VLOR_DSFSE distinto de 0: primero RE01 con el valor del desfase (RN-078-B, como la validacion del item en la forma) y despues CALCULAR_DESFASE: conceptos RE01 y RE02 con dias/30 por el valor vigente, reflejo en la deuda y persistencia del desfase. El valor calculado queda como final (DA-40).
- [sección 6] PRC_ORQ_PERSISTIR_ARRENDATARIOS: GUARDAR_ARRENDATARIOS: fuentes por prioridad, restringidos, direccion de riesgo, asociacion a la deuda y peticion a archivo.
- [sección 6] PRC_ORQ_CERRAR_DEUDA: VALIDAR_CUOTA, ajuste de canon y cuota, reconstruccion y verificacion de la deuda, valores faltantes.
- [sección 6] PRC_ORQ_INTEGRACIONES_FINALES: Responsable de cobro, objecion por limite y, al final, la reserva (su rutina hace ROLLBACK propio).
- [sección 6] PRC_ORQ_REGISTRAR: Despacha alta, modificacion o amparo adicional: toda la validacion primero, luego la persistencia, sin COMMIT.
- [sección 6] PRC_ORQ_ANULAR: Valida y propaga la anulacion logica. No consulta permisos (decision D-05). No se exponen borrado de aviso, amparo ni deuda: las guardas de borrado se cumplen por construccion.
- [sección 6] PRC_ORQ_BORRAR_CONCEPTO: Borrar concepto: validaciones, deuda del concepto y totales, borrar la fila de VLRES_SNSTROS y despues liquidacion (DA-19).
- [sección 6] PRC_ARMAR_SALIDA_CONSULTA: Copia a T_CONSULTA_SOLICITUD los datos calculados en el contexto (titular, poliza, fechas, periodo, periodos y banderas), el riesgo como una fila de RIESGOS (origen V si hay riesgo vigente, R si es de recibos, amparo 01) y los conceptos sugeridos de P_CTX.CONCEPTOS con origen S despues de los existentes (origen E). Sin SQL (DA-28, D-2).
- [sección 7] PRC_CONSULTAR_SOLICITUD: Solo lectura: valida solicitud y poliza, calcula fechas y periodos, devuelve riesgos, conceptos sugeridos, avisos y arrendatarios. Antes de devolver (tambien ante excepcion) copia el contexto a P_CONSULTA con PRC_ARMAR_SALIDA_CONSULTA (DA-28, D-2).
- [sección 7] PRC_REGISTRAR_SINIESTRO: Alta o modificacion del aviso o alta de un amparo adicional en una transaccion: valida todo, persiste, un unico COMMIT al final y ROLLBACK ante error; con P_CONFIRMAR FALSE solo devuelve el resultado.
- [sección 7] PRC_ANULAR_SINIESTRO: Anula aviso y deuda; COMMIT inmediato sin confirmacion y mensaje de exito 'El siniestro ha sido anulado'; ROLLBACK ante error.
- [sección 7] PRC_BORRAR_CONCEPTO: Borra un concepto de valor y deja que liquidacion limpie aumentos y liquidaciones; COMMIT o ROLLBACK segun P_CONFIRMAR.
Las demás secciones se generan EN PARALELO con la tuya y no pueden agregar campos: no omitas ninguno.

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


## Reglas a implementar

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

### RN-NEW-62 (adaptada, estado, F10)
- Descripción: Al iniciar la carga automática se inicializan las banderas y acumulados del aviso: RETIRADA = 'S', GLOBAL.GENERA = 'S' (omite validaciones de VSN_CNCPTO_VLOR y DRV_VLOR_AVSDO), GLOBAL.YA_GENERO = 'S', AMBOS = 'N' y los acumulados SUM_SNA_VLOR_AVSDO / SUM_SNA_VLOR_CNSTTDO en 0.
- Regla: La carga automática se ejecuta en modo generación: sin validar VSN_CNCPTO_VLOR ni valor avisado, tratando la solicitud como retirada y con los acumulados de sumarios de la deuda en cero.
- Mensaje: -
- Tablas: -
- Origen: PR_BUSCAR_RSGOS_VGNTES (fmt:L10227-L10232)
- Nota del clasificador: Banderas RETIRADA, GENERA, YA_GENERO y AMBOS son estado de pantalla.

## Código fuente de la forma citado por las reglas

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
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5554-L5639 | ON-ERROR (AMS)
/* CGTE$BLK_LEVEL_ERROR_TRAP */
/* Trap errors returning from the server and report in a user */
/*   friendly manner                                          */
BEGIN
  DECLARE
    err_code        CONSTANT NUMBER         := ERROR_CODE;
    err_type        CONSTANT VARCHAR2(3)    := ERROR_TYPE;
    server_err               NUMBER         := abs(DBMS_ERROR_CODE);
    server_msg               VARCHAR2(2000) := DBMS_ERROR_TEXT;
    constraint_name          VARCHAR2(61);
  BEGIN
    MENSAJE_ERRORES;
    IF (err_type = 'FRM' AND    
        err_code IN (40506, 40508, 40509, 40510) ) THEN
 
      /* Remove recursive errors from the top of the stack */
      WHILE (server_err = 604) LOOP
        CGTE$POP_ERROR_STACK(server_err, server_msg);
      END LOOP;
 
      /* Check and report the generic constraint violations */
      IF ( CGTE$CHECK_CONSTRAINT_VIO(server_err, server_msg) ) THEN
        RAISE FORM_TRIGGER_FAILURE;
      END IF;
 
      /* Check and report the constraint violations specific to this
         block */
      constraint_name := CGTE$STRIP_CONSTRAINT(server_msg);
 
      /* FK - Parent key not found */
      IF (server_err = 2291) THEN
        IF (constraint_name = 'AMS_APR_FK') THEN
          message('Error: Esta Descripcion no Existe');
        ELSE
          message(server_msg);
        END IF;
        RAISE FORM_TRIGGER_FAILURE;
      END IF;
 
      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'VSN_AMS_FK') THEN
            MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan
Valores Siniestros','E',TRUE);
          ELSIF (constraint_name = 'VPE_AMS_FK') THEN
             MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan

Valores Pagos Efectuados ','E',TRUE);
          ELSIF (constraint_name = 'VLD_AMS_FK') THEN
             MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan

Valores Deudas ','E',TRUE);
          ELSIF (constraint_name = 'VAJ_AMS_FK') THEN
              MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan

Valores Ajustados ','E',TRUE);
          ELSE
            message(server_msg);
            RAISE FORM_TRIGGER_FAILURE;
          END IF;
        ELSIF (err_code = 40509) THEN
          message(server_msg);
         RAISE FORM_TRIGGER_FAILURE;
        END IF;
     END IF;
    END IF;
 
    IF (err_type = 'FRM' AND    
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
         MOSTRAR_MENSAJE('Error:Debe Tener un Registro de Avisos Siniestros para Buscar Amparos','E',TRUE);
      ELSIF (err_code = 41106) THEN
         MOSTRAR_MENSAJE('Error:Debe Tener un Registro en Avisos Siniestros para Insertar Amparos','E',TRUE);
      END IF;
    END IF;
 
    /* If error not found, issue default message */
    message(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT);
    RAISE FORM_TRIGGER_FAILURE;
 
  END;
  MENSAJE_INFORMATIVOS;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3793-L3888 | ON-ERROR (SNA)
/* CGTE$BLK_LEVEL_ERROR_TRAP */
/* Trap errors returning from the server and report in a user */
/*   friendly manner                                          */
BEGIN
  DECLARE
    err_code        CONSTANT NUMBER         := ERROR_CODE;
    err_type        CONSTANT VARCHAR2(3)    := ERROR_TYPE;
    server_err               NUMBER         := abs(DBMS_ERROR_CODE);
    server_msg               VARCHAR2(2000) := DBMS_ERROR_TEXT;
    constraint_name          VARCHAR2(61);
  BEGIN
     MENSAJE_ERRORES;
    IF (err_type = 'FRM' AND    
        err_code IN (40506, 40508, 40509, 40510) ) THEN
 
      /* Remove recursive errors from the top of the stack */
      WHILE (server_err = 604) LOOP
        CGTE$POP_ERROR_STACK(server_err, server_msg);
      END LOOP;
 
      /* Check and report the generic constraint violations */
      IF ( CGTE$CHECK_CONSTRAINT_VIO(server_err, server_msg) ) THEN
        RAISE FORM_TRIGGER_FAILURE;
      END IF;
 
      /* Check and report the constraint violations specific to this
         block */
      constraint_name := CGTE$STRIP_CONSTRAINT(server_msg);
 
      /* FK - Parent key not found */
      IF (server_err = 2291) THEN
        IF (constraint_name = 'SNA_RMO_FK') THEN
          MOSTRAR_MENSAJE('Este Ramo no Existe','E',TRUE);
        ELSIF (constraint_name = 'SNA_CAS_FK') THEN
          MOSTRAR_MENSAJE('La Combinacion Causa y Ramo no Existe','E',TRUE);
        ELSE
          message(server_msg);
          RAISE FORM_TRIGGER_FAILURE;
        END IF;
     END IF;
 
      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SAL_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Siniestros Altra ','E',TRUE);
          ELSIF (constraint_name = 'PES_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Pagos Efectuados Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'OBS_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Objeciones Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'LQS_SNA_FK') THEN
           MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Liquidaciones Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'CND_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Contratos por Devolver ','E',TRUE);
          ELSIF (constraint_name = 'AMS_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Amparos Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'AJS_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Ajustes Siniestros ','E',TRUE);
          ELSE
            message(server_msg);
            RAISE FORM_TRIGGER_FAILURE;
          END IF;
        ELSIF (err_code = 40509) THEN
          message(server_msg);
          RAISE FORM_TRIGGER_FAILURE;
        END IF;
      END IF;
    END IF;
 
    IF (err_type = 'FRM' AND    
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      MOSTRAR_MENSAJE('Error: Debe Tener un Registro de Deuda para Buscar en Avisos Siniestros','E',TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    ELSIF (err_code = 41106) THEN
      MOSTRAR_MENSAJE('Error:Debe Tener un Registro de Deuda para Insertar en Avisos Siniestros','E',TRUE);
      RAISE FORM_TRIGGER_FAILURE;
      END IF;
    END IF;
 
    /* If error not found, issue default message */
    message(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT);
    RAISE FORM_TRIGGER_FAILURE;
 
  END;
  MENSAJE_INFORMATIVOS;
END;

```

```plsql
-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9479-L9524 | CGTE$CHECK_CONSTRAINT_VIO
/* CGTE$CHECK_CONSTRAINT_VIO */
FUNCTION CGTE$CHECK_CONSTRAINT_VIO(
   P_SERVER_ERR IN NUMBER        /* Server error message */
  ,P_SERVER_MSG IN VARCHAR2)     /* Server error number  */
RETURN BOOLEAN IS
/* Check and report Primary/Unique Key, Check Constraint and User */
/* Defined Constraint violations                                  */
  constraint_name VARCHAR2(61);  /* Violated constraint */
  
BEGIN
  /* Check if the error code is one we are interested in */
  IF ( NOT (P_SERVER_ERR IN  (1, 2290) OR
           (P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999) ) )
  THEN
    RETURN( FALSE );
  END IF;
 
  /* Deal with user defined errors */
  IF (P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999) THEN
    message('Error: '||CGTE$STRIP_FIRST_ERROR(P_SERVER_MSG));
    RETURN( TRUE );
  END IF;
  :V_ERROR := 'N';
 
  /* Deal with Primary/Unique Key and Check Constraint violations */
  constraint_name := CGTE$STRIP_CONSTRAINT(P_SERVER_MSG);
  IF (P_SERVER_ERR = 1) THEN
    IF (constraint_name = 'DVA_PK') THEN
      MOSTRAR_MENSAJE('Existe un Registro con la misma Solicitud y Fecha de Mora','E',FALSE);
    ELSIF (constraint_name = 'SNA_PK') THEN
      MOSTRAR_MENSAJE('Existe un Registro para el mismo Siniestro y Ramo','E',FALSE);
    ELSIF (constraint_name = 'AMS_PK') THEN
      MOSTRAR_MENSAJE('Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro','E',FALSE);
    ELSIF (constraint_name = 'VSN_PK') THEN
    	:V_ERROR := 'S';
      MOSTRAR_MENSAJE('Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto','E',FALSE);
    ELSE
      message(P_SERVER_MSG);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    message(P_SERVER_MSG);
  END IF;
  RETURN( TRUE );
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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AJSTES_SNSTROS: AJS_FCHA_AJSTE!, AJS_CDGO_AJSTDOR!, AJS_RAM_CDGO!, AJS_NMRO_SNSTRO!, AJS_VLOR_AJSTE!, AJS_VLOR_HNRRIOS!, AJS_USRIO!, AJS_FCHA_MDFCCION!
- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- ARRNDTRIOS: ARR_NMRO_SLCTUD!, ARR_NMRO_IDNTFCCION!, ARR_TPO_IDNTFCCION!, ARR_SES_NMRO!, ARR_TPO_ARRNDTRIO!, ARR_CNFRMCION_EXTRCTOS!, ARR_CNFRMCION_LBRAL_ACTVDAD!, ARR_CNFRMCION_ARRNDDOR!, ARR_CNFRMCION_PRSNA!, ARR_CNFRMCION_RFRNCIAS!, ARR_CNFRMCION_BIEN_INMBLES!, ARR_ESTBLDAD_SLDOS!, ARR_ESTDO!, ARR_PSO_ANXOS!, ARR_USRIO!, ARR_FCHA_ACTLZCION!, ARR_OBSRVCNES, ARR_ESTADO_BSEDTOS
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- CAUSAS_SNSTRO: CAS_CDGO_CAUSA!, CAS_RAM_CDGO!, CAS_DSCRPCION!, CAS_USRIO!, CAS_FCHA_MDFCCION!
- CG_REF_CODES: RV_LOW_VALUE!, RV_HIGH_VALUE, RV_ABBREVIATION, RV_DOMAIN!, RV_MEANING, RV_TYPE
- CNTRTOS_DVLVER: CND_CDGO_DVLCION!, CND_FCHA_DVLCION!, CND_NMRO_SNSTRO!, CND_RAM_CDGO!, CND_USRIO!, CND_FCHA_MDFCCION!, CND_TXTO, CND_MDLO_RLZA
- DDAS_ARRNDTRIOS: DAR_NMRO_SLCTUD!, DAR_FCHA_MRA!, DAR_TPO_ARRNDTRIO!, DAR_TPO_IDNTFCCION!, DAR_NMRO_IDNTFCCION!, DAR_NMRO_PLZA!, DAR_CLSE_PLZA!, DAR_RAM_CDGO!
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- DIRECCIONES: DI_SOLICITUD!, DI_TPO_DRCCION!, DI_DIRECCION!, DI_DIVPOL_CODIGO!, DI_USRIO!, DI_FCHA_MDFCCION!, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA
- DTLLE_DCMNTOS_SNSTRO: DDS_NMRO_ITEM!, DDS_CODIGO_DOCUMENTO!, DDS_NMRO_PLZA!, USUARIO_MODIFICACION, FECHA_MODIFICACION
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LQDCNES_SNSTROS: LQS_NMRO_SNSTRO!, LQS_RAM_CDGO!, LQS_TPO_LQDCION!, LQS_FCHA_DSDE!, LQS_FCHA_HSTA!, LQS_FCHA_PGO!, LQS_NMRO_DIAS, LQS_USRIO!, LQS_FCHA_MDFCCION!
- OBJCNES_SNSTROS: OBS_CDGO_OBJCION!, OBS_CDGO_AMPRO!, OBS_NMRO_SNSTRO!, OBS_RAM_CDGO!, OBS_USRIO!, OBS_FCHA_MDFCCION!, OBS_FCHA_OBJCION, OBS_FCHA_SBSNCION, OBS_SUBSANA!, OBS_TXTO, OBS_TPO!
- PGOS_EFCTDOS_SNSTROS: PES_FCHA_PGO!, PES_NMRO_PLZA!, PES_CLSE_PLZA!, PES_RAM_CDGO!, PES_NMRO_SNSTRO!, PES_VLOR_PGDO!, PES_VLOR_SNSTRO!, PES_VLOR_RCPRCNES!, PES_FCHA_DSDE!, PES_FCHA_HSTA!, PES_NMRO_DIAS!, PES_TPO_PAGO!, PES_USRIO!, PES_FCHA_MDFCCION!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- PRMTROS: PAR_CDGO!, PAR_MDLO!, PAR_VLOR1!, PAR_SUC_CDGO!, PAR_SUC_CIA_CDGO!, PAR_TPO_PRMTRO!, PAR_DSCRPCION!, PAR_VLOR2, PAR_VLOR_RFRNCIA, PAR_RFRNCIA, PAR_USRIO!, PAR_FCHA_ACTLZCION!, PAR_FCHA_CREACION!
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_RCBOS_AMPRO: RRA_CDGO_AMPRO!, RRA_NMRO_CRTFCDO!, RRA_NMRO_ITEM!, RRA_NMRO_PLZA!, RRA_CLSE_PLZA!, RRA_RAM_CDGO!, RRA_NMRO_IDNTFCCION!, RRA_TPO_IDNTFCCION!, RRA_VLOR_ASGRDO_TTAL!, RRA_VLOR_ASGRDO_FLTNTE!, RRA_VLOR_PRMA_NTA!, RRA_VLOR_PRMA_ANUAL!, RRA_FCHA_DSDE_ACTUAL!, RRA_FCHA_HSTA_ACTUAL!, RRA_DIAS_VGNCIA_ACTUAL!, RRA_TPO_TSA!, RRA_TSA_AMPRO!, RRA_PRCNTJE_DDCBLE!, RRA_TPO_DDCBLE!, RRA_MNMO_DDCBLE!, RRA_PRCNTJE_INDCE!, RRA_VLOR_BSE_INDCE!, RRA_USRIO!, RRA_FCHA_MDFCCION!, RRA_PRCNTJE_DSCNTO, RRA_PRCNTJE_RCRGO
- RSGOS_RCBOS_AVLOR: RAV_CDGO_AMPRO!, RAV_NMRO_ITEM!, RAV_NMRO_CRTFCDO!, RAV_NMRO_PLZA!, RAV_CLSE_PLZA!, RAV_RAM_CDGO!, RAV_CNCPTO_VLOR!, RAV_VLOR!, RAV_FCHA_MDFCCION!, RAV_USRIO!, RAV_PRIMA_NETA, RAV_PRIMA_NETA_ANT, RAV_VALOR_IVA, RAV_VALOR_IVA_ANT, RAV_TASA
- RSGOS_RCBOS_NVDAD: REN_FCHA_NVDAD!, REN_CDGO_AMPRO!, REN_NMRO_ITEM!, REN_NMRO_CRTFCDO!, REN_NMRO_PLZA!, REN_CLSE_PLZA!, REN_RAM_CDGO!, REN_TPO_NVDAD!, REN_VLOR_DFRNCIA!, REN_FCHA_MDFCCION!, REN_USRIO!
- RSGOS_SGMNTO: RSG_CODIGO, RSG_SLCTD, RSG_NMRO_IDNTFCCION, RSG_TPO_IDNTFCCION, RSG_TPO_NIT, RSG_ESTADO, RSG_FCHA_MDFCCION, RSG_OBSERVACION
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- RSGOS_VGNTES_AMPRO: RVA_CDGO_AMPRO!, RVA_RAM_CDGO!, RVA_NMRO_ITEM!, RVA_NMRO_PLZA!, RVA_CLSE_PLZA!, RVA_PRS_NMRO_IDNTFCCION!, RVA_PRS_TPO_IDNTFCCION!, RVA_NMRO_CRTFCDO!, RVA_VLOR_ASGRDO_TTAL!, RVA_VLOR_ASGRDO_FLTNTE!, RVA_VLOR_PRMA_NTA!, RVA_VLOR_PRMA_ANUAL!, RVA_FCHA_DSDE_ACTUAL!, RVA_FCHA_HSTA_ACTUAL!, RVA_DIAS_VGNCIA_ACTUAL!, RVA_TPO_TSA!, RVA_TSA_AMPRO!, RVA_PRCNTJE_DDCBLE!, RVA_TPO_DDCBLE!, RVA_MNMO_DDCBLE!, RVA_PRCNTJE_INDCE!, RVA_VLOR_BSE_INDCE!, RVA_USRIO!, RVA_FCHA_MDFCCION!, RVA_PRCNTJE_DSCNTO, RVA_PRCNTJE_RCRGO
- RSGOS_VGNTES_AVLOR: RVL_CDGO_AMPRO!, RVL_RAM_CDGO!, RVL_NMRO_ITEM!, RVL_NMRO_PLZA!, RVL_CLSE_PLZA!, RVL_CNCPTO_VLOR!, RVL_VLOR!, RVL_USRIO!, RVL_FCHA_MDFCCION!, RVL_PRIMA_NETA, RVL_PRIMA_NETA_ANT, RVL_VALOR_IVA, RVL_VALOR_IVA_ANT, RVL_TASA
- SLCTDES_ENVIAR_AREAS: SEA_CDGO_AREA!, SEA_CIA_CDGO!, SEA_NMRO_SLCTUD!, SEA_USRIO_PIDE!, SEA_USRIO!, SEA_FCHA_ACTLZCION!
- SLCTDES_ESTDIOS: SES_NMRO!, SES_NMRO_PLZA!, SES_CLSE_PLZA!, SES_RAM_CDGO!, SES_FCHA_INGRSO!, SES_TPO_SLCTUD!, SES_DSTNO_INMBLE!, SES_TPO_INMBLE!, SES_CNON_ARRNDMNTO!, SES_CTA_ADMNSTRCION!, SES_CDGO_ANLSTA!, SES_VLR_ESTDIO!, SES_NMRO_ESTDIOS_RLZDOS!, SES_FCHA_LMTE_RSLTDO!, SES_FCHA_ULTMO_RSLTDO, SES_USRIO!, SES_FCHA_ACTLZCION!, SES_CLFCACCION_GLBAL, SES_VLOR_DESCTO, SES_PGO_PGDO, SES_USRIO_DESC, SES_VLOR_FCTRA, SES_DEUDA, SES_SUC_CDGO, SES_TPO_IDNTFCCION, SES_NMRO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION, SES_UAR, SES_ESTRATEGIA, SES_SISTEMA_ORIGEN
- SNSTROS_ALTRA: SAL_CDGO_AMPRO!, SAL_NMRO_SNSTRO!, SAL_NMRO_PLZA!, SAL_CLSE_PLZA!, SAL_RAM_CDGO!, SAL_PRDO_PGO!, SAL_ALTRA!, SAL_PRDO_AVSO!, SAL_VLOR_PGDO!, SAL_USRIO!, SAL_FCHA_MDFCCION!
- SNSTROS_NUEVOS: SNV_FCHA_PGO!, SNA_NMRO_PLZA!, SNV_NMRO_ITEM!, SNV_FCHA_MRA!, SNV_NMRO_SNSTRO!, SNV_RAM_CDGO!, SNV_CDGO_AMPRO!, SNV_TIPO_SNSTRO!, SNV_USRIO_CREACION!, SNV_FCHA_CREACION!
- VLRES_AJSTDOS: VAJ_RAM_CDGO!, VAJ_CDGO_AMPRO!, VAJ_CDGO_AJSTDOR!, VAJ_NMRO_SNSTRO!, VAJ_CNCPTO_VLOR!, VAJ_FCHA_AJSTE!, VAJ_VLOR!, VAJ_USRIO!, VAJ_FCHA_MDFCCION!
- VLRES_AMPRO_PRDCTO: VAR_RAM_CDGO!, VAR_CDGO_AMPRO!, VAR_CNCPTO_VLOR!, VAR_USRIO!, VAR_FCHA_MDFCCION!, VAR_INCLUIR_CRTLA, VAR_TXTO_LMTE_CBRTRA
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_PGO_EFCTDOS: VPE_RAM_CDGO!, VPE_CDGO_AMPRO!, VPE_NMRO_SNSTRO!, VPE_CNCPTO_VLOR!, VPE_VLOR!, VPE_FCHA_PGO!, VPE_USRIO!, VPE_FCHA_MDFCCION!
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- CARPETA_UBICACION: TABLA REMOTA (ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- POLIZAS_SIMON: TABLA REMOTA (POLIZAS_SIMON@PSAI_PTRON_TRON.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)
- PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)
- PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_POLIZA_SIMON IN NUMBER) RETURN VARCHAR2
- PKG_SINIESTROS.FUN_FCHA_PAGO(P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_PERIODO OUT VARCHAR2) RETURN DATE
- PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(P_SOLICITUD IN NUMBER) RETURN DATE
- PK_TERCEROS.CLIENTE_RESTRINGIDO(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)
- BUSCAR_CERTIFICADO(POLIZA IN NUMBER, CLASE_POLIZA IN NUMBER, RAMO IN NUMBER, CERTIFICADO IN/OUT NUMBER)
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FUN_FCHA_INGRSO(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
- FUN_PERMISO_USUARIO(P_USUARIO IN VARCHAR2, N_ARCHIVO IN VARCHAR2) RETURN VARCHAR2
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FU_BORRA_CONCEPTO_DEUDA(RAM_CDGO IN VARCHAR2, CDGO_AMPRO IN VARCHAR2, NMRO_SNSTRO IN NUMBER, NMRO_SLCTUD IN NUMBER, CNCPTO_VLOR IN VARCHAR2) RETURN PL/SQL BOOLEAN
- FU_RESTA_MES30(FECHAFF IN DATE, FECHAII IN DATE, MENSAJE OUT VARCHAR2) RETURN NUMBER
- F_NMRCION_SNSTROS(RAMO IN VARCHAR2) RETURN NUMBER
- F_VALORES_ASEGURADOS(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_AMPARO IN VARCHAR2, P_RAMO IN VARCHAR2, P_CONCEPTO IN VARCHAR2, P_ASEG OUT VARCHAR2) RETURN NUMBER
- IBUSCA_ARRENDATARIO(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN)
- IBUSCA_POLIZA(NMRO_SLCTUD IN NUMBER, TPO_IDNTFCCION OUT VARCHAR2, NMRO_IDNTFCCION OUT NUMBER, NMBRE OUT VARCHAR2, RESUL OUT PL/SQL BOOLEAN, NMRO_PLZA OUT NUMBER, CLSE_PLZA OUT VARCHAR2, RAM_CDGO OUT VARCHAR2, POLIZA_SIMON OUT NUMBER)
