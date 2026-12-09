INSERT INTO atelier.readings(ticket_id,criterion_id,reading)
VALUES (($1::jsonb->>'id')::int,($1::jsonb->>'criterion')::int,($1::jsonb->>'value')::numeric)
RETURNING to_json(reading_id) AS result
