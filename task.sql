CREATE DATABASE CompanyDB;
GO

USE CompanyDB;
GO

CREATE SCHEMA Sales;
GO

CREATE SEQUENCE Sales.EmployeeSeq
    AS INT
    START WITH 1
    INCREMENT BY 1;
GO

-- Create table employees within Sales schema using sequence for employee_id
CREATE TABLE Sales.employees (
    employee_id INT PRIMARY KEY DEFAULT NEXT VALUE FOR Sales.EmployeeSeq,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    salary DECIMAL(10, 2)
);
GO

-- Add hire_date column to Sales.employees
ALTER TABLE Sales.employees
ADD hire_date DATE;
GO

-- Insert mock rows
INSERT INTO Sales.employees (first_name, last_name, salary, hire_date) VALUES
('John', 'Smith', 65000.00, '2020-05-15'),
('Jane', 'Doe', 72000.00, '2020-08-20'),
('Norman', 'Brown', 45000.00, '2021-03-10'),
('Sam', 'Taylor', 50000.00, '2022-06-01'),
('Manuela', 'Anderson', 58000.00, '2020-11-12'),
('Liam', 'Clark', 40000.00, '2023-01-18'),
('Olivia', 'Scott', 80000.00, '2019-09-05'),
('Noah', 'Adams', 62000.00, '2022-04-22'),
('Emma', 'Miller', 52000.00, '2023-02-14'),
('Elijah', 'Davis', 90000.00, NULL);
GO


-- DATA MANIPULATION EXERCISES

-- 1. Select all columns from the "employees" table.
SELECT * FROM Sales.employees;

-- 2. Retrieve only the "first_name" and "last_name" columns from the "employees" table.
SELECT first_name, last_name FROM Sales.employees;

-- 3. Retrieve "full name" as a one column from "first_name" and "last_name" columns from the "employees" table.
SELECT first_name + ' ' + last_name AS full_name FROM Sales.employees;

-- 4. Show the average salary of all employees. (Use AVG() function)
SELECT AVG(salary) FROM Sales.employees;

-- 5. Select employees whose salary is greater than 50000.
SELECT * FROM Sales.employees
WHERE salary > 50000;

-- 6. Retrieve employees hired in the year 2020.
SELECT * FROM Sales.employees
WHERE YEAR(hire_date) = 2020;

-- 7. List employees whose last names start with 'S'.
SELECT * FROM Sales.employees
WHERE last_name LIKE 'S%';

-- 8. Display the top 10 highest-paid employees.
SELECT TOP 10 * FROM Sales.employees
ORDER BY salary DESC;

-- 9. Find employees with salaries between 40000 and 60000.
SELECT * FROM Sales.employees
WHERE salary > 40000 AND salary < 60000;

-- 10. Show employees with names containing the substring 'man'.
SELECT * FROM Sales.employees
WHERE first_name LIKE '%man%';

-- 11. Display employees with a NULL value in the "hire_date" column.
SELECT * FROM Sales.employees
WHERE hire_date IS NULL;

-- 12. Select employees with a salary in the set (40000, 45000, 50000).
SELECT * FROM Sales.employees
WHERE salary IN (40000, 45000, 50000);

-- 13. Retrieve employees hired between '2020-01-01' and '2021-01-01'.
SELECT * FROM Sales.employees
WHERE hire_date BETWEEN '2020-01-01' AND '2021-01-01';

-- 14. List employees with salaries in descending order.
SELECT * FROM Sales.employees
ORDER BY salary DESC;

-- 15. Show the first 5 employees ordered by "last_name" in ascending order.
SELECT TOP 5 * FROM Sales.employees
ORDER BY last_name ASC;

-- 16. Display employees with a salary greater than 55000 and hired in 2020.
SELECT * FROM Sales.employees
WHERE salary > 55000 AND YEAR(hire_date) = 2020;

-- 17. Select employees whose first name is 'John' or 'Jane'.
SELECT * FROM Sales.employees
WHERE first_name = 'John' OR first_name = 'Jane';

-- 18. List employees with a salary <= 55000 and a hire date after '2022-01-01'.
SELECT * FROM Sales.employees
WHERE salary <= 55000 AND hire_date > '2022-01-01';

-- 19. Retrieve employees with a salary greater than the average salary.
SELECT * FROM Sales.employees
WHERE salary > (SELECT AVG(salary) FROM Sales.employees);

-- 20. Display the 3rd to 7th highest-paid employees. (Use OFFSET and FETCH)
SELECT * FROM Sales.employees
ORDER BY salary DESC
OFFSET 3 ROWS FETCH NEXT 5 ROWS ONLY;

-- 21. List employees hired after '2021-01-01' in alphabetical order.
SELECT * FROM Sales.employees
WHERE hire_date > '2021-01-01'
ORDER BY first_name ASC;

-- 22. Retrieve employees with a salary > 50000 and last name not starting with 'A'.
SELECT * FROM Sales.employees
WHERE salary > 50000 AND last_name NOT LIKE 'A%';

-- 23. Display employees with a salary that is not NULL.
SELECT * FROM Sales.employees
WHERE salary IS NOT NULL;

-- 24. Show employees with names containing 'e' or 'i' and a salary > 45000.
SELECT * FROM Sales.employees
WHERE (first_name LIKE '%e%' OR first_name LIKE '%i%') AND salary > 45000;
GO


-- JOIN-RELATED EXERCISES

-- 1. Create a new table named "departments"
CREATE TABLE Sales.departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100),
    manager_id INT FOREIGN KEY REFERENCES Sales.employees(employee_id)
);
GO

-- 2. Assign each employee to a department by creating a "department_id" column in "employees" and making it a foreign key
ALTER TABLE Sales.employees
ADD department_id INT FOREIGN KEY REFERENCES Sales.departments(department_id);
GO

INSERT INTO Sales.departments (department_id, department_name, manager_id) VALUES
(1, 'Engineering', 1),
(2, 'Sales', 2),
(3, 'HR', NULL);
GO

UPDATE Sales.employees SET department_id = 1 WHERE employee_id IN (1, 7, 10);
UPDATE Sales.employees SET department_id = 2 WHERE employee_id IN (2, 4, 8);
UPDATE Sales.employees SET department_id = 3 WHERE employee_id IN (5, 9);
GO

-- 3. Retrieve all employees with their department names (Use INNER JOIN)
SELECT e.first_name, e.last_name, d.department_name
FROM Sales.employees e
INNER JOIN Sales.departments d ON e.department_id = d.department_id;

-- 4. Retrieve employees who don't belong to any department (Use LEFT JOIN and check for NULL)
SELECT e.*
FROM Sales.employees e
LEFT JOIN Sales.departments d ON e.department_id = d.department_id
WHERE e.department_id IS NULL;

-- 5. Show all departments and their employee count (Use JOIN and GROUP BY)
SELECT d.department_name, COUNT(e.employee_id) AS emp_count
FROM Sales.departments d
LEFT JOIN Sales.employees e ON d.department_id = e.department_id
GROUP BY d.department_name;

-- 6. Retrieve the highest-paid employee in each department (Use JOIN and MAX(salary))
SELECT d.department_name, MAX(e.salary) AS max_salary
FROM Sales.departments d
JOIN Sales.employees e ON d.department_id = e.department_id
GROUP BY d.department_name;
GO


-- STORED PROCEDURES & TRIGGERS

-- Part 1: Create Employees table with columns: Id, FirstName, LastName, Salary
CREATE TABLE Employees (
    Id INT PRIMARY KEY IDENTITY(1,1),
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Salary DECIMAL(10, 2)
);
GO

-- 1. Create a stored procedure named GetAllEmployees that selects all rows from Employees.
CREATE PROCEDURE GetAllEmployees
AS
BEGIN
    SELECT * FROM Employees;
END;
GO

-- 2. Create a stored procedure GetHighSalaryEmployees with one input parameter @MinSalary which Select all employees with Salary > @MinSalary
CREATE PROCEDURE GetHighSalaryEmployees
    @MinSalary DECIMAL(10, 2)
AS
BEGIN
    SELECT * FROM Employees WHERE Salary > @MinSalary;
END;
GO

-- 3. Create AddEmployee SP with @FirstName, @LastName, @Salary which Insert a new row into Employees.
CREATE PROCEDURE AddEmployee
    @FirstName VARCHAR(50),
    @LastName VARCHAR(50),
    @Salary DECIMAL(10, 2)
AS
BEGIN
    INSERT INTO Employees (FirstName, LastName, Salary)
    VALUES (@FirstName, @LastName, @Salary);
END;
GO

-- Part 2: Create EmployeeLog table(Id, EmployeeId, Action, ActionDate).
CREATE TABLE EmployeeLog (
    Id INT PRIMARY KEY IDENTITY(1,1),
    EmployeeId INT,
    Action VARCHAR(50),
    ActionDate DATETIME
);
GO

-- Create AFTER INSERT Trigger which Automatically log when a new employee is added.
CREATE TRIGGER trg_AfterInsertEmployee
ON Employees
AFTER INSERT
AS
BEGIN
    INSERT INTO EmployeeLog (EmployeeId, Action, ActionDate)
    SELECT Id, 'Inserted', GETDATE() FROM inserted;
END;
