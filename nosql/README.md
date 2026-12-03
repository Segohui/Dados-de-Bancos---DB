# Entrega NoSQL: Modelagem em Grafos (Neo4j)

## 1. Motivação
O **Neo4j** complementa o banco relacional (`../sql/`) atuando nas **recomendações**. Em vez de replicar todas as tabelas do SQL, projetamos no grafo apenas as entidades e relacionamentos que se beneficiam das travessias:

* **No Neo4j:** `:Usuario`, `:Assento`, `:Tag`, `:Localizacao` e as arestas `:SEGUE`, `:AVALIOU`, `:FICA_EM`, `:TEM_TAG` e `:PERTO_DE`.
* **Exclusivos do SQL:** `foto`, `fabricante`, `produz`, `moderador`, `sugestao`, `manutencao` e campos cadastrais/contadores (`biografia`, `data_nascimento`, `media_rate`, validações `CHECK`).

 o SQL permanece como fonte da verdade para escritas e moderação, enquanto o grafo atua como projeção de leitura e recomendação.

---

## 2. Modelo do Grafo

### Nós (`schema.cypher`)
| Rótulo | Chave Única | Propriedades no Grafo |
| :--- | :--- | :--- |
| `:Usuario` | `user_tag` | `username` |
| `:Assento` | `id` | `data_publicacao`, `estado` |
| `:Tag` | `nome` |: |
| `:Localizacao` | `nome` | `anguloX`, `anguloY` |

### Relacionamentos (`data.cypher`)
| Relacionamento | Padrão | Propriedades | Finalidade |
| :--- | :--- | :--- | :--- |
| `:SEGUE` | `(:Usuario)-[:SEGUE]->(:Usuario)` |: | Rede social direcionada |
| `:AVALIOU` | `(:Usuario)-[:AVALIOU]->(:Assento)` | `nota`, `data_avaliacao`, `comentario` | Notas e afinidade usuário–assento |
| `:FICA_EM` | `(:Assento)-[:FICA_EM]->(:Localizacao)` |: | Localização do assento no campus |
| `:TEM_TAG` | `(:Assento)-[:TEM_TAG]->(:Tag)` |: | Características modulares do assento |
| `:PERTO_DE` | `(:Localizacao)-[:PERTO_DE]->(:Localizacao)` | `metros` | Distância calculada via `point.distance()`, conectando os institutos entre si |

---

## 3. Volume de Dados Populados
O script `data.cypher` limpa e repopula o grafo, com:
* **7** localizações da Unicamp (`IC`, `CB`, `IFGW`, `DEQ`, `PB`, `IQ`, `FEA`)
* **20** usuários e **57** conexões `:SEGUE`
* **18** assentos, **16** tags e **57** avaliações `:AVALIOU`
* Arestas `:PERTO_DE` calculadas automaticamente a partir das coordenadas geográficas (`anguloX`, `anguloY`)

---

## 4. Arquivos dessa Pasta
* `schema.cypher`: Constraints de unicidade e índices do grafo.
* `data.cypher`: População completa de nós e relacionamentos.
* `run_nosql.py`: Script Python para aplicar `schema.cypher` e `data.cypher`.
* `queries/`: Consultas em Cypher.
* `ata_tribunal/`: Registros do tribunal e documentação complementar.

## 5. Como Executar
Leia o [Guia de Setup](../README.md) na raiz do repositório e rode:
```bash
python3 nosql/run_nosql.py
```