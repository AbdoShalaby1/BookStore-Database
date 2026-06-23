# BookStore SQL Database Project

## Overview
This project contains a fully normalized SQL Server database designed for an online bookstore. It effectively manages inventory, customer profiles, and transaction records while strictly enforcing data integrity and historical accuracy. 

## Key Features & Constraints
* **Robust Inventory Management:** Organizes books by author and category, with strict constraints to prevent negative pricing and stock levels.
* **Comprehensive Order Tracking:** Utilizes an `OrderItem` structure to allow customers to purchase multiple different books and quantities in a single transaction.
* **Historical Data Preservation:** Locks in the purchase price of books at the time of the transaction (`UnitPriceAtPurchase`) to ensure financial records remain accurate even if book prices change in the future.
* **Referential Integrity:** Employs cascading and `SET NULL` deletion rules so that removing a book or customer does not break historical sales records.
* **Reporting & Analytics:** Includes a series of optimized SQL queries, a custom view, and a stored procedure to analyze top-selling books, track customer purchasing habits, and calculate monthly revenue.

## Entity-Relationship Diagram (ERD)
![Bookstore Database Diagram](ERD.png)