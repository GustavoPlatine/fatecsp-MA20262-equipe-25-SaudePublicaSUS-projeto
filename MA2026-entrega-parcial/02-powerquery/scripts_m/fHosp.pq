let
    Fonte = stg_Hosp_Classif,
    SoUFs = Table.SelectRows(Fonte, each [Motivo] = "OK"),
    SemExtras = Table.RemoveColumns(SoUFs, {"Column9", "Motivo"}),
    Renomeada = Table.RenameColumns(SemExtras, {
        {"Column1", "UF_Original"},
        {"Column2", "Internacoes"},
        {"Column3", "AIH_Aprovadas"},
        {"Column4", "Valor_Total"},
        {"Column5", "Dias_Permanencia"},
        {"Column6", "Media_Permanencia"},
        {"Column7", "Obitos"},
        {"Column8", "Taxa_Mortalidade"}}),
    ComUF = Table.AddColumn(Renomeada, "UF_Trat", each
        Text.Trim(Text.Replace([UF_Original], "..", "")), type text),
    Tipos = Table.TransformColumnTypes(ComUF, {
        {"UF_Original", type text},
        {"Internacoes", Int64.Type},
        {"AIH_Aprovadas", Int64.Type},
        {"Valor_Total", type number},
        {"Dias_Permanencia", Int64.Type},
        {"Media_Permanencia", type number},
        {"Obitos", Int64.Type},
        {"Taxa_Mortalidade", type number},
        {"Linha_Origem", Int64.Type}}, "pt-BR"),
    ComChave = Table.AddColumn(Tipos, "Chave_UF", each
        Text.Upper([UF_Trat]), type text),
    Mesclada = Table.NestedJoin(ComChave, {"Chave_UF"}, cad_UF, {"Chave_UF"},
        "cad", JoinKind.LeftOuter),
    Expandida = Table.ExpandTableColumn(Mesclada, "cad",
        {"Sigla", "Regiao"}, {"Sigla", "Regiao"})
in
    Expandida