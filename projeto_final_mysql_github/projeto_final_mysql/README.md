# Projeto Final — Gestão de Vendas e Estoque com MySQL

**Projeto demonstrativo de portfólio**, desenvolvido como aplicação prática dos conteúdos de Banco de Dados MySQL, do básico ao avançado.

## Objetivo
Modelar um banco de dados relacional para uma pequena loja, permitindo registrar clientes, produtos, pedidos, itens vendidos, pagamentos e movimentações de estoque. O projeto demonstra criação e relacionamento de tabelas, integridade referencial, consultas SQL, agregações, subconsultas, CTEs, funções de janela, views, procedures e triggers.


## Tecnologias
- MySQL 8.0+
- SQL

## Estrutura do repositório
```text
projeto_final_mysql/
├── README.md
├── LICENSE
├── .gitignore
├── sql/
│   └── projeto_gestao_vendas.sql
└── docs/
    ├── modelo_de_dados.md
    └── roteiro_apresentacao.md
```

**Atenção:** o script começa com `DROP DATABASE IF EXISTS gestao_vendas`. Se já existir um banco com esse nome e dados importantes, faça backup ou remova essa linha antes de executar.

## Estrutura do banco
- `clientes`: dados dos clientes.
- `categorias`: classificação dos produtos.
- `produtos`: catálogo e saldo atual de estoque.
- `pedidos`: cabeçalho dos pedidos.
- `itens_pedido`: produtos e quantidades de cada pedido.
- `pagamentos`: pagamentos associados aos pedidos.
- `movimentacoes_estoque`: histórico de entradas e saídas.

## Relacionamentos
- Um cliente pode realizar vários pedidos.
- Um pedido possui um ou vários itens.
- Um produto pode aparecer em vários itens de pedido.
- Uma categoria agrupa vários produtos.
- Um pedido pode possuir pagamentos registrados.
- Um produto pode possuir várias movimentações de estoque.





