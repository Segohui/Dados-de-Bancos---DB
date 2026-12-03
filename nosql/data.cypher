// População do Grafo (similar ao schema.sql)

// Limpa os dados existentes para que a carga possa ser executada novamente.
MATCH (n)
DETACH DELETE n;

// Armazenamos nos nós apenas os atributos necessários para identificação 
// e filtragem no grafo. Dados como: biografia, foto_perfil_url, data_nascimento, 
// fotos, fabricante, tickets de manutenção e sugestões permanecem exclusivamente 
// no SQL.

// 1. Localizações
UNWIND [
  {nome: 'IC',   anguloX: -22.81372610472813,  anguloY: -47.06384660893944},
  {nome: 'CB',   anguloX: -22.817531128749707, anguloY: -47.06858811274335},
  {nome: 'IFGW', anguloX: -22.81749878775169,  anguloY: -47.067696591066365},
  {nome: 'DEQ',  anguloX: -22.816459199417327, anguloY: -47.06721778613684},
  {nome: 'PB',   anguloX: -22.817473631157807, anguloY: -47.07067376992894},
  {nome: 'IQ',   anguloX: -22.81868990367614,  anguloY: -47.068259447906556},
  {nome: 'FEA',  anguloX: -22.820505070964888, anguloY: -47.067722194687036}
] AS row
MERGE (l:Localizacao {nome: row.nome})
SET l.anguloX = row.anguloX,
    l.anguloY = row.anguloY;

// 2. Usuários
UNWIND [
  {user_tag: 'ana',           username: 'AnaAvalia'},
  {user_tag: 'bruno',         username: 'Bru'},
  {user_tag: 'carla',         username: 'carla'},
  {user_tag: 'diego',         username: 'NaoEoDiego'},
  {user_tag: 'abobora',       username: 'Aboboras'},
  {user_tag: 'sixbancoseven', username: 'SIXS7VEN'},
  {user_tag: 'conta',         username: 'Aurelio'},
  {user_tag: 'bomDIA',        username: 'DIAbom'},
  {user_tag: 'yay',           username: 'yay :D'},
  {user_tag: 'shrek',         username: 'shrek'},
  {user_tag: 'zZzGustavozZz', username: 'gustupendo'},
  {user_tag: 'agnaldo',       username: 'agnaldo'},
  {user_tag: 'peixebolagato', username: 'peixe bola gatos'},
  {user_tag: 'kinger',        username: 'kinger'},
  {user_tag: 'queenie',       username: 'queenie'},
  {user_tag: 'theknight',     username: 'the KNIGHT'},
  {user_tag: 'babaisme',      username: 'babaisyou'},
  {user_tag: 'red_is_sus',    username: 'imposter'},
  {user_tag: 'jam_saltram',   username: 'jam saltram'},
  {user_tag: 'mrpuzzles',     username: 'Mr. Puzzles'}
] AS row
MERGE (u:Usuario {user_tag: row.user_tag})
SET u.username = row.username;

// 3. Relacionamentos Sociais (:SEGUE)
UNWIND [
  ['ana', 'carla'],
  ['yay', 'bruno'],
  ['sixbancoseven', 'conta'],
  ['sixbancoseven', 'bomDIA'],
  ['yay', 'sixbancoseven'],
  ['yay', 'abobora'],
  ['sixbancoseven', 'yay'],
  ['carla', 'diego'],
  ['yay', 'ana'],
  ['yay', 'conta'],
  ['yay', 'bomDIA'],
  ['ana', 'diego'],
  ['bruno', 'ana'],
  ['ana', 'bruno'],
  ['sixbancoseven', 'abobora'],
  ['bruno', 'sixbancoseven'],
  ['sixbancoseven', 'bruno'],
  ['ana', 'sixbancoseven'],
  ['carla', 'sixbancoseven'],
  ['conta', 'sixbancoseven'],
  ['sixbancoseven', 'carla'],
  ['yay', 'carla'],
  ['yay', 'diego'],
  ['diego', 'sixbancoseven'],
  ['bomDIA', 'sixbancoseven'],
  ['kinger', 'queenie'],
  ['queenie', 'kinger'],
  ['shrek', 'diego'],
  ['diego', 'shrek'],
  ['zZzGustavozZz', 'agnaldo'],
  ['agnaldo', 'zZzGustavozZz'],
  ['peixebolagato', 'diego'],
  ['diego', 'peixebolagato'],
  ['mrpuzzles', 'peixebolagato'],
  ['jam_saltram', 'conta'],
  ['conta', 'jam_saltram'],
  ['babaisme', 'yay'],
  ['yay', 'babaisme'],
  ['red_is_sus', 'theknight'],
  ['theknight', 'babaisme'],
  ['abobora', 'shrek'],
  ['shrek', 'abobora'],
  ['bomDIA', 'yay'],
  ['carla', 'babaisme'],
  ['bruno', 'zZzGustavozZz'],
  ['zZzGustavozZz', 'bruno'],
  ['kinger', 'abobora'],
  ['queenie', 'bomDIA'],
  ['agnaldo', 'shrek'],
  ['peixebolagato', 'mrpuzzles'],
  ['theknight', 'diego'],
  ['red_is_sus', 'conta'],
  ['jam_saltram', 'zZzGustavozZz'],
  ['babaisme', 'red_is_sus'],
  ['mrpuzzles', 'sixbancoseven'],
  ['shrek', 'kinger'],
  ['agnaldo', 'peixebolagato']
] AS par
MATCH (u1:Usuario {user_tag: par[0]})
MATCH (u2:Usuario {user_tag: par[1]})
MERGE (u1)-[:SEGUE]->(u2);

// 4. Tags
UNWIND [
  'possui encosto',
  'possui braço',
  'acolchoado',
  'individual',
  'social',
  'poltrona',
  'material: madeira',
  'material: metal',
  'material: pedra',
  'material: plástico',
  'dá para deitar',
  'acompanha uma mesa',
  'carteira',
  'em interior',
  'ar livre',
  'air fryer acoplada'
] AS nome_tag
MERGE (:Tag {nome: nome_tag});

// 5. Assentos e Localização (:FICA_EM)
UNWIND [
  {id: 1,  data: '2026-10-01', estado: 'existe',     local: 'IC'},
  {id: 2,  data: '2026-09-01', estado: 'existe',     local: 'IC'},
  {id: 3,  data: '2026-08-01', estado: 'existe',     local: 'IC'},
  {id: 4,  data: '2026-07-01', estado: 'existe',     local: 'IC'},
  {id: 5,  data: '2026-06-01', estado: 'existe',     local: 'IC'},
  {id: 6,  data: '2026-05-01', estado: 'quebrado',   local: 'IC'},
  {id: 7,  data: '2026-04-01', estado: 'existe',     local: 'IFGW'},
  {id: 8,  data: '2026-03-01', estado: 'existe',     local: 'IFGW'},
  {id: 9,  data: '2026-02-01', estado: 'existe',     local: 'CB'},
  {id: 10, data: '2026-01-02', estado: 'existe',     local: 'CB'},
  {id: 11, data: '2026-01-01', estado: 'existe',     local: 'CB'},
  {id: 12, data: '2026-01-01', estado: 'existe',     local: 'CB'},
  {id: 13, data: '2026-08-04', estado: 'existe',     local: 'DEQ'},
  {id: 14, data: '2026-09-03', estado: 'existe',     local: 'PB'},
  {id: 15, data: '2026-09-12', estado: 'nao existe', local: 'IQ'},
  {id: 16, data: '2026-05-02', estado: 'existe',     local: 'IQ'},
  {id: 17, data: '2026-02-09', estado: 'existe',     local: 'FEA'},
  {id: 18, data: '2026-11-23', estado: 'existe',     local: 'FEA'}
] AS row
MERGE (a:Assento {id: row.id})
SET a.data_publicacao = date(row.data),
    a.estado = row.estado
WITH a, row
MATCH (l:Localizacao {nome: row.local})
MERGE (a)-[:FICA_EM]->(l);

// 6. Características dos Assentos (:TEM_TAG)
UNWIND [
  {id: 1,  tags: ['social', 'material: pedra', 'dá para deitar', 'acompanha uma mesa', 'ar livre']},
  {id: 2,  tags: ['possui encosto', 'acolchoado', 'social', 'dá para deitar', 'em interior']},
  {id: 3,  tags: ['possui encosto', 'individual', 'material: plástico', 'acompanha uma mesa', 'carteira', 'em interior']},
  {id: 4,  tags: ['individual', 'em interior']},
  {id: 5,  tags: ['possui encosto', 'possui braço', 'acolchoado', 'individual', 'em interior']},
  {id: 6,  tags: ['social', 'material: pedra', 'dá para deitar', 'ar livre']},
  {id: 7,  tags: ['social', 'acompanha uma mesa', 'ar livre']},
  {id: 8,  tags: ['social', 'material: pedra', 'dá para deitar', 'ar livre']},
  {id: 9,  tags: ['social', 'material: pedra', 'acompanha uma mesa', 'ar livre']},
  {id: 10, tags: ['social', 'material: pedra', 'dá para deitar', 'acompanha uma mesa', 'ar livre']},
  {id: 11, tags: ['social', 'material: pedra', 'dá para deitar', 'ar livre']},
  {id: 12, tags: ['social', 'material: pedra', 'dá para deitar', 'ar livre']},
  {id: 13, tags: ['social', 'material: pedra', 'dá para deitar', 'acompanha uma mesa', 'ar livre']},
  {id: 14, tags: ['social', 'material: pedra', 'dá para deitar', 'ar livre']},
  {id: 15, tags: ['social', 'material: pedra', 'dá para deitar', 'ar livre']},
  {id: 16, tags: ['social', 'material: pedra', 'dá para deitar', 'ar livre']},
  {id: 17, tags: ['possui encosto', 'possui braço', 'social', 'material: madeira', 'dá para deitar', 'ar livre']},
  {id: 18, tags: ['possui encosto', 'social', 'material: metal', 'dá para deitar', 'ar livre']}
] AS row
MATCH (a:Assento {id: row.id})
UNWIND row.tags AS nome_tag
MATCH (t:Tag {nome: nome_tag})
MERGE (a)-[:TEM_TAG]->(t);

// 7. Avaliações (:AVALIOU com propriedades na aresta)
UNWIND [
  {user: 'ana',           assento: 1,  nota: 5, data: '2026-10-02', comentario: 'Sombra o dia todo, ótimo para ler'},
  {user: 'ana',           assento: 6,  nota: 3, data: '2026-09-10', comentario: 'Ok, mas fica perto do barulho'},
  {user: 'ana',           assento: 7,  nota: 4, data: '2026-04-12', comentario: null},
  {user: 'bruno',         assento: 1,  nota: 4, data: '2026-10-05', comentario: 'Bom, só falta uma tomada'},
  {user: 'bruno',         assento: 3,  nota: 2, data: '2026-08-15', comentario: 'Dói quando eu sento'},
  {user: 'bruno',         assento: 12, nota: 1, data: '2026-01-20', comentario: 'Quebrado, não dá para sentar'},
  {user: 'carla',         assento: 1,  nota: 5, data: '2026-10-10', comentario: null},
  {user: 'carla',         assento: 8,  nota: 4, data: '2026-05-18', comentario: 'Tranquilo à tarde'},
  {user: 'carla',         assento: 9,  nota: 3, data: '2026-02-25', comentario: null},
  {user: 'sixbancoseven', assento: 4,  nota: 4, data: '2026-07-21', comentario: null},
  {user: 'sixbancoseven', assento: 11, nota: 5, data: '2026-01-14', comentario: 'Melhor do CB'},
  {user: 'sixbancoseven', assento: 12, nota: 2, data: '2026-06-07', comentario: 'Bate sol forte'},
  {user: 'diego', assento: 7,  nota: 2, data: '2026-04-29', comentario: null},
  {user: 'diego', assento: 11, nota: 3, data: '2026-02-01', comentario: null},
  {user: 'diego', assento: 14, nota: 5, data: '2026-09-02', comentario: null},
  {user: 'diego', assento: 18, nota: 4, data: '2026-09-03', comentario: null},
  {user: 'abobora', assento: 17, nota: 4, data: '2026-10-02', comentario: 'É bom, lugar muito chill'},
  {user: 'abobora', assento: 16, nota: 2, data: '2026-10-02', comentario: 'eu odeio química'},
  {user: 'conta', assento: 11, nota: 3, data: '2026-10-03', comentario: 'Mediano.'},
  {user: 'conta', assento: 15, nota: 3, data: '2026-10-03', comentario: 'Mediano.'},
  {user: 'conta', assento: 16, nota: 3, data: '2026-10-03', comentario: 'Mediano.'},
  {user: 'conta', assento: 17, nota: 3, data: '2026-10-03', comentario: 'Mediano.'},
  {user: 'bomDIA', assento: 17, nota: 5, data: '2026-06-01', comentario: 'bom dia'},
  {user: 'bomDIA', assento: 15, nota: 5, data: '2026-07-01', comentario: 'bom dia'},
  {user: 'bomDIA', assento: 6,  nota: 5, data: '2026-08-01', comentario: 'bom dia'},
  {user: 'yay', assento: 14, nota: 3, data: '2026-02-28', comentario: 'É um dos bancos já feitos.'},
  {user: 'yay', assento: 11, nota: 5, data: '2026-03-04', comentario: 'yupeee'},
  {user: 'shrek', assento: 11, nota: 5, data: '2026-11-11', comentario:
'⢀⡴⠑⡄⠀⠀⠀⠀⠀⠀⠀⣀⣀⣤⣤⣤⣀⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀ 
⠸⡇⠀⠿⡀⠀⠀⠀⣀⡴⢿⣿⣿⣿⣿⣿⣿⣿⣷⣦⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⠑⢄⣠⠾⠁⣀⣄⡈⠙⣿⣿⣿⣿⣿⣿⣿⣿⣆⠀⠀⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⢀⡀⠁⠀⠀⠈⠙⠛⠂⠈⣿⣿⣿⣿⣿⠿⡿⢿⣆⠀⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⢀⡾⣁⣀⠀⠴⠂⠙⣗⡀⠀⢻⣿⣿⠭⢤⣴⣦⣤⣹⠀⠀⠀⢀⢴⣶⣆ 
⠀⠀⢀⣾⣿⣿⣿⣷⣮⣽⣾⣿⣥⣴⣿⣿⡿⢂⠔⢚⡿⢿⣿⣦⣴⣾⠁⠸⣼⡿ 
⠀⢀⡞⠁⠙⠻⠿⠟⠉⠀⠛⢹⣿⣿⣿⣿⣿⣌⢤⣼⣿⣾⣿⡟⠉⠀⠀⠀⠀⠀ 
⠀⣾⣷⣶⠇⠀⠀⣤⣄⣀⡀⠈⠻⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀ 
⠀⠉⠈⠉⠀⠀⢦⡈⢻⣿⣿⣿⣶⣶⣶⣶⣤⣽⡹⣿⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⠀⠀⠀⠉⠲⣽⡻⢿⣿⣿⣿⣿⣿⣿⣷⣜⣿⣿⣿⡇⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⠀⠀⠀⠀⢸⣿⣿⣷⣶⣮⣭⣽⣿⣿⣿⣿⣿⣿⣿⠀⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⠀⠀⣀⣀⣈⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠇⠀⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⠀⠀⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠃⠀⠀⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⠀⠀⠀⠹⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⡿⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀ 
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠛⠻⠿⠿⠿⠿⠛⠉⠀⠀⠀bom, pó sentá'},
  {user: 'zZzGustavozZz', assento: 13, nota: 4, data: '2026-06-30', comentario: 'Meio escuro à noite, mas perto da rua'},
  {user: 'zZzGustavozZz', assento: 17, nota: 4, data: '2026-07-06', comentario: 'Não é ruim'},
  {user: 'zZzGustavozZz', assento: 14, nota: 3, data: '2026-07-25', comentario: null},
  {user: 'agnaldo', assento: 14, nota: 1, data: '2026-04-20', comentario: null},
  {user: 'agnaldo', assento: 15, nota: 2, data: '2026-04-21', comentario: null},
  {user: 'agnaldo', assento: 17, nota: 3, data: '2026-06-22', comentario: null},
  {user: 'agnaldo', assento: 18, nota: 3, data: '2026-09-27', comentario: null},
  {user: 'peixebolagato', assento: 11, nota: 5, data: '2026-08-30', comentario: 'eu aprovo'},
  {user: 'peixebolagato', assento: 2,  nota: 5, data: '2026-10-30', comentario: 'acolchoado e perfeito pra descansar, e melhor ainda quanto tem coffee break por perto'},
  {user: 'kinger', assento: 7,  nota: 5, data: '2026-06-15', comentario: 'There are bugs around! I love them :D'},
  {user: 'kinger', assento: 12, nota: 5, data: '2026-07-09', comentario: 'Such a nice view of the sky, I love lying down on it at night and stargazing!'},
  {user: 'queenie', assento: 12, nota: 5, data: '2026-07-09', comentario: 'Love the vibes at night <3'},
  {user: 'queenie', assento: 1,  nota: 4, data: '2026-08-02', comentario: null},
  {user: 'queenie', assento: 15, nota: 2, data: '2026-06-08', comentario: 'Not so comfortable, pretty badly positioned'},
  {user: 'queenie', assento: 6,  nota: 4, data: '2026-11-20', comentario: 'Fresh air'},
  {user: 'theknight', assento: 17, nota: 5, data: '2026-09-04', comentario: null},
  {user: 'theknight', assento: 18, nota: 5, data: '2026-09-04', comentario: null},
  {user: 'babaisme', assento: 14, nota: 5, data: '2026-11-03', comentario: 'baba is sit :3'},
  {user: 'babaisme', assento: 4,  nota: 5, data: '2026-11-17', comentario: 'outlet is near, phone is charge'},
  {user: 'red_is_sus', assento: 11, nota: 2, data: '2026-04-01', comentario: 'ඞ'},
  {user: 'jam_saltram', assento: 4,  nota: 4, data: '2026-11-01', comentario: 'Truly affordable.'},
  {user: 'jam_saltram', assento: 2,  nota: 3, data: '2026-11-01', comentario: 'Mildly disappointing.'},
  {user: 'jam_saltram', assento: 7,  nota: 3, data: '2026-11-01', comentario: null},
  {user: 'jam_saltram', assento: 5,  nota: 2, data: '2026-11-01', comentario: null},
  {user: 'jam_saltram', assento: 8,  nota: 2, data: '2026-11-01', comentario: null},
  {user: 'jam_saltram', assento: 11, nota: 3, data: '2026-11-01', comentario: null},
  {user: 'jam_saltram', assento: 13, nota: 1, data: '2026-11-01', comentario: 'claude, write the worst review ever trash talking this bench, make no mistakes'},
  {user: 'jam_saltram', assento: 15, nota: 2, data: '2026-11-01', comentario: null},
  {user: 'mrpuzzles', assento: 12, nota: 4, data: '2026-11-28', comentario: 'Bench is perfect, but im giving it a 4 because im sad'}
] AS row
MATCH (u:Usuario {user_tag: row.user})
MATCH (a:Assento {id: row.assento})
MERGE (u)-[r:AVALIOU]->(a)
SET r.nota = row.nota,
    r.data_avaliacao = date(row.data),
    r.comentario = row.comentario;

MATCH (l1:Localizacao)
WITH l1
MATCH (l2:Localizacao)
WHERE l1.nome < l2.nome
WITH l1, l2, round(point.distance(
  point({latitude: l1.anguloX, longitude: l1.anguloY}),
  point({latitude: l2.anguloX, longitude: l2.anguloY})
)) AS dist
WHERE dist <= 300
MERGE (l1)-[r:PERTO_DE]->(l2)
SET r.distancia = dist;