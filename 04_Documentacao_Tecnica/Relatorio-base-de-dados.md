# CookBook – Documentação da Base de Dados

IADE – Licenciatura em Engenharia Informática | Universidade Europeia
Projeto: Projeto Mobile – CookBook (Grupo 3)
Repositório: [https://github.com/Gui-KO4/Cookbook](https://github.com/Gui-KO4/Cookbook)

---

## 1. Introdução

O CookBook é um livro de receitas digital e colaborativo, com gestor de despensa, pensado para o telemóvel e dedicado à gestão e partilha de **receitas culinárias**. Cada utilizador pode criar, catalogar e guardar as suas receitas e decidir se ficam públicas ou privadas. Há também uma vertente social, com perfis, receitas da comunidade e reações como likes, favoritos e avaliações, e ainda listas de compras geradas a partir das receitas.

### Papel da base de dados

A aplicação segue uma arquitetura cliente-servidor, e a base de dados é onde tudo fica guardado:

- **Cliente:** a aplicação móvel, feita em Flutter (Dart).
- **Servidor:** um back-end em Node.js com estrutura MVC, que fala com a aplicação através de uma API REST.
- **Base de dados:** MySQL (com MAMP), onde os dados ficam guardados de forma estruturada, com integridade e consistência.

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

| Entidade | Descrição |
|---|---|
| Passo | Guarda cada passo de preparação de uma receita e a ordem em que surge. |
| ListaIngredientes | Liga os ingredientes a uma receita e indica a quantidade de cada um. |
| Receita_Categoria | Permite que uma receita pertença a várias categorias e que uma categoria tenha várias receitas. |
| Avaliacoes | Permite aos utilizadores avaliar as receitas de outros utilizadores. |
| Favoritos | Regista as receitas que cada utilizador marcou como favoritas. |
| ListaCompras e ComprasItems | Gerem a lista de compras de cada utilizador e os ingredientes que ele lá vai colocando. |
| Colecao e Colecao_Receitas | Permitem aos utilizadores organizar as receitas em coleções personalizadas. |

---

## 2. Modelo ER

![Diagrama ER](/02_Imagens/modeloER.png)

### 2.1 Entidades e atributos

As chaves primárias aparecem a **negrito**.

| Entidade | Atributos |
|---|---|
| **Utilizador** | **id_utilizador**, nome, username, email, password_hash, foto, bio, admin_check, data_registo |
| **Receitas** | **id_receita**, id_autor, titulo, descricao, tempo_preparacao, tempo_forno, dificuldade, visibilidade, foto, data_criacao |
| **Passo** | **id_passo**, id_receita, ordem, instrucoes, duracao_min |
| **Ingrediente** | **id_ingrediente**, nome |
| **ListaIngredientes** | **id_receita**, **id_ingrediente**, quantidade, unidade, nota |
| **Categoria** | **id_categoria**, nome |
| **Receita_Categoria** | **id_receita**, **id_categoria** |
| **Avaliacoes** | **id_avaliacao**, id_utilizador, id_receita, classificacao, data |
| **Favoritos** | **id_utilizador**, **id_receita**, data_added |
| **Colecao** | **id_colecao**, id_utilizador, nome, data_criacao |
| **Colecao_Receitas** | **id_colecao**, **id_receita** |
| **ListaCompras** | **id_lista**, id_utilizador, data_criacao |
| **ComprasItems** | **id_item**, id_lista, id_ingrediente, quantidade, check_comprado |

### 2.2 Chaves primárias

As entidades principais, mais Avaliacoes, Passo, ListaCompras, Colecao e ComprasItems, têm uma chave primária própria que garante identificadores únicos:

`id_utilizador`, `id_receita`, `id_ingrediente`, `id_avaliacao`, `id_passo`, `id_lista`, `id_colecao`, `id_item`

### 2.3 Chaves estrangeiras e relações

| Tabela | Chave(s) estrangeira(s) | Referencia |
|---|---|---|
| Receitas | `id_autor` | Utilizador (`id_autor` = `id_utilizador`) |
| Passo | `id_receita` | Receitas |
| ListaIngredientes | `id_receita`, `id_ingrediente` | Receitas, Ingrediente |
| Receita_Categoria | `id_receita`, `id_categoria` | Receitas, Categoria |
| Avaliacoes | `id_utilizador`, `id_receita` | Utilizador, Receitas |
| Favoritos | `id_utilizador`, `id_receita` | Utilizador, Receitas |
| Colecao | `id_utilizador` | Utilizador |
| Colecao_Receitas | `id_colecao`, `id_receita` | Colecao, Receitas |
| ListaCompras | `id_utilizador` | Utilizador |
| ComprasItems | `id_lista`, `id_ingrediente` | ListaCompras, Ingrediente |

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

| Coluna | Tipo |
|---|---|
| id_utilizador (PK) | INT |
| nome | VARCHAR(100) |
| username | VARCHAR(50) |
| email | VARCHAR(150) |
| password_hash | VARCHAR(255) |
| foto | VARCHAR(500) |
| bio | TEXT |
| admin_check | BOOLEAN |
| data_registo | DATETIME |

### Receitas

| Coluna | Tipo |
|---|---|
| id_receita (PK) | INT |
| id_autor (FK) | INT |
| titulo | VARCHAR(150) |
| descricao | TEXT |
| tempo_preparacao | INT |
| tempo_forno | INT |
| dificuldade | ENUM |
| visibilidade | ENUM |
| foto | VARCHAR(500) |
| data_criacao | DATETIME |

### Passo

| Coluna | Tipo |
|---|---|
| id_passo (PK) | INT |
| id_receita (FK) | INT |
| ordem | INT |
| instrucoes | TEXT |
| duracao_min | INT |

### Ingrediente

| Coluna | Tipo |
|---|---|
| id_ingrediente (PK) | INT |
| nome | VARCHAR(100) |

### ListaIngredientes

| Coluna | Tipo |
|---|---|
| id_receita (PK, FK) | INT |
| id_ingrediente (PK, FK) | INT |
| quantidade | DECIMAL(10,2) |
| unidade | VARCHAR(30) |
| nota | VARCHAR(150) |

### Categoria

| Coluna | Tipo |
|---|---|
| id_categoria (PK) | INT |
| nome | VARCHAR(80) |

### Receita_Categoria

| Coluna | Tipo |
|---|---|
| id_receita (PK, FK) | INT |
| id_categoria (PK, FK) | INT |

### Avaliacoes

| Coluna | Tipo |
|---|---|
| id_avaliacao (PK) | INT |
| id_utilizador (FK) | INT |
| id_receita (FK) | INT |
| classificacao | INT |
| data | DATETIME |

### Favoritos

| Coluna | Tipo |
|---|---|
| id_utilizador (FK) | INT |
| id_receita (FK) | INT |
| data_added | DATETIME |

### Colecao

| Coluna | Tipo |
|---|---|
| id_colecao (PK) | INT |
| id_utilizador (FK) | INT |
| nome | VARCHAR(100) |
| data_criacao | DATETIME |

### Colecao_Receitas

| Coluna | Tipo |
|---|---|
| id_colecao (PK) | INT |
| id_receita (FK) | INT |

### ListaCompras

| Coluna | Tipo |
|---|---|
| id_lista (PK) | INT |
| id_utilizador (FK) | INT |
| data_criacao | DATETIME |

### ComprasItems

| Coluna | Tipo |
|---|---|
| id_item (PK) | INT |
| id_lista (FK) | INT |
| id_ingrediente (FK) | INT |
| quantidade | DECIMAL |
| check_comprado | BOOLEAN |

> **Ainda por fazer (segundo o relatório):** descrever, para cada tabela, o atributo, o tipo, as restrições (PK, FK, UNIQUE, NOT NULL, DEFAULT) e uma descrição. Por agora o dicionário só tem a coluna e o tipo, e os valores das colunas ENUM não estão definidos.

---

## 4. Guia de Dados

> **Estado: por preencher.** No relatório, esta secção ("Guia de dados (BD exemplo)") está marcada como tarefa da 2.ª entrega: um esboço da estrutura dos dados de exemplo do `populate.sql` (quantos utilizadores, receitas, ingredientes, etc.). Como ainda não está definido, não consta aqui.

O que o relatório já diz sobre os dados:

- Os dados de exemplo são carregados pelo `populate.sql`, e a base de dados é criada pelo `create.sql`.
- Os dados de teste e de povoamento são fictícios ou simulados (RGPD).