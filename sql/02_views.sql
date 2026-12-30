CREATE OR REPLACE VIEW ai.vw_triagem_incidentes AS
SELECT
    i.id AS incidente_id,
    i.data_evento,
    i.ferramenta,
    i.no_cliente,
    i.codigo_erro,
    i.severidade AS sev_incidente,
    CASE
        WHEN c.id IS NOT NULL THEN 'MATCH_KEDB'
        ELSE 'FALLBACK_IA'
    END AS rota_triagem,
    c.resumo,
    c.causa_provavel,
    c.acao_recomendada,
    COALESCE(c.exige_chamado, TRUE) AS exige_chamado,
    i.mensagem,
    i.estado
FROM core.incidentes_backup i
LEFT JOIN catalogo.base_erros c
       ON c.ferramenta = i.ferramenta
      AND c.codigo_erro = i.codigo_erro;