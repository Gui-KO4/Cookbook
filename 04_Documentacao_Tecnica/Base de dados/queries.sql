-- Utilizador Queries

-- Listar administradores
SELECT uti_id_utilizador, uti_nome, uti_username, uti_email, uti_data_registo
FROM Utilizador
WHERE uti_admin_check = TRUE;

-- Listar utilizadores normais
SELECT uti_id_utilizador, uti_nome, uti_username, uti_email, uti_data_registo
FROM Utilizador
WHERE uti_admin_check = FALSE;

-- Contagem de receitas criadas por utilizador
SELECT u.uti_id_utilizador,
       u.uti_username,
       COUNT(r.rec_id_receita) AS total_receitas
FROM Utilizador u
LEFT JOIN Receitas r ON u.uti_id_utilizador = r.rec_id_autor
GROUP BY u.uti_id_utilizador, u.uti_username;

-- Lista de compras queries

-- Todos os itens da lista de compras de um utilizador
SELECT ci.cit_id_item        AS id,
       i.ing_nome            AS name,
       ci.cit_quantidade     AS quantity,
       ci.cit_check_comprado AS isChecked
FROM ComprasItems ci
JOIN ListaCompras l ON ci.cit_id_lista = l.lco_id_lista
JOIN Ingrediente i  ON ci.cit_id_ingrediente = i.ing_id_ingrediente
WHERE l.lco_id_utilizador = 1;

-- Apenas itens por comprar de um utilizador
SELECT ci.cit_id_item    AS id,
       i.ing_nome        AS name,
       ci.cit_quantidade AS quantity
FROM ComprasItems ci
JOIN ListaCompras l ON ci.cit_id_lista = l.lco_id_lista
JOIN Ingrediente i  ON ci.cit_id_ingrediente = i.ing_id_ingrediente
WHERE l.lco_id_utilizador = 1
  AND ci.cit_check_comprado = FALSE;

-- Ingrediente Queries

-- Todos os ingredientes ordenados por ID
SELECT ing_id_ingrediente AS id, ing_nome AS name
FROM Ingrediente
ORDER BY ing_id_ingrediente;

-- Pesquisar ingredientes por nome
SELECT ing_id_ingrediente AS id, ing_nome AS name
FROM Ingrediente
WHERE ing_nome LIKE '%alho%'
ORDER BY ing_nome;

-- Ingredientes de uma receita específica
SELECT i.ing_id_ingrediente AS id,
       i.ing_nome           AS name,
       li.lst_quantidade    AS quantidade,
       li.lst_unidade       AS unidade,
       li.lst_nota          AS nota
FROM ListaIngredientes li
JOIN Ingrediente i ON li.lst_id_ingrediente = i.ing_id_ingrediente
WHERE li.lst_id_receita = 1;

-- Receita Queries

-- Receitas públicas com autor e média de avaliação
SELECT r.rec_id_receita,
       r.rec_titulo,
       r.rec_descricao,
       r.rec_tempo_preparacao,
       r.rec_tempo_forno,
       r.rec_dificuldade,
       r.rec_foto,
       r.rec_data_criacao,
       u.uti_username                        AS autor_username,
       ROUND(AVG(a.ava_classificacao), 1)    AS media_avaliacao,
       COUNT(a.ava_id_avaliacao)             AS total_avaliacoes
FROM Receitas r
JOIN Utilizador u       ON r.rec_id_autor = u.uti_id_utilizador
LEFT JOIN Avaliacoes a  ON r.rec_id_receita = a.ava_id_receita
WHERE r.rec_visibilidade = 'Publico'
GROUP BY r.rec_id_receita, u.uti_username
ORDER BY r.rec_data_criacao DESC;

-- Todas as receitas de um utilizador
SELECT *
FROM Receitas
WHERE rec_id_autor = 1
ORDER BY rec_data_criacao DESC;

-- Passos de uma receita por ordem
SELECT pso_id_passo, pso_ordem, pso_instrucoes, pso_duracao_min
FROM Passo
WHERE pso_id_receita = 1
ORDER BY pso_ordem ASC;

-- Categorias de uma receita específica
SELECT c.cat_id_categoria, c.cat_nome
FROM Receita_Categoria rc
JOIN Categoria c ON rc.rca_id_categoria = c.cat_id_categoria
WHERE rc.rca_id_receita = 1;

-- Filtrar receitas públicas por categoria
SELECT r.rec_id_receita,
       r.rec_titulo,
       r.rec_dificuldade,
       r.rec_tempo_preparacao,
       c.cat_nome AS categoria
FROM Receitas r
JOIN Receita_Categoria rc ON r.rec_id_receita = rc.rca_id_receita
JOIN Categoria c          ON rc.rca_id_categoria = c.cat_id_categoria
WHERE r.rec_visibilidade = 'Publico'
  AND c.cat_nome = 'Frango';

-- Filtrar receitas públicas por tempo total máximo (preparação + forno) e dificuldade
SELECT rec_id_receita,
       rec_titulo,
       rec_dificuldade,
       (rec_tempo_preparacao + rec_tempo_forno) AS tempo_total_min
FROM Receitas
WHERE rec_visibilidade = 'Publico'
  AND rec_dificuldade = 'Facil'
  AND (rec_tempo_preparacao + rec_tempo_forno) <= 30;

-- Pesquisar receitas públicas por título ou ingrediente
SELECT DISTINCT r.rec_id_receita,
                r.rec_titulo,
                r.rec_foto,
                r.rec_tempo_preparacao,
                r.rec_dificuldade
FROM Receitas r
LEFT JOIN ListaIngredientes li ON r.rec_id_receita = li.lst_id_receita
LEFT JOIN Ingrediente i        ON li.lst_id_ingrediente = i.ing_id_ingrediente
WHERE r.rec_visibilidade = 'Publico'
  AND (r.rec_titulo LIKE '%Frango%' OR i.ing_nome LIKE '%Frango%');

-- Receitas públicas criadas nos últimos 7 dias
SELECT *
FROM vw_receitas_ultima_semana
WHERE rec_visibilidade = 'Publico';

-- Top 5 receitas públicas mais bem avaliadas
SELECT r.rec_id_receita,
       r.rec_titulo,
       ROUND(AVG(a.ava_classificacao), 2) AS media_avaliacao,
       COUNT(a.ava_id_avaliacao)          AS total_avaliacoes
FROM Receitas r
JOIN Avaliacoes a ON r.rec_id_receita = a.ava_id_receita
WHERE r.rec_visibilidade = 'Publico'
GROUP BY r.rec_id_receita, r.rec_titulo
ORDER BY media_avaliacao DESC, total_avaliacoes DESC
LIMIT 5;

-- Favoritos & Coleções Queries

-- Receitas favoritas de um utilizador
SELECT r.rec_id_receita,
       r.rec_titulo,
       r.rec_foto,
       r.rec_tempo_preparacao,
       r.rec_dificuldade,
       f.fav_data_added
FROM Favoritos f
JOIN Receitas r ON f.fav_id_receita = r.rec_id_receita
WHERE f.fav_id_utilizador = 1
ORDER BY f.fav_data_added DESC;

-- Coleções de um utilizador com número de receitas em cada uma
SELECT c.col_id_colecao,
       c.col_nome,
       c.col_data_criacao,
       COUNT(cr.cre_id_receita) AS total_receitas
FROM Colecao c
LEFT JOIN Colecao_Receitas cr ON c.col_id_colecao = cr.cre_id_colecao
WHERE c.col_id_utilizador = 1
GROUP BY c.col_id_colecao, c.col_nome, c.col_data_criacao
ORDER BY c.col_data_criacao DESC;

-- Receitas dentro de uma coleção específica
SELECT r.rec_id_receita,
       r.rec_titulo,
       r.rec_foto,
       r.rec_tempo_preparacao,
       r.rec_dificuldade
FROM Colecao_Receitas cr
JOIN Receitas r ON cr.cre_id_receita = r.rec_id_receita
WHERE cr.cre_id_colecao = 1;