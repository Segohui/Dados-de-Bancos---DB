//Sugere perfis seguidos por pessoas que o usuário já segue

MATCH (eu:Usuario {user_tag: $user_tag})-[:SEGUE]->(intermediario:Usuario)
      -[:SEGUE]->(candidato:Usuario)

WHERE candidato <> eu
  AND NOT EXISTS { MATCH (eu)-[:SEGUE]->(candidato) }
RETURN candidato.user_tag AS user_tag,
       candidato.username AS username,
       count(DISTINCT intermediario) AS total_intermediarios

ORDER BY total_intermediarios DESC, user_tag ASC;