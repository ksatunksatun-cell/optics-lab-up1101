SELECT coalesce(json_agg(row_to_json(q)), '[]') AS result FROM (
 SELECT o.ticket_id AS id,d.model AS model,c.display_name AS client,s.display_name AS master,o.status,
 coalesce((SELECT sum(quantity*quoted_rate) FROM atelier.jobs i WHERE i.ticket_id=o.ticket_id),0) AS total, x.kit,x.symptom,x.finding,x.qc_passed
 FROM atelier.tickets o JOIN atelier.gear d USING(gear_id) JOIN atelier.owners c USING(owner_id)
 JOIN atelier.technicians s USING(technician_id) LEFT JOIN atelier.inspections x USING(ticket_id)
 WHERE ($1::jsonb->>'search' IS NULL OR concat_ws(' ',o.ticket_id,d.model,c.display_name,d.serial) ILIKE '%'||($1::jsonb->>'search')||'%')
 ORDER BY o.ticket_id DESC LIMIT 60) q
