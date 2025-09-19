/* ----------------------------------------------------------
   Question 1 – Achieve 1NF
   Split the comma-separated product lists into one row per
   (OrderID, CustomerName, single Product).
----------------------------------------------------------*/
CREATE TABLE IF NOT EXISTS ProductDetail (
    OrderID       INT,
    CustomerName  VARCHAR(100),
    Products      VARCHAR(255),
    PRIMARY KEY (OrderID, Products)   
);

INSERT INTO ProductDetail VALUES
(101, 'John Doe',   'Laptop, Mouse'),
(102, 'Jane Smith', 'Tablet, Keyboard, Mouse'),
(103, 'Emily Clark','Phone');


CREATE TABLE ProductDetail_1NF AS
SELECT
    OrderID,
    CustomerName,
    TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(Products, ',', n), ',', -1)) AS Product
FROM (
    SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3   -- expand as needed
) AS numbers
JOIN ProductDetail
  ON n <= 1 + LENGTH(Products) - LENGTH(REPLACE(Products, ',', ''));

/* ----------------------------------------------------------
   Question 2 – Achieve 2NF
   1. Move CustomerName into its own table (Orders).
   2. Keep only OrderID, Product, Quantity in OrderDetails.
----------------------------------------------------------*/
-- 2a. New table for Order → Customer
CREATE TABLE Orders (
    OrderID       INT PRIMARY KEY,
    CustomerName  VARCHAR(100) NOT NULL
);

INSERT INTO Orders (OrderID, CustomerName)
SELECT DISTINCT OrderID, CustomerName
FROM   OrderDetails;

-- 2b. Clean version of OrderDetails (no CustomerName)
CREATE TABLE OrderDetails_2NF (
    OrderID  INT,
    Product  VARCHAR(100),
    Quantity INT,
    PRIMARY KEY (OrderID, Product)   -- composite PK
);

INSERT INTO OrderDetails_2NF (OrderID, Product, Quantity)
SELECT OrderID, Product, Quantity
FROM   OrderDetails;

-- (Optional) drop the old table once you verify the data
-- DROP TABLE OrderDetails;