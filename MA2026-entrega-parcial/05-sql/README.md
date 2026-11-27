# Etapa 5 – Banco de Dados & SQL · Saúde Pública SUS

Projeto Evolutivo de Dados – Microinformática Aplicada (ILP590) – Fatec São Paulo – 2026/2

Esta etapa guarda os dados tratados na Etapa 2 em um banco relacional SQLite (`saudesus.db`), com chaves e regras de validade impostas pelo próprio banco, responde a perguntas de análise com SQL e prepara uma camada em estrela (views) para o Power BI.

## Arquivos desta pasta

| Arquivo / pasta | Conteúdo |
|---|---|
| `saudesus.db` | Banco SQLite |
| `saudesus_ddl.sql` | Criação das tabelas, chaves (PK/FK), regras (CHECK) e índice |
| `saudesus_carga.sql` | Carga das tabelas a partir das tabelas de staging (pode ser reexecutado) |
| `saudesus_consultas.sql` | Consultas de análise C1 a C5 |
| `saudesus_views.sql` | Views `dim_*` e `fato_*` lidas pelo Power BI |
| `saudesus_conferencia.sql` | Prova de que o banco reproduz a Etapa 2 |
| `csv/` | `cad_UF.csv`, `fHosp.csv`, `fCID.csv` exportados da Etapa 2 (UTF-8, separador `;`) |
| `docs/modelo_relacional.md`, `docs/diagrama_er.png` | Documentação do modelo |
| `evidencias/` | Capturas de tela |

## Como recriar o banco

1. Abrir `saudesus.db` no DB Browser for SQLite (aba Editar Pragmas: Foreign Keys marcado).
2. Executar `saudesus_ddl.sql`.
3. Importar os 3 CSVs de `csv/` (Arquivo → Importar → Tabela de arquivo CSV; separador `;`; UTF-8; primeira linha com nomes de colunas) nas tabelas `stg_uf`, `stg_hosp` e `stg_cid`.
4. Executar `saudesus_carga.sql`, depois `saudesus_views.sql`.
5. Executar `saudesus_conferencia.sql`: todas as linhas devem ter esperado = banco.
6. Gravar com Escrever modificações (Ctrl + S).

## Conversões na carga

- Decimais com vírgula do Excel em português: `REPLACE(REPLACE(Valor_Total, '.', ''), ',', '.')` remove o separador de milhar e troca a vírgula por ponto antes de converter para número.
- O CSV do `fHosp` foi exportado com a coluna `Valor_Total` formatada com 2 casas decimais. No formato Geral, o Excel gravava o número arredondado e a soma ficava R$ 0,51 diferente do total do DATASUS; a diferença foi detectada pela conferência e corrigida.

## Consultas de análise

| # | Tipo (Apêndice F) | Pergunta |
|---|---|---|
| C1 | Ranking | Quais são as 10 UFs com o maior custo médio por internação? |
| C2 | Comparação com o esperado | Quais UFs têm taxa de mortalidade hospitalar acima da média do Brasil (4,24%)? |
| C3 | Razão por segmento | Como cada região se compara em custo médio, permanência média e mortalidade? |
| C4 | Cruzamento | Em cada UF, que porcentagem dos óbitos registrados no SIM ocorreu em internações do SUS (SIH)? |
| C5 | Exceções (HAVING) | Quais capítulos da CID passam de 50 mil óbitos? |

Principais resultados:
- **C1:** Paraíba tem o maior custo médio por internação (R$ 2.525,56), seguida de Minas Gerais e Santa Catarina.
- **C2:** 7 UFs ficam acima da taxa nacional; o Rio de Janeiro é a maior (6,20%).
- **C3:** a região Sul tem o maior custo médio (R$ 2.198,33); o Norte, o menor (R$ 1.322,09) e também a menor mortalidade (3,00%).
- **C4:** em Santa Catarina, 55,5% dos óbitos registrados ocorreram em internação SUS; em Roraima, 26,4%. **Leitura indicativa:** SIH e SIM podem não cobrir exatamente o mesmo período nem usar o mesmo critério de local (internação × residência); o número serve para comparar UFs entre si.
- **C5:** 6 capítulos passam de 50 mil óbitos e somam 77% do total; o aparelho circulatório sozinho responde por 25,2%.

Razões (custo médio, taxas) são sempre calculadas como soma ÷ soma, para que UFs maiores pesem mais, e não como média de razões.

## Conferência

| Item | Esperado (Etapa 2) | Banco |
|---|---|---|
| Linhas fHosp | 27 | 27 |
| Linhas fCID | 3.672 | 3.672 |
| Causas distintas | 136 | 136 |
| UFs no cadastro | 27 | 27 |
| Soma internações | 9.733.567 | 9.733.567 |
| Soma óbitos hospitalares | 412.687 | 412.687 |
| Soma valor total | 18.485.821.742,54 | 18.485.821.742,54 |
| Soma óbitos CID (capítulos) | 912.010 | 912.010 |
| UFs sem internação | 0 | 0 |
| Óbitos com sigla inexistente | 0 | 0 |

## Adaptações em relação ao guia

- **Uma fato sem cabeçalho/itens para internações:** o dado do DATASUS já vem agregado por UF, então `internacao_uf` é uma única tabela de fato (Apêndice F: "se o evento não tiver itens, uma única tabela de fato basta").
- **Óbitos por causa normalizados:** a fCID foi dividida em `causa` + `obito_causa_uf`, no mesmo espírito de `cupom` + `item_cupom`.
- **Sem tabela calendário:** os dados são um resumo do período, sem data por registro.
- **Sem tabela de API (clima):** o professor confirmou que o tema não terá API.
- **Excel 2013 sem Power Pivot:** não há arquivo da Etapa 3 para o batimento; a conferência é feita contra os totais da Etapa 2.
