import pandas as pd

# 1. Carregar as bases de dados 
# (Substitua os nomes dos arquivos pelos caminhos reais das suas planilhas)
df_notas = pd.read_excel('C:\\Contas a Receber - controle Geral\\Notas Fiscais\\Notas Fiscais Hoffman.xlsx')
df_lancamentos = pd.read_excel(r'C:\Contas a Receber - controle Geral\Pagamentos\Outros Lançamentos\LançamentosHoffman.xlsx')
df_pagamentos = pd.read_excel(r'C:\Contas a Receber - controle Geral\Pagamentos\Pagamentos\PagamentosHoffman.xlsx')

df_notas.columns = df_notas.columns.str.strip()
df_lancamentos.columns = df_lancamentos.columns.str.strip()
df_pagamentos.columns = df_pagamentos.columns.str.strip()


# 2. Agrupar e somar a tabela de Pagamentos pela Chave_Unica_NF
pagamentos_agrupados = df_pagamentos.groupby('Chave_Unica_NF')['Valor'].sum().reset_index()
pagamentos_agrupados.rename(columns={'Valor': 'Total_Pagos'}, inplace=True)

# 3. Agrupar e somar a tabela de Lançamentos pela Chave_Unica_NF
lancamentos_agrupados = df_lancamentos.groupby('Chave_Unica_NF')['Valor'].sum().reset_index()
lancamentos_agrupados.rename(columns={'Valor': 'Total_Lancamentos'}, inplace=True)

# 4. Mesclar (PROCV/Left Join) as somas na base principal de Notas Fiscais
df_consolidado = pd.merge(df_notas, pagamentos_agrupados, on='Chave_Unica_NF', how='left')
df_consolidado = pd.merge(df_consolidado, lancamentos_agrupados, on='Chave_Unica_NF', how='left')

# 5. Tratar os "Vazios" (Notas que ainda não tiveram pagamento ou lançamento viram 0)
df_consolidado['Total_Pagos'] = df_consolidado['Total_Pagos'].fillna(0)
df_consolidado['Total_Lancamentos'] = df_consolidado['Total_Lancamentos'].fillna(0)

# 6. Calcular o Saldo Atual aplicando a sua regra de negócio
df_consolidado['Saldo_Atual'] = df_consolidado['Valor Líquido Onguard'] - (df_consolidado['Total_Pagos'] + df_consolidado['Total_Lancamentos'])



# 8. Exportar o resultado final pronto para a equipe usar
caminho_final = r'C:\Contas a Receber - controle Geral\Notas Fiscais\Notas_Fiscais_Atualizadas.xlsx'

df_consolidado.to_excel(caminho_final, index=False)

print("✅ Sucesso! A planilha com os saldos atualizados foi gerada na pasta Notas Fiscais.")