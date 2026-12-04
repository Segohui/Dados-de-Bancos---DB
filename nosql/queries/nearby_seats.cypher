// sugere bancos de institutos próximos aos institutos de bancos que o usuário avaliou

MATCH (eu:Usuario {user_tag: $user_tag})-[:AVALIOU]->(:Assento)
      -[:FICA_EM]->(origem:Localizacao)
WITH DISTINCT eu, origem

MATCH (origem)-[perto:PERTO_DE]-(destino:Localizacao)
MATCH (assento:Assento {estado: 'existe'})-[:FICA_EM]->(destino)
MATCH (:Usuario)-[avaliacao:AVALIOU]->(assento)

WHERE NOT EXISTS { MATCH (eu)-[:AVALIOU]->(assento) }

RETURN assento.id AS assento_id,
       destino.nome AS localizacao,
       collect(DISTINCT origem.nome) AS perto_de,
       min(perto.distancia) AS distancia_m,
       count(DISTINCT avaliacao) AS avaliacoes,
       avg(avaliacao.nota) AS media_notas

ORDER BY media_notas DESC, avaliacoes DESC, assento_id ASC;