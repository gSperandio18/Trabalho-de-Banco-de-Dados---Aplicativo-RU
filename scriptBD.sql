CREATE DATABASE IF NOT EXISTS restaurante_universitario;
USE restaurante_universitario;

-- 1. Categorias de usuarios para faixas de pagamento
CREATE TABLE tabCategoria(
    codCategoria ENUM('Externo', 'InternoComum', 'InternoPublico', 'Isento') PRIMARY KEY,
    valorCafe DECIMAL(6,2) NOT NULL,
    valorAlmoco DECIMAL(6,2) NOT NULL,
    valorJantar DECIMAL(6,2) NOT NULL
);

-- 2. Tabela de usuarios
CREATE TABLE tabUsuario(
    cpfUsuario CHAR(11) PRIMARY KEY,
    email VARCHAR(100) NOT NULL,
    dataNascimento DATE NOT NULL,
    saldo DECIMAL(6,2) DEFAULT 0.00,
    codCategoria ENUM('Externo', 'InternoComum', 'InternoPublico', 'Isento'),
    nome VARCHAR(100) NOT NULL,
    
    cargo ENUM('Cliente', 'Caixa', 'Administrador', 'Nutricionista', 'Outro') NOT NULL DEFAULT 'Cliente',
    FOREIGN KEY (codCategoria) REFERENCES tabCategoria(codCategoria)
);

-- 3. Tabela de restaurantes do Darcy
CREATE TABLE tabRestaurante(
    codRu ENUM('1','2','3','4','5','6') PRIMARY KEY,
    capacidadeTotalRestaurante INTEGER NOT NULL
);

-- 4. Tabela/Histórico de acessos de usuários - restaurante
CREATE TABLE tabAcessoUsuarioRestaurante(
    dataHoraEntrada DATETIME NOT NULL,
    dataDeSaida DATETIME,
    codUsuario CHAR(11),
    codRu ENUM('1','2','3','4','5','6'),
    PRIMARY KEY(dataHoraEntrada, codUsuario, codRu),
    FOREIGN KEY (codUsuario) REFERENCES tabUsuario(cpfUsuario),
    FOREIGN KEY (codRu) REFERENCES tabRestaurante(codRu)
);

-- 5. Compra de créditos pelos usuarios + histórico de todas as compras
CREATE TABLE tabCompraCredito(
    codCompra BIGINT AUTO_INCREMENT PRIMARY KEY,
    codComprador CHAR(11) NOT NULL,
    valorRecarga DECIMAL(6,2) NOT NULL,
    metodoDePagamento ENUM('Debito', 'Credito', 'PIX', 'Dinheiro') NOT NULL,
    dataHora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    codFuncionario CHAR(11), -- Pode ser NULL caso seja online
    FOREIGN KEY (codComprador) REFERENCES tabUsuario(cpfUsuario),
    FOREIGN KEY (codFuncionario) REFERENCES tabUsuario(cpfUsuario),
    CONSTRAINT chk_funcionario_dinheiro CHECK (
        (metodoDePagamento = 'Dinheiro' AND codFuncionario IS NOT NULL) OR 
        (metodoDePagamento <> 'Dinheiro')
    )
);

-- 6. Tabela para Transferencia de creditos entre clientes (usuarios)
CREATE TABLE tabTransferenciaEntreClientes(
    codTransferencia BIGINT AUTO_INCREMENT PRIMARY KEY, 
    codDestinatario CHAR(11) NOT NULL,
    codRemetente CHAR(11) NOT NULL,
    valor DECIMAL(6,2) NOT NULL,
    dataHora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (codDestinatario) REFERENCES tabUsuario(cpfUsuario),
    FOREIGN KEY (codRemetente) REFERENCES tabUsuario(cpfUsuario)
);

-- 7. Tabela de todos os itens existentes no RU
CREATE TABLE tabItemCardapio(
    idItem INT AUTO_INCREMENT PRIMARY KEY,
    nomePrato VARCHAR(100) NOT NULL,
    tipoComponente ENUM(
        'BEBIDA', 'PANIFICACAO', 'OPCAO_EXTRA', 'PRATO_PADRAO', 'GORDURA', 'PRATO_OVOLACTOVEGETARIANO', 'PRATO_VEGANO', 'FRUTA',
        'SALADA', 'MOLHO_P_SALADA', 'GUARNICAO', 'ACOMPANHAMENTO', 'SOBREMESA', 'SOPA', 'TORRADA'
    ) NOT NULL
);

-- 8. Tabela que guarda os calendarios semanais
CREATE TABLE tabCalendarioSemanal(
    codSemana INT AUTO_INCREMENT PRIMARY KEY,
    dataInicio DATE NOT NULL,
    dataFim DATE NOT NULL,
    descricaoSemana VARCHAR(50) NOT NULL -- Ex: 'Semana 01 - Letivo 2026/1'
);

-- 9. Define unicamente cada bloco de refeição no calendário
CREATE TABLE tabTurnoCardapio(
    idTurno INT AUTO_INCREMENT PRIMARY KEY,
    codSemana INT NOT NULL,
    diaSemana ENUM('Segunda', 'Terca', 'Quarta', 'Quinta', 'Sexta', 'Sabado', 'Domingo') NOT NULL,
    turno ENUM('Cafe_da_Manha', 'Almoco', 'Jantar') NOT NULL,
    UNIQUE KEY uq_turno_diario (codSemana, diaSemana, turno), -- serve para setar um valor ÚNICO para cada uma das chaves, é um constraint
    FOREIGN KEY (codSemana) REFERENCES tabCalendarioSemanal(codSemana)
);

-- 10. Tabela de composição (associa os pratos ao turno correspondente)
CREATE TABLE tabComposicaoCardapio(
    idTurno INT,
    idItem INT,
    PRIMARY KEY (idTurno, idItem),
    FOREIGN KEY (idTurno) REFERENCES tabTurnoCardapio(idTurno),
    FOREIGN KEY (idItem) REFERENCES tabItemCardapio(idItem)
);

-- 11. Tabela de avaliação de turnos
CREATE TABLE tabAvaliacao(
    codAvaliacao BIGINT AUTO_INCREMENT PRIMARY KEY, 
    idTurno INT NOT NULL,
    avaliacaoNota ENUM('1','2','3','4','5') NOT NULL,
    codUsuario CHAR(11) NOT NULL,
    dataHora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    descricaoAvaliacao VARCHAR(1000),
    FOREIGN KEY (idTurno) REFERENCES tabTurnoCardapio(idTurno),
    FOREIGN KEY (codUsuario) REFERENCES tabUsuario(cpfUsuario)
);