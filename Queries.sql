/*
TEAM NAME: SQL Squirrels
TEAM MEMBERS' NAME: Ben Verbois, Matthew Wilkins, Noah Day


Instructions
- Descriptions must reflect a business operation's need
- One query for each item (Q..) is enough. E.g., for QD1: CREATE TABLE, write a DDL query to create one of your project's tables. Similar for the others.
- You must use the exact format
- Project a few attributes only unless otherwise said
- Do not change the order of the queries
*/

-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ DDL QUERIES   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

--QD1: CREATE TABLE ...
CREATE TABLE Employees (
    EmployeeId VARCHAR(10) NOT NULL,
    FirstName VARCHAR(32) NOT NULL,
    LastName VARCHAR(32) NOT NULL,
    SSN CHAR(9) NOT NULL,
    Position VARCHAR(64) NOT NULL,
    HireDate DATE NOT NULL DEFAULT GETDATE(),
    DepartmentId INT,

    PRIMARY KEY (EmployeeId)
)

--INSERT INTO Employees TABLE (needed for DML tests)
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, DepartmentId) VALUES
('EMP1', 'Alice', 'Test', '111111111', 'Marketing Coordinator', 111),
('EMP2', 'Bob', 'Test', '222222222', 'Marketing Coordinator', 111),
('EMP3', 'Carl', 'Test', '333333333', 'Cashier', 666),
('EMP4', 'Dana', 'Test', '444444444', 'Stock Clerk', 222),
('EMP5', 'Evan', 'Test', '555555555', 'Store Manager', 777);

--CREATE Departments TABLE (needed for foreign keys & DML tests)
CREATE TABLE Departments (
    DepartmentId    INT          NOT NULL PRIMARY KEY,
    DepartmentName  VARCHAR(50)  NOT NULL
);

--INSERT INTO Departments TABLE (needed for foreign keys & DML tests)
INSERT INTO Departments (DepartmentId, DepartmentName) VALUES
(111, 'Marketing'), (222, 'Electronics'), (333, 'Toys'), (444, 'Clothing'),
(555, 'Furniture'), (666, 'Checkout'), (777, 'Management');

--QD2: ALTER TABLE ...
----Description: Change Employees.LastName to have a maximum size of 64
ALTER TABLE Employees ALTER COLUMN LastName VARCHAR(64) NOT NULL;

--QD3: ADD "CHECK" CONSTRAINT:
----Description: Check that Employees.FirstName only contains letters.
ALTER TABLE Employees
ADD CONSTRAINT CK_FirstName_Letters
CHECK (FirstName NOT LIKE '%[^a-zA-Z]%');

--QD4: ADD FK CONSTRAINT(S) TO THE TABLE
----Description: Every employee must work in a department that exists. If a department
----gets deleted, its employees are not removed, they are moved to the default
----Management department (777) until they are reassigned. If a department's ID
----changes, its employees' records follow it automatically.
ALTER TABLE Employees
ADD CONSTRAINT DF_Employees_DepartmentId DEFAULT 777 FOR DepartmentId;

ALTER TABLE Employees
ADD CONSTRAINT FK_Employees_Departments
    FOREIGN KEY (DepartmentId) REFERENCES Departments (DepartmentId)
    ON DELETE SET DEFAULT
    ON UPDATE CASCADE;

GO
--QD5: Create TRIGGER ...
----Description: Prevent future hire dates
CREATE TRIGGER trg_EmployeeHireDate
ON dbo.Employees
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE HireDate > GETDATE()
    )
    BEGIN
        ;THROW 50001, 'Hire date cannot be in the future.',1;
    END
END;
GO


-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ DML QUERIES   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


--QM1.1: A TEST QUERY FOR THE TRIGGER CREATED in QD5:
----Description: Tests that employees cannot have future hire dates
INSERT INTO Employees (
    EmployeeId,
    FirstName,
    LastName,
    SSN,
    Position,
    HireDate,
    DepartmentId
)
VALUES (
    'TEST001',
    'Matthew',
    'Wilkins',
    '123456789',
    'Sales Associate',
    DATEADD(DAY, 1, GETDATE()),
    NULL
);


--QM1.2: A TEST QUERY FOR THE "CHECK" CONSTRAINT DEFINED in QD3:
----Description: HR accidentally types a number into a new cashier's first name
----("J0hn" with a zero). The CHECK constraint will reject the insert.
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, DepartmentId)
VALUES ('EMP11', 'J0hn', 'Test', '123456789', 'Cashier', 666);

----"John Test" is a will pass the constraint validation.
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, DepartmentId)
VALUES ('EMP11', 'John', 'Test', '123456789', 'Cashier', 666);

--QM1.3: A TEST QUERY FOR THE FK CONSTRAINT DEFINED in QD4:
----Description: The store closes the Marketing department (111).
----Its employees are kept, and the FK's ON DELETE SET DEFAULT action
----moves them to the Management department (777).
SELECT EmployeeId, FirstName, LastName, Position, DepartmentId
FROM Employees
WHERE DepartmentId IN (111, 777);

DELETE FROM Departments
WHERE DepartmentId = 111;

SELECT EmployeeId, FirstName, LastName, Position, DepartmentId
FROM Employees
WHERE DepartmentId IN (111, 777);

--QM2: INSERT DATA:
----Description: Create a new employee and assign them to a Department.
INSERT INTO Employees 
  (EmployeeId, FirstName, LastName, SSN, Position, HireDate, DepartmentId)
VALUES 
  ('EMP4', 'Merlina', 'Krysztofowicz', '333333333', 'Stock Clerk', '2/21/2021', 222);

--QM3: UPDATE DATA:
----Description: Update Employee 'EMP4' to change their position to 'Sales Associate'.

SELECT *
FROM Employees

UPDATE Employees
SET Position = 'Sales Associate'
WHERE EmployeeId = 'EMP4';

--QM4: DELETE DATA:
----Description: Delete the employee with Id 'EMP4' from the Employees table.

DELETE FROM Employees
WHERE EmployeeId = 'EMP4';

SELECT *
FROM Employees
WHERE EmployeeId = 'EMP4';

--QM5: QUERY DATA WITH WHERE CLAUSE:
----Description: Retrieve the employee with Id 'EMP4' and all employees
----hired after 1/1/2020 that work in department 111.

SELECT *
FROM Employees
WHERE (EmployeeId = 'EMP4') OR 
      ( (DepartmentId = 111) AND
        (HireDate > '1/1/2020') 
      );


--QM6.1: QUERY DATA WITH 'SUB-QUERY IN WHERE CLAUSE':
----Description: Retrieve EMP4 and employees in department 111 hired after 1/1/2020 using a subquery.

SELECT *
FROM Employees
WHERE EmployeeId = 'EMP4'
OR EmployeeId IN (
    SELECT EmployeeId
    FROM Employees
    WHERE DepartmentId = 111
    AND HireDate > '2020-01-01'
);

--QM6.2: QUERY DATA WITH SUB-QUERY IN FROM CLAUSE:
----Description: Retrieve the FirstName and DepartmentId of all 
----employees with a non-null DepartmentId equal to 111.

SELECT EMPS.FirstName, EMPS.DepartmentId
FROM (SELECT * FROM Employees WHERE DepartmentId IS NOT NULL) AS EMPS
WHERE (EMPS.DepartmentId = 111);

--QM6.3: QUERY DATA WITH 'SUB-QUERY IN SELECT CLAUSE':
----Description: Retrieves the employees names and the department
----they work in for employees hired since 2015.

SELECT E.FirstName, E.LastName, E.Position,
       (SELECT D.DepartmentName FROM Departments D WHERE D.DepartmentId = E.DepartmentId) AS DepartmentName
FROM Employees E
WHERE E.HireDate >= '2015-01-01';


--QM7: QUERY DATA WITH EXCEPT:
----Description: Retrieve the DepartmentId for all Departments which do not 
----have any employees.
SELECT DepartmentId FROM Departments
EXCEPT
SELECT DepartmentId FROM Employees

--QM8.1: QUERY DATA WITH ANY/SOME:
----Description: Retrieves a list of departments that currently
----have staff in them, meaning at least one employee works in them.

SELECT DepartmentId, DepartmentName
FROM Departments
WHERE DepartmentId = ANY (SELECT DepartmentId FROM Employees);


--QM8.2: QUERY DATA WITH ALL in front of a sub-query:
----Description: Retrieves the longest working employee:
----the one hired on or before every other employee.

SELECT FirstName, LastName, Position, HireDate
FROM Employees
WHERE HireDate <= ALL (SELECT HireDate FROM Employees);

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
