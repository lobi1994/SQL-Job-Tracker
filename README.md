# SQL Job Application Tracker

**English** | [Deutsch](README.de.md)

A small SQLite database that tracks job applications, with seven analysis queries (including CTEs, window functions and a view). All companies and data are made up.

## Run

```bash
python3 run.py
```

Needs only Python 3 (sqlite3 is built in). The script deletes and rebuilds `tracker.db` from `schema.sql`, `seed.sql` and `views.sql`, then prints the results of `queries.sql`.

## Files

| File | Content |
|---|---|
| `schema.sql` | 5 tables with foreign keys and CHECK constraints |
| `seed.sql` | 10 fictional applications across 4 industries |
| `queries.sql` | Response rate per industry, current status, cost per interview, days to first answer, industry ranking, timeline, pipeline |
| `views.sql` | View `v_current_status` (current status per application) |
| `run.py` | Rebuilds the database and prints the query results |

## Schema

```mermaid
erDiagram
    industries   ||--o{ companies     : "has"
    companies    ||--o{ applications  : "receives"
    applications ||--o{ status_events : "goes through"
    applications ||--o{ interviews    : "leads to"

    industries    { int id PK  text name }
    companies     { int id PK  text name  text city  int industry_id FK }
    applications  { int id PK  int company_id FK  text position  date applied_on  text channel  real cost_eur }
    status_events { int id PK  int application_id FK  text status  date changed_on }
    interviews    { int id PK  int application_id FK  date held_on  text kind }
```

## Example output

```
Built tracker.db

== 1) Response rate per industry: share of applications that got any answer ==
industry    applications  responses  response_rate_pct
----------  ------------  ---------  -----------------
Healthcare  2             2          100.0            
IT          3             3          100.0            
Automotive  2             1          50.0             
Retail      3             1          33.3             

== 2) Current status: latest status event per application ==
id  company                  position                status     changed_on
--  -----------------------  ----------------------  ---------  ----------
1   Nordlicht Software GmbH  Data Analyst            offer      2026-11-02
2   Datenwerk AG             SQL Developer           rejected   2026-10-20
3   Pixelhafen GmbH          BI Analyst              interview  2026-10-16
4   Motorika AG              Data Engineer           rejected   2026-11-05
5   Achsenwerk GmbH          Reporting Specialist    applied    2026-10-10
6   Vitalis Kliniken         Data Analyst            interview  2026-10-28
7   MediQuell GmbH           Database Administrator  rejected   2026-11-01
8   Marktplatz24 GmbH        Web Analyst             withdrawn  2026-10-30
9   Frischkorb AG            Business Analyst        reply      2026-11-03
10  Kaufhaus Lindner         Data Analyst            applied    2026-10-27

== 3) Cost per interview per industry (all application costs / interviews held) ==
industry    total_cost_eur  interviews  cost_per_interview_eur
----------  --------------  ----------  ----------------------
IT          1.35            3           0.45                  
Healthcare  0.95            2           0.47                  
Automotive  4.42            1           4.42                  
Retail      4.86            0                                 

```
