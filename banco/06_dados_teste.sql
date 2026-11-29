-- =============================================================================
-- 06_dados_teste.sql: dados FICTÍCIOS para testar a API localmente.
-- NÃO é para a apresentação nem para o banco do grupo.
--
-- Roda depois dos scripts 01 a 05 do grupo (que criam as tabelas, o período
-- letivo, as salas e as disciplinas). Nomes tirados do protótipo
-- (Presente/03_Prototipo_HTML/js/data.js), para bater com as telas.
--
-- Senha de todos os usuários: demo123 (BCrypt $2a$, custo 10; o
-- BCryptPasswordEncoder do Spring aceita). senha_provisoria = FALSE para não
-- obrigar a trocar a senha a cada teste.
--
-- Nenhuma biometria aqui: a digital tem de vir do leitor real (o cadastro é
-- um dos testes). Bytes inventados não seriam aceitos pelo sensor.
-- =============================================================================

SET NAMES utf8mb4;
SET time_zone = '+00:00';

START TRANSACTION;

SET @senha := '$2a$10$dfsmSxNtheH2IpN6ee7pHORKRI1wxRatUa4GzYbXQLNAkzFGOmoLq'; -- demo123

-- -----------------------------------------------------------------------------
-- Usuários
-- -----------------------------------------------------------------------------
INSERT INTO usuario (nome_completo, email, matricula, perfil, senha_hash, senha_provisoria)
VALUES ('Fernanda Lima Rocha', 'fernanda.rocha@ciat.edu.br', 'ADM-0001', 'ADMINISTRADOR', @senha, FALSE);
SET @adm := LAST_INSERT_ID();
INSERT INTO administrador (id) VALUES (@adm);

INSERT INTO usuario (nome_completo, email, matricula, perfil, senha_hash, senha_provisoria, criado_por_id)
VALUES ('Marcos Vinícius Andrade', 'marcos.andrade@ciat.edu.br', 'PRF-0001', 'PROFESSOR', @senha, FALSE, @adm);
SET @marcos := LAST_INSERT_ID();
INSERT INTO professor (id) VALUES (@marcos);

INSERT INTO usuario (nome_completo, email, matricula, perfil, senha_hash, senha_provisoria, criado_por_id)
VALUES ('Renata Alves Moreira', 'renata.moreira@ciat.edu.br', 'PRF-0002', 'PROFESSOR', @senha, FALSE, @adm);
SET @renata := LAST_INSERT_ID();
INSERT INTO professor (id) VALUES (@renata);

INSERT INTO usuario (nome_completo, email, matricula, perfil, senha_hash, senha_provisoria, criado_por_id) VALUES
    ('Ana Beatriz Souza',       'ana.souza@aluno.ciat.edu.br',       '20260214', 'ALUNO', @senha, FALSE, @adm),
    ('Arthur Nascimento Prado', 'arthur.prado@aluno.ciat.edu.br',    '20260201', 'ALUNO', @senha, FALSE, @adm),
    ('Bernardo Alves Costa',    'bernardo.costa@aluno.ciat.edu.br',  '20260202', 'ALUNO', @senha, FALSE, @adm),
    ('Caio Martins Freitas',    'caio.freitas@aluno.ciat.edu.br',    '20260203', 'ALUNO', @senha, FALSE, @adm),
    ('Davi Moreira Santos',     'davi.santos@aluno.ciat.edu.br',     '20260204', 'ALUNO', @senha, FALSE, @adm),
    ('Gabriela Mendes Nunes',   'gabriela.nunes@aluno.ciat.edu.br',  '20260205', 'ALUNO', @senha, FALSE, @adm),
    ('Lucas Henrique Prado',    'lucas.prado@aluno.ciat.edu.br',     '20260206', 'ALUNO', @senha, FALSE, @adm),
    ('Yasmin Oliveira Campos',  'yasmin.campos@aluno.ciat.edu.br',   '20260207', 'ALUNO', @senha, FALSE, @adm),
    ('Bianca Ribeiro Dias',     'bianca.dias@aluno.ciat.edu.br',     '20260301', 'ALUNO', @senha, FALSE, @adm),
    ('Enzo Gabriel Rocha',      'enzo.rocha@aluno.ciat.edu.br',      '20260302', 'ALUNO', @senha, FALSE, @adm);

-- Aluna inativa (testa RN03/RN11: não pode cadastrar biometria nem logar)
INSERT INTO usuario (nome_completo, email, matricula, perfil, senha_hash, senha_provisoria, criado_por_id,
                     status, inativado_em, motivo_inativacao)
VALUES ('Nicole Vieira Barbosa', 'nicole.barbosa@aluno.ciat.edu.br', '20260208', 'ALUNO', @senha, FALSE, @adm,
        'INATIVO', '2026-10-30 15:00:00', 'Transferida para outra escola');

INSERT INTO aluno (id) SELECT id FROM usuario WHERE perfil = 'ALUNO';

-- -----------------------------------------------------------------------------
-- Terminais (tablets). credencial_hash = BCrypt da credencial em texto:
--   tablet-teste-sala12 -> terminal-sala12
--   tablet-teste-sala13 -> terminal-sala13
-- Troque identificador_dispositivo pelo id real do tablet/celular quando houver.
-- -----------------------------------------------------------------------------
SET @sala12 := (SELECT id FROM sala WHERE nome = 'Sala 12');
SET @sala13 := (SELECT id FROM sala WHERE nome = 'Sala 13');

INSERT INTO terminal (identificador_dispositivo, sala_id, credencial_hash) VALUES
    ('tablet-teste-sala12', @sala12, '$2a$10$aAQvcjRhTUBxM2s2KCOdXeFZxNW521dgdX9TkekxChWT00/gy0zDu');
SET @term12 := LAST_INSERT_ID();
INSERT INTO terminal (identificador_dispositivo, sala_id, credencial_hash) VALUES
    ('tablet-teste-sala13', @sala13, '$2a$10$JdsGqIrU4Dlm/Tj359fLpuwyYdkoc4P7iIEgOikaI0slXIgzVHZTC');

-- -----------------------------------------------------------------------------
-- Turmas
--   1. 2º Ano A, Matemática (Marcos, Sala 12): horário real, seg e qua 10:20-11:10
--   2. Turma de TESTE (Marcos, Sala 12): horário de 00:00 a 23:59 todos os
--      dias, para a regra "dentro do horário" (RN04) sempre passar nos testes
--   3. 2º Ano B, Matemática (Renata, Sala 13): para testar terminal de outra
--      sala (RF07) e professor sem acesso à turma de outro
-- Horários em hora local (America/Sao_Paulo); colunas DATETIME em UTC.
-- -----------------------------------------------------------------------------
SET @periodo := (SELECT id FROM periodo_letivo WHERE descricao = '2026 - Ano letivo');

INSERT INTO turma (codigo, nome, disciplina_id, professor_id, periodo_letivo_id, sala_id)
VALUES ('EM2A-MAT101-26', '2º Ano A', (SELECT id FROM disciplina WHERE codigo = 'MAT101'), @marcos, @periodo, @sala12);
SET @t2a := LAST_INSERT_ID();

INSERT INTO turma (codigo, nome, disciplina_id, professor_id, periodo_letivo_id, sala_id)
VALUES ('TESTE-2A-POR101', '2º Ano A (teste: horário o dia todo)', (SELECT id FROM disciplina WHERE codigo = 'POR101'), @marcos, @periodo, @sala12);
SET @tteste := LAST_INSERT_ID();

INSERT INTO turma (codigo, nome, disciplina_id, professor_id, periodo_letivo_id, sala_id)
VALUES ('EM2B-MAT101-26', '2º Ano B', (SELECT id FROM disciplina WHERE codigo = 'MAT101'), @renata, @periodo, @sala13);
SET @t2b := LAST_INSERT_ID();

INSERT INTO turma_horario (turma_id, dia_semana, hora_inicio, hora_fim) VALUES
    (@t2a, 1, '10:20', '11:10'),
    (@t2a, 3, '10:20', '11:10'),
    (@tteste, 1, '00:00', '23:59:59'), (@tteste, 2, '00:00', '23:59:59'), (@tteste, 3, '00:00', '23:59:59'),
    (@tteste, 4, '00:00', '23:59:59'), (@tteste, 5, '00:00', '23:59:59'), (@tteste, 6, '00:00', '23:59:59'),
    (@tteste, 7, '00:00', '23:59:59'),
    (@t2b, 2, '11:10', '12:00');

-- Matrículas
INSERT INTO turma_aluno (turma_id, aluno_id, incluido_por_id)
SELECT t.id, u.id, @adm
  FROM usuario u CROSS JOIN (SELECT @t2a AS id UNION ALL SELECT @tteste) t
 WHERE u.matricula IN ('20260214', '20260201', '20260202', '20260203', '20260204',
                       '20260205', '20260206', '20260207', '20260208');

INSERT INTO turma_aluno (turma_id, aluno_id, incluido_por_id)
SELECT @t2b, id, @adm FROM usuario WHERE matricula IN ('20260301', '20260302');

-- -----------------------------------------------------------------------------
-- Consentimentos (termo v2.1, como no protótipo)
--   Lucas (20260206): SEM consentimento -> cadastro de biometria deve ser recusado (RN03)
--   Nicole (20260208): termo revogado (e aluna inativa)
-- -----------------------------------------------------------------------------
INSERT INTO consentimento (aluno_id, responsavel_nome, responsavel_parentesco, versao_termo, aceito_em, registrado_por_id)
SELECT u.id, c.resp, c.par, 'v2.1', c.aceito, @adm
  FROM usuario u JOIN (
          SELECT '20260214' AS mat, 'Cristiane Souza'   AS resp, 'MAE' AS par, '2026-02-06 13:00:00' AS aceito
    UNION ALL SELECT '20260201', 'Paulo Prado',          'PAI',               '2026-02-08 13:00:00'
    UNION ALL SELECT '20260202', 'Sandra Costa',         'MAE',               '2026-02-08 13:10:00'
    UNION ALL SELECT '20260203', 'Marta Freitas',        'RESPONSAVEL_LEGAL', '2026-02-08 13:20:00'
    UNION ALL SELECT '20260204', 'Cláudio Santos',       'PAI',               '2026-02-08 13:30:00'
    UNION ALL SELECT '20260205', 'Luciana Nunes',        'MAE',               '2026-02-08 13:40:00'
    UNION ALL SELECT '20260207', 'Rosana Oliveira',      'MAE',               '2026-11-10 14:00:00'
    UNION ALL SELECT '20260301', 'Renato Dias',          'PAI',               '2026-02-09 13:00:00'
    UNION ALL SELECT '20260302', 'Simone Rocha',         'MAE',               '2026-02-09 13:10:00'
  ) c ON c.mat = u.matricula;

INSERT INTO consentimento (aluno_id, responsavel_nome, responsavel_parentesco, versao_termo, aceito_em,
                           situacao, revogado_em, registrado_por_id)
VALUES ((SELECT id FROM usuario WHERE matricula = '20260208'), 'Márcia Barbosa', 'MAE', 'v2.1',
        '2026-02-08 14:00:00', 'REVOGADO', '2026-10-30 15:00:00', @adm);

-- -----------------------------------------------------------------------------
-- Uma aula já encerrada do 2º Ano A (seg 23/11, 10:20-11:10 local = 13:20-14:10 UTC),
-- para o painel, o histórico e a frequência terem o que mostrar.
--   5 presenças pela digital (Davi chegou pela fila offline), 1 marcada à mão,
--   3 ausências do encerramento (Yasmin com falta justificada).
-- A aula é criada ABERTA, recebe as leituras e depois é encerrada, na mesma
-- ordem que a API faria (o gatilho só aceita leitura online em aula aberta).
-- -----------------------------------------------------------------------------
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id)
VALUES (@t2a, (SELECT id FROM turma_horario WHERE turma_id = @t2a AND dia_semana = 1),
        @term12, '2026-11-23', '10:20', '11:10', '2026-11-23 13:20:00', @marcos);
SET @aula := LAST_INSERT_ID();

INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id)
SELECT @aula, u.id, 'PRESENTE', 'BIOMETRIA', p.lido, p.recebido, p.offline, p.uuid, @term12
  FROM usuario u JOIN (
          SELECT '20260214' AS mat, '2026-11-23 13:21:04' AS lido, '2026-11-23 13:21:05' AS recebido, FALSE AS offline, '0b5e7c1a-3f2d-4c8e-9a61-1d2f3e4a5b01' AS uuid
    UNION ALL SELECT '20260201', '2026-11-23 13:21:40', '2026-11-23 13:21:41', FALSE, '0b5e7c1a-3f2d-4c8e-9a61-1d2f3e4a5b02'
    UNION ALL SELECT '20260202', '2026-11-23 13:22:15', '2026-11-23 13:22:16', FALSE, '0b5e7c1a-3f2d-4c8e-9a61-1d2f3e4a5b03'
    UNION ALL SELECT '20260203', '2026-11-23 13:23:02', '2026-11-23 13:23:03', FALSE, '0b5e7c1a-3f2d-4c8e-9a61-1d2f3e4a5b04'
    UNION ALL SELECT '20260204', '2026-11-23 13:24:30', '2026-11-23 13:31:12', TRUE,  '0b5e7c1a-3f2d-4c8e-9a61-1d2f3e4a5b05'
  ) p ON p.mat = u.matricula;

INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, registrado_por_id)
VALUES (@aula, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'MANUAL', '2026-11-23 13:40:00', @marcos);

UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-23 14:12:00', encerrada_por_id = @marcos WHERE id = @aula;

INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em)
SELECT @aula, ta.aluno_id, 'AUSENTE', 'ENCERRAMENTO', '2026-11-23 14:12:00'
  FROM turma_aluno ta
 WHERE ta.turma_id = @t2a AND ta.situacao = 'ATIVA'
   AND NOT EXISTS (SELECT 1 FROM presenca p WHERE p.aula_id = @aula AND p.aluno_id = ta.aluno_id);

INSERT INTO justificativa_falta (presenca_id, motivo, registrado_por_id)
VALUES ((SELECT p.id FROM presenca p JOIN usuario u ON u.id = p.aluno_id WHERE p.aula_id = @aula AND u.matricula = '20260207'),
        'Atestado médico entregue na secretaria', @adm);

COMMIT;

SELECT '[teste] Dados de teste carregados.' AS status;
