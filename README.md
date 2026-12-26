# Facebook ad campaigns: which campaign works best, and who responds?

A SQL analysis of 1,143 Facebook ads from one company's three campaigns, written in MySQL. The question a marketing manager would ask: which campaign gets the most sales for the money, which audience responds, and where is money being wasted?

## Data

Kaggle "Sales Conversion Optimization" (also listed as "Clicks Conversion Tracking"): https://www.kaggle.com/datasets/loveall/clicks-conversion-tracking

The data file is not included in this repo. Download `KAG_conversion_data.csv` from Kaggle and load it into a MySQL table called `kag_conversion_data`.

One row is one ad. Columns: ad id, campaign id (`xyz_campaign_id`), Facebook campaign id, age group, gender, interest code, impressions, clicks, amount spent, total conversions and approved conversions.

## What is in this repo

- `marketing_queries.sql`: all 10 questions, with the expected result in a comment after each one.

## SQL used

Aggregates and `group by`, `having`, CTEs (`with`), window functions (`rank() over (partition by ...)`, `sum() over ()`), and data quality checks.

## Method

1. **Know the data:** 1,143 ads, 3 campaigns, 40 interest codes and 4 age groups. No missing values, no clicks above impressions, no approved conversions above total conversions.
2. **Compare fairly:** the biggest campaign wins every total, so campaigns are compared on rates: click rate, cost per click and cost per sale (spend divided by approved conversions).
3. **Break it down** by age, gender and interest, and look for wasted spend.

## Findings

- **Cost per sale differs a lot by campaign:** 916 costs 6.24, 936 costs 15.81 and 1178 costs 63.83. Cost per click is similar (1.32, 1.46 and 1.54), so the gap comes from how few clicks turn into sales: about 21, 9 and 2.4 approved sales per 100 clicks.
- **Spend does not follow results.** Campaign 1178 takes 94.82% of the spend and brings 80.82% of the approved sales. Campaigns 916 and 936 take 5.19% of the spend and bring 19.18% of the sales.
- **Age and gender:** cost per sale rises with age, and men cost less than women at every age. The cheapest group is men aged 30-34 (25.55). The most expensive is women aged 45-49 (119.94), which also had the largest spend of any group (13,433).
- **Interests:** among interests with at least 20 approved sales, interest 29 looks the best value (38.22 per sale across 77 ads). Interest 101 is cheaper (30.31) but rests on only 7 ads.
- **Wasted spend:** 423 ads spent money and produced no approved sale. That is 14,754.42, or 25.13% of the total spend of 58,705.23. Campaign 1178 accounts for 86.55% of it.
- **Biggest single example:** the top-spending ad in campaign 936 (ad 776325) spent 180.22 and produced no approved sale.

## Recommendation

Shift budget towards campaigns 936 and 916, and review the weakest ads in 1178. Test 916 with more spend before relying on it.

## Limits

- Campaigns are identified by ID only, so I cannot say what each one promoted. Interests are numeric codes.
- Campaign 916 is small (54 ads, 113 clicks, 24 approved sales), so its low cost per sale could be chance.
- The data has no dates, so I cannot look at trends over time.
- 207 ads had zero clicks and zero spend. I kept them, because they are real ads and removing them would flatter the campaigns.
- Amounts are shown as in the data, with no currency stated.
