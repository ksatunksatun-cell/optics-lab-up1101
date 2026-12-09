"""Проверка из отдельных подключений psql. PGHOST, PGPORT, PGDATABASE и PGUSER задаёт владелец.
Пароли при необходимости задаются в локальном файле паролей PostgreSQL (PGPASSFILE)."""
import os
import subprocess

OWNER = os.environ.get("PGUSER")
OP = "lens_tikhonov_op"
RO = "lens_tikhonov_ro"

def check(user, label, query, expected=None):
    cmd = ["psql", "-X", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose"]
    if user:
        cmd += ["-U", user]
    # Закрытие соединения при ожидаемой ошибке также откатывает транзакцию.
    res = subprocess.run(cmd, input="BEGIN;\nSET LOCAL search_path=atelier;\n"+query+"\nROLLBACK;\n",
                         text=True, capture_output=True)
    print(label, "|", user, "|", expected or "успех")
    print((res.stdout + res.stderr).strip())
    if expected:
        assert res.returncode and expected+":" in res.stderr, label
    else:
        assert res.returncode == 0, label

if __name__ == "__main__":
    check(OWNER,"A03 / несуществующее устройство","INSERT INTO tickets(gear_id,technician_id) VALUES (-1,1);","23503")
    check(OWNER,"A04 / дубликат","INSERT INTO tariffs(title,rate) VALUES ('Диагностика',1);","23505")
    check(OWNER,"A04 / NULL","INSERT INTO technicians(display_name) VALUES (NULL);","23502")
    check(OWNER,"A04 / количество","UPDATE jobs SET quantity=0 WHERE ticket_id=1;","23514")
    check(OWNER,"A04 / завершение без даты","UPDATE tickets SET status='done',released_on=NULL WHERE ticket_id=(SELECT min(ticket_id) FROM tickets WHERE status='done');","23514")
    check(OWNER,"A04 / срок до приёма","UPDATE tickets SET due_on=intake_on-1 WHERE ticket_id=1;","23514")
    check(OWNER,"A07 / ошибочная вторая позиция",
          "INSERT INTO tickets(gear_id,technician_id) VALUES (1,1) RETURNING ticket_id AS k \\gset\n"
          "INSERT INTO jobs VALUES (:k,1,1,100),(:k,2,0,100);","23514")
    read = "SELECT current_user,(SELECT count(*) FROM tickets) AS tickets, (SELECT count(*) FROM jobs) AS items;"
    check(OP,"A10 / чтение и ввод",read+"""
        INSERT INTO tickets(gear_id,technician_id) VALUES(1,1) RETURNING ticket_id AS k \\gset
        INSERT INTO jobs VALUES (:k,1,1,500);
        UPDATE jobs SET quantity=2 WHERE ticket_id=:k RETURNING quantity;
        UPDATE tickets SET status='working' WHERE ticket_id=:k RETURNING status;""")
    check(RO,"A11 / чтение",read)
    for role in [OP,RO]:
        for label,sql in [
            ("DELETE","DELETE FROM tickets WHERE false;"),
            ("справочник","UPDATE tariffs SET rate=rate WHERE false;"),
            ("DDL","CREATE TABLE atelier.test_denied(x int);"),
            ("DDL public","CREATE TABLE public.test_denied(x int);"),
            ("TEMP","CREATE TEMP TABLE test_denied(x int);"),
            ("роль","CREATE ROLE lens_tikhonov_denied_probe;")]:
            check(role,label,sql,"42501")
        check(role,"атрибуты роли и членство","""SELECT rolname,rolsuper,rolcreatedb,rolcreaterole,rolinherit,
        EXISTS(SELECT FROM pg_auth_members WHERE member=r.oid) AS has_membership
        FROM pg_roles r WHERE rolname=current_user;""")
    for sql in ["INSERT INTO tickets(gear_id,technician_id) VALUES (1,1);",
                "UPDATE tickets SET status='working' WHERE false;",
                "INSERT INTO jobs VALUES (1,1,1,500);"]:
        check(RO,"A11 / запись запрещена",sql,"42501")
