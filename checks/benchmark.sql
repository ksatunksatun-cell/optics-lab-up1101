-- Одинаковые предикаты и ORDER BY для обоих замеров. Полный вывод строк контролирует эквивалентность.
ANALYZE atelier.tickets;
\set b1 'SELECT ticket_id,intake_on,status FROM atelier.tickets WHERE intake_on=DATE ''2023-01-15'' AND status IN (''accepted'',''working'') ORDER BY intake_on,ticket_id'
\set b2 'SELECT ticket_id,intake_on,status FROM atelier.tickets WHERE technician_id=2 AND intake_on BETWEEN DATE ''2023-02-01'' AND DATE ''2023-02-03'' ORDER BY intake_on,ticket_id'
\echo B1 / активные приёмы за день
EXPLAIN (ANALYZE, BUFFERS) :b1;
:b1;
\echo B2 / заказы сотрудника за три дня
EXPLAIN (ANALYZE, BUFFERS) :b2;
:b2;
