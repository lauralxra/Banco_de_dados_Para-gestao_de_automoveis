
-- PROJETO: SISTEMA DE GESTÃO DE AUTOMÓVEIS (UFRPE - BANCO DE DADOS)
-- SGBD: MySQL 8.0+


DROP DATABASE IF EXISTS sistema_automoveis;
CREATE DATABASE sistema_automoveis
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE sistema_automoveis;


-- 1. DDL - CRIAÇÃO DAS TABELAS E RESTRIÇÕES


CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf_cnpj VARCHAR(18) NOT NULL UNIQUE,
    telefone VARCHAR(15) NOT NULL,
    rua VARCHAR(100),
    cep VARCHAR(9),
    numero VARCHAR(10),
    complemento VARCHAR(50),
    bairro VARCHAR(60),
    cidade VARCHAR(60)
);

CREATE TABLE filial (
    id_filial INT AUTO_INCREMENT PRIMARY KEY,
    nome_filial VARCHAR(100) NOT NULL,
    cnpj_filial VARCHAR(18) NOT NULL UNIQUE,
    id_gerente INT NULL,
    rua VARCHAR(100),
    cep VARCHAR(9),
    numero VARCHAR(10),
    bairro VARCHAR(60),
    cidade VARCHAR(60)
);

CREATE TABLE funcionario (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    cargo VARCHAR(50) NOT NULL,
    salario DECIMAL(10, 2),
    data_contratacao DATE NOT NULL,
    data_inicio DATE NOT NULL,
    horas_trabalhadas INT DEFAULT 0,
    id_filial INT NOT NULL,
    id_supervisor INT NULL,
    rua VARCHAR(100),
    numero VARCHAR(10),
    bairro VARCHAR(60),
    cidade VARCHAR(60),
    cep VARCHAR(9),
    CONSTRAINT fk_funcionario_filial FOREIGN KEY (id_filial) REFERENCES filial(id_filial),
    CONSTRAINT fk_funcionario_supervisor FOREIGN KEY (id_supervisor) REFERENCES funcionario(id_funcionario)
);

CREATE TABLE veiculo (
    chassi VARCHAR(17) PRIMARY KEY,
    modelo VARCHAR(50) NOT NULL,
    marca VARCHAR(50) NOT NULL,
    ano INT,
    cor VARCHAR(30),
    preco DECIMAL(12, 2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Disponível',
    id_filial INT NOT NULL,
    CONSTRAINT fk_veiculo_filial FOREIGN KEY (id_filial) REFERENCES filial(id_filial)
);

CREATE TABLE venda (
    id_venda INT AUTO_INCREMENT PRIMARY KEY,
    data_venda DATE NOT NULL,
    valor_total DECIMAL(12, 2) NOT NULL,
    forma_pagamento VARCHAR(30) NOT NULL,
    id_cliente INT NOT NULL,
    id_funcionario INT NOT NULL,
    chassi VARCHAR(17) NOT NULL UNIQUE,
    id_filial INT NOT NULL,
    CONSTRAINT fk_venda_cliente FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente),
    CONSTRAINT fk_venda_funcionario FOREIGN KEY (id_funcionario) REFERENCES funcionario(id_funcionario),
    CONSTRAINT fk_venda_veiculo FOREIGN KEY (chassi) REFERENCES veiculo(chassi),
    CONSTRAINT fk_venda_filial FOREIGN KEY (id_filial) REFERENCES filial(id_filial)
);


-- 2. DML - INSERÇÃO DOS DADOS (FILIAIS, FUNCIONÁRIOS, CLIENTES, VEÍCULOS, VENDAS)


-- 2.1 Inserir Filiais (inicialmente com id_gerente NULL)
INSERT INTO filial (nome_filial, cnpj_filial, id_gerente, rua, cep, numero, bairro, cidade) VALUES
('Concessionária Recife Matriz', '12.345.678/0001-90', NULL, 'Av. Conde da Boa Vista', '50060-004', '1200', 'Boa Vista', 'Recife'),
('Concessionária Olinda Norte', '12.345.678/0002-71', NULL, 'Av. Getúlio Vargas', '53030-010', '850', 'Bairro Novo', 'Olinda'),
('Concessionária Jaboatão Sul', '12.345.678/0003-52', NULL, 'Av. Bernardo Vieira de Melo', '54410-010', '2100', 'Piedade', 'Jaboatão dos Guararapes');

-- 2.2 Inserir os 3 Gerentes (IDs 1, 2 e 3)
INSERT INTO funcionario (nome, cpf, cargo, salario, data_contratacao, data_inicio, horas_trabalhadas, id_filial, id_supervisor, rua, numero, bairro, cidade, cep) VALUES
('Carlos Eduardo Silva', '111.222.333-44', 'Gerente', 8500.00, '2023-02-01', '2023-02-05', 160, 1, NULL, 'Rua da Aurora', '450', 'Santo Amaro', 'Recife', '50050-000'),
('Fernanda Lima Rocha', '222.333.444-55', 'Gerente', 8200.00, '2023-06-10', '2023-06-15', 160, 2, NULL, 'Rua do Sol', '120', 'Carmo', 'Olinda', '53120-010'),
('Roberto Alves Neto', '333.444.555-66', 'Gerente', 8400.00, '2023-08-01', '2023-08-03', 160, 3, NULL, 'Rua das Calçadas', '340', 'Piedade', 'Jaboatão dos Guararapes', '54400-100');

-- 2.3 Vincular cada Gerente à sua Filial e ativar NOT NULL + FK
UPDATE filial SET id_gerente = 1 WHERE id_filial = 1;
UPDATE filial SET id_gerente = 2 WHERE id_filial = 2;
UPDATE filial SET id_gerente = 3 WHERE id_filial = 3;

ALTER TABLE filial
    MODIFY id_gerente INT NOT NULL,
    ADD CONSTRAINT fk_filial_gerente FOREIGN KEY (id_gerente) REFERENCES funcionario(id_funcionario);

-- 2.4 Inserir Vendedores e Consultor Técnico (IDs 4 a 8)
INSERT INTO funcionario (nome, cpf, cargo, salario, data_contratacao, data_inicio, horas_trabalhadas, id_filial, id_supervisor, rua, numero, bairro, cidade, cep) VALUES
('Mariana Costa', '444.555.666-77', 'Vendedor', 3200.00, '2024-03-10', '2024-03-12', 160, 1, 1, 'Rua do Espinheiro', '310', 'Espinheiro', 'Recife', '52020-020'),
('Lucas Mendes', '555.666.777-88', 'Vendedor', 3100.00, '2024-07-01', '2024-07-03', 152, 1, 1, 'Av. Rosa e Silva', '980', 'Aflitos', 'Recife', '52050-020'),
('Beatriz Santos', '666.777.888-99', 'Vendedor', 3300.00, '2024-01-15', '2024-01-18', 168, 2, 2, 'Av. Carlos de Lima Cavalcanti', '1420', 'Casa Caiada', 'Olinda', '53130-530'),
('Thiago Ferreira', '777.888.999-00', 'Vendedor', 3250.00, '2024-05-20', '2024-05-22', 160, 3, 3, 'Rua Maria Carolina', '215', 'Boa Viagem', 'Recife', '51020-220'),
('Camila Oliveira', '888.999.000-11', 'Consultor Técnico', 4100.00, '2024-02-12', '2024-02-14', 160, 1, 1, 'Rua Benfica', '510', 'Madalena', 'Recife', '50720-001');

-- 2.5 Inserir Clientes (Pessoa Física e Pessoa Jurídica)
INSERT INTO cliente (nome, cpf_cnpj, telefone, rua, cep, numero, complemento, bairro, cidade) VALUES
('João Pedro Almeida', '987.654.321-00', '(81) 98888-1111', 'Av. Boa Viagem', '51011-000', '2500', 'Apto 802', 'Boa Viagem', 'Recife'),
('Logística Nordeste Ltda', '45.678.910/0001-55', '(81) 3222-4455', 'Rodovia BR-101 Sul', '54335-000', '500', 'Galpão B', 'Prazeres', 'Jaboatão dos Guararapes'),
('Ana Carolina Souza', '123.987.456-10', '(81) 99777-2233', 'Rua Zeferino Agra', '53130-110', '74', NULL, 'Casa Caiada', 'Olinda'),
('Construtora Horizonte S.A.', '78.123.456/0001-88', '(81) 3465-9000', 'Av. Conselheiro Aguiar', '51020-020', '1890', 'Sala 1104', 'Boa Viagem', 'Recife'),
('Rafael Gomes da Silva', '321.654.987-22', '(81) 99123-4567', 'Rua das Ninfas', '50070-050', '145', 'Bloco A', 'Soledade', 'Recife'),
('Clínica Vida Saudável Ltda', '33.987.654/0001-12', '(81) 3341-7788', 'Av. Agamenon Magalhães', '52010-040', '2900', 'Térreo', 'Derby', 'Recife'),
('Juliana Martins Pereira', '654.321.789-33', '(81) 98456-7890', 'Av. Caxangá', '50731-000', '3410', 'Casa 04', 'Iputinga', 'Recife'),
('Pedro Henrique Barbosa', '789.456.123-44', '(81) 99654-3210', 'Rua Setúbal', '51030-010', '612', 'Apto 401', 'Boa Viagem', 'Recife');

-- 2.6 Inserir Veículos (15 veículos distribuídos entre as 3 filiais)
INSERT INTO veiculo (chassi, modelo, marca, ano, cor, preco, status, id_filial) VALUES
('9BWZZZ377VT004251', 'Corolla XEi', 'Toyota', 2025, 'Prata', 148900.00, 'Disponível', 1),
('8ADZZZ123AB998877', 'Pulse Audace', 'Fiat', 2026, 'Branco', 115500.00, 'Disponível', 1),
('93HFC2630KZ102938', 'Civic Touring', 'Honda', 2024, 'Preto', 162000.00, 'Vendido', 1),
('9BRBL3HE8P0112233', 'Corolla XEi', 'Toyota', 2025, 'Branco', 151000.00, 'Vendido', 1),
('9BRBL3HE8P0778899', 'Corolla XEi', 'Toyota', 2026, 'Preto', 154000.00, 'Vendido', 1),
('9BWAB45U1PT556677', 'Polo Highline', 'Volkswagen', 2025, 'Azul', 118900.00, 'Em Manutenção', 1),
('9BRBL3HE8P0445566', 'Corolla Altis', 'Toyota', 2026, 'Cinza', 178500.00, 'Vendido', 2),
('9BD358A1MPY778899', 'Pulse Audace', 'Fiat', 2025, 'Vermelho', 112000.00, 'Vendido', 2),
('9BHBG51CAKP334455', 'HB20 Platinum', 'Hyundai', 2026, 'Prata', 104900.00, 'Disponível', 2),
('936CL21B0RG889900', '208 Griffe', 'Peugeot', 2024, 'Cinza', 96000.00, 'Em Manutenção', 2),
('9BHBG51CAKP667788', 'HB20 Comfort', 'Hyundai', 2025, 'Branco', 92500.00, 'Vendido', 3),
('98867512XPK990011', 'Compass Longitude', 'Jeep', 2025, 'Preto', 184000.00, 'Vendido', 3),
('98867512XPK223344', 'Compass Limited', 'Jeep', 2026, 'Cinza', 205000.00, 'Disponível', 3),
('9BD358A1MPY112200', 'Strada Volcano', 'Fiat', 2026, 'Branco', 129900.00, 'Vendido', 3),
('9BG148FK0RC334400', 'Onix Premier', 'Chevrolet', 2026, 'Vermelho', 114200.00, 'Disponível', 3);

-- 2.7 Inserir Vendas (8 vendas concluídas correspondentes aos veículos 'Vendido')
INSERT INTO venda (data_venda, valor_total, forma_pagamento, id_cliente, id_funcionario, chassi, id_filial) VALUES
('2026-07-15', 162000.00, 'Financiamento', 1, 4, '93HFC2630KZ102938', 1),
('2026-08-03', 151000.00, 'Pix', 2, 5, '9BRBL3HE8P0112233', 1),
('2026-08-19', 178500.00, 'À Vista', 3, 6, '9BRBL3HE8P0445566', 2),
('2026-08-27', 112000.00, 'Financiamento', 5, 6, '9BD358A1MPY778899', 2),
('2026-09-02', 92500.00, 'Consórcio', 7, 7, '9BHBG51CAKP667788', 3),
('2026-09-08', 184000.00, 'Pix', 4, 7, '98867512XPK990011', 3),
('2026-09-12', 154000.00, 'Financiamento', 1, 4, '9BRBL3HE8P0778899', 1),
('2026-09-15', 129900.00, 'À Vista', 2, 7, '9BD358A1MPY112200', 3);

-- =====================================================================
-- 2.8 CARGA COMPLEMENTAR DE DADOS (~300 NOVOS REGISTROS)
-- =====================================================================

-- 2.8.1 Inserir +7 Filiais (IDs 4 a 10)
INSERT INTO filial (nome_filial, cnpj_filial, id_gerente, rua, cep, numero, bairro, cidade) VALUES
('Concessionária Paulista Norte', '12.345.678/0004-24', 1, 'Av. Dr. Cláudio José Gueiros Leite', '53425-030', '2480', 'Janga', 'Paulista'),
('Concessionária Caruaru Agreste', '12.345.678/0005-25', 1, 'Av. Agamenon Magalhães', '55012-090', '897', 'Maurício de Nassau', 'Caruaru'),
('Concessionária Petrolina Vale', '12.345.678/0006-26', 1, 'Av. Monsenhor Ângelo Sampaio', '56304-020', '2308', 'Centro', 'Petrolina'),
('Concessionária Cabo de Santo Agostinho Sul', '12.345.678/0007-27', 1, 'Rodovia PE-60', '54510-000', '1569', 'Centro', 'Cabo de Santo Agostinho'),
('Concessionária Camaragibe Oeste', '12.345.678/0008-28', 1, 'Av. Dr. Belmino Correia', '54768-000', '2013', 'Timbi', 'Camaragibe'),
('Concessionária Garanhuns Planalto', '12.345.678/0009-29', 1, 'Av. Rui Barbosa', '55295-530', '298', 'Heliópolis', 'Garanhuns'),
('Concessionária Vitória de Santo Antão', '12.345.678/0010-30', 1, 'Av. Henrique de Holanda', '55602-000', '2817', 'Matriz', 'Vitória de Santo Antão');

-- 2.8.2 Inserir +52 Funcionários (IDs 9 a 60: 7 novos gerentes + 45 vendedores/consultores)
INSERT INTO funcionario (nome, cpf, cargo, salario, data_contratacao, data_inicio, horas_trabalhadas, id_filial, id_supervisor, rua, numero, bairro, cidade, cep) VALUES
('Bianca Almeida Vieira', '735.714.321-78', 'Gerente', 8613.12, '2024-06-08', '2024-06-10', 168, 4, NULL, 'Rua do Sol', '476', 'Bairro Novo', 'Olinda', '53030-010'),
('Marcelo Barbosa Carvalho', '195.466.361-66', 'Gerente', 8109.13, '2024-04-18', '2024-04-20', 160, 5, NULL, 'Rua da Aurora', '809', 'Torre', 'Recife', '50710-000'),
('Maria Soares Vasconcelos', '206.241.265-97', 'Gerente', 8332.86, '2024-03-23', '2024-03-25', 168, 6, NULL, 'Rua da Aurora', '222', 'Janga', 'Paulista', '53437-000'),
('Henrique Nascimento Teixeira', '719.972.238-72', 'Gerente', 8213.71, '2023-05-11', '2023-05-13', 164, 7, NULL, 'Av. Boa Viagem', '1173', 'Espinheiro', 'Recife', '52020-020'),
('Gabriela Freitas Souza', '345.142.473-61', 'Gerente', 8834.15, '2024-04-04', '2024-04-06', 164, 8, NULL, 'Av. Caxangá', '74', 'Janga', 'Paulista', '53437-000'),
('Daniel Monteiro Freitas', '905.347.389-85', 'Gerente', 8568.10, '2023-05-12', '2023-05-14', 168, 9, NULL, 'Av. Guararapes', '870', 'Torre', 'Recife', '50710-000'),
('Priscila Almeida Santana', '132.125.150-73', 'Gerente', 9047.38, '2024-09-22', '2024-09-24', 168, 10, NULL, 'Rua Benfica', '311', 'Piedade', 'Jaboatão dos Guararapes', '54410-010'),
('Diego Rocha Barbosa', '443.637.403-09', 'Consultor Técnico', 4443.96, '2025-08-22', '2025-08-24', 152, 5, 10, 'Rua Benfica', '187', 'Piedade', 'Jaboatão dos Guararapes', '54410-010'),
('Natália Monteiro Souza', '067.492.700-49', 'Vendedor', 3430.16, '2026-04-11', '2026-04-13', 168, 2, 2, 'Rua Manoel Borba', '1758', 'Graças', 'Recife', '52011-000'),
('João Lopes Nascimento', '381.332.293-72', 'Vendedor', 3154.10, '2026-06-22', '2026-06-24', 168, 4, 9, 'Av. Rui Barbosa', '2210', 'Espinheiro', 'Recife', '52020-020'),
('Amanda Gonçalves Lima', '972.110.799-99', 'Vendedor', 3201.45, '2024-12-02', '2024-12-04', 152, 5, 10, 'Av. Norte', '303', 'Janga', 'Paulista', '53437-000'),
('Letícia Vieira Lopes', '268.625.034-63', 'Vendedor', 3160.21, '2024-10-06', '2024-10-08', 164, 8, 13, 'Rua Benfica', '1171', 'Casa Caiada', 'Olinda', '53130-530'),
('Débora Martins Dias', '034.840.624-99', 'Vendedor', 3485.74, '2025-10-09', '2025-10-11', 152, 8, 13, 'Av. Conselheiro Aguiar', '424', 'Janga', 'Paulista', '53437-000'),
('João Andrade Cardoso', '060.503.062-76', 'Consultor Técnico', 4550.08, '2024-07-23', '2024-07-25', 164, 5, 10, 'Rua Benfica', '2491', 'Torre', 'Recife', '50710-000'),
('Daniel Lima Borges', '287.436.800-81', 'Vendedor', 3055.89, '2026-04-10', '2026-04-12', 164, 6, 11, 'Av. Conselheiro Aguiar', '608', 'Candeias', 'Jaboatão dos Guararapes', '54430-000'),
('André Lopes Coelho', '271.619.718-07', 'Vendedor', 3240.16, '2025-03-25', '2025-03-27', 152, 9, 14, 'Rua Real da Torre', '2138', 'Madalena', 'Recife', '50720-001'),
('Carolina Moura Marques', '205.910.242-82', 'Vendedor', 3208.01, '2026-05-22', '2026-05-24', 156, 9, 14, 'Rua do Espinheiro', '840', 'Candeias', 'Jaboatão dos Guararapes', '54430-000'),
('Diego Martins Cardoso', '192.774.222-27', 'Vendedor', 3485.97, '2024-06-03', '2024-06-05', 168, 5, 10, 'Rua da Aurora', '79', 'Graças', 'Recife', '52011-000'),
('Ana Gomes Fernandes', '326.335.295-56', 'Vendedor', 3365.35, '2025-05-17', '2025-05-19', 164, 3, 3, 'Rua da Hora', '95', 'Janga', 'Paulista', '53437-000'),
('Carlos Machado Coelho', '243.779.321-16', 'Consultor Técnico', 4481.63, '2025-01-10', '2025-01-12', 156, 10, 15, 'Av. Norte', '2490', 'Graças', 'Recife', '52011-000'),
('Ana Campos Monteiro', '591.238.402-06', 'Vendedor', 3444.30, '2024-11-23', '2024-11-25', 168, 8, 13, 'Rua da Hora', '997', 'Maurício de Nassau', 'Caruaru', '55012-090'),
('Patrícia Silva Ramos', '734.751.675-05', 'Vendedor', 3490.45, '2025-06-19', '2025-06-21', 160, 2, 2, 'Rua do Espinheiro', '1968', 'Boa Viagem', 'Recife', '51020-020'),
('Felipe Fernandes Carvalho', '283.288.449-12', 'Vendedor', 3389.03, '2024-10-14', '2024-10-16', 160, 10, 15, 'Rua das Ninfas', '2381', 'Casa Forte', 'Recife', '52061-420'),
('Gabriel Marques Galvão', '883.600.453-35', 'Vendedor', 3090.96, '2026-03-03', '2026-03-05', 160, 9, 14, 'Rua da Hora', '1469', 'Casa Forte', 'Recife', '52061-420'),
('Felipe Lopes Araújo', '080.496.175-16', 'Consultor Técnico', 4229.62, '2026-03-24', '2026-03-26', 164, 2, 2, 'Av. Conde da Boa Vista', '1111', 'Candeias', 'Jaboatão dos Guararapes', '54430-000'),
('André Coelho Pinto', '163.203.721-18', 'Vendedor', 3551.53, '2026-03-07', '2026-03-09', 164, 8, 13, 'Av. Caxangá', '1212', 'Espinheiro', 'Recife', '52020-020'),
('Caio Costa Ferreira', '394.025.906-02', 'Vendedor', 3341.71, '2024-09-07', '2024-09-09', 156, 4, 9, 'Rua do Espinheiro', '1647', 'Casa Caiada', 'Olinda', '53130-530'),
('Rafael Moreira Santana', '958.118.062-87', 'Vendedor', 3413.06, '2024-11-24', '2024-11-26', 160, 9, 14, 'Rua Real da Torre', '1916', 'Candeias', 'Jaboatão dos Guararapes', '54430-000'),
('Patrícia Alves Galvão', '723.308.902-43', 'Vendedor', 3315.41, '2024-01-21', '2024-01-23', 156, 10, 15, 'Av. Rosa e Silva', '2074', 'Janga', 'Paulista', '53437-000'),
('Natália Pereira Araújo', '513.542.097-24', 'Vendedor', 3489.45, '2024-02-23', '2024-02-25', 152, 2, 2, 'Rua Amélia', '1672', 'Graças', 'Recife', '52011-000'),
('Monique Vieira Tenório', '002.817.641-75', 'Vendedor', 3444.86, '2025-10-20', '2025-10-22', 156, 6, 11, 'Rua da Hora', '796', 'Candeias', 'Jaboatão dos Guararapes', '54430-000'),
('Carolina Moura Soares', '083.302.775-88', 'Vendedor', 3496.42, '2025-06-09', '2025-06-11', 160, 7, 12, 'Rua do Sol', '1449', 'Madalena', 'Recife', '50720-001'),
('Caio Dias Santos', '825.316.989-87', 'Vendedor', 3406.39, '2025-05-08', '2025-05-10', 168, 1, 1, 'Rua das Ninfas', '942', 'Boa Viagem', 'Recife', '51020-020'),
('Igor Alves Soares', '270.428.694-81', 'Vendedor', 3495.95, '2026-02-19', '2026-02-21', 168, 1, 1, 'Rua Manoel Borba', '374', 'Graças', 'Recife', '52011-000'),
('João Andrade Soares', '471.377.623-48', 'Vendedor', 3274.53, '2026-06-23', '2026-06-25', 168, 6, 11, 'Av. Caxangá', '1731', 'Maurício de Nassau', 'Caruaru', '55012-090'),
('Luana Pereira Lopes', '568.710.467-55', 'Vendedor', 3382.56, '2025-12-06', '2025-12-08', 160, 3, 3, 'Av. Rui Barbosa', '550', 'Maurício de Nassau', 'Caruaru', '55012-090'),
('Vinícius Cavalcanti Pontes', '886.744.818-07', 'Vendedor', 3256.00, '2026-06-08', '2026-06-10', 164, 5, 10, 'Rua Dom Bosco', '1902', 'Casa Forte', 'Recife', '52061-420'),
('Diego Freitas Souza', '858.962.645-29', 'Vendedor', 3266.32, '2025-08-17', '2025-08-19', 168, 9, 14, 'Rua do Espinheiro', '528', 'Bairro Novo', 'Olinda', '53030-010'),
('Murilo Alves Almeida', '735.300.303-47', 'Vendedor', 3373.94, '2025-02-12', '2025-02-14', 152, 3, 3, 'Rua Real da Torre', '240', 'Candeias', 'Jaboatão dos Guararapes', '54430-000'),
('Ricardo Tenório Rodrigues', '676.298.039-21', 'Vendedor', 3346.75, '2025-09-18', '2025-09-20', 156, 5, 10, 'Av. Rosa e Silva', '766', 'Bairro Novo', 'Olinda', '53030-010'),
('Felipe Monteiro Ramos', '927.755.482-45', 'Vendedor', 3317.90, '2025-09-20', '2025-09-22', 156, 9, 14, 'Rua Benfica', '1758', 'Casa Caiada', 'Olinda', '53130-530'),
('Arthur Rodrigues Mendes', '105.756.340-43', 'Vendedor', 3592.14, '2024-04-16', '2024-04-18', 168, 10, 15, 'Av. Rosa e Silva', '2158', 'Janga', 'Paulista', '53437-000'),
('Juliana Vieira Gonçalves', '573.922.205-08', 'Vendedor', 3249.03, '2024-02-05', '2024-02-07', 160, 10, 15, 'Av. Rosa e Silva', '2146', 'Graças', 'Recife', '52011-000'),
('Carolina Machado Silva', '170.456.889-96', 'Vendedor', 3508.17, '2025-12-15', '2025-12-17', 152, 2, 2, 'Av. Caxangá', '1880', 'Candeias', 'Jaboatão dos Guararapes', '54430-000'),
('Priscila Andrade Oliveira', '295.176.499-10', 'Vendedor', 3590.68, '2026-06-25', '2026-06-27', 156, 7, 12, 'Av. Guararapes', '317', 'Janga', 'Paulista', '53437-000'),
('Igor Pereira Nascimento', '369.115.856-21', 'Vendedor', 3516.64, '2026-06-01', '2026-06-03', 168, 3, 3, 'Rua da Aurora', '2265', 'Bairro Novo', 'Olinda', '53030-010'),
('Monique Araújo Lopes', '445.193.196-60', 'Vendedor', 3557.13, '2024-04-03', '2024-04-05', 168, 8, 13, 'Av. Norte', '1627', 'Boa Viagem', 'Recife', '51020-020'),
('Camila Correia Soares', '361.755.749-68', 'Vendedor', 3395.19, '2025-01-15', '2025-01-17', 152, 7, 12, 'Av. Rosa e Silva', '58', 'Graças', 'Recife', '52011-000'),
('Gustavo Teixeira Melo', '353.681.558-90', 'Vendedor', 3482.35, '2026-05-14', '2026-05-16', 156, 6, 11, 'Rua da Aurora', '1295', 'Torre', 'Recife', '50710-000'),
('Natália Correia Tenório', '215.686.489-42', 'Vendedor', 3537.30, '2024-02-17', '2024-02-19', 152, 1, 1, 'Rua das Ninfas', '1478', 'Boa Viagem', 'Recife', '51020-020'),
('Fábio Santos Ribeiro', '281.693.731-04', 'Vendedor', 3116.82, '2024-04-17', '2024-04-19', 160, 10, 15, 'Rua Setúbal', '1718', 'Maurício de Nassau', 'Caruaru', '55012-090'),
('Raquel Rodrigues Souza', '248.560.726-58', 'Consultor Técnico', 4166.62, '2026-06-15', '2026-06-17', 168, 9, 14, 'Rua Dom Bosco', '644', 'Espinheiro', 'Recife', '52020-020');

-- 2.8.3 Atualizar gerentes das novas filiais (4 a 10)
UPDATE filial SET id_gerente = 9 WHERE id_filial = 4;
UPDATE filial SET id_gerente = 10 WHERE id_filial = 5;
UPDATE filial SET id_gerente = 11 WHERE id_filial = 6;
UPDATE filial SET id_gerente = 12 WHERE id_filial = 7;
UPDATE filial SET id_gerente = 13 WHERE id_filial = 8;
UPDATE filial SET id_gerente = 14 WHERE id_filial = 9;
UPDATE filial SET id_gerente = 15 WHERE id_filial = 10;

-- 2.8.4 Inserir +92 Clientes (IDs 9 a 100: Pessoas Físicas e Jurídicas)
INSERT INTO cliente (nome, cpf_cnpj, telefone, rua, cep, numero, complemento, bairro, cidade) VALUES
('Transportes Boa Vista EIRELI', '47.868.554/0008-39', '(81) 98481-7564', 'Av. Boa Viagem', '53130-530', '4034', 'Sala 304', 'Casa Caiada', 'Olinda'),
('Indústria Olinda EIRELI', '15.116.208/0005-96', '(81) 99854-2449', 'Rua Setúbal', '55012-090', '1258', 'Apto 502', 'Maurício de Nassau', 'Caruaru'),
('Bruno Tenório Pinto', '978.150.578-87', '(81) 98687-2387', 'Rua Real da Torre', '53030-010', '590', NULL, 'Bairro Novo', 'Olinda'),
('Gabriela Moura Costa', '216.009.723-89', '(81) 98938-8602', 'Av. Boa Viagem', '52061-420', '2005', NULL, 'Casa Forte', 'Recife'),
('Carlos Borges Ferreira', '516.558.228-86', '(81) 99885-5650', 'Rua Manoel Borba', '50710-000', '2888', 'Apto 101', 'Torre', 'Recife'),
('Transportes Santa Cruz ME', '06.942.347/0002-50', '(81) 99593-8450', 'Rua Manoel Borba', '53030-010', '1364', 'Bloco B', 'Bairro Novo', 'Olinda'),
('Transportes Nordeste EIRELI', '05.108.298/0007-16', '(81) 99342-5579', 'Rua da Hora', '53130-530', '1989', 'Bloco B', 'Casa Caiada', 'Olinda'),
('Vanessa Fernandes Albuquerque', '094.336.188-08', '(81) 98441-5422', 'Rua Real da Torre', '52020-020', '1906', 'Galpão 01', 'Espinheiro', 'Recife'),
('Agropecuária Olinda Ltda', '20.697.640/0007-33', '(81) 99468-5988', 'Rua Dom Bosco', '53130-530', '1848', 'Bloco B', 'Casa Caiada', 'Olinda'),
('Eduardo Cardoso Nunes', '507.826.175-17', '(81) 98479-5178', 'Rua Setúbal', '53030-010', '1696', 'Casa', 'Bairro Novo', 'Olinda'),
('Thiago Pereira Nunes', '463.135.291-74', '(81) 99807-7906', 'Rua Dom Bosco', '54410-010', '2423', 'Sala 304', 'Piedade', 'Jaboatão dos Guararapes'),
('Felipe Santana Andrade', '182.594.499-95', '(81) 3202-7624', 'Rua do Espinheiro', '52020-020', '1880', 'Casa', 'Espinheiro', 'Recife'),
('Clínica Santa Cruz Ltda', '78.998.431/0002-62', '(81) 98246-4890', 'Av. Guararapes', '54430-000', '1551', 'Apto 101', 'Candeias', 'Jaboatão dos Guararapes'),
('Gabriela Pereira Gonçalves', '970.598.960-63', '(81) 98386-9263', 'Rua das Ninfas', '55012-090', '3573', 'Galpão 01', 'Maurício de Nassau', 'Caruaru'),
('Rafael Nunes Ramos', '299.173.449-15', '(81) 99153-1741', 'Av. Rui Barbosa', '53030-010', '4232', 'Sala 304', 'Bairro Novo', 'Olinda'),
('Helena Albuquerque Lopes', '460.263.673-62', '(81) 99008-8323', 'Av. Conde da Boa Vista', '52061-420', '3330', NULL, 'Casa Forte', 'Recife'),
('Marcelo Santos Pontes', '467.832.292-11', '(81) 98217-2830', 'Av. Conselheiro Aguiar', '55012-090', '3486', NULL, 'Maurício de Nassau', 'Caruaru'),
('Luana Santana Silva', '427.593.606-53', '(81) 98365-8671', 'Rua do Sol', '52011-000', '3320', 'Bloco B', 'Graças', 'Recife'),
('Carlos Ramos Pontes', '835.809.525-41', '(81) 98755-2326', 'Rua da Aurora', '53130-530', '1851', 'Apto 101', 'Casa Caiada', 'Olinda'),
('Leandro Ramos Martins', '465.337.370-34', '(81) 99951-8068', 'Av. Guararapes', '52011-000', '3612', 'Casa', 'Graças', 'Recife'),
('Juliana Nunes Soares', '334.302.162-27', '(81) 98954-5587', 'Rua do Sol', '51020-020', '662', NULL, 'Boa Viagem', 'Recife'),
('Auto Viação Olinda EIRELI', '74.626.821/0004-00', '(81) 98323-9942', 'Rua Manoel Borba', '52020-020', '3623', 'Apto 502', 'Espinheiro', 'Recife'),
('Beatriz Alves Lima', '376.752.658-39', '(81) 99920-7906', 'Rua Manoel Borba', '54410-010', '3142', 'Galpão 01', 'Piedade', 'Jaboatão dos Guararapes'),
('Grupo São Jorge Ltda', '03.238.726/0006-11', '(81) 3231-8256', 'Rua Manoel Borba', '54410-010', '2909', 'Casa', 'Piedade', 'Jaboatão dos Guararapes'),
('Construtora Estrela Ltda', '68.660.874/0001-22', '(81) 99177-7786', 'Rua Dom Bosco', '53437-000', '2456', NULL, 'Janga', 'Paulista'),
('Eduardo Machado Nascimento', '976.683.582-04', '(81) 98691-3788', 'Rua Benfica', '52020-020', '2847', 'Bloco B', 'Espinheiro', 'Recife'),
('Indústria Olinda S.A.', '40.195.169/0007-31', '(81) 99462-2277', 'Av. Conselheiro Aguiar', '55012-090', '1167', 'Apto 502', 'Maurício de Nassau', 'Caruaru'),
('Beatriz Soares Melo', '103.131.971-23', '(81) 3419-3849', 'Rua Benfica', '53130-530', '166', NULL, 'Casa Caiada', 'Olinda'),
('Marcelo Oliveira Mendes', '355.821.165-25', '(81) 3329-5764', 'Av. Rosa e Silva', '51020-020', '1750', 'Sala 304', 'Boa Viagem', 'Recife'),
('Transportes Guararapes S.A.', '70.669.323/0001-51', '(81) 99775-2731', 'Rua Dom Bosco', '53437-000', '4023', 'Galpão 01', 'Janga', 'Paulista'),
('Leonardo Santos Nunes', '662.609.166-54', '(81) 98651-1860', 'Rua da Aurora', '55012-090', '3586', 'Galpão 01', 'Maurício de Nassau', 'Caruaru'),
('Gabriel Carvalho Vieira', '326.395.057-23', '(81) 3438-6114', 'Av. Conselheiro Aguiar', '53437-000', '3617', 'Bloco B', 'Janga', 'Paulista'),
('Camila Ribeiro Pinto', '787.549.804-36', '(81) 3433-7398', 'Av. Norte', '53030-010', '1907', 'Casa', 'Bairro Novo', 'Olinda'),
('Cláudia Ribeiro Cavalcanti', '505.944.262-44', '(81) 3440-6002', 'Rua Dom Bosco', '53030-010', '1860', NULL, 'Bairro Novo', 'Olinda'),
('Ana Ramos Freitas', '803.355.034-01', '(81) 99443-1641', 'Av. Caxangá', '50720-001', '3160', NULL, 'Madalena', 'Recife'),
('Tatiana Nunes Cavalcanti', '469.616.037-09', '(81) 98556-1997', 'Rua Benfica', '55012-090', '475', 'Sala 304', 'Maurício de Nassau', 'Caruaru'),
('Isabela Galvão Moreira', '784.921.350-55', '(81) 99753-6635', 'Av. Caxangá', '54430-000', '4455', NULL, 'Candeias', 'Jaboatão dos Guararapes'),
('Comércio Recife EIRELI', '94.685.101/0002-17', '(81) 98851-8428', 'Rua Benfica', '53437-000', '2713', NULL, 'Janga', 'Paulista'),
('Ricardo Nascimento Oliveira', '301.686.860-43', '(81) 98456-9042', 'Rua do Sol', '54410-010', '285', NULL, 'Piedade', 'Jaboatão dos Guararapes'),
('Leonardo Tenório Teixeira', '662.617.967-62', '(81) 3283-5217', 'Av. Norte', '52061-420', '1216', 'Sala 304', 'Casa Forte', 'Recife'),
('Cláudia Santos Campos', '533.402.560-83', '(81) 99716-4223', 'Rua da Aurora', '53437-000', '1622', 'Casa', 'Janga', 'Paulista'),
('Carolina Tenório Oliveira', '056.150.894-44', '(81) 98690-8513', 'Av. Conselheiro Aguiar', '54410-010', '1555', 'Casa', 'Piedade', 'Jaboatão dos Guararapes'),
('Mariana Melo Ramos', '654.699.238-33', '(81) 3257-2948', 'Rua do Espinheiro', '53437-000', '2384', 'Apto 502', 'Janga', 'Paulista'),
('Auto Viação Santa Cruz Ltda', '96.281.596/0004-56', '(81) 99477-5972', 'Rua da Aurora', '53437-000', '4274', NULL, 'Janga', 'Paulista'),
('Sérgio Cardoso Marques', '351.050.689-88', '(81) 98783-2880', 'Av. Caxangá', '53030-010', '757', 'Sala 304', 'Bairro Novo', 'Olinda'),
('Henrique Lopes Pereira', '157.010.341-38', '(81) 99565-1260', 'Av. Caxangá', '52020-020', '3132', 'Apto 101', 'Espinheiro', 'Recife'),
('Construtora Nordeste S.A.', '80.299.944/0005-24', '(81) 3369-4215', 'Rua do Sol', '54410-010', '2808', 'Bloco B', 'Piedade', 'Jaboatão dos Guararapes'),
('Engenharia Pernambuco ME', '05.635.835/0006-33', '(81) 98110-3077', 'Av. Norte', '53437-000', '1344', 'Casa', 'Janga', 'Paulista'),
('Thiago Galvão Melo', '074.001.811-94', '(81) 98083-4781', 'Rua Dom Bosco', '53030-010', '31', 'Apto 502', 'Bairro Novo', 'Olinda'),
('Fábio Moreira Moura', '142.686.574-05', '(81) 3292-9513', 'Av. Boa Viagem', '53130-530', '1772', NULL, 'Casa Caiada', 'Olinda'),
('Larissa Lopes Pereira', '047.042.836-71', '(81) 98067-4808', 'Rua do Sol', '53437-000', '2814', 'Casa', 'Janga', 'Paulista'),
('Distribuidora Nordeste ME', '20.046.363/0005-59', '(81) 99308-6620', 'Rua das Ninfas', '53030-010', '41', 'Sala 304', 'Bairro Novo', 'Olinda'),
('Daniel Cardoso Ribeiro', '015.701.244-91', '(81) 99083-7532', 'Rua da Hora', '53437-000', '718', 'Apto 101', 'Janga', 'Paulista'),
('Sérgio Souza Albuquerque', '209.905.542-68', '(81) 99292-8387', 'Av. Caxangá', '50710-000', '2351', 'Galpão 01', 'Torre', 'Recife'),
('Marcelo Pinto Santos', '305.389.268-89', '(81) 99650-6663', 'Av. Getúlio Vargas', '55012-090', '4335', NULL, 'Maurício de Nassau', 'Caruaru'),
('Sérgio Gonçalves Lima', '041.481.786-70', '(81) 3214-6034', 'Rua Amélia', '50710-000', '1845', NULL, 'Torre', 'Recife'),
('Alexandre Moura Moreira', '279.005.492-92', '(81) 3326-6354', 'Rua Dom Bosco', '52020-020', '3657', 'Galpão 01', 'Espinheiro', 'Recife'),
('Alexandre Vieira Lopes', '048.747.696-85', '(81) 98641-5597', 'Rua das Ninfas', '55012-090', '1497', 'Apto 502', 'Maurício de Nassau', 'Caruaru'),
('Fernanda Rocha Fernandes', '420.642.904-46', '(81) 99334-8909', 'Rua Benfica', '54410-010', '2463', NULL, 'Piedade', 'Jaboatão dos Guararapes'),
('Engenharia Capibaribe S.A.', '99.651.813/0005-99', '(81) 99276-4466', 'Rua Dom Bosco', '51020-020', '4141', 'Galpão 01', 'Boa Viagem', 'Recife'),
('Raquel Marques Ferreira', '819.245.662-19', '(81) 3360-5281', 'Av. Rui Barbosa', '55012-090', '4142', NULL, 'Maurício de Nassau', 'Caruaru'),
('Patrícia Souza Silva', '475.652.778-33', '(81) 99382-3652', 'Rua da Hora', '55012-090', '3262', 'Casa', 'Maurício de Nassau', 'Caruaru'),
('Camila Coelho Rocha', '245.088.022-07', '(81) 99917-6087', 'Av. Conde da Boa Vista', '55012-090', '1287', 'Apto 502', 'Maurício de Nassau', 'Caruaru'),
('Mateus Fernandes Barbosa', '771.873.529-08', '(81) 98789-1961', 'Rua Manoel Borba', '50720-001', '2328', NULL, 'Madalena', 'Recife'),
('Camila Tenório Nunes', '688.026.968-42', '(81) 98726-3078', 'Av. Conselheiro Aguiar', '52020-020', '1813', NULL, 'Espinheiro', 'Recife'),
('Raquel Lima Pinto', '397.109.685-64', '(81) 98090-8941', 'Rua Setúbal', '54410-010', '3639', 'Apto 101', 'Piedade', 'Jaboatão dos Guararapes'),
('Rodrigo Teixeira Pontes', '384.979.819-55', '(81) 98964-7011', 'Rua Benfica', '52011-000', '1462', 'Apto 101', 'Graças', 'Recife'),
('Monique Araújo Marques', '761.795.265-67', '(81) 98926-7326', 'Av. Rosa e Silva', '53030-010', '1551', 'Galpão 01', 'Bairro Novo', 'Olinda'),
('Logística Agreste EIRELI', '89.995.078/0002-44', '(81) 99627-7106', 'Rua Amélia', '52020-020', '2315', 'Casa', 'Espinheiro', 'Recife'),
('Thiago Campos Cavalcanti', '720.296.821-89', '(81) 99985-5154', 'Av. Rosa e Silva', '54430-000', '533', NULL, 'Candeias', 'Jaboatão dos Guararapes'),
('Engenharia Nordeste S.A.', '76.382.375/0004-59', '(81) 99134-6008', 'Rua do Sol', '52011-000', '1060', NULL, 'Graças', 'Recife'),
('Renata Nascimento Teixeira', '052.299.576-66', '(81) 99991-5401', 'Av. Rui Barbosa', '53030-010', '715', 'Apto 101', 'Bairro Novo', 'Olinda'),
('Bruno Rodrigues Dias', '229.476.271-32', '(81) 99480-3695', 'Rua Benfica', '50720-001', '4131', 'Galpão 01', 'Madalena', 'Recife'),
('Arthur Cavalcanti Campos', '958.461.804-59', '(81) 99863-9425', 'Av. Norte', '53130-530', '2861', 'Casa', 'Casa Caiada', 'Olinda'),
('Priscila Rocha Costa', '823.348.193-84', '(81) 99964-3118', 'Rua do Sol', '52011-000', '2129', 'Galpão 01', 'Graças', 'Recife'),
('Vinícius Correia Lima', '145.460.494-03', '(81) 99396-6022', 'Rua das Ninfas', '52020-020', '1256', 'Bloco B', 'Espinheiro', 'Recife'),
('Débora Fernandes Ribeiro', '168.065.673-80', '(81) 99626-1062', 'Rua Benfica', '55012-090', '2755', NULL, 'Maurício de Nassau', 'Caruaru'),
('Carlos Mendes Gonçalves', '709.891.362-45', '(81) 98593-5799', 'Av. Rosa e Silva', '54430-000', '4165', 'Bloco B', 'Candeias', 'Jaboatão dos Guararapes'),
('Rodrigo Fernandes Borges', '127.484.733-13', '(81) 3442-9258', 'Rua Manoel Borba', '52011-000', '2398', 'Sala 304', 'Graças', 'Recife'),
('Patrícia Melo Almeida', '774.425.797-87', '(81) 3231-1728', 'Rua do Sol', '54410-010', '1207', 'Sala 304', 'Piedade', 'Jaboatão dos Guararapes'),
('Bruna Alves Cardoso', '669.097.662-17', '(81) 98817-2981', 'Rua da Hora', '50720-001', '3447', 'Bloco B', 'Madalena', 'Recife'),
('Beatriz Mendes Nascimento', '060.575.059-86', '(81) 3252-9327', 'Av. Guararapes', '52020-020', '1549', 'Apto 101', 'Espinheiro', 'Recife'),
('Ana Moura Almeida', '065.673.403-25', '(81) 99484-7553', 'Av. Rosa e Silva', '53437-000', '853', 'Bloco B', 'Janga', 'Paulista'),
('Bruna Borges Barbosa', '915.010.040-38', '(81) 98387-3589', 'Rua do Espinheiro', '52020-020', '855', 'Sala 304', 'Espinheiro', 'Recife'),
('Natália Gonçalves Correia', '615.260.046-22', '(81) 98952-8121', 'Rua Manoel Borba', '53130-530', '1478', 'Apto 502', 'Casa Caiada', 'Olinda'),
('Lucas Tenório Correia', '270.276.604-21', '(81) 99365-9077', 'Rua do Sol', '52020-020', '353', 'Apto 502', 'Espinheiro', 'Recife'),
('Felipe Nunes Pereira', '272.761.361-74', '(81) 99599-7390', 'Rua das Ninfas', '52061-420', '2881', 'Sala 304', 'Casa Forte', 'Recife'),
('Auto Viação Recife S.A.', '42.959.319/0007-59', '(81) 98149-5438', 'Rua Dom Bosco', '54430-000', '1212', NULL, 'Candeias', 'Jaboatão dos Guararapes'),
('Igor Campos Pinto', '985.362.848-45', '(81) 3240-3640', 'Av. Conselheiro Aguiar', '55012-090', '3141', 'Galpão 01', 'Maurício de Nassau', 'Caruaru'),
('Indústria União Ltda', '00.879.448/0001-38', '(81) 98983-8178', 'Av. Rosa e Silva', '52020-020', '679', 'Apto 502', 'Espinheiro', 'Recife'),
('Logística Guararapes Ltda', '35.220.126/0008-26', '(81) 99446-3224', 'Rua Dom Bosco', '50720-001', '858', 'Casa', 'Madalena', 'Recife'),
('João Santos Campos', '146.422.684-86', '(81) 99328-7123', 'Rua Real da Torre', '50720-001', '1022', NULL, 'Madalena', 'Recife');

-- 2.8.5 Inserir +105 Veículos (totalizando 120 veículos)
INSERT INTO veiculo (chassi, modelo, marca, ano, cor, preco, status, id_filial) VALUES
('9BRKK6Y27GMBYRSZ4', 'City Hatchback Touring', 'Honda', 2026, 'Preto', 142400.00, 'Vendido', 5),
('9BJYDLLH7SBRZL32M', 'Creta N Line', 'Hyundai', 2024, 'Cinza', 176400.00, 'Disponível', 1),
('9BRDNVZSZCFH3MZDL', 'Corolla Altis Hybrid', 'Toyota', 2024, 'Prata', 184400.00, 'Vendido', 7),
('9B5V1RXRY1A6420MZ', 'Sentra Exclusive', 'Nissan', 2026, 'Cinza', 179400.00, 'Disponível', 8),
('9BYR1R71T0HTYG4K3', 'Kicks Exclusive', 'Nissan', 2025, 'Azul', 147400.00, 'Em Manutenção', 10),
('9BZWN3TLV654EFMY8', 'Song Plus DM-i', 'BYD', 2025, 'Cinza', 238300.00, 'Disponível', 10),
('9BZSKB1UE7H6XN9MG', 'Mobi Trekking', 'Fiat', 2025, 'Prata', 73400.00, 'Vendido', 7),
('9B21K9YAXF06R4P1U', '2008 GT', 'Peugeot', 2026, 'Prata', 156400.00, 'Vendido', 3),
('9B6FXP88NWUNWGAAJ', 'Yaris Hatch XL', 'Toyota', 2025, 'Verde', 99900.00, 'Vendido', 3),
('9BKUBJ5XF0SY8LYUK', 'Virtus Highline', 'Volkswagen', 2025, 'Preto', 141000.00, 'Disponível', 2),
('9BFCK1MSCXS4U10V6', 'Mobi Trekking', 'Fiat', 2026, 'Cinza', 78900.00, 'Vendido', 8),
('9BYP3BJNYE6L7W9AL', 'Pulse Audace', 'Fiat', 2024, 'Cinza', 115000.00, 'Vendido', 4),
('9B3YPUC3BMA7R5KUH', '2008 GT', 'Peugeot', 2026, 'Branco', 153900.00, 'Vendido', 5),
('9BCF8RWM20WH1W0FT', 'Civic Touring', 'Honda', 2025, 'Preto', 170500.00, 'Vendido', 10),
('9BX4G7UEX2NVNN7DU', 'Pulse Audace', 'Fiat', 2025, 'Verde', 116500.00, 'Disponível', 7),
('9B6BH02MM0H35BV6X', 'Compass Longitude', 'Jeep', 2026, 'Azul', 191900.00, 'Vendido', 5),
('9BNFVSXY3MV1XMZJ5', 'Fastback Impetus', 'Fiat', 2025, 'Preto', 152400.00, 'Vendido', 7),
('9B3DF5TKP8YD68Z0E', 'Dolphin GS', 'BYD', 2026, 'Azul', 153800.00, 'Disponível', 7),
('9BK2Y6FBV0K5N49U0', 'Mobi Trekking', 'Fiat', 2026, 'Azul', 79900.00, 'Disponível', 9),
('9BXY0WT0BPUDW8SU1', 'Corolla Altis Hybrid', 'Toyota', 2024, 'Azul', 185900.00, 'Disponível', 10),
('9B4XNJVZF0A892219', 'Creta N Line', 'Hyundai', 2026, 'Verde', 185900.00, 'Vendido', 6),
('9BR62BZVRAV83EAKH', 'Hilux SRX', 'Toyota', 2025, 'Cinza', 315000.00, 'Vendido', 10),
('9BBT0BVHMKHCWD58J', 'S10 High Country', 'Chevrolet', 2026, 'Cinza', 304500.00, 'Vendido', 8),
('9B1CCMWBFBR4BGRH0', 'Compass Longitude', 'Jeep', 2026, 'Preto', 191900.00, 'Em Manutenção', 7),
('9BKFU8322583VTR8C', 'Pulse Audace', 'Fiat', 2026, 'Branco', 119000.00, 'Disponível', 8),
('9B35ZA5WV7ZVY2JMF', 'Polo Highline', 'Volkswagen', 2025, 'Cinza', 120400.00, 'Vendido', 6),
('9BWR9TB5JAG3E24CJ', 'Corolla Altis Hybrid', 'Toyota', 2024, 'Preto', 184400.00, 'Vendido', 4),
('9BPZ7NLBTGDPUUPDA', 'Fastback Impetus', 'Fiat', 2025, 'Vermelho', 148400.00, 'Disponível', 2),
('9BCL3E7EVABK1J283', 'Compass Longitude', 'Jeep', 2026, 'Verde', 193400.00, 'Disponível', 10),
('9BZHGL7N8NSR9MYVM', 'Tracker RS', 'Chevrolet', 2024, 'Prata', 163400.00, 'Disponível', 6),
('9BEWA0PV1GMJ4Y7D3', 'Strada Ranch', 'Fiat', 2026, 'Branco', 141900.00, 'Disponível', 10),
('9BMDZ5J9BPW0MX8X0', 'Civic Touring', 'Honda', 2026, 'Branco', 172000.00, 'Disponível', 4),
('9BFY362716B5TGD1R', 'Corolla XEi', 'Toyota', 2026, 'Verde', 157000.00, 'Disponível', 7),
('9BR2NH5YCWUZDU5HV', 'HB20 Platinum Plus', 'Hyundai', 2024, 'Vermelho', 113400.00, 'Disponível', 8),
('9B2XGUHNY3BT6VWYN', 'Virtus Highline', 'Volkswagen', 2026, 'Branco', 145000.00, 'Vendido', 4),
('9BDFZ9VZ1APGFV4ND', '208 Style', 'Peugeot', 2026, 'Prata', 97400.00, 'Vendido', 4),
('9BK44EVD0N31KEDTD', 'HB20 Platinum Plus', 'Hyundai', 2025, 'Verde', 119900.00, 'Em Manutenção', 2),
('9B8PSLC37EJ4CKVM2', 'Song Plus DM-i', 'BYD', 2024, 'Prata', 234300.00, 'Disponível', 9),
('9BF2C1VKX7V7US6G7', 'Commander Overland', 'Jeep', 2026, 'Preto', 284000.00, 'Disponível', 9),
('9BSL1LPHK6TWE7NJ4', 'Mobi Trekking', 'Fiat', 2024, 'Prata', 73400.00, 'Em Manutenção', 10),
('9BMELH1SVEB0HGDLM', 'Polo Highline', 'Volkswagen', 2024, 'Verde', 118900.00, 'Vendido', 4),
('9BJXG0A2M492EUES2', 'City Hatchback Touring', 'Honda', 2024, 'Prata', 131900.00, 'Disponível', 10),
('9BJUNP596ST1C4C2G', 'City Hatchback Touring', 'Honda', 2026, 'Preto', 142400.00, 'Vendido', 4),
('9B11MRZ2LJR95CWW8', 'Yaris Hatch XL', 'Toyota', 2026, 'Verde', 102900.00, 'Vendido', 4),
('9BVZNFK9VENKSTFGG', 'Yaris Hatch XL', 'Toyota', 2024, 'Verde', 97400.00, 'Vendido', 1),
('9BN7EJT2Y5R64RBS4', 'Pulse Audace', 'Fiat', 2026, 'Branco', 123000.00, 'Vendido', 1),
('9BXH0FGZWGG5NDESM', 'Virtus Highline', 'Volkswagen', 2026, 'Cinza', 146500.00, 'Vendido', 5),
('9BPYZZT46FR4ZTV7U', 'Civic Touring', 'Honda', 2026, 'Verde', 172000.00, 'Em Manutenção', 8),
('9B6T96N3L0C3CT40E', 'City Hatchback Touring', 'Honda', 2025, 'Cinza', 134400.00, 'Disponível', 6),
('9B1WLE50UY3TD7757', 'Polo Highline', 'Volkswagen', 2024, 'Azul', 120400.00, 'Vendido', 9),
('9BC3C0VCDC9NN40YF', 'Strada Ranch', 'Fiat', 2025, 'Cinza', 136900.00, 'Vendido', 9),
('9BYU796DJL14W5MEF', 'Sentra Exclusive', 'Nissan', 2025, 'Branco', 179400.00, 'Disponível', 9),
('9BDZ67LTWKUFV1J16', 'Onix Plus Premier', 'Chevrolet', 2025, 'Branco', 120500.00, 'Vendido', 9),
('9BESB1B3RXAZRZ808', 'Strada Ranch', 'Fiat', 2026, 'Cinza', 141900.00, 'Disponível', 6),
('9B2ER4DL7NU2A424Z', 'Dolphin GS', 'BYD', 2025, 'Verde', 148300.00, 'Vendido', 6),
('9B3F9PS59H5K82Y52', 'Creta N Line', 'Hyundai', 2026, 'Vermelho', 185900.00, 'Vendido', 8),
('9B781XU7BYLWK8KC9', 'City Hatchback Touring', 'Honda', 2026, 'Cinza', 140900.00, 'Vendido', 8),
('9B7BRJJYFC0ZU78YN', '2008 GT', 'Peugeot', 2026, 'Preto', 154900.00, 'Vendido', 5),
('9BJE03TN9N9XFZFWX', 'Corolla XEi', 'Toyota', 2025, 'Preto', 150500.00, 'Vendido', 10),
('9B343J3V5VF0TABVV', 'Pulse Audace', 'Fiat', 2024, 'Branco', 112500.00, 'Disponível', 6),
('9BP64TG751VTH76R7', '2008 GT', 'Peugeot', 2024, 'Verde', 146900.00, 'Disponível', 10),
('9BVXT6ZMDXA8TZL8S', 'Compass Longitude', 'Jeep', 2026, 'Branco', 191900.00, 'Disponível', 3),
('9BGNAW2B1BMFUS2EU', 'T-Cross Comfortline', 'Volkswagen', 2024, 'Branco', 143900.00, 'Disponível', 2),
('9BCR092KPD4VK9P0U', 'Nivus Highline', 'Volkswagen', 2024, 'Verde', 135900.00, 'Em Manutenção', 7),
('9BB4V40P50RN69SGM', 'Onix Plus Premier', 'Chevrolet', 2025, 'Verde', 119500.00, 'Vendido', 8),
('9B6XB2V0XLXKKS8K2', 'Tracker RS', 'Chevrolet', 2026, 'Branco', 167400.00, 'Vendido', 4),
('9BAU7A00RAA2LWHGW', 'Civic Touring', 'Honda', 2026, 'Cinza', 172000.00, 'Vendido', 4),
('9BATFYA8BA6ZAWRXN', 'Compass Longitude', 'Jeep', 2025, 'Cinza', 189400.00, 'Vendido', 6),
('9BVY1FAUKWC13DM92', 'Renegade Trailhawk', 'Jeep', 2024, 'Preto', 164400.00, 'Vendido', 8),
('9BZRF24J41P1E8MC9', 'Creta N Line', 'Hyundai', 2024, 'Vermelho', 177900.00, 'Disponível', 8),
('9BELMV821G5HURTG0', 'Toro Volcano', 'Fiat', 2026, 'Cinza', 181000.00, 'Vendido', 7),
('9BCWVXNJ84JBCFR5P', 'Civic Touring', 'Honda', 2024, 'Azul', 164000.00, 'Vendido', 5),
('9BGW6AKBZ9V67X487', 'ZR-V Touring', 'Honda', 2026, 'Cinza', 219500.00, 'Vendido', 5),
('9BB1ZJ4MUNJ7ANUEU', '208 Style', 'Peugeot', 2024, 'Verde', 91900.00, 'Disponível', 7),
('9BAPCK142KDZV38FG', 'Corolla Altis Hybrid', 'Toyota', 2024, 'Cinza', 188400.00, 'Disponível', 9),
('9B1RX50RKZPD76MJE', 'Commander Overland', 'Jeep', 2025, 'Verde', 277500.00, 'Disponível', 5),
('9BTZN0R243NAE9EV5', 'HR-V Advance', 'Honda', 2026, 'Preto', 188500.00, 'Vendido', 2),
('9B5LH5WKKX61SXLVM', 'HB20 Platinum Plus', 'Hyundai', 2025, 'Verde', 119900.00, 'Em Manutenção', 4),
('9BXYFKJGKHMKWE5J6', 'Sentra Exclusive', 'Nissan', 2024, 'Verde', 171400.00, 'Vendido', 5),
('9BM6BGMJG6CTX88B2', 'Civic Touring', 'Honda', 2026, 'Prata', 173000.00, 'Disponível', 2),
('9B7A9CHKMNLDAC2SZ', 'Song Plus DM-i', 'BYD', 2024, 'Preto', 238300.00, 'Em Manutenção', 6),
('9BLH01G10BGFVLFER', 'Corolla Altis Hybrid', 'Toyota', 2025, 'Verde', 192400.00, 'Vendido', 5),
('9B5M1R5Z825H8NBCE', 'City Hatchback Touring', 'Honda', 2026, 'Cinza', 140900.00, 'Vendido', 10),
('9BUWGTKSAMVKFSJMG', 'Virtus Highline', 'Volkswagen', 2025, 'Cinza', 142500.00, 'Disponível', 2),
('9BE6CNZ4Y59GNRG13', 'Corolla XEi', 'Toyota', 2024, 'Prata', 149000.00, 'Vendido', 5),
('9BV3SVZWY9B6PM771', 'Song Plus DM-i', 'BYD', 2025, 'Preto', 238300.00, 'Vendido', 3),
('9BNF9LETP27HFLK98', 'Civic Touring', 'Honda', 2025, 'Cinza', 168000.00, 'Disponível', 8),
('9BTHE1VWBF0SXLHSK', 'Onix Plus Premier', 'Chevrolet', 2025, 'Branco', 120500.00, 'Disponível', 8),
('9BPRPEABKJVZDZUZS', 'Onix Plus Premier', 'Chevrolet', 2025, 'Cinza', 120500.00, 'Vendido', 2),
('9BWL4XBSWRLBGFZAP', 'HB20 Platinum Plus', 'Hyundai', 2024, 'Cinza', 113400.00, 'Vendido', 6),
('9BJUBAP333TEXRAPF', 'Corolla Altis Hybrid', 'Toyota', 2024, 'Azul', 186900.00, 'Disponível', 3),
('9B2W7J7ANRF4ZM3AY', 'Fastback Impetus', 'Fiat', 2024, 'Azul', 148400.00, 'Disponível', 1),
('9BVDMTT95NYZJHCLR', 'Compass Longitude', 'Jeep', 2026, 'Cinza', 193400.00, 'Disponível', 6),
('9BEK900BME1CVMCM5', 'Virtus Highline', 'Volkswagen', 2025, 'Azul', 143500.00, 'Disponível', 2),
('9B7KTSBVWNJR0Z0WK', 'Corolla XEi', 'Toyota', 2026, 'Verde', 157000.00, 'Vendido', 4),
('9B0B7WR0968PLP0ZX', 'Polo Highline', 'Volkswagen', 2026, 'Prata', 126900.00, 'Disponível', 3),
('9B6CTXF1N699BA12U', 'Onix Plus Premier', 'Chevrolet', 2024, 'Preto', 114000.00, 'Vendido', 8),
('9BJN07NXSR62YEERT', 'Polo Highline', 'Volkswagen', 2024, 'Prata', 118900.00, 'Disponível', 3),
('9B74U3T0RUWJU7A4Z', 'HB20 Platinum Plus', 'Hyundai', 2026, 'Verde', 121400.00, 'Vendido', 6),
('9B02BTZPD7ANF10S8', 'Mobi Trekking', 'Fiat', 2024, 'Branco', 73400.00, 'Vendido', 7),
('9BUWS6NUG40D7RCHM', 'Onix Plus Premier', 'Chevrolet', 2024, 'Cinza', 116500.00, 'Em Manutenção', 1),
('9BAP51YA9GZKL5BEE', 'Civic Touring', 'Honda', 2026, 'Verde', 173000.00, 'Em Manutenção', 6),
('9BWS0REBXMD8JZBCU', 'Polo Highline', 'Volkswagen', 2025, 'Preto', 120400.00, 'Vendido', 2),
('9BFAMWV16NY7E0M8P', 'Mobi Trekking', 'Fiat', 2025, 'Azul', 74900.00, 'Disponível', 2),
('9B7VPARE6XSFYX3RF', 'T-Cross Comfortline', 'Volkswagen', 2026, 'Vermelho', 149400.00, 'Disponível', 1);

-- 2.8.6 Inserir +53 Vendas (totalizando 61 vendas)
INSERT INTO venda (data_venda, valor_total, forma_pagamento, id_cliente, id_funcionario, chassi, id_filial) VALUES
('2026-06-17', 142400.00, 'Financiamento', 69, 45, '9BRKK6Y27GMBYRSZ4', 5),
('2026-08-10', 184400.00, 'Financiamento', 81, 56, '9BRDNVZSZCFH3MZDL', 7),
('2026-05-22', 73400.00, 'Financiamento', 28, 53, '9BZSKB1UE7H6XN9MG', 7),
('2026-02-20', 154900.00, 'Financiamento', 86, 27, '9B21K9YAXF06R4P1U', 3),
('2026-10-25', 96900.00, 'Financiamento', 90, 27, '9B6FXP88NWUNWGAAJ', 3),
('2026-08-16', 76400.00, 'Pix', 2, 29, '9BFCK1MSCXS4U10V6', 8),
('2026-03-19', 112000.00, 'À Vista', 97, 35, '9BYP3BJNYE6L7W9AL', 4),
('2026-10-16', 153900.00, 'À Vista', 17, 45, '9B3YPUC3BMA7R5KUH', 5),
('2026-03-21', 167500.00, 'À Vista', 43, 50, '9BCF8RWM20WH1W0FT', 10),
('2026-02-24', 191900.00, 'Consórcio', 69, 45, '9B6BH02MM0H35BV6X', 5),
('2026-03-22', 152400.00, 'Consórcio', 46, 56, '9BNFVSXY3MV1XMZJ5', 7),
('2026-03-15', 183400.00, 'Financiamento', 76, 57, '9B4XNJVZF0A892219', 6),
('2026-09-25', 313500.00, 'Pix', 71, 31, '9BR62BZVRAV83EAKH', 10),
('2026-08-26', 304500.00, 'Financiamento', 77, 21, '9BBT0BVHMKHCWD58J', 8),
('2026-10-02', 120400.00, 'Consórcio', 13, 23, '9B35ZA5WV7ZVY2JMF', 6),
('2026-04-09', 181400.00, 'Consórcio', 66, 18, '9BWR9TB5JAG3E24CJ', 4),
('2026-11-16', 145000.00, 'Financiamento', 87, 35, '9B2XGUHNY3BT6VWYN', 4),
('2026-06-26', 95900.00, 'À Vista', 74, 18, '9BDFZ9VZ1APGFV4ND', 4),
('2026-04-26', 115900.00, 'À Vista', 66, 18, '9BMELH1SVEB0HGDLM', 4),
('2026-10-26', 142400.00, 'Consórcio', 75, 35, '9BJUNP596ST1C4C2G', 4),
('2026-04-13', 102900.00, 'Pix', 2, 35, '9B11MRZ2LJR95CWW8', 4),
('2026-05-19', 94900.00, 'Consórcio', 95, 5, '9BVZNFK9VENKSTFGG', 1),
('2026-10-18', 121500.00, 'Consórcio', 25, 4, '9BN7EJT2Y5R64RBS4', 1),
('2026-06-12', 143500.00, 'Financiamento', 51, 45, '9BXH0FGZWGG5NDESM', 5),
('2026-11-12', 117400.00, 'Pix', 67, 46, '9B1WLE50UY3TD7757', 9),
('2026-01-07', 135400.00, 'Pix', 28, 32, '9BC3C0VCDC9NN40YF', 9),
('2026-06-04', 120500.00, 'Consórcio', 77, 49, '9BDZ67LTWKUFV1J16', 9),
('2026-07-13', 145300.00, 'Financiamento', 43, 43, '9B2ER4DL7NU2A424Z', 6),
('2026-03-08', 185900.00, 'Financiamento', 85, 20, '9B3F9PS59H5K82Y52', 8),
('2026-02-23', 140900.00, 'Pix', 18, 34, '9B781XU7BYLWK8KC9', 8),
('2026-10-11', 154900.00, 'Financiamento', 87, 19, '9B7BRJJYFC0ZU78YN', 5),
('2026-09-25', 150500.00, 'Consórcio', 74, 51, '9BJE03TN9N9XFZFWX', 10),
('2026-10-23', 118000.00, 'Financiamento', 46, 55, '9BB4V40P50RN69SGM', 8),
('2026-04-14', 167400.00, 'Consórcio', 18, 18, '9B6XB2V0XLXKKS8K2', 4),
('2026-03-06', 172000.00, 'Financiamento', 26, 35, '9BAU7A00RAA2LWHGW', 4),
('2026-04-09', 186400.00, 'Consórcio', 72, 23, '9BATFYA8BA6ZAWRXN', 6),
('2026-03-02', 162900.00, 'À Vista', 4, 20, '9BVY1FAUKWC13DM92', 8),
('2026-07-16', 181000.00, 'Financiamento', 98, 56, '9BELMV821G5HURTG0', 7),
('2026-04-12', 164000.00, 'Pix', 46, 48, '9BCWVXNJ84JBCFR5P', 5),
('2026-05-12', 218000.00, 'Financiamento', 42, 19, '9BGW6AKBZ9V67X487', 5),
('2026-11-26', 188500.00, 'Consórcio', 36, 17, '9BTZN0R243NAE9EV5', 2),
('2026-07-16', 168400.00, 'Pix', 11, 19, '9BXYFKJGKHMKWE5J6', 5),
('2026-01-24', 190900.00, 'À Vista', 48, 48, '9BLH01G10BGFVLFER', 5),
('2026-04-20', 140900.00, 'Pix', 79, 51, '9B5M1R5Z825H8NBCE', 10),
('2026-11-28', 149000.00, 'Financiamento', 28, 26, '9BE6CNZ4Y59GNRG13', 5),
('2026-08-15', 238300.00, 'À Vista', 73, 7, '9BV3SVZWY9B6PM771', 3),
('2026-03-23', 118000.00, 'À Vista', 57, 38, '9BPRPEABKJVZDZUZS', 2),
('2026-03-04', 113400.00, 'Consórcio', 8, 39, '9BWL4XBSWRLBGFZAP', 6),
('2026-01-09', 155500.00, 'Financiamento', 15, 35, '9B7KTSBVWNJR0Z0WK', 4),
('2026-06-02', 114000.00, 'À Vista', 56, 21, '9B6CTXF1N699BA12U', 8),
('2026-05-02', 121400.00, 'Pix', 60, 39, '9B74U3T0RUWJU7A4Z', 6),
('2026-09-08', 73400.00, 'À Vista', 61, 53, '9B02BTZPD7ANF10S8', 7),
('2026-08-03', 120400.00, 'Pix', 98, 6, '9BWS0REBXMD8JZBCU', 2);
