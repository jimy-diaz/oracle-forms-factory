# Propuesta: defectos que bloquean el alta (caso de éxito controlado, 2026-12-02)

**Estado: aplicado el 2026-12-02, aprobado por `jidiaz`.** Va como DA-25 en `PKG_LQDCN_SNSTROS` (D-10) y como DA-30 en `PKG_RGSTRO_SNSTROS` (D-7, D-9). Los dos paquetes se compilaron en DEV y quedaron `VALID`. Resultados de las pruebas: registro 49/49 (se corrigió el dato de `TC-RN-236-1`), liquidación 1/1, API delgada 55/55. `verify` da los mismos hallazgos que la línea base. Ensayo de 11648823: **"Siniestro registrado"**. Ver la sección "Aplicación" al final. D-8 sigue en negocio y D-11 es nuevo, sin aprobar.

Texto original del borrador: Hallado con ensayos de alta con `p_confirmar N` y ROLLBACK
(segunda sesión confirmó que no quedó nada escrito). La causa exacta se leyó en `CLIENT_INFO` de la sesión.

Con el código actual **ningún alta puede terminar bien** en DEV:

| Tipo de solicitud | Conceptos que carga | Se detiene en |
|---|---|---|
| Con riesgo vigente | 01, 02 (estado de cuenta S) | RN-NEW-90 (pregunta D-8) |
| Retirada y estudiada | RE01, RE02 | D-7 (`DAR_PK`); si se esquiva, D-10 |
| Retirada sin estudio | RE01, RE02 | D-10 (`ORA-06502`) |

Y después de D-10 sigue D-9, que haría fallar la validación de cuota y las liquidaciones.

## D-7. Dirección requerida y arrendatarios duplicados en solicitudes estudiadas (PKG_RGSTRO_SNSTROS)

- Evidencia: 11178721 → 1111 RN-256-A; `CLIENT_INFO` = `PK_DUPLICADA: ORA-00001: unique constraint (ADMSISA.DA…`.
  Conteos: 11178721, 12244328 y 10515480 tienen todos sus aprobados repetidos con los arrendatarios de recibos.
- Causa: `PRC_ORQ_CONSULTAR_CABECERA` llama siempre `PRC_CARGAR_ESTUDIO_SOLICITUD`, que marca `SIN_SEGURO`,
  `REQUIERE_DIRECCION = 'S'` y la advertencia 5012 en toda solicitud estudiada. En la forma, `BUSCA_ESTUDIO`
  (que pone `GLOBAL.DIRECCION = 'S'`) solo corre si la solicitud no está ni en vigentes ni en recibos a la mora.
  `WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO)` solo completa la póliza si está vacía.
- Corrección: separar los dos usos. En la cabecera, si la póliza está vacía tomarla del estudio, y si no hay estudio
  advertir 5019. Las banderas `ESTUDIADA`/`SIN_SEGURO`/`REQUIERE_DIRECCION` y la advertencia 5012 se ponen solo
  en las ramas sin vigente ni recibos (llamadas de `PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO` y de la carga de
  conceptos).
- Efecto colateral a revisar: la consulta deja de pedir dirección en solicitudes estudiadas que están en el seguro.

## D-9. Las llamadas a liquidación envían una entrada vacía (PKG_RGSTRO_SNSTROS)

- `PRC_ARMAR_ENTRADA_LIQUIDACION` llena la variable global `G_ENTRADA_LIQUIDACION`. Pero
  `PRC_INVOCAR_LIQUIDACION_ALTA`, `PRC_INVOCAR_LIQUIDACION_CAMBIO`, `PRC_INVOCAR_VALIDAR_CUOTA` y la llamada de
  borrado (RN-229) envían una variable local `V_ENT_LQ` que nadie llena (salvo `P_VLOR_AVSDO_PREVIO` en el
  cambio). Solo `PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO` usa la global.
- Efecto: `PKG_LQDCN_SNSTROS` recibe usuario, solicitud, siniestro, ramo y mora nulos y rechaza (son obligatorios).
  Afecta al alta, al cambio de avisado y a `PRC_BORRAR_CONCEPTO`.
- Corrección: en las cuatro rutinas, `V_ENT_LQ := G_ENTRADA_LIQUIDACION;` justo después de
  `PRC_ARMAR_ENTRADA_LIQUIDACION` (en el cambio, antes de asignar `P_VLOR_AVSDO_PREVIO`). Revisar además los
  campos que `T_ENTRADA` exige y el armado no pone: periodos (`P_FCHA_DSDE1`…`P_DIAS2`), `P_RETIRO`,
  `P_CAMBIO_FECHA`, `P_GENERA`, `P_ADICIONALES`. Hoy siguen marcados `PENDIENTE` en el código.
- Las pruebas no lo vieron porque ningún caso llegó tan lejos sin ser rechazado antes.

## D-10. `P_CNCPTO_VLOR VARCHAR2(2)` no admite conceptos de 4 caracteres (PKG_LQDCN_SNSTROS, spec)

- Evidencia: 11648823, 7309894 y 10427617 → 1305 RN-NEW-102; `CLIENT_INFO` = `VALIDAR_CUOTA: -6502 ORA-06502`.
  `PRC_VALIDAR_CUOTA` atrapa todo error, así que el `ORA-06502` sale de `PRC_ARMAR_ENTRADA_LIQUIDACION`, al copiar
  `RE01` en `T_ENTRADA.P_CNCPTO_VLOR VARCHAR2(2)`. Spec compilada en DEV, línea 129: `VARCHAR2(2)`.
  `VLRES_PRDCTO.VPR_CDGO` y `VLRES_SNSTROS.VSN_CNCPTO_VLOR` son de 4 caracteres.
- Corrección: `P_CNCPTO_VLOR VLRES_SNSTROS.VSN_CNCPTO_VLOR%TYPE` (o `VARCHAR2(4)`) en la spec de
  `PKG_LQDCN_SNSTROS`. Revisar en su body otras variables de concepto de 2 caracteres. Hay que recompilar spec y
  body de `PKG_LQDCN_SNSTROS` (es de la fábrica, figura en su `objetos_creados_bd.json`) y luego
  `PKG_RGSTRO_SNSTROS` y `PKG_RGSTRO_SNSTROS_API`, que dependen de ella y quedarán inválidos hasta recompilarse.
- `PKG_RGSTRO_SNSTROS_API` la compiló la persona a mano: su recompilación (`ALTER ... COMPILE`) la hace ella.

## D-8. Pregunta de negocio (RN-NEW-90)

Con solicitud no retirada, la LOV de la forma (`Validate from List = Yes`) solo admite conceptos con estado de
cuenta `R`. El paquete aplica ese filtro también a los conceptos que carga solo (01 canon y 02 administración,
estado `S`). ¿Se puede avisar un siniestro de canon y administración para una solicitud con riesgo vigente? Si la
respuesta es sí, el filtro debe aplicarse solo a conceptos digitados a mano.

## Orden sugerido

1. D-10 (spec de liquidación), recompilar las dos y pedir la recompilación del API.
2. D-9 y D-7 en `PKG_RGSTRO_SNSTROS` (receta DA-29: parts, `.pkb`, `design.json`, gate 2, compilar `--reemplazar`, 49 casos).
3. Repetir el ensayo con 11648823 (suc. 6811).
4. D-8 según lo que responda negocio.

## Aplicación (2026-12-02)

Herramienta nueva: `tools/aplicar_reemplazos.py`. Aplica reemplazos exactos a partes, `.pkb`/`.pks` y `design.json`, y no escribe nada si algún texto no aparece exactamente una vez. Los JSON de reemplazos y los respaldos quedaron en `respaldos_bd/20261202_antes_DA-25/` (liquidación) y `respaldos_bd/20261202_antes_DA-30/` (registro). Antes de compilar se comprobó que el fuente de la base era idéntico al de disco (`comparar_fuente`).

Tres ajustes salieron al probar, todos dentro de lo aprobado:

1. **D-7, decisión en la cabecera.** Con el cambio original, la regla RN-236 dejó de aplicar en el alta con conceptos digitados, que no pasa por la carga automática. `PRC_VERIFICAR_ESTUDIO_CABECERA` toma ahora la misma decisión que `PR_BUSCAR_RSGOS_VGNTES`: sin póliza, o con mora y sin `RSGOS_VGNTES` ni `RSGOS_RCBOS` a la mora, hace la carga completa del estudio.
2. **Dato de `TC-RN-236-1`.** El caso usaba 6341511, que tiene riesgo vigente y de recibos: solo exigía dirección por D-7. Pasa a 969696963 (estudiada, nunca asegurada). Vuelve a dar 1033.
3. **D-9, `P_RETIRO`.** `RETIRADA` puede valer `R` (retiro con recuperación). Liquidación solo acepta S/N y rechazaba con 1001. Se envía `S` si `RETIRADA` es `S` o `R`, como `GLOBAL.RETIRO` en las dos ramas de retiro de la forma.

## D-11. Solicitud nunca asegurada con carga automática da 1035. **Aplicado: DA-31, `jidiaz`, 2026-12-02**

Resultado: 969696963, 2342797101 y 949494948 dan ahora código 0, sin conceptos, con dirección requerida y la advertencia 5012 una sola vez. Las demás solicitudes no cambiaron (11648823 sigue cargando RE01/RE02 y 6341511 sigue cargando 01/02). Caso de regresión `TC-HALLAZGO-D11`; registro 50/50, API 55/55, `verify` igual que la línea base. Sobre la definición de negocio pendiente: la forma no carga conceptos en esta rama, así que el paquete tampoco. No se ensayó otra alta para no sumar filas a la bitácora autónoma: el cambio no toca la rama de recibos de 11648823.

Texto original:

- Evidencia: consulta de 969696963, 2342797101 y 949494948 (estudiadas, sin `RSGOS_VGNTES` ni `RSGOS_RCBOS`) → 1035 RN-116-A "No se encontro la fecha de retiro del riesgo".
- Causa: en `PRC_ORQ_CONSULTAR_FECHAS` (carga automática), la rama sin riesgo vigente llama siempre `PRC_RESOLVER_CARGA_RETIRO`, que busca la fecha de retiro. En la forma (`PR_BUSCAR_RSGOS_VGNTES`), sin vigente se busca el riesgo de recibos a la mora. Si existe es retiro; si no, `BUSCA_ESTUDIO` (sin fecha de retiro).
- Corrección propuesta: `IF P_CTX.HAY_RIESGO_RECIBOS = 'S' THEN PRC_RESOLVER_CARGA_RETIRO ELSE PRC_CARGAR_ESTUDIO_SOLICITUD` y luego la carga de conceptos que corresponda. Hay que definir con negocio qué conceptos se cargan solos para una solicitud estudiada que nunca estuvo en el seguro.
- No bloquea el caso de éxito (11648823 está en recibos). Es anterior a DA-30.

## D-12. Borrar concepto no envía el concepto a liquidación. **Aplicado: DA-32, `jidiaz`, 2026-12-02 16:37**

Resultado: el ensayo de borrar RE02 en 2026101488 con `p_confirmar N` da 0, "Concepto borrado", con ROLLBACK. Registro 50/50, API 56/56, `verify` con 5 hallazgos, igual que la línea base. El ensayo de anulación sigue en 0.

- **Evidencia:** E3 real (borrar RE02 del siniestro 2026101488, 16:19:54) → 1305 RN-229 "Error al borrar la liquidacion del concepto". No escribió nada, porque el paquete hizo ROLLBACK. El ensayo con `p_confirmar N` da `CLIENT_INFO` = `BORRADO_LIQ: rechazo 1001`. La llamada directa a `PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO` con concepto RE02, amparo 01 y los datos del aviso responde **0**.
- **Causa:** el borrado guarda el concepto en `P_CTX.CONCEPTO_BORRADO` (`PRC_VALIDAR_ENTRADA_BORRADO`) y no llena `P_CTX.CONCEPTOS`. `PRC_ARMAR_ENTRADA_LIQUIDACION` (DA-30) solo toma el concepto de `P_CTX.CONCEPTOS(IDX_CONCEPTO)`, así que envía `P_CNCPTO_VLOR` nulo y liquidación rechaza con "El concepto de valor es obligatorio". Antes de DA-30 también fallaba, porque se enviaba la entrada vacía.
- **Corrección:** en `PRC_ARMAR_ENTRADA_LIQUIDACION`, cuando no hay concepto en curso, `G_ENTRADA_LIQUIDACION.P_CNCPTO_VLOR := P_CTX.CONCEPTO_BORRADO`. Es nulo fuera del borrado, y validar cuota no usa el concepto. Una línea en `sec_3`, en el `.pkb` y en la descripción de `design.json`.
- **Comprobación prevista:** ensayo del borrado con `p_confirmar N` y ROLLBACK, que debe dar 0, más registro 50/50, API 55/55 y `verify`. Después, el E3 real.
- **Anulación:** el ensayo con ROLLBACK de E4 ya da 0 ("El siniestro ha sido anulado"). No depende de D-12.
