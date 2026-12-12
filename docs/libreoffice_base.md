# Interface alternativa em LibreOffice Base

O LibreOffice Base liga-se diretamente ao MySQL com o utilizador de consulta (só leitura),
criado em `sql/06_admin.sql`.

1. LibreOffice Base → **Ligar a uma base de dados existente** → **MySQL** → *Ligação direta* (conector nativo).
2. Base de dados: `myairbnb` · Servidor: `localhost` · Porta: `3306`.
3. Utilizador: `myairbnb_consulta` (palavra-passe `Consulta#2026`), marcar *Palavra-passe necessária*.
4. Guardar como `docs/MyAirbnb.odb`.

As tabelas e as vistas (`v_imoveis_disponiveis`, `v_contratos`, `v_obrigacoes`, `v_extrato_inquilino`, ...)
ficam disponíveis para criar formulários e relatórios. Para editar dados no Base, usar o utilizador
`myairbnb_app` em vez de `myairbnb_consulta`; os triggers continuam a validar todas as alterações.
