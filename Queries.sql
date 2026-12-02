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
/*
Instructions:
- Must define PK
- Must define a default value as needed
*/
----Description: Create the Employees table so the store can keep a record of every staff member.
----If no hire date is given, the employee's hire date defaults to today.
CREATE TABLE Employees (
    EmployeeId   VARCHAR(10) NOT NULL,
    FirstName    VARCHAR(32) NOT NULL,
    LastName     VARCHAR(32) NOT NULL,
    SSN          CHAR(9)     NOT NULL,
    Position     VARCHAR(64) NOT NULL,
    HireDate     DATE        NOT NULL DEFAULT GETDATE(),
    DepartmentId INT,

    PRIMARY KEY (EmployeeId)
);

--Load the store's existing employees into the new table
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, HireDate, DepartmentId)
SELECT EmployeeId, FirstName, LastName, SSN, Position, HireDate, DepartmentId
FROM EmployeesSeed;


--QD2: ALTER TABLE ...
----Description: Some employees have long last names, so increase the
----maximum size of Employees.LastName from 32 to 64 characters.
ALTER TABLE Employees ALTER COLUMN LastName VARCHAR(64) NOT NULL;



--QD3: ADD "CHECK" CONSTRAINT:
----Description: Prevent typos in employee records by making sure an
----employee's first name only contains letters.
ALTER TABLE Employees
ADD CONSTRAINT CK_FirstName_Letters
CHECK (FirstName NOT LIKE '%[^a-zA-Z]%');


--QD4: ADD FK CONSTRAINT(S) TO THE TABLE
/*
Instructions:
- Must define action
- At least one of the FKs must utilize the default value
*/
----Description: Every employee must work in a department that exists. If a department
----gets closed, its employees are not removed; they are moved to the default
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
----Description: An employee cannot be hired in the future, so reject any new or
----changed employee record whose hire date is after today.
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
        ;THROW 50001, 'Hire date cannot be in the future.', 1;
    END
END;
GO



-- ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~ DML QUERIES   ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


--QM1.1: A TEST QUERY FOR THE TRIGGER CREATED in QD5:
----Description: HR tries to enter a new sales associate with tomorrow's date as the
----hire date. The trigger rejects the record because hire dates cannot be in the future.
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, HireDate, DepartmentId)
VALUES ('TEST001', 'Matthew', 'Wilkins', '123456789', 'Sales Associate',
        DATEADD(DAY, 1, GETDATE()), 222);
GO


--QM1.2: A TEST QUERY FOR THE "CHECK" CONSTRAINT DEFINED in QD3:
----Description: HR accidentally types a number into a new cashier's first name
----("J0hn" with a zero). The CHECK constraint rejects the insert.
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, DepartmentId)
VALUES ('EMP11', 'J0hn', 'Test', '123456789', 'Cashier', 333);

----With the typo fixed ("John"), the record passes the CHECK constraint and is added.
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, DepartmentId)
VALUES ('EMP11', 'John', 'Test', '123456789', 'Cashier', 333);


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
----Description: The store hires a new stock clerk and assigns her to the Electronics department.
INSERT INTO Employees (EmployeeId, FirstName, LastName, SSN, Position, HireDate, DepartmentId)
VALUES ('EMP12', 'Rosalind', 'Hargrove', 'XXXXXXXXX', 'Stock Clerk', '2025-03-10', 222);

SELECT EmployeeId, FirstName, LastName, Position, HireDate, DepartmentId
FROM Employees
WHERE EmployeeId = 'EMP12';


--QM3: UPDATE DATA:
----Description: The new stock clerk (EMP12) is promoted to Sales Associate.
SELECT EmployeeId, FirstName, LastName, Position
FROM Employees
WHERE EmployeeId = 'EMP12';

UPDATE Employees
SET Position = 'Sales Associate'
WHERE EmployeeId = 'EMP12';

SELECT EmployeeId, FirstName, LastName, Position
FROM Employees
WHERE EmployeeId = 'EMP12';


--QM4: DELETE DATA:
----Description: Employee EMP12 leaves the company, so her record is removed.
DELETE FROM Employees
WHERE EmployeeId = 'EMP12';

SELECT EmployeeId, FirstName, LastName, Position
FROM Employees
WHERE EmployeeId = 'EMP12';



--QM5: QUERY DATA WITH WHERE CLAUSE:
----Description: For a front-register training session, list the Store Manager
----and every cashier hired since the start of 2020.

SELECT EmployeeId, FirstName, LastName, Position, HireDate
FROM Employees
WHERE (Position = 'Store Manager') OR
      ( (Position = 'Cashier') AND
        (HireDate >= '2020-01-01')
      );


--QM6.1: QUERY DATA WITH 'SUB-QUERY IN WHERE CLAUSE':
----Description: To review the store's return process, list every employee
----who has processed at least one refund.

SELECT EmployeeId, FirstName, LastName, Position
FROM Employees
WHERE EmployeeId IN (SELECT EmployeeId FROM Transactions WHERE Type = 'Refund');

--QM6.2: QUERY DATA WITH SUB-QUERY IN FROM CLAUSE:
----Description: List the staff now assigned to the Management department (777),
----including those moved there when Marketing closed.

SELECT EMPS.FirstName, EMPS.LastName, EMPS.Position, EMPS.DepartmentId
FROM (SELECT FirstName, LastName, Position, DepartmentId FROM Employees WHERE DepartmentId IS NOT NULL) AS EMPS
WHERE (EMPS.DepartmentId = 777);



--QM6.3: QUERY DATA WITH 'SUB-QUERY IN SELECT CLAUSE':
----Description: For a staff directory, list each employee hired since 2015
----with the name of the department they work in.

SELECT E.FirstName, E.LastName, E.Position,
       (SELECT D.DepartmentName FROM Departments D WHERE D.DepartmentId = E.DepartmentId) AS DepartmentName
FROM Employees E
WHERE E.HireDate >= '2015-01-01';


--QM7: QUERY DATA WITH EXCEPT:
----Description: Find departments that have no employees, so the store knows
----where it still needs to hire.
SELECT DepartmentId FROM Departments
EXCEPT
SELECT DepartmentId FROM Employees;


--QM8.1: QUERY DATA WITH ANY/SOME:
----Description: List the departments that currently have staff,
----meaning at least one employee works in them.
SELECT DepartmentId, DepartmentName
FROM Departments
WHERE DepartmentId = ANY (SELECT DepartmentId FROM Employees);


--QM8.2: QUERY DATA WITH ALL in front of a sub-query:
----Description: For a service award, find the longest-working employee:
----the one hired on or before every other employee.
SELECT FirstName, LastName, Position, HireDate
FROM Employees
WHERE HireDate <= ALL (SELECT HireDate FROM Employees);


--QM9.1: INNER-JOIN-QUERY WITH WHERE CLAUSE:
----Description: List the staff working in the Toys department, with their positions.
SELECT Emp.FirstName, Emp.Position, Dep.DepartmentName
FROM Employees AS Emp
INNER JOIN Departments AS Dep
    ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Dep.DepartmentName = 'Toys');


--QM9.2: LEFT-OUTER-JOIN-QUERY WITH WHERE CLAUSE:
----Instruction: The query must return NULL DUE TO MISMATCHING TUPLES during the outer join:
----Description: Find employees who are not assigned to any department,
----so they can be given one.
SELECT Emp.FirstName, Emp.LastName, Emp.HireDate, Dep.DepartmentName
FROM Employees AS Emp
LEFT OUTER JOIN Departments AS Dep
    ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Dep.DepartmentName IS NULL);


--QM9.3: RIGHT-OUTER-JOIN-QUERY WITH WHERE CLAUSE:
----Instruction: The query must return NULL DUE TO MISMATCHING TUPLES during the outer join:
----Description: Find departments that have no employees, so the store knows
----which departments still need staff.
SELECT Dep.DepartmentId, Dep.DepartmentName, Emp.FirstName, Emp.LastName
FROM Employees AS Emp
RIGHT OUTER JOIN Departments AS Dep
    ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Emp.EmployeeId IS NULL);


--QM9.4: FULL-OUTER-JOIN-QUERY WITH WHERE CLAUSE:
----Instruction: The query must return NULL DUE TO MISMATCHING TUPLES from LEFT and RIGHT tables due to the outer join:
----Description: In one staffing report, list all employees without a department
----and all departments without any employees.
SELECT Emp.FirstName, Emp.LastName, Dep.DepartmentId, Dep.DepartmentName
FROM Employees AS Emp
FULL OUTER JOIN Departments AS Dep
    ON Emp.DepartmentId = Dep.DepartmentId
WHERE (Emp.EmployeeId IS NULL) OR (Dep.DepartmentId IS NULL);


--QM10.1: AGGREGATION-JOIN-QUERY WITH GROUP BY & HAVING:
----Description: To pick mentors for new hires, find departments that have at least
----two long-time employees (hired before 2020), with how many each has.

SELECT Dep.DepartmentId, Dep.DepartmentName,
       COUNT(Emp.EmployeeId) AS EmployeeCount
FROM Employees AS Emp
INNER JOIN Departments AS Dep
    ON Emp.DepartmentId = Dep.DepartmentId
WHERE Emp.HireDate < '2020-01-01'
GROUP BY Dep.DepartmentId, Dep.DepartmentName
HAVING COUNT(Emp.EmployeeId) >= 2;

--QM10.2: AGGREGATION-JOIN-QUERY WITH SUB-QUERY:
----Description: For departments that have hired anyone since 2020, show the
----department name and its total number of employees.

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
----Description: Show how many employees each department has, from most to
----fewest, so management can see where staff are concentrated.

;WITH DepartmentSummary AS (
    SELECT Dep.DepartmentId, Dep.DepartmentName,
           COUNT(Emp.EmployeeId) AS EmployeeCount
    FROM Departments AS Dep
    LEFT JOIN Employees AS Emp
        ON Dep.DepartmentId = Emp.DepartmentId
    GROUP BY Dep.DepartmentId, Dep.DepartmentName
)
SELECT DepartmentId, DepartmentName, EmployeeCount
FROM DepartmentSummary
ORDER BY EmployeeCount DESC;
