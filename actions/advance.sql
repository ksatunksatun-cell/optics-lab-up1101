WITH inspection AS (UPDATE atelier.inspections SET finding=nullif(trim($1::jsonb->>'finding'),''),qc_passed=($1::jsonb->>'qc')::boolean WHERE ticket_id=($1::jsonb->>'id')::int AND EXISTS (SELECT FROM atelier.tickets WHERE ticket_id=inspections.ticket_id AND status='working') RETURNING ticket_id,qc_passed),
 changed AS (UPDATE atelier.tickets SET status='done',released_on=CURRENT_DATE FROM inspection WHERE tickets.ticket_id=inspection.ticket_id AND qc_passed RETURNING tickets.ticket_id)
 SELECT (SELECT to_json(ticket_id) FROM inspection) AS result
