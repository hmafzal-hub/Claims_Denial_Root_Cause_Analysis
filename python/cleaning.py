# Generated from: cleaning.ipynb
# Converted at: 2026-01-18T13:53:24.793Z
# Next step (optional): refactor into modules & generate tests with RunCell
# Quick start: pip install runcell

import polars as pl

bsfs = pl.read_csv('Beneficiary_Summary_File_Sample_1.csv', has_header=True)

bsfs

bsfs.schema

bsfs = bsfs.with_columns(
    pl.col("BENE_DEATH_DT")
      .cast(pl.Utf8)
      .str.strptime(pl.Date, format="%Y%m%d", strict=False)
      .alias("BENE_DEATH_DT")
)

bsfs

bsfs.filter(pl.col("BENE_DEATH_DT").is_not_null())

bsfs.schema

bsfs = bsfs.with_columns(
    pl.col("SP_STATE_CODE")
      .cast(pl.Utf8)
      .str.to_integer(strict=False)
      .alias("SP_STATE_CODE")
)


bsfs = bsfs.with_columns(
    pl.col("BENE_COUNTY_CD")
      .cast(pl.Utf8)
      .str.to_integer(strict=False)
      .alias("BENE_COUNTY_CD")
)

bsfs = bsfs.with_columns(
    pl.col("PLAN_CVRG_MOS_NUM")
      .cast(pl.Utf8)
      .str.to_integer(strict=False)
      .alias("PLAN_CVRG_MOS_NUM")
)

bsfs = bsfs.with_columns(
    pl.when(pl.col("BENE_ESRD_IND") == "Y")
      .then(1)
      .when(pl.col("BENE_ESRD_IND") == "N")
      .then(0)
      .otherwise(None)
      .alias("BENE_ESRD_IND")
)

bsfs.filter(
    pl.col('BENE_ESRD_IND').is_not_null() & (pl.col('BENE_ESRD_IND') != 1) & (pl.col('BENE_ESRD_IND') != 0) 
)

bsfs.filter(
    pl.col("BENE_ESRD_IND").is_not_null() &
    (~pl.col("BENE_ESRD_IND").is_in([0, 1]))
)

bsfs.head()

bsfs.write_csv('beneficiary_summary.csv')

import pandas as pd

incs = pd.read_csv('Inpatient_Claims_Sample_1.csv')

incs.head()

incs.columns

incs['CLM_ID']

incs.info()

incs['AT_PHYSN_NPI'].dtype

mask = pd.to_numeric(incs["AT_PHYSN_NPI"], errors="coerce").isna() & incs["AT_PHYSN_NPI"].notna()
bad_values = incs.loc[mask, "AT_PHYSN_NPI"]

incs["AT_PHYSN_NPI"]

incs["AT_PHYSN_NPI"] = pd.to_numeric(incs["AT_PHYSN_NPI"], errors="coerce").astype("Int64")

incs["AT_PHYSN_NPI"]

incs["AT_PHYSN_NPI"].isna().sum()

incs["AT_PHYSN_NPI"].isnull().sum()

incs["AT_PHYSN_NPI"].dtype

(incs["AT_PHYSN_NPI"] % 1).dropna().sum()

incs["AT_PHYSN_NPI"] = (
    pd.to_numeric(incs["AT_PHYSN_NPI"], errors="coerce")
      .round(0)
      .astype("Int64")
)

incs['ADMTNG_ICD9_DGNS_CD'] = incs['ADMTNG_ICD9_DGNS_CD'].astype('str')

incs["CLM_DRG_CD"] = (
    pd.to_numeric(incs["CLM_DRG_CD"], errors="coerce")
      .astype("Int64")
)

cols = [f"ICD9_DGNS_CD_{i}" for i in range(1, 10)]

incs[cols] = incs[cols].astype("string")

cols = [f"ICD9_PRCDR_CD_{i}" for i in range(1,6)]
incs[cols] = incs[cols].astype('string')

incs.columns

hcpcs_cols = [f"HCPCS_CD_{i}" for i in range(1, 46)]

has_hcpcs = incs[hcpcs_cols].notna().any(axis=1)

has_hcpcs = (
    incs[hcpcs_cols]
    .replace("", pd.NA)
    .notna()
    .any(axis=1)
)

has_hcpcs.value_counts()

incs["CLM_FROM_DT"] = incs["CLM_FROM_DT"].astype('Int64')

incs["CLM_FROM_DT"]

incs["CLM_THRU_DT"] = incs["CLM_THRU_DT"].astype('Int64')

incs["CLM_THRU_DT"]

incs["CLM_FROM_DT"] = pd.to_datetime(incs["CLM_FROM_DT"].astype("string"), format="%Y%m%d", errors="coerce")
incs["CLM_THRU_DT"] = pd.to_datetime(incs["CLM_THRU_DT"].astype("string"), format="%Y%m%d", errors="coerce")

incs["CLM_FROM_DT"]

incs["CLM_THRU_DT"]

incs["CLM_FROM_DT"] = incs["CLM_FROM_DT"].dt.date
incs["CLM_THRU_DT"] = incs["CLM_THRU_DT"].dt.date

incs.to_csv('inpatient_claims.csv', index=False)

path = r"./inpatient_claims.csv"
df0 = pd.read_csv(path, nrows=5)
print("CSV column count:", df0.shape[1])
print(df0.columns.tolist())

import csv

with open(r"./inpatient_claims.csv", newline="", encoding="utf-8") as f:
    r = csv.reader(f)
    header = next(r)
    row2 = next(r)
    print(len(header), len(row2))


outcs = pd.read_csv('Outpatient_Claims_Sample_1.csv')

outcs.columns

outcs.head()

outcs['CLM_FROM_DT'] = outcs['CLM_FROM_DT'].astype('Int64') 

outcs['CLM_THRU_DT'] = outcs['CLM_THRU_DT'].astype('Int64') 

# pd.to_datetime(incs["CLM_FROM_DT"].astype("string"), format="%Y%m%d", errors="coerce")
outcs['CLM_FROM_DT'] = pd.to_datetime(outcs['CLM_FROM_DT'].astype('string'), format="%Y%m%d", errors='coerce')
outcs['CLM_THRU_DT'] = pd.to_datetime(outcs['CLM_THRU_DT'].astype('string'), format="%Y%m%d", errors='coerce')

outcs['CLM_FROM_DT']

outcs['CLM_FROM_DT'].isna().sum()

outcs["CLM_FROM_DT"] = pd.to_datetime(outcs["CLM_FROM_DT"], errors="coerce").dt.normalize()

outcs["CLM_FROM_DT"] = pd.to_datetime(outcs["CLM_FROM_DT"], errors="coerce").dt.date

outcs["CLM_FROM_DT"]

outcs["CLM_THRU_DT"] = pd.to_datetime(outcs["CLM_THRU_DT"], errors="coerce").dt.normalize()

outcs["CLM_THRU_DT"] = pd.to_datetime(outcs["CLM_THRU_DT"], errors="coerce").dt.date

outcs["CLM_THRU_DT"]

npi_cols = ["AT_PHYSN_NPI", "OP_PHYSN_NPI", "OT_PHYSN_NPI"]

outcs[npi_cols] = outcs[npi_cols].apply(
    lambda s: pd.to_numeric(s, errors="coerce").astype("Int64").astype("string").str.zfill(10)
)

outcs['AT_PHYSN_NPI']

outcs['OT_PHYSN_NPI']

cols = [f"ICD9_DGNS_CD_{i}" for i in range(1,11)]

outcs[cols] = outcs[cols].astype('string')

proc_cols = [f"ICD9_PRCDR_CD_{i}" for i in range(1,7)]

outcs[proc_cols] = outcs[proc_cols].astype('string')

outcs['ICD9_PRCDR_CD_1']

outcs['ADMTNG_ICD9_DGNS_CD'] = outcs['ADMTNG_ICD9_DGNS_CD'].astype('string')

outcs['ADMTNG_ICD9_DGNS_CD']

# HCPCS_CD_1
hcpc_cols = [f"HCPCS_CD_{i}" for i in range(1,46)]

outcs[hcpc_cols] = outcs[hcpc_cols].astype('string')

outcs.head()

outcs.loc[19, "OT_PHYSN_NPI"]

outcs["OT_PHYSN_NPI"].iloc[19]

outcs.to_csv('outpatient_claims.csv', index=False)

import csv

with open(r"./outpatient_claims.csv", newline="", encoding="utf-8") as f:
    r = csv.reader(f)
    header = next(r)
    row2 = next(r)
    print(len(header), len(row2))

outcs.columns

outcs.info()

import pandas as pd
df0 = pd.read_csv(r"./outpatient_claims.csv", nrows=5)
df0.shape[1], df0.columns.tolist()


import csv

path = r"./outpatient_claims.csv"

with open(path, newline="", encoding="utf-8") as f:
    r = csv.reader(f)
    header = next(r)
    expected = len(header)

    for i, row in enumerate(r, start=2):  # start=2 because line 1 is header
        if len(row) != expected:
            print("Bad line:", i, "fields:", len(row), "expected:", expected)
            print(row[:20])  # preview first 20 fields
            break


outcs.columns