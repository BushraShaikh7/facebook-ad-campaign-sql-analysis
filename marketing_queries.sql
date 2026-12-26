-- Facebook ad campaigns: which campaign works best, and who responds?
-- MySQL 8. Table: kag_conversion_data (1,143 rows, one row per ad).
-- Source data: Kaggle "Sales Conversion Optimization" (not included in this repo).
-- Rename the database below if you used a different name.

-- ===== Setup =====
-- create database sales_conversion;
-- use sales_conversion;
-- Table loaded with MySQL Workbench Table Data Import Wizard from KAG_conversion_data.csv

-- ===== Q1: Profile =====
select count(*) as row_count,
       count(distinct ad_id) as ads,
       count(distinct xyz_campaign_id) as campaigns,
       count(distinct interest) as interests,
       count(distinct age) as age_groups
from kag_conversion_data;
-- check: 1143 / 1143 / 3 / 40 / 4

-- Q1b: ads and Facebook campaign ids per campaign
select xyz_campaign_id,
       count(*) as ads,
       count(distinct fb_campaign_id) as fb_campaign_ids
from kag_conversion_data
group by xyz_campaign_id;
-- check: 916: 54 / 47, 936: 464 / 367, 1178: 625 / 277

-- ===== Q2: Data quality =====
-- 1. Missing values (expect 0)
select count(*) from kag_conversion_data
where Impressions is null or Clicks is null or Spent is null
   or Total_Conversion is null or Approved_Conversion is null;

-- 2. Clicks above impressions (expect 0)
select count(*) from kag_conversion_data
where Clicks > Impressions;

-- 3. Approved conversions above total conversions (expect 0)
select count(*) from kag_conversion_data
where Approved_Conversion > Total_Conversion;

-- 4. Ads that spent nothing (expect 207) and any with clicks (expect 0)
select count(*) from kag_conversion_data where Spent = 0;
select count(*) from kag_conversion_data where Spent = 0 and Clicks > 0;

-- ===== Q3: Totals per campaign =====
select xyz_campaign_id,
       count(*) as ads,
       sum(Impressions) as impressions,
       sum(Clicks) as clicks,
       round(sum(Spent), 2) as spent,
       sum(Total_Conversion) as conversions,
       sum(Approved_Conversion) as approved
from kag_conversion_data
group by xyz_campaign_id;

-- ===== Q4: Rates per campaign =====
select xyz_campaign_id,
       round(sum(Clicks) / sum(Impressions) * 100, 4) as click_rate_pct,
       round(sum(Spent) / sum(Clicks), 2) as cost_per_click,
       round(sum(Spent) / sum(Approved_Conversion), 2) as cost_per_sale
from kag_conversion_data
group by xyz_campaign_id;
-- check: 916: 0.0234 / 1.32 / 6.24, 936: 0.0244 / 1.46 / 15.81, 1178: 0.0176 / 1.54 / 63.83

-- ===== Q5: Rank campaigns by cost per sale (lowest = 1) =====
with totals as (
  select xyz_campaign_id,
         round(sum(Spent) / sum(Approved_Conversion), 2) as cost_per_sale
  from kag_conversion_data
  group by xyz_campaign_id
)
select xyz_campaign_id, cost_per_sale,
       rank() over (order by cost_per_sale) as cost_rank
from totals;

-- ===== Q6: Cost per sale by age and gender =====
select age, gender,
       count(*) as ads,
       round(sum(Spent), 2) as spent,
       sum(Approved_Conversion) as approved,
       round(sum(Spent) / sum(Approved_Conversion), 2) as cost_per_sale
from kag_conversion_data
group by age, gender
order by cost_per_sale;

-- ===== Q7: Cheapest interests (at least 20 approved sales) =====
select interest,
       count(*) as ads,
       round(sum(Spent), 2) as spent,
       sum(Approved_Conversion) as approved,
       round(sum(Spent) / sum(Approved_Conversion), 2) as cost_per_sale
from kag_conversion_data
group by interest
having sum(Approved_Conversion) >= 20
order by cost_per_sale
limit 5;

-- ===== Q8: Wasted spend (spent money, no approved sale) =====
select count(*) as ads, round(sum(Spent), 2) as wasted_spend
from kag_conversion_data
where Spent > 0 and Approved_Conversion = 0;
-- check: 423 ads, 14754.42 (25.13% of total spend 58705.23)

-- Share of all wasted spend by campaign
with wasted as (
  select xyz_campaign_id, round(sum(Spent), 2) as total
  from kag_conversion_data
  where Spent > 0 and Approved_Conversion = 0
  group by xyz_campaign_id
)
select xyz_campaign_id,
       round(100 * total / sum(total) over (), 2) as share_pct
from wasted
order by share_pct;
-- check: 916: 0.5, 936: 12.95, 1178: 86.55

-- ===== Q9: Top 3 spending ads in each campaign =====
with camp as (
  select xyz_campaign_id, Spent, Approved_Conversion, ad_id,
         rank() over (partition by xyz_campaign_id order by Spent desc) as top_camp
  from kag_conversion_data
)
select * from camp
where top_camp <= 3
order by xyz_campaign_id, top_camp;

-- ===== Q10: Share of spend against share of sales =====
with totals as (
  select xyz_campaign_id,
         sum(Spent) as spent,
         sum(Approved_Conversion) as sales
  from kag_conversion_data
  group by xyz_campaign_id
)
select xyz_campaign_id,
       round(100 * spent / sum(spent) over (), 2) as spend_share_pct,
       round(100 * sales / sum(sales) over (), 2) as sales_share_pct
from totals;
-- check: 916: 0.26 / 2.22, 936: 4.93 / 16.96, 1178: 94.82 / 80.82
