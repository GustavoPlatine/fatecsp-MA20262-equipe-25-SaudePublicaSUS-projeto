let
    Hosp = Table.SelectRows(stg_Hosp_Classif, each [Motivo] <> "OK"),
    HospSel = Table.SelectColumns(Hosp, {"Linha_Origem", "Column1", "Motivo"}),
    HospAba = Table.AddColumn(HospSel, "Aba", each "Dados Hospitalares", type text),
    CID = Table.SelectRows(stg_CID_Classif, each [Motivo] <> "OK"),
    CIDSel = Table.SelectColumns(CID, {"Linha_Origem", "Column1", "Motivo"}),
    CIDAba = Table.AddColumn(CIDSel, "Aba", each "Dados CID", type text),
    Juntas = Table.Combine({HospAba, CIDAba}),
    Renomeada = Table.RenameColumns(Juntas, {{"Column1", "Conteudo"}}),
    Ordem = Table.ReorderColumns(Renomeada, {"Aba", "Linha_Origem", "Conteudo", "Motivo"})
in
    Ordem