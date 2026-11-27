# Etapa 2 – Power Query · Saúde Pública SUS

Projeto Evolutivo de Dados – Microinformática Aplicada (ILP590) – Fatec São Paulo – 2026/2

Esta etapa repete, de forma **automática e repetível**, o tratamento feito à mão na Etapa 1.
O Power Query lê o arquivo bruto do DATASUS, separa o que é dado do que não é, padroniza,
junta com o cadastro de UFs da Etapa 1 e entrega as tabelas tratadas. Se o arquivo de origem
for atualizado, basta substituí-lo e clicar em **Dados → Atualizar Tudo**.

## Arquivos desta pasta

| Arquivo / pasta | Conteúdo |
|---|---|
| `SaudePublicaSUS_02_PowerQuery.xlsx` | Pasta de trabalho com as 13 consultas e as tabelas carregadas |
| `scripts_m/*.pq` | Código M de cada consulta (um arquivo por consulta) |
| `dados_limpos/fHosp.csv` e `dados_limpos/fCID.csv` | Dados tratados em CSV (UTF-8, separador `;`) |
| `evidencias/` | Capturas de tela do painel de consultas, das conferências, dos rejeitados e das etapas da fHosp |

## Fontes de dados

| Fonte | Conteúdo |
|---|---|
| `Dados_Hospitalares_e_Dados_CID.xlsx`, aba **Dados Hospitalares** | SIH/SUS – internações, AIH aprovadas, valor, dias de permanência, óbitos e taxas por UF |
| `Dados_Hospitalares_e_Dados_CID.xlsx`, aba **Dados CID** | SIM – óbitos por causa (CID-BR-10), uma coluna por UF |
| `SaudePublicaSUS_01_Excel.xlsx` (Etapa 1) | Tabela `Tab_UF` (UF, Sigla, Região) |

## Parâmetros

| Parâmetro | Valor | Uso |
|---|---|---|
| `pArquivoDados` | `C:\SaudePublicaSUS\dados_brutos\dados\Dados_Hospitalares_e_Dados_CID.xlsx` | arquivo bruto do DATASUS |
| `pArquivoEtapa1` | `C:\SaudePublicaSUS\01_excel\SaudePublicaSUS_01_Excel.xlsx` | cadastros da Etapa 1 |

Para usar em outro computador, altere apenas o caminho desses dois parâmetros.

## Consultas

| Consulta | Tipo | O que faz |
|---|---|---|
| `stg_Hosp_Bruto` | apoio (conexão) | Lê a aba Dados Hospitalares sem tratamento e cria `Linha_Origem` (linha do arquivo) |
| `stg_Hosp_Classif` | apoio (conexão) | Classifica cada linha com um `Motivo` (OK, Cabeçalho, Nota ou fonte, Linha vazia, Linha de total, Subtotal de região) |
| `fHosp` | **carregada** | 27 UFs: renomeia colunas, limpa o nome da UF (`Text.Replace` + `Text.Trim`), define tipos com localidade pt-BR e mescla com `cad_UF` para trazer Sigla e Região |
| `stg_CID_Bruto` | apoio (conexão) | Lê a aba Dados CID sem tratamento e cria `Linha_Origem` |
| `stg_CID_Classif` | apoio (conexão) | Classifica cada linha (OK, Cabeçalho, Nota ou fonte, Linha vazia, Linha de total) |
| `fCID` | **carregada** | 136 causas × 27 UFs = 3.672 linhas: despivota as colunas de UF (`Table.UnpivotOtherColumns`), converte `-` em 0 e cria a coluna `Nivel` |
| `cad_Etapa1` | apoio (conexão) | Lista o conteúdo do arquivo da Etapa 1 |
| `cad_UF` | **carregada** | Tabela `Tab_UF` da Etapa 1 com a chave `Chave_UF` (maiúsculas, sem espaços) usada na mesclagem |
| `Rejeitados` | **carregada** | Todas as linhas que não entraram em fHosp ou fCID, com a aba de origem, a linha e o motivo |
| `Conf_Reconciliacao` | **carregada** | Prova que nenhuma linha se perdeu: lidas − aceitas − rejeitadas = 0, por aba |
| `Conf_Totais` | **carregada** | Prova que nenhum valor se perdeu: soma tratada = linha TOTAL do arquivo original |

## Decisões de tratamento

- **Nenhuma linha some sem explicação.** Toda linha lida termina em `fHosp`/`fCID` ou em `Rejeitados`, com motivo.
- **Linhas de total e de região** (ex.: "TOTAL", "Região Norte") foram rejeitadas para não somar o mesmo valor duas vezes. Os totais por região podem ser recalculados a partir das UFs.
- **"-" na aba CID** significa zero óbitos no DATASUS. A coluna `Obitos_Original` guarda o valor como veio; `Obitos` traz o número (0 no lugar de `-`).
- **Hierarquia da CID.** A tabela mistura níveis (capítulo, grupo, subgrupo, detalhe). A coluna `Nivel` é definida pela quantidade de pontos no início do nome. **Para somar óbitos sem duplicar, filtre `Nivel = "Capítulo"`.**
- **Coluna Total da CID** (última coluna do original) foi removida: pode ser recalculada somando as UFs.
- **Mesclagem pela chave em maiúsculas** (`Chave_UF`), porque a junção do Power Query diferencia maiúsculas de minúsculas.
- **AIH aprovadas maiores que internações** em 21 UFs: não foi tratado como erro (provavelmente AIH de continuação). Continua registrado na auditoria da Etapa 1.

## Motivos de rejeição

| Aba | Motivo | Linhas |
|---|---|---|
| Dados Hospitalares | Cabeçalho | 1 |
| Dados Hospitalares | Nota ou fonte | 3 |
| Dados Hospitalares | Linha vazia | 6 |
| Dados Hospitalares | Linha de total | 1 |
| Dados Hospitalares | Subtotal de região | 5 |
| Dados CID | Cabeçalho | 1 |
| Dados CID | Nota ou fonte | 5 |
| Dados CID | Linha vazia | 5 |
| Dados CID | Linha de total | 1 |
| **Total** | | **28** |

## Conferências

**Conf_Reconciliacao**

| Aba | Lidas | Aceitas | Rejeitadas | Diferença |
|---|---|---|---|---|
| Dados Hospitalares | 43 | 27 | 16 | 0 |
| Dados CID | 148 | 136 | 12 | 0 |

Na aba CID, "Aceitas" conta as linhas do arquivo (Linha_Origem distintas), não as 3.672 linhas despivotadas.

**Conf_Totais**

| Indicador | Total original | Soma tratada | Diferença |
|---|---|---|---|
| Internações (Hosp) | 9.733.567 | 9.733.567 | 0 |
| Óbitos (Hosp) | 412.687 | 412.687 | 0 |
| Óbitos por causa (CID, capítulos) | 912.010 | 912.010 | 0 |

## Adaptações em relação ao guia

- **Excel 2013**: o Power Query foi instalado como suplemento (guia POWER QUERY). Como essa versão não tem "Gerenciar Parâmetros", os parâmetros foram criados como consultas de texto. Na Etapa 1, PROCX foi substituído por ÍNDICE/CORRESP pelo mesmo motivo.
- **Uma única fonte**: o tema tem um arquivo só (duas abas), então a etapa de anexar vários arquivos de filiais (Atividade 2 do guia) não se aplica. As duas abas são unidas na consulta `Rejeitados`.
- **Transposição do tema (Apêndice F)**: a aba Dados Hospitalares faz o papel de fVendas; a aba Dados CID, em formato largo, faz o papel de fMetas (despivotada); a chave de cada evento é UF (fHosp) e Causa + UF (fCID).
- **CSV em UTF-8**: o Excel 2013 não salva CSV UTF-8; os arquivos foram salvos como CSV e convertidos para UTF-8 no Bloco de Notas.
