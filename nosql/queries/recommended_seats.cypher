// recomenda assentos mais bem avaliados por pessoas que o usuário segue


MATCH (eu:Usuario {user_tag: $user_tag})-[:SEGUE]->(amigo:Usuario)
      -[avaliacao:AVALIOU]->(assento:Assento {estado: 'existe'})

WHERE avaliacao.nota >= 4
  AND NOT EXISTS { MATCH (eu)-[:AVALIOU]->(assento) }

MATCH (assento)-[:FICA_EM]->(local:Localizacao)

RETURN assento.id AS assento_id,
       local.nome AS localizacao,
       count(DISTINCT amigo) AS amigos,
       avg(avaliacao.nota) AS media_notas

ORDER BY amigos DESC, media_notas DESC, assento_id ASC;