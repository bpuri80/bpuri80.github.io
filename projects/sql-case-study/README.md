# SQL Case Study: Revenue & Customer Analysis (Chinook Music Store)

A business analysis of a digital music store using SQL only. It answers the questions a commercial team would ask: where does revenue come from, who are the best customers, who is at risk of leaving, and how are sales reps performing.

**Dataset:** the open-source [Chinook sample database](https://github.com/lerocha/chinook-database) (SQLite build, included as `Chinook_Sqlite.sql`). It covers 2021-2025, with 412 invoices, 59 customers, 3,503 tracks and 8 employees across 11 tables. It is a teaching dataset, so some patterns are unusually uniform. I flag where that affects the conclusions.

## Files
| File | Purpose |
|---|---|
| `queries.sql` | 10 analysis queries |
| `run_queries.py`, `db.py` | Load the database into SQLite and run every query (Python 3 standard library only) |
| `results.txt` | Query output |
| `Chinook_Sqlite.sql` | The dataset |

```
python run_queries.py
```

## SQL techniques used
Multi-table joins (up to 4 tables), CTEs, window functions (`LAG`, `RANK`, `NTILE`, running and share-of-total `SUM() OVER`), conditional aggregation, cohort analysis, date handling, and `DISTINCT` counting.

## Findings

| # | Question | Finding | Query |
|---|---|---|---|
| 1 | Is revenue growing? | **No. It is flat at about $450-480 a year.** 2025 revenue was $450.58, down 5.6% year on year, with 80 orders against 83 in every earlier year. Average order value is steady at about $5.65. | Q1 |
| 2 | Where does revenue come from? | **Geography is concentrated.** The USA (22.5%) and Canada (13.1%) account for 35.5% of revenue, and the top 5 countries for 58.8%. | Q2 |
| 3 | Which products sell? | **Rock is 35.5% of revenue**, followed by Latin (16.4%), Metal (11.2%) and Alternative & Punk (10.4%). These four genres make up about 73%. Iron Maiden, U2 and Metallica are the top artists. | Q5, Q6 |
| 4 | Are a few customers carrying the business? | **No. Revenue is spread evenly.** The top quartile of customers generates only 28.1% of revenue and the bottom quartile 22.6%. There is no 80/20 pattern, so a VIP-focused strategy would not pay off here. | Q4 |
| 5 | Who is at risk? | **13 customers (22% of the base) have not bought in the last 12 months.** They account for $505, or 21.7% of lifetime revenue, and include the #3 customer overall (Luis Rojas, Chile). | Q10 |
| 6 | How do sales reps compare? | **Reps are very close.** Revenue per customer ranges from $38.77 to $40.01, so there is no performance gap to address. | Q7 |

## Recommendations
1. **Run a win-back campaign for the 13 lapsed customers.** It is the one clear, actionable group. Start with the high-value ones in Q10.
2. **Since growth is flat and volume is the issue, focus on order frequency, not order size.** Average order value is stable and order counts are stuck at 83.
3. **Test promotions for the mid-ranked genres that sit close to the top sellers** (Latin, Metal, Alternative & Punk) and for under-served countries, rather than leaning further on Rock and the USA.
4. **Do not design a tiered loyalty programme around "top customers"**, since the data shows revenue is not concentrated.

## Caveats
- **Q9 (cohort retention) shows 100% for both cohorts.** Every customer who first bought in 2021 or 2022 bought again later. That is an artefact of how this sample dataset was generated, not realistic behaviour, so I did not use it as a finding. In real data, I would expect retention below 100%, and this query would be the main retention view.
- **Small, uniform dataset.** Each customer has about 7 orders and totals of $37-50. Differences between segments are small, so I avoid claiming statistical significance.
- **Revenue is in the store's currency units** (USD in the original dataset).
