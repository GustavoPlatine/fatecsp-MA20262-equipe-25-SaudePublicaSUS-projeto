# Etapa 3 – Modelo de dados e DAX · Saúde Pública SUS

Projeto Evolutivo de Dados – Microinformática Aplicada (ILP590) – Fatec São Paulo – 2026/2

## Por que esta etapa não está em Power Pivot

O computador usado tem **Excel 2013**, cuja edição não inclui o suplemento Power Pivot (no Excel 2013 ele existe apenas no Office Professional Plus e no Excel 2013 avulso, e não pode ser baixado à parte). O suplemento não aparece em Arquivo → Opções → Suplementos → Suplementos de COM.

Como o Power Pivot e o Power BI Desktop usam o **mesmo mecanismo de modelo de dados e a mesma linguagem DAX**, o conteúdo desta etapa – modelo estrela, chaves, relacionamentos 1:N, medidas DAX e tabela de validação – foi construído no **Power BI Desktop**, no arquivo da Etapa V:

`MA2026-entrega-final/04-powerbi-dashboard/SaudePublicaSUS_Dashboard.pbix`

## Onde está cada item pedido no guia

| Item da Etapa 3 | Onde está |
|---|---|
| Carregar as tabelas tratadas da Etapa 2 para o modelo | Consultas `dim_uf`, `dim_causa`, `fato_internacao`, `fato_obito_causa` no .pbix (leem `SaudePublicaSUS_02_PowerQuery.xlsx` pelo parâmetro `pArquivoEtapa2`) |
| Chaves primárias e estrangeiras; relacionamentos 1:N | Exibição de modelo do .pbix (ver tabela abaixo) |
| Ocultar colunas técnicas | Chaves das fatos, `id_causa` e `linha_origem` ocultas |
| Medidas DAX (mínimo 5) | 10 medidas em `dax/medidas_preliminares.dax` |
| Medida com CALCULATE | `Óbitos Registrados (SIM)` e `% do Total de Óbitos` |
| Tabela dinâmica de validação | Tabelas de validação no Power BI (`evidencias/01_conferencia_medidas.png`) |
| Conferência com a Etapa 2 | Totais idênticos aos da `Conf_Totais` (ver abaixo) |
| dCalendario | **Não se aplica:** os dados do DATASUS são um resumo do período, sem data por registro |

## Modelo estrela

| Tabela | Papel | Grão | Chave | Linhas |
|---|---|---|---|---|
| `dim_uf` | dimensão | uma UF | `sigla` (PK) | 27 |
| `dim_causa` | dimensão | uma causa da CID-BR-10 | `id_causa` (PK) | 136 |
| `fato_internacao` | fato | indicadores de internação de uma UF | `sigla` (FK) | 27 |
| `fato_obito_causa` | fato | óbitos de uma causa em uma UF | `id_causa` + `sigla` (FKs) | 3.672 |

| Relacionamento | Cardinalidade |
|---|---|
| `dim_uf[sigla]` → `fato_internacao[sigla]` | 1 : 1 |
| `dim_uf[sigla]` → `fato_obito_causa[sigla]` | 1 : N |
| `dim_causa[id_causa]` → `fato_obito_causa[id_causa]` | 1 : N |

## Conferência com a Etapa 2

| Indicador | Etapa 2 (Conf_Totais) | Modelo |
|---|---|---|
| Internações | 9.733.567 | 9.733.567 |
| Óbitos hospitalares | 412.687 | 412.687 |
| Óbitos por causa (capítulos) | 912.010 | 912.010 |
| Taxa de mortalidade Brasil | 4,24% (linha TOTAL do DATASUS) | 4,24% |
| Média de permanência Brasil | 4,9 (linha TOTAL do DATASUS) | 4,9 |

Os valores por região (custo médio, taxa, permanência) conferem com a consulta C3 do banco `saudesus.db`, e os percentuais de óbitos em internação por UF com a consulta C4.
