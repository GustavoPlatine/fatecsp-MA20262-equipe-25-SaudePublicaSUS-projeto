let
    Fonte = cad_Etapa1{[Item = "Tab_UF", Kind = "Table"]}[Data],
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"UF", type text},
        {"Sigla", type text},
        {"Regiao", type text}}),
    ComChave = Table.AddColumn(Tipos, "Chave_UF", each
        Text.Upper(Text.Trim([UF])), type text)
in
    ComChave