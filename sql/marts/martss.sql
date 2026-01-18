-- Monthly denial trends
CREATE TABLE rc_demo.mart_denial_trends_monthly AS
SELECT
  date_trunc('month', l.clm_thru_date) AS month,
  l.claim_type,
  d.denial_category,
  COUNT(*) AS total_lines,
  COUNT(d.denial_event_id) AS denied_lines,
  COUNT(d.denial_event_id)::numeric / COUNT(*) AS denial_rate
FROM rc_demo.fact_claim_line l
LEFT JOIN rc_demo.fact_denial_event d
  ON d.claim_type = l.claim_type
 AND d.clm_id = l.clm_id
 AND d.line_num = l.line_num
GROUP BY 1,2,3
ORDER BY 1,2,3;

-- Provider-level drivers (this sells the story)
CREATE TABLE rc_demo.mart_provider_denial_drivers AS
SELECT
  l.prvdr_num,
  d.denial_category,
  COUNT(*) AS denied_lines,
  AVG(d.denial_prob) AS avg_denial_prob
FROM rc_demo.fact_denial_event d
JOIN rc_demo.fact_claim_line l
  ON d.claim_type = l.claim_type
 AND d.clm_id = l.clm_id
 AND d.line_num = l.line_num
GROUP BY 1,2
HAVING COUNT(*) >= 100
ORDER BY denied_lines DESC;

-- HCPCS + ICD drivers
DROP TABLE IF EXISTS rc_demo.mart_hcpcs_icd_drivers;

CREATE TABLE rc_demo.mart_hcpcs_icd_drivers AS
SELECT
  l.claim_type,
  l.prvdr_num,
  l.hcpcs_cd,
  l.icd9_dgns_cd_1 AS icd_primary,
  d.denial_category,
  COUNT(*) AS denied_lines,
  AVG(d.denial_prob) AS avg_denial_prob,
  SUM(d.denial_amount) AS denied_amount
FROM rc_demo.fact_denial_event d
JOIN rc_demo.fact_claim_line l
  ON d.claim_type = l.claim_type
 AND d.clm_id = l.clm_id
 AND d.line_num = l.line_num
GROUP BY 1,2,3,4,5;

CREATE INDEX IF NOT EXISTS idx_mart_drivers_claimtype ON rc_demo.mart_hcpcs_icd_drivers(claim_type);
CREATE INDEX IF NOT EXISTS idx_mart_drivers_prvdr     ON rc_demo.mart_hcpcs_icd_drivers(prvdr_num);
CREATE INDEX IF NOT EXISTS idx_mart_drivers_hcpcs     ON rc_demo.mart_hcpcs_icd_drivers(hcpcs_cd);

-- Category $ impact
CREATE TABLE IF NOT EXISTS rc_demo.mart_denial_category_impact AS
SELECT
  denial_category,
  COUNT(*) AS denied_lines,
  SUM(denial_amount) AS denied_amount,
  AVG(denial_prob) AS avg_denial_prob
FROM rc_demo.fact_denial_event
GROUP BY 1;

-- Provider x category (for heatmap)
CREATE TABLE IF NOT EXISTS rc_demo.mart_provider_category AS
SELECT
  l.prvdr_num,
  d.denial_category,
  COUNT(*) AS denied_lines,
  AVG(d.denial_prob) AS avg_denial_prob,
  SUM(d.denial_amount) AS denied_amount
FROM rc_demo.fact_denial_event d
JOIN rc_demo.fact_claim_line l
  ON d.claim_type = l.claim_type
 AND d.clm_id = l.clm_id
 AND d.line_num = l.line_num
GROUP BY 1,2;

CREATE INDEX IF NOT EXISTS idx_provider_category_prvdr ON rc_demo.mart_provider_category(prvdr_num);

-- second mart for total lines by provider+hcpcs+icd
DROP TABLE IF EXISTS rc_demo.mart_hcpcs_icd_total_lines;

CREATE TABLE rc_demo.mart_hcpcs_icd_total_lines AS
SELECT
  l.claim_type,
  l.prvdr_num,
  l.hcpcs_cd,
  l.icd9_dgns_cd_1 AS icd_primary,
  COUNT(*) AS total_lines
FROM rc_demo.fact_claim_line l
GROUP BY 1,2,3,4;

CREATE INDEX IF NOT EXISTS idx_total_lines_keys
ON rc_demo.mart_hcpcs_icd_total_lines (claim_type, prvdr_num, hcpcs_cd, icd_primary);

