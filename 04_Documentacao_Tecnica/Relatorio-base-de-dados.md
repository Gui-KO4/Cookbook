# CookBook – Documentação da Base de Dados

IADE – Licenciatura em Engenharia Informática | Universidade Europeia
Projeto: Projeto Mobile – CookBook (Grupo 3)
Repositório: [https://github.com/Gui-KO4/Cookbook](https://github.com/Gui-KO4/Cookbook)

---

## 1. Introdução

O CookBook é um livro de receitas digital e colaborativo, com gestor de despensa, pensado para o telemóvel e dedicado à gestão e partilha de **receitas culinárias**. Cada utilizador pode criar, catalogar e guardar as suas receitas e decidir se ficam públicas ou privadas. Há também uma vertente social, com perfis, receitas da comunidade e reações como likes, favoritos e avaliações, e ainda listas de compras geradas a partir das receitas.

### Papel da base de dados

A aplicação segue uma arquitetura cliente-servidor, e a base de dados é onde tudo fica guardado:

- **Cliente:**  Flutter (Dart).
- **Servidor:** Node.js ,MVC, API REST.
- **Base de dados:** MySQL, MAMP.

### Ficheiros da base de dados

Os ficheiros da base de dados estão no GitHub do projeto:

- `create.sql` – cria a base de dados
- `populate.sql` – povoa a base de dados com dados de exemplo
- `queries.sql` – tem as queries

Os dados usados nos testes e para encher a base de dados são fictícios ou simulados, tendo em conta o RGPD.

### Enquadramento no projeto

- **Unidade curricular:** Bases de Dados, com o professor Miguel Boavida, onde se trabalha a criação e utilização da base de dados MySQL.
- **WBS (ponto 1.3):** diagrama ER e dicionário de dados (1.3.1), e scripts de criação, povoamento e queries (1.3.2).
- **Marco M2 (06/11/2026):** protótipo funcional com os scripts SQL e o dicionário de dados.

### Entidades principais

| Entidade | Descrição |
|---|---|
| Utilizador | Guarda as credenciais e os dados de perfil de quem usa a aplicação. |
| Receitas | Guarda os dados de cada receita. |
| Ingrediente | Catálogo com os ingredientes disponíveis na base de dados. Serve de base tanto para as receitas como para as listas de compras. |
| Categoria | Agrupamentos para classificar as receitas, que também permitem filtrar por categoria. |

### Entidades associativas

---

## 2. Modelo ER

![Diagrama ER](/02_Imagens/modeloER.png)

### 2.1 Entidades e atributos

As chaves primárias aparecem a **negrito**.

| Entidade | Atributos |
|---|---|
| **Utilizador** | **uti_id_utilizador**, uti_nome, uti_username, uti_email, uti_password_hash, uti_foto, uti_bio, uti_admin_check, uti_data_registo |
| **Receitas** | **rec_id_receita**, uti_id_autor, rec_titulo, rec_descricao, rec_tempo_preparacao, rec_tempo_forno, rec_dificuldade, rec_visibilidade, rec_foto, rec_data_criacao |
| **Passo** | **pas_id_passo**, rec_id_receita, pas_ordem, pas_instrucoes, pas_duracao_min |
| **Ingrediente** | **ing_id_ingrediente**, ing_nome |
| **ListaIngredientes** | **rec_id_receita**, **ing_id_ingrediente**, lis_quantidade, lis_unidade, lis_nota |
| **Categoria** | **cat_id_categoria**, cat_nome |
| **Receita_Categoria** | **rec_id_receita**, **cat_id_categoria** |
| **Avaliacoes** | **ava_id_avaliacao**, uti_id_utilizador, rec_id_receita, ava_classificacao, ava_data |
| **Favoritos** | **uti_id_utilizador**, **rec_id_receita**, fav_data_added |
| **Colecao** | **col_id_colecao**, uti_id_utilizador, col_nome, col_data_criacao |
| **Colecao_Receitas** | **col_id_colecao**, **rec_id_receita** |
| **ListaCompras** | **lis_id_lista**, uti_id_utilizador, lis_data_criacao |
| **ComprasItems** | **com_id_item**, lis_id_lista, ing_id_ingrediente, com_quantidade, com_check_comprado |

### 2.2 Chaves primárias

As entidades principais, mais Avaliacoes, Passo, ListaCompras, Colecao e ComprasItems, têm uma chave primária própria que garante identificadores únicos:

`uti_id_utilizador`, `rec_id_receita`, `ing_id_ingrediente`, `ava_id_avaliacao`, `pas_id_passo`, `lis_id_lista`, `col_id_colecao`, `com_id_item`

### 2.3 Chaves estrangeiras e relações

| Tabela | Chave(s) estrangeira(s) | Referencia |
|---|---|---|
| Receitas | `uti_id_autor` | Utilizador (`uti_id_autor` = `uti_id_utilizador`) |
| Passo | `rec_id_receita` | Receitas |
| ListaIngredientes | `rec_id_receita`, `ing_id_ingrediente` | Receitas, Ingrediente |
| Receita_Categoria | `rec_id_receita`, `cat_id_categoria` | Receitas, Categoria |
| Avaliacoes | `uti_id_utilizador`, `rec_id_receita` | Utilizador, Receitas |
| Favoritos | `uti_id_utilizador`, `rec_id_receita` | Utilizador, Receitas |
| Colecao | `uti_id_utilizador` | Utilizador |
| Colecao_Receitas | `col_id_colecao`, `rec_id_receita` | Colecao, Receitas |
| ListaCompras | `uti_id_utilizador` | Utilizador |
| ComprasItems | `lis_id_lista`, `ing_id_ingrediente` | ListaCompras, Ingrediente |

### 2.4 Diagramas relacionados

Modelo de domínio, que consta do capítulo de arquitetura do relatório:

![Modelo de Domínio](/02_Imagens/ModeloDominio_CookBook.png)

Diagrama de classes. No relatório, o diagrama conceptual (focado nas entidades e nas relações entre elas) ainda está pendente para a 2.ª entrega:

![Diagrama de Classes](/02_Imagens/diagrama_classes.png)

### 2.5 Alterações pendentes ao modelo

> **Ainda por fazer (segundo o relatório):**
> - **Tabela de despensa:** para o RF03 (sugestão por validade) é preciso uma tabela de despensa, por exemplo `Despensa: id_utilizador, id_ingrediente, quantidade, data_validade`.
> - **Tabela de comentários:** o RF05 fala em comentários, mas ainda não existe uma tabela para eles, por exemplo `Comentarios`.
> - É preciso atualizar o diagrama ER e o `create.sql` em conformidade.

---

## 3. Dicionário de Dados

### Utilizador

Guarda as credenciais e os dados de perfil de quem usa a aplicação.

| Coluna | Tipo |
|---|---|
| uti_id_utilizador (PK) | INT |
| uti_nome | VARCHAR(100) |
| uti_username | VARCHAR(50) |
| uti_email | VARCHAR(150) |
| uti_password_hash | VARCHAR(255) |
| uti_foto | VARCHAR(500) |
| uti_bio | TEXT |
| uti_admin_check | BOOLEAN |
| uti_data_registo | DATETIME |

obs:

### Receitas

Guarda os dados de cada receita.

| Coluna | Tipo |
|---|---|
| rec_id_receita (PK) | INT |
| uti_id_autor (FK) | INT |
| rec_titulo | VARCHAR(150) |
| rec_descricao | TEXT |
| rec_tempo_preparacao | INT |
| rec_tempo_forno | INT |
| rec_dificuldade | ENUM |
| rec_visibilidade | ENUM |
| rec_foto | VARCHAR(500) |
| rec_data_criacao | DATETIME |

obs:

### Passo

Guarda cada passo de preparação de uma receita e a ordem em que surge.

| Coluna | Tipo |
|---|---|
| pas_id_passo (PK) | INT |
| rec_id_receita (FK) | INT |
| pas_ordem | INT |
| pas_instrucoes | TEXT |
| pas_duracao_min | INT |

obs:

### Ingrediente

Catálogo com os ingredientes disponíveis na base de dados. Serve de base tanto para as receitas como para as listas de compras.

| Coluna | Tipo |
|---|---|
| ing_id_ingrediente (PK) | INT |
| ing_nome | VARCHAR(100) |

obs:

### ListaIngredientes

Liga os ingredientes a uma receita e indica a quantidade de cada um.

| Coluna | Tipo |
|---|---|
| rec_id_receita (PK, FK) | INT |
| ing_id_ingrediente (PK, FK) | INT |
| lis_quantidade | DECIMAL(10,2) |
| lis_unidade | VARCHAR(30) |
| lis_nota | VARCHAR(150) |

obs:

### Categoria

Agrupamentos para classificar as receitas, que também permitem filtrar por categoria.

| Coluna | Tipo |
|---|---|
| cat_id_categoria (PK) | INT |
| cat_nome | VARCHAR(80) |

obs:

### Receita_Categoria

Permite que uma receita esteja em várias categorias e que uma categoria tenha várias receitas.

| Coluna | Tipo |
|---|---|
| rec_id_receita (PK, FK) | INT |
| cat_id_categoria (PK, FK) | INT |

obs:

### Avaliacoes

Permite aos utilizadores avaliar as receitas de outros utilizadores.

| Coluna | Tipo |
|---|---|
| ava_id_avaliacao (PK) | INT |
| uti_id_utilizador (FK) | INT |
| rec_id_receita (FK) | INT |
| ava_classificacao | INT |
| ava_data | DATETIME |

obs:

### Favoritos

Regista as receitas que cada utilizador marcou como favoritas.

| Coluna | Tipo |
|---|---|
| uti_id_utilizador (FK) | INT |
| rec_id_receita (FK) | INT |
| fav_data_added | DATETIME |

obs:

### Colecao

Guarda as coleções personalizadas em que cada utilizador organiza as suas receitas.

| Coluna | Tipo |
|---|---|
| col_id_colecao (PK) | INT |
| uti_id_utilizador (FK) | INT |
| col_nome | VARCHAR(100) |
| col_data_criacao | DATETIME |

obs:

### Colecao_Receitas

Liga as receitas às coleções a que pertencem.

| Coluna | Tipo |
|---|---|
| col_id_colecao (PK) | INT |
| rec_id_receita (FK) | INT |

obs:

### ListaCompras

Guarda a lista de compras de cada utilizador.

| Coluna | Tipo |
|---|---|
| lis_id_lista (PK) | INT |
| uti_id_utilizador (FK) | INT |
| lis_data_criacao | DATETIME |

obs:

### ComprasItems

Guarda os ingredientes que o utilizador coloca na lista de compras.

| Coluna | Tipo |
|---|---|
| com_id_item (PK) | INT |
| lis_id_lista (FK) | INT |
| ing_id_ingrediente (FK) | INT |
| com_quantidade | DECIMAL |
| com_check_comprado | BOOLEAN |

obs:

> **Ainda por fazer (segundo o relatório):** descrever, para cada tabela, o atributo, o tipo, as restrições (PK, FK, UNIQUE, NOT NULL, DEFAULT) e uma descrição. Por agora o dicionário só tem a coluna e o tipo, e os valores das colunas ENUM não estão definidos.

---

## 4. Guia de Dados
 
Este guia descreve os dados de exemplo carregados pelo `populate.sql` (depois de a base de dados ser criada pelo `create.sql`): o que existe em cada tabela, como os dados se relacionam e que convenções seguem. Todos os dados são fictícios ou simulados, tendo em conta o RGPD.
 
### 4.1 Visão geral
 
| Tabela | Registos | O que contém |
|---|---|---|
| Utilizador | 10 | 1 administrador e 9 utilizadores normais. |
| Categoria | 12 | Categorias para classificar as receitas. |
| Ingrediente | 73 | Catálogo de ingredientes, todos usados em pelo menos uma receita. |
| Receitas | 34 | Receitas de 5 autores, 31 públicas e 3 privadas. |
| Passo | 158 | Entre 4 e 6 passos por receita. |
| ListaIngredientes | 236 | Entre 4 e 10 ingredientes por receita. |
| Receita_Categoria | 65 | Categorias de cada receita (uma receita pode ter até 3). |
| Avaliacoes | 155 | Avaliações de 1 a 5 a receitas públicas de outros utilizadores. |
| Favoritos | 41 | Receitas públicas marcadas como favoritas. |
| Colecao | 8 | Coleções personalizadas dos utilizadores. |
| Colecao_Receitas | 29 | Receitas que pertencem a cada coleção. |
| ListaCompras | 5 | Listas de compras de 5 utilizadores. |
| ComprasItems | 37 | Ingredientes de cada lista de compras. |
 
### 4.2 Convenções dos dados
 
- **Identificadores:** os ids são inteiros sequenciais a partir de 1 em cada tabela, inseridos de forma explícita.
- **Receitas por id:** 1 a 15 são da Maria, 16 a 30 do Tiago, 31 e 32 da Joana, 33 da Inês e 34 da Beatriz.
- **Dificuldade (`rec_dificuldade`):** `Facil`, `Medio` ou `Dificil`.
- **Visibilidade (`rec_visibilidade`):** `Publico` ou `Privado`.
- **Tempos:** `rec_tempo_preparacao` e `rec_tempo_forno` estão em minutos. A preparação vai de 10 a 60 e o forno de 0 a 75 (0 quando a receita não usa forno).
- **Unidades (`lis_unidade`):** g, unidade, colher de sopa, ml, pitada, dente, molho, colher de chá, folha, l, kg e fatia. As mais usadas são g (88 linhas) e unidade (54 linhas).
- **Datas:** formato `AAAA-MM-DD HH:MM:SS`. Os registos vão de 2026-09-01 a 2026-10-26, as receitas de 2026-09-15 a 2026-11-22 e as avaliações e favoritos de 2026-09-21 a 2026-12-07. Cada receita, avaliação e favorito é posterior ao registo do utilizador.
- **Campos opcionais vazios (`NULL`):** `uti_foto` e `rec_foto` estão sempre vazios, `uti_bio` está vazio em 3 utilizadores, `pas_duracao_min` em 13 passos (por exemplo, o passo de servir) e `lis_nota` está preenchido só em 34 das 236 linhas.
- **Passwords:** os `uti_password_hash` são fictícios e não correspondem a nenhuma password real.
 
### 4.3 Utilizadores
 
Só dois utilizadores têm muitas receitas, e cada um tem um tipo diferente de receitas. Os restantes têm no máximo 2.
 
| Id | Nome | Receitas | Avaliações dadas | Favoritos | Coleções | Listas de compras |
|---|---|---|---|---|---|---|
| 1 | Administrador CookBook (admin) | 0 | 0 | 0 | 0 | 0 |
| 2 | Maria Fernandes | 15 | 4 | 5 | 1 | 0 |
| 3 | Tiago Almeida | 15 | 13 | 5 | 1 | 0 |
| 4 | Joana Ribeiro | 2 | 17 | 3 | 2 | 1 |
| 5 | Pedro Santos | 0 | 18 | 6 | 1 | 1 |
| 6 | Inês Carvalho | 1 | 19 | 4 | 1 | 1 |
| 7 | Rui Martins | 0 | 21 | 3 | 1 | 1 |
| 8 | Sofia Lopes | 0 | 24 | 3 | 1 | 1 |
| 9 | Miguel Ferreira | 0 | 18 | 7 | 0 | 0 |
| 10 | Beatriz Gomes | 1 | 21 | 5 | 0 | 0 |
 
### 4.4 Receitas
 
**Por autor**
 
| Autor | Receitas | Tipo de receitas | Categorias mais frequentes |
|---|---|---|---|
| Maria Fernandes | 15 | Cozinha tradicional portuguesa: sopas, carne, peixe e petiscos | Tradicional Portuguesa (9), Peixe (7), Carne (5), Sopa (3), Petisco (3) |
| Tiago Almeida | 15 | Pastelaria e sobremesas: bolos, tartes e doces | Sobremesa (11), Bolos (6), Tradicional Portuguesa (5), Pastelaria (4) |
| Joana Ribeiro | 2 | Salada de quinoa e massa à bolonhesa | Salada, Vegetariano, Massa, Carne |
| Inês Carvalho | 1 | Omelete de cogumelos | Vegetariano, Pequeno-almoço |
| Beatriz Gomes | 1 | Tosta de abacate | Pequeno-almoço, Vegetariano |
 
**Dificuldade:** 19 receitas `Facil`, 10 `Medio` e 5 `Dificil`.
 
**Receitas privadas:** são 3 e só o autor as vê: Feijoada à Transmontana (id 6, da Maria), Salame de Chocolate (id 29, do Tiago) e Omelete de Cogumelos (id 33, da Inês). Não têm avaliações, favoritos nem aparecem em coleções de outros utilizadores.
 
### 4.5 Categorias e ingredientes
 
**Categorias, por número de receitas:** Tradicional Portuguesa (14), Sobremesa (11), Peixe (7), Carne (6), Bolos (6), Vegetariano (4), Pequeno-almoço (4), Pastelaria (4), Sopa (3), Petisco (3), Salada (2) e Massa (1).
 
**Ingredientes mais usados:** Ovo (18 receitas), Açúcar (15), Azeite (14), Sal (13), Manteiga (12), Farinha (11), Cebola (10) e Alho (10).
 
Cada ingrediente é guardado uma só vez em `Ingrediente`, e a quantidade, a unidade e a nota ficam em `ListaIngredientes`, por receita. Uma receita não repete o mesmo ingrediente.
 
### 4.6 Avaliações e favoritos
 
- **Avaliações (155):** só existem em receitas públicas e nunca de um utilizador à sua própria receita. Cada utilizador avalia uma receita no máximo uma vez, e todas as receitas públicas têm pelo menos uma avaliação.
- **Distribuição das notas:** 1 estrela (3), 2 (16), 3 (26), 4 (53) e 5 estrelas (57).
- **Médias:** as receitas da Maria têm 79 avaliações com média de 3,95, e as do Tiago 70 com média de 3,96. As da Joana têm 4 avaliações e as da Beatriz 2, ambas com média de 3,5.
- **Favoritos (41):** cada utilizador, exceto o administrador, tem entre 3 e 7 favoritos, sempre receitas públicas de outros autores.
 
### 4.7 Coleções e listas de compras
 
**Coleções**
 
| Coleção | Dono | Receitas |
|---|---|---|
| Clássicos da Família | Maria Fernandes | 4 |
| Bolos de Festa | Tiago Almeida | 4 |
| Jantares de Semana | Joana Ribeiro | 4 |
| Para Convidados | Joana Ribeiro | 3 |
| Receitas Rápidas | Pedro Santos | 4 |
| Doces Preferidos | Inês Carvalho | 4 |
| Petiscos | Rui Martins | 3 |
| Pequenos-almoços | Sofia Lopes | 3 |
 
**Listas de compras:** cada lista foi criada a partir dos ingredientes de uma receita. A tabela `ComprasItems` guarda a quantidade, mas não a unidade.
 
| Dono | Data | Baseada em | Itens | Já comprados |
|---|---|---|---|---|
| Joana Ribeiro | 2026-11-20 | Massa à Bolonhesa | 8 | 4 |
| Pedro Santos | 2026-11-25 | Bifanas | 8 | 4 |
| Inês Carvalho | 2026-11-28 | Pastéis de Nata | 8 | 4 |
| Rui Martins | 2026-12-01 | Pastéis de Bacalhau | 7 | 7 |
| Sofia Lopes | 2026-12-03 | Panquecas | 6 | 2 |
 
### 4.8 Exemplo: uma receita ao longo das tabelas
 
A receita **Bacalhau à Brás** mostra como os dados se ligam:
 
- **Receitas:** `rec_id_receita` = 2, autora com `uti_id_autor` = 2 (Maria Fernandes), 40 min de preparação, sem forno, dificuldade `Medio`, `Publico`.
- **Receita_Categoria:** duas categorias, Peixe e Tradicional Portuguesa.
- **Passo (5 passos):** refogar a cebola e o alho (10 min), juntar o bacalhau (5 min), juntar a batata palha (2 min), juntar os ovos (3 min) e servir (sem duração).
- **ListaIngredientes (8 ingredientes):**
 
| Ingrediente | Quantidade | Unidade | Nota |
|---|---|---|---|
| Bacalhau | 400 | g | demolhado e desfiado |
| Batata palha | 200 | g | |
| Ovo | 6 | unidade | |
| Cebola | 2 | unidade | em meias-luas finas |
| Alho | 2 | dente | |
| Azeite | 5 | colher de sopa | |
| Azeitona preta | 12 | unidade | |
| Salsa | 1 | molho | picada |
 
- **Avaliacoes:** 6 avaliações, com média de 4,33.
- **Colecao_Receitas:** faz parte da coleção "Clássicos da Família" (`col_id_colecao` = 1).
