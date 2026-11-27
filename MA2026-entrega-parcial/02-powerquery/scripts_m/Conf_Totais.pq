let
    TotalHosp = Table.SelectRows(stg_Hosp_Classif, each [Motivo] = "Linha de total"){0},
    TotalCID = Table.SelectRows(stg_CID_Classif, each [Motivo] = "Linha de total"){0},
    SomaInternacoes = List.Sum(fHosp[Internacoes]),
    SomaObitosHosp = List.Sum(fHosp[Obitos]),
    SomaObitosCID = List.Sum(Table.SelectRows(fCID, each [Nivel] = "Capítulo")[Obitos]),
    Resultado = #table(
        {"Indicador", "Total_Original", "Soma_Tratada", "Diferenca"},
        {{"Internações (Hosp)", TotalHosp[Column2], SomaInternacoes, TotalHosp[Column2] - SomaInternacoes},
         {"Óbitos (Hosp)", TotalHosp[Column7], SomaObitosHosp, TotalHosp[Column7] - SomaObitosHosp},
         {"Óbitos por causa (CID, capítulos)", TotalCID[Column29], SomaObitosCID, TotalCID[Column29] - SomaObitosCID}})
in
    Resultado