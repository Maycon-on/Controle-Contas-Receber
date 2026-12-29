let
    // 1. Puxa o arquivo CSV diretamente da sua pasta local
    Fonte = Csv.Document(File.Contents("C:\Contas a Receber - controle Geral\Hoffman\fechamento\10.26 - Copia\Pagamentos\Bases\BaixasSistema.csv"),[Delimiter=";", Columns=13, Encoding=1252, QuoteStyle=QuoteStyle.None]),
    
    // Promove a primeira linha como cabeçalho para o Power Query reconhecer o "Text14", "Text18", etc.
    CabeçalhosPromovidos = Table.PromoteHeaders(Fonte, [PromoteAllScalarTypes=true]),
    #"Tipo Alterado" = Table.TransformColumnTypes(CabeçalhosPromovidos,{{"Text28", type number}}),
    // 2. Filtra as linhas (Tipo Lançamento e Banco)
    Filtro_Lancamento_Banco = Table.SelectRows(#"Tipo Alterado", each 
        ([Text27] = "Pagamento" or [Text27] = "Juros") and 
        ([Text30] = "Santander")
    ),

    // 3. Cria a coluna estática "COD Filial" com o texto "HOFFMANN"
    Adiciona_CodFilial = Table.AddColumn(Filtro_Lancamento_Banco, "COD Filial", each "HOFFMANN", type text),

    // 4. Cria a Coluna de Índice dinâmica para o ID incremental
    Adiciona_Indice = Table.AddIndexColumn(Adiciona_CodFilial, "Indice_Sequencial", 1, 1, Int64.Type),

    // 5. Cria o ID_Pagamento concatenando o COD Filial com o número sequencial
    Adiciona_IDPagamento = Table.AddColumn(Adiciona_Indice, "ID_Pagamento", each [COD Filial] & "_" & Text.From([Indice_Sequencial]), type text),

    // 6. Cria a Chave_Unica_NF concatenando o N.Documento (Text18) e o COD Filial com "-"
    Adiciona_ChaveUnica = Table.AddColumn(Adiciona_IDPagamento, "Chave_Unica_NF", each Text.From([Text18]) & "-" & [COD Filial], type text),

    // 7. Renomeia as colunas originais solicitadas
    Renomeia_Colunas = Table.RenameColumns(Adiciona_ChaveUnica,{
        {"Text14", "Dt Pagamento"}, 
        {"Text18", "N.Documento"}, 
        {"Text27", "Tipo Lançamento"}, 
        {"Text24", "Nome Cliente"}, 
        {"Text28", "Valor"}
    }),

    // 8. Seleciona e reordena apenas as colunas que você deseja no resultado final
    Seleciona_Colunas = Table.SelectColumns(Renomeia_Colunas,{
        "ID_Pagamento", 
        "Dt Pagamento", 
        "Chave_Unica_NF", 
        "N.Documento", 
        "Tipo Lançamento", 
        "Nome Cliente", 
        "COD Filial", 
        "Valor"
    })
in
    Seleciona_Colunas