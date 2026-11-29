#!/bin/bash
# =============================================================================
# Presente | 05_usuarios_banco.sh
# Executado uma única vez, na primeira inicialização do volume.
# Cria os usuários do banco com privilégio mínimo e, opcionalmente, o primeiro
# administrador do sistema. Todas as credenciais vêm de variáveis de ambiente.
# =============================================================================
set -euo pipefail

: "${MYSQL_DATABASE:?MYSQL_DATABASE não definido}"
: "${APP_DB_USER:?APP_DB_USER não definido}"
: "${APP_DB_PASSWORD:?APP_DB_PASSWORD não definido}"
: "${MIGRATION_DB_USER:?MIGRATION_DB_USER não definido}"
: "${MIGRATION_DB_PASSWORD:?MIGRATION_DB_PASSWORD não definido}"
: "${BACKUP_DB_USER:?BACKUP_DB_USER não definido}"
: "${BACKUP_DB_PASSWORD:?BACKUP_DB_PASSWORD não definido}"

# Escapa aspas simples para uso seguro dentro de literais SQL
sql_escape() { printf "%s" "$1" | sed "s/'/''/g"; }

run_sql() { MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysql --protocol=socket -uroot "$@"; }

echo "[presente] Criando usuários do banco..."
run_sql <<SQL
-- Usuário da API: apenas manipulação de dados (sem DDL)
CREATE USER IF NOT EXISTS '$(sql_escape "$APP_DB_USER")'@'%' IDENTIFIED BY '$(sql_escape "$APP_DB_PASSWORD")';
GRANT SELECT, INSERT, UPDATE, DELETE, SHOW VIEW, EXECUTE
   ON \`${MYSQL_DATABASE}\`.* TO '$(sql_escape "$APP_DB_USER")'@'%';

-- Usuário de migrações (Flyway/Liquibase): estrutura do schema da aplicação
CREATE USER IF NOT EXISTS '$(sql_escape "$MIGRATION_DB_USER")'@'%' IDENTIFIED BY '$(sql_escape "$MIGRATION_DB_PASSWORD")';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '$(sql_escape "$MIGRATION_DB_USER")'@'%';

-- Usuário de backup (REX02, RNF21): somente leitura para o mysqldump
CREATE USER IF NOT EXISTS '$(sql_escape "$BACKUP_DB_USER")'@'%' IDENTIFIED BY '$(sql_escape "$BACKUP_DB_PASSWORD")';
GRANT SELECT, SHOW VIEW, TRIGGER, LOCK TABLES, EVENT
   ON \`${MYSQL_DATABASE}\`.* TO '$(sql_escape "$BACKUP_DB_USER")'@'%';
FLUSH PRIVILEGES;
SQL

if [[ -n "${ADMIN_EMAIL:-}" && -n "${ADMIN_SENHA_HASH:-}" ]]; then
  echo "[presente] Criando o primeiro administrador (${ADMIN_EMAIL})..."
  run_sql "${MYSQL_DATABASE}" <<SQL
START TRANSACTION;
INSERT INTO usuario (nome_completo, email, matricula, perfil, senha_hash, senha_provisoria)
VALUES ('$(sql_escape "${ADMIN_NOME:-Administrador do Sistema}")', '$(sql_escape "$ADMIN_EMAIL")',
        '$(sql_escape "${ADMIN_MATRICULA:-ADM-0001}")', 'ADMINISTRADOR', '$(sql_escape "$ADMIN_SENHA_HASH")', TRUE);
INSERT INTO administrador (id) VALUES (LAST_INSERT_ID());
INSERT INTO log_auditoria (acao, entidade, entidade_id, detalhes)
VALUES ('ADMINISTRADOR_INICIAL_CRIADO', 'usuario', LAST_INSERT_ID(), JSON_OBJECT('origem', 'inicializacao_docker'));
COMMIT;
SQL
else
  echo "[presente] ADMIN_EMAIL/ADMIN_SENHA_HASH não definidos: primeiro administrador não criado."
fi
echo "[presente] Inicialização concluída."
