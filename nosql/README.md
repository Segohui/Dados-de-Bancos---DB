# Entrega NoSQL: Modelagem em Grafos (Neo4j)

## 1. Motivação e Arquitetura Híbrida

O **Neo4j** complementa o banco relacional (`../sql/`) atuando nas **recomendações** e nas travessias da rede social. Optamos por um banco orientado a grafos (em vez de bancos de documentos ou chave-valor) porque o valor principal das nossas novas consultas está nas relações de múltiplos saltos entre usuários, assentos, tags e localizações, que no SQL exigiriam múltiplos `JOIN`s e autojunções custosas.

Em vez de replicar todas as tabelas do SQL, projetamos no grafo apenas as entidades e relacionamentos que se beneficiam das travessias:

- **No Neo4j (leitura e recomendação):** `:Usuario`, `:Assento`, `:Tag`, `:Localizacao` e as arestas `:SEGUE`, `:AVALIOU`, `:FICA_EM`, `:TEM_TAG` e `:PERTO_DE`.
- **Exclusivos do SQL (fonte da verdade transacional):** `foto`, `fabricante`, `produz`, `moderador`, `sugestao`, `manutencao` e campos cadastrais/contadores (`biografia`, `data_nascimento`, `media_rate`, validações `CHECK`).

Assim, o SQL permanece como fonte da verdade para escritas, integridade referencial e moderação, enquanto o grafo atua como projeção de leitura e recomendação atualizada com consistência eventual.

![Arquitetura híbrida entre SQLite e Neo4j](imagens/architecture.png)

---

## 2. Modelo do Grafo e Decisões de Projeto

O esquema abaixo resume os quatro tipos de nós e os cinco relacionamentos modelados no Neo4j:

![Esquema do grafo no Neo4j](imagens/visualisation.png)

### Nós (`schema.cypher`)
| Rótulo | Chave Única | Propriedades no Grafo |
| :--- | :--- | :--- |
| `:Usuario` | `user_tag` (String) | `username` (String) |
| `:Assento` | `id` (Integer) | `data_publicacao` (Date), `estado` (String) |
| `:Tag` | `nome` (String) | Nenhuma |
| `:Localizacao` | `nome` (String) | `anguloX` (Float), `anguloY` (Float) |

### Relacionamentos (`data.cypher`)
| Relacionamento | Padrão | Propriedades | Finalidade |
| :--- | :--- | :--- | :--- |
| `:SEGUE` | `(:Usuario)-[:SEGUE]->(:Usuario)` | Nenhuma | Rede social direcionada |
| `:AVALIOU` | `(:Usuario)-[:AVALIOU]->(:Assento)` | `nota` (Integer), `data_avaliacao` (Date), `comentario` (String / null) | Notas e afinidade usuário-assento |
| `:FICA_EM` | `(:Assento)-[:FICA_EM]->(:Localizacao)` | Nenhuma | Localização do assento no campus |
| `:TEM_TAG` | `(:Assento)-[:TEM_TAG]->(:Tag)` | Nenhuma | Características modulares do assento |
| `:PERTO_DE` | `(:Localizacao)-[:PERTO_DE]->(:Localizacao)` | `metros` (Integer) | Distância calculada via `point.distance()`, conectando os institutos entre si |

### Justificativa das Decisões de Modelagem
- **Chaves e unicidade (`schema.cypher`):** criamos constraints `IS UNIQUE` para `Usuario.user_tag`, `Assento.id`, `Tag.nome` e `Localizacao.nome`. Além de impedir duplicação de nós em cargas repetidas (`MERGE`), o Neo4j cria índices automáticos que aceleram a busca inicial das consultas.
- **Tipos de dados nativos:** datas (`data_publicacao` e `data_avaliacao`) são convertidas com `date()` para permitir filtros e ordenações temporais sem ambiguidade; notas (`nota`), identificadores (`id`) e distâncias (`metros`) usam inteiros; coordenadas (`anguloX`, `anguloY`) usam ponto flutuante em graus WGS-84, consumidos pela função espacial nativa `point.distance()`.
- **Propriedades em arestas:** em vez de criar um nó intermediário para cada avaliação (como na tabela associativa `avalia` do SQL), a avaliação foi modelada diretamente na aresta `:AVALIOU` com `nota`, `data_avaliacao` e `comentario`. Isso reduz o número de saltos nas consultas de recomendação.
- **Direção de `:PERTO_DE`:** o Neo4j exige que toda aresta seja gravada com uma direção. Para evitar duplicar dados e gerar inconsistências nas distâncias, gravamos apenas uma aresta por par de localizações (`l1.nome < l2.nome`), podendo percorrê-la nos dois sentidos nas consultas ao omitir a ponta da seta (`-[:PERTO_DE]-`).
- **Idempotência da carga:** o script `data.cypher` executa limpeza inicial (`DETACH DELETE`) seguida de `MERGE`, garantindo que a população possa ser executada novamente sem duplicar nós ou relacionamentos.

---

## 3. Volume de Dados Populados
O script `data.cypher` limpa e repopula o grafo, com:
- **7** localizações da Unicamp (`IC`, `CB`, `IFGW`, `DEQ`, `PB`, `IQ`, `FEA`)
- **20** usuários e **57** conexões `:SEGUE`
- **18** assentos, **16** tags e **57** avaliações `:AVALIOU`
- Arestas `:PERTO_DE` calculadas automaticamente a partir das coordenadas geográficas (`anguloX`, `anguloY`)

---

## 4. Arquivos desta Pasta
- `schema.cypher`: Constraints de unicidade e índices do grafo.
- `data.cypher`: População completa de nós e relacionamentos.
- `run_nosql.py`: Script Python para aplicar `schema.cypher` e `data.cypher`.
- `queries/`: Consultas em Cypher (`recommended_seats.cypher` e `suggested_profiles.cypher`).
- `imagens/`: Diagramas e capturas de tela da modelagem e das consultas.
- `ata_tribunal/`: Registros escaneados da atividade do tribunal.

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

### Consulta 1: Recomendação de bancos

#### Explicação

A query busca os bancos que foram bem avaliados por pessoas que o usuário segue. Consideramos uma avaliação boa quando a nota é 4 ou 5, as duas maiores da escala. Entram apenas os bancos com estado `existe` que o usuário ainda não avaliou.

Para cada banco, a query busca a localização, conta quantas dessas pessoas deram nota 4 ou 5 e calcula a média dessas notas. Usamos essa contagem para ordenar o resultado, dando prioridade aos bancos que mais amigos aprovaram. Em caso de empate, usamos a maior média e depois o menor ID do assento. Para o usuário `yay`, por exemplo, o banco que aparece em primeiro é o assento 1 do IC. A `ana` e a `carla` deram nota 5 e o `bruno` deu nota 4, então ele aparece com 3 amigos e média de 4,67. [recommended_seats.cypher](queries/recommended_seats.cypher)

#### Relevância

O ranking geral leva em conta todas as avaliações do banco. Essa recomendação usa as notas de quem o usuário escolheu acompanhar, o que ajuda a descobrir um lugar para estudar ou descansar a partir da experiência dessas pessoas.

### Consulta 2: Sugestão de perfis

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