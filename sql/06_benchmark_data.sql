BEGIN;
SET LOCAL search_path TO atelier;
-- Нагрузка отделена от демонстрационного месяца. Последовательность может иметь пропуски.
WITH added AS (
 INSERT INTO tickets (gear_id,technician_id,intake_on,due_on,status,released_on)
 SELECT 1+((i-1)%30),1+((i*7)%4),day,day+10,state,
        CASE WHEN state='done' THEN day+4 END
 FROM generate_series(1,12000) AS g(i)
 CROSS JOIN LATERAL (SELECT DATE '2022-01-01'+((i*31)%1201) AS day,
      (ARRAY['done','done','cancelled','working','accepted'])[1+i%5] AS state) x
 ORDER BY i RETURNING ticket_id
)
INSERT INTO jobs(ticket_id,tariff_id,quantity,quoted_rate)
SELECT a.ticket_id,s.tariff_id,1+(a.ticket_id%3),s.rate FROM added a
JOIN tariffs s ON s.tariff_id=1+a.ticket_id%10;
INSERT INTO routes(ticket_id,protocol_id)
SELECT ticket_id,1+ticket_id%3 FROM tickets t
WHERE status IN ('accepted','working') AND NOT EXISTS (SELECT FROM routes r WHERE r.ticket_id=t.ticket_id);
COMMIT;
