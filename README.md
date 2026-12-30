# AIOps Backup KEDB (`aiops_backup_kedb`)

Base de conhecimento unificada (**KEDB — Known Error Database**) em **PostgreSQL 19** para triagem automatizada de logs de backup, correlação de falhas multi-ferramenta e redução de **MTTR**.

O projeto combina ingestão de logs brutos, normalização de incidentes e roteamento híbrido entre correspondência exata no catálogo (`MATCH_KEDB`) e encaminhamento de erros inéditos para análise assistida por IA (`FALLBACK_IA`).

---

## 🎯 Objetivo

Em ambientes corporativos de backup, falhas recorrentes consomem tempo operacional até serem diagnosticadas. Este repositório demonstra uma arquitetura prática e reprodutível para:

1. **Centralizar** códigos de erro conhecidos de múltiplas ferramentas (atualmente **IBM Storage Protect / TSM** e **Veeam**).
2. **Correlacionar** automaticamente incidentes recebidos com causa provável, severidade, ação recomendada e necessidade de abertura de chamado.
3. **Preservar** falhas desconhecidas via `LEFT JOIN`, direcionando-as para a rota `FALLBACK_IA` sem descartar nenhum evento.

---

## 🏗️ Arquitetura em Camadas

O banco `aiops_backup_kedb` é organizado em 4 schemas:

| Schema | Tabela / View | Função |
| :--- | :--- | :--- |
| `raw` | `raw.logs_ingestao_bruta` | Armazena payloads brutos (`JSONB`) e metadados do arquivo de origem. |
| `core` | `core.incidentes_backup` | Registra incidentes normalizados (`data_evento`, `ferramenta`, `no_cliente`, `codigo_erro`, `severidade`, `mensagem`, `hash_mensagem`). |
| `catalogo` | `catalogo.base_erros` | KEDB curada com resumo, causa provável, ação recomendada e flag `exige_chamado`. |
| `ai` | `ai.vw_triagem_incidentes` | View de consumo que cruza `core` + `catalogo` e define a coluna `rota_triagem` (`MATCH_KEDB` ou `FALLBACK_IA`). |

---

## 📂 Estrutura do Repositório

```text
aiops_backup_kedb/
├── sql/
│   ├── 01_schema.sql          # DDL completo (schemas, tabelas, índices e constraints)
│   └── 02_views.sql           # View ai.vw_triagem_incidentes
├── scripts/
│   ├── parse_ibm_erros.py     # Parser Python para códigos de erro IBM Storage Protect (TSM)
│   ├── parse_veeam_kb.py      # Parser Python para artigos KB oficiais do Veeam
│   ├── seed_ibm.sql           # Carga inicial do catálogo IBM/TSM (10 códigos)
│   ├── seed_veeam_kb.sql      # Carga inicial do catálogo Veeam (KB4993)
│   └── reset_tests.sql        # Limpeza seletiva de incidentes sintéticos de teste
├── samples/                   # (Opcional) Amostras sanitizadas de entrada
│   ├── erros_ibm.txt
│   └── veeam_kb.html
└── README.md