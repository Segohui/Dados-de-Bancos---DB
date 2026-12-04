# Dados de Bancos

Sistema de mapeamento, avaliação e recomendação de assentos no campus da Unicamp, modelada com **SQLite** e **Neo4j**.

## Sobre o Projeto

O **Dados de Bancos** nasceu de um trocadilho (*"um banco de dados de bancos"*) e evoluiu para um sistema voltado para localizar, descrever e avaliar bancos (ou assentos) reais do campus (`IC`, `CB`, `IFGW`, `DEQ`, `PB`, `IQ` e `FEA`). Além de ajudar usuários a encontrar bons locais para descanso ou estudo, o cruzamento de localização, avaliações e tickets de manutenção.

### Arquitetura Híbrida (SQL + NoSQL)
* **Camada Relacional: SQLite ([`sql/`](./sql/)):** atua como **fonte da verdade**. Garante integridade referencial (`PRAGMA foreign_keys = ON`), validações rígidas com `CHECK` (`nota BETWEEN 1 AND 5`, estados de assento e manutenção), fluxo de moderação (`sugestao` e `manutencao`), metadados (`foto`, `fabricante`, `produz`) e consultas de tabela.
* **Camada de Grafos: Neo4j ([`nosql/`](./nosql/)):** projeção assíncrona (*consistência eventual*) otimizada para travessias multiplas. Modela `:Usuario`, `:Assento`, `:Tag` e `:Localizacao` conectados por `:SEGUE`, `:AVALIOU`, `:FICA_EM`, `:TEM_TAG` e `:DISTA_DE` (distância real via `point.distance()`), dando suporte a recomendações sociais e de bancos.

### Estrutura da Pasta
* [`sql/`](./sql/): Esquema relacional (`schema.sql`), carga de dados (`data.sql`), automação (`run_sql.py`), consultas (`queries/`), documentação de modelagem/interfaces (`docs/`) e imagens (`seats_images/`).
* [`nosql/`](./nosql/): Constraints (`schema.cypher`), carga do grafo (`data.cypher`), automação (`run_nosql.py`), consultas Cypher (`queries/`), ata do tribunal e documentação.
* [`diagram.drawio.svg`](./diagram.drawio.svg): Diagrama Entidade-Relacionamento do projeto.
* [`docker-compose.yml`](./docker-compose.yml) e [`.devcontainer/`](./.devcontainer/): Ambiente padronizado com Python 3.12, SQLite e Neo4j.

---

## Pré-requisitos

* [Docker](https://www.docker.com/) e Docker Compose
* [VS Code](https://code.visualstudio.com/) com a extensão **Dev Containers** (`ms-vscode-remote.remote-containers`)

---

## Guia de Execução

### 1. Clonar o repositório e abrir a pasta no Dev Container
```bash
git clone https://github.com/Segohui/Dados-de-Bancos---DB.git
cd Dados-de-Bancos---DB/
code .
```

No VS Code, pressione `Ctrl+Shift+P` e selecione **Dev Containers: Reopen in Container**.  
O ambiente sobe automaticamente o container Python 3.12 (com SQLite e dependências de `requirements.txt`) e o container do **Neo4j**.

### 2. Criar e popular o banco Relacional (SQLite)
No terminal integrado do VS Code, execute:
```bash
python3 sql/run_sql.py
```
O script recria `sql/dados_de_bancos.db`, ativa `PRAGMA foreign_keys = ON` (para que o SQLite considere chaves estrangeiras) e executa `sql/schema.sql` e `sql/data.sql`.

Para rodar consultas SQL no terminal:
```bash
sqlite3 -header -column sql/dados_de_bancos.db < sql/queries/<arquivo>.sql
```

### 3. Criar e popular o banco de Grafos (Neo4j)
Aguarde cerca de 15 segundos após subir o container para o Neo4j concluir a inicialização e execute:
```bash
python3 nosql/run_nosql.py
```
O script aplica `nosql/schema.cypher` e popula o grafo de forma idempotente a partir de `nosql/data.cypher` (7 localizações, 20 usuários, 57 conexões `:SEGUE`, 18 assentos, 16 tags e 57 avaliações).

### 4. Visualizar e consultar no Neo4j Browser
1. Acesse **`http://localhost:7474`** no navegador.
2. Conecte-se em `neo4j://localhost:7687` usando as credenciais definidas em `docker-compose.yml` (usuário: `neo4j` e senha em `NEO4J_AUTH`: `banco1984`).
3. Teste o grafo com `MATCH (n) RETURN n LIMIT 50;` ou execute as consultas em [`nosql/queries/`](./nosql/queries/).

---

## Equipe
* Pedro Barbosa Cerqueira - RA: 268862
* Pedro Morais Leal - RA: 237565
* Matheus Pinheiro Porfirio Sampaio - RA: 215436
* Bernardo Pinheiro Goyanna - RA: 222494
