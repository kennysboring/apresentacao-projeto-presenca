-- =============================================================================
-- Presente | 02_gatilhos.sql
-- Gatilhos apenas para regras críticas que dependem de outras tabelas e que um
-- CHECK não consegue garantir. As demais regras ficam na camada de serviço.
-- Mensagens com SQLSTATE 45000 chegam ao Java como SQLException/DataAccessException.
-- =============================================================================

DELIMITER $$

-- -----------------------------------------------------------------------------
-- Biometria: só para aluno ativo e com consentimento vigente (RN03, RDA03)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_biometria_valida_insert
BEFORE INSERT ON biometria
FOR EACH ROW
BEGIN
    IF (SELECT status FROM usuario WHERE id = NEW.aluno_id) <> 'ATIVO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Biometria só pode ser cadastrada para aluno ativo (RN03)';
    END IF;
    IF (SELECT situacao FROM consentimento WHERE id = NEW.consentimento_id) <> 'CONCEDIDO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Biometria exige consentimento vigente do responsável (RN03)';
    END IF;
END$$

CREATE TRIGGER trg_biometria_valida_update
BEFORE UPDATE ON biometria
FOR EACH ROW
BEGIN
    IF (SELECT status FROM usuario WHERE id = NEW.aluno_id) <> 'ATIVO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Biometria só pode ser mantida para aluno ativo (RN03)';
    END IF;
    IF (SELECT situacao FROM consentimento WHERE id = NEW.consentimento_id) <> 'CONCEDIDO' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Biometria exige consentimento vigente do responsável (RN03)';
    END IF;
END$$

-- -----------------------------------------------------------------------------
-- Revogação do termo: a biometria vinculada é excluída na mesma transação (RE06)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_consentimento_revogado
AFTER UPDATE ON consentimento
FOR EACH ROW
BEGIN
    IF NEW.situacao = 'REVOGADO' AND OLD.situacao = 'CONCEDIDO' THEN
        IF EXISTS (SELECT 1 FROM biometria WHERE consentimento_id = NEW.id) THEN
            DELETE FROM biometria WHERE consentimento_id = NEW.id;
            INSERT INTO log_auditoria (acao, entidade, entidade_id, detalhes)
            VALUES ('BIOMETRIA_EXCLUIDA_REVOGACAO', 'biometria', NEW.aluno_id,
                    JSON_OBJECT('aluno_id', NEW.aluno_id, 'consentimento_id', NEW.id));
        END IF;
    END IF;
END$$

-- -----------------------------------------------------------------------------
-- Inativação do aluno: a biometria é excluída automaticamente (RN11, RF26)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_usuario_inativado
AFTER UPDATE ON usuario
FOR EACH ROW
BEGIN
    IF NEW.status = 'INATIVO' AND OLD.status = 'ATIVO' AND NEW.perfil = 'ALUNO' THEN
        IF EXISTS (SELECT 1 FROM biometria WHERE aluno_id = NEW.id) THEN
            DELETE FROM biometria WHERE aluno_id = NEW.id;
            INSERT INTO log_auditoria (acao, entidade, entidade_id, detalhes)
            VALUES ('BIOMETRIA_EXCLUIDA_INATIVACAO', 'biometria', NEW.id,
                    JSON_OBJECT('aluno_id', NEW.id));
        END IF;
    END IF;
END$$

-- -----------------------------------------------------------------------------
-- Usuários nunca são excluídos, apenas inativados (RN11)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_usuario_sem_exclusao
BEFORE DELETE ON usuario
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuários não são excluídos, apenas inativados (RN11)';
END$$

-- -----------------------------------------------------------------------------
-- Presença biométrica só em chamada aberta, de aluno matriculado, pelo
-- terminal da sala da turma (RN04, RF07). Registros offline também passam
-- por aqui ao sincronizar (RN07); a validação do horário fica no serviço,
-- que compara registrado_em com o horário da aula.
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_presenca_valida_insert
BEFORE INSERT ON presenca
FOR EACH ROW
BEGIN
    DECLARE v_turma_id BIGINT;
    DECLARE v_situacao_aula VARCHAR(10);
    DECLARE v_sala_turma BIGINT;

    SELECT a.turma_id, a.situacao, t.sala_id
      INTO v_turma_id, v_situacao_aula, v_sala_turma
      FROM aula a JOIN turma t ON t.id = a.turma_id
     WHERE a.id = NEW.aula_id;

    IF NOT EXISTS (SELECT 1 FROM turma_aluno
                    WHERE turma_id = v_turma_id AND aluno_id = NEW.aluno_id AND situacao = 'ATIVA') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Aluno não está matriculado nesta turma';
    END IF;

    IF NEW.origem = 'BIOMETRIA' THEN
        IF v_situacao_aula <> 'ABERTA' AND NEW.registro_offline = FALSE THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Não há chamada aberta para esta aula (RN04)';
        END IF;
        IF NOT EXISTS (SELECT 1 FROM terminal
                        WHERE id = NEW.terminal_id AND sala_id = v_sala_turma AND status = 'ATIVO') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Leitura feita fora do terminal da sala da turma (RF07)';
        END IF;
    END IF;
END$$

-- -----------------------------------------------------------------------------
-- Faltas nunca são apagadas, apenas justificadas (RN10)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_presenca_sem_exclusao
BEFORE DELETE ON presenca
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registros de presença não podem ser excluídos (RN10)';
END$$

-- Justificativa só para ausência
CREATE TRIGGER trg_justificativa_valida_insert
BEFORE INSERT ON justificativa_falta
FOR EACH ROW
BEGIN
    IF (SELECT situacao FROM presenca WHERE id = NEW.presenca_id) <> 'AUSENTE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Só é possível justificar uma ausência (RN10)';
    END IF;
END$$

CREATE TRIGGER trg_justificativa_sem_exclusao
BEFORE DELETE ON justificativa_falta
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Justificativas não podem ser excluídas (RN10)';
END$$

-- -----------------------------------------------------------------------------
-- Trilhas somente de inserção: auditoria e histórico de alterações (RNF03)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_log_auditoria_sem_update
BEFORE UPDATE ON log_auditoria
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O log de auditoria não pode ser alterado';
END$$

CREATE TRIGGER trg_log_auditoria_sem_delete
BEFORE DELETE ON log_auditoria
FOR EACH ROW
BEGIN
    IF OLD.ocorrido_em > (UTC_TIMESTAMP(3) - INTERVAL 6 MONTH) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registros de auditoria devem ser mantidos por no mínimo 6 meses (RE03)';
    END IF;
END$$

CREATE TRIGGER trg_presenca_alteracao_sem_update
BEFORE UPDATE ON presenca_alteracao
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O histórico de alterações não pode ser modificado';
END$$

CREATE TRIGGER trg_presenca_alteracao_sem_delete
BEFORE DELETE ON presenca_alteracao
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O histórico de alterações não pode ser excluído';
END$$

CREATE TRIGGER trg_registro_acesso_sem_delete
BEFORE DELETE ON registro_acesso
FOR EACH ROW
BEGIN
    IF OLD.ocorrido_em > (UTC_TIMESTAMP(3) - INTERVAL 6 MONTH) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Registros de acesso devem ser mantidos por no mínimo 6 meses (RE03)';
    END IF;
END$$

DELIMITER ;
