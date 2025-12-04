-- Data Cleaning

SET SQL_SAFE_UPDATES = 0;

SELECT * 
FROM layoffs;

-- create a copy of this table

CREATE TABLE copy
LIKE layoffs;

SELECT *
FROM copy;

INSERT copy
SELECT *
FROM layoffs;

SELECT *
FROM copy;

-- 1. We have to remove duplicates from the table for which we have to assign row_number to each row

SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY company , location , industry , total_laid_off , percentage_laid_off , `date` , stage , country , funds_raised_millions) AS row_num
FROM copy;

-- create a CTE and delete dublicates

WITH duplicate_CTE AS
(
SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY company , location , industry , total_laid_off , percentage_laid_off , `date` , stage , country , funds_raised_millions) AS row_num
FROM copy
)
SELECT *
FROM duplicate_CTE 
WHERE row_num > 1; -- This has showed us the duplicate rows

DELETE
FROM copy
WHERE row_num >= 2;-- This will give error so to counter this we will create another table copy2



CREATE TABLE `copy2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
  
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM copy2;

INSERT  INTO copy2
SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY company , location , industry , total_laid_off , percentage_laid_off , `date` , stage , country , funds_raised_millions) AS row_num
FROM copy;

SELECT * 
FROM copy2;

SELECT * 
FROM copy2
WHERE row_num > 1;

DELETE 
FROM copy2
WHERE row_num > 1;

SELECT *
FROM copy2
WHERE row_num > 1;

SELECT *
FROM copy2; -- Now as we have deleted duplicates we don't need row num anymore

-- 2. Standardizing Data

-- Removing White SPaces
SELECT company , TRIM(company)
FROM copy2;

UPDATE copy2
SET company = TRIM(company);


-- Updating similar industries

SELECT *
FROM copy2
WHERE industry LIKE 'Crypto%';

UPDATE copy2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT *
FROM copy2
WHERE industry LIKE 'Crypto%';

-- Rmoving Trailing '.' 

UPDATE copy2
SET country = TRIM(TRAILING '.' FROM country);


-- date ->str to datetime

SELECT `date` , str_to_date(`date` , '%m/%d/%Y')
FROM copy2;

UPDATE copy2
SET `date` = str_to_date(`date` , '%m/%d/%Y');

SELECT *
FROM copy2;

ALTER TABLE copy2
MODIFY COLUMN `date` DATE;

SELECT *
FROM copy2;

-- NULL values

UPDATE copy2
SET industry = NULL
WHERE industry = '';


UPDATE copy2 t1
JOIN copy2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
AND t2.industry IS NOT NULL;


SELECT industry
FROM copy2;


-- DROP col

ALTER TABLE copy2
DROP COLUMN row_num;

SELECT * 
FROM copy2;