SELECT * FROM HRDATA
--------Identify the gender ratio in each department.
	   WITH CTE AS (
	  SELECT  DEPARTMENT ,
	  COUNT( CASE WHEN  GENDER = 'FEMALE' THEN  1 END)AS FEMALE_COUNT,
	  COUNT( CASE WHEN  GENDER = 'MALE' THEN  1 END)AS MALE_COUNT
	 FROM HRDATA 
	 GROUP BY DEPARTMENT)
	 SELECT DEPARTMENT, CONCAT(FEMALE_COUNT, ':', MALE_COUNT) AS FEMALE_TO_MALE_RATIO FROM CTE
-----------------------------
SELECT 
    Department,
    SUM(CASE WHEN Gender = 'Male' THEN 1 ELSE 0 END) AS MaleCount,
    SUM(CASE WHEN Gender = 'Female' THEN 1 ELSE 0 END) AS FemaleCount,
    ROUND(
        CAST(SUM(CASE WHEN Gender = 'Female' THEN 1 ELSE 0 END) AS FLOAT) /
        NULLIF(SUM(CASE WHEN Gender = 'Male' THEN 1 ELSE 0 END), 0),
        2
    ) AS FemaleToMaleRatio
FROM HRDATA
GROUP BY Department;
-------Compare attrition rate by gender and department
SELECT 
    Department,
    -- Calculate Female Attrition Rate
    ROUND(100.0 * SUM(CASE WHEN Gender = 'Female' AND Attrition = 1 THEN 1 ELSE 0 END) 
          / NULLIF(SUM(CASE WHEN Gender = 'Female' THEN 1 ELSE 0 END), 0), 3) AS Female_Attrition_Rate,
    
    -- Calculate Male Attrition Rate
    ROUND(100.0 * SUM(CASE WHEN Gender = 'Male' AND Attrition = 1 THEN 1 ELSE 0 END) 
          / NULLIF(SUM(CASE WHEN Gender = 'Male' THEN 1 ELSE 0 END), 0), 3) AS Male_Attrition_Rate
FROM HRDATA
GROUP BY Department
ORDER BY Department;



-----Find which department has the highest and lowest  female attrition.
 
 SELECT 
       department,
       COUNT(*) AS female_attrition_count
FROM hrdata
WHERE attrition = 1
  AND gender = 'female'
GROUP BY department
ORDER BY female_attrition_count DESC;

------Determine if work-life balance scores correlate with attrition.
SELECT WORKLIFEBALANCE ,COUNT( ATTRITION) AS ATTRITION  FROM HRDATA
WHERE ATTRITION = 1
GROUP BY WORKLIFEBALANCE
ORDER BY COUNT( ATTRITION) DESC

----------Highlight departments where average performance rating differs between genders.
SELECT DEPARTMENT, AVG(PERFORMANCERATING) AS AVERAGEPERFORMANCE, GENDER FROM HRDATA
GROUP BY DEPARTMENT, GENDER
ORDER BY GENDER



-------------Employee Performance and Overtime Impact
select * from hrdata
----------which department have hIghest overtime  count
select department , count(overtime) as overtimecount from hrdata
where overtime = 1
group by Department
order by count(overtime) desc



SELECT 
    Department,
    COUNT(*) AS TotalEmployees,
    SUM(CASE WHEN Overtime = 1 THEN 1 ELSE 0 END) AS OvertimeCount,
    ROUND(100.0 * SUM(CASE WHEN Overtime = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS OvertimePercent
FROM HRDATA
GROUP BY Department;

--------What percentage of employees work overtime in each department?

  SELECT 
    Department,
    ROUND(100.0 * SUM(CASE WHEN Overtime = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS OvertimePercent
FROM HRDATA
GROUP BY Department;


----------Compare average performance rating between employees with and without overtime.
SELECT 
    CASE 
        WHEN Overtime = 1 THEN 'Yes' 
        WHEN Overtime = 0 THEN 'No' 
        ELSE 'Unknown' 
    END AS Overtime_Status,
    ROUND(AVG(CAST(PerformanceRating AS FLOAT)), 2) AS AvgPerformance
FROM HRDATA
GROUP BY Overtime;


SELECT
    OverTime,
    COUNT(PerformanceRating) AS Rated_Employees,
    ROUND(AVG(PerformanceRating), 2) AS Avg_Performance_Rating
FROM hrdata
WHERE PerformanceRating IS NOT NULL
GROUP BY OverTime;

---------Find the attrition rate among overtime workers vs non-overtime workers.
SELECT 
CASE WHEN OVERTIME = 1 THEN 'YES'
             ELSE 'NO' END AS OVERTIME,
    ROUND( 100.0*  SUM (CASE WHEN ATTRITION = 1  THEN 1 ELSE 0 END) / COUNT(*), 2) AS ATTRITION_RATE
FROM HRDATA
GROUP BY Overtime;

------------Identify departments where overtime employees have higher attrition.

SELECT 
    Department,
    SUM(CAST(Attrition AS INT)) AS OvertimeAttritionCount
FROM HRDATA
WHERE Overtime = 1
GROUP BY Department
ORDER BY OvertimeAttritionCount DESC;

WITH dept_attrition AS (
    SELECT
        Department,
        Overtime,
        100.0 * SUM(CAST(Attrition AS INT)) / COUNT(*) AS AttritionRate
    FROM HRDATA
    GROUP BY Department, Overtime
)
SELECT
    o.Department,
    ROUND(o.AttritionRate, 2) AS OvertimeAttrition,
    ROUND(n.AttritionRate, 2) AS NonOvertimeAttrition,
    ROUND(o.AttritionRate - n.AttritionRate, 2) AS Difference
FROM dept_attrition o
JOIN dept_attrition n
    ON o.Department = n.Department
WHERE o.Overtime = 1
  AND n.Overtime = 0
  AND o.AttritionRate > n.AttritionRate
ORDER BY Difference DESC;




SELECT
    Department,

    -- Overtime attrition rate
    100.0 * 
    SUM(CASE WHEN Overtime = 1 AND Attrition = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(CASE WHEN Overtime = 1 THEN 1 ELSE 0 END), 0)
    AS OvertimeAttritionRate,

    -- Non-overtime attrition rate
    100.0 *
    SUM(CASE WHEN Overtime = 0 AND Attrition = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(CASE WHEN Overtime = 0 THEN 1 ELSE 0 END), 0)
    AS NonOvertimeAttritionRate

FROM HRDATA
GROUP BY Department
HAVING
    100.0 * 
    SUM(CASE WHEN Overtime = 1 AND Attrition = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(CASE WHEN Overtime = 1 THEN 1 ELSE 0 END), 0)
    >
    100.0 *
    SUM(CASE WHEN Overtime = 0 AND Attrition = 1 THEN 1 ELSE 0 END)
    / NULLIF(SUM(CASE WHEN Overtime = 0 THEN 1 ELSE 0 END), 0)
ORDER BY OvertimeAttritionRate - NonOvertimeAttritionRate DESC;


------WHICH DEPT HAVE HIGHEST ATTRITION  COUNT WITH OVERTIME EMP 
SELECT   DEPARTMENT,  COUNT (*) AS TOTALEMP,
 SUM(CASE WHEN ATTRITION = 1  AND OVERTIME = 1 THEN 1 ELSE 0 END)
  
 FROM HRDATA
 GROUP BY DEPARTMENT

 ------WHICH DEPT HAVE HIGHEST ATTRITION  COUNT WITH OVERTIME EMP 
SELECT   DEPARTMENT,  COUNT (*) AS TOTALEMP,
 COUNT(CASE WHEN ATTRITION = 1  AND OVERTIME = 1 THEN 1  END) 
 FROM HRDATA
 GROUP BY DEPARTMENT



 -------Case Study 2: Pay Equity and Gender Compensation Gap


------The HR director wants to assess whether gender pay gaps exist across departments.


SELECT
    Department,
    ROUND(
        AVG(CASE WHEN Gender = 'Male' THEN MonthlyIncome END), 2
    ) AS AvgMaleIncome,
    ROUND(
        AVG(CASE WHEN Gender = 'Female' THEN MonthlyIncome END), 2
    ) AS AvgFemaleIncome,
    ROUND(
        AVG(CASE WHEN Gender = 'Male' THEN MonthlyIncome END)
        -
        AVG(CASE WHEN Gender = 'Female' THEN MonthlyIncome END), 2
    ) AS PayGap
FROM HRDATA
GROUP BY Department;


SELECT * FROM HRDATA

-------Find average income by gender within each department.

SELECT 
    department,
    SUM ( CASE WHEN GENDER = 'FEMALE' THEN 1 ELSE 0  END) AS FEMALE_COUNT,
	   SUM ( CASE WHEN GENDER = 'MALE' THEN 1 ELSE 0  END) AS MALE_COUNT , 
    AVG(MonthlyIncome) AS avg_income
FROM hrdata
GROUP BY 
    department,
    gender
ORDER BY
    department,
    avg_income DESC;


--------Calculate gender pay gap % = (Avg Male � Avg Female) / Avg Male � 100.
SELECT 
    department,
    AVG(CASE WHEN gender = 'Male' THEN monthlyincome END) AS male_avg,
    AVG(CASE WHEN gender = 'Female' THEN monthlyincome END) AS female_avg,
    ((AVG(CASE WHEN gender='Male' THEN monthlyincome END) -
      AVG(CASE WHEN gender='Female' THEN monthlyincome  END)) 
      * 1.0 
      / NULLIF(AVG(CASE WHEN gender='Male' THEN monthlyincome END),0)) * 100 
      AS gender_pay_gap_percent
FROM hrdata
GROUP BY department;


---------Which department has the highest gender pay disparity?
SELECT TOP 1
    department,
    ROUND(
        ((AVG(CASE WHEN gender='Male' THEN monthlyincome END) -
          AVG(CASE WHEN gender='Female' THEN monthlyincome END))
         * 1.0
         / NULLIF(AVG(CASE WHEN gender='Male' THEN monthlyincome END),0)
        ) * 100, 2
    ) AS gender_pay_gap_percent
FROM hrdata
GROUP BY department
ORDER BY gender_pay_gap_percent DESC;


---------Are departments with higher pay gaps showing higher female attrition?
SELECT 
    department, 
  
    ROUND(
        100.0* SUM(CASE WHEN attrition = 1 AND gender='Female' THEN 1 ELSE 0 END) 
        / NULLIF(COUNT(CASE WHEN gender='Female' THEN 1 END), 0), 2
    ) AS female_attrition_rate_percent,
    AVG(CASE WHEN gender = 'Male' THEN monthlyincome END) AS male_avg,
    AVG(CASE WHEN gender = 'Female' THEN monthlyincome END) AS female_avg,
    ROUND(
        ((AVG(CASE WHEN gender='Male' THEN monthlyincome END) - 
          AVG(CASE WHEN gender='Female' THEN monthlyincome END)) 
         * 1.0
         / NULLIF(AVG(CASE WHEN gender='Male' THEN monthlyincome END), 0)
        ) * 100, 2
    ) AS gender_pay_gap_percent
FROM hrdata
GROUP BY department
ORDER BY gender_pay_gap_percent DESC;




---------Which department has the highest attrition rate?
SELECT 
    department,
    round(SUM(CASE WHEN attrition = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),2) AS attrition_rate
FROM hrdata
GROUP BY department;



--------Compare attrition by age group (e.g., <30, 30�40, >40).
SELECT 
CASE 
    WHEN AGE <30 THEN 'less than 30' 
    WHEN AGE  BETWEEN 30 AND 40 THEN '30-40'
	WHEN AGE >40 THEN 'greater than 40'
	END AS AGEGROUP ,
SUM(CAST(Attrition AS INT)) AS AttritionCount
FROM HRDATA
GROUP BY  
CASE WHEN AGE <30 THEN 'less than 30' 
    WHEN AGE  BETWEEN 30 AND 40 THEN '30-40'
	WHEN AGE >40 THEN 'greater than 40'
	END

------How does education level impact attrition?
SELECT EDUCATION , 
SUM(CAST(Attrition AS INT)) AS AttritionCount FROM HRDATA
GROUP BY EDUCATION



---------Which job roles have the most resignations?
SELECT JOBROLE , 
SUM(CAST(Attrition AS INT)) AS AttritionCount FROM HRDATA
GROUP BY JOBROLE
order by AttritionCount desc



select * from hrdata


----------To examine how work-life balance ratings influence performance and attrition.
select worklifebalance, avg(performancerating) as avgperformance, 
   sum(case when attrition= 1 then 1 else 0 end) as attrition from hrdata
   group by worklifebalance


--------Find average performance rating by work-life balance score.
SELECT  WORKLIFEBALANCE , AVG(PERFORMANCERATING) AS AVG_PERFORMANCE FROM HRDATA
GROUP BY WORKLIFEBALANCE


---------Do employees with poor work-life balance have higher attrition?
SELECT WORKLIFEBALANCE as worklifebalrating,
 SUM(CAST(Attrition AS INT)) AS AttritionCount FROM HRDATA 
 GROUP BY WORKLIFEBALANCE

-----------What�s the distribution of work-life balance across departments?

SELECT  
    Department,
   AVG( WorkLifeBalance),
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY Department), 2) AS PercentageWithinDept
FROM HRDATA
GROUP BY Department, WorkLifeBalance
ORDER BY Department, WorkLifeBalance;


-------Identify departments needing HR intervention (low balance + high attrition).
SELECT DEPARTMENT , AVG(WORKLIFEBALANCE) as avgworklifebalancerating,
ROUND( 100.0 * SUM( CASE WHEN ATTRITION = 1  THEN 1 ELSE 0 END ) /COUNT(*),2) As Attrition FROM HRDATA
GROUP BY DEPARTMENT
HAVING AVG(WORKLIFEBALANCE)<3


----------Analyze relationship between YearsAtCompany and PerformanceRating.
SELECT 
    YearsAtCompany,
    ROUND(AVG(PerformanceRating), 2) AS AvgPerformance
FROM HRDATA
GROUP BY YearsAtCompany
ORDER BY YearsAtCompany;

SELECT * FROM HRDATA

--------Find average income by Years at company range (0�2, 3�5, 6�10, 10+ years).
SELECT  
  CASE 
        WHEN YEARSATCOMPANY BETWEEN 0 AND 2  THEN '0-2 Years '
       WHEN YEARSATCOMPANY BETWEEN 3 AND 5  THEN '3-5 Years'
	   WHEN YEARSATCOMPANY BETWEEN 6 AND 10  THEN '6-10 Years'
	ELSE '10+'
   END Experince_in_company, AVG(MONTHLYINCOME) AS AVG_INCOME
   FROM HRDATA
   GROUP BY CASE 
        WHEN YEARSATCOMPANY BETWEEN 0 AND 2  THEN '0-2 Years '
       WHEN YEARSATCOMPANY BETWEEN 3 AND 5  THEN '3-5 Years'
	   WHEN YEARSATCOMPANY BETWEEN 6 AND 10  THEN '6-10 Years'
	   ELSE '10+'
   END

----------Are newer employees leaving faster (attrition)?
	  SELECT 
    CASE 
        WHEN YearsAtCompany <= 2 THEN '0-2 years'
        WHEN YearsAtCompany <= 5 THEN '3-5 years'
        WHEN YearsAtCompany <= 10 THEN '6-10 years'
        ELSE '10+ years'
    END AS ExperienceGroup,
    ROUND(100.0 * SUM(CASE WHEN Attrition = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS AttritionRate
FROM HRDATA
GROUP BY 
    CASE 
        WHEN YearsAtCompany <= 2 THEN '0-2 years'
        WHEN YearsAtCompany <= 5 THEN '3-5 years'
        WHEN YearsAtCompany <= 10 THEN '6-10 years'
        ELSE '10+ years'
    END;

-------Write a query to rank departments by  ATTRITION 
SELECT 
    Department,
    COUNT(CASE WHEN Attrition = 1 THEN 1 END) AS AttritionCount,
    RANK() OVER (ORDER BY COUNT(CASE WHEN Attrition = 1 THEN 1 END) DESC) AS AttritionRank
FROM HRDATA
GROUP BY Department
ORDER BY AttritionRank;



SELECT 
    Department,
    COUNT(attrition)  AS AttritionCount,
    RANK() OVER (ORDER BY COUNT (ATTRITION)  DESC) AS AttritionRank
FROM HRDATA
 where attrition  = 1 
GROUP BY Department
ORDER BY AttritionRank


---------Which department has the highest attrition rate?
SELECT  TOP 1 DEPARTMENT, 
SUM(CASE WHEN ATTRITION = 1 THEN 1 ELSE 0 END)  AS ATTRITION
FROM HRDATA
GROUP BY DEPARTMENT
ORDER BY ATTRITION DESC


------------Find departments where the attrition rate is above the company average.

SELECT 
    Department,
    AVG(CAST(Attrition AS FLOAT)) AS DeptRate
FROM HRDATA
GROUP BY Department
HAVING AVG(CAST(Attrition AS FLOAT)) >
       (SELECT AVG(CAST(Attrition AS FLOAT)) FROM HRDATA);



----------Get employee records with their department-wise rank based on salary.
with cte as (
select employeeid ,  department , rank() over (partition by department  order by AVG(monthlyincome)  desc)  as rnk from hrdata
GROUP BY employeeid ,  department
)
select employeeid ,  department  from cte
where rnk = 1

--------Show each employee's salary and how much above/below it is from their department's average.
 SELECT 
    employeeid,
    department,
    monthlyincome,
    AVG(monthlyincome) OVER (PARTITION BY department) AS dept_avg_salary,
    monthlyincome - AVG(monthlyincome) OVER (PARTITION BY department) AS diff_from_avg
FROM hrdata
ORDER BY department, diff_from_avg DESC;


----------Find the most tenured employee in each department.
 with cte as (
select employeeid , department , yearsatcompany, dense_rank() over (partition by department order by  max(yearsatcompany )desc) as rnk from hrdata 
group by department, employeeid,  yearsatcompany
)
select department, employeeid,  yearsatcompany from cte
where rnk = 1





