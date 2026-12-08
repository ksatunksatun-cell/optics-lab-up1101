SET search_path TO atelier;
-- Q01. Активные заказы, принятые в ноябре. Правая граница исключена.
SELECT ticket_id, intake_on, status FROM tickets
WHERE status IN ('accepted','working')
  AND intake_on >= DATE '2026-11-01' AND intake_on < DATE '2026-12-01'
ORDER BY intake_on, ticket_id;

-- Q02. Поиск по фрагменту модели без учёта регистра.
SELECT gear_id, model, serial FROM gear
WHERE model ILIKE '%луч%' ORDER BY gear_id;

-- Q03. Карточка заказа с владельцем, устройством и исполнителем.
SELECT o.ticket_id, c.display_name AS client, d.model, d.serial, s.display_name AS technician
FROM tickets o JOIN gear d USING (gear_id) JOIN owners c USING (owner_id)
JOIN technicians s USING (technician_id) ORDER BY o.ticket_id;

-- Q04. Количество заказов каждого клиента, включая нулевые значения.
SELECT c.owner_id, c.display_name, count(o.ticket_id) AS tickets_count
FROM owners c LEFT JOIN gear d USING (owner_id) LEFT JOIN tickets o USING (gear_id)
GROUP BY c.owner_id ORDER BY tickets_count DESC, c.owner_id;

-- Q05. Стоимость по зафиксированной цене каждой позиции, в рублях.
SELECT o.ticket_id, coalesce(sum(i.quantity*i.quoted_rate),0) AS total
FROM tickets o LEFT JOIN jobs i USING (ticket_id)
GROUP BY o.ticket_id ORDER BY o.ticket_id;

-- Q06. Мастера, завершившие хотя бы три заказа.
SELECT s.technician_id,s.display_name,count(*) AS finished
FROM technicians s JOIN tickets o USING (technician_id) WHERE o.status='done'
GROUP BY s.technician_id HAVING count(*)>=3 ORDER BY finished DESC,s.technician_id;

-- Q07. Заказы дороже среднего среди заказов с позициями.
WITH totals AS (
    SELECT ticket_id,sum(quantity*quoted_rate) AS total FROM jobs GROUP BY ticket_id
)
SELECT ticket_id,total FROM totals WHERE total>(SELECT avg(total) FROM totals)
ORDER BY total DESC,ticket_id;

-- Q08. Активные заказы с истёкшим сроком на дату запуска.
SELECT ticket_id,status,due_on FROM tickets
WHERE status IN ('accepted','working') AND due_on<CURRENT_DATE
ORDER BY due_on,ticket_id;

-- Q09. Пять востребованных услуг по количеству заказанных единиц. Отмены исключены.
SELECT s.tariff_id,s.title,sum(i.quantity) AS units
FROM tariffs s JOIN jobs i USING (tariff_id) JOIN tickets o USING (ticket_id)
WHERE o.status<>'cancelled' GROUP BY s.tariff_id
ORDER BY units DESC,s.tariff_id LIMIT 5;

-- Q10. Заказы по месяцу приёма: разбивка по статусам и стоимость завершённых.
WITH per_order AS (
    SELECT o.ticket_id,o.status,coalesce(sum(i.quantity*i.quoted_rate),0) AS total
    FROM tickets o LEFT JOIN jobs i USING (ticket_id)
    WHERE o.intake_on>=DATE '2026-11-01' AND o.intake_on<DATE '2026-12-01'
    GROUP BY o.ticket_id
)
SELECT count(*) AS all_tickets, count(*) FILTER (WHERE status='accepted') AS accepted,
       count(*) FILTER (WHERE status='working') AS working,
       count(*) FILTER (WHERE status='done') AS done,
       count(*) FILTER (WHERE status='cancelled') AS cancelled,
       coalesce(sum(total) FILTER (WHERE status='done'),0) AS done_total FROM per_order;
