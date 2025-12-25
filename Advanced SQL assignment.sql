-- Create database for the assignment
CREATE DATABASE IF NOT EXISTS advanced_sql;

-- Use the database
USE advanced_sql;

-- Q1. What is a Common Table Expression (CTE), and how does it improve SQL query readability?
-- A CTE is a temporary result set created using the WITH clause.
-- It improves readability by breaking complex queries into simpler logical parts.

-- Q2. Why are some views updatable while others are read-only? Explain with an example.
-- Views are updatable when they are based on a single table without JOIN, GROUP BY, or aggregates.
-- Views with aggregation or joins are read-only because rows cannot be uniquely updated.

-- Q3. What advantages do stored procedures offer compared to writing raw SQL queries repeatedly?
-- Stored procedures reduce code duplication, improve performance, enhance security,
-- and centralize business logic inside the database.

-- Q4. What is the purpose of triggers in a database? Mention one use case where a trigger is essential.
-- Triggers automatically execute on INSERT, UPDATE, or DELETE events.
-- They are essential for auditing or archiving deleted records.

-- Q5. Explain the need for data modelling and normalization when designing a database.
-- Data modelling defines data structure and relationships.
-- Normalization removes redundancy and ensures data consistency and integrity.

-- =========================================================
-- DATASET (Used for Q6–Q9)

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2)
);

INSERT INTO Products VALUES
(1, 'Keyboard', 'Electronics', 1200),
(2, 'Mouse', 'Electronics', 800),
(3, 'Chair', 'Furniture', 2500),
(4, 'Desk', 'Furniture', 5500);

CREATE TABLE Sales (
    SaleID INT PRIMARY KEY,
    ProductID INT,
    Quantity INT,
    SaleDate DATE,
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

INSERT INTO Sales VALUES
(1, 1, 4, '2024-01-05'),
(2, 2, 10, '2024-01-06'),
(3, 3, 2, '2024-01-10'),
(4, 4, 1, '2024-01-11');

-- =========================================================
-- Q6. Write a CTE to calculate the total revenue for each product
-- (Revenue = Price × Quantity), and return only products where revenue > 3000.

WITH ProductRevenue AS (
    SELECT
        p.ProductID,
        p.ProductName,
        SUM(p.Price * s.Quantity) AS Revenue
    FROM Products p
    JOIN Sales s
        ON p.ProductID = s.ProductID
    GROUP BY p.ProductID, p.ProductName
)
SELECT *
FROM ProductRevenue
WHERE Revenue > 3000;

-- Q7. Create a view named vw_CategorySummary that shows:
-- Category, TotalProducts, AveragePrice.

CREATE VIEW vw_CategorySummary AS
SELECT
    Category,
    COUNT(*) AS TotalProducts,
    AVG(Price) AS AveragePrice
FROM Products
GROUP BY Category;

-- Q8. Create an updatable view containing ProductID, ProductName, and Price.
-- Then update the price of ProductID = 1 using the view.

CREATE VIEW vw_ProductUpdate AS
SELECT ProductID, ProductName, Price
FROM Products;

UPDATE vw_ProductUpdate
SET Price = 1300
WHERE ProductID = 1;

-- Q9. Create a stored procedure that accepts a category name
-- and returns all products belonging to that category.

DELIMITER //

CREATE PROCEDURE GetProductsByCategory(IN category_name VARCHAR(50))
BEGIN
    SELECT *
    FROM Products
    WHERE Category = category_name;
END //

DELIMITER ;

-- Q10. Create an AFTER DELETE trigger on the Products table that archives deleted
-- product rows into a new table ProductArchive.
-- The archive should store ProductID, ProductName, Category, Price, and DeletedAt timestamp.

CREATE TABLE IF NOT EXISTS ProductArchive (
    ProductID INT,
    ProductName VARCHAR(100),
    Category VARCHAR(50),
    Price DECIMAL(10,2),
    DeletedAt TIMESTAMP
);

DELIMITER //

CREATE TRIGGER trg_after_delete_products
AFTER DELETE ON Products
FOR EACH ROW
BEGIN
    INSERT INTO ProductArchive
        (ProductID, ProductName, Category, Price, DeletedAt)
    VALUES
        (OLD.ProductID, OLD.ProductName, OLD.Category, OLD.Price, NOW());
END //

DELIMITER ;
