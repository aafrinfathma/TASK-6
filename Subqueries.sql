-- Practice Questions With Subquery in SELECT
-- 1. Show each startup’s total funding and also display the average funding across all startups in a separate column.

SELECT s.name AS startup_name, 
SUM(fr.raised_amount_usd) AS total_funding_per_startup, 
(SELECT AVG(fr.raised_amount_usd) FROM funding_rounds fr) AS average_overall_funding
FROM startups s
JOIN funding_rounds fr
ON s.startup_id=fr.startup_id
GROUP BY s.name;

-- Practice Questions With Subquery in WHERE
-- 2.Find the startups whose total funding is greater than the average total funding of all startups.

SELECT s.name AS startup_name, 
SUM(fr.raised_amount_usd) AS total_funding_per_startup
FROM startups s
JOIN funding_rounds fr
ON s.startup_id=fr.startup_id
GROUP BY s.name
HAVING SUM(fr.raised_amount_usd) > (SELECT AVG(fr.raised_amount_usd) FROM funding_rounds fr);

-- Another method
SELECT s.name, SUM(fr.raised_amount_usd) AS total_funding
FROM startups s
JOIN funding_rounds fr 
  ON s.startup_id = fr.startup_id
GROUP BY s.name
HAVING SUM(fr.raised_amount_usd) >
       (SELECT AVG(total_funding)
        FROM (
            SELECT SUM(raised_amount_usd) AS total_funding
            FROM funding_rounds
            GROUP BY startup_id
        ) t);

-- 3. Subquery in FROM
-- Question: List each startup’s largest single funding round and display startup names.
SELECT s.name,t.max_funding
FROM startups s
JOIN
(SELECT fr.startup_id,MAX(fr.raised_amount_usd) AS max_funding
FROM funding_rounds fr 
GROUP BY startup_id) t
ON s.startup_id = t.startup_id;

-- Subquery with IN
-- Question: List investors who invested in startups headquartered in Bangalore.

SELECT i.name 
FROM investors i
WHERE i.investor_id IN (SELECT fr.lead_investor_id FROM funding_rounds fr WHERE fr.startup_id IN 
(SELECT s.startup_id FROM startups s
WHERE s.headquarters_location_id IN 
(SELECT l.location_id FROM locations l WHERE l.city="Bengaluru")));

-- 5. Subquery with EXISTS
-- Question: Find startups that have raised at least one round above $100M.

SELECT s.name 
FROM startups s 
WHERE EXISTS 
	(SELECT 1
    FROM funding_rounds fr
    WHERE s.startup_id = fr.startup_id
    AND fr.raised_amount_usd >100000000);

-- Correlated Subquery (Nested in WHERE)
-- Find startups whose latest funding round (by date) was greater than the average raise of that round type.

SELECT s.name, fr.raised_amount_usd, fr.round_type
FROM startups s
JOIN funding_rounds fr ON s.startup_id = fr.startup_id
WHERE fr.announced_date = (
    SELECT MAX(fr2.announced_date)
    FROM funding_rounds fr2
    WHERE fr2.startup_id = s.startup_id
)
AND fr.raised_amount_usd >
    (SELECT AVG(fr3.raised_amount_usd)
     FROM funding_rounds fr3
     WHERE fr3.round_type = fr.round_type);
     
-- Combining Multiple Subquery Types
-- Question: Find the top 3 startups (by total funding) that also:
-- Have at least one round above $50M, and
-- Belong to an industry with fewer than 10 startups.

SELECT s.name AS startup_name, SUM(fr.raised_amount_usd) AS total_funding
FROM startups s
JOIN funding_rounds fr ON s.startup_id = fr.startup_id
WHERE s.industry_id IN (
    SELECT industry_id
    FROM startups
    GROUP BY industry_id
    HAVING COUNT(*) < 10
)AND EXISTS (
    SELECT 1
    FROM funding_rounds frx
    WHERE frx.startup_id = s.startup_id
      AND frx.raised_amount_usd > 50000000
)
GROUP BY s.name ORDER BY total_funding DESC LIMIT 3;
