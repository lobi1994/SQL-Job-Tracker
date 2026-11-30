-- 1) Response rate per industry: share of applications that got any answer
SELECT i.name AS industry,
       COUNT(DISTINCT a.id) AS applications,
       COUNT(DISTINCT CASE WHEN s.status <> 'applied' AND s.status <> 'withdrawn'
                           THEN a.id END) AS responses,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN s.status <> 'applied' AND s.status <> 'withdrawn'
                                         THEN a.id END) / COUNT(DISTINCT a.id), 1) AS response_rate_pct
FROM industries i
JOIN companies c     ON c.industry_id = i.id
JOIN applications a  ON a.company_id = c.id
LEFT JOIN status_events s ON s.application_id = a.id
GROUP BY i.name
ORDER BY response_rate_pct DESC, industry;

-- 2) Current status: latest status event per application
SELECT a.id, c.name AS company, a.position, s.status, s.changed_on
FROM applications a
JOIN companies c ON c.id = a.company_id
JOIN status_events s ON s.application_id = a.id
WHERE s.id = (SELECT s2.id FROM status_events s2
              WHERE s2.application_id = a.id
              ORDER BY s2.changed_on DESC, s2.id DESC LIMIT 1)
ORDER BY a.id;

-- 3) Cost per interview per industry (all application costs / interviews held)
SELECT i.name AS industry,
       ROUND(SUM(a.cost_eur), 2) AS total_cost_eur,
       COALESCE(SUM(iv.n), 0) AS interviews,
       CASE WHEN SUM(iv.n) > 0 THEN ROUND(SUM(a.cost_eur) / SUM(iv.n), 2) END AS cost_per_interview_eur
FROM industries i
JOIN companies c    ON c.industry_id = i.id
JOIN applications a ON a.company_id = c.id
LEFT JOIN (SELECT application_id, COUNT(*) AS n FROM interviews GROUP BY application_id) iv
       ON iv.application_id = a.id
GROUP BY i.name
ORDER BY cost_per_interview_eur IS NULL, cost_per_interview_eur;

-- 4) Days until first answer, with industry average and ranking
-- Erklärung: Die CTE first_answer holt pro Bewerbung das früheste Event nach
-- "applied" (Antwort, Interview oder Absage). julianday() rechnet Daten in Tage um.
-- AVG() OVER (PARTITION BY ...) zeigt den Branchenschnitt in jeder Zeile, ohne
-- die Zeilen wie GROUP BY zusammenzufassen. RANK() sortiert nach Schnelligkeit.
WITH first_answer AS (
    SELECT application_id, MIN(changed_on) AS answered_on
    FROM status_events
    WHERE status NOT IN ('applied', 'withdrawn')
    GROUP BY application_id
)
SELECT c.name AS company, i.name AS industry,
       CAST(julianday(f.answered_on) - julianday(a.applied_on) AS INTEGER) AS days_to_answer,
       ROUND(AVG(julianday(f.answered_on) - julianday(a.applied_on))
             OVER (PARTITION BY i.name), 1) AS industry_avg_days,
       RANK() OVER (ORDER BY julianday(f.answered_on) - julianday(a.applied_on)) AS speed_rank
FROM first_answer f
JOIN applications a ON a.id = f.application_id
JOIN companies c    ON c.id = a.company_id
JOIN industries i   ON i.id = c.industry_id
ORDER BY speed_rank, company;

-- 5) Industry ranking by interview rate
-- Erklärung: Die CTE stats zählt pro Branche Bewerbungen und Bewerbungen mit
-- Interview. Danach vergibt RANK() die Plätze, und SUM() OVER () berechnet den
-- Anteil jeder Branche an allen Bewerbungen, ohne zweite Abfrage.
WITH stats AS (
    SELECT i.name AS industry,
           COUNT(*) AS applications,
           SUM(EXISTS (SELECT 1 FROM interviews iv WHERE iv.application_id = a.id)) AS with_interview
    FROM industries i
    JOIN companies c    ON c.industry_id = i.id
    JOIN applications a ON a.company_id = c.id
    GROUP BY i.name
)
SELECT RANK() OVER (ORDER BY 1.0 * with_interview / applications DESC) AS rank,
       industry, applications, with_interview,
       ROUND(100.0 * with_interview / applications, 1) AS interview_rate_pct,
       ROUND(100.0 * applications / SUM(applications) OVER (), 1) AS share_of_all_pct
FROM stats
ORDER BY rank, industry;

-- 6) Timeline: gap to previous application and running cost
-- Erklärung: LAG() holt das Datum der vorherigen Bewerbung, so sieht man die
-- Pausen dazwischen. SUM() OVER (ORDER BY ... ROWS UNBOUNDED PRECEDING) ist eine
-- laufende Summe: Kosten aller Bewerbungen bis einschließlich dieser Zeile.
SELECT applied_on, c.name AS company, a.channel,
       CAST(julianday(applied_on)
            - julianday(LAG(applied_on) OVER (ORDER BY applied_on, a.id)) AS INTEGER) AS days_since_prev,
       a.cost_eur,
       ROUND(SUM(a.cost_eur) OVER (ORDER BY applied_on, a.id
                                   ROWS UNBOUNDED PRECEDING), 2) AS running_cost_eur
FROM applications a
JOIN companies c ON c.id = a.company_id
ORDER BY applied_on, a.id;

-- 7) Pipeline overview from the view v_current_status
-- Erklärung: Nutzt die View aus views.sql wie eine normale Tabelle. Die CASE-Spalte
-- gibt eine feste Reihenfolge für die Status vor, damit der Funnel lesbar ist.
SELECT status, COUNT(*) AS applications,
       GROUP_CONCAT(company, ', ') AS companies
FROM v_current_status
GROUP BY status
ORDER BY CASE status WHEN 'applied' THEN 1 WHEN 'reply' THEN 2 WHEN 'interview' THEN 3
                     WHEN 'offer' THEN 4 WHEN 'rejected' THEN 5 ELSE 6 END;
