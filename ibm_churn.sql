use ibm;
-- Total data

select * from ibm;

-- 1) How many male and female workers ?

select gender, count(gender) as num
from ibm
group by gender;


-- 2) -- List of all Department & Employee Count

select department, count(employeecount) as labours
from ibm
group by department;

-- 3) -- Average Salary by department & job role 

select round(avg(monthlyrate),2), jobrole
from ibm
group by jobrole;

-- 4) --Top 5 highest Paid

select jobrole, monthlyrate
from ibm
order by monthlyrate desc
limit 5 offset 5;

-- 5) -- Attrition

Select Attrition,Count(*) From ibm
group by Attrition;

-- 6) -- attrition rate

SELECT 
    100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) 
    AS attrition_rate
FROM ibm;


-- 7) -- attrition rate per department

SELECT 
    department,
    100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) 
        AS attrition_rate
FROM ibm
GROUP BY department
ORDER BY attrition_rate DESC;


-- 8) -- average job satisfication

select department, avg(job_satisfaction) as avg_satisfaction  
from ibm  
group by department;

-- 9) --average monthly income 

select job_role, avg(monthly_income) as avg_income  
from ibm  
group by job_role  
order by avg_income desc;

-- 10) -- over time 
select overtime, count(*) * 100.0 / (select count(*) from ibm) as percentage  
from ibm  
group by overtime;

-- 11) -- gender ratio in each department  
select department, gender, count(*)  
from ibm  
group by department, gender;  

-- 12) -- average salary hike percentage based on job level  
select job_level, avg(percent_salary_hike)  
from ibm  
group by job_level  
order by job_level;  

-- 13) -- correlation between years at company and salary  
select years_at_company, avg(monthly_income)  
from ibm  
group by years_at_company  
order by years_at_company;

-- 14) -- average performance rating by job role  
select job_role, avg(performance_rating)  
from ibm  
group by job_role;  

-- 15) -- how distance from home affects attrition  
SELECT 
    distance_from_home,
    100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) 
        AS attrition_rate
FROM ibm
GROUP BY distance_from_home
ORDER BY distance_from_home;


-- 16) -- attrition patterns based on years since last promotion  
SELECT 
    years_since_last_promotion,
    100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) 
        AS attrition_rate
FROM ibm
GROUP BY years_since_last_promotion
ORDER BY years_since_last_promotion;
 

-- 17) -- factors contributing the most to employee satisfaction  
select job_satisfaction, work_life_balance, relationship_satisfaction, avg(monthly_income)  
from ibm  
group by job_satisfaction, work_life_balance, relationship_satisfaction  
order by job_satisfaction desc;  

-- 18) -- impact of promotions on attrition
select a.overtime, avg(a.monthlyincome) as avgsalary, avg(b.performancerating) as avgperformance  
from ibm a  
join ibm b on a.employeenumber = b.employeenumber  
group by a.overtime  
order by avgperformance desc;  


-- 19) -- Employee Attrition and Salary Insights
select a.employeenumber, a.age, a.jobrole, a.department, a.monthlyincome, b.avgsalary, a.attrition  
from ibm a  
join (  
    select jobrole, avg(monthlyincome) as avgsalary  
    from ibm  
    group by jobrole  
) b on a.jobrole = b.jobrole  
where a.attrition = 'yes'  
order by a.monthlyincome desc;  


-- 20) --Finds the attrition rate per job role and department, along with total employees in each

SELECT 
    a.department,
    a.job_role,
    a.attrition_rate,
    b.total_employees
FROM (
    SELECT 
        department,
        job_role,
        100.0 * SUM(CASE WHEN attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) AS attrition_rate
    FROM ibm
    GROUP BY department, job_role
) a
JOIN (
    SELECT 
        department,
        job_role,
        COUNT(*) AS total_employees
    FROM ibm
    GROUP BY department, job_role
) b 
ON a.department = b.department 
AND a.job_role = b.job_role
ORDER BY a.attrition_rate DESC;


-- 21) --Work-Life Balance and Job Satisfaction Analysis

select a.jobrole, a.worklifebalance, b.avgsatisfaction  
from ibm a  
join (  
    select jobrole, avg(jobsatisfaction) as avgsatisfaction  
    from ibm  
    group by jobrole  
) b on a.jobrole = b.jobrole  
order by a.worklifebalance desc;  

-- 22) --finding key factors influencing attrition with salary, distance, and job Role

with attrition_analysis as (
    select 
        ibm.employee_number,
        ibm.age,
        ibm.job_role,
        ibm.department,
        ibm.monthly_income,
        ibm.distance_from_home,
        ibm.attrition,
        ibm.years_at_company,
        ibm.years_since_last_promotion,
        ibm.work_life_balance,
        ibm.overtime,
        rank() over (partition by ibm.department order by ibm.monthly_income desc) as salary_rank
    from ibm
),
avg_attrition_factors as (
    select 
        job_role,
        avg(distance_from_home) as avg_distance,
        avg(monthly_income) as avg_salary,
        avg(years_since_last_promotion) as avg_years_since_promotion,
        avg(work_life_balance) as avg_work_life_balance
    from ibm
    group by job_role
)
select 
    a.employee_number,
    a.age,
    a.job_role,
    a.department,
    a.monthly_income,
    a.distance_from_home,
    a.attrition,
    a.years_at_company,
    a.years_since_last_promotion,
    a.work_life_balance,
    a.overtime,
    a.salary_rank,
    b.avg_distance,
    b.avg_salary,
    b.avg_years_since_promotion,
    b.avg_work_life_balance
from attrition_analysis a
join avg_attrition_factors b on a.job_role = b.job_role
where a.attrition = 'yes'
order by a.department, a.salary_rank desc;






