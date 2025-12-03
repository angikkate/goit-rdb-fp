-- 1
CREATE SCHEMA IF NOT EXISTS pandemic;
USE pandemic;

-- 2
CREATE TABLE IF NOT EXISTS countries (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity VARCHAR(255) NOT NULL,
    code VARCHAR(10)
);

INSERT INTO countries (entity, code) 
	SELECT DISTINCT Entity, Code 
FROM infectious_cases;

ALTER TABLE infectious_cases ADD id INT PRIMARY KEY AUTO_INCREMENT FIRST;
ALTER TABLE infectious_cases ADD country_id INT AFTER id;
ALTER TABLE infectious_cases 
ADD CONSTRAINT fk_infectious_cases_country FOREIGN KEY (country_id) REFERENCES countries(id);

UPDATE infectious_cases AS ic
INNER JOIN countries c ON ic.Entity = c.entity
SET ic.country_id = c.id 
WHERE ic.id IS NOT NULL;

ALTER TABLE infectious_cases 
DROP COLUMN Entity, 
DROP COLUMN Code;

-- 3
SELECT ic.country_id, c.entity, 
	AVG(CAST(ic.Number_rabies AS DECIMAL(10,5))) avg_rabies, 
	MIN(CAST(ic.Number_rabies AS DECIMAL(10,5))) min_rabies, 
    MAX(CAST(ic.Number_rabies AS DECIMAL(10,5))) max_rabies, 
    SUM(CAST(ic.Number_rabies AS DECIMAL(10,5))) sum_rabies
FROM infectious_cases ic
INNER JOIN countries c ON c.id = ic.country_id
WHERE ic.Number_rabies <> '' AND ic.Number_rabies IS NOT NULL
GROUP BY ic.country_id
ORDER BY avg_rabies DESC
LIMIT 10;

-- 4
SELECT country_id, Year, 
	STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d') AS start_date, 
    CURDATE() AS curr_date, 
    TIMESTAMPDIFF(YEAR, STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d'), CURDATE()) AS diff_years
FROM infectious_cases;

-- 5
DELIMITER  //
CREATE FUNCTION difference_years(year_input int)
RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(
        YEAR,
        STR_TO_DATE(CONCAT(year_input, '-01-01'), '%Y-%m-%d'),
        CURDATE()
    );
END //
DELIMITER ;

SELECT country_id, Year, 
	STR_TO_DATE(CONCAT(Year, '-01-01'), '%Y-%m-%d') AS start_date, 
    CURDATE() AS curr_date, difference_years(Year) AS diff_years
FROM infectious_cases;
