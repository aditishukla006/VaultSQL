# VaultSQL 💳
A **Bank Management System** implemented in **SQL Server** with stored procedures for customer creation, account management, deposits, withdrawals, and transfers.  

This project simulates a mini banking environment where customers can open accounts, perform transactions, and view transaction history.

---

## 📌 Features
- **Customer Management**
  - Create new customers with details (name, email, phone, address).
- **Account Management**
  - Open Savings or Current accounts with an initial deposit.
  - Maintain account balances with constraints (no negative balances).
- **Transactions**
  - Deposit money into an account.
  - Withdraw money with sufficient balance check.
  - Transfer money between accounts (transaction-safe).
  - Automatic recording of all transactions in a `Transactions` table.
- **Transaction History**
  - View complete transaction history for any account.

---

## 🏗️ Database Schema
### 1. `Customers`
| Column       | Type         | Description              |
|--------------|-------------|--------------------------|
| CustomerID   | INT (PK)    | Unique customer ID       |
| FirstName    | VARCHAR(50) | Customer first name      |
| LastName     | VARCHAR(50) | Customer last name       |
| Email        | VARCHAR(100)| Unique email ID          |
| Phone        | VARCHAR(15) | Contact number           |
| Address      | VARCHAR(255)| Residential address      |
| CreatedAt    | DATETIME    | Auto-generated timestamp |

### 2. `Accounts`
| Column       | Type         | Description              |
|--------------|-------------|--------------------------|
| AccountID    | INT (PK)    | Unique account number     |
| CustomerID   | INT (FK)    | Linked to Customers table |
| AccountType  | VARCHAR(20) | Savings / Current         |
| Balance      | DECIMAL     | Account balance (≥ 0)     |
| CreatedAt    | DATETIME    | Auto-generated timestamp |

### 3. `Transactions`
| Column         | Type         | Description                          |
|----------------|-------------|--------------------------------------|
| TransactionID  | INT (PK)    | Unique transaction ID                 |
| FromAccountID  | INT (FK)    | Debited account (nullable)            |
| ToAccountID    | INT (FK)    | Credited account (nullable)           |
| Amount         | DECIMAL     | Transaction amount (> 0)              |
| TransactionType| VARCHAR(20) | Deposit / Withdrawal / Transfer       |
| TransactionDate| DATETIME    | Auto-generated timestamp              |
| Remarks        | VARCHAR(255)| Notes (e.g., ATM withdrawal, rent)    |

---

## ⚙️ Stored Procedures
1. **`create_customer`** → Add a new customer.  
2. **`open_account`** → Open a new account with initial deposit.  
3. **`deposit_money`** → Deposit funds into an account.  
4. **`withdraw_money`** → Withdraw funds with balance check.  
5. **`transfer_amount`** → Transfer money between accounts safely.  
6. **`view_transaction_history`** → View account’s transaction history.

---

## 🚀 How to Run
1. Clone this repository:
   ```bash
   git clone https://github.com/aditishukla006/VaultSQL.git
