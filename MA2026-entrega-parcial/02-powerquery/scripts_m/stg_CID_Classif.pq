let
    Fonte = stg_CID_Bruto,
    ComMotivo = Table.AddColumn(Fonte, "Motivo", each
        if [Linha_Origem] = 1 then "Cabeçalho"
        else if [Column1] = null then "Linha vazia"
        else if [Column1] = "TOTAL" then "Linha de total"
        else if [Column2] = null then "Nota ou fonte"
        else "OK"),
    #"Linhas Classificadas" = Table.Sort(ComMotivo,{{"Motivo", Order.Descending}}),
    #"Linhas Filtradas" = Table.SelectRows(#"Linhas Classificadas", each true)
in
    #"Linhas Filtradas"