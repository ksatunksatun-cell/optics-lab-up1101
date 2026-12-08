BEGIN;
CREATE SCHEMA atelier;
SET LOCAL search_path TO atelier;
CREATE TABLE owners (
    owner_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    display_name text NOT NULL CHECK (btrim(display_name) <> ''),
    email text NOT NULL UNIQUE CHECK (email = lower(email) AND position('@' IN email) > 1)
);
CREATE TABLE gear (
    gear_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    owner_id integer NOT NULL REFERENCES owners ON UPDATE RESTRICT ON DELETE RESTRICT,
    model text NOT NULL CHECK (btrim(model) <> ''),
    serial text NOT NULL UNIQUE CHECK (btrim(serial) <> '')
);
CREATE TABLE technicians (
    technician_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    display_name text NOT NULL CHECK (btrim(display_name) <> '')
);
CREATE TABLE tariffs (
    tariff_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL UNIQUE CHECK (btrim(title) <> ''),
    rate numeric(10,2) NOT NULL CHECK (rate >= 0)
);
CREATE TABLE tickets (
    ticket_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gear_id integer NOT NULL REFERENCES gear ON UPDATE RESTRICT ON DELETE RESTRICT,
    technician_id integer NOT NULL REFERENCES technicians ON UPDATE RESTRICT ON DELETE RESTRICT,
    intake_on date NOT NULL DEFAULT CURRENT_DATE,
    due_on date CHECK (due_on >= intake_on),
    status text NOT NULL DEFAULT 'accepted'
        CHECK (status IN ('accepted','working','done','cancelled')),
    released_on date CHECK (released_on >= intake_on),
    CHECK ((status = 'done') = (released_on IS NOT NULL))
);
CREATE TABLE inspections (
    ticket_id integer PRIMARY KEY REFERENCES tickets ON DELETE CASCADE,
    kit text NOT NULL CHECK (btrim(kit) <> ''),
    symptom text NOT NULL CHECK (btrim(symptom) <> ''),
    finding text,
    qc_passed boolean NOT NULL DEFAULT false,
    CHECK (NOT qc_passed OR nullif(btrim(finding),'') IS NOT NULL)
);
CREATE TABLE jobs (
    ticket_id integer NOT NULL REFERENCES tickets ON UPDATE RESTRICT ON DELETE CASCADE,
    tariff_id integer NOT NULL REFERENCES tariffs ON UPDATE RESTRICT ON DELETE RESTRICT,
    quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
    quoted_rate numeric(10,2) NOT NULL CHECK (quoted_rate >= 0),
    PRIMARY KEY (ticket_id, tariff_id)
);
COMMIT;
