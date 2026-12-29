let
    Fonte = Excel.Workbook(File.Contents("C:\Contas a Receber - controle Geral\Hoffman\fechamento\10.26 - Copia\Notas Fiscais\bases_nf_hoffman\Carga_inicial\CargaInicial.xlsx"), null, true),
    base_Sheet = Fonte{[Item="base",Kind="Sheet"]}[Data],
    #"Cabeçalhos Promovidos" = Table.PromoteHeaders(base_Sheet, [PromoteAllScalars=true]),
    #"Tipo Alterado" = Table.TransformColumnTypes(#"Cabeçalhos Promovidos",{{"Data Registro", type date}, {"Tipo Documento", type any}, {"Nº Documento Externo", type text}, {"Nº Contrato", type any}, {"Nº Cliente", type any}, {"PF/PJ", type text}, {"Nome", type text}, {"CPF/CNPJ", type text}, {"Holding", type text}, {"Descrição", type any}, {"Descrição Adicional", type any}, {"Cód. Filial", type text}, {"Valor Líquido Onguard", type number}, {"Data Vencimento", type date}}),
    #"Personalização Adicionada1" = Table.AddColumn(#"Tipo Alterado", "Chave_Unica_NF", each [Nº Documento Externo] & "-" & [Cód. Filial]),
    #"Personalização Adicionada" = Table.AddColumn(#"Personalização Adicionada1", "Saldo_Atual", each [Valor Líquido Onguard]),
    #"Colunas Reordenadas" = Table.ReorderColumns(#"Personalização Adicionada",{"Data Registro", "Tipo Documento", "Nº Documento Externo", "Chave_Unica_NF", "Nº Contrato", "Nº Cliente", "PF/PJ", "Nome", "CPF/CNPJ", "Holding", "Descrição", "Descrição Adicional", "Cód. Filial", "Valor Líquido Onguard", "Data Vencimento", "Saldo_Atual"})
in
    #"Colunas Reordenadas"