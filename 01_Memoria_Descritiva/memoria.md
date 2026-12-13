# Memória Descritiva – CookBook

## a) Identificação
- **Nome do projeto:** CookBook
- **Ano letivo:** 2026/2027
- **Semestre:** 3.º semestre, L-EI
- **Unidades curriculares:** Projeto de Desenvolvimento Móvel, Programação de Dispositivos Móveis, Bases de Dados, Redes e Comunicação de Dados, Interfaces e Usabilidade, Matemática Discreta
- **Docentes:** Fabio Guilherme, João Monge, Miguel Boavida, Nathan Campos, Pedro Rosa, Paula Neves, André Torcato, Ricardo Sousa

## b) Resumo
O CookBook é uma aplicação móvel multiplataforma, desenvolvida em Flutter, para gestão e partilha de receitas culinárias. O projeto nasceu da dificuldade que muitas famílias e jovens têm em planear refeições com pouco tempo, evitando compras redundantes e desperdício alimentar.

A aplicação segue a arquitetura MVC e comunica com um servidor Node.js/Express que expõe uma API REST. Os dados são guardados numa base de dados relacional MySQL, com treze tabelas e duas vistas. A autenticação usa palavras-passe com hash (bcrypt) e tokens JWT guardados em armazenamento seguro no dispositivo.

Na versão final, o utilizador pode registar-se e iniciar sessão, navegar num feed de receitas públicas, consultar o detalhe de cada receita (ingredientes, passos, classificação média), avaliar com 1 a 5 estrelas, marcar favoritos e enviar os ingredientes de uma receita para a sua lista de compras. Pode ainda gerir essa lista (marcar como comprado, remover, limpar), editar a sua bio no perfil e consultar um mapa com supermercados, centros comerciais e lojas de conveniência obtidos através da API Geoapify.

Do lado do servidor existem endpoints para criar, editar e eliminar receitas, passos e ingredientes de receita, com validação de permissões (autor ou administrador). A criação de receitas ainda não está ligada ao ecrã da aplicação, e funcionalidades planeadas como filtros no feed, comentários e comparação de preços não foram concluídas; estas limitações estão descritas na auto-avaliação do relatório final.

O projeto foi gerido com metodologia ágil, GitHub Projects, ramos por elemento da equipa e mockups em Figma, e cumpre o regime de dados fictícios exigido.

## c) Contexto
- **Problema abordado:** planeamento deficiente das refeições, desperdício alimentar e falta de inspiração culinária; aplicações existentes têm interfaces datadas e pouca componente social.
- **Motivação:** oferecer uma aplicação simples, com comunidade e apoio às compras.
- **Objetivos:** (1) catalogar e partilhar receitas com controlo de visibilidade; (2) ligar receitas a uma lista de compras; (3) localizar lojas próximas; (4) aplicar de forma integrada os conhecimentos das UCs do semestre.

## d) Processo
- **Metodologia:** ágil, com três entregas incrementais e quadro de tarefas no GitHub Projects.
- **Ferramentas:** GitHub, GitHub Projects, Figma, Android Studio / VS Code, MAMP.
- **Tecnologias:** Flutter/Dart, Node.js, Express 5, MySQL 8, mysql2, bcryptjs, jsonwebtoken, flutter_map, flutter_secure_storage, Geoapify.
- **Estrutura da equipa:** quatro elementos, cada um com um ramo (`dev-andre`, `dev-gui`, `dev-henrique`, `dev-leo`) integrados periodicamente em `dev-leo`/`main`. Ver tabela de contribuições no relatório final.

## e) Resultados
- **Solução desenvolvida:** app Flutter + API REST Node.js + base de dados MySQL, descritas no relatório final (`04_Documentacao_Tecnica/g03-relatorio-final.md`).
- **Funcionalidades principais:** autenticação JWT; feed de receitas; detalhe com avaliação e favoritos; lista de compras; mapa de lojas; perfil.
- **Contributos relevantes:** modelo relacional normalizado com restrições de integridade; API com controlo de permissões por utilizador; integração de API externa de geolocalização.

## f) Reflexão
- **Lições aprendidas:** importância de fixar cedo o contrato da API entre front-end e back-end; vantagem de ramos por pessoa com integração frequente; necessidade de gerir segredos (`.env`, chave JWT e chave Geoapify) fora do repositório.
- **Limitações:** criação de receitas apenas no servidor (sem ecrã funcional); sem filtros no feed; localização do mapa sem GPS; método numérico de Matemática Discreta não integrado; imagens de receitas por URL.
- **Trabalho futuro:** concluir o fluxo de criação de receitas, filtros e pesquisa, GPS e permissões de localização, coleções e categorias na app, comparador de preços e upload de imagens.
