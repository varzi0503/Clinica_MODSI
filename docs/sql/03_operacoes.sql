-- =====================================================================
-- Clínica MODSI — catálogo das queries SQL usadas pela aplicação
-- (enunciado 2.d; Capítulo 4.6 do relatório)
--
-- São as instruções que a aplicação executa, geradas pelo construtor de
-- queries do Laravel a partir do código indicado em cada uma. Os valores
-- vêm sempre como parâmetros (?) — nunca concatenados na instrução.
-- Sintaxe MySQL 8.0 / MariaDB 10.11.
-- Os números dos casos de uso (UC) são os do relatório.
-- =====================================================================


-- Q01 · UC05 Consultar disponibilidade — vagas de um profissional
-- Código: App\Services\Disponibilidade::vagas()
-- O horário semanal e as vagas já ocupadas são lidos em duas queries; as
-- vagas de 30 minutos são geradas na aplicação a partir do horário e as
-- ocupadas são retiradas.
SELECT *
FROM horarios
WHERE profissional_id = ?;

SELECT inicio
FROM consultas
WHERE profissional_id = ?
  AND inicio BETWEEN ? AND ?
  AND vaga_ocupada IS NOT NULL;


-- Q02 · UC06/UC07 Pedir consulta — registar o pedido
-- Código: App\Models\Consulta::registarPedido()
-- A consulta e o primeiro registo do histórico são escritos na mesma
-- transação. Se a vaga tiver sido ocupada entretanto, o INSERT falha na
-- restrição UNIQUE (consultas_vaga_profissional_unique) e nada é gravado.
START TRANSACTION;

INSERT INTO consultas
    (paciente_id, profissional_id, especialidade_id, inicio, motivo_consulta,
     estado, data_pedido, data_estado)
VALUES (?, ?, ?, ?, ?, 'pedida', ?, ?);

INSERT INTO historico_estados (consulta_id, user_id, estado, data_hora, motivo)
VALUES (?, ?, 'pedida', ?, NULL);

COMMIT;


-- Q03 · UC16 Confirmar ou rejeitar pedido — mudar o estado de uma consulta
-- Código: App\Models\Consulta::mudarEstado() (o mesmo padrão serve para
-- rejeitar, cancelar, registar realizada/faltou e reagendar)
-- O SELECT ... FOR UPDATE tranca a linha: se duas pessoas mudarem a mesma
-- consulta ao mesmo tempo, a segunda espera e lê o estado já alterado.
START TRANSACTION;

SELECT estado
FROM consultas
WHERE id = ?
LIMIT 1
FOR UPDATE;

UPDATE consultas
SET estado = 'confirmada', data_estado = ?
WHERE id = ?;

INSERT INTO historico_estados (consulta_id, user_id, estado, data_hora, motivo)
VALUES (?, ?, 'confirmada', ?, ?);

COMMIT;


-- Q04 · UC16 Pedidos pendentes da receção (por ordem de chegada, paginados)
-- Código: App\Http\Controllers\Rececao\PedidoConsultaController::index()
SELECT *
FROM consultas
WHERE estado = 'pedida'
ORDER BY data_pedido, id
LIMIT 20 OFFSET ?;


-- Q05 · UC11 Consultar agenda (profissional) — consultas da semana
-- Código: App\Http\Controllers\Profissional\AgendaController
SELECT *
FROM consultas
WHERE profissional_id = ?
  AND inicio BETWEEN ? AND ?
  AND estado IN ('pedida', 'confirmada', 'realizada', 'faltou')
ORDER BY inicio;


-- Q06 · UC21 Consultar agenda geral (receção) — sobre a vista
-- Código: App\Http\Controllers\Rececao\AgendaGeralController
-- O filtro por profissional só é acrescentado quando escolhido.
SELECT *
FROM v_consultas_detalhe
WHERE inicio BETWEEN ? AND ?
  AND vaga_ocupada IS NOT NULL
  AND profissional_id = ?
ORDER BY profissional_nome, profissional_id, inicio;


-- Q07 · UC09 Consultar as minhas consultas (paciente) — passadas
-- Código: App\Http\Controllers\Paciente\ConsultaController
-- As próximas usam inicio >= ? e ORDER BY inicio ASC.
SELECT *
FROM consultas
WHERE paciente_id = ?
  AND inicio < ?
ORDER BY inicio DESC
LIMIT 20 OFFSET ?;


-- Q08 · Lista de espera — promover o primeiro pedido quando a vaga se liberta
-- Código: App\Services\Marcacoes::promoverListaEspera()
-- Corre dentro da transação que libertou a vaga (cancelar, rejeitar ou
-- reagendar). Cada promoção é tentada num SAVEPOINT: se o paciente já
-- tiver outra consulta a essa hora, a restrição UNIQUE recusa-a, volta-se
-- ao SAVEPOINT e tenta-se o pedido seguinte.
SELECT *
FROM consultas
WHERE estado = 'em_espera'
  AND profissional_id = ?
  AND inicio = ?
ORDER BY data_pedido, id
FOR UPDATE;

SAVEPOINT trans2;
-- (mudança de estado em_espera -> pedida, como em Q03)
RELEASE SAVEPOINT trans2;      -- ou ROLLBACK TO SAVEPOINT trans2 se falhar


-- Q09 · Lista de espera — cancelar pedidos de vagas que já passaram
-- Código: App\Services\Marcacoes::expirarEspera()
-- (comando php artisan consultas:expirar-espera). Cada pedido encontrado é
-- cancelado com o motivo «Vaga expirada», como em Q03.
SELECT *
FROM consultas
WHERE estado = 'em_espera'
  AND inicio < ?;


-- Q10 · UC20 Gerir pacientes — pesquisa por nome ou n.º de utente
-- Código: App\Http\Controllers\Rececao\PacienteController::pesquisar()
-- O texto pesquisado vai como parâmetro: '%texto%'.
SELECT *
FROM pacientes
WHERE (nome LIKE ? OR num_utente LIKE ?)
ORDER BY nome, id
LIMIT 20 OFFSET ?;


-- Q11 · UC26 Consultar estatísticas — totais por estado, profissional e especialidade
-- Código: App\Services\Estatisticas
-- Sem período, lêem-se diretamente as vistas de estatísticas.
SELECT estado, total FROM v_estatisticas_estado;
SELECT * FROM v_estatisticas_profissional ORDER BY profissional_nome;
SELECT * FROM v_estatisticas_especialidade ORDER BY especialidade_nome;

-- Com período, agrupa-se a vista de detalhe pela data da consulta.
SELECT estado, COUNT(*) AS total
FROM v_consultas_detalhe
WHERE inicio >= ? AND inicio < ?
GROUP BY estado;
