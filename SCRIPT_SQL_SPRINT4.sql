--------------------------------------------------------------------------------
-- CHALLENGE 2026 - TOTVS | ENGENHARIA DE SOFTWARE - 2o ANO
-- DISCIPLINA......: DATABASE DESIGN
-- SPRINT..........: 4 (Modulo DQL - Consultas Gerenciais)
-- SGBD............: Oracle Database 19c / 21c
-- EQUIPE..........: INNOVATECH
-- SOLUCAO.........: RADAR COMERCIAL
-- INTEGRANTES.....: Gustavo Garcia Silva ............ RM 562078
--                   Joao Marcelo Diniz Vespa ........ RM 564038
--                   Joao Vitor Reis Silva ........... RM 563115
--                   Lucas Flekner Branquinho ........ RM 562262
--                   Nicolas Santana Gara ............ RM 561461
--                   Thiago Luza ..................... RM 562219
--------------------------------------------------------------------------------
-- SCRIPT UNICO DA SPRINT 4
-- Atualizacao do script da Sprint 3, integrando a secao de consultas (DQL).
-- Pode ser executado de uma so vez (F5 no SQL Developer), em schema vazio ou
-- nao: a Parte 1 remove e recria os objetos.
--
--   PARTE 1 - DDL (Sprint 3): estrutura do banco
--   PARTE 2 - DML (Sprint 3): carga, UPDATEs e DELETEs
--   PARTE 3 - DQL (Sprint 4): consultas gerenciais Q1 a Q11
--------------------------------------------------------------------------------




-- ============================================================================
-- PARTE 1 - DDL (SPRINT 3) - ESTRUTURA DO BANCO
-- ============================================================================

--------------------------------------------------------------------------------
-- CHALLENGE 2026 - TOTVS | ENGENHARIA DE SOFTWARE - 2o ANO
-- DISCIPLINA......: DATABASE DESIGN
-- SPRINT..........: 3 (Modulo DDL - Estrutura do Banco)
-- SGBD............: Oracle Database 19c / 21c (Oracle Live SQL compativel)
-- EQUIPE..........: INNOVATECH
-- SOLUCAO.........: RADAR COMERCIAL
-- INTEGRANTES.....: Gustavo Garcia Silva ............ RM 562078
--                   Joao Marcelo Diniz Vespa ........ RM 564038
--                   Joao Vitor Reis Silva ........... RM 563115
--                   Lucas Flekner Branquinho ........ RM 562262
--                   Nicolas Santana Gara ............ RM 561461
--                   Thiago Luza ..................... RM 562219
--------------------------------------------------------------------------------
-- OBJETIVO DO SCRIPT
-- Criar a estrutura fisica do banco de dados que sustenta a solucao de analise
-- automatizada de transcricoes de interacoes comerciais da TOTVS. O modelo
-- armazena clientes, vendedores, produtos, interacoes agendadas/realizadas,
-- suas transcricoes segmentadas em trechos, as classificacoes geradas pelos
-- modelos de Machine Learning (sentimento, risco de churn e oportunidade
-- comercial), as mencoes a produtos TOTVS e as oportunidades/orcamentos
-- derivados de cada interacao.
--
-- ORGANIZACAO DO SCRIPT
--   SECAO 1 - DROP das tabelas (execucao idempotente / re-execucao segura)
--   SECAO 2 - CREATE TABLE com constraints declarativas (PK, FK, UK, CK, NN)
--   SECAO 3 - CREATE SEQUENCE (numeracao de protocolo de negocio)
--   SECAO 4 - INDICES de apoio as consultas da Sprint 4
--   SECAO 5 - COMMENT ON TABLE / COMMENT ON COLUMN (dicionario de dados)
--
-- PADRAO DE NOMENCLATURA
--   Tabelas.......: T_TT_<ENTIDADE>          (TT = TOTVS)
--   Colunas.......: ID_ (chave) / NM_ (nome) / DS_ (descricao) / DT_ (data)
--                   VL_ (valor) / QT_ (quantidade) / NR_ (numero) / ST_ (status)
--                   SG_ (sigla)
--   Constraints...: PK_ / FK_ / UK_ / CK_ + identificador da tabela
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- SECAO 1 - REMOCAO DOS OBJETOS (ordem inversa das dependencias)
-- Bloco PL/SQL anonimo: ignora o erro ORA-00942 caso o objeto ainda nao exista,
-- permitindo que o script seja executado quantas vezes forem necessarias.
--------------------------------------------------------------------------------
BEGIN
    FOR r IN (SELECT table_name
                FROM user_tables
               WHERE table_name IN ('T_TT_MENCAO_PRODUTO',
                                    'T_TT_CLASSIFICACAO',
                                    'T_TT_OPORTUNIDADE',
                                    'T_TT_TRECHO',
                                    'T_TT_TRANSCRICAO',
                                    'T_TT_INTERACAO',
                                    'T_TT_MODELO_ML',
                                    'T_TT_CATEGORIA',
                                    'T_TT_PRODUTO',
                                    'T_TT_VENDEDOR',
                                    'T_TT_CLIENTE'))
    LOOP
        EXECUTE IMMEDIATE 'DROP TABLE ' || r.table_name || ' CASCADE CONSTRAINTS';
    END LOOP;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP SEQUENCE SEQ_TT_PROTOCOLO';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -2289 THEN   -- ORA-02289: sequence does not exist
            RAISE;
        END IF;
END;
/


--------------------------------------------------------------------------------
-- SECAO 2 - CRIACAO DAS TABELAS
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- 2.1 T_TT_CLIENTE
-- Empresas atendidas pela area comercial da TOTVS.
-- Regra: o CNPJ e unico no sistema (impede cadastro duplicado de cliente).
--------------------------------------------------------------------------------
CREATE TABLE T_TT_CLIENTE (
    ID_CLIENTE      NUMBER(6)     GENERATED ALWAYS AS IDENTITY,
    NR_CNPJ         CHAR(14)      NOT NULL,
    NM_CLIENTE      VARCHAR2(120) NOT NULL,
    DS_SEGMENTO     VARCHAR2(60)  NOT NULL,
    DS_PORTE        VARCHAR2(10)  NOT NULL,
    SG_UF           CHAR(2)       NOT NULL,
    DS_EMAIL        VARCHAR2(120) NOT NULL,
    DT_CADASTRO     DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_TT_CLIENTE        PRIMARY KEY (ID_CLIENTE),
    CONSTRAINT UK_TT_CLIENTE_CNPJ   UNIQUE (NR_CNPJ),
    CONSTRAINT UK_TT_CLIENTE_EMAIL  UNIQUE (DS_EMAIL),
    CONSTRAINT CK_TT_CLIENTE_PORTE  CHECK (DS_PORTE IN ('PEQUENO','MEDIO','GRANDE')),
    CONSTRAINT CK_TT_CLIENTE_CNPJ   CHECK (LENGTH(NR_CNPJ) = 14)
);

--------------------------------------------------------------------------------
-- 2.2 T_TT_VENDEDOR
-- Consultores comerciais responsaveis pelas interacoes com os clientes.
-- Regra: matricula e e-mail corporativo sao unicos.
--------------------------------------------------------------------------------
CREATE TABLE T_TT_VENDEDOR (
    ID_VENDEDOR     NUMBER(6)     GENERATED ALWAYS AS IDENTITY,
    NR_MATRICULA    VARCHAR2(10)  NOT NULL,
    NM_VENDEDOR     VARCHAR2(120) NOT NULL,
    DS_EMAIL        VARCHAR2(120) NOT NULL,
    DS_REGIONAL     VARCHAR2(40)  NOT NULL,
    VL_META_MENSAL  NUMBER(12,2)  NOT NULL,
    DT_ADMISSAO     DATE          NOT NULL,
    CONSTRAINT PK_TT_VENDEDOR          PRIMARY KEY (ID_VENDEDOR),
    CONSTRAINT UK_TT_VENDEDOR_MATRIC   UNIQUE (NR_MATRICULA),
    CONSTRAINT UK_TT_VENDEDOR_EMAIL    UNIQUE (DS_EMAIL),
    CONSTRAINT CK_TT_VENDEDOR_META     CHECK (VL_META_MENSAL > 0),
    CONSTRAINT CK_TT_VENDEDOR_REGIONAL CHECK (DS_REGIONAL IN ('SUDESTE','SUL','NORDESTE','NORTE','CENTRO-OESTE'))
);

--------------------------------------------------------------------------------
-- 2.3 T_TT_PRODUTO
-- Catalogo de produtos TOTVS que podem ser citados nas transcricoes
-- (Protheus, RM, Fluig, Datasul, entre outros).
--------------------------------------------------------------------------------
CREATE TABLE T_TT_PRODUTO (
    ID_PRODUTO          NUMBER(6)     GENERATED ALWAYS AS IDENTITY,
    NM_PRODUTO          VARCHAR2(60)  NOT NULL,
    DS_LINHA            VARCHAR2(40)  NOT NULL,
    DS_PRODUTO          VARCHAR2(200) NOT NULL,
    VL_LICENCA_MENSAL   NUMBER(10,2)  NOT NULL,
    ST_ATIVO            CHAR(1)       DEFAULT 'S' NOT NULL,
    CONSTRAINT PK_TT_PRODUTO        PRIMARY KEY (ID_PRODUTO),
    CONSTRAINT UK_TT_PRODUTO_NOME   UNIQUE (NM_PRODUTO),
    CONSTRAINT CK_TT_PRODUTO_VALOR  CHECK (VL_LICENCA_MENSAL >= 0),
    CONSTRAINT CK_TT_PRODUTO_ATIVO  CHECK (ST_ATIVO IN ('S','N'))
);

--------------------------------------------------------------------------------
-- 2.4 T_TT_CATEGORIA
-- Rotulos de classificacao usados pelos modelos de ML, organizados por dimensao
-- de analise (SENTIMENTO, CHURN e OPORTUNIDADE).
-- Regra: nao existe o mesmo rotulo repetido dentro de uma mesma dimensao.
--------------------------------------------------------------------------------
CREATE TABLE T_TT_CATEGORIA (
    ID_CATEGORIA    NUMBER(4)     GENERATED ALWAYS AS IDENTITY,
    DS_DIMENSAO     VARCHAR2(15)  NOT NULL,
    DS_ROTULO       VARCHAR2(30)  NOT NULL,
    DS_CRITERIO     VARCHAR2(200) NOT NULL,
    CONSTRAINT PK_TT_CATEGORIA       PRIMARY KEY (ID_CATEGORIA),
    CONSTRAINT UK_TT_CATEGORIA_ROT   UNIQUE (DS_DIMENSAO, DS_ROTULO),
    CONSTRAINT CK_TT_CATEGORIA_DIM   CHECK (DS_DIMENSAO IN ('SENTIMENTO','CHURN','OPORTUNIDADE'))
);

--------------------------------------------------------------------------------
-- 2.5 T_TT_MODELO_ML
-- Versoes dos modelos de aprendizado supervisionado treinados na disciplina de
-- Data Science. Permite rastrear qual modelo gerou cada classificacao.
-- Regra: a dupla nome + versao e unica.
--------------------------------------------------------------------------------
CREATE TABLE T_TT_MODELO_ML (
    ID_MODELO       NUMBER(4)     GENERATED ALWAYS AS IDENTITY,
    NM_MODELO       VARCHAR2(60)  NOT NULL,
    NR_VERSAO       VARCHAR2(10)  NOT NULL,
    DS_ALGORITMO    VARCHAR2(40)  NOT NULL,
    VL_ACURACIA     NUMBER(5,4)   NOT NULL,
    VL_F1_SCORE     NUMBER(5,4)   NOT NULL,
    DT_TREINAMENTO  DATE          NOT NULL,
    CONSTRAINT PK_TT_MODELO         PRIMARY KEY (ID_MODELO),
    CONSTRAINT UK_TT_MODELO_VERSAO  UNIQUE (NM_MODELO, NR_VERSAO),
    CONSTRAINT CK_TT_MODELO_ACUR    CHECK (VL_ACURACIA BETWEEN 0 AND 1),
    CONSTRAINT CK_TT_MODELO_F1      CHECK (VL_F1_SCORE BETWEEN 0 AND 1),
    CONSTRAINT CK_TT_MODELO_ALGOR   CHECK (DS_ALGORITMO IN ('LOGISTIC_REGRESSION','RANDOM_FOREST','NAIVE_BAYES','SVM'))
);

--------------------------------------------------------------------------------
-- 2.6 T_TT_INTERACAO
-- Contatos comerciais (telefone, video ou presencial) entre vendedor e cliente.
-- Controla o ciclo de vida do agendamento: AGENDADA -> ATENDIDA | CANCELADA.
-- Regras:
--   - um mesmo cliente nao pode ter dois agendamentos com o mesmo vendedor no
--     mesmo instante (UK);
--   - interacao ATENDIDA obriga data de realizacao e duracao preenchidas (CK);
--   - a data de realizacao nunca e anterior a data de agendamento (CK).
--------------------------------------------------------------------------------
CREATE TABLE T_TT_INTERACAO (
    ID_INTERACAO    NUMBER(8)     GENERATED ALWAYS AS IDENTITY,
    ID_CLIENTE      NUMBER(6)     NOT NULL,
    ID_VENDEDOR     NUMBER(6)     NOT NULL,
    NR_PROTOCOLO    VARCHAR2(20)  NOT NULL,
    DS_CANAL        VARCHAR2(12)  NOT NULL,
    DT_AGENDAMENTO  DATE          NOT NULL,
    DT_REALIZACAO   DATE,
    QT_MINUTOS      NUMBER(4),
    ST_INTERACAO    VARCHAR2(10)  DEFAULT 'AGENDADA' NOT NULL,
    CONSTRAINT PK_TT_INTERACAO       PRIMARY KEY (ID_INTERACAO),
    CONSTRAINT FK_TT_INTER_CLIENTE   FOREIGN KEY (ID_CLIENTE)
                                     REFERENCES T_TT_CLIENTE (ID_CLIENTE),
    CONSTRAINT FK_TT_INTER_VENDEDOR  FOREIGN KEY (ID_VENDEDOR)
                                     REFERENCES T_TT_VENDEDOR (ID_VENDEDOR),
    CONSTRAINT UK_TT_INTER_PROTOCOLO UNIQUE (NR_PROTOCOLO),
    CONSTRAINT UK_TT_INTER_AGENDA    UNIQUE (ID_CLIENTE, ID_VENDEDOR, DT_AGENDAMENTO),
    CONSTRAINT CK_TT_INTER_CANAL     CHECK (DS_CANAL IN ('TELEFONE','VIDEO','PRESENCIAL')),
    CONSTRAINT CK_TT_INTER_STATUS    CHECK (ST_INTERACAO IN ('AGENDADA','ATENDIDA','CANCELADA')),
    CONSTRAINT CK_TT_INTER_MINUTOS   CHECK (QT_MINUTOS IS NULL OR QT_MINUTOS > 0),
    CONSTRAINT CK_TT_INTER_DTREAL    CHECK (DT_REALIZACAO IS NULL OR DT_REALIZACAO >= DT_AGENDAMENTO),
    CONSTRAINT CK_TT_INTER_ATENDIDA  CHECK ((ST_INTERACAO = 'ATENDIDA' AND DT_REALIZACAO IS NOT NULL AND QT_MINUTOS IS NOT NULL)
                                         OR (ST_INTERACAO <> 'ATENDIDA'))
);

--------------------------------------------------------------------------------
-- 2.7 T_TT_TRANSCRICAO
-- Texto transcrito de uma interacao atendida (relacionamento 1:1 com interacao,
-- garantido pela UNIQUE em ID_INTERACAO).
--------------------------------------------------------------------------------
CREATE TABLE T_TT_TRANSCRICAO (
    ID_TRANSCRICAO   NUMBER(8)     GENERATED ALWAYS AS IDENTITY,
    ID_INTERACAO     NUMBER(8)     NOT NULL,
    DS_ORIGEM        VARCHAR2(20)  NOT NULL,
    DS_IDIOMA        VARCHAR2(5)   DEFAULT 'pt-BR' NOT NULL,
    QT_PALAVRAS      NUMBER(6)     NOT NULL,
    VL_CONFIANCA_ASR NUMBER(5,4)   NOT NULL,
    DT_PROCESSAMENTO DATE          DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_TT_TRANSCRICAO      PRIMARY KEY (ID_TRANSCRICAO),
    CONSTRAINT FK_TT_TRANSC_INTER     FOREIGN KEY (ID_INTERACAO)
                                      REFERENCES T_TT_INTERACAO (ID_INTERACAO),
    CONSTRAINT UK_TT_TRANSC_INTER     UNIQUE (ID_INTERACAO),
    CONSTRAINT CK_TT_TRANSC_PALAVRAS  CHECK (QT_PALAVRAS > 0),
    CONSTRAINT CK_TT_TRANSC_CONF      CHECK (VL_CONFIANCA_ASR BETWEEN 0 AND 1),
    CONSTRAINT CK_TT_TRANSC_ORIGEM    CHECK (DS_ORIGEM IN ('AUDIO_CALL','VIDEO_MEET','UPLOAD_MANUAL'))
);

--------------------------------------------------------------------------------
-- 2.8 T_TT_TRECHO
-- Segmentacao da transcricao em falas. E a unidade minima classificada pelos
-- modelos de ML.
-- Regra: a sequencia do trecho e unica dentro de cada transcricao.
--------------------------------------------------------------------------------
CREATE TABLE T_TT_TRECHO (
    ID_TRECHO       NUMBER(10)     GENERATED ALWAYS AS IDENTITY,
    ID_TRANSCRICAO  NUMBER(8)      NOT NULL,
    NR_SEQUENCIA    NUMBER(4)      NOT NULL,
    DS_LOCUTOR      VARCHAR2(10)   NOT NULL,
    NR_INICIO_SEG   NUMBER(6)      NOT NULL,
    DS_TEXTO        VARCHAR2(1000) NOT NULL,
    CONSTRAINT PK_TT_TRECHO        PRIMARY KEY (ID_TRECHO),
    CONSTRAINT FK_TT_TRECHO_TRANSC FOREIGN KEY (ID_TRANSCRICAO)
                                   REFERENCES T_TT_TRANSCRICAO (ID_TRANSCRICAO)
                                   ON DELETE CASCADE,
    CONSTRAINT UK_TT_TRECHO_SEQ    UNIQUE (ID_TRANSCRICAO, NR_SEQUENCIA),
    CONSTRAINT CK_TT_TRECHO_LOCUT  CHECK (DS_LOCUTOR IN ('CLIENTE','VENDEDOR')),
    CONSTRAINT CK_TT_TRECHO_INICIO CHECK (NR_INICIO_SEG >= 0)
);

--------------------------------------------------------------------------------
-- 2.9 T_TT_CLASSIFICACAO
-- Resultado da inferencia: associa um trecho a um rotulo, informando qual
-- modelo produziu a predicao e com qual confianca.
-- Regra: um mesmo modelo nao classifica o mesmo trecho duas vezes na mesma
-- categoria (UK impede duplicidade de predicao).
--------------------------------------------------------------------------------
CREATE TABLE T_TT_CLASSIFICACAO (
    ID_CLASSIFICACAO  NUMBER(10)   GENERATED ALWAYS AS IDENTITY,
    ID_TRECHO         NUMBER(10)   NOT NULL,
    ID_CATEGORIA      NUMBER(4)    NOT NULL,
    ID_MODELO         NUMBER(4)    NOT NULL,
    VL_CONFIANCA      NUMBER(5,4)  NOT NULL,
    ST_REVISADO       CHAR(1)      DEFAULT 'N' NOT NULL,
    DT_CLASSIFICACAO  DATE         DEFAULT SYSDATE NOT NULL,
    CONSTRAINT PK_TT_CLASSIFICACAO    PRIMARY KEY (ID_CLASSIFICACAO),
    CONSTRAINT FK_TT_CLASSIF_TRECHO   FOREIGN KEY (ID_TRECHO)
                                      REFERENCES T_TT_TRECHO (ID_TRECHO)
                                      ON DELETE CASCADE,
    CONSTRAINT FK_TT_CLASSIF_CATEG    FOREIGN KEY (ID_CATEGORIA)
                                      REFERENCES T_TT_CATEGORIA (ID_CATEGORIA),
    CONSTRAINT FK_TT_CLASSIF_MODELO   FOREIGN KEY (ID_MODELO)
                                      REFERENCES T_TT_MODELO_ML (ID_MODELO),
    CONSTRAINT UK_TT_CLASSIF_PREDIC   UNIQUE (ID_TRECHO, ID_CATEGORIA, ID_MODELO),
    CONSTRAINT CK_TT_CLASSIF_CONF     CHECK (VL_CONFIANCA BETWEEN 0 AND 1),
    CONSTRAINT CK_TT_CLASSIF_REVIS    CHECK (ST_REVISADO IN ('S','N'))
);

--------------------------------------------------------------------------------
-- 2.10 T_TT_MENCAO_PRODUTO
-- Tabela associativa N:N entre trechos e produtos TOTVS: registra quais
-- produtos foram citados em cada fala e em que contexto.
-- Regra: um produto e registrado uma unica vez por trecho.
--------------------------------------------------------------------------------
CREATE TABLE T_TT_MENCAO_PRODUTO (
    ID_MENCAO       NUMBER(10)   GENERATED ALWAYS AS IDENTITY,
    ID_TRECHO       NUMBER(10)   NOT NULL,
    ID_PRODUTO      NUMBER(6)    NOT NULL,
    DS_CONTEXTO     VARCHAR2(12) NOT NULL,
    VL_RELEVANCIA   NUMBER(5,4)  NOT NULL,
    CONSTRAINT PK_TT_MENCAO        PRIMARY KEY (ID_MENCAO),
    CONSTRAINT FK_TT_MENCAO_TRECHO FOREIGN KEY (ID_TRECHO)
                                   REFERENCES T_TT_TRECHO (ID_TRECHO)
                                   ON DELETE CASCADE,
    CONSTRAINT FK_TT_MENCAO_PROD   FOREIGN KEY (ID_PRODUTO)
                                   REFERENCES T_TT_PRODUTO (ID_PRODUTO),
    CONSTRAINT UK_TT_MENCAO_TR_PR  UNIQUE (ID_TRECHO, ID_PRODUTO),
    CONSTRAINT CK_TT_MENCAO_CTX    CHECK (DS_CONTEXTO IN ('INTERESSE','RECLAMACAO','COMPARACAO','USO_ATUAL')),
    CONSTRAINT CK_TT_MENCAO_RELEV  CHECK (VL_RELEVANCIA BETWEEN 0 AND 1)
);

--------------------------------------------------------------------------------
-- 2.11 T_TT_OPORTUNIDADE
-- Oportunidade comercial (orcamento) aberta a partir de uma interacao, para um
-- produto especifico. Controla o ciclo: EM_ANALISE -> ENVIADO -> APROVADO |
-- RECUSADO.
-- Regras:
--   - nao existe mais de um orcamento aberto para o mesmo produto na mesma
--     interacao (UK);
--   - orcamento encerrado (APROVADO/RECUSADO) exige data de fechamento (CK);
--   - desconto entre 0% e 40% (CK).
--------------------------------------------------------------------------------
CREATE TABLE T_TT_OPORTUNIDADE (
    ID_OPORTUNIDADE  NUMBER(8)     GENERATED ALWAYS AS IDENTITY,
    ID_INTERACAO     NUMBER(8)     NOT NULL,
    ID_PRODUTO       NUMBER(6)     NOT NULL,
    QT_LICENCAS      NUMBER(5)     NOT NULL,
    VL_DESCONTO_PCT  NUMBER(4,2)   DEFAULT 0 NOT NULL,
    ST_ORCAMENTO     VARCHAR2(12)  DEFAULT 'EM_ANALISE' NOT NULL,
    DT_ABERTURA      DATE          DEFAULT SYSDATE NOT NULL,
    DT_FECHAMENTO    DATE,
    CONSTRAINT PK_TT_OPORTUNIDADE     PRIMARY KEY (ID_OPORTUNIDADE),
    CONSTRAINT FK_TT_OPORT_INTER      FOREIGN KEY (ID_INTERACAO)
                                      REFERENCES T_TT_INTERACAO (ID_INTERACAO),
    CONSTRAINT FK_TT_OPORT_PRODUTO    FOREIGN KEY (ID_PRODUTO)
                                      REFERENCES T_TT_PRODUTO (ID_PRODUTO),
    CONSTRAINT UK_TT_OPORT_INTER_PROD UNIQUE (ID_INTERACAO, ID_PRODUTO),
    CONSTRAINT CK_TT_OPORT_STATUS     CHECK (ST_ORCAMENTO IN ('EM_ANALISE','ENVIADO','APROVADO','RECUSADO')),
    CONSTRAINT CK_TT_OPORT_LICENCAS   CHECK (QT_LICENCAS > 0),
    CONSTRAINT CK_TT_OPORT_DESCONTO   CHECK (VL_DESCONTO_PCT BETWEEN 0 AND 40),
    CONSTRAINT CK_TT_OPORT_FECHAMENTO CHECK ((ST_ORCAMENTO IN ('APROVADO','RECUSADO') AND DT_FECHAMENTO IS NOT NULL)
                                          OR (ST_ORCAMENTO IN ('EM_ANALISE','ENVIADO') AND DT_FECHAMENTO IS NULL))
);


--------------------------------------------------------------------------------
-- SECAO 3 - SEQUENCE
-- As chaves primarias usam IDENTITY (autonumeracao nativa do Oracle 12c+).
-- A sequence abaixo atende a uma necessidade de negocio distinta: gerar o
-- numero de protocolo exibido ao cliente, que segue mascara propria.
--------------------------------------------------------------------------------
CREATE SEQUENCE SEQ_TT_PROTOCOLO
    START WITH 1001
    INCREMENT BY 1
    NOCACHE
    NOCYCLE;


--------------------------------------------------------------------------------
-- SECAO 4 - INDICES DE APOIO
-- Indices nao-unicos sobre colunas de FK e de filtro, para dar suporte as
-- consultas gerenciais (JOIN, WHERE e ORDER BY) previstas na Sprint 4.
-- Observacao: PK e UNIQUE ja criam indices automaticamente.
--------------------------------------------------------------------------------
CREATE INDEX IX_TT_INTER_CLIENTE  ON T_TT_INTERACAO     (ID_CLIENTE);
CREATE INDEX IX_TT_INTER_VENDEDOR ON T_TT_INTERACAO     (ID_VENDEDOR);
CREATE INDEX IX_TT_INTER_STATUS   ON T_TT_INTERACAO     (ST_INTERACAO);
CREATE INDEX IX_TT_TRECHO_TRANSC  ON T_TT_TRECHO        (ID_TRANSCRICAO);
CREATE INDEX IX_TT_CLASSIF_CATEG  ON T_TT_CLASSIFICACAO (ID_CATEGORIA);
CREATE INDEX IX_TT_CLASSIF_MODELO ON T_TT_CLASSIFICACAO (ID_MODELO);
CREATE INDEX IX_TT_MENCAO_PRODUTO ON T_TT_MENCAO_PRODUTO(ID_PRODUTO);
CREATE INDEX IX_TT_OPORT_STATUS   ON T_TT_OPORTUNIDADE  (ST_ORCAMENTO);


--------------------------------------------------------------------------------
-- SECAO 5 - DICIONARIO DE DADOS (COMMENT ON)
--------------------------------------------------------------------------------

-- ---------------------------- T_TT_CLIENTE -----------------------------------
COMMENT ON TABLE  T_TT_CLIENTE                IS 'Empresas clientes atendidas pela area comercial da TOTVS.';
COMMENT ON COLUMN T_TT_CLIENTE.ID_CLIENTE     IS 'Identificador unico do cliente (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_CLIENTE.NR_CNPJ        IS 'CNPJ do cliente com 14 digitos, sem mascara. Chave natural unica.';
COMMENT ON COLUMN T_TT_CLIENTE.NM_CLIENTE     IS 'Razao social ou nome fantasia do cliente.';
COMMENT ON COLUMN T_TT_CLIENTE.DS_SEGMENTO    IS 'Segmento de mercado de atuacao (Varejo, Industria, Servicos, etc.).';
COMMENT ON COLUMN T_TT_CLIENTE.DS_PORTE       IS 'Porte da empresa: PEQUENO, MEDIO ou GRANDE.';
COMMENT ON COLUMN T_TT_CLIENTE.SG_UF          IS 'Sigla da unidade federativa da sede do cliente.';
COMMENT ON COLUMN T_TT_CLIENTE.DS_EMAIL       IS 'E-mail do contato principal do cliente. Unico no sistema.';
COMMENT ON COLUMN T_TT_CLIENTE.DT_CADASTRO    IS 'Data de inclusao do cliente na base. Default SYSDATE.';

-- ---------------------------- T_TT_VENDEDOR ----------------------------------
COMMENT ON TABLE  T_TT_VENDEDOR                 IS 'Consultores comerciais responsaveis pelas interacoes com clientes.';
COMMENT ON COLUMN T_TT_VENDEDOR.ID_VENDEDOR     IS 'Identificador unico do vendedor (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_VENDEDOR.NR_MATRICULA    IS 'Matricula funcional do vendedor. Chave natural unica.';
COMMENT ON COLUMN T_TT_VENDEDOR.NM_VENDEDOR     IS 'Nome completo do consultor comercial.';
COMMENT ON COLUMN T_TT_VENDEDOR.DS_EMAIL        IS 'E-mail corporativo do vendedor. Unico no sistema.';
COMMENT ON COLUMN T_TT_VENDEDOR.DS_REGIONAL     IS 'Regional de atuacao: SUDESTE, SUL, NORDESTE, NORTE ou CENTRO-OESTE.';
COMMENT ON COLUMN T_TT_VENDEDOR.VL_META_MENSAL  IS 'Meta mensal de vendas em reais. Deve ser maior que zero.';
COMMENT ON COLUMN T_TT_VENDEDOR.DT_ADMISSAO     IS 'Data de admissao do vendedor na companhia.';

-- ---------------------------- T_TT_PRODUTO -----------------------------------
COMMENT ON TABLE  T_TT_PRODUTO                    IS 'Catalogo de produtos e solucoes TOTVS citados nas transcricoes.';
COMMENT ON COLUMN T_TT_PRODUTO.ID_PRODUTO         IS 'Identificador unico do produto (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_PRODUTO.NM_PRODUTO         IS 'Nome comercial do produto (Protheus, RM, Fluig, Datasul...). Unico.';
COMMENT ON COLUMN T_TT_PRODUTO.DS_LINHA           IS 'Linha/familia a que o produto pertence (ERP, RH, BPM, Analytics...).';
COMMENT ON COLUMN T_TT_PRODUTO.DS_PRODUTO         IS 'Descricao resumida da finalidade do produto.';
COMMENT ON COLUMN T_TT_PRODUTO.VL_LICENCA_MENSAL  IS 'Valor de referencia da licenca mensal por usuario, em reais.';
COMMENT ON COLUMN T_TT_PRODUTO.ST_ATIVO           IS 'Indica se o produto esta ativo no catalogo: S (sim) ou N (nao).';

-- ---------------------------- T_TT_CATEGORIA ---------------------------------
COMMENT ON TABLE  T_TT_CATEGORIA               IS 'Rotulos de classificacao usados pelos modelos de ML, agrupados por dimensao de analise.';
COMMENT ON COLUMN T_TT_CATEGORIA.ID_CATEGORIA  IS 'Identificador unico da categoria (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_CATEGORIA.DS_DIMENSAO   IS 'Dimensao analisada: SENTIMENTO, CHURN ou OPORTUNIDADE.';
COMMENT ON COLUMN T_TT_CATEGORIA.DS_ROTULO     IS 'Rotulo previsto pelo modelo dentro da dimensao (POSITIVO, RISCO, etc.).';
COMMENT ON COLUMN T_TT_CATEGORIA.DS_CRITERIO   IS 'Criterio de negocio que define a atribuicao do rotulo.';

-- ---------------------------- T_TT_MODELO_ML ---------------------------------
COMMENT ON TABLE  T_TT_MODELO_ML                 IS 'Versoes dos modelos de Machine Learning supervisionado usados na classificacao.';
COMMENT ON COLUMN T_TT_MODELO_ML.ID_MODELO       IS 'Identificador unico do modelo (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_MODELO_ML.NM_MODELO       IS 'Nome do modelo treinado.';
COMMENT ON COLUMN T_TT_MODELO_ML.NR_VERSAO       IS 'Versao do modelo. A dupla nome + versao e unica.';
COMMENT ON COLUMN T_TT_MODELO_ML.DS_ALGORITMO    IS 'Algoritmo utilizado: LOGISTIC_REGRESSION, RANDOM_FOREST, NAIVE_BAYES ou SVM.';
COMMENT ON COLUMN T_TT_MODELO_ML.VL_ACURACIA     IS 'Acuracia obtida na base de teste, entre 0 e 1.';
COMMENT ON COLUMN T_TT_MODELO_ML.VL_F1_SCORE     IS 'F1-score obtido na base de teste, entre 0 e 1.';
COMMENT ON COLUMN T_TT_MODELO_ML.DT_TREINAMENTO  IS 'Data em que a versao do modelo foi treinada.';

-- ---------------------------- T_TT_INTERACAO ---------------------------------
COMMENT ON TABLE  T_TT_INTERACAO                 IS 'Contatos comerciais entre vendedor e cliente, com controle do ciclo de vida do agendamento.';
COMMENT ON COLUMN T_TT_INTERACAO.ID_INTERACAO    IS 'Identificador unico da interacao (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_INTERACAO.ID_CLIENTE      IS 'FK para T_TT_CLIENTE: cliente participante da interacao.';
COMMENT ON COLUMN T_TT_INTERACAO.ID_VENDEDOR     IS 'FK para T_TT_VENDEDOR: consultor responsavel pela interacao.';
COMMENT ON COLUMN T_TT_INTERACAO.NR_PROTOCOLO    IS 'Numero de protocolo exibido ao cliente, gerado por SEQ_TT_PROTOCOLO. Unico.';
COMMENT ON COLUMN T_TT_INTERACAO.DS_CANAL        IS 'Canal do contato: TELEFONE, VIDEO ou PRESENCIAL.';
COMMENT ON COLUMN T_TT_INTERACAO.DT_AGENDAMENTO  IS 'Data e hora previstas para a interacao.';
COMMENT ON COLUMN T_TT_INTERACAO.DT_REALIZACAO   IS 'Data e hora em que a interacao ocorreu. Nula enquanto AGENDADA ou CANCELADA.';
COMMENT ON COLUMN T_TT_INTERACAO.QT_MINUTOS      IS 'Duracao da interacao em minutos. Obrigatoria quando ATENDIDA.';
COMMENT ON COLUMN T_TT_INTERACAO.ST_INTERACAO    IS 'Status do agendamento: AGENDADA, ATENDIDA ou CANCELADA. Default AGENDADA.';

-- ---------------------------- T_TT_TRANSCRICAO -------------------------------
COMMENT ON TABLE  T_TT_TRANSCRICAO                  IS 'Transcricao textual de uma interacao atendida. Relacionamento 1:1 com a interacao.';
COMMENT ON COLUMN T_TT_TRANSCRICAO.ID_TRANSCRICAO   IS 'Identificador unico da transcricao (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_TRANSCRICAO.ID_INTERACAO     IS 'FK para T_TT_INTERACAO. UNIQUE para garantir a cardinalidade 1:1.';
COMMENT ON COLUMN T_TT_TRANSCRICAO.DS_ORIGEM        IS 'Origem do audio/texto: AUDIO_CALL, VIDEO_MEET ou UPLOAD_MANUAL.';
COMMENT ON COLUMN T_TT_TRANSCRICAO.DS_IDIOMA        IS 'Idioma detectado na transcricao. Default pt-BR.';
COMMENT ON COLUMN T_TT_TRANSCRICAO.QT_PALAVRAS      IS 'Total de palavras transcritas. Deve ser maior que zero.';
COMMENT ON COLUMN T_TT_TRANSCRICAO.VL_CONFIANCA_ASR IS 'Confianca media do reconhecimento automatico de fala, entre 0 e 1.';
COMMENT ON COLUMN T_TT_TRANSCRICAO.DT_PROCESSAMENTO IS 'Data em que a transcricao foi processada pelo pipeline.';

-- ---------------------------- T_TT_TRECHO ------------------------------------
COMMENT ON TABLE  T_TT_TRECHO                 IS 'Falas individuais extraidas da transcricao. Unidade minima classificada pelos modelos.';
COMMENT ON COLUMN T_TT_TRECHO.ID_TRECHO       IS 'Identificador unico do trecho (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_TRECHO.ID_TRANSCRICAO  IS 'FK para T_TT_TRANSCRICAO. Exclusao em cascata com a transcricao.';
COMMENT ON COLUMN T_TT_TRECHO.NR_SEQUENCIA    IS 'Ordem da fala dentro da transcricao. Unica por transcricao.';
COMMENT ON COLUMN T_TT_TRECHO.DS_LOCUTOR      IS 'Quem falou o trecho: CLIENTE ou VENDEDOR.';
COMMENT ON COLUMN T_TT_TRECHO.NR_INICIO_SEG   IS 'Marcacao de tempo do inicio da fala, em segundos a partir do inicio do audio.';
COMMENT ON COLUMN T_TT_TRECHO.DS_TEXTO        IS 'Conteudo textual da fala transcrita.';

-- ---------------------------- T_TT_CLASSIFICACAO -----------------------------
COMMENT ON TABLE  T_TT_CLASSIFICACAO                  IS 'Predicoes geradas pelos modelos de ML para cada trecho de transcricao.';
COMMENT ON COLUMN T_TT_CLASSIFICACAO.ID_CLASSIFICACAO IS 'Identificador unico da classificacao (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_CLASSIFICACAO.ID_TRECHO        IS 'FK para T_TT_TRECHO: trecho que foi classificado.';
COMMENT ON COLUMN T_TT_CLASSIFICACAO.ID_CATEGORIA     IS 'FK para T_TT_CATEGORIA: rotulo atribuido pelo modelo.';
COMMENT ON COLUMN T_TT_CLASSIFICACAO.ID_MODELO        IS 'FK para T_TT_MODELO_ML: versao do modelo que gerou a predicao.';
COMMENT ON COLUMN T_TT_CLASSIFICACAO.VL_CONFIANCA     IS 'Probabilidade associada a predicao, entre 0 e 1.';
COMMENT ON COLUMN T_TT_CLASSIFICACAO.ST_REVISADO      IS 'Indica revisao humana da predicao: S (sim) ou N (nao). Default N.';
COMMENT ON COLUMN T_TT_CLASSIFICACAO.DT_CLASSIFICACAO IS 'Data em que a predicao foi registrada.';

-- ---------------------------- T_TT_MENCAO_PRODUTO ----------------------------
COMMENT ON TABLE  T_TT_MENCAO_PRODUTO                IS 'Tabela associativa N:N entre trechos e produtos TOTVS citados nas falas.';
COMMENT ON COLUMN T_TT_MENCAO_PRODUTO.ID_MENCAO      IS 'Identificador unico da mencao (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_MENCAO_PRODUTO.ID_TRECHO      IS 'FK para T_TT_TRECHO: fala em que o produto foi citado.';
COMMENT ON COLUMN T_TT_MENCAO_PRODUTO.ID_PRODUTO     IS 'FK para T_TT_PRODUTO: produto identificado na fala.';
COMMENT ON COLUMN T_TT_MENCAO_PRODUTO.DS_CONTEXTO    IS 'Contexto da citacao: INTERESSE, RECLAMACAO, COMPARACAO ou USO_ATUAL.';
COMMENT ON COLUMN T_TT_MENCAO_PRODUTO.VL_RELEVANCIA  IS 'Score de relevancia da mencao no trecho, entre 0 e 1.';

-- ---------------------------- T_TT_OPORTUNIDADE ------------------------------
COMMENT ON TABLE  T_TT_OPORTUNIDADE                 IS 'Oportunidades comerciais (orcamentos) geradas a partir das interacoes.';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.ID_OPORTUNIDADE IS 'Identificador unico da oportunidade (PK, autonumerado por IDENTITY).';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.ID_INTERACAO    IS 'FK para T_TT_INTERACAO: interacao que originou o orcamento.';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.ID_PRODUTO      IS 'FK para T_TT_PRODUTO: produto orcado.';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.QT_LICENCAS     IS 'Quantidade de licencas negociadas. Deve ser maior que zero.';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.VL_DESCONTO_PCT IS 'Percentual de desconto concedido, limitado a 40 por cento.';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.ST_ORCAMENTO    IS 'Status do orcamento: EM_ANALISE, ENVIADO, APROVADO ou RECUSADO.';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.DT_ABERTURA     IS 'Data de abertura do orcamento. Default SYSDATE.';
COMMENT ON COLUMN T_TT_OPORTUNIDADE.DT_FECHAMENTO   IS 'Data de encerramento. Obrigatoria quando APROVADO ou RECUSADO.';

COMMIT;

--------------------------------------------------------------------------------
-- FIM DO SCRIPT DDL - SPRINT 3
--------------------------------------------------------------------------------


-- ============================================================================
-- PARTE 2 - DML (SPRINT 3) - CARGA E MANUTENCAO DOS DADOS
-- ============================================================================

--------------------------------------------------------------------------------
-- CHALLENGE 2026 - TOTVS | ENGENHARIA DE SOFTWARE - 2o ANO
-- DISCIPLINA......: DATABASE DESIGN
-- SPRINT..........: 3 (Modulo DML - Populacao e Manutencao dos Dados)
-- SGBD............: Oracle Database 19c / 21c
-- EQUIPE..........: INNOVATECH
-- SOLUCAO.........: RADAR COMERCIAL
-- INTEGRANTES.....: Gustavo Garcia Silva ............ RM 562078
--                   Joao Marcelo Diniz Vespa ........ RM 564038
--                   Joao Vitor Reis Silva ........... RM 563115
--                   Lucas Flekner Branquinho ........ RM 562262
--                   Nicolas Santana Gara ............ RM 561461
--                   Thiago Luza ..................... RM 562219
--------------------------------------------------------------------------------
-- PRE-REQUISITO
-- Executar antes o arquivo SCRIPT_DDL_SPRINT3.sql, responsavel pela criacao
-- das 11 tabelas, da sequence e dos demais objetos utilizados aqui.
--
-- ORGANIZACAO DO SCRIPT
--   SECAO 1 - INSERT nas tabelas independentes (sem chave estrangeira)
--   SECAO 2 - INSERT nas tabelas dependentes (respeitando a ordem das FKs)
--   SECAO 3 - UPDATE: evolucao do status de agendamento e de orcamento
--   SECAO 4 - DELETE: expurgo de registros obsoletos
--   SECAO 5 - Bloco de conferencia (contagem de registros por tabela)
--
-- OBSERVACAO SOBRE OS IDENTIFICADORES
-- Todas as chaves primarias sao GENERATED ALWAYS AS IDENTITY, portanto NAO sao
-- informadas nos comandos INSERT. Como o script e executado sobre uma base
-- recem-criada pelo DDL, a numeracao gerada e sequencial a partir de 1 e segue
-- exatamente a ordem dos INSERTs abaixo - por isso as chaves estrangeiras podem
-- referenciar os identificadores de forma deterministica.
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- SECAO 1 - TABELAS INDEPENDENTES
--------------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 1.1 T_TT_CLIENTE - 8 empresas clientes de segmentos e portes distintos
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('12345678000190', 'Supermercados Bom Preco Ltda',   'Varejo',            'GRANDE',  'SP', 'ti@bompreco.com.br',        TO_DATE('12/01/2023','DD/MM/YYYY'));
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('23456789000181', 'Metalurgica Ferro Forte S.A.',   'Industria',         'MEDIO',   'MG', 'contato@ferroforte.com.br', TO_DATE('03/05/2023','DD/MM/YYYY'));
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('34567890000172', 'Transportadora Rota Sul Ltda',   'Logistica',         'MEDIO',   'RS', 'sistemas@rotasul.com.br',   TO_DATE('22/08/2023','DD/MM/YYYY'));
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('45678901000163', 'Clinica Vida Saudavel ME',       'Saude',             'PEQUENO', 'SP', 'adm@vidasaudavel.com.br',   TO_DATE('14/11/2023','DD/MM/YYYY'));
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('56789012000154', 'Construtora Alicerce S.A.',      'Construcao Civil',  'GRANDE',  'RJ', 'ti@alicerce.com.br',        TO_DATE('09/02/2024','DD/MM/YYYY'));
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('67890123000145', 'Agro Campo Verde Ltda',          'Agronegocio',       'MEDIO',   'GO', 'gestao@campoverde.com.br',  TO_DATE('27/06/2024','DD/MM/YYYY'));
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('78901234000136', 'Rede Educa Mais Ltda',           'Educacao',          'MEDIO',   'PR', 'diretoria@educamais.com.br',TO_DATE('15/10/2024','DD/MM/YYYY'));
INSERT INTO T_TT_CLIENTE (NR_CNPJ, NM_CLIENTE, DS_SEGMENTO, DS_PORTE, SG_UF, DS_EMAIL, DT_CADASTRO)
VALUES ('89012345000127', 'Distribuidora Norte Farma S.A.', 'Distribuicao',      'GRANDE',  'AM', 'compras@nortefarma.com.br', TO_DATE('05/03/2025','DD/MM/YYYY'));

-- ---------------------------------------------------------------------------
-- 1.2 T_TT_VENDEDOR - 6 consultores comerciais, um por regional de atuacao
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_VENDEDOR (NR_MATRICULA, NM_VENDEDOR, DS_EMAIL, DS_REGIONAL, VL_META_MENSAL, DT_ADMISSAO)
VALUES ('V0001', 'Ana Paula Moreira',  'ana.moreira@totvs.com.br',     'SUDESTE',      250000.00, TO_DATE('11/03/2019','DD/MM/YYYY'));
INSERT INTO T_TT_VENDEDOR (NR_MATRICULA, NM_VENDEDOR, DS_EMAIL, DS_REGIONAL, VL_META_MENSAL, DT_ADMISSAO)
VALUES ('V0002', 'Bruno Tanaka',       'bruno.tanaka@totvs.com.br',    'SUDESTE',      280000.00, TO_DATE('01/07/2020','DD/MM/YYYY'));
INSERT INTO T_TT_VENDEDOR (NR_MATRICULA, NM_VENDEDOR, DS_EMAIL, DS_REGIONAL, VL_META_MENSAL, DT_ADMISSAO)
VALUES ('V0003', 'Carla Nogueira',     'carla.nogueira@totvs.com.br',  'SUL',          210000.00, TO_DATE('15/02/2021','DD/MM/YYYY'));
INSERT INTO T_TT_VENDEDOR (NR_MATRICULA, NM_VENDEDOR, DS_EMAIL, DS_REGIONAL, VL_META_MENSAL, DT_ADMISSAO)
VALUES ('V0004', 'Diego Ferreira',     'diego.ferreira@totvs.com.br',  'NORDESTE',     195000.00, TO_DATE('03/09/2018','DD/MM/YYYY'));
INSERT INTO T_TT_VENDEDOR (NR_MATRICULA, NM_VENDEDOR, DS_EMAIL, DS_REGIONAL, VL_META_MENSAL, DT_ADMISSAO)
VALUES ('V0005', 'Elaine Rocha',       'elaine.rocha@totvs.com.br',    'CENTRO-OESTE', 180000.00, TO_DATE('10/01/2022','DD/MM/YYYY'));
INSERT INTO T_TT_VENDEDOR (NR_MATRICULA, NM_VENDEDOR, DS_EMAIL, DS_REGIONAL, VL_META_MENSAL, DT_ADMISSAO)
VALUES ('V0006', 'Felipe Andrade',     'felipe.andrade@totvs.com.br',  'NORTE',        170000.00, TO_DATE('22/05/2023','DD/MM/YYYY'));

-- ---------------------------------------------------------------------------
-- 1.3 T_TT_PRODUTO - 8 produtos do portfolio TOTVS (7 ativos + 1 descontinuado)
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('Protheus',        'ERP',       'ERP para gestao integrada de backoffice, suprimentos e financeiro.',      480.00, 'S');
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('Datasul',         'ERP',       'ERP voltado a industria e a manufatura de alta complexidade.',            890.00, 'S');
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('RM',              'ERP',       'Gestao de RH, educacao, saude e servicos.',                               520.00, 'S');
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('Fluig',           'BPM',       'Plataforma de processos, ECM e portal colaborativo.',                     260.00, 'S');
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('TOTVS Analytics', 'ANALYTICS', 'Painel de indicadores e analise de dados corporativos.',                  340.00, 'S');
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('TOTVS RH',        'RH',        'Folha de pagamento, ponto eletronico e recrutamento e selecao.',          410.00, 'S');
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('TOTVS Techfin',   'FINTECH',   'Servicos financeiros integrados ao ERP, como antecipacao e credito.',     300.00, 'S');
INSERT INTO T_TT_PRODUTO (NM_PRODUTO, DS_LINHA, DS_PRODUTO, VL_LICENCA_MENSAL, ST_ATIVO)
VALUES ('TOTVS WMS Legado','LOGISTICA', 'Gestao de armazem em versao descontinuada, mantida apenas para historico.',  0.00, 'N');

-- ---------------------------------------------------------------------------
-- 1.4 T_TT_CATEGORIA - 7 rotulos distribuidos nas 3 dimensoes de analise
-- JUSTIFICATIVA DA EXCECAO AO MINIMO DE 5 A 10 REGISTROS POR DIMENSAO:
-- o dominio de cada dimensao e fechado e definido pelo problema de negocio
-- (SENTIMENTO possui 3 classes, CHURN 2 e OPORTUNIDADE 2), portanto nao ha
-- como gerar mais ocorrencias sem criar rotulos artificiais. A tabela como um
-- todo respeita o minimo exigido, com 7 registros.
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_CATEGORIA (DS_DIMENSAO, DS_ROTULO, DS_CRITERIO)
VALUES ('SENTIMENTO',   'POSITIVO',         'Fala demonstra satisfacao, elogio ou concordancia com a proposta.');
INSERT INTO T_TT_CATEGORIA (DS_DIMENSAO, DS_ROTULO, DS_CRITERIO)
VALUES ('SENTIMENTO',   'NEUTRO',           'Fala informativa, sem carga emocional identificavel.');
INSERT INTO T_TT_CATEGORIA (DS_DIMENSAO, DS_ROTULO, DS_CRITERIO)
VALUES ('SENTIMENTO',   'NEGATIVO',         'Fala demonstra insatisfacao, reclamacao ou objecao.');
INSERT INTO T_TT_CATEGORIA (DS_DIMENSAO, DS_ROTULO, DS_CRITERIO)
VALUES ('CHURN',        'RISCO',            'Indicio de cancelamento, reducao de contrato ou comparacao com concorrente.');
INSERT INTO T_TT_CATEGORIA (DS_DIMENSAO, DS_ROTULO, DS_CRITERIO)
VALUES ('CHURN',        'NEUTRO',           'Nao ha sinal de risco de perda do cliente na fala analisada.');
INSERT INTO T_TT_CATEGORIA (DS_DIMENSAO, DS_ROTULO, DS_CRITERIO)
VALUES ('OPORTUNIDADE', 'OPORTUNIDADE',     'Cliente sinaliza interesse de compra, expansao ou pedido de orcamento.');
INSERT INTO T_TT_CATEGORIA (DS_DIMENSAO, DS_ROTULO, DS_CRITERIO)
VALUES ('OPORTUNIDADE', 'NAO_OPORTUNIDADE', 'Fala sem intencao comercial identificavel no momento.');

-- ---------------------------------------------------------------------------
-- 1.5 T_TT_MODELO_ML - 5 versoes de modelos treinados na disciplina de
-- Data Science, incluindo versoes sucessivas do mesmo classificador
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_MODELO_ML (NM_MODELO, NR_VERSAO, DS_ALGORITMO, VL_ACURACIA, VL_F1_SCORE, DT_TREINAMENTO)
VALUES ('CLF_SENTIMENTO',   '1.0', 'NAIVE_BAYES',         0.8120, 0.7980, TO_DATE('05/08/2026','DD/MM/YYYY'));
INSERT INTO T_TT_MODELO_ML (NM_MODELO, NR_VERSAO, DS_ALGORITMO, VL_ACURACIA, VL_F1_SCORE, DT_TREINAMENTO)
VALUES ('CLF_SENTIMENTO',   '2.0', 'LOGISTIC_REGRESSION', 0.8740, 0.8690, TO_DATE('26/08/2026','DD/MM/YYYY'));
INSERT INTO T_TT_MODELO_ML (NM_MODELO, NR_VERSAO, DS_ALGORITMO, VL_ACURACIA, VL_F1_SCORE, DT_TREINAMENTO)
VALUES ('CLF_CHURN',        '1.0', 'RANDOM_FOREST',       0.8910, 0.8520, TO_DATE('28/08/2026','DD/MM/YYYY'));
INSERT INTO T_TT_MODELO_ML (NM_MODELO, NR_VERSAO, DS_ALGORITMO, VL_ACURACIA, VL_F1_SCORE, DT_TREINAMENTO)
VALUES ('CLF_OPORTUNIDADE', '1.0', 'LOGISTIC_REGRESSION', 0.8460, 0.8310, TO_DATE('01/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_MODELO_ML (NM_MODELO, NR_VERSAO, DS_ALGORITMO, VL_ACURACIA, VL_F1_SCORE, DT_TREINAMENTO)
VALUES ('CLF_OPORTUNIDADE', '1.1', 'RANDOM_FOREST',       0.8830, 0.8710, TO_DATE('05/09/2026','DD/MM/YYYY'));

COMMIT;


--------------------------------------------------------------------------------
-- SECAO 2 - TABELAS DEPENDENTES (ORDEM DE CARGA DITADA PELAS CHAVES ESTRANGEIRAS)
--------------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 2.1 T_TT_INTERACAO - 10 contatos comerciais
-- O numero de protocolo e gerado pela sequence SEQ_TT_PROTOCOLO, formatado com
-- LPAD para manter a mascara de negocio PRT-2026-99999.
-- Situacao inicial: 6 ATENDIDAS e 4 AGENDADAS (evoluidas na Secao 3).
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (1, 1, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'VIDEO',
        TO_DATE('02/09/2026 09:00','DD/MM/YYYY HH24:MI'), TO_DATE('02/09/2026 09:04','DD/MM/YYYY HH24:MI'), 42, 'ATENDIDA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (2, 1, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'TELEFONE',
        TO_DATE('02/09/2026 14:30','DD/MM/YYYY HH24:MI'), TO_DATE('02/09/2026 14:35','DD/MM/YYYY HH24:MI'), 28, 'ATENDIDA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (3, 3, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'VIDEO',
        TO_DATE('03/09/2026 10:00','DD/MM/YYYY HH24:MI'), TO_DATE('03/09/2026 10:02','DD/MM/YYYY HH24:MI'), 55, 'ATENDIDA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (4, 2, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'TELEFONE',
        TO_DATE('03/09/2026 16:00','DD/MM/YYYY HH24:MI'), TO_DATE('03/09/2026 16:02','DD/MM/YYYY HH24:MI'), 19, 'ATENDIDA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (5, 2, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'PRESENCIAL',
        TO_DATE('04/09/2026 09:30','DD/MM/YYYY HH24:MI'), TO_DATE('04/09/2026 09:45','DD/MM/YYYY HH24:MI'), 75, 'ATENDIDA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (6, 5, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'VIDEO',
        TO_DATE('04/09/2026 15:00','DD/MM/YYYY HH24:MI'), TO_DATE('04/09/2026 15:03','DD/MM/YYYY HH24:MI'), 38, 'ATENDIDA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (7, 3, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'TELEFONE',
        TO_DATE('05/09/2026 11:00','DD/MM/YYYY HH24:MI'), NULL, NULL, 'AGENDADA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (8, 4, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'VIDEO',
        TO_DATE('08/09/2026 09:00','DD/MM/YYYY HH24:MI'), NULL, NULL, 'AGENDADA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (1, 2, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'VIDEO',
        TO_DATE('09/09/2026 14:00','DD/MM/YYYY HH24:MI'), NULL, NULL, 'AGENDADA');
INSERT INTO T_TT_INTERACAO (ID_CLIENTE, ID_VENDEDOR, NR_PROTOCOLO, DS_CANAL, DT_AGENDAMENTO, DT_REALIZACAO, QT_MINUTOS, ST_INTERACAO)
VALUES (5, 6, 'PRT-2026-' || LPAD(SEQ_TT_PROTOCOLO.NEXTVAL, 5, '0'), 'TELEFONE',
        TO_DATE('10/09/2026 10:30','DD/MM/YYYY HH24:MI'), NULL, NULL, 'AGENDADA');

-- ---------------------------------------------------------------------------
-- 2.2 T_TT_TRANSCRICAO - 6 transcricoes, uma para cada interacao ATENDIDA
-- Relacionamento 1:1 garantido pela constraint UK_TT_TRANSC_INTER.
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_TRANSCRICAO (ID_INTERACAO, DS_ORIGEM, DS_IDIOMA, QT_PALAVRAS, VL_CONFIANCA_ASR, DT_PROCESSAMENTO)
VALUES (1, 'VIDEO_MEET',    'pt-BR',  780, 0.9420, TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_TRANSCRICAO (ID_INTERACAO, DS_ORIGEM, DS_IDIOMA, QT_PALAVRAS, VL_CONFIANCA_ASR, DT_PROCESSAMENTO)
VALUES (2, 'AUDIO_CALL',    'pt-BR',  510, 0.9130, TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_TRANSCRICAO (ID_INTERACAO, DS_ORIGEM, DS_IDIOMA, QT_PALAVRAS, VL_CONFIANCA_ASR, DT_PROCESSAMENTO)
VALUES (3, 'VIDEO_MEET',    'pt-BR', 1020, 0.9560, TO_DATE('03/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_TRANSCRICAO (ID_INTERACAO, DS_ORIGEM, DS_IDIOMA, QT_PALAVRAS, VL_CONFIANCA_ASR, DT_PROCESSAMENTO)
VALUES (4, 'AUDIO_CALL',    'pt-BR',  340, 0.8870, TO_DATE('03/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_TRANSCRICAO (ID_INTERACAO, DS_ORIGEM, DS_IDIOMA, QT_PALAVRAS, VL_CONFIANCA_ASR, DT_PROCESSAMENTO)
VALUES (5, 'UPLOAD_MANUAL', 'pt-BR', 1380, 0.9780, TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_TRANSCRICAO (ID_INTERACAO, DS_ORIGEM, DS_IDIOMA, QT_PALAVRAS, VL_CONFIANCA_ASR, DT_PROCESSAMENTO)
VALUES (6, 'VIDEO_MEET',    'pt-BR',  690, 0.9310, TO_DATE('04/09/2026','DD/MM/YYYY'));

-- ---------------------------------------------------------------------------
-- 2.3 T_TT_TRECHO - 19 falas distribuidas entre as 6 transcricoes
-- ---------------------------------------------------------------------------
-- Transcricao 1 - Supermercados Bom Preco (ID_TRECHO 1 a 3)
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (1, 1, 'CLIENTE',   12, 'A gente esta com dificuldade para fechar o inventario mensal no Protheus, o processo trava sempre no ultimo dia do mes.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (1, 2, 'VENDEDOR',  48, 'Entendo o cenario. Podemos avaliar a revisao do parametro de fechamento e incluir o TOTVS Analytics para acompanhar os indicadores em tempo real.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (1, 3, 'CLIENTE',   95, 'Se isso resolver o inventario, temos interesse em contratar ainda neste trimestre.');
-- Transcricao 2 - Metalurgica Ferro Forte (ID_TRECHO 4 a 6)
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (2, 1, 'CLIENTE',    8, 'Abrimos tres chamados sobre o Datasul no ultimo mes e nenhum deles foi resolvido ate agora.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (2, 2, 'CLIENTE',   63, 'Para ser direto, ja estamos avaliando propostas de outros fornecedores para o proximo ciclo de contrato.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (2, 3, 'VENDEDOR', 110, 'Vou escalar o caso para o time de suporte dedicado e retorno com um plano de acao ainda nesta semana.');
-- Transcricao 3 - Transportadora Rota Sul (ID_TRECHO 7 a 10)
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (3, 1, 'VENDEDOR',  15, 'Hoje voces utilizam o RM apenas para folha de pagamento, correto?');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (3, 2, 'CLIENTE',   40, 'Exatamente. E queremos expandir o RM para ponto eletronico e recrutamento ainda este ano.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (3, 3, 'CLIENTE',  130, 'O Fluig tambem chamou nossa atencao para organizar as aprovacoes internas da operacao.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (3, 4, 'VENDEDOR', 205, 'Otimo, preparo um orcamento contemplando RM e Fluig para cinquenta usuarios.');
-- Transcricao 4 - Clinica Vida Saudavel (ID_TRECHO 11 e 12)
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (4, 1, 'CLIENTE',   10, 'O sistema vem atendendo bem a clinica, nao temos reclamacoes no momento.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (4, 2, 'VENDEDOR',  35, 'Perfeito, deixo registrado e retomo o contato no proximo trimestre.');
-- Transcricao 5 - Construtora Alicerce (ID_TRECHO 13 a 16)
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (5, 1, 'CLIENTE',   20, 'O Protheus ja roda em duas obras, mas o custo da licenca pesou bastante no ultimo reajuste.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (5, 2, 'CLIENTE',   88, 'Se o desconto nao for revisto, vamos reduzir o numero de usuarios na proxima renovacao.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (5, 3, 'VENDEDOR', 150, 'Consigo estruturar uma proposta com condicao especial e incluir o TOTVS Analytics sem custo adicional no primeiro ano.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (5, 4, 'CLIENTE',  240, 'Assim fica bem mais interessante, pode enviar o orcamento para analise.');
-- Transcricao 6 - Agro Campo Verde (ID_TRECHO 17 a 19)
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (6, 1, 'CLIENTE',   14, 'Estamos crescendo e o controle de safra em planilhas nao se sustenta mais.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (6, 2, 'VENDEDOR',  52, 'O Protheus atende esse controle e integra com o TOTVS Techfin para a antecipacao do credito rural.');
INSERT INTO T_TT_TRECHO (ID_TRANSCRICAO, NR_SEQUENCIA, DS_LOCUTOR, NR_INICIO_SEG, DS_TEXTO)
VALUES (6, 3, 'CLIENTE',  120, 'Gostei da proposta, quero receber uma simulacao de valores.');

-- ---------------------------------------------------------------------------
-- 2.4 T_TT_CLASSIFICACAO - 24 predicoes geradas pelos modelos supervisionados
-- Observe que o mesmo trecho pode ser classificado na mesma categoria por
-- modelos diferentes (versoes sucessivas), o que e permitido pela constraint
-- UK_TT_CLASSIF_PREDIC (ID_TRECHO + ID_CATEGORIA + ID_MODELO).
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 1, 3, 2, 0.8410, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 1, 5, 3, 0.6120, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 2, 2, 2, 0.7730, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 3, 1, 2, 0.9120, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 3, 6, 5, 0.9340, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 3, 6, 4, 0.8810, 'N', TO_DATE('01/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 4, 3, 2, 0.9050, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 4, 4, 3, 0.8720, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 5, 3, 2, 0.9330, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 5, 4, 3, 0.9410, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 5, 7, 5, 0.7690, 'N', TO_DATE('02/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 8, 6, 5, 0.8950, 'N', TO_DATE('03/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 9, 6, 5, 0.8620, 'N', TO_DATE('03/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES ( 9, 1, 2, 0.7480, 'N', TO_DATE('03/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (11, 2, 2, 0.8130, 'N', TO_DATE('03/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (11, 5, 3, 0.7950, 'N', TO_DATE('03/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (13, 3, 1, 0.6890, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (13, 3, 2, 0.8270, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (14, 4, 3, 0.9180, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (16, 1, 2, 0.8840, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (16, 6, 5, 0.9070, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (17, 2, 2, 0.6640, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (19, 1, 2, 0.8390, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_CLASSIFICACAO (ID_TRECHO, ID_CATEGORIA, ID_MODELO, VL_CONFIANCA, ST_REVISADO, DT_CLASSIFICACAO)
VALUES (19, 6, 5, 0.9210, 'N', TO_DATE('04/09/2026','DD/MM/YYYY'));

-- ---------------------------------------------------------------------------
-- 2.5 T_TT_MENCAO_PRODUTO - 11 citacoes de produtos TOTVS nas falas
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES ( 1, 1, 'USO_ATUAL',  0.9200);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES ( 2, 5, 'INTERESSE',  0.8100);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES ( 4, 2, 'RECLAMACAO', 0.9500);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES ( 5, 2, 'COMPARACAO', 0.7200);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES ( 7, 3, 'USO_ATUAL',  0.8800);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES ( 8, 3, 'INTERESSE',  0.8400);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES ( 9, 4, 'INTERESSE',  0.9100);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES (13, 1, 'USO_ATUAL',  0.8900);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES (15, 5, 'INTERESSE',  0.8600);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES (18, 1, 'INTERESSE',  0.8700);
INSERT INTO T_TT_MENCAO_PRODUTO (ID_TRECHO, ID_PRODUTO, DS_CONTEXTO, VL_RELEVANCIA)
VALUES (18, 7, 'INTERESSE',  0.7400);

-- ---------------------------------------------------------------------------
-- 2.6 T_TT_OPORTUNIDADE - 9 orcamentos derivados das interacoes atendidas
-- ---------------------------------------------------------------------------
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (1, 5, 30, 10.00, 'EM_ANALISE', TO_DATE('02/09/2026','DD/MM/YYYY'), NULL);
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (1, 1, 15,  5.00, 'ENVIADO',    TO_DATE('02/09/2026','DD/MM/YYYY'), NULL);
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (2, 2, 60,  0.00, 'EM_ANALISE', TO_DATE('02/09/2026','DD/MM/YYYY'), NULL);
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (3, 3, 50, 12.00, 'ENVIADO',    TO_DATE('03/09/2026','DD/MM/YYYY'), NULL);
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (3, 4, 50, 12.00, 'EM_ANALISE', TO_DATE('03/09/2026','DD/MM/YYYY'), NULL);
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (5, 1, 40, 20.00, 'ENVIADO',    TO_DATE('04/09/2026','DD/MM/YYYY'), NULL);
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (5, 5, 40, 35.00, 'APROVADO',   TO_DATE('04/09/2026','DD/MM/YYYY'), TO_DATE('09/09/2026','DD/MM/YYYY'));
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (6, 1, 25,  8.00, 'EM_ANALISE', TO_DATE('04/09/2026','DD/MM/YYYY'), NULL);
INSERT INTO T_TT_OPORTUNIDADE (ID_INTERACAO, ID_PRODUTO, QT_LICENCAS, VL_DESCONTO_PCT, ST_ORCAMENTO, DT_ABERTURA, DT_FECHAMENTO)
VALUES (6, 7, 25,  8.00, 'RECUSADO',   TO_DATE('04/09/2026','DD/MM/YYYY'), TO_DATE('08/09/2026','DD/MM/YYYY'));

COMMIT;


--------------------------------------------------------------------------------
-- SECAO 3 - UPDATE: EVOLUCAO DOS PROCESSOS DE NEGOCIO
--------------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 3.1 CICLO DE VIDA DO AGENDAMENTO: "AGENDADA" -> "ATENDIDA"
-- A interacao PRT-2026-01008 (Distribuidora Norte Farma) foi realizada. Alem do
-- status, as colunas DT_REALIZACAO e QT_MINUTOS passam a ser obrigatorias por
-- forca da constraint CK_TT_INTER_ATENDIDA - por isso sao atualizadas juntas.
-- ---------------------------------------------------------------------------
UPDATE T_TT_INTERACAO
   SET ST_INTERACAO  = 'ATENDIDA',
       DT_REALIZACAO = TO_DATE('08/09/2026 09:05','DD/MM/YYYY HH24:MI'),
       QT_MINUTOS    = 33
 WHERE ID_INTERACAO  = 8
   AND ST_INTERACAO  = 'AGENDADA';

-- ---------------------------------------------------------------------------
-- 3.2 CICLO DE VIDA DO AGENDAMENTO: "AGENDADA" -> "CANCELADA"
-- O cliente Rede Educa Mais desmarcou o contato. As colunas de realizacao
-- permanecem nulas, coerentes com um atendimento que nunca ocorreu.
-- ---------------------------------------------------------------------------
UPDATE T_TT_INTERACAO
   SET ST_INTERACAO  = 'CANCELADA',
       DT_REALIZACAO = NULL,
       QT_MINUTOS    = NULL
 WHERE ID_INTERACAO  = 7
   AND ST_INTERACAO  = 'AGENDADA';

-- ---------------------------------------------------------------------------
-- 3.3 CICLO DE VIDA DO ORCAMENTO: "EM_ANALISE" -> "ENVIADO"
-- Orcamento do TOTVS Analytics para o Supermercados Bom Preco foi formalizado
-- e enviado ao cliente. Ainda em aberto, portanto sem data de fechamento.
-- ---------------------------------------------------------------------------
UPDATE T_TT_OPORTUNIDADE
   SET ST_ORCAMENTO = 'ENVIADO'
 WHERE ID_OPORTUNIDADE = 1
   AND ST_ORCAMENTO    = 'EM_ANALISE';

-- ---------------------------------------------------------------------------
-- 3.4 CICLO DE VIDA DO ORCAMENTO: "ENVIADO" -> "APROVADO"
-- O orcamento do RM para a Transportadora Rota Sul foi aceito. A constraint
-- CK_TT_OPORT_FECHAMENTO exige o preenchimento da data de fechamento.
-- ---------------------------------------------------------------------------
UPDATE T_TT_OPORTUNIDADE
   SET ST_ORCAMENTO  = 'APROVADO',
       DT_FECHAMENTO = TO_DATE('10/09/2026','DD/MM/YYYY')
 WHERE ID_OPORTUNIDADE = 4
   AND ST_ORCAMENTO    = 'ENVIADO';

-- ---------------------------------------------------------------------------
-- 3.5 CICLO DE VIDA DO ORCAMENTO: "ENVIADO" -> "RECUSADO"
-- A Construtora Alicerce recusou a proposta do Protheus por questao de preco.
-- ---------------------------------------------------------------------------
UPDATE T_TT_OPORTUNIDADE
   SET ST_ORCAMENTO  = 'RECUSADO',
       DT_FECHAMENTO = TO_DATE('10/09/2026','DD/MM/YYYY')
 WHERE ID_OPORTUNIDADE = 6
   AND ST_ORCAMENTO    = 'ENVIADO';

-- ---------------------------------------------------------------------------
-- 3.6 RETENCAO: desconto adicional para clientes com risco de churn detectado
-- Regra de negocio: orcamentos ainda em aberto de clientes cujas transcricoes
-- receberam o rotulo CHURN/RISCO ganham 5 pontos percentuais de desconto,
-- respeitando o teto de 40% imposto pela constraint CK_TT_OPORT_DESCONTO.
-- Demonstra UPDATE com expressao e subconsulta correlacionada em varios niveis.
-- ---------------------------------------------------------------------------
UPDATE T_TT_OPORTUNIDADE O
   SET O.VL_DESCONTO_PCT = LEAST(O.VL_DESCONTO_PCT + 5, 40)
 WHERE O.ST_ORCAMENTO IN ('EM_ANALISE','ENVIADO')
   AND EXISTS (SELECT 1
                 FROM T_TT_CLASSIFICACAO C
                INNER JOIN T_TT_TRECHO       T ON T.ID_TRECHO      = C.ID_TRECHO
                INNER JOIN T_TT_TRANSCRICAO  R ON R.ID_TRANSCRICAO = T.ID_TRANSCRICAO
                INNER JOIN T_TT_CATEGORIA    G ON G.ID_CATEGORIA   = C.ID_CATEGORIA
                WHERE R.ID_INTERACAO = O.ID_INTERACAO
                  AND G.DS_DIMENSAO  = 'CHURN'
                  AND G.DS_ROTULO    = 'RISCO');

-- ---------------------------------------------------------------------------
-- 3.7 GOVERNANCA DO MODELO: marcar como revisadas as predicoes de alta confianca
-- Predicoes com confianca igual ou superior a 0,90 sao homologadas pelo time
-- de negocio e passam a alimentar os indicadores gerenciais.
-- ---------------------------------------------------------------------------
UPDATE T_TT_CLASSIFICACAO
   SET ST_REVISADO = 'S'
 WHERE VL_CONFIANCA >= 0.90
   AND ST_REVISADO  = 'N';

-- ---------------------------------------------------------------------------
-- 3.8 REAJUSTE ANUAL: 7% sobre o valor da licenca dos produtos ativos
-- Exemplo de UPDATE com expressao aritmetica e arredondamento.
-- ---------------------------------------------------------------------------
UPDATE T_TT_PRODUTO
   SET VL_LICENCA_MENSAL = ROUND(VL_LICENCA_MENSAL * 1.07, 2)
 WHERE ST_ATIVO = 'S';

COMMIT;


--------------------------------------------------------------------------------
-- SECAO 4 - DELETE: EXPURGO DE REGISTROS OBSOLETOS
--------------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 4.1 Remocao das predicoes geradas por versoes de modelo ja substituidas
-- As versoes CLF_SENTIMENTO 1.0 e CLF_OPORTUNIDADE 1.0 foram sucedidas por
-- versoes com melhor F1-score; suas predicoes deixam de ser usadas nos
-- indicadores e sao expurgadas para evitar dupla contagem nas consultas.
-- ---------------------------------------------------------------------------
DELETE FROM T_TT_CLASSIFICACAO
 WHERE ID_MODELO IN (SELECT ID_MODELO
                       FROM T_TT_MODELO_ML
                      WHERE (NM_MODELO = 'CLF_SENTIMENTO'   AND NR_VERSAO = '1.0')
                         OR (NM_MODELO = 'CLF_OPORTUNIDADE' AND NR_VERSAO = '1.0'));

-- ---------------------------------------------------------------------------
-- 4.2 Remocao de mencoes de produto abaixo do limiar de relevancia
-- Mencoes com score inferior a 0,75 sao consideradas ruido do processamento de
-- linguagem natural e nao devem influenciar a analise comercial.
-- ---------------------------------------------------------------------------
DELETE FROM T_TT_MENCAO_PRODUTO
 WHERE VL_RELEVANCIA < 0.75;

-- ---------------------------------------------------------------------------
-- 4.3 Remocao de produto descontinuado do catalogo
-- Somente produtos inativos e que nao possuem mencoes nem orcamentos vinculados
-- podem ser excluidos - a dupla verificacao protege a integridade referencial.
-- ---------------------------------------------------------------------------
DELETE FROM T_TT_PRODUTO P
 WHERE P.ST_ATIVO = 'N'
   AND NOT EXISTS (SELECT 1 FROM T_TT_MENCAO_PRODUTO M WHERE M.ID_PRODUTO = P.ID_PRODUTO)
   AND NOT EXISTS (SELECT 1 FROM T_TT_OPORTUNIDADE   O WHERE O.ID_PRODUTO = P.ID_PRODUTO);

COMMIT;


--------------------------------------------------------------------------------
-- SECAO 5 - BLOCO DE CONFERENCIA
-- Contagem final de registros por tabela, usada para validar a carga.
-- (As consultas gerenciais completas serao entregues na Sprint 4 - Modulo DQL.)
--------------------------------------------------------------------------------
SELECT 'T_TT_CLIENTE'         AS TABELA, COUNT(*) AS QT_REGISTROS FROM T_TT_CLIENTE
UNION ALL
SELECT 'T_TT_VENDEDOR',        COUNT(*) FROM T_TT_VENDEDOR
UNION ALL
SELECT 'T_TT_PRODUTO',         COUNT(*) FROM T_TT_PRODUTO
UNION ALL
SELECT 'T_TT_CATEGORIA',       COUNT(*) FROM T_TT_CATEGORIA
UNION ALL
SELECT 'T_TT_MODELO_ML',       COUNT(*) FROM T_TT_MODELO_ML
UNION ALL
SELECT 'T_TT_INTERACAO',       COUNT(*) FROM T_TT_INTERACAO
UNION ALL
SELECT 'T_TT_TRANSCRICAO',     COUNT(*) FROM T_TT_TRANSCRICAO
UNION ALL
SELECT 'T_TT_TRECHO',          COUNT(*) FROM T_TT_TRECHO
UNION ALL
SELECT 'T_TT_CLASSIFICACAO',   COUNT(*) FROM T_TT_CLASSIFICACAO
UNION ALL
SELECT 'T_TT_MENCAO_PRODUTO',  COUNT(*) FROM T_TT_MENCAO_PRODUTO
UNION ALL
SELECT 'T_TT_OPORTUNIDADE',    COUNT(*) FROM T_TT_OPORTUNIDADE
ORDER BY 1;

--------------------------------------------------------------------------------
-- FIM DO SCRIPT DML - SPRINT 3
--------------------------------------------------------------------------------


-- ============================================================================
-- PARTE 3 - DQL (SPRINT 4)
-- ============================================================================

--------------------------------------------------------------------------------
-- PARTE 3 - MODULO DQL: CONSULTAS GERENCIAIS (SPRINT 4)
--------------------------------------------------------------------------------
-- As consultas abaixo rodam sobre a estrutura (Parte 1) e a massa de dados
-- (Parte 2) ja no estado FINAL da Sprint 3, ou seja, depois dos UPDATEs e
-- DELETEs: 22 classificacoes, 9 mencoes, 7 produtos, orcamentos com
-- desconto/status evoluidos e precos de licenca ja reajustados em 7%.
--
-- BLOCO A - CONSULTAS OBRIGATORIAS DO ENUNCIADO (Q1 a Q5)
-- BLOCO B - CONSULTAS GERENCIAIS ADICIONAIS (Q6 a Q11)
--
-- Convencoes: aliases de tabela sem a palavra AS (padrao Oracle); valores
-- monetarios em reais; "valor mensal" = licencas x valor da licenca mensal x
-- (1 - desconto/100).
--------------------------------------------------------------------------------


--------------------------------------------------------------------------------
-- BLOCO A - CONSULTAS OBRIGATORIAS
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Q1. EXPRESSAO DE CALCULO NA PROJECAO
-- Pergunta de negocio: quanto custa, por ano e para um contrato-padrao de 50
-- usuarios, cada produto ativo do catalogo?
-- Tabela: T_TT_PRODUTO. As colunas VL_LICENCA_ANUAL e VL_MENSAL_50_USUARIOS
-- sao calculadas na propria projecao (multiplicacao + ROUND).
--------------------------------------------------------------------------------
SELECT P.NM_PRODUTO,
       P.DS_LINHA,
       P.VL_LICENCA_MENSAL,
       ROUND(P.VL_LICENCA_MENSAL * 12, 2) AS VL_LICENCA_ANUAL,
       ROUND(P.VL_LICENCA_MENSAL * 50, 2) AS VL_MENSAL_50_USUARIOS
  FROM T_TT_PRODUTO P
 WHERE P.ST_ATIVO = 'S'
 ORDER BY VL_LICENCA_ANUAL DESC;

--------------------------------------------------------------------------------
-- Q2. INNER JOIN ENTRE DUAS TABELAS
-- Pergunta de negocio: quais interacoes ja foram atendidas e com qual cliente?
-- Tabelas: T_TT_INTERACAO x T_TT_CLIENTE (relacionamento 1:N).
--------------------------------------------------------------------------------
SELECT I.NR_PROTOCOLO,
       C.NM_CLIENTE,
       C.DS_SEGMENTO,
       I.DS_CANAL,
       I.DT_REALIZACAO,
       I.QT_MINUTOS
  FROM T_TT_INTERACAO I
 INNER JOIN T_TT_CLIENTE C
         ON C.ID_CLIENTE = I.ID_CLIENTE
 WHERE I.ST_INTERACAO = 'ATENDIDA'
 ORDER BY I.DT_REALIZACAO;

--------------------------------------------------------------------------------
-- Q3. INNER JOIN COM AGRUPAMENTO (FUNCOES DE GRUPO + GROUP BY)
-- Pergunta de negocio: qual a produtividade de cada vendedor nas interacoes
-- atendidas (quantidade, tempo total e duracao media)?
-- Tabelas: T_TT_VENDEDOR x T_TT_INTERACAO. Funcoes: COUNT, SUM, AVG.
--------------------------------------------------------------------------------
SELECT V.NM_VENDEDOR,
       V.DS_REGIONAL,
       COUNT(*)                   AS QT_ATENDIMENTOS,
       SUM(I.QT_MINUTOS)          AS TOTAL_MINUTOS,
       ROUND(AVG(I.QT_MINUTOS),1) AS MEDIA_MINUTOS
  FROM T_TT_VENDEDOR V
 INNER JOIN T_TT_INTERACAO I
         ON I.ID_VENDEDOR = V.ID_VENDEDOR
 WHERE I.ST_INTERACAO = 'ATENDIDA'
 GROUP BY V.NM_VENDEDOR, V.DS_REGIONAL
 ORDER BY QT_ATENDIMENTOS DESC, V.NM_VENDEDOR;

--------------------------------------------------------------------------------
-- Q4. LEFT OUTER JOIN + WHERE + ORDER BY
-- Pergunta de negocio: quais produtos ativos do catalogo ainda NAO geraram
-- nenhum orcamento? (oportunidade de prospeccao para o time comercial)
-- Tabelas: T_TT_PRODUTO x T_TT_OPORTUNIDADE. O LEFT JOIN preserva os produtos
-- sem orcamento; o WHERE mantem so os ativos e sem correspondencia
-- (O.ID_OPORTUNIDADE IS NULL); o resultado e classificado com ORDER BY.
--------------------------------------------------------------------------------
SELECT P.NM_PRODUTO,
       P.DS_LINHA,
       P.VL_LICENCA_MENSAL
  FROM T_TT_PRODUTO P
  LEFT OUTER JOIN T_TT_OPORTUNIDADE O
         ON O.ID_PRODUTO = P.ID_PRODUTO
 WHERE P.ST_ATIVO = 'S'
   AND O.ID_OPORTUNIDADE IS NULL
 ORDER BY P.DS_LINHA, P.NM_PRODUTO;

--------------------------------------------------------------------------------
-- Q5. AGRUPAMENTO COM HAVING
-- Pergunta de negocio: quais produtos sao citados em duas ou mais falas dos
-- clientes e vendedores, e com que relevancia media?
-- Tabelas: T_TT_PRODUTO x T_TT_MENCAO_PRODUTO. O HAVING filtra os GRUPOS
-- (produtos) depois da agregacao - algo que o WHERE nao consegue fazer.
--------------------------------------------------------------------------------
SELECT P.NM_PRODUTO,
       COUNT(*)                         AS QT_MENCOES,
       ROUND(AVG(M.VL_RELEVANCIA), 4)   AS RELEVANCIA_MEDIA
  FROM T_TT_PRODUTO P
 INNER JOIN T_TT_MENCAO_PRODUTO M
         ON M.ID_PRODUTO = P.ID_PRODUTO
 GROUP BY P.NM_PRODUTO
HAVING COUNT(*) >= 2
 ORDER BY QT_MENCOES DESC, P.NM_PRODUTO;


--------------------------------------------------------------------------------
-- BLOCO B - CONSULTAS GERENCIAIS ADICIONAIS
--------------------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Q6. VALOR MENSAL DE CADA ORCAMENTO (4 TABELAS)
-- Pergunta de negocio: quanto vale, por mes, cada oportunidade, para qual
-- cliente e conduzida por qual vendedor?
-- Calculo: licencas x preco da licenca x (1 - desconto/100).
--------------------------------------------------------------------------------
SELECT C.NM_CLIENTE,
       V.NM_VENDEDOR,
       P.NM_PRODUTO,
       O.QT_LICENCAS,
       O.VL_DESCONTO_PCT,
       O.ST_ORCAMENTO,
       ROUND(O.QT_LICENCAS * P.VL_LICENCA_MENSAL * (1 - O.VL_DESCONTO_PCT / 100), 2) AS VL_MENSAL_LIQUIDO
  FROM T_TT_OPORTUNIDADE O
 INNER JOIN T_TT_PRODUTO  P ON P.ID_PRODUTO   = O.ID_PRODUTO
 INNER JOIN T_TT_INTERACAO I ON I.ID_INTERACAO = O.ID_INTERACAO
 INNER JOIN T_TT_CLIENTE  C ON C.ID_CLIENTE   = I.ID_CLIENTE
 INNER JOIN T_TT_VENDEDOR V ON V.ID_VENDEDOR  = I.ID_VENDEDOR
 ORDER BY VL_MENSAL_LIQUIDO DESC;

--------------------------------------------------------------------------------
-- Q7. FUNIL COMERCIAL POR STATUS DO ORCAMENTO
-- Pergunta de negocio: quantos orcamentos existem em cada etapa do funil e
-- qual o valor mensal acumulado em cada uma?
--------------------------------------------------------------------------------
SELECT O.ST_ORCAMENTO,
       COUNT(*)                                                                         AS QT_ORCAMENTOS,
       SUM(O.QT_LICENCAS)                                                               AS QT_LICENCAS,
       ROUND(SUM(O.QT_LICENCAS * P.VL_LICENCA_MENSAL * (1 - O.VL_DESCONTO_PCT / 100)), 2) AS VL_MENSAL_LIQUIDO
  FROM T_TT_OPORTUNIDADE O
 INNER JOIN T_TT_PRODUTO P
         ON P.ID_PRODUTO = O.ID_PRODUTO
 GROUP BY O.ST_ORCAMENTO
 ORDER BY VL_MENSAL_LIQUIDO DESC;

--------------------------------------------------------------------------------
-- Q8. RECEITA MENSAL APROVADA POR REGIONAL
-- Pergunta de negocio: qual regional mais converteu orcamentos em vendas?
--------------------------------------------------------------------------------
SELECT V.DS_REGIONAL,
       COUNT(*)                                                                         AS QT_APROVADOS,
       ROUND(SUM(O.QT_LICENCAS * P.VL_LICENCA_MENSAL * (1 - O.VL_DESCONTO_PCT / 100)), 2) AS VL_MENSAL_APROVADO
  FROM T_TT_OPORTUNIDADE O
 INNER JOIN T_TT_PRODUTO   P ON P.ID_PRODUTO   = O.ID_PRODUTO
 INNER JOIN T_TT_INTERACAO I ON I.ID_INTERACAO = O.ID_INTERACAO
 INNER JOIN T_TT_VENDEDOR  V ON V.ID_VENDEDOR  = I.ID_VENDEDOR
 WHERE O.ST_ORCAMENTO = 'APROVADO'
 GROUP BY V.DS_REGIONAL
 ORDER BY VL_MENSAL_APROVADO DESC;

--------------------------------------------------------------------------------
-- Q9. SENTIMENTO DAS CONVERSAS POR CLIENTE
-- Pergunta de negocio: como cada cliente se expressou (positivo, neutro,
-- negativo) nas falas classificadas pelos modelos de ML?
-- Percorre a cadeia completa: classificacao -> categoria -> trecho ->
-- transcricao -> interacao -> cliente (6 tabelas).
--------------------------------------------------------------------------------
SELECT C.NM_CLIENTE,
       G.DS_ROTULO                        AS SENTIMENTO,
       COUNT(*)                           AS QT_TRECHOS,
       ROUND(AVG(CL.VL_CONFIANCA), 4)     AS CONFIANCA_MEDIA
  FROM T_TT_CLASSIFICACAO CL
 INNER JOIN T_TT_CATEGORIA   G ON G.ID_CATEGORIA   = CL.ID_CATEGORIA
 INNER JOIN T_TT_TRECHO      T ON T.ID_TRECHO      = CL.ID_TRECHO
 INNER JOIN T_TT_TRANSCRICAO R ON R.ID_TRANSCRICAO = T.ID_TRANSCRICAO
 INNER JOIN T_TT_INTERACAO   I ON I.ID_INTERACAO   = R.ID_INTERACAO
 INNER JOIN T_TT_CLIENTE     C ON C.ID_CLIENTE     = I.ID_CLIENTE
 WHERE G.DS_DIMENSAO = 'SENTIMENTO'
 GROUP BY C.NM_CLIENTE, G.DS_ROTULO
 ORDER BY C.NM_CLIENTE, G.DS_ROTULO;

--------------------------------------------------------------------------------
-- Q10. DESEMPENHO E USO DE CADA VERSAO DE MODELO DE ML (LEFT JOIN + GROUP BY)
-- Pergunta de negocio: quantas predicoes cada versao de modelo gerou e com
-- que confianca media? O LEFT JOIN mantem na lista as versoes que foram
-- expurgadas (0 predicoes), evidenciando a governanca feita na Sprint 3.
--------------------------------------------------------------------------------
SELECT M.NM_MODELO,
       M.NR_VERSAO,
       M.DS_ALGORITMO,
       M.VL_F1_SCORE,
       COUNT(CL.ID_CLASSIFICACAO)                     AS QT_PREDICOES,
       COALESCE(ROUND(AVG(CL.VL_CONFIANCA), 4), 0)    AS CONFIANCA_MEDIA
  FROM T_TT_MODELO_ML M
  LEFT OUTER JOIN T_TT_CLASSIFICACAO CL
         ON CL.ID_MODELO = M.ID_MODELO
 GROUP BY M.NM_MODELO, M.NR_VERSAO, M.DS_ALGORITMO, M.VL_F1_SCORE
 ORDER BY M.NM_MODELO, M.NR_VERSAO;

--------------------------------------------------------------------------------
-- Q11. CLIENTES COM RISCO DE CHURN E ORCAMENTO AINDA EM ABERTO (EXISTS)
-- Pergunta de negocio: quais clientes sinalizaram risco de cancelamento e, ao
-- mesmo tempo, tem proposta em andamento? Sao os casos de acao imediata.
-- A subconsulta correlacionada verifica se alguma fala da interacao recebeu
-- o rotulo CHURN / RISCO.
--------------------------------------------------------------------------------
SELECT C.NM_CLIENTE,
       C.DS_PORTE,
       V.NM_VENDEDOR,
       P.NM_PRODUTO,
       O.ST_ORCAMENTO,
       O.VL_DESCONTO_PCT
  FROM T_TT_OPORTUNIDADE O
 INNER JOIN T_TT_INTERACAO I ON I.ID_INTERACAO = O.ID_INTERACAO
 INNER JOIN T_TT_CLIENTE   C ON C.ID_CLIENTE   = I.ID_CLIENTE
 INNER JOIN T_TT_VENDEDOR  V ON V.ID_VENDEDOR  = I.ID_VENDEDOR
 INNER JOIN T_TT_PRODUTO   P ON P.ID_PRODUTO   = O.ID_PRODUTO
 WHERE O.ST_ORCAMENTO IN ('EM_ANALISE', 'ENVIADO')
   AND EXISTS (SELECT 1
                 FROM T_TT_CLASSIFICACAO CL
                INNER JOIN T_TT_CATEGORIA   G ON G.ID_CATEGORIA   = CL.ID_CATEGORIA
                INNER JOIN T_TT_TRECHO      T ON T.ID_TRECHO      = CL.ID_TRECHO
                INNER JOIN T_TT_TRANSCRICAO R ON R.ID_TRANSCRICAO = T.ID_TRANSCRICAO
                WHERE R.ID_INTERACAO = I.ID_INTERACAO
                  AND G.DS_DIMENSAO  = 'CHURN'
                  AND G.DS_ROTULO    = 'RISCO')
 ORDER BY C.NM_CLIENTE;

--------------------------------------------------------------------------------
-- FIM DO SCRIPT - SPRINT 4
--------------------------------------------------------------------------------
