-- Один раз на кластер, от владельца с CREATEROLE. Параметры подключения описаны в README.
BEGIN;
CREATE ROLE lens_tikhonov_op LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
CREATE ROLE lens_tikhonov_ro LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT;
\ir ../checks/grants.sql
COMMIT;
