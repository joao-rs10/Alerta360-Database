# Alerta360 — Banco de Dados (Oracle)

![Oracle](https://img.shields.io/badge/Oracle-SQL-red?style=for-the-badge&logo=oracle)
![FIAP](https://img.shields.io/badge/FIAP-Global_Solution_2026-ed145b?style=for-the-badge)

Modelagem e scripts do banco de dados do **Alerta360**, uma plataforma web comunitária que ajuda os moradores do **Jardim Helena (São Paulo – SP)** a registrar, acompanhar e se preparar para alagamentos.

Projeto da **Global Solution 2026.2 (CitizenTech)** do curso de Engenharia de Software da FIAP. Este repositório reúne a parte de **Database Design**.

---

## 📌 O problema

Moradores de áreas sujeitas a alagamentos têm dificuldade para encontrar, em um só lugar, informações locais e atualizadas sobre pontos críticos, ocorrências relatadas e orientações preventivas.

## 💡 A solução

- **Mapa de ocorrências:** relatos da comunidade por localização, com filtros por categoria e por período.
- **Registro cidadão:** categoria, descrição, endereço aproximado, coordenadas e foto opcional. O relato pode ser anônimo.
- **Triagem:** status do relato (recebido, em análise, encaminhado, concluído ou duplicado), com histórico de quem mudou e quando.
- **Pontos críticos:** locais onde os relatos se repetem.
- **Painel informativo:** orientações de prevenção e contatos oficiais (Defesa Civil 199, Bombeiros 193, SAMU 192, PM 190, Central 156).

---

## 🗂️ Modelo de dados

São 8 tabelas com o prefixo `T_A360_`:

| Tabela | Conteúdo |
| --- | --- |
| `T_A360_USUARIO` | Moradores, comerciantes e administradores (sem CPF, para coletar só o necessário) |
| `T_A360_CATEGORIA` | Tipos de ocorrência |
| `T_A360_PONTO_CRITICO` | Locais com relatos recorrentes |
| `T_A360_RELATO` | Ocorrências enviadas pela comunidade (tabela central) |
| `T_A360_FOTO` | Fotos opcionais de cada relato |
| `T_A360_HISTORICO_STATUS` | Mudanças de status feitas na triagem |
| `T_A360_ORIENTACAO` | Orientações de prevenção |
| `T_A360_CONTATO_OFICIAL` | Telefones oficiais exibidos no painel |

**Destaques da modelagem:**

- **Autorrelacionamento** em `T_A360_RELATO`: o relato marcado como duplicado aponta para o relato original.
- **Chaves estrangeiras opcionais** para relato anônimo e para relato ainda não associado a um ponto crítico.
- **Constraints com nome** de PK, FK, UNIQUE e CHECK, incluindo uma regra que exige a data de registro posterior à data da ocorrência.

![Modelo lógico](docs/modelo-logico.png)

---

## ▶️ Como executar

Num banco Oracle (por exemplo, pelo SQL Developer), rode os scripts nesta ordem:

1. `01_DDL_Alerta360.sql`: cria as tabelas e as constraints.
2. `02_DML_Alerta360.sql`: insere os dados de exemplo (56 linhas, no mínimo 5 por tabela).
3. `03_DQL_Alerta360.sql`: roda as consultas.

**Consultas incluídas:**

| # | Tipo | O que responde |
| --- | --- | --- |
| 1 | INNER JOIN | Relatos válidos com a categoria, para o mapa |
| 2 | INNER JOIN + GROUP BY | Total de relatos por ponto crítico (indicador de pontos recorrentes) |
| 3 | LEFT JOIN + WHERE + ORDER BY | Fila de triagem, mostrando quais relatos não têm foto |

> Todos os dados são **simulados**: nomes, e-mails, endereços, coordenadas e relatos são fictícios.

---

## 📄 Documentação

O documento completo da entrega, com objetivo, escopo, funcionalidades, modelo e diagrama, está em [`docs/Alerta360_Database_Design.pdf`](docs/Alerta360_Database_Design.pdf).

## 👥 Equipe

| Integrante | RM |
| --- | --- |
| Gustavo Garcia Silva | 562078 |
| João Marcelo Diniz Vespa | 564038 |
| João Vitor Reis Silva (Database Design) | 563115 |
| Nicolas Santana Gará | 561461 |
| Thiago Luza | 562219 |
