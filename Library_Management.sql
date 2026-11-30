-- ============================================================
-- LIBRARY MANAGEMENT DATABASE SYSTEM
-- Zen Class Project 2
-- DBMS: MySQL 8.0+
--
-- IMPORTANT:
-- This is a reproducible setup script. The DROP DATABASE statement
-- below permanently deletes any existing library_management database.
-- Run this script only if you are comfortable rebuilding the project
-- from scratch. Back up existing work first.
-- ============================================================

-- 1. DATABASE SETUP
DROP DATABASE IF EXISTS library_management;
CREATE DATABASE library_management;
USE library_management;

-- 2. TABLES

CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(255),
    membership_date DATE NOT NULL,
    status ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE'
);

CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255)
);

CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    publisher VARCHAR(100),
    publication_year YEAR,
    category_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_books_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE book_authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_book_authors_book
        FOREIGN KEY (book_id) REFERENCES books(book_id),
    CONSTRAINT fk_book_authors_author
        FOREIGN KEY (author_id) REFERENCES authors(author_id)
);

CREATE TABLE book_copies (
    copy_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    accession_number VARCHAR(30) NOT NULL UNIQUE,
    status ENUM('AVAILABLE', 'ISSUED', 'DAMAGED', 'LOST')
        NOT NULL DEFAULT 'AVAILABLE',
    CONSTRAINT fk_book_copies_book
        FOREIGN KEY (book_id) REFERENCES books(book_id)
);

CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    copy_id INT NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE DEFAULT NULL,
    status ENUM('ISSUED', 'RETURNED', 'OVERDUE')
        NOT NULL DEFAULT 'ISSUED',
    CONSTRAINT fk_loans_member
        FOREIGN KEY (member_id) REFERENCES members(member_id),
    CONSTRAINT fk_loans_copy
        FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id),
    CONSTRAINT chk_due_date
        CHECK (due_date >= issue_date),
    CONSTRAINT chk_return_date
        CHECK (return_date IS NULL OR return_date >= issue_date)
);

-- 3. SAMPLE DATA
-- Insert parent records before dependent records.

INSERT INTO members
(full_name, email, phone, address, membership_date, status)
VALUES
('Arun Kumar', 'arun@gmail.com', '9876543210', 'Karur', '2026-01-10', 'ACTIVE'),
('Priya Sharma', 'priya@gmail.com', '9876543211', 'Trichy', '2026-02-15', 'ACTIVE'),
('Rahul Raj', 'rahul@gmail.com', '9876543212', 'Chennai', '2026-03-20', 'ACTIVE'),
('Divya S', 'divya@gmail.com', '9876543213', 'Coimbatore', '2026-04-05', 'ACTIVE'),
('Karthik M', 'karthik@gmail.com', '9876543214', 'Salem', '2026-05-12', 'INACTIVE');

INSERT INTO authors (author_name, country)
VALUES
('James Gosling', 'Canada'),
('Robert C. Martin', 'USA'),
('Thomas H. Cormen', 'USA'),
('Ramez Elmasri', 'USA'),
('Abraham Silberschatz', 'USA');

INSERT INTO categories (category_name, description)
VALUES
('Programming', 'Programming languages and software development'),
('Database', 'Database management and SQL'),
('Computer Science', 'Computer science fundamentals'),
('Networking', 'Computer networks and communication'),
('Web Development', 'Frontend and backend web technologies');

INSERT INTO books
(title, isbn, publisher, publication_year, category_id)
VALUES
('The Complete Reference Java', '9780071808552', 'McGraw Hill', 2014, 1),
('Clean Code', '9780132350884', 'Prentice Hall', 2008, 1),
('Introduction to Algorithms', '9780262046305', 'MIT Press', 2022, 3),
('Fundamentals of Database Systems', '9780133970777', 'Pearson', 2015, 2),
('Computer Networking', '9780133594140', 'Pearson', 2013, 4);

INSERT INTO book_authors (book_id, author_id)
VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(4, 5),
(5, 3);

INSERT INTO book_copies (book_id, accession_number, status)
VALUES
(1, 'LIB-001', 'AVAILABLE'),
(1, 'LIB-002', 'AVAILABLE'),
(2, 'LIB-003', 'AVAILABLE'),
(2, 'LIB-004', 'AVAILABLE'),
(3, 'LIB-005', 'AVAILABLE'),
(3, 'LIB-006', 'AVAILABLE'),
(4, 'LIB-007', 'AVAILABLE'),
(4, 'LIB-008', 'AVAILABLE'),
(5, 'LIB-009', 'AVAILABLE'),
(5, 'LIB-010', 'AVAILABLE');

-- 4. STORED PROCEDURES
-- The NOT FOUND handler allows the procedures to give clear errors
-- when a member, copy, or active loan does not exist.

DELIMITER //

CREATE PROCEDURE issue_book(
    IN p_member_id INT,
    IN p_copy_id INT
)
BEGIN
    DECLARE v_member_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_copy_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_not_found = FALSE;
    SELECT status
      INTO v_member_status
      FROM members
     WHERE member_id = p_member_id
     FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member does not exist';
    END IF;

    IF v_member_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member is not active';
    END IF;

    SET v_not_found = FALSE;
    SELECT status
      INTO v_copy_status
      FROM book_copies
     WHERE copy_id = p_copy_id
     FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy does not exist';
    END IF;

    IF v_copy_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy is not available';
    END IF;

    INSERT INTO loans
        (member_id, copy_id, issue_date, due_date, status)
    VALUES
        (p_member_id, p_copy_id, CURDATE(),
         DATE_ADD(CURDATE(), INTERVAL 14 DAY), 'ISSUED');

    UPDATE book_copies
       SET status = 'ISSUED'
     WHERE copy_id = p_copy_id;

    COMMIT;
END //

CREATE PROCEDURE return_book(
    IN p_copy_id INT
)
BEGIN
    DECLARE v_copy_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_loan_id INT DEFAULT NULL;
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SET v_not_found = FALSE;
    SELECT status
      INTO v_copy_status
      FROM book_copies
     WHERE copy_id = p_copy_id
     FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy does not exist';
    END IF;

    IF v_copy_status <> 'ISSUED' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy is not currently issued';
    END IF;

    SET v_not_found = FALSE;
    SELECT loan_id
      INTO v_loan_id
      FROM loans
     WHERE copy_id = p_copy_id
       AND status IN ('ISSUED', 'OVERDUE')
     ORDER BY loan_id DESC
     LIMIT 1
     FOR UPDATE;

    IF v_not_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'No active loan found';
    END IF;

    UPDATE loans
       SET return_date = CURDATE(),
           status = 'RETURNED'
     WHERE loan_id = v_loan_id;

    UPDATE book_copies
       SET status = 'AVAILABLE'
     WHERE copy_id = p_copy_id;

    COMMIT;
END //

DELIMITER ;

-- 5. INDEXES
-- Primary keys and UNIQUE constraints already create indexes.
-- These additional indexes support common filtering and join patterns.

CREATE INDEX idx_loans_member_status
    ON loans(member_id, status);

CREATE INDEX idx_loans_status_due
    ON loans(status, due_date);

CREATE INDEX idx_book_copies_status
    ON book_copies(status);

CREATE INDEX idx_books_title
    ON books(title);

-- 6. BASIC VERIFICATION QUERIES

SHOW TABLES;

SELECT 'Members' AS table_name, COUNT(*) AS total FROM members
UNION ALL
SELECT 'Authors', COUNT(*) FROM authors
UNION ALL
SELECT 'Categories', COUNT(*) FROM categories
UNION ALL
SELECT 'Books', COUNT(*) FROM books
UNION ALL
SELECT 'Book Authors', COUNT(*) FROM book_authors
UNION ALL
SELECT 'Book Copies', COUNT(*) FROM book_copies
UNION ALL
SELECT 'Loans', COUNT(*) FROM loans;

-- 7. ISSUE / RETURN TEST COMMANDS
-- Run these separately when testing. Do not repeatedly issue the same copy.
--
-- CALL issue_book(1, 1);
-- SELECT * FROM loans WHERE copy_id = 1;
-- SELECT * FROM book_copies WHERE copy_id = 1;
--
-- Expected duplicate-issue test:
-- CALL issue_book(1, 1);
-- Expected error: Book copy is not available
--
-- Return test (only after copy 1 has been issued):
-- CALL return_book(1);
-- SELECT * FROM loans WHERE copy_id = 1;
-- SELECT * FROM book_copies WHERE copy_id = 1;
--
-- Expected duplicate-return test:
-- CALL return_book(1);
-- Expected error: Book copy is not currently issued

-- 8. REPORTING QUERIES

-- Query 1: Display all available book copies.
SELECT
    b.book_id,
    b.title,
    bc.copy_id,
    bc.accession_number,
    c.category_name
FROM books b
JOIN book_copies bc ON b.book_id = bc.book_id
JOIN categories c ON b.category_id = c.category_id
WHERE bc.status = 'AVAILABLE';

-- Query 2: Display currently issued books.
SELECT
    l.loan_id,
    m.full_name,
    b.title,
    bc.accession_number,
    l.issue_date,
    l.due_date
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
WHERE l.status IN ('ISSUED', 'OVERDUE');

-- Query 3: Display complete borrowing history.
SELECT
    l.loan_id,
    m.full_name,
    b.title,
    l.issue_date,
    l.due_date,
    l.return_date,
    l.status
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
ORDER BY l.loan_id;

-- Query 4: Total books borrowed by each member.
SELECT
    m.member_id,
    m.full_name,
    COUNT(l.loan_id) AS total_borrowed
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
ORDER BY total_borrowed DESC;

-- Query 5: Most borrowed books.
SELECT
    b.title,
    COUNT(l.loan_id) AS borrow_count
FROM books b
JOIN book_copies bc ON b.book_id = bc.book_id
JOIN loans l ON bc.copy_id = l.copy_id
GROUP BY b.book_id, b.title
ORDER BY borrow_count DESC;

-- Query 6: Members who have never borrowed a book.
SELECT
    m.member_id,
    m.full_name,
    m.email
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
WHERE l.loan_id IS NULL;

-- Query 7: Books borrowed more than once.
SELECT
    b.book_id,
    b.title,
    COUNT(l.loan_id) AS total_borrowed
FROM books b
JOIN book_copies bc ON b.book_id = bc.book_id
JOIN loans l ON bc.copy_id = l.copy_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) > 1;

-- Query 8: Most active member.
SELECT
    m.member_id,
    m.full_name,
    COUNT(l.loan_id) AS total_borrowed
FROM members m
JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
ORDER BY total_borrowed DESC
LIMIT 1;

-- Query 9: Books with their authors and categories.
SELECT
    b.title,
    a.author_name,
    c.category_name
FROM books b
JOIN book_authors ba ON b.book_id = ba.book_id
JOIN authors a ON ba.author_id = a.author_id
JOIN categories c ON b.category_id = c.category_id
ORDER BY b.title, a.author_name;

-- Query 10: Total, available, and issued copies per book.
SELECT
    b.title,
    COUNT(bc.copy_id) AS total_copies,
    SUM(CASE WHEN bc.status = 'AVAILABLE' THEN 1 ELSE 0 END)
        AS available_copies,
    SUM(CASE WHEN bc.status = 'ISSUED' THEN 1 ELSE 0 END)
        AS issued_copies
FROM books b
LEFT JOIN book_copies bc ON b.book_id = bc.book_id
GROUP BY b.book_id, b.title;

-- Query 11: Overdue loans (as of the current date).
SELECT
    l.loan_id,
    m.full_name,
    b.title,
    bc.accession_number,
    l.issue_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS overdue_days
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
WHERE l.status IN ('ISSUED', 'OVERDUE')
  AND l.due_date < CURDATE();

-- 9. DATABASE RELATIONSHIP VERIFICATION
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'library_management'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, COLUMN_NAME;

-- 10. INDEX VERIFICATION
SHOW INDEX FROM loans;
SHOW INDEX FROM book_copies;
SHOW INDEX FROM books;
