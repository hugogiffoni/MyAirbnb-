#!/usr/bin/env bash
# Instala a BD MyAirbnb a partir dos scripts SQL (pede a password do root)
set -e
cd "$(dirname "$0")/../sql"
read -s -p "Password do root MySQL: " PW; echo
for f in 01_schema.sql 02_triggers.sql 03_procedures.sql 04_views.sql 05_dados.sql 06_admin.sql; do
  echo "A executar $f ..."
  mysql -u root -p"$PW" < "$f"
done
echo "Base de dados myairbnb instalada."
