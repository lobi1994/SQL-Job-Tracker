-- Job application tracker: 5 tables
PRAGMA foreign_keys = ON;

CREATE TABLE industries (
    id   INTEGER PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE companies (
    id          INTEGER PRIMARY KEY,
    name        TEXT NOT NULL,
    city        TEXT,
    industry_id INTEGER NOT NULL REFERENCES industries(id)
);

CREATE TABLE applications (
    id         INTEGER PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES companies(id),
    position   TEXT NOT NULL,
    applied_on DATE NOT NULL,
    channel    TEXT NOT NULL,              -- e.g. LinkedIn, StepStone, company site
    cost_eur   REAL NOT NULL DEFAULT 0     -- AI tokens, postage, travel ...
);

CREATE TABLE status_events (
    id             INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(id),
    status         TEXT NOT NULL CHECK (status IN
                   ('applied', 'reply', 'interview', 'offer', 'rejected', 'withdrawn')),
    changed_on     DATE NOT NULL
);

CREATE TABLE interviews (
    id             INTEGER PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES applications(id),
    held_on        DATE NOT NULL,
    kind           TEXT NOT NULL CHECK (kind IN ('phone', 'video', 'onsite'))
);
