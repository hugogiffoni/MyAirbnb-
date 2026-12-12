-- =====================================================================
-- MyAirbnb — 06b_admin_mysql8.sql : só para MySQL 8.0.20+
-- O mysqldump só exporta procedimentos/funções com o privilégio SHOW_ROUTINE.
-- Em MariaDB (XAMPP) este privilégio não existe: não correr este script.
-- =====================================================================
GRANT SHOW_ROUTINE ON *.* TO 'myairbnb_backup'@'localhost';
FLUSH PRIVILEGES;
