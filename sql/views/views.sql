-- pre-submission risk scoring (ML angle)
CREATE VIEW rc_demo.v_line_model AS
SELECT
  l.claim_type,
  l.prvdr_num,
  l.hcpcs_cd,
  l.icd9_dgns_cd_1,
  (l.clm_thru_date - l.clm_from_date) AS service_span_days,
  b.bene_hi_cvrage_tot_mons,
  b.bene_hmo_cvrage_tot_mons,
  CASE WHEN d.denial_event_id IS NULL THEN 0 ELSE 1 END AS y_denied
FROM rc_demo.fact_claim_line l
LEFT JOIN rc_demo.dim_beneficiary_2009 b
  ON b.desynpuf_id = l.desynpuf_id
LEFT JOIN rc_demo.fact_denial_event d
  ON d.claim_type = l.claim_type
 AND d.clm_id = l.clm_id
 AND d.line_num = l.line_num;
 
 -- Worklist view (top risk)
CREATE OR REPLACE VIEW rc_demo.v_high_risk_worklist AS
WITH base AS (
  SELECT
    l.claim_type,
    l.clm_id,
    l.line_num,
    l.desynpuf_id,
    l.prvdr_num,
    l.hcpcs_cd,
    l.icd9_dgns_cd_1 AS icd_primary,
    l.clm_from_date,
    l.clm_thru_date,
    d.denial_prob,
    d.denial_category,
    d.denial_code
  FROM rc_demo.fact_claim_line l
  JOIN rc_demo.fact_denial_event d
    ON d.claim_type = l.claim_type
   AND d.clm_id = l.clm_id
   AND d.line_num = l.line_num
)
SELECT
  b.*,
  m.fix_owner,
  m.recommended_action
FROM base b
LEFT JOIN rc_demo.dim_denial_code_map m
  ON m.denial_code = b.denial_code;
  
-- top CPT/ICD per provider+category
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
    1000.0 * SUM(d.denied_lines) / NULLIF(MAX(t.total_lines), 0) AS denials_per_1k,
    ROW_NUMBER() OVER (
      PARTITION BY d.claim_type, d.prvdr_num, d.denial_category
      ORDER BY 1000.0 * SUM(d.denied_lines) / NULLIF(MAX(t.total_lines), 0) DESC
    ) AS rn
  FROM rc_demo.mart_hcpcs_icd_drivers d
  JOIN rc_demo.mart_hcpcs_icd_total_lines t
    ON  t.claim_type   = d.claim_type
    AND t.prvdr_num    = d.prvdr_num
    AND t.hcpcs_cd     = d.hcpcs_cd
    AND t.icd_primary  = d.icd_primary
  GROUP BY 1,2,3,4,5
) x
WHERE rn = 1;