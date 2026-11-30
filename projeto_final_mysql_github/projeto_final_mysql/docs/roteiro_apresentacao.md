# Roteiro de apresentação

## Problema
Uma loja precisa organizar clientes, catálogo, pedidos, pagamentos e estoque em um banco relacional.

## Decisões de modelagem
- Cada entidade principal possui uma chave primária.
- Chaves estrangeiras garantem os relacionamentos.
- `itens_pedido` resolve o relacionamento muitos-para-muitos entre pedidos e produtos.
- `preco_unitario` é armazenado no item para preservar o preço praticado no momento da venda.
- O estoque é atualizado pela trigger no momento da inclusão de um item.
- A procedure centraliza o registro de reposições de estoque.

## Demonstrações recomendadas
1. Executar a criação das tabelas e conferir os relacionamentos.
2. Consultar pedidos com `JOIN`.
3. Calcular faturamento por cliente com `GROUP BY` e `HAVING`.
4. Encontrar produtos acima do preço médio com subconsulta.
5. Exibir ranking com `DENSE_RANK()`.
6. Consultar a view `vw_resumo_pedidos`.
7. Registrar uma reposição usando a procedure e conferir o histórico.

## Limitação didática
O projeto é um cenário simplificado. Em um sistema real, cancelamentos, devoluções, concorrência de estoque, auditoria e transações precisariam de regras adicionais.
