# Karat practice problems (no answers here)

Try each one on a 20-minute timer, talking out loud the whole time. Then compare:
- SQL answers: `sql/solutions.sql` (load the data first with `sql/schema.sql`)
- Java answers: `java/KaratPractice.java` (run it with `java KaratPractice.java`; every line should say PASS)

For every problem, do these steps out loud in this order:
1. Restate it in your own words.
2. Ask one or two clarifying questions.
3. Walk through a small example.
4. Explain your approach.
5. Code it.
6. Test it on the example.
7. State the time complexity.

---

## SQL (tables: branch, customer, account, txn, src_balance, tgt_balance)

1. Total credits, total debits and net amount per account.
2. Accounts with no transactions at all.
3. For each region, count the customers and add up the deposit balances. Treat a NULL balance as 0.
4. The second-highest deposit balance. What happens with ties?
5. Find duplicate transactions (same account, date, amount and type). Then list the extra copies to delete, keeping one from each group.
6. A running total of amounts for each account, in date order.
7. The largest single deposit in each region (top 1 per group).
8. The month-over-month change in total deposits.
9. **Reconciliation.** Compare `src_balance` with `tgt_balance`. List every account that is missing in the target, extra in the target, or has a different amount. Then do it again without `FULL OUTER JOIN`.
10. Compare the row count and balance total between source and target.
11. Customers who have both a DEPOSIT and a CARD account.
12. Bucket deposit accounts by balance: under 1k, 1k–10k, 10k+, and "not loaded" for NULL.
13. Accounts that had a deposit in every month that has any transaction.
14. Deposits that are bigger than that account's average deposit.

Be ready to explain: the join types, WHERE vs HAVING, ROW_NUMBER vs RANK vs DENSE_RANK, UNION vs UNION ALL, how NULL behaves in `=` and `COUNT(col)`, and how you would speed up a slow query.

---

## Java

**P1. Click counts by domain.** You get lines like `"900,google.com"` and `"60,mail.yahoo.com"`.
- Part 1: total the clicks for every domain and every parent domain. For example, `mail.yahoo.com` also counts toward `yahoo.com` and `com`.
- Part 2: return the top N domains by clicks.

**P2. Badge log.** You get records `[name, "enter" | "exit"]` in time order. Everyone starts outside the building.
- List the people who entered without exiting. That means they entered twice in a row, or were still inside at the end.
- List the people who exited without entering.

**P3. Shared courses.** You get pairs `[studentId, course]`. For every pair of students, list the courses they both take.

**P4. Buildable word.** You get a list of words and a string of letters. Return the first word that can be built from those letters, using each letter at most once. If none can be built, return null.

**P5. Longest common browsing run.** You get two users' page histories. Find the longest run of pages that both users visited in the same order, one right after another.

**P6. Account balances from a feed.** You get lines like `"A1,100"` and `"A1,-150"`, in time order.
- Part 1: the final balance for each account.
- Part 2: the accounts whose balance ever went below zero, in the order they first did.
- Part 3: a line like `"A1,abc"` is bad data. Don't crash on it; count it instead.

Follow-ups the interviewer is likely to ask:
- "What's the time complexity?"
- "What if the input is huge?"
- "What if the data is malformed?"
- "Can you make it faster?"
- "How would you test it?"
