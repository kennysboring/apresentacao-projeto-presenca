# Banco MySQL já com as tabelas, gatilhos, visões e os dados FICTÍCIOS.
# Os scripts só rodam na 1ª vez, quando o volume de dados ainda está vazio.
FROM mysql:8.4
COPY cliente-utf8mb4.cnf /etc/mysql/conf.d/
COPY 05_usuarios_banco.sh /presente-init/
COPY *.sql 05_usuarios_banco_isolado.sh /docker-entrypoint-initdb.d/
# 644: o MySQL ignora arquivo de configuração que qualquer um pode alterar, e
# arquivos vindos do Windows chegam com permissão total.
RUN chmod 644 /etc/mysql/conf.d/cliente-utf8mb4.cnf /presente-init/* /docker-entrypoint-initdb.d/*
