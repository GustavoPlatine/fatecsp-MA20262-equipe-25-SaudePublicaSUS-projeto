let
    LidasH = Table.RowCount(stg_Hosp_Bruto),
    AceitasH = Table.RowCount(fHosp),
    RejH = Table.RowCount(Table.SelectRows(Rejeitados, each [Aba] = "Dados Hospitalares")),
    LidasC = Table.RowCount(stg_CID_Bruto),
    AceitasC = List.Count(List.Distinct(fCID[Linha_Origem])),
    RejC = Table.RowCount(Table.SelectRows(Rejeitados, each [Aba] = "Dados CID")),
    Resultado = #table(
        {"Aba", "Linhas_Lidas", "Aceitas", "Rejeitadas", "Diferenca"},
        {{"Dados Hospitalares", LidasH, AceitasH, RejH, LidasH - AceitasH - RejH},
         {"Dados CID", LidasC, AceitasC, RejC, LidasC - AceitasC - RejC}})
in
    Resultado