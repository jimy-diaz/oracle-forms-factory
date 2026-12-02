# Propuesta de decisiones para el rediseño de `PKG_RGSTRO_SNSTROS`

**BORRADOR para la persona aprobadora.** Nada de esto está vigente. Una decisión solo cuenta cuando la copias a `decisiones_aprobador.md` (que prevalece sobre el catálogo y sobre el diseño). Cambia, descarta o completa lo que no compartas. La numeración sigue la última de `decisiones_aprobador.md` (`DA-19`).

Fecha: 2026-11-20. Evidencia: `db_dictionary.json`, `objetos_bd.json`, `OBJETOS_BD.md`, `rules.json` y `design.json` de esta corrida, y la ejecución de `verify` y de la verificación previa al Gate 2 sobre el diseño vigente.

| Id | Tema | ¿Qué necesita de ti? |
|---|---|---|
| DA-20 | `SNA_PRDO` y `SNA_FCHA_PGO` no son columnas | Confirmar (mismo patrón que `DA-02`) |
| DA-21 | `CARPETA_UBICACION` vive en otra base y la regla `R-G6-017` la actualiza | **Elegir opción A, B o C**; confirmar con el DBA |
| DA-22 | 4 triggers que el diseño dispara escriben tablas de otra base | Confirmar con el DBA y aceptar el texto de transacción |
| DA-23 | Cerrar la decisión abierta `D-03` con evidencia | Confirmar |
| DA-24 | Cerrar la decisión abierta `D-02` con evidencia | Confirmar |
| DA-25 | `TRG_VALDA_VLD` inserta en `VLRES_DDAS`, que el diseño también escribe | **Solo tú o negocio pueden responder** |

---

### DA-20 (borrador): `SNA_PRDO` y `SNA_FCHA_PGO` no son columnas de `AVSOS_SNSTROS`

**Evidencia**
- El diccionario completo (`db_dictionary.json`) no tiene esas dos columnas en `AVSOS_SNSTROS`. Tiene otras de nombre parecido, como `SNA_FCHA_ULTMO_PGO` y `SNA_FCHA_AVSO`, que son datos distintos.
- La descripción de `PRC_CARGAR_FECHA_PAGO` dice «SNA_FCHA_PGO y SNA_PRDO con `PKG_SINIESTROS.FUN_FCHA_PAGO`»: son valores que la forma calcula en pantalla.
- Es el error que ya ocurrió en liquidación: su código generado lee las dos como columnas de `AVSOS_SNSTROS` y por eso `verify` falla allí. La verificación previa al Gate 2 lo detecta hoy también en este diseño.
- Antecedente: `DA-02` fijó la misma regla para los ítems `DVA_*` de pantalla.

**Decisión propuesta.** El periodo y la fecha de pago se calculan con `PKG_SINIESTROS.FUN_FCHA_PAGO` y viven en el contexto del paquete. El diseño no los lee ni los escribe como columnas de `AVSOS_SNSTROS`, y ninguna descripción debe nombrarlos como si lo fueran.

---

### DA-21 (borrador): `CARPETA_UBICACION` está en otra base de datos

**Hechos**
- `CARPETA_UBICACION` es un sinónimo público de `ADMSISA` por el DB link `PSAI_PSAIJ.WORLD`: la tabla vive en otra base de datos. No se consultó esa base a través del enlace.
- La regla `R-G6-017` (`directa`, F15) hace en la forma `UPDATE CARPETA_UBICACION SET TIPO_ID_RESPONSABLE ..., ID_RESPONSABLE ... WHERE NUMERO_ALISTAMIENTO = V_ALISTA`. Su descripción dice que se hace en la forma «porque dejarla en el paquete de ubicación exige un rollback (GGM 23/06/2011)»: fue una decisión deliberada de la forma.
- El diseño vigente la implementa en `PRC_ACTUALIZAR_UBICACION` (sección 5). La llama `PRC_PERSISTIR_CIERRE` (sección 6), que a su vez llama `PRC_REGISTRAR_SINIESTRO`: es parte de la fase de persistencia de la operación que confirma la transacción. El texto de transacción del diseño no nombra la tabla.
- El control `OBJ-08` lo marca. Es la única tabla remota que el diseño escribe directamente.

**Opciones**

| Opción | Qué hace | A favor | En contra |
|---|---|---|---|
| **A. Replicar la forma** | `UPDATE` directo dentro de la transacción del paquete; se nombra en la sección de transacción | Paridad con el comportamiento actual | El `COMMIT` abarca dos bases; si el enlace falla, falla el registro del siniestro |
| **B. Sacarla del paquete** | El consumidor actualiza la carpeta después del `COMMIT` (o llama al paquete de ubicación) | La transacción del paquete queda en una sola base | Cambia el comportamiento; si la segunda llamada falla, quedan desincronizados |
| **C. Después del `COMMIT`, dentro del paquete** | Se ejecuta tras confirmar; un error se informa como aviso en `T_RESULTADO` | El registro del siniestro no depende del enlace | No es atómico; la carpeta puede quedar sin actualizar y solo con un aviso |

**Propuesta provisional: A**, porque el criterio de este proyecto ha sido replicar el comportamiento actual salvo que se decida otra cosa. Es **mi recomendación y no una decisión**: depende de lo que el DBA confirme sobre qué ocurre cuando el enlace falla. Si eliges A, la sección de transacción del diseño debe decir:

> «El `COMMIT` y el `ROLLBACK` de `PRC_REGISTRAR_SINIESTRO` también confirman o deshacen la actualización de `CARPETA_UBICACION`, que está en otra base de datos (`PSAI_PSAIJ.WORLD`), y los efectos de los triggers de base de datos sobre `DEUDAS_CLIENTES` y `DEUDORES` (DA-22). Si el enlace no está disponible, la operación falla y se revierte.»

(Esa última frase es una consecuencia probable, no verificada. Quítala si el DBA dice otra cosa.)

---

### DA-22 (borrador): triggers que escriben tablas de otra base

**Evidencia** (`objetos_bd.json`, alcanzables desde el diseño; todos `ENABLED`):

| Trigger | Tabla que lo dispara | Escribe en tabla remota |
|---|---|---|
| `TRG_ACTUALIZA_ESTADO` | `AVSOS_SNSTROS` | `DEUDAS_CLIENTES` |
| `TRG_DEUDOR_DEUDAS` | `DDAS_ARRNDTRIOS` | `DEUDAS_CLIENTES`, `DEUDORES` |
| `TR_DEUDAS_CLIENTES` | `AMPROS_SNSTROS` | `DEUDAS_CLIENTES` (declara el DB link en su código) |
| `TR_LIMITE_DEUDAS` | `LMTES_IND_RSGOS` | `DEUDAS_CLIENTES` |

`DEUDAS_CLIENTES` y `DEUDORES` están en la otra base por `PSAI_PSAIJ.WORLD`. Existe un quinto trigger que también las escribe (`TRG_DEUDA_VASGRDO`), pero el diseño no lo alcanza.

**Decisión propuesta.** El paquete no duplica lo que hacen esos triggers. Se documenta en la sección de transacción (texto de `DA-21`) que su efecto forma parte de la transacción. **Pendiente del DBA:** cómo se comporta la operación si el enlace no responde. No es algo que el paquete pueda resolver.

---

### DA-23 (borrador): cerrar `D-03` con evidencia

`D-03` pedía confirmar que `AUT_ESTDOS_DVA` no altera `DVA_ESTDO` en el `INSERT` y que `ANULA_SINIESTRO` no repite la cascada de `PRC_ANULAR_SINIESTRO`. Los seis triggers que nombra están `ENABLED`. El análisis de sus cuerpos (léxico, ver límites abajo) da:

| Trigger | Tabla y momento | Columnas de `NEW` que asigna | Escribe | Errores |
|---|---|---|---|---|
| `AUT_ESTDOS_DVA` | `DDAS_VGNTES_ARRNDMNTOS`, `BEFORE INSERT/UPDATE` | ninguna | `INSERT` en `ESTDOS_DDAS_VGNTES` | `-20001`; usa `USER` |
| `ANULA_SINIESTRO` | `AVSOS_SNSTROS`, `BEFORE UPDATE` | ninguna | nada | `-20501` (dos veces); no usa `USER` |

**Decisión propuesta.** `D-03` queda confirmada: `AUT_ESTDOS_DVA` no toca `DVA_ESTDO` y `ANULA_SINIESTRO` solo valida, así que no repite la cascada. El diseño no duplica su lógica. **Límite:** el análisis es léxico (no resuelve condiciones ni alcance de variables); si el riesgo importa, contrástalo con `oracle-sai::get_source`.

---

### DA-24 (borrador): cerrar `D-02` con evidencia

`D-02` preguntaba si 11 rutinas son de la base o de la forma.
- **Existen en la base** (10): `IBUSCA_ARRENDATARIO`, `IBUSCA_POLIZA`, `BUSCAR_CERTIFICADO`, `FUN_FCHA_INGRSO`, `F_VALORES_ASEGURADOS`, `F_ESBISIESTO`, `FU_RESTA_MES30`, `FU_BORRA_CONCEPTO_DEUDA`, `FUN_PERMISO_USUARIO` y `FECHA_INGRESO_SEG`. La última no estaba en el diccionario: es una función `VALID` de `ADMSISA` con 5 parámetros (`P_SOLICITUD`, `P_POLIZA`, `P_CLASE`, `P_RAMO`, `P_AMPARO`) que devuelve `DATE`. Su firma ya está en el diccionario y en el brief.
- **No existe en la base** (1): `F_POLIZA_PROVISORIA` no aparece en `ALL_OBJECTS` para ningún esquema visible. Es una unidad interna de la forma (`sources/pack/114_program_unit__F_POLIZA_PROVISORIA.pl`, líneas 15247 a 15263 del `.fmt`, 17 líneas) y se invoca en el `KEY-NEXT-ITEM` del ítem `DVA.DRV_FCHA_AVISO` (líneas 2432 a 2626 del `.fmt`) con `(3, 37, 486, :SNA_POLIZA_SIMON, ...)`.

**Decisión propuesta.** El diseño invoca las 10 rutinas de la base con su firma real y **reimplementa `F_POLIZA_PROVISORIA` en la sección 2 o 3**, como ya proponía `D-02`. Nota: `ALL_OBJECTS` solo muestra lo que ve el usuario del MCP; si existiera para otro usuario, no aparecería.

---

### DA-25 (borrador): `TRG_VALDA_VLD` y `VLRES_DDAS`

**Hecho.** `TRG_VALDA_VLD` (`BEFORE UPDATE` sobre `AVSOS_SNSTROS`, habilitado) hace `INSERT INTO VLRES_DDAS SELECT ...` desde `VLRES_SNSTROS` (línea 25 de su código). El diseño también escribe `VLRES_DDAS` (`INSERT`, `UPDATE` y `DELETE`, por las reglas `R-G5-010`, `R-G5-050`, `R-G6-015`, `R-G6-035` y `R-G6-038`). Es el aviso `OBJ-01`.

**Pregunta que solo tú o negocio pueden responder.** Cuando el paquete actualiza `AVSOS_SNSTROS`, ¿el trigger ya inserta en `VLRES_DDAS` lo mismo que el paquete inserta por su cuenta? Si sí, hay riesgo de duplicar filas. No propongo una decisión: sin esa respuesta lo más seguro es dejarlo como decisión abierta en el diseño.

---

### DA-26 (borrador, 2026-11-25): diseñar contra las firmas compiladas de liquidación

- **Hecho:** `PKG_LQDCN_SNSTROS` está compilado y `VALID` en desarrollo desde el 2026-11-25. Sus 6 operaciones públicas en `ALL_ARGUMENTS` coinciden con su `design.json` vigente (3 parámetros cada una; `PRC_VALIDAR_EDICION_CONCEPTO`, 2). El diseño vigente de registro es del 2026-11-18, anterior al rediseño de liquidación del 2026-11-21, que agregó `P_FCHA_MRA` **obligatorio** a `PKG_LQDCN_SNSTROS.T_ENTRADA`. El diseño de registro no lo sabe: hoy invocaría liquidación sin fecha de mora y recibiría un error de validación.
- **Propuesta:** el rediseño toma las firmas del `design.json` de liquidación (es lo que compiló; el brief ya las incluye por `paquetes_hermanos.json`) y, en cada una de las 5 invocaciones, rellena `T_ENTRADA.P_FCHA_MRA` con la fecha de mora del siniestro que registra. Las invocaciones usan `P_CONFIRMAR => FALSE` (DA-21 de liquidación): registro decide el COMMIT.
- **Aplicar después:** compilar registro con la fase `compilar` como objeto nuevo; si alguna invocación no coincide con la firma compilada, Oracle lo rechaza con `PLS-00306`.

### Lo que este borrador no resuelve

- Las decisiones abiertas `D-01`, `D-04` a `D-30` (salvo `D-02` y `D-03`) son de negocio o de criterio y siguen pendientes.
- `OBJ-06`: 15 triggers de tablas que el diseño escribe registran `USER` en vez de la persona. Es el mismo caso que `DA-27` de AMPRS y se resuelve fuera del paquete (autenticación por proxy o cambio de triggers por un DBA).
