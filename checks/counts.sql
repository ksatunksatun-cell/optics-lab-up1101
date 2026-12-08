SELECT 'owners' AS object,count(*) FROM atelier.owners
UNION ALL SELECT 'gear',count(*) FROM atelier.gear
UNION ALL SELECT 'technicians',count(*) FROM atelier.technicians
UNION ALL SELECT 'tariffs',count(*) FROM atelier.tariffs
UNION ALL SELECT 'tickets',count(*) FROM atelier.tickets
UNION ALL SELECT 'jobs',count(*) FROM atelier.jobs;
SELECT status,count(*) FROM atelier.tickets GROUP BY status ORDER BY status;
SELECT technician_id FROM atelier.technicians s WHERE NOT EXISTS (SELECT FROM atelier.tickets o WHERE o.technician_id=s.technician_id);
SELECT c.owner_id FROM atelier.owners c WHERE NOT EXISTS (
SELECT FROM atelier.gear d JOIN atelier.tickets o USING(gear_id) WHERE d.owner_id=c.owner_id);
