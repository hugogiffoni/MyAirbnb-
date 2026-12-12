@echo off
REM Copia de seguranca da BD MyAirbnb (estrutura + dados + triggers + rotinas + eventos)
REM Restauro: mysql -u root -p < dump\backup_....sql
set DUMP=C:\xampp\mysql\bin\mysqldump.exe
if not exist "%DUMP%" set DUMP=mysqldump
set DEST=%~dp0..\dump
if not exist "%DEST%" mkdir "%DEST%"
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmm"') do set TS=%%i
"%DUMP%" -u myairbnb_backup -p --databases myairbnb --routines --triggers --events --single-transaction --default-character-set=utf8mb4 > "%DEST%\backup_%TS%.sql"
echo Backup criado: %DEST%\backup_%TS%.sql
pause
