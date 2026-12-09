# Словарь полей схемы atelier
Обязательность обозначена NOT NULL или PK; отсутствие DEFAULT означает ввод значения пользователем.

## owners — Владельцы фототехники

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| owner_id | integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY |
| display_name | text NOT NULL CHECK (btrim(display_name) <> '') |
| email | text NOT NULL UNIQUE CHECK (email = lower(email) AND position('@' IN email) > 1) |

## gear — Серийные экземпляры аппаратуры

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| gear_id | integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY |
| owner_id | integer NOT NULL REFERENCES owners ON UPDATE RESTRICT ON DELETE RESTRICT |
| model | text NOT NULL CHECK (btrim(model) <> '') |
| serial | text NOT NULL UNIQUE CHECK (btrim(serial) <> '') |

## technicians — Мастера лаборатории

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| technician_id | integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY |
| display_name | text NOT NULL CHECK (btrim(display_name) <> '') |

## tariffs — Каталог ремонтных операций

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| tariff_id | integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY |
| title | text NOT NULL UNIQUE CHECK (btrim(title) <> '') |
| rate | numeric(10,2) NOT NULL CHECK (rate >= 0) |

## tickets — Приёмные квитанции

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| ticket_id | integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY |
| gear_id | integer NOT NULL REFERENCES gear ON UPDATE RESTRICT ON DELETE RESTRICT |
| technician_id | integer NOT NULL REFERENCES technicians ON UPDATE RESTRICT ON DELETE RESTRICT |
| intake_on | date NOT NULL DEFAULT CURRENT_DATE |
| due_on | date CHECK (due_on >= intake_on) |
| status | text NOT NULL DEFAULT 'accepted' |
| Условие строки | CHECK (status IN ('accepted','working','done','cancelled')) |
| released_on | date CHECK (released_on >= intake_on) |
| Условие строки | CHECK ((status = 'done') = (released_on IS NOT NULL)) |

## inspections — Комплектация, диагностика и контроль

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| ticket_id | integer PRIMARY KEY REFERENCES tickets ON DELETE CASCADE |
| kit | text NOT NULL CHECK (btrim(kit) <> '') |
| symptom | text NOT NULL CHECK (btrim(symptom) <> '') |
| finding | text |
| qc_passed | boolean NOT NULL DEFAULT false |
| Условие строки | CHECK (NOT qc_passed OR nullif(btrim(finding),'') IS NOT NULL) |

## jobs — Позиции сметы

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| ticket_id | integer NOT NULL REFERENCES tickets ON UPDATE RESTRICT ON DELETE CASCADE |
| tariff_id | integer NOT NULL REFERENCES tariffs ON UPDATE RESTRICT ON DELETE RESTRICT |
| quantity | integer NOT NULL DEFAULT 1 CHECK (quantity > 0) |
| quoted_rate | numeric(10,2) NOT NULL CHECK (quoted_rate >= 0) |
| Условие строки | PRIMARY KEY (ticket_id, tariff_id) |

## protocols — Методики испытаний

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| protocol_id | integer PRIMARY KEY |
| title | text NOT NULL UNIQUE |

## criteria — Контрольные точки, стенды, единицы и допуски

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| criterion_id | integer PRIMARY KEY |
| protocol_id | integer NOT NULL REFERENCES protocols |
| measure | text NOT NULL |
| fixture | text NOT NULL |
| unit | text NOT NULL |
| low | numeric(9,3) NOT NULL |
| high | numeric(9,3) NOT NULL CHECK (high >= low) |
| Условие строки | UNIQUE (protocol_id, measure) |

## routes — Назначенная методика квитанции

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| ticket_id | integer PRIMARY KEY REFERENCES tickets ON DELETE CASCADE |
| protocol_id | integer NOT NULL REFERENCES protocols |

## readings — История повторных измерений

| Поле | Тип, обязательность, ключи, значения по умолчанию и ограничения |
|---|---|
| reading_id | bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY |
| ticket_id | integer NOT NULL REFERENCES routes ON DELETE CASCADE |
| criterion_id | integer NOT NULL REFERENCES criteria |
| reading | numeric(9,3) NOT NULL CHECK (reading <> 'NaN'::numeric) |
| recorded_at | timestamptz NOT NULL DEFAULT clock_timestamp() |
