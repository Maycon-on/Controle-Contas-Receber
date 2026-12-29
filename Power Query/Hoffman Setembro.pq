let
    // 1. Conexão com o arquivo e formatação inicial (Seu código base)
    Fonte = Csv.Document(File.Contents("C:\Contas a Receber - controle Geral\Hoffman\fechamento\10.26 - Copia\Notas Fiscais\bases_nf_hoffman\Setembro_26\Nf_Hoffman_setembro.csv"),[Delimiter=";", Columns=10, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    CabeçalhosPromovidos = Table.PromoteHeaders(Fonte, [PromoteAllScalars=true]),
    
    // Altera os tipos das colunas originais
    TipoAlterado = Table.TransformColumnTypes(CabeçalhosPromovidos,{
        {"Text43", type text}, {"Text6", type text}, {"Text5", type text}, 
        {"Text7", type date}, {"Text9", type date}, {"Text10", type text}, 
        {"Text13", type text}, {"Text26", type number}, {"Text14", type number}, 
        {"Text16", type number}
    }, "pt-BR"),
    
    // Renomeia as colunas extraídas
    ColunasRenomeadas = Table.RenameColumns(TipoAlterado,{
        {"Text43", "Nome"}, 
        {"Text6", "CPF/CNPJ"}, 
        {"Text5", "Nº Documento Externo"}, 
        {"Text7", "Data Registro"}, 
        {"Text9", "Data Vencimento"}, 
        {"Text14", "Valor Líquido Onguard"}
    }),

    // 2. Criação das novas colunas conforme as regras solicitadas
    AddTipoDoc = Table.AddColumn(ColunasRenomeadas, "Tipo Documento", each "Nota fiscal"),
    AddContrato = Table.AddColumn(AddTipoDoc, "Nº Contrato", each null),
    AddCliente = Table.AddColumn(AddContrato, "Nº Cliente", each null),
    
    // Regra PF/PJ: Conta apenas os números. Se for menor ou igual a 11, é PF, senão PJ
    AddPFPJ = Table.AddColumn(AddCliente, "PF/PJ", each 
        if [#"CPF/CNPJ"] = null then null 
        else if Text.Length(Text.Select(Text.From([#"CPF/CNPJ"]), {"0".."9"})) <= 11 then "PF" 
        else "PJ"
    ),
    
    AddHolding = Table.AddColumn(AddPFPJ, "Holding", each null),
    AddDescricao = Table.AddColumn(AddHolding, "Descrição", each null),
    AddDescricaoAdic = Table.AddColumn(AddDescricao, "Descrição Adicional", each null),
    AddFilial = Table.AddColumn(AddDescricaoAdic, "Cód. Filial", each "HOFFMANN"),
    AddSaldoAtual = Table.AddColumn(AddFilial, "Saldo_Atual", each [Valor Líquido Onguard]),
    #"Tipo Alterado" = Table.TransformColumnTypes(AddSaldoAtual,{{"Cód. Filial", type text}}),
    #"Personalização Adicionada" = Table.AddColumn(#"Tipo Alterado", "Chave_Unica_NF", each [Nº Documento Externo] & "-" & [Cód. Filial]),
    // 3. Seleção e ordenação exata das colunas desejadas
    ColunasSelecionadas = Table.SelectColumns(#"Personalização Adicionada", {
        "Data Registro", 
        "Tipo Documento", 
        "Nº Documento Externo", "Chave_Unica_NF",
        "Nº Contrato", 
        "Nº Cliente", 
        "PF/PJ", 
        "Nome", 
        "CPF/CNPJ", 
        "Holding", 
        "Descrição", 
        "Descrição Adicional", 
        "Cód. Filial", 
        "Valor Líquido Onguard", 
        "Data Vencimento", 
        "Saldo_Atual"
    })
in
    ColunasSelecionadas