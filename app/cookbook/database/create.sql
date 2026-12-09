-- Criar Database
DROP DATABASE IF EXISTS CookBook;
CREATE DATABASE CookBook;

-- Selecionar a Database
USE CookBook;

-- Utilizador/Admin
CREATE TABLE Utilizador (
    uti_id_utilizador INT AUTO_INCREMENT PRIMARY KEY,
    uti_username VARCHAR(50) NOT NULL UNIQUE,
    uti_email VARCHAR(150) NOT NULL UNIQUE,
    uti_password_hash VARCHAR(255) NOT NULL,
    uti_foto VARCHAR(500) DEFAULT NULL,
    uti_bio TEXT DEFAULT NULL,
    uti_admin_check BOOLEAN DEFAULT FALSE,
    uti_data_registo DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Receitas (rec)
CREATE TABLE Receitas (
    rec_id_receita INT AUTO_INCREMENT PRIMARY KEY,
    rec_id_autor INT NOT NULL,
    rec_titulo VARCHAR(150) NOT NULL,
    rec_descricao TEXT,
    rec_tempo_preparacao INT NOT NULL,
    rec_tempo_forno INT DEFAULT 0,
    rec_dificuldade ENUM('Facil', 'Medio', 'Dificil') NOT NULL DEFAULT 'Medio',
    rec_visibilidade ENUM('Publico', 'Privado') NOT NULL DEFAULT 'Publico',
    rec_foto VARCHAR(500) DEFAULT NULL,
    rec_data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_receita_autor FOREIGN KEY (rec_id_autor) REFERENCES Utilizador(uti_id_utilizador) ON DELETE CASCADE
);

-- Passos das Receitas (pso)
CREATE TABLE Passo (
    pso_id_passo INT AUTO_INCREMENT PRIMARY KEY,
    pso_id_receita INT NOT NULL,
    pso_ordem INT NOT NULL,
    pso_instrucoes TEXT NOT NULL,
    pso_duracao_min INT DEFAULT NULL,
    CONSTRAINT fk_passo_receita FOREIGN KEY (pso_id_receita) REFERENCES Receitas(rec_id_receita) ON DELETE CASCADE,
    UNIQUE KEY uk_receita_ordem (pso_id_receita, pso_ordem)
);

-- Ingredientes e Lista de Ingredientes (ing, lst)
CREATE TABLE Ingrediente (
    ing_id_ingrediente INT AUTO_INCREMENT PRIMARY KEY,
    ing_nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE ListaIngredientes (
    lst_id_receita INT NOT NULL,
    lst_id_ingrediente INT NOT NULL,
    lst_quantidade DECIMAL(10, 2) NOT NULL,
    lst_unidade VARCHAR(30) NOT NULL,
    lst_nota VARCHAR(150) DEFAULT NULL,
    PRIMARY KEY (lst_id_receita, lst_id_ingrediente),
    CONSTRAINT fk_list_receita FOREIGN KEY (lst_id_receita) REFERENCES Receitas(rec_id_receita) ON DELETE CASCADE,
    CONSTRAINT fk_list_ingrediente FOREIGN KEY (lst_id_ingrediente) REFERENCES Ingrediente(ing_id_ingrediente) ON DELETE RESTRICT
);

-- Categoria de Receitas (cat, rca)
CREATE TABLE Categoria (
    cat_id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    cat_nome VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE Receita_Categoria (
    rca_id_receita INT NOT NULL,
    rca_id_categoria INT NOT NULL,
    PRIMARY KEY (rca_id_receita, rca_id_categoria),
    CONSTRAINT fk_rc_receita FOREIGN KEY (rca_id_receita) REFERENCES Receitas(rec_id_receita) ON DELETE CASCADE,
    CONSTRAINT fk_rc_categoria FOREIGN KEY (rca_id_categoria) REFERENCES Categoria(cat_id_categoria) ON DELETE CASCADE
);

-- Avaliações das Receitas e Favoritos (ava, fav)
CREATE TABLE Avaliacoes (
    ava_id_avaliacao INT AUTO_INCREMENT PRIMARY KEY,
    ava_id_utilizador INT NOT NULL,
    ava_id_receita INT NOT NULL,
    ava_classificacao INT NOT NULL CHECK (ava_classificacao BETWEEN 1 AND 5),
    ava_data DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_aval_utilizador FOREIGN KEY (ava_id_utilizador) REFERENCES Utilizador(uti_id_utilizador) ON DELETE CASCADE,
    CONSTRAINT fk_aval_receita FOREIGN KEY (ava_id_receita) REFERENCES Receitas(rec_id_receita) ON DELETE CASCADE,
    UNIQUE KEY uk_aval_user_receita (ava_id_utilizador, ava_id_receita)
);

CREATE TABLE Favoritos (
    fav_id_utilizador INT NOT NULL,
    fav_id_receita INT NOT NULL,
    fav_data_added DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (fav_id_utilizador, fav_id_receita),
    CONSTRAINT fk_fav_utilizador FOREIGN KEY (fav_id_utilizador) REFERENCES Utilizador(uti_id_utilizador) ON DELETE CASCADE,
    CONSTRAINT fk_fav_receita FOREIGN KEY (fav_id_receita) REFERENCES Receitas(rec_id_receita) ON DELETE CASCADE
);

-- Coleção e Coleções de Receitas (col, cre)
CREATE TABLE Colecao (
    col_id_colecao INT AUTO_INCREMENT PRIMARY KEY,
    col_id_utilizador INT NOT NULL,
    col_nome VARCHAR(100) NOT NULL,
    col_data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_colecao_utilizador FOREIGN KEY (col_id_utilizador) REFERENCES Utilizador(uti_id_utilizador) ON DELETE CASCADE
);

CREATE TABLE Colecao_Receitas (
    cre_id_colecao INT NOT NULL,
    cre_id_receita INT NOT NULL,
    PRIMARY KEY (cre_id_colecao, cre_id_receita),
    CONSTRAINT fk_colectrec_colecao FOREIGN KEY (cre_id_colecao) REFERENCES Colecao(col_id_colecao) ON DELETE CASCADE,
    CONSTRAINT fk_colectrec_receita FOREIGN KEY (cre_id_receita) REFERENCES Receitas(rec_id_receita) ON DELETE CASCADE
);

-- Listas de Compras e Itens (lco, cit)
CREATE TABLE ListaCompras (
    lco_id_lista INT AUTO_INCREMENT PRIMARY KEY,
    lco_id_utilizador INT NOT NULL,
    lco_data_criacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_lista_utilizador FOREIGN KEY (lco_id_utilizador) REFERENCES Utilizador(uti_id_utilizador) ON DELETE CASCADE
);

CREATE TABLE ComprasItems (
    cit_id_item INT AUTO_INCREMENT PRIMARY KEY,
    cit_id_lista INT NOT NULL,
    cit_id_ingrediente INT NOT NULL,
    cit_quantidade DECIMAL(10, 2) NOT NULL,
    cit_check_comprado BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_comprItem_lista FOREIGN KEY (cit_id_lista) REFERENCES ListaCompras(lco_id_lista) ON DELETE CASCADE,
    CONSTRAINT fk_comprItem_ingrediente FOREIGN KEY (cit_id_ingrediente) REFERENCES Ingrediente(ing_id_ingrediente) ON DELETE CASCADE
);

-- Receitas com o username do autor views
CREATE OR REPLACE VIEW vw_receitas_com_autor AS
SELECT 
    r.rec_id_receita,
    r.rec_id_autor,
    u.uti_username,
    u.uti_nome,
    r.rec_titulo,
    r.rec_descricao,
    r.rec_tempo_preparacao,
    r.rec_tempo_forno,
    r.rec_dificuldade,
    r.rec_visibilidade,
    r.rec_foto,
    r.rec_data_criacao
FROM Receitas r
INNER JOIN Utilizador u ON r.rec_id_autor = u.uti_id_utilizador
WHERE r.rec_visibilidade = 'Publico';

-- Receitas criadas nos últimos 7 dias
CREATE OR REPLACE VIEW vw_receitas_ultima_semana AS
SELECT *
FROM receitas
WHERE rec_data_criacao >= NOW() - INTERVAL 7 DAY
  AND rec_data_criacao <= NOW()
ORDER BY rec_data_criacao DESC;