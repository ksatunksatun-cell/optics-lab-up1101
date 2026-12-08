-- Детерминированный демонстрационный набор в новой базе; имена вымышлены.
BEGIN;
SET LOCAL search_path TO atelier;
INSERT INTO owners (display_name,email)
SELECT (ARRAY['Ирина','Вера','Анна','Мария'])[1+(i-1)%4] || ' ' ||
       (ARRAY['Лунова','Ветрова','Речная','Полянская','Лесова'])[1+((i-1)/4)%5],
       'client'||i||'@example.invalid'
FROM generate_series(1,24) AS g(i) ORDER BY i;
INSERT INTO gear (owner_id,model,serial)
SELECT 1+(i-1)%23, (ARRAY['Камера Север','Объектив Луч','Вспышка Вега','Камера Мир'])[1+(i-1)%4],
       'TEST-'||lpad(i::text,4,'0')
FROM generate_series(1,38) AS g(i) ORDER BY i;
INSERT INTO technicians (display_name) VALUES ('Лев Мирный'),('Нина Ветрова'),('Олег Речной'),('Вера Росина'),('Иван Лунный');
INSERT INTO tariffs (title,rate) VALUES
('Диагностика',500),('Юстировка фокуса',1450),('Замена байонета',1800),
('Чистка матрицы',900),('Замена затвора',3600),('Замена шлейфа',1000),
('Ремонт диафрагмы',2100),('Калибровка экспозиции',750),('Ремонт стабилизатора',1250),
('Проверка синхронизации',650);
INSERT INTO tickets (gear_id,technician_id,intake_on,due_on,status,released_on)
SELECT 1+(i-1)%38, 1+(i-1)%4, day, CASE WHEN i%7<>0 THEN day+5 END, state,
       CASE WHEN state='done' THEN day+2 END
FROM generate_series(1,60) AS g(i)
CROSS JOIN LATERAL (SELECT date '2026-11-01'+((i-1)*7%36) AS day,
  (ARRAY['accepted','working','done','done','cancelled'])[1+(i-1)%5] AS state) x
ORDER BY i;
-- Принятый заказ № 46 оставим без услуг: итог должен быть нулевым.
-- Две услуги для 49 заказов и ещё по одной для первых двух.
INSERT INTO jobs (ticket_id,tariff_id,quantity,quoted_rate)
SELECT o.ticket_id,s.tariff_id,1+(o.ticket_id+k)%3,
       CASE WHEN o.ticket_id%5=0 THEN s.rate-50 ELSE s.rate END
FROM tickets o CROSS JOIN generate_series(0,2) AS n(k)
JOIN tariffs s ON true
WHERE o.ticket_id<>46 AND (k<2 OR o.ticket_id<=2)
  AND s.tariff_id=1+(o.ticket_id+k)%10;
INSERT INTO inspections(ticket_id,kit,symptom,finding,qc_passed)
SELECT ticket_id,'Корпус и крышка',
       (ARRAY['Промах фокуса','Полоса на кадре','Заедание затвора'])[1+ticket_id%3],
       CASE WHEN status='done' THEN 'Контрольный кадр в допуске' END,status='done'
FROM tickets;
COMMIT;
