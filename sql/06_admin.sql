-- =====================================================================
-- MyAirbnb — 06_admin.sql : administração (utilizadores e permissões)
-- Princípio do menor privilégio: a aplicação não usa o root.
-- ATENÇÃO: alterar as palavras-passe antes de usar em produção.
-- (Sintaxe compatível com MySQL 8 e MariaDB/XAMPP.)
-- =====================================================================

SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;

DROP USER IF EXISTS 'myairbnb_admin'@'localhost';
DROP USER IF EXISTS 'myairbnb_app'@'localhost';
DROP USER IF EXISTS 'myairbnb_consulta'@'localhost';
DROP USER IF EXISTS 'myairbnb_backup'@'localhost';

CREATE USER 'myairbnb_admin'@'localhost'    IDENTIFIED BY 'Admin#2026';
CREATE USER 'myairbnb_app'@'localhost'      IDENTIFIED BY 'App#2026';
CREATE USER 'myairbnb_consulta'@'localhost' IDENTIFIED BY 'Consulta#2026';
CREATE USER 'myairbnb_backup'@'localhost'   IDENTIFIED BY 'Backup#2026';

-- Administrador da BD: todos os privilégios sobre o esquema myairbnb
GRANT ALL PRIVILEGES ON myairbnb.* TO 'myairbnb_admin'@'localhost';

-- Aplicação web: manipulação de dados e execução de rotinas,
-- sem poder alterar a estrutura (sem CREATE/ALTER/DROP)
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON myairbnb.* TO 'myairbnb_app'@'localhost';

-- Consulta (ex.: LibreOffice Base para relatórios): só leitura
GRANT SELECT ON myairbnb.* TO 'myairbnb_consulta'@'localhost';

-- Cópias de segurança (mysqldump com rotinas, triggers e eventos)
GRANT SELECT, SHOW VIEW, TRIGGER, EVENT, LOCK TABLES ON myairbnb.* TO 'myairbnb_backup'@'localhost';
GRANT PROCESS ON *.* TO 'myairbnb_backup'@'localhost';

FLUSH PRIVILEGES;

-- MySQL 8.0.20+: o mysqldump só exporta procedimentos/funções com SHOW_ROUTINE.
-- (Em MariaDB/XAMPP esta linha dá erro e pode ser ignorada; aí usar:
--  GRANT SELECT ON mysql.proc TO 'myairbnb_backup'@'localhost';)
GRANT SHOW_ROUTINE ON *.* TO 'myairbnb_backup'@'localhost';

-- Verificação:
-- SHOW GRANTS FOR 'myairbnb_app'@'localhost';
