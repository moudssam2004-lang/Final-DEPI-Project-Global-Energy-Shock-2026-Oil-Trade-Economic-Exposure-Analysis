                                /*=================================================================
                                                        Creating The Views
                                =================================================================*/



/* ========================================================================
    01_DIMENSION: COUNTRIES
        Purpose: country list with clean region and income group (already
        trimmed when core.dim_country was loaded, so slicers do not show
        duplicates such as "Sub-Saharan Africa "). income_sort gives the
        natural order Low -> High.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_dim_countries as
    select c.iso3, c.iso2, c.country_name, r.region_name as region, g.income_group_name as income_group,
           g.sort_order as income_sort, c.capital_city, c.latitude, c.longitude
    from core.dim_country c
    join core.dim_region r on r.region_id = c.region_id
    join core.dim_income_group g on g.income_group_id = c.income_group_id;
go

-- to use the view:
select * from rpt.vw_dim_countries;


/* ========================================================================
    02_DIMENSION: YEAR
        Purpose: one row per year (2010-2025). Used to build the
        country x year grid and as the year table in Power BI.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_dim_year as
    select [year]
    from core.dim_year;
go

-- to use the view :
select * from rpt.vw_dim_year;


/* ========================================================================
    03_FACT: MASTER ANALYSIS
        Purpose: one row per country per year (150 x 16 = 2,400) with all
        joined measures and calculated ratios. Missing values stay NULL.
        Every other view reads from this one.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_master_analysis as
    select
    c.iso3,
    c.country_name,
    c.region,
    c.income_group,
    y.[year],
    cast(m.gdp_usd as float) as gdp_usd,
    m.gdp_per_capita_usd,
    m.gdp_growth_pct,
    m.inflation_pct,
    m.trade_pct_gdp,
    cast(t.crude_oil_import_usd as float) as crude_oil_import_usd,
    cast(t.crude_oil_export_usd as float) as crude_oil_export_usd,
    o.oil_consumption_twh,
    f.exchange_rate_lcu_per_usd,
    100 * cast(t.crude_oil_import_usd as float) / nullif(cast(m.gdp_usd as float), 0) as import_burden_pct,
    100 * cast(t.crude_oil_export_usd as float) / nullif(cast(m.gdp_usd as float), 0) as export_dep_pct,
    cast(t.crude_oil_import_usd as float) - cast(t.crude_oil_export_usd as float) as net_crude_trade,
    case when t.crude_oil_import_usd is null or t.crude_oil_export_usd is null then 'No data'
         when t.crude_oil_import_usd > t.crude_oil_export_usd then 'Net importer'
         else 'Net exporter' end as net_status,
    o.oil_consumption_twh / nullif(cast(m.gdp_usd as float) / 1e9, 0) as oil_intensity,
    cast(t.crude_oil_import_usd as float) * f.exchange_rate_lcu_per_usd as import_bill_lcu
    from rpt.vw_dim_countries c
    cross join rpt.vw_dim_year y
    left join core.fact_trade t on t.iso3 = c.iso3 and t.[year] = y.[year]
    left join core.fact_macro m on m.iso3 = c.iso3 and m.[year] = y.[year]
    left join core.fact_consumption o on o.iso3 = c.iso3 and o.[year] = y.[year]
    left join core.fact_fx f on f.iso3 = c.iso3 and f.[year] = y.[year]
    ;
go


-- to use the view :
select * from rpt.vw_master_analysis;


/* ========================================================================
    04_PRICES: ANNUAL
        Purpose: average Brent and WTI per year. Filtered to <= 2025 because
        the monthly file also contains 2026 months with no matching year.
        spread_brent_wti = average of (Brent - WTI), used by question Q3.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_prices_annual as
    select
    year(period) as [year],
    avg(cast(brent_usd_bbl as float)) as brent,
    avg(cast(wti_usd_bbl as float)) as wti,
    avg(cast(brent_usd_bbl as float) - cast(wti_usd_bbl as float)) as spread_brent_wti
    from core.fact_oil_price_monthly
    where year(period) <= 2025
    group by year(period)
;
go

-- to use the view :
select * from rpt.vw_prices_annual;


/* ========================================================================
    05_FACT: MASTER ENRICHED
        Purpose: master_analysis plus the 3 calculated columns from Excel:
            burden_band     - import burden group "(1) No data ... (7) >5%"
            panel_burden    - 1 if the country has burden data in every year 2010-2024
            panel_intensity - 1 if the country has oil intensity in every year 2010-2024
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_master_enriched as
    with base as (
        select
        m.*,
        count(case when [year] <= 2024 then import_burden_pct end) over (partition by iso3) as n_burden_valid,
        count(case when [year] <= 2024 then oil_intensity end) over (partition by iso3) as n_intensity_valid,
        sum(case when [year] <= 2024 then 1 else 0 end) over (partition by iso3) as n_rows
        from rpt.vw_master_analysis m
    )
    select
    iso3,
    country_name,
    region,
    income_group,
    [year],
    gdp_usd,
    gdp_per_capita_usd,
    gdp_growth_pct,
    inflation_pct,
    trade_pct_gdp,
    crude_oil_import_usd,
    crude_oil_export_usd,
    oil_consumption_twh,
    exchange_rate_lcu_per_usd,
    import_burden_pct,
    export_dep_pct,
    net_crude_trade,
    net_status,
    oil_intensity,
    import_bill_lcu,
    case when import_burden_pct is null then '(1) No data'
         when import_burden_pct < 0.01 then '(2) <0.01%'
         when import_burden_pct < 0.1 then '(3) 0.01-0.1%'
         when import_burden_pct < 1 then '(4) 0.1-1%'
         when import_burden_pct < 3 then '(5) 1-3%'
         when import_burden_pct <= 5 then '(6) 3-5%'
         else '(7) >5%' end as burden_band,
    case when n_burden_valid = n_rows then 1 else 0 end as panel_burden,
    case when n_intensity_valid = n_rows then 1 else 0 end as panel_intensity
    from base
;
go

-- to use the view :
select * from rpt.vw_master_enriched;


/* ========================================================================
    06_ANSWER Pivot-1: BURDEN BANDS
        Purpose: how many countries fall in each import-burden band, including
        "No data". Filter one year (e.g. where [year] = 2024) when you query it.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_p1_burden_bands as
    select
    [year],
    region,
    income_group,
    burden_band,
    count(distinct iso3) as countries
    from rpt.vw_master_enriched
    group by [year], region, income_group, burden_band
;
go

-- to use the view :
select * from rpt.vw_p1_burden_bands;


/* ========================================================================
    07_ANSWER Pivot-2: Export Dependence
        Purpose: crude export value as % of GDP, ranked within each year
        (rank 1 = most dependent). Only countries with export data appear.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_p2_export_dependence as
    select
    [year],
    iso3,
    country_name,
    region,
    income_group,
    export_dep_pct,
    rank() over (partition by [year] order by export_dep_pct desc) as rank_in_year
    from rpt.vw_master_analysis
    where export_dep_pct is not null
;
go

-- to use the view :
select * from rpt.vw_p2_export_dependence;


/* ========================================================================
    08_ANSWER Pivot-3: NET CRUDE TRADE BY REGION
        Purpose: net trade in USD billions per region and status. Importers are
        positive, exporters negative. Countries with "No data" are excluded
        (complete-case rule), so totals do not net to zero (CIF vs FOB).
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_p3_net_trade as
    select
    [year],
    region,
    net_status,
    sum(net_crude_trade) / 1e9 as net_trade_bn,
    count(distinct iso3) as countries
    from rpt.vw_master_analysis
    where net_status <> 'No data'
    group by [year], region, net_status
;
go

-- to use the view :
select * from rpt.vw_p3_net_trade;


/* ========================================================================
    09_ANSWER Pivot-4: PANEL BURDEN VS BRENT
        Purpose: aggregate import burden (sum imports / sum GDP) of the fixed
        panel for each year, next to average Brent. Years 2010-2024 only.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_p4_brent_vs_panel as
    select
    e.[year],
    count(distinct e.iso3) as panel_countries,
    100.0 * sum(e.crude_oil_import_usd) / sum(e.gdp_usd) as panel_burden_pct,
    p.brent as brent_avg
    from rpt.vw_master_enriched e
    join rpt.vw_prices_annual p on p.[year] = e.[year]
    where e.panel_burden = 1 and e.[year] <= 2024
    group by e.[year], p.brent
;
go

-- to use the view :
select * from rpt.vw_p4_brent_vs_panel;


/* ========================================================================
    10_ANSWER Pivot-5: CURRENCY EFFECT 2020 -> 2022
        Purpose: splits growth of the local-currency import bill into:
            usd_effect_log_pts - growth of the bill in USD
            fx_effect_log_pts  - rise in local currency units per USD
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_p5_currency_effect as
    select
    a.iso3,
    a.country_name,
    a.region,
    a.income_group,
    a.crude_oil_import_usd as import_2020_usd,
    z.crude_oil_import_usd as import_2022_usd,
    a.exchange_rate_lcu_per_usd as fx_2020,
    z.exchange_rate_lcu_per_usd as fx_2022,
    100.0 * log(z.crude_oil_import_usd / a.crude_oil_import_usd) as usd_effect_log_pts,
    100.0 * log(z.exchange_rate_lcu_per_usd / a.exchange_rate_lcu_per_usd) as fx_effect_log_pts
    from rpt.vw_master_analysis a
    join rpt.vw_master_analysis z on z.iso3 = a.iso3 and z.[year] = 2022
    where a.[year] = 2020
      and a.crude_oil_import_usd >= 1e8 and z.crude_oil_import_usd >= 1e8
      and a.exchange_rate_lcu_per_usd > 0 and z.exchange_rate_lcu_per_usd > 0
;
go

-- to use the view :
select * from rpt.vw_p5_currency_effect;


/* ========================================================================
    11_ANSWER Pivot-6: OIL INTENSITY BY INCOME GROUP
        Purpose: oil consumption (TWh) per USD billion of GDP for the fixed
        intensity panel, by year and income group. Years 2010-2024 only.
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_p6_oil_intensity as
    select
    [year],
    income_group,
    count(distinct iso3) as panel_countries,
    sum(oil_consumption_twh) / (sum(gdp_usd) / 1e9) as oil_intensity_twh_per_bn
    from rpt.vw_master_enriched
    where panel_intensity = 1 and [year] <= 2024
    group by [year], income_group
;
go

-- to use the view :
select * from rpt.vw_p6_oil_intensity;


/* ========================================================================
    12_KPI: SUMMARY
        Purpose: one row per year with the numbers for the dashboard KPI cards
        (coverage, countries above thresholds, importers, exporters).
======================================================================== */

use GES2026;

go

create or alter view rpt.vw_kpi_summary as
    select
    [year],
    count(*) as countries_in_selection,
    count(import_burden_pct) as countries_with_burden,
    cast(count(import_burden_pct) as float) / count(*) as burden_coverage,
    sum(case when import_burden_pct >= 3 then 1 else 0 end) as countries_burden_ge_3,
    count(export_dep_pct) as countries_with_export_dep,
    sum(case when export_dep_pct >= 5 then 1 else 0 end) as countries_export_dep_ge_5,
    sum(case when net_status = 'Net importer' then 1 else 0 end) as countries_net_importer,
    sum(case when net_status = 'Net exporter' then 1 else 0 end) as countries_net_exporter,
    count(net_crude_trade) as countries_with_net_trade
    from rpt.vw_master_analysis
    group by [year]
;
go

-- To use the View :
select * from rpt.vw_kpi_summary;
