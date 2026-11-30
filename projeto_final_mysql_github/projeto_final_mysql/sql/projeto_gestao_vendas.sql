-- ============================================================
-- PROJETO: GESTAO DE VENDAS E ESTOQUE
-- MySQL 8.0+
-- Projeto demonstrativo de portfolio
-- ============================================================

DROP DATABASE IF EXISTS gestao_vendas;
CREATE DATABASE gestao_vendas
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE gestao_vendas;

-- 1. ESTRUTURA (DDL)
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    cidade VARCHAR(80),
    estado CHAR(2),
    data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(80) NOT NULL UNIQUE,
    descricao VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT NOT NULL,
    nome VARCHAR(120) NOT NULL,
    descricao VARCHAR(255),
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_produto_preco CHECK (preco >= 0),
    CONSTRAINT chk_produto_estoque CHECK (estoque >= 0),
    CONSTRAINT fk_produto_categoria FOREIGN KEY (id_categoria)
        REFERENCES categorias(id_categoria)
) ENGINE=InnoDB;

CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    data_pedido DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('ABERTO','PAGO','ENVIADO','CANCELADO') NOT NULL DEFAULT 'ABERTO',
    observacao VARCHAR(255),
    CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
) ENGINE=InnoDB;

CREATE TABLE itens_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_item_quantidade CHECK (quantidade > 0),
    CONSTRAINT chk_item_preco CHECK (preco_unitario >= 0),
    CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedidos(id_pedido),
    CONSTRAINT fk_item_produto FOREIGN KEY (id_produto)
        REFERENCES produtos(id_produto)
) ENGINE=InnoDB;

CREATE TABLE pagamentos (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    data_pagamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    valor DECIMAL(10,2) NOT NULL,
    metodo ENUM('PIX','CARTAO','DINHEIRO','BOLETO') NOT NULL,
    status ENUM('PENDENTE','APROVADO','ESTORNADO') NOT NULL DEFAULT 'PENDENTE',
    CONSTRAINT chk_pagamento_valor CHECK (valor > 0),
    CONSTRAINT fk_pagamento_pedido FOREIGN KEY (id_pedido)
        REFERENCES pedidos(id_pedido)
) ENGINE=InnoDB;

CREATE TABLE movimentacoes_estoque (
    id_movimentacao INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    tipo ENUM('ENTRADA','SAIDA','AJUSTE') NOT NULL,
    quantidade INT NOT NULL,
    motivo VARCHAR(150) NOT NULL,
    data_movimentacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_movimentacao_quantidade CHECK (quantidade > 0),
    CONSTRAINT fk_movimentacao_produto FOREIGN KEY (id_produto)
        REFERENCES produtos(id_produto)
) ENGINE=InnoDB;

CREATE INDEX idx_pedidos_data ON pedidos(data_pedido);
CREATE INDEX idx_pedidos_status ON pedidos(status);
CREATE INDEX idx_produtos_nome ON produtos(nome);

-- 2. DADOS DE EXEMPLO (DML)
INSERT INTO clientes (nome, email, telefone, cidade, estado) VALUES
('Ana Souza','ana.souza@email.com','9299000-1001','Manaus','AM'),
('Bruno Lima','bruno.lima@email.com','9299000-1002','Manaus','AM'),
('Carla Mendes','carla.mendes@email.com','1199000-1003','Sao Paulo','SP'),
('Diego Alves','diego.alves@email.com','1199000-1004','Campinas','SP'),
('Elisa Rocha','elisa.rocha@email.com','3199000-1005','Belo Horizonte','MG'),
('Felipe Costa','felipe.costa@email.com','8599000-1006','Fortaleza','CE');

INSERT INTO categorias (nome, descricao) VALUES
('Perifericos','Acessorios e perifericos de computador'),
('Armazenamento','Dispositivos para armazenamento de dados'),
('Hardware','Componentes internos para computadores');

INSERT INTO produtos (id_categoria, nome, descricao, preco, estoque) VALUES
(1,'Mouse USB','Mouse optico com fio',49.90,40),
(1,'Teclado USB','Teclado ABNT2',89.90,30),
(1,'Headset','Headset com microfone',129.90,20),
(2,'SSD 480 GB','SSD SATA 2.5 polegadas',219.90,15),
(2,'SSD NVMe 500 GB','SSD M.2 NVMe',279.90,12),
(3,'Memoria RAM 8 GB','Modulo DDR4',139.90,25),
(3,'Placa-mae A520','Placa-mae AM4',399.90,8),
(3,'Processador Ryzen 5','Processador de seis nucleos',699.90,6);

INSERT INTO pedidos (id_cliente, data_pedido, status, observacao) VALUES
(1,'2026-10-03 10:15:00','PAGO','Compra pelo site'),
(2,'2026-10-05 14:20:00','ENVIADO','Entrega expressa'),
(3,'2026-10-08 09:00:00','PAGO',NULL),
(1,'2026-10-12 16:45:00','ABERTO','Aguardando pagamento'),
(4,'2026-10-15 11:30:00','PAGO',NULL),
(5,'2026-10-20 13:10:00','CANCELADO','Cancelado pelo cliente'),
(6,'2026-10-22 17:25:00','ENVIADO',NULL);

-- A trigger abaixo atualiza o estoque automaticamente ao inserir itens.
DELIMITER $$
CREATE TRIGGER trg_baixa_estoque_item
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque INT;

    SELECT estoque INTO v_estoque
    FROM produtos
    WHERE id_produto = NEW.id_produto
    FOR UPDATE;

    IF v_estoque IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Produto nao encontrado.';
    END IF;

    IF v_estoque < NEW.quantidade THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Estoque insuficiente para esta venda.';
    END IF;

    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    INSERT INTO movimentacoes_estoque
        (id_produto, tipo, quantidade, motivo)
    VALUES
        (NEW.id_produto, 'SAIDA', NEW.quantidade,
         CONCAT('Venda do pedido ', NEW.id_pedido));
END$$
DELIMITER ;

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(1,1,2,49.90),
(1,4,1,219.90),
(2,2,1,89.90),
(2,3,1,129.90),
(3,5,1,279.90),
(3,6,2,139.90),
(4,1,1,49.90),
(5,7,1,399.90),
(5,8,1,699.90),
(7,4,1,219.90),
(7,2,1,89.90);

INSERT INTO pagamentos (id_pedido, valor, metodo, status) VALUES
(1,319.70,'PIX','APROVADO'),
(2,219.80,'CARTAO','APROVADO'),
(3,559.70,'PIX','APROVADO'),
(5,1099.80,'CARTAO','APROVADO'),
(7,309.80,'BOLETO','APROVADO');

-- 3. VIEW: resumo financeiro por pedido
CREATE VIEW vw_resumo_pedidos AS
SELECT
    p.id_pedido,
    c.nome AS cliente,
    p.data_pedido,
    p.status,
    COALESCE(SUM(ip.quantidade * ip.preco_unitario), 0) AS total_pedido
FROM pedidos p
JOIN clientes c ON c.id_cliente = p.id_cliente
LEFT JOIN itens_pedido ip ON ip.id_pedido = p.id_pedido
GROUP BY p.id_pedido, c.nome, p.data_pedido, p.status;

-- 4. PROCEDURE: registrar entrada no estoque
DELIMITER $$
CREATE PROCEDURE sp_registrar_entrada_estoque(
    IN p_id_produto INT,
    IN p_quantidade INT,
    IN p_motivo VARCHAR(150)
)
BEGIN
    IF p_quantidade <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A quantidade deve ser maior que zero.';
    END IF;

    UPDATE produtos
    SET estoque = estoque + p_quantidade
    WHERE id_produto = p_id_produto;

    IF ROW_COUNT() = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Produto nao encontrado.';
    END IF;

    INSERT INTO movimentacoes_estoque
        (id_produto, tipo, quantidade, motivo)
    VALUES
        (p_id_produto, 'ENTRADA', p_quantidade, p_motivo);
END$$
DELIMITER ;

-- Exemplo de uso da procedure (opcional):
-- CALL sp_registrar_entrada_estoque(1, 10, 'Reposicao de fornecedor');

-- ============================================================
-- 5. CONSULTAS DE ANALISE
-- Execute cada consulta separadamente para explorar os resultados.
-- ============================================================

-- 5.1 Listar produtos com suas categorias (INNER JOIN)
SELECT pr.id_produto, pr.nome AS produto, ca.nome AS categoria,
       pr.preco, pr.estoque
FROM produtos pr
INNER JOIN categorias ca ON ca.id_categoria = pr.id_categoria
ORDER BY ca.nome, pr.nome;

-- 5.2 Pedidos com nome do cliente e valor total (JOIN + agregacao)
SELECT id_pedido, cliente, status, total_pedido
FROM vw_resumo_pedidos
ORDER BY data_pedido DESC;

-- 5.3 Faturamento por cliente (GROUP BY + HAVING)
SELECT c.id_cliente, c.nome,
       SUM(ip.quantidade * ip.preco_unitario) AS total_comprado
FROM clientes c
JOIN pedidos p ON p.id_cliente = c.id_cliente
JOIN itens_pedido ip ON ip.id_pedido = p.id_pedido
WHERE p.status <> 'CANCELADO'
GROUP BY c.id_cliente, c.nome
HAVING SUM(ip.quantidade * ip.preco_unitario) > 100
ORDER BY total_comprado DESC;

-- 5.4 Produtos nunca vendidos (LEFT JOIN + IS NULL)
SELECT pr.id_produto, pr.nome
FROM produtos pr
LEFT JOIN itens_pedido ip ON ip.id_produto = pr.id_produto
WHERE ip.id_item IS NULL;

-- 5.5 Produtos acima do preco medio (subconsulta)
SELECT nome, preco
FROM produtos
WHERE preco > (SELECT AVG(preco) FROM produtos)
ORDER BY preco DESC;

-- 5.6 Produtos com estoque baixo (CASE)
SELECT nome, estoque,
       CASE
           WHEN estoque <= 5 THEN 'CRITICO'
           WHEN estoque <= 10 THEN 'ATENCAO'
           ELSE 'NORMAL'
       END AS situacao_estoque
FROM produtos
ORDER BY estoque;

-- 5.7 Faturamento mensal (DATE_FORMAT + agregacao)
SELECT DATE_FORMAT(p.data_pedido, '%Y-%m') AS mes,
       SUM(ip.quantidade * ip.preco_unitario) AS faturamento
FROM pedidos p
JOIN itens_pedido ip ON ip.id_pedido = p.id_pedido
WHERE p.status <> 'CANCELADO'
GROUP BY DATE_FORMAT(p.data_pedido, '%Y-%m')
ORDER BY mes;

-- 5.8 Ranking de produtos por receita (CTE + funcao de janela)
WITH receita_produto AS (
    SELECT pr.id_produto, pr.nome,
           SUM(ip.quantidade * ip.preco_unitario) AS receita
    FROM produtos pr
    JOIN itens_pedido ip ON ip.id_produto = pr.id_produto
    JOIN pedidos p ON p.id_pedido = ip.id_pedido
    WHERE p.status <> 'CANCELADO'
    GROUP BY pr.id_produto, pr.nome
)
SELECT id_produto, nome, receita,
       DENSE_RANK() OVER (ORDER BY receita DESC) AS posicao
FROM receita_produto
ORDER BY posicao, nome;

-- 5.9 Comparar valor de cada pedido com a media geral (CTE)
WITH totais AS (
    SELECT id_pedido, cliente, total_pedido
    FROM vw_resumo_pedidos
    WHERE status <> 'CANCELADO'
)
SELECT id_pedido, cliente, total_pedido,
       ROUND(AVG(total_pedido) OVER (), 2) AS media_pedidos,
       ROUND(total_pedido - AVG(total_pedido) OVER (), 2) AS diferenca_media
FROM totais
ORDER BY total_pedido DESC;

-- 5.10 Historico de movimentacoes de estoque
SELECT me.data_movimentacao, pr.nome, me.tipo,
       me.quantidade, me.motivo
FROM movimentacoes_estoque me
JOIN produtos pr ON pr.id_produto = me.id_produto
ORDER BY me.data_movimentacao DESC, me.id_movimentacao DESC;

-- 5.11 Pagamentos aprovados por metodo
SELECT metodo, COUNT(*) AS quantidade_pagamentos,
       SUM(valor) AS valor_total
FROM pagamentos
WHERE status = 'APROVADO'
GROUP BY metodo
ORDER BY valor_total DESC;

-- 5.12 Clientes sem pedidos (NOT EXISTS)
SELECT c.id_cliente, c.nome
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1
    FROM pedidos p
    WHERE p.id_cliente = c.id_cliente
);

-- FIM DO PROJETO
