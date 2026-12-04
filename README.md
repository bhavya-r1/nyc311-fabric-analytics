# NYC 311 Service Requests Analytics | Microsoft Fabric

<img width="1147" height="643" alt="Operation_overview" src="https://github.com/user-attachments/assets/30457761-7b61-4280-aade-7a5997507ff3" />

<img width="1157" height="637" alt="Agency_performance" src="https://github.com/user-attachments/assets/80039583-b0e9-4bb6-ac99-bc836b488a63" />

## Data Architecture

### Semantic Model
![NYC 311 Semantic Model](screenshots/semantic_model.png)

### Gold Layer Tables
![Gold Layer Tables](screenshots/gold_layer_tables.png)

### Fabric Workspace Lineage
![Workspace Lineage](screenshots/workspace_lineage.png)

An end-to-end analytics project using Microsoft Fabric to analyse NYC 311 service requests from January 2023 to December 2025.

Built with a Medallion Architecture (Bronze, Silver, Gold), PySpark, Delta Lake, SQL, Direct Lake, and Power BI.

The project focuses on complaint volumes, agency performance, resolution times, and outstanding service backlogs.

---

## 1. Business Problem

New York City receives millions of 311 service requests across multiple agencies and boroughs.

The objective of this project is to analyse:

- How request volumes change over time.
- Which agencies handle the highest request volumes.
- Which agencies experience longer resolution times.
- Where outstanding request backlogs are concentrated.
- How service request patterns differ across boroughs.
- Whether requests with available due dates exceed their deadlines.

## 2. Dataset

**Source:** NYC Open Data – 311 Service Requests

**Dataset ID:** `erm2-nwe9`

**Analysis period:** January 2023 – December 2025

**Total records:** 10,338,079

## 3. Technology Stack

- Microsoft Fabric
- Fabric Lakehouse
- PySpark
- Delta Lake
- SQL Analytics Endpoint
- Direct Lake Semantic Model
- DAX
- Power BI
- GitHub

## Project Files

- `screenshots/` – Power BI dashboard screenshots.
- `sql/validation_queries.sql` – SQL queries used to validate agency backlogs, borough backlogs, and missing closure dates.
- `dax/nyc311_measures.dax` – Documentation of the 13 DAX measures used in the semantic model.

## 4. Data Architecture

The project follows the Medallion Architecture.

### Bronze Layer
- Ingested raw NYC 311 records from the public API.
- Stored raw data in the Lakehouse.
- Created the `bronze_311_raw` table.

**Ingestion Orchestration:** Data ingestion was executed manually through the Fabric notebook `01_ingest_bronze`. A scheduled Fabric Data Pipeline (`pl_311_daily`) has not been implemented.

### Silver Layer
- Performed data quality checks.
- Checked missing values and duplicate request IDs.
- Validated date fields.
- Calculated resolution hours.
- Retained records while setting invalid closure dates to null.

### Gold Layer
Created a reporting-ready dimensional model containing:

**Fact table**
- `gold_fact_requests`

**Dimension tables**
- `gold_dim_date`
- `gold_dim_agency`
- `gold_dim_complaint`
- `gold_dim_borough`
- `gold_dim_channel`

The Gold fact table contains 10,338,079 records.

## 5. Data Quality Findings

The data quality process identified:

| Check | Result |
|---|---:|
| Total records | 10,338,079 |
| Duplicate unique keys | 0 |
| Missing unique keys | 0 |
| Missing created dates | 0 |
| Missing agency values | 0 |
| Missing complaint types | 0 |
| Missing borough values | 0 |
| Missing valid closed dates after cleaning | 186,327 |

An important finding was that 54,488 records marked as `Closed` did not have a valid closure date.

Therefore, status and closure-date availability do not always align. Resolution-time calculations use records with valid resolution timestamps.

## 6. Semantic Model

Created a Direct Lake semantic model named `sm_nyc311`.

The model contains one fact table and five dimension tables connected through active one-to-many relationships.

The model supports analysis by:
- Date
- Agency
- Complaint
- Borough
- Channel

## 7. Key Performance Indicators

The report includes the following measures:

- Total Requests
- Closed Requests
- Open Backlog
- Open Backlog %
- Average Resolution Hours
- Median Resolution Hours
- P90 Resolution Hours
- SLA Eligible Requests
- SLA Breach Count
- SLA Breach %
- Previous Year Requests
- YoY Growth %
- Average Monthly Requests

## 8. Dashboard Pages

### Operations Overview

Analyses overall service request operations through:

- Total request volume
- Closed requests
- Median resolution time
- DSNY SLA breach percentage
- Year-over-year request growth
- Average monthly requests
- Monthly request trends
- Open backlog by borough
- Request distribution by borough
- Request status distribution

### Agency Performance

Compares agency-level performance through:

- Total agencies
- Average resolution time
- Median resolution time
- Open backlog percentage
- Average resolution time by agency
- P90 resolution time in tooltips
- Agency request and closure summary
- Open backlog by agency
- Total requests by agency

## 9. Key Findings

### Overall Request Volume
The project analysed 10.34 million service requests across the three-year period.

### Year-over-Year Growth
Request volume increased by **5.73% in 2025 compared with 2024**.

- 2024: 3,457,597 requests
- 2025: 3,655,759 requests

### Outstanding Backlog
The overall open backlog was **139,743 requests**, representing **1.35%** of all requests.

### Agency Performance
- EDC had an open backlog of 24.77%.
- DPR had an open backlog of 10.30%.
- TLC had an open backlog of 10.08%.

EDC and DPR also recorded the highest average resolution times among the agencies displayed in the report.

### Borough Performance
Queens had the largest absolute open backlog, with 44,852 requests.

Unspecified borough records had the highest backlog percentage at 4.71%, but represented a much smaller request volume.

## 10. Business Recommendations

Based on the analysis, the following actions are recommended:

1. **EDC – Address High Backlog:** Investigate the 24.77% open backlog and identify operational bottlenecks affecting request resolution.

2. **DPR – Improve Resolution Efficiency:** Review the factors contributing to its 3,035.5-hour average resolution time and 10.30% open backlog.

3. **TLC – Monitor Outstanding Requests:** Investigate its 10.08% open backlog and identify opportunities to improve request closure rates.

4. **Queens – Prioritise Backlog Monitoring:** Focus on Queens because it has the highest absolute open backlog, with 44,852 requests.

5. **Unspecified Borough – Improve Data Completeness:** Improve location-data capture to support more reliable borough-level reporting.

6. **DSNY – Monitor SLA Performance:** Continue monitoring deadline performance using available due-date records, recognising that SLA analysis is limited to eligible DSNY requests.

These recommendations are based on observed patterns in the dataset and identify areas for further operational investigation.

## 11. Important Limitations

- Due-date information is available only for DSNY requests in this dataset. Therefore, SLA breach analysis is limited to eligible DSNY records with available due dates.
- 186,327 records have no valid closure date after cleaning. These records are excluded from resolution-time calculations.
- Some records have a status of `Closed` despite lacking a valid closure date.
- Resolution-time averages can be influenced by unusually long-running requests. P90 is included to provide additional context.
- The dataset covers January 2023 through December 2025.

## 12. Row-Level Security (RLS)

Created a `BoroughManager` security role in the semantic model with a Brooklyn-only filter.

The role configuration was saved successfully. However, testing through **Test as role** was blocked by a Microsoft Fabric Single Sign-On (SSO) limitation.

No members have been assigned to the role, and end-to-end RLS functionality remains unverified.

## 13. Project Objective

This project demonstrates practical experience in:

- Large-scale data ingestion
- Data cleaning and transformation
- Medallion Architecture
- Dimensional data modelling
- SQL validation
- DAX measure development
- Power BI dashboard development
- Operational performance analysis

## 14. Author

**Bhavya R**

Aspiring Data Analyst
