-- =====================================================================
-- GLOBAL SOLUTION 2026.2 - CITIZENTECH | DATABASE DESIGN
-- Solução: ALERTA360 - Plataforma comunitária de relatos de alagamento
-- Território: Jardim Helena - São Paulo/SP
-- Script: D.Q.L. (Data Query Language) - Oracle
-- Execute após os scripts 01_DDL e 02_DML.
-- =====================================================================


-- ---------------------------------------------------------------------
-- CONSULTA 1 - INNER JOIN (duas tabelas)
-- Objetivo: listar os relatos válidos (sem os duplicados) com o nome da
-- categoria, do mais recente para o mais antigo.
-- Uso na solução: dados dos marcadores e filtros do mapa de ocorrências.
-- ---------------------------------------------------------------------
SELECT  r.id_relato                                      AS "Relato",
        c.nm_categoria                                   AS "Categoria",
        r.ds_endereco_aprox                              AS "Endereço aproximado",
        TO_CHAR(r.dt_ocorrencia, 'DD/MM/YYYY HH24:MI')   AS "Ocorrência",
        r.st_relato                                      AS "Status"
FROM    T_A360_RELATO r
INNER JOIN T_A360_CATEGORIA c
        ON c.id_categoria = r.id_categoria
WHERE   r.st_relato <> 'DUPLICADO'
ORDER BY r.dt_ocorrencia DESC;


-- ---------------------------------------------------------------------
-- CONSULTA 2 - INNER JOIN com agrupamento (funções de grupo + GROUP BY)
-- Objetivo: para cada ponto crítico, contar quantos relatos recebeu e
-- mostrar a data do primeiro e do último relato.
-- Uso na solução: indicador de impacto "pontos recorrentes identificados".
-- ---------------------------------------------------------------------
SELECT  p.nm_ponto                                            AS "Ponto crítico",
        COUNT(r.id_relato)                                    AS "Total de relatos",
        TO_CHAR(MIN(r.dt_ocorrencia), 'DD/MM/YYYY HH24:MI')   AS "Primeiro relato",
        TO_CHAR(MAX(r.dt_ocorrencia), 'DD/MM/YYYY HH24:MI')   AS "Último relato"
FROM    T_A360_PONTO_CRITICO p
INNER JOIN T_A360_RELATO r
        ON r.id_ponto = p.id_ponto
GROUP BY p.nm_ponto
ORDER BY COUNT(r.id_relato) DESC, p.nm_ponto;


-- ---------------------------------------------------------------------
-- CONSULTA 3 - LEFT OUTER JOIN + WHERE + ORDER BY (duas tabelas)
-- Objetivo: montar a fila de triagem, com os relatos que ainda estão
-- RECEBIDOS ou EM ANÁLISE, e mostrar se cada um tem foto. O LEFT JOIN
-- mantém os relatos sem foto (que aparecem como "SEM FOTO").
-- Uso na solução: área administrativa, que atende primeiro os mais antigos.
-- ---------------------------------------------------------------------
SELECT  r.id_relato                                     AS "Relato",
        r.st_relato                                     AS "Status",
        TO_CHAR(r.dt_registro, 'DD/MM/YYYY HH24:MI')    AS "Registrado em",
        r.ds_endereco_aprox                             AS "Endereço aproximado",
        NVL(f.ds_url_foto, 'SEM FOTO')                  AS "Foto"
FROM    T_A360_RELATO r
LEFT OUTER JOIN T_A360_FOTO f
        ON f.id_relato = r.id_relato
WHERE   r.st_relato IN ('RECEBIDO', 'EM_ANALISE')
ORDER BY r.dt_registro ASC;
