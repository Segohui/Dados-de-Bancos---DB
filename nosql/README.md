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

---

## 6. Consultas de recomendação

Para as duas recomendações, começamos pelas pessoas que o usuário segue. A partir delas, podemos buscar os bancos que avaliaram ou os outros perfis que seguem, como mostra o diagrama abaixo.

![O usuário segue uma pessoa que avaliou um assento em uma localização e que segue o perfil sugerido.](imagens/recomendacoes.png)

Escolhemos o Neo4j para essa parte porque as queries podem percorrer as relações que já existem no grafo. Por exemplo, para sugerir um perfil em SQL, teríamos que juntar a tabela `segue` com ela mesma. No grafo, partimos do usuário e seguimos duas vezes a seta `SEGUE`.

### Consulta 1 – Recomendação de bancos

#### Explicação

A query busca os bancos que foram bem avaliados por pessoas que o usuário segue. Consideramos uma avaliação boa quando a nota é 4 ou 5, as duas maiores da escala. Entram apenas os bancos com estado `existe` que o usuário ainda não avaliou.

Para cada banco, a query busca a localização, conta quantas dessas pessoas deram nota 4 ou 5 e calcula a média dessas notas. Usamos essa contagem para ordenar o resultado, dando prioridade aos bancos que mais amigos aprovaram. Em caso de empate, usamos a maior média e depois o menor ID do assento. Para o usuário `yay`, por exemplo, o banco que aparece em primeiro é o assento 1 do IC. A `ana` e a `carla` deram nota 5 e o `bruno` deu nota 4, então ele aparece com 3 amigos e média de 4,67. [recommended_seats.cypher](queries/recommended_seats.cypher)

#### Relevância

O ranking geral leva em conta todas as avaliações do banco. Essa recomendação usa as notas de quem o usuário escolheu acompanhar, o que ajuda a descobrir um lugar para estudar ou descansar a partir da experiência dessas pessoas.

### Consulta 2 – Sugestão de perfis

#### Explicação

A query começa pegando as pessoas que o usuário segue. Em seguida, verifica quem cada uma delas segue e retira dos resultados o próprio usuário e os perfis que ele já acompanha.

Cada perfil aparece uma vez, com a `user_tag`, o `username` e a quantidade de pessoas que levaram até ele. Por exemplo, `yay` segue `abobora` e `diego`, e os dois seguem `shrek`. Por isso, a query sugere `shrek` para `yay` e conta 2 intermediários. Os perfis com mais intermediários aparecem primeiro. Se a contagem for igual, o desempate é pela `user_tag` em ordem crescente. [suggested_profiles.cypher](queries/suggested_profiles.cypher)

#### Relevância

Essa sugestão ajuda o usuário a encontrar novos perfis mesmo sem saber o nome de quem procurar. Damos prioridade aos perfis que várias pessoas que ele segue já acompanham.

### Consulta 3 – Recomendação de usuários do mesmo instituto

#### Explicação

A query começa pelos institutos onde o usuário já avaliou algum banco. Depois procura outros usuários que também avaliaram bancos nesses institutos, retirando o próprio usuário e quem ele já segue.

Cada usuário aparece uma vez, com a `user_tag`, o `username`, os institutos em comum, quantos são e quantos bancos ele avaliou neles. O resultado fica ordenado pela quantidade de institutos em comum, depois pelo número de bancos avaliados e, por fim, pela `user_tag`. [recommended_users.cypher](queries/recommended_users.cypher)

#### Relevância

Quem avaliou bancos nos mesmos lugares conhece e provavelmente convive nos mesmos espaços, então a sugestão ajuda a conectar pessoas a partir de um interesse em comum e não só da rede de amigos, como na consulta 2.

### Consulta 4 – Sugestão de bancos em institutos próximos

#### Explicação

A query pega os institutos dos bancos que o usuário avaliou e segue as arestas `:PERTO_DE` até os institutos vizinhos. Essas arestas são criadas em `data.cypher` apenas entre institutos até 300 metros um do outro, e só em um sentido, por isso a query não usa direção. Entram os bancos com estado `existe` que o usuário ainda não avaliou e que tenham pelo menos uma avaliação.

Para cada banco, a query mostra o instituto, de quais institutos avaliados ele está perto, a menor distância em metros, o número de avaliações e a média das notas. Ela ordena pela maior média, depois pelo maior número de avaliações e pelo menor ID. [nearby_seats.cypher](queries/nearby_seats.cypher)

#### Relevância

Quem gostou de um banco costuma querer um lugar parecido sem andar muito. Aqui o grafo usa a proximidade entre institutos para sugerir bancos que o usuário ainda não conhece.


### Como executar

Com o banco populado, rode o comando abaixo para escolher o usuário.

```text
// :param user_tag => 'user_escolhido'

:param user_tag => 'yay'
```

Depois, cole o conteúdo de uma das queries no editor e clique em **Run**.
