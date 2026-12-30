import re
from pathlib import Path

entrada = Path("data/erros_ibm.txt").read_text(encoding="utf-8")

# Divide blocos começando por um código tipo ANE4003E, ANR1234W, ANS1009E
padrao_bloco = re.compile(
    r"(?m)^(?P<codigo>(?:ANE|ANR|ANS|API|IO)[A-Z0-9_-]*[EWI]?)\s+(?P<resumo>.+?)$"
)

matches = list(padrao_bloco.finditer(entrada))
linhas_sql = [
    "-- Gerado automaticamente a partir de erros_ibm.txt",
    "INSERT INTO catalogo.base_erros",
    "    (ferramenta, codigo_erro, severidade, resumo, causa_provavel, acao_recomendada, exige_chamado)",
    "VALUES",
]

valores = []

def extrair_secao(texto: str, nome: str) -> str:
    m = re.search(
        rf"(?is)\b{nome}\b\s*(.*?)(?=\b(?:Explanation|System action|User response)\b|$)",
        texto,
    )
    if not m:
        return ""
    return re.sub(r"\s+", " ", m.group(1)).strip()

def map_severidade(codigo: str) -> str:
    ultima = codigo[-1].upper()
    if ultima == "E":
        return "critico"
    if ultima == "W":
        return "alerta"
    return "info"

def esc(valor: str) -> str:
    return valor.replace("'", "''")

for i, m in enumerate(matches):
    codigo = m.group("codigo").strip()
    resumo = re.sub(r"\s+", " ", m.group("resumo")).strip()
    inicio = m.end()
    fim = matches[i + 1].start() if i + 1 < len(matches) else len(entrada)
    corpo = entrada[inicio:fim]

    explanation = extrair_secao(corpo, "Explanation")
    system_action = extrair_secao(corpo, "System action")
    user_response = extrair_secao(corpo, "User response")

    acao = " | ".join(p for p in [user_response, system_action] if p)
    severidade = map_severidade(codigo)
    exige_chamado = "TRUE" if severidade == "critico" else "FALSE"

    valores.append(
        f"    ('tsm', '{esc(codigo)}', '{severidade}', '{esc(resumo)}', "
        f"'{esc(explanation)}', '{esc(acao)}', {exige_chamado})"
    )

if not valores:
    raise SystemExit("Nenhum bloco encontrado. Confira o formato do erros_ibm.txt.")

linhas_sql.append(",\n".join(valores))
linhas_sql.append(
    "ON CONFLICT (ferramenta, codigo_erro) DO UPDATE SET\n"
    "    severidade = EXCLUDED.severidade,\n"
    "    resumo = EXCLUDED.resumo,\n"
    "    causa_provavel = EXCLUDED.causa_provavel,\n"
    "    acao_recomendada = EXCLUDED.acao_recomendada,\n"
    "    atualizado_em = NOW();"
)

Path("seed_ibm.sql").write_text("\n".join(linhas_sql) + "\n", encoding="utf-8")
print(f"Gerado seed_ibm.sql com {len(valores)} registros.")