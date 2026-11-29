-- =============================================================================
-- Presente | 03_visoes.sql
-- Visões de leitura para telas e relatórios. No JPA, podem ser mapeadas como
-- entidades somente leitura (@Entity + @Immutable + @Table(name = "vw_...")).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Presença com a situação exibida ao usuário.
-- A falta justificada é derivada: a ausência original continua gravada em
-- presenca.situacao e a justificativa fica em justificativa_falta (RN10).
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_presenca AS
SELECT
    p.id                 AS presenca_id,
    p.aula_id,
    a.turma_id,
    t.disciplina_id,
    t.periodo_letivo_id,
    p.aluno_id,
    a.data_aula,
    a.hora_inicio,
    a.hora_fim,
    a.situacao           AS situacao_aula,
    p.situacao           AS situacao_original,
    CASE
        WHEN p.situacao = 'AUSENTE' AND j.id IS NOT NULL THEN 'FALTA_JUSTIFICADA'
        ELSE p.situacao
    END                  AS situacao_exibida,
    p.origem,
    p.registrado_em,
    p.registro_offline,
    j.motivo             AS motivo_justificativa
FROM presenca p
JOIN aula a                     ON a.id = p.aula_id
JOIN turma t                    ON t.id = a.turma_id
LEFT JOIN justificativa_falta j ON j.presenca_id = p.id;

-- -----------------------------------------------------------------------------
-- Frequência por aluno e turma (RN08):
--   frequência = presenças / aulas encerradas × 100
--   abaixo de 80% → ALERTA | abaixo de 75% → RISCO_REPROVACAO
-- Considera apenas aulas encerradas, pois ao encerrar todo aluno matriculado
-- recebe um registro (presente ou ausente). A falta justificada continua
-- contando como ausência (RD04), salvo quando a justificativa abona a
-- frequência por previsão legal (ex.: regime de exercícios domiciliares).
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_frequencia_aluno_turma AS
SELECT
    f.aluno_id,
    u.nome_completo                       AS aluno_nome,
    u.matricula                           AS aluno_matricula,
    f.turma_id,
    t.codigo                              AS turma_codigo,
    t.nome                                AS turma_nome,
    d.id                                  AS disciplina_id,
    d.nome                                AS disciplina_nome,
    t.periodo_letivo_id,
    f.total_aulas,
    f.presencas,
    f.faltas,
    f.faltas_justificadas,
    f.faltas_abonadas,
    ROUND((f.presencas + f.faltas_abonadas) * 100.0 / f.total_aulas, 2) AS percentual_frequencia,
    CASE
        WHEN (f.presencas + f.faltas_abonadas) * 100.0 / f.total_aulas < 75 THEN 'RISCO_REPROVACAO'
        WHEN (f.presencas + f.faltas_abonadas) * 100.0 / f.total_aulas < 80 THEN 'ALERTA'
        ELSE 'REGULAR'
    END                                   AS situacao_frequencia
FROM (
    SELECT
        p.aluno_id,
        a.turma_id,
        COUNT(*)                                        AS total_aulas,
        SUM(p.situacao = 'PRESENTE')                    AS presencas,
        SUM(p.situacao = 'AUSENTE')                     AS faltas,
        SUM(p.situacao = 'AUSENTE' AND j.id IS NOT NULL) AS faltas_justificadas,
        SUM(p.situacao = 'AUSENTE' AND j.abona_frequencia = TRUE) AS faltas_abonadas
    FROM presenca p
    JOIN aula a                     ON a.id = p.aula_id AND a.situacao = 'ENCERRADA'
    LEFT JOIN justificativa_falta j ON j.presenca_id = p.id
    GROUP BY p.aluno_id, a.turma_id
) f
JOIN usuario u    ON u.id = f.aluno_id
JOIN turma t      ON t.id = f.turma_id
JOIN disciplina d ON d.id = t.disciplina_id;

-- -----------------------------------------------------------------------------
-- Resumo por turma para o painel do administrador e do professor
-- -----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_frequencia_turma AS
SELECT
    turma_id,
    turma_codigo,
    turma_nome,
    disciplina_id,
    disciplina_nome,
    periodo_letivo_id,
    COUNT(*)                                          AS alunos_com_registro,
    ROUND(AVG(percentual_frequencia), 2)              AS frequencia_media,
    SUM(situacao_frequencia = 'ALERTA')               AS alunos_em_alerta,
    SUM(situacao_frequencia = 'RISCO_REPROVACAO')     AS alunos_em_risco
FROM vw_frequencia_aluno_turma
GROUP BY turma_id, turma_codigo, turma_nome, disciplina_id, disciplina_nome, periodo_letivo_id;
