# Plan: referencia histórica y solicitudes de prueba para los casos de cálculo (`PKG_RGSTRO_SNSTROS`)

Corte: 2026-12-14. Estado: **pasos A1 a A3 hechos y herramienta construida**; la comparación espera solicitudes de prueba (ver [Resultados del 2026-12-14](#resultados-del-2026-12-14)).

Objetivo: dar un resultado esperado independiente a los casos de cálculo que hoy están en plantilla, sin reimplementar las reglas. Hay dos fuentes de referencia, y las dos salen de la forma original:

1. **Avisos históricos** que la forma registró en DEV.
2. **Casos nuevos** en los que la forma y el paquete procesan la misma solicitud con los mismos datos.

## 1. Qué casos entran

`motivos_no_ejecutables.json` marca 64 casos como "cálculo". La regla de `tools/clasificar_no_ejecutables.py` los marca así por la operación, no por su contenido, y por eso la categoría mezcla casos que no son de cálculo. La agrupación de abajo es de este plan y conviene revisarla caso por caso.

| Familia | Casos | Reglas | Campos de salida que se comparan | Dónde guarda la forma el valor |
|---|---|---|---|---|
| 1. Periodos y fuente de carga (vigente, recibos, retiro, mixto, mora anterior a la vigencia) | 19 | RN-087, 111, 112, 113-A/B, 114, 117-A/B, 127, NEW-63, 64, 72 a 78, 80 | `PERIODOS`, `CONCEPTOS(i).PRDOS`, `ORIGEN`, `FCHA_MRA` | `VLRES_SNSTROS.VSN_PRDOS`, `LQDCNES_DTLLE` (filas por periodo), `AMPROS_SNSTROS.AMS_FCHA_MRA` |
| 2. Fechas de periodo y de cobro | 6 | RN-119, 120-A, 126-A, 131, 133, NEW-24 | `FCHA_DSDE1/HSTA1/DIAS1`, `FCHA_DSDE2/HSTA2`, `FCHA_MRA` | `VSN_FCHA_DSDE/HSTA`, `LQT_FCHA_DSDE/HSTA`, `LQT_NMRO_DIAS` |
| 3. Valores mensuales, promedio y acumulados | 8 | RN-120-B, 126-B, NEW-09, 10, 69, 70, 71, 79 | `VLOR_AVSDO`, `VLOR_CNSTTDO`, `*_MENSUAL`, `SUM_VLOR_*` | `VSN_VLOR_AVSDO/CNSTTDO` (mensual = valor / `VSN_PRDOS`, salvo recuperación), `SNA_VLOR_*`, `AMS_VLOR_*` |
| 4. Recortes (máximo 2 periodos, fraccionado) | 7 | RN-128-A a E, NEW-83, 129 | `PERIODOS`, `PRDOS`, `VLOR_*` | Igual que 1 y 3 |
| 5. Desfases | 2 | RN-128-F, 130 | Se refleja en `VLOR_AVSDO/CNSTTDO` | `DDAS_VGNTES_ARRNDMNTOS.DVA_DIAS_DSFSE`, `DVA_VLOR_DSFSE` |
| 6. Conceptos sugeridos y amparo | 2 | RN-NEW-67, 68 | `CNCPTO_VLOR`, `CDGO_AMPRO` | `VSN_CNCPTO_VLOR`, `AMS_CDGO_AMPRO`, `AMS_CDGO_CAUSA` |
| 7 y 8. Arrendatario, póliza, cabecera | 6 | RN-020-A/B, 027-B, NEW-05, 27, 28 | Cabecera | Ya los cubre el estilo de `tools/armar_comportamiento_consulta.py` (esperado desde un SELECT) |
| 9. No son cálculo | 14 | RN-NEW-11, 12, 26, 31, 32, 66, 88, 062, RN-075-A/B/C, 082, 110, 053 | Banderas, significados, seguridad | No aplica: se reclasifican |

Entran a la referencia las familias 1 a 6, es decir 44 casos. Las familias 7 y 8 se arman con SELECT, y la 9 se reclasifica en `tools/clasificar_no_ejecutables.py`, lo que es cambio de código de la fábrica.

## 2. Límites que condicionan el método

- **Fecha del sistema.** La consulta usa `SYSDATE` sin un parámetro que la fije:
  - rechaza moras de más de 180 días (`C_DIAS_MORA_MAXIMOS`, RN-022 a 024);
  - decide el recorte con el día 15 y el periodo del mes actual (rutinas de recorte, RN-128, 129, 131 y 132).

  Por eso un aviso histórico solo es comparable si su mora tiene menos de 180 días. En los recortes (familia 4), además, tiene que haberse registrado en el mismo periodo de corte que hoy.
- **Lo que guardó la forma no es exactamente lo que calculó.** El analista puede editar conceptos, valores y mora antes de grabar. Una diferencia no es defecto hasta descartar que fue una edición. El precedente lo muestra: la mora propuesta coincidió con la registrada en 84 de 160 avisos.
- **Un aviso ya registrado cambia la solicitud.** Al consultar otra vez una solicitud que ya tiene un aviso, la consulta encuentra ese aviso (RN-NEW-13 suma sus valores) y puede rechazar por mora repetida. Hay que comprobar con un caso si recalcula o carga lo guardado. Si carga lo guardado, la comparación es circular y para esa familia solo sirve el método B.
- **La consulta no es de solo lectura.** `PRC_CONSULTAR_SOLICITUD` no corre en `READ ONLY` porque `PK_TERCEROS.F_NOMBRES` llega por DB link a una rutina que escribe. Las llamadas se hacen como en `ejecutar_pruebas`: ROLLBACK por caso y vigilancia desde otra sesión.

## 3. Precedente: comparación del 2026-12-01

`tools/consistencia_consulta_rgstro.py` reprodujo en SQL los pasos de la consulta (sin llamar al paquete) sobre 160 avisos reales del ramo 12 registrados desde el 2026-11-01. El resultado está en `validacion_consistencia_2026-12-01/consistencia_consulta.json`:

| Comparación | Coinciden | No coinciden |
|---|---|---|
| Póliza resuelta igual a la del aviso | 160 | 0 |
| Fecha de pago igual a la registrada | 160 | 0 |
| Periodos con `ROUND` (como el paquete) | 144 | 16 |
| Periodos con `TRUNC` | 151 | 9 |
| Canon del riesgo vigente igual al mensual registrado | 151 | 8 (1 nulo) |
| Mora propuesta igual a la registrada | 84 | 76 |

**Para revisar primero.** El redondeo de periodos coincide con la forma en menos avisos que el truncamiento (144 contra 151). `PRC_CARGAR_PERIODO_CONTABLE` usa `ROUND(días / C_DIAS_MES_COMERCIAL)`. Hay que ver los 7 avisos en que `TRUNC` acierta y `ROUND` no, y compararlos con el código de la forma. Si la forma trunca, es un defecto candidato de la familia 1.

## 4. Método A: avisos históricos (solo lectura más consulta con ROLLBACK)

### A1. Población (SELECT, MCP `oracle-sai` o cualquier cliente de solo lectura)

Avisos del ramo 12 de los últimos meses, separados por usuario de prueba:

```sql
SELECT TO_CHAR(TRUNC(a.SNA_FCHA_AVSO,'MM'),'YYYY-MM') mes, COUNT(*) avisos,
       COUNT(DISTINCT m.AMS_USRIO) usuarios,
       SUM(CASE WHEN m.AMS_USRIO IN ('QA_EXITO_CTRL','UTPLSQL','ADMSISA') THEN 1 ELSE 0 END) de_prueba
  FROM AVSOS_SNSTROS a
  JOIN AMPROS_SNSTROS m ON m.AMS_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO AND m.AMS_RAM_CDGO = a.SNA_RAM_CDGO
                       AND m.AMS_CDGO_AMPRO = '01'
 WHERE a.SNA_RAM_CDGO = '12' AND a.SNA_FCHA_AVSO >= DATE '2026-06-01'
 GROUP BY TRUNC(a.SNA_FCHA_AVSO,'MM') ORDER BY 1;
```

El usuario va en `AMPROS_SNSTROS.AMS_USRIO`, no en `SNA_USRIO`, porque la distribución de cobranza sobrescribe `SNA_USRIO` con `ADMSISA` después del alta (`EXITO_CONTROLADO/REFERENCIA_ALTA_2026101488.md`).

### A2. Avisos de referencia por familia

Por cada aviso de la forma con mora de menos de 180 días, sin anular, se calculan los rasgos que definen la familia:

```sql
SELECT a.SNA_NMRO_SNSTRO, a.SNA_NMRO_ITEM solicitud, a.SNA_FCHA_SNSTRO mora, a.SNA_FCHA_AVSO aviso,
       p.POL_TPOPLZA tipo_poliza,
       (SELECT COUNT(*) FROM RSGOS_VGNTES r WHERE r.RVI_NMRO_ITEM = a.SNA_NMRO_ITEM) riesgo_vigente,
       (SELECT COUNT(*) FROM VLRES_SNSTROS v WHERE v.VSN_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO
           AND v.VSN_RAM_CDGO = a.SNA_RAM_CDGO) conceptos,
       (SELECT MAX(v.VSN_PRDOS) FROM VLRES_SNSTROS v WHERE v.VSN_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO
           AND v.VSN_RAM_CDGO = a.SNA_RAM_CDGO) max_periodos,
       (SELECT COUNT(*) FROM VLRES_SNSTROS v WHERE v.VSN_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO
           AND v.VSN_RAM_CDGO = a.SNA_RAM_CDGO AND v.VSN_CNCPTO_VLOR IN ('01','02')) canon_cuota,
       (SELECT COUNT(*) FROM LQDCNES_DTLLE l WHERE l.LQT_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO
           AND l.LQT_RAM_CDGO = a.SNA_RAM_CDGO) filas_liquidacion,
       (SELECT MAX(d.DVA_DIAS_DSFSE) FROM DDAS_VGNTES_ARRNDMNTOS d WHERE d.DVA_NMRO_SLCTUD = a.SNA_NMRO_ITEM
           AND d.DVA_FCHA_MRA = a.SNA_FCHA_SNSTRO) dias_desfase
  FROM AVSOS_SNSTROS a
  JOIN AMPROS_SNSTROS m ON m.AMS_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO AND m.AMS_RAM_CDGO = a.SNA_RAM_CDGO
                       AND m.AMS_CDGO_AMPRO = '01'
  JOIN PLZAS p ON p.POL_NMRO_PLZA = a.SNA_NMRO_PLZA AND p.POL_CDGO_CLSE = a.SNA_CLSE_PLZA
              AND p.POL_RAM_CDGO = a.SNA_RAM_CDGO
 WHERE a.SNA_RAM_CDGO = '12' AND a.SNA_ESTDO_SNSTRO <> '06'
   AND a.SNA_FCHA_SNSTRO >= TRUNC(SYSDATE) - 170
   AND m.AMS_USRIO NOT IN ('QA_EXITO_CTRL','UTPLSQL','ADMSISA')
   AND ROWNUM <= 500;
```

Cómo se asigna cada aviso a su familia:

| Familia | Condición |
|---|---|
| 1 | `riesgo_vigente` mayor que 0 (vigente) o 0 (retirada, por recibos); mora anterior al ingreso del riesgo |
| 2 y 3 | `canon_cuota` mayor que 0 y `filas_liquidacion` mayor que 0 |
| 4 | `max_periodos` mayor que 2, o póliza fraccionada. Falta ubicar la columna de fraccionamiento |
| 5 | `dias_desfase` mayor que 0 |
| 6 | Cualquiera: el concepto y el amparo guardados |

Meta: de 5 a 10 avisos por familia.

### A3. Comprobar si la consulta recalcula (un solo caso, ROLLBACK)

Se consulta un aviso de referencia con su solicitud, su mora y su fecha de aviso (`tools/probar_consulta_rgstro.py SOLICITUD:SUCURSAL:COMPANIA:AAAA-MM-DD`). Hay dos resultados posibles:

- Si la consulta devuelve los valores guardados del aviso o rechaza por mora repetida, el método A no sirve para esa solicitud. Se pasa al método B.
- Si recalcula, se sigue con A4.

### A4. Comparación

Es una herramienta nueva (`tools/referencia_historica.py`) que hay que construir. Hace esto:

1. Por cada aviso de referencia llama a `PRC_CONSULTAR_SOLICITUD` con ROLLBACK, como `barrer_consulta.py`, y vigila desde otra sesión.
2. Compara los campos de la tabla de la sección 1 con lo guardado.
3. Clasifica cada diferencia: defecto del paquete, edición del analista, cambio de datos posterior o límite de `SYSDATE`.

Escribe `referencia_historica.json` y un resumen. Las diferencias que sean defecto van a un `PROPUESTA_*` con la causa, como las D-xx anteriores.

## 5. Método B: la forma y el paquete sobre la misma solicitud

Sirve para las familias que el histórico no cubre: los recortes por `SYSDATE` y la mora repetida. También para tener casos nuevos controlados. No hace falta crear solicitudes, porque se usan solicitudes reales de DEV sin aviso para esa mora, que el barrido ya identifica.

1. **Elegir** una solicitud por familia con `tools/barrer_consulta.py` y los grupos existentes: vigente, retirada, mora anterior a la vigencia, fraccionado y desfase.
2. **Predicción del paquete:** ensayo de alta con ROLLBACK y segunda sesión (skill `factory-exito-controlado`, `trazar_exito_controlado.py`). Se guardan las filas que escribiría por tabla.
3. **Registro con la forma:** la persona registra el siniestro de esa solicitud con la forma `IRGSTROSNSTROS` en DEV, con la misma mora, fecha de aviso y conceptos, **sin editar los valores propuestos**. Así la forma deja escrita la referencia.
4. **Comparar** tabla por tabla (`AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`, `LQDCNES*`, `VLRES_LQDCION`, `DDAS_VGNTES_ARRNDMNTOS`, `VLRES_DDAS`) con `campana.py verificar` o con el mismo SELECT del paso 2.
5. **Limpieza:** el siniestro que crea la forma es real. Se anula por el flujo normal o lo decide la persona. Las filas autónomas de `CO532_AUD_DIST` que deje el ensayo van al borrador de limpieza del DBA.

Ventajas del método B:
- la referencia la produce la forma original;
- el día de corte es el mismo para los dos;
- no hay ediciones del analista;
- no se crean solicitudes.

Su costo es que una persona con acceso a la forma en DEV registre de 5 a 10 siniestros.

**Si una familia no existe en los datos de DEV**, por ejemplo una póliza fraccionada con desfase, recién ahí se piden solicitudes nuevas. La fábrica no escribe en tablas existentes: se prepara un `BORRADOR_solicitudes_prueba_<fecha>.sql` con comprobación previa, INSERT acotado, comprobación posterior y reversa, como las semillas del 2026-12-11, y lo ejecuta el DBA.

## 6. Orden de trabajo

| # | Paso | Quién | Necesita |
|---|---|---|---|
| 1 | A1 y A2: población y avisos de referencia por familia | Agente (SELECT) | VPN |
| 2 | Revisar los 7 avisos `ROUND` contra `TRUNC` del precedente y el código de la forma | Agente | VPN |
| 3 | A3: un caso para saber si la consulta recalcula | Agente (ROLLBACK) | VPN |
| 4 | Construir `tools/referencia_historica.py` con pruebas y correrlo (si A3 recalcula) | Agente | Aprobación para crear la herramienta |
| 5 | Elegir solicitudes del método B y correr el ensayo de predicción | Agente (ROLLBACK) | VPN |
| 6 | Registrar con la forma en DEV | Persona | Acceso a la forma |
| 7 | Comparar y clasificar diferencias; pasar los casos a "Ejecutado" en la guía QA | Agente | — |
| 8 | Reclasificar la familia 9 en `clasificar_no_ejecutables.py` | Agente | — |

Criterio de salida:
- cada uno de los 44 casos de las familias 1 a 6 tiene un resultado de referencia (histórico o método B) y su comparación;
- cada diferencia queda clasificada;
- los defectos quedan como D-xx con su propuesta.

## Resultados del 2026-12-14

### A1. Población

DEV tiene entre 8.900 y 9.900 avisos del ramo 12 por mes de junio a octubre de 2026 registrados por la forma, con 858 a 965 usuarios distintos, 5.181 en noviembre y 22 en diciembre (13 de usuarios de prueba). Todo indica una copia de producción refrescada a mediados o finales de noviembre: la referencia se toma de noviembre.

### A2. Avisos por familia

Con mora de menos de 170 días, aviso de noviembre, sin anular y de usuarios reales: unos 5.200 avisos. Vigentes 4.900 (4.105 de 2 periodos con liquidación), retiradas 29, con desfase unos 260, con más de 2 periodos 7 (todos con desfase, por eso caen en esa familia) y pólizas individuales 10.

### Revisión de `ROUND` contra `TRUNC`

**Descartado como defecto.** En la forma, `TRAER_PERIODOS` (`IRGSTROSNSTROS_CLEAN.fmt`, línea 12855) asigna `DIAS/30` a una variable `NUMBER(4)`, y Oracle redondea al asignar a un `NUMBER` sin decimales. El `ROUND` del paquete (`PRC_CARGAR_PERIODO_CONTABLE`) hace lo mismo. La diferencia del precedente (144 contra 151) viene de pasos posteriores (recortes, ediciones), no de este cálculo. La forma tiene además una rama que da 1 periodo si el resultado es 0 (`MORA < AVISO AND (MORA - AVISO) >= 5`) que nunca se cumple: con mora anterior al aviso la resta es negativa. El paquete no la implementa y no hace falta.

### A3. La consulta no recalcula un aviso existente

La consulta del aviso 2026101482 (solicitud 10825099, mora 2026-09-01, aviso 2026-11-17) devolvió **1102** "ya existe siniestro con la solicitud y mora". El rechazo sale de `PRC_VALIDAR_SOLICITUD` (RN-012) y `PRC_VALIDAR_MORA_UNICA` (RN-025): cuentan **cualquier** aviso de la solicitud con esa mora, incluso anulado. Es el comportamiento de la forma. Consecuencia: el método A no puede consultar la solicitud original; necesita una solicitud de prueba con los mismos datos y sin ese aviso.

### Herramienta `tools/referencia_historica.py`

- `muestra` (solo SELECT): eligió **45 referencias** de 5.179 candidatos: desfase 8, retirada 8, individual 8, recuperación 5, vigente de 2 periodos 8 y vigente de 1 periodo 8. Guarda por aviso los totales, el amparo, los conceptos (periodos, valores y fechas), la deuda con su desfase, las filas de liquidación y una marca de posible modificación posterior. Archivo: `referencia_historica/referencias.json`.
- `comparar` sin pares (prueba del flujo completo): 45 de 45 "no reproducibles": 37 con 1102 (aviso existente) y **8 con 2001 en las pólizas individuales** (`FUN_VALIDA_PAGO_PLZA` falla en DEV, ya conocido por RN-029-B). La familia individual no se puede usar en DEV. `CO532_AUD_DIST` sin filas nuevas en las últimas 3 horas. Informe: `referencia_historica/COMPARACION.md`.
- Pruebas: `tests/test_referencia_historica.py` (12, sin base de datos).
- Faltan en la muestra las familias "recorte" sin desfase (no hay en noviembre) y "mora anterior a la vigencia".

### Qué falta para comparar de verdad

La consulta lee 26 tablas (recorrido de las 70 unidades que alcanza `PRC_CONSULTAR_SOLICITUD` en el `.pkb`). Las que dependen del número de solicitud, y que una solicitud de prueba tendría que copiar de la original, son: `ARRNDTRIOS`, `SLCTDES_ESTDIOS`, `RSGOS_VGNTES` y sus detalles `_AMPRO`, `_AVLOR` y `_NITS`, `RSGOS_RCBOS` y sus detalles `_AMPRO`, `_AVLOR`, `_NITS` y `_NVDAD`, `RSGOS_SGMNTO`, `DDAS_VGNTES_ARRNDMNTOS`, `LQDCNES_DTLLE`, `VLRES_LQDCION`, `DIRECCIONES` y los avisos anteriores de otras moras (`AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`). Además leen la solicitud rutinas externas (`PKG_SINIESTROS.FUN_FCHA_PAGO`, `FUN_CONSULTA_PERIODO`), que habría que revisar.

Opciones, de menor a mayor costo:

1. **Método B con la forma** (sección 5): no copia datos. Necesita a alguien con acceso a `IRGSTROSNSTROS` en DEV.
2. **Copias de solicitud para 3 a 5 referencias**, una por familia clave (vigente de 2 periodos con liquidación, retirada, desfase, recuperación). Un `BORRADOR_solicitudes_prueba_<fecha>.sql` con número nuevo, comprobación previa, INSERT ... SELECT de las tablas de arriba sin el aviso de referencia, comprobación posterior y reversa. Lo ejecuta el DBA. Riesgo: los triggers de esas tablas (por ejemplo los que escriben `DEUDAS_CLIENTES` y `DEUDORES` por el DB link `PSAI_PSAIJ.WORLD`) se disparan con los INSERT; el DBA debe revisarlos antes.
3. Mientras tanto, la reproducción en SQL de `tools/consistencia_consulta_rgstro.py` sigue siendo la señal disponible sin escribir, aunque no ejecuta el paquete.

Con cualquiera de las dos primeras, el comando es `python -X utf8 tools/referencia_historica.py comparar --par SINIESTRO=SOLICITUD_PRUEBA`.

## Acceso a la forma en DEV (investigado el 2026-12-14)

Fuentes: `DocumentacionSAI/OracleForms/docs/IRGSTROSNSTROS_DOC.md` (1.1, 1.3, 3.5), `DocumentacionSAI/OracleForms/fmt/IRGSTROSNSTROS_CLEAN.fmt` (`PRE-FORM` línea 166, `WHEN-NEW-FORM-INSTANCE` 913, `BUSCAR_ROL` 14720), `DocumentacionSAI/ProcesosSAI/SAI-CAPACITACIONES.md` (2.1, 7.2, 11.1 a 11.7) y consultas de solo lectura en DEV.

### Qué dice la documentación

- Las formas se usan en DEV por **escritorio remoto (RDP) a un servidor de desarrollo**, con VPN, y se ejecutan con un `.bat` "por temas de permisos" (`SAI-CAPACITACIONES.md` 2.1 y 7.2). La documentación no trae la URL ni el nombre del servidor de Forms ni el `.bat`.
- El menú SAI se organiza por módulo, tipo y submódulo (tabla `SBMDLOS`); cada rol tiene opciones (`PRMSOS_X_SUBMDLOS`, formulario de permisos, opción 614) y cada usuario sus roles (`ROLES_USRIOS`). Los usuarios nacen por un trigger de nómina y los completa el área de **Control de Accesos** (11.4).
- La forma exige un rol: `BUSCAR_ROL` aborta la apertura si el usuario no tiene ninguno en `ROLES_USRIOS` (RN-005). Con permiso `1` el usuario graba; con `2` solo consulta (RN-001 y RN-002). Guardar es la tecla Guardar (`KEY-COMMIT`, Ctrl+S); salir sin guardar descarta todo (RN-010).

### Qué dice la base de DEV (solo SELECT)

| Dato | Valor |
|---|---|
| Opción de menú | **3.2.5 "REGISTRO DE SINIESTROS"** (`SBMDLOS`: módulo 3, tipo 2, forma, archivo `IRGSTROSNSTROS`). Hermanas: 3.2.44 adicionales (`IRGSTROSNSTROS_AD`), 3.2.115 póliza individual (`IRGSTROSNSTROS_REVOCADAS`), 3.2.60 adicionales sin histórico |
| Roles con permiso de grabar (`1`) en 3.2.5 | 16. Con usuarios: 9 Directora de Indemnizaciones (53), 10 Asistente de Indemnizaciones (47), 1 Administrador del sistema (8), 65 Directora B/manga (6), 68 Auxiliares de Indemnizaciones (4), 51, 61 (2 cada uno), 42, 46, 54 (1 cada uno). El rol 119 Auditor (22) solo consulta |
| Usuarios vigentes que pueden grabar en 3.2.5 | **69**, todos con usuario Oracle en DEV (más 5 retirados) |
| Altas recientes en DEV de personas (no de usuarios de prueba) | `****3736`: 9 avisos del 25 de noviembre al 4 de diciembre (siniestros 2026101484 a 2026101501, intercalados con los de prueba); `****2015`: 3 avisos el 9 de diciembre (2026101502 a 2026101504). Ninguno tiene rol ni usuario Oracle en DEV, así que no se puede saber por la base si usaron la forma o el adapter |

Para ver los usuarios completos (lo hace la persona; el número es un dato personal y no se guarda en la corrida):

```sql
SELECT m.AMS_USRIO, COUNT(*) avisos, MIN(a.SNA_FCHA_AVSO), MAX(a.SNA_FCHA_AVSO)
  FROM AVSOS_SNSTROS a JOIN AMPROS_SNSTROS m ON m.AMS_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO AND m.AMS_RAM_CDGO = a.SNA_RAM_CDGO
 WHERE a.SNA_RAM_CDGO = '12' AND a.SNA_FCHA_AVSO >= DATE '2026-11-25'
   AND m.AMS_USRIO NOT IN ('QA_EXITO_CTRL','UTPLSQL','ADMSISA')
 GROUP BY m.AMS_USRIO;
```

### A quién pedirlo, en orden

1. **A las personas `****3736` y `****2015`**: registraron siniestros en DEV este mes, así que tienen un camino para hacerlo. Preguntar si fue con la forma y desde qué servidor.
2. **Al área de Indemnizaciones** (roles 10 Asistente y 68 Auxiliares): registran siniestros con esta forma a diario y 69 de sus usuarios están vigentes en DEV. Una persona de esa área es además la mejor para registrar sin editar los valores propuestos.
3. **A Control de Accesos**, si alguien del equipo debe hacerlo: alta del usuario en DEV con el rol 10 (o el 68) y el acceso al servidor de desarrollo por RDP con el `.bat` de Forms. Es una escritura en `ROLES_USRIOS` que hace esa área, no la fábrica.

Mensaje sugerido:

> Necesitamos registrar entre 5 y 10 siniestros de prueba en DEV con la forma Oracle Forms IRGSTROSNSTROS (menú 3.2.5 "Registro de Siniestros"), para comparar lo que calcula la forma con el paquete PL/SQL nuevo `PKG_RGSTRO_SNSTROS`. Pedimos: (a) el servidor de desarrollo y el `.bat` con que se ejecutan las formas SAI en DEV, y (b) una persona de Indemnizaciones con rol 10 o 68 vigente en DEV que haga los registros con nosotros, o el alta de un usuario del equipo con ese rol solo en DEV. Los siniestros se anulan al terminar.

### Qué se prepara mientras llega el acceso

Para cada registro con la forma hace falta la solicitud, la mora, la fecha de aviso y lo que el paquete predice que escribirá (método B, sección 5). La elección de solicitudes es solo lectura. La predicción es un ensayo de alta con ROLLBACK (skill `factory-exito-controlado`, `ensayo --confirmar-ensayo`), que deja una fila autónoma en `CO532_AUD_DIST` por ensayo para que la limpie el DBA, y necesita autorización de la persona.

## Método B: solicitudes y predicción del paquete (2026-12-14, 10:45 a 10:54)

### Solicitudes elegidas

Libres (sin avisos ni deudas), pólizas colectivas de la compañía 40, ramo 12. Cada una se consultó con ROLLBACK con mora de 10, 45 y 100 días y aviso de hoy (54 consultas, `metodo_b/consulta_candidatos.json`). Las consultas no dejaron filas en `CO532_AUD_DIST`.

| Id | Solicitud | Sucursal | Familia | Mora del ensayo | Consulta | Ensayo de alta (ROLLBACK) |
|---|---|---|---|---|---|---|
| B1 | 11242565 | 2501 | Retirada | 2026-12-04 (1 periodo) | 0 | 0 |
| B2 | 10717527 | 513 | Retirada | 2026-12-04 | 0 | 0 |
| B3 | 10214591 | 7610 | Retirada | 2026-10-30 (2 periodos) | 0 | 0 |
| B4 | 11721199 | 513 | Retirada | 2026-10-30 | 0 | 0 |
| B5 | 11579916 | 7610 | Retirada | 2026-09-05 (4 periodos, recorte) | 0 | 0 |
| B6 | 12033956 | 513 | Retirada | 2026-09-05 | 0 | 0 |
| B7 | 11622156 | 6811 | Vigente | 2026-10-30 | 0 | 1022 RN-NEW-90 (D-8) |
| B8 | 12313540 | 6612 | Vigente reciente | 2026-10-30 | 0 | 1022 RN-NEW-90 (D-8) |

Reservas, por si alguna deja de estar libre: retiradas 10214591, 11753305 y 10146321; vigentes 10939576, 5866012, 7746665, 11838721, 11117485 y 12312613. Las vigentes recientes 12491218 y 12468971 rechazan en consulta con 1014 si la mora es anterior al ingreso.

### Lo que el paquete predice

**Altas retiradas (B1 a B6), las 6 con código 0** y las advertencias 5001 ("La solicitud se encuentra retirada") y 5020. La segunda sesión no vio nada y el ROLLBACK restauró todo. Filas por alta: 1 en `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS` (un solo concepto, RE01), `VLRES_DDAS`, `SNSTROS_NUEVOS`, `NMRCION_SNSTROS`, las 4 colas `MIG_*`, `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO` y `CARPETA_UBICACION`; 2 o 3 en `DDAS_ARRNDTRIOS` y `DEUDORES` (una por arrendatario). No escribe liquidación ni reserva. Detalle en `EXITO_CONTROLADO/LOTE_ALTAS/INFORME_LOTE_20261214T1049*.md` a `...T105315.md`.

**Valores de la consulta** (ejemplo B1 y B7; el resto sigue el mismo patrón):

| Caso | Mora | Periodos | Concepto | Periodos del concepto | Avisado | Constituido | Fechas del concepto |
|---|---|---|---|---|---|---|---|
| Retirada (11242565) | 10 días | 1 | RE01 | 2 | 2.800.000 | 0 | desde nula, hasta 2027-02-03 |
| Retirada | 45 días | 2 | RE01 | 2 | 2.800.000 | 0 | 2026-10-30 a 2026-12-29 |
| Retirada | 100 días | 4 | RE01 | 2 | 2.800.000 | 0 | 2026-10-05 a 2026-12-04 |
| Vigente (11622156) | 10 días | 1 | 01 y 02 | 1 | 683.150 y 95.000 | igual | 2026-12-04 a 2027-01-03 |
| Vigente | 45 días | 2 | 01 y 02 | 2 | 1.366.300 y 190.000 | igual | 2026-10-30 a 2026-12-29 |
| Vigente | 100 días | 4 | 01 y 02 | 2 | 2.732.600 y 380.000 (4 meses) | 1.366.300 y 190.000 (2 meses) | 2026-10-05 a 2026-12-04 |
| Vigente reciente (12313540) | 45 días | 2 | 01 | 1 | 1.400.000 (2 meses) | 700.000 (1 mes) | 2026-10-30 a 2026-11-29 |

### Qué contrastar con la forma (no son defectos todavía)

1. **Retirada con mora de 10 días:** RE01 con 2 periodos, fecha desde nula y hasta en 2027 (futuro). La recuperación no cambia con la mora (2.800.000 en las tres). Hay que ver qué propone la forma.
2. **Recorte:** con 4 periodos de mora, el avisado cubre 4 meses y el constituido 2 (RN-128). Hay que confirmar que la forma reparte igual.
3. **Vigente reciente:** con mora anterior a la vigencia, el constituido baja a 1 mes y el concepto queda en 1 periodo, mientras el avisado cubre 2.
4. **Vigentes:** el alta sigue rechazando con 1022 (D-8). Con la forma se obtiene la referencia, y además se verá cómo resuelve la forma esa rama, lo que sirve para decidir D-8.

### Cómo registrar con la forma (para la persona de Indemnizaciones)

Menú 3.2.5 "REGISTRO DE SINIESTROS", compañía 40 y la sucursal de la tabla. Por caso:
1. Digitar la solicitud, la fecha de aviso (la del día del registro) y la fecha de mora de la tabla.
2. Aceptar los conceptos, periodos y valores que propone la forma **sin editarlos**.
3. Guardar (Ctrl+S) y anotar el número de siniestro.

Ese mismo día, antes de registrar, se repite el ensayo de alta con la misma mora y aviso (la predicción depende de la fecha). Después se compara tabla por tabla y se anulan los siniestros.

Bitácoras de los ensayos: 7 filas en `CO532_AUD_DIST` (COD_AUD 223539598 a 223539604), sección 13 del borrador de limpieza.
