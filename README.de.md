# SQL-Bewerbungs-Tracker

[English](README.md) | **Deutsch**

Eine kleine SQLite-Datenbank, die Bewerbungen erfasst, mit sieben Auswertungsabfragen (inklusive CTEs, Window Functions und einer View). Alle Firmen und Daten sind erfunden.

## Starten

```bash
python3 run.py
```

Braucht nur Python 3 (sqlite3 ist eingebaut). Das Skript löscht `tracker.db`, baut sie aus `schema.sql`, `seed.sql` und `views.sql` neu und gibt die Ergebnisse aus `queries.sql` aus.

## Dateien

| Datei | Inhalt |
|---|---|
| `schema.sql` | 5 Tabellen mit Fremdschlüsseln und CHECK-Regeln |
| `seed.sql` | 10 erfundene Bewerbungen in 4 Branchen |
| `queries.sql` | Rücklaufquote pro Branche, aktueller Status, Kosten pro Interview, Tage bis zur ersten Antwort, Branchen-Ranking, Zeitachse, Pipeline |
| `views.sql` | View `v_current_status` (aktueller Status je Bewerbung) |
| `run.py` | Baut die Datenbank neu und gibt die Ergebnisse aus |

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

## Beispielausgabe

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
