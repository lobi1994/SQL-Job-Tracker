-- View: aktueller Status je Bewerbung
-- Erklärung: ROW_NUMBER() nummeriert die Status-Events jeder Bewerbung,
-- neuestes zuerst. rn = 1 ist damit der aktuelle Status. Die View speichert
-- keine Daten, sondern nur die Abfrage; andere Abfragen nutzen sie wie eine Tabelle.
CREATE VIEW v_current_status AS
WITH ranked AS (
    SELECT s.application_id, s.status, s.changed_on,
           ROW_NUMBER() OVER (PARTITION BY s.application_id
                              ORDER BY s.changed_on DESC, s.id DESC) AS rn
    FROM status_events s
)
SELECT a.id AS application_id, c.name AS company, i.name AS industry,
       a.position, r.status, r.changed_on
FROM ranked r
JOIN applications a ON a.id = r.application_id
JOIN companies c    ON c.id = a.company_id
JOIN industries i   ON i.id = c.industry_id
WHERE r.rn = 1;
