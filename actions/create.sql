WITH new_order AS (INSERT INTO atelier.tickets(gear_id,technician_id,due_on)
 VALUES (($1::jsonb->>'device')::int,($1::jsonb->>'master')::int,($1::jsonb->>'due')::date) RETURNING ticket_id),
 line AS (INSERT INTO atelier.jobs SELECT ticket_id,($1::jsonb->>'service')::int,($1::jsonb->>'qty')::int,
 (SELECT rate FROM atelier.tariffs WHERE tariff_id=($1::jsonb->>'service')::int) FROM new_order), route AS (INSERT INTO atelier.routes SELECT ticket_id, ($1::jsonb->>'protocol')::int FROM new_order), inspection AS (INSERT INTO atelier.inspections(ticket_id,kit,symptom)
 SELECT ticket_id,$1::jsonb->>'kit',$1::jsonb->>'symptom' FROM new_order) SELECT to_json(ticket_id) AS result FROM new_order
