BEGIN;
-- I01. История ремонтов одного устройства, дополнение к карточке Q03.
CREATE INDEX ix_tickets_device ON atelier.tickets(gear_id);
-- I02. Выборка за узкий интервал приёма (вариант Q01; месячная сводка Q10).
CREATE INDEX ix_tickets_received ON atelier.tickets(intake_on);
-- I03. Список задач сотрудника за период с сортировкой по дате и номеру.
CREATE INDEX ix_tickets_technicians_received ON atelier.tickets(technician_id,intake_on,ticket_id);
COMMIT;
