-- 1. Convert DataTypes and Concatenate
---------------------------------------

-- CAST: changes a value’s data type so it can be used correctly in a query.
SELECT CustomerID,
        Lastname,   
        CAST(CustomerID AS VARCHAR) + ':' + LastName AS NewName1
FROM SalesLT.Customer

-- CONCAT: oins values together, and it will implicitly convert non-strings (like numbers, dates) into strings before joining.
SELECT CustomerID, 
        Lastname, 
       CONCAT(CustomerID, ':', LastName) AS NewName2
FROM SalesLT.Customer

-- CONCAT_WS: joins multiple values into one string using a specified separator
SELECT CustomerID, 
        Lastname, 
       CONCAT_WS(':', CustomerID, FirstName, Lastname) AS NewName3
FROM SalesLT.Customer

--2. Handle NULL value
----------------------

SELECT CustomerID, 
        FirstName, 
        MiddleName
        LastName, 
        FirstName + MiddleName + LastName AS FullName
FROM SalesLT.Customer
-- Several result of this will return NULL since we are working with severall NUll value

-- Replace NUll Value
-- ISNULL(column_name, new_value) returns the replacement value when the input is NULL; otherwise it returns the input.
SELECT CustomerID, 
        FirstName, 
        MiddleName
        LastName, 
        CONCAT_WS(' ', FirstName, ISNULL(MiddleName, '-'), LastName) AS FullName
FROM SalesLT.Customer

--COALESCE evaluates values left to right and returns the first one that is not NULL.
SELECT  FirstName, 
        MiddleName,
        LastName, 
        COALESCE(MiddleName, LastName) AS FullName
FROM SalesLT.Customer

-- 3.String Function: Practice processing string data
------------------------------------------------------

-- LEN(), TRIM(), LEFT(), RIGHT()
SELECT CustomerID, 
        CompanyName,
        LEN(CompanyName) AS CompanyNameLength,
        TRIM(CompanyName) AS TrimmedCompanyName,
        RIGHT(CompanyName, 6) As CompanyNameRight6,
        LEFT(CompanyName, 6) As ComoanyNameLeft6
FROM SalesLT.Customer

--CHARINDEX(): returns the starting position of a substring within a string. If the substring is not found, it returns 0.
SELECT customerID,
        CompanyName,
        CHARINDEX('b', CompanyName) AS First_b_position,
        CHARINDEX('b', CompanyName, CHARINDEX('b', CompanyName) + 1) AS Second_b_position
FROM SalesLT.Customer

--SUBSTRING extracts a portion of a string starting at a specified position for a given length.
SELECT customerID,
        CompanyName,
        SUBSTRING(CompanyName, 3, 4) AS NewString,
        REVERSE(CompanyName) AS ReversedCompanyName
FROM SalesLT.Customer

-- REPLACE substitutes all occurrences of a specified substring with another substring in a string.

SELECT CustomerID,
        CompanyName,
        REPLACE(CompanyName, 'Bike', 'Car') AS NewCompanyName
FROM SalesLT.Customer

------------------------EXCERCISE----------------------------
-- Exercise:  Extract the first and last name of the salesperson from the SalesPerson column.

SELECT CustomerID,
        SalesPerson
FROM SalesLT.Customer

-- Analyze: all the sales person start with "adventure-works\" => use SUBSTRING, RIGHT AND REPLACE

SELECT CustomerID, 
        SalesPerson,
        RIGHT(SalesPerson, LEN(SalesPerson) -  CHARINDEX('\', SalesPerson)) as SalePerson1,
        REPLACE(SalesPerson, 'adventure-works\', '') AS SaleName2,
        SUBSTRING(SalesPerson, CHARINDEX('\', SalesPerson)+1, 100) AS SaleName3
FROM SalesLT.Customer

---------------------------------------------------------------

-- 4. Practice processing data Datetime
---------------------------------------
SELECT ProductID,
        SellStartDate,
        YEAR(SellStartDate) AS [Year],
        MONTH(SellStartDate) AS [Month],
        DAY(SellStartDate) AS [Day]
FROM SalesLT.Product

--DATEPART returns a specific part (such as year, month, or day) from a date or datetime value.
SELECT ProductID,
        SellStartDate,
        DATEPART(week, SellStartDate) AS WeekNumber,
        CURRENT_TIMESTAMP AS CurrentTime,
        DATEDIFF(Year, SellStartDate, CURRENT_TIMESTAMP) AS YearDifferent
FROM SalesLT.Product

-- FORMAT() *FOR TIME : Time format defines how time values are displayed (for example, HH:MM:SS), and the returned value is a string.
SELECT ProductID,
        SellStartDate,
        FORMAT(SellStartDate, 'yyyy.MM.dd') AS formated_time 
FROM SalesLT.Product
       
-- 5. LOGICAL FUNCTION 
---------------------------------------
-- Exercise (Logical Functions): Calculate the number of years from the start date to the end date; if the end date is missing, use the current date as the end date.

SELECT ProductID,
        SellStartDate,
        SellEndDate,
        DATEDIFF(year, SellStartDate, ISNULL(SellEndDate, CURRENT_TIMESTAMP)) AS DateDifferent1,
        CASE 
            WHEN SellEndDate IS NULL THEN DATEDIFF(Year, SellStartDate, CURRENT_TIMESTAMP)
            ELSE DATEDIFF(Year, SellStartDate, SellEndDate)
            END AS DateDifferent2
FROM SalesLT.Product
 
 -------------------------------------------------

-- II. JOIN AND UNION

---------------------------------------------------

-- 1. JOIN

-- INNER JOIN 

-- Exercise 1: Extract customer information along with their address ID (include only customers who have an address).
-- Step 1: Determine the necessary data tables.
SELECT TOP 2 * FROM SalesLT.Customer -- 847 rows
SELECT TOP 2 * FROM SalesLT.CustomerAddress -- 417 rows

-- Step 2: Define related column: CustomerID

-- Step 3: Define the JOIN method: INNER JOIN 
SELECT *
FROM SalesLT.Customer AS cus -- 847 rows
INNER JOIN SalesLT.CustomerAddress as cusadd -- 417 rows
ON cus.CustomerID = cusadd.CustomerID
/* The result is 417 rows, which means:
- The result includes all rows from CustomerAddress that have a matching Customer in Customer.
- Each address belongs to exactly one customer.
*/

-- Exercise 2 : Extract all the customer information and their addressID (if available)
-- Step1 : Define the necessary data tables : 
SELECT TOP 2 * FROM SalesLT.Customer -- 847 rows
SELECT TOP 2 * FROM SalesLT.CustomerAddress -- 417 rows

-- Step 2: Define related column: CustomerID

-- Step 3: Define the JOIN method: LEFT JOIN 
SELECT cus.CustomerID, 
        cusadd.CustomerID, 
        cus.FirstName, 
        cus.LastName, 
        cus.CompanyName,
        cusadd.AddressID,
        cusadd.AddressType
FROM SalesLT.Customer AS cus -- 847 rows
LEFT JOIN SalesLT.CustomerAddress as cusadd -- 417 rows
    ON cus.CustomerID = cusadd.CustomerID

/* The result is 857 rows, which means:
- there are customer that have more than 1 address (about 10 customers)
*/

-- Excercise 3: Extract customer and order information, then exclude customers without orders and orders that have no associated customer.

-- Step 1: Define table 

 SELECT TOP 2 * FROM SalesLT.Customer -- 847 rows 
 SELECT TOP 2 * FROM SalesLT.SalesOrderHeader 
-- Step 2: CustomerID 

-- Step 3: FULL JOIN 
SELECT * 
FROM SalesLT.Customer AS cus
FULL JOIN SalesLT.SalesOrderHeader AS saleheader
    ON cus.CustomerID = saleheader.CustomerID 
WHERE saleheader.SalesOrderID IS NOT NULL -- 32 rows 
/*
Even though the dataset contains 847 customers, only customers who have placed at least one order appear in the query result.
*/

