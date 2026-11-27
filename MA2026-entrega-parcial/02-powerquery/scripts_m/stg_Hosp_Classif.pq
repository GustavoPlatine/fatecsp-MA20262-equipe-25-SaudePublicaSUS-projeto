let
    Fonte = stg_Hosp_Bruto,
    ComMotivo = Table.AddColumn(Fonte, "Motivo", each
        if [Linha_Origem] = 2 then "Cabeçalho"
        else if [Column1] = null then "Linha vazia"
        else if Text.StartsWith(Text.From([Column1]), "..") then "OK"
        else if [Column1] = "TOTAL" then "Linha de total"
        else if Text.StartsWith(Text.From([Column1]), "Região") then "Subtotal de região"
        else "Nota ou fonte")
in
    ComMotivo