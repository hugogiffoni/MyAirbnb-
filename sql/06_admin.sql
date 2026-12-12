-- =====================================================================
-- MyAirbnb — 06_admin.sql : administração (utilizadores e permissões)
-- Princípio do menor privilégio: a aplicação não usa o root.
-- ATENÇÃO: alterar as palavras-passe antes de usar em produção.
-- =====================================================================
USE myairbnb;

-- Papéis (roles) — MySQL 8
DROP ROLE IF EXISTS 'myairbnb_r_admin', 'myairbnb_r_app', 'myairbnb_r_leitura';
CREATE ROLE 'myairbnb_r_admin', 'myairbnb_r_app', 'myairbnb_r_leitura';

-- Administrador da BD: todos os privilégios sobre o esquema myairbnb
GRANT ALL PRIVILEGES ON myairbnb.* TO 'myairbnb_r_admin';

-- Aplicação web: manipulação de dados e execução de rotinas,
-- mas sem poder alterar a estrutura (sem CREATE/ALTER/DROP)
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON myairbnb.* TO 'myairbnb_r_app';

-- Consulta (ex.: LibreOffice Base para relatórios): só leitura
GRANT SELECT ON myairbnb.* TO 'myairbnb_r_leitura';

-- Utilizadores
DROP USER IF EXISTS 'myairbnb_admin'@'localhost', 'myairbnb_app'@'localhost',
                    'myairbnb_consulta'@'localhost', 'myairbnb_backup'@'localhost';

CREATE USER 'myairbnb_admin'@'localhost'    IDENTIFIED BY 'Admin#2026';
CREATE USER 'myairbnb_app'@'localhost'      IDENTIFIED BY 'App#2026';
CREATE USER 'myairbnb_consulta'@'localhost' IDENTIFIED BY 'Consulta#2026';
CREATE USER 'myairbnb_backup'@'localhost'   IDENTIFIED BY 'Backup#2026';

GRANT 'myairbnb_r_admin'   TO 'myairbnb_admin'@'localhost';
GRANT 'myairbnb_r_app'     TO 'myairbnb_app'@'localhost';
GRANT 'myairbnb_r_leitura' TO 'myairbnb_consulta'@'localhost';

SET DEFAULT ROLE 'myairbnb_r_admin'   TO 'myairbnb_admin'@'localhost';
SET DEFAULT ROLE 'myairbnb_r_app'     TO 'myairbnb_app'@'localhost';
SET DEFAULT ROLE 'myairbnb_r_leitura' TO 'myairbnb_consulta'@'localhost';

-- Utilizador dedicado a cópias de segurança (mysqldump com rotinas,
-- triggers e eventos)
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT, LOCK TABLES ON myairbnb.* TO 'myairbnb_backup'@'localhost';
GRANT PROCESS ON *.* TO 'myairbnb_backup'@'localhost';

FLUSH PRIVILEGES;

-- Verificação:
-- SHOW GRANTS FOR 'myairbnb_app'@'localhost' USING 'myairbnb_r_app';
