import os
import pandas as pd
import streamlit as st # type: ignore
from sqlalchemy import create_engine, text

st.set_page_config(page_title="Claims Denial Root Cause Analyzer", layout="wide")

# ----------------------------
# Config
# ----------------------------
DATABASE_URL = "postgresql+psycopg2://postgres:****@localhost:5432/claims"

if not DATABASE_URL:
    st.error("Set DATABASE_URL env var: postgresql+psycopg2://postgres:****@localhost:5432/claims")
    st.stop()

engine = create_engine(DATABASE_URL, pool_pre_ping=True)

@st.cache_data(ttl=300)
def run_query(sql: str, params: dict | None = None) -> pd.DataFrame:
    with engine.connect() as conn:
        return pd.read_sql(text(sql), conn, params=params or {})

# ----------------------------
# Sidebar filters
# ----------------------------
st.sidebar.title("Filters")

claim_types = run_query("SELECT DISTINCT claim_type FROM rc_demo.fact_claim_line ORDER BY 1")["claim_type"].tolist()
sel_claim_type = st.sidebar.multiselect("Claim Type", options=claim_types, default=claim_types)

categories = run_query("""
    SELECT DISTINCT denial_category
    FROM rc_demo.fact_denial_event
    ORDER BY 1
""")["denial_category"].tolist()
sel_category = st.sidebar.multiselect("Denial Category", options=categories, default=categories)

top_providers = run_query("""
    SELECT prvdr_num, SUM(denied_lines) AS denied_lines
    FROM rc_demo.mart_provider_category
    GROUP BY 1
    ORDER BY 2 DESC
    LIMIT 200
""")["prvdr_num"].astype(str).tolist()
sel_provider = st.sidebar.selectbox("Provider (Top 200 by denials)", options=["ALL"] + top_providers, index=0)

page = st.sidebar.radio(
    "View",
    ["Trends", "Category Impact ($)", "Provider Heatmap", "CPT/ICD Drivers", "High-Risk Worklist"]
)

# Helper for IN filters
def in_clause(values):
    return "(" + ",".join([f"'{v}'" for v in values]) + ")"

ct_filter = in_clause(sel_claim_type) if sel_claim_type else "('IP','OP')"
cat_filter = in_clause(sel_category) if sel_category else "('TIMELY_FILING','CODING_ERROR','AUTHORIZATION','ELIGIBILITY')"

# ----------------------------
# Header
# ----------------------------
st.title("Claims Denial Root Cause Analyzer (Demo)")

# ----------------------------
# Page: Trends
# ----------------------------
if page == "Trends":
    st.subheader("Denial Rate Trend Over Time")

    df = run_query(f"""
        SELECT
          month::date AS month,
          claim_type,
          denial_category,
          total_lines,
          denied_lines,
          denial_rate
        FROM rc_demo.mart_denial_trends_monthly
        WHERE claim_type IN {ct_filter}
          AND denial_category IN {cat_filter}
          AND denial_category <> 'NO_DENIAL'
        ORDER BY month;
    """)

    if df.empty:
        st.info("No data for selected filters.")
    else:
        c1, c2 = st.columns([2,1])
        with c1:
            st.line_chart(df.pivot_table(index="month", columns="denial_category", values="denial_rate", aggfunc="mean"))
        with c2:
            st.dataframe(
                df.groupby("denial_category", as_index=False)
                  .agg(denied_lines=("denied_lines","sum"), avg_denial_rate=("denial_rate","mean"))
                  .sort_values("denied_lines", ascending=False),
                use_container_width=True
            )

# ----------------------------
# Page: Category Impact
# ----------------------------
elif page == "Category Impact ($)":
    st.subheader("Top Denial Categories by $ and Volume")

    df = run_query(f"""
        SELECT denial_category, denied_lines, denied_amount, avg_denial_prob
        FROM rc_demo.mart_denial_category_impact
        WHERE denial_category IN {cat_filter}
        ORDER BY denied_amount DESC;
    """)

    c1, c2 = st.columns(2)
    with c1:
        st.bar_chart(df.set_index("denial_category")[["denied_amount"]])
    with c2:
        st.bar_chart(df.set_index("denial_category")[["denied_lines"]])

    st.dataframe(df, use_container_width=True)

# ----------------------------
# Page: Provider Heatmap
# ----------------------------
elif page == "Provider Heatmap":
    st.subheader("Provider x Denial Category (Heatmap)")

    df = run_query(f"""
        SELECT prvdr_num, denial_category, denied_lines, denied_amount
        FROM rc_demo.mart_provider_category
        WHERE denial_category IN {cat_filter}
        ORDER BY denied_lines DESC;
    """)

    # Keep it readable
    top_n = st.slider("Show top N providers (by denied lines)", min_value=10, max_value=200, value=50, step=10)
    prov_rank = (df.groupby("prvdr_num")["denied_lines"].sum().sort_values(ascending=False).head(top_n).index.tolist())
    df = df[df["prvdr_num"].isin(prov_rank)]

    pivot = df.pivot_table(index="prvdr_num", columns="denial_category", values="denied_lines", aggfunc="sum", fill_value=0)
    st.dataframe(pivot, use_container_width=True)

    # st.caption("Tip: In Power BI, you’ll make this a real heatmap/matrix with conditional formatting.")

# ----------------------------
# Page: CPT/ICD Drivers
# ----------------------------
elif page == "CPT/ICD Drivers":
    st.subheader("CPT/ICD Driver Table (what’s driving denials)")

    where_provider = "" if sel_provider == "ALL" else "AND prvdr_num = :prvdr_num"

    df = run_query(
        f"""
        SELECT
          claim_type,
          prvdr_num,
          hcpcs_cd,
          icd_primary,
          denial_category,
          denied_lines,
          avg_denial_prob,
          denied_amount
        FROM rc_demo.mart_hcpcs_icd_drivers
        WHERE claim_type IN {ct_filter}
          AND denial_category IN {cat_filter}
          {where_provider}
        ORDER BY denied_lines DESC
        LIMIT 500;
        """,
        params={"prvdr_num": sel_provider} if sel_provider != "ALL" else None
    )

    st.dataframe(df, use_container_width=True)

# ----------------------------
# Page: High-Risk Worklist
# ----------------------------
else:
    st.subheader("High-Risk Worklist (pre-submission intervention)")

    where_provider = "" if sel_provider == "ALL" else "WHERE prvdr_num = :prvdr_num"

    df = run_query(
        f"""
        SELECT
          claim_type, clm_id, line_num, prvdr_num, hcpcs_cd, icd_primary,
          clm_from_date, clm_thru_date,
          denial_prob, denial_category, denial_code,
          fix_owner, recommended_action
        FROM rc_demo.v_high_risk_worklist
        {where_provider}
        ORDER BY denial_prob DESC
        LIMIT 200;
        """,
        params={"prvdr_num": sel_provider} if sel_provider != "ALL" else None
    )

    st.dataframe(df, use_container_width=True)
