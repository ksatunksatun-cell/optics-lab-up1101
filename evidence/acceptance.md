# Критерии приёмки

|Код|Действие|Ожидание|Факт|Результат|Подтверждение|
|---|---|---|---|---|---|
|A01|Модель|11 таблиц и внешние ключи|11 таблиц и внешние ключи|Пройден|[original.txt](original.txt)|
|A02|Создание|CREATE SCHEMA и CREATE TABLE|CREATE SCHEMA и CREATE TABLE|Пройден|[02_schema.txt](02_schema.txt)|
|A03|Внешний ключ|23503|23503|Пройден|[access_constraints.txt](access_constraints.txt)|
|A04|Уникальность, NULL и CHECK|23505, 23502, 23514|23505, 23502, 23514|Пройден|[access_constraints.txt](access_constraints.txt)|
|A05|Объёмы|60 / 120 → 12 060 / 12 120|60 / 120 → 12 060 / 12 120|Пройден|[load.txt](load.txt)|
|A06|Десять выборок|50 ноябрьских квитанций; 145 800 руб. за завершённые|50 ноябрьских квитанций; 145 800 руб. за завершённые|Пройден|[04_queries.txt](04_queries.txt)|
|A07|Согласованное изменение|COMMIT, присвоение даты и каскадное удаление|COMMIT, присвоение даты и каскадное удаление|Пройден|[05_dml_transactions.txt](05_dml_transactions.txt)|
|A08|Откат|done → working → done|done → working → done|Пройден|[05_dml_transactions.txt](05_dml_transactions.txt)|
|A09|Индексирование|Два отбора: совпали все 4 и 7 строк|Два отбора: совпали все 4 и 7 строк|Пройден|[plans_after.txt](plans_after.txt)|
|A10|Оператор|Ввод разрешён, DELETE и DDL отклонены|Ввод разрешён, DELETE и DDL отклонены|Пройден|[access_constraints.txt](access_constraints.txt)|
|A11|Наблюдатель|Чтение разрешено, изменение отклонено|Чтение разрешено, изменение отклонено|Пройден|[access_constraints.txt](access_constraints.txt)|
|A12|Восстановление|Описи двух баз совпали|Описи двух баз совпали|Пройден|[restored.txt](restored.txt)|
|A13|Воспроизведение|Чистая база, исходники и рабочий пример HTTP|Чистая база, исходники и рабочий пример HTTP|Пройден|[frontend.txt](frontend.txt)|

Испытания лабораторного протокола, повторного замера и запрета преждевременной выдачи приведены в frontend.txt.
