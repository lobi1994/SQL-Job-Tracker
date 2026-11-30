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
