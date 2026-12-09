-- Выполняется в psql одним сеансом; \gset сохраняет фактически выданный ключ.
SET search_path TO atelier;
-- D01. Заказ и две позиции фиксируются вместе.
BEGIN;
INSERT INTO tickets (gear_id,technician_id) VALUES (1,1) RETURNING ticket_id AS demo_id
\gset
INSERT INTO jobs(ticket_id,tariff_id,quantity,quoted_rate)
SELECT :demo_id,tariff_id,1,rate FROM tariffs WHERE tariff_id IN (1,2);
COMMIT;
SELECT ticket_id,status,count(tariff_id) AS positions FROM tickets JOIN jobs USING(ticket_id)
WHERE ticket_id=:demo_id GROUP BY tickets.ticket_id,ticket_id,status;
INSERT INTO routes(ticket_id,protocol_id) VALUES (:demo_id,1);
UPDATE tickets SET status='working' WHERE ticket_id=:demo_id;
INSERT INTO readings(ticket_id,criterion_id,reading)
SELECT :demo_id,criterion_id,(low+high)/2 FROM criteria WHERE protocol_id=1;
-- D02. Обе связанные величины меняются одновременно.
UPDATE tickets SET status='done',released_on=CURRENT_DATE WHERE ticket_id=:demo_id
RETURNING ticket_id,status,released_on;
-- D04. Проверяем состояние до, внутри и после отмены операции.
SELECT 'before' AS phase,status FROM tickets WHERE ticket_id=:demo_id;
BEGIN;
UPDATE tickets SET status='working',released_on=NULL WHERE ticket_id=:demo_id RETURNING 'inside' AS phase,status;
ROLLBACK;
SELECT 'after' AS phase,status,released_on FROM tickets WHERE ticket_id=:demo_id;
-- D03. Каскадное удаление затрагивает позиции только тестового заказа.
DELETE FROM tickets WHERE ticket_id=:demo_id RETURNING ticket_id;
SELECT (SELECT count(*) FROM tickets WHERE ticket_id=:demo_id) AS test_tickets_left,
       (SELECT count(*) FROM jobs WHERE ticket_id=:demo_id) AS test_items_left;
