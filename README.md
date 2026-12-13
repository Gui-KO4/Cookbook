<p align="center">
  <picture>
    <img src=".github/assets/CookBook_mainlogo.png" alt="CookBook" width="240">
  </picture>
</p>

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Node.js](https://img.shields.io/badge/Node.js-339933?logo=nodedotjs&logoColor=white) ![MySQL](https://img.shields.io/badge/MySQL-4479A1?logo=mysql&logoColor=white) ![MAMP](https://img.shields.io/badge/MAMP-02749C?logo=mamp&logoColor=white)

O CookBook é uma aplicação móvel para gestão e partilha de receitas culinárias, com lista de compras e mapa de lojas próximas. Foi desenvolvido no âmbito do Projeto Multidisciplinar do 3.º semestre da Licenciatura em Engenharia Informática (L-EI) do IADE (2026/2027).

---
# Documentação

Clica num título para abrir o documento no GitHub.

| Documento | Descrição |
|---|---|
| [Proposta inicial](https://github.com/Gui-KO4/Cookbook/blob/main/04_Documentacao_Tecnica/g03-proposta-v1.md) · [PDF](https://github.com/Gui-KO4/Cookbook/blob/main/04_Documentacao_Tecnica/g03-proposta-v1.pdf) | 1.ª entrega |
| [Relatório intermédio](https://github.com/Gui-KO4/Cookbook/blob/main/04_Documentacao_Tecnica/Relatorio.md) · [PDF](https://github.com/Gui-KO4/Cookbook/blob/main/04_Documentacao_Tecnica/Relatorio.pdf) | 2.ª entrega (inclui documentação REST) |
| [Relatório final](https://github.com/Gui-KO4/Cookbook/blob/main/04_Documentacao_Tecnica/g03-relatorio-final.md) | 3.ª entrega |
| [Documentação da Base de Dados](https://github.com/Gui-KO4/Cookbook/blob/main/04_Documentacao_Tecnica/Relatorio-base-de-dados.md) | Modelo ER, dicionário e guia de dados |
| [Pesquisa do utilizador (UX)](https://github.com/Gui-KO4/Cookbook/blob/main/Interfaces%20e%20usabilidade/UxResearch.md) · [PDF](https://github.com/Gui-KO4/Cookbook/blob/main/Interfaces%20e%20usabilidade/UxResearch.pdf) | Interfaces e Usabilidade |
| [Relatório Fase 2 – Interfaces (PDF)](https://github.com/Gui-KO4/Cookbook/blob/main/06_Dados_de_Investigacao/RelatorioFase2Interfaces.pdf) | Interfaces e Usabilidade |
| [Memória descritiva](https://github.com/Gui-KO4/Cookbook/blob/main/01_Memoria_Descritiva/memoria.md) | Processo e resultados do projeto |
| [Metadados](https://github.com/Gui-KO4/Cookbook/blob/main/00_Identificacao/info.md) | Informação do projeto |
| [Imagens](https://github.com/Gui-KO4/Cookbook/tree/main/02_Imagens) | Mockups, modelo ER, Gantt |
| [Código-fonte](https://github.com/Gui-KO4/Cookbook/tree/main/05_Artefactos/cookbook) | App Flutter, servidor Node.js e SQL |
| [create.sql](https://github.com/Gui-KO4/Cookbook/blob/main/05_Artefactos/cookbook/database/create.sql) · [populate.sql](https://github.com/Gui-KO4/Cookbook/blob/main/05_Artefactos/cookbook/database/populate.sql) · [queries.sql](https://github.com/Gui-KO4/Cookbook/blob/main/05_Artefactos/cookbook/database/queries.sql) | Scripts da base de dados |

---
# Como correr a aplicação

## Requisitos
- [Flutter](https://docs.flutter.dev/get-started/install) (SDK Dart ≥ 3.13) e Android Studio ou VS Code
- [Node.js](https://nodejs.org/) (LTS)
- MySQL 8 (por exemplo via [MAMP](https://www.mamp.info/))
- Uma chave gratuita da [Geoapify](https://www.geoapify.com/) (mapa de lojas)

## 1. Base de dados
Em `05_Artefactos/cookbook/database/`, executar por esta ordem no MySQL:

```bash
mysql -u root -p < create.sql     # cria a base CookBook, tabelas e vistas
mysql -u root -p < populate.sql   # dados de exemplo (fictícios)
```
O `queries.sql` contém consultas de exemplo.

## 2. Servidor (Node.js)
```bash
cd 05_Artefactos/cookbook/BackEnd
npm install
```
Criar o ficheiro `BackEnd/.env` (não é versionado):

```
DB_HOST=localhost
DB_PORT=3306
DB_USER=root
DB_PASSWORD=<a tua password>
DB_NAME=cookbook
DB_CONNECTION_LIMIT=20
JWT_SECRET=<uma frase secreta qualquer>
GEOAPIFY_API_KEY=<a tua chave>
```
Arrancar:
```bash
node server.js     # http://localhost:3000
```
Deve aparecer "Database connected successfully".

## 3. Aplicação (Flutter)
```bash
cd 05_Artefactos/cookbook
flutter pub get
flutter run --dart-define-from-file=BackEnd/.env
```
- **Emulador Android:** funciona sem alterações (usa `http://10.0.2.2:3000`).
- **Web/Windows:** usa `http://localhost:3000`.
- **Telemóvel físico:** o telemóvel e o computador têm de estar na mesma rede Wi-Fi. Nos ficheiros de `lib/Controllers/` substituir `10.0.2.2` pelo IP do computador (por exemplo `192.168.1.20`).

A chave Geoapify é lida do `.env` através do `--dart-define-from-file`; sem ela o mapa não mostra lojas.

## Notas
- Os dados de exemplo são fictícios.
- As palavras-passe são guardadas com bcrypt. Se o `populate.sql` tiver passwords em texto simples, essas contas não conseguem iniciar sessão: criar uma conta nova no ecrã de registo.

---
# Estrutura do repositório

```
00_Identificacao/          metadados (info.md)
01_Memoria_Descritiva/     memória descritiva
02_Imagens/                mockups, diagramas, Gantt
03_Videos/                 vídeos de demonstração
04_Documentacao_Tecnica/   relatórios, REST, dicionário de dados, manual
05_Artefactos/cookbook/    código (lib/ Flutter, BackEnd/ Node.js, database/ SQL)
06_Dados_de_Investigacao/
07_Autorizacoes/
```

---
# Status

| Entrega | Data | Conteúdo |
|---|---|---|
| 1.ª | 02/10/2026 | Proposta, mockups, requisitos |
| 2.ª | 06/11/2026 | Protótipo com BD e servidor |
| 3.ª | 11/12/2026 | Versão final, relatório e suportes visuais |

---
# Equipa

| Membro | N.º de estudante |
|---|---|
| André Maleitas | 20251381 |
| Guilherme Soares | 20252152 |
| Henrique Metelo | 20252138 |
| Leandro Santos | 20252147 |
