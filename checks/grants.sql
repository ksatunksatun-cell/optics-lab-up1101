-- Общий фрагмент для исходной и восстановленной БД, включая database-level ACL.
SELECT current_database() AS db_name \gset
REVOKE ALL ON DATABASE :"db_name" FROM PUBLIC;
REVOKE ALL ON SCHEMA public,atelier FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA atelier FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA atelier FROM PUBLIC;
GRANT CONNECT ON DATABASE :"db_name" TO lens_tikhonov_op,lens_tikhonov_ro;
GRANT USAGE ON SCHEMA atelier TO lens_tikhonov_op,lens_tikhonov_ro;
GRANT SELECT ON ALL TABLES IN SCHEMA atelier TO lens_tikhonov_op,lens_tikhonov_ro;
GRANT INSERT,UPDATE ON atelier.tickets,atelier.jobs TO lens_tikhonov_op;
GRANT USAGE ON SEQUENCE atelier.tickets_ticket_id_seq TO lens_tikhonov_op;

GRANT INSERT,UPDATE ON atelier.inspections TO lens_tikhonov_op;
\ir lab_grants.sql
