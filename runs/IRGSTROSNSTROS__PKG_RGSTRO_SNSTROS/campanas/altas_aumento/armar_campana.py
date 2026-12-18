"""Arma campana.json de `altas_aumento` a partir de `altas_vigentes` (mismas tablas, invariantes y plantilla).

Objetivo: siniestros propios con aviso de aumento (SNA_DSCRPCION_ESTDO = 'A') para probar cambiar seguro con aumento en
liquidacion (RN-213, RN-214-A, RN-NEW-04, RN-NEW-13). El alta marca A en modo mixto: mora posterior al inicio del riesgo
vigente y anterior al inicio del amparo basico, con riesgo de recibos a la mora (PRC_RESOLVER_CARGA_VIGENTE).
Cadenas:
- A y B: alta mixta que queda abierta (siniestro propio para la campana de cambiar seguro).
- C y D: alta mixta y anulacion.
- E y F: alta con riesgo vigente normal y anulacion (E con 60 dias de desfase).
Uso: python -X utf8 armar_campana.py (desde la raiz de PoC_Factory)
"""
import copy
import json
from pathlib import Path

RUN = Path("runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas")
SOURCE = RUN / "altas_vigentes" / "campana.json"
TARGET = RUN / "altas_aumento" / "campana.json"
AVISO = "2026-12-17"
# Solicitudes nuevas del 2026-12-17 (tras DA-28, D-41): las de la corrida anterior quedaron con siniestros 2026101524 a
# 2026101529 y su liquidacion con el valor mensual (ver corrida_2026-12-17_siniestros_2026101524_a_29/).
# Mixtas (A a D): riesgo vigente desde antes de la mora, amparo basico desde 2026-11-01 y recibos a la mora, sin avisos
# ni deudas, 1 a 3 nits, sucursal con tarifa M. Vigentes (E, F): amparo basico anterior a la mora.
CHAINS = {  # letra: (solicitud, sucursal, mora, dias de desfase, pasos posteriores, rama)
    "A": (2620806, 2501, "2026-10-20", None, [], "mixto_abierto"),
    "B": (1328337, 513, "2026-10-20", None, [], "mixto_abierto"),
    "C": (1227729, 6612, "2026-10-20", None, ["anular"], "mixto_anulacion"),
    "D": (1682790, 6811, "2026-10-20", None, ["anular"], "mixto_anulacion"),
    "E": (11849741, 6811, "2026-10-30", 60, ["anular"], "vigente_anulacion"),
    "F": (7808410, 6811, "2026-10-30", None, ["anular"], "vigente_anulacion"),
}
MIXTO = {"A", "B", "C", "D"}


def instantiate(template: dict, source_letter: str, letter: str, case_id: str, parent: str | None, branch: str) -> dict:
    """Copia un caso de la campana de origen cambiando la letra de la cadena, el id, el padre y la rama."""
    text = json.dumps(template, ensure_ascii=False)
    text = text.replace(f"_{source_letter}}}}}", f"_{letter}}}}}").replace(f"caso:{source_letter}1.", f"caso:{letter}1.")
    case = json.loads(text)
    case["id"], case["rama"] = case_id, branch
    if parent:
        case["depende_de"] = parent
    else:
        case.pop("depende_de", None)
    if "espera_despues_de" in case:
        case["espera_despues_de"] = f"{letter}1"
    return case


def main() -> None:
    """Escribe campana.json."""
    source = json.loads(SOURCE.read_text(encoding="utf-8"))
    by_id = {case["id"]: case for case in source["casos"]}
    alta_template, anular_template = by_id["A1"], by_id["E2"]
    cases = []
    variables = {"usuario": source["variables"]["usuario"], "aviso": AVISO}
    for letter, (request, branch_office, mora, days, steps, branch) in CHAINS.items():
        variables.update({f"sol_{letter}": str(request), f"suc_{letter}": str(branch_office), f"mora_{letter}": mora})
        alta = instantiate(alta_template, "A", letter, f"{letter}1", None, branch)
        # El adapter exige todos los parametros de la firma (ADAP0004 si falta uno): sin desfase va null, nunca se quita la clave.
        alta["parametros"]["p_dias_dsfse"] = days
        alta["descripcion"] = ("Alta en modo mixto (riesgo vigente sin amparo basico a la mora y recibos a la mora): el aviso queda con aumento (A)."
                               if letter in MIXTO else "Alta con riesgo vigente" + (" y 60 dias de desfase." if days else "."))
        alta["esperado"] = {"codigo": 0, "mensaje": "Siniestro registrado", "advertencias": ["5020"]}
        cases.append(alta)
        last = f"{letter}1"
        for number, step in enumerate(steps, start=2):
            case = instantiate(anular_template, "E", letter, f"{letter}{number}", last, branch)
            cases.append(case)
            last = case["id"]
    order = {"PRC_REGISTRAR_SINIESTRO_API": 0, "PRC_BORRAR_CONCEPTO_API": 1, "PRC_ANULAR_SINIESTRO_API": 2}
    cases.sort(key=lambda case: order[case["operacion"]])
    campaign = copy.deepcopy(source)
    # sin borrados de concepto en esta campana: la invariante del concepto borrado no tiene sus binds
    kept = [inv for inv in source["invariantes"] if "cncpto" not in inv["sql"]]
    campaign["invariantes"] = kept + [{
        "nombre": "aviso_con_aumento_en_mixto", "requiere_exito": ["PRC_REGISTRAR_SINIESTRO_API"], "severidad": "revisar",
        "descripcion": "Cadenas mixtas (A a D): el alta deja el aviso con aumento (SNA_DSCRPCION_ESTDO = 'A'). En E y F da 0 a proposito.",
        "sql": "SELECT COUNT(*) FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = :sin AND SNA_RAM_CDGO = :ram AND SNA_DSCRPCION_ESTDO = 'A'",
        "esperado": {"op": ">=", "valor": 0}}, {
        "nombre": "liquidacion_con_valor_diario", "requiere_exito": ["PRC_REGISTRAR_SINIESTRO_API"], "severidad": "defecto",
        "descripcion": ("D-41: con tarifa M cada liquidacion guarda el valor diario (MENOR_VLOR / 30, RN-219-A). Un valor por 30 que "
                        "supera el avisado del aviso es un valor mensual."),
        "sql": ("SELECT COUNT(*) FROM VLRES_LQDCION v INNER JOIN LQDCNES_DTLLE d ON d.LQT_NMRO_SLCTUD = v.VLQ_NMRO_SLCTUD "
                "AND d.LQT_TPO_LQDCION = v.VLQ_TPO_LQDCION AND d.LQT_PRDO = v.VLQ_PRDO AND d.LQT_SERIE = v.VLQ_SERIE "
                "AND d.LQT_RAM_CDGO = v.VLQ_RAM_CDGO INNER JOIN AVSOS_SNSTROS s ON s.SNA_NMRO_SNSTRO = d.LQT_NMRO_SNSTRO "
                "AND s.SNA_RAM_CDGO = d.LQT_RAM_CDGO WHERE d.LQT_NMRO_SNSTRO = :sin AND d.LQT_RAM_CDGO = :ram "
                "AND v.VLQ_ORGEN = 'G' AND v.VLQ_VLOR * 30 > s.SNA_VLOR_AVSDO + 1"),
        "esperado": {"op": "=", "valor": 0}}]
    campaign.update({
        "nombre": "altas_aumento", "variables": variables, "casos": cases,
        "descripcion": ("Altas en modo mixto que dejan el aviso con aumento (A) para probar cambiar seguro con aumento en liquidacion, mas altas "
                        "vigentes con anulacion. A y B quedan abiertos; C a F se anulan."),
    })
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    TARGET.write_text(json.dumps(campaign, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(len(cases), "casos:", [case["id"] for case in cases])


if __name__ == "__main__":
    main()
