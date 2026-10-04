-- ============================================
-- SQL CTE (Common Table Expression) - Quick Notes
-- ============================================

-- 1. WHAT IS A CTE?
-- CTE = Common Table Expression
--
-- A CTE is a temporary named result set that you
-- create using WITH and then use in the main query.
--
-- It helps break a complicated query into smaller,
-- easier-to-read and easier-to-understand steps.


-- 2. BASIC CTE SYNTAX

WITH cte_name AS (
    SELECT ...
    FROM ...
    WHERE ...
)
SELECT *
FROM cte_name;


-- 3. BASIC STRUCTURE
--
-- WITH
--   ↓
-- CTE name
--   ↓
-- AS
--   ↓
-- ( CTE query )
--   ↓
-- Main SELECT


-- 4. WHY DO WE USE CTEs?
--
-- 1. To break complex queries into smaller parts
-- 2. To make queries easier to read
-- 3. To make queries easier to understand
-- 4. To avoid repeating the same subquery
-- 5. To organize multi-step calculations
-- 6. CTEs can be used with:
--    - GROUP BY
--    - JOIN
--    - WHERE
--    - Aggregate functions
--    - Window functions


-- 5. SIMPLE EXAMPLE
--
-- Find the maximum salary of each department.

WITH employee_data AS (
    SELECT
        department,
        MAX(salary) AS highest_salary
    FROM employees
    GROUP BY department
)
SELECT *
FROM employee_data;


-- In this example:
--
-- employee_data  -> CTE name
-- MAX(salary)    -> calculation
-- GROUP BY       -> calculates separately for each department
-- Main SELECT    -> uses the CTE result


-- 6. CTE WITH WHERE

WITH high_salary AS (
    SELECT *
    FROM employees
    WHERE salary > 60000
)
SELECT *
FROM high_salary;


-- 7. CTE WITH GROUP BY

WITH employee_data AS (
    SELECT
        department,
        AVG(salary) AS average_salary
    FROM employees
    GROUP BY department
)




CREATE TABLE employees (
    employee_id INT,
    employee_name VARCHAR(50),
    department VARCHAR(50),
    salary INT,
    experience_years INT
);

INSERT INTO employees VALUES
(1, 'Rahul', 'IT', 50000, 2),
(2, 'Amit', 'IT', 70000, 5),
(3, 'Priya', 'HR', 45000, 3),
(4, 'Neha', 'HR', 60000, 6),
(5, 'Rohan', 'Sales', 55000, 4),
(6, 'Vikas', 'Sales', 75000, 7),
(7, 'Ankit', 'IT', 65000, 4),
(8, 'Sneha', 'HR', 50000, 2),
(9, 'Karan', 'Sales', 65000, 5),
(10, 'Pooja', 'IT', 80000, 8);

select * from employees;

--Create a CTE called employee_data that contains all employees.

with employee_data as (
select * from employees
)
select * from employee_data;


/*Q2
Create a CTE that contains only:
- employee_name
- department
- salary
Then display th */

with employee_data as (
select employee_name , department , salary 
from employees
)
select * from employee_data;



--Create a CTE containing employees whose salary is greater than 60000.
--Then display their names and salaries.


with employee_data as (
select employee_name , salary
from employees 
where salary > 60000
)
select * from employee_data;


--Q4 Using a CTE, calculate the average salary of each department.

with employee_data as (
select department , avg(salary)
from employees
group by department
)
select * from employee_data



--Using a CTE, calculate the maximum salary of each department.

with employee_data as (
select department , max(salary) as highest_salary
from employees 
group by department
)
select * from employee_data;


--Using a CTE, calculate the number of employees in each department.

with employee_data as (
select department, count(employee_id) as no_of_employee
from employees
group by department
)
select * from employee_data;



--Using a CTE, find departments whose average salary is greater than 60,000.

with employee_data as (
select department , avg(salary) as avg_salary
from employees
group by department
)
select * from employee_data
where avg_salary > 60000;


--Find employees who earn more than the average salary of the entire company.

with employee_data as(
select employee_name, department ,salary,avg(salary)
over() as avg_salary
from employees
)
select * from employee_data
where salary > avg_salary
order by salary desc;



--Find employees who earn more than their department's average salary.


with employee_data as (
select employee_name, department, salary,avg(salary)
over(partition by department) as avg_salary
from employees
)
select * from employee_data
where salary > avg_salary;


--Find the employee(s) who have the highest salary in each department.

with employee_data as (
select employee_name, department,salary,dense_rank()
over(partition by department order by salary desc) as rn
from employees
)
select * from employee_data
where rn = 1
order by salary desc;




--Create one CTE that calculates the average salary per department.
--Create another CTE that calculates the employee count per department.
--Then combine both results.


with avg_salary_department as (
select department, avg(salary) as avg_salary
from employees
group by department
),
employee_total as (
select department, count(employee_id) as employee_count
from employees
group by department
)
select a.department, a.avg_salary, e.employee_count from avg_salary_department as a
inner join employee_total as e
on a.department = e.department;



--Q12Find departments where:- average salary > 60,000- employee count >= 3


with employee_s as (
select department, avg(salary) as avg_salary
from employees 
group by department
),
count_employee as (
select department, count(employee_id) as employee_count
from employees
group by department
)
select e.department, e.avg_salary, c.employee_count
from employee_s as e
inner join count_employee as c
on e.department = c.department
where avg_salary > 60000 and employee_count >= 3;


--Find the employee with the highest salary in the company using a CTE.

with employee_data as (
select employee_name, salary, dense_rank()
over(order by salary desc) as rn
from employees
)
select * from employee_data
where rn = 1;


/*Find employees whose salary is greater than the average salary 
of their department,and display:employee_name, department, salary, department_average*/


with employee_data as (
select employee_name, department, salary, avg(salary)
over(partition by department) as department_average
from employees
)
select *
from employee_data
where salary > department_average;


/*For every department, find:- highest salary- lowest salary- average salary
- number of employees
Use a CTE.*/

with employee_data as (
select department, max(salary) as highest_salary, min(salary) as lowest_salary,
avg(salary) as average_salary, count(employee_id) as number_of_employee
from employees
group by department
)
select * from employee_data;



--Find the top 2 highest-paid employees in every department.

with employee_data as (
select employee_name, department, salary, row_number()
over(partition by department order by salary desc) as rn
from employees
)
select * from employee_data
where rn between 1 and 2;


--Find the employee(s) with the highest experience in every department.


with employee_data as (
select employee_name, department, salary, experience_years, dense_rank()
over(partition by department order by experience_years desc) as rn
from employees
)
select employee_name, department, salary, experience_years
from employee_data
where rn = 1
order by experience_years desc;


--Find departments where the highest salary is greater than 70,000

with employee_data as (
select department, max(salary) as highest_salary
from employees
group by department
)
select department from employee_data
where highest_salary > 70000;



--Find the department that has the highest average salary.

WITH employee_data AS (
SELECT department, AVG(salary) AS average_salary
FROM employees
GROUP BY department
)
SELECT department, average_salary FROM employee_data
WHERE average_salary = (SELECT MAX(average_salary)
FROM employee_data);




