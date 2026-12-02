"""Dice qué pasos de `generate` (spec y sec_N) y `design` reutilizarían la caché y cuáles llamarían al agente.

Sin argumentos de escritura solo informa. Con `--registrar` anota en `.cache.json` el hash actual de los pasos indicados.
Úsalo únicamente cuando el artefacto ya refleja las entradas actuales (por ejemplo, una decisión del aprobador que ya se
llevó a mano al diseño y a output/parts): así el próximo `generate` no reescribe con el agente lo que ya está corregido.

Uso:
    python tools/cache_generate_estado.py --forma F --alcance A --paquete P
    python tools/cache_generate_estado.py --forma F --alcance A --paquete P --registrar design spec sec_6 sec_7
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.briefs import write_design_brief, write_section_brief, write_spec_brief  # noqa: E402
from factory.design_phase import DESIGN_FILE, _agent_for  # noqa: E402
from factory.generate_phase import AGENT_PROMPT, _dependencies  # noqa: E402
from factory.step_cache import StepCache, digest_of  # noqa: E402
from orchestrator import build_params, parse_args  # noqa: E402


def current_digests(params) -> dict[str, str]:
    """Hash que calcularían hoy `design` y `generate` para cada paso, escribiendo sus briefs como lo hacen esas fases."""
    design = json.loads((params.run_dir / DESIGN_FILE).read_text(encoding="utf-8"))
    rules = json.loads((params.run_dir / "rules.json").read_text(encoding="utf-8"))
    _, design_prompt = _agent_for(params)
    digests = {"design": digest_of(write_design_brief(params, rules), design_prompt),
               "spec": digest_of(write_spec_brief(params, design), AGENT_PROMPT)}
    for section in sorted({proc["seccion"] for proc in design["procedimientos"]}):
        brief = write_section_brief(params, design, rules, section)
        digests[f"sec_{section}"] = digest_of(brief, AGENT_PROMPT, *_dependencies(params, section))
    return digests


def main(argv: list[str]) -> int:
    """Informa el estado de la caché y, con --registrar, anota los pasos pedidos."""
    to_record = argv[argv.index("--registrar") + 1:] if "--registrar" in argv else []
    params = build_params(parse_args([*(argv[:argv.index("--registrar")] if to_record else argv), "--fase", "generate"]))
    cache_path = params.run_dir / ".cache.json"
    recorded = json.loads(cache_path.read_text(encoding="utf-8"))
    digests = current_digests(params)
    unknown = sorted(set(to_record) - set(digests))
    if unknown:
        raise SystemExit(f"Pasos desconocidos: {unknown}")
    cache = StepCache(cache_path)
    for step in to_record:
        cache.record(step, digests[step])
    recorded = json.loads(cache_path.read_text(encoding="utf-8"))
    for step, digest in digests.items():
        print(f"{step:7} {'reutiliza' if recorded.get(step) == digest else 'LLAMARIA AL AGENTE'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
