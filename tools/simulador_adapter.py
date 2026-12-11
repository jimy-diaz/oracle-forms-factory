"""Simulador local del adapter SAI para validar la coleccion de Postman con newman, sin tocar la base.

Responde el token y las llamadas v3 con lo que los casos ya obtuvieron en `pruebas_ejecutadas.json`, armado con las mismas
comprobaciones de `escenario_pruebas.json`. Solo prueba la coleccion (scripts, formatos y lectura de listas), no el paquete.
Cada request debe traer la cabecera `X-Caso` (genere la coleccion con `--con-cabecera-caso`).

Uso:
    python tools/simulador_adapter.py [--puerto 8765]
"""
import argparse
import json
import re
from datetime import date, timedelta
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

from generar_postman_api import DATE_TOKEN, LIST_FIELDS, RUN_DIR, date_offset, output_name, read_json

V3_PATH = "/ejecutor_sai/api/v3/database/adapter"


def resolve(value: object) -> object:
    """Convierte HOY, HOY+5 u HOY-10 en la fecha AAAA-MM-DD local."""
    if isinstance(value, str) and DATE_TOKEN.match(value):
        return (date.today() + timedelta(days=date_offset(value))).isoformat()
    return value


def scalar_value(check: dict) -> object:
    """Valor de una salida escalar que cumple la comprobacion."""
    if "igual" in check:
        return resolve(check["igual"])
    if "minimo" in check:
        return check["minimo"]
    if "maximo" in check:
        return check["maximo"]
    return "" if "nulo" in check else "x"


def apply_check(out: dict, lists: dict, check: dict) -> None:
    """Agrega a la respuesta lo que pide una comprobacion: salida escalar, conteo de lista o campo de un registro."""
    field = check["campo"]
    nested = re.match(r"^(\w+)\((\d+)\)\.(\w+)$", field)
    if nested:
        name, record, item = nested.groups()
        lists.setdefault(name, {}).setdefault(int(record), {})[LIST_FIELDS[name][1].index(item)] = scalar_value(check)
    elif field in LIST_FIELDS:
        count = int(scalar_value(check))
        lists.setdefault(field, {})
        for record in range(1, count + 1):
            lists[field].setdefault(record, {})
    else:
        out[output_name(field).lower()] = scalar_value(check)


def serialize(name: str, records: dict) -> str:
    """Lista de salida en el formato de la API: registros por `;` y campos por `|`."""
    width = len(LIST_FIELDS[name][1])
    lines = []
    for record in range(1, max(records) + 1):
        values = records.get(record, {})
        lines.append("|".join(str(values.get(pos, "x")) for pos in range(width)))
    return ";".join(lines)


def build_response(case_id: str, results: dict, cases: dict) -> dict:
    """Respuesta v3 plana de un caso, con claves en minuscula."""
    result, case = results[case_id], cases[case_id]
    code = result["obtenido"]
    out: dict = {"p_codigo": code, "p_estado": "OK" if code == 0 else "ERROR", "p_categoria": "OK" if code == 0 else "VALIDACION",
                 "p_mensaje": result.get("mensaje", ""), "p_regla": result.get("regla_obtenida"), "p_advertencias": ""}
    lists: dict = {}
    for check in case.get("comprobar", []):
        apply_check(out, lists, check)
    if result["esperado"] >= 5000 and code == 0:
        lists.setdefault("ADVERTENCIAS", {})[1] = {0: result["esperado"], 1: "aviso", 2: "RN"}
    for name, records in lists.items():
        out[LIST_FIELDS[name][0].lower()] = serialize(name, records)
    return {**out, "id_transaccion": f"sim-{case_id}"}


def make_handler(results: dict, cases: dict) -> type[BaseHTTPRequestHandler]:
    """Manejador HTTP que atiende el token y el endpoint v3."""
    class Handler(BaseHTTPRequestHandler):
        def _send(self, status: int, payload: dict) -> None:
            body = json.dumps(payload).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def do_POST(self) -> None:  # noqa: N802
            self.rfile.read(int(self.headers.get("Content-Length", 0)))
            if self.path.endswith("/oauth2/token"):
                self._send(200, {"access_token": "simulado", "expires_in": 3600})
            elif self.path.endswith(V3_PATH) and self.headers.get("X-Caso") in results:
                self._send(200, build_response(self.headers["X-Caso"], results, cases))
            else:
                self._send(422, {"codigo": "SIM0001", "mensaje": "ruta o caso desconocido"})

        def log_message(self, fmt: str, *args: object) -> None:
            return

    return Handler


def main() -> None:
    """Levanta el simulador hasta que se interrumpa."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--puerto", type=int, default=8765)
    port = parser.parse_args().puerto
    results = {row["caso"]: row for row in read_json(RUN_DIR / "pruebas_ejecutadas.json")}
    cases = {case["id"]: case for case in read_json(RUN_DIR / "escenario_pruebas.json")["casos"]}
    print(f"Simulador en http://127.0.0.1:{port} con {len(results)} casos")
    HTTPServer(("127.0.0.1", port), make_handler(results, cases)).serve_forever()


if __name__ == "__main__":
    main()
