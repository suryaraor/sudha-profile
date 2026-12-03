-- Practice data for the Karat SQL drills.
-- Works in SQLite, PostgreSQL and (with tiny changes) Oracle.
-- Load it:  sqlite3 bank.db < schema.sql   (or paste into https://sqliteonline.com)

DROP TABLE IF EXISTS txn;
DROP TABLE IF EXISTS account;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS branch;
DROP TABLE IF EXISTS src_balance;
DROP TABLE IF EXISTS tgt_balance;

CREATE TABLE branch (
  branch_id   INTEGER PRIMARY KEY,
  region      TEXT NOT NULL,          -- EMEA / APAC / NAM
  country     TEXT NOT NULL
);

CREATE TABLE customer (
  customer_id INTEGER PRIMARY KEY,
  name        TEXT NOT NULL,
  branch_id   INTEGER REFERENCES branch(branch_id),
  joined_on   DATE
);

CREATE TABLE account (
  account_id  INTEGER PRIMARY KEY,
  customer_id INTEGER REFERENCES customer(customer_id),
  product     TEXT NOT NULL,          -- DEPOSIT / CARD / LOAN
  opened_on   DATE,
  balance     NUMERIC                 -- may be NULL (not yet loaded)
);

CREATE TABLE txn (
  txn_id      INTEGER PRIMARY KEY,
  account_id  INTEGER REFERENCES account(account_id),
  txn_date    DATE NOT NULL,
  amount      NUMERIC NOT NULL,       -- positive = credit, negative = debit
  txn_type    TEXT NOT NULL           -- DEP / WDL / FEE / INT
);

-- Two copies of the same feed, before (source) and after (target) a load.
CREATE TABLE src_balance (account_id INTEGER, as_of DATE, balance NUMERIC);
CREATE TABLE tgt_balance (account_id INTEGER, as_of DATE, balance NUMERIC);

INSERT INTO branch VALUES
 (1,'NAM','USA'),(2,'NAM','Canada'),(3,'EMEA','Germany'),(4,'EMEA','Ireland'),(5,'APAC','Singapore'),(6,'APAC','Hong Kong');

INSERT INTO customer VALUES
 (101,'Asha',1,'2021-02-10'),(102,'Ben',1,'2022-05-01'),(103,'Chen',5,'2020-11-20'),
 (104,'Diya',3,'2023-01-15'),(105,'Erik',4,'2023-03-03'),(106,'Fatima',6,'2022-08-19'),
 (107,'Gopal',2,'2024-01-07'),(108,'Hana',5,'2024-06-30');

INSERT INTO account VALUES
 (1001,101,'DEPOSIT','2021-02-10',5200),(1002,101,'CARD','2021-03-01',-450),
 (1003,102,'DEPOSIT','2022-05-01',12000),(1004,103,'DEPOSIT','2020-11-20',8800),
 (1005,103,'LOAN','2021-06-11',-25000),(1006,104,'DEPOSIT','2023-01-15',3100),
 (1007,105,'DEPOSIT','2023-03-03',NULL),(1008,106,'CARD','2022-08-19',-1200),
 (1009,107,'DEPOSIT','2024-01-07',12000),(1010,108,'DEPOSIT','2024-06-30',700);

INSERT INTO txn VALUES
 (1,1001,'2026-01-03', 2000,'DEP'),(2,1001,'2026-01-15', -300,'WDL'),(3,1001,'2026-02-02', 1500,'DEP'),
 (4,1001,'2026-03-09', -200,'WDL'),(5,1002,'2026-01-20', -450,'WDL'),(6,1003,'2026-01-05', 5000,'DEP'),
 (7,1003,'2026-02-11', 4000,'DEP'),(8,1003,'2026-03-14', 3000,'DEP'),(9,1004,'2026-01-08', 2500,'DEP'),
 (10,1004,'2026-01-08', 2500,'DEP'),   -- duplicate of txn 9: same account, date, amount, type
 (11,1004,'2026-02-21', -600,'WDL'),(12,1006,'2026-02-01', 3100,'DEP'),(13,1008,'2026-03-02',-1200,'WDL'),
 (14,1009,'2026-01-10', 6000,'DEP'),(15,1009,'2026-02-10', 6000,'DEP'),(16,1001,'2026-03-31',   12,'INT'),
 (17,1004,'2026-03-31',   25,'INT'),(18,1003,'2026-03-31',  -15,'FEE');

INSERT INTO src_balance VALUES
 (1001,'2026-03-31',5200),(1002,'2026-03-31',-450),(1003,'2026-03-31',12000),(1004,'2026-03-31',8800),
 (1006,'2026-03-31',3100),(1008,'2026-03-31',-1200),(1009,'2026-03-31',12000);
INSERT INTO tgt_balance VALUES
 (1001,'2026-03-31',5200),(1002,'2026-03-31',-450),(1003,'2026-03-31',11985),  -- amount mismatch
 (1004,'2026-03-31',8800),(1006,'2026-03-31',3100),                            -- 1008 and 1009 missing
 (1010,'2026-03-31',700);                                                      -- extra row in target
