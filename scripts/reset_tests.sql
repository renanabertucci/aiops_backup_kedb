BEGIN;

DELETE FROM core.incidentes_backup
WHERE hash_mensagem IN (
    md5('veeam|KB4993|m365_graph_403'),
    md5('veeam|VEEAM_9999E|fallback_test')
);

DELETE FROM raw.logs_ingestao_bruta
WHERE ferramenta = 'veeam'
  AND arquivo_origem = 'm365_backup_test.log';

COMMIT;