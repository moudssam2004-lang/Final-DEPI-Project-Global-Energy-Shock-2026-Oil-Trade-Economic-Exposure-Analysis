/*=================================================================
        01_Create Database and Schema
        Three layers:
            stg  = raw copy of the 8 CSV files (nothing is changed)
            core = normalized tables with keys and constraints (3NF)
            rpt  = views for Power BI, built on core (star-style: facts + dimensions)
=================================================================*/
create database GES2026;

go
USE GES2026;
go
create schema stg;
go
create schema rpt;
go
create schema core;
go




/*=================================================================
        02_Staging Tables (raw copies of the 8 CSV files)
        Created only if they do not exist yet, so tables that were already
        loaded with the Import Wizard are never dropped.
        Measures are float on purpose: the source files carry up to 16 decimals.
=================================================================*/
use GES2026;
go

create table stg.Countries (
    iso3 nvarchar(10),
    iso2 nvarchar(10),
    country_name nvarchar(100),
    region nvarchar(100),
    income_group nvarchar(50),
    capital_city nvarchar(100),
    latitude float,
    longitude float
);

create table stg.Monthly_Oil_Production (
    iso3 nvarchar(10),
    country_name nvarchar(100),
    period nvarchar(10),
    production_total_tbpd float,
    production_crude_tbpd float
);

create table stg.Monthly_Oil_Prices (
    period date,
    brent_usd_bbl float,
    wti_usd_bbl float
);

create table stg.Annual_Macro_Indicators (
    iso3 nvarchar(10),
    country_name nvarchar(100),
    [year] int, gdp_usd float,
    gdp_per_capita_usd float,
    gdp_growth_pct float,
    inflation_pct float,
    trade_pct_gdp float
);

create table stg.Annual_Oil_Trade (
    iso3 nvarchar(10),
    country_name nvarchar(100),
    [year] int,
    crude_oil_import_usd float,
    crude_oil_export_usd float
);

create table stg.Annual_Oil_Consumption (
    iso3 nvarchar(10),
    country_name nvarchar(100),
    [year] int,
    oil_consumption_twh float
);

create table stg.Annual_Exchange_Rates_FX (
    iso3 nvarchar(10),
    country_name nvarchar(100),
    [year] int,
    exchange_rate_lcu_per_usd float
);

create table stg.Country_Exposure_Scores_2024 (
    iso3 nvarchar(10),
    country_name nvarchar(100),
    region nvarchar(100),
    income_group nvarchar(50),
    gdp_usd float,
    oil_consumption_twh float,
    crude_oil_import_usd float,
    crude_oil_export_usd float,
    net_crude_trade_usd float,
    net_importer float,
    crude_import_burden_pct_gdp float,
    crude_export_dependence_pct_gdp float,
    oil_intensity_twh_per_billion_gdp float,
    exchange_rate_lcu_per_usd float,
    currency_depreciation_pct float,
    oil_import_bill_local_currency float
);
go



/*=================================================================
        03_Check Row Counts
=================================================================*/
use GES2026;


select 'Countries' as tbl, count(*) as num, 150 as expected_rows from stg.Countries
union all
select 'Monthly_Oil_Production', count(*), 28959 from stg.Monthly_Oil_Production
union all
select 'Monthly_Oil_Prices', count(*), 197 from stg.Monthly_Oil_Prices
union all
select 'Annual_Macro_Indicators', count(*), 2372 from stg.Annual_Macro_Indicators
union all
select 'Annual_Oil_Trade', count(*), 2400 from stg.Annual_Oil_Trade
union all
select 'Annual_Oil_Consumption', count(*), 2294 from stg.Annual_Oil_Consumption
union all
select 'Annual_Exchange_Rates_FX', count(*), 2400 from stg.Annual_Exchange_Rates_FX
union all
select 'Country_Exposure_Scores_2024', count(*), 150 from stg.Country_Exposure_Scores_2024
;



/*=================================================================
        04_Checking If The Nulls Still Null or Became Zero
=================================================================*/
use GES2026;

select 'gdp_usd' as col, count(gdp_usd) as non_null, sum(case when gdp_usd = 0 then 1 else 0 end) as zeros
from stg.Annual_Macro_Indicators
union all
select 'crude_oil_import_usd', count(crude_oil_import_usd), sum(case when crude_oil_import_usd = 0 then 1 else 0 end)
from stg.Annual_Oil_Trade
union all
select 'crude_oil_export_usd', count(crude_oil_export_usd), sum(case when crude_oil_export_usd = 0 then 1 else 0 end)
from stg.Annual_Oil_Trade
union all
select 'oil_consumption_twh', count(oil_consumption_twh), sum(case when oil_consumption_twh = 0 then 1 else 0 end)
from stg.Annual_Oil_Consumption
union all
select 'exchange_rate_lcu_per_usd', count(exchange_rate_lcu_per_usd), sum(case when exchange_rate_lcu_per_usd = 0 then 1 else 0 end)
from stg.Annual_Exchange_Rates_FX
union all
select 'production_crude_tbpd', count(production_crude_tbpd), sum(case when production_crude_tbpd = 0 then 1 else 0 end)
from stg.Monthly_Oil_Production
union all
select 'brent_usd_bbl', count(brent_usd_bbl), sum(case when brent_usd_bbl = 0 then 1 else 0 end)
from stg.Monthly_Oil_Prices;



/*=================================================================
         05_Quality Checks
=================================================================*/

use GES2026;

    -- 1) Duplicates in the keys, Must be nothing in all these 7 quries.
select iso3,[year],count(*) c from stg.Annual_Macro_Indicators group by iso3,[year] having count(*) >1;

select iso3,[year],count(*) c from stg.Annual_Oil_Trade group by iso3,[year] having count(*) >1;

select iso3,[year],count(*) c from stg.Annual_Oil_Consumption group by iso3,[year] having count(*) >1;

select iso3,[year],count(*) c from stg.Annual_Exchange_Rates_FX group by iso3,[year] having count(*) >1;

select iso3,period,count(*) c from stg.Monthly_Oil_Production group by iso3,period having count(*) >1;

select period,count(*) c from stg.Monthly_Oil_Prices group by period having count(*) >1;

select iso3,count(*) c from stg.Countries group by iso3 having count(*) >1;

    -- 2) The range of Years in the 4 annual tables, Must be 2010-2025 in every row.
select 'Annual_Macro_Indicators' as tbl, min([year]) as mn, max([year]) as mx from stg.Annual_Macro_Indicators
union all
select 'Annual_Oil_Trade', min([year]), max([year]) from stg.Annual_Oil_Trade
union all
select 'Annual_Oil_Consumption', min([year]), max([year]) from stg.Annual_Oil_Consumption
union all
select 'Annual_Exchange_Rates_FX', min([year]), max([year]) from stg.Annual_Exchange_Rates_FX;

    -- 3) Countries codes that does not exist in Countries, Must be nothing.
select 'Annual_Oil_Trade' as tbl, t.iso3 from stg.Annual_Oil_Trade t left join stg.Countries c on c.iso3 = t.iso3 where c.iso3 is null
union
select 'Annual_Macro_Indicators', t.iso3 from stg.Annual_Macro_Indicators t left join stg.Countries c on c.iso3 = t.iso3 where c.iso3 is null
union
select 'Annual_Oil_Consumption', t.iso3 from stg.Annual_Oil_Consumption t left join stg.Countries c on c.iso3 = t.iso3 where c.iso3 is null
union
select 'Annual_Exchange_Rates_FX', t.iso3 from stg.Annual_Exchange_Rates_FX t left join stg.Countries c on c.iso3 = t.iso3 where c.iso3 is null
union
select 'Monthly_Oil_Production', t.iso3 from stg.Monthly_Oil_Production t left join stg.Countries c on c.iso3 = t.iso3 where c.iso3 is null
union
select 'Country_Exposure_Scores_2024', t.iso3 from stg.Country_Exposure_Scores_2024 t left join stg.Countries c on c.iso3 = t.iso3 where c.iso3 is null;

    -- 4) The range of the Monthly Prices, Must be from '2010-01-01 To 2026-05-01'.
select min(period) as mn, max(period) as mx
from stg.Monthly_Oil_Prices;

    -- 5) Checking if there is any extra spaces in Region or Income Group in Countries table
    --    (works because these columns are nvarchar: datalength counts the trailing spaces that len() ignores)
select distinct region, income_group, len(region) as len_trimmed, datalength(region)/2 as len_raw
from stg.Countries
where len(region) <> datalength(region)/2
or len(income_group) <> datalength(income_group)/2;

    -- 6) The text 'NA' (Namibia) must stay text, not NULL. Must return 1 row with iso2 = 'NA', and no NULL iso2.
select iso3, iso2 from stg.Countries where iso3 = 'NAM';

select iso3 from stg.Countries where iso2 is null;


/* ========================================================================
    06_NORMALIZED CORE: DROP AND REBUILD
======================================================================== */
drop table if exists core.fact_country_exposure_2024;
drop table if exists core.fact_oil_price_monthly;
drop table if exists core.fact_oil_production_monthly;
drop table if exists core.fact_fx;
drop table if exists core.fact_consumption;
drop table if exists core.fact_trade;
drop table if exists core.fact_macro;
drop table if exists core.dim_country;
drop table if exists core.dim_date;
drop table if exists core.dim_year;
drop table if exists core.dim_income_group;
drop table if exists core.dim_region;
go


/* ========================================================================
    07_NORMALIZED CORE: DIMENSION TABLES
======================================================================== */

create table core.dim_region (
    region_id    tinyint identity(1,1) not null,
    region_name  nvarchar(100)         not null,
    constraint pk_dim_region primary key (region_id),
    constraint uq_dim_region_name unique (region_name)
);

create table core.dim_income_group (
    income_group_id    tinyint identity(1,1) not null,
    income_group_name  nvarchar(50)          not null,
    sort_order         tinyint               not null,
    constraint pk_dim_income_group primary key (income_group_id),
    constraint uq_dim_income_group_name unique (income_group_name)
);

create table core.dim_year (
    [year] smallint not null,
    constraint pk_dim_year primary key ([year]),
    constraint ck_dim_year_range check ([year] between 1990 and 2100)
);


create table core.dim_date (
    period          date         not null,
    [year]          smallint     not null,
    quarter_number  tinyint      not null,
    month_number    tinyint      not null,
    month_name      nvarchar(3)  not null,
    year_month      char(7)      not null,
    constraint pk_dim_date primary key (period),
    constraint ck_dim_date_first_day check (day(period) = 1),
    constraint ck_dim_date_month     check (month_number between 1 and 12)
);

create table core.dim_country (
    iso3             char(3)       not null,
    iso2             char(2)       null,
    country_name     nvarchar(100) not null,
    region_id        tinyint       not null,
    income_group_id  tinyint       not null,
    capital_city     nvarchar(100) null,
    latitude         decimal(9,6)  null,
    longitude        decimal(9,6)  null,
    constraint pk_dim_country primary key (iso3),
    constraint fk_dim_country_region foreign key (region_id)
        references core.dim_region (region_id),
    constraint fk_dim_country_income foreign key (income_group_id)
        references core.dim_income_group (income_group_id),
    constraint ck_dim_country_lat check (latitude  between -90  and 90),
    constraint ck_dim_country_lon check (longitude between -180 and 180)
);

-- iso2 is unique when present. All 150 countries have one in the source file (Namibia is the text 'NA'),
-- the column stays NULL-able only in case an import tool turns 'NA' into NULL (checked in 06_Quality Checks).
create unique index ux_dim_country_iso2 on core.dim_country (iso2) where iso2 is not null;
go


/* ========================================================================
    08_NORMALIZED CORE: FACT TABLES
======================================================================== */

create table core.fact_macro (
    iso3                 char(3)       not null,
    [year]               smallint      not null,
    gdp_usd              decimal(24,4) null,
    gdp_per_capita_usd   float         null,
    gdp_growth_pct       float         null,
    inflation_pct        float         null,
    trade_pct_gdp        float         null,
    constraint pk_fact_macro primary key (iso3, [year]),
    constraint fk_fact_macro_country foreign key (iso3)    references core.dim_country (iso3),
    constraint fk_fact_macro_year    foreign key ([year])  references core.dim_year ([year]),
    constraint ck_fact_macro_gdp     check (gdp_usd > 0),
    constraint ck_fact_macro_gdppc   check (gdp_per_capita_usd > 0),
    constraint ck_fact_macro_trade   check (trade_pct_gdp >= 0)
);

create table core.fact_trade (
    iso3                  char(3)       not null,
    [year]                smallint      not null,
    crude_oil_import_usd  decimal(24,4) null,
    crude_oil_export_usd  decimal(24,4) null,
    constraint pk_fact_trade primary key (iso3, [year]),
    constraint fk_fact_trade_country foreign key (iso3)   references core.dim_country (iso3),
    constraint fk_fact_trade_year    foreign key ([year]) references core.dim_year ([year]),
    constraint ck_fact_trade_import  check (crude_oil_import_usd >= 0),
    constraint ck_fact_trade_export  check (crude_oil_export_usd >= 0)
);

create table core.fact_consumption (
    iso3                 char(3)  not null,
    [year]               smallint not null,
    oil_consumption_twh  float    null,
    constraint pk_fact_consumption primary key (iso3, [year]),
    constraint fk_fact_consumption_country foreign key (iso3)   references core.dim_country (iso3),
    constraint fk_fact_consumption_year    foreign key ([year]) references core.dim_year ([year]),
    constraint ck_fact_consumption_twh     check (oil_consumption_twh >= 0)
);

create table core.fact_fx (
    iso3                       char(3)  not null,
    [year]                     smallint not null,
    exchange_rate_lcu_per_usd  float    null,
    constraint pk_fact_fx primary key (iso3, [year]),
    constraint fk_fact_fx_country foreign key (iso3)   references core.dim_country (iso3),
    constraint fk_fact_fx_year    foreign key ([year]) references core.dim_year ([year]),
    constraint ck_fact_fx_rate    check (exchange_rate_lcu_per_usd > 0)
);


create table core.fact_oil_production_monthly (
    iso3                   char(3) not null,
    period                 date    not null,
    production_total_tbpd  float   null,
    production_crude_tbpd  float   null,
    constraint pk_fact_oil_production_monthly primary key (iso3, period),
    constraint fk_fact_oil_production_country foreign key (iso3) references core.dim_country (iso3),
    constraint fk_fact_oil_production_date    foreign key (period) references core.dim_date (period),
    constraint ck_fact_oil_production_crude     check (production_crude_tbpd >= 0)
);

create table core.fact_oil_price_monthly (
    period        date         not null,
    brent_usd_bbl decimal(8,2) null,
    wti_usd_bbl   decimal(8,2) null,
    constraint pk_fact_oil_price_monthly primary key (period),
    constraint fk_fact_oil_price_date      foreign key (period) references core.dim_date (period),
    constraint ck_fact_oil_price_brent     check (brent_usd_bbl > 0),
    constraint ck_fact_oil_price_wti       check (wti_usd_bbl > 0)
);


create table core.fact_country_exposure_2024 (
    iso3                               char(3)       not null,
    ref_year                           smallint      not null,
    net_crude_trade_usd                decimal(24,4) null,
    net_importer                       tinyint       null,
    crude_import_burden_pct_gdp        float         null,
    crude_export_dependence_pct_gdp    float         null,
    oil_intensity_twh_per_billion_gdp  float         null,
    currency_depreciation_pct          float         null,
    oil_import_bill_local_currency     float         null,
    constraint pk_fact_country_exposure_2024 primary key (iso3),
    constraint fk_fact_exposure_country foreign key (iso3)     references core.dim_country (iso3),
    constraint fk_fact_exposure_year    foreign key (ref_year) references core.dim_year ([year]),
    constraint ck_fact_exposure_ref_year    check (ref_year = 2024),
    constraint ck_fact_exposure_net_importer check (net_importer in (0, 1))
);

-- Indexes for the most common filter: one year across all countries (the primary keys start with iso3).
create index ix_fact_macro_year       on core.fact_macro ([year]);
create index ix_fact_trade_year       on core.fact_trade ([year]);
create index ix_fact_consumption_year on core.fact_consumption ([year]);
create index ix_fact_fx_year          on core.fact_fx ([year]);
create index ix_fact_oil_production_period on core.fact_oil_production_monthly (period);
go


/* ========================================================================
    09_LOAD THE CORE TABLES FROM .stg
======================================================================== */

-- 09.1 Dimensions ------------------------------------------------
insert into core.dim_region (region_name)
select distinct ltrim(rtrim(region))
from stg.Countries
where region is not null;

--------------------------------

insert into core.dim_income_group (income_group_name, sort_order)
select g.income_group_name,
       case g.income_group_name
            when 'Low income'          then 1
            when 'Lower middle income' then 2
            when 'Upper middle income' then 3
            when 'High income'         then 4
            else 9 end
from (select distinct ltrim(rtrim(income_group)) as income_group_name
      from stg.Countries
      where income_group is not null) g;

--------------------------------

insert into core.dim_year ([year])
select cast([year] as smallint) from stg.Annual_Oil_Trade
union
select cast([year] as smallint) from stg.Annual_Macro_Indicators
union
select cast([year] as smallint) from stg.Annual_Oil_Consumption
union
select cast([year] as smallint) from stg.Annual_Exchange_Rates_FX;

--------------------------------

with months as (
    select cast('2010-01-01' as date) as period
    union all
    select dateadd(month, 1, period) from months where period < '2026-12-01'
)
insert into core.dim_date (period, [year], quarter_number, month_number, month_name, year_month)
select period,
       year(period),
       datepart(quarter, period),
       month(period),
       format(period, 'MMM', 'en-US'),
       format(period, 'yyyy-MM', 'en-US')
from months
option (maxrecursion 0);

--------------------------------

insert into core.dim_country (iso3, iso2, country_name, region_id, income_group_id, capital_city, latitude, longitude)
select c.iso3,
       c.iso2,
       c.country_name,
       r.region_id,
       g.income_group_id,
       c.capital_city,
       cast(c.latitude  as decimal(9,6)),
       cast(c.longitude as decimal(9,6))
from stg.Countries c
join core.dim_region       r on r.region_name       = ltrim(rtrim(c.region))
join core.dim_income_group g on g.income_group_name = ltrim(rtrim(c.income_group));

-- 09.2 Facts -----------------------------------------------------
insert into core.fact_macro (iso3, [year], gdp_usd, gdp_per_capita_usd, gdp_growth_pct, inflation_pct, trade_pct_gdp)
select s.iso3,
       cast(s.[year] as smallint),
       cast(s.gdp_usd             as decimal(24,4)),
       cast(s.gdp_per_capita_usd  as float),
       cast(s.gdp_growth_pct      as float),
       cast(s.inflation_pct       as float),
       cast(s.trade_pct_gdp       as float)
from stg.Annual_Macro_Indicators s
join core.dim_country c on c.iso3 = s.iso3;

--------------------------------

insert into core.fact_trade (iso3, [year], crude_oil_import_usd, crude_oil_export_usd)
select s.iso3,
       cast(s.[year] as smallint),
       cast(s.crude_oil_import_usd as decimal(24,4)),
       cast(s.crude_oil_export_usd as decimal(24,4))
from stg.Annual_Oil_Trade s
join core.dim_country c on c.iso3 = s.iso3;

--------------------------------

insert into core.fact_consumption (iso3, [year], oil_consumption_twh)
select s.iso3,
       cast(s.[year] as smallint),
       cast(s.oil_consumption_twh as float)
from stg.Annual_Oil_Consumption s
join core.dim_country c on c.iso3 = s.iso3;

--------------------------------

insert into core.fact_fx (iso3, [year], exchange_rate_lcu_per_usd)
select s.iso3,
       cast(s.[year] as smallint),
       cast(s.exchange_rate_lcu_per_usd as float)
from stg.Annual_Exchange_Rates_FX s
join core.dim_country c on c.iso3 = s.iso3;

--------------------------------

insert into core.fact_oil_production_monthly (iso3, period, production_total_tbpd, production_crude_tbpd)
select s.iso3,
       convert(date, left(convert(varchar(10), s.period), 7) + '-01'),
       cast(s.production_total_tbpd as float),
       cast(s.production_crude_tbpd as float)
from stg.Monthly_Oil_Production s
join core.dim_country c on c.iso3 = s.iso3;

--------------------------------

insert into core.fact_oil_price_monthly (period, brent_usd_bbl, wti_usd_bbl)
select cast(s.period as date),
       cast(s.brent_usd_bbl as decimal(8,2)),
       cast(s.wti_usd_bbl   as decimal(8,2))
from stg.Monthly_Oil_Prices s;

--------------------------------

insert into core.fact_country_exposure_2024 (iso3, ref_year, net_crude_trade_usd, net_importer,
       crude_import_burden_pct_gdp, crude_export_dependence_pct_gdp, oil_intensity_twh_per_billion_gdp,
       currency_depreciation_pct, oil_import_bill_local_currency)
select s.iso3,
       2024,
       cast(s.net_crude_trade_usd as decimal(24,4)),
       cast(s.net_importer as tinyint),
       s.crude_import_burden_pct_gdp,
       s.crude_export_dependence_pct_gdp,
       s.oil_intensity_twh_per_billion_gdp,
       s.currency_depreciation_pct,
       s.oil_import_bill_local_currency
from stg.Country_Exposure_Scores_2024 s
join core.dim_country c on c.iso3 = s.iso3;
go
