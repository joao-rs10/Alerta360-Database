-- =====================================================================
-- GLOBAL SOLUTION 2026.2 - CITIZENTECH | DATABASE DESIGN
-- Solução: ALERTA360 - Plataforma comunitária de relatos de alagamento
-- Território: Jardim Helena - São Paulo/SP
-- Script: D.M.L. (Data Manipulation Language) - Oracle
--
-- Todos os dados são SIMULADOS: nomes, e-mails, endereços, coordenadas e
-- relatos são fictícios e servem apenas para demonstrar o protótipo.
-- Os telefones de T_A360_CONTATO_OFICIAL são os números públicos de
-- emergência e atendimento.
-- Execute após o script 01_DDL_Alerta360.sql.
-- =====================================================================

-- ---------------------------------------------------------------------
-- T_A360_USUARIO (8 linhas) - senha armazenada como hash SHA-256
-- ---------------------------------------------------------------------
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (1, 'Ana Paula Ferreira', 'ana.ferreira@email.com',
        RAWTOHEX(STANDARD_HASH('Ana@2026', 'SHA256')), 'MORADOR', TO_DATE('2026-10-01', 'YYYY-MM-DD'));
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (2, 'Carlos Eduardo Santos', 'carlos.santos@email.com',
        RAWTOHEX(STANDARD_HASH('Carlos@2026', 'SHA256')), 'MORADOR', TO_DATE('2026-10-03', 'YYYY-MM-DD'));
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (3, 'Juliana Costa Lima', 'juliana.lima@email.com',
        RAWTOHEX(STANDARD_HASH('Juliana@2026', 'SHA256')), 'COMERCIANTE', TO_DATE('2026-10-05', 'YYYY-MM-DD'));
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (4, 'Marcos Antônio Rocha', 'marcos.rocha@email.com',
        RAWTOHEX(STANDARD_HASH('Marcos@2026', 'SHA256')), 'MORADOR', TO_DATE('2026-10-10', 'YYYY-MM-DD'));
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (5, 'Fernanda Oliveira Prado', 'fernanda.prado@email.com',
        RAWTOHEX(STANDARD_HASH('Fernanda@2026', 'SHA256')), 'COMERCIANTE', TO_DATE('2026-10-12', 'YYYY-MM-DD'));
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (6, 'Roberto Almeida Dias', 'roberto.dias@email.com',
        RAWTOHEX(STANDARD_HASH('Roberto@2026', 'SHA256')), 'MORADOR', TO_DATE('2026-10-20', 'YYYY-MM-DD'));
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (7, 'Patrícia Mendes Ramos', 'patricia.admin@alerta360.exemplo.com',
        RAWTOHEX(STANDARD_HASH('Patricia@2026', 'SHA256')), 'ADMIN', TO_DATE('2026-09-25', 'YYYY-MM-DD'));
INSERT INTO T_A360_USUARIO (id_usuario, nm_usuario, ds_email, ds_senha, tp_perfil, dt_cadastro)
VALUES (8, 'Lucas Martins Barbosa', 'lucas.admin@alerta360.exemplo.com',
        RAWTOHEX(STANDARD_HASH('Lucas@2026', 'SHA256')), 'ADMIN', TO_DATE('2026-09-25', 'YYYY-MM-DD'));

-- ---------------------------------------------------------------------
-- T_A360_CATEGORIA (5 linhas)
-- ---------------------------------------------------------------------
INSERT INTO T_A360_CATEGORIA (id_categoria, nm_categoria, ds_categoria)
VALUES (1, 'ALAGAMENTO', 'Rua, calçada ou imóvel tomado pela água da chuva.');
INSERT INTO T_A360_CATEGORIA (id_categoria, nm_categoria, ds_categoria)
VALUES (2, 'AGUA ACUMULADA', 'Poças ou água parada que não escoam depois da chuva.');
INSERT INTO T_A360_CATEGORIA (id_categoria, nm_categoria, ds_categoria)
VALUES (3, 'BUEIRO OBSTRUIDO', 'Boca de lobo ou bueiro entupido por lixo, folhas ou terra.');
INSERT INTO T_A360_CATEGORIA (id_categoria, nm_categoria, ds_categoria)
VALUES (4, 'VIA DIFICIL DE ATRAVESSAR', 'Rua ou passagem temporariamente difícil de atravessar por causa da água ou da lama.');
INSERT INTO T_A360_CATEGORIA (id_categoria, nm_categoria, ds_categoria)
VALUES (5, 'OUTRO', 'Outra situação ligada à chuva que o morador queira registrar.');

-- ---------------------------------------------------------------------
-- T_A360_PONTO_CRITICO (5 linhas)
-- ---------------------------------------------------------------------
INSERT INTO T_A360_PONTO_CRITICO (id_ponto, nm_ponto, ds_referencia, nr_latitude, nr_longitude, dt_identificacao)
VALUES (1, 'Baixada da várzea do Tietê', 'Final das ruas que descem em direção à várzea do Rio Tietê',
        -23.480500, -46.414800, TO_DATE('2026-10-15', 'YYYY-MM-DD'));
INSERT INTO T_A360_PONTO_CRITICO (id_ponto, nm_ponto, ds_referencia, nr_latitude, nr_longitude, dt_identificacao)
VALUES (2, 'Passagem junto à estação de trem', 'Acesso de pedestres próximo à estação Jardim Helena-Vila Mara (CPTM)',
        -23.491800, -46.413600, TO_DATE('2026-10-15', 'YYYY-MM-DD'));
INSERT INTO T_A360_PONTO_CRITICO (id_ponto, nm_ponto, ds_referencia, nr_latitude, nr_longitude, dt_identificacao)
VALUES (3, 'Viela do córrego', 'Viela ao lado de córrego canalizado',
        -23.484200, -46.420300, TO_DATE('2026-10-20', 'YYYY-MM-DD'));
INSERT INTO T_A360_PONTO_CRITICO (id_ponto, nm_ponto, ds_referencia, nr_latitude, nr_longitude, dt_identificacao)
VALUES (4, 'Cruzamento da avenida comercial', 'Cruzamento com bueiros que entopem em chuva forte',
        -23.487600, -46.417900, TO_DATE('2026-10-22', 'YYYY-MM-DD'));
INSERT INTO T_A360_PONTO_CRITICO (id_ponto, nm_ponto, ds_referencia, nr_latitude, nr_longitude, dt_identificacao)
VALUES (5, 'Entorno da praça do bairro', 'Sarjetas ao redor da praça com acúmulo de água',
        -23.486100, -46.422500, TO_DATE('2026-11-01', 'YYYY-MM-DD'));

-- ---------------------------------------------------------------------
-- T_A360_RELATO (10 linhas)
-- Relatos 3 e 8 são anônimos (id_usuario NULL).
-- Relato 2 foi marcado como DUPLICADO do relato 1.
-- Relatos 8 e 9 ainda não foram associados a um ponto crítico.
-- ---------------------------------------------------------------------
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (1, 1, 1, 1, NULL, 'Rua tomada pela água depois da chuva forte, água chegando nos portões.',
        'Rua das Garças, perto do nº 300', -23.480700, -46.414500,
        TO_TIMESTAMP('2026-11-03 17:40:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-03 17:52:00', 'YYYY-MM-DD HH24:MI:SS'), 'CONCLUIDO');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (2, 2, 1, 1, 1, 'Alagamento no fim da rua, carros não conseguem passar.',
        'Rua das Garças, perto do nº 320', -23.480600, -46.414700,
        TO_TIMESTAMP('2026-11-03 17:45:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-03 18:05:00', 'YYYY-MM-DD HH24:MI:SS'), 'DUPLICADO');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (3, NULL, 4, 2, NULL, 'Passagem de pedestres perto da estação com muita água, difícil atravessar.',
        'Acesso à estação de trem', -23.491900, -46.413400,
        TO_TIMESTAMP('2026-11-03 18:10:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-03 18:20:00', 'YYYY-MM-DD HH24:MI:SS'), 'ENCAMINHADO');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (4, 3, 3, 4, NULL, 'Bueiro entupido de lixo em frente à loja, água volta para a calçada.',
        'Avenida comercial, esquina com a Rua dos Ipês', -23.487500, -46.418100,
        TO_TIMESTAMP('2026-11-05 09:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-05 09:15:00', 'YYYY-MM-DD HH24:MI:SS'), 'CONCLUIDO');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (5, 4, 2, 3, NULL, 'Água parada na viela há dois dias, com mau cheiro.',
        'Viela ao lado do córrego', -23.484300, -46.420100,
        TO_TIMESTAMP('2026-11-07 08:30:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-07 08:40:00', 'YYYY-MM-DD HH24:MI:SS'), 'ENCAMINHADO');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (6, 5, 2, 5, NULL, 'Sarjeta com água acumulada em volta da praça, clientes desviando pela rua.',
        'Rua em frente à praça do bairro', -23.486000, -46.422700,
        TO_TIMESTAMP('2026-11-10 16:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-10 16:12:00', 'YYYY-MM-DD HH24:MI:SS'), 'EM_ANALISE');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (7, 6, 1, 1, NULL, 'Água subindo de novo na baixada, mesma rua da semana passada.',
        'Rua das Garças, perto do nº 280', -23.480900, -46.414400,
        TO_TIMESTAMP('2026-11-12 18:20:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-12 18:25:00', 'YYYY-MM-DD HH24:MI:SS'), 'EM_ANALISE');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (8, NULL, 3, NULL, NULL, 'Bueiro com lixo e folhas na rua de trás da escola.',
        'Rua atrás da escola estadual', -23.489000, -46.419500,
        TO_TIMESTAMP('2026-11-14 07:50:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-14 08:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'RECEBIDO');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (9, 1, 5, NULL, NULL, 'Galho grande caído na calçada depois da chuva, bloqueando a passagem.',
        'Rua dos Ipês, perto do nº 150', -23.482800, -46.416900,
        TO_TIMESTAMP('2026-11-15 19:00:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-15 19:05:00', 'YYYY-MM-DD HH24:MI:SS'), 'RECEBIDO');
INSERT INTO T_A360_RELATO (id_relato, id_usuario, id_categoria, id_ponto, id_relato_original, ds_relato, ds_endereco_aprox,
                           nr_latitude, nr_longitude, dt_ocorrencia, dt_registro, st_relato)
VALUES (10, 2, 4, 2, NULL, 'Passagem perto da estação coberta de lama, escorregadia.',
        'Acesso à estação de trem', -23.491700, -46.413700,
        TO_TIMESTAMP('2026-11-16 07:30:00', 'YYYY-MM-DD HH24:MI:SS'), TO_TIMESTAMP('2026-11-16 07:40:00', 'YYYY-MM-DD HH24:MI:SS'), 'RECEBIDO');

-- ---------------------------------------------------------------------
-- T_A360_FOTO (6 linhas) - foto é opcional; relatos 2, 6, 8, 9 e 10 não têm foto
-- ---------------------------------------------------------------------
INSERT INTO T_A360_FOTO (id_foto, id_relato, ds_url_foto, dt_envio)
VALUES (1, 1, 'https://alerta360.exemplo.com/fotos/relato1_a.jpg', TO_TIMESTAMP('2026-11-03 17:52:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO T_A360_FOTO (id_foto, id_relato, ds_url_foto, dt_envio)
VALUES (2, 1, 'https://alerta360.exemplo.com/fotos/relato1_b.jpg', TO_TIMESTAMP('2026-11-03 17:53:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO T_A360_FOTO (id_foto, id_relato, ds_url_foto, dt_envio)
VALUES (3, 3, 'https://alerta360.exemplo.com/fotos/relato3.jpg', TO_TIMESTAMP('2026-11-03 18:20:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO T_A360_FOTO (id_foto, id_relato, ds_url_foto, dt_envio)
VALUES (4, 4, 'https://alerta360.exemplo.com/fotos/relato4.jpg', TO_TIMESTAMP('2026-11-05 09:15:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO T_A360_FOTO (id_foto, id_relato, ds_url_foto, dt_envio)
VALUES (5, 5, 'https://alerta360.exemplo.com/fotos/relato5.jpg', TO_TIMESTAMP('2026-11-07 08:41:00', 'YYYY-MM-DD HH24:MI:SS'));
INSERT INTO T_A360_FOTO (id_foto, id_relato, ds_url_foto, dt_envio)
VALUES (6, 7, 'https://alerta360.exemplo.com/fotos/relato7.jpg', TO_TIMESTAMP('2026-11-12 18:26:00', 'YYYY-MM-DD HH24:MI:SS'));

-- ---------------------------------------------------------------------
-- T_A360_HISTORICO_STATUS (12 linhas) - alterações feitas pelos administradores
-- ---------------------------------------------------------------------
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (1, 1, 7, 'RECEBIDO', 'EM_ANALISE', TO_TIMESTAMP('2026-11-03 18:30:00', 'YYYY-MM-DD HH24:MI:SS'), 'Triagem iniciada; localização confere com ponto crítico 1.');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (2, 2, 7, 'RECEBIDO', 'DUPLICADO', TO_TIMESTAMP('2026-11-03 18:35:00', 'YYYY-MM-DD HH24:MI:SS'), 'Mesmo local e horário do relato 1.');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (3, 1, 7, 'EM_ANALISE', 'ENCAMINHADO', TO_TIMESTAMP('2026-11-03 19:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Encaminhado ao canal 156 da prefeitura (fluxo simulado).');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (4, 3, 8, 'RECEBIDO', 'EM_ANALISE', TO_TIMESTAMP('2026-11-03 19:10:00', 'YYYY-MM-DD HH24:MI:SS'), 'Relato anônimo com foto; local confere com ponto crítico 2.');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (5, 3, 8, 'EM_ANALISE', 'ENCAMINHADO', TO_TIMESTAMP('2026-11-03 19:40:00', 'YYYY-MM-DD HH24:MI:SS'), 'Encaminhado ao canal 156 da prefeitura (fluxo simulado).');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (6, 4, 8, 'RECEBIDO', 'EM_ANALISE', TO_TIMESTAMP('2026-11-05 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (7, 1, 7, 'ENCAMINHADO', 'CONCLUIDO', TO_TIMESTAMP('2026-11-06 10:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Água escoou; ponto mantido no mapa como recorrente.');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (8, 4, 8, 'EM_ANALISE', 'CONCLUIDO', TO_TIMESTAMP('2026-11-07 15:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Comerciante confirmou a limpeza do bueiro.');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (9, 5, 7, 'RECEBIDO', 'EM_ANALISE', TO_TIMESTAMP('2026-11-07 09:30:00', 'YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (10, 5, 7, 'EM_ANALISE', 'ENCAMINHADO', TO_TIMESTAMP('2026-11-07 11:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Encaminhado ao canal 156 da prefeitura (fluxo simulado).');
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (11, 6, 8, 'RECEBIDO', 'EM_ANALISE', TO_TIMESTAMP('2026-11-10 17:00:00', 'YYYY-MM-DD HH24:MI:SS'), NULL);
INSERT INTO T_A360_HISTORICO_STATUS (id_historico, id_relato, id_usuario, st_anterior, st_novo, dt_alteracao, ds_observacao)
VALUES (12, 7, 7, 'RECEBIDO', 'EM_ANALISE', TO_TIMESTAMP('2026-11-12 19:00:00', 'YYYY-MM-DD HH24:MI:SS'), 'Terceiro relato no ponto crítico 1 em novembro.');

-- ---------------------------------------------------------------------
-- T_A360_ORIENTACAO (5 linhas)
-- ---------------------------------------------------------------------
INSERT INTO T_A360_ORIENTACAO (id_orientacao, id_usuario, ds_titulo, ds_conteudo, tp_momento, dt_publicacao)
VALUES (1, 7, 'Monte um kit para dias de chuva forte',
        'Guarde documentos em saco plástico e deixe lanterna, remédios de uso contínuo e celular carregado em local alto e fácil de pegar.',
        'ANTES', TO_DATE('2026-10-25', 'YYYY-MM-DD'));
INSERT INTO T_A360_ORIENTACAO (id_orientacao, id_usuario, ds_titulo, ds_conteudo, tp_momento, dt_publicacao)
VALUES (2, 7, 'Mantenha bueiros e calçadas livres',
        'Não descarte lixo na rua. Se notar um bueiro entupido, registre no Alerta360 e acione o 156 da prefeitura.',
        'ANTES', TO_DATE('2026-10-25', 'YYYY-MM-DD'));
INSERT INTO T_A360_ORIENTACAO (id_orientacao, id_usuario, ds_titulo, ds_conteudo, tp_momento, dt_publicacao)
VALUES (3, 8, 'Não atravesse ruas alagadas',
        'Mesmo pouca água pode esconder buracos e arrastar pessoas e carros. Espere a água baixar ou procure outro caminho.',
        'DURANTE', TO_DATE('2026-10-28', 'YYYY-MM-DD'));
INSERT INTO T_A360_ORIENTACAO (id_orientacao, id_usuario, ds_titulo, ds_conteudo, tp_momento, dt_publicacao)
VALUES (4, 8, 'Se a água entrar em casa',
        'Desligue a energia no disjuntor, se puder fazer isso com segurança, e suba para um local mais alto. Em emergência, ligue 199 ou 193.',
        'DURANTE', TO_DATE('2026-10-28', 'YYYY-MM-DD'));
INSERT INTO T_A360_ORIENTACAO (id_orientacao, id_usuario, ds_titulo, ds_conteudo, tp_momento, dt_publicacao)
VALUES (5, 7, 'Limpeza depois do alagamento',
        'Use luvas e botas para evitar contato com a água da enchente e descarte alimentos e remédios que ficaram molhados.',
        'DEPOIS', TO_DATE('2026-11-01', 'YYYY-MM-DD'));

-- ---------------------------------------------------------------------
-- T_A360_CONTATO_OFICIAL (5 linhas)
-- ---------------------------------------------------------------------
INSERT INTO T_A360_CONTATO_OFICIAL (id_contato, nm_orgao, nr_telefone, ds_quando_usar)
VALUES (1, 'Defesa Civil', '199', 'Alagamentos, risco de desabamento e situações de emergência causadas pela chuva.');
INSERT INTO T_A360_CONTATO_OFICIAL (id_contato, nm_orgao, nr_telefone, ds_quando_usar)
VALUES (2, 'Corpo de Bombeiros', '193', 'Pessoas ilhadas, resgates e incêndios.');
INSERT INTO T_A360_CONTATO_OFICIAL (id_contato, nm_orgao, nr_telefone, ds_quando_usar)
VALUES (3, 'SAMU', '192', 'Pessoas feridas ou passando mal.');
INSERT INTO T_A360_CONTATO_OFICIAL (id_contato, nm_orgao, nr_telefone, ds_quando_usar)
VALUES (4, 'Polícia Militar', '190', 'Situações de segurança e apoio em vias bloqueadas.');
INSERT INTO T_A360_CONTATO_OFICIAL (id_contato, nm_orgao, nr_telefone, ds_quando_usar)
VALUES (5, 'Central 156 - Prefeitura de São Paulo', '156', 'Bueiros entupidos, limpeza de vias e problemas de drenagem que não são emergência.');

COMMIT;
