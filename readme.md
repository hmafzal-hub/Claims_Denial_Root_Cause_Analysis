# Claims Denial Root Cause Analyzer

## Overview
This project is an end-to-end **healthcare revenue cycle analytics product** that analyzes medical claims data to:

- Identify systemic drivers of claim denials
- Quantify denial impact by provider, category, and procedure
- Predict denial risk **before submission**
- Surface actionable worklists for revenue cycle teams

The solution goes beyond static dashboards and demonstrates a full pipeline from **raw claims data → analytical marts → predictive modeling → operational BI**.

---

## Business Problem
Claim denials create significant revenue leakage for healthcare organizations. Most analytics focus on *after-the-fact* reporting, making it difficult for teams to:

- Understand root causes at scale
- Prioritize the highest-risk claims
- Take preventive action before submission

This project addresses those gaps by combining **root-cause analysis** with **predictive risk scoring**.

---

## High-Level Architecture

```
CMS SynPUF Data (Inpatient + Outpatient)
        │
        ▼
Python (Data Cleaning + Feature Engineering)
        │
        ▼
PostgreSQL
 ├─ Staging Tables
 ├─ Fact & Dimension Tables
 ├─ Analytical Marts
 └─ Predictive / Worklist Views
        │
        ▼
Power BI & Streamlit Dashboards
```

### Core Technologies
- **Python**: pandas, numpy, SQLAlchemy
- **PostgreSQL**: dimensional modeling, analytical views
- **Power BI**: interactive dashboards and drill-through
- **Streamlit**: lightweight demo UI

---

## Data Sources
- **CMS Synthetic Public Use Files (SynPUF)**
  - Inpatient claims
  - Outpatient claims
  - Beneficiary summary files

Synthetic data was used to allow full modeling without PHI.

---

## Data Model

### Core Fact Tables
- `fact_claim_line`
- `fact_denial_event` (synthetic denials)

### Dimensions
- `dim_beneficiary`
- `dim_denial_category`
- `dim_date`

### Analytical Marts
- `mart_denial_trends_monthly`
- `mart_provider_category`
- `mart_hcpcs_icd_drivers`
- `mart_hcpcs_icd_total_lines`

---

## Synthetic Denial Modeling
Denials were generated probabilistically at the **claim-line level** using interpretable drivers:

- Provider latent risk
- CPT / HCPCS risk
- Coverage eligibility proxies
- Service span (timely filing proxy)

### Denial Probability Formula (Conceptual)

```
P(denial) = sigmoid(
    provider_risk
  + procedure_risk
  + eligibility_signal
  + authorization_signal
  + timely_filing_signal
)
```

Denied lines were assigned:
- Denial category
- Denial code
- Denial amount
- Denial date

---

## Heavy SQL Work (Example)

### Highest-Risk CPT / ICD per Provider & Category
This query precomputes the most denial-prone CPT/ICD combination to ensure **fast BI performance**.

```sql
CREATE OR REPLACE VIEW rc_demo.v_top_cpticd_risk AS
SELECT *
FROM (
  SELECT
    d.claim_type,
    d.prvdr_num,
    d.denial_category,
    d.hcpcs_cd,
    d.icd_primary,
    SUM(d.denied_lines)  AS denied_lines,
    SUM(d.denied_amount) AS denied_amount,
    1000.0 * SUM(d.denied_lines)
      / NULLIF(MAX(t.total_lines), 0) AS denials_per_1k,
    ROW_NUMBER() OVER (
      PARTITION BY d.claim_type, d.prvdr_num, d.denial_category
      ORDER BY 1000.0 * SUM(d.denied_lines)
        / NULLIF(MAX(t.total_lines), 0) DESC
    ) AS rn
  FROM rc_demo.mart_hcpcs_icd_drivers d
  JOIN rc_demo.mart_hcpcs_icd_total_lines t
    ON  t.claim_type  = d.claim_type
    AND t.prvdr_num   = d.prvdr_num
    AND t.hcpcs_cd    = d.hcpcs_cd
    AND t.icd_primary = d.icd_primary
  GROUP BY 1,2,3,4,5
) x
WHERE rn = 1;
```

This approach avoids expensive DAX calculations and ensures sub-second dashboard performance.

---

## Dashboards

### Page 1 – Denial Trend Analysis
**Purpose:** Monitor denial rates over time

- Line chart: Denial rate by month and category
- Slicers: Claim type, provider, category

![Denial Trend Analysis](images/page1_trends.png)

---

### Page 2 – Financial Impact by Denial Category
**Purpose:** Identify where revenue leakage occurs

- Bar chart: Denied amount by category
- Table: Lines, dollars, average risk

![Financial Impact by Denial Category](images/page2_financials.png)

---

### Page 3 – Provider × Denial Category Heatmap
**Purpose:** Detect systemic provider-level issues

- Matrix with conditional formatting
- Top 50 providers by denied volume

![Provider Denial Heatmap](images/page3_provider_heatmap.png)

---

### Page 4 – CPT / ICD Driver Analysis
**Purpose:** Identify procedure-level root causes

- CPT/ICD-level denial rates (per 1K lines)
- Highest-risk combinations surfaced via KPI

![CPT / ICD Driver Analysis](images/page4_cpt_icd_drivers.png)

---

### Page 5 – High-Risk Claims Worklist
**Purpose:** Turn analytics into action

- Claim-line work queue sorted by predicted risk
- Fix owner and recommended action
- Filters for provider, category, risk threshold

![High-Risk Claims Worklist](images/page5_worklist.png)

---

## Key Skills Demonstrated

- Healthcare claims domain knowledge
- Dimensional data modeling
- SQL optimization for analytics
- Feature engineering for risk models
- Predictive classification logic
- BI performance tuning
- Product-oriented dashboard design

---

## How This Would Be Used in Practice

1. **Leadership** monitors denial trends and financial impact
2. **RCM managers** identify problem providers and procedures
3. **Operations teams** work prioritized, high-risk claim queues
4. **Preventive actions** reduce future denial rates

---

## Next Enhancements (Future Work)

- Add payer-level modeling
- Incorporate real authorization rules
- Train ML models on real denial outcomes
- Automate feedback loop from resolved denials

---

## Author
Muhammad Afzal
---
Built as a portfolio project demonstrating advanced healthcare analytics and BI engineering capabilities.

---

*All data is synthetic and used for demonstration purposes only.*

