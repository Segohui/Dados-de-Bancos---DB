CREATE TABLE localizacao (
    nome            VARCHAR(20)         NOT NULL,
    anguloX         DOUBLE PRECISION    NOT NULL,
    anguloY         DOUBLE PRECISION    NOT NULL,
    PRIMARY KEY (nome)
);

CREATE TABLE usuario (
    user_tag            VARCHAR(16)     NOT NULL    CHECK(length(user_tag)>=3),
    username            VARCHAR(16)     NOT NULL    CHECK(length(username)>=3),
    data_nascimento     DATE            NOT NULL,
    data_criacao        DATE            NOT NULL    DEFAULT current_date,
    foto_perfil_url     VARCHAR(32)     NOT NULL    DEFAULT 'foto_perfil_Blank.png',
    -- armazenado como char, salvando o link da imagem salva no sistema
    biografia           VARCHAR(128),
    seguindo            INT             NOT NULL    DEFAULT 0,
    seguidores          INT             NOT NULL    DEFAULT 0,
    n_bancos_avaliados  INT             NOT NULL    DEFAULT 0,
    media_rate          INT             NOT NULL    DEFAULT 0,
    rate_5              INT             NOT NULL    DEFAULT 0,
    rate_4              INT             NOT NULL    DEFAULT 0,
    rate_3              INT             NOT NULL    DEFAULT 0,
    rate_2              INT             NOT NULL    DEFAULT 0,
    rate_1              INT             NOT NULL    DEFAULT 0,
    PRIMARY KEY(user_tag)
);

CREATE TABLE segue (
    user_tag1       VARCHAR(16)     NOT NULL,
    user_tag2       VARCHAR(16)     NOT NULL CHECK(user_tag2 != user_tag1),
    FOREIGN KEY (user_tag1) REFERENCES usuario(user_tag),
    FOREIGN KEY (user_tag2) REFERENCES usuario(user_tag),
    PRIMARY KEY (user_tag1, user_tag2)
);

CREATE TABLE tag (
    id INTEGER PRIMARY KEY,
    nome VARCHAR(32) NOT NULL UNIQUE
);

CREATE TABLE assento (
    id          INT         NOT NULL,
    data_publicacao     DATE        NOT NULL,
    estado VARCHAR(32) NOT NULL,
    nome_localizacao    VARCHAR(32) NOT NULL,
    FOREIGN KEY (nome_localizacao)      REFERENCES localizacao(nome),
    PRIMARY KEY (id),
    CHECK (estado IN ('existe', 'nao existe', 'quebrado', 'inacessivel'))
);

CREATE TABLE foto (
    file_path VARCHAR(128) NOT NULL,
    id_assento INT NOT NULL,
    PRIMARY KEY (file_path),
    FOREIGN KEY (id_assento) REFERENCES assento(id)
);

CREATE TABLE fabricante (
    nome VARCHAR(32) NOT NULL,
    cnpj VARCHAR(18) NOT NULL,
    PRIMARY KEY (cnpj)
);

CREATE TABLE produz (
    cnpj_fabricante VARCHAR(18) NOT NULL,
    id_assento INT NOT NULL,
    PRIMARY KEY (cnpj_fabricante, id_assento),
    FOREIGN KEY (cnpj_fabricante) REFERENCES fabricante(cnpj),
    FOREIGN KEY (id_assento) REFERENCES assento(id)
);

CREATE TABLE descreve (
    id_tag INT NOT NULL,
    id_assento INT NOT NULL,
    FOREIGN KEY (id_tag) REFERENCES tag(id),
    FOREIGN KEY (id_assento) REFERENCES assento(id)
);

CREATE TABLE avalia (
    user_tag VARCHAR(16) NOT NULL,
    id_assento INT NOT NULL,
    nota INT NOT NULL,
    data_avaliacao DATE NOT NULL,
    comentario VARCHAR(512),
    PRIMARY KEY (user_tag, id_assento),
    FOREIGN KEY (user_tag) REFERENCES usuario(user_tag),
    FOREIGN KEY (id_assento) REFERENCES assento(id),
    CHECK (nota BETWEEN 1 and 5)
);

CREATE TABLE moderador (
    mod_tag     VARCHAR(16) NOT NULL CHECK(length(mod_tag)>=3),
    username    VARCHAR(16) NOT NULL CHECK(length(username)>=3),
    role        VARCHAR(16) NOT NULL DEFAULT 'moderador',
    PRIMARY KEY (mod_tag)
);

CREATE TABLE sugestao (
    id_sugestao INT NOT NULL,
    estado VARCHAR(16) NOT NULL DEFAULT 'pendente',
    data_de_envio DATE NOT NULL,
    user_tag VARCHAR(16) NOT NULL,
    nome_local VARCHAR(32) NOT NULL,
    estado_assento VARCHAR(32) NOT NULL,
    coordenadas VARCHAR(50),
    mod_tag VARCHAR(16),
    data_analise DATE,
    justificativa VARCHAR(150),
    PRIMARY KEY (id_sugestao),
    FOREIGN KEY (user_tag) REFERENCES usuario(user_tag),
    FOREIGN KEY (nome_local) REFERENCES localizacao(nome),
    FOREIGN KEY (mod_tag) REFERENCES moderador(mod_tag),
    CHECK (estado IN ('pendente','aprovada','rejeitada')),
    CHECK (estado_assento IN ('existe', 'nao existe', 'quebrado', 'inacessivel'))
);

CREATE TABLE manutencao (
    id_manutencao       INT         NOT NULL,
    data_de_envio       DATE        NOT NULL,
    tipo_manutencao     VARCHAR(16) NOT NULL,
    estado              VARCHAR(16) NOT NULL DEFAULT 'pendente',
    id_assento          INT         NOT NULL,
    user_tag VARCHAR(16) NOT NULL,
    mod_tag varchar(16),
    data_analise DATE,
    justificativa VARCHAR(150),
    PRIMARY KEY (id_manutencao),
    FOREIGN KEY (id_assento) REFERENCES assento(id),
    FOREIGN KEY (user_tag) REFERENCES usuario(user_tag),
    FOREIGN KEY (mod_tag) REFERENCES moderador(mod_tag),
    CHECK (tipo_manutencao IN ('quebrado', 'inacessivel', 'nao existe')),
    CHECK (estado IN ('pendente', 'aprovada', 'rejeitada'))
);

INSERT INTO usuario 
    (user_tag           , username      ,data_nascimento ,data_criacao   ,foto_perfil_url           ,biografia)     VALUES
    ('ana'              ,'AnaAvalia'        ,'2005-02-12'    ,'2025-06-06'   ,'foto_perfil_Blank.png'   ,NULL   ),
    ('bruno'            ,'Bru'              ,'1999-12-12'    ,'2025-06-07'   ,'foto_customTeste.png'    ,NULL   ),
    ('carla'            ,'carla'            ,'2012-03-23'    ,'2025-05-08'   ,'foto_claraTReste.png'    ,'bio'  ),
    ('diego'            ,'NaoEoDiego'       ,'2000-09-11'    ,'2025-05-05'   ,'foto_perfil_Blank.png'   ,'gloria aos bancos'),
    ('abobora'          ,'Aboboras'         ,'2003-01-03'    ,'2025-05-15'   ,'foto_abobora.png'        ,'abobora'),
    ('sixbancoseven'    ,'SIXS7VEN'         ,'2008-06-07'    ,'2025-04-05'   ,'foto_sixseven.png'       ,'SIX SEVEN!!!!!!'),
    ('conta'            ,'Aurelio'          ,'2001-12-25'    ,'2025-05-13'   ,'foto_conta.png'          ,NULL),
    ('bomDIA'           ,'DIAbom'           ,'2000-09-10'    ,'2025-03-14'   ,'foto_diaSOL.png'         ,'se você esta vendo isso, bom dia'),
    ('yay'              ,'yay :D'           ,'1998-08-27'    ,'2025-08-06'   ,'foto_yay.png'            ,'yay'),
    ('shrek'            ,'shrek'            ,'2001-05-18'    ,'2025-08-12'   ,'foto_shrek.png'          ,'Somebody once told me the world was gonna roll me. I aint the sharpest tool in the shelf.'),
    ('zZzGustavozZz'    ,'gustupendo'       ,'1999-02-08'    ,'2025-07-29'   ,'foto_zZzGustavozZz.png'  ,'é sim'),
    ('agnaldo'          ,'agnaldo'          ,'1990-09-09'    ,'2025-10-01'   ,'foto_agnaldo.png'        ,'o verdadeiro agnaldo'),
    ('peixebolagato'    ,'peixe bola gatos' ,'2005-06-09'    ,'2025-10-09'   ,'foto_peixebolagato.png'  ,'O conforto dos bancos é essencial para deleitar da vida em sociedade.'),
    ('kinger'           ,'kinger'           ,'1969-12-27'    ,'2025-11-15'   ,'foto_kinger.png'         ,'I love bugs!'),
    ('queenie'          ,'queenie'          ,'1969-10-04'    ,'2025-11-15'   ,'foto_queenie.png'        ,NULL),
    ('theknight'        ,'the KNIGHT'       ,'2000-02-24'    ,'2025-11-08'   ,'foto_theknight.png'      ,'o.o'),
    ('babaisme'         ,'babaisyou'        ,'2009-03-13'    ,'2025-12-01'   ,'foto_babaisme.png'       ,'me is baba!'),
    ('red_is_sus'       ,'imposter'         ,'2008-06-15'    ,'2025-12-07'   ,'foto_red_is_sus.png'     ,'amogos'),
    ('jam_saltram'      ,'jam saltram'      ,'1985-04-23'    ,'2025-09-09'   ,'foto_jim_saltram.png'    ,'Vocês usam RAM nesse site?! Que antiquado...'),
    ('mrpuzzles'        ,'Mr. Puzzles'      ,'2000-10-31'    ,'2025-12-24'   ,'foto_mrpuzzles.png'      ,'e v i l   b e n c h')
;

INSERT INTO segue
    (user_tag1  , user_tag2)    VALUES
    ('ana'          , 'carla'),
    ('yay'          , 'bruno'),
    ('sixbancoseven', 'conta'),
    ('sixbancoseven', 'bomDIA'),
    ('yay'          , 'sixbancoseven'),
    ('yay'          , 'abobora'),
    ('sixbancoseven', 'yay'),
    ('carla'        , 'diego'),
    ('yay'          , 'ana'),
    ('yay'          , 'conta'),
    ('yay'          , 'bomDIA'),
    ('ana'          , 'diego'),
    ('bruno'        , 'ana'),
    ('ana'          , 'bruno'),
    ('sixbancoseven', 'abobora'),
    ('bruno'        ,'sixbancoseven'),
    ('sixbancoseven', 'bruno'),
    ('ana'          ,'sixbancoseven'),
    ('carla'        ,'sixbancoseven'),
    ('conta'        ,'sixbancoseven'),
    ('sixbancoseven', 'carla'),
    ('yay'          , 'carla'),
    ('yay'          , 'diego'),
    ('diego'        ,'sixbancoseven'),
    ('bomDIA'       ,'sixbancoseven'),
    ('kinger'       , 'queenie'),
    ('queenie'      , 'kinger'),
    ('shrek'        , 'diego'),
    ('diego'        , 'shrek'),
    ('zZzGustavozZz', 'agnaldo'),
    ('agnaldo'      , 'zZzGustavozZz'),
    ('peixebolagato', 'diego'),
    ('diego'        , 'peixebolagato'),
    ('mrpuzzles'    , 'peixebolagato'),
    ('jam_saltram'  , 'conta'),
    ('conta'        , 'jam_saltram'),
    ('babaisme'     , 'yay'),
    ('yay'          , 'babaisme'),
    ('red_is_sus'   , 'theknight'),
    ('theknight'    , 'babaisme'),
    ('abobora'      , 'shrek'),
    ('shrek'        , 'abobora'),
    ('bomDIA'       , 'yay'),
    ('carla'        , 'babaisme'),
    ('bruno'        , 'zZzGustavozZz'),
    ('zZzGustavozZz', 'bruno'),
    ('kinger'       , 'abobora'),
    ('queenie'      , 'bomDIA'),
    ('agnaldo'      , 'shrek'),
    ('peixebolagato', 'mrpuzzles'),
    ('theknight'    , 'diego'),
    ('red_is_sus'   , 'conta'),
    ('jam_saltram'  , 'zZzGustavozZz'),
    ('babaisme'     , 'red_is_sus'),
    ('mrpuzzles'    , 'sixbancoseven'),
    ('shrek'        , 'kinger'),
    ('agnaldo'      , 'peixebolagato')
;

UPDATE usuario SET seguidores = (
    SELECT COUNT(user_tag2) 
    FROM segue
    WHERE (user_tag2 = user_tag)
);

UPDATE usuario SET seguindo = (
    SELECT COUNT(user_tag1) 
    FROM segue
    WHERE (user_tag1 = user_tag)
);

INSERT INTO tag (nome) VALUES
('possui encosto'),
('possui braço'),
('acolchoado'),
('individual'),
('social'),
('poltrona'),
('material: madeira'),
('material: metal'),
('material: pedra'),
('material: plástico'),
('dá para deitar'),
('acompanha uma mesa'),
('carteira'),
('em interior'),
('ar livre'),
('air fryer acoplada');

INSERT INTO localizacao 
    (nome   , anguloX, anguloY) VALUES
    ('IC'   , -22.81372610472813    , -47.06384660893944 ),
    ('CB'   , -22.817531128749707   , -47.06858811274335 ),
    ('IFGW' , -22.81749878775169    , -47.067696591066365),
    ('DEQ'  , -22.816459199417327   , -47.06721778613684 ),
    ('PB'   , -22.817473631157807   , -47.07067376992894 ),
    ('IQ'   , -22.81868990367614    , -47.068259447906556 ),
    ('FEA'  , -22.820505070964888   , -47.067722194687036);

INSERT INTO assento 
(id , data_publicacao   , estado      , nome_localizacao) VALUES
(1          , '2026-10-01'      , 'existe'    , 'IC'),
(2          , '2026-09-01'      , 'existe'    , 'IC'),
(3          , '2026-08-01'      , 'existe'    , 'IC'),
(4          , '2026-07-01'      , 'existe'    , 'IC'),
(5          , '2026-06-01'      , 'existe'    , 'IC'),
(6          , '2026-05-01'      , 'quebrado'  , 'IC'),
(7          , '2026-04-01'      , 'existe'    , 'IFGW'),
(8          , '2026-03-01'      , 'existe'    , 'IFGW'),
(9          , '2026-02-01'      , 'existe'    , 'CB'),
(10         , '2026-01-02'      , 'existe'    , 'CB'),
(11         , '2026-01-01'      , 'existe'    , 'CB'),
(12         , '2026-01-01'      , 'existe'    , 'CB'),
(13         , '2026-08-04'      , 'existe'    , 'DEQ'),
(14         , '2026-09-03'      , 'existe'    , 'PB'),
(15         , '2026-09-12'      , 'nao existe', 'IQ'),
(16         , '2026-05-02'      , 'existe'    , 'IQ'),
(17         , '2026-02-09'      , 'existe'    , 'FEA'),
(18         , '2026-11-23'      , 'existe'    , 'FEA');

INSERT INTO foto (file_path, id_assento) VALUES
('000000001.jpg', 1),
('000000002.jpg', 2),
('000000003.jpg', 3),
('000000004.jpg', 3),
('000000005.jpg', 4),
('000000006.jpg', 4),
('000000007.jpg', 5),
('000000008.jpg', 6),
('000000009.jpg', 7),
('000000010.jpg', 8),
('000000011.jpg', 8),
('000000012.jpg', 8),
('000000013.jpg', 9),
('000000014.jpg', 9),
('000000015.jpg', 9),
('000000016.jpg', 10),
('000000017.jpg', 10),
('000000018.jpg', 11),
('000000019.jpg', 12),
('000000020.jpg', 12),
('000000021.jpg', 12),
('000000022.jpg', 13),
('000000023.jpg', 14),
('000000024.jpg', 14),
('000000025.jpg', 15),
('000000026.jpg', 15),
('000000027.jpg', 16),
('000000028.jpg', 17),
('000000029.jpg', 17),
('000000030.jpg', 18);

INSERT INTO fabricante (nome, cnpj) VALUES
('Tramontana S.A.', '12.345.678/0001-90'),
('Tak&Stik Móveis', '98.765.432/0001-10'),
('Ikéia Brasil', '11.222.333/0001-44'),
('Herman Muller', '55.666.777/0001-88'),
('Marfinito Plásticos', '44.555.666/0001-99'),
('Void Benches', '00.000.000/0000-00'),
('Caine & Abel Seats and Adventures Co', '57.575.757/5757-57'),
('Chico Bancos', '11.111.111/1111-11');

INSERT INTO produz (cnpj_fabricante, id_assento) VALUES
('12.345.678/0001-90', 1),
('12.345.678/0001-90', 2),
('44.555.666/0001-99', 3),
('44.555.666/0001-99', 4),
('55.666.777/0001-88', 5),
('12.345.678/0001-90', 6),
('98.765.432/0001-10', 7),
('98.765.432/0001-10', 8),
('11.222.333/0001-44', 9),
('11.222.333/0001-44', 10),
('11.222.333/0001-44', 11),
('98.765.432/0001-10', 12),
('00.000.000/0000-00', 13),
('57.575.757/5757-57', 14),
('57.575.757/5757-57', 15),
('11.111.111/1111-11', 16),
('57.575.757/5757-57', 17),
('11.111.111/1111-11', 18);

-- tags que descrevem o assento de id 1, e assim para os outros assentos
INSERT INTO descreve (id_tag, id_assento)
SELECT id, 1
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'acompanha uma mesa',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 2
FROM tag
WHERE nome IN (
    'possui encosto',
    'acolchoado',
    'social',
    'dá para deitar',
    'em interior'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 3
FROM tag
WHERE nome IN (
    'possui encosto',
    'individual',
    'material: plástico',
    'acompanha uma mesa',
    'carteira',
    'em interior'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 4
FROM tag
WHERE nome IN (
    'individual',
    'em interior'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 5
FROM tag
WHERE nome IN (
    'possui encosto',
    'possui braço',
    'acolchoado',
    'individual',
    'em interior'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 6
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 7
FROM tag
WHERE nome IN (
    'social',
    'acompanha uma mesa',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 8
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 9
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'acompanha uma mesa',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 10
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'acompanha uma mesa',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 11
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 12
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 13
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'acompanha uma mesa',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 14
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 15
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 16
FROM tag
WHERE nome IN (
    'social',
    'material: pedra',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 17
FROM tag
WHERE nome IN (
    'possui encosto',
    'possui braço',
    'social',
    'material: madeira',
    'dá para deitar',
    'ar livre'
);

INSERT INTO descreve (id_tag, id_assento)
SELECT id, 18
FROM tag
WHERE nome IN (
    'possui encosto',
    'social',
    'material: metal',
    'dá para deitar',
    'ar livre'
);


INSERT INTO avalia
    (user_tag, id_assento, nota, data_avaliacao, comentario) VALUES
    ('ana'             ,  1, 5, '2026-10-02', 'Sombra o dia todo, ótimo para ler'),
    ('ana'             ,  6, 3, '2026-09-10', 'Ok, mas fica perto do barulho'),
    ('ana'             ,  7, 4, '2026-04-12', NULL),
    ('bruno'           ,  1, 4, '2026-10-05', 'Bom, só falta uma tomada'),
    ('bruno'           ,  3, 2, '2026-08-15', 'Dói quando eu sento'),
    ('bruno'           , 12, 1, '2026-01-20', 'Quebrado, não dá para sentar'),
    ('carla'           ,  1, 5, '2026-10-10', NULL),
    ('carla'           ,  8, 4, '2026-05-18', 'Tranquilo à tarde'),
    ('carla'           ,  9, 3, '2026-02-25', NULL),
    ('sixbancoseven'   ,  4, 4, '2026-07-21', NULL),
    ('sixbancoseven'   , 11, 5, '2026-01-14', 'Melhor do CB'),
    ('sixbancoseven'   , 12, 2, '2026-06-07', 'Bate sol forte'),
    ('diego'           ,  7, 2, '2026-04-29', NULL),
    ('diego'           , 11, 3, '2026-02-01', NULL),
    ('diego'           , 14, 5, '2026-09-02', NULL),
    ('diego'           , 18, 4, '2026-09-03', NULL),
    ('abobora'         , 17, 4, '2026-10-02', 'É bom, lugar muito chill'),
    ('abobora'         , 16, 2, '2026-10-02', 'eu odeio química'),
    ('conta'           , 11, 3, '2026-10-03', 'Mediano.'),
    ('conta'           , 15, 3, '2026-10-03', 'Mediano.'),
    ('conta'           , 16, 3, '2026-10-03', 'Mediano.'),
    ('conta'           , 17, 3, '2026-10-03', 'Mediano.'),
    ('bomDIA'          , 17, 5, '2026-06-01', 'bom dia'),
    ('bomDIA'          , 15, 5, '2026-07-01', 'bom dia'),
    ('bomDIA'          ,  6, 5, '2026-08-01', 'bom dia'),
    ('yay'             , 14, 3, '2026-02-28', 'É um dos bancos já feitos.'),
    ('yay'             , 11, 5, '2026-03-04', 'yupeee'),
    ('shrek'           , 11, 5, '2026-11-11',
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
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠉⠛⠻⠿⠿⠿⠿⠛⠉⠀⠀⠀bom, pó sentá'),
    ('zZzGustavozZz'   , 13, 4, '2026-06-30', 'Meio escuro à noite, mas perto da rua'),
    ('zZzGustavozZz'   , 17, 4, '2026-07-06', 'Não é ruim'),
    ('zZzGustavozZz'   , 14, 3, '2026-07-25', NULL),
    ('agnaldo'         , 14, 1, '2026-04-20', NULL),
    ('agnaldo'         , 15, 2, '2026-04-21', NULL),
    ('agnaldo'         , 17, 3, '2026-06-22', NULL),
    ('agnaldo'         , 18, 3, '2026-09-27', NULL),
    ('peixebolagato'   , 11, 5, '2026-08-30', 'eu aprovo'),
    ('peixebolagato'   ,  2, 5, '2026-10-30', 'acolchoado e perfeito pra descansar, e melhor ainda quanto tem coffee break por perto'),
    ('kinger'          ,  7, 5, '2026-06-15', 'There are bugs around! I love them :D'),
    ('kinger'          , 12, 5, '2026-07-09', 'Such a nice view of the sky, I love lying down on it at night and stargazing!'),
    ('queenie'         , 12, 5, '2026-07-09', 'Love the vibes at night <3'),
    ('queenie'         ,  1, 4, '2026-08-02', NULL),
    ('queenie'         , 15, 2, '2026-06-08', 'Not so comfortable, pretty badly positioned'),
    ('queenie'         ,  6, 4, '2026-11-20', 'Fresh air'),
    ('theknight'       , 17, 5, '2026-09-04', NULL),
    ('theknight'       , 18, 5, '2026-09-04', NULL),
    ('babaisme'        , 14, 5, '2026-11-03', 'baba is sit :3'),
    ('babaisme'        ,  4, 5, '2026-11-17', 'outlet is near, phone is charge'),
    ('red_is_sus'      , 11, 2, '2026-04-01', 'ඞ'),
    ('jam_saltram'     ,  4, 4, '2026-11-01', 'Truly affordable.'),
    ('jam_saltram'     ,  2, 3, '2026-11-01', 'Mildly disappointing.'),
    ('jam_saltram'     ,  7, 3, '2026-11-01', NULL),
    ('jam_saltram'     ,  5, 2, '2026-11-01', NULL),
    ('jam_saltram'     ,  8, 2, '2026-11-01', NULL),
    ('jam_saltram'     , 11, 3, '2026-11-01', NULL),
    ('jam_saltram'     , 13, 1, '2026-11-01', 'claude, write the worst review ever trash talking this bench, make no mistakes'),
    ('jam_saltram'     , 15, 2, '2026-11-01', NULL),
    ('mrpuzzles'       , 12, 4, '2026-11-28', 'Bench is perfect, but im giving it a 4 because im sad')
;



UPDATE usuario SET rate_5 = COALESCE((
    SELECT COUNT(avalia.user_tag) 
    FROM avalia
    WHERE (usuario.user_tag = avalia.user_tag AND avalia.nota = 5)
),0)
;

UPDATE usuario SET rate_4 = COALESCE((
    SELECT COUNT(avalia.user_tag) 
    FROM avalia
    WHERE (usuario.user_tag = avalia.user_tag AND avalia.nota = 4)
),0)
;

UPDATE usuario SET rate_3 = COALESCE((
    SELECT COUNT(avalia.user_tag) 
    FROM avalia
    WHERE (usuario.user_tag = avalia.user_tag AND avalia.nota = 3)
),0)
;

UPDATE usuario SET rate_2 = COALESCE((
    SELECT COUNT(avalia.user_tag) 
    FROM avalia
    WHERE (usuario.user_tag = avalia.user_tag AND avalia.nota = 2)
),0)
;

UPDATE usuario SET rate_1 = COALESCE((
    SELECT COUNT(avalia.user_tag) 
    FROM avalia
    WHERE (usuario.user_tag = avalia.user_tag AND avalia.nota = 1)
),0)
;


UPDATE usuario SET n_bancos_avaliados = (rate_5 + rate_4 + rate_3 + rate_2 + rate_1);

UPDATE usuario SET media_rate = 
    ROUND(COALESCE(((5 * rate_5) + (4* rate_4) + (3 * rate_3) + (2 * rate_2) + (1.0 * rate_1))/(n_bancos_avaliados),0),2)
;



INSERT INTO moderador (mod_tag, username, role) VALUES
('Avaliadora',  'AnaAvalia', 'VIP'),
('Gynn', 'Bgoy', 'moderador');

INSERT INTO sugestao (id_sugestao, estado, data_de_envio, user_tag, nome_local, estado_assento, coordenadas, mod_tag, data_analise, justificativa) VALUES
(1,  'aprovada',  '2025-12-20', 'ana',           'IC',   'existe',     '-22.8147,-47.0647', 'Avaliadora', '2025-12-22', NULL),
(2,  'rejeitada', '2026-03-02', 'bruno',         'CB',   'existe',     NULL,                'Gynn',       '2026-03-04', 'Local sem assento visível na foto'),
(3,  'pendente',  '2026-10-20', 'carla',         'IC',   'existe',     '-22.8150,-47.0650', NULL,         NULL,         NULL),
(4,  'pendente',  '2026-10-25', 'diego',         'CB',   'existe',     NULL,                NULL,         NULL,         NULL),
(5,  'aprovada',  '2026-09-28', 'ana',           'IC',   'existe',     NULL,                'Gynn',       '2026-09-30', NULL),
(6,  'pendente',  '2026-11-01', 'abobora',       'IFGW', 'nao existe', '-22.8160,-47.0660', NULL,         NULL,         NULL),
(7,  'aprovada',  '2026-01-15', 'sixbancoseven', 'CB',   'quebrado',   NULL,                'Avaliadora', '2026-01-16', NULL),
(8,  'rejeitada', '2026-04-10', 'conta',         'IC',   'existe',     NULL,                'Gynn',       '2026-04-12', 'Já existe um banco cadastrado nessa exata coordenada'),
(9,  'pendente',  '2026-11-02', 'bomDIA',        'IFGW', 'existe',     '-22.8162,-47.0665', NULL,         NULL,         NULL),
(10, 'pendente',  '2026-11-02', 'yay',           'CB',   'nao existe', NULL,                NULL,         NULL,         NULL);

INSERT INTO manutencao (id_manutencao, data_de_envio, tipo_manutencao, estado, id_assento, user_tag, mod_tag, data_analise, justificativa) VALUES
(1,  '2026-09-12', 'quebrado',    'aprovada',  6,  'ana',           'Avaliadora', '2026-09-14', 'Assento quebrado confirmado pela foto'),
(2,  '2026-10-28', 'nao existe',  'rejeitada', 3,  'bruno',         'Gynn',       '2026-10-29', 'Banco existe'),
(3,  '2026-05-20', 'inacessivel', 'pendente',  8,  'carla',         NULL,         NULL,         NULL),
(4,  '2026-03-05', 'inacessivel', 'pendente',  4,  'diego',         NULL,         NULL,         NULL),
(5,  '2026-04-02', 'nao existe',  'pendente',  7,  'yay',           NULL,         NULL,         NULL),
(6,  '2026-08-10', 'nao existe',  'pendente',  5,  'abobora',       NULL,         NULL,         NULL),
(7,  '2026-09-01', 'inacessivel', 'aprovada',  1,  'sixbancoseven', 'Gynn',       '2026-09-05', 'Assento inacessivel confimado'),
(8,  '2026-01-11', 'quebrado',    'pendente',  2,  'conta',         NULL,         NULL,         NULL),
(9,  '2026-02-08', 'inacessivel', 'pendente',  11, 'bomDIA',        NULL,         NULL,         NULL),
(10, '2026-01-01', 'nao existe',  'rejeitada', 12, 'conta',         'Avaliadora', '2026-01-03', 'Falso relato'),
(11, '2026-02-23', 'nao existe',  'pendente',  10, 'yay',           NULL,         NULL,         NULL);
