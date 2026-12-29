-- Retail customer segmentation (RFM) | BigQuery GoogleSQL
-- Source: UCI Online Retail II, cleaned in 01_data_inspection.ipynb.
-- Load data/clean_transactions.csv.gz into retail_rfm.clean_transactions
-- in your current BigQuery project. Skip the CSV header row. The query uses
-- customer_id (STRING), invoice (STRING), invoice_date (DATETIME), and
-- revenue (FLOAT64). Keep the column mapping used for the original load.
-- The snapshot date is one day after the last purchase in this dataset.
-- Spending sums the retained purchase-line revenue, not net sales or profit.

WITH customer_rfm AS (
  SELECT
    customer_id,
    DATE_DIFF(DATE '2011-12-10', DATE(MAX(invoice_date)), DAY) AS recency_days,
    COUNT(DISTINCT invoice) AS frequency,
    SUM(revenue) AS monetary
  FROM `retail_rfm.clean_transactions`
  GROUP BY customer_id
),

scored AS (
  SELECT
    customer_id,
    monetary,
    CASE
      WHEN recency_days <= 26 THEN 4
      WHEN recency_days <= 96 THEN 3
      WHEN recency_days <= 380 THEN 2
      ELSE 1
    END AS r_score,
    CASE
      WHEN frequency <= 1 THEN 1
      WHEN frequency <= 3 THEN 2
      WHEN frequency <= 7 THEN 3
      ELSE 4
    END AS f_score,
    CASE
      WHEN monetary <= 342.28 THEN 1
      WHEN monetary <= 867.74 THEN 2
      WHEN monetary <= 2248.30 THEN 3
      ELSE 4
    END AS m_score
  FROM customer_rfm
),

segmented AS (
  SELECT
    customer_id,
    monetary,
    -- The first matching rule wins, just as in the Python notebook.
    CASE
      WHEN r_score = 4 AND f_score >= 3 AND m_score >= 3 THEN 'Champions'
      WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal'
      WHEN r_score = 4 AND f_score = 1 THEN 'New'
      WHEN r_score >= 3 THEN 'Promising'
      WHEN r_score = 2 OR f_score >= 3 OR m_score >= 3 THEN 'At Risk'
      ELSE 'Lost'
    END AS segment
  FROM scored
)

SELECT
  segment,
  COUNT(*) AS customers,
  ROUND(SUM(monetary), 2) AS total_spending
FROM segmented
GROUP BY segment
ORDER BY customers DESC, segment;
