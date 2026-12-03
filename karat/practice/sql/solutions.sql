-- Karat SQL drills: answers. Try each one yourself from problems.md first.
-- Every answer runs on schema.sql. Say your approach out loud before typing.

-- Q1. Total credits, total debits and net amount per account (only accounts with transactions).
SELECT account_id,
       SUM(CASE WHEN amount > 0 THEN amount ELSE 0 END) AS credits,
       SUM(CASE WHEN amount < 0 THEN amount ELSE 0 END) AS debits,
       SUM(amount)                                      AS net
FROM txn
GROUP BY account_id
ORDER BY account_id;

-- Q2. Accounts with no transactions at all.
SELECT a.account_id, a.product
FROM account a
LEFT JOIN txn t ON t.account_id = a.account_id
WHERE t.txn_id IS NULL
ORDER BY a.account_id;

-- Q3. Customers in each region, and the region's total deposit balance.
--     Accounts with a NULL balance count as 0.
SELECT b.region,
       COUNT(DISTINCT c.customer_id)                                         AS customers,
       SUM(CASE WHEN a.product = 'DEPOSIT' THEN COALESCE(a.balance,0) ELSE 0 END) AS deposit_balance
FROM branch b
JOIN customer c ON c.branch_id = b.branch_id
LEFT JOIN account a ON a.customer_id = c.customer_id
GROUP BY b.region
ORDER BY deposit_balance DESC;

-- Q4. Second-highest deposit balance. Ties share a rank, so use DENSE_RANK.
SELECT account_id, balance
FROM (SELECT account_id, balance,
             DENSE_RANK() OVER (ORDER BY balance DESC) AS rnk
      FROM account
      WHERE product = 'DEPOSIT' AND balance IS NOT NULL) x
WHERE rnk = 2;

-- Q5. Find duplicate transactions: same account, date, amount and type.
SELECT account_id, txn_date, amount, txn_type, COUNT(*) AS copies
FROM txn
GROUP BY account_id, txn_date, amount, txn_type
HAVING COUNT(*) > 1;

-- Q5b. Keep one row from each duplicate group and list the extra ones to delete.
SELECT txn_id
FROM (SELECT txn_id,
             ROW_NUMBER() OVER (PARTITION BY account_id, txn_date, amount, txn_type
                                ORDER BY txn_id) AS rn
      FROM txn) x
WHERE rn > 1;

-- Q6. Running total of amounts per account, in date order.
SELECT account_id, txn_date, amount,
       SUM(amount) OVER (PARTITION BY account_id ORDER BY txn_date, txn_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM txn
ORDER BY account_id, txn_date, txn_id;

-- Q7. Largest single deposit per region (top 1 per group). RANK keeps ties, so a region can
--     return two rows; use ROW_NUMBER if they want exactly one.
SELECT region, txn_id, account_id, amount
FROM (SELECT b.region, t.txn_id, t.account_id, t.amount,
             RANK() OVER (PARTITION BY b.region ORDER BY t.amount DESC) AS rnk
      FROM txn t
      JOIN account  a ON a.account_id  = t.account_id
      JOIN customer c ON c.customer_id = a.customer_id
      JOIN branch   b ON b.branch_id   = c.branch_id
      WHERE t.txn_type = 'DEP') x
WHERE rnk = 1
ORDER BY region;

-- Q8. Month-over-month change in total deposits (LAG).
WITH monthly AS (
  SELECT substr(txn_date,1,7) AS month, SUM(amount) AS deposits   -- Oracle: TO_CHAR(txn_date,'YYYY-MM')
  FROM txn
  WHERE txn_type = 'DEP'
  GROUP BY substr(txn_date,1,7)
)
SELECT month, deposits,
       deposits - LAG(deposits) OVER (ORDER BY month) AS change_vs_prev
FROM monthly
ORDER BY month;

-- Q9. Source-to-target reconciliation: every account that is missing on one side or whose balance differs.
--     This is the job Sudha did on Citi FTP: say so in the interview.
SELECT COALESCE(s.account_id, t.account_id) AS account_id,
       s.balance AS src_balance,
       t.balance AS tgt_balance,
       CASE WHEN t.account_id IS NULL THEN 'MISSING_IN_TARGET'
            WHEN s.account_id IS NULL THEN 'EXTRA_IN_TARGET'
            ELSE 'AMOUNT_MISMATCH' END AS issue
FROM src_balance s
FULL OUTER JOIN tgt_balance t
  ON t.account_id = s.account_id AND t.as_of = s.as_of
WHERE s.account_id IS NULL
   OR t.account_id IS NULL
   OR s.balance <> t.balance
ORDER BY account_id;

-- Q9b. Without FULL OUTER JOIN (e.g. older MySQL): two LEFT JOINs glued with UNION ALL.
SELECT s.account_id, 'MISSING_IN_TARGET' AS issue
FROM src_balance s LEFT JOIN tgt_balance t ON t.account_id = s.account_id
WHERE t.account_id IS NULL
UNION ALL
SELECT t.account_id, 'EXTRA_IN_TARGET'
FROM tgt_balance t LEFT JOIN src_balance s ON s.account_id = t.account_id
WHERE s.account_id IS NULL
ORDER BY 1;

-- Q10. Count check: row count and balance total, source vs target.
SELECT 'source' AS side, COUNT(*) AS row_count, SUM(balance) AS total FROM src_balance
UNION ALL
SELECT 'target', COUNT(*), SUM(balance) FROM tgt_balance;

-- Q11. Customers who have both a DEPOSIT and a CARD account.
SELECT c.customer_id, c.name
FROM customer c
JOIN account a ON a.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
HAVING SUM(CASE WHEN a.product = 'DEPOSIT' THEN 1 ELSE 0 END) > 0
   AND SUM(CASE WHEN a.product = 'CARD'    THEN 1 ELSE 0 END) > 0;

-- Q12. Bucket deposit accounts by balance; NULL balances get their own bucket.
SELECT CASE WHEN balance IS NULL  THEN 'not loaded'
            WHEN balance < 1000   THEN 'under 1k'
            WHEN balance < 10000  THEN '1k-10k'
            ELSE '10k+' END AS bucket,
       COUNT(*) AS accounts
FROM account
WHERE product = 'DEPOSIT'
GROUP BY 1
ORDER BY accounts DESC, bucket;

-- Q13. Accounts that had a deposit in every month that has any transaction (relational division).
SELECT account_id
FROM txn
WHERE txn_type = 'DEP'
GROUP BY account_id
HAVING COUNT(DISTINCT substr(txn_date,1,7)) =
       (SELECT COUNT(DISTINCT substr(txn_date,1,7)) FROM txn);

-- Q14. Deposits that are bigger than that account's average deposit (window AVG, no GROUP BY).
SELECT account_id, txn_date, amount, avg_dep
FROM (SELECT account_id, txn_date, amount,
             ROUND(AVG(amount) OVER (PARTITION BY account_id), 2) AS avg_dep
      FROM txn
      WHERE txn_type = 'DEP') x
WHERE amount > avg_dep
ORDER BY account_id, txn_date;
