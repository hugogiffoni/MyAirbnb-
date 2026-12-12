-- =====================================================================
-- MyAirbnb — Gestão de Imóveis para Arrendamento
-- 01_schema.sql : criação da base de dados e das tabelas
-- Modelo relacional da secção 5 da proposta (Fase II, v2): 14 tabelas.
-- SGBD: MySQL 8.0.16+ (necessário para as restrições CHECK serem aplicadas);
-- também compatível com MariaDB 10.4+ (XAMPP).
-- =====================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
DROP DATABASE IF EXISTS myairbnb;
CREATE DATABASE myairbnb
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE myairbnb;

-- ---------------------------------------------------------------------
-- PROPRIETARIO
-- ---------------------------------------------------------------------
CREATE TABLE proprietario (
  id_proprietario INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  nif             CHAR(9)       NOT NULL,
  nome            VARCHAR(100)  NOT NULL,
  email           VARCHAR(120)  NOT NULL,
  telefone        VARCHAR(20)   NULL,
  data_registo    DATE          NOT NULL DEFAULT (CURRENT_DATE),
  CONSTRAINT pk_proprietario       PRIMARY KEY (id_proprietario),
  CONSTRAINT uq_proprietario_nif   UNIQUE (nif),
  CONSTRAINT uq_proprietario_email UNIQUE (email),
  CONSTRAINT ck_proprietario_nif   CHECK (nif REGEXP '^[0-9]{9}$'),
  CONSTRAINT ck_proprietario_email CHECK (email LIKE '%_@_%._%')
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- INQUILINO
-- ---------------------------------------------------------------------
CREATE TABLE inquilino (
  id_inquilino    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  nif             CHAR(9)       NOT NULL,
  nome            VARCHAR(100)  NOT NULL,
  email           VARCHAR(120)  NOT NULL,
  telefone        VARCHAR(20)   NULL,
  data_registo    DATE          NOT NULL DEFAULT (CURRENT_DATE),
  CONSTRAINT pk_inquilino       PRIMARY KEY (id_inquilino),
  CONSTRAINT uq_inquilino_nif   UNIQUE (nif),
  CONSTRAINT uq_inquilino_email UNIQUE (email),
  CONSTRAINT ck_inquilino_nif   CHECK (nif REGEXP '^[0-9]{9}$'),
  CONSTRAINT ck_inquilino_email CHECK (email LIKE '%_@_%._%')
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- IMOVEL  (preco_anunciado = renda mensal anunciada, em euros)
-- ---------------------------------------------------------------------
CREATE TABLE imovel (
  id_imovel       INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_proprietario INT UNSIGNED  NOT NULL,
  titulo          VARCHAR(120)  NOT NULL,
  morada          VARCHAR(200)  NOT NULL,
  codigo_postal   CHAR(8)       NOT NULL,
  localidade      VARCHAR(80)   NOT NULL,
  tipologia       VARCHAR(10)   NOT NULL,
  preco_anunciado DECIMAL(10,2) NOT NULL,
  estado          VARCHAR(20)   NOT NULL DEFAULT 'Disponível',
  CONSTRAINT pk_imovel            PRIMARY KEY (id_imovel),
  CONSTRAINT fk_imovel_proprietario FOREIGN KEY (id_proprietario)
      REFERENCES proprietario (id_proprietario)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_imovel_cp         CHECK (codigo_postal REGEXP '^[0-9]{4}-[0-9]{3}$'),
  CONSTRAINT ck_imovel_tipologia  CHECK (tipologia IN ('T0','T1','T2','T3','T4','Vivenda')),
  CONSTRAINT ck_imovel_preco      CHECK (preco_anunciado > 0),
  CONSTRAINT ck_imovel_estado     CHECK (estado IN ('Disponível','Em manutenção','Inativo'))
) ENGINE = InnoDB;

CREATE INDEX ix_imovel_tipologia ON imovel (tipologia);
CREATE INDEX ix_imovel_preco     ON imovel (preco_anunciado);

-- ---------------------------------------------------------------------
-- HISTORICO_PRECO  (data_fim NULL = preço em vigor)
-- Preenchida automaticamente pelos triggers de IMOVEL (02_triggers.sql)
-- ---------------------------------------------------------------------
CREATE TABLE historico_preco (
  id_historico    INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_imovel       INT UNSIGNED  NOT NULL,
  preco_anunciado DECIMAL(10,2) NOT NULL,
  data_inicio     DATE          NOT NULL,
  data_fim        DATE          NULL,
  CONSTRAINT pk_historico_preco PRIMARY KEY (id_historico),
  CONSTRAINT fk_historico_imovel FOREIGN KEY (id_imovel)
      REFERENCES imovel (id_imovel)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_historico_preco  CHECK (preco_anunciado > 0),
  CONSTRAINT ck_historico_datas  CHECK (data_fim IS NULL OR data_fim >= data_inicio)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- COMODIDADE  e  IMOVEL_COMODIDADE (M:N Dispoe_De)
-- ---------------------------------------------------------------------
CREATE TABLE comodidade (
  id_comodidade   INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  designacao      VARCHAR(60)   NOT NULL,
  descricao       VARCHAR(255)  NULL,
  CONSTRAINT pk_comodidade PRIMARY KEY (id_comodidade),
  CONSTRAINT uq_comodidade_designacao UNIQUE (designacao)
) ENGINE = InnoDB;

CREATE TABLE imovel_comodidade (
  id_imovel       INT UNSIGNED  NOT NULL,
  id_comodidade   INT UNSIGNED  NOT NULL,
  CONSTRAINT pk_imovel_comodidade PRIMARY KEY (id_imovel, id_comodidade),
  CONSTRAINT fk_imcom_imovel FOREIGN KEY (id_imovel)
      REFERENCES imovel (id_imovel)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_imcom_comodidade FOREIGN KEY (id_comodidade)
      REFERENCES comodidade (id_comodidade)
      ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- BLOQUEIO_DISPONIBILIDADE  (datas inclusivas)
-- ---------------------------------------------------------------------
CREATE TABLE bloqueio_disponibilidade (
  id_bloqueio     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_imovel       INT UNSIGNED  NOT NULL,
  data_inicio     DATE          NOT NULL,
  data_fim        DATE          NOT NULL,
  motivo          VARCHAR(30)   NOT NULL,
  observacoes     VARCHAR(255)  NULL,
  CONSTRAINT pk_bloqueio PRIMARY KEY (id_bloqueio),
  CONSTRAINT fk_bloqueio_imovel FOREIGN KEY (id_imovel)
      REFERENCES imovel (id_imovel)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_bloqueio_datas  CHECK (data_fim >= data_inicio),
  CONSTRAINT ck_bloqueio_motivo CHECK (motivo IN ('Manutenção','Uso do proprietário','Outro'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- RESERVA  (check-out exclusivo: o imóvel fica livre nesse dia)
-- ---------------------------------------------------------------------
CREATE TABLE reserva (
  id_reserva       INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_imovel        INT UNSIGNED  NOT NULL,
  id_inquilino     INT UNSIGNED  NOT NULL,
  data_solicitacao DATE          NOT NULL DEFAULT (CURRENT_DATE),
  data_check_in    DATE          NOT NULL,
  data_check_out   DATE          NOT NULL,
  preco_acordado   DECIMAL(10,2) NULL,
  estado_reserva   VARCHAR(12)   NOT NULL DEFAULT 'Pendente',
  CONSTRAINT pk_reserva PRIMARY KEY (id_reserva),
  CONSTRAINT fk_reserva_imovel FOREIGN KEY (id_imovel)
      REFERENCES imovel (id_imovel)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_reserva_inquilino FOREIGN KEY (id_inquilino)
      REFERENCES inquilino (id_inquilino)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_reserva_datas  CHECK (data_check_out > data_check_in),
  CONSTRAINT ck_reserva_pedido CHECK (data_solicitacao <= data_check_in),
  CONSTRAINT ck_reserva_preco  CHECK (preco_acordado IS NULL OR preco_acordado > 0),
  CONSTRAINT ck_reserva_estado CHECK (estado_reserva IN ('Pendente','Aceite','Rejeitada','Cancelada'))
) ENGINE = InnoDB;

CREATE INDEX ix_reserva_periodo ON reserva (id_imovel, data_check_in, data_check_out);

-- ---------------------------------------------------------------------
-- CONTRATO  (1:1 com RESERVA através de id_reserva UNIQUE)
-- data_fim = fim do período inicial; as renovações estão em RENOVACAO_CONTRATO
-- ---------------------------------------------------------------------
CREATE TABLE contrato (
  id_contrato      INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_reserva       INT UNSIGNED  NOT NULL,
  data_inicio      DATE          NOT NULL,
  data_fim         DATE          NOT NULL,
  valor_acordado   DECIMAL(10,2) NOT NULL,
  estado_contrato  VARCHAR(12)   NOT NULL DEFAULT 'Em vigor',
  CONSTRAINT pk_contrato PRIMARY KEY (id_contrato),
  CONSTRAINT uq_contrato_reserva UNIQUE (id_reserva),
  CONSTRAINT fk_contrato_reserva FOREIGN KEY (id_reserva)
      REFERENCES reserva (id_reserva)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_contrato_datas  CHECK (data_fim > data_inicio),
  CONSTRAINT ck_contrato_valor  CHECK (valor_acordado > 0),
  CONSTRAINT ck_contrato_estado CHECK (estado_contrato IN ('Em vigor','Terminado','Cancelado'))
) ENGINE = InnoDB;

CREATE INDEX ix_contrato_estado ON contrato (estado_contrato);

-- ---------------------------------------------------------------------
-- RENOVACAO_CONTRATO  (entidade fraca: PK = id_contrato + num_renovacao)
-- ---------------------------------------------------------------------
CREATE TABLE renovacao_contrato (
  id_contrato      INT UNSIGNED     NOT NULL,
  num_renovacao    TINYINT UNSIGNED NOT NULL,
  data_inicio      DATE             NOT NULL,
  data_fim         DATE             NOT NULL,
  valor_acordado   DECIMAL(10,2)    NOT NULL,
  CONSTRAINT pk_renovacao PRIMARY KEY (id_contrato, num_renovacao),
  CONSTRAINT fk_renovacao_contrato FOREIGN KEY (id_contrato)
      REFERENCES contrato (id_contrato)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT ck_renovacao_num   CHECK (num_renovacao >= 1),
  CONSTRAINT ck_renovacao_datas CHECK (data_fim > data_inicio),
  CONSTRAINT ck_renovacao_valor CHECK (valor_acordado > 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- CONTRATO_INQUILINO  (entidade associativa, M:N Interveniente)
-- ---------------------------------------------------------------------
CREATE TABLE contrato_inquilino (
  id_contrato      INT UNSIGNED  NOT NULL,
  id_inquilino     INT UNSIGNED  NOT NULL,
  papel            VARCHAR(10)   NOT NULL DEFAULT 'Ocupante',
  CONSTRAINT pk_contrato_inquilino PRIMARY KEY (id_contrato, id_inquilino),
  CONSTRAINT fk_coinq_contrato FOREIGN KEY (id_contrato)
      REFERENCES contrato (id_contrato)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_coinq_inquilino FOREIGN KEY (id_inquilino)
      REFERENCES inquilino (id_inquilino)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_coinq_papel CHECK (papel IN ('Titular','Ocupante'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- OBRIGACAO  (rendas, caução e outros valores devidos por contrato)
-- ---------------------------------------------------------------------
CREATE TABLE obrigacao (
  id_obrigacao     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_contrato      INT UNSIGNED  NOT NULL,
  tipo             VARCHAR(10)   NOT NULL,
  data_vencimento  DATE          NOT NULL,
  valor_devido     DECIMAL(10,2) NOT NULL,
  CONSTRAINT pk_obrigacao PRIMARY KEY (id_obrigacao),
  CONSTRAINT fk_obrigacao_contrato FOREIGN KEY (id_contrato)
      REFERENCES contrato (id_contrato)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_obrigacao_tipo  CHECK (tipo IN ('Renda','Caução','Outro')),
  CONSTRAINT ck_obrigacao_valor CHECK (valor_devido > 0)
) ENGINE = InnoDB;

CREATE INDEX ix_obrigacao_venc ON obrigacao (data_vencimento);

-- ---------------------------------------------------------------------
-- PAGAMENTO
-- ---------------------------------------------------------------------
CREATE TABLE pagamento (
  id_pagamento     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  id_inquilino     INT UNSIGNED  NOT NULL,
  data_pagamento   DATE          NOT NULL DEFAULT (CURRENT_DATE),
  valor            DECIMAL(10,2) NOT NULL,
  metodo           VARCHAR(15)   NOT NULL,
  CONSTRAINT pk_pagamento PRIMARY KEY (id_pagamento),
  CONSTRAINT fk_pagamento_inquilino FOREIGN KEY (id_inquilino)
      REFERENCES inquilino (id_inquilino)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_pagamento_valor  CHECK (valor > 0),
  CONSTRAINT ck_pagamento_metodo CHECK (metodo IN ('Transferência','MB Way','Numerário','Cartão'))
) ENGINE = InnoDB;

CREATE INDEX ix_pagamento_data ON pagamento (data_pagamento);

-- ---------------------------------------------------------------------
-- IMPUTACAO_PAGAMENTO  (entidade associativa, M:N Imputa)
-- ---------------------------------------------------------------------
CREATE TABLE imputacao_pagamento (
  id_pagamento     INT UNSIGNED  NOT NULL,
  id_obrigacao     INT UNSIGNED  NOT NULL,
  valor_imputado   DECIMAL(10,2) NOT NULL,
  CONSTRAINT pk_imputacao PRIMARY KEY (id_pagamento, id_obrigacao),
  CONSTRAINT fk_imput_pagamento FOREIGN KEY (id_pagamento)
      REFERENCES pagamento (id_pagamento)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_imput_obrigacao FOREIGN KEY (id_obrigacao)
      REFERENCES obrigacao (id_obrigacao)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT ck_imput_valor CHECK (valor_imputado > 0)
) ENGINE = InnoDB;
