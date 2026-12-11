# Candidatos para el caso de éxito controlado (DEV, 2026-12-02)

Cada fila dice qué reglas se aplicaron a la solicitud y por qué sirve o no para el alta. Todo se obtuvo con
lecturas, `PRC_CONSULTAR_SOLICITUD_API` con ROLLBACK, o el ensayo de alta (`p_confirmar N`, segunda sesión
que vigila y ROLLBACK). No quedó nada escrito.

## 1. Solicitudes ya ensayadas

| Solicitud | Suc. | Situación | Conceptos | Resultado del ensayo | Regla que lo detiene | Lectura |
|---|---|---|---|---|---|---|
| 11673381 | 2501 | Riesgo vigente (`RETIRADA = N`), estudiada | 01, 02 (estado de cuenta S) | 1022 | RN-NEW-90 | Con solicitud no retirada solo se admiten conceptos con estado de cuenta `R`. La carga automática trae 01/02 (`S`). Ver D-8. |
| 11178721 | 2501 | Retirada (riesgo de recibos), estudiada, 2 arrendatarios | RE01, RE02 (R) | 1111 | RN-256-A (`ORA-00001` en `DAR_PK`) | Defecto D-7: los mismos arrendatarios entran por recibos (R) y por aprobados (A). |

La causa de 11178721 se leyó en `CLIENT_INFO` de la sesión del ensayo: `PK_DUPLICADA: ORA-00001: unique constraint (ADMSISA.DA…`. Las PK que empiezan por `DA` en las tablas del alta son `DAR_PK` (`DDAS_ARRNDTRIOS`) y `DAU_PK`. La comprobación por conteos (sin mostrar identificaciones) confirmó `DAR_PK`:

| Solicitud | Filas recibos (R) | Filas aprobados (A) | Repetidos en la PK |
|---|---|---|---|
| 11178721 | 2 | 2 | 2 |
| 12244328 | 2 | 2 | 2 |
| 10515480 | 3 | 3 | 3 |

## 2. Defecto D-7 (propuesto, sin aplicar)

`PRC_ORQ_CONSULTAR_CABECERA` llama siempre a `PRC_CARGAR_ESTUDIO_SOLICITUD`. Ese procedimiento, si encuentra
estudio, marca `SIN_SEGURO = S` y `REQUIERE_DIRECCION = S` y agrega la advertencia 5012, aunque la
solicitud esté en riesgo vigente o en recibos.

En la forma hay dos usos distintos:

- `BUSCA_ESTUDIO` (pone `GLOBAL.DIRECCION = 'S'` y muestra "No esta en el Seguro, pero fue Estudiada") solo se
  llama cuando la solicitud **no** está en vigentes **ni** en recibos a la mora (`PR_BUSCAR_RSGOS_VGNTES`).
- `WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO)` solo completa póliza, clase y ramo desde `SLCTDES_ESTDIOS` cuando
  `SNA_NMRO_PLZA` está vacía. No toca `GLOBAL.DIRECCION`.

Consecuencia en el paquete: toda solicitud estudiada exige dirección y, en `PRC_CARGAR_ARRENDATARIOS_FUENTES`,
agrega los aprobados encima de los de vigentes o recibos. Si son las mismas personas, el alta falla con 1111.
Corrección propuesta: en la cabecera solo completar la póliza si está vacía (y advertir 5019 si no hay estudio);
marcar `ESTUDIADA`/`SIN_SEGURO`/`REQUIERE_DIRECCION` y 5012 solo en las ramas sin vigente ni recibos
(llamadas de las líneas ~4055 y ~4497). Requiere aprobación (DA nueva), como D-3/D-4/D-5.

## 3. Pregunta de negocio D-8 (RN-NEW-90)

La LOV `CGFK$VSN_CNCPTO_VLOR` tiene `Validate from List = Yes` y filtra por `TOOLBAR.RETIRADA`: con solicitud no
retirada solo lista conceptos `R`. El paquete aplica ese filtro también a los conceptos que carga solo. Hay que
confirmar con negocio si, para una solicitud con riesgo vigente, el canon (01) y la administración (02) se
pueden avisar. Si sí, el filtro de la LOV no debe aplicarse a la carga automática.

## 4. Candidatos nuevos (retiradas sin estudio, no afectadas por D-7)

Filtro: novedad de retiro 02 del amparo 01 en `RSGOS_RCBOS_NVDAD` entre 2026-10-01 y 2026-11-09, ramo 12,
compañía 40, póliza colectiva, sin `RSGOS_VGNTES`, sin aprobados repetidos y sin deudas previas. Consulta con
mora = hoy − 10 (2026-11-22), todas con código 0, 1 riesgo, 0 avisos, fecha de pago 2026-12-22.

| Solicitud | Suc. | Conceptos | Dirección requerida | Advertencias | Uso propuesto |
|---|---|---|---|---|---|
| **11648823** | 6811 | RE01, RE02 | N | 5019, 5001, 5011, 5018 | **Principal**: permite alta, borrar RE02 y anular |
| **7309894** | 0513 | RE01 | N | 5019, 5001, 5011, 5018 | Alta y anular |
| **10427617** | 7610 | RE01 | N | 5019, 5001, 5011, 5018 | Alta y anular |
| 6423443 | 6612 | RE01 | N | 5019, 5001, 5011, 5018 | Reserva |
| 5698498, 11209572, 6064741, 5427468, 7038205, 11830024 | 0513 | RE01 | N | igual | Reservas |
| 11726312 | 7610 | RE01 | N | igual | Reserva |

Descartadas por tener estudio (5012, dirección S, riesgo de D-7): 6584622, 5924713, 10075304, y las del primer
barrido (6661135, 10768113, 11178721, 12244328, 7643216, 7436475, 7857355, 10734025, 11019672, 11729471,
10515480, 11736810, 7332691).

Significado de las advertencias: 5001 solicitud retirada (RN-115), 5011 sin dirección de estudio (RN-NEW-53),
5012 estudiada y fuera del seguro (RN-NEW-65), 5018 sin permiso para desocupar (RN-068), 5019 no existe en
estudios (RN-NEW-25), 5003 contrato ya revisado (RN-NEW-18).

## 5. Estado de los ensayos de los candidatos nuevos

- 11648823: tras la caída de la VPN se confirmó que no quedó nada escrito (0 filas en `DDAS_VGNTES_ARRNDMNTOS` y
  `DDAS_ARRNDTRIOS`). El ensayo repetido dio 1305 RN-NEW-102, con `CLIENT_INFO` `VALIDAR_CUOTA: -6502 ORA-06502`.
- 7309894 y 10427617: el mismo resultado (1305, `ORA-06502`).
- 6423443: no se ensayó porque tiene el mismo perfil (RE01) y fallaría igual.
- Causa: defecto **D-10** (`PKG_LQDCN_SNSTROS.T_ENTRADA.P_CNCPTO_VLOR VARCHAR2(2)` no admite `RE01`). Detrás está
  **D-9** (las llamadas a liquidación envían una entrada vacía). Ver
  `../PROPUESTA_correcciones_exito_controlado_2026-12-02.md`.
- En todos los ensayos la segunda sesión no vio filas y el ROLLBACK devolvió el estado inicial.

Conclusión antes de las correcciones: ningún tipo de solicitud llegaba al final del alta.

## 6. Después de DA-25 y DA-30 (2026-12-02)

| Solicitud | Resultado | Lectura |
|---|---|---|
| **11648823** (6811) | **0, "Siniestro registrado"**, con ROLLBACK | Candidato del caso de éxito |
| 7309894 (0513) y 10427617 (7610) | 0, "Siniestro registrado", con ROLLBACK | Reservas válidas |
| 11178721 (2501, retirada y estudiada) | La consulta ya no pide dirección ni da 5012 | D-7 corregido. Sin ensayo de alta |
| 6341511 (2501, vigente y estudiada) | La consulta ya no pide dirección | Tiene riesgo vigente: es lo correcto |
| 969696963, 2342797101, 949494948 (estudiadas, nunca aseguradas) | Antes 1035 RN-116-A (**D-11**). Tras DA-31: consulta 0, sin conceptos, dirección S, 5012 | Sirven para un alta con conceptos digitados y dirección (RN-236). Caso `TC-HALLAZGO-D11` |

Los primeros ensayos exitosos de 11648823, 7309894 y 10427617 marcaron "algo se confirmó". La causa era una bitácora autónoma (`CO532_AUD_DIST`), no el alta. Ver la sección 11 del plan.

Comandos para retomar:

```
python -X utf8 tools/trazar_exito_controlado.py base   --solicitud 11648823 --sucursal 6811
python -X utf8 tools/trazar_exito_controlado.py ensayo --solicitud 11648823 --sucursal 6811 --confirmar-ensayo
python -X utf8 tools/trazar_exito_controlado.py ensayo --solicitud 7309894  --sucursal 513  --confirmar-ensayo
python -X utf8 tools/trazar_exito_controlado.py ensayo --solicitud 10427617 --sucursal 7610 --confirmar-ensayo
```
