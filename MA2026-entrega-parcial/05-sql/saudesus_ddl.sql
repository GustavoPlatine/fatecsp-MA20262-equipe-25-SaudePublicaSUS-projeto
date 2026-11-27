DROP TABLE IF EXISTS obito_causa_uf;
DROP TABLE IF EXISTS causa;
DROP TABLE IF EXISTS internacao_uf;
DROP TABLE IF EXISTS uf;

CREATE TABLE uf (
    sigla   TEXT PRIMARY KEY CHECK (length(sigla) = 2),
    nome    TEXT NOT NULL UNIQUE,
    regiao  TEXT NOT NULL CHECK (regiao IN ('Norte','Nordeste','Sudeste','Sul','Centro-Oeste'))
);

CREATE TABLE internacao_uf (
    sigla             TEXT PRIMARY KEY REFERENCES uf(sigla),
    internacoes       INTEGER NOT NULL CHECK (internacoes > 0),
    aih_aprovadas     INTEGER NOT NULL CHECK (aih_aprovadas >= 0),
    valor_total       REAL    NOT NULL CHECK (valor_total >= 0),
    dias_permanencia  INTEGER NOT NULL CHECK (dias_permanencia >= 0),
    media_permanencia REAL    NOT NULL CHECK (media_permanencia >= 0),
    obitos            INTEGER NOT NULL CHECK (obitos >= 0),
    taxa_mortalidade  REAL    NOT NULL CHECK (taxa_mortalidade >= 0),
    linha_origem      INTEGER NOT NULL
);

CREATE TABLE causa (
    id_causa  INTEGER PRIMARY KEY,
    descricao TEXT NOT NULL,
    nivel     TEXT NOT NULL CHECK (nivel IN ('Capítulo','Grupo','Subgrupo','Detalhe'))
);

CREATE TABLE obito_causa_uf (
    id_causa INTEGER NOT NULL REFERENCES causa(id_causa),
    sigla    TEXT    NOT NULL REFERENCES uf(sigla),
    obitos   INTEGER NOT NULL CHECK (obitos >= 0),
    PRIMARY KEY (id_causa, sigla)
);

CREATE INDEX ix_obito_sigla ON obito_causa_uf(sigla);