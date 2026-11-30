# Projeto Final — Gestão de Vendas e Estoque com MySQL

**Projeto demonstrativo de portfólio**, desenvolvido como aplicação prática dos conteúdos de Banco de Dados MySQL, do básico ao avançado.

## Objetivo
Modelar um banco de dados relacional para uma pequena loja, permitindo registrar clientes, produtos, pedidos, itens vendidos, pagamentos e movimentações de estoque. O projeto demonstra criação e relacionamento de tabelas, integridade referencial, consultas SQL, agregações, subconsultas, CTEs, funções de janela, views, procedures e triggers.

> Este é um projeto autoral de estudo para portfólio. Não é uma atividade oficial emitida pela plataforma do curso.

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

## Como executar
1. Abra o MySQL Workbench (ou outro cliente MySQL).
2. Abra `sql/projeto_gestao_vendas.sql`.
3. Execute o script completo em um ambiente de estudo. Ele cria o banco `gestao_vendas`.
4. Para testar as consultas, vá à seção `CONSULTAS DE ANÁLISE` no final do arquivo e execute os blocos individualmente.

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

## O que praticar / demonstrar
1. DDL: `CREATE DATABASE`, `CREATE TABLE`, chaves primárias e estrangeiras.
2. DML: `INSERT`, `UPDATE` e `DELETE` (em ambiente de teste).
3. Consultas: `SELECT`, filtros, ordenação e `JOIN`.
4. Análise: `GROUP BY`, `HAVING`, funções agregadas e subconsultas.
5. SQL avançado: CTEs e funções de janela.
6. Objetos programáveis: `VIEW`, `PROCEDURE` e `TRIGGER`.

## Sugestão de publicação no LinkedIn
"Concluí um projeto prático de banco de dados com MySQL: um sistema de gestão de vendas e estoque. Modelei as tabelas e seus relacionamentos e pratiquei consultas com JOIN, agregações, subconsultas, CTEs e funções de janela, além de criar uma view, uma procedure e uma trigger. O projeto foi uma forma de consolidar os conteúdos estudados no curso de Banco de Dados MySQL, do básico ao avançado."

## Observações
- Valores monetários usam `DECIMAL`, evitando imprecisão de ponto flutuante.
- O script utiliza `InnoDB` e `utf8mb4`.
- A trigger impede a inclusão de item quando o estoque é insuficiente e atualiza o saldo após a venda.
- A procedure registra uma entrada de estoque e mantém o histórico de movimentações.

## Publicar no GitHub
1. Extraia o ZIP.
2. No GitHub, crie um repositório público chamado `projeto-gestao-vendas-mysql`.
3. Envie os arquivos e pastas mantendo a estrutura do projeto.
4. Confira se o `README.md` aparece na página inicial do repositório.

Sugestão de descrição do repositório: `Projeto de estudo em MySQL para gestão de vendas, pedidos e estoque.`
