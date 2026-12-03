PRAGMA foreign_keys = ON;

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
    id                  INT         NOT NULL,
    data_publicacao     DATE        NOT NULL,
    estado              VARCHAR(32) NOT NULL,
    nome_localizacao    VARCHAR(32) NOT NULL,
    FOREIGN KEY (nome_localizacao) REFERENCES localizacao(nome),
    PRIMARY KEY (id),
    CHECK (estado IN ('existe', 'nao existe', 'quebrado', 'inacessivel'))
);

CREATE TABLE foto (
    file_path  VARCHAR(128) NOT NULL,
    id_assento INT          NOT NULL,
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
    id_assento      INT         NOT NULL,
    PRIMARY KEY (cnpj_fabricante, id_assento),
    FOREIGN KEY (cnpj_fabricante) REFERENCES fabricante(cnpj),
    FOREIGN KEY (id_assento) REFERENCES assento(id)
);

CREATE TABLE descreve (
    id_tag     INT NOT NULL,
    id_assento INT NOT NULL,
    FOREIGN KEY (id_tag) REFERENCES tag(id),
    FOREIGN KEY (id_assento) REFERENCES assento(id)
);

CREATE TABLE avalia (
    user_tag       VARCHAR(16) NOT NULL,
    id_assento     INT         NOT NULL,
    nota           INT         NOT NULL,
    data_avaliacao DATE        NOT NULL,
    comentario     VARCHAR(512),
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
    id_sugestao    INT         NOT NULL,
    estado         VARCHAR(16) NOT NULL DEFAULT 'pendente',
    data_de_envio  DATE        NOT NULL,
    user_tag       VARCHAR(16) NOT NULL,
    nome_local     VARCHAR(32) NOT NULL,
    estado_assento VARCHAR(32) NOT NULL,
    coordenadas    VARCHAR(50),
    mod_tag        VARCHAR(16),
    data_analise   DATE,
    justificativa  VARCHAR(150),
    PRIMARY KEY (id_sugestao),
    FOREIGN KEY (user_tag) REFERENCES usuario(user_tag),
    FOREIGN KEY (nome_local) REFERENCES localizacao(nome),
    FOREIGN KEY (mod_tag) REFERENCES moderador(mod_tag),
    CHECK (estado IN ('pendente','aprovada','rejeitada')),
    CHECK (estado_assento IN ('existe', 'nao existe', 'quebrado', 'inacessivel'))
);

CREATE TABLE manutencao (
    id_manutencao   INT         NOT NULL,
    data_de_envio   DATE        NOT NULL,
    tipo_manutencao VARCHAR(16) NOT NULL,
    estado          VARCHAR(16) NOT NULL DEFAULT 'pendente',
    id_assento      INT         NOT NULL,
    user_tag        VARCHAR(16) NOT NULL,
    mod_tag         VARCHAR(16),
    data_analise    DATE,
    justificativa   VARCHAR(150),
    PRIMARY KEY (id_manutencao),
    FOREIGN KEY (id_assento) REFERENCES assento(id),
    FOREIGN KEY (user_tag) REFERENCES usuario(user_tag),
    FOREIGN KEY (mod_tag) REFERENCES moderador(mod_tag),
    CHECK (tipo_manutencao IN ('quebrado', 'inacessivel', 'nao existe')),
    CHECK (estado IN ('pendente', 'aprovada', 'rejeitada'))
);