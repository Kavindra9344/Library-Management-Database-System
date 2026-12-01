# Library Management Database System

A relational database management project built using **MySQL** and **SQL** to manage library books, members, physical book copies, and borrowing transactions.

## Project Overview

The Library Management Database System provides a structured way to manage library operations, including book availability, issuing books, returning books, and tracking borrowing history.

The database uses relational database concepts such as primary keys, foreign keys, constraints, indexes, joins, and stored procedures.

## Technologies Used

- MySQL 8.0+
- SQL
- MySQL Workbench

## Database Schema

The project contains seven relational tables:

| Table | Description |
|---|---|
| members | Stores library member information |
| books | Stores book details |
| authors | Stores author information |
| categories | Stores book categories |
| book_authors | Connects books and authors |
| book_copies | Tracks individual physical copies |
| loans | Stores issue and return transactions |

## Features

- Member registration and management
- Book and author management
- Book category management
- Individual book copy tracking
- Book issuing and returning
- Availability status management
- Borrowing history tracking
- Overdue loan reporting
- Stored procedures with transaction handling
- Database constraints and indexes

## Stored Procedures

### issue_book(member_id, copy_id)

- Checks whether the member is active.
- Checks whether the book copy is available.
- Creates a borrowing transaction.
- Sets a due date 14 days after issue.
- Updates the copy status to ISSUED.

### return_book(copy_id)

- Checks whether the copy is currently issued.
- Updates the return date.
- Changes the loan status to RETURNED.
- Makes the copy available again.

## SQL Concepts Implemented

- CREATE, INSERT, UPDATE and SELECT
- INNER JOIN and LEFT JOIN
- GROUP BY and HAVING
- Aggregate functions
- Primary and foreign keys
- UNIQUE and CHECK constraints
- Indexing
- Stored procedures
- Transactions and rollback

## Project Structure

```text
Library-Management-Database-System/
│
├── Library_Management.sql
├── Library_Management_Model.mwb
├── Library_ER_Diagram.png
├── Project_Documentation.pdf
└── README.md
```

## How to Run

1. Install MySQL Server and MySQL Workbench.
2. Clone or download this repository.
3. Open `Library_Management.sql` in MySQL Workbench.
4. Review the database setup commands.
5. Execute the script on a test database.
6. Verify the tables, stored procedures, indexes and SQL query results.

**Important:** Review the database setup commands before execution. The original setup script contains a DROP DATABASE statement that deletes an existing database named `library_management`.

## ER Diagram

See [Library_ER_Diagram.png](Library_ER_Diagram.png) for the database relationships.

## Project Documentation

See [Project_Documentation.pdf](Project_Documentation.pdf) for the detailed project report, database design, stored procedures, SQL queries and testing information.

## Author

**Kavindra R**

GitHub: [Kavindra9344](https://github.com/Kavindra9344)
