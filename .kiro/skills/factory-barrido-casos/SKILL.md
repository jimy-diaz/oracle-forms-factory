---
name: factory-barrido-casos
description: Completa de forma masiva los casos de prueba de un paquete de la fábrica Oracle Forms a PL/SQL que están como plantilla, para que pasen a "Ejecutado" en la guía QA. Barre la consulta de solo lectura en DEV con solicitudes reales (tools/barrer_consulta.py), arma los casos del escenario con el dato que da el código y la regla esperados (tools/armar_escenario_consulta.py) y los ejecuta con ejecutar_pruebas. Clasifica los casos en automatizables y no automatizables, y dice cómo buscar datos dirigidos para los que el barrido no alcanza. Úsalo cuando pidan completar la suite, buscar datos de prueba masivos, subir la cobertura de pruebas ejecutadas o convertir plantillas en casos con datos.
always: false
triggers: completar la suite, casos de prueba masivos, automatizar casos, barrido, plantilla, con datos y ejecutada, barrer_consulta, armar_escenario_consulta, cobertura de pruebas
---

# Completar la suite de casos de forma masiva

Complementa a `factory-rule-tests` (que define cómo se ejecuta un caso y cómo se leen las fallas). Aquí queda el método para pasar de decenas a cientos de casos sin elegir cada dato a mano.

## Principio que no se negocia

Un caso solo pasa a "Ejecutado" si **se ejecutó en DEV y dio el resultado esperado**. El estado sale de `pruebas_ejecutadas.json`. No se cambia a mano ni se fuerza en la guía: si no hay dato, el caso se queda como plantilla y se dice por qué.

El esperado sale del catálogo (`casos_prueba.json`), nunca de lo que devolvió el paquete. El barrido solo **propone datos**.

## Qué se puede automatizar (medido en PKG_RGSTRO_SNSTROS, 2026-12-10)

Se clasifican los casos en plantilla por la operación y el esperado:

| Grupo | Qué es | Automatizable |
|---|---|---|
| A | Incluye la consulta y espera un rechazo o una notificación | Sí, con barrido de solo lectura |
| B | Incluye la consulta y espera 0 | Sí, pero cada caso necesita `comprobar` con valores que salgan de un SELECT |
| C | Solo operaciones que escriben y esperan un rechazo | Solo los de validación (unos 20 de 87), con la segunda barrera (concepto `ZZ` inexistente, 1022) y datos elegidos uno a uno. Ver "Grupo C" abajo |
| D | Solo operaciones que escriben y esperan 0 | No con `ejecutar_pruebas`: va por el ensayo de éxito controlado (skill `factory-exito-controlado`) |

Dentro del grupo A **no son automatizables** estos códigos, aunque el catálogo los liste:
- **Errores de base o de escritura:** 1111 y 1112 (llaves duplicadas y borrados con hijos), 1114, 1202, 1205, 3005, 1301, 1307. Exigen que falle la base o ejecutar una operación que escribe.
- **Rutinas vacías en dev:** 5004 y 5005 (`PKG_SINIESTRO_DESEMPLEO` es un esqueleto y `PD_*` están vacías).
- **Ojo con afirmaciones viejas de "no se puede probar":** RN-029-B figuraba así (la skill `factory-rule-tests`, 2026-12-01) y con el barrido sí salió. Antes de descartar un caso, barre.
- Un código que viene de un `WHEN OTHERS` genérico (por ejemplo RN-116-B, "error inesperado") solo se alcanza si la base falla.

De 50 casos del grupo A se completaron 13 en la primera pasada y 5 más en la segunda (18 en total). De los 32 restantes, 19 son de error de base o de escritura, 2 de rutinas vacías y 11 quedaron sin dato (2 de ellos, RN-116-B y RN-250, tampoco son alcanzables por la consulta). En la segunda pasada salió RN-029-B, que se creía inalcanzable.

## Flujo (todo desde `oracle-forms-factory`, con `python -X utf8`)

1. **Barrer:** `tools/barrer_consulta.py` ejecuta `PRC_CONSULTAR_SOLICITUD` (declarada de solo lectura, `ROLLBACK` tras cada llamada) con solicitudes de varios grupos y variantes de fecha y sucursal. Escribe `barrido_consulta.jsonl` con código, regla, advertencias y traza. Ola 1: `--por-grupo 30`. Ola 2: `--extra --reanudar --moras-extra --grupos ...`. Ola 3 (dirigida): `--extra --reanudar --amparos`, y `--usuario` si hace falta un permiso.
2. **Armar:** `tools/armar_escenario_consulta.py` elige, para cada caso del catálogo que incluye la consulta, una fila del barrido. En un rechazo exige el mismo código **y la misma regla** (`REGLA` del resultado). En una notificación exige código 0 y el aviso en la lista, con aviso de fecha informado. Sin `--aplicar` escribe `propuesta_escenario_consulta.json`. Con `--aplicar` hace copia `escenario_pruebas.json.bak_<fecha>` y agrega los casos.
3. **Ejecutar:** `python -X utf8 orchestrator.py --forma <F> --alcance "<F2,F3,...>" --paquete <P> --fase ejecutar_pruebas` (alcance entre comillas; está en `PREPARACION_REDISENO.md`). Revisa la vigilancia de escritura: debe quedar igual.
4. **Regenerar la guía** (skill `factory-guia-qa`) y documentar: `CHANGELOG.md`, `README.md`, `tests/docs_check.py check` y `update`.

El barrido se puede reanudar: `--reanudar` no repite combinaciones ya hechas y agrega al archivo. Sin él borra el archivo.

## Reglas de seguridad del barrido

- Solo DEV (`10.1.2.76`). Solo SELECT y la consulta; nunca una operación que escribe.
- No imprimas ni guardes credenciales. El barrido guarda números de solicitud y sucursal, no nombres ni identificaciones. Si hay que probar permisos, no pongas el código de una persona real: pide un usuario de prueba al DBA.
- Si la conexión cae a mitad (ORA-12170, timeout al puerto 1521), es la VPN: reconecta y repite con `--reanudar`. No cambies a otra ruta.
- Si la vigilancia de escritura cambia, detente y avisa al DBA.

## Grupo B: comportamiento (esperado 0) con un oráculo SQL

Un caso que espera 0 solo prueba algo si compara la salida con un valor que sale de otro lado. Herramientas:

- `tools/perfilar_consulta.py` muestra, para solicitudes que dieron 0 en el barrido, qué devuelve la consulta (póliza, fechas, períodos, tamaño de listas, orígenes). Sirve para entender qué se puede comprobar. No imprime identificaciones ni nombres.
- `tools/armar_comportamiento_consulta.py` define cada caso como una `Spec`: un **oráculo** (SELECT a las tablas), las comprobaciones que se derivan de él y una nota para `datos`. Prueba candidatos del barrido hasta que la salida del paquete coincide con el oráculo. Si ninguno coincide lo informa como discrepancia (posible defecto del paquete). `--aplicar` agrega los casos con copia previa de `escenario_pruebas.json`.

Casos armados así (10, todos OK): póliza, clase, ramo y tipo (RN-NEW-14), persona (RN-NEW-16, RN-NEW-01), arrendatarios vigentes y retirados (RN-051-A, RN-051-B, RN-052), avisos de la mora con estado de pago 00 o 03 (RN-072), suma avisada (RN-NEW-13) y mora de la deuda vigente (RN-071, RN-270).

**No se armaron** los de cálculo (RN-111 a RN-134, RN-NEW-67 a RN-NEW-80, RN-087, RN-130 a RN-133): períodos, recortes, valores mensuales y desfases. Comprobarlos con valores fijos tomados de la salida sería circular, y un oráculo independiente es reimplementar la regla. Quedan como plantilla hasta que negocio entregue casos de cálculo con resultado esperado, o se construya un calculador aparte y revisado. RN-NEW-28 (póliza SIMON) tampoco: las colectivas tienen la póliza SIMON nula y las individuales nunca dan 0 en dev.

Reglas para una `Spec` nueva: el oráculo lee tablas, no el paquete; compara datos no personales con `igual` y los personales con `no_nulo`; prefiere (`prefer`) solicitudes donde la regla se vea (por ejemplo, con avisos de otro estado que deben quedar fuera).

**Oráculos agregados el 2026-12-14** (3 casos nuevos, OK): significado del estado del siniestro y de pago en `CG_REF_CODES` (RN-075-A, RN-075-B, `oracle_first_notice`) y valor mensual de un concepto guardado = `VSN_VLOR_AVSDO / VSN_PRDOS` (RN-NEW-09, `oracle_first_concept`). Algunos casos que la clasificación llama "cálculo" solo **muestran** un valor guardado aplicándole la fórmula del `POST-QUERY` de la forma. Esos sí se arman con un SELECT, porque la fórmula sale de la forma y el dato de la tabla. RN-NEW-10 (el constituido de recuperación no se divide) solo prueba algo con un constituido mayor que 0; en DEV la recuperación se guarda con 0, así que queda sin dato.

Opciones nuevas: `--solicitudes SOL:SUC,...` (candidatos explícitos, por ejemplo siniestros propios recién confirmados) y `--casos ID1,ID2` (solo esas Spec).

**Oráculo agregado el 2026-12-18:** `TC-RN-NEW-67-1` (`oracle_basic_coverage`): el amparo básico del riesgo vigente (`RSGOS_VGNTES_AMPRO` con `AMPROS_PRDCTO.APR_TPO_AMPRO = 'B'`, exactamente uno) y su `RVA_VLOR_ASGRDO_FLTNTE` contra `RIESGOS(1).CDGO_AMPRO` y `VLOR_ASGRDO_FLTNTE`. Solo compara lo que devuelve la consulta, no los campos internos `SNA_/AMS_VLOR_*` que también describe la regla: dilo en `datos`. Antes de escribir una `Spec`, mira con `tools/perfilar_consulta.py --solicitudes N` y en `T_CONSULTA_SOLICITUD` (`.pks`) si el dato de la regla sale en la API. RN-NEW-68 (causa, fecha de aviso y estado del amparo por defecto) y RN-NEW-70 (valores del recibo) **no salen en la consulta**: solo se ven en un alta (ensayo de éxito). RN-NEW-28 no tiene candidatos (`0 candidatos con oráculo`), por lo mismo que antes. Un `--aplicar` exitoso solo agrega el caso; córrelo con `ejecutar_pruebas` antes de contarlo.

**Defecto D-22 (2026-12-14): la consulta con fecha de aviso y sin mora no carga la mora de la deuda.** `PRC_CALCULAR_RANGO_COBRO` fija la mora en el inicio del rango de cobro antes de que `PRC_CARGAR_DEUDA_CONSULTA` la lea (`NVL`). Un aviso existente solo aparece si su mora coincide con el inicio del cobro del mes. Consecuencias para armar casos:
- Los casos que miran avisos o conceptos guardados (RN-071, RN-270, RN-072, RN-NEW-13, RN-075-A y B, RN-NEW-09) **pasan por coincidencia** con la solicitud 11821664 (mora 2026-11-01) y fallarán cuando cambie el mes. Al rearmarlos, busca deudas con mora igual al primer día del mes anterior al aviso.
- Que el armador no tome un candidato con aviso suele ser D-22, no un dato malo: revisa `FCHA_MRA` de la salida.
- La evidencia queda en `TC-HALLAZGO-D22` (en FALLA a propósito) y en `PROPUESTA_D22_consulta_siniestro_existente_2026-12-14.md`.

**Clasificación (`tools/clasificar_no_ejecutables.py`).** La regla mecánica pone como "cálculo" todo caso de comportamiento con la consulta. Antes de buscar un resultado de referencia, lee la regla. Categorías agregadas el 2026-12-14:
- `pantalla`: banderas `GLOBAL.*`, triggers y propiedades de bloques sin salida en la API. Se revisa contra el código.
- `integracion_externa`: el valor lo da una rutina externa que el paquete llama igual que la forma (`F_VALORES_ASEGURADOS`, `PK_TERCEROS.F_NOMBRES`).
Con eso, "cálculo" bajó de 62 a 46 casos.
- Desde el 2026-12-14 los motivos y los códigos de falla de base van por paquete (`PROFILES`). Liquidación tiene su perfil y la categoría `riesgo_commit` para cambiar seguro (`PRC_NOVEDADES` llega a `TASAS`, que hace COMMIT).

## Grupo C: rechazos de las operaciones que escriben (por lotes)

Medido en el lote 1 (2026-12-11, PKG_RGSTRO_SNSTROS): 10 casos armados, 6 OK, 2 defectos reales (D-16, D-17), 2 sin dato. Vigilancia en 0 y 0 filas nuevas en `CO532_AUD_DIST`.

**Antes de elegir casos, filtra por el código esperado.** De los 87 casos del grupo C, los de anular (8) y borrar concepto (2) esperan 1301, 1305, 1306, 3001 o 3002: son fallas de persistencia o de consulta que solo ocurren si la base falla después de escribir. **No son automatizables**, aunque parezcan los más seguros. En el registro pasa lo mismo con 1203, 1204, 1302 a 1309, 3003 a 3005 y 1110 (después de los INSERT). Quedan unos 20 casos de validación (1016 a 1039, 1101).

**Cómo se arma un caso del registro:**
1. Lee el orquestador (`PRC_ORQ_REGISTRAR` y sus `PRC_ORQ_VALIDAR_*`) y ubica la validación de la regla. La barrera ZZ (concepto inexistente, 1022) solo protege las reglas que corren **antes** del ciclo de conceptos o **dentro** de él, sobre un concepto anterior al ZZ. Una validación que corre después del ciclo (por ejemplo `PRC_VALIDAR_DESFASE_MANUAL`, RN-078-A) no se puede probar con barrera: déjala sin caso.
2. Elige el modo: alta (`P_NMRO_SNSTRO` nulo; las reglas de doble reporte solo corren aquí), modificación (siniestro existente; base: 2026101484, solicitud 6341511, mora 2026-10-01, aviso 2026-11-25) o adicional (amparo 04 o 05).
3. Busca el dato con SELECT, escribiendo en la consulta todas las condiciones de la rutina, también las que no son obvias (por ejemplo `VPR_CDGO <> VPR_VLOR_BASE` en `PRC_VALIDAR_CONCEPTO_PRODUCTO`).
4. Escribe el lote en `runs/<corrida>/lotes/lote_*.json` y agrégalo con `tools/agregar_casos_escenario.py <lote> --aplicar`. La herramienta rechaza un registro sin el concepto ZZ, una operación que escribe con esperado 0 y un caso sin `datos`, y guarda copia previa. `--reemplazar` cambia casos existentes y `--quitar ID1,ID2` los retira.
5. Ejecuta `ejecutar_pruebas` y diagnostica cada FALLA con `tools/trazar_caso.py <ID>` (traza `[TRZ]` del paquete, con ROLLBACK): muestra qué rama tomó cada rutina.
6. Después de un lote del registro, cuenta las filas de hoy en `CO532_AUD_DIST` (columna `FECHA`): la vigilancia no la mira.

**Cómo leer un 1022 en un caso con barrera:** la regla probada no rechazó. Puede ser un dato mal elegido o que la regla nunca se evalúa (defecto). Mira la traza: si la rutina salió por una condición previa con el dato correcto, es defecto y va como `TC-HALLAZGO-Dn` en FALLA. Defectos encontrados así:
- **D-16 (RN-146):** la comprobación lee un campo (`SNA_FCHA_AVSO`) que otra rutina carga después.
- **D-17 (RN-NEW-52):** la comparación se hace después de que una rutina igualó los dos valores comparados.
- **D-18 (RN-NEW-34 y RN-NEW-33):** `PRC_VERIFICAR_MISMA_MORA` corre antes de cargar los conceptos y sale por `NOT P_CTX.CONCEPTOS.EXISTS(...)`. Es el mismo patrón que D-16: una rutina que lee un dato que una etapa posterior carga.
Busca este patrón en otras reglas: "la validación usa un campo del contexto que se asigna más tarde" o "compara dos campos que una carga previa igualó".
**Cómo se arma un hallazgo.** Arma el caso con una solicitud que pase las validaciones previas (la solicitud base 6341511 o la de otros casos OK) y trázalo con `trazar_caso.py --filtro <PROCEDIMIENTO>`: la salida temprana confirma el defecto. Si el caso termina en 1101 u otro rechazo previo, la solicitud es la equivocada, no la regla. No dejes un caso como hallazgo si no tienes la traza de la salida temprana.
**Lee la rutina externa antes de buscar datos para un aviso (2026-12-14).** El 5015 (RN-235-A, B y C, cliente restringido) es inalcanzable: `PK_TERCEROS.CLIENTE_RESTRINGIDO` solo devuelve `P_ESTA = '1'` con el módulo `'RSTDOS'` (Mantis 75295). La forma manda el módulo 3, el paquete manda `NULL`, y un bloqueo devuelve `'2'`, que nadie avisa. Un aviso que depende del valor de salida de otra rutina se confirma leyendo esa rutina (`ALL_SOURCE`), no buscando datos.
**Las advertencias solo salen en un registro exitoso (2026-12-11).** `PRC_REGISTRAR_SINIESTRO` copia `ADVERTENCIAS` a la salida solo con código 0. Un caso con la barrera ZZ termina en 1022 y no devuelve avisos, aunque la traza (`*** ADVERTENCIA`) muestre que se emitieron. Por eso los avisos 5008, 5014, 5015, 5016 y 5020 **no se pueden probar con casos de rechazo**: se verifican con la traza, o en un ensayo de éxito (skill `factory-exito-controlado`, lote de avisos). No agregues al escenario un caso de aviso del registro con barrera: saldrá en FALLA por esa limitación y no por una regla.
**Avisos que dependen del modo.** Mira con qué `MODO` corre la rutina antes de armar el caso: RN-NEW-03 (5010) solo avisa con modo nulo (consulta), pero `PRC_VALIDAR_CAUSA` solo corre en el registro, con modo A, D o M. Es inalcanzable; en el alta una causa inexistente rechaza con 1032.
**Reglas de fechas que tapan el caso.** Con un concepto del registro, RN-088 exige que la fecha desde sea igual a la mora (1027). Usa fechas relativas en el concepto (`FCHA_DSDE: HOY-10`, `FCHA_HSTA: HOY+17`) igual que en la entrada.

| Regla (código) | Resultado | Dato o motivo |
|---|---|---|
| RN-090 (1028) | OK | Concepto 01 (estado S) con fecha hasta posterior a mora + períodos |
| RN-091-A (1028) | OK | Concepto RE03 (estado R) con fecha hasta futura |
| RN-262-B (1032) | OK | Causa ZZ en modificación |
| RN-069 (1038, caso TC-RN-069-2) | OK | Amparo 04 sobre un siniestro sin amparo 01 |
| RN-031 y RN-NEW-35 (1101) | OK | Alta con mora un mes después de un aviso vigente de 2 períodos del amparo 01 |
| RN-146 (1017), RN-NEW-52 (1039) | Defecto | D-16 y D-17 |
| RN-172 (1029) | Sin dato | Los conceptos S sin base mensual tienen `VPR_VLOR_BASE` igual a su código y RN-NEW-90 los rechaza antes |
| RN-NEW-36 (1101) | Sin dato | Las liquidaciones candidatas cubren un solo día **con hora** (08:18:38): una mora sin hora no cae en el `BETWEEN` |
| RN-123 (1023) | Sin dato | No hay dos avisos vigentes con la misma solicitud y mora |
| RN-140, RN-147, RN-083 | Sin dato | Exigen póliza individual con SIMON, que en dev nunca pasa la cabecera |
| RN-084 (1025) | Sin dato | Exige marca de póliza de desempleo, y la función de desempleo es un esqueleto en dev |
| RN-263-B, RN-081, RN-NEW-07 (1020) | Sin dato | El adicional solo admite 02 a 05 y los vigentes 04 y 05 existen |

**Fechas con hora:** varias tablas guardan la hora (`LQDCNES_DTLLE.LQT_FCHA_DSDE`). Al buscar datos para un `BETWEEN`, muestra las fechas con `TO_CHAR(..., 'YYYY-MM-DD HH24:MI:SS')`, no solo el día.

## Cómo encontrar datos que el barrido no dio (olas dirigidas)

Lee el procedimiento privado de la regla en el `.pkb` y arma el SELECT desde lo que él consulta. Lo aprendido:

> **Estado de esta tabla (2026-12-11).** Confirmados con ejecución (80 de 80 OK): RN-011, RN-016, RN-017, RN-024, RN-027-A, RN-028-B, RN-029-A, RN-029-B, RN-030, RN-073, RN-116-A, RN-NEW-08, RN-NEW-17, RN-NEW-21, RN-NEW-25, RN-NEW-29, RN-NEW-53, RN-NEW-65, RN-NEW-82 y RN-115. Sin dato tras barrer (la tabla dice por qué): RN-028-A, RN-NEW-06, RN-NEW-22, RN-067 (falta usuario con permiso), RN-118, RN-125, RN-132. RN-116-B y RN-250 dependen de un error de base o de una llave foránea y no son alcanzables con la consulta. Los pools `vigente_sin_persona`, `individual_sin_simon`, `giro_no_parametrizado` y `retirada_sin_recibos` dieron 0 filas.

| Regla / código | Qué hace falta | Pool |
|---|---|---|
| RN-011 (1002) | Solicitud con póliza hallada pero sin `ARRNDTRIOS` ni `SLCTDES_ESTDIOS` | `vigente_sin_arrendatario` |
| RN-073 (1003) | `IBUSCA_ARRENDATARIO` falla. Con riesgo vigente se necesita que la persona no esté en `PRSNAS` (en dev hay 0). Sin riesgo vigente: una solicitud con un solo `ARRNDTRIOS` cuya sesión (`ARR_SES_NMRO`) es otra y sin arrendatarios en esa sesión. **Confirmado** con `arrendatario_sesion_ajena` | `arrendatario_sesion_ajena` |
| RN-014 (1003) | La solicitud no tiene `ARRNDTRIOS` (NO_DATA_FOUND) | `estudio_sin_arrendatario` |
| RN-118 (1003) | Casi inalcanzable: exige arrendatario hallado y, a la vez, sin póliza ni estudio con arrendatario | sin pool; marcar como difícil |
| RN-NEW-17 (1007) | Una solicitud inexistente (por ejemplo 1) | `inexistente` |
| RN-016 (1005) | Póliza individual con vigencia final ≤ mora | grupo `retirada` con `mora_10` |
| RN-029-A (1011) | Mes de cobro igual al de fin de vigencia en una póliza individual: póliza con fin de vigencia entre 30 días atrás y 120 días adelante y que esté en `POLIZAS_SIMON`. **Confirmado** (con `POL_POLIZA_SIMON` nulo no hay individuales vigentes en dev). El mensaje trae la fecha de fin de vigencia, que cambia con el tiempo | `individual_fin_cercano` |
| RN-029-B (1011) | **Es alcanzable** (la nota antigua que decía lo contrario era errónea): salió con pólizas individuales que están en `POLIZAS_SIMON` y pasan RN-017. Ojo: el mensaje trae una vigencia final en 2204, dato raro de dev | `individual_con_simon`, `retirada` |
| RN-017 (1006) | Póliza individual que exista en `POLIZAS_SIMON` (hay 843 con riesgo vigente) y con prima sin recaudar (`FUN_POLIZA_RECAUDADA` > 0). **Confirmado** | `individual_con_simon` |
| RN-NEW-15 (2001) | Cualquier póliza individual con `POL_POLIZA_SIMON` no nulo que no esté en `POLIZAS_SIMON` | sale solo en el barrido |
| RN-NEW-82 (1004) | Póliza individual con SIMON cuya vigencia remota no cubre la mora | `poliza_simon` |
| RN-NEW-29 (2002) | Hoy sale con póliza cuyo `PRC_MARCAS_POLIZA` falla en dev | `poliza_no_normal` |
| RN-028-B (1009) | Póliza anulada en SIMON. **Confirmado** con pólizas individuales de `individual_con_simon`. RN-028-A (provisoria, 1008): se barrieron las ~770 individuales con riesgo vigente y ninguna dio 1008; la marca viene de `SIM_PCK_NOVEDADES_LIBERTADOR` por el enlace de Tronador y no se puede consultar directo. Se da por no alcanzable en dev | `individual_con_simon` |
| RN-030 (1015) | `FUN_FCHA_PAGO` sin fecha vigente en `FCHAS_PGO`. **Confirmado**: 12 pólizas de `PLZAS` tienen forma de giro sin fecha vigente, pero ninguna tiene riesgo vigente; salió con solicitudes de avisos, retiradas o estudios de esas pólizas | `giro_sin_fecha_poliza` |
| RN-NEW-22 y RN-NEW-06 (1015) | Forma de giro no parametrizada o error al consultar la fecha de pago. En dev ninguna póliza (0 de `PLZAS`) carece de forma de giro, así que no se alcanzan con datos | sin resultado |
| RN-NEW-08 (5009) | Amparo sin fila en `TRFA_AMPROS_PRDCTO` para ramo, sucursal y compañía. Se pide con `P_CDGO_AMPRO` 10, 12, 02 o 03 (varían por sucursal: 6811, 6612, 814, 7610). **Confirmado** | `vigente_sin_tarifa_amparo` con `--amparos` |
| RN-067 (5017) | Un usuario **con permiso** de desocupación: `FUN_PERMISO_USUARIO` da `N` para `QA_EXITO_CTRL` y `UTPLSQL`, así que sale 5018 antes (`ELSIF`). Pide a la persona un usuario de prueba con ese permiso y úsalo con `--usuario` | `desocupada` |
| RN-NEW-21 (5006) | Aviso con estado de siniestro `09` y de pago `03` | `aviso_objetado` |
| RN-125 (5013) | Por el código (`PRC_RECALCULAR_CONCEPTO_UNICO`) la advertencia sale **con riesgo vigente**, mora anterior al inicio del vigente más un mes y sin `RSGOS_RCBOS` anteriores; choca con RN-024 (mora anterior al ingreso al seguro, 178 casos). Se probaron 130 solicitudes recientes sin recibos con mora 40 días antes del inicio: ninguna dio 5013 | `vigente_reciente_sin_recibos`: sin resultado |
| RN-027-A (1104) | Liquidación pagada (`LQT_ESTDO_LQDCION` = 03, valor > 0, origen fuera de V, E, N, A, R) que cubra la mora | `pagado_anterior` con `mora_dato` |
| RN-132 (1034) | Siniestro fraccionado con más de 2 períodos, mora con día distinto de 1 dentro de los últimos ~45 días y período contable ≤ actual. Se probaron moras de 5, 10 a 45, 60, 120, 170 y 200 días sobre colectivas, retiradas y estudiadas: ninguna dio 1034 (los períodos nunca pasan de 2) | sin resultado |

## Lecciones del método

- **Un código no identifica la regla.** 1003 lo dan RN-014, RN-073 y RN-118; 1015, tres reglas; 1011, dos. Compara siempre `REGLA` del resultado, no solo el código.
- **El orden de validaciones tapa reglas.** Una póliza individual con SIMON da 2001 antes de llegar a RN-017; un usuario sin permiso da 5018 antes de 5017. Antes de buscar datos, lee el procedimiento y mira qué corre antes.
- **Notificaciones.** El código obtenido es 0 y el 5xxx viene en la lista. La regla de aceptación es laxa: pide también un `comprobar` (por ejemplo `FCHA_PGO` no nulo) y usa variantes con fecha de aviso, porque sin aviso la consulta solo valida solicitud y póliza.
- **Fechas relativas** (`HOY`, `HOY-10`) hacen que el caso no envejezca. Un dato absoluto (`mora_dato`) envejece: anótalo en `datos`.
- **Los datos de un caso son una propuesta.** Un caso ejecutado prueba que el camino de la regla se alcanza con esos datos; no verifica por separado cada precondición. Dilo así en los informes.
- **No cortes la salida del barrido con `| select -first N`**: al cerrarse la tubería el proceso termina a medias y deja el archivo incompleto. Lánzalo en segundo plano o redirige a un archivo.
- **Filtros del barrido:** `--variantes base` (solo esas variantes) y `--moras-dias 15,30,45` (moras extra) permiten barrer cientos de solicitudes con una sola llamada cada una. Con ~780 individuales y solo `base` tarda unos 6 minutos.
- **Un solo barrido a la vez.** Todos escriben en `barrido_consulta.jsonl`; dos procesos en paralelo mezclan líneas. La salida de un proceso en segundo plano puede llegar vacía: revisa el avance contando líneas del archivo o vuelve a correr con `--reanudar`.
- **VPN.** Si `ORA-12170` o el puerto 1521 no responde, la VPN cayó; reconecta y reanuda. Se cayó una vez en esta sesión y volvió sola a los pocos minutos.
- **Barrido secuencial.** Cada llamada tarda unos 0,4 s. 180 solicitudes por 5 variantes son unos 6 minutos; con 9 variantes y 150 solicitudes, unos 10. Lánzalo en segundo plano (`control_pwsh_process`) y revisa el avance.
- **Consultas con `oracle-sai::query`** rechazan palabras como COMMIT. Para explorar con muchas consultas usa un script Python con `factory.compile_phase.connect`.

## Priorizar por complejidad (2026-12-16)

`python -X utf8 tools/clasificar_complejidad.py --run runs/<corrida> [--run ...]` ordena los casos en plantilla en seis niveles y escribe `CLASIFICACION_COMPLEJIDAD.md` y `.json` en la corrida. Córrelo después de `clasificar_no_ejecutables.py`, porque usa sus motivos:

| Nivel | Qué es | Cómo se ataca |
|---|---|---|
| N1 | Consulta con rechazo o aviso | barrido (`barrer_consulta.py`) |
| N2 | Consulta con 0 y oráculo SQL | `armar_comportamiento_consulta.py` |
| N3 | Escritura con rechazo de validación | lote del grupo C con barrera ZZ |
| N4 | Éxito con escritura | ensayo con ROLLBACK, `medir_alta_vigente.py`, campaña newman |
| N5 | Cálculo, pantalla o rutina externa | referencia de negocio (skill `factory-referencia-calculo`) |
| N6 | Falla de base, rutina vacía, inalcanzable o defecto | no automatizable en DEV |

Medido el 2026-12-16: el barrido ya había agotado N1 a N3 (todo sin dato en DEV: pólizas SIMON, desempleo, formas de giro). El avance vino de **destrabar N4 corrigiendo defectos del camino feliz** (D-8, D-23, D-24 en registro; D-38, D-39 en liquidación) y midiendo con oráculo: de 172 a 183 casos ejecutados y de 143 a 154 reglas probadas. Cuando el barrido ya no da datos, busca qué defecto bloquea el camino exitoso de la rama con más casos N4.

## Olas por esfuerzo y desbloqueo (2026-12-17)

`python -X utf8 tools/clasificar_olas.py --forma IRGSTROSNSTROS` junta los casos en plantilla de los paquetes de la forma en seis olas (1 bajo esfuerzo, 2 bajo-medio, 3 medio, 4 cálculo con referencia de la forma, 5 depende de otro equipo, 6 no ejecutable en DEV) y escribe `PLAN_OLAS_IRGSTROSNSTROS.md`. Córrelo después de `clasificar_no_ejecutables.py` y de `verificar_por_codigo.py`. Cuando las olas 1 a 3 se agotan:

- **Sin dato en DEV:** semilla del DBA sobre datos propios (skill `factory-semillas-dba`). Con tres semillas se ejecutaron cuatro casos (RN-220-C, RN-219-A, RN-NEW-96, RN-NEW-98).
- **No ejecutable en DEV:** estado "Verificado por código" (`tools/verificar_por_codigo.py`, skill `factory-guia-qa`), que no cuenta como ejecutado.
- **Otros equipos, aprobador o registro con la forma:** pedidos en `PEDIDOS_DESBLOQUEO/` (índice en su `README.md`).

## Al terminar, informa

- Casos nuevos ejecutados y total de OK, FALLA y ERROR; resultado de la vigilancia.
- Casos sin dato con el motivo (estructural, rutina vacía o sin solicitud en el barrido).
- Qué decisiones quedan para una persona (usuario de prueba, defectos).
- Cómo publicar la guía actualizada.

No hagas commit ni push.
