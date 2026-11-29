-- =============================================================================
-- Presente | 04_dados_referencia.sql
-- Dados de referência iniciais (sem usuários e sem senhas).
-- Usuários são criados pelo administrador na aplicação (RN02); o primeiro
-- administrador é criado pelo script 05 a partir de variáveis de ambiente.
-- =============================================================================

INSERT INTO periodo_letivo (descricao, data_inicio, data_fim) VALUES
    ('2026 - Ano letivo', '2026-02-02', '2026-12-18');

INSERT INTO sala (nome) VALUES
    ('Sala 03'), ('Sala 04'), ('Sala 05'),
    ('Sala 12'), ('Sala 13'), ('Sala 14'),
    ('Sala 21'), ('Sala 22'), ('Sala 23');

INSERT INTO disciplina (codigo, nome, carga_horaria) VALUES
    ('MAT101', 'Matemática', 160),
    ('POR101', 'Língua Portuguesa', 160),
    ('FIS201', 'Física', 80),
    ('QUI201', 'Química', 80),
    ('BIO201', 'Biologia', 80),
    ('HIS201', 'História', 80),
    ('GEO201', 'Geografia', 80),
    ('ING101', 'Inglês', 80),
    ('EDF101', 'Educação Física', 80),
    ('SOC101', 'Sociologia', 40),
    ('FIL101', 'Filosofia', 40),
    ('ART101', 'Arte', 40);
