DROP VIEW IF EXISTS dim_uf;
DROP VIEW IF EXISTS dim_causa;
DROP VIEW IF EXISTS fato_internacao;
DROP VIEW IF EXISTS fato_obito_causa;

CREATE VIEW dim_uf AS
SELECT sigla, nome AS uf, regiao
FROM uf;

CREATE VIEW dim_causa AS
SELECT id_causa, descricao AS causa, nivel
FROM causa;