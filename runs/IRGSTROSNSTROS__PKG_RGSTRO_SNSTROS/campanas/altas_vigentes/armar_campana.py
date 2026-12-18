"""Arma campana.json de `altas_vigentes` a partir de la campaña `ciclo_siniestro` (mismas tablas, invariantes y plantilla).

Seis cadenas sobre solicitudes con riesgo vigente (poliza colectiva tipo C, canon y cuota vigentes, sin avisos ni deudas):
- A, B y C: solo el alta. Los siniestros quedan abiertos como siniestros propios para la campaña de cambiar seguro de liquidacion.
- D: alta con 60 dias de desfase, borrado del concepto RE02 y anulacion.
- E: alta y anulacion.
- F: alta con 60 dias de desfase y anulacion.
Las anulaciones esperan 360 s despues del alta (el caso de cobranza lo crea un job tras el COMMIT) y en el ensayo dan 1301.
Uso: python -X utf8 armar_campana.py (desde la raiz de PoC_Factory)
"""
import copy
import json
from pathlib import Path

RUN = Path("runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/campanas")
SOURCE = RUN / "ciclo_siniestro" / "campana.json"
TARGET = RUN / "altas_vigentes" / "campana.json"
MORA = "2026-10-30"
AVISO = "2026-12-16"
CHAINS = {  # letra: (solicitud, sucursal, dias de desfase, pasos posteriores)
    "A": (11622156, 6811, None, []),
    "B": (12313540, 6612, None, []),
    "C": (12402741, 7610, None, []),
    "D": (10629222, 7610, 60, ["borrar", "anular"]),
    "E": (11913919, 6811, None, ["anular"]),
    "F": (11821175, 513, 60, ["anular"]),
}
EXTRA_ANULAR_TABLES = {"DTLLE_MVNTOS_RSRVA", "LQDCNES_DTLLE_BK", "LQDCNES_DTLLE_IMG"}
ANULAR_INVARIANTS = [
    {"nombre": "reserva_liberada_al_anular", "requiere_exito": ["PRC_ANULAR_SINIESTRO_API"], "severidad": "defecto",
     "descripcion": "Despues de anular, ningun movimiento de reserva del siniestro queda con reserva sin liberar.",
     "sql": "SELECT COUNT(*) FROM MVNTOS_RSRVA WHERE MRE_NMRO_SNSTRO = :sin AND MRE_NMRO_ITEM = :sol AND NVL(MRE_VLOR_LBRDO, 0) <> NVL(MRE_VLOR_RSRVA, 0)", "esperado": {"op": "=", "valor": 0}},
    {"nombre": "liquidacion_anulada_al_anular", "requiere_exito": ["PRC_ANULAR_SINIESTRO_API"], "severidad": "defecto",
     "descripcion": "Despues de anular, las liquidaciones del siniestro quedan en estado 02 (RN-234-D).",
     "sql": "SELECT COUNT(*) FROM LQDCNES_DTLLE WHERE LQT_NMRO_SNSTRO = :sin AND LQT_NMRO_SLCTUD = :sol AND LQT_ESTDO_LQDCION <> '02'", "esperado": {"op": "=", "valor": 0}},
    {"nombre": "aviso_anulado_al_anular", "requiere_exito": ["PRC_ANULAR_SINIESTRO_API"], "severidad": "defecto",
     "descripcion": "Despues de anular, el aviso queda en estado de siniestro 06 y de pago 02 (RN-234-A).",
     "sql": "SELECT COUNT(*) FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = :sin AND SNA_RAM_CDGO = :ram AND (SNA_ESTDO_SNSTRO <> '06' OR SNA_ESTDO_PGO <> '02')", "esperado": {"op": "=", "valor": 0}},
]

BRANCH = {"A": "vigente_base", "B": "vigente_base", "C": "vigente_base", "D": "vigente_desfase", "F": "vigente_desfase", "E": "vigente_anulacion"}


def instantiate(template: dict, letter: str, case_id: str, parent: str | None, branch: str) -> dict:
    """Copia un caso de la campaña de origen cambiando la letra de la cadena, el id, el padre y la rama."""
    text = json.dumps(template, ensure_ascii=False)
    text = text.replace("_A}}", f"_{letter}}}}}").replace("caso:A1.", f"caso:{letter}1.")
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
    cases = []
    variables = {"usuario": source["variables"]["usuario"], "aviso": AVISO}
    for letter, (request, branch_office, days, steps) in CHAINS.items():
        variables.update({f"sol_{letter}": str(request), f"suc_{letter}": str(branch_office), f"mora_{letter}": MORA})
        alta = instantiate(by_id["A1"], letter, f"{letter}1", None, BRANCH[letter])
        alta["descripcion"] = ("Alta con riesgo vigente (carga automatica de 01 y 02 del seguro)" + (", con 60 dias de desfase digitados (RE01 y RE02)." if days else "."))
        alta["esperado"] = {"codigo": 0, "mensaje": "Siniestro registrado", "advertencias": ["5020"]}
        if days:
            alta["parametros"]["p_dias_dsfse"] = days
        cases.append(alta)
        last = f"{letter}1"
        for step in steps:
            number = len(cases) and sum(1 for case in cases if case["id"].startswith(letter)) + 1
            template = by_id["A2"] if step == "borrar" else by_id["A3"]
            case = instantiate(template, letter, f"{letter}{number}", last, BRANCH[letter])
            if step == "anular":
                # Con riesgo vigente la anulacion libera la reserva (DTLLE_MVNTOS_RSRVA) y anula la liquidacion (copias BK e IMG de LQDCNES_DTLLE):
                # efectos que el ensayo no puede predecir porque el caso de cobranza no existe antes del COMMIT. Se comprueban con las invariantes.
                case["solo_commit_tablas"] = sorted(set(case.get("solo_commit_tablas", [])) | EXTRA_ANULAR_TABLES)
            cases.append(case)
            last = case["id"]
    # primero todas las altas, luego borrados y al final las anulaciones (el job de cobranza corre mientras newman sigue)
    order = {"PRC_REGISTRAR_SINIESTRO_API": 0, "PRC_BORRAR_CONCEPTO_API": 1, "PRC_ANULAR_SINIESTRO_API": 2}
    cases.sort(key=lambda case: order[case["operacion"]])
    campaign = copy.deepcopy(source)
    campaign.update({
        "nombre": "altas_vigentes", "variables": variables, "casos": cases,
        "descripcion": ("Altas con riesgo vigente (D-8, D-23 y D-24 corregidos) en 3 ramas: altas que quedan abiertas como siniestros propios para cambiar "
                        "seguro de liquidacion (A, B y C), alta con desfase, borrado de RE02 y anulacion (D y F) y alta con anulacion (E)."),
    })
    campaign["invariantes"] = campaign["invariantes"] + ANULAR_INVARIANTS
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    TARGET.write_text(json.dumps(campaign, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(len(cases), "casos:", [case["id"] for case in cases])


if __name__ == "__main__":
    main()
