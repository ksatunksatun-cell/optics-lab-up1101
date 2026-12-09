-- Только демонстрационный набор, сразу после 09 на свежей базе.
INSERT INTO atelier.readings(ticket_id,criterion_id,reading)
SELECT ticket_id,1,CASE WHEN ticket_id%2=0 THEN 2.4 ELSE 0.6 END
FROM atelier.tickets WHERE status='working' AND ticket_id<=60;
