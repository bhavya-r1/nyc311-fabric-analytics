--Agency Backlog Analysis
SELECT
    a.agency_name,
    COUNT(DISTINCT f.unique_key) AS total_requests,
    COUNT(DISTINCT CASE
        WHEN f.status <> 'Closed' THEN f.unique_key
    END) AS open_requests,
    CAST(
        100.0 * COUNT(DISTINCT CASE
            WHEN f.status <> 'Closed' THEN f.unique_key
        END) / COUNT(DISTINCT f.unique_key)
        AS DECIMAL(10,2)
    ) AS open_backlog_pct
FROM dbo.gold_fact_requests f
JOIN dbo.gold_dim_agency a
    ON f.agency_key = a.agency_key
GROUP BY a.agency_name
ORDER BY open_backlog_pct DESC;

--Borough Backlog Analysis
SELECT
    b.borough,
    COUNT(DISTINCT f.unique_key) AS total_requests,
    COUNT(DISTINCT CASE
        WHEN f.status <> 'Closed' THEN f.unique_key
    END) AS open_requests,
    CAST(
        100.0 * COUNT(DISTINCT CASE
            WHEN f.status <> 'Closed' THEN f.unique_key
        END) / COUNT(DISTINCT f.unique_key)
        AS DECIMAL(10,2)
    ) AS open_backlog_pct
FROM dbo.gold_fact_requests f
JOIN dbo.gold_dim_borough b
    ON f.borough_key = b.borough_key
GROUP BY b.borough
ORDER BY open_backlog_pct DESC;

--Missing Closure Dates by Status
SELECT
    status,
    COUNT(DISTINCT unique_key) AS total_requests,
    COUNT(DISTINCT CASE
        WHEN closed_date IS NULL THEN unique_key
    END) AS missing_closed_date
FROM dbo.gold_fact_requests
GROUP BY status
ORDER BY total_requests DESC;