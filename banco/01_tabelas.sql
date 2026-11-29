-- =============================================================================
-- Presente | Sistema de Controle e Registro de Presença Escolar com Biometria
-- 01_tabelas.sql: criação das tabelas, chaves, constraints e índices
-- Banco: MySQL 8.4 (InnoDB, utf8mb4) | Compatível com Java 17 + Spring Boot/JPA
--
-- Convenções
--   * Tabelas e colunas em snake_case, no singular.
--   * Toda PK se chama "id" e é BIGINT AUTO_INCREMENT (Long no Java).
--   * FKs se chamam <entidade>_id e também são BIGINT.
--   * Valores predefinidos usam VARCHAR + CHECK (nunca ENUM). Os valores em
--     MAIÚSCULAS correspondem a enums Java com @Enumerated(EnumType.STRING).
--   * Datas e horas em DATETIME(3), sempre gravadas em UTC pela aplicação.
--   * Nomes de constraints: pk_, fk_, uk_, ck_; índices: ix_.
--   * FKs sem CASCADE: nada é apagado em cascata (usuários são só inativados,
--     faltas nunca são apagadas). O MySQL também proíbe ações referenciais em
--     colunas usadas em CHECK, o que reforça essa escolha.
-- =============================================================================

SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- -----------------------------------------------------------------------------
-- 1. Usuários e perfis (RDA01, RN01, RN02, RN11, RNF24)
-- -----------------------------------------------------------------------------
CREATE TABLE usuario (
    id                       BIGINT        NOT NULL AUTO_INCREMENT,
    nome_completo            VARCHAR(150)  NOT NULL,
    email                    VARCHAR(254)  NOT NULL,
    matricula                VARCHAR(30)   NOT NULL,
    perfil                   VARCHAR(20)   NOT NULL,
    senha_hash               VARCHAR(255)  NOT NULL COMMENT 'Hash BCrypt/Argon2. Nunca a senha em texto (RNF24)',
    senha_provisoria         BOOLEAN       NOT NULL DEFAULT TRUE COMMENT 'Troca obrigatória no primeiro acesso (RN02)',
    status                   VARCHAR(10)   NOT NULL DEFAULT 'ATIVO',
    tentativas_login_falhas  INT           NOT NULL DEFAULT 0 COMMENT 'Falhas seguidas; zera no login com sucesso (RN01)',
    bloqueado_ate            DATETIME(3)   NULL     COMMENT 'Bloqueio de 15 min após 5 falhas (RN01)',
    ultimo_login_em          DATETIME(3)   NULL,
    inativado_em             DATETIME(3)   NULL,
    motivo_inativacao        VARCHAR(255)  NULL,
    criado_por_id            BIGINT        NULL     COMMENT 'Administrador que cadastrou (RN02). Nulo só no primeiro admin',
    criado_em                DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    atualizado_em            DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    versao                   BIGINT        NOT NULL DEFAULT 0 COMMENT 'Bloqueio otimista (@Version)',
    CONSTRAINT pk_usuario PRIMARY KEY (id),
    CONSTRAINT uk_usuario_email UNIQUE (email),
    CONSTRAINT uk_usuario_matricula UNIQUE (matricula),
    CONSTRAINT uk_usuario_id_perfil UNIQUE (id, perfil),
    CONSTRAINT ck_usuario_perfil CHECK (perfil IN ('ADMINISTRADOR', 'PROFESSOR', 'ALUNO')),
    CONSTRAINT ck_usuario_status CHECK (status IN ('ATIVO', 'INATIVO')),
    CONSTRAINT ck_usuario_inativacao CHECK ((status = 'INATIVO') = (inativado_em IS NOT NULL)),
    CONSTRAINT ck_usuario_tentativas CHECK (tentativas_login_falhas >= 0),
    CONSTRAINT ck_usuario_email CHECK (email LIKE '_%@_%._%'),
    CONSTRAINT ck_usuario_nome CHECK (CHAR_LENGTH(TRIM(nome_completo)) >= 3),
    CONSTRAINT fk_usuario_criado_por FOREIGN KEY (criado_por_id) REFERENCES usuario (id)
) COMMENT = 'Dados comuns de todos os perfis. Usuários nunca são excluídos, apenas inativados (RN11)';

CREATE INDEX ix_usuario_perfil_status ON usuario (perfil, status, nome_completo);

-- Subtipos: a FK composta (id, perfil) garante que a linha de "aluno" só
-- exista para um usuário com perfil ALUNO, e assim por diante. Isso permite
-- que outras tabelas referenciem exatamente o perfil correto (ex.: turma ->
-- professor, biometria -> aluno). No JPA: @Inheritance(strategy = JOINED).
CREATE TABLE administrador (
    id      BIGINT       NOT NULL,
    perfil  VARCHAR(20)  NOT NULL DEFAULT 'ADMINISTRADOR',
    CONSTRAINT pk_administrador PRIMARY KEY (id),
    CONSTRAINT ck_administrador_perfil CHECK (perfil = 'ADMINISTRADOR'),
    CONSTRAINT fk_administrador_usuario FOREIGN KEY (id, perfil) REFERENCES usuario (id, perfil)
) COMMENT = 'Subtipo de usuario com perfil ADMINISTRADOR';

CREATE TABLE professor (
    id      BIGINT       NOT NULL,
    perfil  VARCHAR(20)  NOT NULL DEFAULT 'PROFESSOR',
    CONSTRAINT pk_professor PRIMARY KEY (id),
    CONSTRAINT ck_professor_perfil CHECK (perfil = 'PROFESSOR'),
    CONSTRAINT fk_professor_usuario FOREIGN KEY (id, perfil) REFERENCES usuario (id, perfil)
) COMMENT = 'Subtipo de usuario com perfil PROFESSOR';

CREATE TABLE aluno (
    id      BIGINT       NOT NULL,
    perfil  VARCHAR(20)  NOT NULL DEFAULT 'ALUNO',
    CONSTRAINT pk_aluno PRIMARY KEY (id),
    CONSTRAINT ck_aluno_perfil CHECK (perfil = 'ALUNO'),
    CONSTRAINT fk_aluno_usuario FOREIGN KEY (id, perfil) REFERENCES usuario (id, perfil)
) COMMENT = 'Subtipo de usuario com perfil ALUNO';

-- -----------------------------------------------------------------------------
-- 2. Estrutura acadêmica (RN14, RN15, RF19 a RF22)
-- -----------------------------------------------------------------------------
CREATE TABLE periodo_letivo (
    id           BIGINT       NOT NULL AUTO_INCREMENT,
    descricao    VARCHAR(60)  NOT NULL,
    data_inicio  DATE         NOT NULL,
    data_fim     DATE         NOT NULL,
    criado_em    DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_periodo_letivo PRIMARY KEY (id),
    CONSTRAINT uk_periodo_letivo_descricao UNIQUE (descricao),
    CONSTRAINT ck_periodo_letivo_datas CHECK (data_fim > data_inicio)
) COMMENT = 'Ano ou semestre letivo ao qual a turma pertence';

CREATE TABLE sala (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    nome        VARCHAR(40)  NOT NULL,
    status      VARCHAR(10)  NOT NULL DEFAULT 'ATIVA',
    criado_em   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_sala PRIMARY KEY (id),
    CONSTRAINT uk_sala_nome UNIQUE (nome),
    CONSTRAINT ck_sala_status CHECK (status IN ('ATIVA', 'INATIVA'))
) COMMENT = 'Sala física onde a turma tem aula e o terminal fica instalado';

CREATE TABLE terminal (
    id                         BIGINT        NOT NULL AUTO_INCREMENT,
    identificador_dispositivo  VARCHAR(64)   NOT NULL COMMENT 'ID único do tablet Android',
    sala_id                    BIGINT        NOT NULL,
    status                     VARCHAR(10)   NOT NULL DEFAULT 'ATIVO',
    credencial_hash            VARCHAR(255)  NOT NULL COMMENT 'Hash da credencial que o terminal usa para se autenticar na API',
    ultimo_contato_em          DATETIME(3)   NULL COMMENT 'Último sinal recebido (online/offline no painel)',
    sala_ativa_id              BIGINT GENERATED ALWAYS AS (CASE WHEN status = 'ATIVO' THEN sala_id END) STORED
                               COMMENT 'Coluna técnica: garante no máximo um terminal ativo por sala',
    criado_em                  DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    atualizado_em              DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_terminal PRIMARY KEY (id),
    CONSTRAINT uk_terminal_dispositivo UNIQUE (identificador_dispositivo),
    CONSTRAINT uk_terminal_sala_ativa UNIQUE (sala_ativa_id),
    CONSTRAINT ck_terminal_status CHECK (status IN ('ATIVO', 'INATIVO')),
    CONSTRAINT fk_terminal_sala FOREIGN KEY (sala_id) REFERENCES sala (id)
) COMMENT = 'Tablet com leitor biométrico vinculado a uma sala (RDA07, RF07)';

CREATE TABLE disciplina (
    id             BIGINT        NOT NULL AUTO_INCREMENT,
    codigo         VARCHAR(20)   NOT NULL,
    nome           VARCHAR(120)  NOT NULL,
    carga_horaria  INT           NOT NULL COMMENT 'Carga horária em horas',
    criado_em      DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    atualizado_em  DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_disciplina PRIMARY KEY (id),
    CONSTRAINT uk_disciplina_codigo UNIQUE (codigo),
    CONSTRAINT ck_disciplina_carga CHECK (carga_horaria > 0)
) COMMENT = 'Só pode ser removida sem turmas vinculadas (RF20), garantido pela FK de turma';

CREATE TABLE turma (
    id                 BIGINT        NOT NULL AUTO_INCREMENT,
    codigo             VARCHAR(30)   NOT NULL,
    nome               VARCHAR(100)  NOT NULL,
    disciplina_id      BIGINT        NOT NULL,
    professor_id       BIGINT        NOT NULL,
    periodo_letivo_id  BIGINT        NOT NULL,
    sala_id            BIGINT        NOT NULL,
    criado_em          DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    atualizado_em      DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    versao             BIGINT        NOT NULL DEFAULT 0,
    CONSTRAINT pk_turma PRIMARY KEY (id),
    CONSTRAINT uk_turma_codigo UNIQUE (codigo),
    CONSTRAINT fk_turma_disciplina FOREIGN KEY (disciplina_id) REFERENCES disciplina (id),
    CONSTRAINT fk_turma_professor FOREIGN KEY (professor_id) REFERENCES professor (id),
    CONSTRAINT fk_turma_periodo_letivo FOREIGN KEY (periodo_letivo_id) REFERENCES periodo_letivo (id),
    CONSTRAINT fk_turma_sala FOREIGN KEY (sala_id) REFERENCES sala (id)
) COMMENT = 'Oferta de uma disciplina, com professor, período letivo e sala (RN15)';

-- "Minhas turmas" do professor em um período (também atende a FK professor_id)
CREATE INDEX ix_turma_professor_periodo ON turma (professor_id, periodo_letivo_id);

CREATE TABLE turma_horario (
    id           BIGINT  NOT NULL AUTO_INCREMENT,
    turma_id     BIGINT  NOT NULL,
    dia_semana   INT     NOT NULL COMMENT 'ISO-8601: 1 = segunda ... 7 = domingo (java.time.DayOfWeek)',
    hora_inicio  TIME    NOT NULL,
    hora_fim     TIME    NOT NULL,
    CONSTRAINT pk_turma_horario PRIMARY KEY (id),
    CONSTRAINT uk_turma_horario UNIQUE (turma_id, dia_semana, hora_inicio),
    CONSTRAINT ck_turma_horario_dia CHECK (dia_semana BETWEEN 1 AND 7),
    CONSTRAINT ck_turma_horario_horas CHECK (hora_fim > hora_inicio),
    CONSTRAINT fk_turma_horario_turma FOREIGN KEY (turma_id) REFERENCES turma (id)
) COMMENT = 'Grade semanal da turma: base para validar "dentro do horário da aula" (RN04)';

-- Terminal pergunta "qual aula acontece agora nesta sala?"
CREATE INDEX ix_turma_horario_dia_hora ON turma_horario (dia_semana, hora_inicio, hora_fim);

CREATE TABLE turma_aluno (
    id               BIGINT       NOT NULL AUTO_INCREMENT,
    turma_id         BIGINT       NOT NULL,
    aluno_id         BIGINT       NOT NULL,
    situacao         VARCHAR(10)  NOT NULL DEFAULT 'ATIVA',
    incluido_em      DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    incluido_por_id  BIGINT       NOT NULL,
    removido_em      DATETIME(3)  NULL,
    removido_por_id  BIGINT       NULL,
    CONSTRAINT pk_turma_aluno PRIMARY KEY (id),
    CONSTRAINT uk_turma_aluno UNIQUE (turma_id, aluno_id),
    CONSTRAINT ck_turma_aluno_situacao CHECK (situacao IN ('ATIVA', 'REMOVIDA')),
    CONSTRAINT ck_turma_aluno_remocao CHECK ((situacao = 'REMOVIDA') = (removido_em IS NOT NULL AND removido_por_id IS NOT NULL)),
    CONSTRAINT fk_turma_aluno_turma FOREIGN KEY (turma_id) REFERENCES turma (id),
    CONSTRAINT fk_turma_aluno_aluno FOREIGN KEY (aluno_id) REFERENCES aluno (id),
    CONSTRAINT fk_turma_aluno_incluido_por FOREIGN KEY (incluido_por_id) REFERENCES administrador (id),
    CONSTRAINT fk_turma_aluno_removido_por FOREIGN KEY (removido_por_id) REFERENCES administrador (id)
) COMMENT = 'Matrícula do aluno na turma. A remoção é lógica para preservar o histórico';

-- "Minhas disciplinas" do aluno (também atende a FK aluno_id)
CREATE INDEX ix_turma_aluno_aluno ON turma_aluno (aluno_id, situacao);

-- -----------------------------------------------------------------------------
-- 3. Consentimento e biometria (RDA02, RDA03, RN03, RN11, RE06, RE07, RF26, LGPD)
-- -----------------------------------------------------------------------------
CREATE TABLE consentimento (
    id                      BIGINT        NOT NULL AUTO_INCREMENT,
    aluno_id                BIGINT        NOT NULL,
    responsavel_nome        VARCHAR(150)  NOT NULL,
    responsavel_parentesco  VARCHAR(20)   NOT NULL,
    versao_termo            VARCHAR(20)   NOT NULL,
    aceito_em               DATETIME(3)   NOT NULL,
    situacao                VARCHAR(10)   NOT NULL DEFAULT 'CONCEDIDO',
    revogado_em             DATETIME(3)   NULL,
    registrado_por_id       BIGINT        NOT NULL,
    aluno_concedido_id      BIGINT GENERATED ALWAYS AS (CASE WHEN situacao = 'CONCEDIDO' THEN aluno_id END) STORED
                            COMMENT 'Coluna técnica: no máximo um consentimento vigente por aluno',
    criado_em               DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_consentimento PRIMARY KEY (id),
    CONSTRAINT uk_consentimento_id_aluno UNIQUE (id, aluno_id),
    CONSTRAINT uk_consentimento_vigente UNIQUE (aluno_concedido_id),
    CONSTRAINT ck_consentimento_parentesco CHECK (responsavel_parentesco IN ('MAE', 'PAI', 'RESPONSAVEL_LEGAL')),
    CONSTRAINT ck_consentimento_situacao CHECK (situacao IN ('CONCEDIDO', 'REVOGADO')),
    CONSTRAINT ck_consentimento_revogacao CHECK ((situacao = 'REVOGADO') = (revogado_em IS NOT NULL)),
    CONSTRAINT ck_consentimento_datas CHECK (revogado_em IS NULL OR revogado_em >= aceito_em),
    CONSTRAINT fk_consentimento_aluno FOREIGN KEY (aluno_id) REFERENCES aluno (id),
    CONSTRAINT fk_consentimento_registrado_por FOREIGN KEY (registrado_por_id) REFERENCES administrador (id)
) COMMENT = 'Termo do responsável legal. Histórico preservado: revogar não apaga (RDA03)';

CREATE INDEX ix_consentimento_aluno ON consentimento (aluno_id, situacao);

-- TEMPLATE BIOMÉTRICO
-- O Base64 é decodificado na API e os bytes são cifrados com AES-256-GCM antes
-- de chegar aqui. Guardamos: o texto cifrado (com a tag GCM de 16 bytes ao
-- final), o IV de 12 bytes e a versão da chave (para rotação). A chave nunca
-- fica no banco. Nenhuma imagem da digital é armazenada (RDA02, RP05).
CREATE TABLE biometria (
    id                 BIGINT       NOT NULL AUTO_INCREMENT,
    aluno_id           BIGINT       NOT NULL,
    consentimento_id   BIGINT       NOT NULL,
    template_cifrado   BLOB         NOT NULL COMMENT 'Bytes do template cifrados (AES-256-GCM + tag). Nunca Base64',
    template_iv        VARBINARY(12) NOT NULL COMMENT 'Vetor de inicialização do GCM (12 bytes), único por cifragem',
    chave_versao       INT          NOT NULL DEFAULT 1 COMMENT 'Versão da chave usada (rotação de chaves)',
    formato_template   VARCHAR(20)  NOT NULL COMMENT 'Padrão do template gerado pelo SDK do leitor',
    cadastrado_por_id  BIGINT       NOT NULL COMMENT 'Administrador responsável pela coleta presencial (RO05)',
    cadastrado_em      DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    atualizado_em      DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_biometria PRIMARY KEY (id),
    CONSTRAINT uk_biometria_aluno UNIQUE (aluno_id),
    CONSTRAINT ck_biometria_formato CHECK (formato_template IN ('ISO_19794_2', 'ANSI_378', 'PROPRIETARIO')),
    CONSTRAINT ck_biometria_tamanho CHECK (OCTET_LENGTH(template_cifrado) BETWEEN 17 AND 16384),
    CONSTRAINT ck_biometria_iv CHECK (OCTET_LENGTH(template_iv) = 12),
    CONSTRAINT ck_biometria_chave CHECK (chave_versao > 0),
    -- FK composta: o consentimento precisa ser do mesmo aluno
    CONSTRAINT fk_biometria_consentimento FOREIGN KEY (consentimento_id, aluno_id) REFERENCES consentimento (id, aluno_id),
    CONSTRAINT fk_biometria_aluno FOREIGN KEY (aluno_id) REFERENCES aluno (id),
    CONSTRAINT fk_biometria_cadastrado_por FOREIGN KEY (cadastrado_por_id) REFERENCES administrador (id)
) COMMENT = 'Um template por aluno. Excluída fisicamente ao inativar o aluno ou revogar o termo (RN11, RF26)';

-- -----------------------------------------------------------------------------
-- 4. Chamada e presença (RDA04 a RDA06, RN04 a RN07, RN10)
-- -----------------------------------------------------------------------------
CREATE TABLE aula (
    id                BIGINT       NOT NULL AUTO_INCREMENT,
    turma_id          BIGINT       NOT NULL,
    turma_horario_id  BIGINT       NULL     COMMENT 'Horário da grade que originou a aula',
    terminal_id       BIGINT       NULL     COMMENT 'Terminal da sala que aceitou as leituras',
    data_aula         DATE         NOT NULL,
    hora_inicio       TIME         NOT NULL,
    hora_fim          TIME         NOT NULL,
    situacao          VARCHAR(10)  NOT NULL DEFAULT 'ABERTA',
    aberta_em         DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    aberta_por_id     BIGINT       NOT NULL,
    encerrada_em      DATETIME(3)  NULL,
    encerrada_por_id  BIGINT       NULL,
    turma_aberta_id   BIGINT GENERATED ALWAYS AS (CASE WHEN situacao = 'ABERTA' THEN turma_id END) STORED
                      COMMENT 'Coluna técnica: no máximo uma chamada aberta por turma',
    criado_em         DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    atualizado_em     DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    versao            BIGINT       NOT NULL DEFAULT 0,
    CONSTRAINT pk_aula PRIMARY KEY (id),
    CONSTRAINT uk_aula_turma_aberta UNIQUE (turma_aberta_id),
    CONSTRAINT uk_aula_horario_data UNIQUE (turma_horario_id, data_aula),
    CONSTRAINT ck_aula_situacao CHECK (situacao IN ('ABERTA', 'ENCERRADA')),
    CONSTRAINT ck_aula_horas CHECK (hora_fim > hora_inicio),
    CONSTRAINT ck_aula_encerramento CHECK ((situacao = 'ENCERRADA') = (encerrada_em IS NOT NULL)),
    CONSTRAINT ck_aula_datas CHECK (encerrada_em IS NULL OR encerrada_em >= aberta_em),
    CONSTRAINT fk_aula_turma FOREIGN KEY (turma_id) REFERENCES turma (id),
    CONSTRAINT fk_aula_turma_horario FOREIGN KEY (turma_horario_id) REFERENCES turma_horario (id),
    CONSTRAINT fk_aula_terminal FOREIGN KEY (terminal_id) REFERENCES terminal (id),
    CONSTRAINT fk_aula_aberta_por FOREIGN KEY (aberta_por_id) REFERENCES professor (id),
    CONSTRAINT fk_aula_encerrada_por FOREIGN KEY (encerrada_por_id) REFERENCES professor (id)
) COMMENT = 'Sessão de chamada de uma aula (RDA04)';

-- Histórico e relatórios por turma e data (também atende a FK turma_id)
CREATE INDEX ix_aula_turma_data ON aula (turma_id, data_aula);

CREATE TABLE presenca (
    id                    BIGINT       NOT NULL AUTO_INCREMENT,
    aula_id               BIGINT       NOT NULL,
    aluno_id              BIGINT       NOT NULL,
    situacao              VARCHAR(10)  NOT NULL COMMENT 'Situação original. A falta justificada é derivada (ver vw_presenca)',
    origem                VARCHAR(12)  NOT NULL,
    registrado_em         DATETIME(3)  NOT NULL COMMENT 'Momento da leitura ou marcação; no offline, a hora original (RN07)',
    recebido_em           DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT 'Momento em que o servidor recebeu',
    registro_offline      BOOLEAN      NOT NULL DEFAULT FALSE COMMENT 'Leitura guardada no tablet e sincronizada depois (RP08)',
    evento_terminal_uuid  CHAR(36)     NULL     COMMENT 'UUID gerado no tablet: torna a sincronização idempotente',
    terminal_id           BIGINT       NULL,
    registrado_por_id     BIGINT       NULL     COMMENT 'Usuário responsável quando a origem é MANUAL (RDA05)',
    criado_em             DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    atualizado_em         DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
    versao                BIGINT       NOT NULL DEFAULT 0,
    CONSTRAINT pk_presenca PRIMARY KEY (id),
    -- RN05/RF08: um único registro por aluno em cada aula (leituras repetidas são ignoradas)
    CONSTRAINT uk_presenca_aula_aluno UNIQUE (aula_id, aluno_id),
    CONSTRAINT uk_presenca_evento_terminal UNIQUE (evento_terminal_uuid),
    CONSTRAINT ck_presenca_situacao CHECK (situacao IN ('PRESENTE', 'AUSENTE')),
    CONSTRAINT ck_presenca_origem CHECK (origem IN ('BIOMETRIA', 'MANUAL', 'ENCERRAMENTO')),
    -- Biometria: sempre presença, sempre com terminal e sem usuário manual
    CONSTRAINT ck_presenca_biometria CHECK (origem <> 'BIOMETRIA' OR (situacao = 'PRESENTE' AND terminal_id IS NOT NULL AND registrado_por_id IS NULL)),
    -- Manual: precisa do usuário responsável
    CONSTRAINT ck_presenca_manual CHECK (origem <> 'MANUAL' OR registrado_por_id IS NOT NULL),
    -- Encerramento: ausência gerada no encerramento da chamada (RN06)
    CONSTRAINT ck_presenca_encerramento CHECK (origem <> 'ENCERRAMENTO' OR (situacao = 'AUSENTE' AND registrado_por_id IS NULL)),
    -- Offline e UUID de evento só existem para leituras do terminal
    CONSTRAINT ck_presenca_offline CHECK ((registro_offline = FALSE AND evento_terminal_uuid IS NULL) OR origem = 'BIOMETRIA'),
    CONSTRAINT ck_presenca_uuid CHECK (evento_terminal_uuid IS NULL OR evento_terminal_uuid REGEXP '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'),
    CONSTRAINT fk_presenca_aula FOREIGN KEY (aula_id) REFERENCES aula (id),
    CONSTRAINT fk_presenca_aluno FOREIGN KEY (aluno_id) REFERENCES aluno (id),
    CONSTRAINT fk_presenca_terminal FOREIGN KEY (terminal_id) REFERENCES terminal (id),
    CONSTRAINT fk_presenca_registrado_por FOREIGN KEY (registrado_por_id) REFERENCES usuario (id)
) COMMENT = 'Registro de presença ou ausência do aluno em uma aula (RDA05). Nunca é excluído (RN10)';

-- Histórico do aluno e cálculo de frequência (também atende a FK aluno_id)
CREATE INDEX ix_presenca_aluno_aula ON presenca (aluno_id, aula_id);

CREATE TABLE presenca_alteracao (
    id                 BIGINT        NOT NULL AUTO_INCREMENT,
    presenca_id        BIGINT        NOT NULL,
    situacao_anterior  VARCHAR(10)   NOT NULL,
    situacao_nova      VARCHAR(10)   NOT NULL,
    origem_anterior    VARCHAR(12)   NOT NULL,
    motivo             VARCHAR(500)  NOT NULL,
    alterado_por_id    BIGINT        NOT NULL,
    alterado_em        DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_presenca_alteracao PRIMARY KEY (id),
    CONSTRAINT ck_presenca_alteracao_situacoes CHECK (situacao_anterior IN ('PRESENTE', 'AUSENTE') AND situacao_nova IN ('PRESENTE', 'AUSENTE') AND situacao_anterior <> situacao_nova),
    CONSTRAINT ck_presenca_alteracao_origem CHECK (origem_anterior IN ('BIOMETRIA', 'MANUAL', 'ENCERRAMENTO')),
    CONSTRAINT ck_presenca_alteracao_motivo CHECK (CHAR_LENGTH(TRIM(motivo)) >= 5),
    CONSTRAINT fk_presenca_alteracao_presenca FOREIGN KEY (presenca_id) REFERENCES presenca (id),
    CONSTRAINT fk_presenca_alteracao_usuario FOREIGN KEY (alterado_por_id) REFERENCES usuario (id)
) COMMENT = 'Alterações manuais após o encerramento: exigem motivo e guardam o valor anterior (RN06)';

CREATE INDEX ix_presenca_alteracao_presenca ON presenca_alteracao (presenca_id, alterado_em);

CREATE TABLE justificativa_falta (
    id                 BIGINT        NOT NULL AUTO_INCREMENT,
    presenca_id        BIGINT        NOT NULL,
    motivo             VARCHAR(500)  NOT NULL,
    abona_frequencia   BOOLEAN       NOT NULL DEFAULT FALSE COMMENT 'TRUE só nos casos previstos em lei (ex.: regime de exercícios domiciliares, RD04)',
    registrado_por_id  BIGINT        NOT NULL,
    registrado_em      DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_justificativa_falta PRIMARY KEY (id),
    CONSTRAINT uk_justificativa_falta_presenca UNIQUE (presenca_id),
    CONSTRAINT ck_justificativa_falta_motivo CHECK (CHAR_LENGTH(TRIM(motivo)) >= 5),
    CONSTRAINT fk_justificativa_falta_presenca FOREIGN KEY (presenca_id) REFERENCES presenca (id),
    CONSTRAINT fk_justificativa_falta_usuario FOREIGN KEY (registrado_por_id) REFERENCES usuario (id)
) COMMENT = 'Justifica uma ausência sem alterar nem apagar o registro original (RDA06, RN10)';

-- -----------------------------------------------------------------------------
-- 5. Segurança, acesso e auditoria (RN01, RF02, RNF03, RE03, RDA08)
-- -----------------------------------------------------------------------------
CREATE TABLE token_redefinicao_senha (
    id          BIGINT       NOT NULL AUTO_INCREMENT,
    usuario_id  BIGINT       NOT NULL,
    token_hash  CHAR(64)     NOT NULL COMMENT 'SHA-256 em hexadecimal; o token puro só vai no e-mail',
    expira_em   DATETIME(3)  NOT NULL,
    usado_em    DATETIME(3)  NULL,
    criado_em   DATETIME(3)  NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_token_redefinicao_senha PRIMARY KEY (id),
    CONSTRAINT uk_token_redefinicao_hash UNIQUE (token_hash),
    CONSTRAINT ck_token_redefinicao_validade CHECK (expira_em > criado_em),
    CONSTRAINT fk_token_redefinicao_usuario FOREIGN KEY (usuario_id) REFERENCES usuario (id)
) COMMENT = 'Recuperação de senha por e-mail (RF02)';

CREATE TABLE registro_acesso (
    id                       BIGINT        NOT NULL AUTO_INCREMENT,
    usuario_id               BIGINT        NULL COMMENT 'Nulo quando o identificador não corresponde a nenhum usuário',
    identificador_informado  VARCHAR(254)  NOT NULL COMMENT 'E-mail ou matrícula digitados',
    sucesso                  BOOLEAN       NOT NULL,
    motivo_falha             VARCHAR(25)   NULL,
    endereco_ip              VARCHAR(45)   NOT NULL COMMENT 'IPv4 ou IPv6',
    agente_usuario           VARCHAR(255)  NULL,
    ocorrido_em              DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_registro_acesso PRIMARY KEY (id),
    CONSTRAINT ck_registro_acesso_motivo CHECK (motivo_falha IS NULL OR motivo_falha IN ('SENHA_INCORRETA', 'USUARIO_INEXISTENTE', 'USUARIO_INATIVO', 'USUARIO_BLOQUEADO')),
    CONSTRAINT ck_registro_acesso_coerencia CHECK ((sucesso = TRUE AND motivo_falha IS NULL) OR (sucesso = FALSE AND motivo_falha IS NOT NULL)),
    CONSTRAINT fk_registro_acesso_usuario FOREIGN KEY (usuario_id) REFERENCES usuario (id)
) COMMENT = 'Registros de acesso, guardados por no mínimo 6 meses (Marco Civil, RE03)';

CREATE INDEX ix_registro_acesso_usuario ON registro_acesso (usuario_id, ocorrido_em);
CREATE INDEX ix_registro_acesso_data ON registro_acesso (ocorrido_em);

CREATE TABLE log_auditoria (
    id           BIGINT        NOT NULL AUTO_INCREMENT,
    usuario_id   BIGINT        NULL COMMENT 'Autor da ação; nulo para ações do sistema ou do terminal',
    terminal_id  BIGINT        NULL,
    acao         VARCHAR(80)   NOT NULL COMMENT 'Ex.: USUARIO_INATIVADO, PRESENCA_ALTERADA, BIOMETRIA_CADASTRADA',
    entidade     VARCHAR(60)   NOT NULL COMMENT 'Tabela afetada',
    entidade_id  BIGINT        NULL     COMMENT 'Id do registro afetado',
    detalhes     JSON          NULL     COMMENT 'Antes/depois. Nunca incluir senha ou template biométrico',
    endereco_ip  VARCHAR(45)   NULL,
    ocorrido_em  DATETIME(3)   NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT pk_log_auditoria PRIMARY KEY (id),
    CONSTRAINT ck_log_auditoria_acao CHECK (CHAR_LENGTH(TRIM(acao)) > 0),
    CONSTRAINT fk_log_auditoria_usuario FOREIGN KEY (usuario_id) REFERENCES usuario (id),
    CONSTRAINT fk_log_auditoria_terminal FOREIGN KEY (terminal_id) REFERENCES terminal (id)
) COMMENT = 'Trilha de auditoria somente de inserção (RNF03, RDA08)';

CREATE INDEX ix_log_auditoria_entidade ON log_auditoria (entidade, entidade_id);
CREATE INDEX ix_log_auditoria_usuario ON log_auditoria (usuario_id, ocorrido_em);
CREATE INDEX ix_log_auditoria_data ON log_auditoria (ocorrido_em);
