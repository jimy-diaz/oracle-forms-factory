"""Control "Longitud de constantes": un literal más largo que su `VARCHAR2(n)` falla con ORA-06502 al instanciar el paquete.

Compila sin error, así que solo se ve al ejecutar. Soporta:
- `NOMBRE [CONSTANT] VARCHAR2(n [BYTE|CHAR]) := 'literal';`, con comillas escapadas (`''`) y literales `q'[...]'`;
- varios literales unidos con `||` (se suman);
- `CHAR(n)`, `NVARCHAR2(n)` y `NCHAR(n)`.

Unidad de medida: bytes UTF-8 salvo que se declare `CHAR` o el tipo sea `NVARCHAR2`/`NCHAR` (caracteres). Si el valor de una
`CONSTANT` no es solo literales (una función, otra constante, `TO_CHAR(...)`), no se puede evaluar y se informa como "no verificable".
"""
import re

from factory.plsql_facts import mask_code

_QUOTED = r"(?:[nN]?[qQ]'(?:\[.*?\]|\{.*?\}|\(.*?\)|<.*?>)'|'(?:[^']|'')*')"
# El valor termina en `;`, en una coma de nivel superior (siguiente campo de un RECORD) o en `)` que cierra la lista.
CONSTANT_RE = re.compile(
    r"(?:^|,)[ \t]*(\w+)[ \t]+(CONSTANT[ \t]+)?(VARCHAR2|NVARCHAR2|CHAR|NCHAR)[ \t]*\([ \t]*(\d+)(?:[ \t]+(BYTE|CHAR))?[ \t]*\)[ \t]*:="
    rf"((?:{_QUOTED}|\((?:[^()']|{_QUOTED})*\)|[^;,'()])*)(?=[;,)])",
    re.MULTILINE | re.IGNORECASE | re.DOTALL,
)
TERM_RE = re.compile(
    r"\s*(?:[nN]?[qQ]'(?:\[(.*?)\]|\{(.*?)\}|\((.*?)\)|<(.*?)>)'|[nN]?'((?:[^']|'')*)')\s*",
    re.DOTALL,
)
CHARACTER_TYPES = frozenset({"NVARCHAR2", "NCHAR"})
SHORT_VALUE = 40


def evaluate_literal(text: str) -> str | None:
    """Valor de una expresión formada solo por literales de texto unidos con `||`; None si tiene otra cosa."""
    parts: list[str] = []
    position = 0
    while True:
        term = TERM_RE.match(text, position)
        if not term:
            return None
        quoted = term.group(5)
        parts.append(quoted.replace("''", "'") if quoted is not None else next(group for group in term.groups()[:4] if group is not None))
        position = term.end()
        if position >= len(text):
            return "".join(parts)
        if not text.startswith("||", position):
            return None
        position += 2


def _short(text: str) -> str:
    """Valor en una sola línea y acotado, para el mensaje."""
    flat = " ".join(text.split())
    return flat if len(flat) <= SHORT_VALUE else flat[:SHORT_VALUE] + "..."


def check_constant_lengths(spec: str, body: str) -> tuple[list[str], list[str]]:
    """Constantes de texto cuyo valor no cabe en su tipo.

    Returns:
        (hallazgos, no verificables): los hallazgos fallan al instanciar el paquete; los no verificables son valores que
        no son solo literales y que, por tanto, no se pudieron medir.
    """
    findings: list[str] = []
    unverifiable: list[str] = []
    for text in (spec, body):
        for name, constant, kind, size, semantic, raw in CONSTANT_RE.findall(mask_code(text)[0]):
            value = evaluate_literal(raw.strip())
            if value is None:
                if constant and raw.strip().upper() != "NULL":  # una variable con expresión se calcula al ejecutar: no es una constante a medir
                    unverifiable.append(f"{name}: valor no evaluable ({_short(raw)}); no se comprobó que quepa en {kind.upper()}({size})")
                continue
            by_characters = semantic.upper() == "CHAR" or kind.upper() in CHARACTER_TYPES
            length = len(value) if by_characters else len(value.encode("utf-8"))
            if length > int(size):
                declared = f"{kind.upper()}({size}{' CHAR' if semantic.upper() == 'CHAR' else ''})"
                findings.append(f"{name}: el literal mide {length} {'caracteres' if by_characters else 'bytes'} y se declara {declared}")
    return findings, unverifiable
