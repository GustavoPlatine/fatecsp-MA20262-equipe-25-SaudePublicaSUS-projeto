# Etapa V – Dashboard no Power BI · Saúde Pública SUS

Projeto Evolutivo de Dados – Microinformática Aplicada (ILP590) – Fatec São Paulo – 2026/2

Painel interativo que responde: **como variam o custo, o tempo de internação e a mortalidade das internações do SUS entre as UFs e regiões, e quais causas concentram os óbitos?**

## Arquivos desta pasta

| Arquivo / pasta | Conteúdo |
|---|---|
| `SaudePublicaSUS_Dashboard.pbix` | Painel do Power BI |
| `SaudePublicaSUS_Dashboard.pdf` | Exportação do painel |
| `dax/medidas_finais.dax` | As 10 medidas DAX, com formato e comentário |
| `evidencias/` | Capturas de tela das páginas e da conferência das medidas |

## Fonte dos dados

**Caminho alternativo sem ODBC (Seção 3.6 do guia).** O painel lê as tabelas tratadas da Etapa 2 (`SaudePublicaSUS_02_PowerQuery.xlsx`) pelo parâmetro `pArquivoEtapa2`, em vez de ler o banco `saudesus.db` por ODBC. As consultas recebem os mesmos nomes e colunas das views do banco (`dim_uf`, `dim_causa`, `fato_internacao`, `fato_obito_causa`), de modo que trocar para o banco no futuro muda só a fonte de cada consulta. Os totais do painel são os mesmos da conferência da Etapa 2 e do banco.

Para usar em outro computador: Transformar dados → Gerenciar Parâmetros → alterar `pArquivoEtapa2`.

## Modelo estrela

| Tabela | Papel | Linhas | Chave |
|---|---|---|---|
| `dim_uf` | dimensão | 27 | `sigla` |
| `dim_causa` | dimensão | 136 | `id_causa` |
| `fato_internacao` | fato (SIH/SUS) | 27 | `sigla` |
| `fato_obito_causa` | fato (SIM) | 3.672 | `id_causa` + `sigla` |
| `_Medidas` | tabela de medidas | – | – |

| Relacionamento | Cardinalidade | Filtro |
|---|---|---|
| `dim_uf[sigla]` → `fato_internacao[sigla]` | 1 : 1 | ambos (exigido pelo Power BI em 1:1) |
| `dim_uf[sigla]` → `fato_obito_causa[sigla]` | 1 : N | único |
| `dim_causa[id_causa]` → `fato_obito_causa[id_causa]` | 1 : N | único |

Colunas técnicas (chaves das fatos, `id_causa`, `linha_origem`) ficam ocultas; a coluna `dim_uf[uf]` tem categoria de dados *Estado ou Província* para o mapa. Data/hora automática e detecção automática de relacionamentos foram desligadas.

## Medidas

| Medida | Fórmula (resumo) | Brasil |
|---|---|---|
| Internações | SUM | 9.733.567 |
| Valor Total | SUM | R$ 18.485.821.742,54 |
| Óbitos Hospitalares | SUM | 412.687 |
| Custo Médio por Internação | Valor Total ÷ Internações | R$ 1.899,18 |
| Taxa de Mortalidade | Óbitos ÷ Internações | 4,24% |
| Média de Permanência | Dias ÷ Internações | 4,9 dias |
| Óbitos por Causa | SUM | (por nível) |
| Óbitos Registrados (SIM) | CALCULATE só nível Capítulo | 912.010 |
| % Óbitos em Internação SUS | Óbitos Hosp. ÷ Óbitos SIM | 45,25% |
| % do Total de Óbitos | causa ÷ total (ALL dim_causa) | – |

Razões são sempre soma ÷ soma, para que UFs maiores pesem mais. Os valores por região conferem com a consulta C3 do SQL e os percentuais por UF com a consulta C4.

## Páginas

1. **Visão Geral:** cartões (internações, valor total, custo médio, taxa de mortalidade), segmentação por região, mapa do Brasil (bolha = internações; dica de ferramenta com taxa e custo) e custo médio por região.
2. **Causas de Óbito:** óbitos por capítulo da CID e participação no total, com filtro por UF.

## Adaptações em relação ao guia

- **Sem ODBC:** caminho alternativo da Seção 3.6 (ver acima).
- **Sem tabela de datas (dim_tempo) e sem inteligência de tempo:** os dados do DATASUS são um resumo do período, sem data por registro.
- **Sem dim_clima / página de clima:** o professor confirmou que o tema não terá API.
- **Hierarquia da CID:** para somar óbitos sem dupla contagem, a medida `Óbitos Registrados (SIM)` usa só o nível *Capítulo*; o visual de causas é filtrado por `dim_causa[nivel] = Capítulo`.
- **Leitura do % em internação:** SIH e SIM podem não cobrir exatamente o mesmo período nem o mesmo critério de local; o percentual serve para comparar UFs entre si.
