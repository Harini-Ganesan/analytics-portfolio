# Olist Ecommerce: Growth, Monthly Performance and Customer Segments

**Harini Ganesan** · Public data: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle) · Tools: SQL (sqldf in R), R (ggplot2), Python (pandas, scikit-learn) in Google Colab

## 1. Business questions

Olist is a Brazilian online marketplace. I looked at its orders as if I were an analyst asked three questions by the management team:

| # | Question | Method |
|---|---|---|
| 1 | How are we growing, month by month? | SQL + R time series charts |
| 2 | How did the latest month do against the one before? | Monthly performance report |
| 3 | Do customers come back, and what kinds of customers do we have? | SQL joins + Python RFM clustering |

## 2. Data

| Table | Rows | Used for |
|---|---|---|
| Orders | 99,441 | Order dates and status |
| Payments | 103,886 | Money paid per order |
| Customers | 99,441 | Linking orders to real people |
| Order items | 112,650 | Products per order |

- 96,478 orders (about 97%) were delivered. All revenue figures use delivered orders only.
- `customer_id` changes with every order. The real person is `customer_unique_id`, so all customer analysis uses that column.

## 3. What I did

| Step | Tool | What |
|---|---|---|
| Load and check | R | Loaded 4 CSVs, checked row counts and columns |
| Orders by status | SQL | `GROUP BY order_status` |
| Orders, revenue and AOV per month | SQL | `JOIN` orders to payments, `COUNT(DISTINCT)`, `SUM` |
| Clean months | R | Kept Jan 2017 to Aug 2018 (20 complete months). 2016 had gaps and one-order months |
| Charts | R (ggplot2) | Monthly orders and monthly revenue |
| Repeat customers | SQL | `JOIN` to customers, orders per `customer_unique_id` |
| Monthly report | R | Aug vs Jul 2018 with % change |
| Customer segments | Python | RFM table per customer, log-scaled spend, `StandardScaler`, K-means with 4 clusters |

## 4. Findings

### 4.1 Growth: fast in 2017, flat in 2018

![Monthly orders](monthly-orders.png)

- Orders grew about 6 times, from roughly 750 in Jan 2017 to about 4,500 in Oct 2017.
- November 2017 was the peak: 7,289 orders, the Black Friday month.
- Through 2018, orders stayed between about 6,000 and 7,000 a month.

![Monthly revenue](monthly-revenue.png)

Revenue follows the same shape. Average order value stayed at about 146 to 176 BRL in most months, so growth came from more orders, not bigger baskets.

### 4.2 Monthly report: August vs July 2018

| Metric | Jul 2018 | Aug 2018 | Change |
|---|---|---|---|
| Orders | 6,159 | 6,351 | +3.1% |
| Revenue (BRL) | 1,027,904 | 985,414 | −4.1% |
| Average order value (BRL) | 166.89 | 155.16 | −7.0% |

Orders went up, but revenue went down, because each order was smaller. The next thing to check would be whether customers moved to cheaper product categories.

### 4.3 Repeat customers: only 3%

| Measure | Value |
|---|---|
| Real customers (delivered orders) | 93,358 |
| Customers with more than one order | 2,801 |
| Repeat rate | 3.0% |

97 out of every 100 customers bought once. Olist's growth depended almost entirely on new customers.

### 4.4 Customer segments (RFM + K-means)

For each customer I worked out **recency** (days since last order, counted from 30 Aug 2018), **frequency** (number of orders) and **monetary** (total spend), then grouped them with K-means.

![Customer segments](customer-segments.png)

| Segment | Customers | Avg days since last order | Avg orders | Avg spend (BRL) |
|---|---|---|---|---|
| Recent, small basket | 35,698 | 148 | 1.0 | 69 |
| Recent, big basket | 27,848 | 174 | 1.0 | 318 |
| Lost (over a year) | 27,010 | 425 | 1.0 | 120 |
| Repeat buyers | 2,801 | 220 | 2.1 | 309 |

The repeat-buyer segment has exactly 2,801 customers, the same number the SQL query found, so the clustering picked out the loyal customers without being told who they were.

## 5. Recommendations

| Segment | Suggested action |
|---|---|
| Recent, big basket | Best target for a second-purchase campaign: they spend about as much per order as repeat buyers but have only bought once |
| Recent, small basket | Bundles or "complete the set" offers to lift basket size |
| Repeat buyers | Keep them: early access or rewards |
| Lost | Low-cost win-back email only |

Before rolling out any campaign, I would test it on a small group and compare the share of customers who place a second order within 90 days against a group that did not get it.

## 6. Limits

| Limit | Effect |
|---|---|
| Only one November in the clean data | The Black Friday spike is clear, but a yearly seasonal pattern is not proven |
| Revenue uses payment values | Includes freight, so it is total paid, not product revenue |
| One delivered order had no payment record | Dropped by the join (96,477 instead of 96,478) |
| 4 clusters chosen for easy business reading | Not tested against other cluster counts |
| Most customers have frequency 1 | Frequency separates only the repeat group |

## 7. Files

| File | What it is |
|---|---|
| [`olist-analysis.R`](olist-analysis.R) | SQL and R: loading, checks, joins, monthly table, charts, repeat rate, monthly report |
| [`olist-customer-segments.ipynb`](olist-customer-segments.ipynb) | Python: merge, RFM table, K-means, segment chart |
| `monthly-orders.png`, `monthly-revenue.png`, `customer-segments.png` | Charts |

## 8. What I learned

- Checking the data first matters. Row counts caught a wrong file early, and the `customer_id` versus `customer_unique_id` difference changes the repeat rate completely.
- A join can quietly drop rows, so I compare counts before and after.
- One headline number can hide a problem: in August, orders rose while revenue fell.
- Clustering is only useful once each group gets a plain name and an action.
