import html
import re
import sys
from pathlib import Path

MARCADORES_CORTE = [
    r"Get weekly article updates",
    r"Go to the resources library",
    r"Explore & Discover",
    r"White Papers",
    r"Solution Briefs",
    r"Analyst Reports",
    r"PRODUCT DEMOS",
    r"Upcoming Product Demos",
    r"On-Demand Product Demo",
    r"Privacy Notice",
    r"Cookie Policy",
    r"All rights reserved",
]

SECOES_FIM = [
    "Cause",
    "Solution",
    "Resolution",
    "Workaround",
    "More Information",
    "References",
    "Related Articles",
    "Additional Information",
]

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"
SCRIPTS_DIR = Path(__file__).resolve().parent


def cortar_ruido_global(texto: str) -> str:
    padrao = re.compile(
        r"(?im)^(?:\s*(?:" + "|".join(re.escape(m) for m in MARCADORES_CORTE) + r")\b.*)$"
    )
    m = padrao.search(texto)
    if m:
        texto = texto[: m.start()]
    return texto


def limpar_html_para_texto(raw_html: str) -> str:
    # Tenta isolar o miolo principal se o HTML tiver tags <article> ou <main>
    m_main = re.search(r"(?is)<(?:article|main)\b[^>]*>(.*?)</(?:article|main)>", raw_html)
    base = m_main.group(1) if m_main else raw_html

    base = re.sub(r"(?is)<(script|style|noscript|nav|header|footer|aside).*?>.*?</\1>", "\n", base)
    base = re.sub(r"(?i)</?(p|div|li|h1|h2|h3|h4|tr|br|pre|code)[^>]*>", "\n", base)
    base = re.sub(r"(?s)<[^>]+>", " ", base)
    base = html.unescape(base)

    linhas = [re.sub(r"[ \t]+", " ", l).strip() for l in base.splitlines()]
    linhas = [l for l in linhas if l]
    texto = "\n".join(linhas)
    return cortar_ruido_global(texto)


def extrair_secao(texto: str, cabecalho: str, proximos: list[str]) -> str:
    prox = "|".join(re.escape(p) for p in proximos)
    padrao = re.compile(
        rf"(?im)^\s*{re.escape(cabecalho)}\s*:?\s*$\n(.*?)(?=^\s*(?:{prox})\s*:?\s*$|\Z)",
        re.DOTALL | re.MULTILINE,
    )
    m = padrao.search(texto)
    if not m:
        return ""
    trecho = m.group(1).strip()
    trecho = cortar_ruido_global(trecho)
    trecho = re.sub(r"\n{2,}", "\n", trecho).strip()
    return re.sub(r"[ \t]+", " ", trecho)


def esc(valor: str) -> str:
    return valor.replace("'", "''")


def extrair_titulo(linhas: list[str], codigo_erro: str) -> str:
    ignorar = (
        "kb id",
        "product:",
        "published:",
        "last modified:",
        "print",
        "subscribe",
        "get weekly",
        "home",
        "support",
        "knowledge base",
    )
    for linha in linhas[:25]:
        low = linha.lower()
        if any(low.startswith(p) for p in ignorar):
            continue
        if len(linha) >= 15 and not linha.isupper():
            return linha
    return codigo_erro


def parse_arquivo(caminho: Path) -> dict:
    conteudo = caminho.read_text(encoding="utf-8", errors="replace")
    if caminho.suffix.lower() in (".html", ".htm"):
        texto = limpar_html_para_texto(conteudo)
    else:
        texto = cortar_ruido_global(conteudo)

    m_kb = re.search(r"(?i)\bKB\s*ID[:\s]+(\d+)", texto)
    if not m_kb:
        m_kb = re.search(r"(?i)\bKB(\d{3,6})\b", caminho.stem)
    codigo_erro = f"KB{m_kb.group(1)}" if m_kb else caminho.stem.upper()

    linhas = [l.strip() for l in texto.splitlines() if l.strip()]
    titulo = extrair_titulo(linhas, codigo_erro)
    resumo = titulo if titulo.startswith(codigo_erro) else f"{codigo_erro}: {titulo}"

    causa = extrair_secao(texto, "Cause", [s for s in SECOES_FIM if s != "Cause"])
    solucao = extrair_secao(texto, "Solution", [s for s in SECOES_FIM if s != "Solution"])
    if not solucao:
        solucao = extrair_secao(texto, "Resolution", [s for s in SECOES_FIM if s != "Resolution"])

    combinado = f"{resumo} {causa}".lower()
    if any(k in combinado for k in ("403", "error", "fails", "failed", "forbidden")):
        severidade, exige_chamado = "critico", "TRUE"
    elif "warning" in combinado:
        severidade, exige_chamado = "alerta", "FALSE"
    else:
        severidade, exige_chamado = "info", "FALSE"

    return {
        "codigo_erro": codigo_erro,
        "severidade": severidade,
        "resumo": resumo[:250],
        "causa": causa or "Consultar Cause no artigo oficial da KB.",
        "solucao": solucao or "Consultar Solution no artigo oficial da KB.",
        "exige_chamado": exige_chamado,
    }


def resolver_entrada(arg: str) -> Path:
    p = Path(arg)
    if p.exists():
        return p
    alt = BASE_DIR / p
    return alt if alt.exists() else p


def main() -> None:
    if len(sys.argv) > 1:
        arquivos = [resolver_entrada(a) for a in sys.argv[1:]]
    else:
        arquivos = sorted(DATA_DIR.glob("kb_*.*"))
        if not arquivos:
            arquivos = [
                p for p in (DATA_DIR / "veeam_kb.html", DATA_DIR / "veeam_kb.txt")
                if p.exists()
            ]

    if not arquivos:
        raise SystemExit(
            "Informe o ficheiro da KB. Ex.: python scripts/parse_veeam_kb.py data/veeam_kb.html"
        )

    registros = []
    for arq in arquivos:
        if not arq.exists():
            continue
        reg = parse_arquivo(arq)
        # Proteção extra contra captura acidental de menus enormes
        if len(reg["solucao"]) > 4000:
            reg["solucao"] = reg["solucao"][:4000].rsplit(" ", 1)[0] + "..."
        registros.append(reg)

    if not registros:
        raise SystemExit("Nenhum ficheiro válido encontrado.")

    valores = [
        f"    ('veeam', '{esc(r['codigo_erro'])}', '{esc(r['severidade'])}', '{esc(r['resumo'])}', "
        f"'{esc(r['causa'])}', '{esc(r['solucao'])}', {r['exige_chamado']})"
        for r in registros
    ]

    sql = [
        "-- Gerado a partir de artigos KB do Veeam (sem rodapé/menus)",
        "INSERT INTO catalogo.base_erros",
        "    (ferramenta, codigo_erro, severidade, resumo, causa_provavel, acao_recomendada, exige_chamado)",
        "VALUES",
        ",\n".join(valores),
        "ON CONFLICT (ferramenta, codigo_erro) DO UPDATE SET",
        "    severidade = EXCLUDED.severidade,",
        "    resumo = EXCLUDED.resumo,",
        "    causa_provavel = EXCLUDED.causa_provavel,",
        "    acao_recomendada = EXCLUDED.acao_recomendada,",
        "    exige_chamado = EXCLUDED.exige_chamado,",
        "    atualizado_em = NOW();",
    ]

    saida = SCRIPTS_DIR / "seed_veeam_kb.sql"
    saida.write_text("\n".join(sql) + "\n", encoding="utf-8")
    print(f"Gerado {saida.relative_to(BASE_DIR)} com {len(registros)} KB(s).")


if __name__ == "__main__":
    main()