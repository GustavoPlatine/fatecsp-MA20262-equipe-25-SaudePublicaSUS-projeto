SELECT 'Linhas fHosp' AS item, 27 AS esperado,
       (SELECT COUNT(*) FROM internacao_uf) AS banco
UNION ALL SELECT 'Linhas fCID', 3672, (SELECT COUNT(*) FROM obito_causa_uf)
UNION ALL SELECT 'Causas distintas', 136, (SELECT COUNT(*) FROM causa)
UNION ALL SELECT 'UFs no cadastro', 27, (SELECT COUNT(*) FROM uf)
UNION ALL SELECT 'Soma internações', 9733567, (SELECT SUM(internacoes) FROM internacao_uf)
UNION ALL SELECT 'Soma óbitos hospitalares', 412687, (SELECT SUM(obitos) FROM internacao_uf)
UNION ALL SELECT 'Soma valor total', 18485821742.54,
       (SELECT ROUND(SUM(valor_total), 2) FROM internacao_uf)
UNION ALL SELECT 'Soma óbitos CID (capítulos)', 912010,
       (SELECT SUM(o.obitos) FROM obito_causa_uf o
        JOIN causa c ON c.id_causa = o.id_causa WHERE c.nivel = 'Capítulo')
UNION ALL SELECT 'UFs sem internação', 0,
       (SELECT COUNT(*) FROM uf WHERE sigla NOT IN (SELECT sigla FROM internacao_uf))
UNION ALL SELECT 'Óbitos com sigla inexistente', 0,
       (SELECT COUNT(*) FROM obito_causa_uf WHERE sigla NOT IN (SELECT sigla FROM uf));