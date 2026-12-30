-- Gerado a partir de artigos KB do Veeam (sem rodapé/menus)
INSERT INTO catalogo.base_erros
    (ferramenta, codigo_erro, severidade, resumo, causa_provavel, acao_recomendada, exige_chamado)
VALUES
    ('veeam', 'KB4993', 'info', 'KB4993: Veeam Support Knowledge Base', 'Consultar Cause no artigo oficial da KB.', 'Consultar Solution no artigo oficial da KB.', FALSE)
ON CONFLICT (ferramenta, codigo_erro) DO UPDATE SET
    severidade = EXCLUDED.severidade,
    resumo = EXCLUDED.resumo,
    causa_provavel = EXCLUDED.causa_provavel,
    acao_recomendada = EXCLUDED.acao_recomendada,
    exige_chamado = EXCLUDED.exige_chamado,
    atualizado_em = NOW();
