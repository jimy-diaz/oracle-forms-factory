# Brief de la sección 7: ADMSISA.PKG_RGSTRO_SNSTROS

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

### PRC_CONSULTAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CONSULTA OUT T_CONSULTA_SOLICITUD, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Solo lectura: valida solicitud y poliza, calcula fechas y periodos, devuelve riesgos, conceptos sugeridos, avisos y arrendatarios. Antes de devolver (tambien ante excepcion) copia el contexto a P_CONSULTA con PRC_ARMAR_SALIDA_CONSULTA (DA-28, D-2).
- Reglas: -
- Llama a: PRC_VALIDAR_ENTRADA_CONSULTA, PRC_ORQ_CONSULTAR_CABECERA, PRC_ORQ_CONSULTAR_FECHAS, PRC_ORQ_CARGAR_CONCEPTOS_ALTA, PRC_ORQ_CONSULTAR_LISTADOS, PRC_SET_OK, PRC_ARMAR_SALIDA_CONSULTA, PRC_MAPEAR_EXCEPCION

### PRC_REGISTRAR_SINIESTRO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_SALIDA OUT T_SALIDA_REGISTRO, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Alta o modificacion del aviso o alta de un amparo adicional en una transaccion: valida todo, persiste, un unico COMMIT al final y ROLLBACK ante error; con P_CONFIRMAR FALSE solo devuelve el resultado.
- Reglas: RN-158
- Llama a: PRC_ORQ_REGISTRAR, PRC_SET_OK, PRC_MAPEAR_EXCEPCION, PRC_LOG

### PRC_ANULAR_SINIESTRO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Anula aviso y deuda; COMMIT inmediato sin confirmacion y mensaje de exito 'El siniestro ha sido anulado'; ROLLBACK ante error.
- Reglas: RN-NEW-49
- Llama a: PRC_ORQ_ANULAR, PRC_SET_OK, PRC_MAPEAR_EXCEPCION, PRC_LOG

### PRC_BORRAR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- Tipo: PRC. Visibilidad: publico.
- Descripción: Borra un concepto de valor y deja que liquidacion limpie aumentos y liquidaciones; COMMIT o ROLLBACK segun P_CONFIRMAR.
- Reglas: -
- Llama a: PRC_ORQ_BORRAR_CONCEPTO, PRC_SET_OK, PRC_MAPEAR_EXCEPCION, PRC_LOG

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
- [sección 6] PRC_ORQ_CONSULTAR_CABECERA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CONSULTAR_FECHAS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CONSULTAR_LISTADOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_CABECERA_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_FECHAS_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_MODIFICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_PERSISTIR_CABECERA_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_PERSISTIR_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_PERSISTIR_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_PERSISTIR_ARRENDATARIOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_CERRAR_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_INTEGRACIONES_FINALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_REGISTRAR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_ANULAR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ORQ_BORRAR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO)
- [sección 6] PRC_ARMAR_SALIDA_CONSULTA(P_CTX IN OUT T_CONTEXTO)
- [sección 7] PRC_CONSULTAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CONSULTA OUT T_CONSULTA_SOLICITUD, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_REGISTRAR_SINIESTRO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_SALIDA OUT T_SALIDA_REGISTRO, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_ANULAR_SINIESTRO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)
- [sección 7] PRC_BORRAR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CONFIRMAR IN BOOLEAN DEFAULT TRUE, P_RESULTADO OUT T_RESULTADO)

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

- D-05: La anulacion no consulta permiso del usuario (RN-048) y confirma sin pedir confirmacion (RN-NEW-49). PROPUESTA ACEPTADA: Se replica; la autorizacion queda a cargo de la capa que invoca la API. Decision de seguridad pendiente de la persona.

## Reglas a implementar

### RN-158 (adaptada, integracion, F15)
- Descripción: Único COMMIT activo al final de KEY-COMMIT (los internos fueron comentados por JRIO 26/06/2019); después GO_BLOCK('DVA') y GO_ITEM('DVA_NMRO_SLCTUD'). Tras errores con MOSTRAR_MENSAJE(...,FALSE) el flujo continúa hasta este COMMIT con la forma ya limpiada.
- Regla: La API confirma la transacción una sola vez al final; ante errores previos deshace y no confirma.
- Mensaje: -
- Tablas: -
- Origen: KEY-COMMIT (fmt:L658-L666)
- Nota del clasificador: COMMIT final y navegación de pantalla (JRIO 26/06/2019 comentó los internos).

### RN-NEW-49 (adaptada, persistencia, F5)
- Descripción: Tras ANULAR_SINIESTRO el botón ejecuta COMMIT inmediato, sin confirmación, y luego muestra el mensaje de éxito con tipo 'E' y FALSE (solo informa). El OUT MENSAJE nunca se consulta y se pasa :SNA_FCHA_PGO como FECHA_PAGO, que ANULAR_SINIESTRO no usa.
- Regla: La API de anulación ejecuta ANULAR_SINIESTRO y confirma la transacción sin pedir confirmación; devuelve código de resultado exitoso con 'El siniestro ha sido anulado'. No usa FECHA_PAGO ni consulta el OUT MENSAJE.
- Mensaje: El siniestro ha sido anulado
- Tablas: -
- Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) (fmt:L1141-L1154)
- Nota del clasificador: Hallazgo: la forma muestra el éxito con tipo 'E'. COMMIT inmediato, decisión de la persona.

## Código fuente de la forma citado por las reglas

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


## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres

Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. `!` indica NOT NULL.

- AMNTOS_SNSTROS: AMN_NMRO_SNSTRO!, AMN_RAM_CDGO!, AMN_CDGO_AMPRO!, AMN_FCHA_AMNTO!, AMN_CNCPTO!, AMN_VLOR!, AMN_VLOR_FRA!, AMN_SLCTUD!, AMN_FCHA_MRA!, AMN_USRIO!, AMN_FCHA_ACTLZCION!, AMN_OBSRVCION
- AMPROS_PRDCTO: APR_CDGO_AMPRO!, APR_RAM_CDGO!, APR_DSCRPCION!, APR_TPO_AMPRO!, APR_SMA_VLOR_ASGRDO_SN!, APR_INDCE_VRBLE_SN!, APR_BSE_INDCE_VARBLE_SN!, APR_TRRMTO_SN!, APR_TNE_DDCBLE_SN!, APR_PRCNTJE_DDCBLE!, APR_TPO_DDCBLE!, APR_PRDO_TSA!, APR_FRMA_LQDCION!, APR_USRIO!, APR_FCHA_MDFCCION!, APR_VLOR_DDCBLE_MNMO, APR_AMIT_SN, APR_AMCCPH_SN, APR_ALIAS, APR_ESTDO_AMPRO, APR_PRMTE_SNSTROS, APR_LMTCION_TPO, APR_TRFCION_EXTRNA, APR_MDFCA_VLRES, APR_RAMO, APR_SECCION, APR_REQUIERE_BASICO, APR_REQUIERE_AMPARO, APR_SUBPRODUCTO, APR_MONEDA, APR_FORMA_COBRO, APR_PERIODO_FACTURACION, APR_CLAVE_ASESOR, APR_INCLUIR_CRTLA, APR_TXTO_LMTE_CBRTRA
- AMPROS_SNSTROS: AMS_NMRO_SNSTRO!, AMS_CDGO_AMPRO!, AMS_RAM_CDGO!, AMS_NMRO_ITEM!, AMS_FCHA_MRA!, AMS_NMRO_CRTFCDO!, AMS_CDGO_CAUSA!, AMS_VLOR_AVSDO!, AMS_VLOR_CNSTTDO!, AMS_VLOR_PGDO!, AMS_ESTDO!, AMS_USRIO!, AMS_FCHA_MDFCCION!
- AVSOS_SNSTROS: SNA_NMRO_ITEM!, SNA_NMRO_SNSTRO!, SNA_CAUSA_SNSTRO!, SNA_NMRO_PLZA!, SNA_CLSE_PLZA!, SNA_RAM_CDGO!, SNA_FCHA_AVSO!, SNA_FCHA_SNSTRO!, SNA_VLOR_AVSDO!, SNA_VLOR_CNSTTDO!, SNA_VLOR_PGDO!, SNA_ESTDO_SNSTRO!, SNA_ESTDO_PGO!, SNA_VLOR_GSTOS!, SNA_FCHA_ESTDO!, SNA_VLOR_SLVMNTO_RCBRO!, SNA_NMRO_CRTFCDO!, SNA_USRIO!, SNA_FCHA_MDFCCION!, SNA_FCHA_ULTMO_PGO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, CLASIFICACION_CASO, FECHA_CLASIFICACION, SNA_SNSTRO_SIMON, SNA_ESTDO_ANTRIOR, SNA_NMRO_EXPDNTE, SNA_MCA_ESTDO, SNA_POLIZA_SIMON, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_RPRTADO_CNTRLES_RSGOS
- DDAS_VGNTES_ARRNDMNTOS: DVA_NMRO_SLCTUD!, DVA_FCHA_MRA!, DVA_DIAS_DSFSE!, DVA_VLOR_DSFSE!, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA!, DVA_USRIO!, DVA_FCHA_MDFCCION!, DVA_FCHA_ULTMO_PGO, DVA_ESTDO!, DVA_FCHA_DVLCION, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2
- HIST_LIMITES_COB_INDEM: HST_SOLICITUD!, HST_NMRO_PLZA!, HST_TIPO_LIMITE!, HST_LIMITE_MESES!, HST_FCHA_INICIAL, HST_FCHA_FINAL, HST_FCHA_ACT!
- LQDCNES_DTLLE: LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE!, LQT_FCHA_HSTA!, LQT_NMRO_DIAS!, LQT_ESTDO_LQDCION!, LQT_USER!, LQT_FCHA_MDFCCION!, LQT_FCHA_MRA!, LQT_NMRO_SNSTRO!, LQT_RAM_CDGO!
- PLZAS: POL_NMRO_PLZA!, POL_CDGO_CLSE!, POL_RAM_CDGO!, POL_SSTMA_PLZA!, POL_PRDO_PLZA!, POL_CLSE_CRTFCDO!, POL_CLVE_AGNTE!, POL_CDGO_CIASGRO!, POL_SUC_CDGO!, POL_SUC_CIA_CDGO!, POL_CDGO_ZNARSLTDO!, POL_CDGO_MNDA!, POL_CDGO_CRRSPNDNCIA!, POL_TPOPLZA!, POL_TPORSGO!, POL_ESTADO_PLZA!, POL_FCHA_ESTDO!, POL_FCHA_EXPDCION!, POL_FCHA_DSDE_INCIAL!, POL_FCHA_HSTA_INCIAL!, POL_DIAS_VGNCIA_INCIAL!, POL_FCHA_DSDE_ACTUAL!, POL_FCHA_HSTA_ACTUAL!, POL_DIAS_VGNCIA_ACTUAL!, POL_NMRO_CRTFCDO!, POL_VLOR_ASGRDO_FLTNTE!, POL_VLOR_ASGRDO_TTAL!, POL_VLO_ASEGRBLE!, POL_PLZA_BSCA!, POL_TPO_PRDCCION!, POL_NMRO_RSGOS!, POL_TPO_PLZO!, POL_NMRO_RSGOS_VGNTES!, POL_PRCNTJE_IVA!, POL_VLOR_IVA!, POL_PRCNTJE_CMSION!, POL_VLOR_CMSION!, POL_NMRO_APLCCION!, POL_GSTOS_EXPDCION!, POL_VLOR_PRMA_TTAL!, POL_VLOR_PRMA_ANUAL!, POL_VLOR_PRMA_NTA!, POL_CMBIO!, POL_TSA_PRMDIO_ANUAL!, POL_TSA_PRMDIO_FNAL!, POL_USRIO!, POL_FRMA_PGO!, POL_FCHA_MDFCCION!, POL_PRS_NMRO_IDNTFCCION!, POL_PRS_TPO_IDNTFCCION!, POL_NMRO_SLCTUD, POL_PRCNTJE_DSCNTO, POL_PRCNTJE_RCRGO, POL_PARTCPCION_AGNTE, POL_PRTCPCION_CMPNIA, POL_PLZO_DIAS_PGO, POL_LMTE_INDMNZCION!, POL_EMBRGO, POL_FCHAS_PGO!, POL_FCTRA_MNSUAL, POL_SUC_TRCRO, POL_DIV_CDGO!, POL_SUC_GIRO, IMPRIMIR, POL_ASSTNCIA, POL_FCHA_ASSTNCIA, POL_SRVCIOS_FCTRBLES, POL_CRREO_ELCTRNCO, POL_ENTDAD, POL_PAGO_ANTICIPADO!, POL_FRMA_GIRO!, POL_CLNTE_VIP, POL_FCHA_VIP, POL_ENVIA_CARTA, POL_POLIZA_SIMON, POL_SEG_COM, POL_EMPAQUETADO
- RSGOS_RCBOS: RIR_NMRO_CRTFCDO!, RIR_NMRO_PLZA!, RIR_NMRO_ITEM!, RIR_CLSE_PLZA!, RIR_RAM_CDGO!, RIR_NMRO_IDNTFCCION!, RIR_TPO_IDNTFCCION!, RIR_CDGO_RFRNCIA!, RIR_NMRO_BNES!, RIR_VLOR_ASGRDO_BIEN!, RIR_VLOR_ASGRDO_TTAL!, RIR_VLOR_ASGRDO_FLTNTE!, RIR_PRCNTJE_CSGRO!, RIR_VLOR_ASGRBLE!, RIR_VLOR_PRMA_NTA!, RIR_VLOR_PRMA_ANUAL!, RIR_FCHA_DSDE_ACTUAL!, RIR_FCHA_HSTA_ACTUAL!, RIR_DIAS_VGNCIA_ACTUAL!, RIR_USRIO!, RIR_FCHA_MDFCCION!, RIR_PRCNTJE_DSCNTO, RIR_PRCNTJE_RCRGO
- RSGOS_VGNTES: RVI_NMRO_ITEM!, RVI_NMRO_PLZA!, RVI_CLSE_PLZA!, RVI_RAM_CDGO!, RVI_PRS_NMRO_IDNTFCCION!, RVI_PRS_TPO_IDNTFCCION!, RVI_ZNA_RSGO!, RVI_NMRO_CRTFCDO!, RVI_CDGO_RFRNCIA!, RVI_NMRO_BNES!, RVI_VLOR_ASGRDO_BIEN!, RVI_VLOR_ASGRDO_TTAL!, RVI_VLOR_ASGRDO_FLTNTE!, RVI_PRCNTJE_CSGRO!, RVI_VLOR_ASGRBLE!, RVI_VLOR_PRMA_NTA!, RVI_VLOR_PRMA_ANUAL!, RVI_FCHA_DSDE_ACTUAL!, RVI_FCHA_HSTA_ACTUAL!, RVI_DIAS_VGNCIA_ACTUAL!, RVI_USRIO!, RVI_FCHA_MDFCCION!, RVI_PRCNTJE_DSCNTO, RVI_PRCNTJE_RCRGO
- SNSTROS_NUEVOS: SNV_FCHA_PGO!, SNA_NMRO_PLZA!, SNV_NMRO_ITEM!, SNV_FCHA_MRA!, SNV_NMRO_SNSTRO!, SNV_RAM_CDGO!, SNV_CDGO_AMPRO!, SNV_TIPO_SNSTRO!, SNV_USRIO_CREACION!, SNV_FCHA_CREACION!
- VLRES_AMPRO_PRDCTO: VAR_RAM_CDGO!, VAR_CDGO_AMPRO!, VAR_CNCPTO_VLOR!, VAR_USRIO!, VAR_FCHA_MDFCCION!, VAR_INCLUIR_CRTLA, VAR_TXTO_LMTE_CBRTRA
- VLRES_DDAS: VLD_NMRO_SLCTUD!, VLD_FCHA_MRA!, VLD_RAM_CDGO!, VLD_CNCPTO_VLOR!, VLD_NMRO_SNSTRO!, VLD_CDGO_AMPRO!, VLD_VLOR_PGDO_CIA!, VLD_VLOR_CNSTTDO!, VLD_VLOR_PGDO_AFNZDO!, VLD_USRIO!, VLD_FCHA_MDFCCION!, VLD_ORGEN!, VLD_NMRO_PGOS!
- VLRES_PRDCTO: VPR_RAM_CDGO!, VPR_CDGO!, VPR_DSCRPCION!, VPR_TPO_VLOR!, VPR_SMTORIA_RSGO_SN!, VPR_SMTORIA_PLZA_SN!, VPR_VLOR_BASE!, VPR_USRIO!, VPR_FCHA_MDFCCION!, VPR_VLOR_BSE, VPR_VLOR_RCPRCION, VPR_ESTDO_CNTA, VPR_CNVRSION_TRNDOR, VPR_CODIGO_COBERTURA, VPR_MINMO_VALOR, VPR_MAXIMO_VALOR, VPR_CDGO_AMPRO, VPR_GRO_LIQUID
- VLRES_SNSTROS: VSN_CNCPTO_VLOR!, VSN_NMRO_SNSTRO!, VSN_CDGO_AMPRO!, VSN_RAM_CDGO!, VSN_LQDCION!, VSN_VLOR_AVSDO!, VSN_VLOR_CNSTTDO!, VSN_FCHA_RPRTE!, VSN_ESTDO!, VSN_USRIO!, VSN_FCHA_MDFCCION!, VSN_PRDOS!, VSN_FCHA_DSDE, VSN_FCHA_HSTA
- DEUDAS_CLIENTES: TABLA REMOTA (ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- CARPETA_UBICACION: TABLA REMOTA (ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- OBLIGACIONES_ALISTAMIENTO: TABLA REMOTA (ADMSISA.OBLIGACIONES_ALISTAMIENTO@PSAI_PSAIJ.WORLD); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos
- PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(IP_SNA_NMRO_SNSTRO IN NUMBER, IP_SNA_RAM_CDGO IN VARCHAR2, V_VLOR_CNON IN NUMBER, P_MENSAJE OUT VARCHAR2)
- PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(SOLICITUD IN NUMBER, SINIESTRO IN NUMBER, FECHA_MORA IN DATE, AMPARO IN VARCHAR2, RAMO IN VARCHAR2, ESTADO_SNSTRO IN VARCHAR2, DEDUCCION IN NUMBER, ESTDO_PGO IN VARCHAR2, OBJETA IN VARCHAR2, MENSAJE OUT VARCHAR2)
- PK_TERCEROS.CLIENTE_RESTRINGIDO(P_TIPO_IDEN IN VARCHAR2, P_IDENT IN NUMBER, P_ESTA OUT VARCHAR2, P_TIPO_RES OUT VARCHAR2, P_MENSAJE_MOTIVO OUT VARCHAR2, P_MODULO IN VARCHAR2, P_OPERACION IN VARCHAR2, P_INSERTAR IN VARCHAR2)
- CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2, IDENT IN NUMBER, ESTA OUT VARCHAR2)
- DEUDA(NUMERO_SOLICITUD IN NUMBER) RETURN PL/SQL BOOLEAN
- FU_ACTUALIZA_DEUDA(NMRO_SLCTUD IN NUMBER, FCHA_MRA IN DATE) RETURN PL/SQL BOOLEAN
- FECHA_INGRESO_SEG(P_SOLICITUD IN NUMBER, P_POLIZA IN NUMBER, P_CLASE IN VARCHAR2, P_RAMO IN VARCHAR2, P_AMPARO IN VARCHAR2) RETURN DATE
