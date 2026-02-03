 -- Q.1. What is a Common Table Expression (CTE), and how does it improve SQL query readability?
 
-- ans- A Common Table Expression (CTE) is a temporary, named result set that you can reference within a SQL statement.
 -- It’s defined using the WITH keyword, followed by the query that produces the result set. 
 -- Think of it as a way to create a "virtual table" that exists only for the duration of the query.
 
 
 -- Q.2. Why are some views updatable while others are read-only? Explain with an example
 
 -- ans- In SQL, a view is essentially a saved query that acts like a virtual table.
 -- Whether a view is updatable (you can run INSERT, UPDATE, or DELETE on it) or read-only depends on how the view is defined
 
 -- EXAMPLE-
CREATE VIEW SalesSummary AS
SELECT region, SUM(sales) AS total_sales
FROM Orders
GROUP BY region;

-- This view is read-only:
UPDATE SalesSummary
SET total_sales = 50000
WHERE region = 'East';  --  Not allowed


-- Q.3.What advantages do stored procedures offer compared to writing raw SQL queries repeatedly?

-- ans-Advantages of Stored Procedures over Raw SQL Queries
-- 1. Performance
--  Stored procedures are compiled and cached by the database engine.
-- Execution plans are reused, reducing overhead compared to parsing raw SQL each time.
-- Example:
CREATE PROCEDURE GetEmployeeByDept @DeptName NVARCHAR(50)
AS
BEGIN
    SELECT emp_id, emp_name
    FROM Employees
    WHERE department = @DeptName;
END;



-- Q.4. What is the purpose of triggers in a database? Mention one use case where a trigger is essential

-- ans- Purpose of Triggers in a Database
-- A trigger is a special type of stored procedure that automatically executes in response to certain events on a table or view (such as INSERT, UPDATE, or DELETE). 
-- They are used to enforce rules, maintain data integrity, and automate tasks without requiring explicit calls from applications.

-- key Purposes of Triggers
-- Data Integrity: Ensure that changes to data follow business rules.
-- Auditing: Automatically log changes for accountability.
-- Cascading Actions: Perform related updates/deletes in other tables.
-- Automation: Execute predefined logic without manual intervention.


-- Q.5. Explain the need for data modelling and normalization when designing a database.

-- ans- The Need for Data Modelling and Normalization in Database Design
-- When designing a database, two critical steps—data modelling and normalization—ensure that the system is efficient, consistent, and scalable.

-- 1. Data Modelling:

-- Data modelling is the process of visually and logically representing how data will be stored, accessed, and related.
-- Purpose:
-- Provides a clear blueprint before implementation.
-- Defines entities (tables), attributes (columns), and relationships (primary/foreign keys).
-- Helps stakeholders understand the structure and flow of data.
-- Benefits:
-- Reduces ambiguity in design.
-- Ensures alignment with business rules.
-- Makes future modifications easier.
-- Example:
-- In a university database, data modelling would define entities like Students, Courses, and Enrollments, and show that each student can enroll in multiple courses (many-to-many relationship).

-- 2. Normalization:

-- Normalization is the process of organizing data into structured tables to reduce redundancy and improve integrity. It involves applying rules (normal forms) to break down data into smaller, related tables.
-- Purpose:
-- Eliminates duplicate data.
-- Ensures consistency (no conflicting values).
-- Simplifies updates and maintenance.
-- Benefits:
-- Saves storage space.
-- Prevents anomalies during INSERT, UPDATE, or DELETE.
-- Improves query accuracy.

use myassdatabase;

create table products(
productid int primary key,
productname varchar(100),
category varchar(50),
price decimal(10,2)
);
insert into products values
(1,'keyboard','electronics',1200),
(2,'mouse','electronics',800),
(3,'chair','furniture',2500),
(4,'desk','furniture',5500);

create table sales(
saleid int primary key,
productid int,
quantity int,
saledate date,
foreign key (productid) references products(productid)
);
insert  sales values
(1,1,4,'2024-01-05'),
(2,2,10,'2024-01-06'),
(3,3,2,'2024-01-10'),
(4,4,1,'2024-01-11');


-- Q.6.Write a CTE to calculate the total revenue for each product
-- (Revenues = Price × Quantity), and return only products where  revenue > 3000.

-- ans- 
WITH ProductRevenue AS (
    SELECT 
        p.ProductID,
        p.ProductName,
        SUM(p.Price * s.Quantity) AS Revenue
    FROM Products p
    INNER JOIN sales s
        ON p.ProductID = s.ProductID
    GROUP BY p.ProductID, p.ProductName
)
SELECT 
    ProductID,
    ProductName,
    Revenue
FROM ProductRevenue
WHERE Revenue > 3000;

-- Q.7. Create a view named vw_categorysummary that shows:Category, TotalProducts, AveragePrice

-- ans-

CREATE VIEW vw_categorysummary AS
SELECT 
    p.Category,
    SUM(p.Price * s.Quantity) AS TotalRevenue
FROM Products p
INNER JOIN sales s
    ON p.ProductID = s.ProductID
GROUP BY p.Category;


-- Q.8.. Create an updatable view containing ProductID, ProductName, and Price.Then update the price of ProductID = 1 using the view.

CREATE VIEW vw_productinfo AS
SELECT 
    ProductID,
    ProductName,
    Price
FROM Products;
UPDATE vw_productinfo
SET Price = 1500
WHERE ProductID = 1;
SELECT * FROM vw_productinfo;

-- Q.9. Create a stored procedure that accepts a category name and returns all products belonging to that category.

DELIMITER $$
CREATE PROCEDURE GetProductsByCategory(IN CategoryName VARCHAR(50))
BEGIN
    SELECT 
        ProductID,
        ProductName,
        Price
    FROM Products
    WHERE Category = CategoryName;
END$$

DELIMITER ;
CALL GetProductsByCategory('electronics');

-- Q.10. Create an AFTER DELETE trigger on the products table that archives deleted product rows into a new
-- productarchive. The archive should store ProductID, ProductName, Category, Price, and DeletedAt
-- timestamp.

CREATE TABLE ProductArchive (
    ProductID INT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    DeletedAt DATETIME
);

DELIMITER //

CREATE TRIGGER trg_AfterDeleteProduct
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO ProductArchive (ProductID, ProductName, Category, Price, DeletedAt)
    VALUES (OLD.ProductID, OLD.ProductName, OLD.Category, OLD.Price, NOW());
END//

DELIMITER ;


