-- PART ONE
/* Ask Claude to understand all of this information that is provided.*/

/* 1. Which specialty has the highest prescription cost per day? Which has the lowest?*/

SELECT p.specialty_description,
		SUM(pr.total_drug_cost) AS total_costs,
		SUM(pr.total_day_supply) AS total_days,
		SUM(pr.total_drug_cost) / SUM(pr.total_day_supply) AS cost_per_day
FROM prescriber p
	INNER JOIN prescription pr
		ON p.npi = pr.npi
GROUP BY p.specialty_description
ORDER BY cost_per_day DESC;

--CLAUDE

SELECT 
    pr.specialty_description,
    SUM(p.total_drug_cost) AS total_cost,
    SUM(p.total_day_supply) AS total_days,
    SUM(p.total_drug_cost) / NULLIF(SUM(p.total_day_supply), 0) AS cost_per_day
FROM prescription p
JOIN prescriber pr ON p.npi = pr.npi
GROUP BY pr.specialty_description
ORDER BY cost_per_day DESC;
-- Were there any issues that presented themselves?
-- After feading it the information from the PSQL Tools
-- Only issue is that it wasnt able to see if the data is clean or not.
SELECT
    pr.specialty_description,
    SUM(p.total_drug_cost)                                  AS total_cost,
    SUM(p.total_day_supply)                                 AS total_days,
    SUM(p.total_drug_cost) / NULLIF(SUM(p.total_day_supply), 0) AS cost_per_day,
    COUNT(DISTINCT p.npi)                                   AS prescriber_count
FROM prescription p
JOIN prescriber pr ON p.npi = pr.npi
WHERE p.total_day_supply > 0
GROUP BY pr.specialty_description
ORDER BY cost_per_day DESC;

/* 2. How many providers are assigned to each specialty. */

SELECT specialty_description,
		COUNT(npi) AS provider_count
FROM prescriber p
GROUP BY p.specialty_description
ORDER BY provider_count DESC

-- CLAUDE 
-- Tell me how many providers each specialty has?

SELECT
    specialty_description,
    COUNT(DISTINCT npi) AS provider_count
FROM prescriber
GROUP BY specialty_description
ORDER BY provider_count DESC;

/* 3. Are we able to find which prescribers who have written prescriptions for a drug to only a single beneficiary? */ 

-- CLAUDE. Reading the information provided in the methodology in section 6 of data limitation and down to the data redaction 
--and suppression, which table in the erd would i be able to find about prescribers who have written prescriptions for a drug 
--to only a single beneficiary?
--This is the erd. comparing that to the information on the methodology, would any of the other tables be able to provide the 
--information about the beneficiary?
------It was not able to provie me with a query. 

--PART TWO

/* 4. Write a query to get a list of each distinct generic_name on the drug table (1727 distinct drugs).*/

SELECT DISTINCT generic_name
FROM drug 

--CLAUDE 

-- Can you give me a list of each distinct generic_name from the drugs table?
SELECT DISTINCT generic_name
FROM drug
ORDER BY generic_name;

\copy SELECT DISTINCT generic_name FROM drug ORDER BY generic_name

/* 5. I fed calude the schema from the drug table and then i had to do an UPDATE using ALTER TABLE drug
    ADD COLUMN IF NOT EXISTS drug_category TEXT;

UPDATE drug AS d
SET drug_category = v.category
FROM (VALUES,,,,,,)

Afterwards I confirmed to see if the table exisited in the table and it did. */

SELECT COUNT(*) FILTER (WHERE drug_category IS NOT NULL) AS matched, COUNT(*) AS total FROM drug;
SELECT drug_category, COUNT(*) FROM drug GROUP BY drug_category ORDER BY COUNT(*) DESC;

/* 6. Write a query that uses the table you just created to find out the total_day_supply and total_cost(in money) 
for each specialty/drug_category combination that has results. */

SELECT pr.specialty_description,
		d.drug_category, 
		SUM(p.total_day_supply),
		TO_CHAR(SUM(p.total_drug_cost), '$999,999.00')
FROM prescription p
	JOIN prescriber pr ON p.npi = pr.npi
		JOIN drug d ON d.drug_name = p.drug_name 
WHERE pr.specialty_description IS NOT NULL
  AND d.drug_category IS NOT NULL
GROUP BY pr.specialty_description, d.drug_category;

--CLAUDE 

SELECT
    pr.specialty_description,
    d.drug_category,
    SUM(p.total_day_supply)                              AS total_day_supply,
    TO_CHAR(SUM(p.total_drug_cost), 'FM$999,999,999,990.00') AS total_cost
FROM prescription p
JOIN prescriber pr ON pr.npi = p.npi
JOIN drug d        ON d.drug_name = p.drug_name
WHERE pr.specialty_description IS NOT NULL
  AND d.drug_category IS NOT NULL
GROUP BY pr.specialty_description, d.drug_category
ORDER BY pr.specialty_description, d.drug_category;











