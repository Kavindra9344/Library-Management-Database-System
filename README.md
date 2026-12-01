# Library Management Database System

A relational database management project built using **MySQL and SQL** to manage library books, members, physical book copies, and borrowing transactions.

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
| `members` | Stores library member information |
| `books` | Stores book details |
| `authors` | Stores author information |
| `categories` | Stores book categories |
| `book_authors` | Connects books and authors |
| `book_copies` | Tracks individual physical copies |
| `loans` | Stores issue and return transactions |

## Database Relationships

- One category can contain multiple books.
- One book can have multiple physical copies.
- Books and authors have a many-to-many relationship through `book_authors`.
- One member can have multiple loan records.
- One physical book copy can have multiple loan records over time.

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
- SQL reports for library operations

## Stored Procedures

### `issue_book(member_id, copy_id)`

- Checks whether the member is active.
- Checks whether the book copy is available.
- Creates a borrowing transaction.
- Sets a due date 14 days after issue.
- Updates the copy status to `ISSUED`.
- Uses transaction handling to maintain data consistency.

### `return_book(copy_id)`

- Checks whether the copy is currently issued.
- Updates the return date.
- Changes the loan status to `RETURNED`.
- Makes the copy available again.
- Uses transaction handling to maintain data consistency.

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
- Date functions

## Project Structure

```text
Library-Management-Database-System/
│
├── screenshots/
│   ├── README.md
│   ├── Book_Issue_Operation.png
│   ├── Book_Return_Operation.png
│   ├── SQL_Join_Results.png
│   └── Overdue_Books_Report.png
│
├── Library_Management.sql
├── Library_Management_Model.mwb
├── Library_ER_Diagram.png
├── Project_Documentation.pdf
└── README.md
```

## Screenshots

### 1. Book Issue Operation

Demonstrates issuing a physical book copy to a library member and checking its status.

![Book Issue Operation](screenshots/Book_Issue_Operation.png)

### 2. Book Return Operation

Demonstrates returning an issued book and updating its availability status.

![Book Return Operation](screenshots/Book_Return_Operation.png)

### 3. SQL JOIN Results

Demonstrates retrieving book, author, category, and physical copy information using SQL JOIN operations.

![SQL JOIN Results](screenshots/SQL_Join_Results.png)

### 4. Overdue Books Report

Demonstrates the SQL query used to identify overdue book loans.

![Overdue Books Report](screenshots/Overdue_Books_Report.png)

## Entity Relationship Diagram

The ER diagram represents the database tables and their relationships.

[View Library ER Diagram](Library_ER_Diagram.png)

## Project Documentation

The detailed project report includes the database design, table descriptions, relationships, stored procedures, SQL queries, and testing information.

[View Project Documentation (PDF)](Project_Documentation.pdf)

## How to Run

1. Install MySQL Server and MySQL Workbench.
2. Clone or download this repository.
3. Open `Library_Management.sql` in MySQL Workbench.
4. Review the database setup commands.
5. Execute the script on a test environment.
6. Verify the tables, stored procedures, indexes, and SQL query results.

**Important:** Review the database setup commands before execution. The original setup script contains a `DROP DATABASE` statement that deletes an existing database named `library_management`. Back up any existing data before running it.

## Author

**Kavindra R**

GitHub: [Kavindra9344](https://github.com/Kavindra9344)

## Project Repository

[Library Management Database System – GitHub](https://github.com/Kavindra9344/Library-Management-Database-System)
