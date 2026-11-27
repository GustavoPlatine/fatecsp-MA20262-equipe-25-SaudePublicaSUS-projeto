SELECT u.nome                                  AS uf,
       u.regiao,
       i.internacoes,
       ROUND(i.valor_total, 2)                 AS valor_total,
       ROUND(i.valor_total / i.internacoes, 2) AS custo_medio
FROM internacao_uf i
JOIN uf u ON u.sigla = i.sigla
ORDER BY custo_medio DESC
LIMIT 10;

SELECT u.nome                                           AS uf,
       ROUND(i.obitos * 100.0 / i.internacoes, 2)       AS taxa_uf,
       ROUND(br.taxa_brasil, 2)                         AS taxa_brasil,
       ROUND(i.obitos * 100.0 / i.internacoes - br.taxa_brasil, 2) AS diferenca,
       CASE WHEN i.obitos * 100.0 / i.internacoes > br.taxa_brasil
            THEN 'Acima da média' ELSE 'Abaixo da média' END AS situacao
FROM internacao_uf i
JOIN uf u ON u.sigla = i.sigla
CROSS JOIN (SELECT SUM(obitos) * 100.0 / SUM(internacoes) AS taxa_brasil
            FROM internacao_uf) br
ORDER BY taxa_uf DESC;

SELECT u.regiao,
       COUNT(*)                                                 AS qtd_ufs,
       SUM(i.internacoes)                                       AS internacoes,
       ROUND(SUM(i.valor_total) / SUM(i.internacoes), 2)        AS custo_medio,
       ROUND(SUM(i.dias_permanencia) * 1.0 / SUM(i.internacoes), 2) AS media_permanencia,
       ROUND(SUM(i.obitos) * 100.0 / SUM(i.internacoes), 2)     AS taxa_mortalidade
FROM internacao_uf i
JOIN uf u ON u.sigla = i.sigla
GROUP BY u.regiao
ORDER BY custo_medio DESC;

SELECT u.nome                                        AS uf,
       i.obitos                                      AS obitos_internacao_sus,
       sim.obitos_total                              AS obitos_registrados_sim,
       ROUND(i.obitos * 100.0 / sim.obitos_total, 1) AS perc_em_internacao
FROM internacao_uf i
JOIN uf u ON u.sigla = i.sigla
JOIN (SELECT o.sigla, SUM(o.obitos) AS obitos_total
      FROM obito_causa_uf o
      JOIN causa c ON c.id_causa = o.id_causa
      WHERE c.nivel = 'Capítulo'
      GROUP BY o.sigla) sim ON sim.sigla = i.sigla
ORDER BY perc_em_internacao DESC;

SELECT c.descricao                                       AS capitulo,
       SUM(o.obitos)                                     AS obitos,
       ROUND(SUM(o.obitos) * 100.0 /
             (SELECT SUM(o2.obitos) FROM obito_causa_uf o2
              JOIN causa c2 ON c2.id_causa = o2.id_causa
              WHERE c2.nivel = 'Capítulo'), 1)           AS perc_do_total
FROM obito_causa_uf o
JOIN causa c ON c.id_causa = o.id_causa
WHERE c.nivel = 'Capítulo'
GROUP BY c.descricao
HAVING SUM(o.obitos) > 50000
ORDER BY obitos DESC;