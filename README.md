# Retail Customer Segmentation with RFM

**17.3% of customers accounted for 58.0% of recorded spending.** I analyzed two years of purchases from a UK online retailer to decide who to prioritize for retention and who to include in a win-back test.

**5,878 customers · 779,425 cleaned purchase lines · 6 segments**  
Python · pandas · Jupyter · BigQuery SQL · Gemini API

[Data cleaning](01_data_inspection.ipynb) · [Customer analysis and campaign demo](02_rfm_segmentation.ipynb) · [BigQuery SQL](03_rfm_bigquery.sql)

![Share of customers and recorded spending by segment. Champions represented 17.3% of customers and 58.0% of spending. At Risk represented 30.6% of customers and 17.0% of spending.](images/segment_share.png)

## What I would do with these results

**Retain Champions and Loyal customers first.** Together, they accounted for **75.8% of recorded spending**. I would start by testing early access or loyalty perks with these groups.

**Test a win-back email with 824 repeat buyers.** The At Risk segment had 1,800 customers, but the test would target only those with at least two recorded orders and more than £867.74 in spending after subtracting recorded cancellations. I would randomly assign some eligible customers to a no-email group and compare repeat-purchase rates over the same period. This is a proposed test; no emails were sent and no campaign lift was measured.

| Segment | Customers | Share of customers | Share of recorded spending |
| :--- | ---: | ---: | ---: |
| Champions | 1,015 | 17.3% | 58.0% |
| Loyal | 887 | 15.1% | 17.8% |
| At Risk | 1,800 | 30.6% | 17.0% |
| Promising | 940 | 16.0% | 5.0% |
| Lost | 1,131 | 19.2% | 2.0% |
| New | 105 | 1.8% | 0.2% |

## How I checked the numbers

1. **Cleaned the transactions.** I started with 1,067,371 rows and kept 779,425. I excluded exact duplicates, missing customer IDs, canceled invoices, and nonpositive quantities or prices. I calculated line spending as quantity × unit price.
2. **Built the segments in Python.** Recency measures days since the last recorded purchase as of December 10, 2011. Frequency counts distinct invoices. Monetary value sums recorded spending on retained purchase lines. I assigned customers to the first segment rule they matched.
3. **Reproduced the segment summary in BigQuery.** All six customer counts matched Python, and spending matched within £0.01 per segment. Both implementations used the same cleaned input, so this checks the segmentation logic, not the cleaning independently.
4. **Checked whether cancellations changed the recommendation.** I kept the original segment labels and subtracted recorded cancellations by customer. The share for Champions and Loyal rose from 75.8% to about 77.7%, and the proposed win-back group shrank from 847 to 824.

The main table shows spending before subtracting cancellations, not net sales or profit. The dataset ends in 2011, and a customer labeled **New** has one observed order—not necessarily their first-ever purchase.

## From analysis to campaign copy

The segment labels come from the RFM rules in Python and SQL. I used ChatGPT to help prepare the BigQuery SQL for submission, and Claude to turn the aggregate results into the chart above and help develop the cancellation check.

In Jupyter, I called the **Gemini API** to draft three sample emails for Champions, At Risk, and New customers. I sent only a three-row segment summary and campaign goals, then reviewed the drafts and revised the prompt when the copy implied new stock or first-ever purchases. No customer-level records were sent to Gemini.

## Run it yourself

1. Download and unzip [UCI Online Retail II](https://archive.ics.uci.edu/dataset/502/online%2Bretail%2Bii). Put `online_retail_II.xlsx` beside the notebooks. The workbook and cleaned data are not included in this repository.
2. Install Jupyter, pandas, NumPy, and openpyxl. Run the data-cleaning notebook to create `data/clean_transactions.csv.gz`, then run the RFM notebook. You can skip the Gemini cells and still run the cancellation check at the end.
3. For BigQuery, load the cleaned CSV into `retail_rfm.clean_transactions`, skip one header row, and match the columns by position using the schema below. Run the SQL from the project containing that table.
4. The optional Gemini demo uses `google-genai`. Use your own Gemini API key and enter it in the notebook’s masked prompt, never in the code or repository.

```text
invoice STRING, stock_code STRING, description STRING, quantity INT64,
invoice_date DATETIME, price FLOAT64, customer_id STRING, country STRING,
revenue FLOAT64
```

**Data source:** Chen, D. (2012). *Online Retail II* [Dataset]. UCI Machine Learning Repository. [DOI: 10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D). [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
