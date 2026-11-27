let
    Fonte = Excel.Workbook(File.Contents(pArquivoDados)),
    Aba = Fonte{[Item = "Dados Hospitalares", Kind = "Sheet"]}[Data],
    ComLinha = Table.AddIndexColumn(Aba, "Linha_Origem", 1, 1)
in
    ComLinha