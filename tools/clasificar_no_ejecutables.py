"""Clasifica los casos en plantilla de una corrida y escribe `motivos_no_ejecutables.json`.

Cada caso que aun no tiene datos reales recibe una categoria y un motivo en lenguaje de negocio.
La guia QA lo muestra en la ficha del caso. No toca la base: solo lee `casos_prueba.json`
y `escenario_pruebas.json` de la corrida.

Los codigos de resultado y los ids de caso se repiten entre paquetes con otro significado (por ejemplo
TC-RN-NEW-12-1 o el codigo 1009), asi que los motivos y los codigos de falla de base van por paquete
(`PROFILES`). La corrida elige su perfil por el sufijo del nombre de la carpeta.

Uso:
    python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS
    python -X utf8 tools/clasificar_no_ejecutables.py --run runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

DB_FAILURE_CODES = {1035, 1110, 1113, 1203, 1204, *range(1301, 1310), *range(3001, 3006)}
DB_FAILURE_RULES = ("TC-RN-107-", "TC-RN-252-", "TC-RN-254-", "TC-RN-256-", "TC-RN-NEW-19-", "TC-RN-NEW-81-", "TC-RN-134-")
EMPTY_ROUTINE_CODES = {5004, 5005}

CATEGORIES = {
    "falla_de_base": ("No automatizable", "Solo ocurre si la base falla al escribir o viola una llave; no se puede provocar sin tocar datos."),
    "rutina_vacia": ("No ejecutable en DEV", "La rutina de la que depende está vacía en DEV, así que la regla no se puede disparar."),
    "calculo": ("Falta resultado esperado", "Es un cálculo (períodos, recortes, valores). Falta un resultado calculado a mano por negocio para comparar."),
    "exito_escritura": ("Ensayo controlado", "Prueba un éxito que escribe. Se ensaya de a un caso, con ROLLBACK, y su COMMIT real lo autoriza la persona aprobadora."),
    "sin_dato": ("Sin dato en DEV", "No se encontró en DEV una solicitud que cumpla la condición. Ver el motivo concreto si está."),
    "aviso_solo_en_exito": ("Solo se ve en un registro exitoso", "El aviso se emite, pero el registro solo devuelve las advertencias cuando termina bien. Con la barrera ZZ el caso termina en rechazo y no se ve. Se comprueba en un éxito controlado o con la traza."),
    "defecto": ("Bloqueado por un defecto", "Una regla anterior no se evalúa por un defecto confirmado; el caso queda pendiente de la decisión de la persona aprobadora."),
    "inalcanzable": ("Inalcanzable en el paquete", "La condición no se puede dar en el código del paquete; hay que decidir si se ajusta la regla o se retira."),
    "pantalla": ("Lógica de pantalla", "Describe banderas o eventos internos de la forma (triggers, GLOBAL.*, propiedades de bloques) sin un resultado visible en la API. Se revisa contra el código, no con datos."),
    "integracion_externa": ("Resuelto por otra rutina", "El valor lo calcula una rutina externa que el paquete invoca igual que la forma; compararlo con esa misma rutina no prueba nada."),
    "riesgo_commit": ("Llega a un COMMIT ajeno", "El camino pasa por PKG_OPERACION.PRC_VALIDA_MANUAL o PRC_NOVEDADES; PRC_NOVEDADES llega a TASAS, que hace COMMIT. No se ejecuta con ROLLBACK. En la campaña con COMMIT del 2026-12-15 (siniestros propios, tools/campana_cambiar_seguro.py) los siniestros propios son todos de solicitudes retiradas: Operación responde 'la solicitud no se encuentra ingresada al seguro' y el cambio termina en 1009 antes de escribir. Falta un siniestro propio con riesgo vigente, que hoy no se puede crear por D-8."),
}
NOTICE_CODES = {5008, 5014, 5015, 5016, 5020}

SPECIFIC = {
    "TC-RN-067-1": ("sin_dato", "Falta un usuario de prueba con permiso de desocupación (submódulo IDSCPCION). Lo crea el DBA."),
    "TC-RN-NEW-22-1": ("sin_dato", "Ninguna póliza de DEV carece de forma de giro."),
    "TC-RN-NEW-06-1": ("sin_dato", "Ninguna póliza de DEV carece de forma de giro."),
    "TC-RN-028-A-1": ("sin_dato", "La marca de póliza provisoria viene de Tronador y no apareció en las pólizas probadas."),
    "TC-RN-118-1": ("sin_dato", "Exige un arrendatario hallado y a la vez sin póliza ni estudio con arrendatario. Casi inalcanzable."),
    "TC-RN-125-1": ("sin_dato", "Exige riesgo vigente reciente sin recibos y mora anterior al vigente, pero choca con RN-024."),
    "TC-RN-132-1": ("sin_dato", "Los períodos no pasan de 2 con ninguna mora probada."),
    "TC-RN-172-1": ("sin_dato", "Los conceptos S sin base mensual tienen la base igual a su código y RN-NEW-90 los rechaza antes."),
    "TC-RN-NEW-36-1": ("sin_dato", "Las liquidaciones candidatas son de un solo día con hora; la mora sin hora no cae en el rango."),
    "TC-RN-123-1": ("sin_dato", "No hay dos avisos vigentes con la misma solicitud y mora."),
    "TC-RN-078-A-1": ("sin_dato", "Corre después del ciclo de conceptos; una validación anterior corta primero."),
    "TC-RN-140-1": ("sin_dato", "Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV."),
    "TC-RN-147-1": ("sin_dato", "Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV."),
    "TC-RN-083-1": ("sin_dato", "Exige póliza individual con SIMON, que nunca pasa la cabecera en DEV."),
    "TC-RN-084-1": ("sin_dato", "Exige póliza de desempleo; la rutina está vacía en DEV."),
    "TC-RN-263-B-1": ("sin_dato", "El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen."),
    "TC-RN-081-1": ("sin_dato", "El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen."),
    "TC-RN-NEW-07-1": ("sin_dato", "El adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen."),
    "TC-RN-NEW-34-1": ("defecto", "Defecto D-18 confirmado con traza: PRC_VERIFICAR_MISMA_MORA sale antes de cargar los conceptos y nunca rechaza con 1026. Evidencia en TC-HALLAZGO-D18."),
    "TC-RN-NEW-33-1": ("defecto", "Defecto D-18: PRC_VERIFICAR_MISMA_MORA, donde está RN-NEW-33, sale antes de cargar los conceptos y nunca informa 5007."),
    "TC-RN-086-1": ("aviso_solo_en_exito", "Verificado en ensayo de éxito con ROLLBACK (2026-12-11): 3 de 3 altas de solicitudes retiradas con el canon 01 en 3 periodos devolvieron el aviso 5014. Con COMMIT real quedó el siniestro 2026101506 (valor avisado 3.000.000 = 3 periodos); falta confirmar el 5014 en la respuesta de Postman. No se puede probar con la barrera ZZ."),
    "TC-RN-155-A-1": ("aviso_solo_en_exito", "Verificado en ensayos de éxito con ROLLBACK (2026-12-03 y 2026-12-11): el aviso 5020 sale en toda alta retirada exitosa. No se puede probar con la barrera ZZ."),
    **{case_id: ("pantalla", "Cambio de mora antes de grabar el aviso: en la forma se recalcula el siniestro en pantalla (YA_GENERO) y SNA_FCHA_SNSTRO no es actualizable una vez grabado. En la API eso es un alta con la mora final, y un siniestro registrado no cambia de mora: rechaza con 1039, RN-NEW-38 (DA-37, D-19; caso TC-HALLAZGO-D19).")
       for case_id in ("TC-RN-NEW-38-1", "TC-RN-NEW-30-1", "TC-RN-127-1", "TC-RN-NEW-76-1", "TC-RN-NEW-77-1", "TC-RN-NEW-78-1",
                       "TC-RN-NEW-79-1")},
    "TC-RN-092-B-1": ("sin_dato", "Exige un aviso de aumento (SNA_DSCRPCION_ESTDO = 'A'), que depende de dos valores asegurados distintos del riesgo vigente (D-8)."),
    "TC-RN-NEW-33-1": ("inalcanzable", "El aviso 5007 exige un aviso con la misma mora en el alta, pero RN-012 rechaza antes con 1102. Con cambio de mora depende de D-19."),
    "TC-RN-160-1": ("sin_dato", "Con la semilla de límite de cobertura (2026-12-16) la retirada llega a objetar (RN-163) y PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION, de la base, rechaza con ORA-20021 porque exige una liquidación de concepto con estado de cuenta S (canon o administración), que una retirada no tiene. Se alcanza con un siniestro de riesgo vigente, que hoy rechaza 1305 por D-23."),
    "TC-RN-162-1": ("sin_dato", "Con la semilla de límite de cobertura (2026-12-16) la retirada llega a objetar (RN-163) y PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION, de la base, rechaza con ORA-20021 porque exige una liquidación de concepto con estado de cuenta S, que una retirada no tiene. El aviso 5016 se alcanza con un siniestro de riesgo vigente, que hoy rechaza 1305 por D-23."),
    **{case_id: ("sin_dato", "Exige valor asegurado vigente (desfase, reserva, límite o aumento). Con DA-38 y DA-39 una solicitud con riesgo vigente ya registra en un ensayo (tools/medir_alta_vigente.py); falta armar la medición de esta regla.")
       for case_id in ("TC-RN-076-1", "TC-RN-077-1", "TC-RN-079-A-1", "TC-RN-105-A-1", "TC-RN-200-1", "TC-RN-201-1", "TC-RN-NEW-84-1",
                       "TC-RN-NEW-85-1", "TC-RN-NEW-86-1", "TC-RN-NEW-87-1", "TC-RN-164-1", "TC-RN-165-1", "TC-RN-166-1",
                       "TC-RN-036-1")},
    "TC-RN-NEW-85-1": ("sin_dato", "Describe un posible doble conteo de la forma al validar el desfase en la misma edición; en el paquete el aviso suma el desfase una sola vez. Falta una modificación de días de desfase sobre un siniestro vigente."),
    "TC-RN-077-1": ("sin_dato", "Pide recalcular solo si los días de desfase cambiaron respecto del valor previo: exige modificar los días de un siniestro de riesgo vigente ya registrado (COMMIT)."),
    "TC-RN-105-A-1": ("sin_dato", "Exige un retiro con más de un periodo y desfase digitado en el mismo alta; no se armó la combinación."),
    "TC-RN-037-A-1": ("rutina_vacia", "Póliza de desempleo: la rutina está vacía en DEV."),
    "TC-RN-037-B-1": ("rutina_vacia", "Póliza de desempleo: la rutina está vacía en DEV."),
    "TC-RN-092-A-1": ("sin_dato", "Solo se vio la rama sin concepto base (RE01 no es base de ningún concepto); falta un concepto de recuperación que sea base."),
    "TC-RN-171-1": ("sin_dato", "Solo se vio la rama sin concepto base (RE01 no es base de ningún concepto); falta un concepto de recuperación que sea base."),
    "TC-RN-NEW-96-1": ("sin_dato", "Exige una deuda con pagos previos para repartir lo ya pagado o afianzado."),
    "TC-RN-NEW-98-1": ("sin_dato", "Exige una deuda con pagos previos para repartir lo ya pagado o afianzado."),
    "TC-RN-NEW-20-1": ("defecto", "La verificación de misma mora se invoca, pero sale antes de evaluar por el defecto D-18."),
    "TC-RN-NEW-56-1": ("sin_dato", "Solo se vio la fuente de riesgo de recibos (solicitudes retiradas); falta la de riesgo vigente y la de arrendatarios aprobados."),
    "TC-RN-NEW-57-1": ("sin_dato", "Solo se vio la fuente de riesgo de recibos (solicitudes retiradas); falta la de riesgo vigente y la de arrendatarios aprobados."),
    "TC-RN-NEW-44-1": ("inalcanzable", "No observable en el estado final: la sincronización CO532 sobrescribe el usuario del aviso con ADMSISA."),
    "TC-RN-NEW-45-1": ("inalcanzable", "No observable en el estado final: el cobrador queda nulo en el alta y luego lo llena RN-155 (aviso 5020)."),
    "TC-RN-122-1": ("inalcanzable", "Propiedad de pantalla (ítems no editables) sin equivalente en la API."),
    **{case_id: ("inalcanzable", "Borrado físico de amparo, aviso o deuda: la API no tiene esa operación (la anulación es lógica).")
       for case_id in ("TC-RN-NEW-61-1", "TC-RN-042-A-1", "TC-RN-042-B-1")},
    "TC-RN-268-1": ("inalcanzable", "El aviso 5008 acompaña un cambio de mora de un siniestro registrado, que desde DA-37 (D-19) rechaza con 1039 antes de emitirlo. En la forma ese UPDATE choca con SNA_DVA_FK, así que tampoco termina."),
    "TC-RN-NEW-52-1": ("inalcanzable", "La API no recibe póliza, y la póliza, la clase y el ramo del aviso no se escriben en la modificación (en la forma son Update Allowed = No). No hay rechazo 1039 por póliza, ni en la forma ni en el paquete (DA-37, D-17; caso TC-HALLAZGO-D17)."),
    "TC-RN-NEW-03-1": ("inalcanzable", "El aviso 5010 solo se emite con modo nulo (consulta), pero la validación de la causa corre solo en el registro, donde el modo siempre es A, D o M. En el alta una causa inexistente rechaza con 1032 (RN-262-B)."),
    # Revisión del 2026-12-14: casos que la regla mecánica dejaba como "cálculo" o "aviso" y no lo son.
    **{case_id: ("inalcanzable", "El aviso 5015 solo sale si PK_TERCEROS.CLIENTE_RESTRINGIDO devuelve P_ESTA = '1', y eso solo pasa con el módulo 'RSTDOS' (forma de resultados, Mantis 75295). La forma envía el módulo 3 y el paquete NULL, así que un cliente bloqueado devuelve '2' y no se avisa en ninguno de los dos: el paquete se comporta como la forma.")
       for case_id in ("TC-RN-235-A-1", "TC-RN-235-B-1", "TC-RN-235-C-1")},
    **{case_id: ("pantalla", CATEGORIES["pantalla"][1])
       for case_id in ("TC-RN-053-1", "TC-RN-NEW-26-1", "TC-RN-NEW-31-1", "TC-RN-NEW-32-1", "TC-RN-NEW-66-1", "TC-RN-NEW-88-1", "TC-RN-NEW-62-1")},
    "TC-RN-075-C-1": ("pantalla", "El significado del estado del amparo se muestra en la pantalla, pero la salida de la consulta no trae el amparo del aviso."),
    **{case_id: ("calculo", "Modo mixto (vigente más recibos): el SELECT da el valor del recibo y el del vigente, pero la consulta los combina con el recorte de RN-128 y con las fechas del periodo 2, y en DEV el valor del recibo solo difiere del vigente en pocas solicitudes. Comparar exige un resultado de referencia de la forma (método A o B de PLAN_REFERENCIA_CALCULO.md).")
       for case_id in ("TC-RN-120-B-1", "TC-RN-126-B-1", "TC-RN-NEW-70-1")},
    **{case_id: ("sin_dato", "Exige una deuda sin aviso con VLD_VLOR_PGDO_AFNZDO mayor que 0 en VLRES_DDAS para la misma solicitud y mora (FU_ACTUALIZA_DEUDA reparte lo ya pagado). Las 9.061 filas con pagado mayor que 0 de los últimos 170 días pertenecen a avisos ya registrados (RN-012 rechaza esa mora con 1102): hace falta una semilla del DBA.")
       for case_id in ("TC-RN-NEW-96-1", "TC-RN-NEW-98-1")},
    "TC-RN-027-B-1": ("sin_dato", "El alta pasa RN-027 solo si la liquidación pagada (estado 03) de valor 0 o menor cubre la mora; hay 519 solicitudes así, pero las liquidaciones son de avisos todavía vigentes y RN-031 rechaza el alta con 1101 (ensayos del 2026-12-17 sobre 3 retiradas colectivas). Ninguna liquidación de ese tipo pertenece a un siniestro anulado."),
    "TC-RN-036-1": ("sin_dato", "El aviso también queda en A por RN-113 (el vigente no tiene amparo básico a la mora), y los siniestros propios con A salieron de esa rama o cambiaron con cambiar seguro. Aislar RN-036 exige un alta en modo mixto con amparo básico a la mora y valores distintos de cero y distintos entre los dos periodos, medida con ensayo (tools/medir_alta_vigente.py)."),
    "TC-RN-NEW-57-1": ("inalcanzable", "NMRO_SLCTUD_ARR solo alimenta la petición de archivo de la solicitud (RN-240): no cambia ningún valor de la salida ni de las tablas del alta, así que no hay nada que comprobar."),
    "TC-RN-NEW-11-1": ("integracion_externa", "El valor asegurado del concepto lo devuelve F_VALORES_ASEGURADOS, la misma función que usa la forma."),
    **{case_id: ("inalcanzable", "POLDESEMPLEO es una variable interna del contexto y la salida de la consulta no la trae; solo cambia el aviso 5004, y en DEV las rutinas de desempleo están vacías (la marca siempre queda en N). No se observa nada que comprobar.")
       for case_id in ("TC-RN-020-A-1", "TC-RN-020-B-1")},
    "TC-RN-NEW-27-1": ("sin_dato", "Exige una solicitud cuya póliza resuelta por IBUSCA_POLIZA difiera de la del riesgo vigente (cesión). En 3.620 consultas con traza del barrido ninguna tomó esa rama, y los avisos con póliza distinta son de 2026-09-01 o anteriores, que la consulta rechaza o no carga."),
    "TC-RN-027-B-1": ("exito_escritura", "PRC_VALIDAR_PAGO_ANTERIOR solo corre en el alta (modo A), no en la consulta. El caso es un alta que sigue adelante porque la liquidación pagada que cubre la mora tiene valor menor o igual a 0 (RN-027-B); exige ese dato y un ensayo de éxito."),
    "TC-RN-NEW-12-1": ("integracion_externa", "El nombre del arrendatario lo devuelve PK_TERCEROS.F_NOMBRES por DB link; además es un dato personal y la prueba solo podría comprobar que no esté vacío."),
    **{case_id: ("sin_dato", "Se puede observar con una consulta de amparo adicional 04 o 05 (no debe cargar conceptos), pero exige una solicitud desocupada (RN-082); falta elegir el dato.")
       for case_id in ("TC-RN-082-1", "TC-RN-110-1")},
    "TC-RN-NEW-10-1": ("sin_dato", "Se arma con un SELECT a VLRES_SNSTROS (tools/armar_comportamiento_consulta.py), pero exige un concepto de recuperación guardado con constituido mayor que 0 y más de un periodo; en los avisos probados el constituido de recuperación es 0. Además depende de D-22."),
}


_RECHAZO_OPERACION = ("Exige que PKG_OPERACION.PRC_VALIDA_MANUAL devuelva un rechazo (tipo E, no bloqueante o no catalogado). Desde el "
                      "2026-12-16 cambiar seguro con riesgo vigente escribe (DA-26, DA-27; CS-20 a CS-23 sin rechazo de Operación): falta "
                      "una solicitud que Operación rechace. La regla de rechazo vive en PKG_OPERACION, que no es de la fábrica.")
_AVISO_AUMENTO = ("Exige un siniestro con aviso de aumento (SNA_DSCRPCION_ESTDO = 'A'): la corrección de liquidaciones y los acumulados de "
                  "constituido solo corren con esa marca. Los siniestros propios de riesgo vigente del 2026-12-16 no la tienen; el alta la "
                  "pone cuando el riesgo vigente no tiene amparo básico a la mora o hay modo mixto (RN-112, RN-113).")
SPECIFIC_LIQUIDACION = {
    **{case_id: ("sin_dato", _RECHAZO_OPERACION)
       for case_id in ("TC-RN-207-1", "TC-RN-208-A-1", "TC-RN-208-B-1", "TC-RN-NEW-11-1")},
    **{case_id: ("sin_dato", _AVISO_AUMENTO)
       for case_id in ("TC-RN-213-1", "TC-RN-214-A-1", "TC-RN-NEW-04-1", "TC-RN-NEW-13-1")},
    "TC-RN-206-1": ("sin_dato", "El paquete arma la fecha de la novedad con la mora a las 12:01:06 (C_HORA_NOVEDAD), pero la base guarda lo que "
                                "deja PRC_NOVEDADES: en CS-22 REN_FCHA_NVDAD quedó 2026-10-30 01:01:00. Falta ver el valor que se envía (traza del "
                                "parámetro FCHA_NOVEDAD) para separar la regla del paquete del cambio que hace la rutina de Operación."),
    "TC-RN-219-A-1": ("sin_dato", "Todas las tarifas del amparo 01 en DEV son M; el efecto visible de RN-219-A es el recorte de la fecha hasta a la "
                                  "desocupación, que exige una deuda vigente con DVA_FCHA_DSCPCION dentro del periodo (la búsqueda del 2026-12-16 "
                                  "no terminó en 6 minutos)."),
    "TC-RN-219-B-1": ("sin_dato", "Exige una tarifa U (única) en TRFA_AMPROS_PRDCTO; en DEV el amparo 01 del ramo 12 solo tiene M y A."),
    "TC-RN-NEW-02-1": ("exito_escritura", "Con P_GENERA = S cambiar seguro termina en OK sin escribir, pero el ejecutor no corre una operación que escribe esperando 0. Se comprueba en un ensayo controlado."),
    "TC-RN-NEW-05-1": ("exito_escritura", "El aviso 1102 (riesgo no vigente) no detiene el cambio de liquidación: la operación sigue hasta borrar e insertar la liquidación. Se ve en un ensayo controlado con ROLLBACK, no en un caso de rechazo."),
    "TC-RN-213-1": ("sin_dato", "RN-213 compara el desde de cada liquidación de canon con su propia fecha de mora (LQT_FCHA_MRA), no con la mora que se envía: solo falla si existe una liquidación que empieza antes de su mora. Ninguna de las liquidaciones de los siniestros propios está así y no se puede crear. CS-42 (2026-12-17, COMMIT sobre un siniestro propio con aviso A y mora posterior al desde) dio 0 y corrigió las liquidaciones."),
    "TC-RN-206-1": ("inalcanzable", "La fecha de la novedad (mora a las 12:01:06) solo la ve PKG_OPERACION: PRC_VALIDA_MANUAL compara fechas sin hora contra la vigencia y PRC_NOVEDADES guarda 01:01:00 sin importar lo que envíe el paquete (CS-22). No hay salida ni tabla donde comprobar la hora enviada."),
    "TC-RN-219-A-1": ("sin_dato", "El efecto visible es el recorte del hasta a la fecha de desocupación (DVA_FCHA_DSCPCION): ninguna deuda de los siniestros propios la tiene y el ensayo no escribe sobre solicitudes de otras personas. Se necesita una solicitud propia desocupada o una semilla del DBA."),
    "TC-RN-207-1": ("inalcanzable", "Todos los códigos que PKG_OPERACION.PRC_VALIDA_MANUAL asigna a su resultado (64 valores distintos en su código) están catalogados en RCHZOS_NVDDES del ramo 12, así que un rechazo no catalogado solo saldría si Operación cambiara."),
    "TC-RN-208-B-1": ("exito_escritura", "CS-41 (2026-12-17, COMMIT sobre un siniestro propio): con 1.000.000 por mes Operación devuelve el rechazo 14, tipo I; el paquete sigue por la rama no bloqueante, PRC_NOVEDADES aplica el aumento (asegurado 700.000 a 1.000.000) pero responde 1101 (RN-097, todo aumento notifica) y el catálogo espera 0. No se da por ejecutado: la persona aprobadora decide si se acepta 1101 o si se reclasifica."),
    "TC-RN-220-C-1": ("sin_dato", "La rama exige un aviso con SNA_DSCRPCION_ESTDO distinto de nulo y de A (NULL <> 'A' no es verdadero, igual en la forma y en el paquete). Los siniestros propios la tienen nula o A, y el ensayo con un aviso nulo da desde = DSDE1 y 20 dias (ENS del 2026-12-17, revertido). Un siniestro ajeno con TERMINADO o VIGENTE serviria, pero el ensayo escribiria sobre datos de otra persona."),
    "TC-RN-224-1": ("sin_dato", "Exige un hasta en febrero bisiesto con mora el dia 29 o 30. Los triggers de LQDCNES_DTLLE rechazan las fechas de febrero de 2024 y de 2028 (RN-225 sin liquidación, ensayos del 2026-12-17 revertidos): solo se puede probar cuando una mora real caiga en ese febrero (2028)."),
    "TC-RN-093-1": ("exito_escritura", "RN-093 corre dentro de cambiar seguro (PRC_CARGAR_TIPO_CONCEPTO), que hace COMMIT propio en PRC_NOVEDADES: no se ensaya con ROLLBACK. El efecto se ve con una campaña con COMMIT sobre un siniestro propio (autoriza la persona aprobadora)."),
    "TC-RN-NEW-01-1": ("exito_escritura", "RN-NEW-01 (valores previos SVE_*) corre dentro de cambiar seguro, que hace COMMIT propio: se comprueba con una campaña con COMMIT sobre un siniestro propio y fotos antes y después (autoriza la persona aprobadora)."),
    "TC-RN-NEW-20-1": ("falla_de_base", "FECHA_RETIRO_SEG nunca da NO_DATA_FOUND (usa MAX) y devuelve nulo si el riesgo sigue vigente; el 1014 solo sale si la función falla (-20501)."),
    "TC-RN-NEW-12-2": ("sin_dato", "El 2002 exige una póliza sin forma de giro o con una forma de giro cuyo orden no tenga fechas de pago; en DEV todas las pólizas del ramo 12 tienen forma de giro con fechas (consulta del 2026-12-14)."),
    "TC-RN-228-A-1": ("inalcanzable", "Con D-37 corregido (DA-45, 2026-12-18) el cambio de liquidación solo entra si el avisado total cambia, y entonces PRC_CALCULAR_FECHAS_PRIMER_MES sube el desde a la mora antes de validar; en DEV no hay riesgos vigentes del ramo 12 sin RVI_FCHA_DSDE_ACTUAL. El 1011 solo salía por el defecto (PROPUESTA_D37)."),
    "TC-RN-228-B-1": ("inalcanzable", "En modo cambiar PRC_FORZAR_PERIODO_CAMBIO deja el valor del período 2 en 0, así que el período 2 nunca se liquida y su fecha desde no se valida (PROPUESTA_D37)."),
}
LIQUIDACION_DB_FAILURE_CODES = {1009, 1010, 1013, 1017, 1019, 1020, 1022, 2001, 2003, 3002}

PROFILES = {
    "PKG_RGSTRO_SNSTROS": {"especificos": SPECIFIC, "falla_base": DB_FAILURE_CODES, "falla_base_reglas": DB_FAILURE_RULES,
                           "rutina_vacia": EMPTY_ROUTINE_CODES, "avisos": NOTICE_CODES},
    "PKG_LQDCN_SNSTROS": {"especificos": SPECIFIC_LIQUIDACION, "falla_base": LIQUIDACION_DB_FAILURE_CODES, "falla_base_reglas": (),
                          "rutina_vacia": set(), "avisos": set(), "commit_ajeno": {"PRC_CAMBIAR_SEGURO"}},
}


def profile_for(run: Path) -> dict:
    """Perfil de clasificacion de la corrida segun el paquete del nombre de la carpeta (por defecto, registro)."""
    for package, profile in PROFILES.items():
        if run.name.upper().endswith(package):
            return profile
    return PROFILES["PKG_RGSTRO_SNSTROS"]


def classify(case: dict, profile: dict | None = None) -> tuple[str, str]:
    """Categoria y motivo de un caso en plantilla.

    Args:
        case: caso derivado de `casos_prueba.json`.
        profile: perfil del paquete (`PROFILES`); sin perfil se usa el de registro.
    Returns:
        Tupla (categoria, motivo); el motivo es el especifico si existe, si no el de la categoria.
    """
    profile = profile or PROFILES["PKG_RGSTRO_SNSTROS"]
    case_id = case["id"]
    if case_id in profile["especificos"]:
        return profile["especificos"][case_id]
    code = case["esperado"].get("codigo")
    if case["tipo_caso"] == "negativo":
        if code in profile["rutina_vacia"]:
            return "rutina_vacia", CATEGORIES["rutina_vacia"][1]
        if code in profile["avisos"]:
            return "aviso_solo_en_exito", CATEGORIES["aviso_solo_en_exito"][1]
        original_code = ((case.get("reclasificado") or {}).get("antes") or case["esperado"]).get("codigo")
        if code in profile["falla_base"] or original_code in profile["falla_base"] or case_id.startswith(profile["falla_base_reglas"]):
            return "falla_de_base", CATEGORIES["falla_de_base"][1]
        return "sin_dato", CATEGORIES["sin_dato"][1]
    if case["operaciones"] and set(case["operaciones"]) <= profile.get("commit_ajeno", set()):
        return "riesgo_commit", CATEGORIES["riesgo_commit"][1]
    if "PRC_CONSULTAR_SOLICITUD" in case["operaciones"] and "PRC_REGISTRAR_SINIESTRO" not in case["operaciones"]:
        return "calculo", CATEGORIES["calculo"][1]
    if case["tipo_caso"] == "comportamiento" and "PRC_CONSULTAR_SOLICITUD" in case["operaciones"]:
        return "calculo", CATEGORIES["calculo"][1]
    return "exito_escritura", CATEGORIES["exito_escritura"][1]


def build(run: Path) -> dict:
    """Arma el contenido de `motivos_no_ejecutables.json` para los casos sin escenario."""
    derived = json.loads((run / "casos_prueba.json").read_text(encoding="utf-8"))["casos"]
    scenario = {c["id"] for c in json.loads((run / "escenario_pruebas.json").read_text(encoding="utf-8"))["casos"]}
    evidence_file = run / "evidencias_exito.json"
    if evidence_file.exists():
        scenario |= set(json.loads(evidence_file.read_text(encoding="utf-8"))["casos"])
    executed_file = run / "pruebas_ejecutadas.json"
    if executed_file.exists():  # caminos felices de solo lectura: se ejecutan sin estar en la lista de casos
        scenario |= {row["caso"] for row in json.loads(executed_file.read_text(encoding="utf-8"))}
    profile = profile_for(run)
    cases = {}
    for case in (c for c in derived if c["id"] not in scenario):
        category, reason = classify(case, profile)
        cases[case["id"]] = {"categoria": category, "etiqueta": CATEGORIES[category][0], "motivo": reason}
    return {"categorias": {k: v[0] for k, v in CATEGORIES.items()}, "casos": cases}


def main() -> None:
    """Escribe el archivo de motivos y muestra el conteo por categoria."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run", required=True, type=Path)
    args = parser.parse_args()
    result = build(args.run)
    (args.run / "motivos_no_ejecutables.json").write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    counts: dict[str, int] = {}
    for item in result["casos"].values():
        counts[item["categoria"]] = counts.get(item["categoria"], 0) + 1
    print(f"{len(result['casos'])} casos clasificados: {counts}")


if __name__ == "__main__":
    main()
