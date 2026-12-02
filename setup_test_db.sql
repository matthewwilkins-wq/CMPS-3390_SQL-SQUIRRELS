/*
SETUP SCRIPT - NOT PART OF THE SUBMISSION
Run this once before running Queries.sql.

It creates a separate database, SQLSquirrelTest, filled with a copy of the
real data from SQLSquirrelStore. Queries.sql then runs against SQLSquirrelTest,
so its CREATE / DELETE / constraint changes never touch SQLSquirrelStore
(which stays matching Tables.xlsx and the .bak).

Employees is NOT copied as a table: QD1 creates it. Its rows are staged in
EmployeesSeed, and the line right after QD1 loads them.

Running this again wipes SQLSquirrelTest and starts fresh.
*/

USE master;
GO

IF DB_ID('SQLSquirrelTest') IS NOT NULL
BEGIN
    ALTER DATABASE SQLSquirrelTest SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SQLSquirrelTest;
END
GO

CREATE DATABASE SQLSquirrelTest;
GO

USE SQLSquirrelTest;
GO

-- Copy the real data (SELECT * skips the hidden ledger columns)
SELECT * INTO dbo.Departments         FROM SQLSquirrelStore.dbo.Departments;
SELECT * INTO dbo.Suppliers           FROM SQLSquirrelStore.dbo.Suppliers;
SELECT * INTO dbo.Customers           FROM SQLSquirrelStore.dbo.Customers;
SELECT * INTO dbo.Products            FROM SQLSquirrelStore.dbo.Products;
SELECT * INTO dbo.Transactions        FROM SQLSquirrelStore.dbo.Transactions;
SELECT * INTO dbo.TransactionProducts FROM SQLSquirrelStore.dbo.TransactionProducts;
SELECT * INTO dbo.EmployeesSeed       FROM SQLSquirrelStore.dbo.Employees;

-- Departments needs a primary key so QD4's foreign key can reference it
ALTER TABLE dbo.Departments ADD CONSTRAINT PK_Departments PRIMARY KEY (DepartmentId);
GO

-- Quick check: should show 7 departments and 10 staged employees
SELECT (SELECT COUNT(*) FROM dbo.Departments)   AS Departments,
       (SELECT COUNT(*) FROM dbo.EmployeesSeed) AS EmployeesSeed;
