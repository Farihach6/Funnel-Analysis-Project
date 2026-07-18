LogicStack Data Analysis Internship – Week 4

Funnel Analysis (SQL + Power BI)

Objective

Analyze user behavior on a digital platform using SQL, identify where users
drop off in the conversion funnel, and build an interactive Power BI
dashboard with actionable business recommendations.

Tools Used


MySQL / MySQL Workbench – data exploration and funnel/revenue analysis
Power BI Desktop – interactive dashboard and visualizations
Dataset: client_site_dataset.csv (21,409 rows, 10,000 unique users)


Files in this Repository

FileDescriptionclient_site_dataset.csvSource datasetfunnel_analysis.sqlAll SQL queries for Tasks 1–5 (exploration, funnel, revenue, business insights, drop-off)dashboard.pbixPower BI dashboard with KPI cards, funnel chart, and 4 supporting visualsREADME.mdThis file

A Note on the Funnel

The brief describes a 5-step funnel (Visit → Session Start → Product View →
Action/Click → Purchase), but the raw dataset only contains 4 distinct event
types: Browse, Add to Cart, Checkout, Purchase. There's no separate event
for "visit" vs "product view," and no explicit "session start" event.

Assumption used: Browse represents Visit + Session Start + Product View
combined (it's the first action in every session), Add to Cart represents
the Action/Interaction step, and Checkout is kept as an additional real step
before Purchase. This gives a clean, data-supported 4-stage funnel:
Browse → Add to Cart → Checkout → Purchase.

Key Findings


Browse → Purchase conversion: 10.04% (only 1,004 of 10,000 users who browsed completed a purchase)
Biggest drop-off: Checkout → Purchase, where 71% of users abandon before paying — the single largest leak in the funnel, bigger than Browse→Cart (30.5%) or Cart→Checkout (50.3%)
Best performing channel: Google Ads — highest conversion rate (10.63%) and highest revenue ($73,862)
Best performing device: Desktop — highest conversion (10.58%) and highest revenue ($98,472); Mobile lags on both (9.47%, $84,231)
Top revenue region: South ($77,421), about 19% ahead of the lowest region (West, $65,140)
Total revenue: $277,323.06 across the full dataset


Business Recommendations


Fix checkout abandonment first — simplify the checkout flow (fewer form fields, visible progress bar, guest checkout, more payment options), since 71% of near-customers are lost right here.
Increase investment in Google Ads and Social Media, the two best-converting channels, while investigating why Organic traffic underperforms.
Prioritize mobile checkout optimization — Mobile has strong traffic but the lowest conversion of the three devices; small UX/speed fixes here could recover meaningful revenue.


How to Reproduce


Import client_site_dataset.csv into MySQL as a table named client_site_data
Run the queries in funnel_analysis.sql one by one in MySQL Workbench
Open Funnel_Analysis_Dashboard.pbix in Power BI Desktop, or rebuild it by importing the
same CSV and following the KPI/visual specs in the project report


Author

Fariha Chaudhary
