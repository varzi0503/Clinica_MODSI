# Scripts SQL

| Ficheiro | Conteúdo | Como é gerado |
|---|---|---|
| `01_criar_tabelas.sql` | Estrutura: tabelas, chaves, restrições e vistas | `mysqldump --no-data` da base de dados criada com `php artisan migrate:fresh --seed` |
| `02_dados_teste.sql` | Dados de demonstração (os dos seeders) | `mysqldump --no-create-info --complete-insert` da mesma base de dados |
| `03_operacoes.sql` | Catálogo das queries que a aplicação executa, ligadas aos casos de uso | Escrito à mão a partir do código (cada query indica a classe de onde vem) |

A fonte de verdade do esquema são as migrations em `database/migrations`; estes scripts são uma
fotografia para consulta e para importar no phpMyAdmin. O catálogo corresponde à secção 4.6 do
relatório.
