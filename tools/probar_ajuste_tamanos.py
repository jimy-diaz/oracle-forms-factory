"""Ensaya, sin escribir nada, el ajuste de tamaños que hace `generate` sobre las partes ya generadas de cada corrida.

Para cada corrida con `output/parts/` y `db_tamanos.json`: ensambla el cuerpo como lo hace `generate`, aplica
`fix_private_record_fields` e imprime los campos que cambiaría y cuántos hallazgos de "Tamaño de campos" quedan.

Uso: python tools/probar_ajuste_tamanos.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.config import RunParams  # noqa: E402
from factory.field_sizes import check_field_sizes, find_narrowing_copies, fix_private_record_fields, load_sizes  # noqa: E402
from factory.generate_guard import assembled_body, section_numbers  # noqa: E402

RUNS = Path(__file__).resolve().parent.parent / "runs"


def trial(run_dir: Path) -> None:
    """Ensayo de una corrida."""
    form, package = run_dir.name.split("__", 1)
    params = RunParams(forma=form, alcance=("F1",), paquete=package)
    sizes = load_sizes(run_dir)
    sections = section_numbers(params)
    spec_file = run_dir / "output" / f"{package}.pks"
    if sizes is None or not sections or not spec_file.exists():
        print(f"=== {run_dir.name}: sin partes, especificación o db_tamanos.json")
        return
    spec = spec_file.read_text(encoding="utf-8")
    body = assembled_body(params, sections)
    before, _ = check_field_sizes(spec, body, sizes)
    fixed, changes = fix_private_record_fields(spec, body, sizes)
    after, _ = check_field_sizes(spec, fixed, sizes)
    copies = find_narrowing_copies(spec, fixed, sizes)
    print(f"=== {run_dir.name}: hallazgos de tamaño {len(before)} -> {len(after)}; copias a campos más cortos tras ajustar: {len(copies)}")
    for change in changes:
        print(f"  ajusta {change['record']}.{change['campo']}: {change['antes']} -> {change['despues']}")
    for item in after + copies:
        print(f"  queda: {item}")


if __name__ == "__main__":
    for path in sorted(p for p in RUNS.iterdir() if p.is_dir()):
        trial(path)
