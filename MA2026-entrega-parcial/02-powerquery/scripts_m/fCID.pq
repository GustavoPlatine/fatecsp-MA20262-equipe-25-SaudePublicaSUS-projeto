let
    Fonte = stg_CID_Classif,
    SoCausas = Table.SelectRows(Fonte, each [Motivo] = "OK"),
    SemExtras = Table.RemoveColumns(SoCausas, {"Column29", "Column30", "Motivo"}),
    Siglas = {"RO","AC","AM","RR","PA","AP","TO","MA","PI","CE","RN","PB","PE","AL",
              "SE","BA","MG","ES","RJ","SP","PR","SC","RS","MS","MT","GO","DF"},
    Antigos = List.Transform({2..28}, each "Column" & Text.From(_)),
    Renomeada = Table.RenameColumns(SemExtras,
        {{"Column1", "Causa"}} & List.Zip({Antigos, Siglas})),
    Despivotada = Table.UnpivotOtherColumns(Renomeada,
        {"Causa", "Linha_Origem"}, "Sigla", "Obitos_Original"),
    ComObitos = Table.AddColumn(Despivotada, "Obitos", each
        if [Obitos_Original] = "-" then 0 else Number.From([Obitos_Original]),
        Int64.Type),
    ComNivel = Table.AddColumn(ComObitos, "Nivel", each
        let pontos = Text.Length([Causa]) - Text.Length(Text.TrimStart([Causa], "."))
        in if pontos = 0 then "Capítulo"
           else if pontos = 1 then "Grupo"
           else if pontos = 3 then "Subgrupo"
           else "Detalhe", type text),
    Ordenada = Table.Sort(ComNivel, {{"Linha_Origem", Order.Ascending}})
in
    Ordenada