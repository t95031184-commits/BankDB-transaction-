create database BankDB;
use BankDB;

-- creating table customers
CREATE TABLE Customers (
  CustomerID INT PRIMARY KEY,
  Name VARCHAR(255) NOT NULL,
  Address VARCHAR(255) NOT NULL,
  Phone VARCHAR(20) NOT NULL,
  Email VARCHAR(255) UNIQUE NOT NULL
);

-- creating table Accounts 
CREATE TABLE Accounts (
  AccountID INT PRIMARY KEY,
  CustomerID INT NOT NULL,
  Branch VARCHAR(255) NOT NULL,
  Balance DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- creating table Transactions
CREATE TABLE Transactions (
  TransactionID INT PRIMARY KEY,
  AccountID INT NOT NULL,
  TransactionDate DATE NOT NULL,
  Type VARCHAR(10) NOT NULL CHECK(Type IN ('Deposit', 'Withdrawal')),
  Amount DECIMAL(10, 2) NOT NULL,
  FOREIGN KEY (AccountID) REFERENCES Accounts(AccountID)
);

-- creating table Alerts 
CREATE TABLE Alerts (
  AlertID INT PRIMARY KEY,
  TransactionID INT NOT NULL,
  AlertDate DATE NOT NULL,
  Amount DECIMAL(10, 2) NOT NULL,
  FOREIGN KEY (TransactionID) REFERENCES Transactions(TransactionID)
);

-- Inserting Data 
-- Inserting data into Customers Table
INSERT INTO Customers (CustomerID, Name, Address, Phone, Email)
VALUES
  (1, 'John Doe', '123 Main St', '123-456-7890', 'john.doe@example.com'),
  (2, 'Jane Smith', '456 Elm St', '987-654-3210', 'jane.smith@example.com');
  
-- Inserting data into Accounts table
INSERT INTO Accounts (AccountID, CustomerID, Branch, Balance)
VALUES
  (1, 1, 'New York', 1000.00),
  (2, 2, 'Los Angeles', 500.00);
  
-- Inserting data into Transactions Table
INSERT INTO Transactions (TransactionID, AccountID, TransactionDate, Type, Amount)
VALUES
  (1, 1, '2022-01-01', 'Deposit', 500.00),
  (2, 1, '2022-01-15', 'Withdrawal', 200.00),
  (3, 2, '2022-02-01', 'Deposit', 1000.00);
  
  -- Inserting data into Alert table
  INSERT INTO Alerts (AlertID, TransactionID, AlertDate, Amount)
VALUES
  (1, 1, '2022-01-01', 500.00);
  
  -- Stored Procedure: Deposit & Withdraw
  
  DELIMITER $$

CREATE PROCEDURE do_transaction(
    IN acc_id INT,
    IN t_type VARCHAR(10),
    IN amt DECIMAL(10,2)
)
BEGIN
    IF t_type = 'DEPOSIT' THEN
        UPDATE accounts
        SET balance = balance + amt
        WHERE account_id = acc_id;

    ELSEIF t_type = 'WITHDRAW' THEN
        UPDATE accounts
        SET balance = balance - amt
        WHERE account_id = acc_id;
    END IF;

    INSERT INTO transactions (account_id, trans_type, amount)
    VALUES (acc_id, t_type, amt);
END$$

DELIMITER ;

-- Trigger: Log High-Value Transactions
DELIMITER $$

CREATE TRIGGER high_value_alert
AFTER INSERT ON transactions
FOR EACH ROW
BEGIN
    IF NEW.amount >= 10000 THEN
        INSERT INTO alerts (TransactionID, amount, message)
        VALUES (NEW.TransactionID, NEW.amount, 'High value transaction');
    END IF;
END$$

DELIMITER ;

-- Monitoring Queries (Easy & Common)
-- Total Balance per Branch
SELECT Branch, SUM(balance) AS total_balance
FROM accounts
GROUP BY Branch;

-- Total Transactions per Day
SELECT DATE(TransactionDate) AS day,
       COUNT(*) AS total_transactions
FROM transactions
GROUP BY DATE(TransactionDate);

-- Total Deposits and Withdrawals
SELECT type, SUM(amount) AS total_amount
FROM transactions
GROUP BY type;

-- Accounts with Highest Balance
SELECT AccountID, balance
FROM accounts
ORDER BY balance DESC;
