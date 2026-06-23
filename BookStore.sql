-- ==============================================================================
-- TASK 1: Design the database schema
-- ==============================================================================

CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL
);

CREATE TABLE Authors (
    AuthorID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL
);

CREATE TABLE Books (
    BookID INT IDENTITY(1,1) PRIMARY KEY,
    Title VARCHAR(255) NOT NULL,
    AuthorID INT FOREIGN KEY REFERENCES Authors(AuthorID),
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID),
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    Stock INT NOT NULL CHECK (Stock >= 0)
);

CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName VARCHAR(100) NOT NULL,
    LastName VARCHAR(100) NOT NULL,
    Email VARCHAR(255) NOT NULL UNIQUE,
    City VARCHAR(100) NOT NULL
);

CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT FOREIGN KEY REFERENCES Customers(CustomerID) ON DELETE SET NULL,
    OrderDate DATETIME DEFAULT GETDATE() NOT NULL
);

CREATE TABLE OrderItem (
    OrderItemID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL FOREIGN KEY REFERENCES Orders(OrderID) ON DELETE CASCADE,
    BookID INT FOREIGN KEY REFERENCES Books(BookID) ON DELETE SET NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPriceAtPurchase DECIMAL(10,2) NOT NULL CHECK (UnitPriceAtPurchase > 0)
);
GO

-- ==============================================================================
-- TASK 2: Insert sample data 
-- ==============================================================================

-- Insert Categories
INSERT INTO Categories (CategoryName) VALUES 
('Science Fiction'), ('Fantasy'), ('Programming');

-- Insert Authors
INSERT INTO Authors (FirstName, LastName) VALUES 
('Isaac', 'Asimov'), ('J.R.R.', 'Tolkien'), ('Martin', 'Fowler');

-- Insert Books 
INSERT INTO Books (Title, AuthorID, CategoryID, Price, Stock) VALUES 
('Foundation', 1, 1, 15.99, 50),
('The Hobbit', 2, 2, 12.50, 30),
('Refactoring', 3, 3, 45.00, 20),
('Patterns of Enterprise Application Architecture', 3, 3, 50.00, 15),
('Clean Code', 3, 3, 40.00, 25),
('Pragmatic Programmer', 3, 3, 42.00, 40),
('Code Complete', 3, 3, 55.00, 10),
('Domain-Driven Design', 3, 3, 48.00, 12);

-- Insert Customers 
INSERT INTO Customers (FirstName, LastName, Email, City) VALUES 
('Alice', 'Smith', 'alice@example.com', 'Cairo'),
('Bob', 'Jones', 'bob@example.com', 'Cairo'),
('Charlie', 'Brown', 'charlie@example.com', 'Alexandria'); 

-- Insert Orders 
INSERT INTO Orders (CustomerID, OrderDate) VALUES 
(1, '2026-04-15 10:00:00'),
(2, '2026-04-20 14:30:00'),
(1, '2026-05-10 09:15:00'),
(2, '2026-06-01 11:45:00');

-- Insert OrderItem (Demonstrating multiple books and quantities per purchase)
INSERT INTO OrderItem (OrderID, BookID, Quantity, UnitPriceAtPurchase) VALUES 
(1, 1, 2, 15.99), -- Alice bought 2 copies of 'Foundation' in Order 1
(1, 3, 1, 45.00), -- Alice bought 1 copy of 'Refactoring' in Order 1
(2, 2, 1, 12.50), -- Bob bought 1 copy of 'The Hobbit' in Order 2
(3, 4, 1, 50.00), -- Alice bought 1 copy of 'Patterns...' in Order 3
(3, 5, 1, 40.00), -- Alice bought 1 copy of 'Clean Code' in Order 3
(4, 1, 5, 15.99); -- Bob bought 5 copies of 'Foundation' in Order 4
GO

-- ==============================================================================
-- TASK 3: List all books sorted by price from highest to lowest
-- ==============================================================================
SELECT Title, Price 
FROM Books 
ORDER BY Price DESC;

-- ==============================================================================
-- TASK 4: Show book titles in uppercase and author names in lowercase
-- ==============================================================================
SELECT 
    UPPER(b.Title) AS UppercaseTitle, 
    LOWER(a.FirstName + ' ' + a.LastName) AS LowercaseAuthor
FROM Books b
JOIN Authors a ON b.AuthorID = a.AuthorID;

-- ==============================================================================
-- TASK 5: Show every book with its category and its author
-- ==============================================================================
SELECT 
    b.Title, 
    c.CategoryName, 
    a.FirstName + ' ' + a.LastName AS AuthorName
FROM Books b
JOIN Categories c ON b.CategoryID = c.CategoryID
JOIN Authors a ON b.AuthorID = a.AuthorID;

-- ==============================================================================
-- TASK 6: Show every customer with the number of purchases they have made
-- ==============================================================================
SELECT 
    c.FirstName, 
    c.LastName, 
    COUNT(o.OrderID) AS NumberOfPurchases
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName;

-- ==============================================================================
-- TASK 7: List the top 5 best-selling books
-- ==============================================================================
SELECT TOP 5 
    b.Title, 
    SUM(oi.Quantity) AS TotalCopiesSold
FROM Books b
JOIN OrderItem oi ON b.BookID = oi.BookID
GROUP BY b.BookID, b.Title
ORDER BY TotalCopiesSold DESC;

-- ==============================================================================
-- TASK 8: Find the city with the highest number of customers
-- ==============================================================================
SELECT TOP 1 
    City, 
    COUNT(CustomerID) AS NumberOfCustomers
FROM Customers
GROUP BY City
ORDER BY NumberOfCustomers DESC;

-- ==============================================================================
-- TASK 9: List categories that have more than 5 books
-- ==============================================================================
SELECT 
    c.CategoryName, 
    COUNT(b.BookID) AS TotalBooks
FROM Categories c
JOIN Books b ON c.CategoryID = b.CategoryID
GROUP BY c.CategoryID, c.CategoryName
HAVING COUNT(b.BookID) > 5;

-- ==============================================================================
-- TASK 10: Find all books that cost more than the average book price
-- ==============================================================================
SELECT Title, Price
FROM Books
WHERE Price > (SELECT AVG(Price) FROM Books);

-- ==============================================================================
-- TASK 11: Find customers who have never made a purchase
-- ==============================================================================
SELECT 
    c.FirstName, 
    c.LastName
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL;

-- ==============================================================================
-- TASK 12: Show the total revenue for each month
-- ==============================================================================
SELECT 
    YEAR(o.OrderDate) AS RevenueYear, 
    MONTH(o.OrderDate) AS RevenueMonth, 
    SUM(oi.Quantity * oi.UnitPriceAtPurchase) AS TotalRevenue
FROM Orders o
JOIN OrderItem oi ON o.OrderID = oi.OrderID
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
ORDER BY RevenueYear, RevenueMonth;
GO

-- ==============================================================================
-- TASK 13: Create a view that combines book title, category, author, and price
-- ==============================================================================
CREATE VIEW vw_BookCatalog AS
SELECT 
    b.Title, 
    c.CategoryName, 
    a.FirstName + ' ' + a.LastName AS AuthorName, 
    b.Price
FROM Books b
JOIN Categories c ON b.CategoryID = c.CategoryID
JOIN Authors a ON b.AuthorID = a.AuthorID;
GO

-- ==============================================================================
-- TASK 14: Create a stored procedure that returns all purchases of a given 
--          customer with the totals.
-- ==============================================================================
CREATE PROCEDURE sp_GetCustomerPurchases
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        o.OrderID, 
        o.OrderDate, 
        SUM(oi.Quantity * oi.UnitPriceAtPurchase) AS OrderTotal
    FROM Orders o
    JOIN OrderItem oi ON o.OrderID = oi.OrderID
    WHERE o.CustomerID = @CustomerID
    GROUP BY o.OrderID, o.OrderDate
    ORDER BY o.OrderDate DESC;
END;
GO