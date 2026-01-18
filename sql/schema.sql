-- 0) DB + Schema
CREATE DATABASE claims;
CREATE SCHEMA IF NOT EXISTS rc_demo;

-- 1) STAGING: Beneficiary (2009)
DROP TABLE IF EXISTS rc_demo.stg_beneficiary_2009_raw;
CREATE TABLE rc_demo.stg_beneficiary_2009_raw (
  desynpuf_id                  TEXT PRIMARY KEY,
  bene_birth_dt                INTEGER,
  bene_death_dt                DATE,
  bene_sex_ident_cd            TEXT,
  bene_race_cd                 TEXT,
  bene_esrd_ind                INTEGER,
  sp_state_code                INTEGER,
  bene_county_cd               TEXT,
  bene_hi_cvrage_tot_mons      INTEGER,
  bene_smi_cvrage_tot_mons     INTEGER,
  bene_hmo_cvrage_tot_mons     INTEGER,
  plan_cvrg_mos_num            INTEGER,
  sp_alzhdmta                  INTEGER,
  sp_chf                       INTEGER,
  sp_chrnkidn                  INTEGER,
  sp_cncr                      INTEGER,
  sp_copd                      INTEGER,
  sp_depressn                  INTEGER,
  sp_diabetes                  INTEGER,
  sp_ischmcht                  INTEGER,
  sp_osteoprs                  INTEGER,
  sp_ra_oa                     INTEGER,
  sp_strketia                  INTEGER,
  medreimb_ip                  NUMERIC(12,2),
  benres_ip                    NUMERIC(12,2),
  pppymt_ip                    NUMERIC(12,2),
  medreimb_op                  NUMERIC(12,2),
  benres_op                    NUMERIC(12,2),
  pppymt_op                    NUMERIC(12,2),
  medreimb_car                 NUMERIC(12,2),
  benres_car                   NUMERIC(12,2),
  pppymt_car                   NUMERIC(12,2)
);

-- 2) STAGING: Inpatient claims (2008–2010 combined)
DROP TABLE IF EXISTS rc_demo.stg_inpatient_claim_raw;
CREATE TABLE rc_demo.stg_inpatient_claim_raw (
  desynpuf_id                        text,
  clm_id                             text,
  segment                            integer,

  clm_from_dt                        date,
  clm_thru_dt                        date,
  prvdr_num                          text,

  clm_pmt_amt                        numeric(12,2),
  nch_prmry_pyr_clm_pd_amt           numeric(12,2),

  at_physn_npi                       text,
  op_physn_npi                       text,
  ot_physn_npi                       text,

  clm_admsn_dt                       date,
  admtnng_icd9_dgns_cd               text,

  clm_pass_thru_per_diem_amt         numeric(12,2),
  nch_bene_ip_ddctbl_amt             numeric(12,2),
  nch_bene_pta_coinsrnc_lblty_am      numeric(12,2),
  nch_bene_blood_ddctbl_lblty_am      numeric(12,2),

  clm_utlztn_day_cnt                 integer,
  nch_bene_dschrg_dt                 date,

  clm_drg_cd                         text,

  icd9_dgns_cd_1                     text,
  icd9_dgns_cd_2                     text,
  icd9_dgns_cd_3                     text,
  icd9_dgns_cd_4                     text,
  icd9_dgns_cd_5                     text,
  icd9_dgns_cd_6                     text,
  icd9_dgns_cd_7                     text,
  icd9_dgns_cd_8                     text,
  icd9_dgns_cd_9                     text,
  icd9_dgns_cd_10                    text,

  icd9_prcdr_cd_1                    text,
  icd9_prcdr_cd_2                    text,
  icd9_prcdr_cd_3                    text,
  icd9_prcdr_cd_4                    text,
  icd9_prcdr_cd_5                    text,
  icd9_prcdr_cd_6                    text,

  hcpcs_cd_1                         text,
  hcpcs_cd_2                         text,
  hcpcs_cd_3                         text,
  hcpcs_cd_4                         text,
  hcpcs_cd_5                         text,
  hcpcs_cd_6                         text,
  hcpcs_cd_7                         text,
  hcpcs_cd_8                         text,
  hcpcs_cd_9                         text,
  hcpcs_cd_10                        text,
  hcpcs_cd_11                        text,
  hcpcs_cd_12                        text,
  hcpcs_cd_13                        text,
  hcpcs_cd_14                        text,
  hcpcs_cd_15                        text,
  hcpcs_cd_16                        text,
  hcpcs_cd_17                        text,
  hcpcs_cd_18                        text,
  hcpcs_cd_19                        text,
  hcpcs_cd_20                        text,
  hcpcs_cd_21                        text,
  hcpcs_cd_22                        text,
  hcpcs_cd_23                        text,
  hcpcs_cd_24                        text,
  hcpcs_cd_25                        text,
  hcpcs_cd_26                        text,
  hcpcs_cd_27                        text,
  hcpcs_cd_28                        text,
  hcpcs_cd_29                        text,
  hcpcs_cd_30                        text,
  hcpcs_cd_31                        text,
  hcpcs_cd_32                        text,
  hcpcs_cd_33                        text,
  hcpcs_cd_34                        text,
  hcpcs_cd_35                        text,
  hcpcs_cd_36                        text,
  hcpcs_cd_37                        text,
  hcpcs_cd_38                        text,
  hcpcs_cd_39                        text,
  hcpcs_cd_40                        text,
  hcpcs_cd_41                        text,
  hcpcs_cd_42                        text,
  hcpcs_cd_43                        text,
  hcpcs_cd_44                        text,
  hcpcs_cd_45                        text
);


CREATE INDEX IF NOT EXISTS idx_ip_bene ON rc_demo.stg_inpatient_claim_raw(desynpuf_id);
CREATE INDEX IF NOT EXISTS idx_ip_thru ON rc_demo.stg_inpatient_claim_raw(clm_thru_dt);

-- 3) STAGING: Outpatient claims (2008–2010 combined)
DROP TABLE IF EXISTS rc_demo.stg_outpatient_claim_raw;

CREATE TABLE rc_demo.stg_outpatient_claim_raw (
  desynpuf_id                    text,
  clm_id                         text,
  segment                        bigint,

  clm_from_dt                    text,
  clm_thru_dt                    text,

  prvdr_num                      text,

  clm_pmt_amt                    numeric(12,2),
  nch_prmry_pyr_clm_pd_amt       numeric(12,2),

  at_physn_npi                   text,
  op_physn_npi                   text,
  ot_physn_npi                   text,

  nch_bene_blood_ddctbl_lblty_am  numeric(12,2),

  icd9_dgns_cd_1                 text,
  icd9_dgns_cd_2                 text,
  icd9_dgns_cd_3                 text,
  icd9_dgns_cd_4                 text,
  icd9_dgns_cd_5                 text,
  icd9_dgns_cd_6                 text,
  icd9_dgns_cd_7                 text,
  icd9_dgns_cd_8                 text,
  icd9_dgns_cd_9                 text,
  icd9_dgns_cd_10                text,

  icd9_prcdr_cd_1                text,
  icd9_prcdr_cd_2                text,
  icd9_prcdr_cd_3                text,
  icd9_prcdr_cd_4                text,
  icd9_prcdr_cd_5                text,
  icd9_prcdr_cd_6                text,

  nch_bene_ptb_ddctbl_amt        numeric(12,2),
  nch_bene_ptb_coinsrnc_amt      numeric(12,2),

  admtnng_icd9_dgns_cd           text,

  hcpcs_cd_1                     text,
  hcpcs_cd_2                     text,
  hcpcs_cd_3                     text,
  hcpcs_cd_4                     text,
  hcpcs_cd_5                     text,
  hcpcs_cd_6                     text,
  hcpcs_cd_7                     text,
  hcpcs_cd_8                     text,
  hcpcs_cd_9                     text,
  hcpcs_cd_10                    text,
  hcpcs_cd_11                    text,
  hcpcs_cd_12                    text,
  hcpcs_cd_13                    text,
  hcpcs_cd_14                    text,
  hcpcs_cd_15                    text,
  hcpcs_cd_16                    text,
  hcpcs_cd_17                    text,
  hcpcs_cd_18                    text,
  hcpcs_cd_19                    text,
  hcpcs_cd_20                    text,
  hcpcs_cd_21                    text,
  hcpcs_cd_22                    text,
  hcpcs_cd_23                    text,
  hcpcs_cd_24                    text,
  hcpcs_cd_25                    text,
  hcpcs_cd_26                    text,
  hcpcs_cd_27                    text,
  hcpcs_cd_28                    text,
  hcpcs_cd_29                    text,
  hcpcs_cd_30                    text,
  hcpcs_cd_31                    text,
  hcpcs_cd_32                    text,
  hcpcs_cd_33                    text,
  hcpcs_cd_34                    text,
  hcpcs_cd_35                    text,
  hcpcs_cd_36                    text,
  hcpcs_cd_37                    text,
  hcpcs_cd_38                    text,
  hcpcs_cd_39                    text,
  hcpcs_cd_40                    text,
  hcpcs_cd_41                    text,
  hcpcs_cd_42                    text,
  hcpcs_cd_43                    text,
  hcpcs_cd_44                    text,
  hcpcs_cd_45                    text
);



CREATE INDEX IF NOT EXISTS idx_op_bene ON rc_demo.stg_outpatient_claim_raw(desynpuf_id);
CREATE INDEX IF NOT EXISTS idx_op_thru ON rc_demo.stg_outpatient_claim_raw(clm_thru_dt);

-- Update file paths to where your CSVs live on the machine running Postgres.
COPY rc_demo.stg_beneficiary_2009_raw
FROM 'D:\GIT\Health Care\Claims\beneficiary_summary.csv'
WITH (FORMAT csv, HEADER true, QUOTE '"', DELIMITER ',');


COPY rc_demo.stg_inpatient_claim_raw
FROM 'D:\GIT\Health Care\Claims\inpatient_claims.csv'
WITH (FORMAT csv, HEADER true, QUOTE '"', DELIMITER ',');


SELECT COUNT(*) AS column_count
FROM information_schema.columns
WHERE table_schema = 'rc_demo'
  AND table_name   = 'stg_inpatient_claim_raw';

SELECT COUNT(*) AS column_count
FROM information_schema.columns
WHERE table_schema = 'rc_demo'
  AND table_name   = 'stg_outpatient_claim_raw';

SELECT ordinal_position, column_name
FROM information_schema.columns
WHERE table_schema = 'rc_demo'
  AND table_name   = 'stg_outpatient_claim_raw'
ORDER BY ordinal_position;
------------------------------------------------------------------

-- Beneficiary dimension

DROP TABLE IF EXISTS rc_demo.dim_beneficiary_2009;

CREATE TABLE rc_demo.dim_beneficiary_2009 AS
SELECT
  desynpuf_id,
  to_date(nullif(bene_birth_dt::text,''), 'YYYYMMDD') AS bene_birth_dt,
  to_date(nullif(bene_death_dt::text,''), 'YYYYMMDD') AS bene_death_dt,
  bene_sex_ident_cd,
  bene_race_cd,
  bene_esrd_ind,
  sp_state_code,
  bene_county_cd,
  bene_hi_cvrage_tot_mons,
  bene_smi_cvrage_tot_mons,
  bene_hmo_cvrage_tot_mons,
  plan_cvrg_mos_num,
  sp_alzhdmta, sp_chf, sp_chrnkidn, sp_cncr, sp_copd, sp_depressn, sp_diabetes,
  sp_ischmcht, sp_osteoprs, sp_ra_oa, sp_strketia
FROM rc_demo.stg_beneficiary_2009_raw;

ALTER TABLE rc_demo.dim_beneficiary_2009
ADD PRIMARY KEY (desynpuf_id);



select bene_birth_dt from rc_demo.stg_beneficiary_2009_raw;


DROP TABLE IF EXISTS rc_demo.dim_beneficiary_2009;

CREATE TABLE rc_demo.dim_beneficiary_2009 AS
SELECT
  desynpuf_id,

  CASE
    WHEN nullif(bene_birth_dt::text,'') ~ '^\d{8}$'
      THEN to_date(bene_birth_dt::text, 'YYYYMMDD')
    WHEN nullif(bene_birth_dt::text,'') ~ '^\d{4}-\d{2}-\d{2}$'
      THEN to_date(bene_birth_dt::text, 'YYYY-MM-DD')
    ELSE NULL
  END AS bene_birth_dt,

  CASE
    WHEN nullif(bene_death_dt::text,'') ~ '^\d{8}$'
      THEN to_date(bene_death_dt::text, 'YYYYMMDD')
    WHEN nullif(bene_death_dt::text,'') ~ '^\d{4}-\d{2}-\d{2}$'
      THEN to_date(bene_death_dt::text, 'YYYY-MM-DD')
    ELSE NULL
  END AS bene_death_dt,

  bene_sex_ident_cd,
  bene_race_cd,
  bene_esrd_ind,
  sp_state_code,
  bene_county_cd,
  bene_hi_cvrage_tot_mons,
  bene_smi_cvrage_tot_mons,
  bene_hmo_cvrage_tot_mons,
  plan_cvrg_mos_num,
  sp_alzhdmta, sp_chf, sp_chrnkidn, sp_cncr, sp_copd, sp_depressn, sp_diabetes,
  sp_ischmcht, sp_osteoprs, sp_ra_oa, sp_strketia
FROM rc_demo.stg_beneficiary_2009_raw;

ALTER TABLE rc_demo.dim_beneficiary_2009
ADD PRIMARY KEY (desynpuf_id);

--  Inpatient + outpatient facts
DROP TABLE IF EXISTS rc_demo.fact_inpatient_claim;
CREATE TABLE rc_demo.fact_inpatient_claim AS
SELECT
  r.*,
  r.clm_from_dt::date AS clm_from_date,
  r.clm_thru_dt::date AS clm_thru_date
FROM rc_demo.stg_inpatient_claim_raw r
WHERE EXTRACT(YEAR FROM r.clm_thru_dt::date) = 2009;

ALTER TABLE rc_demo.fact_inpatient_claim
ADD PRIMARY KEY (clm_id);

DROP TABLE IF EXISTS rc_demo.fact_outpatient_claim;
CREATE TABLE rc_demo.fact_outpatient_claim AS
SELECT
  r.*,
  r.clm_from_dt::date AS clm_from_date,
  r.clm_thru_dt::date AS clm_thru_date
FROM rc_demo.stg_outpatient_claim_raw r
WHERE EXTRACT(YEAR FROM r.clm_thru_dt::date) = 2009;

ALTER TABLE rc_demo.fact_outpatient_claim
ADD PRIMARY KEY (clm_id);

-- Build the line-level table (unpivot HCPCS columns)
DROP TABLE IF EXISTS rc_demo.fact_claim_line;

CREATE TABLE rc_demo.fact_claim_line AS
WITH ip AS (
  SELECT
    'IP' AS claim_type,
    clm_id,
    desynpuf_id,
    prvdr_num,
    clm_from_date,
    clm_thru_date,
    admtnng_icd9_dgns_cd,
    icd9_dgns_cd_1, icd9_dgns_cd_2, icd9_dgns_cd_3, icd9_dgns_cd_4, icd9_dgns_cd_5,
    clm_pmt_amt,
    x.line_num,
    x.hcpcs_cd
  FROM rc_demo.fact_inpatient_claim c
  CROSS JOIN LATERAL unnest(ARRAY[
    c.hcpcs_cd_1,  c.hcpcs_cd_2,  c.hcpcs_cd_3,  c.hcpcs_cd_4,  c.hcpcs_cd_5,
    c.hcpcs_cd_6,  c.hcpcs_cd_7,  c.hcpcs_cd_8,  c.hcpcs_cd_9,  c.hcpcs_cd_10,
    c.hcpcs_cd_11, c.hcpcs_cd_12, c.hcpcs_cd_13, c.hcpcs_cd_14, c.hcpcs_cd_15,
    c.hcpcs_cd_16, c.hcpcs_cd_17, c.hcpcs_cd_18, c.hcpcs_cd_19, c.hcpcs_cd_20,
    c.hcpcs_cd_21, c.hcpcs_cd_22, c.hcpcs_cd_23, c.hcpcs_cd_24, c.hcpcs_cd_25,
    c.hcpcs_cd_26, c.hcpcs_cd_27, c.hcpcs_cd_28, c.hcpcs_cd_29, c.hcpcs_cd_30,
    c.hcpcs_cd_31, c.hcpcs_cd_32, c.hcpcs_cd_33, c.hcpcs_cd_34, c.hcpcs_cd_35,
    c.hcpcs_cd_36, c.hcpcs_cd_37, c.hcpcs_cd_38, c.hcpcs_cd_39, c.hcpcs_cd_40,
    c.hcpcs_cd_41, c.hcpcs_cd_42, c.hcpcs_cd_43, c.hcpcs_cd_44, c.hcpcs_cd_45
  ]) WITH ORDINALITY AS x(hcpcs_cd, line_num)
  WHERE x.hcpcs_cd IS NOT NULL AND btrim(x.hcpcs_cd) <> ''
),
op AS (
  SELECT
    'OP' AS claim_type,
    clm_id,
    desynpuf_id,
    prvdr_num,
    clm_from_date,
    clm_thru_date,
    admtnng_icd9_dgns_cd,
    icd9_dgns_cd_1, icd9_dgns_cd_2, icd9_dgns_cd_3, icd9_dgns_cd_4, icd9_dgns_cd_5,
    clm_pmt_amt,
    x.line_num,
    x.hcpcs_cd
  FROM rc_demo.fact_outpatient_claim c
  CROSS JOIN LATERAL unnest(ARRAY[
    c.hcpcs_cd_1,  c.hcpcs_cd_2,  c.hcpcs_cd_3,  c.hcpcs_cd_4,  c.hcpcs_cd_5,
    c.hcpcs_cd_6,  c.hcpcs_cd_7,  c.hcpcs_cd_8,  c.hcpcs_cd_9,  c.hcpcs_cd_10,
    c.hcpcs_cd_11, c.hcpcs_cd_12, c.hcpcs_cd_13, c.hcpcs_cd_14, c.hcpcs_cd_15,
    c.hcpcs_cd_16, c.hcpcs_cd_17, c.hcpcs_cd_18, c.hcpcs_cd_19, c.hcpcs_cd_20,
    c.hcpcs_cd_21, c.hcpcs_cd_22, c.hcpcs_cd_23, c.hcpcs_cd_24, c.hcpcs_cd_25,
    c.hcpcs_cd_26, c.hcpcs_cd_27, c.hcpcs_cd_28, c.hcpcs_cd_29, c.hcpcs_cd_30,
    c.hcpcs_cd_31, c.hcpcs_cd_32, c.hcpcs_cd_33, c.hcpcs_cd_34, c.hcpcs_cd_35,
    c.hcpcs_cd_36, c.hcpcs_cd_37, c.hcpcs_cd_38, c.hcpcs_cd_39, c.hcpcs_cd_40,
    c.hcpcs_cd_41, c.hcpcs_cd_42, c.hcpcs_cd_43, c.hcpcs_cd_44, c.hcpcs_cd_45
  ]) WITH ORDINALITY AS x(hcpcs_cd, line_num)
  WHERE x.hcpcs_cd IS NOT NULL AND btrim(x.hcpcs_cd) <> ''
)
SELECT * FROM ip
UNION ALL
SELECT * FROM op;

ALTER TABLE rc_demo.fact_claim_line
ADD PRIMARY KEY (claim_type, clm_id, line_num);

CREATE INDEX IF NOT EXISTS idx_lines_hcpcs   ON rc_demo.fact_claim_line(hcpcs_cd);
CREATE INDEX IF NOT EXISTS idx_lines_prvdr   ON rc_demo.fact_claim_line(prvdr_num);
CREATE INDEX IF NOT EXISTS idx_lines_thru_dt ON rc_demo.fact_claim_line(clm_thru_date);

-- Create “denial mapping” + “denial events” tables
DROP TABLE IF EXISTS rc_demo.dim_denial_code_map;

CREATE TABLE rc_demo.dim_denial_code_map (
  denial_code       TEXT PRIMARY KEY,
  denial_category   TEXT NOT NULL,
  fix_owner         TEXT NOT NULL,
  recommended_action TEXT NOT NULL
);

INSERT INTO rc_demo.dim_denial_code_map VALUES
('EL01','ELIGIBILITY','Front Desk / Eligibility','Verify coverage, subscriber info, and active dates before submission'),
('AU01','AUTHORIZATION','Auth Team','Check auth requirement for payer + HCPCS; obtain and attach auth'),
('CD01','CODING_ERROR','Coding','Validate ICD-HCPCS match, modifiers, documentation completeness'),
('TF01','TIMELY_FILING','Billing','Reduce lag from DOS to submit; ensure timely filing limits met');

-- Denial events table (empty for now)
DROP TABLE IF EXISTS rc_demo.fact_denial_event;

CREATE TABLE rc_demo.fact_denial_event (
  denial_event_id   BIGSERIAL PRIMARY KEY,
  claim_type        TEXT NOT NULL,
  clm_id            TEXT NOT NULL,
  desynpuf_id       TEXT NOT NULL,
  prvdr_num         TEXT,
  line_num          INTEGER NOT NULL,
  hcpcs_cd          TEXT NOT NULL,
  denial_date       DATE NOT NULL,
  denial_code       TEXT NOT NULL,
  denial_category   TEXT NOT NULL,
  denial_amount     NUMERIC(12,2) NOT NULL,
  denial_prob       NUMERIC(6,5) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_denials_thru ON rc_demo.fact_denial_event(denial_date);
CREATE INDEX IF NOT EXISTS idx_denials_code ON rc_demo.fact_denial_event(denial_code);

-- Generate synthetic denials (in Python) and insert into fact_denial_event
CREATE SCHEMA IF NOT EXISTS rc_demo;

CREATE TABLE IF NOT EXISTS rc_demo.dim_denial_code_map (
  denial_code        TEXT PRIMARY KEY,
  denial_category    TEXT NOT NULL,
  fix_owner          TEXT NOT NULL,
  recommended_action TEXT NOT NULL
);

INSERT INTO rc_demo.dim_denial_code_map (denial_code, denial_category, fix_owner, recommended_action)
VALUES
('EL01','ELIGIBILITY','Front Desk / Eligibility','Verify coverage, subscriber info, and active dates before submission'),
('AU01','AUTHORIZATION','Auth Team','Check auth requirement for payer + HCPCS; obtain and attach auth'),
('CD01','CODING_ERROR','Coding','Validate ICD-HCPCS match, modifiers, documentation completeness'),
('TF01','TIMELY_FILING','Billing','Reduce lag from DOS to submit; ensure timely filing limits met')
ON CONFLICT (denial_code) DO NOTHING;

CREATE TABLE IF NOT EXISTS rc_demo.fact_denial_event (
  denial_event_id BIGSERIAL PRIMARY KEY,
  claim_type      TEXT NOT NULL,
  clm_id          TEXT NOT NULL,
  desynpuf_id     TEXT NOT NULL,
  prvdr_num       TEXT,
  line_num        INTEGER NOT NULL,
  hcpcs_cd        TEXT NOT NULL,
  denial_date     DATE NOT NULL,
  denial_code     TEXT NOT NULL,
  denial_category TEXT NOT NULL,
  denial_amount   NUMERIC(12,2) NOT NULL,
  denial_prob     NUMERIC(6,5) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_denials_claimline
  ON rc_demo.fact_denial_event (claim_type, clm_id, line_num);