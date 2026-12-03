# SQLite

Implementação do **Dados de Bancos**, atuando como **fonte da verdade** do sistema

## Arquivos desta Pasta
* `schema.sql`: Definição das 13 tabelas, chaves primárias, chaves estrangeiras e restrições `CHECK`.
* `data.sql`: População de dados (7 localizações, 20 usuários, 18 assentos, 16 tags, 57 avaliações, 30 fotos, 8 fabricantes, 10 sugestões e 11 manutenções).
* `run_sql.py`: Script Python para recriar e popular `dados_de_bancos.db`.
* `queries/`: Consultas SQL que alimentam as interfaces do sistema.
* `seats_images/`: Imagens associadas aos assentos.

## Documentação Detalhada (`docs/`)
* **Modelagem Lógica e Física:** `docs/modelagem.md`: escolha do SGBD, diagrama lógico e justificativa das decisões por entidade.
* **Interfaces e Consultas:** `docs/consultas.md`: detalhamento das 5 interfaces principais e relevância de cada consulta.

## Execução
Rode:
```bash
python3 sql/run_sql.py
```