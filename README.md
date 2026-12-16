# 🏦 Bank Loan Analysis | Power BI + SQL

A 3-page Power BI report, backed by SQL queries, that analyzes **38,576 loan applications** from 2021 to understand lending performance and risk. It answers: **How much did the bank lend, how much came back, and which loans are riskiest?**
![BankLoan Dashboard](Dashboard/BankLoan-Dashboard.png)

| | |
|---|---|
| ![BankLoan Summary](Dashboard/BankLoan%20Summary.png) | ![BankLoan Overview](Dashboard/BankloanDashboard%20overview.png) | |

## 🎯 Business Questions
1. How many loans were issued, how much was funded, and how much was received?
2. What share of loans are good (Fully Paid / Current) vs bad (Charged Off)?
3. Which loan purposes, states, terms and borrower groups drive volume?
4. Where is the risk concentrated?
5. What should the bank look into next?

## 📦 Dataset
| | |
|---|---|
| Rows | 38,576 loans |
| Period | Loans issued in 2021 |
| Columns | 24, including loan_status, loan_amount, total_payment, int_rate, dti, term, grade, purpose, home_ownership, emp_length, address_state, issue_date |
| Coverage | 50 states, 14 loan purposes |

**Definitions used:**
- **Funded amount** = `loan_amount` · **Amount received** = `total_payment`
- **Good loan** = Fully Paid or Current · **Bad loan** = Charged Off
- **MTD** = month to date (December 2021) · **PMTD** = previous month (November 2021)

## 🛠 Tools
Power BI (DAX, Power Query) · SQL (MySQL) · Excel

## 📁 Repository Structure
```
├── README.md
├── bank_loan_kpi_queries.sql   ← all KPI and chart queries, commented
├── (Power BI file: .pbix)      ← dashboard file
├── financialloan.csv           ← dataset
└── Dashboard/                  ← dashboard screenshots
```

## 📊 Report Pages
**1. Summary:** KPI cards (applications, amount funded, amount received, average interest rate, average DTI) with MTD and month-over-month change, good vs bad loan split, and a loan status table.

**2. Overview:** applications by month, state map, term, employment length, purpose and home ownership, with filters for good/bad loan, state and grade.

**3. Details:** a full loan-level table that can be filtered by purpose, state and grade.

## 📸 Screenshots
| | |
|---|---|
| ![Summary](Dashboard/BankLoanSummary.png) | ![Details](Dashboard/BankLoanDashboard-details.png) |
| ![KPIs](Dashboard/bankloanDashboard-overview.png) | |

[View all screenshots](Dashboard)

## 🧮 SQL
All queries are in [`bank_loan_kpi_queries.sql`](bank_loan_kpi_queries.sql). They use aggregations, `CASE` statements and date functions (`MONTH`, `YEAR`) to build the MTD / PMTD KPIs, the good vs bad loan metrics and every chart on the Overview page.

Example: bad loan percentage
```sql
SELECT
    COUNT(CASE WHEN loan_status = 'Charged Off' THEN id END) * 100
    / COUNT(id) AS bad_loan_percentage
FROM financial;
```

## 🔍 Key Findings
**Headline numbers:** 38,576 applications · **$435,757,075** funded · **$473,070,933** received · 12.05% average interest rate · 13.33% average DTI · **86.18%** good loans / **13.82%** bad loans

**1. Longer loans carry more risk**
- *What happened:* 22.3% of 60-month loans were charged off, against 10.7% of 36-month loans. 60-month loans are 26.8% of all applications.
- *Why it matters:* A quarter of the book has more than double the default rate.
- *What to do:* The bank could review its approval rules for 60-month loans.

**2. Risk rises steadily with loan grade**
- *What happened:* Charge-off rates climb from 5.7% for grade A to 31.3% for grade G. Average interest rates rise too, from 7.4% (A) to 21.4% (G).
- *Why it matters:* Pricing does rise with risk, but the lowest grades still lose nearly a third of their loans.
- *What to do:* Check whether the interest charged on grades E, F and G covers the losses. (This needs recovery and cost data.)

**3. Charged-off loans paid back about 57% of what was funded**
- *What happened:* Bad loans were funded with **$65.5M**, and **$37.3M** came back.
- *Why it matters:* The loss on bad loans is real but partial, which is useful for risk planning.
- *What to do:* Track recovery rates by grade and term to see where losses are largest.

**4. Debt consolidation dominates demand**
- *What happened:* Debt consolidation is 47.2% of all applications and about $232.5M of funding (more than half of the total). Credit card refinancing is second at 13%.
- *Why it matters:* The portfolio depends heavily on one purpose.
- *What to do:* Monitor how this purpose performs and consider whether lending is too concentrated.

## ⚠️ Data Limitations
- **Issue dates look altered.** Virtually all loans (over 99%) are issued between the 7th and 11th of the month, and about 40% of rows (15,453) have a last payment date *before* the loan's issue date. The dates were probably changed before the dataset was shared, so **the monthly trend chart may not be reliable** and should not be used to judge seasonality or growth.
- "Current" loans are counted as good loans, although some may still default later, so the bad loan rate could be understated.
- Only one year of data (2021), and no recovery or cost data, so recommendations should be confirmed with the bank.

## ▶️ How to Use
1. Download the Power BI file and open it in **Power BI Desktop**. If a data-source error appears, go to *Transform data → Data source settings* and point it to `financialloan.csv`.
2. Use the slicers (good/bad loan, state, grade, purpose) to explore.
3. To run the SQL: load `financialloan.csv` into MySQL as a table named `financial`, then run `bank_loan_kpi_queries.sql`.

## 👤 Author
**Madhumitha Divate**
[LinkedIn](https://www.linkedin.com/in/madhumitha-divate) · [GitHub](https://github.com/Madhumitha-divate)
