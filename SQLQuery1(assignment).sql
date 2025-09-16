-- Create Customers Table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY IDENTITY(1,1),
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100) UNIQUE,
    Phone VARCHAR(15),
    Address VARCHAR(255),
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- Create Accounts Table
CREATE TABLE Accounts (
    AccountID INT PRIMARY KEY IDENTITY(1,1),
    CustomerID INT FOREIGN KEY REFERENCES Customers(CustomerID),
    AccountType VARCHAR(20), -- Savings or Current
    Balance DECIMAL(18,2) CHECK (Balance >= 0),
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- STEP 4: Create Transactions Table
CREATE TABLE Transactions (
    TransactionID INT PRIMARY KEY IDENTITY(1,1),
    FromAccountID INT NULL,
    ToAccountID INT NULL,
    Amount DECIMAL(18,2) CHECK (Amount > 0),
    TransactionType VARCHAR(20), -- Deposit, Withdrawal, Transfer
    TransactionDate DATETIME DEFAULT GETDATE(),
    Remarks VARCHAR(255),
    FOREIGN KEY (FromAccountID) REFERENCES Accounts(AccountID),
    FOREIGN KEY (ToAccountID) REFERENCES Accounts(AccountID)
);

-- Create Procedure - Create Customer
alter PROCEDURE create_customer
@FirstName VARCHAR(50),
@LastName VARCHAR(50),
@Email VARCHAR(100),
@Phone VARCHAR(50),
@Address VARCHAR(255)
AS
BEGIN
    INSERT INTO Customers (FirstName, LastName, Email, Phone, Address)
    VALUES (@FirstName, @LastName, @Email, @Phone, @Address);
END;

--  Create Procedure - Open Account
alter PROCEDURE open_account
@CustomerID INT,
@AccountType VARCHAR(20),
@InitialDeposite DECIMAL(18,2)
AS
BEGIN
    IF @InitialDeposite < 0
        THROW 50000, 'Initial deposit must be non-negative', 1;

    INSERT INTO Accounts (CustomerID, AccountType, Balance)
    VALUES (@CustomerID, @AccountType, @InitialDeposite);
END;

--Create Procedure - Deposit Money
alter PROCEDURE deposit_money
@AccountID INT,
@Amount DECIMAL(18,2),
@Remarks VARCHAR(255) = 'Deposit'
AS
BEGIN
    IF @Amount <= 0 
        THROW 50001, 'Deposit amount must be positive', 1;

    IF NOT EXISTS (SELECT 1 FROM Accounts WHERE AccountID = @AccountID)
        THROW 50002, 'Account does not exist', 1;

    UPDATE Accounts
    SET Balance = Balance + @Amount
    WHERE AccountID = @AccountID;

    INSERT INTO Transactions (ToAccountID, Amount, TransactionType, Remarks)
    VALUES (@AccountID, @Amount, 'Deposit', @Remarks);
END;

-- Create Procedure - Withdraw Money
alter PROCEDURE withdraw_money
@AccountID INT,
@Amount DECIMAL(18,2),
@Remarks VARCHAR(255) = 'Withdrawal'
AS
BEGIN
    DECLARE @Balance DECIMAL(18,2);
    SELECT @Balance = Balance FROM Accounts WHERE AccountID = @AccountID;

    IF @Balance IS NULL
        THROW 50003, 'Account not found', 1;

    IF @Amount <= 0 OR @Amount > @Balance
        THROW 50004, 'Invalid withdrawal amount', 1;

    UPDATE Accounts
    SET Balance = Balance - @Amount
    WHERE AccountID = @AccountID;

    INSERT INTO Transactions (FromAccountID, Amount, TransactionType, Remarks)
    VALUES (@AccountID, @Amount, 'Withdrawal', @Remarks);
END;

-- Create Procedure - Transfer Amount
alter PROCEDURE transfer_amount
@FromAccountID INT,
@ToAccountID INT,
@Amount DECIMAL(18,2),
@Remarks VARCHAR(255) = 'Transfer'
AS
BEGIN
    DECLARE @FromBalance DECIMAL(18,2);

    IF NOT EXISTS (SELECT 1 FROM Accounts WHERE AccountID = @FromAccountID)
        THROW 50005, 'From account does not exist', 1;

    IF NOT EXISTS (SELECT 1 FROM Accounts WHERE AccountID = @ToAccountID)
        THROW 50006, 'To account does not exist', 1;

    SELECT @FromBalance = Balance FROM Accounts WHERE AccountID = @FromAccountID;

    IF @Amount <= 0 OR @Amount > @FromBalance
        THROW 50007, 'Invalid transfer amount', 1;

    BEGIN TRANSACTION;
        UPDATE Accounts
        SET Balance = Balance - @Amount
        WHERE AccountID = @FromAccountID;

        UPDATE Accounts
        SET Balance = Balance + @Amount
        WHERE AccountID = @ToAccountID;

        INSERT INTO Transactions (FromAccountID, ToAccountID, Amount, TransactionType, Remarks)
        VALUES (@FromAccountID, @ToAccountID, @Amount, 'Transfer', @Remarks);
    COMMIT;
END;

-- Create Procedure - View Transaction History
alter PROCEDURE view_transaction_history
@AccountID INT
AS
BEGIN
    SELECT * FROM Transactions
    WHERE FromAccountID = @AccountID OR ToAccountID = @AccountID
    ORDER BY TransactionDate DESC;
END;
--execution
-- Add a new customer
EXEC create_customer 
  @FirstName = 'Aditi', 
  @LastName = 'Shukla', 
  @Email = 'aditi@example.com', 
  @Phone = '9876543210', 
  @Address = 'Ahmedabad';

-- Open first (Savings) account
EXEC open_account 
  @CustomerID = 1, 
  @AccountType = 'Savings', 
  @InitialDeposite = 5000;

-- Open second (Current) account
EXEC open_account 
  @CustomerID = 1, 
  @AccountType = 'Current', 
  @InitialDeposite = 2000;

-- Deposit into account 1
EXEC deposit_money 
  @AccountID = 1, 
  @Amount = 1500, 
  @Remarks = 'First deposit';

-- Withdraw from account 1
EXEC withdraw_money 
  @AccountID = 1, 
  @Amount = 1000, 
  @Remarks = 'ATM Withdrawal';

-- Transfer from account 1 to account 2
EXEC transfer_amount 
  @FromAccountID = 1, 
  @ToAccountID = 2, 
  @Amount = 500, 
  @Remarks = 'Rent Payment';

-- Deposit into account 2
EXEC deposit_money 
  @AccountID = 2, 
  @Amount = 1000, 
  @Remarks = 'Direct Deposit';

-- View transaction history of account 1
EXEC view_transaction_history 
  @AccountID = 1;

-- View current balances and transactions
SELECT * FROM Customers;
SELECT * FROM Accounts;
SELECT * FROM Transactions;
