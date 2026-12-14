# Estado de las corridas

**Corte:** 2026-11-20. Las cifras salen de `rules.json`, `design.json`, `gate*.approved.json`, `report.md`, `db_dictionary.json` y `objetos_bd.json` de cada corrida, recalculadas el 2026-11-20 con los comandos de [Cómo refrescar](#cómo-refrescar).
Este archivo se escribe a mano, salvo el bloque "Cifras medidas", que reescribe `python tests/docs_check.py update`.

## Objetivo

Para cualquier forma de Oracle Forms: extraer toda su documentación (inventario, operaciones, lógica de la base, catálogo de reglas) e implementar todo lo que la forma hace como paquetes PL/SQL que una persona aprueba. La receta del README no depende de la forma: cambian solo `--forma`, `--alcance` y `--paquete`. Todo es Oracle: los paquetes se crean en `ADMSISA` y no hay cambio de motor (`.kiro/steering/alcance-oracle.md`).

La forma objetivo actual es **`ORGSNVDDES`** (novedades de amparos), que se implementa con `PKG_NVDDES_AMPRS`. Las otras tres corridas (`ARGSTROADCNAL_M` e `IRGSTROSNSTROS`, dos paquetes) son formas distintas con las que se construyó la fábrica.

## Resumen

| Corrida | Perfil | Reglas (aplican / total) | Gate 1 | Gate 2 | Diseño | Paquete generado | `verify` | Compilado en Oracle |
|---|---|---|---|---|---|---|---|---|
| `ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES` | novedades (AC, TS) | 112 / 142 | Vigente, `aprobador-poc` (placeholder) | Vigente, `aprobador-poc` (placeholder) | 69 procedimientos, 4 operaciones públicas | Sí (`.pks` 18 KB, `.pkb` 131 KB) | 0 hallazgos, 3 advertencias de longitud | No |
| `IRGSTROSNSTROS__PKG_LQDCN_SNSTROS` | funcionalidades (F13, F14) | 67 / 74 | Vigente, `jidiaz`, 2026-11-18 | Vigente, `jidiaz`, 2026-12-02 (reaprobado por DA-25; mismas 3 excepciones de la verificación previa) | 82 procedimientos, 6 operaciones públicas | Sí (spec corregida a mano por DA-25 el 2026-12-02) | **1 hallazgo** (el COMMIT intencional de `PRC_FINALIZAR_TRANSACCION`) | No |
| `IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` | funcionalidades (13 funcionalidades) | 307 / 417 | Vigente, `jidiaz`, 2026-11-18 | Vigente, `jidiaz`, 2026-12-02 (reaprobado por DA-30) | 170 procedimientos, 4 operaciones públicas | Sí (correcciones DA-28, DA-29 y DA-30, reensambladas) | 5 hallazgos, iguales a la línea base | No |
| **`ORGSNVDDES__PKG_NVDDES_AMPRS`** (forma objetivo) | funcionalidades (F1 a F21) | 154 / 175 | Vigente, `jidiaz`, 2026-11-18 | Vigente, `jidiaz`, 2026-11-19 (reaprobado tras corregir `design.json`) | 202 procedimientos, 14 operaciones públicas | Sí (`.pks` 39 KB, `.pkb` 341 KB, con correcciones manuales) | 0 hallazgos | No |

**`ORGSNVDDES__PKG_NVDDES_AMPRS` compiló en dev (10.1.2.76, `ADMSISA`, 2026-11-25): spec y body `VALID`, 0 errores.** `IRGSTROSNSTROS__PKG_LQDCN_SNSTROS` también compiló en dev el mismo día (ver corrida 2). `PKG_RGSTRO_SNSTROS` compiló el 2026-11-26. Las dos corridas de `IRGSTROSNSTROS` se recompilaron el 2026-12-02 con DA-25 y DA-30. `ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES` no se ha compilado. La compilación se hace con `--fase compilar`; `compilacion.json` guarda el resultado. La fábrica solo crea objetos nuevos: nunca modifica uno existente (regla en `.kiro/steering/compilacion-solo-objetos-nuevos.md`).

## Cobertura de la forma objetivo (`ORGSNVDDES`)

La documentación de la forma define F1 a F18; F19 a F21 son validaciones comunes descritas dentro de F13. Una regla puede pertenecer a varias funcionalidades, por eso la suma de la columna supera las 175 reglas. La operación pública de cada funcionalidad sale de las reglas que implementa cada operación en `design.json`.

| Funcionalidad | Tema | Reglas (aplican / total) | Cómo queda cubierta |
|---|---|---|---|
| F1 | Inicialización de la forma | 1 / 8 | Casi todo es pantalla y se descarta. Aplica la regla por módulo (R-G1-001) |
| F2 | Despliegue de datos de la solicitud | 17 / 21 | `PRC_CONSULTAR_SOLICITUD`, `PRC_CONSULTAR_VALORES_AMPARO`; sus reglas también se aplican en las 14 operaciones |
| F3 | Ingreso (novedad 01) | 33 / 37 | `PRC_INGRESAR_SEGURO` |
| F4 | Retiro (02) | 13 / 13 | `PRC_RETIRAR_SEGURO` |
| F5 | Modificación de datos (03) | 15 / 15 | `PRC_MODIFICAR_DATOS` |
| F6 | Aumento de valor asegurado (04) | 17 / 18 | `PRC_AUMENTAR_VALOR` |
| F7 | Reingreso (05) | 9 / 10 | `PRC_REINGRESAR_SEGURO` |
| F8 | Cesión de contratos (06) | 29 / 30 | `PRC_CEDER_CONTRATO` |
| F9 | Cambio de inmueble (07) | 24 / 25 | `PRC_CAMBIAR_INMUEBLE` |
| F10 | Devolución de primas (09) | 16 / 16 | `PRC_DEVOLVER_PRIMAS` |
| F11 | Devolución de primas a póliza (10) | 12 / 12 | `PRC_DEVOLVER_PRIMAS_POLIZA` |
| F12 | Retiro de seguro de cuota de administración (15) | 8 / 8 | `PRC_RETIRAR_CUOTA` |
| F13 | Ingreso de dirección de riesgo (17) | 18 / 18 | `PRC_INGRESAR_DIRECCION_RIESGO` |
| F14 | Búsqueda y resolución de tasas | 1 / 2 | `PRC_RELIQUIDAR_TASA` (invoca `ACTUALIZAR_TASA`). **Vacío por decidir:** no existe una rutina `BUSCAR_TASA` ni en el código de la forma ni en el repositorio de la base (R-G1-175 se descartó); solo existen variantes de reingreso: `PRC_BUSCAR_TASA_REINGRESO` en `PKG_DETALLE_OPERACION` (analizada por `objetos_bd`) y `BUSCAR_TASA_REINGRESO` en `PKG_NOVEDADES_WEB` |
| F15 | Validación manual (`PKG_OPERACION.PRC_VALIDA_MANUAL`) | 2 / 2 | Sus 2 reglas se implementan en 6 operaciones (ingreso, retiro, aumento, cesión, cambio de inmueble y retiro de cuota); la rutina de la base se invoca (DA-20) |
| F16 | Registro de novedades (`PKG_OPERACION.PRC_NOVEDADES`) | sin reglas de la forma | Rutina de la base; el diseño la menciona 31 veces y no la reimplementa (DA-20) |
| F17 | Gestión de direcciones | 9 / 9 | `PRC_INGRESAR_DIRECCION_RIESGO`, `PRC_INGRESAR_SEGURO`, `PRC_MODIFICAR_DATOS` y `PRC_CAMBIAR_INMUEBLE` |
| F18 | Grabación de novedad (`PRC_GRABA_NOVEDAD`) | sin reglas de la forma | Rutina de la base; el diseño la menciona 2 veces (DA-20) |
| F19 a F21 | Validaciones comunes | 9 / 10, 12 / 13, 4 / 4 | Transversales a 4 o 5 operaciones |

Lo que falta para dar la forma por implementada:
1. Decidir F14 (qué hace el paquete cuando hoy la forma no ejecuta la búsqueda de tasas).
2. Revisar las **552 reglas implícitas** que `objetos_resumen` propone (64 son de `PKG_OPERACION`, el origen de F16 y F18) y decidir cuáles entran al catálogo.
3. Resolver las **27 decisiones abiertas** y los 15 comentarios `-- PENDIENTE` del `.pkb`.
4. Compilar y probar en un esquema de desarrollo.

## Hallazgos del 2026-11-20

- **Dos tablas son remotas.** `DEUDAS_CLIENTES` y `DEUDORES` son sinónimos públicos de `ADMSISA` por el DB link `PSAI_PSAIJ.WORLD`: viven en otra base de datos. La forma no las escribe directamente, pero **6 triggers habilitados que dispara la forma** las actualizan (`TRG_ACTUALIZA_ESTADO`, `TRG_CNTRTOS_DEUDAS`, `TRG_DEUDA_VASGRDO`, `TRG_DEUDOR_DEUDAS`, `TR_LIMITE_DEUDAS`, `TR_REIN_DEUDAS_CLIENTES`); **el diseño del paquete alcanza 3 de ellos** (`TRG_ACTUALIZA_ESTADO`, `TRG_CNTRTOS_DEUDAS` y `TRG_DEUDOR_DEUDAS`). Es probable que el `COMMIT` y el `ROLLBACK` del paquete afecten también a esa otra base, y que una falla del enlace haga fallar operaciones que el diseño trata como locales. Falta confirmarlo con el DBA y registrar una decisión `DA-xx`. No se consultó la base remota a través del enlace.
- **El repositorio de la base está desactualizado en 8 columnas** de 7 tablas que solo existen en la base: `AMPROS_PRDCTO.APR_INCLUIR_CRTLA`, `VLRES_AMPRO_PRDCTO.VAR_INCLUIR_CRTLA`, `AVSOS_SNSTROS.SNA_RPRTADO_CNTRLES_RSGOS`, `SLCTDES_ESTDIOS.SES_SISTEMA_ORIGEN`, `CDGOS_RSLTDS.DESCRIPCION_COMERCIAL`, `CDGOS_RSLTDS.SOLUCION_POSIBLE`, `RCBOS_CJA.RCC_NMRO_LQDC` y `AEW_ESTUDIOS.TIPO_ORIGEN_SOLICITUD`. Esto es coherente con el aviso `OBJ-07` (67 objetos con fecha DDL posterior al último commit). El diccionario sale de la base, no del repositorio, así que no se ve afectado.
- **Hay 7 tablas remotas distintas en las cuatro corridas, por 3 enlaces:** `DEUDAS_CLIENTES`, `DEUDORES`, `CARPETA_UBICACION` y `OBLIGACIONES_ALISTAMIENTO` (`PSAI_PSAIJ.WORLD`), `POLIZAS_SIMON` (`PSAI_PTRON_TRON.WORLD`, el enlace de Tronador) y `JURIDICOS` y `TIPOS_DOCUMENTO` (`PSAI_DBAUTO_TERCEROS.WORLD`). Solo AMPRS y registro alcanzan tablas remotas desde su diseño (resultado de `OBJ-08`, abajo). En liquidación, los triggers que escriben `DEUDAS_CLIENTES` y `DEUDORES` existen pero el diseño no los dispara. En la corrida 1, `JURIDICOS` y `TIPOS_DOCUMENTO` no las escribe nada que el diseño alcance.
- **Registro escribe una tabla remota directamente.** La regla `R-G6-017` hace un `UPDATE` de `CARPETA_UBICACION`, que vive en otra base (`PSAI_PSAIJ.WORLD`), y la sección de transacción del diseño no la nombra. Además el diseño alcanza 4 triggers que escriben `DEUDAS_CLIENTES` y `DEUDORES`. El paquete no está generado, así que `verify` no corre; el control sí se ejecutó sobre su diseño.
- **Nuevo control `OBJ-08` en `verify`:** avisa cuando la transacción del paquete llega a otra base de datos. En AMPRS avisa de `DEUDAS_CLIENTES` y `DEUDORES` por 3 triggers (`TRG_ACTUALIZA_ESTADO`, `TRG_CNTRTOS_DEUDAS` y `TRG_DEUDOR_DEUDAS`); los otros 3 de los 6 existen pero el diseño no los alcanza. Se resuelve nombrando la tabla remota en la sección de transacción del diseño, tras confirmarlo con el DBA.
- **Se corrigió un error de `verify` que afectaba a `OBJ-04` y `OBJ-05`:** calculaban lo alcanzable desde el diseño con un argumento equivocado y casi no consideraban triggers. Con la corrección no cambia ningún reporte actual, pero antes no habrían avisado aunque hubiera algo.
- **El diccionario no tenía tres tablas que las reglas aplicables usan:** `PRSNAS`, `CNV_CONVENIO_PARTICULAR` y `VLRES_AMPRO_PRDCTO`. Quedaron agregadas; sin ellas el diseñador no veía sus columnas.

## Medido el 2026-11-20

Todo sobre copias de `ORGSNVDDES__PKG_NVDDES_AMPRS` (en `validacion_2026-11-20/`, ignoradas por git), con agentes reales. Una sola muestra por variante: sirve para orientar, no para concluir con certeza.

**Clasificación por lotes** (175 reglas, 3 lotes en paralelo):

| Medida | Lotes | Clasificador único (control) | Corrida original |
|---|---|---|---|
| Tiempo | 177 s | 256 s | 331 s |
| `aplica_a_paquete` igual al catálogo aprobado | 99,4 % (1 regla distinta) | 99,4 % | — |
| Reglas perdidas | 0 | 0 | — |
| `modo_aplicacion` igual al catálogo aprobado | 86,3 % | 93,7 % | — |
| Reglas `adaptada` | 42 | 25 | 25 |
| `rn_propuesto` igual al aprobado (de 154) | 147 | 71 | — |

Los lotes pasaron 18 reglas de `directa` a `adaptada`: rechazos de pantalla convertidos en código de resultado, todas con `regla_api`. Es lo que pide el complemento del perfil, pero cambia el catálogo y una persona debe revisarlo antes de adoptar los lotes. La reproducibilidad de `rn_propuesto` fue mejor con lotes. El clasificador único no repite sus propias etiquetas (71 de 154).

**`design`** (diseño completo de AMPRS, Gate 1 vigente): 932 s, una invocación, 27 llamadas a herramientas, sin reintentos. Resultó en 189 procedimientos (el aprobado tiene 202), las mismas 14 operaciones públicas, las 154 reglas cubiertas, 22 decisiones abiertas (27 en el aprobado) y 0 hallazgos de la verificación previa. Solo 70 nombres de procedimiento coinciden con el diseño aprobado: dos diseños correctos no comparten nombres. Paralelizar `design` ahorraría unos 8 a 10 minutos por ciclo y arriesga la coherencia, por lo que se descartó.

**Error encontrado:** el primer intento de `design` terminó a los 249 s con `ModelThrottleError` ("Auto is experiencing high traffic"). El runner lo trataba como fallo fatal; ahora reintenta con espera creciente.

**`--effort`:** no se puede usar en esta cuenta. Solo existe el modelo `auto`; con él la CLI responde `model 'auto' offers no effort levels` y sigue sin cambios, y cualquier otro modelo devuelve `InvalidModelError`. No se midió nada porque no hay efecto posible. Para repetirlo hace falta que un administrador habilite modelos con niveles de esfuerzo.

**Límite de escritura de los agentes:** una regla `permissions.rules` del JSON del agente (`fs_write` con `allow` en `runs/**` y `deny` en `**`) bloquea la escritura fuera de `runs/` aun con `--trust-tools=fs_write`. No está aplicada en los 8 agentes: sus JSON llevan metadata `kiroUpgrade` y no se sabe si Kiro la regenera al editarlos.

## Corrida 1: `ARGSTROADCNAL_M` → `PKG_NVDDES_SLCTDES`

Ampliación de Canon (AC) y Traslado (TS). Usa el requerimiento `docs/DOCUMENTACION-FINAL (1).md`.

- Recall: 15 de 16 RN (94 %). El faltante es un fragmento de código mal parseado, no una regla.
- La comparación con el paquete original (`comparison_v4.md`) no es ciega.
- Sondeo: 37 consultas parsean en PSAI.

Pendiente:
1. Aprobación humana real de ambos gates (hoy firmados con el placeholder `aprobador-poc`).
2. Confirmar con negocio DA-16 y las `decisiones_abiertas` (17).
3. Resolver 3 comentarios `-- PENDIENTE` en el `.pkb`.
4. Compilar en un esquema de desarrollo.
5. `PKG_OPERACION` aparece INVALID en la base (problema de ambiente, no de la fábrica).

Con el diccionario completo (59 tablas, 2 remotas: `JURIDICOS` y `TIPOS_DOCUMENTO`, por el enlace `PSAI_DBAUTO_TERCEROS.WORLD`) y el `inventario` ejecutado (esta corrida no lo tenía), `verify` sigue en 0 hallazgos y agrega tres avisos que antes no se podían calcular: `OBJ-01` (el diseño escribe `RCBOS_CJA` y el trigger `TRG_ACTUALIZA_SCRSL` de `DTLLES_RCBOS_CJA` también la escribe), `OBJ-03` (`ACTUALIZA_PGO` reasigna `SES_DEUDA`, que el paquete también actualiza) y `OBJ-06`. Cada uno merece una decisión `DA-xx`.

## Caso de éxito controlado (`PKG_RGSTRO_SNSTROS`, DEV)

Plan listo en `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/EXITO_CONTROLADO/PLAN_CASO_EXITO_CONTROLADO.md` (solicitud candidata 11673381). Solo se corrieron lecturas (`trazar_exito_controlado.py base` y `sql`). Falta: aprobaciones de F0, ensayo con ROLLBACK (`ensayo --confirmar-ensayo`) y las fases de escritura. Corrección: `PRC_INGRESO_RESERVA` y `PRC_NOVEDADES` no hacen COMMIT propio; el commit del adapter está sin verificar.

Ensayos con ROLLBACK del 2026-12-02: 11673381 → 1022 RN-NEW-90 (pregunta de negocio D-8); 11178721 → 1111 por `DAR_PK` (D-7); 11648823, 7309894 y 10427617 → 1305 por `ORA-06502` (D-10, y detrás D-9).

**Corregido el 2026-12-02 (aprobado por `jidiaz`):** DA-25 en `PKG_LQDCN_SNSTROS` (D-10) y DA-30 en `PKG_RGSTRO_SNSTROS` (D-7, D-9 y `P_RETIRO` con `RETIRADA = 'R'`). Los dos paquetes están compilados en DEV y `VALID`. `PKG_RGSTRO_SNSTROS_API` siguió `VALID`. Pruebas: registro 49/49 (se corrigió el dato de `TC-RN-236-1`), liquidación 1/1, API 55/55. `verify` igual que la línea base. Línea base actualizada en ambas corridas.

**Ensayo exitoso:** 11648823 (suc. 6811) → código 0, "Siniestro registrado", con ROLLBACK. La segunda sesión no vio nada y el estado volvió al inicial. Filas medidas por tabla en la sección 11 del plan. No se escriben reserva ni asientos contables, pero sí las tablas remotas y la cola del CRM.

Pendientes:
- La bitácora **autónoma** `CO532_AUD_DIST` (vía `CO532_PK_INTEGRACION_SAI`) quedó con 19 filas de los ensayos (COD_AUD 223538966 a 223538984). El número 2026101487 ya lo usa un siniestro real de otro usuario (solicitud 11907653, 22 filas legítimas que no se tocan). La limpieza acotada está en `BORRADOR_limpieza_exito_controlado.sql`, sección 6. La ejecuta la persona o el DBA, nunca la fábrica.
- **D-11 corregido** (DA-31, `jidiaz`, 2026-12-02): una solicitud nunca asegurada ya no da 1035 en la carga automática, sino que sigue la rama `BUSCA_ESTUDIO` (sin conceptos, con dirección). Registro 50/50 con el caso nuevo `TC-HALLAZGO-D11`.
- D-8 está en negocio.
- **F3 ejecutado** (2026-12-02 16:13, `jidiaz`, por el adapter): siniestro **2026101488** de la solicitud 11648823, código 0. La verificación coincide fila a fila con el ensayo. Documento de referencia: `EXITO_CONTROLADO/REFERENCIA_ALTA_2026101488.md`.
- **F5 y F6 ejecutados, caso cerrado.**
  - El primer E3 (16:19) fue rechazado por el defecto **D-12**, corregido como DA-32 (`jidiaz`, 16:37). Registro 50/50, API 56/56.
  - E3 (borrar RE02, 16:40:44) y E4 (anular, 16:41:15) terminaron en 0. El siniestro 2026101488 quedó anulado (06/02) y verificado tabla por tabla.
  - Hallazgo del sistema existente: `ORA-04092` en `CO532_TR_SINCRONIZA_SINIESTRO` (lo sincroniza el job). Hay que informarlo al dueño de `CO532`.
  - Del caso cerrado no queda limpieza pendiente.
- **Lote de 10 altas ensayadas (2026-12-03, ROLLBACK):** 10 de 10 con código 0 en la rama "retirada sin estudio" (6 sucursales). Ninguna regla rechazó; no se confirmó ningún siniestro. Dejó 10 filas autónomas en `CO532_AUD_DIST` (COD_AUD 223539069 a 223539078, siniestro 2026101490 inexistente), pendientes de limpieza por la persona o el DBA (sección 7 de `BORRADOR_limpieza_exito_controlado.sql`). Resultado y hallazgos: `EXITO_CONTROLADO/LOTE_ALTAS/HALLAZGOS_LOTE_ALTAS_2026-12-03.md`. No cubre las ramas con riesgo vigente, estudiada ni nunca asegurada.
- **Lote de ramas ejecutado (2026-12-03, ROLLBACK):** 9 ensayos, 6 como se esperaba. D-7 (retirada con estudio) comprobado: 11178721 registra con código 0. D-8 reproducido (1022 RN-NEW-90 en 2 solicitudes con riesgo vigente). **D-13 corregido por DA-33** (`jidiaz`, 2026-12-03, recompilado `VALID` a las 14:48): un concepto digitado de canon o recuperación ya llega a los totales del aviso; la interpretación "valor digitado = mensual" queda por confirmar con negocio. Registro 50/50, API 56/56, `verify` 5 (línea base actualizada). La corrección destapó **D-14** (el alta con conceptos digitados no fija el amparo y falla con ORA-01400 en `AMPROS_SNSTROS`); propuesta sin aplicar en `PROPUESTA_D14_amparo_alta_digitada_2026-12-03.md`. La fila autónoma COD_AUD 223539216 la limpió la persona (verificado). **D-14 corregido por DA-34** (`jidiaz`, 2026-12-03, recompilado `VALID` a las 15:06): el alta con conceptos digitados fija y valida el amparo; un `RE01` digitado ya registra (11209572, código 0, con ROLLBACK). La interpretación de DA-33 quedó **confirmada** (valor digitado = mensual, por la forma y por los datos de DEV). **D-15 corregido por DA-35** (`jidiaz`, 2026-12-03, recompilado `VALID` a las 15:19): como la forma, un `01` o `02` digitado sin periodos se registra sin liquidación. Con DA-33 a DA-35 la rama de conceptos digitados llega al final: 969696963 (nunca asegurada, `01`) y 11209572 (`RE01`) registran con código 0 (ensayo con ROLLBACK). Registro 50/50, API 56/56, `verify` 5. **El lote de ramas queda en 9 de 9 con el resultado esperado.** Las 4 filas autónomas de los reensayos (COD_AUD 223539240 a 223539243) las limpió la persona (verificado a las 15:37: 0 filas). **Altas con COMMIT de las ramas corregidas ejecutadas** (persona, Postman, 15:48 a 15:54): 969696963 → 2026101496 (nunca asegurada, `01` digitado, sin liquidación), 11209572 → 2026101497 (`RE01` digitado, 2.000.000) y 11178721 → 2026101498 (retirada con estudio). 3 de 3 con código 0, verificadas tabla por tabla con Flashback (`EXITO_CONTROLADO/LOTE_RAMAS/RESULTADO_COMMIT_RAMAS.md`). Con el lote de 5, quedan 8 siniestros de evidencia en DEV en estado 01; sin limpieza pendiente. Queda una observación para negocio: la rama nunca asegurada advierte 5001 y 5014 (retiro). Detalle en `EXITO_CONTROLADO/LOTE_RAMAS/RESULTADO_LOTE_RAMAS.md`.
- **5 altas con COMMIT ejecutadas (2026-12-03, por `QA_EXITO_CTRL` desde Postman):** 11712225, 11520574, 4616379, 923872 y 6589366 dieron código 0 y generaron los siniestros 2026101490 a 2026101494. Las 10 filas autónomas de los ensayos se limpiaron antes (verificado: 0). Filas medidas por tabla, cobranza y hallazgos en `EXITO_CONTROLADO/LOTE_COMMIT/RESULTADO_5_ALTAS_COMMIT.md`. Los 5 siniestros quedan en DEV en estado 01; pendiente decidir si se anulan y avisar al dueño de `CO532` del `ORA-04092`.

## Corrida 2: `IRGSTROSNSTROS`  `PKG_LQDCN_SNSTROS` (liquidación)

Funcionalidades F13 y F14. Se diseña y se genera **primero** porque `PKG_RGSTRO_SNSTROS` lee sus firmas públicas (`paquetes_hermanos.json`).

**Rediseñada y regenerada el 2026-11-21.** Con el diccionario completo (134 tablas, 4 remotas, 170 triggers) y las decisiones `DA-20` a `DA-24` de `decisiones_aprobador.md` (aprobadas por `jidiaz`):

- Diseño: 82 procedimientos (antes 91), las mismas 6 operaciones públicas, 17 decisiones abiertas (antes 20). Gate 2 firmado por `jidiaz` el 2026-11-21 con tres excepciones de la verificación previa, que son falsos positivos: `PRC_CARGAR_AVISO` dice que NO lee `SNA_PRDO` ni `SNA_FCHA_PGO`, y `PRC_CARGAR_FECHA_PAGO` nombra `SNA_PRDO` como campo de contexto. El texto del motivo está en `gate2.approved.json`.
- `generate --forzar`: `.pkb` nuevo; el anterior no tenía ediciones manuales. `verify`: **1 hallazgo** (antes 3). Desaparecieron las columnas inexistentes. Queda el `COMMIT` de `PRC_FINALIZAR_TRANSACCION` (sección 1), que es intencional (`DA-21`: solo actúa con `P_CONFIRMAR` TRUE y registro invoca con FALSE). El control de `verify` no lo distingue.
- 4 comentarios `-- PENDIENTE` en el `.pkb` (tipo de dirección `DI_TPO_DRCCION`, desde efectivo del periodo 2, constituido mensual previo).
- Cambio en la API: `T_ENTRADA` agrega `P_FCHA_MRA` (obligatorio) y cambia `P_ADICIONALES`. No se aprobó congelar la API (`DA-L4`), así que **registro debe rellenar `P_FCHA_MRA` al invocar liquidación**: forma parte del rediseño de registro.
- Corrección propia: `TAP_TPO_TSA` es una columna de `TRFA_AMPROS_PRDCTO`, no una tabla. La primera versión de `DA-22` decía lo contrario por un error mío al consultar; se corrigió antes de generar y el diseño la lee de la base sin campo nuevo en la entrada. Quedan por confirmar con el DBA los valores `'M'` y `'U'` y la llave completa (`D-24`).
- Copias del diseño anterior: `design.v3_antes_correccion_da22.json` (primer rediseño, con el error) y el respaldo en `respaldos/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS_antes_rediseno_2026-11-20/`.
- No se ejecutó `objetos_resumen` (agente): el resumen funcional de los objetos de la base de esta corrida puede no cubrir los objetos nuevos del diseño.
- **Compilada en dev el 2026-11-25** (opción B: se refrescaron las fases deterministas sin tocar los gates, que siguen vigentes). `PKG_LQDCN_SNSTROS` no existía en la base: la fase `compilar` lo creó como objeto nuevo y quedó `VALID` a la primera, con 0 errores. `verify` sigue en 1 hallazgo (el COMMIT intencional de `PRC_FINALIZAR_TRANSACCION`) y los controles nuevos (orden de declaración, longitud de constantes) dan 0.
- **Defecto encontrado al ejecutar:** `T_CONTEXTO.CNC_VLOR_BSE` era `VARCHAR2(2)` y la columna `VLRES_PRDCTO.VPR_VLOR_BSE` es `VARCHAR2(4)`; con cualquier concepto, `PRC_CARGAR_TIPO_CONCEPTO` fallaba con ORA-06502 y la operación devolvía el error interno 9999. Compilaba sin error y `verify` no lo ve (el diccionario no guarda tamaños de columna). Se corrigió a mano en el `.pkb` (`VARCHAR2(4)`); la copia generada original está en `output/PKG_LQDCN_SNSTROS.pkb.original_generado.bak`. El `.pkb` ya no coincide con `generado.json`, así que `generate` se niega a pisarlo sin `--sobrescribir-manual`. El control nuevo "Tamaño de campos" (fase `tamanos`) encontró dos más y se corrigieron con `%TYPE`: `AVS_DSCRPCION_ESTDO` era `VARCHAR2(1)` contra `SNA_DSCRPCION_ESTDO` de 250, y 93.153 avisos tienen más de un carácter (la liquidación fallaba en todos ellos; el escenario de prueba no lo mostró porque su aviso tiene la descripción vacía), y `RCH_DSCRPCION` (200 contra 500). Recompilado `VALID`; la operación de solo lectura sigue en 0. "Tamaño de campos": 0.
- **Registro se rediseñó contra estas firmas el 2026-11-25** (ver corrida 3): las firmas compiladas coinciden con el `design.json` de liquidación, y el diseño nuevo rellena `P_FCHA_MRA`.
- **Pruebas:** 74 casos (6 de camino feliz, 38 negativos, 30 de comportamiento), 67 de 67 reglas aplicables con caso. Solo `PRC_VALIDAR_EDICION_CONCEPTO` es de solo lectura; con el siniestro 2026101484 (solicitud 6341511, ramo 12, concepto 03) devuelve 0 (`escenario_pruebas.json`, fase `ejecutar_pruebas`, con ROLLBACK).
- **Casos de rechazo con datos reales (2026-12-14):** 13 casos, 13 OK, con `P_CONFIRMAR FALSE` y ROLLBACK. Son el camino feliz, 11 rechazos del catálogo y un hallazgo: RN-094 (1004), RN-NEW-06 (1005), RN-099 (1003), RN-098 (1006), RN-205 (1007), RN-222 (1015), RN-223 (1016), RN-220-A y RN-220-B (1018), RN-NEW-12 (1021), RN-211 (1012) y `TC-HALLAZGO-D37-1` (1011). Se habilitaron con rollback generar, cambiar y borrar liquidación, validar cuota y cambiar seguro. La vigilancia de 6 tablas y `CO532_AUD_*` quedaron en 0. Copia del escenario anterior en `escenario_pruebas.v1.json`.
  - Cambiar seguro solo se prueba con rechazos que cortan antes de `PKG_OPERACION.PRC_VALIDA_MANUAL`, porque `PRC_NOVEDADES` llega a `TASAS`, que hace COMMIT. Sus 18 casos restantes quedan como `riesgo_commit` en `motivos_no_ejecutables.json`.
  - De los 62 casos del catálogo sin ejecutar: 24 son éxitos que escriben (ensayo controlado), 18 llegan a un COMMIT ajeno, 17 solo ocurren si falla la base (incluido RN-NEW-20: `FECHA_RETIRO_SEG` nunca da NO_DATA_FOUND), 1 no tiene dato en DEV (RN-NEW-12-2, 2002), 1 está bloqueado por D-37 (RN-228-A) y 1 es inalcanzable (RN-228-B). `tools/clasificar_no_ejecutables.py` usa ahora un perfil por paquete.
  - **Defecto D-37** (`PROPUESTA_D37_avisado_mensual_vs_total_2026-12-14.md`, pendiente de `jidiaz`): `PRC_ORQ_CAMBIAR_LIQUIDACION` y `PRC_ORQ_CAMBIAR_SEGURO` comparan el avisado mensual con el total previo. La forma y el diseño comparan totales. Con 2 períodos, el paquete rehace la liquidación sin cambio real o ignora un cambio real.
  - Guía QA generada el 2026-12-14 en `guia_qa/` y `guia_qa_compartible/`: 6 operaciones, 82 procedimientos, 67 reglas (12 probadas) y 75 casos (13 ejecutados, 62 en plantilla con su motivo). Los bloques de cambio de seguro que llegan a `PRC_NOVEDADES` llevan "NO EJECUTAR". La guía consolidada de la forma (`guias_qa/IRGSTROSNSTROS/`, `--forma IRGSTROSNSTROS`) muestra registro y liquidación juntos: 409 casos (151 ejecutados), 374 reglas (127 probadas), 0 fallas y 52 preguntas abiertas. Es la guía que se revisa en local y se publica; el procedimiento para actualizar los datos de prueba está en `.kiro/steering/guia-qa-forma.md` y `tools/guia_qa/DESPLIEGUE.md`.

## Corrida 3: `IRGSTROSNSTROS` → `PKG_RGSTRO_SNSTROS` (registro)

Funcionalidades F2 a F6, F8 a F12, F15 a F17. Fuera de alcance: F1, F7, F18 y el código muerto o de depuración. Son 33 de 250 RN del documento.

- 30 decisiones abiertas.
- Verificación de datos de amparos adicionales: `'04'` (248 casos) y `'05'` (58) se registran como siniestros propios sobre la misma póliza y su fecha de mora nunca coincide con la del amparo `'01'`. Concuerda con DA-19, no hay que rediseñar.
- **No se ha generado.** Se espera a cerrar el rediseño de liquidación para no repetir el error del hallazgo 1 en 176 procedimientos. La verificación previa al Gate 2 ya señala `SNA_PRDO` y `SNA_FCHA_PGO` en `PRC_CARGAR_FECHA_PAGO`.

Diccionario completo desde el 2026-11-20: 134 tablas (antes 50), 5 remotas (las 4 de liquidación y `OBLIGACIONES_ALISTAMIENTO`) y 170 triggers (antes ninguno). Corrió `inventario`, que esta corrida no tenía.

**Rediseñado el 2026-11-25 (opción 2: sin las decisiones `DA-20` a `DA-26`, que siguen en borrador).** `design --forzar` con el agente `factory-design-func`: 810 s en el segundo intento (el primero tuvo un error transitorio y el runner reintentó). **El Gate 2 ya no está vigente**; el Gate 1 sí. Respaldo del diseño anterior y sus gates en `respaldos/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_antes_rediseno_2026-11-25/`.
- Resultado: 168 procedimientos (antes 176), las mismas 4 operaciones públicas, 18 decisiones abiertas (antes 30). La verificación previa al Gate 2 no encuentra columnas inexistentes (ya no nombra `SNA_PRDO` ni `SNA_FCHA_PGO`).
- Liquidación: invoca sus 6 operaciones públicas, todas con `P_CONFIRMAR => FALSE`, y `PRC_ARMAR_ENTRADA_LIQUIDACION` rellena la mora de `T_ENTRADA` (`P_FCHA_MRA`, que liquidación exige).
- Quedan como decisiones abiertas lo que la opción 2 no resolvía: las tablas remotas (`D-06`: `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO` y `CARPETA_UBICACION` por `PSAI_PSAIJ.WORLD`; la sección de transacción no las nombra, así que `OBJ-08` seguirá avisando), los COMMIT sin bandera de rutinas externas (`D-07`), los triggers que el diseño da por ciertos (`D-08`) y `F_POLIZA_PROVISORIA` (`D-10`). Aviso de la verificación previa: `PRC_INGRESAR_RESERVA` (sección 5) dice hacer COMMIT o ROLLBACK, por la rutina externa que invoca.
- Fases deterministas refrescadas: `objetos_bd`, `reglas`, `preguntas`, `pruebas` (312 casos, las 307 reglas aplicables con caso), `resumen`, `tablero`.
- **Gate 2 aprobado por `jidiaz` el 2026-11-25 (19:13 UTC)**, con las 18 decisiones abiertas aceptadas.
- **Generado el 2026-11-26** tras varias ejecuciones entre el 25 y el 26: el servicio de agentes cortó conexiones (`ServerConnectionResetError`), respondió `HTTP 403` y perdió la sesión de `kiro-cli`. La última pasada usó `SAI_MAX_PARALELO=1` y la caché conservó las secciones ya hechas.
- **Compilado en dev el 2026-11-26 como objeto nuevo: spec y body `VALID` a la primera, 0 errores.** Eso confirma que las llamadas a las 6 operaciones de `PKG_LQDCN_SNSTROS` coinciden con sus firmas compiladas. Antes de compilar se corrigió a mano el mismo defecto de liquidación: `T_CONTEXTO.SNA_DSCRPCION_ESTDO` era `VARCHAR2(1)` y la columna mide 250; pasó a `%TYPE`. Copia generada en `output/PKG_RGSTRO_SNSTROS.pkb.original_generado.bak`.
- **Pruebas por regla en dev (2026-12-01):** 20 casos (`escenario_pruebas.json`, `PRUEBAS_EJECUTADAS.md`). La vigilancia de escritura dio 0 filas del usuario `UTPLSQL` antes y después.
  - La primera corrida dio 17 OK y 3 FALLA (RN-022, RN-023 y RN-026). Mostró dos defectos:
    - D-1: `PRC_ORQ_CONSULTAR_CABECERA` reiniciaba el contexto y la mora informada se reemplazaba por la propuesta.
    - D-2: la consulta devolvía 0 con póliza, fechas, períodos, riesgo y conceptos sugeridos vacíos en `T_CONSULTA_SOLICITUD`.
  - **Corregidos a mano y recompilados el 2026-12-01** (`--reemplazar`, `VALID`, respaldo en `respaldos_bd/20261201T212451Z/`). Tras corregir: 20 de 20 OK y 28 de 28 comprobaciones de la salida OK.
  - `verify` pasó de 5 a 6 hallazgos: `PRC_ARMAR_SALIDA_CONSULTA` no está en el diseño. La línea base se movió a 6.
  - **D-1 y D-2 aprobados por `jidiaz` el 2026-12-01 como `DA-28` y llevados al diseño:**
    - `design.json` tiene 169 procedimientos, con `PRC_ARMAR_SALIDA_CONSULTA` en la sección 6, y pasa el esquema y la verificación previa.
    - Las partes `sec_6` y `sec_7` tienen las correcciones.
    - La caché quedó registrada con `tools/cache_generate_estado.py`; respaldo en `respaldos_bd/20261201T212451Z/cache_antes_DA-28.json`.
    - **El Gate 2 se volvió a aprobar** (`jidiaz`, 2026-12-01 23:11 UTC; la aprobación anterior está respaldada en la misma carpeta).
  - `generate` reensambló el paquete sin llamar al agente, idéntico byte a byte al corregido, y escribió `generado.json`. Se recompiló en dev (`VALID`, respaldo `respaldos_bd/20261201T231415Z/`).
  - Pruebas: 20 de 20 y 28 de 28 comprobaciones OK.
  - `verify` volvió a 5 hallazgos, sin estructura ni ediciones manuales. La línea base volvió a 5.
  - RN-029-B no se puede probar por la API en dev: en las pólizas individuales, `FUN_VALIDA_PAGO_PLZA` falla antes (2001).
- **Pruebas de `PRC_CONSULTAR_SOLICITUD` ampliadas (2026-12-02):** 27 casos en dev, 26 OK y 1 FALLA (`TC-HALLAZGO-D3`). La vigilancia dio 0 filas del usuario `UTPLSQL` antes y después.
  - Casos nuevos: 5002 (solicitud 6971194), 5003 (6470728), 5018, fecha de aviso informada, fin del rango de cobro (`LAST_DAY`) y datos de póliza y riesgo de 6470728.
  - **Defecto D-3 (corregido por DA-29):** una solicitud cuya carga automática produce un solo concepto (7496371) devuelve 1022. `PRC_ORQ_CARGAR_CONCEPTOS_ALTA` llama a `PRC_RECALCULAR_CONCEPTO_UNICO` con `IDX_CONCEPTO` en 0. El alta de registro con amparo básico y sin conceptos informados pasa por el mismo camino. Propuesta en `PROPUESTA_correcciones_pruebas_2026-12-02.md`; no se cambió el paquete.
  - No se pueden probar en dev: RN-018 (`FUN_TIENE_POLDES_VIGENTE` es un esqueleto que siempre devuelve `N`), RN-019 (las tablas `PD_*` están vacías), RN-067 (falta un usuario de prueba con permiso `IDSCPCION`) y RN-NEW-53 (las solicitudes sin dirección de estudio no tienen riesgo vigente).
  - Siguen sin ejecutarse los caminos felices de registro, anulación y borrado de concepto.
  - **Adapter:** los cuatro procedimientos usan RECORD, colecciones y BOOLEAN, que el ejecutor del adapter no acepta. Borradores de un paquete delgado `PKG_RGSTRO_SNSTROS_API` en la corrida, sin compilar.
  - **`PRC_BORRAR_CONCEPTO` (2026-12-02):** 4 casos ejecutados, todos OK: 1001, 1036 (siniestro con un solo concepto), 1108 y 1109 (concepto en recibo de caja). La vigilancia dio 0 filas. Falta el camino feliz, que esta fase no puede ejecutar porque escribe. Escenario total: 30 casos, 29 OK y 1 FALLA (`TC-HALLAZGO-D3`).
  - **Guía de negocio:** `docs/negocio/` explica el negocio, el ciclo de vida, los amparos y los cuatro procedimientos a quien llega sin contexto.
  - **`PRC_ANULAR_SINIESTRO` (2026-12-02):** 6 casos ejecutados, todos OK: 1001 (falta el ramo y falta el siniestro), 1105 (abonos del inquilino), 1106, 1107 (estado 02) y 1201. La vigilancia dio 0 filas. La operación solo hace UPDATE sobre cuatro tablas y no llama rutinas externas; los triggers de esas tablas no son autónomos. No se pueden provocar los 1301 (un UPDATE que no encuentra fila) ni los 3001 y 3002 (error de consulta); falta el camino feliz. Escenario total: 33 casos, 32 OK y 1 FALLA.
  - **Estados en dev:** de los avisos de ramo 12 con mora desde 2025, 11.691 tienen estado de siniestro 02 y de pago 01; 747 tienen estado de siniestro 01 y de pago 03 (objetados); ninguno tiene estado de siniestro 09. El detalle está en `docs/negocio/04_EL_SINIESTRO_Y_LOS_4_PROCEDIMIENTOS.md`.
  - **`PRC_REGISTRAR_SINIESTRO` (2026-12-02):** 18 casos ejecutados. Pasan 16 con los códigos esperados (1001 de entrada en cuatro variantes, 1019, 1021, 1022, 1027, 1028, 1030 y 1201). La vigilancia dio 0 filas. Cada caso lleva una segunda barrera (concepto ZZ inexistente) porque un alta que pasara todas las validaciones escribiría de verdad (la rutina de reserva no hace COMMIT, pero no se descartó que algo más o el adapter confirme). Escenario total: 46 casos, 43 OK y 3 FALLA (`TC-HALLAZGO-D3`, `D4` y `D5`).
  - **D-4 (corregido por DA-29):** el alta siempre devuelve 1031, porque `PRC_VALIDAR_VALORES_AVISO` corre antes de calcular los totales del aviso.
  - **D-5 (corregido por DA-29):** un concepto manual con base de recuperación (01 a 06, 15, 16 y 32) devuelve 9999 con ORA-06502, porque `T_CONCEPTO_CTX.VLOR_BSE` es `NUMBER` y la columna guarda `RM01` y similares.
  - **D-6 (decisión de negocio):** los amparos 06 a 13 están vigentes en `AMPROS_PRDCTO` y el paquete los rechaza con 1001. El 02 y el 03 están retirados (estado R).
  - Propuestas con causa, línea y corrección en `PROPUESTA_correcciones_pruebas_2026-12-02.md`. Antes de DA-29, con D-4 un alta con datos válidos no llegaba a validar fechas ni conceptos, y con D-5 no se podía capturar el concepto 01 ni el 02.
  - **DA-29 aprobada por `jidiaz` el 2026-12-02: D-3, D-4 y D-5 corregidos y recompilados.** Aplicados a mano en `output/parts` (`sec_1`, `sec_6`), en el `.pkb` y en `design.json`; decision en `decisiones_aprobador.md`; cache registrada con `tools/cache_generate_estado.py --registrar`; Gate 2 vuelto a aprobar; `generate --sobrescribir-manual` reensambla el `.pkb` sin llamar al agente y queda identico (SHA-256 `95320E94...DB0E13`). Recompilado en dev (`VALID`, respaldo en `respaldos_bd/20261202T152404Z/`; respaldo del diseno y las partes en `respaldos_bd/20261202_antes_DA-29/`).
    - D-3: `PRC_ORQ_CARGAR_CONCEPTOS_ALTA` asigna `IDX_CONCEPTO` antes de recalcular el concepto unico. Pendiente de confirmar con negocio que la forma recalcula el concepto unico en la carga automatica.
    - D-4: `PRC_VALIDAR_VALORES_AVISO` se invoca al final de `PRC_ORQ_VALIDAR_CONCEPTOS`, con los totales ya calculados.
    - D-5: `T_CONCEPTO_CTX.VLOR_BSE` es `VARCHAR2(4)`.
    - Pruebas despues de recompilar: 49 casos, 49 OK, vigilancia en 0. Los tres casos de hallazgo pasan de FALLA a OK. La correccion de D-4 destapo la regla RN-236 (1033, la solicitud 6341511 esta estudiada y sin seguro y exige direccion), que ahora se prueba con `TC-RN-236-1`; tambien se probo RN-088 con el concepto 01. `TC-RN-032-1` se retiro del escenario: con RN-032 al final de la validacion, un alta con valores en cero que no rechazara llegaria a escribir (y quizá a confirmar: no se descartó que algún trigger o el adapter lo haga).
    - `verify`: 5 hallazgos, los mismos de antes (4 de granularidad y 1 de cobertura de escritura); linea base actualizada con `tests/baseline.py snapshot`.
- **Paquete delgado para el adapter (2026-12-02):** `PKG_RGSTRO_SNSTROS_API` compilado en dev por la persona (especificación y cuerpo `VALID`, sin errores; solo `NUMBER` y `VARCHAR2` en las firmas). Probado por sus procedimientos con `tools/probar_api_delgada.py`: 55 casos (49 de las pruebas por regla y 6 propios de la capa), 55 OK, vigilancia en 0. La colección de Postman está en `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/postman/` (49 requests; validada con newman contra un simulador local: 224 aserciones, 0 fallos). Pendiente: `GRANT EXECUTE ON ADMSISA.PKG_RGSTRO_SNSTROS_API TO C_COMUNES` (DBA), ejecutar la colección contra DEV con el adapter y registrar el paquete en una corrida de la fábrica si se quiere recompilar con la fase `compilar`. Detalle en `PROPUESTA_PAQUETE_DELGADO_ADAPTER.md`.
- **`verify`: 5 hallazgos, ninguno de compilación** (eran 12; el 2026-11-26 se corrigió el control que tomaba por columnas las rutinas de otros paquetes con prefijo `PRC_`, como las de liquidación). 4 de "Granularidad" (procedimientos con 1 o 2 sentencias más de las declaradas). 1 de "Cobertura de escritura": `RN-NEW-61` pide un `DELETE` de `AMPROS_SNSTROS`, pero el diseño aprobado no expone el borrado físico (la anulación es lógica). `OBJ-08` sigue avisando de las tablas remotas (decisión abierta `D-06`). Línea base congelada con estos 5.
- **Lógica medida (`tools/medir_logica.py`, 2026-11-26):** liquidación tiene 82 procedimientos, 2.096 líneas de código, 30 sentencias SQL y 287 decisiones; registro, 168 procedimientos, 5.532 líneas, 180 SQL y 798 decisiones. Ninguno vacío. Liquidación tiene pocas sentencias SQL porque la forma ya delegaba la inserción de liquidaciones en la rutina de la base `INSERTA_CONCEPTO_LIQUIDACION` (escribe `LQDCNES`, `LQDCNES_DTLLE` y `VLRES_LQDCION`), que el paquete invoca igual; su lógica propia es de cálculo (periodos, días, tarifas).
- La excepción temporal del hook para este paquete se quitó: desde que figura en `objetos_creados_bd.json`, el hook lo permite por la regla normal.

Preparación anterior (2026-11-20, histórica). En `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/`: `PREPARACION_REDISENO.md` (hallazgos, orden, comandos y qué revisar) y `PROPUESTA_DECISIONES_REDISENO.md` (borrador de `DA-20` a `DA-25`, que solo valen si la persona aprobadora los copia a `decisiones_aprobador.md`). Respaldo en `respaldos/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_antes_rediseno_2026-11-20/`. El diseño vigente tiene 2 columnas inexistentes (`SNA_PRDO` y `SNA_FCHA_PGO` en `PRC_CARGAR_FECHA_PAGO`), escribe una tabla remota (`CARPETA_UBICACION`, regla `R-G6-017`) y alcanza 4 triggers que escriben otras dos. Los datos nuevos ya responden `D-03` y 10 de las 11 rutinas de `D-02`. Se recomienda rediseñar liquidación antes, porque registro invoca 5 de sus operaciones públicas. Se agregó al diccionario de registro la firma de `FECHA_INGRESO_SEG` (función `VALID`, 5 parámetros, devuelve `DATE`), que no estaba.

## Guía QA y suite de casos (`PKG_RGSTRO_SNSTROS`, 2026-12-10)

La guía para QA (`runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/guia_qa/`, generada con `tools/generar_guia_qa.py`) y la suite completada con barridos en DEV (`tools/barrer_consulta.py`, `tools/armar_escenario_consulta.py`, `tools/armar_comportamiento_consulta.py`) dejan **86 casos ejecutados con datos reales y resultado OK**, más 2 casos de hallazgo en FALLA a propósito (88 en el escenario, vigilancia de escritura sin cambios, ninguna fila nueva en `CO532_AUD_DIST`) y **69 de 307 reglas con una prueba ejecutada**. El 2026-12-11 se probó el primer lote de rechazos del registro con la barrera `ZZ` (6 OK) y se encontraron **D-16** (RN-146 nunca se evalúa) y **D-17** (la comparación de RN-NEW-52 siempre es falsa), pendientes de decisión en `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/PROPUESTA_correcciones_pruebas_2026-12-11.md`. Los 243 casos restantes son plantilla: unos 50 de cálculo que necesitan un resultado esperado independiente, 30 del grupo de consulta sin dato o estructurales, unos 70 rechazos de escritura que solo ocurren si la base falla, unos 10 rechazos de validación sin dato y 65 éxitos de operaciones que escriben. La versión publicada en Apps Script es anterior a los últimos 23 casos.

**Actualización 2026-12-11 (tarde).** Se hicieron COMMIT reales en DEV ejecutados por la persona por el adapter: 3 altas (siniestros 2026101506 a 2026101508), un borrado de concepto (2026101491) y una anulación (2026101508). Se aplicó **DA-36** (D-16, D-18 y D-20, aprobada por `jidiaz`; cuerpo recompilado VALID a las 11:40:33): la suite queda en **91 casos, 90 OK y 1 FALLA** (`TC-HALLAZGO-D17`), con vigilancia en 0 y `verify` sin traza con los 5 hallazgos de la línea base. La guía QA cuenta **129 de 332 casos con datos reales** (90 de la suite, 33 con COMMIT y 6 con ensayo, registrados en `evidencias_exito.json`) y **107 de 307 reglas con prueba**. Quedan para decidir D-17, D-19 y D-21 (nuevo: cambio de un canon digitado sin periodos). D-8 bloquea 16 casos de desfase, reserva, límite y aumento.

Pendiente, con el motivo, los datos que faltan y los comandos para retomar: `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/PENDIENTES_SUITE_QA.md`.

**Casos de cálculo (2026-12-14):** `runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/PLAN_REFERENCIA_CALCULO.md` agrupa los 64 casos en familias (44 comparables con una referencia, 6 de cabecera que salen con SELECT y 14 que no son de cálculo) y usa como referencia lo que guardó la forma. Hecho:
- `tools/referencia_historica.py muestra` eligió 45 avisos de la forma de noviembre (de 5.179 candidatos) en 6 familias y guardó sus valores en `referencia_historica/referencias.json`.
- El redondeo de periodos **no es defecto**: la forma asigna `DIAS/30` a un `NUMBER(4)`, que redondea igual que el `ROUND` del paquete.
- La consulta del paquete no puede recalcular un aviso ya registrado: rechaza con 1102 (RN-012 y RN-025) cualquier aviso de la solicitud con esa mora, incluso anulado. `comparar` sin pares dio 37 con 1102 y 8 con 2001 (pólizas individuales, `FUN_VALIDA_PAGO_PLZA` en DEV); `CO532_AUD_DIST` sin filas nuevas.
- Falta: solicitudes de prueba sin el aviso de referencia (copias que ejecuta el DBA) o el método B con la forma en DEV.
- Acceso a la forma (investigado el 2026-12-14): opción de menú 3.2.5 "REGISTRO DE SINIESTROS"; en DEV la graban 16 roles y 69 usuarios vigentes (sobre todo Indemnizaciones, roles 9, 10 y 68). Las formas se ejecutan por RDP a un servidor de desarrollo con un `.bat` que la documentación no nombra. Dos personas registraron siniestros en DEV entre el 25 de noviembre y el 9 de diciembre. Mensaje para pedir el acceso y a quién, en la sección "Acceso a la forma en DEV" del plan.
- Método B preparado (2026-12-14): 8 solicitudes libres elegidas (6 retiradas con mora de 10, 45 y 100 días, y 2 vigentes) y consultadas con ROLLBACK (54 consultas, sin filas autónomas). Ensayos de alta con ROLLBACK: las 6 retiradas dan 0 y las 2 vigentes 1022 (D-8). Dejaron 7 filas autónomas en `CO532_AUD_DIST` (COD_AUD 223539598 a 223539604, siniestro 2026101509), sección 13 del borrador de limpieza; la sección 12 seguía pendiente (7 filas). Falta el registro con la forma.
- Limpieza de las secciones 12 y 13 ejecutada por la persona y verificada (0 filas del siniestro 2026101509). **3 altas retiradas con COMMIT** (persona, Postman, 11:10 a 11:11): siniestros 2026101509 (mora 2026-12-04), 2026101510 (2026-10-30) y 2026101511 (2026-09-05), código 0, iguales tabla por tabla al ensayo. RE01 con 2 periodos, constituido 0 y avisado igual a 2 veces el canon del último recibo. Eso demuestra RN-117-B y RN-NEW-71 contra el código de la forma. Las otras 3 retiradas (B2, B4 y B6) quedan libres para la forma. Guía QA regenerada (interna y compartible): **131 de 332 casos con datos reales**. Resultado en `EXITO_CONTROLADO/LOTE_COMMIT_2026-12-14/RESULTADO_COMMIT_2026-12-14.md`. Los 3 siniestros quedan en DEV en estado 01.
- **Punto 3 (2026-12-14, tarde):** suite en **95 casos, 93 OK y 2 en FALLA a propósito** (D-17 y **D-22**, nuevo), con la vigilancia en 0 y sin filas autónomas. Casos nuevos con oráculo SELECT: RN-075-A, RN-075-B y RN-NEW-09.
  - **D-22:** con fecha de aviso y sin mora, la consulta toma el inicio del rango de cobro y no la mora de la deuda vigente, así que no muestra un siniestro existente. Propuesta sin aplicar en `PROPUESTA_D22_consulta_siniestro_existente_2026-12-14.md`. Los casos de avisos y conceptos guardados pasan por coincidencia con una mora del día 1 del mes anterior.
  - El 5015 (RN-235-A, B y C) es inalcanzable: `PK_TERCEROS.CLIENTE_RESTRINGIDO` solo avisa con el módulo `RSTDOS`. La forma tampoco avisa.
  - Reclasificados 16 casos de "cálculo" como lógica de pantalla o rutina externa.
  - Guía QA: **134 de 333 casos con datos reales**.
  - Anulación ensayada con ROLLBACK en los 3 siniestros (código 0). **Anulación con COMMIT ejecutada** (persona, 11:54) y verificada: 2026101510 y 2026101511 quedan en 06/02 con la deuda en 04, iguales al ensayo (`EXITO_CONTROLADO/LOTE_COMMIT_2026-12-14/RESULTADO_OPERACIONES_2026-12-14.md`). El 2026101509 sigue vigente como evidencia de D-22. Los ensayos dejaron 4 filas en `CO532_AUD_INTEGR_SINIESTRO_SAI`, sección 14 opcional del borrador.
  - Skills: `factory-referencia-calculo` (nueva), `factory-barrido-casos` y `factory-exito-controlado` actualizadas.
- **DA-37 (2026-12-14, aprobada por `jidiaz`): D-17, D-19, D-21 y D-22 corregidos y recompilados** (cuerpo `VALID` 12:27:39; especificación y adapter sin cambios). Donde había dos opciones se tomó la que replica la forma.
  - D-22: la consulta sin mora toma la de la deuda vigente.
  - D-17: se quitó la comparación muerta de póliza y ramo.
  - D-19: el cambio de mora de un siniestro registrado rechaza con 1039 (RN-NEW-38).
  - D-21: el cambio de liquidación no se envía sin periodos.
  - **Suite: 96 casos, 96 OK**, vigilancia en 0. `verify` sin traza: los 5 hallazgos de la línea base (línea base tomada de nuevo).
  - **Guía QA: 138 de 334 casos con datos reales**, sin casos bloqueados por defecto.
  - Resultado en `EXITO_CONTROLADO/LOTE_COMMIT_2026-12-14/RESULTADO_DA37_2026-12-14.md`. Están listos para que la persona los ejecute el script del usuario de prueba `QA_DESOCUPACION` (RN-067), las semillas de datos (`EXITO_CONTROLADO/BORRADOR_semillas_datos_prueba_2026-12-11.sql`) y la limpieza de la sección 12.

## Corrida 4 (forma objetivo): `ORGSNVDDES` → `PKG_NVDDES_AMPRS` (novedades de amparos)

Nombre de paquete definitivo (confirmado el 2026-11-18). Funcionalidades F1 a F21; la cobertura por funcionalidad está en la sección de arriba.

- Recall de catálogo: 48 de 49 RN. 21 reglas descartadas.
- **Diccionario completo (2026-11-20):** 117 tablas (antes 56), 2 remotas, 149 triggers de base de datos (antes 122) y 35 rutinas. Sin tablas pendientes (antes 60). Las 56 tablas anteriores quedaron intactas, y las filas agregadas a mano se contrastaron con los DDL del repositorio sin erratas. Se respaldó la corrida antes en `respaldos/` (ignorado por git).
- `verify` sigue en 0 hallazgos con el diccionario completo y ahora verifica `CNV_CONVENIO_PARTICULAR` y `VLRES_AMPRO_PRDCTO`, que antes aparecían como "no verificable".
- 27 decisiones abiertas, 121 códigos de resultado, 14 operaciones públicas.
- **Gate 2 vigente:** se corrigió `sentencias_sql` de `PRC_ACTUALIZAR_LIMITE_POLIZA` y `PRC_CALCULAR_RETROACTIVIDAD_CESION` en `design.json` y `jidiaz` lo reaprobó el 2026-11-19.
- Los 9 hallazgos de `verify` se corrigieron a mano en el `.pkb`. `generate` ya no los pisa: se niega y escribe `output/correcciones_manuales.diff` (26 líneas de diferencia); solo `--sobrescribir-manual` regenera, con respaldo en `output/respaldo_manual_<UTC>/`. Con el diccionario nuevo cambian los briefs de las secciones, así que un `generate` regeneraría todas. La copia del `.pkb` corregido está en `respaldos/`.
- **Compilación en dev (2026-11-25):** el `.pkb` generado no compilaba. Se corrigieron a mano cuatro cosas: (1) dos bloques de constantes de las secciones 5 y 6 estaban después de los procedimientos (PLS-00103); se movieron antes del primer procedimiento y se quitó un `C_MOTIVO_LIMITE` duplicado; (2) `ADMSISA.CLIENTE_RESTRINGIDO` recibía 8 argumentos pero la función suelta tiene 3: se usa `PK_TERCEROS.CLIENTE_RESTRINGIDO`, de 8; (3) `AMPROS_SNSTROS` usa el prefijo `AMS_`, no `ASN_`; (4) `C_FORMATO_FECHA_HORA` era `VARCHAR2(20)` con un literal de 21 caracteres: compilaba, pero el paquete fallaba al instanciarse (ORA-06502) y toda operación devolvía una excepción. `verify` no detectó (2), (3) ni (4); ahora detecta (4) y el orden de declaración. `generate` ya sube las constantes mal ubicadas (`factory/body_assembly.py`). Copia previa en `output/PKG_NVDDES_AMPRS.pkb.antes_compilar_2026-11-25.bak` y respaldo de la base en `respaldos_bd/`.
- **Correcciones manuales frente a una regeneración (2026-11-26):** de las correcciones del `.pkb`, `generate` ya resuelve solo el orden de constantes y los tamaños de `T_CONTEXTO`, y `verify` detecta si vuelven la constante larga, las columnas `ASN_*` y la firma de `CLIENTE_RESTRINGIDO` (controles nuevos; probados sobre el cuerpo original generado). El diccionario ya trae `PK_TERCEROS.CLIENTE_RESTRINGIDO`. Queda un cambio del diseño, porque `PRC_VALIDAR_CLIENTE_RESTRINGIDO` dice "llama ADMSISA.CLIENTE_RESTRINGIDO": propuesta `DA-29` en `PROPUESTA_CORRECCIONES_DISENO.md`, pendiente de la persona aprobadora (invalida el Gate 2).
- **Tamaño de campos (2026-11-25):** el control nuevo marcó 7 destinos más cortos que su columna. 5 eran campos privados de `T_CONTEXTO` y se pasaron a `%TYPE`; la copia de las dos descripciones al tipo público `T_SOLICITUD_INFO` (`VARCHAR2(100)`, contrato aprobado) se corta a 100. Recompilado `VALID`; las dos consultas siguen en 0. Queda **1 hallazgo**: `T_VALOR_CONCEPTO.CONCEPTO` es `VARCHAR2(2)` y el concepto `C02` (13.441 filas en el ramo 12) mide 3; puede hacer fallar el retiro. Es un tipo público del diseño: propuesta `DA-28` en `PROPUESTA_TAMANO_CONCEPTO.md`, pendiente de la persona aprobadora. La línea base de `verify` se congeló con ese hallazgo.
- **Pruebas en dev (2026-11-25):** los caminos felices de `PRC_CONSULTAR_SOLICITUD` y `PRC_CONSULTAR_VALORES_AMPARO` con la solicitud 78824973 (póliza 13016, ramo 12) devuelven 0 (fase `ejecutar_pruebas`, con ROLLBACK; `escenario_pruebas.json`). Las operaciones que escriben no se han ejecutado, y utPLSQL no está instalado en dev (no existe el paquete `UT`), así que `PKG_NVDDES_AMPRS_TEST` no se ha creado.
- 15 comentarios `-- PENDIENTE` en el `.pkb` (2 de ellos se resolvieron al compilar, ver arriba; queda por revisar la cifra).
- Hecho: `inventario`, `diccionario`, `reglas` (`INVENTARIO_TABLAS_TRIGGERS.md`, `OPERACIONES_BD.md`, `REGLAS_CONSOLIDADAS.md`).
- Pendiente fuera del paquete (DA-27): que el usuario de auditoría de 4 triggers sea la persona (autenticación por proxy o cambio de triggers por un DBA).
- Observación: `PRC_REINGRESO_SEGURO` y `ACTUALIZAR_TASA` hacen COMMIT sin bandera; `PRC_NOVEDADES` y `PRC_DEV_PRIMAS*` hacen ROLLBACK ante error.

## Lógica de la base de datos (`objetos_bd`)

Fase `objetos_bd` ejecutada con profundidad 2 en las cuatro corridas. Lee el repositorio `psai-admsisa-oracle-db`; no consulta la base.

| Corrida | Objetos analizados | Triggers | Rutinas | Triggers deshabilitados sin analizar | Aristas de cascada |
|---|---|---|---|---|---|
| `ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES` | 46 | 18 | 28 | 10 | 9 |
| `IRGSTROSNSTROS__PKG_LQDCN_SNSTROS` | 172 | 84 | 88 | 33 | 58 |
| `IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` | 172 | 84 | 88 | 33 | 58 |
| `ORGSNVDDES__PKG_NVDDES_AMPRS` | 181 | 79 | 102 | 23 | 87 |

El diccionario completo cambió el resultado en las cuatro corridas: los triggers en `DESCONOCIDO` (14 en AMPRS, 18 en la corrida 1 y 90 en cada una de liquidación y registro) quedaron resueltos y ya no quedan tablas pendientes. Los triggers que se supieron `DISABLED` (casi todos de auditoría autogenerados, `TRUPDSA_*`) no se analizan y por eso suben los deshabilitados sin analizar. En liquidación y registro bajan los objetos de 178 a 172 por la misma razón. Estas dos corridas comparten forma, por eso dan el mismo resultado.

`objetos_resumen` (agente) se ejecutó completo solo en AMPRS: 118 objetos en 20 lotes, 9 minutos. Produjo 552 reglas implícitas propuestas (`objetos_bd_reglas_propuestas.json`) que la persona aprobadora debe revisar; ninguna está en el catálogo.

Resultados que conviene mirar en `PKG_NVDDES_AMPRS` (`OBJETOS_BD.md`):
- `ACTUALIZAR_TASA` hace COMMIT y ROLLBACK; `PRC_REINGRESO_SEGURO` hace COMMIT; `PRC_NOVEDADES` hace ROLLBACK (alcanzable desde el reingreso).
- Estado real de los objetos (consulta a `ALL_OBJECTS`, guardado en `objetos_bd_resultados.json`): las 35 rutinas y paquetes consultados están `VALID`.
- `OBJ-07` marca 67 objetos cuya fecha DDL en la base es posterior al último commit de su archivo. Puede ser un cambio real o una recompilación; con `CLIENTE_RESTRINGIDO` se comparó con `get_source` y el código coincide. Si importa el análisis de un paquete, hay que contrastarlo con la base.
- `verify` agrega el aviso `OBJ-06`: varios triggers de tablas que el paquete escribe registran `USER` (DA-27).

## Decisiones de negocio pendientes

| Id | Tema | Corrida |
|---|---|---|
| DA-16 y `decisiones_abiertas` | Confirmar con negocio | Corrida 1 |
| H-02 (DA-16), H-26 (DA-09), R-G4-050 (DA-17) | Decisiones provisionales | Corridas 2 y 3 |
| `PRC_CAMBIAR_SEGURO` como operación 5 | Provisional | Corridas 2 y 3 |
| Amparo `'01'` requerido para `'04'` y `'05'` | ¿Regla dura o advertencia? | Corrida 3 |
| Nombres de paquete de liquidación y registro | Provisionales | Corridas 2 y 3 |
| F14: qué hace el paquete con la búsqueda de tasas | Nueva | Corrida 4 |
| Transacción que toca otra base por DB link (3 triggers que alcanza el diseño de AMPRS; `CARPETA_UBICACION` directa y 4 triggers en registro) | Nueva, confirmar con el DBA y nombrarla en la sección de transacción (aviso `OBJ-08`) | Corridas 3 y 4 |

## Estado de la fábrica

| Tema | Estado |
|---|---|
| Fase `objetos_bd` (cuerpo de triggers y paquetes) | Implementada: [docs/DISENO_FASE_OBJETOS_BD.md](docs/DISENO_FASE_OBJETOS_BD.md). Controles `OBJ-00` a `OBJ-08` en `verify`, hoy como avisos |
| Fase `objetos_resumen` (agente) | Implementada. Ejecutada completa solo en AMPRS |
| Fase `hojas` (exportar reglas a Google Sheets) | Implementada (2026-11-26). Escribe `exportacion/REGLAS_<PAQUETE>_<fecha>.xlsx` con las pestañas Resumen y Completo; generado para `ORGSNVDDES__PKG_NVDDES_AMPRS` (154 filas en Resumen y 175 en Completo). `--publicar-sheets` crea la hoja con OAuth del usuario: probado solo con el cliente de Google simulado, **no se ha probado contra Google con credenciales reales** |
| Documentos de reglas (`reglas`) | `REGLAS_CONSOLIDADAS.md` es el resumen y `DETALLE_REGLAS.md` trae una ficha por regla; ambos regenerados en las cuatro corridas y visibles en el tablero. Los títulos los escribe la fase `titulos` (agente `factory-titles`) en `reglas_titulos.json` de cada corrida: reglas de negocio de las cuatro corridas, y reglas implícitas y objetos de AMPRS (2026-11-24, reescritos todos con `--forzar` y la misma configuración; apuntan a 90 caracteres, ninguno pasa de 100, sin repetidos). La fase es incremental y respeta los títulos editados a mano; un `objetos_resumen` nuevo renumera las `OBJ-nnn` y la huella lo detecta. Una regla o un objeto sin título usa la primera frase de su descripción cortada a 110 caracteres. La fase se probó con un agente simulado y con el agente real en las cuatro corridas (1.477 títulos en unos 5 minutos). Con la sesión de Kiro CLI vencida falla con el mensaje `kiro-cli login` y no pierde nada. El mismo formato se aplicó a `OBJETOS_BD.md` y a las 552 reglas implícitas de AMPRS (`DETALLE_OBJETOS_BD.md`, 117 fichas); en las otras tres corridas solo hay hechos porque no tienen `objetos_resumen`. Mismo límite en los títulos |
| Diccionario | Incremental y reutilizable: fusiona resultados nuevos sin duplicar, genera consultas solo de lo que falta, registra las tablas remotas y puede tomar filas de otra corrida del mismo esquema (`--reusar-diccionario`). **Completo en las cuatro corridas (2026-11-20), sin tablas sin resolver ni triggers en `DESCONOCIDO`:** corrida 1, 59 tablas (2 remotas) y 60 triggers; liquidación, 134 tablas (4 remotas) y 170 triggers; registro, 134 tablas (5 remotas) y 170 triggers; AMPRS, 117 tablas (2 remotas) y 149 triggers. Las filas copiadas a mano se contrastaron con los DDL (0 erratas) y los nombres de triggers con el repositorio |
| Diseño con diccionario | El brief incluye columnas, firmas, efectos de la base y tablas remotas. `design` exige `db_dictionary.json` y `objetos_bd.json` (o `--sin-bd`). Las corridas 2, 3 y 4 se diseñaron antes: rediseñar con `--fase design --forzar` invalida el Gate 2 |
| Verificación previa al Gate 2 | Detecta columnas inexistentes en `design.json`; el Gate 2 se niega con hallazgos salvo `--aceptar-hallazgos "motivo"` |
| Clasificación por lotes | Implementada para el perfil funcionalidades con más de 120 reglas. Validada en una copia de AMPRS; falta decidir si se adopta (cambia 18 reglas a `adaptada`) |
| Reintentos del runner | Reintenta fallos de red y limitación del servicio con espera creciente; en validación fallida pide corregir el archivo en el sitio |
| Estado de los objetos (`VALID`/`INVALID`) | Cargado solo en AMPRS (`objetos_bd_resultados.json`). Falta en las otras tres corridas |
| `document_phase` | Todavía dice "novedades"; falta la validación con datos históricos (`PLAN_IRGSTROSNSTROS.md`, sección 5) |
| Compilación en dev (fase `compilar`) | Implementada. AMPRS compilado en `ADMSISA` el 2026-11-25. Se editaron a mano 4 cosas en el `.pkb` (ver corrida 4). `generate` ya sube las constantes mal ubicadas (`factory/body_assembly.py`); las otras 3 correcciones siguen siendo manuales. Solo se crean objetos nuevos: regla en `.kiro/steering/compilacion-solo-objetos-nuevos.md`. utPLSQL no está instalado en dev |
| Tamaño de campos (fase `tamanos` y control de `verify`) | Implementado (2026-11-25). Desde el 2026-11-26 `generate` también lo corrige al ensamblar: declara con `%TYPE` los campos de texto de `T_CONTEXTO` más cortos que su columna (ensayado sobre las partes de las cuatro corridas: reproduce las 9 correcciones manuales y no deja hallazgos en records privados). `verify` detecta además copias de un campo ampliado a un tipo público más corto (las dos de AMPRS ya llevan `SUBSTR`). Los `.pkb` actuales no se regeneraron: conservan sus correcciones manuales. `db_tamanos.json` en las cuatro corridas (en la corrida 1 falta `DIVISION_POLITICAS`, que no está en `ALL_TAB_COLUMNS` del esquema). Resultado: corrida 1, 0; liquidación, 2 corregidos; AMPRS, 6 corregidos y 1 pendiente de decisión (`DA-28`). Es léxico: revisa `SELECT ... INTO` y, desde el 2026-11-27, `FETCH cursor INTO` de cursores explícitos declarados en el mismo código; no revisa REF CURSOR, `BULK COLLECT` ni asignaciones |
| Trazabilidad de objetos (fase `trazabilidad`) | Implementada (2026-11-30) y ejecutada en las cuatro corridas. Sin tablas sin cubrir; 9 reglas implementadas sin usar la tabla que mencionan, para revisión ligera: 8 en registro (traducción de `ORA-02292` por llave foránea) y `RN-NEW-07` en AMPRS (el paquete no consulta `PRSNAS`, que la regla menciona para el nombre del arrendatario) |
| Recorte de briefs (`SAI_BRIEF_CODIGO=compacto`) | Implementado, desactivado por defecto. Ahorro medido en el código de la forma de los briefs: 17 %, 16 %, 28 % y 6 % (AMPRS cita unidades enteras); en el total de los briefs, entre 3 % y 10 %. **Prueba A/B (2026-11-30)** en copias de registro, sección 2 (21 procedimientos; brief de 194 KB a 129 KB, -33 %), una muestra por variante: A (sección existente) y A' (brief completo otra vez) frente a B (compacto). Mismo `verify` en las tres (5 hallazgos); variación de SQL y decisiones por procedimiento igual a la del propio agente (23 entre A y A', 23 entre A y B); mismo tiempo (unos 645 s). **Una diferencia sistemática:** B no relanza la excepción de conexión `-3114` en ninguno de sus 6 `WHEN OTHERS` (A: 4 de 4, A': 6 de 6), aunque la convención llegó igual en ambos briefs; `verify` no lo detecta. Con una muestra no se puede atribuir al recorte. Se mantiene desactivado. Herramientas: `tools/ab_brief.py`, `tools/ab_comparar.py`, `tools/ab_ver_procedimiento.py` |
| Ejecución de pruebas (fase `ejecutar_pruebas`) | Implementada con casos por regla (2026-12-01). Corre en dev los caminos felices de las consultas y los casos del escenario, con ROLLBACK por caso. Las operaciones que escriben solo corren en casos de rechazo y con `P_CONFIRMAR => FALSE`, y una vigilancia desde otra sesión comprueba que no quede nada confirmado. Las altas, modificaciones y anulaciones exitosas no se ejecutan. utPLSQL no se instala en `ADMSISA` (decisión del 2026-12-01) |
| Pruebas automáticas | 134 pruebas (`python -m unittest discover -s tests`): análisis de PL/SQL, cascada, controles `OBJ`, runner con agente simulado, gates, caché, clasificación por lotes, verificación previa y diccionario (fusión, reutilización, diccionario heredado y tablas remotas). Herramientas de comparación: `tests/baseline.py`, `tests/compare_classification.py`, `tests/check_dictionary_vs_ddl.py` |
| Casos de prueba (fase `pruebas`) | Implementada, sin LLM. En AMPRS: 242 casos (214 negativos, 14 de comportamiento, 14 de camino feliz), 154 de 154 reglas aplicables con caso, y un esqueleto utPLSQL de 242 pruebas, de las cuales 2 (los caminos felices de las consultas) están habilitadas con el escenario y 240 siguen `--%disabled`. El paquete de pruebas no se ha creado en la base (falta utPLSQL) |
| Priorización de reglas implícitas | Implementada en la fase `preguntas` (`PRIORIZACION_REGLAS_IMPLICITAS.md`). En AMPRS, de 538 reglas abiertas: 94 alta, 158 media, 286 baja. El puntaje es por objeto, así que las reglas de un mismo objeto empatan. Umbrales (8 y 4) sin calibrar con la persona aprobadora |
| Campaña con COMMIT (`tools/campana.py`) | Implementada el 2026-12-12 y probada con una base simulada (ensayo, COMMIT, verificación y un defecto inyectado que detecta). **No se ha corrido contra DEV ni con newman.** newman 6.2.1 está instalado (Node 20.19.2, comprobado el 2026-12-14). La campaña `ciclo_siniestro` de registro tiene 12 casos, 5 cadenas y 4 ramas; `campana.py validar` (2026-12-14) informa 16 variables sin definir: `aviso` y `sol_X`, `suc_X` y `mora_X` de las cadenas A a E. Fuera de alcance: la rama vigente (D-8) y la modificación (D-20) |
| Skills | 11 en `.kiro/skills/` (lista y disparadores en [docs/INVENTARIO_FABRICA.md](docs/INVENTARIO_FABRICA.md)). `tests/test_kiro_config.py` comprueba su frontmatter y que los archivos del repositorio que citan existan; su efecto en una sesión de Kiro no se prueba automáticamente |
| Hook `proteger-codigo-ajeno` | Registrado el 2026-12-12 (antes solo existía el script): en los 9 agentes (campo `hooks`, formato V3) y en `.kiro/hooks/proteger-codigo-ajeno.json`, sin matcher. Probado el script y el comando registrado; **no se ha visto bloquear dentro de una sesión real de Kiro CLI** (requiere `kiro-cli login`). Si Kiro carga el registro del agente y el de la carpeta, el hook corre dos veces: es idempotente |
| Métricas de calidad y costo | Implementadas el 2026-12-12 (`factory/quality_metrics.py`, sección "Calidad y costo" de `RESUMEN_CORRIDA.md`). Compara por tokens sin traza ni formato: salida del agente (`output/agente/`) contra partes, y partes contra `.pkb`. En las corridas viejas `output/agente/` se sembró desde el commit `7f7d4f8` (2026-12-01), así que es cota inferior. Medido: registro 1,5 % (135 líneas, 17 de 171 procedimientos; lo más corregido: `PRC_VERIFICAR_ESTUDIO_CABECERA` y `PRC_ARMAR_ENTRADA_LIQUIDACION`), liquidación 0,1 %, AMPRS 0,2 %; registro 63 de 145 invocaciones a agentes fallidas. Los `RESUMEN_CORRIDA.md` no se regeneraron. El log del CLI no trae tokens ni créditos |
| Verify antes de compilar | Desde el 2026-12-12 `verify` escribe `verify.json` y `compilar --confirmar-compilar` lo exige (mismo hash, sin hallazgos o `--aceptar-hallazgos`). Ninguna corrida tiene aún `verify.json`: la próxima compilación necesita `--fase verify` antes |
| CI | `.github/workflows/checks.yml` (Windows): pytest, `tests/baseline.py check` e inventario. `docs_check` no entra porque compara fechas de archivos |
| Verificaciones estáticas (P1-A de `plan_mejora.md`) | Hecho el 2026-11-27, sin regenerar `report.md` de ninguna corrida (no se ejecutó `verify`). Agrega a `verify`: firmas externas (nombres de parámetro y literales en `OUT`), longitud de constantes con `||`, `q'[...]'`, `CHAR`/`BYTE`, `FETCH cursor INTO`, la sección "No verificable" y la de "Ediciones manuales". A `locate`: `sources/semillas.json` y error si ninguna semilla coincide. Medido sobre el código actual de las 4 corridas sin escribir: 0 hallazgos nuevos de firmas y de constantes; "No verificable": 4 `FETCH` en registro (destino de tipo record), ninguno en las otras; ediciones manuales en liquidación, registro y AMPRS. No compara tipos de dato de los parámetros ni revisa asignaciones `:=` entre variables |
| Tablero resiliente (P1-B de `plan_mejora.md`) | Hecho el 2026-11-27, sin caché. `--fase tablero` va sin parámetros de corrida; una corrida ilegible no detiene el tablero (`corridas_con_error`); `runs/` ausente o vacía da un tablero válido. Medido con las 4 corridas: 1,7 a 1,9 s y 2,4 MB. Con ese tiempo la caché incremental no se justifica por ahora. El JavaScript nuevo solo se verificó con `node --check` y con pruebas del payload; **no se abrió en un navegador** |
| Entorno reproducible (P0 de `plan_mejora.md`) | Hecho el 2026-11-27. `oracledb` se importa solo al conectar (`load_driver` en `factory/compile_phase.py`); sin el driver, el orquestador y la suite corren y las fases que conectan fallan con el comando de instalación (`requirements-oracle.txt`). El hook `proteger_codigo_ajeno.py` deriva sus raíces de su propia ubicación (se pueden mover con `FACTORY_HOOK_APIS_ROOT` y `FACTORY_HOOK_SAI_ROOT`) y sus pruebas corren sobre copias en otras carpetas. `tests/baseline.py` informa y sale en 0 si no existe `runs/`. Pendiente medir el tiempo del tablero |
| Repositorio git | Inicializado, sin commits (`runs/`, `respaldos/` y `validacion_*/` están ignorados). El primer commit requiere autorización |

## Orden sugerido

1. Para la forma objetivo: decidir F14, registrar la decisión sobre las tablas remotas con el DBA y revisar las 552 reglas propuestas.
2. Rediseñar liquidación y registro con la verificación previa al Gate 2 (sus diccionarios ya están completos); aprobar de nuevo.
3. Corregir los hallazgos de liquidación, generar registro y ejecutar `verify`.
4. Decidir si la clasificación por lotes pasa a ser la opción por defecto, tras revisar las 18 reglas que cambian a `adaptada`.
5. Configurar un esquema de desarrollo y compilar los cuatro paquetes.
6. Reemplazar las aprobaciones `aprobador-poc` por aprobaciones reales.
7. Aplicar el límite de escritura de los agentes a `runs/**`, cuando se confirme que Kiro no reescribe la metadata.

<!-- BEGIN:cifras-medidas (generado por tests/docs_check.py update; no editar a mano) -->
## Cifras medidas (automático)

Pruebas descubiertas por `unittest`: **532**. Fuente: artefactos de cada corrida; `-` = no existe el artefacto.

| Corrida | Reglas aplican / total | Gate 1 | Gate 2 | Procedimientos / públicas / decisiones abiertas | Hallazgos verify | `-- PENDIENTE` | Diccionario: tablas / remotas / triggers |
|---|---|---|---|---|---|---|---|
| `ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES` | 112 / 142 | aprobador-poc 2026-11-13 | aprobador-poc 2026-11-13 | 69 / 4 / 17 | 0 | 3 | 59 / 2 / 60 |
| `IRGSTROSNSTROS__PKG_LQDCN_SNSTROS` | 67 / 74 | jidiaz 2026-11-18 | jidiaz 2026-12-02 | 82 / 6 / 17 | 1 | 4 | 134 / 4 / 170 |
| `IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS` | 307 / 417 | jidiaz 2026-11-18 | jidiaz 2026-12-14 | 170 / 4 / 18 | 5 | 14 | 134 / 5 / 170 |
| `IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS_API` | 0 / 0 | sin aprobar | sin aprobar | - | - | - | - |
| `ORGSNVDDES__PKG_NVDDES_AMPRS` | 154 / 175 | jidiaz 2026-11-18 | jidiaz 2026-11-19 | 202 / 14 / 27 | 1 | 13 | 117 / 2 / 149 |
<!-- END:cifras-medidas -->

## Cómo refrescar

```powershell
# Gates vigentes y reglas que aplican, por corrida
python -c "import json,sys; from pathlib import Path; sys.path.insert(0,'.'); from factory.gates import is_gate_valid
for d in sorted(p for p in Path('runs').iterdir() if p.is_dir()):
    rules=json.loads((d/'rules.json').read_text(encoding='utf-8')) if (d/'rules.json').exists() else []
    print(d.name, len(rules), sum(r['aplica_a_paquete'] for r in rules), is_gate_valid(d,'gate1'), is_gate_valid(d,'gate2'))"

# Hallazgos de verify y comentarios pendientes
Select-String -Path runs\*\report.md -Pattern "Hallazgos"
Select-String -Path runs\*\output\*.pkb -Pattern "-- PENDIENTE" | Group-Object Path | Select Name, Count

# Diccionario: tablas que faltan y contraste con los DDL del repositorio
Get-Content runs\<CORRIDA>\objetos_bd_pendientes.json
python tests/check_dictionary_vs_ddl.py <CORRIDA>

# Regresiones respecto de la línea base
python tests/baseline.py check

# Documentación al día (informa lo desactualizado; `update` reescribe el bloque de cifras)
python tests/docs_check.py check
python tests/docs_check.py update
```

