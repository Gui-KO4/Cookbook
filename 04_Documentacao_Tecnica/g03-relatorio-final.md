---
title: "CookBook – Relatório Final"
---

# CookBook – Relatório Final

**Universidade Europeia – IADE, Faculdade de Design, Tecnologia e Comunicação**
Licenciatura em Engenharia Informática · 3.º semestre · 2026/2027 · Projeto Multidisciplinar · Grupo 3

**Repositório:** <https://github.com/Gui-KO4/Cookbook>

| Elemento | N.º de estudante |
|---|---|
| André Maleitas | 20251381 |
| Guilherme Soares | 20252152 |
| Henrique Metelo | 20252138 |
| Leandro Santos | 20252147 |

**Palavras-chave:** aplicação móvel, receitas, culinária, lista de compras, geolocalização, Flutter, Node.js, MySQL, REST.

## 1. Contribuição de cada elemento (%)

Cada linha soma 100%.

| Tarefa principal | André | Guilherme | Henrique | Leandro | Total |
|---|---|---|---|---|---|
| Proposta, WBS, Gantt e documentação | 15% | 35% | 15% | 35% | 100% |
| Mockups, UX e guia de estilo (Figma) | 15% | 15% | 55% | 15% | 100% |
| Base de dados (ER, create/populate/queries) | 10% | 25% | 10% | 55% | 100% |
| Servidor REST (Node.js, JWT, rotas e modelos) | 20% | 20% | 20% | 20% | 100% |
| App: autenticação (login/registo) | 70% | 10% | 10% | 10% | 100% |
| App: feed, detalhe de receita, avaliações e favoritos | 20% | 20% | 20% | 20% | 100% |
| App: lista de compras e mapa de lojas | 3.33% | 3.33% | 3.33% | 90% | 100% |
| App: perfil, navegação e "O meu CookBook" | 20% | 20% | 20% | 20% | 100% |

## 2. Descrição da aplicação e problema

O CookBook é uma aplicação móvel para **gerir e partilhar receitas culinárias**. O utilizador explora receitas da comunidade, avalia-as, guarda favoritos e envia os ingredientes de uma receita para uma **lista de compras**. Um **mapa** mostra supermercados e lojas próximas.

O problema: planear refeições com pouco tempo leva a compras redundantes, desperdício alimentar e repetição de pratos. As aplicações existentes têm interfaces datadas e pouca interação social.

## 3. Objetivos e motivação

1. Catalogar e partilhar receitas, com controlo de visibilidade (pública/privada).
2. Ligar cada receita a uma lista de compras, reduzindo compras desnecessárias.
3. Ajudar o utilizador a encontrar lojas perto de si.
4. Integrar as competências do semestre: app Flutter, API REST, base de dados relacional, usabilidade e redes.

A motivação é económica e ambiental: poupar dinheiro e reduzir o desperdício doméstico, com uma experiência simples e comunitária.

## 4. Público-alvo

Famílias e jovens adultos com pouco tempo, interessados em cozinhar, descobrir receitas e organizar as compras. Não é exigida experiência culinária.

## 5. Pesquisa de mercado

| Aplicação | Pontos fortes | Limitações face ao CookBook |
|---|---|---|
| Paprika | Gestão de receitas e listas, sincronização | Interface datada; sem comunidade |
| Cookpad | Grande comunidade | Foco na partilha; pouco apoio às compras |
| Crouton | Importação de receitas, modo de cozinha | Social reduzido |
| Cookidoo | Receitas oficiais e guiadas | Ligado ao ecossistema Bimby |
| Tasty | Conteúdo em vídeo | Sem gestão pessoal nem lista de compras integrada |

O CookBook distingue-se por juntar numa só app receitas sociais, lista de compras e mapa de lojas.

## 6. Solução implementada

### 6.1 Descrição genérica

A solução tem três camadas: **app Flutter/Dart** (MVC), **servidor Node.js/Express** com API REST e **base de dados MySQL**. A app autentica-se com JWT, consome a API e usa ainda a API externa Geoapify para localizar lojas.

### 6.2 Enquadramento nas Unidades Curriculares

| UC | Contributo no projeto |
|---|---|
| Projeto de Desenvolvimento Móvel | Gestão ágil, GitHub Projects, relatórios e apresentações |
| Programação de Dispositivos Móveis | App Flutter (ecrãs, navegação, controladores, modelos) e servidor Node.js REST |
| Bases de Dados | Modelo ER, `create.sql`, `populate.sql`, `queries.sql`, vistas |
| Redes e Comunicação de Dados | Arquitetura cliente-servidor, HTTP/REST, CORS, JWT |
| Interfaces e Usabilidade | Pesquisa de utilizador, mockups Figma, guia de estilo |
| Matemática Discreta | Média das avaliações de cada receita, calculada a partir da base de dados (`AVG`); confirmar com os docentes se cumpre o requisito de método numérico (ver secção 9) |

### 6.3 Requisitos técnicos finais

**Funcionais implementados:** registo e login; criação de receitas (ingredientes, passos e detalhes, com imagem); feed com pesquisa e filtros; detalhe com ingredientes e passos; avaliação 1–5 com média por receita; favoritos; lista de compras (adicionar a partir da receita, marcar, apagar, limpar); mapa de lojas por categoria com localização GPS; perfil com edição da bio; API para criar/editar/eliminar receitas, passos e ingredientes.

**Não funcionais:** palavras-passe com hash bcrypt; tokens JWT (1 dia) em `flutter_secure_storage`; validação de permissões por autor/administrador; integridade referencial com chaves estrangeiras; dados fictícios (RGPD: só são guardados username, email e bio).

### 6.4 Arquitetura da solução

![Arquitetura](../02_Imagens/arquitetura.png)

A app segue **MVC**: `screens/` e `widgets/` (View), `Controllers/` (pedidos HTTP) e `Models/` (`fromJson`). No servidor, `routes/` recebem os pedidos, `middleware/auth.js` valida o JWT e `models/` executam o SQL com `mysql2` (consultas parametrizadas).

### 6.5 Tecnologias utilizadas

| Camada | Tecnologia |
|---|---|
| App móvel | Flutter, Dart, `http`, `flutter_map`, `latlong2`, `flutter_secure_storage` |
| Servidor | Node.js, Express 5, `mysql2`, `bcryptjs`, `jsonwebtoken`, `cors`, `dotenv` |
| Base de dados | MySQL 8 (MAMP) |
| API externa | Geoapify Places |
| Gestão e design | Git/GitHub, GitHub Projects, Figma |

### 6.6 Casos de utilização (atualizados)

| Caso | Ator | Fluxo resumido | Estado |
|---|---|---|---|
| **UC1 (core) – Criar receita** | Autenticado | Escolher ingredientes → escrever passos → preencher detalhes → criar | **Implementado** |
| UC2 – Consultar receita | Autenticado | Abrir feed → escolher receita → ver ingredientes e passos | **Implementado** (com pesquisa e filtros) |
| UC3 – Lista de compras | Autenticado | Abrir receita → adicionar ingredientes → abrir perfil/lista → marcar itens | **Implementado** |
| UC4 – Avaliar e favoritar | Autenticado | Abrir receita → tocar nas estrelas → marcar favorito | **Implementado** |
| UC5 – Encontrar lojas | Autenticado | Abrir mapa → escolher categoria → pesquisar na zona → ver detalhes da loja | **Implementado** |

<div style="page-break-before: always"></div>

### 6.7 Diagrama de classes

![Diagrama de classes](../02_Imagens/diagrama_classes.png)

Os **controladores** (`lib/Controllers`) são classes com métodos estáticos que fazem os pedidos HTTP e devolvem modelos:

| Controlador | Responsabilidade |
|---|---|
| `AuthService` | Sessão: guarda token, id e username; cabeçalhos `Authorization`; logout |
| `ReceitaService` | Listar receitas públicas, por utilizador, por id; contar novas |
| `StepsController`, `RecipeIngredientsController` | CRUD de passos e de ingredientes de receita |
| `RatingsController`, `FavoritesController` | Avaliações (média, guardar, remover) e favoritos (alternar) |
| `ShoppingListController` | Ler lista, adicionar ingredientes de uma receita, atualizar, apagar, limpar |
| `MapStoreController` | Pesquisar lojas na Geoapify por categoria, centro e raio (3 km) |

### 6.8 Dicionário de dados (modelo ER)

A base de dados `CookBook` tem **13 tabelas** (Utilizador, Receitas, Passo, Ingrediente, ListaIngredientes, Categoria, Receita_Categoria, Avaliacoes, Favoritos, Colecao, Colecao_Receitas, ListaCompras, ComprasItems, das quais ListaIngredientes, Receita_Categoria, Favoritos e Colecao_Receitas são tabelas de associação) e **2 vistas** (`vw_receitas_com_autor`, `vw_receitas_ultima_semana`). Detalhe completo no anexo [`g03-dicionario-dados.md`](g03-dicionario-dados.md).

![Modelo ER](../02_Imagens/er_modelo.png)

### 6.9 Guia de dados (BD de exemplo)

A base de exemplo, fictícia, tem 13 utilizadores, 17 categorias, 71 ingredientes, 32 receitas (29 públicas e 3 privadas), 123 passos, 216 linhas de ingredientes, 181 avaliações, 62 favoritos, 9 coleções e 6 listas de compras com 44 itens. O ficheiro `queries.sql` reúne consultas por utilizador, lista de compras, ingredientes, receitas (média de avaliações, filtros por categoria/tempo/dificuldade, top 5, últimos 7 dias) e favoritos/coleções. Ver o anexo do dicionário de dados.

### 6.10 Documentação REST

A API tem **41 endpoints** em 9 recursos (utilizadores, receitas, passos, ingredientes de receita, ingredientes, avaliações, favoritos, lista de compras, categorias). Documentação completa em [`g03-rest-api.md`](g03-rest-api.md).

### 6.11 Manual do utilizador

Disponível em [`g03-manual-utilizador.md`](g03-manual-utilizador.md).

### 6.12 Interfaces

![Mockups Figma: registo, login, feed, filtros, lista de compras e mapa](../02_Imagens/mockups_resumo.png)

## 7. Planeamento e calendarização final

As três entregas decorreram em: **02/10/2026** (proposta, mockups, requisitos), **06/11/2026** (protótipo com servidor, BD e app) e **11/12/2026** (versão final). O trabalho foi acompanhado no GitHub Projects (gráfico abaixo), com ramos individuais integrados no ramo `dev-leo`.

![Gantt](../02_Imagens/grafico_gantt.png)

| Período | Trabalho realizado |
|---|---|
| Out. 2026 | Proposta, WBS, Gantt, mockups; feed, navbar e primeiras rotas |
| Nov. 2026 | Servidor e ligação à BD; login/registo; lista de compras; mapa de lojas; criação de receitas e filtros |
| Dez. 2026 | Autenticação JWT e rotas protegidas; perfil; avaliações e favoritos; ajustes à BD pedidos pelos docentes |

## 8. Segurança e RGPD

São tratados apenas dados mínimos (username, email, bio) e **fictícios**. As palavras-passe são guardadas com bcrypt, o token JWT fica em armazenamento seguro do dispositivo e as rotas validam o utilizador. A chave da API Geoapify e o segredo JWT ficam em `.env`, fora do repositório.

## 9. Auto-avaliação (face à proposta inicial)

**O que foi feito e cumpre a proposta**

- Arquitetura Flutter + Node.js REST + MySQL, com MVC e separação em módulos.
- Autenticação, criação de receitas, feed com pesquisa e filtros, detalhe de receita, avaliações com média, favoritos, lista de compras, mapa de lojas com GPS e perfil.
- Upload de imagens das receitas.
- Modelo relacional com restrições de integridade, vistas, scripts SQL e base de exemplo com 32 receitas.
- Guia de estilo e pesquisa de utilizador concluídos.

**O que não foi feito (e porquê)**

- **Comentários:** prometidos na proposta; não foram implementados. Os "likes" da proposta correspondem aos favoritos, que estão feitos.
- **Coleções:** existem na BD e nas queries, mas sem rotas nem ecrãs. As categorias têm rota e controlador e servem os filtros.
- **"O meu CookBook":** [confirmar] se ainda mostra cartões de exemplo fixos em vez de dados reais.
- **Comparador de preços:** objetivo opcional; não foi investigado.
- **Matemática Discreta:** a média de avaliações por receita é calculada na base de dados. [Confirmar com os docentes de Matemática Discreta se isto satisfaz o requisito de aplicar pelo menos um método numérico (Bisseção, Newton, Jacobi, integração numérica ou Monte Carlo).]

**Trabalho feito a mais ou alterado**

- Autenticação com JWT e controlo de permissões (não detalhado na proposta).
- Avaliações com média, favoritos e contador de receitas novas.
- Mapa com API Geoapify em vez de um serviço de mapas genérico.

**Limitações técnicas conhecidas:** os endpoints `PATCH/DELETE /shopping-list/:itemId` não verificam o dono do item; CORS aberto (`*`); as palavras-passe de teste estão em texto simples mas o servidor valida com bcrypt; `JWT_SECRET` falta no guia `Env-Format.md`.

## 10. Bibliografia

- Dart Dev. (s.d.). *Dart documentation*. <https://dart.dev/guides>
- Flutter Dev. (s.d.). *Flutter documentation*. Google. <https://docs.flutter.dev/>
- Geoapify. (s.d.). *Places API*. <https://www.geoapify.com/places-api>
- GitHub. (s.d.). *GitHub Projects documentation*. <https://docs.github.com/en/issues/planning-and-tracking-with-projects>
- MySQL. (2024). *MySQL 8.0 Reference Manual*. Oracle. <https://dev.mysql.com/doc/refman/8.0/en/>
- Node.js. (s.d.). *Node.js documentation*. OpenJS Foundation. <https://nodejs.org/docs/latest/api/>
- Bocoup. (s.d.). *Documenting your API*. <https://bocoup.com/blog/documenting-your-api>
- Cookidoo (<https://cookidoo.pt/>), Cookpad (<https://cookpad.com/pt>), Paprika (<https://www.paprikaapp.com/>), Tasty (<https://tasty.co/>).
