# Modelo relacional – saudesus.db

![Diagrama do modelo](diagrama_er.png)

## Tabelas

| Tabela | Papel | Grão (o que é uma linha) | Chave primária | Linhas |
|---|---|---|---|---|
| `uf` | dimensão | uma unidade da federação | `sigla` | 27 |
| `causa` | dimensão | uma causa de óbito da CID-BR-10 (capítulo, grupo, subgrupo ou detalhe) | `id_causa` | 136 |
| `internacao_uf` | fato | os indicadores de internação SUS de uma UF no período | `sigla` | 27 |
| `obito_causa_uf` | fato | os óbitos de uma causa em uma UF | (`id_causa`, `sigla`) | 3.672 |

Tabelas de staging (`stg_uf`, `stg_hosp`, `stg_cid`) recebem os CSVs da Etapa 2 como texto e servem só para a carga.

## Colunas e regras

**uf**

| Coluna | Tipo | Regra |
|---|---|---|
| sigla | TEXT | PK; exatamente 2 caracteres |
| nome | TEXT | obrigatório; único |
| regiao | TEXT | obrigatório; Norte, Nordeste, Sudeste, Sul ou Centro-Oeste |

**causa**

| Coluna | Tipo | Regra |
|---|---|---|
| id_causa | INTEGER | PK; é a `Linha_Origem` da aba Dados CID |
| descricao | TEXT | obrigatório |
| nivel | TEXT | Capítulo, Grupo, Subgrupo ou Detalhe |

**internacao_uf**

| Coluna | Tipo | Regra |
|---|---|---|
| sigla | TEXT | PK e FK → `uf(sigla)` |
| internacoes | INTEGER | > 0 |
| aih_aprovadas | INTEGER | ≥ 0 |
| valor_total | REAL | ≥ 0 |
| dias_permanencia | INTEGER | ≥ 0 |
| media_permanencia | REAL | ≥ 0 (como veio do DATASUS) |
| obitos | INTEGER | ≥ 0 |
| taxa_mortalidade | REAL | ≥ 0 (como veio do DATASUS) |
| linha_origem | INTEGER | linha do arquivo bruto (rastreabilidade) |

**obito_causa_uf**

| Coluna | Tipo | Regra |
|---|---|---|
| id_causa | INTEGER | PK e FK → `causa(id_causa)` |
| sigla | TEXT | PK e FK → `uf(sigla)` |
| obitos | INTEGER | ≥ 0 (o `-` do DATASUS foi convertido em 0 na Etapa 2) |

## Relacionamentos

| De (lado 1) | Para (lado N) | Cardinalidade | Chave |
|---|---|---|---|
| `uf` | `internacao_uf` | 1 : 1 | `sigla` |
| `uf` | `obito_causa_uf` | 1 : N | `sigla` |
| `causa` | `obito_causa_uf` | 1 : N | `id_causa` |

## Normalização

A fCID da Etapa 2 repetia o nome e o nível de cada causa nas 27 linhas de UF. No banco ela foi dividida em `causa` (nome e nível guardados uma única vez) e `obito_causa_uf` (só os números), como o guia faz com `cupom` e `item_cupom`.

**Atenção à hierarquia da CID:** um capítulo já inclui os seus grupos e subgrupos. Para somar óbitos sem contar duas vezes, filtre `nivel = 'Capítulo'`.

## Camada analítica (views para o Power BI)

| View | Origem | Linhas |
|---|---|---|
| `dim_uf` | `uf` | 27 |
| `dim_causa` | `causa` | 136 |
| `fato_internacao` | `internacao_uf` (sem média e taxa, que viram medidas no Power BI) | 27 |
| `fato_obito_causa` | `obito_causa_uf` | 3.672 |

## Tabelas do guia que não se aplicam ao tema

- **calendario:** os dados do DATASUS são um resumo do período, sem data por registro; não há o que relacionar com um calendário.
- **clima_diario / tabela de API:** o professor confirmou que o tema não terá API.
