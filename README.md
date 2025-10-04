# Advanced SQL Queries with Subqueries

This guide demonstrates advanced SQL queries using **nested subqueries** based on the **Indian Unicorns Analytics** schema.  
It includes examples of subqueries in `SELECT`, `WHERE`, `FROM`, `IN`, and `EXISTS`, along with correlated and mixed examples.

---

## 1. Subquery in SELECT
**Question:** Show each startup’s total funding and also display the average funding across all startups.

```sql
SELECT 
    s.name AS startup_name,
    SUM(fr.raised_amount_usd) AS total_funding,
    (SELECT AVG(raised_amount_usd) 
     FROM funding_rounds) AS avg_round_funding_overall
FROM startups s
JOIN funding_rounds fr 
  ON s.startup_id = fr.startup_id
GROUP BY s.name
ORDER BY total_funding DESC;
```

**Concept:**  
A scalar subquery is used in the `SELECT` clause to calculate a global average that can be compared against each startup’s total funding.

---

## 2. Subquery in WHERE
**Question:** Find startups whose total funding is greater than the average total funding of all startups.

```sql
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
```

**Concept:**  
The subquery calculates total funding per startup, then takes the average across those totals. The outer query filters startups above that average.

---

## 3. Subquery in FROM (Derived Table)
**Question:** List each startup’s largest single funding round and display startup names.

```sql
SELECT s.name AS startup_name, t.max_round AS highest_round_amount
FROM startups s
JOIN (
    SELECT startup_id, MAX(raised_amount_usd) AS max_round
    FROM funding_rounds
    GROUP BY startup_id
) t ON s.startup_id = t.startup_id
ORDER BY t.max_round DESC
LIMIT 5;
```

**Concept:**  
The subquery forms a temporary derived table (`t`) that stores each startup’s max funding round, which is then joined back to get names.

---

## 4. Subquery with IN
**Question:** List investors who invested in startups headquartered in Bangalore.

```sql
SELECT i.name AS investor_name
FROM investors i
WHERE i.investor_id IN (
    SELECT DISTINCT fr.lead_investor_id
    FROM funding_rounds fr
    JOIN startups s ON fr.startup_id = s.startup_id
    JOIN locations l ON s.headquarters_location_id = l.location_id
    WHERE l.city = 'Bangalore'
);
```

**Concept:**  
The subquery retrieves IDs of investors associated with Bangalore-based startups, and the outer query lists their names.

---

## 5. Subquery with EXISTS
**Question:** Find startups that have raised at least one round above $100M.

```sql
SELECT s.name AS startup_name
FROM startups s
WHERE EXISTS (
    SELECT 1
    FROM funding_rounds fr
    WHERE fr.startup_id = s.startup_id
      AND fr.raised_amount_usd > 100000000
);
```

**Concept:**  
The correlated subquery checks for the existence of a record meeting the condition for each startup.

---

## 6. Correlated Subquery
**Question:** Find startups whose latest funding round is above the average raise of that round type.

```sql
SELECT s.name AS startup_name, fr.round_type, fr.raised_amount_usd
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
     WHERE fr3.round_type = fr.round_type)
ORDER BY fr.raised_amount_usd DESC;
```

**Concept:**  
Compares each startup’s latest round to the average raise within the same round type (Series A, Series B, etc.).

---

## 7. Challenge – Combining Multiple Subquery Types
**Question:** Find the top 3 startups (by total funding) that also:  
1. Have at least one round above $50M, and  
2. Belong to an industry with fewer than 10 startups.

```sql
SELECT s.name AS startup_name, SUM(fr.raised_amount_usd) AS total_funding
FROM startups s
JOIN funding_rounds fr ON s.startup_id = fr.startup_id
WHERE s.industry_id IN (
    SELECT industry_id
    FROM startups
    GROUP BY industry_id
    HAVING COUNT(*) < 10
)
AND EXISTS (
    SELECT 1
    FROM funding_rounds frx
    WHERE frx.startup_id = s.startup_id
      AND frx.raised_amount_usd > 50000000
)
GROUP BY s.name
ORDER BY total_funding DESC
LIMIT 3;
```

**Concept:**  
This query combines multiple subquery types:  
- `IN` filters industries with few startups.  
- `EXISTS` ensures each startup has at least one big funding round.  
- Aggregation identifies the top 3 by total funding.

---

## Summary of Concepts

| Concept | Example Query |
|----------|----------------|
| Subquery in `SELECT` | #1 |
| Subquery in `WHERE` | #2 |
| Subquery in `FROM` | #3 |
| Subquery with `IN` | #4 |
| Subquery with `EXISTS` | #5 |
| Correlated Subquery | #6 |
| Mixed Subqueries | #7 |

---
