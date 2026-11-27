-- 1) limpa as tabelas (filhas primeiro), para o script poder rodar de novo
DELETE FROM obito_causa_uf;
DELETE FROM causa;
DELETE FROM internacao_uf;
DELETE FROM uf;

-- 2) cadastro de UFs
INSERT INTO uf (sigla, nome, regiao)
SELECT TRIM(Sigla), TRIM(UF), TRIM(Regiao)
FROM stg_uf;

-- 3) internações por UF (troca vírgula por ponto nos decimais)
INSERT INTO internacao_uf (sigla, internacoes, aih_aprovadas, valor_total,
    dias_permanencia, media_permanencia, obitos, taxa_mortalidade, linha_origem)
SELECT TRIM(Sigla),
       CAST(Internacoes AS INTEGER),
       CAST(AIH_Aprovadas AS INTEGER),
        CAST(REPLACE(REPLACE(Valor_Total, '.', ''), ',', '.') AS REAL),
       CAST(Dias_Permanencia AS INTEGER),
       CAST(REPLACE(Media_Permanencia, ',', '.') AS REAL),
       CAST(Obitos AS INTEGER),
       CAST(REPLACE(Taxa_Mortalidade, ',', '.') AS REAL),
       CAST(Linha_Origem AS INTEGER)
FROM stg_hosp;

-- 4) causas (uma linha por causa, sem repetir)
INSERT INTO causa (id_causa, descricao, nivel)
SELECT DISTINCT CAST(Linha_Origem AS INTEGER), Causa, Nivel
FROM stg_cid;

-- 5) óbitos por causa e UF
INSERT INTO obito_causa_uf (id_causa, sigla, obitos)
SELECT CAST(Linha_Origem AS INTEGER), TRIM(Sigla), CAST(Obitos AS INTEGER)
FROM stg_cid;