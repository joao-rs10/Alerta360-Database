-- =====================================================================
-- GLOBAL SOLUTION 2026.2 - CITIZENTECH | DATABASE DESIGN
-- Solução: ALERTA360 - Plataforma comunitária de relatos de alagamento
-- Território: Jardim Helena - São Paulo/SP
-- Script: D.D.L. (Data Definition Language) - Oracle
-- =====================================================================

-- ---------------------------------------------------------------------
-- (Opcional) Remover as tabelas antes de recriar.
-- Descomente as linhas abaixo apenas se as tabelas já existirem.
-- ---------------------------------------------------------------------
-- DROP TABLE T_A360_HISTORICO_STATUS CASCADE CONSTRAINTS;
-- DROP TABLE T_A360_FOTO             CASCADE CONSTRAINTS;
-- DROP TABLE T_A360_RELATO           CASCADE CONSTRAINTS;
-- DROP TABLE T_A360_ORIENTACAO       CASCADE CONSTRAINTS;
-- DROP TABLE T_A360_PONTO_CRITICO    CASCADE CONSTRAINTS;
-- DROP TABLE T_A360_CATEGORIA        CASCADE CONSTRAINTS;
-- DROP TABLE T_A360_CONTATO_OFICIAL  CASCADE CONSTRAINTS;
-- DROP TABLE T_A360_USUARIO          CASCADE CONSTRAINTS;


-- =====================================================================
-- CRIAÇÃO DAS TABELAS
-- =====================================================================

-- Usuários cadastrados (moradores, comerciantes e administradores da triagem).
-- Não guarda CPF nem endereço: a proposta evita coletar dados pessoais desnecessários.
CREATE TABLE T_A360_USUARIO (
    id_usuario       NUMBER(8)     NOT NULL,
    nm_usuario       VARCHAR2(100) NOT NULL,
    ds_email         VARCHAR2(100) NOT NULL,
    ds_senha         VARCHAR2(64)  NOT NULL,
    tp_perfil        VARCHAR2(12)  NOT NULL,
    dt_cadastro      DATE          DEFAULT SYSDATE NOT NULL
);

-- Categorias de ocorrência exibidas no formulário e nos filtros do mapa
CREATE TABLE T_A360_CATEGORIA (
    id_categoria     NUMBER(3)     NOT NULL,
    nm_categoria     VARCHAR2(40)  NOT NULL,
    ds_categoria     VARCHAR2(200) NOT NULL
);

-- Pontos críticos recorrentes identificados a partir dos relatos (marcadores do mapa)
CREATE TABLE T_A360_PONTO_CRITICO (
    id_ponto         NUMBER(6)     NOT NULL,
    nm_ponto         VARCHAR2(100) NOT NULL,
    ds_referencia    VARCHAR2(150) NOT NULL,
    nr_latitude      NUMBER(9,6)   NOT NULL,
    nr_longitude     NUMBER(9,6)   NOT NULL,
    dt_identificacao DATE          NOT NULL
);

-- Relatos de ocorrência enviados pela comunidade.
-- id_usuario NULL      = relato anônimo (identificação opcional)
-- id_ponto NULL        = relato ainda não associado a um ponto crítico
-- id_relato_original   = preenchido quando a triagem marca o relato como duplicado
CREATE TABLE T_A360_RELATO (
    id_relato          NUMBER(10)    NOT NULL,
    id_usuario         NUMBER(8),
    id_categoria       NUMBER(3)     NOT NULL,
    id_ponto           NUMBER(6),
    id_relato_original NUMBER(10),
    ds_relato          VARCHAR2(400) NOT NULL,
    ds_endereco_aprox  VARCHAR2(150) NOT NULL,
    nr_latitude        NUMBER(9,6)   NOT NULL,
    nr_longitude       NUMBER(9,6)   NOT NULL,
    dt_ocorrencia      TIMESTAMP     NOT NULL,
    dt_registro        TIMESTAMP     NOT NULL,
    st_relato          VARCHAR2(12)  NOT NULL
);

-- Fotos opcionais anexadas a um relato
CREATE TABLE T_A360_FOTO (
    id_foto          NUMBER(10)    NOT NULL,
    id_relato        NUMBER(10)    NOT NULL,
    ds_url_foto      VARCHAR2(255) NOT NULL,
    dt_envio         TIMESTAMP     NOT NULL
);

-- Histórico de mudanças de status feitas pela triagem (área administrativa)
CREATE TABLE T_A360_HISTORICO_STATUS (
    id_historico     NUMBER(10)    NOT NULL,
    id_relato        NUMBER(10)    NOT NULL,
    id_usuario       NUMBER(8)     NOT NULL,
    st_anterior      VARCHAR2(12),
    st_novo          VARCHAR2(12)  NOT NULL,
    dt_alteracao     TIMESTAMP     NOT NULL,
    ds_observacao    VARCHAR2(300)
);

-- Orientações de prevenção publicadas no painel informativo
CREATE TABLE T_A360_ORIENTACAO (
    id_orientacao    NUMBER(6)     NOT NULL,
    id_usuario       NUMBER(8)     NOT NULL,
    ds_titulo        VARCHAR2(100) NOT NULL,
    ds_conteudo      VARCHAR2(1000) NOT NULL,
    tp_momento       VARCHAR2(7)   NOT NULL,
    dt_publicacao    DATE          NOT NULL
);

-- Contatos oficiais exibidos no painel informativo
CREATE TABLE T_A360_CONTATO_OFICIAL (
    id_contato       NUMBER(4)     NOT NULL,
    nm_orgao         VARCHAR2(80)  NOT NULL,
    nr_telefone      VARCHAR2(15)  NOT NULL,
    ds_quando_usar   VARCHAR2(200) NOT NULL
);


-- =====================================================================
-- CHAVES PRIMÁRIAS
-- =====================================================================
ALTER TABLE T_A360_USUARIO          ADD CONSTRAINT PK_A360_USUARIO    PRIMARY KEY (id_usuario);
ALTER TABLE T_A360_CATEGORIA        ADD CONSTRAINT PK_A360_CATEGORIA  PRIMARY KEY (id_categoria);
ALTER TABLE T_A360_PONTO_CRITICO    ADD CONSTRAINT PK_A360_PONTO      PRIMARY KEY (id_ponto);
ALTER TABLE T_A360_RELATO           ADD CONSTRAINT PK_A360_RELATO     PRIMARY KEY (id_relato);
ALTER TABLE T_A360_FOTO             ADD CONSTRAINT PK_A360_FOTO       PRIMARY KEY (id_foto);
ALTER TABLE T_A360_HISTORICO_STATUS ADD CONSTRAINT PK_A360_HISTORICO  PRIMARY KEY (id_historico);
ALTER TABLE T_A360_ORIENTACAO       ADD CONSTRAINT PK_A360_ORIENTACAO PRIMARY KEY (id_orientacao);
ALTER TABLE T_A360_CONTATO_OFICIAL  ADD CONSTRAINT PK_A360_CONTATO    PRIMARY KEY (id_contato);


-- =====================================================================
-- CHAVES ÚNICAS (UNIQUE)
-- =====================================================================
ALTER TABLE T_A360_USUARIO         ADD CONSTRAINT UN_A360_USUARIO_EMAIL UNIQUE (ds_email);
ALTER TABLE T_A360_CATEGORIA       ADD CONSTRAINT UN_A360_CATEGORIA_NM  UNIQUE (nm_categoria);
ALTER TABLE T_A360_PONTO_CRITICO   ADD CONSTRAINT UN_A360_PONTO_NM      UNIQUE (nm_ponto);
ALTER TABLE T_A360_CONTATO_OFICIAL ADD CONSTRAINT UN_A360_CONTATO_NM    UNIQUE (nm_orgao);


-- =====================================================================
-- RESTRIÇÕES DE VERIFICAÇÃO (CHECK)
-- =====================================================================
ALTER TABLE T_A360_USUARIO ADD CONSTRAINT CK_A360_USUARIO_PERFIL
    CHECK (tp_perfil IN ('MORADOR', 'COMERCIANTE', 'ADMIN'));

ALTER TABLE T_A360_RELATO ADD CONSTRAINT CK_A360_RELATO_STATUS
    CHECK (st_relato IN ('RECEBIDO', 'EM_ANALISE', 'ENCAMINHADO', 'CONCLUIDO', 'DUPLICADO'));
ALTER TABLE T_A360_RELATO ADD CONSTRAINT CK_A360_RELATO_DATAS
    CHECK (dt_registro >= dt_ocorrencia);
ALTER TABLE T_A360_RELATO ADD CONSTRAINT CK_A360_RELATO_DUPLIC
    CHECK (id_relato_original IS NULL OR id_relato_original <> id_relato);

ALTER TABLE T_A360_HISTORICO_STATUS ADD CONSTRAINT CK_A360_HIST_ST_ANT
    CHECK (st_anterior IN ('RECEBIDO', 'EM_ANALISE', 'ENCAMINHADO', 'CONCLUIDO', 'DUPLICADO'));
ALTER TABLE T_A360_HISTORICO_STATUS ADD CONSTRAINT CK_A360_HIST_ST_NOVO
    CHECK (st_novo IN ('RECEBIDO', 'EM_ANALISE', 'ENCAMINHADO', 'CONCLUIDO', 'DUPLICADO'));

ALTER TABLE T_A360_ORIENTACAO ADD CONSTRAINT CK_A360_ORIENT_MOMENTO
    CHECK (tp_momento IN ('ANTES', 'DURANTE', 'DEPOIS'));


-- =====================================================================
-- CHAVES ESTRANGEIRAS (RELACIONAMENTOS)
-- =====================================================================
-- USUARIO 0..1 : N RELATO (relato pode ser anônimo)
ALTER TABLE T_A360_RELATO ADD CONSTRAINT FK_A360_RELATO_USUARIO
    FOREIGN KEY (id_usuario) REFERENCES T_A360_USUARIO (id_usuario);

-- CATEGORIA 1 : N RELATO
ALTER TABLE T_A360_RELATO ADD CONSTRAINT FK_A360_RELATO_CATEGORIA
    FOREIGN KEY (id_categoria) REFERENCES T_A360_CATEGORIA (id_categoria);

-- PONTO_CRITICO 0..1 : N RELATO
ALTER TABLE T_A360_RELATO ADD CONSTRAINT FK_A360_RELATO_PONTO
    FOREIGN KEY (id_ponto) REFERENCES T_A360_PONTO_CRITICO (id_ponto);

-- RELATO 0..1 : N RELATO (autorrelacionamento: duplicado -> relato original)
ALTER TABLE T_A360_RELATO ADD CONSTRAINT FK_A360_RELATO_ORIGINAL
    FOREIGN KEY (id_relato_original) REFERENCES T_A360_RELATO (id_relato);

-- RELATO 1 : 0..N FOTO
ALTER TABLE T_A360_FOTO ADD CONSTRAINT FK_A360_FOTO_RELATO
    FOREIGN KEY (id_relato) REFERENCES T_A360_RELATO (id_relato);

-- RELATO 1 : N HISTORICO_STATUS
ALTER TABLE T_A360_HISTORICO_STATUS ADD CONSTRAINT FK_A360_HIST_RELATO
    FOREIGN KEY (id_relato) REFERENCES T_A360_RELATO (id_relato);

-- USUARIO (ADMIN) 1 : N HISTORICO_STATUS
ALTER TABLE T_A360_HISTORICO_STATUS ADD CONSTRAINT FK_A360_HIST_USUARIO
    FOREIGN KEY (id_usuario) REFERENCES T_A360_USUARIO (id_usuario);

-- USUARIO (ADMIN) 1 : N ORIENTACAO
ALTER TABLE T_A360_ORIENTACAO ADD CONSTRAINT FK_A360_ORIENT_USUARIO
    FOREIGN KEY (id_usuario) REFERENCES T_A360_USUARIO (id_usuario);
