"""Configuración de los paquetes que muestra la guía QA de una forma.

Cada paquete describe lo que no sale de los artefactos de la corrida: etiqueta, nivel de riesgo de cada operación pública,
campos obligatorios por operación, avisos y textos de lectura. Todo lo demás (reglas, casos, procedimientos, códigos) lo lee
`generar_guia_qa.py` de `runs/<corrida>/`.

Fuente de cada dato:
- Registro: constantes que ya tenía `generar_guia_qa.py` y `plantilla.html` (sin cambios de contenido).
- Liquidación: spec `output/PKG_LQDCN_SNSTROS.pks` (T_ENTRADA, firmas y comentarios de las operaciones) y la cabecera de
  `PRUEBAS_SQL_TRAZA.sql` de la corrida.
"""

FORMA = "IRGSTROSNSTROS"
CORRIDA_PRINCIPAL = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"

EXPLICACION_FORMA = {
    "que_es": (
        "IRGSTROSNSTROS es la forma de Oracle Forms con la que se registra el aviso de siniestro de arrendamiento sobre una deuda "
        "vigente. Guarda el aviso (AVSOS_SNSTROS), sus amparos (AMPROS_SNSTROS) y los valores por amparo (VLRES_SNSTROS). Al guardar "
        "también escribe los aumentos (AMNTOS_SNSTROS), la deuda (VLRES_DDAS), SNSTROS_NUEVOS y CASOS_CBRNZA, y llama a "
        "PKG_OBJETAR_SUBSANAR y PKG_CNTROL_RESERVA. Su documentación funcional tiene 18 funcionalidades (F1 a F18) y 250 reglas RN, "
        "sobre unas 10.200 líneas de PL/SQL repartidas en 185 unidades."
    ),
    "flujo": (
        ("Consultar y validar la solicitud en mora.", "Se trae la solicitud, se validan marcas de desempleo y carencia, y se calculan fecha de aviso, de pago, período y mora (F2 a F4)."),
        ("Registrar el aviso.", "Alta, anulación y borrado del aviso, arrendatarios, desocupación y amparos (F5, F6, F8 y F9)."),
        ("Cargar conceptos y valores.", "Búsqueda de riesgos vigentes, valores del siniestro, aumentos, recuperación mensual y desfase (F10 a F12)."),
        ("Liquidar.", "Cada concepto 01 o 02 genera o cambia su liquidación. Cuando el valor asegurado debe aumentar, se hace el cambio de seguro y se corrigen las liquidaciones (F13 y F14)."),
        ("Guardar.", "Validaciones finales, deuda, nuevos siniestros, objeción por límites de cobertura, reservas y la transacción de todo el guardado (F15 a F17)."),
    ),
    "no_migrado": (
        "Fuera de alcance, por ser de interfaz o no tener invocadores activos: F1 (inicialización y permisos), F7 (navegación a otras "
        "formas) y F18 (asignación de caso)."
    ),
    "titulo_division": "Por qué se dividió en dos paquetes",
    "tesis": (
        "La división sigue una frontera que ya existía en la forma: registrar el aviso y liquidar sus conceptos son dos responsabilidades "
        "distintas, y la liquidación se llama desde el registro. Separarlas deja un dueño único para cada regla y permite revisar, "
        "probar y corregir cada parte sin tocar la otra."
    ),
    "razones": (
        ("Un solo dueño para la liquidación (decisión DA-01).",
         "PKG_LQDCN_SNSTROS es dueño de PR_ENVIA_LIQUIDACION, PR_CAMBIA_LIQUIDACION, FU_BORRA_LIQ, FU_BORRA_AMNTOS, PR_BORRA_VALOR, "
         "VALIDAR_CUOTA y VALIDA_CNCPTO_SIN. El paquete de registro solo los invoca y no reimplementa nada: no hay dos copias de la misma regla."),
        ("El cálculo más pesado y sus dependencias quedan aislados.",
         "F14 concentra periodos, días sobre base de 30, tarifas, años bisiestos y varias rutinas externas (DEDUCIBLES, "
         "INSERTA_CONCEPTO_LIQUIDACION, FU_RESTA_MES30, F_ESBISIESTO). F13 (cambio de seguro) llama además a PKG_OPERACION "
         "(PRC_NOVEDADES y PRC_VALIDA_MANUAL). Un defecto en ese cálculo se corrige en liquidación y no toca el registro."),
        ("Un contrato explícito entre los dos.",
         "Liquidación expone 6 operaciones públicas con firma estable (T_ENTRADA, P_CONFIRMAR, T_RESULTADO). Ninguna propaga excepciones: "
         "todas devuelven código, estado y regla. Con P_CONFIRMAR en FALSE no hace COMMIT ni ROLLBACK: la transacción de todo el guardado la decide el registro."),
        ("Cada paquete se aprueba, prueba y corrige por separado.",
         "Cada uno tiene su catálogo de reglas, su diseño, su compilación y su suite de casos. Las correcciones del 2026-12-02 lo muestran: DA-25 "
         "afectó solo a liquidación y DA-30 solo a registro, cada una con su aprobación."),
    ),
    "para_qa": (
        "Para QA: cada paquete se prueba por sus operaciones públicas. La liquidación se puede ejercitar directamente, con ensayos de "
        "ROLLBACK, sin pasar por todo el alta; el registro se prueba completo y, cuando liquida, usa la misma lógica. Cambia de paquete con "
        "el selector del encabezado."
    ),
}

_TRIGGERS_LIQUIDACION = (
    "warning",
    "Aunque el bloque termine en ROLLBACK, los triggers de AMNTOS_SNSTROS (AUD_AMNTOS_SNSTROS, TRG_AMNTOS_SNSTROS_CRM) y de "
    "VLRES_SNSTROS pueden dejar filas autónomas. Después de ejecutarlo revisa las bitácoras y el CRM, y avisa al DBA para la limpieza.",
)
_NOVEDADES_COMMIT = (
    "error",
    "No ejecutes aquí ninguna rama que llegue a PKG_OPERACION.PRC_NOVEDADES (cambio de seguro con aumento): esa rutina hace COMMIT y "
    "ROLLBACK propios (D-16) y dejaría el cambio confirmado. Solo son seguras las ramas que terminan antes de escribir.",
)

_BASE_LIQUIDACION = ("P_USUARIO", "P_NMRO_SLCTUD", "P_NMRO_SNSTRO", "P_RAM_CDGO", "P_FCHA_MRA")
_CONCEPTO = ("P_CDGO_AMPRO", "P_CNCPTO_VLOR")


def _operacion_liquidacion(corto: str, nivel: str, extra: tuple, avisos: tuple = ()) -> dict:
    """Operación de PKG_LQDCN_SNSTROS: campos base más los propios; plantilla sin P_USUARIO (lo fija la guía)."""
    requiere = _BASE_LIQUIDACION + extra
    return {"corto": corto, "nivel": nivel, "requiere": requiere, "plantilla": tuple(c for c in requiere if c != "P_USUARIO"),
            "salidas": ("T_RESULTADO",), "avisos": avisos}


PAQUETES = (
    {
        "corrida": "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS",
        "paquete": "PKG_RGSTRO_SNSTROS",
        "alias": "PAQUETE_QA_1",
        "etiqueta": "Registro",
        "titulo": "Registro de siniestros de arrendamientos",
        "funcionalidades": "F2 a F6, F8 a F12 y F15 a F17",
        "rol": "Orquesta el alta del aviso y es dueño de la transacción del guardado. Invoca a liquidación cuando un concepto lo requiere.",
        "op_preferida": "PRC_CONSULTAR_SOLICITUD",
        "tipos_salida": ("T_RESULTADO", "T_SALIDA_REGISTRO", "T_CONSULTA_SOLICITUD"),
        "imprime_resultado": {"PRC_REGISTRAR_SINIESTRO": "                       || ' siniestro=' || V_SAL.NMRO_SNSTRO"},
        "imprime_extra": {"PRC_CONSULTAR_SOLICITUD": (
            "  DBMS_OUTPUT.PUT_LINE('poliza=' || V_CON.NMRO_PLZA || ' tipo=' || V_CON.TIPO_POLIZA || ' mora=' || V_CON.FCHA_MRA",
            "                       || ' periodos=' || V_CON.PERIODOS || ' requiere_direccion=' || V_CON.REQUIERE_DIRECCION);")},
        "operaciones": {
            "PRC_CONSULTAR_SOLICITUD": {
                "corto": "Consultar", "nivel": "lectura", "salidas": ("T_CONSULTA_SOLICITUD", "T_RESULTADO"), "avisos": (),
                "requiere": ("P_USUARIO", "P_NMRO_SLCTUD", "P_CDGO_SUCURSAL", "P_CDGO_COMPANIA"),
                "plantilla": ("P_NMRO_SLCTUD", "P_CDGO_SUCURSAL", "P_CDGO_COMPANIA", "P_FCHA_AVISO")},
            "PRC_REGISTRAR_SINIESTRO": {
                "corto": "Registrar", "nivel": "ensayo", "salidas": ("T_SALIDA_REGISTRO", "T_RESULTADO"),
                "avisos": (("error", "Aunque el bloque termine en ROLLBACK, cada alta ensayada deja filas autónomas en CO532_AUD_DIST "
                                     "(integración CO532). No las borres tú: avisa al DBA para la limpieza."),),
                "requiere": ("P_USUARIO", "P_NMRO_SLCTUD", "P_CDGO_SUCURSAL", "P_CDGO_COMPANIA", "P_FCHA_AVISO", "P_FCHA_MRA"),
                "plantilla": ("P_NMRO_SLCTUD", "P_CDGO_SUCURSAL", "P_CDGO_COMPANIA", "P_FCHA_AVISO", "P_FCHA_MRA")},
            "PRC_ANULAR_SINIESTRO": {
                "corto": "Anular", "nivel": "ensayo", "salidas": ("T_RESULTADO",), "avisos": (),
                "requiere": ("P_USUARIO", "P_NMRO_SLCTUD", "P_FCHA_MRA", "P_NMRO_SNSTRO", "P_RAM_CDGO"),
                "plantilla": ("P_NMRO_SLCTUD", "P_FCHA_MRA", "P_NMRO_SNSTRO", "P_RAM_CDGO")},
            "PRC_BORRAR_CONCEPTO": {
                "corto": "Borrar concepto", "nivel": "ensayo", "salidas": ("T_RESULTADO",), "avisos": (),
                "requiere": ("P_USUARIO", "P_NMRO_SLCTUD", "P_FCHA_MRA", "P_NMRO_SNSTRO", "P_RAM_CDGO", "P_CNCPTO_VLOR"),
                "plantilla": ("P_NMRO_SLCTUD", "P_FCHA_MRA", "P_NMRO_SNSTRO", "P_RAM_CDGO", "P_CDGO_AMPRO", "P_CNCPTO_VLOR")},
        },
        "lectura": (
            ("RESULTADO codigo=… regla=…", "Resultado final de la operación. Compáralo con el esperado del caso."),
            ("[TRZ] === INICIO / === FIN", "Entrada y salida de la operación pública."),
            ("[TRZ] ANTES / DESPUES", "Llamada a un procedimiento, con las reglas RN que declara y el código con que quedó."),
            ("[TRZ] [PRC_X RN-..] rama …", "Rama tomada dentro de ese procedimiento (IF, ELSIF, ELSE, EXCEPTION)."),
            ("[TRZ] *** RECHAZO código regla", "Validación que rechazó: la regla de negocio que falló."),
            ("[TRZ] *** ADVERTENCIA", "Aviso que no detiene la operación (códigos 5xxx)."),
        ),
        "datos_notas": (
            "Los datos envejecen: una solicitud con alta confirmada ya no sirve para otra alta con la misma mora (da 1102, RN-025). "
            "Valida antes con las consultas del caso.",
            "Si un caso no devuelve lo esperado, revisa primero que el dato siga cumpliendo la condición descrita en el caso.",
            "Para devolver un siniestro de prueba no se borran filas: se anula con PRC_ANULAR_SINIESTRO.",
        ),
        "cuidados": (
            "Ejecuta solo en DEV. Nunca en STAGE ni en producción.",
            "Los ensayos de alta dejan filas en la bitácora autónoma CO532_AUD_DIST. La limpieza la hace el DBA.",
            "No uses tu usuario personal en los campos de auditoría: usa el que traen los bloques.",
        ),
    },
    {
        "corrida": "IRGSTROSNSTROS__PKG_LQDCN_SNSTROS",
        "paquete": "PKG_LQDCN_SNSTROS",
        "alias": "PAQUETE_QA_2",
        "etiqueta": "Liquidación",
        "titulo": "Liquidación de conceptos de siniestros de arrendamiento",
        "funcionalidades": "F13 y F14",
        "rol": "Calcula, cambia y borra la liquidación de los conceptos 01 y 02, valida la cuota y cambia el seguro por aumento del valor asegurado.",
        "op_preferida": None,
        "tipos_salida": ("T_RESULTADO",),
        "imprime_resultado": {},
        "imprime_extra": {},
        "operaciones": {
            "PRC_GENERAR_LIQUIDACION": _operacion_liquidacion(
                "Generar liquidación", "ensayo", _CONCEPTO + ("P_VLOR_AVSDO",), (_TRIGGERS_LIQUIDACION,)),
            "PRC_CAMBIAR_LIQUIDACION": _operacion_liquidacion(
                "Cambiar liquidación", "ensayo", _CONCEPTO + ("P_VLOR_AVSDO", "P_VLOR_AVSDO_PREVIO"), (_TRIGGERS_LIQUIDACION,)),
            "PRC_BORRAR_LIQUIDACION_CONCEPTO": _operacion_liquidacion(
                "Borrar liquidación", "ensayo", _CONCEPTO, (_TRIGGERS_LIQUIDACION,)),
            "PRC_VALIDAR_CUOTA": _operacion_liquidacion("Validar cuota", "ensayo", (), (_TRIGGERS_LIQUIDACION,)),
            "PRC_CAMBIAR_SEGURO": _operacion_liquidacion(
                "Cambiar seguro", "ensayo", _CONCEPTO + ("P_VLOR_AVSDO", "P_VLOR_AVSDO_PREVIO", "P_ADICIONALES"),
                (_NOVEDADES_COMMIT, _TRIGGERS_LIQUIDACION)),
            "PRC_VALIDAR_EDICION_CONCEPTO": _operacion_liquidacion(
                "Validar edición", "lectura", _CONCEPTO + ("P_VLOR_AVSDO",)),
        },
        "lectura": (
            ("RESULTADO [caso] codigo=C esperado=E regla=R => OK | FALLA",
             "Código que devolvió la operación contra el esperado del caso. Un caso con esperado INFO es exploratorio: se revisa a mano."),
            ("ANTES / DESPUES / BORRADO / GENERADO",
             "Filas por tabla (VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES, AMNTOS_SNSTROS, VLRES_SNSTROS) leídas en la misma sesión, antes del ROLLBACK."),
            ("FILA …", "Contenido de las filas de liquidación después de cada paso."),
            ("Sin líneas [TRZ]", "El cuerpo de este paquete no está instrumentado con trazas: la verificación sale de las tres líneas anteriores."),
        ),
        "datos_notas": (
            "Los datos envejecen: una solicitud cuyo valor avisado, conceptos o liquidación guardada cambió ya no cumple la condición del caso. "
            "Valida antes con las consultas del caso.",
            "Si un caso no devuelve lo esperado, revisa primero que el dato siga cumpliendo la condición descrita en el caso.",
            "Los bloques terminan en ROLLBACK, así que no hay nada que devolver. La excepción es la rama de cambio de seguro con aumento "
            "(PRC_NOVEDADES hace COMMIT propio), que no se ejecuta aquí.",
        ),
        "cuidados": (
            "Ejecuta solo en DEV. Nunca en STAGE ni en producción.",
            "Los triggers de AMNTOS_SNSTROS y VLRES_SNSTROS pueden dejar filas autónomas (como CO532_AUD_DIST en registro). "
            "Después de los bloques que escriben revisa las bitácoras y el CRM; la limpieza la hace el DBA.",
            "Corre primero los bloques que no escriben y después uno por uno los demás.",
            "No uses tu usuario personal en los campos de auditoría: usa el que traen los bloques.",
        ),
    },
)
