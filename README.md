# Pinkbae: a pink-tax case study of Bombae vs Bombay Shaving Company

**Do products for women cost more than their men's equivalents, and where?**
This project compares **Bombae** (the women's brand) with the closest equivalent products from **Bombay Shaving Company (BSC)**, using prices collected on **14 Dec 2026**.

Bombae launched in 2020 as an offshoot of BSC, so I treat the result as a **positioning opportunity** for the brand, not a criticism.

- **Summary report (2 pages):** [Pink tax case study - Bombae vs BSC.pdf](Pink%20tax%20case%20study%20-%20Bombae%20vs%20BSC.pdf)
- **Live dashboards (Tableau Public):** https://public.tableau.com/app/profile/adarsh.chaturvedi7906/viz/bombae_bsc_pink_tax/Dashboard1

---

## Headline results

Premium = how much more (or less) a Bombae product costs than its closest BSC match, in percent. Prices are compared **per 100 ml, per 100 g or per piece**, so different pack sizes are fair. The headline uses the **selling price** (what the buyer pays); MRP (the listed price) is shown alongside it.

| Median premium | Mean premium | Products priced above BSC | Matched products |
|:---:|:---:|:---:|:---:|
| **25.2%** | **38.3%** | **61%** (23 of 38) | **38** (from 265 listings) |

| Category | Products | Median premium, selling price | Median premium, MRP |
|---|:---:|:---:|:---:|
| Razors & Blades | 7 | +60.9% | +50.2% |
| Skin Care | 10 | +29.9% | +29.9% |
| Trimmers | 6 | +22.3% | −24.6% |
| Fragrance | 10 | +12.0% | +80.0% |
| Shave Consumables | 3 | −24.1% | 0.0% |
| Hair Removal | 2 | −31.5% | −16.7% |

At selling price, 23 of 38 products cost more than their BSC match, 12 cost less and 3 cost the same.

---

## What this project covers

### 1. Data
- **265 product listings** (177 BSC, 88 Bombae) collected from the two brands' websites on 14 Dec 2026.
- Raw listings are in `products.json` (BSC) and `products_bae.json` (Bombae).
- Cleaned in Python and Google Sheets into `bsc_cleaned_data.csv` and `bombae_cleaned_data.csv`.
- Every product has a unit price (per 100 ml, per 100 g or per piece) at both MRP and selling price.

### 2. Matching method (PostgreSQL)
Each Bombae product is matched to BSC products that are alike in the following ways:
- same subcategory and same unit-price basis (per 100 g, per 100 ml or per piece)
- same product type
- pack size within a 2x ratio, and the same pack count
- razor blade count within ±1
- the closest sizes kept when several BSC products qualify

Where a Bombae product has several BSC matches, the **median** BSC price is the benchmark.
**43** Bombae products found a match. After a manual quality check, **38 are strong matches**, 3 are weak and 2 were excluded. All headline results use the 38 strong matches.

### 3. Dashboards (Tableau Public)
- **Overview:** headline numbers, the premium for each of the 38 products, and the typical premium by category.
- **Evidence:** the same comparison at MRP and at selling price, the spread of premiums inside each category, and robustness checks on the result.

### 4. Robustness checks
| Check | Median premium at selling price |
|---|:---:|
| Products with a single BSC match (14) | 6.3% |
| Products with several BSC matches (24) | 29.9% |
| All strong pairs, not de-duplicated (134 pairs) | 52.9% (45.1% at MRP) |

Fragrance depends heavily on one product: without Kama perfume its median premium is −0.5%, and the overall mean falls from 38.3% to 28.5%.

### 5. MRP and discount patterns
- Across the whole range, BSC discounts less often but more deeply: 23% of BSC products are on discount (19 of 177 are 50% or more off), against 30% of Bombae products (6 of 88 are 50% or more off).
- **Trimmers show it best.** BSC's matched trimmers list at a median of ₹1,599 and sell at ₹649 (about 59% off); Bombae's are about 28% off on average. Bombae looks 24.6% cheaper at MRP but is 22.3% dearer at selling price.

### 6. Recommendations (written for the marketing team)
1. **Test Kama perfume at a lower price.** Bombae Kama (100 ml) lists at ₹4,999, about 5x BSC's median 100 ml perfume (₹999), with no discount.
2. **Test deeper discounts on trimmers**, where BSC discounts far more than Bombae. Track current trimmer sales for both brands first, then compare the lift during a limited-time offer.
3. **Try short, shallow promotions on razors and skin care**, where the premium at selling price is widest.
4. **Lead with the categories where Bombae is already cheaper:** Hair Removal and Shave Consumables (small samples).
5. **Watch how often products are discounted**, so customers don't learn to wait for a sale.

These are tests to run and measure, not proven fixes.

---

## Repository contents

| File | What it is |
|---|---|
| `Pink tax case study - Bombae vs BSC.pdf` | 2-page summary of the project |
| `products.json`, `products_bae.json` | Raw product listings (BSC, Bombae) |
| `bsc_cleaned_data.csv`, `bombae_cleaned_data.csv` | Cleaned data used in the analysis |
| `schema_def.sql` | PostgreSQL table definitions |
| `pairs_table.sql` | SQL that builds the matched product pairs |
| `pairs_results.csv` | Matched pairs with premiums (Tableau data source) |
| `sanity_and_robustness.csv` | Robustness-check results (Tableau data source) |

**To reproduce:** create the tables with `schema_def.sql`, load the two cleaned CSVs, then run `pairs_table.sql`.

---

## Limits

- One price snapshot (14 Dec 2026). Selling prices include promotions that may end.
- Matches are the closest equivalents, not identical products. Hair Removal (2 products) and Shave Consumables (3) are too small for firm conclusions.
- There is **no sales, margin or cost data**, so the recommendations are hypotheses to test.

## Next steps
- Add competitor brands (Tier 2), then the wider market (Tier 3).
- Repeat the snapshot each month to separate lasting prices from promotions.

## Context sources
- NYC Department of Consumer Affairs, *From Cradle to Cane: The Cost of Being a Female Consumer* (2015): women's products cost 7% more on average. [PDF](https://www.nyc.gov/assets/dca/downloads/pdf/partners/Study-of-Gender-Pricing-in-NYC.pdf)
- Bombae's launch in 2020 as an offshoot of BSC: [Indian Television](https://indiantelevision.com/?p=25841)

## Tools
Python, Google Sheets, PostgreSQL, Tableau Public.

---

**Author:** Adarsh Chaturvedi
