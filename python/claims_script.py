import os
import io
import numpy as np
import pandas as pd
from sqlalchemy import create_engine, text

# -----------------------
# CONFIG
# -----------------------
# Option A: use an env var
# export DATABASE_URL="postgresql+psycopg2://user:pass@localhost:5432/dbname"
DATABASE_URL = "postgresql+psycopg2://postgres:****@localhost:5432/claims"

# Option B: set directly (recommended to use env var instead)
# DATABASE_URL = "postgresql+psycopg2://postgres:postgres@localhost:5432/claims_demo"

ANALYSIS_YEAR = 2009
SEED = 7

# Controls overall denial rate (tune this)
BASE_INTERCEPT = -2.3  # more negative => fewer denials

# Only pull up to N rows if you want quicker iteration (set None for all)
ROW_LIMIT = None  # e.g., 500_000

np.random.seed(SEED)

# -----------------------
# Helpers
# -----------------------
def sigmoid(x):
    return 1 / (1 + np.exp(-x))

def build_denials(df: pd.DataFrame) -> pd.DataFrame:
    """
    Input df: one row per claim line with basic features.
    Output: denials dataframe ready to load into rc_demo.fact_denial_event.
    """

    # --- Feature engineering (simple + explainable) ---
    # Proxy for submission lag (not in SynPUF); service span helps create a "timely filing" driver
    df["service_span_days"] = (df["clm_thru_date"] - df["clm_from_date"]).dt.days.clip(lower=0).fillna(0)

    # Provider baseline risk: assigns each provider a fixed latent risk
    prov = df["prvdr_num"].fillna("UNKNOWN").astype(str)
    prov_unique = prov.unique()
    prov_risk_map = {p: r for p, r in zip(prov_unique, np.random.normal(0, 0.6, size=len(prov_unique)))}
    df["prov_risk"] = prov.map(prov_risk_map).fillna(0.0)

    # HCPCS latent risk: assigns each HCPCS a fixed latent risk
    hcpcs = df["hcpcs_cd"].fillna("UNKNOWN").astype(str)
    hcpcs_unique = hcpcs.unique()
    hcpcs_risk_map = {c: r for c, r in zip(hcpcs_unique, np.random.normal(0, 0.7, size=len(hcpcs_unique)))}
    df["hcpcs_risk"] = hcpcs.map(hcpcs_risk_map).fillna(0.0)

    # Coverage features (eligibility-ish)
    df["hi_cov_mos"] = pd.to_numeric(df["bene_hi_cvrage_tot_mons"], errors="coerce").fillna(12).clip(0, 12)
    df["hmo_cov_mos"] = pd.to_numeric(df["bene_hmo_cvrage_tot_mons"], errors="coerce").fillna(0).clip(0, 12)

    # Dollars proxy (you may have clm_pmt_amt; if null, default)
    df["clm_pmt_amt"] = pd.to_numeric(df["clm_pmt_amt"], errors="coerce").fillna(0.0)
    df["line_dollars_proxy"] = (df["clm_pmt_amt"] / 10.0).clip(lower=0.0)
    df.loc[df["line_dollars_proxy"] == 0, "line_dollars_proxy"] = 80.0

    # --- Driver component scores (used for category assignment) ---
    timely_score = (df["service_span_days"] - 7) / 7.0                      # >7 days => higher
    elig_score   = (12 - df["hi_cov_mos"]) / 6.0                            # fewer coverage months => higher
    auth_score   = (df["hmo_cov_mos"] > 0).astype(int) * 0.7                # proxy signal
    coding_score = df["hcpcs_risk"] + (df["line_num"] > 10).astype(int) * 0.3

    # --- Probability model (kept simple + interpretable) ---
    linear = (
        BASE_INTERCEPT
        + 0.6 * df["prov_risk"]
        + 0.7 * df["hcpcs_risk"]
        + 0.7 * timely_score
        + 0.6 * elig_score
        + 0.4 * auth_score
        + 0.5 * coding_score
    )

    df["denial_prob"] = sigmoid(linear).clip(0.01, 0.75)
    df["denied_flag"] = (np.random.rand(len(df)) < df["denial_prob"]).astype(int)

    # --- Category selection based on strongest driver ---
    categories = np.array(["TIMELY_FILING", "ELIGIBILITY", "AUTHORIZATION", "CODING_ERROR"])
    comp = np.vstack([timely_score.values, elig_score.values, auth_score.values, coding_score.values]).T
    comp = np.maximum(comp, 0)

    comp_sum = comp.sum(axis=1)

    # Build probabilities safely (avoid 0/0 warnings)
    probs = np.full(comp.shape, 1.0 / len(categories), dtype=float)  # default uniform
    mask = comp_sum > 0
    probs[mask] = comp[mask] / comp_sum[mask, None]

    # Ensure probs are valid (no NaN/inf) and rows sum to 1
    probs = np.nan_to_num(probs, nan=1.0 / len(categories), posinf=0.0, neginf=0.0)
    row_sums = probs.sum(axis=1, keepdims=True)
    probs = probs / row_sums

    cat_idx = np.array(
        [np.random.choice(len(categories), p=probs[i]) for i in range(len(df))],
        dtype=np.int64,
    )

    df["denial_category"] = categories[cat_idx]

    code_map = {
        "TIMELY_FILING": "TF01",
        "ELIGIBILITY": "EL01",
        "AUTHORIZATION": "AU01",
        "CODING_ERROR": "CD01",
    }
    df["denial_code"] = df["denial_category"].map(code_map)

    # Only denied rows become denial events
    denied = df[df["denied_flag"] == 1].copy()

    # Denial amount: fraction of proxy dollars
    denied["denial_amount"] = (denied["line_dollars_proxy"] * np.random.uniform(0.3, 1.1, size=len(denied))).round(2)

    # Denial date: thru date + 7..30 days
    denied["denial_date"] = denied["clm_thru_date"] + pd.to_timedelta(np.random.randint(7, 31, size=len(denied)), unit="D")
    denied["denial_date"] = denied["denial_date"].dt.date

    # Shape into fact_denial_event schema
    out = denied[[
        "claim_type", "clm_id", "desynpuf_id", "prvdr_num", "line_num", "hcpcs_cd",
        "denial_date", "denial_code", "denial_category", "denial_amount", "denial_prob"
    ]].copy()

    # Keep types clean for COPY
    out["line_num"] = out["line_num"].astype(int)
    out["denial_prob"] = out["denial_prob"].astype(float)

    return out

def copy_df_to_postgres(df: pd.DataFrame, engine, table_fullname: str, columns: list[str]):
    """
    Bulk load a dataframe into Postgres using COPY FROM STDIN.
    """
    # Create CSV in memory
    buf = io.StringIO()
    df.to_csv(buf, index=False, header=True)
    buf.seek(0)

    raw_conn = engine.raw_connection()
    try:
        with raw_conn.cursor() as cur:
            cur.copy_expert(
                f"COPY {table_fullname} ({', '.join(columns)}) FROM STDIN WITH (FORMAT CSV, HEADER TRUE)",
                buf
            )
        raw_conn.commit()
    finally:
        raw_conn.close()

# -----------------------
# MAIN
# -----------------------
if not DATABASE_URL:
    raise ValueError("Set DATABASE_URL env var, e.g. postgresql+psycopg2://postgres:****@host:5432/dbname")

engine = create_engine(DATABASE_URL)

# Pull modeling base from DB
query = """
SELECT
  l.claim_type,
  l.clm_id,
  l.desynpuf_id,
  l.prvdr_num,
  l.line_num,
  l.hcpcs_cd,
  l.clm_from_date,
  l.clm_thru_date,
  l.clm_pmt_amt,
  b.bene_hi_cvrage_tot_mons,
  b.bene_hmo_cvrage_tot_mons
FROM rc_demo.fact_claim_line l
LEFT JOIN rc_demo.dim_beneficiary_2009 b
  ON b.desynpuf_id = l.desynpuf_id
WHERE EXTRACT(YEAR FROM l.clm_thru_date) = %(yr)s
"""

if ROW_LIMIT:
    query += f"\nLIMIT {int(ROW_LIMIT)}"

with engine.connect() as conn:
    base = pd.read_sql_query(query, conn, params={"yr": ANALYSIS_YEAR})


base["clm_from_date"] = pd.to_datetime(base["clm_from_date"], errors="coerce")
base["clm_thru_date"] = pd.to_datetime(base["clm_thru_date"], errors="coerce")


# Generate denials
denials = build_denials(base)

# Optional: wipe existing synthetic denials for repeatable runs
with engine.connect() as conn:
    conn.execute(text("TRUNCATE TABLE rc_demo.fact_denial_event RESTART IDENTITY;"))
    conn.commit()

# Insert
cols = [
    "claim_type", "clm_id", "desynpuf_id", "prvdr_num", "line_num", "hcpcs_cd",
    "denial_date", "denial_code", "denial_category", "denial_amount", "denial_prob"
]
copy_df_to_postgres(denials, engine, "rc_demo.fact_denial_event", cols)

print(f"Loaded denial events: {len(denials):,}")
print(f"Line denial rate: {len(denials) / len(base):.2%} (of {len(base):,} lines)")
print("Top denial categories:")
print(denials["denial_category"].value_counts().head(10))
