/*
TEAM NAME: Ben Verbois, Noah Day, Matthew Wilkins
TEAM MEMBERS' NAME: SQL Squirrels


Instructions
- Descriptions must reflect a business operation's need
- One query for each item (Q..) is enough. E.g.,�for�QD1: CREATE TABLE, write a DDL query to create one of your project's tables. Similar for the others.
- You must use the exact format
- Project a few attributes only unless otherwise said
- Do not change the order of the queries
*/


-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ DML QUERIES   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
--QM9.1: INNER-JOIN-QUERY WITH WHERE CLAUSE:
----Description: Return an employee's first name, position, and department name.
SELECT Emp.FirstName, Emp.Position, Dep.DepartmentName
FROM Employees AS Emp
INNER JOIN Departments AS Dep
	ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Dep.DepartmentName = 'Marketing');

--QM9.2: LEFT-OUTER-JOIN-QUERY WITH WHERE CLAUSE:
----Instruction: The query must return NULL DUE TO MISMATCHING TUPLES during the outer join:
----Description: Return the employee's first name, last name, hire date, and department name for all employees without a department.
SELECT Emp.FirstName, Emp.LastName, 
		Emp.HireDate, Dep.DepartmentName
FROM Employees AS Emp
LEFT OUTER JOIN Departments AS Dep
	ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Dep.DepartmentName IS NULL);

--QM9.3: RIGHT-OUTER-JOIN-QUERY WITH WHERE CLAUSE:
----Instruction: The query must return NULL DUE TO MISMATCHING TUPLES during the outer join:
----Description: Return the department ID and department name for all departments without any employees.
SELECT Dep.DepartmentId, Dep.DepartmentName, Emp.FirstName, Emp.LastName
FROM Employees AS Emp
RIGHT OUTER JOIN Departments AS Dep
	ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Emp.EmployeeId IS NULL);


--QM9.4: FULL-OUTER-JOIN-QUERY WITH WHERE CLAUSE:
----Instruction: The query must return NULL DUE TO MISMATCHING TUPLES from LEFT and RIGHT tables due to the outer join:
----Description: Return all employees without a department and all departments without any employees.
SELECT Emp.FirstName, Emp.LastName, Dep.DepartmentId, Dep.DepartmentName
FROM Employees AS Emp
FULL OUTER JOIN Departments AS Dep
	ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Emp.EmployeeId IS NULL) OR (Dep.DepartmentId IS NULL);


--QM10.1: AGGREGATION-JOIN-QUERY WITH GROUP BY & HAVING:
----Instruction: Must use a JOIN, WHERE, GROUP BY, and HAVING clause with an aggregate function.
----Description: Return the department ID, name, and number of employees hired after 1/1/2020 in departments with at least 2 matching employees.

SELECT Dep.DepartmentId, Dep.DepartmentName,
       COUNT(Emp.EmployeeId) AS EmployeeCount
FROM Employees AS Emp
INNER JOIN Departments AS Dep
    ON Emp.DepartmentId = Dep.DepartmentId
WHERE Emp.HireDate > '2020-01-01'
GROUP BY Dep.DepartmentId, Dep.DepartmentName
HAVING COUNT(Emp.EmployeeId) >= 2;

--QM10.2: AGGREGATION-JOIN-QUERY WITH SUB-QUERY:
----Instruction: Must use a JOIN, aggregate function, and subquery to filter the results.
----Description: Return the department name and total number of employees for departments that have employees hired after 1/1/2020.

SELECT Dep.DepartmentName,
       COUNT(Emp.EmployeeId) AS EmployeeCount
FROM Employees AS Emp
INNER JOIN Departments AS Dep
    ON Emp.DepartmentId = Dep.DepartmentId
WHERE Dep.DepartmentId IN (
    SELECT DepartmentId
    FROM Employees
    WHERE HireDate > '2020-01-01'
)
GROUP BY Dep.DepartmentId, Dep.DepartmentName;

--QM11: WITH-QUERY:
----Instruction: Must use a WITH clause to create a Common Table Expression (CTE).
----Description: Return each department's ID, name, and employee count, ordered from highest to lowest.

;WITH DepartmentSummary AS (
    SELECT Dep.DepartmentId, Dep.DepartmentName,
           COUNT(Emp.EmployeeId) AS EmployeeCount
    FROM Departments AS Dep
    LEFT JOIN Employees AS Emp
        ON Dep.DepartmentId = Emp.DepartmentId
    GROUP BY Dep.DepartmentId, Dep.DepartmentName
)
SELECT *
FROM DepartmentSummary
ORDER BY EmployeeCount DESC;




