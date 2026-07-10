# M&S Article Master Analytics Dashboard — SAP IDoc WBBDLD06 data
# Co-authored with CoCo
import os
import streamlit as st

st.set_page_config(page_title="M&S Article Analytics", page_icon="📊", layout="wide")

conn = st.connection("snowflake", ttl=os.getenv("SNOWFLAKE_CONNECTION_TTL"))

# --- Custom CSS for navy blue / sky blue theme ---
st.markdown("""
<style>
    .main-header {
        background: linear-gradient(135deg, #0A2463 0%, #1B4B8A 100%);
        padding: 1.5rem 2rem;
        border-radius: 10px;
        margin-bottom: 1.5rem;
    }
    .main-header h1 {
        color: #FFFFFF !important;
        margin: 0;
        font-size: 1.8rem;
    }
    .main-header p {
        color: #87CEEB !important;
        margin: 0.3rem 0 0 0;
        font-size: 0.95rem;
    }
    .kpi-card {
        background: linear-gradient(135deg, #0A2463 0%, #1B4B8A 100%);
        padding: 1.2rem;
        border-radius: 10px;
        text-align: center;
    }
    .kpi-card h3 {
        color: #87CEEB !important;
        font-size: 0.8rem;
        margin: 0;
        text-transform: uppercase;
        letter-spacing: 1px;
    }
    .kpi-card h1 {
        color: #FFFFFF !important;
        font-size: 2rem;
        margin: 0.3rem 0;
    }
    .section-header {
        color: #0A2463;
        border-bottom: 3px solid #87CEEB;
        padding-bottom: 0.5rem;
        margin-top: 1.5rem;
    }
    div[data-testid="stMetric"] {
        background-color: #F0F8FF;
        border: 1px solid #87CEEB;
        border-radius: 8px;
        padding: 10px;
    }
</style>
""", unsafe_allow_html=True)


@st.cache_data(ttl=300)
def load_summary():
    return conn.query("""
        SELECT COUNT(*) AS total_articles,
               COUNT(DISTINCT material_group) AS material_groups,
               COUNT(DISTINCT season) AS seasons
        FROM SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_MASTER
    """)


@st.cache_data(ttl=300)
def load_pricing_summary():
    return conn.query("""
        SELECT COUNT(*) AS total_prices,
               ROUND(AVG(price_value), 0) AS avg_price,
               ROUND(MIN(price_value), 0) AS min_price,
               ROUND(MAX(price_value), 0) AS max_price,
               COUNT(DISTINCT condition_type) AS condition_types
        FROM SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_PRICING
        WHERE is_currently_active = TRUE
    """)


@st.cache_data(ttl=300)
def load_price_variance():
    return conn.query("""
        SELECT * FROM SAP_IDOC_DB.STAGING_MART.MART_PRICE_VARIANCE
        ORDER BY SEASON_YEAR DESC, ARTICLE_COUNT DESC
    """)


@st.cache_data(ttl=300)
def load_attribute_completeness():
    return conn.query("""
        SELECT * FROM SAP_IDOC_DB.STAGING_MART.MART_ATTRIBUTE_COMPLETENESS
        ORDER BY SEASON_YEAR DESC, ARTICLE_COUNT DESC
    """)


@st.cache_data(ttl=300)
def load_assortment():
    return conn.query("""
        SELECT * FROM SAP_IDOC_DB.STAGING_MART.MART_ASSORTMENT_BREADTH
        ORDER BY SEASON_YEAR DESC, DISTINCT_SKUS DESC
    """)


@st.cache_data(ttl=300)
def load_ean_coverage():
    return conn.query("""
        SELECT * FROM SAP_IDOC_DB.STAGING_MART.MART_EAN_COVERAGE
        ORDER BY SEASON_YEAR DESC, ARTICLES_MISSING_EAN DESC
    """)


@st.cache_data(ttl=300)
def load_season_distribution():
    return conn.query("""
        SELECT SEASON, SEASON_YEAR, COUNT(*) AS ARTICLE_COUNT
        FROM SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_MASTER
        GROUP BY 1, 2 ORDER BY 2 DESC, 3 DESC
    """)


@st.cache_data(ttl=300)
def load_top_material_groups():
    return conn.query("""
        SELECT MATERIAL_GROUP, COUNT(*) AS ARTICLES,
               ROUND(AVG(p.PRICE_VALUE), 0) AS AVG_PRICE
        FROM SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_MASTER m
        LEFT JOIN SAP_IDOC_DB.STAGING_MART.MART_ARTICLE_PRICING p
            ON m.MATERIAL_NUMBER = p.MATERIAL_NUMBER
            AND m.LOCATION_NUMBER = p.LOCATION_NUMBER
            AND p.CONDITION_TYPE = 'VKP0'
        GROUP BY 1 ORDER BY 2 DESC LIMIT 10
    """)


# --- Header ---
st.markdown("""
<div class="main-header">
    <h1>M&S Article Master Analytics</h1>
    <p>SAP IDoc WBBDLD06 — Real-time Article, Pricing & Attribute Intelligence</p>
</div>
""", unsafe_allow_html=True)

# --- Sidebar ---
with st.sidebar:
    st.markdown("### 🔍 Filters")
    summary = load_summary()
    seasons_df = load_season_distribution()
    all_seasons = seasons_df["SEASON_YEAR"].unique().tolist()
    selected_seasons = st.multiselect("Season Year", all_seasons, default=all_seasons)

    st.divider()
    st.markdown("### 📋 Navigation")
    page = st.radio("Section", [
        "Overview",
        "Price Variance",
        "Attribute Completeness",
        "Assortment Breadth",
        "EAN Coverage"
    ], label_visibility="collapsed")

    st.divider()
    if st.button("🔄 Refresh Data"):
        load_summary.clear()
        load_pricing_summary.clear()
        load_price_variance.clear()
        load_attribute_completeness.clear()
        load_assortment.clear()
        load_ean_coverage.clear()
        load_season_distribution.clear()
        load_top_material_groups.clear()
        st.rerun()

# --- Overview Page ---
if page == "Overview":
    s = load_summary()
    p = load_pricing_summary()

    col1, col2, col3, col4, col5 = st.columns(5)
    with col1:
        st.markdown(f"""<div class="kpi-card"><h3>Total SKUs</h3><h1>{s["TOTAL_ARTICLES"].iloc[0]:,}</h1></div>""", unsafe_allow_html=True)
    with col2:
        st.markdown(f"""<div class="kpi-card"><h3>Material Groups</h3><h1>{s["MATERIAL_GROUPS"].iloc[0]}</h1></div>""", unsafe_allow_html=True)
    with col3:
        st.markdown(f"""<div class="kpi-card"><h3>Avg Price (₹)</h3><h1>{p["AVG_PRICE"].iloc[0]:,.0f}</h1></div>""", unsafe_allow_html=True)
    with col4:
        st.markdown(f"""<div class="kpi-card"><h3>Price Conditions</h3><h1>{p["TOTAL_PRICES"].iloc[0]:,}</h1></div>""", unsafe_allow_html=True)
    with col5:
        st.markdown(f"""<div class="kpi-card"><h3>Seasons</h3><h1>{s["SEASONS"].iloc[0]}</h1></div>""", unsafe_allow_html=True)

    st.markdown("")

    col_left, col_right = st.columns(2)

    with col_left:
        with st.container(border=True):
            st.markdown("#### 📅 Season Distribution")
            season_data = load_season_distribution()
            season_data["LABEL"] = season_data["SEASON"] + " " + season_data["SEASON_YEAR"].astype(str)
            st.bar_chart(season_data.set_index("LABEL")["ARTICLE_COUNT"], color="#0A2463")

    with col_right:
        with st.container(border=True):
            st.markdown("#### 🏷️ Top Material Groups")
            top_mg = load_top_material_groups()
            st.bar_chart(top_mg.set_index("MATERIAL_GROUP")["ARTICLES"], color="#1B4B8A")

    with st.container(border=True):
        st.markdown("#### 💰 Price Range Overview")
        col_p1, col_p2, col_p3 = st.columns(3)
        with col_p1:
            st.metric("Min Price", f"₹{p['MIN_PRICE'].iloc[0]:,.0f}")
        with col_p2:
            st.metric("Average Price", f"₹{p['AVG_PRICE'].iloc[0]:,.0f}")
        with col_p3:
            st.metric("Max Price", f"₹{p['MAX_PRICE'].iloc[0]:,.0f}")

# --- Price Variance Page ---
elif page == "Price Variance":
    st.markdown('<h3 class="section-header">Price Variance: VKP0 vs ZMR1 Markdown Analysis</h3>', unsafe_allow_html=True)

    pv = load_price_variance()
    pv_filtered = pv[pv["SEASON_YEAR"].astype(str).isin([str(s) for s in selected_seasons])]

    col1, col2, col3 = st.columns(3)
    with col1:
        total_articles = pv_filtered["ARTICLE_COUNT"].sum()
        st.metric("Articles Analyzed", f"{total_articles:,}")
    with col2:
        discounted = pv_filtered[pv_filtered["AVG_MARKDOWN_PCT"] > 0]
        st.metric("Groups with Discounts", f"{len(discounted)}")
    with col3:
        if len(discounted) > 0:
            max_md = discounted["MAX_MARKDOWN_PCT"].max()
            st.metric("Max Markdown %", f"{max_md:.1f}%")
        else:
            st.metric("Max Markdown %", "0%")

    with st.container(border=True):
        st.markdown("#### Markdown % by Material Group & Season")
        st.dataframe(
            pv_filtered[["MATERIAL_GROUP", "SEASON", "SEASON_YEAR", "ARTICLE_COUNT",
                         "AVG_SELLING_PRICE", "AVG_MRP", "AVG_MARKDOWN_PCT", "PCT_ARTICLES_DISCOUNTED"]],
            hide_index=True,
            use_container_width=True,
            column_config={
                "AVG_MARKDOWN_PCT": st.column_config.ProgressColumn("Avg Markdown %", min_value=0, max_value=100, format="%.1f%%"),
                "PCT_ARTICLES_DISCOUNTED": st.column_config.ProgressColumn("% Discounted", min_value=0, max_value=100, format="%.1f%%"),
            }
        )

# --- Attribute Completeness Page ---
elif page == "Attribute Completeness":
    st.markdown('<h3 class="section-header">E-Commerce Attribute Completeness</h3>', unsafe_allow_html=True)

    ac = load_attribute_completeness()
    ac_filtered = ac[ac["SEASON_YEAR"].astype(str).isin([str(s) for s in selected_seasons])]

    col1, col2, col3 = st.columns(3)
    with col1:
        avg_completeness = ac_filtered["OVERALL_COMPLETENESS_PCT"].mean() if len(ac_filtered) > 0 else 0
        st.metric("Avg Completeness", f"{avg_completeness:.1f}%")
    with col2:
        zero_groups = len(ac_filtered[ac_filtered["OVERALL_COMPLETENESS_PCT"] == 0])
        st.metric("Groups at 0%", f"{zero_groups}", delta=f"-{zero_groups} need attention" if zero_groups > 0 else None, delta_color="inverse")
    with col3:
        full_groups = len(ac_filtered[ac_filtered["OVERALL_COMPLETENESS_PCT"] >= 70])
        st.metric("Groups ≥ 70%", f"{full_groups}")

    with st.container(border=True):
        st.markdown("#### Completeness Heatmap by Material Group")
        display_cols = ["MATERIAL_GROUP", "SEASON", "ARTICLE_COUNT", "PCT_MATERIAL",
                        "PCT_FASTENING", "PCT_PATTERN_TYPE", "PCT_FIT",
                        "PCT_PRODUCT_SHAPE", "PCT_SLEEVE_LENGTH", "PCT_WEBSITE_FINALISED",
                        "OVERALL_COMPLETENESS_PCT"]
        st.dataframe(
            ac_filtered[display_cols],
            hide_index=True,
            use_container_width=True,
            column_config={
                "OVERALL_COMPLETENESS_PCT": st.column_config.ProgressColumn("Overall %", min_value=0, max_value=100, format="%.1f%%"),
                "PCT_MATERIAL": st.column_config.ProgressColumn("Material", min_value=0, max_value=100, format="%.0f%%"),
                "PCT_FASTENING": st.column_config.ProgressColumn("Fastening", min_value=0, max_value=100, format="%.0f%%"),
                "PCT_PATTERN_TYPE": st.column_config.ProgressColumn("Pattern", min_value=0, max_value=100, format="%.0f%%"),
                "PCT_FIT": st.column_config.ProgressColumn("Fit", min_value=0, max_value=100, format="%.0f%%"),
                "PCT_PRODUCT_SHAPE": st.column_config.ProgressColumn("Shape", min_value=0, max_value=100, format="%.0f%%"),
                "PCT_SLEEVE_LENGTH": st.column_config.ProgressColumn("Sleeve", min_value=0, max_value=100, format="%.0f%%"),
                "PCT_WEBSITE_FINALISED": st.column_config.ProgressColumn("Website", min_value=0, max_value=100, format="%.0f%%"),
            }
        )

    with st.container(border=True):
        st.markdown("#### 🚨 Groups Requiring Immediate Attention (0% Completeness)")
        zero_df = ac_filtered[ac_filtered["OVERALL_COMPLETENESS_PCT"] == 0][["MATERIAL_GROUP", "SEASON", "SEASON_YEAR", "ARTICLE_COUNT"]]
        if len(zero_df) > 0:
            st.dataframe(zero_df, hide_index=True, use_container_width=True)
        else:
            st.success("All material groups have at least some e-commerce attributes populated.")

# --- Assortment Breadth Page ---
elif page == "Assortment Breadth":
    st.markdown('<h3 class="section-header">Assortment Breadth & Range Diversity</h3>', unsafe_allow_html=True)

    ab = load_assortment()
    ab_filtered = ab[ab["SEASON_YEAR"].astype(str).isin([str(s) for s in selected_seasons])]

    col1, col2, col3, col4 = st.columns(4)
    with col1:
        total_skus = ab_filtered["DISTINCT_SKUS"].sum()
        st.metric("Total SKUs", f"{total_skus:,}")
    with col2:
        total_colours = ab_filtered["DISTINCT_COLOURS"].sum()
        st.metric("Total Colours", f"{total_colours}")
    with col3:
        avg_sizes = ab_filtered["SIZES_PER_SKU"].mean() if len(ab_filtered) > 0 else 0
        st.metric("Avg Sizes/SKU", f"{avg_sizes:.2f}")
    with col4:
        new_pct = (ab_filtered["NEW_SEASON_SKUS"].sum() / max(ab_filtered["DISTINCT_SKUS"].sum(), 1)) * 100
        st.metric("% New Season", f"{new_pct:.0f}%")

    col_left, col_right = st.columns(2)
    with col_left:
        with st.container(border=True):
            st.markdown("#### SKU Count by Material Group")
            chart_data = ab_filtered[["MATERIAL_GROUP", "DISTINCT_SKUS"]].sort_values("DISTINCT_SKUS", ascending=False).head(15)
            st.bar_chart(chart_data.set_index("MATERIAL_GROUP")["DISTINCT_SKUS"], color="#0A2463")

    with col_right:
        with st.container(border=True):
            st.markdown("#### Colour Diversity by Group")
            chart_data2 = ab_filtered[["MATERIAL_GROUP", "DISTINCT_COLOURS"]].sort_values("DISTINCT_COLOURS", ascending=False).head(15)
            st.bar_chart(chart_data2.set_index("MATERIAL_GROUP")["DISTINCT_COLOURS"], color="#87CEEB")

    with st.container(border=True):
        st.markdown("#### Full Assortment Detail")
        st.dataframe(
            ab_filtered[["MATERIAL_GROUP", "SEASON", "SEASON_YEAR", "DISTINCT_SKUS",
                         "DISTINCT_COLOURS", "DISTINCT_SIZES", "COLOURS_PER_SKU",
                         "SIZES_PER_SKU", "PCT_NEW_SEASON"]],
            hide_index=True,
            use_container_width=True,
            column_config={
                "PCT_NEW_SEASON": st.column_config.ProgressColumn("% New Season", min_value=0, max_value=100, format="%.0f%%"),
            }
        )

# --- EAN Coverage Page ---
elif page == "EAN Coverage":
    st.markdown('<h3 class="section-header">EAN / Barcode Coverage Analysis</h3>', unsafe_allow_html=True)

    ean = load_ean_coverage()
    ean_filtered = ean[ean["SEASON_YEAR"].astype(str).isin([str(s) for s in selected_seasons])]

    col1, col2, col3, col4 = st.columns(4)
    with col1:
        total_arts = ean_filtered["ARTICLE_COUNT"].sum()
        st.metric("Total Articles", f"{total_arts:,}")
    with col2:
        with_ean = ean_filtered["ARTICLES_WITH_EAN"].sum()
        pct_cov = (with_ean / max(total_arts, 1)) * 100
        st.metric("EAN Coverage", f"{pct_cov:.1f}%")
    with col3:
        missing = ean_filtered["ARTICLES_MISSING_EAN"].sum()
        st.metric("Missing EAN", f"{missing}", delta=f"-{missing}" if missing > 0 else "0", delta_color="inverse")
    with col4:
        avg_eans = ean_filtered["AVG_EANS_PER_ARTICLE"].mean() if len(ean_filtered) > 0 else 0
        st.metric("Avg EANs/Article", f"{avg_eans:.1f}")

    with st.container(border=True):
        st.markdown("#### Coverage by Material Group & Season")
        st.dataframe(
            ean_filtered[["MATERIAL_GROUP", "SEASON", "SEASON_YEAR", "ARTICLE_COUNT",
                          "ARTICLES_WITH_EAN", "ARTICLES_MISSING_EAN",
                          "PCT_EAN_COVERAGE", "PCT_PRIMARY_EAN_COVERAGE", "AVG_EANS_PER_ARTICLE"]],
            hide_index=True,
            use_container_width=True,
            column_config={
                "PCT_EAN_COVERAGE": st.column_config.ProgressColumn("EAN Coverage %", min_value=0, max_value=100, format="%.1f%%"),
                "PCT_PRIMARY_EAN_COVERAGE": st.column_config.ProgressColumn("Primary EAN %", min_value=0, max_value=100, format="%.1f%%"),
            }
        )

    gaps = ean_filtered[ean_filtered["ARTICLES_MISSING_EAN"] > 0]
    if len(gaps) > 0:
        with st.container(border=True):
            st.markdown("#### ⚠️ Groups with EAN Gaps")
            st.dataframe(gaps[["MATERIAL_GROUP", "SEASON", "ARTICLE_COUNT", "ARTICLES_MISSING_EAN", "PCT_EAN_COVERAGE"]], hide_index=True, use_container_width=True)
    else:
        st.success("All material groups have complete EAN coverage for selected seasons.")

# --- Footer ---
st.divider()
st.caption("M&S Article Master Analytics | Data Source: SAP IDoc WBBDLD06 | Powered by Snowflake & Streamlit")
