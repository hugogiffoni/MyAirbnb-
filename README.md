# MyAirbnb — Gestão de Imóveis para Arrendamento

Trabalho Prático de Bases de Dados (LESTI, ISE — Universidade do Algarve), tema 9.2.
Autor: Hugo Giffoni de Abreu dos Santos (n.º 91340). Docente: Prof. Pedro Cardoso.

Base de dados em **MySQL 8** e interface web em **PHP 8 + HTML/CSS/JS**, tal como declarado na proposta.

## Estrutura do repositório

```
sql/        Scripts SQL, a executar por ordem numérica
  01_schema.sql      Criação da BD e das 14 tabelas (PK, FK, UNIQUE, CHECK)
  02_triggers.sql    Triggers: histórico de preços, sobreposição de reservas, limite das imputações
  03_procedures.sql  Procedimentos: criar contrato, renovar contrato, gerar rendas
  04_views.sql       Vistas (imóveis disponíveis, estado das obrigações, extratos, ...)
  05_dados.sql       Povoamento com dados de teste
  06_admin.sql       Utilizadores e permissões MySQL
  06b_admin_mysql8.sql  Permissão SHOW_ROUTINE para backups (só MySQL 8, não MariaDB)
dump/       Dump completo da BD (estrutura + dados + triggers + rotinas)
app/        Aplicação web em PHP
scripts/    Backup (Windows .bat e Linux .sh)
docs/       Relatório da Fase III completo e versão reduzida (docx/pdf), capturas de ecrã,
            imagens/ (diagrama do modelo relacional) e ligação ao LibreOffice Base
```

## Instalação rápida (XAMPP / WAMP / MySQL + PHP)

1. Importar a base de dados (escolher **uma** das opções):
   - `mysql -u root -p < dump/myairbnb_dump.sql`
   - ou correr os scripts `sql/01..06` por ordem (no XAMPP: `C:\xampp\mysql\bin\mysql.exe -u root < sql\01_schema.sql`, etc.).
2. Ajustar as credenciais em `app/config.php` (por omissão usa o utilizador `myairbnb_app` criado em `06_admin.sql`).
3. Servir a pasta `app/`:
   - XAMPP: copiar `app/` para `C:\xampp\htdocs\myairbnb` e abrir `http://localhost/myairbnb`;
   - ou `php -S localhost:8000 -t app` e abrir `http://localhost:8000`.

## Aplicação

| Página | Função |
|---|---|
| `index.php` | Página inicial com os módulos |
| `imoveis.php`, `imovel.php` | Pesquisa com filtros; ficha com preço, comodidades, bloqueios e histórico |
| `reservas.php` | Registo de reservas, estados e conversão em contrato |
| `contratos.php`, `contrato.php` | Filtros; intervenientes, renovações e obrigações |
| `pagamentos.php`, `pagamento.php` | Registo de pagamentos e distribuição pelas obrigações |
| `inquilinos.php`, `inquilino.php` | Inquilinos, proprietários e extrato de conta |
| `estatisticas.php` | Agregações (tipologia, estados, faturação mensal, ocupação) |
| `tabelas.php`, `crud.php` | CRUD genérico das 14 tabelas |

## Backup

`scripts/backup.bat` (Windows) ou `scripts/backup.sh` (Linux) fazem `mysqldump` com triggers e rotinas
para a pasta `dump/`.

## Uso de IA

Foi usada IA generativa (Claude, Anthropic) como apoio à escrita de código SQL/PHP e à redação do relatório,
conforme declarado no relatório. Todo o código foi revisto e testado integralmente pelo autor.
