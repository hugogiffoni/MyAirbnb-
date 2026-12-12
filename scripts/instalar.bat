@echo off
REM Instala a BD MyAirbnb a partir dos scripts SQL (XAMPP: ajustar MYSQL)
set MYSQL=C:\xampp\mysql\bin\mysql.exe
if not exist "%MYSQL%" set MYSQL=mysql
cd /d "%~dp0..\sql"
set /p PW=Password do root MySQL (Enter se vazia): 
for %%f in (01_schema.sql 02_triggers.sql 03_procedures.sql 04_views.sql 05_dados.sql 06_admin.sql) do (
  echo A executar %%f ...
  "%MYSQL%" -u root --password=%PW% --default-character-set=utf8mb4 < %%f || goto erro
)
echo Base de dados myairbnb instalada.
pause
exit /b 0
:erro
echo Erro ao executar o script.
pause
exit /b 1
