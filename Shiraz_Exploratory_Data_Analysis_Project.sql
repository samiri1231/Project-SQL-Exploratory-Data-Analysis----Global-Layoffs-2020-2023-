-- EXPLORATORY DATA ANALYSIS

-- This is your friendly neighborhood spiderman back at it agian with another SQL project
# This project piggybacks off my Data Cleaning Project,
# You can find that project and all the files at: 
# https://github.com/samiri1231/Shiraz_Data_Cleaning_Project

-- Disclaimer: My commenting format is kinda weird (i simply do not like scrolling to read
# comments)

SELECT *
FROM layoffs_staging2;

# When dealing with data, you wont always immedately know what to do
# A lot of exploratory data analysis is just that - Exploring
# As well as thinking about what data would help the higher up make business decisions


# Percentage laid off is honestly kind of useless because we do not know the total size
# Technically we could use the amount laid off and percentage to find total but thats too much
# On top of that, most companies dont have fully filled out charts anyways

# Lets find the most amount of people laid off *at one time* from any company for our awesome boss

SELECT MAX(total_laid_off)
FROM layoffs_staging2;
# The max laid off by any one company *at one time* was 12000 (yikes)
# I know my boss is a little bit of a gossip so I wanna give him all the deets on the max layoff

SELECT *
FROM layoffs_staging2
WHERE total_laid_off = (
SELECT MAX(total_laid_off)
from layoffs_staging2
);
# This is a subquery that just says 'grab me all the info from layoffs_standing for whichever
# row has *THIS* amount of total_laid_off
# *THIS* being the query we wrote earlier to find the largest

# ^^ I guess google can affort to drop that many people 
# (its literally .06 percent thats crazy)

# Who has the most laid off over all their entries?

SELECT company, SUM(total_laid_off) AS total_unemployed
FROM layoffs_staging2
GROUP BY company
ORDER BY total_unemployed DESC;
# ^^ Amazon has the most over all their entries, ass seen below

SELECT total_laid_off
FROM layoffs_staging2
WHERE company = 'Amazon';
# This shows how many were laid off every time amazon showed up in the data
# since this is after cleaning the data we dont have to worry about dupliates


# What even is the time frame for this data?

SELECT MIN(`date`) Earliest, MAX(`date`)
FROM layoffs_staging2;
# this shows that the earliest recorded layoff (from this dataset) was March 11th, 2020
# and the most recent recorded layoff was March 6th, 2023, almost exactly 3 years later

# During this time what industry got hit the most?

SELECT industry, SUM(total_laid_off) AS full_total_gone
FROM layoffs_staging2
GROUP BY industry
ORDER BY full_total_gone DESC;

# Imma be frank.. (hi frank) I dont know what the "consumer industry" is but they lost a LOT
# I am assuming that consumer is similar to retail as in they are both like shopping
# thanks to covid shopping and transportation did suffer alot so these trends make sense

-- What country had the most layoffs?

SELECT country, SUM(total_laid_off) AS full_total_gone
FROM layoffs_staging2
GROUP BY country
ORDER BY full_total_gone DESC;
# The US did NOT do well during this time. 
# it is 7 times more job loss than second place, holy moly

-- When did it really get bad?
SELECT YEAR(`date`), SUM(total_laid_off) AS full_total_gone
FROM layoffs_staging2
GROUP BY YEAR(`date`) -- The reason for the YEAR() function is so we dont have each individual date
ORDER BY full_total_gone DESC;
# 2022 was a pretty bad year but there isnt a huge gap between any dataset (NULL doesnt count)
# 2023 is not shaping up to be a good year because its only 3 months in and its 2nd place

# which stage is the most common to let people go
SELECT stage, SUM(total_laid_off) AS full_total_gone
FROM layoffs_staging2
GROUP BY stage
ORDER BY full_total_gone DESC;
# Post-IPO are the most confident in its funding and abilities
# This allows them to get rid of the most without fear

-- Now we look at who let go of the largest portion of the company (percentage laid off)

SELECT company, SUM(percentage_laid_off) AS full_total_gone
FROM layoffs_staging2
GROUP BY company
ORDER BY full_total_gone DESC;
# once again percentage is low key useless because its hard to analyse
# how did service lose 200 percent of their company



# total with only months

SELECT MONTH(`date`) `month`, SUM(total_laid_off)
FROM layoffs_staging2
WHERE MONTH(`date`) IS NOT NULL
GROUP BY `month`
ORDER BY `month`;

# this is kinda hard to understand because it clumps all the months together
# vv this is how to group by month and year


SELECT SUBSTRING(`date`, 1, 7) `month`, SUM(total_laid_off) full_total_gone
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `month`
ORDER BY `month` ASC;
# WHERE happens before the alias' for the select so you have to use pre-alias column names
# ^^ SUBSTRING does not only work on strings
# you can also use the SUBSTRING function for just the month aswell

-- Difference between SUBSTRINGING and MONTH()
# You get the 0s when you substring
# MONTH() omits the 0 and only returns the digit of the month

# Substring is also more precise

-- ROLLING SUMS
# common table expression vv
WITH rolling_total AS
(
SELECT SUBSTRING(`date`, 1, 7) `month`, SUM(total_laid_off) full_total_gone
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `month`
ORDER BY `month` ASC
)
SELECT `month`,
full_total_gone,
SUM(full_total_gone) OVER(ORDER BY `month`) rolling_total_gone
FROM rolling_total;
# ^^ this gives every month and its contribution, to the rolling total of layoffs

# Looking at the data from this query, we can tell the holday season and early 2023
# really sucked for the job market, this is where alot of people got laid off


SELECT company,YEAR(`date`), SUM(total_laid_off) AS total_unemployed
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY total_unemployed DESC;

WITH unemployment(company, years, total_unemployed) AS
(
SELECT company,YEAR(`date`), SUM(total_laid_off) AS total_unemployed
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
), unemployment_rank AS
(
SELECT *,
DENSE_RANK() OVER (PARTITION BY years ORDER BY total_unemployed DESC) AS ranking
FROM unemployment
WHERE total_unemployed IS NOT NULL
AND years IS NOT NULL
)
SELECT *
FROM unemployment_rank
WHERE ranking <= 5;
# I am going to be so honest explaining this is going to be a doozy

/*
we start with a common table expression, named unemployement where
you take a table consisting of the company name, year they did the layoff
and how many they let go of that year,
then you add another CTE that adds a ranking for the years based on the amount
THEN you take that CTE and make it so that it only shows the top five from every year
*/

# This shows that the large tech companies had a bad 2023





/*
DENSE_RANK() OVER(PARTITION BY years ORDER BY total_unemployed DESC)
^^ this says: rank the different years based on how many unemployed they had
*/


-- DONE WITH THE EXPLORATORY DATA ANALYSIS :D


