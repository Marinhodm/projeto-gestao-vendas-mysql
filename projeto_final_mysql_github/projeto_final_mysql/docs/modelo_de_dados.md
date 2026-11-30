# Modelo lógico (visão simplificada)

```mermaid
erDiagram
    CLIENTES ||--o{ PEDIDOS : realiza
    PEDIDOS ||--|{ ITENS_PEDIDO : contem
    PRODUTOS ||--o{ ITENS_PEDIDO : aparece_em
    CATEGORIAS ||--o{ PRODUTOS : classifica
    PEDIDOS ||--o{ PAGAMENTOS : recebe
    PRODUTOS ||--o{ MOVIMENTACOES_ESTOQUE : registra

    CLIENTES {
        int id_cliente PK
        varchar nome
        varchar email UK
    }
    CATEGORIAS {
        int id_categoria PK
        varchar nome UK
    }
    PRODUTOS {
        int id_produto PK
        int id_categoria FK
        decimal preco
        int estoque
    }
    PEDIDOS {
        int id_pedido PK
        int id_cliente FK
        datetime data_pedido
        enum status
    }
    ITENS_PEDIDO {
        int id_item PK
        int id_pedido FK
        int id_produto FK
        int quantidade
        decimal preco_unitario
    }
    PAGAMENTOS {
        int id_pagamento PK
        int id_pedido FK
        decimal valor
        enum metodo
        enum status
    }
    MOVIMENTACOES_ESTOQUE {
        int id_movimentacao PK
        int id_produto FK
        enum tipo
        int quantidade
    }
```
