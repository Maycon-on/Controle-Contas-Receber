# Pipeline Externo de Auditoria e Conciliação — Contas a Receber (Power Query + Python)

> **Nota de Privacidade:** Todos os dados, valores, documentos e nomes contidos nos arquivos `.csv` e `.xlsx` deste repositório são **fictícios/anonimizados**, criados exclusivamente para demonstração técnica da arquitetura de conciliação.

## Contexto e Problema de Negócio

Em operações onde o ERP apresenta inconsistências na composição de saldos de clientes — e a área financeira **não possui acesso direto ao banco de dados (SQL)** para auditoria —, depender apenas de relatórios estáticos gera risco operacional e distorções no Aging List.

Este projeto resolve esse gargalo construindo um **pipeline externo auditável de ETL e Conciliação Financeira**, combinando **Excel Power Query (Linguagem M)** para ingestão e padronização de relatórios brutos do ERP com **Python (`pandas`)** para cruzamento relacional e apuração do saldo aberto por Nota Fiscal.

---

## Arquitetura da Solução

O fluxo de dados é dividido em três etapas:

1. **Extração (ERP → CSV/XLSX):**
   - Partida inicial com o fechamento auditado (`CargaInicial.xlsx` - Aging Agosto).
   - Exportações mensais brutas de faturamento do ERP (`Nf_Hoffman_setembro.csv`, `Nf_Hoffman_Outubro.csv`) com cabeçalhos genéricos (`Text5`, `Text14`, `Text43`, etc.).
   - Exportação bruta de movimentações e baixas financeiras (`BaixasSistema.csv`).

2. **Transformação e Padronização (Power Query / Linguagem M):**
   - **`Notas Fiscais Hoffman.xlsx`**: Padroniza layouts legados e exportações mensais do ERP, classifica automaticamente clientes `PF`/`PJ` pela quantidade de dígitos numéricos do documento, gera a chave primária composta `Chave_Unica_NF` (`Nº Documento-COD_FILIAL`) e empilha o histórico (`Table.Combine`).
   - **`PagamentosHoffman.xlsx`**: Filtra entradas efetivas de caixa no banco (`Pagamento` e `Juros` liquidados no `Santander`) e gera IDs incrementais auditáveis (`HOFFMANN_1`, `HOFFMANN_2`...).
   - **`LançamentosHoffman.xlsx`**: Isola movimentações não-caixa que afetam o título (`Desconto`, `Devolucao` e ajuste contábil de `Juros`).

3. **Conciliação e Apuração de Saldo (`Algoritmo.py`):**
   - Agrupa pagamentos e lançamentos pela `Chave_Unica_NF`.
   - Executa `Left Join` contra a base consolidada de Notas Fiscais.
   - Calcula o `Saldo_Atual` e exporta a base final `Notas_Fiscais_Atualizadas.xlsx`.

---

## Regra de Negócio e Tratamento Contábil de Juros

A apuração do saldo aberto de cada título segue a equação:

$$\text{Saldo Atual} = \text{Valor Líquido Original} - (\text{Total Pagos} + \text{Total Lançamentos})$$

**Como o pipeline evita saldos negativos em pagamentos com juros:**
- Quando um título é pago em atraso, o valor recebido no banco contempla **Principal + Juros** (ambos somados em `Total_Pagos` para refletir a entrada real de caixa).
- Para que o excedente de juros não reduza indevidamente o saldo principal da Nota Fiscal (gerando saldo negativo), o script M de `Outros Lançamentos` captura a rubrica de `Juros` e **inverte seu sinal (`Valor * -1`)**.
- Na soma `Total_Pagos + Total_Lancamentos`, o efeito do juros sobre o principal se anula matematicamente, mantendo a rastreabilidade tanto do caixa quanto da baixa exata do título.

---

## Estrutura do Repositório

- `power_query/`: Scripts em Linguagem M (`.pq`) extraídos das planilhas para revisão de código e versionamento.
- `Notas Fiscais/`: Carga inicial, extrações mensais de faturamento (CSV), consolidador Power Query e output final atualizado.
- `Pagamentos/`: Base bruta de baixas do ERP e planilhas separadas de Pagamentos (Caixa) e Outros Lançamentos.
- `Algoritmo.py`: Script Python responsável pelo cruzamento relacional e geração da planilha final de controle.

---

## Como Executar

1. Clone este repositório:
   ```bash
   git clone [https://github.com/SEU-USUARIO/conciliacao-contas-a-receber.git](https://github.com/SEU-USUARIO/conciliacao-contas-a-receber.git)
   cd conciliacao-contas-a-receber