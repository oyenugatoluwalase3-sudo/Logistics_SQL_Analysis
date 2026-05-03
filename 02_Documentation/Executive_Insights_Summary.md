# Logistics Operations Analysis — Insight Summary Report

This report summarizes the key operational insights derived from the SQL analysis.

## Project Overview
This project builds and analyzes a logistics database for a freight transportation company. The database spans 14 tables covering the entire operation: from customer contracts and route planning, down to trip execution, safety incidents, and vehicle maintenance. The goal is to show how SQL translates raw supply chain data into practical fleet management decisions.

---

## Phase 3 & 4 — Baseline Capacity and Driver Performance
* **Beyond Volume:** Tracking total trips shows who works the most, but volume alone is misleading. A driver logging 500 trips but racking up safety incidents creates hidden liability costs that wipe out their revenue.
* **Facility Detention:** Monitoring average delivery times highlights drivers who consistently hit delays on standard routes. This usually points to detention issues at specific customer facilities rather than bad driving.

## Phase 5 — Vehicle and Maintenance Analytics
* **Downtime Impact:** Tracking repair frequency separates routine upkeep from chronic breakdowns. Emergency repairs cause the longest downtime, showing exactly why preventive maintenance schedules matter.
* **Asset Reallocation:** Comparing utilization rates against maintenance costs by terminal helps flag underperforming fleets. Terminals with low utilization but high repair costs are prime targets for audits.

## Phase 6 — Route and Geography Insights
* **Lane Profitability:** Looking at delivery outcomes by route isolates geographic problems. If a specific lane is always delayed regardless of who drives it, the issue is the lane itself (e.g., bad transit time estimates or corridor congestion).
* **Volume Corridors:** Identifying lanes by load frequency shows the company's most important routes, giving the sales team hard data to negotiate better contract pricing.

## Phase 7 — Multi-Table Integration
* **The Master View:** Connecting commercial agreements (`loads`, `customers`) to physical execution (`trips`, `delivery_events`) creates one unified picture. By using careful `LEFT JOIN` logic, we avoided standard database traps (like artificially duplicating revenue) when calculating load profitability.
* **Customer Segment Success:** Segmenting delivery success by customer type shows whether premium B2B accounts actually get better, more reliable service than standard retail accounts.

## Phase 8 — Ranked Analytics & Trends
* **Fleet Leaderboards:** Using `RANK()` window functions isolates top-tier personnel. By looking at on-time percentages alongside total volume, we built a reliable list of drivers to handle high-stakes freight.
* **Month-over-Month Variance:** The `LAG()` function lets us track historical utilization trends. A truck showing a negative Month-over-Month variance is declining structurally and needs a maintenance review before it breaks down on the road.

## Phase 9 — Operational Classification
* **Hard Thresholds:** Standardizing metrics into High/Medium/Low utilization bands lets management read the data instantly without doing mental math.
* **Normalized Safety Rates:** Instead of raw incident counts, we built safety tags based on incident-to-trip ratios. This proves that a driver with 3 incidents across 200 trips is statistically safer than a driver with 2 incidents across 15 trips. 
* **Refined Timeliness:** Using `DATEDIFF` let us categorize delays accurately while specifically trapping negative numbers to reward "Early Deliveries."

## Phase 10 — Executive Business Reporting
* **Downtime Translation:** Converting raw downtime hours into days lost gives non-technical stakeholders immediate context. High-downtime trucks lost roughly 3 to 5 days of operation a month.
* **Spectrum Analysis:** Using `UNION ALL` allowed us to compare the best and worst routes in a single view, showing exactly where to step in and fix bad lanes.
* **The Financial Impact of Reliability:** Grouping drivers into performance brackets proved the business case: Top Tier drivers (90%+ on-time) brought in ~18% more average monthly revenue. This quantifies exactly why investing in driver retention matters.