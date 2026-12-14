# Propuesta de corrección: D-16 y D-17 (pruebas del grupo C, 2026-12-11)

Borrador para la persona aprobadora. No se cambió el paquete: viene de un diseño con Gate 2 y la corrección necesita una decisión `DA-xx` (receta en la skill `factory-rule-tests`, sección "Aplicar una corrección aprobada").

Los dos defectos salieron al probar rechazos del registro con la segunda barrera (concepto `ZZ`). En ambos casos el resultado es 1022 (la barrera) en vez del código de la regla: la regla no se evalúa. La vigilancia de escritura dio 0 filas en todas las corridas.

## D-16: RN-146 (fecha de aviso distinta, 1017) nunca se evalúa

- **Dónde:** `PRC_VALIDAR_COHERENCIA_FECHAS` (`.pkb` línea 3220) compara `P_CTX.SNA_FCHA_AVSO` con `P_ENTRADA.P_FCHA_AVISO`, solo si el primero no es nulo.
- **Por qué no corre:** en la modificación, `PRC_ORQ_VALIDAR_MODIFICACION` llama primero a `PRC_ORQ_VALIDAR_CABECERA_ALTA` (que incluye la coherencia de fechas) y después a `PRC_CARGAR_AVISO_EXISTENTE`, que es quien carga `SNA_FCHA_AVSO` (líneas 883 a 887). En el alta el aviso es nuevo y el campo siempre es nulo. Resultado: la condición nunca se cumple.
- **Evidencia:** `TC-HALLAZGO-D16`. Modificación del siniestro 2026101484 (aviso del 2026-11-25) con fecha de aviso digitada hoy: devuelve 1022 (barrera) en vez de 1017. La traza (`tools/trazar_caso.py TC-HALLAZGO-D16`) muestra la rama `IF P_CTX.POLIZA_SIMON IS NULL` de `PRC_VALIDAR_COHERENCIA_FECHAS`: salió por la segunda condición sin evaluar RN-146.
- **Corrección propuesta:** en `PRC_ORQ_VALIDAR_MODIFICACION`, evaluar RN-146 después de `PRC_CARGAR_AVISO_EXISTENTE` (por ejemplo, separar la comprobación de RN-146 en un procedimiento propio y llamarlo ahí), o leer la fecha de aviso del siniestro dentro de la coherencia cuando hay `P_NMRO_SNSTRO`.
- **Pregunta para negocio:** en la forma, RN-146 se dispara al validar la fecha de aviso con el aviso ya cargado en pantalla. Confirmar que debe rechazar en la modificación y que en el alta no aplica.
- **Regresión:** `TC-HALLAZGO-D16` debe pasar a 1017; `TC-RN-121-1` y los demás casos de modificación con fecha de aviso 2026-11-25 deben seguir igual.

## D-17: RN-NEW-52 (póliza o ramo no modificables, 1039) nunca rechaza

- **Dónde:** `PRC_ORQ_VALIDAR_MODIFICACION` (línea 7964) rechaza si `P_CTX.NMRO_PLZA <> P_CTX.SNA_NMRO_PLZA` o `P_CTX.RAM_CDGO <> P_CTX.SNA_RAM_CDGO`.
- **Por qué no corre:** justo antes, `PRC_CARGAR_AVISO_EXISTENTE` asigna `P_CTX.NMRO_PLZA := P_CTX.SNA_NMRO_PLZA` (línea 899), `P_CTX.CLSE_PLZA := P_CTX.SNA_CLSE_PLZA` y `P_CTX.RAM_CDGO := P_ENTRADA.P_RAM_CDGO`, y también `SNA_RAM_CDGO := P_ENTRADA.P_RAM_CDGO`. Los dos lados de la comparación son siempre iguales.
- **Evidencia:** `TC-HALLAZGO-D17`. Siniestro 2026064734 en la póliza 12606 de la solicitud 11822886, cuyo riesgo vigente está en la póliza 12267: devuelve 1022 (barrera) en vez de 1039.
- **Corrección propuesta:** guardar la póliza y el ramo resueltos por la cabecera antes de `PRC_CARGAR_AVISO_EXISTENTE` (o comparar contra `P_ENTRADA.P_RAM_CDGO` y la póliza del riesgo vigente) y hacer la comparación con esos valores.
- **Pregunta para negocio:** qué valor representa "la póliza que el usuario quiere poner": en la forma el campo es editable en pantalla; en la API no hay un parámetro de póliza. Puede que la regla, adaptada a la API, solo deba aplicar al ramo (`P_RAM_CDGO` distinto del ramo del aviso), que hoy da 1201 porque el aviso se busca por ramo. Si es así, la regla se puede descartar del paquete con su motivo.
- **Regresión:** `TC-HALLAZGO-D17` debe dar 1039 o, si se descarta la regla, retirarse del escenario.

## Otros resultados del lote (no son defectos)

| Caso | Resultado | Motivo |
|---|---|---|
| TC-RN-172-1 | Sin caso | En el ramo 12, todo concepto de tipo S sin recuperación mensual base (`VPR_VLOR_BSE` nulo) tiene `VPR_VLOR_BASE` igual a su código (CH01, CHB1), y `PRC_VALIDAR_CONCEPTO_PRODUCTO` los rechaza antes con RN-NEW-90. Para los amparos 04 y 05 no hay conceptos así. RN-172 no se alcanza con los datos de DEV |
| TC-RN-NEW-36-1 | Sin caso | Las liquidaciones pagadas que solo tienen origen V, A o R (las que RN-027-A no cuenta) cubren un solo día con hora (2026-10-14 08:18:38). Una mora sin hora no cae en `BETWEEN desde AND hasta`. No hay liquidaciones de más de un día con ese origen |
| TC-RN-123-1 | Sin caso | Ninguna solicitud tiene dos avisos vigentes con la misma mora en los últimos 170 días |
| TC-RN-078-A-1 | Sin caso | `PRC_VALIDAR_DESFASE_MANUAL` corre después del ciclo de conceptos: la barrera ZZ cortaría antes, y sin barrera el caso llegaría a escribir |
| TC-RN-024-1 | Corregido | El dato envejeció (mora `HOY-10` ya no era anterior al ingreso 2026-12-01); se fijó la mora en 2026-11-15 |

## D-18: RN-NEW-34 (recuperación en cero, 1026) nunca se evalúa

Confirmado con `tools/trazar_caso.py` el 2026-12-11 (ROLLBACK, sin escrituras).

- **Qué pasa:** en el alta, `PRC_VERIFICAR_MISMA_MORA` corre dentro de `PRC_ORQ_VALIDAR_FECHAS_ALTA`, antes de que se carguen los conceptos. Su primer `IF` (`NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)`) es verdadero y la rutina sale sin evaluar RN-NEW-33 ni RN-NEW-34. La traza muestra esa rama y `DESPUES PRC_VERIFICAR_MISMA_MORA codigo=0`.
- **Efecto:** un concepto de recuperación (estado de cuenta distinto de `S`, por ejemplo `RCC`) con valor avisado en cero no se rechaza con 1026. La forma sí lo rechaza.
- **Caso:** `TC-HALLAZGO-D18` (solicitud base, concepto `RCC` con valor avisado 0 y barrera `ZZ`). Con la solicitud base la traza muestra que `RCC` pasa con código 0 y el caso termina en 1022 (barrera), no en 1026. Un primer intento con otra solicitud terminó en 1101 por doble reporte; el hallazgo no depende de ese dato.
- **Pendiente de la persona aprobadora:** decidir si el paquete debe evaluar RN-NEW-33/34 después de cargar los conceptos (mismo patrón que D-16 y D-17). El agente no modifica el paquete sin esa decisión.
- **Prueba:** `TC-HALLAZGO-D18`, esperado 1026, queda en FALLA hasta que se corrija.

### Alcance de D-18 y otros resultados del lote 4

- `PRC_VERIFICAR_MISMA_MORA` contiene también RN-NEW-33 (aviso 5007, misma mora). Esa regla tampoco se evalúa, por el mismo motivo. `TC-RN-NEW-33-1` queda bloqueado por D-18.
- **RN-NEW-03 (aviso 5010) es inalcanzable.** El aviso solo se emite con `MODO` nulo, que ocurre en la consulta, pero `PRC_VALIDAR_CAUSA` corre solo en el registro, donde `MODO` siempre es A, D o M. En el alta una causa inexistente rechaza con 1032 (RN-262-B, ya cubierto por `TC-RN-262-B-1`). Hay que decidir si se ajusta la regla o se retira el aviso.
- **Observación sobre avisos del registro:** `PRC_REGISTRAR_SINIESTRO` copia las advertencias a la salida solo cuando el código es 0 (`P_SALIDA.ADVERTENCIAS := V_CTX.ADVERTENCIAS`). Un registro rechazado no devuelve avisos, aunque la traza muestre que se emitieron. En la forma original el aviso se ve igual en pantalla. Por eso los casos de aviso 5008, 5014, 5015, 5016 y 5020 no se pueden comprobar con la barrera ZZ. Se verificó por traza que RN-086 emite el aviso 5014 (solicitud retirada 640538, canon en 3 periodos, mora de hace 10 días). Queda para decidir si el rechazo debe devolver también las advertencias acumuladas.

## D-19 (candidato): RN-268 / RN-NEW-38, el cambio de fecha de mora falla con ORA-02292

Ensayo con ROLLBACK el 2026-12-11 (`EXITO_CONTROLADO/LOTE_ALTAS/lote_avisos_mora_2026-12-11.json`, informe `INFORME_LOTE_20261211T093540.md`) y traza con `tools/trazar_ensayo_api.py`.

- **Qué pasa:** modificar el siniestro 2026101484 (solicitud 6341511) con una mora distinta emite el aviso 5008 y luego `PRC_ACTUALIZAR_DEUDA_MORA` ejecuta `UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_FCHA_MRA = ...`. La base responde `ORA-02292: integrity constraint (ADMSISA.SNA_DVA_FK) violated - child record found` y el resultado es 9999. Se repitió con dos fechas de mora distintas (2026-10-02 y 2026-09-30).
- **Por qué importa:** toda modificación parte de un siniestro existente, y ese siniestro ya tiene un aviso hijo de la deuda. Si la restricción no es diferible ni en cascada, cambiar la mora nunca termina bien con el paquete tal como está.
- **Falta confirmar** (la conexión a DEV se cayó antes de poder consultar): si `SNA_DVA_FK` es diferible o tiene regla de actualización; y cómo lo resuelve la forma (POST-UPDATE del bloque DVA, línea 2066 del `.fmt`, que solo muestra el aviso 'VA A ACTUALIZAR LA FECHA DE MORA'; en la forma el cambio exige `GLOBAL.CAMBIO_FECHA` y pasa por el flujo de cambio de fecha del aviso).
- **Pendiente de la persona aprobadora:** decidir si el paquete debe actualizar también las columnas del aviso que referencian la mora, o rechazar el cambio de mora con un mensaje de negocio. El agente no modifica el paquete sin esa decisión.
- **Comprobado en el mismo lote:** el aviso 5014 (RN-086) aparece en 3 de 3 altas retiradas con el canon en 3 periodos; el 5020 (RN-155-A) sale en toda alta retirada exitosa. 5015 (cliente restringido) y 5016 (objetado por límite) no se intentaron: necesitan un arrendatario restringido o un límite de cobertura vencido.

### D-19 confirmado en la base (2026-12-11, 10:2x)

`SNA_DVA_FK` está en `AVSOS_SNSTROS` (columnas `SNA_NMRO_ITEM, SNA_FCHA_SNSTRO`), es `NOT DEFERRABLE`, `IMMEDIATE` y con regla de borrado `NO ACTION`. Ningún `UPDATE` de `DDAS_VGNTES_ARRNDMNTOS.DVA_FCHA_MRA` puede pasar mientras el aviso hijo conserve la mora anterior. La corrección tiene que mover también el aviso (o rechazar el cambio de mora con un mensaje de negocio): decisión de la persona aprobadora.

## D-20: RN-NEW-94, una modificación de valores nunca encuentra el concepto (1022)

Ensayo con ROLLBACK el 2026-12-11 sobre el siniestro 2026101506 (solicitud 5853004, concepto 01) y traza con `tools/trazar_ensayo_api.py` (`EXITO_CONTROLADO/LOTE_COMMIT_2026-12-11/traza_modificar_2026101506.txt`).

- **Qué pasa:** la modificación pasa todas las validaciones; `PRC_ORQ_PERSISTIR_CONCEPTOS` reconoce el concepto como existente (`EXISTE = 'S'`) y llama a `PRC_ACTUALIZAR_CONCEPTO_VALOR`, cuyo `UPDATE VLRES_SNSTROS ... WHERE VSN_CDGO_AMPRO = P_CTX.AMS_CDGO_AMPRO` no encuentra filas y rechaza con 1022 "El concepto no existe en el siniestro".
- **Por qué:** en el modo M sin cambio de mora nadie asigna `P_CTX.AMS_CDGO_AMPRO`. Lo asignan `PRC_VALIDAR_ENTRADA_BORRADO` (línea 1879, solo borrado), `PRC_VALIDAR_AMPARO_ENTRADA` (alta, cambio de mora y adicional) y las rutinas de carga de periodos (alta). `PRC_VALIDAR_ENTRADA_REGISTRO` (líneas 1812 a 1816) copia siniestro y ramo de la entrada, pero no el amparo, aunque venga `p_cdgo_ampro = 01`. Con el amparo nulo, la igualdad del `WHERE` nunca es verdadera.
- **Efecto:** ninguna modificación de valores de un concepto existente termina bien. Se probó con y sin `p_cdgo_ampro`.
- **Corrección posible (para la persona aprobadora):** en `PRC_VALIDAR_ENTRADA_REGISTRO`, para el modo distinto de A, asignar `P_CTX.AMS_CDGO_AMPRO := NVL(P_ENTRADA.P_CDGO_AMPRO, <amparo del aviso>)`, o tomar el amparo de `AMPROS_SNSTROS` al cargar el aviso existente. Antes de decidir, comparar con la forma (bloque VSN, el amparo viene del registro AMS en pantalla).
- **Prueba propuesta:** `TC-HALLAZGO-D20` (modificación del valor del concepto 01 del siniestro 2026101506, esperado 0). No se agrega al escenario porque `ejecutar_pruebas` solo admite operaciones que escriben con esperado de rechazo; queda como ensayo del éxito controlado.

## Estado tras DA-36 (2026-12-11, 11:40)

Aprobado por `jidiaz` y aplicado (DA-36 en `decisiones_aprobador.md`, receta completa: respaldo `respaldos_bd/20261211_antes_DA-36/`, reemplazos, caché, Gate 2, reensamblado con el mismo hash, traza, compilación con `--reemplazar`, cuerpo VALID 2026-12-11 11:40:33).

| Defecto | Estado | Evidencia |
|---|---|---|
| D-16 (RN-146) | **Corregido** | `TC-HALLAZGO-D16` y `TC-RN-146-1` dan 1017 |
| D-18 (RN-NEW-34, RN-NEW-33) | **Corregido** | `TC-HALLAZGO-D18` y `TC-RN-NEW-34-1` dan 1026. RN-NEW-33 (5007) sigue sin poder darse en el alta: RN-012 rechaza antes una mora con aviso |
| D-20 (RN-NEW-94) | **Corregido** | La modificación del RE01 del siniestro 2026101507 termina en 0 (ensayo con ROLLBACK) |
| D-17 (RN-NEW-52) | **Pendiente de decisión** | Dos opciones: comparar contra la póliza del riesgo vigente guardada antes de cargar el aviso, o descartar la regla en la API (no hay parámetro de póliza). `TC-HALLAZGO-D17` sigue en FALLA |
| D-19 (RN-268, RN-NEW-38) | **Pendiente de decisión** | `SNA_DVA_FK` no es diferible. Dos opciones: mover también el aviso y sus hijos a la mora nueva, o rechazar el cambio de mora con un mensaje de negocio |

Suite: 91 casos, 90 OK y 1 FALLA (`TC-HALLAZGO-D17`). Vigilancia de escritura en 0. `verify` sin la traza: los mismos 5 hallazgos de la línea base; línea base tomada de nuevo.

## D-21: el cambio de un canon digitado sin periodos rechaza con 1305 (RN-NEW-91)

Destapado por DA-36 al ensayar la modificación del siniestro 2026101506 (canon 01 digitado sin periodos, registrado sin liquidación por DA-35). Traza: `EXITO_CONTROLADO/LOTE_COMMIT_2026-12-11/traza_modificar_2026101506_DA36.txt`.

- **Qué pasa:** la modificación ya actualiza el concepto (D-20 corregido), pero `PRC_INVOCAR_LIQUIDACION_CAMBIO` envía el canon a `PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION`, que responde 1001 "Debe informar al menos un periodo completo"; el paquete rechaza con 1305 y `CLIENT_INFO` queda en `LIQ_CAMBIO: rechazo 1001`.
- **Por qué:** DA-35 aplicó la regla de la forma (solo se liquida un periodo con fecha desde y valor positivo) en `PRC_INVOCAR_LIQUIDACION_ALTA`, pero no en `PRC_INVOCAR_LIQUIDACION_CAMBIO`.
- **Corrección propuesta:** la misma condición de DA-35 en `PRC_INVOCAR_LIQUIDACION_CAMBIO`: sin un periodo con fecha desde y valor positivo, no se envía a liquidación y la modificación sigue (traza en `CLIENT_INFO`).
- **Alcance:** solo los conceptos 01 y 02 digitados sin periodos. La modificación de recuperaciones (RE01) ya funciona. Necesita una decisión `DA-37` de la persona aprobadora.

## Estado tras DA-37 (2026-12-14, 12:27)

Aprobado por `jidiaz` ("apruebo D-22, D-17, D-19 y D-21 con usuario jidiaz") y aplicado con la receta completa. Cuerpo `VALID` a las 12:27:39. Donde había dos opciones se tomó la que replica la forma.

| Defecto | Estado | Evidencia |
|---|---|---|
| D-17 (RN-NEW-52) | **Resuelto**: se quitó la comparación muerta. En la forma la póliza y el ramo son `Update Allowed = No` y el `UPDATE` del paquete no los incluye | `TC-HALLAZGO-D17` llega a la barrera ZZ (1022) |
| D-19 (RN-NEW-38, RN-268) | **Resuelto**: el cambio de mora de un siniestro registrado rechaza con 1039 | `TC-HALLAZGO-D19` da 1039 |
| D-21 (RN-NEW-91) | **Corregido**: condición de DA-35 en el cambio de liquidación | Modificación del 2026101506 con ROLLBACK: 0 y acumulados de 3.000.000 a 3.300.000 |

D-22 se resolvió en el mismo DA (ver `PROPUESTA_D22_consulta_siniestro_existente_2026-12-14.md`). Suite: 96 casos, 96 OK. Detalle en `EXITO_CONTROLADO/LOTE_COMMIT_2026-12-14/RESULTADO_DA37_2026-12-14.md`.
