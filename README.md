# 🛒 Olist E-Commerce Data Analytics — End-to-End Project

## 📌 Overview

A comprehensive data analytics project analysing the **Olist Brazilian E-Commerce marketplace** dataset — covering the full analytics pipeline from exploratory data analysis through SQL-based cleaning, advanced analytical queries, interactive dashboards, and executive reporting.

The project investigates **~100,000 orders** across **9 relational tables**, uncovering insights on revenue trends, customer behaviour, delivery operations, seller performance, and payment patterns.

---

## 🎯 Objective

- Perform a multi-table EDA across a complex relational e-commerce schema
- Clean and standardise data using PostgreSQL (deduplication, city normalisation, derived metrics)
- Answer 18 business-critical analytical questions using advanced SQL
- Build interactive dashboards for stakeholder exploration (Power BI + Plotly)
- Deliver actionable business recommendations through professional reports

---

## 🛠️ Tools & Technologies

| Tool | Purpose |
|---|---|
| **Python** (Pandas) | Exploratory Data Analysis, data profiling |
| **PostgreSQL** | Data cleaning, transformation, and advanced analytics |
| **Power BI** | Interactive BI dashboard with drill-downs and filters |
| **Plotly** | HTML-based interactive dashboard |
| **Microsoft Office** | Business report (DOCX) and executive presentation (PPTX) |

---

## 📂 Folder Structure

```
OLIST_Analysis/
├── 01_eda.ipynb                       # Exploratory Data Analysis (Python)
├── 02_cleaning.ipynb                  # Date type conversions & preprocessing
├── 03_CLEANING_DATA.sql               # SQL-based data cleaning & transformation
├── 04_FILTERING_AND_AGGREGATIONS.sql  # 18 analytical queries across 6 domains
├── DATASETS/                          # Raw source datasets (9 CSV files)
├── CLEANED_DATASETS/                  # Cleaned & transformed exports
├── Dashboard Screenshots/             # Power BI dashboard captures
├── olist_dashboard.html               # Interactive Plotly dashboard
├── OLIST_DATA.pbix                    # Power BI dashboard file
├── Olist_Analytics_Presentation.pptx  # Executive presentation
├── Olist_Business_Report.docx         # Full business report
└── Insights_and_Recommendations.docx  # Strategic recommendations
```

---

## 🔄 Workflow / Methodology

```
┌─────────────┐    ┌──────────────┐    ┌───────────────┐    ┌──────────────┐    ┌────────────────┐
│  Data Load   │───▶│     EDA      │───▶│   Cleaning    │───▶│   Analysis   │───▶│  Dashboards &  │
│  (9 CSVs)    │    │   (Python)   │    │ (Python + SQL)│    │    (SQL)     │    │   Reporting    │
└─────────────┘    └──────────────┘    └───────────────┘    └──────────────┘    └────────────────┘
```

1. **Data Loading**: Imported 9 relational CSV files into Pandas for profiling
2. **Exploratory Data Analysis**: Automated profiling of all tables — shape, types, nulls, duplicates, samples
3. **Data Cleaning (SQL)**: Geolocation deduplication, city name standardisation (Portuguese diacritics), derived delivery metrics, null handling, column pruning
4. **Analytical Queries**: 18 structured business questions organised across 6 analytical domains
5. **Dashboard & Reporting**: Interactive Power BI and Plotly dashboards, business report, and executive presentation

---

## 📊 Key Analysis Steps

### SQL Data Cleaning
- Deduplicated 261K+ geolocation records using `CTID`-based windowed deletion
- Standardised Brazilian city names using PostgreSQL `unaccent` extension
- Engineered `delivery_days` and `late_delivery` columns from timestamp arithmetic
- Translated Portuguese product categories to English via lookup table joins
- Handled 610 null product categories and 87K+ null review titles

### Analytical Domains (18 Queries)

| Domain | Questions | SQL Techniques |
|---|---|---|
| **Revenue & Sales** | Top categories by revenue, MoM growth, Pareto analysis, AOV | CTEs, `LAG()`, window functions |
| **Customer Behaviour** | Repeat purchase rate, lifetime value ranking, RFM segmentation | `NTILE()`, `DENSE_RANK()`, `FILTER` |
| **Delivery & Operations** | Avg delivery time by state, late delivery %, review correlation | Aggregate joins, cross-table analysis |
| **Seller Performance** | Worst-reviewed high-volume sellers, low-review categories | Conditional aggregation |
| **Payments** | Payment method distribution, installment patterns by category | Multi-table joins |
| **Additional Insights** | Freight cost ratios, YoY revenue growth | `LAG()`, ratio calculations |

### Advanced Techniques Demonstrated
- **RFM Analysis** (Recency-Frequency-Monetary) using `NTILE(5)` for customer scoring
- **Pareto / 80-20 Rule** to identify sellers generating top 20% of revenue
- **Month-over-Month Growth** with `LAG()` window function and percentage calculations
- **Late Delivery Correlation** with review scores — cross-table analytical join

---

## 💡 Insights & Outcomes

### Revenue & Sales
- **Top category by revenue**: Health & Beauty, followed by Watches and Bed/Bath/Table
- **MoM revenue growth** showed consistent upward trajectory from Jan 2017 through mid-2018
- **Pareto analysis** confirmed that a small percentage of sellers generate disproportionate revenue

### Customer Behaviour
- **96.9% of customers made only one purchase** — extremely low repeat rate typical of marketplace models
- RFM segmentation revealed distinct customer clusters for targeted marketing
- São Paulo (SP) state dominates both customer count and average spend

### Delivery & Operations
- Late deliveries strongly correlate with low review scores (1-2 stars)
- Average delivery time varies significantly by Brazilian state — logistics opportunity
- ~6-7% of orders experienced late delivery

### Payment Patterns
- Credit card is the dominant payment method with the highest installment usage
- Higher-value product categories show higher average installment counts

---

## 🧰 Skills Demonstrated

- **SQL Mastery**: CTEs, window functions (`LAG`, `DENSE_RANK`, `NTILE`, `ROW_NUMBER`), `FILTER` clause, subqueries, multi-table joins
- **Data Cleaning**: Deduplication strategies, null handling, type conversion, derived feature engineering
- **Analytical Thinking**: RFM segmentation, Pareto analysis, correlation analysis, time-series decomposition
- **Data Visualisation**: Power BI interactive dashboards, Plotly HTML charts
- **Business Communication**: Executive presentations, written business reports, strategic recommendations
- **Multi-Tool Proficiency**: Python → SQL → Power BI → Office pipeline

---

## ✅ Conclusion

This project demonstrates a complete, real-world data analytics workflow on a complex multi-table e-commerce dataset. From raw data profiling through advanced SQL analytics to interactive dashboards and executive reporting, it showcases the full spectrum of skills expected in a data analyst role — with particular strength in **SQL analytics** and **multi-stakeholder communication**.

---

## 👨‍💻 Author

**Yash Patel**  
Data Analytics Portfolio Project  
Built with Python, PostgreSQL, Power BI, and Plotly
