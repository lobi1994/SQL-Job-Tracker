-- 10 made-up applications (all names are fictional)
INSERT INTO industries (id, name) VALUES
    (1, 'IT'), (2, 'Automotive'), (3, 'Healthcare'), (4, 'Retail');

INSERT INTO companies (id, name, city, industry_id) VALUES
    (1, 'Nordlicht Software GmbH', 'Hamburg',   1),
    (2, 'Datenwerk AG',            'München',   1),
    (3, 'Pixelhafen GmbH',         'Berlin',    1),
    (4, 'Motorika AG',             'Stuttgart', 2),
    (5, 'Achsenwerk GmbH',         'Ingolstadt',2),
    (6, 'Vitalis Kliniken',        'Köln',      3),
    (7, 'MediQuell GmbH',          'Leipzig',   3),
    (8, 'Marktplatz24 GmbH',       'Düsseldorf',4),
    (9, 'Frischkorb AG',           'Hannover',  4),
    (10,'Kaufhaus Lindner',        'Nürnberg',  4);

INSERT INTO applications (id, company_id, position, applied_on, channel, cost_eur) VALUES
    (1,  1,  'Data Analyst',           '2026-10-01', 'LinkedIn',     0.42),
    (2,  2,  'SQL Developer',          '2026-10-03', 'StepStone',    0.38),
    (3,  3,  'BI Analyst',             '2026-10-06', 'Company site', 0.55),
    (4,  4,  'Data Engineer',          '2026-10-08', 'LinkedIn',     0.47),
    (5,  5,  'Reporting Specialist',   '2026-10-10', 'Indeed',       3.95),
    (6,  6,  'Data Analyst',           '2026-10-13', 'Company site', 0.51),
    (7,  7,  'Database Administrator', '2026-10-15', 'StepStone',    0.44),
    (8,  8,  'Web Analyst',            '2026-10-20', 'LinkedIn',     0.36),
    (9,  9,  'Business Analyst',       '2026-10-22', 'Indeed',       0.40),
    (10, 10, 'Data Analyst',           '2026-10-27', 'Company site', 4.10);

INSERT INTO status_events (application_id, status, changed_on) VALUES
    (1, 'applied',  '2026-10-01'), (1, 'reply',     '2026-10-07'), (1, 'interview', '2026-10-14'), (1, 'offer', '2026-11-02'),
    (2, 'applied',  '2026-10-03'), (2, 'rejected',  '2026-10-20'),
    (3, 'applied',  '2026-10-06'), (3, 'reply',     '2026-10-09'), (3, 'interview', '2026-10-16'),
    (4, 'applied',  '2026-10-08'), (4, 'reply',     '2026-10-15'), (4, 'interview', '2026-10-22'), (4, 'rejected', '2026-11-05'),
    (5, 'applied',  '2026-10-10'),
    (6, 'applied',  '2026-10-13'), (6, 'reply',     '2026-10-21'), (6, 'interview', '2026-10-28'),
    (7, 'applied',  '2026-10-15'), (7, 'rejected',  '2026-11-01'),
    (8, 'applied',  '2026-10-20'), (8, 'withdrawn', '2026-10-30'),
    (9, 'applied',  '2026-10-22'), (9, 'reply',     '2026-11-03'),
    (10,'applied',  '2026-10-27');

INSERT INTO interviews (application_id, held_on, kind) VALUES
    (1, '2026-10-14', 'phone'), (1, '2026-10-24', 'onsite'),
    (3, '2026-10-16', 'video'),
    (4, '2026-10-22', 'video'),
    (6, '2026-10-28', 'phone'), (6, '2026-11-10', 'video');
