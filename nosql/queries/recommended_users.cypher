// recomenda usuários que avaliaram bancos nos mesmos institutos em que o usuário já avaliou

MATCH (eu:Usuario {user_tag: $user_tag})-[:AVALIOU]->(:Assento)
      -[:FICA_EM]->(local:Localizacao)
WITH DISTINCT eu, local


MATCH (outro:Usuario)-[:AVALIOU]->(assento:Assento)-[:FICA_EM]->(local)
WHERE outro <> eu
  AND NOT EXISTS { MATCH (eu)-[:SEGUE]->(outro) }


RETURN outro.user_tag AS user_tag,
       outro.username AS username,
       collect(DISTINCT local.nome) AS institutos_em_comum,
       count(DISTINCT local) AS total_institutos,
       count(DISTINCT assento) AS bancos_avaliados

ORDER BY total_institutos DESC, bancos_avaliados DESC, user_tag ASC;