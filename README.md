# Olist E-Commerce Delivery & Review Analytics

## Project Overview
An end-to-end data analytics project examining how shipping delays impact customer satisfaction across Brazil using the Olist E-Commerce dataset. The goal was to quantify the relationship between late deliveries and review scores, identify delivery anomalies, and pinpoint states requiring logistics intervention.

## Key Business Insights
- **Total Delivered Orders Analyzed:** 96,470
- **Late Order Rate:** 8.11% (7,826 delayed orders)
- **Review Score Impact:** Average review score drops sharply from **4.29** (on-time) to **2.57** (delayed) — and down to **1.7** for orders delayed 7+ days.
- **Geographic Bottlenecks:** **AL (23.93%)** and **MA (19.67%)** experienced the highest late-order rates, far above the platform average.
- **Anomaly Detection:** Flagged and visualized the **September 2017 delivery spike** on a monthly trend line using conditional marker formatting.

## Tools & Technologies
- **SQL:** Data exploration, joins, cleaning, and validation across the Olist tables.
- **Python (Pandas):** Exploratory data analysis, anomaly validation, and preparation.
- **Power BI & DAX:** Interactive 3-page report featuring custom measures (`Delayed Orders`, `Late Order %`, `Avg Review Score`, `Anomaly Color`), a `Delay Bucket` calculated column, and page-level navigation.

## Repository Files
- `data_cleaning.sql` — SQL scripts for data cleaning and preparation.
- `business_requirements.sql` — SQL queries answering the core business requirements.
- `olistprojectpandas.ipynb` — Python/Pandas notebook for analysis and anomaly validation.
- `olistpowerbi.pbix` — Interactive 3-page Power BI dashboard file.
- `HomePage.png`, `DeliveryOverview.png`, `AnomalyInvestigation.png` — Dashboard page screenshots.

## Dashboard Structure
1. **Home Page:** Executive navigation and Key Metrics Glossary.
2. **Delivery Overview:** Order volume trends, customer satisfaction breakdown, state-level order distribution, and on-time vs. delayed split.
3. **Anomaly Investigation:** Deep dive into delayed orders, monthly anomaly tracking, delay bucket review impact, and top 5 worst states by late-order rate.
