-- Применяется один раз к новой или существующей мастерской.
BEGIN;
SET LOCAL search_path TO atelier;
CREATE TABLE protocols (
    protocol_id integer PRIMARY KEY,
    title text NOT NULL UNIQUE
);
CREATE TABLE criteria (
    criterion_id integer PRIMARY KEY,
    protocol_id integer NOT NULL REFERENCES protocols,
    measure text NOT NULL,
    fixture text NOT NULL,
    unit text NOT NULL,
    low numeric(9,3) NOT NULL,
    high numeric(9,3) NOT NULL CHECK (high >= low),
    UNIQUE (protocol_id, measure)
);
CREATE TABLE routes (
    ticket_id integer PRIMARY KEY REFERENCES tickets ON DELETE CASCADE,
    protocol_id integer NOT NULL REFERENCES protocols
);
CREATE TABLE readings (
    reading_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ticket_id integer NOT NULL REFERENCES routes ON DELETE CASCADE,
    criterion_id integer NOT NULL REFERENCES criteria,
    reading numeric(9,3) NOT NULL CHECK (reading <> 'NaN'::numeric),
    recorded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX readings_history ON readings(ticket_id,criterion_id,reading_id DESC);
INSERT INTO protocols VALUES (1,'Фокусировка'),(2,'Экспозиция'),(3,'Стабилизация');
INSERT INTO criteria VALUES
 (1,1,'Смещение фокуса','Наклонная мишень','мм',-2,2),
 (2,1,'Разброс серии','Штатив и тестовая шкала','мм',0,1.5),
 (3,2,'Ошибка экспозиции','Равномерное световое поле','EV',-0.3,0.3),
 (4,2,'Неравномерность поля','Серая карта','EV',0,0.5),
 (5,3,'Остаточный сдвиг','Вибростенд','пкс',0,2),
 (6,3,'Время стабилизации','Импульсный таймер','с',0,0.8);
-- Открытые исторические квитанции получают доступный стартовый маршрут.
INSERT INTO routes SELECT ticket_id,1 FROM tickets WHERE status IN ('working','accepted');
CREATE VIEW protocol_sheet AS
SELECT r.ticket_id,c.*,v.reading,v.reading_id,v.reading BETWEEN c.low AND c.high AS passed
FROM routes r JOIN criteria c USING(protocol_id)
LEFT JOIN LATERAL (SELECT reading,reading_id FROM readings m
 WHERE m.ticket_id=r.ticket_id AND m.criterion_id=c.criterion_id
 ORDER BY reading_id DESC LIMIT 1) v ON true;
CREATE FUNCTION record_reading() RETURNS trigger LANGUAGE plpgsql SET search_path=atelier,pg_catalog AS $$
BEGIN
 PERFORM 1 FROM tickets WHERE ticket_id=NEW.ticket_id AND status='working' FOR UPDATE;
 IF NOT FOUND OR NOT EXISTS (SELECT FROM protocol_sheet WHERE ticket_id=NEW.ticket_id AND criterion_id=NEW.criterion_id) THEN
   RAISE EXCEPTION 'Проверьте этап и методику испытания';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER validate_reading BEFORE INSERT ON readings FOR EACH ROW EXECUTE FUNCTION record_reading();
CREATE FUNCTION check_release() RETURNS trigger LANGUAGE plpgsql SET search_path=atelier,pg_catalog AS $$
BEGIN
 IF NEW.status='done' AND OLD.status<>'done' AND
    (NOT EXISTS (SELECT FROM protocol_sheet WHERE ticket_id=NEW.ticket_id)
     OR EXISTS (SELECT FROM protocol_sheet WHERE ticket_id=NEW.ticket_id AND passed IS DISTINCT FROM true)) THEN
   RAISE EXCEPTION 'Для выдачи нужны успешные измерения по всем точкам';
 END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER require_protocol BEFORE UPDATE OF status ON tickets FOR EACH ROW EXECUTE FUNCTION check_release();
COMMIT;
