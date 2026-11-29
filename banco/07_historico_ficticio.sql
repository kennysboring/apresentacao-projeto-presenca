-- Gerado por ferramentas/gerar_historico.py. NÃO editar à mão.
-- Semestre FICTÍCIO para testes locais (painéis, relatórios, área do aluno).
SET NAMES utf8mb4;
SET time_zone = '+00:00';
START TRANSACTION;
SET @adm := (SELECT id FROM usuario WHERE matricula = 'ADM-0001');
SET @senha := (SELECT senha_hash FROM usuario WHERE matricula = 'ADM-0001');

-- Professora nova
INSERT INTO usuario (nome_completo, email, matricula, perfil, senha_hash, senha_provisoria, criado_por_id)
VALUES ('Patrícia Lopes Teixeira', 'patricia.teixeira@ciat.edu.br', 'PRF-0003', 'PROFESSOR', @senha, FALSE, @adm);
INSERT INTO professor (id) VALUES (LAST_INSERT_ID());
SET @periodo := (SELECT id FROM periodo_letivo WHERE descricao = '2026 - Ano letivo');

-- Mais turmas do 2º Ano A, na Sala 12, com os mesmos alunos
INSERT INTO turma (codigo, nome, disciplina_id, professor_id, periodo_letivo_id, sala_id) VALUES ('EM2A-POR101-26', '2º Ano A', (SELECT id FROM disciplina WHERE codigo = 'POR101'), (SELECT id FROM usuario WHERE matricula = 'PRF-0002'), @periodo, (SELECT id FROM sala WHERE nome = 'Sala 12'));
SET @t := LAST_INSERT_ID();
INSERT INTO turma_horario (turma_id, dia_semana, hora_inicio, hora_fim) VALUES (@t, 2, '07:30', '08:20');
INSERT INTO turma_horario (turma_id, dia_semana, hora_inicio, hora_fim) VALUES (@t, 4, '07:30', '08:20');
INSERT INTO turma_aluno (turma_id, aluno_id, incluido_por_id) SELECT @t, id, @adm FROM usuario WHERE matricula IN ('20260214', '20260201', '20260202', '20260203', '20260204', '20260205', '20260206', '20260207', '20260208');
INSERT INTO turma (codigo, nome, disciplina_id, professor_id, periodo_letivo_id, sala_id) VALUES ('EM2A-FIS201-26', '2º Ano A', (SELECT id FROM disciplina WHERE codigo = 'FIS201'), (SELECT id FROM usuario WHERE matricula = 'PRF-0003'), @periodo, (SELECT id FROM sala WHERE nome = 'Sala 12'));
SET @t := LAST_INSERT_ID();
INSERT INTO turma_horario (turma_id, dia_semana, hora_inicio, hora_fim) VALUES (@t, 5, '09:30', '10:20');
INSERT INTO turma_aluno (turma_id, aluno_id, incluido_por_id) SELECT @t, id, @adm FROM usuario WHERE matricula IN ('20260214', '20260201', '20260202', '20260203', '20260204', '20260205', '20260206', '20260207', '20260208');
INSERT INTO turma (codigo, nome, disciplina_id, professor_id, periodo_letivo_id, sala_id) VALUES ('EM2A-QUI201-26', '2º Ano A', (SELECT id FROM disciplina WHERE codigo = 'QUI201'), (SELECT id FROM usuario WHERE matricula = 'PRF-0003'), @periodo, (SELECT id FROM sala WHERE nome = 'Sala 12'));
SET @t := LAST_INSERT_ID();
INSERT INTO turma_horario (turma_id, dia_semana, hora_inicio, hora_fim) VALUES (@t, 4, '09:30', '10:20');
INSERT INTO turma_aluno (turma_id, aluno_id, incluido_por_id) SELECT @t, id, @adm FROM usuario WHERE matricula IN ('20260214', '20260201', '20260202', '20260203', '20260204', '20260205', '20260206', '20260207', '20260208');

-- Aulas encerradas do semestre
SET @t := (SELECT id FROM turma WHERE codigo = 'EM2A-MAT101-26');
SET @prof := (SELECT id FROM usuario WHERE matricula = 'PRF-0001');
SET @term := (SELECT te.id FROM terminal te JOIN turma tu ON tu.sala_id = te.sala_id WHERE tu.id = @t AND te.status = 'ATIVO');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-08-03', '10:20', '11:10', '2026-08-03 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-03 13:20:26', '2026-08-03 13:20:27', FALSE, 'f93fe42e-14be-4db1-a4a9-a3ae5323451b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-03 13:25:30', '2026-08-03 13:25:31', FALSE, '687b253b-5856-43f1-a8b3-20ddc9cf0800', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-03 13:25:01', '2026-08-03 13:25:02', FALSE, '64cd1715-b14c-45e4-afd9-344d5f0f2c02', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-03 13:20:48', '2026-08-03 13:20:49', FALSE, '3c85b930-b643-4c5e-aca9-5a0a1b0b5a92', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-03 13:35:00', '2026-08-03 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-03 13:35:00', '2026-08-03 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-03 13:23:17', '2026-08-03 13:23:17', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-03 13:23:43', '2026-08-03 13:23:44', FALSE, '2d53b107-757f-456c-a2e6-22ae220425dd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-03 13:25:28', '2026-08-03 13:25:29', FALSE, 'e35d6c11-d365-4c7b-a76e-c5c39edb8d92', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-03 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-08-05', '10:20', '11:10', '2026-08-05 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-05 13:35:00', '2026-08-05 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-05 13:23:50', '2026-08-05 13:23:51', FALSE, '6ffc4798-b581-486b-a002-22d27e880418', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-05 13:25:17', '2026-08-05 13:37:08', TRUE, '8adb2a05-e050-48e7-a157-a4506b87a4dc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-05 13:26:07', '2026-08-05 13:26:08', FALSE, 'd2742ee7-7fdc-41db-a799-6dafa920a5ea', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-05 13:23:33', '2026-08-05 13:23:34', FALSE, 'f3e9b455-bbad-4c65-a1a7-4b23440ead79', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-05 13:23:00', '2026-08-05 13:23:01', FALSE, '40a5c0d5-8289-494c-af7d-9b4eb5bc60c0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-05 13:23:06', '2026-08-05 13:23:06', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-05 13:25:26', '2026-08-05 13:25:27', FALSE, '36efaf6b-6291-4498-a065-272473eba9e4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-05 13:23:51', '2026-08-05 13:23:52', FALSE, '8d7090d2-a0a9-46e4-afae-b8a4466d2daf', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-05 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-08-06 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260214');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-08-10', '10:20', '11:10', '2026-08-10 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-10 13:25:21', '2026-08-10 13:25:22', FALSE, 'e0cb87c8-9d4c-40a8-af39-84fca1343663', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-10 13:26:48', '2026-08-10 13:26:49', FALSE, '24abadf5-f6ad-4737-a388-f82017785565', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-10 13:26:40', '2026-08-10 13:26:41', FALSE, 'd49cd429-9566-409a-a0e0-09d3a0d694aa', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-10 13:24:05', '2026-08-10 13:24:06', FALSE, 'bb1c43c6-0380-48fd-a0f8-cea4217fe12c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-10 13:25:31', '2026-08-10 13:25:32', FALSE, '83cee1d7-322d-487e-a284-7e251106489e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-10 13:35:00', '2026-08-10 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-10 13:22:27', '2026-08-10 13:22:27', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-10 13:23:10', '2026-08-10 13:23:11', FALSE, 'c9f02e49-8aca-44fc-a048-f7a58b4e94b4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-10 13:23:06', '2026-08-10 13:23:07', FALSE, 'a6c39dfa-cb91-412e-acde-d9f3c2a51bbf', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-10 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-08-12', '10:20', '11:10', '2026-08-12 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:23:31', '2026-08-12 13:23:32', FALSE, '1a59dbfe-52e0-4ee1-ad17-7bb4149a8367', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:21:46', '2026-08-12 13:21:47', FALSE, '03ae3495-0000-44cf-a893-0687e7d79b61', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:21:32', '2026-08-12 13:21:33', FALSE, 'a56296d6-8de2-4e2f-adb6-d9918ca40502', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:26:27', '2026-08-12 13:26:28', FALSE, '78e3e59e-2f3e-475a-a4c8-f93f8d3c649c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:25:39', '2026-08-12 13:25:40', FALSE, '4ccdfa04-e72d-4629-ab62-47c076c4d41b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:24:46', '2026-08-12 13:24:47', FALSE, '5888cd3b-9b55-42a3-a9b6-e18f3e28c392', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-12 13:22:37', '2026-08-12 13:22:37', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:24:38', '2026-08-12 13:24:39', FALSE, '707dc42e-6d5b-4dae-a275-e7b8ce71cadc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-12 13:22:12', '2026-08-12 13:22:13', FALSE, 'dab4f0ed-3fb3-4388-a0ac-54f75659b116', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-12 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-08-17', '10:20', '11:10', '2026-08-17 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-17 13:21:35', '2026-08-17 13:21:36', FALSE, '0dc38d68-14df-4a40-a6ff-0aa6b0888d34', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-17 13:26:13', '2026-08-17 13:47:36', TRUE, 'b2682e21-d93f-42bd-aab8-f24abbe6da8b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-17 13:24:03', '2026-08-17 13:24:04', FALSE, 'bba1c9c4-a6a8-4a55-a766-6fad6bfebb7d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-17 13:25:48', '2026-08-17 13:25:49', FALSE, '1f19bf7a-d98c-4164-ae69-2725a9ac3bac', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-17 13:24:03', '2026-08-17 13:24:04', FALSE, 'ba42e8cc-3027-4025-ab0c-dd3bfb9ac50c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-17 13:35:00', '2026-08-17 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-17 13:26:19', '2026-08-17 13:26:19', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-17 13:26:57', '2026-08-17 13:26:58', FALSE, 'e2f67e5c-8a3f-4a85-af73-99f27d5839fd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-17 13:25:19', '2026-08-17 13:25:20', FALSE, 'a10124a2-fb26-4648-ac1b-91b1768bf555', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-17 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-08-19', '10:20', '11:10', '2026-08-19 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-19 13:26:15', '2026-08-19 13:26:16', FALSE, 'ac1d4840-f417-45a3-a7b9-1de70a802c2f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-19 13:21:46', '2026-08-19 13:21:47', FALSE, 'b2eba8fc-d075-4b91-a72c-93bd13742df5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-19 13:20:29', '2026-08-19 13:20:30', FALSE, 'ee526ebc-0333-4763-aa1f-2c145207a14f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-19 13:26:25', '2026-08-19 13:26:26', FALSE, '6c3c8972-4e08-46ab-afb4-320bbb7c42b9', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-19 13:35:00', '2026-08-19 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-19 13:22:57', '2026-08-19 13:22:58', FALSE, 'db00677e-1638-4595-a0b3-1a82dfe7966d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-19 13:24:44', '2026-08-19 13:24:44', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-19 13:24:20', '2026-08-19 13:24:21', FALSE, '5d5fd261-9d90-41e9-ae39-07586255baa2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-19 13:20:37', '2026-08-19 13:20:38', FALSE, 'a2c0710a-3164-4d93-aef6-46aecd10e585', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-19 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-08-24', '10:20', '11:10', '2026-08-24 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-24 13:25:29', '2026-08-24 13:25:30', FALSE, '1a57706a-1528-479e-a84d-cf60b915f63a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-24 13:26:21', '2026-08-24 13:26:22', FALSE, '89092996-909e-4b1d-a5dc-dbe447f5b776', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-24 13:26:52', '2026-08-24 13:26:53', FALSE, 'f61c3d3c-bb9d-47c2-af21-7e1c28002703', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-24 13:35:00', '2026-08-24 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-24 13:23:53', '2026-08-24 13:23:54', FALSE, '70ca02f2-9b15-4073-a2bb-1d676afbf175', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-24 13:25:35', '2026-08-24 13:25:36', FALSE, 'c5d91789-0ab9-4993-a8ad-8c6797422026', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-24 13:21:20', '2026-08-24 13:21:20', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-24 13:35:00', '2026-08-24 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-24 13:26:07', '2026-08-24 13:26:08', FALSE, 'ff420546-aa53-4a25-aa1f-78d0d421d4a0', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-24 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-08-26', '10:20', '11:10', '2026-08-26 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-26 13:26:05', '2026-08-26 13:26:06', FALSE, 'd14c0150-807d-4dfb-a7de-f0ec85b18d7d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-26 13:23:06', '2026-08-26 13:23:07', FALSE, '51a62ee7-c531-43ec-a3e0-44020aa52028', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-26 13:26:25', '2026-08-26 13:26:26', FALSE, 'ea4f4263-c1e7-4dd4-adef-7f06be153925', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-26 13:24:22', '2026-08-26 13:24:23', FALSE, '16609a25-7452-436d-affc-00f1d7c7508b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-26 13:24:09', '2026-08-26 13:24:10', FALSE, '1708ad5b-4d11-45b0-a86b-990be71678db', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-26 13:25:58', '2026-08-26 13:25:59', FALSE, '4e4951be-32e6-475b-ac68-b7c98cfa388d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-26 13:25:07', '2026-08-26 13:25:07', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-26 13:20:15', '2026-08-26 13:20:16', FALSE, 'a7b27383-569d-445e-a731-18ef9d198b3d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-26 13:35:00', '2026-08-26 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-26 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-08-31', '10:20', '11:10', '2026-08-31 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-31 13:35:00', '2026-08-31 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-31 13:21:37', '2026-08-31 13:21:38', FALSE, 'c181ddf3-94ae-4dfd-a78c-484f0bc92c1c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-31 13:22:00', '2026-08-31 13:22:01', FALSE, '5f657eb1-c626-4bb2-a82d-65431655ad3a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-31 13:25:17', '2026-08-31 13:25:18', FALSE, '9fa5293e-840e-4842-aec4-1b3059a171a2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-31 13:24:48', '2026-08-31 13:24:49', FALSE, 'fd80288a-da96-4672-ac89-87a89c9a326d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-31 13:20:28', '2026-08-31 13:20:29', FALSE, 'ad2688f4-4102-4ebc-a41f-c52c09eaa8b8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-31 13:23:09', '2026-08-31 13:23:09', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-31 13:22:24', '2026-08-31 13:22:25', FALSE, '82fc1117-0fb4-4f69-a3b3-d562941ad578', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-31 13:22:30', '2026-08-31 13:22:31', FALSE, '9b30fb46-3fba-49e7-a2b2-f4786e08d0ac', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-31 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Atestado médico apresentado pelo responsável', FALSE, @adm, '2026-09-01 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260214');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-09-02', '10:20', '11:10', '2026-09-02 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:23:23', '2026-09-02 13:23:24', FALSE, '159965cd-2ad2-4901-abdb-478eb3349585', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:24:29', '2026-09-02 13:24:30', FALSE, '599f2cf6-1c6a-4c5e-ab1f-dd6aca813617', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:25:40', '2026-09-02 13:38:29', TRUE, 'a5ff3de0-9559-4986-a007-27c700dda7d6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:20:35', '2026-09-02 13:20:36', FALSE, '74b0855e-bb35-401c-aa70-422b9d93132d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:20:10', '2026-09-02 13:20:11', FALSE, 'f8824b4b-ab74-48dc-a2a5-8fcfe5fb8e67', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:26:07', '2026-09-02 13:26:08', FALSE, '33559710-897f-4298-a1d6-504d7ed34aa8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-02 13:22:48', '2026-09-02 13:22:48', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:26:16', '2026-09-02 13:26:17', FALSE, '7a6aa7a0-f710-430c-a957-e8eed814bb33', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-02 13:26:26', '2026-09-02 13:26:27', FALSE, 'f329402b-eec5-4583-af46-469778f524fe', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-02 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-09-09', '10:20', '11:10', '2026-09-09 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-09 13:20:34', '2026-09-09 13:20:35', FALSE, '6293aa04-f707-408c-a482-bb22581d7ec5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-09 13:26:59', '2026-09-09 13:27:00', FALSE, '0d0f7bad-550e-4e45-a176-b023c56f5fad', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-09 13:22:10', '2026-09-09 13:22:11', FALSE, 'b67d3c6b-a7e2-4d1f-a4bc-bf09041e201b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-09 13:35:00', '2026-09-09 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-09 13:20:21', '2026-09-09 13:25:38', TRUE, '10fc24fe-8540-412f-adae-fe7c71ea7730', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-09 13:24:42', '2026-09-09 13:24:43', FALSE, '6f13b5c2-22c8-4743-a59f-8537fbbfc1d9', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-09 13:21:06', '2026-09-09 13:21:06', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-09 13:26:20', '2026-09-09 13:26:21', FALSE, 'cafbf269-715c-4305-a86c-957b560fe20e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-09 13:22:13', '2026-09-09 13:22:14', FALSE, '902e3b2f-5a6b-451f-ade5-de93a6f74e91', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-09 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-09-14', '10:20', '11:10', '2026-09-14 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-14 13:26:17', '2026-09-14 13:26:18', FALSE, '41381d90-b34d-452e-ac81-e61f23d1f2bc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-14 13:24:52', '2026-09-14 13:24:53', FALSE, '861d4e92-58dc-4751-a351-06e6e3d03744', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-14 13:35:00', '2026-09-14 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-14 13:20:15', '2026-09-14 13:20:16', FALSE, 'fc347b2f-e6f0-4a13-ac98-7266b70a800b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-14 13:25:26', '2026-09-14 13:25:27', FALSE, '2b78dc38-a89a-486f-af0e-e6f23520c05a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-14 13:20:33', '2026-09-14 13:20:34', FALSE, '9e6f0eea-a3c3-4ffc-ab48-d2131edbe734', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-14 13:26:10', '2026-09-14 13:26:10', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-14 13:22:54', '2026-09-14 13:22:55', FALSE, '0d5ec71b-4064-4a75-a989-bf6b130c4223', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-14 13:25:15', '2026-09-14 13:25:16', FALSE, '8a3a21be-8e64-4969-a186-6a3e7a32bae3', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-14 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-09-16', '10:20', '11:10', '2026-09-16 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-16 13:26:29', '2026-09-16 13:32:51', TRUE, '50346001-3ddf-4b17-a480-808b22086107', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-16 13:25:57', '2026-09-16 13:25:58', FALSE, '05e57759-f3bd-4b75-a59b-fe2492afc0a0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-16 13:24:09', '2026-09-16 13:24:10', FALSE, 'c826b4fa-4878-46da-a46b-dcf78a45e01c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-16 13:24:30', '2026-09-16 13:24:31', FALSE, 'ae9093d7-d6ab-4320-ac58-00caf19dcba7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-16 13:26:28', '2026-09-16 13:26:29', FALSE, '4abba980-6049-4747-a5d5-84ac0cbe704a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-16 13:21:43', '2026-09-16 13:21:44', FALSE, '15b74a78-ced6-49e2-af62-ad17a6f46f5d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-16 13:25:27', '2026-09-16 13:25:27', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-16 13:35:00', '2026-09-16 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-16 13:21:12', '2026-09-16 13:21:13', FALSE, 'bb514a6a-8dd8-4cd3-a9be-7c0aa712205c', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-16 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-09-21', '10:20', '11:10', '2026-09-21 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-21 13:20:11', '2026-09-21 13:20:12', FALSE, '36a0ad8b-045d-48db-a1bb-af818df0cc76', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-21 13:20:54', '2026-09-21 13:20:55', FALSE, 'abade5ab-30a5-4032-abc1-ec5d1960196b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-21 13:25:43', '2026-09-21 13:25:44', FALSE, 'ae093524-bf81-47c6-a412-d7fd1f7b71f1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-21 13:22:28', '2026-09-21 13:22:29', FALSE, '832ad18b-9c0b-492a-a296-3e036b3ae4c2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-21 13:23:16', '2026-09-21 13:23:17', FALSE, '27c1908b-e10c-4107-ada9-10a28e757c22', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-21 13:24:53', '2026-09-21 13:24:54', FALSE, '1d8e7da4-554b-481c-af18-6ef64a12368d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-21 13:23:37', '2026-09-21 13:23:37', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-21 13:35:00', '2026-09-21 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-21 13:35:00', '2026-09-21 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-21 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-09-23', '10:20', '11:10', '2026-09-23 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:22:27', '2026-09-23 13:22:28', FALSE, 'ee3926a5-f360-48b5-abdd-4b47c9e9ba13', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:25:11', '2026-09-23 13:25:12', FALSE, '9135a1ec-8165-4601-a91c-2a79770c874c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:24:30', '2026-09-23 13:24:31', FALSE, 'd4622331-f809-4dde-a7bc-71162df3d739', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:23:38', '2026-09-23 13:23:39', FALSE, 'f89bcae9-5e84-41b5-acc6-a76a9f7aced4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:20:41', '2026-09-23 13:20:42', FALSE, 'e31ebc8c-e036-4337-a506-7fabcfe68e77', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:21:57', '2026-09-23 13:21:58', FALSE, '04b77a72-38f3-4d76-af2b-a16a01670867', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-23 13:35:00', '2026-09-23 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:21:20', '2026-09-23 13:21:21', FALSE, 'c53b7dc0-911b-436a-acc7-0b7f6924f514', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-23 13:26:38', '2026-09-23 13:26:39', FALSE, '8d005332-d897-45b9-ac17-4c1137bd80bc', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-23 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-09-28', '10:20', '11:10', '2026-09-28 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-28 13:21:25', '2026-09-28 13:21:26', FALSE, '58975549-9d25-4d75-a5e5-b3e9d10e98fe', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-28 13:21:42', '2026-09-28 13:21:43', FALSE, 'c8796a03-def9-4a25-a31d-2dbf1b498b64', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-28 13:25:45', '2026-09-28 13:25:46', FALSE, 'a24270ef-16ac-476d-ac00-7b06cebfff8b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-28 13:35:00', '2026-09-28 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-28 13:24:09', '2026-09-28 13:24:10', FALSE, 'ae063d69-6fbe-4153-a3f6-f981762bd5f0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-28 13:23:11', '2026-09-28 13:23:12', FALSE, '413be8d6-a6b0-489a-aa5f-800b5bc0fe0a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-28 13:25:37', '2026-09-28 13:25:37', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-28 13:23:02', '2026-09-28 13:23:03', FALSE, '7736f12e-4c74-49e2-a281-f76e54fa7322', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-28 13:22:37', '2026-09-28 13:22:38', FALSE, '93c66f26-79ba-4a0e-aa79-a3e87bacefe6', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-28 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Atestado médico apresentado pelo responsável', FALSE, @adm, '2026-09-29 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260203');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-09-30', '10:20', '11:10', '2026-09-30 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:24:16', '2026-09-30 13:24:17', FALSE, 'e5eb1b27-9be5-4322-a3ea-3c0737b9bdeb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:26:40', '2026-09-30 13:26:41', FALSE, 'f6ad596b-7485-4e12-aead-47e805dc3d31', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:20:25', '2026-09-30 13:20:26', FALSE, '1ced7098-ac63-4aca-a6ca-38309467285e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:21:43', '2026-09-30 13:21:44', FALSE, 'd82f4d0a-e16b-49e5-acbc-6032a58e320f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:25:11', '2026-09-30 13:25:12', FALSE, 'd0ece48e-0351-413f-a19f-cd8c10d5efa7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:20:37', '2026-09-30 13:20:38', FALSE, '7e871eb9-3268-4085-adc7-d0cc1601c3a4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-30 13:35:00', '2026-09-30 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:21:44', '2026-09-30 13:21:45', FALSE, '8fbe8d8d-7001-40ba-a73c-47e9a5460f70', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-30 13:25:11', '2026-09-30 13:25:12', FALSE, '9fc8dfba-c6d7-41b3-affa-61293a91b73a', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-30 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-10-05', '10:20', '11:10', '2026-10-05 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-05 13:26:09', '2026-10-05 13:26:10', FALSE, '0dfbdba8-93fe-42e7-ab22-0d58768e00ac', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-05 13:24:49', '2026-10-05 13:24:50', FALSE, 'd241f9c1-bd9c-4a99-a2f0-33338cd6e6ee', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-05 13:35:00', '2026-10-05 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-05 13:24:02', '2026-10-05 13:24:03', FALSE, '5aae4a40-3c6e-4f25-a812-663f2bb86409', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-05 13:23:44', '2026-10-05 13:23:45', FALSE, 'ad731e4d-3518-483d-a0a8-2c2c76d1e5c3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-05 13:35:00', '2026-10-05 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-05 13:35:00', '2026-10-05 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-05 13:23:07', '2026-10-05 13:41:57', TRUE, '0e89137e-4c6f-4965-a601-088c09e706b2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-05 13:35:00', '2026-10-05 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-05 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-10-07', '10:20', '11:10', '2026-10-07 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-07 13:24:08', '2026-10-07 13:24:09', FALSE, '920f7e69-5167-4a0f-a333-a8e72856d21e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-07 13:21:50', '2026-10-07 13:21:51', FALSE, 'c4bf9282-58c2-43af-af7b-934fd2e3c576', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-07 13:21:14', '2026-10-07 13:21:15', FALSE, 'b097ab51-c286-43a2-a072-9a60c6b87db4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-07 13:24:33', '2026-10-07 13:24:34', FALSE, '30df8640-359c-4b77-aa16-85538986ce0e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-07 13:26:54', '2026-10-07 13:26:55', FALSE, 'c5735fcb-85bf-4a15-a0ad-0b0f6b5b4e86', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-07 13:22:29', '2026-10-07 13:22:30', FALSE, 'ed2d8deb-669e-4f50-a2e1-d907b5bf6a44', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-07 13:21:10', '2026-10-07 13:21:10', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-07 13:35:00', '2026-10-07 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-07 13:26:09', '2026-10-07 13:26:10', FALSE, 'f66bc7c3-0297-4564-af46-8d62b321a014', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-07 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-10-08 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-10-14', '10:20', '11:10', '2026-10-14 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-14 13:22:13', '2026-10-14 13:22:14', FALSE, '1f1031f8-9d11-40aa-a35d-a6fbeffc9f0e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-14 13:26:24', '2026-10-14 13:26:25', FALSE, '373fa8b3-3978-4c6f-a168-cff8445f6b9f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-14 13:22:55', '2026-10-14 13:22:56', FALSE, 'bd34fdb5-139a-4f13-abb0-2ec1fa2f9f58', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-14 13:35:00', '2026-10-14 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-14 13:20:53', '2026-10-14 13:20:54', FALSE, '90d02e30-0467-4a4d-af01-390d4c266b9b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-14 13:24:14', '2026-10-14 13:24:15', FALSE, '85f56bf3-f3b8-4718-a098-80f7413d8156', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-14 13:35:00', '2026-10-14 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-14 13:35:00', '2026-10-14 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-14 13:35:00', '2026-10-14 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-14 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-10-19', '10:20', '11:10', '2026-10-19 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:26:46', '2026-10-19 13:26:47', FALSE, '9fba407a-552b-4f86-ac92-975f71c8591b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:24:18', '2026-10-19 13:24:19', FALSE, '9706dea8-cd05-4da0-a831-4eb193f078fd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:24:44', '2026-10-19 13:24:45', FALSE, 'e2cc7ff7-fdb0-4c22-a8c2-d44a0527b20c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:22:49', '2026-10-19 13:22:50', FALSE, '57796078-9eb8-456e-ad50-43d4386d3130', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:26:08', '2026-10-19 13:26:09', FALSE, '99146cf1-e001-420d-a773-fddf09f5efba', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:23:01', '2026-10-19 13:23:02', FALSE, '6d7b692f-5fc9-42db-acc0-4855b39bfcb5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-19 13:35:00', '2026-10-19 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:25:06', '2026-10-19 13:25:07', FALSE, 'd20c41dd-aa67-479a-a4cf-b640b096e670', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-19 13:24:35', '2026-10-19 13:24:36', FALSE, '0fd92157-e214-49a7-a97b-eaafeb51d749', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-19 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-10-21', '10:20', '11:10', '2026-10-21 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:23:28', '2026-10-21 13:23:29', FALSE, '29be5037-bbb2-4873-a8ea-cbb440dc73f7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:21:07', '2026-10-21 13:21:08', FALSE, 'dc236112-577a-4a6d-ab21-62e42e0d0591', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:24:42', '2026-10-21 13:24:43', FALSE, '7e1dad82-4352-4fcd-abc8-597ec7df022e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:23:24', '2026-10-21 13:23:25', FALSE, '4e2dde30-7fe6-4851-ad0b-ad664ae5fd7a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:21:26', '2026-10-21 13:21:27', FALSE, '8812d984-0c92-456c-a7f0-56317588e5d9', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:26:54', '2026-10-21 13:26:55', FALSE, '2217df1c-fffe-45ba-a777-25b058a4ca8f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-21 13:20:50', '2026-10-21 13:20:50', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:25:58', '2026-10-21 13:40:48', TRUE, 'facf906b-3fad-49ae-a305-88ae274eb4cb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-21 13:22:48', '2026-10-21 13:22:49', FALSE, '0ea4644c-ee30-4106-ae3b-ac4593da2ea3', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-21 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-10-26', '10:20', '11:10', '2026-10-26 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:22:05', '2026-10-26 13:22:06', FALSE, '4a5af89e-aef8-4bcc-a908-d0cd29d16849', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:25:39', '2026-10-26 13:25:40', FALSE, '57d4ddbf-10e1-479e-a2d5-c7ecafcf35ac', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:26:00', '2026-10-26 13:26:01', FALSE, '993100a6-0034-4787-afa5-f66035e6ca6e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:26:36', '2026-10-26 13:26:37', FALSE, '37785688-6169-4ad5-a774-7a53d4a1a962', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:24:32', '2026-10-26 13:24:33', FALSE, 'ffb5513d-0403-41c8-aa3f-d22ee1c463cd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:23:22', '2026-10-26 13:23:23', FALSE, 'ed4ffdde-5689-4562-ac08-4bce836ada4a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-26 13:25:20', '2026-10-26 13:25:20', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:25:24', '2026-10-26 13:25:25', FALSE, '57398a15-f69f-4e1c-a109-f94cdb4028b7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-26 13:23:24', '2026-10-26 13:23:25', FALSE, 'b4ff9606-307b-4850-aa5f-48bffd76dad2', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-26 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-10-28', '10:20', '11:10', '2026-10-28 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:24:35', '2026-10-28 13:24:36', FALSE, '800abf18-537b-483b-ae0a-c6f053c36918', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:20:39', '2026-10-28 13:20:40', FALSE, 'cbe02934-4c36-4de7-a1db-94db3bc786d3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:21:52', '2026-10-28 13:21:53', FALSE, '00817cdd-d504-4134-a47f-88dc6bb76a70', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:21:19', '2026-10-28 13:21:20', FALSE, '784794ca-97f3-42c2-a61c-a85992ed836c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:25:44', '2026-10-28 13:25:45', FALSE, 'c82e6efe-0b7e-4d80-ab69-90a5d4a9d197', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:26:34', '2026-10-28 13:26:35', FALSE, '13bed893-d5d2-4c1a-a8be-69a474522d5f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-28 13:20:21', '2026-10-28 13:20:21', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:22:50', '2026-10-28 13:22:51', FALSE, 'e2d740ad-5c00-460e-a53d-94d4dd7f1f7f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-28 13:25:23', '2026-10-28 13:25:24', FALSE, '58488591-d469-4723-afcb-f5915a6d3a52', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-28 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-11-04', '10:20', '11:10', '2026-11-04 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-04 13:24:52', '2026-11-04 13:24:53', FALSE, 'b57c9956-bead-4566-a1e1-61e1c957679e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-04 13:24:22', '2026-11-04 13:24:23', FALSE, '5eccefc0-a464-4e05-a7af-eb3ecb54287a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-04 13:26:16', '2026-11-04 13:26:17', FALSE, '5992b179-b47a-4cc8-afc8-223c9889b517', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-04 13:21:36', '2026-11-04 13:21:37', FALSE, '9631aee6-203c-4dd9-a869-ecf292f44327', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-04 13:23:22', '2026-11-04 13:23:23', FALSE, '57f327d0-9536-43f3-a4d4-c487bf7c2f4d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-04 13:26:20', '2026-11-04 13:26:21', FALSE, '733bc60b-b402-4ce2-a43f-82d93dc2e2ff', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-04 13:23:49', '2026-11-04 13:23:49', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-04 13:35:00', '2026-11-04 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-04 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Falecimento na família (declaração do responsável)', FALSE, @adm, '2026-11-05 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-11-09', '10:20', '11:10', '2026-11-09 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-09 13:21:14', '2026-11-09 13:37:34', TRUE, 'c221fdb2-7daf-4480-a42e-22b70f4f3305', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-09 13:21:33', '2026-11-09 13:21:34', FALSE, 'a04ae5d1-9b7c-4a68-a0c5-71cf0e9e51bb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-09 13:26:51', '2026-11-09 13:26:52', FALSE, '97bf92b9-38ec-405d-ae9c-3910092654fa', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-09 13:35:00', '2026-11-09 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-09 13:26:16', '2026-11-09 13:26:17', FALSE, 'c230f0b0-83a8-4cc2-a992-7ddf2fc4da1e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-09 13:22:15', '2026-11-09 13:35:26', TRUE, 'eb9d2866-023f-41b8-a38e-f07427191b55', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-09 13:21:35', '2026-11-09 13:21:35', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-09 13:35:00', '2026-11-09 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-09 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-11-11', '10:20', '11:10', '2026-11-11 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-11 13:22:39', '2026-11-11 13:22:40', FALSE, 'eab6b981-17df-4c4e-a334-f5e6731aacd7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-11 13:25:32', '2026-11-11 13:34:21', TRUE, 'd67a9df1-5047-43b2-a044-d4acfa86426f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-11 13:25:36', '2026-11-11 13:25:37', FALSE, '13c65fb7-9d3d-4a3d-a69e-a3950de129c3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-11 13:21:24', '2026-11-11 13:21:25', FALSE, '4d6639be-de20-46e0-a197-a8e56a262139', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-11 13:24:00', '2026-11-11 13:24:01', FALSE, '54d70bea-4cbd-4eca-acb8-16e2d92e3a52', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-11 13:23:24', '2026-11-11 13:23:25', FALSE, '76ddd327-b65f-4042-aa99-9d149c64576a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-11 13:20:27', '2026-11-11 13:20:27', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-11 13:23:30', '2026-11-11 13:23:31', FALSE, 'f56471c7-c2d6-4c34-a7bc-a9f25b011375', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-11 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 1 AND hora_inicio = '10:20'), @term, '2026-11-16', '10:20', '11:10', '2026-11-16 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-16 13:20:12', '2026-11-16 13:20:13', FALSE, 'e1390f4d-2df4-413a-a303-7231a14f752d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-16 13:23:56', '2026-11-16 13:23:57', FALSE, 'ef5e9aa6-16d1-4aa2-a5b7-f5e6cc74d51b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-16 13:24:50', '2026-11-16 13:24:51', FALSE, '808766b8-f013-41c1-a4db-09635e5bf998', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-16 13:23:26', '2026-11-16 13:23:27', FALSE, '22cdfdd9-4c23-4588-a24f-2aebcbfd3074', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-16 13:26:58', '2026-11-16 13:26:59', FALSE, '4098b171-a443-4f95-a805-c1b41c538484', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-16 13:21:47', '2026-11-16 13:21:48', FALSE, '2706b497-a8ed-4f87-a0af-6c2d607dcf68', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-16 13:35:00', '2026-11-16 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-16 13:23:15', '2026-11-16 13:23:16', FALSE, 'e177624b-d9c8-4b7f-a0dc-13a690f53551', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-16 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Atestado médico apresentado pelo responsável', FALSE, @adm, '2026-11-17 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260206');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-11-18', '10:20', '11:10', '2026-11-18 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-18 13:26:39', '2026-11-18 13:26:40', FALSE, 'bc2a2171-42ac-4242-a13b-52df3a47810e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-18 13:23:10', '2026-11-18 13:23:11', FALSE, 'af2d197b-16f3-4e42-a4f1-6b3171408c5b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-18 13:21:25', '2026-11-18 13:43:23', TRUE, '76b47016-09a0-4c60-a2eb-9176354e89cb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-18 13:22:18', '2026-11-18 13:22:19', FALSE, '923d329f-56cd-4490-a1fd-94a6e9c599c8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-18 13:22:55', '2026-11-18 13:22:56', FALSE, '2fcee4de-2daf-4f47-a0a0-ee20693034d8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-18 13:21:58', '2026-11-18 13:21:59', FALSE, '02bc78e8-b42e-4bb3-ae24-42f798677a3d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-18 13:35:00', '2026-11-18 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-18 13:35:00', '2026-11-18 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-18 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Falecimento na família (declaração do responsável)', FALSE, @adm, '2026-11-19 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 3 AND hora_inicio = '10:20'), @term, '2026-11-25', '10:20', '11:10', '2026-11-25 13:19:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-25 13:25:06', '2026-11-25 13:25:07', FALSE, '663201e9-1641-49e8-ae45-7bd718d9f3fe', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-25 13:35:00', '2026-11-25 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-25 13:20:57', '2026-11-25 13:20:58', FALSE, 'b1291926-cec1-4cc9-a984-3dd34432de96', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-25 13:35:00', '2026-11-25 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-25 13:35:00', '2026-11-25 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-25 13:24:13', '2026-11-25 13:29:46', TRUE, '0cf6e323-e5c0-4380-a2ba-d82b535664f2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-25 13:35:00', '2026-11-25 13:35:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-25 13:35:00', '2026-11-25 13:35:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-25 13:35:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Consulta médica, com declaração', FALSE, @adm, '2026-11-26 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
SET @t := (SELECT id FROM turma WHERE codigo = 'EM2A-POR101-26');
SET @prof := (SELECT id FROM usuario WHERE matricula = 'PRF-0002');
SET @term := (SELECT te.id FROM terminal te JOIN turma tu ON tu.sala_id = te.sala_id WHERE tu.id = @t AND te.status = 'ATIVO');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-08-04', '07:30', '08:20', '2026-08-04 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:36:13', '2026-08-04 10:59:05', TRUE, '84797110-536e-4ff4-a373-2c9db224690e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:35:59', '2026-08-04 10:36:00', FALSE, '0419450e-fa0a-44e7-a308-663bdcebf516', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:36:11', '2026-08-04 10:36:12', FALSE, 'f6206567-b2e9-468f-ad29-c2748848fc80', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:34:43', '2026-08-04 10:34:44', FALSE, '79dbdf7b-3bda-412a-a0e1-d26e87e8b59d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:33:31', '2026-08-04 10:33:32', FALSE, 'ebbba762-1d4b-4e9a-a36c-0e1db4624af5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:30:54', '2026-08-04 10:30:55', FALSE, '74e1eeae-7f1d-44e5-afff-5ffa5b501caa', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-04 10:33:36', '2026-08-04 10:33:36', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:34:35', '2026-08-04 10:34:36', FALSE, '505ced79-fea4-4e69-a268-01b486573062', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 10:35:09', '2026-08-04 10:35:10', FALSE, 'f244b3d3-e3b7-47fb-a574-941625cde687', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-04 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-08-06', '07:30', '08:20', '2026-08-06 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:35:56', '2026-08-06 10:35:57', FALSE, '0de31580-86b2-48ad-a540-260fa18e4595', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:33:26', '2026-08-06 10:33:27', FALSE, '10817262-505a-4ae7-a9fe-9e598d0c9171', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:31:43', '2026-08-06 10:31:44', FALSE, '7e1e14f2-d0ac-468b-a943-bc403580a634', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:34:52', '2026-08-06 10:34:53', FALSE, 'bb9c110d-4eb2-4857-ac1a-41cae99f95ec', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:35:30', '2026-08-06 10:35:31', FALSE, 'e3f8142c-e321-4a63-a7cf-e1ff6c2a8093', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:32:21', '2026-08-06 10:32:22', FALSE, '8462693a-bc8c-4372-a6df-00e613b8c134', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-06 10:33:56', '2026-08-06 10:33:56', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:30:24', '2026-08-06 10:35:57', TRUE, '2c8f371d-9386-4503-ac21-3ec51b1ab652', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 10:33:18', '2026-08-06 10:33:19', FALSE, '1c4c6800-07e2-42a0-a548-027e4af60398', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-06 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-08-11', '07:30', '08:20', '2026-08-11 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 10:35:20', '2026-08-11 10:35:21', FALSE, '215f7b97-5912-4689-a703-d179109cca24', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 10:32:26', '2026-08-11 10:32:27', FALSE, '23cabfd7-5e18-41e5-a440-3a4b51c8fb56', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 10:34:58', '2026-08-11 10:34:59', FALSE, 'd03e371f-0301-4a65-a673-4ccb6fdc5ac5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-11 10:45:00', '2026-08-11 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 10:36:50', '2026-08-11 10:36:51', FALSE, '95ac4c30-811a-4d59-a7f8-5e96ab9456e8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 10:31:42', '2026-08-11 10:31:43', FALSE, 'a351b8f3-ff9a-468d-a766-3c4745d94b8c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-11 10:30:36', '2026-08-11 10:30:36', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 10:35:27', '2026-08-11 10:35:28', FALSE, 'bc9e8ed2-46d3-46fe-a35d-103ac6511461', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 10:30:13', '2026-08-11 10:30:14', FALSE, 'a3fc7959-b395-4b1f-aebf-0e83a2e8a552', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-11 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-08-13', '07:30', '08:20', '2026-08-13 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:31:54', '2026-08-13 10:31:55', FALSE, 'ebd6050d-e59d-4909-a45c-78b35efd959b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:36:31', '2026-08-13 10:36:32', FALSE, 'c503ed7b-8a81-4cd0-acb7-ca7adfef0d5b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:34:46', '2026-08-13 10:34:47', FALSE, '7020b1bd-7051-4301-a4ba-5f2cf4c34991', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:31:27', '2026-08-13 10:31:28', FALSE, 'e10325c3-651e-444a-a597-f4e11b7a025f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:31:11', '2026-08-13 10:31:12', FALSE, 'f8d9f782-f67c-46d1-a46c-4ca59e1939e8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:31:30', '2026-08-13 10:31:31', FALSE, 'beb4bb41-202e-47e6-a8a8-510b3d1fb826', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-13 10:31:42', '2026-08-13 10:31:42', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:30:33', '2026-08-13 10:30:34', FALSE, 'cec07b30-336c-4739-abc2-b5797295721a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 10:34:07', '2026-08-13 10:34:08', FALSE, '8ce6d27e-c1d7-4081-af31-1ee8de9eb784', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-13 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-08-18', '07:30', '08:20', '2026-08-18 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:36:02', '2026-08-18 10:36:03', FALSE, 'ce297ec2-c876-4a4d-aafa-658a6ddc7552', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:35:24', '2026-08-18 10:35:25', FALSE, 'e58b9c4d-9051-491b-a297-0f51f1f16654', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:36:49', '2026-08-18 10:36:50', FALSE, 'b0c86dfa-49cd-4260-a9f3-27acde25f7b3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:36:55', '2026-08-18 10:36:56', FALSE, '7ef754f7-9ea7-4583-aebb-eb53555fd694', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:36:56', '2026-08-18 10:36:57', FALSE, '6a96e5c1-c69a-430e-aa16-0a9e0f7742f6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:36:44', '2026-08-18 10:36:45', FALSE, '6752f3aa-77ee-4b39-a705-99ea613d0866', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-18 10:31:54', '2026-08-18 10:31:54', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:33:42', '2026-08-18 10:33:43', FALSE, '5dbf6303-ea0e-4c02-a3b3-207176d5084b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 10:31:35', '2026-08-18 10:31:36', FALSE, '69b95f5d-4219-4792-af1e-0e6c1db020ce', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-18 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-08-20', '07:30', '08:20', '2026-08-20 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 10:36:38', '2026-08-20 10:36:39', FALSE, '6197ff55-5682-4318-a596-882d4bff0504', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 10:34:40', '2026-08-20 10:34:41', FALSE, 'eeafee8a-f182-4dd3-a84b-d5650c3f0d4b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 10:33:09', '2026-08-20 10:57:14', TRUE, '4a91a316-f33f-43e6-adb3-dc0cb8425da8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-20 10:45:00', '2026-08-20 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 10:35:46', '2026-08-20 10:48:04', TRUE, 'fa834d32-bf4d-4df6-a715-53f5586f878e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 10:34:35', '2026-08-20 10:34:36', FALSE, '263aefc9-7dca-49a0-a846-49f9d04948cf', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-20 10:45:00', '2026-08-20 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 10:36:00', '2026-08-20 10:36:01', FALSE, '28e5c01a-e2c7-4bd5-af1e-e99d452597d4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-20 10:45:00', '2026-08-20 10:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-20 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Consulta médica, com declaração', FALSE, @adm, '2026-08-21 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260206');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-08-25', '07:30', '08:20', '2026-08-25 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:32:22', '2026-08-25 10:32:23', FALSE, 'b2823964-b284-4fcf-a56b-ce0dfe89b109', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:32:34', '2026-08-25 10:32:35', FALSE, 'ca631451-c8fb-49f0-a711-d0cbdfde73aa', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:32:22', '2026-08-25 10:32:23', FALSE, 'a9b9b244-6c16-491d-aca0-36334ad8478b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:32:51', '2026-08-25 10:32:52', FALSE, '1007521d-7ce4-4b77-a39c-813eec28db31', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:33:03', '2026-08-25 10:33:04', FALSE, 'badba25e-f739-4253-a9e5-b6b8a5576ad0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:33:02', '2026-08-25 10:33:03', FALSE, '3d17978f-7b12-4e10-a887-e830ac28bfd1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-25 10:32:43', '2026-08-25 10:32:43', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:34:29', '2026-08-25 10:34:30', FALSE, 'eed3e7d1-dc6a-4b16-a191-7f3be720b84f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 10:34:59', '2026-08-25 10:35:00', FALSE, '7db6e2a3-6bdd-4928-a6de-22577b5dcdf6', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-25 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-08-27', '07:30', '08:20', '2026-08-27 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:33:41', '2026-08-27 10:33:42', FALSE, '9e2c5bff-58e3-493c-a77f-074a1cfdbf7c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:35:35', '2026-08-27 10:35:36', FALSE, 'a3d5054a-ab7e-4570-a417-50ab66fd8ff9', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:34:53', '2026-08-27 10:34:54', FALSE, 'b9e87281-9754-4e85-a253-635d98e4efbb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:30:12', '2026-08-27 10:30:13', FALSE, '2e19dcef-74c2-4abf-a37d-d3db50ee756b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:35:20', '2026-08-27 10:35:21', FALSE, 'ba4c185a-9040-48d4-ac34-8e4f78c7b7e0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:36:19', '2026-08-27 10:36:20', FALSE, '6eb34b9a-5cbd-480b-abaa-9dd279c07b10', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-27 10:33:22', '2026-08-27 10:33:22', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:31:20', '2026-08-27 10:31:21', FALSE, '37fd52b3-9549-4e7f-a58f-a99122488594', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 10:36:51', '2026-08-27 10:36:52', FALSE, '40c1a2c6-6555-476b-a289-181ff3526238', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-27 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-09-01', '07:30', '08:20', '2026-09-01 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:31:27', '2026-09-01 10:31:28', FALSE, 'ac52d5a3-7b71-413c-a27a-698c4e8175f6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:32:09', '2026-09-01 10:32:10', FALSE, 'cc7b7b75-7ccc-493d-ad96-7a7d180f3fae', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:32:27', '2026-09-01 10:32:28', FALSE, 'aca1a29b-baee-4769-a46e-f9783d2b1a18', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:34:56', '2026-09-01 10:34:57', FALSE, '3d196a33-b862-4094-a320-d2771a5bee55', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:35:49', '2026-09-01 10:35:50', FALSE, '19acf2a6-bf5b-4250-a3a4-dd925093276c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:34:53', '2026-09-01 10:34:54', FALSE, 'f94f72ba-3d33-4dd7-add8-954d821dd98b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-01 10:33:56', '2026-09-01 10:33:56', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:35:05', '2026-09-01 10:35:06', FALSE, '27e997db-0cee-47e2-ab63-531d2b9ada19', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 10:34:54', '2026-09-01 10:34:55', FALSE, '414e2385-5e3b-44a4-a07f-3db5d8df9bc3', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-01 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-09-03', '07:30', '08:20', '2026-09-03 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 10:33:27', '2026-09-03 10:33:28', FALSE, 'c159fe54-1527-4105-a30a-2ce1682f568e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 10:34:19', '2026-09-03 10:34:20', FALSE, 'd7108775-cd76-4613-a785-a9663b881fce', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 10:34:03', '2026-09-03 10:34:04', FALSE, '46676709-7d12-43aa-ae24-d3d95f0603d8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 10:33:52', '2026-09-03 10:33:53', FALSE, '0ddffcfd-7d5a-4313-a20c-9891e653f39a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 10:36:42', '2026-09-03 10:36:43', FALSE, 'bf094e19-27e9-4df4-a33e-fe6ddb98895e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-03 10:45:00', '2026-09-03 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-03 10:45:00', '2026-09-03 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-03 10:45:00', '2026-09-03 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 10:36:35', '2026-09-03 10:36:36', FALSE, '62457049-d8b7-450a-afce-af3d2965fc8d', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-03 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Consulta médica, com declaração', FALSE, @adm, '2026-09-04 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260205');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-09-08', '07:30', '08:20', '2026-09-08 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:34:57', '2026-09-08 10:34:58', FALSE, '1e139eb3-4a00-4a0a-a120-aeb622638625', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:32:12', '2026-09-08 10:32:13', FALSE, '070fc154-3cce-4ede-acb2-a42138a49e95', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:30:57', '2026-09-08 10:30:58', FALSE, '56e693da-8b41-467b-a9d4-5565ee99c0c3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:36:13', '2026-09-08 10:36:14', FALSE, 'f16ad0bf-994a-4bc2-a9e5-eb0ee2f5754c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:33:21', '2026-09-08 10:33:22', FALSE, '8e8171da-dec4-40f2-aceb-d2d0499dd7b7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:30:57', '2026-09-08 10:30:58', FALSE, '9d2ca910-29af-4da2-a1a7-bfafa2ef521e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-08 10:45:00', '2026-09-08 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:32:01', '2026-09-08 10:32:02', FALSE, 'b2b2abef-e740-4a90-a96d-7a94f015e723', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 10:32:06', '2026-09-08 10:32:07', FALSE, '2e73497c-6e89-40b2-ae15-31a409de104b', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-08 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-09-10', '07:30', '08:20', '2026-09-10 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:32:45', '2026-09-10 10:32:46', FALSE, '1438bf17-f922-4a08-ae2c-1974b4e5e325', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:34:20', '2026-09-10 10:34:21', FALSE, '68d08d4e-d1d0-450b-a595-8e6b9d1b8540', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:33:55', '2026-09-10 10:48:05', TRUE, 'f7637342-1abd-48af-a47b-313d8741850c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:32:21', '2026-09-10 10:32:22', FALSE, '4212a3e2-a32d-46c6-a8b1-0a8835bc138e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:34:10', '2026-09-10 10:54:11', TRUE, '16bef26b-48e0-4b42-abe8-c298c54a2977', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:36:37', '2026-09-10 10:36:38', FALSE, 'b7c15b0c-9940-4e0b-ad6c-0c41966ea39a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-10 10:31:39', '2026-09-10 10:31:39', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:32:15', '2026-09-10 10:32:16', FALSE, 'f89227a8-5abf-4267-a91c-52c49f55b753', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 10:36:43', '2026-09-10 10:44:13', TRUE, 'c572e983-a420-43db-ac88-be1c64621802', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-10 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-09-15', '07:30', '08:20', '2026-09-15 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 10:30:41', '2026-09-15 10:30:42', FALSE, '3815e461-529f-4f6f-a92d-35148897c938', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 10:33:30', '2026-09-15 10:33:31', FALSE, 'b05aa150-d83b-4074-a0d9-4f5be5847dbe', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 10:33:25', '2026-09-15 10:33:26', FALSE, '3ab7fd49-ca7e-4073-af00-2d96278fe40c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 10:34:37', '2026-09-15 10:34:38', FALSE, 'f47b80a9-4d93-40c2-a5ca-9a5335eb12db', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 10:30:14', '2026-09-15 10:30:15', FALSE, '3801fe39-5159-4ec1-a823-977e68d7f6f0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 10:36:01', '2026-09-15 10:36:02', FALSE, '2b61db50-1626-4cb3-a660-c4fc1b75a94f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-15 10:45:00', '2026-09-15 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 10:31:03', '2026-09-15 10:31:04', FALSE, 'ae0b9ae8-6281-44ad-a886-c84b7acd9b6d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-15 10:45:00', '2026-09-15 10:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-15 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-09-17', '07:30', '08:20', '2026-09-17 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 10:33:03', '2026-09-17 10:33:04', FALSE, 'a97ff85d-62d2-4ad4-ae74-645cb5310f00', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 10:31:30', '2026-09-17 10:31:31', FALSE, 'fe7fc78e-c76c-4fa0-af86-56aef87e7d0d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 10:30:32', '2026-09-17 10:30:33', FALSE, '815ec8c5-34f1-4c6c-a6c2-017500cbf322', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 10:36:46', '2026-09-17 10:36:47', FALSE, '958316fe-33b4-46de-af42-4ad70e55bf05', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-17 10:45:00', '2026-09-17 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 10:31:21', '2026-09-17 10:31:22', FALSE, '4dd72348-3484-4d83-af04-4e0cc8233384', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-17 10:36:49', '2026-09-17 10:36:49', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 10:30:31', '2026-09-17 10:30:32', FALSE, '750bb277-4b50-44c7-a1e5-a8d3df53fa3c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 10:33:32', '2026-09-17 10:33:33', FALSE, '87e84354-246c-4228-a721-42c960433a62', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-17 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Falecimento na família (declaração do responsável)', FALSE, @adm, '2026-09-18 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260204');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-09-22', '07:30', '08:20', '2026-09-22 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-22 10:31:32', '2026-09-22 10:31:33', FALSE, 'fc953635-e35b-4e3d-a068-8a3334add9c8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-22 10:33:18', '2026-09-22 10:33:19', FALSE, '6a1bfd13-6ea4-498d-a503-ff51760c81c4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-22 10:32:28', '2026-09-22 10:32:29', FALSE, '24a9fd4c-3847-4695-a5e1-5f03b8997d90', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-22 10:45:00', '2026-09-22 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-22 10:30:46', '2026-09-22 10:30:47', FALSE, '7c22ea59-6229-4180-a75c-7f52396ef845', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-22 10:35:47', '2026-09-22 10:35:48', FALSE, 'fda47cb2-ff3c-4b5e-abde-53b343bd1332', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-22 10:36:55', '2026-09-22 10:36:55', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-22 10:35:05', '2026-09-22 10:35:06', FALSE, '50d3b91c-c723-489d-ae5e-526f50e34122', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-22 10:45:00', '2026-09-22 10:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-22 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-09-24', '07:30', '08:20', '2026-09-24 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:32:23', '2026-09-24 10:32:24', FALSE, '0780b9d8-c18f-4e1e-aa68-b01e988b3cde', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:33:40', '2026-09-24 10:33:41', FALSE, 'd2fdc055-7f47-44cc-a57a-f7a3b9fbff68', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:34:38', '2026-09-24 10:34:39', FALSE, '23a7172f-b515-45bb-a744-1d4b03992a8c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:30:55', '2026-09-24 10:30:56', FALSE, 'a6e2d90d-c6d1-4f41-a945-6cbc8fe2d906', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:31:27', '2026-09-24 10:31:28', FALSE, '162a0d45-f17c-4ec1-ac05-686384a3792e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:36:34', '2026-09-24 10:36:35', FALSE, '6310be38-1805-4ce1-a8f2-ac4d70882ef3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-24 10:45:00', '2026-09-24 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:35:10', '2026-09-24 10:35:11', FALSE, '6db9a624-bc01-4e3d-a56e-3d3dfefff2d4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 10:34:55', '2026-09-24 10:34:56', FALSE, '7b6626d8-5ace-4ce4-a075-850637ab303f', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-24 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-09-29', '07:30', '08:20', '2026-09-29 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:34:39', '2026-09-29 10:34:40', FALSE, '946253a9-bdae-41f7-aa96-112b46ece129', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:36:10', '2026-09-29 10:36:11', FALSE, 'e6c8e972-9a65-4c52-ab6e-0ded6f3302de', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:36:40', '2026-09-29 10:36:41', FALSE, '70dd0fa3-f850-4052-a1ad-f8eb3485fbf2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:36:51', '2026-09-29 10:36:52', FALSE, '736c7ed5-49c5-42de-a97b-181209f6c6eb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:34:42', '2026-09-29 10:34:43', FALSE, '6b898a01-c5a8-4d66-ad92-45ef16d814d8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:35:11', '2026-09-29 10:35:12', FALSE, 'd8f45e18-6336-4ca7-aa73-3bc76101e66f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-29 10:36:23', '2026-09-29 10:36:23', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:35:07', '2026-09-29 10:35:08', FALSE, '085fa571-d175-47d9-a858-83574acfa3a0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 10:35:07', '2026-09-29 10:35:08', FALSE, 'e9f855ca-571e-4fe7-a7a6-20d52abf2281', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-29 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-10-01', '07:30', '08:20', '2026-10-01 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 10:32:11', '2026-10-01 10:32:12', FALSE, 'f9087e5f-1e3c-4229-a1bd-f752690624ae', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 10:32:41', '2026-10-01 10:32:42', FALSE, 'a338048b-4ad2-45db-aa70-79251212c070', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 10:36:46', '2026-10-01 10:36:47', FALSE, '24fe6a1a-bb16-46d3-acdc-b81d94d7fe89', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 10:33:12', '2026-10-01 10:33:13', FALSE, 'e919f0e7-f119-4205-a3cf-589934ddf6ae', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 10:33:23', '2026-10-01 10:33:24', FALSE, 'cf66a6cd-89d6-4d98-a4b6-9ccb5d3157b4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 10:36:36', '2026-10-01 10:36:37', FALSE, '353217f0-564c-4f67-a1ee-1fabc6de6ed1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-01 10:33:55', '2026-10-01 10:33:55', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 10:32:00', '2026-10-01 10:32:01', FALSE, '04b356b7-7c5f-45dd-a7aa-5a93d8bf3b48', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-01 10:45:00', '2026-10-01 10:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-01 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-10-06', '07:30', '08:20', '2026-10-06 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 10:36:04', '2026-10-06 10:36:05', FALSE, 'ae406bbe-3126-4fc7-a2e5-f5060e254c2d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 10:33:03', '2026-10-06 10:33:04', FALSE, 'dacec7ab-34ec-460b-a38c-1dc532dd9aab', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 10:32:48', '2026-10-06 10:32:49', FALSE, 'c1e2981c-6856-43ed-afd8-031c2dd7fa95', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 10:35:19', '2026-10-06 10:35:20', FALSE, 'd86ea958-568d-478e-a09c-e027997b2406', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 10:35:01', '2026-10-06 10:35:02', FALSE, '4069ca00-5515-41e8-ad8d-c7d8d4d18f29', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-06 10:45:00', '2026-10-06 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-06 10:35:54', '2026-10-06 10:35:54', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 10:31:03', '2026-10-06 10:31:04', FALSE, 'c6608859-e595-4270-a7f3-cd528f68836c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 10:31:25', '2026-10-06 10:31:26', FALSE, '12238f50-7e7d-4cb3-a370-57dd28e5a752', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-06 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-10-08', '07:30', '08:20', '2026-10-08 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:31:01', '2026-10-08 10:31:02', FALSE, 'd64df3f5-fe33-4e06-a1b8-6fee483c8178', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:31:26', '2026-10-08 10:31:27', FALSE, '01383cc4-a931-43cc-ab1a-47eb646c4ea0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:36:47', '2026-10-08 10:36:48', FALSE, '6cb38d2c-c260-49aa-aa60-cc5092466e46', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:35:04', '2026-10-08 10:35:05', FALSE, '28fa6cfa-0bdc-4c21-ae50-fa503ee48656', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:32:14', '2026-10-08 10:32:15', FALSE, '9d8d6a1c-57e8-4bfb-ad09-ee1a492bc27e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:30:19', '2026-10-08 10:30:20', FALSE, '4895e74a-89fe-4738-ab9c-a3a60d9af276', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-08 10:30:13', '2026-10-08 10:30:13', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:33:58', '2026-10-08 10:33:59', FALSE, '93f1ce4e-362b-4eaf-a407-9afbe232806a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 10:34:17', '2026-10-08 10:34:18', FALSE, 'd2dcea9f-5bb5-4e77-a584-09a17c3f787f', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-08 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-10-13', '07:30', '08:20', '2026-10-13 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:36:10', '2026-10-13 10:36:11', FALSE, '5539195a-6657-44f6-a6de-5a21f0cd7b39', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:31:11', '2026-10-13 10:31:12', FALSE, '737ec890-491d-44e4-ab00-c7eb50d99df3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:36:56', '2026-10-13 10:36:57', FALSE, '0413146a-41ca-4561-a282-de21439d0aa7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:31:48', '2026-10-13 10:31:49', FALSE, '21cb6e1c-9f3f-4111-ae06-dab46055c318', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:31:54', '2026-10-13 10:31:55', FALSE, '76642205-7e1e-48c5-ab9d-dfc0840a6404', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:32:55', '2026-10-13 10:32:56', FALSE, 'caf2a28c-4deb-48a6-a985-88ff4b02e635', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-13 10:31:23', '2026-10-13 10:31:23', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:31:52', '2026-10-13 10:31:53', FALSE, '7742f4e7-b441-459f-abb4-331ec0864345', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 10:33:52', '2026-10-13 10:49:57', TRUE, '2d68bb8e-db5d-4b7c-a384-38656c0fbb8a', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-13 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-10-15', '07:30', '08:20', '2026-10-15 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 10:31:01', '2026-10-15 10:31:02', FALSE, '750f4555-0175-4d8f-acc2-576fb1783e58', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 10:33:45', '2026-10-15 10:33:46', FALSE, '830ad450-2d73-4b87-a7f1-36e10d6f9266', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 10:32:17', '2026-10-15 10:32:18', FALSE, '1624016d-f1b6-4bd7-a6a8-98cff5896c2b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 10:35:36', '2026-10-15 10:35:37', FALSE, '1450a115-75f9-42fc-a6ba-b4ce3583dda8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 10:32:19', '2026-10-15 10:32:20', FALSE, 'e347afb6-4b7a-4750-ada1-76228583aee4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 10:36:04', '2026-10-15 10:36:05', FALSE, '0e4fdc80-1447-41c1-a9e0-1be7c810e88d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-15 10:36:28', '2026-10-15 10:36:28', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 10:30:52', '2026-10-15 10:30:53', FALSE, '015659c4-0c0c-4830-a96e-ccfb725d55d2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-15 10:45:00', '2026-10-15 10:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-15 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-10-20', '07:30', '08:20', '2026-10-20 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 10:34:11', '2026-10-20 10:34:12', FALSE, 'd788b127-2f40-42b5-aa39-2aeb829767bb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 10:33:59', '2026-10-20 10:34:00', FALSE, '8684f4e1-70ec-4914-aeee-1b0ba99215f3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 10:30:18', '2026-10-20 10:30:19', FALSE, '41e0fa81-424e-4991-a784-f8ebdb73e380', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 10:32:16', '2026-10-20 10:32:17', FALSE, '549cc58b-415c-4a02-a676-4eb36973d451', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 10:32:53', '2026-10-20 10:32:54', FALSE, '7b591fea-5959-485d-a2a5-821edd4d2fb5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-20 10:45:00', '2026-10-20 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-20 10:45:00', '2026-10-20 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 10:35:18', '2026-10-20 10:35:19', FALSE, '1661f903-90cf-4343-af70-dfa101b7609f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 10:33:19', '2026-10-20 10:33:20', FALSE, 'aa5ecd31-b1d6-4301-a3fa-b5caa039e50c', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-20 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Falecimento na família (declaração do responsável)', FALSE, @adm, '2026-10-21 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260205');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-10-22', '07:30', '08:20', '2026-10-22 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 10:30:51', '2026-10-22 10:30:52', FALSE, '86a54e1c-6400-4a32-a611-23cbf9cfece1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 10:30:23', '2026-10-22 10:30:24', FALSE, '558307c8-57e8-4d77-abb0-47026ac3338b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 10:34:51', '2026-10-22 10:34:52', FALSE, 'e0e72a1a-6f9b-47e5-aa28-2485190e82ba', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 10:34:55', '2026-10-22 10:34:56', FALSE, '915e207a-6eca-42e9-ada0-46a3eabbdc3c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-22 10:45:00', '2026-10-22 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 10:35:52', '2026-10-22 10:35:53', FALSE, '5d13669e-9091-4d72-af8a-7b4700d82192', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-22 10:36:46', '2026-10-22 10:36:46', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 10:31:08', '2026-10-22 10:31:09', FALSE, 'c829d5b5-5bae-439c-a6d2-57b5d5547861', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-22 10:45:00', '2026-10-22 10:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-22 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-10-27', '07:30', '08:20', '2026-10-27 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-27 10:45:00', '2026-10-27 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 10:32:40', '2026-10-27 10:32:41', FALSE, '5accd654-2848-49b6-a988-95f7dffe03ab', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 10:31:54', '2026-10-27 10:31:55', FALSE, 'c5d627b7-2cbc-4a80-ab91-6c3880b6ec32', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 10:34:54', '2026-10-27 10:34:55', FALSE, '324f11ea-776b-44af-a6e6-cce891352508', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 10:35:20', '2026-10-27 10:35:21', FALSE, '6a457456-5a2b-4c52-a6ee-cbd2fe5779c1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 10:33:18', '2026-10-27 10:33:19', FALSE, 'db8c26c0-fd41-4f87-ab5f-0e9556069e4d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-27 10:34:22', '2026-10-27 10:34:22', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 10:34:27', '2026-10-27 10:34:28', FALSE, 'd2659a6f-2778-46c0-abc8-e9b92bf8ff1c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 10:35:08', '2026-10-27 10:35:09', FALSE, '351d27eb-1536-448e-aa46-2f1dd2f5d5cd', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-27 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-10-29', '07:30', '08:20', '2026-10-29 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 10:32:50', '2026-10-29 10:49:47', TRUE, '0cf67ebb-f5cd-4075-aa62-c890784fae57', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 10:36:46', '2026-10-29 10:36:47', FALSE, '563f5ed1-45ff-4a67-ab74-9acc176c8552', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 10:33:21', '2026-10-29 10:33:22', FALSE, '894a2b4e-bae7-41a4-a487-5a0df375dadb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-29 10:45:00', '2026-10-29 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 10:31:21', '2026-10-29 10:31:22', FALSE, 'de69f2eb-9860-43d1-adff-99c492341ec7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 10:33:25', '2026-10-29 10:33:26', FALSE, 'b6dbf800-cfbe-4b7f-aab0-b9ae214d08bc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-29 10:32:33', '2026-10-29 10:32:33', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 10:32:48', '2026-10-29 10:32:49', FALSE, 'ca049965-23e8-4221-af22-ebd024c18230', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 10:33:06', '2026-10-29 10:33:07', FALSE, 'b8fe1f15-246b-4a1e-ad1c-ce0d58dea9a8', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-29 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-11-03', '07:30', '08:20', '2026-11-03 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-03 10:31:57', '2026-11-03 10:31:58', FALSE, '78bf7641-3761-4e24-a528-73c0ef23dbbc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-03 10:34:33', '2026-11-03 10:34:34', FALSE, '4f4ca4e2-3f12-4b33-a434-6c7526d4dabd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-03 10:31:41', '2026-11-03 10:40:28', TRUE, '591265f8-2694-45cc-ac3e-7547bec6d8c5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-03 10:30:54', '2026-11-03 10:30:55', FALSE, 'bd548d68-0ef4-4365-a27c-6433d52f064b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-03 10:30:38', '2026-11-03 10:30:39', FALSE, '265361d9-e685-4da2-ac66-752e63a7305c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-03 10:34:11', '2026-11-03 10:34:12', FALSE, '21943523-c15f-45ed-a571-048a09308447', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-03 10:35:49', '2026-11-03 10:35:49', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-03 10:45:00', '2026-11-03 10:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-03 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-11-05', '07:30', '08:20', '2026-11-05 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 10:32:11', '2026-11-05 10:32:12', FALSE, '552de56c-d773-48aa-a38f-e1088816e6d8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 10:30:21', '2026-11-05 10:30:22', FALSE, 'c157fdef-a3f3-4236-a392-292c52689da4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 10:32:31', '2026-11-05 10:32:32', FALSE, '79acffdc-1467-4d15-a868-4b48b544f64f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-05 10:45:00', '2026-11-05 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-05 10:45:00', '2026-11-05 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 10:33:00', '2026-11-05 10:33:01', FALSE, 'a012dc17-89af-4d98-ae03-415b266996a6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-05 10:45:00', '2026-11-05 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 10:32:54', '2026-11-05 10:32:55', FALSE, '5bf95e1d-1224-4329-ad4a-9a270debdc55', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-05 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Atestado médico apresentado pelo responsável', FALSE, @adm, '2026-11-06 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260204');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-11-10', '07:30', '08:20', '2026-11-10 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 10:32:27', '2026-11-10 10:32:28', FALSE, '417ee281-a186-4aa2-a41c-1eed936593ce', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 10:35:06', '2026-11-10 10:35:07', FALSE, '789bac6e-450e-425b-a36c-526606afe377', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 10:33:58', '2026-11-10 10:33:59', FALSE, '0b466cfb-9ddb-497b-a678-8fbb137d72f6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 10:36:13', '2026-11-10 10:36:14', FALSE, '81c4fe84-71af-4b15-ae2f-686632ef6280', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 10:32:24', '2026-11-10 10:32:25', FALSE, 'ab6c8821-54ad-43f2-ab79-5ccf1ef7ecb6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-10 10:45:00', '2026-11-10 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-10 10:31:14', '2026-11-10 10:31:14', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 10:35:57', '2026-11-10 10:35:58', FALSE, 'b441a613-61e7-4ee3-a2a6-03bd1940fa66', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-10 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-11-12', '07:30', '08:20', '2026-11-12 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 10:33:58', '2026-11-12 10:33:59', FALSE, 'b7ee1290-62eb-4a5f-a72f-923b4028f2f6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 10:31:54', '2026-11-12 10:31:55', FALSE, '55dff55e-3efb-4bd1-a140-df74639e9c42', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 10:36:28', '2026-11-12 10:36:29', FALSE, '7c0b6772-a078-4b18-aeab-24f43d7fce88', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 10:30:39', '2026-11-12 10:30:40', FALSE, '72b4568d-f462-4e9c-ad0e-550f5eb6aabd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 10:32:29', '2026-11-12 10:32:30', FALSE, '10d1feea-213a-4e71-a819-12f32a0d5f46', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 10:36:12', '2026-11-12 10:36:13', FALSE, 'c48b53a5-e260-4afa-a70c-3522332fa4f7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-12 10:31:47', '2026-11-12 10:31:47', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 10:32:21', '2026-11-12 10:32:22', FALSE, '037a3277-8dd1-4cfb-a3bf-c2eb1dcb309f', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-12 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-11-17', '07:30', '08:20', '2026-11-17 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 10:31:28', '2026-11-17 10:31:29', FALSE, '0da67b32-84c6-4677-a04f-a233343acfd9', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 10:31:33', '2026-11-17 10:31:34', FALSE, 'eb3f0367-7908-41be-a77d-03fe69eb5967', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-17 10:45:00', '2026-11-17 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 10:34:18', '2026-11-17 10:34:19', FALSE, 'ba7e7b52-cf18-468a-af89-38679f0a3cac', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 10:31:56', '2026-11-17 10:31:57', FALSE, '466cd042-9e09-4aed-af7f-c526b6074312', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 10:33:07', '2026-11-17 10:33:08', FALSE, '4aa06a3e-d9ce-48ec-af33-3345afa3a7bb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-17 10:45:00', '2026-11-17 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 10:32:27', '2026-11-17 10:32:28', FALSE, '6b25e7c9-c802-45dc-a04f-92915cefed1a', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-17 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '07:30'), @term, '2026-11-19', '07:30', '08:20', '2026-11-19 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 10:36:19', '2026-11-19 10:36:20', FALSE, '023c696b-9cfe-403c-a626-381438ee0b3e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 10:33:33', '2026-11-19 10:33:34', FALSE, '225ac37a-6f19-45d6-ad41-8685d25efb98', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 10:36:04', '2026-11-19 10:36:05', FALSE, 'ca200bc7-f4b6-44d3-acda-6f1a7bdfacc6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 10:33:26', '2026-11-19 10:33:27', FALSE, 'c91fc0a0-9abb-41ce-a76f-cea07c712365', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-19 10:45:00', '2026-11-19 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 10:33:54', '2026-11-19 10:33:55', FALSE, 'b7ce6113-031f-4796-aa46-c15f614a23be', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-19 10:33:21', '2026-11-19 10:33:21', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 10:32:21', '2026-11-19 10:32:22', FALSE, '9d85266b-a60c-490f-a7e0-fa524d282fc2', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-19 10:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '07:30'), @term, '2026-11-24', '07:30', '08:20', '2026-11-24 10:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 10:34:46', '2026-11-24 10:34:47', FALSE, '14d6cc56-0d02-4139-a9a7-b09b1e6efbea', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 10:36:32', '2026-11-24 10:36:33', FALSE, '123bd0d7-ea8f-4959-a7e4-6f778bd226c2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 10:31:56', '2026-11-24 10:31:57', FALSE, 'acb78b06-cac3-481f-a5e2-b2b2900c3b5c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 10:32:04', '2026-11-24 10:32:05', FALSE, '3cb6e0b9-f8ba-410f-a2be-736d735754bc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 10:32:40', '2026-11-24 10:32:41', FALSE, '73d2b05d-da60-4abe-aa02-54fb1cacf80f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 10:32:35', '2026-11-24 10:32:36', FALSE, '26d884dd-7e74-4d4d-af8f-845e2c692c16', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-24 10:45:00', '2026-11-24 10:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 10:35:10', '2026-11-24 10:58:10', TRUE, '15d8eae9-f511-4ac9-ae98-b51558258293', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-24 10:45:00', encerrada_por_id = @prof WHERE id = @a;
SET @t := (SELECT id FROM turma WHERE codigo = 'EM2A-FIS201-26');
SET @prof := (SELECT id FROM usuario WHERE matricula = 'PRF-0003');
SET @term := (SELECT te.id FROM terminal te JOIN turma tu ON tu.sala_id = te.sala_id WHERE tu.id = @t AND te.status = 'ATIVO');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-08-07', '09:30', '10:20', '2026-08-07 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-07 12:33:51', '2026-08-07 12:33:52', FALSE, 'c212036f-7758-4b0e-a8fa-2a3cf9ff5141', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-07 12:34:10', '2026-08-07 12:34:11', FALSE, '9b60de42-4590-40da-aaee-172fec2c8481', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-07 12:45:00', '2026-08-07 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-07 12:36:30', '2026-08-07 12:36:31', FALSE, '687db51e-8d22-4630-a4d1-b196d484afc1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-07 12:30:41', '2026-08-07 12:30:42', FALSE, 'f717cdae-4955-485a-a5df-91902c65552b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-07 12:36:36', '2026-08-07 12:36:37', FALSE, 'c00b3b0a-c6ae-46d5-ab08-46db5d1c676a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-07 12:36:25', '2026-08-07 12:36:25', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-07 12:45:00', '2026-08-07 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-07 12:45:00', '2026-08-07 12:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-07 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-08-14', '09:30', '10:20', '2026-08-14 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-14 12:35:29', '2026-08-14 12:35:30', FALSE, 'd3892c6f-6b96-43d3-a6be-54bb20c68868', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-14 12:30:27', '2026-08-14 12:30:28', FALSE, '8d5d1a9f-30ff-4677-ae17-db98853a0c78', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-14 12:36:43', '2026-08-14 12:36:44', FALSE, '25f0c161-da8e-458d-a35f-c28bbfbfcc1e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-14 12:35:44', '2026-08-14 12:35:45', FALSE, '97889843-474e-48de-a1f9-86a0c7b2c3cd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-14 12:32:28', '2026-08-14 12:32:29', FALSE, 'd6a34128-631f-4bff-a87b-fcff12f99aa8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-14 12:32:25', '2026-08-14 12:32:26', FALSE, '6216a15b-97b8-4475-a536-2ff4da4243cd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-14 12:33:33', '2026-08-14 12:33:33', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-14 12:45:00', '2026-08-14 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-14 12:34:09', '2026-08-14 12:34:10', FALSE, '65df33d5-959a-45da-a98b-df8aeffd4ccf', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-14 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-08-21', '09:30', '10:20', '2026-08-21 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-21 12:34:16', '2026-08-21 12:34:17', FALSE, '08d2400e-54bd-43e7-af0c-a11bc5ed591a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-21 12:36:44', '2026-08-21 12:36:45', FALSE, '1b6a0266-5d02-4fe2-a9c0-1f07d4b17c83', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-21 12:31:32', '2026-08-21 12:31:33', FALSE, '27f9394e-feb9-4524-ac85-158f30b62b1c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-21 12:45:00', '2026-08-21 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-21 12:32:24', '2026-08-21 12:41:37', TRUE, 'b6ea2ad1-1bf7-4dbe-a519-2d8d2e1948c6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-21 12:35:13', '2026-08-21 12:35:14', FALSE, '440a03f0-573c-44a8-abdf-afb6fd3a29fc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-21 12:32:19', '2026-08-21 12:32:19', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-21 12:45:00', '2026-08-21 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-21 12:45:00', '2026-08-21 12:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-21 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-08-22 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-08-28', '09:30', '10:20', '2026-08-28 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-28 12:45:00', '2026-08-28 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-28 12:36:43', '2026-08-28 12:36:44', FALSE, '825547a5-3a9a-4d1c-acf6-682a8432497b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-28 12:36:20', '2026-08-28 12:36:21', FALSE, '29384d51-a245-40b6-a431-ca78ad7eb9cc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-28 12:45:00', '2026-08-28 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-28 12:36:14', '2026-08-28 12:36:15', FALSE, '00b278bf-9c2e-41dc-adf3-94bfd87d4986', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-28 12:36:43', '2026-08-28 12:36:44', FALSE, '88edcd1a-6914-4adb-a011-ad2861fb0c64', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-28 12:45:00', '2026-08-28 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-28 12:34:03', '2026-08-28 12:34:04', FALSE, '101d6a71-3766-4f13-a852-8d5418510868', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-28 12:33:40', '2026-08-28 12:33:41', FALSE, '159e967a-0065-4176-a1a3-8d2575595aa0', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-28 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-08-29 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260203');
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-08-29 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260206');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-09-04', '09:30', '10:20', '2026-09-04 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-04 12:45:00', '2026-09-04 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-04 12:35:44', '2026-09-04 12:35:45', FALSE, 'b205043c-ff12-4bcf-adb2-123ff209073d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-04 12:33:42', '2026-09-04 12:33:43', FALSE, '78dc5d63-534b-4204-a639-0115d2c2634e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-04 12:32:33', '2026-09-04 12:32:34', FALSE, 'e841ad30-7cb8-488e-a1b6-b1c1825a63f8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-04 12:34:26', '2026-09-04 12:34:27', FALSE, '96176e2a-1a48-4f67-af28-fa9cff895258', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-04 12:35:39', '2026-09-04 12:57:14', TRUE, '03378448-e354-415c-afae-24bd267ebd15', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-04 12:45:00', '2026-09-04 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-04 12:45:00', '2026-09-04 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-04 12:30:58', '2026-09-04 12:30:59', FALSE, '0a71c709-451e-487c-ac16-cbe990a9cdb6', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-04 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-09-05 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-09-11', '09:30', '10:20', '2026-09-11 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:35:51', '2026-09-11 12:35:52', FALSE, '0510f313-7a37-47b4-ae8e-7e226401aaf9', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:34:40', '2026-09-11 12:34:41', FALSE, '16d32016-033a-4b77-a62a-8d5ec2f36160', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:30:51', '2026-09-11 12:30:52', FALSE, '88ad3ed0-4397-4e3d-a803-011e3385df74', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:33:49', '2026-09-11 12:33:50', FALSE, '4db4421c-6f3d-4823-a929-b0ef18aafa39', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:30:36', '2026-09-11 12:30:37', FALSE, '703db0ea-465f-4481-a606-f3b303594b8f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:36:17', '2026-09-11 12:36:18', FALSE, '366b24c1-5470-45a1-aea3-98178b055203', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-11 12:45:00', '2026-09-11 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:32:38', '2026-09-11 12:32:39', FALSE, '7b1bf6f4-311b-49e7-a080-54fec5d4ad26', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-11 12:32:58', '2026-09-11 12:32:59', FALSE, '67ead2cd-902e-4355-a8d6-d7dd2973ae64', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-11 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Falecimento na família (declaração do responsável)', FALSE, @adm, '2026-09-12 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260206');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-09-18', '09:30', '10:20', '2026-09-18 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:36:19', '2026-09-18 12:36:20', FALSE, '41410f7d-9912-4339-aff2-1f3089ecd61c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:32:29', '2026-09-18 12:32:30', FALSE, 'a813a7e6-cd83-4ddf-a02a-e4af56335e5f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:30:25', '2026-09-18 12:30:26', FALSE, 'a2097e8c-9e60-426e-a569-bbef1acc15fc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:31:29', '2026-09-18 12:31:30', FALSE, '4bb0e4ca-3f2f-484d-af9b-cd3411dd7a63', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:33:28', '2026-09-18 12:43:47', TRUE, '5fd49986-073f-47d4-aec1-c69ee4d2418f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:32:54', '2026-09-18 12:32:55', FALSE, '8ad3cc6e-4c48-44c2-a10f-d7716d46d818', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-18 12:36:51', '2026-09-18 12:36:51', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:31:55', '2026-09-18 12:31:56', FALSE, 'cb03ace7-504b-4e10-aa88-137392eca338', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-18 12:35:34', '2026-09-18 12:35:35', FALSE, '5ef04e4c-3a33-4733-a3e8-4afa78ccc841', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-18 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-09-25', '09:30', '10:20', '2026-09-25 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-25 12:36:56', '2026-09-25 12:36:57', FALSE, '410d35e6-701d-45ca-ada6-98f3f9a8a910', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-25 12:31:46', '2026-09-25 12:31:47', FALSE, '555fde10-d413-49dd-a5f1-ae17812bb499', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-25 12:32:27', '2026-09-25 12:44:42', TRUE, '0219f377-1a98-4282-a8aa-ddc105118bb5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-25 12:45:00', '2026-09-25 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-25 12:34:03', '2026-09-25 12:34:04', FALSE, '9dde6940-ee11-4037-a4ad-324f5fa8b866', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-25 12:33:56', '2026-09-25 12:33:57', FALSE, 'a38bf5cd-54a9-464b-ab2a-077a6793601e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-25 12:45:00', '2026-09-25 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-25 12:45:00', '2026-09-25 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-25 12:45:00', '2026-09-25 12:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-25 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Atestado médico apresentado pelo responsável', FALSE, @adm, '2026-09-26 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260203');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-10-02', '09:30', '10:20', '2026-10-02 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-02 12:30:16', '2026-10-02 12:30:17', FALSE, 'a052e63a-ebbb-485b-a81c-6a49d1a6fad7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-02 12:45:00', '2026-10-02 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-02 12:36:22', '2026-10-02 12:36:23', FALSE, '9bbe3643-2ed5-4007-a00e-29fadd50914f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-02 12:34:18', '2026-10-02 12:34:19', FALSE, 'fac0fc3e-8362-4e85-acf7-a5334c704a2f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-02 12:36:59', '2026-10-02 12:37:00', FALSE, '8c47a62c-b929-432d-a5b7-7bd351443ea8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-02 12:34:37', '2026-10-02 12:34:38', FALSE, '611af0df-c317-4751-a274-2ed4f22ff16d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-02 12:34:07', '2026-10-02 12:34:07', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-02 12:45:00', '2026-10-02 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-02 12:45:00', '2026-10-02 12:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-02 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-10-03 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260201');
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Falecimento na família (declaração do responsável)', FALSE, @adm, '2026-10-03 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260208');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-10-09', '09:30', '10:20', '2026-10-09 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-09 12:30:37', '2026-10-09 12:30:38', FALSE, '450aec52-4283-46c5-a4e1-bcfb0e2055e8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-09 12:33:36', '2026-10-09 12:33:37', FALSE, 'b48d34b8-f160-4ccc-ad54-8c7dbf9596d1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-09 12:32:49', '2026-10-09 12:32:50', FALSE, '8581be64-5cc1-402c-ae6f-a2bcc54ffd07', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-09 12:31:34', '2026-10-09 12:31:35', FALSE, 'ed81da88-0579-4a7c-a986-3e7fb691c7ab', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-09 12:31:52', '2026-10-09 12:31:53', FALSE, '47a9b92c-8780-4cec-a280-b03fdad1a6d3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-09 12:45:00', '2026-10-09 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-09 12:31:14', '2026-10-09 12:31:14', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-09 12:33:51', '2026-10-09 12:54:21', TRUE, '7df52420-8d94-444a-ae0e-9a74b56bff24', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-09 12:31:35', '2026-10-09 12:31:36', FALSE, '1923c14c-74df-48ee-aafe-8abc88c8feff', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-09 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-10-16', '09:30', '10:20', '2026-10-16 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:35:00', '2026-10-16 12:35:01', FALSE, '5ff2bdfe-904b-4108-ac9b-bd4c8be7ae82', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:34:18', '2026-10-16 12:34:19', FALSE, '3284d03c-8b38-485b-a8d7-7506c0f2c65c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:34:45', '2026-10-16 12:34:46', FALSE, '8ac5593f-ddb5-4b30-af76-0b7748875f2c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:32:54', '2026-10-16 12:56:05', TRUE, '19dc3c3f-8b8f-4f5a-a7cc-12b0cef067f7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:34:42', '2026-10-16 12:34:43', FALSE, 'acee3046-4833-42f5-a09c-509c06c32190', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:31:48', '2026-10-16 12:31:49', FALSE, '80f2eb26-0a1d-48e2-a284-67e931ba57a3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-16 12:33:28', '2026-10-16 12:33:28', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:35:26', '2026-10-16 12:35:27', FALSE, 'd8aa2185-455d-4e97-a33a-2ea4c48ff807', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-16 12:36:57', '2026-10-16 12:36:58', FALSE, '06819110-274c-4c06-a792-2985074f5797', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-16 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-10-23', '09:30', '10:20', '2026-10-23 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-23 12:31:32', '2026-10-23 12:31:33', FALSE, '1b5a6169-ef76-403d-a9d5-d17a610de2d2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-23 12:33:43', '2026-10-23 12:33:44', FALSE, '8831dfa1-bfa6-4d45-a95a-196e4e39878e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-23 12:45:00', '2026-10-23 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-23 12:32:38', '2026-10-23 12:32:39', FALSE, '870dd98c-8139-4365-a4b8-6d6029d2d861', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-23 12:33:25', '2026-10-23 12:33:26', FALSE, '5e3f74fc-4992-4059-a2c7-2de16ec453f6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-23 12:34:02', '2026-10-23 12:34:03', FALSE, 'a2bc2bd3-4f65-443c-a647-343de0f419c8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-23 12:36:17', '2026-10-23 12:36:17', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-23 12:33:47', '2026-10-23 12:33:48', FALSE, '5a32a556-5901-401b-a150-203a1a6ee35a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-23 12:34:18', '2026-10-23 12:34:19', FALSE, '2f61b9e6-c7e5-4df7-aa03-36ee9b460634', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-23 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-10-30', '09:30', '10:20', '2026-10-30 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-30 12:33:31', '2026-10-30 12:33:32', FALSE, 'bde1a7f0-e7b4-4bc4-a53e-80073dd64115', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-30 12:35:07', '2026-10-30 12:35:08', FALSE, 'b9540585-1f1c-46ab-afd3-c0f3a38ed058', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-30 12:33:32', '2026-10-30 12:33:33', FALSE, '863fcd8c-a97e-4d3f-a42a-7929ebd2ba5c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-30 12:45:00', '2026-10-30 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-30 12:35:54', '2026-10-30 12:35:55', FALSE, 'b11015fb-9c03-4f26-a159-4a775b5132b6', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-30 12:45:00', '2026-10-30 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-30 12:45:00', '2026-10-30 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-30 12:31:07', '2026-10-30 12:31:08', FALSE, 'ebb43877-7d4f-44e9-aacd-e40e12db75fc', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-30 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-11-06', '09:30', '10:20', '2026-11-06 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-06 12:45:00', '2026-11-06 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-06 12:33:13', '2026-11-06 12:33:14', FALSE, 'b41fcddf-74f2-4c36-af5c-56bf749f94ef', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-06 12:32:38', '2026-11-06 12:32:39', FALSE, '9ae21823-90c3-45d7-acef-37b90b6a4fe2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-06 12:31:35', '2026-11-06 12:31:36', FALSE, '22b6592f-4027-4956-a964-e0cee316c367', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-06 12:32:19', '2026-11-06 12:51:30', TRUE, '84f23a20-6185-49b9-a257-46fe457754a7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-06 12:35:51', '2026-11-06 12:44:22', TRUE, 'ea96582a-86a2-4676-a788-dc9c85a48ef4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-06 12:45:00', '2026-11-06 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-06 12:36:16', '2026-11-06 12:36:17', FALSE, '604b14f4-cadd-48bf-a8d0-36ad53cd4362', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-06 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 5 AND hora_inicio = '09:30'), @term, '2026-11-13', '09:30', '10:20', '2026-11-13 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-13 12:36:55', '2026-11-13 12:36:56', FALSE, 'bdd3b072-92fd-484c-aba3-089740717889', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-13 12:31:58', '2026-11-13 12:31:59', FALSE, 'dcefae41-2335-4e05-aded-eb78ab3b832f', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-13 12:34:54', '2026-11-13 12:34:55', FALSE, '9dfed702-1004-4a32-aa08-55403312d750', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-13 12:35:19', '2026-11-13 12:35:20', FALSE, 'cc11c2ab-ff5f-4417-a70b-2b41f72bcc4c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-13 12:36:33', '2026-11-13 12:36:34', FALSE, 'b2ea5cae-420a-4c11-a1ef-a93078b3ebee', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-13 12:35:02', '2026-11-13 12:35:03', FALSE, '31b44900-8f8a-4ae1-a581-a182bb776351', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-13 12:32:48', '2026-11-13 12:32:48', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-13 12:45:00', '2026-11-13 12:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-13 12:45:00', encerrada_por_id = @prof WHERE id = @a;
SET @t := (SELECT id FROM turma WHERE codigo = 'EM2A-QUI201-26');
SET @prof := (SELECT id FROM usuario WHERE matricula = 'PRF-0003');
SET @term := (SELECT te.id FROM terminal te JOIN turma tu ON tu.sala_id = te.sala_id WHERE tu.id = @t AND te.status = 'ATIVO');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-08-06', '09:30', '10:20', '2026-08-06 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 12:35:29', '2026-08-06 12:35:30', FALSE, 'da91db82-75d8-4d4e-ab59-8d0987cd7f04', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 12:33:15', '2026-08-06 12:33:16', FALSE, '98c76420-388d-4f13-ab86-4d82beda0efa', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 12:35:47', '2026-08-06 12:35:48', FALSE, '49f13173-397e-46ec-a2a4-296db34645fa', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 12:36:20', '2026-08-06 12:36:21', FALSE, '282089b7-9841-4352-a85c-a36eaea3bcf2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 12:32:26', '2026-08-06 12:32:27', FALSE, 'c615a3b1-92fd-4c3d-a4fa-9d099a21161a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 12:33:50', '2026-08-06 12:33:51', FALSE, 'a6da5378-9a41-4396-afba-5a7094e703ce', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-06 12:45:00', '2026-08-06 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-06 12:45:00', '2026-08-06 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-06 12:36:04', '2026-08-06 12:36:05', FALSE, '6c1d4b21-55a9-42a7-abad-2a9d4d85550e', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-06 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Atestado médico apresentado pelo responsável', FALSE, @adm, '2026-08-07 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-08-13', '09:30', '10:20', '2026-08-13 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:31:24', '2026-08-13 12:31:25', FALSE, '3124655e-8fa9-4147-af5c-f716f2089bdc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:33:31', '2026-08-13 12:33:32', FALSE, '7dda3fce-8370-4561-aab9-3b0a0d70356c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:36:37', '2026-08-13 12:36:38', FALSE, 'ab234b30-ab18-4abc-aa4e-1ceee8b278d1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:35:05', '2026-08-13 12:35:06', FALSE, '6cd8411f-de09-440f-a5d7-96ccd10bf2be', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:34:57', '2026-08-13 12:34:58', FALSE, '5ba177e7-1427-4084-a87b-f20f3b4b3104', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:34:29', '2026-08-13 12:34:30', FALSE, '08ffc601-16f4-43b9-a786-4a3c1727507e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-13 12:45:00', '2026-08-13 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:31:27', '2026-08-13 12:31:28', FALSE, 'ab214d0b-1f50-4410-af33-98599789ff61', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-13 12:31:49', '2026-08-13 12:31:50', FALSE, 'e68f395d-0421-4832-a2b4-d5c8b3f2c0e7', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-13 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-08-20', '09:30', '10:20', '2026-08-20 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 12:36:35', '2026-08-20 12:36:36', FALSE, '80544465-5a98-4371-a537-852a4cb12ec7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 12:32:45', '2026-08-20 12:32:46', FALSE, '7886f5b6-38fc-4839-a293-3963d2320d99', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 12:34:13', '2026-08-20 12:34:14', FALSE, 'c6be6fc7-0f8e-412e-a8d9-585476ee8126', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 12:34:10', '2026-08-20 12:34:11', FALSE, '6c313e4b-e7a6-4d2c-ab6d-287ef2859fa5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-20 12:45:00', '2026-08-20 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 12:33:46', '2026-08-20 12:33:47', FALSE, '316348b5-6caa-494c-a779-47f9ed459cdb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-20 12:35:46', '2026-08-20 12:35:46', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 12:36:52', '2026-08-20 13:01:32', TRUE, '04622cf6-bd03-4289-ad97-9d7f18d0bc40', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-20 12:31:22', '2026-08-20 12:31:23', FALSE, '0640d4b3-477a-47b2-ad2a-170b7bb4caad', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-20 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-08-27', '09:30', '10:20', '2026-08-27 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 12:33:52', '2026-08-27 12:33:53', FALSE, '1a015880-e83d-44e4-a459-fde341fb556a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 12:31:01', '2026-08-27 12:31:02', FALSE, '4ad7e1e3-1b14-4aea-ac81-b01b2e4e1e4b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-27 12:45:00', '2026-08-27 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 12:34:22', '2026-08-27 12:34:23', FALSE, 'a0e50b65-e8d6-49a3-a415-aa11cc7304fd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 12:32:33', '2026-08-27 12:32:34', FALSE, '931b9775-1e98-41fa-ab21-09bc6dd58390', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 12:34:39', '2026-08-27 12:34:40', FALSE, 'caddcdef-9966-40c5-a5d2-f26a8d0b3b43', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-08-27 12:36:32', '2026-08-27 12:36:32', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 12:32:47', '2026-08-27 12:32:48', FALSE, '705c90e7-6375-4f9f-a02f-97a6a0eafcd2', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-08-27 12:30:32', '2026-08-27 12:30:33', FALSE, '200a544e-5c05-4384-a8cc-9a35e601be3b', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-27 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-09-03', '09:30', '10:20', '2026-09-03 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 12:31:42', '2026-09-03 12:31:43', FALSE, 'f1765f0a-4a65-4bce-a436-750c8f239bab', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 12:32:49', '2026-09-03 12:32:50', FALSE, 'bb759ed2-f326-4673-ab42-66b1a1eb02dc', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 12:36:34', '2026-09-03 12:36:35', FALSE, '33b46447-cfd2-4ff9-a213-bc43618a6d64', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 12:32:34', '2026-09-03 12:32:35', FALSE, '3bff7800-74a9-47af-a843-e59bf9e1b5dd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 12:30:27', '2026-09-03 12:30:28', FALSE, '7c5eb8f9-d49b-49af-af24-56e43ad03df4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 12:34:43', '2026-09-03 12:34:44', FALSE, '39489b59-ab66-4e4e-a028-a557803007fe', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-03 12:32:41', '2026-09-03 12:32:41', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-03 12:45:00', '2026-09-03 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-03 12:31:52', '2026-09-03 12:31:53', FALSE, 'ccb4c478-2d8f-44f6-a4b3-db30d82d92d0', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-03 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-09-04 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-09-10', '09:30', '10:20', '2026-09-10 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 12:34:40', '2026-09-10 12:34:41', FALSE, '25d46266-b47b-4ab7-a95d-6116e23a98c4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 12:32:39', '2026-09-10 12:32:40', FALSE, 'dca8eebd-2e53-4e44-a737-303a7e66ead5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 12:33:24', '2026-09-10 12:33:25', FALSE, '4fb9d97c-2bd9-4246-ab90-cd5d0430954c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 12:36:07', '2026-09-10 12:36:08', FALSE, 'd5c6d8d5-f648-4595-af83-68024e9ef87e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 12:34:40', '2026-09-10 12:34:41', FALSE, '7e12fc18-bdc3-4f31-a888-5fe8ebbbb882', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 12:31:27', '2026-09-10 12:31:28', FALSE, 'f01fb9a8-7602-4c92-a8b1-8e0d6f273c53', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-10 12:33:36', '2026-09-10 12:33:36', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-10 12:33:23', '2026-09-10 12:33:24', FALSE, '89db4956-c2f8-46b6-a87c-e7808c4ceb77', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-10 12:45:00', '2026-09-10 12:45:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-10 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Consulta médica, com declaração', FALSE, @adm, '2026-09-11 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260208');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-09-17', '09:30', '10:20', '2026-09-17 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 12:34:29', '2026-09-17 12:34:30', FALSE, 'f2470eb0-e79c-4be2-a812-d87f4616b1bb', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 12:33:33', '2026-09-17 12:33:34', FALSE, '067c9303-6d16-4b5d-afbf-07363bbbb736', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 12:30:46', '2026-09-17 12:30:47', FALSE, 'b28fba7c-0b75-4154-a1e4-0d4219902236', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 12:34:31', '2026-09-17 12:34:32', FALSE, '1ad77d5c-0cfe-446f-ae81-22d18a005809', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 12:30:19', '2026-09-17 12:30:20', FALSE, 'cfa7d8d6-77c0-4d82-a319-53a1e4b9a1ac', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 12:35:11', '2026-09-17 12:35:12', FALSE, '3fe61ac8-9cb1-4e65-a909-4e79eaaf7ebf', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-17 12:45:00', '2026-09-17 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-17 12:45:00', '2026-09-17 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-17 12:33:42', '2026-09-17 12:33:43', FALSE, 'ec63c4dd-0d3d-4419-a129-244bbaf25bc4', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-17 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Atestado médico apresentado pelo responsável', FALSE, @adm, '2026-09-18 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260207');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-09-24', '09:30', '10:20', '2026-09-24 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:32:22', '2026-09-24 12:32:23', FALSE, '180df7d3-0373-4bb7-a23f-c6307a0a233d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:32:31', '2026-09-24 12:32:32', FALSE, 'f1a027d5-58c9-43ff-a449-d6cd86ef7756', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:31:53', '2026-09-24 12:31:54', FALSE, '86c9c3a4-d790-4525-a810-f5cf035ea382', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:31:16', '2026-09-24 12:31:17', FALSE, '4e1b45d9-e4b0-4320-a9d9-33761f43d0a3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:32:54', '2026-09-24 12:32:55', FALSE, 'c5f4707f-6692-4f1b-a921-052f3020f839', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:35:46', '2026-09-24 12:35:47', FALSE, '4ab97ddf-9a34-4085-a36f-81c99d3867ae', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-09-24 12:30:22', '2026-09-24 12:30:22', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:35:41', '2026-09-24 12:35:42', FALSE, 'aaf27990-f3ef-4b3a-a8da-f4601f7c3896', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-09-24 12:35:22', '2026-09-24 12:35:23', FALSE, '6366eb9e-9e93-4579-a67a-d3a96e38b090', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-24 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-10-01', '09:30', '10:20', '2026-10-01 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 12:34:55', '2026-10-01 12:34:56', FALSE, '84af90f9-4d6a-48c5-a585-7dde45106369', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 12:33:54', '2026-10-01 12:33:55', FALSE, 'cf0b72d7-02bd-46b5-a0f9-41b7abdab6b7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 12:33:44', '2026-10-01 12:33:45', FALSE, 'ce3f6a7b-fb91-4878-af72-0722dcb8983e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-01 12:45:00', '2026-10-01 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 12:30:56', '2026-10-01 12:30:57', FALSE, '728ec96a-6e21-4356-a2cc-2680cfea97da', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 12:32:08', '2026-10-01 12:32:09', FALSE, 'b8fe68d9-a462-426a-acf9-2fa62db4db3b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-01 12:31:51', '2026-10-01 12:31:51', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 12:33:49', '2026-10-01 12:33:50', FALSE, '989da5e4-5a1a-4f5d-a868-9971516d6ef5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-01 12:33:18', '2026-10-01 12:39:02', TRUE, '45b8ba3a-217e-46af-ab3e-c1750c0f957d', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-01 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-10-08', '09:30', '10:20', '2026-10-08 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 12:31:43', '2026-10-08 12:31:44', FALSE, 'f48de426-bfb4-4cc1-a535-227b626f8965', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 12:32:33', '2026-10-08 12:32:34', FALSE, '7a71f1ec-2e17-42a2-ab5a-b6047edd9a14', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 12:31:55', '2026-10-08 12:31:56', FALSE, '0370601f-9e6e-4d49-a923-22fd350ea20a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 12:32:34', '2026-10-08 12:32:35', FALSE, '89c0a861-5295-4dbe-a094-6556fc6fdf96', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-08 12:45:00', '2026-10-08 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 12:32:27', '2026-10-08 12:32:28', FALSE, 'ed52450c-15d9-46b0-a297-594dd3912d71', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-08 12:31:56', '2026-10-08 12:31:56', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-08 12:45:00', '2026-10-08 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-08 12:34:26', '2026-10-08 12:34:27', FALSE, '890c0630-989c-4792-a9d3-dc11e0b990be', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-08 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-10-15', '09:30', '10:20', '2026-10-15 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 12:32:47', '2026-10-15 12:46:38', TRUE, 'bf7c9932-7282-4664-ab76-680238da6c87', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 12:36:57', '2026-10-15 12:36:58', FALSE, '3bdec0fd-853f-43bd-af0f-8844b10a1705', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 12:32:56', '2026-10-15 12:32:57', FALSE, 'b5eb803c-e68c-4385-a23c-b2e78a534e36', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 12:35:07', '2026-10-15 12:35:08', FALSE, '4bed5911-ef07-4a85-a257-0c6e62acb3ba', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 12:30:20', '2026-10-15 12:30:21', FALSE, 'cf20053b-abd2-40ff-ab37-6940c2c0fac1', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-15 12:45:00', '2026-10-15 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-10-15 12:36:56', '2026-10-15 12:36:56', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-15 12:45:00', '2026-10-15 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-15 12:34:59', '2026-10-15 12:44:21', TRUE, '3a170a81-0064-4e00-a719-4503c3528d93', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-15 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-10-22', '09:30', '10:20', '2026-10-22 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:36:13', '2026-10-22 12:36:14', FALSE, 'b88255cd-0af5-4d94-aeeb-63d4c72b1615', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:30:33', '2026-10-22 12:30:34', FALSE, '2109d2c6-903d-450f-ab67-33bff7eda66c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:34:17', '2026-10-22 12:34:18', FALSE, '3d3e31ed-ffd7-44f9-a659-616db4de0819', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:35:21', '2026-10-22 12:35:22', FALSE, 'f58832ab-6213-4464-a65c-9264a43aba50', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:33:56', '2026-10-22 12:33:57', FALSE, 'ad155f4f-c69a-4dd6-a4bf-3e60d8fb7f92', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:36:31', '2026-10-22 12:36:32', FALSE, '5b4a3062-bd38-4202-a464-d168e3d53a19', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-22 12:45:00', '2026-10-22 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:30:32', '2026-10-22 12:30:33', FALSE, '9c3c6d9d-0c3e-492f-a8ba-012f28ee0f51', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-22 12:30:33', '2026-10-22 12:30:34', FALSE, '87da4b8b-c312-4f67-a881-1e2da7afbcb5', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-22 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-10-23 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260206');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-10-29', '09:30', '10:20', '2026-10-29 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:33:14', '2026-10-29 12:33:15', FALSE, '6599786b-5e40-4b62-a99f-369f0cfbb862', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:33:20', '2026-10-29 12:33:21', FALSE, '34935b3d-67c5-44a0-a4ff-6249420bed59', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:36:56', '2026-10-29 12:36:57', FALSE, 'ff5a3506-613e-4492-a748-137b78b129a5', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:33:49', '2026-10-29 12:33:50', FALSE, '853dd47f-214a-4f21-a959-5eb3f2f7dbee', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:32:44', '2026-10-29 12:32:45', FALSE, 'e040a9fb-6b79-4289-a602-e2aafe90c146', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:31:28', '2026-10-29 12:31:29', FALSE, '508432b3-2ad5-4d70-a84a-37843f245e70', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-29 12:45:00', '2026-10-29 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:30:37', '2026-10-29 12:30:38', FALSE, 'c6fa28fd-82ef-4938-a5de-380d62607d56', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260208'), 'PRESENTE', 'BIOMETRIA', '2026-10-29 12:32:54', '2026-10-29 12:32:55', FALSE, '66320fcc-7485-4d6a-ad5f-5d6e29a18046', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-29 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-11-05', '09:30', '10:20', '2026-11-05 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 12:30:12', '2026-11-05 12:30:13', FALSE, 'e234057c-fb32-49e3-ab48-69c5376273bf', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 12:33:43', '2026-11-05 12:33:44', FALSE, '82b5174a-20b0-4f9c-a86f-6994589db53a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 12:33:44', '2026-11-05 12:33:45', FALSE, '216fca14-901b-47d9-aaa8-f440fc05635c', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 12:32:58', '2026-11-05 12:32:59', FALSE, '94c0101e-fcd9-45c5-a35a-0768ce661fcd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 12:33:55', '2026-11-05 12:33:56', FALSE, '35340cf3-9d3d-43c9-a316-8c2da419a9ea', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 12:33:35', '2026-11-05 12:33:36', FALSE, '0723663b-17a7-49c1-a33d-706a595d1f37', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'PRESENTE', 'MANUAL', '2026-11-05 12:31:08', '2026-11-05 12:31:08', FALSE, NULL, NULL, @prof),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-05 12:36:19', '2026-11-05 12:36:20', FALSE, '3306beaf-8f53-453e-a342-e7e13c0f04c2', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-05 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-11-12', '09:30', '10:20', '2026-11-12 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 12:33:11', '2026-11-12 12:33:12', FALSE, '1acaa197-0f06-458b-a1c4-ebb47689d5fd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 12:36:24', '2026-11-12 12:36:25', FALSE, '6106b4f7-f0e1-4b24-ab5f-220f7e753943', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 12:32:31', '2026-11-12 12:32:32', FALSE, 'f22a94ab-f94d-4149-a9fd-f97f1342c015', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 12:36:02', '2026-11-12 12:47:51', TRUE, '8ac31549-887e-44ba-a65d-822a85387a2a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 12:35:47', '2026-11-12 12:35:48', FALSE, '8daac54d-2f7b-4d91-abdd-ffeebd2d3217', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 12:34:23', '2026-11-12 12:34:24', FALSE, 'b5ce2367-9228-41d0-a37b-fa8363ae8e6a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-12 12:45:00', '2026-11-12 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-12 12:33:27', '2026-11-12 12:33:28', FALSE, 'd4ebd2ed-2d80-4732-abc0-e81c31a82e93', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-12 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 4 AND hora_inicio = '09:30'), @term, '2026-11-19', '09:30', '10:20', '2026-11-19 12:29:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260214'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 12:31:15', '2026-11-19 12:51:22', TRUE, '00ad614e-2ee6-4450-aac6-262cf310d59e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260201'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 12:31:21', '2026-11-19 12:31:22', FALSE, '206bf397-9867-445a-af80-b7f188ca003e', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260202'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 12:32:01', '2026-11-19 12:32:02', FALSE, '8f6eaa19-6691-4522-a6fc-4663dfccf20d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260203'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 12:31:54', '2026-11-19 12:31:55', FALSE, 'c18fae10-1814-4461-aef8-66b098960a8d', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260204'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 12:31:13', '2026-11-19 12:31:14', FALSE, '3cb3be92-7a98-4548-a6fa-13c92793e067', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260205'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 12:34:03', '2026-11-19 12:34:04', FALSE, '4e2581a2-4591-4a49-a617-e3ef52bb9652', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260206'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-19 12:45:00', '2026-11-19 12:45:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260207'), 'PRESENTE', 'BIOMETRIA', '2026-11-19 12:33:12', '2026-11-19 12:33:13', FALSE, 'b8a222c7-658b-45b0-aefd-e4540280d9be', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-19 12:45:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Falecimento na família (declaração do responsável)', FALSE, @adm, '2026-11-20 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260206');
SET @t := (SELECT id FROM turma WHERE codigo = 'EM2B-MAT101-26');
SET @prof := (SELECT id FROM usuario WHERE matricula = 'PRF-0002');
SET @term := (SELECT te.id FROM terminal te JOIN turma tu ON tu.sala_id = te.sala_id WHERE tu.id = @t AND te.status = 'ATIVO');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-08-04', '11:10', '12:00', '2026-08-04 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 14:16:56', '2026-08-04 14:16:57', FALSE, '3718b956-64c2-48a1-a762-f97ba3cdac7a', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-08-04 14:14:48', '2026-08-04 14:14:49', FALSE, '84106a21-7116-4253-a698-d770eb2630bd', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-04 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-08-11', '11:10', '12:00', '2026-08-11 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-08-11 14:15:58', '2026-08-11 14:15:59', FALSE, '29109e9b-6403-46c5-ac89-5ec26a7417b3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'AUSENTE', 'ENCERRAMENTO', '2026-08-11 14:25:00', '2026-08-11 14:25:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-11 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-08-18', '11:10', '12:00', '2026-08-18 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 14:10:39', '2026-08-18 14:10:40', FALSE, '015ba28e-430a-4fa9-a8f0-d23cf9fa1565', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-08-18 14:16:16', '2026-08-18 14:16:17', FALSE, 'a34a20c4-49a3-4423-a9ed-d13fe576aaec', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-18 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-08-25', '11:10', '12:00', '2026-08-25 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 14:12:45', '2026-08-25 14:12:46', FALSE, '4fa45ee7-a246-47fb-a358-2457029770e7', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-08-25 14:10:36', '2026-08-25 14:10:37', FALSE, 'a95a0db8-554c-4cf9-a503-e32bdc67e342', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-08-25 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-09-01', '11:10', '12:00', '2026-09-01 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 14:14:36', '2026-09-01 14:14:37', FALSE, '005c6fa8-0861-465b-af9d-e8da4b55f7c3', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-09-01 14:13:45', '2026-09-01 14:13:46', FALSE, '3b8b8efc-1d3b-422e-a422-ad08284010d7', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-01 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-09-08', '11:10', '12:00', '2026-09-08 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 14:16:06', '2026-09-08 14:16:07', FALSE, '92033d20-82ad-46cd-adaf-984c667c8b84', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-09-08 14:15:21', '2026-09-08 14:15:22', FALSE, '15d3ec4c-56d3-4e9a-a201-e1d68ad199de', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-08 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-09-15', '11:10', '12:00', '2026-09-15 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-15 14:25:00', '2026-09-15 14:25:00', FALSE, NULL, NULL, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-09-15 14:11:34', '2026-09-15 14:11:35', FALSE, '849ee11c-7390-4663-a9d7-a35e8c482dad', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-15 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-09-16 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260301');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-09-22', '11:10', '12:00', '2026-09-22 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-09-22 14:11:17', '2026-09-22 14:25:04', TRUE, '8626a927-96e1-49f1-aef1-c66a2bceb8bd', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'AUSENTE', 'ENCERRAMENTO', '2026-09-22 14:25:00', '2026-09-22 14:25:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-22 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-09-23 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260302');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-09-29', '11:10', '12:00', '2026-09-29 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 14:12:27', '2026-09-29 14:12:28', FALSE, '705285c4-770b-4ba5-ae95-2536cab4001b', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-09-29 14:13:02', '2026-09-29 14:13:03', FALSE, '69427e09-aa86-4cf1-ab3a-d5ac512b9e66', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-09-29 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-10-06', '11:10', '12:00', '2026-10-06 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 14:14:28', '2026-10-06 14:14:29', FALSE, 'bed62ff4-1cd8-4bc1-a5f2-9d7131e323d4', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-10-06 14:14:49', '2026-10-06 14:14:50', FALSE, 'dbaa6883-f43c-45b0-a7c8-82680f020937', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-06 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-10-13', '11:10', '12:00', '2026-10-13 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-10-13 14:12:17', '2026-10-13 14:12:18', FALSE, '1c91e14f-b7af-42a2-a431-bac40738bd01', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'AUSENTE', 'ENCERRAMENTO', '2026-10-13 14:25:00', '2026-10-13 14:25:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-13 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-10-20', '11:10', '12:00', '2026-10-20 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 14:10:42', '2026-10-20 14:10:43', FALSE, 'f2837997-3304-40c5-aeb4-1ad386dc8d83', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-10-20 14:15:55', '2026-10-20 14:29:28', TRUE, '5bd37550-fbbc-4e9a-ad6d-6ceb5933042a', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-20 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-10-27', '11:10', '12:00', '2026-10-27 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 14:15:23', '2026-10-27 14:15:24', FALSE, '91c76df4-2940-4df8-ad75-5de551b5a140', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-10-27 14:13:17', '2026-10-27 14:13:18', FALSE, 'd48e7be0-f098-4bb7-af9c-a6cc8e968005', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-10-27 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-11-03', '11:10', '12:00', '2026-11-03 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-11-03 14:16:36', '2026-11-03 14:16:37', FALSE, '3a8aae82-dd51-450b-ab81-d49abcf710e0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'AUSENTE', 'ENCERRAMENTO', '2026-11-03 14:25:00', '2026-11-03 14:25:00', FALSE, NULL, NULL, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-03 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO justificativa_falta (presenca_id, motivo, abona_frequencia, registrado_por_id, registrado_em) SELECT id, 'Participação em competição escolar', FALSE, @adm, '2026-11-04 12:00:00' FROM presenca WHERE aula_id = @a AND aluno_id = (SELECT id FROM usuario WHERE matricula = '20260302');
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-11-10', '11:10', '12:00', '2026-11-10 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 14:10:33', '2026-11-10 14:10:34', FALSE, '00630965-1296-4680-af7c-3b9a15de56e8', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-11-10 14:16:31', '2026-11-10 14:16:32', FALSE, '6bf89fac-5c87-4b72-a50e-8e079ab5b879', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-10 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-11-17', '11:10', '12:00', '2026-11-17 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 14:12:58', '2026-11-17 14:12:59', FALSE, '006cc09e-3944-485a-af4f-310c3693b7e0', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-11-17 14:13:36', '2026-11-17 14:13:37', FALSE, 'acc86694-417c-48bb-af22-0b2e6386bddc', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-17 14:25:00', encerrada_por_id = @prof WHERE id = @a;
INSERT INTO aula (turma_id, turma_horario_id, terminal_id, data_aula, hora_inicio, hora_fim, aberta_em, aberta_por_id) VALUES (@t, (SELECT id FROM turma_horario WHERE turma_id = @t AND dia_semana = 2 AND hora_inicio = '11:10'), @term, '2026-11-24', '11:10', '12:00', '2026-11-24 14:09:00', @prof);
SET @a := LAST_INSERT_ID();
INSERT INTO presenca (aula_id, aluno_id, situacao, origem, registrado_em, recebido_em, registro_offline, evento_terminal_uuid, terminal_id, registrado_por_id) VALUES
    (@a, (SELECT id FROM usuario WHERE matricula = '20260301'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 14:10:24', '2026-11-24 14:10:25', FALSE, 'ffe1d1b5-6c00-46bd-a897-06aea7094d16', @term, NULL),
    (@a, (SELECT id FROM usuario WHERE matricula = '20260302'), 'PRESENTE', 'BIOMETRIA', '2026-11-24 14:14:35', '2026-11-24 14:14:36', FALSE, 'bf85e27c-9bb3-4ad0-a5a8-08939d1f6af0', @term, NULL);
UPDATE aula SET situacao = 'ENCERRADA', encerrada_em = '2026-11-24 14:25:00', encerrada_por_id = @prof WHERE id = @a;
COMMIT;
-- 111 aulas
