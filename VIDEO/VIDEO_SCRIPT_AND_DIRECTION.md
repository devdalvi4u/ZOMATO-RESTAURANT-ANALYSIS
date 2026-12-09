# Zomato Restaurant Analysis — Video Script, NotebookLM Direction & Edit Guide

This file is designed for **two uses**:
1. **Upload into Google NotebookLM** (alongside `NOTEBOOKLM_PROJECT_SOURCES.md`, `README.md`, and `REPORT.docx`) so the AI video follows the exact project narrative and numbers.
2. **Use as an Editor's Overlay Guide** after downloading the NotebookLM video—showing exactly where to splice in your screen recordings (`VIDEO/*.mkv`) and dashboard previews (`PREVIEWS/*.jpg`).

---

## Part 1: NotebookLM "Customize" Prompt (Copy & Paste)

When generating the **Video Overview** (or **Audio Overview**) in Google NotebookLM, click **Customize** and paste this prompt:

> Create an engaging, fast-paced 3 to 4 minute project walkthrough video following the exact narrative structure in `VIDEO_SCRIPT_AND_DIRECTION.md`.
>
> Tone: Confident, story-driven, and practical—like a senior data analyst presenting a real-world portfolio case study.
>
> Flow to follow strictly:
> 1. **Hook & Problem:** Start with the scale and messiness of the raw Kaggle Zomato Bengaluru dataset (51,155 rows, 17 columns, ~547 MB, 17,519 garbled encoding errors, stringified lists, missing values).
> 2. **Act 1 — Python Cleaning (`ZOMATO-DATASET-CLEAN.ipynb`):** Explain how the raw file was cleaned, parsed, deduplicated, repaired for encoding issues (like Café and Crème), and exported to CSV and SQLite.
> 3. **Act 2 — Python EDA & Geocoding (`ZOMATO-DATA-ANALYSIS.ipynb`):** Highlight price tiers, online ordering vs. ratings, Hidden Gems (rating >= 4.5 with < 100 votes), Nominatim geocoding for Latitude/Longitude, and Zomato-branded Matplotlib/Seaborn visuals.
> 4. **Act 3 — SQL Deep Dive (`ZOMATO-ANALYSIS.sql`):** Cover chain penetration, underserved high-rated neighborhoods, single vs. multi-cuisine performance, the 4-quadrant rating-vs-votes matrix, Top 20% vs. Bottom 80% vote concentration, window functions (`DENSE_RANK`, `NTILE`), and reusable BI views (`vw_location_analytics`, `vw_chain_performance`).
> 5. **Act 4 — Power BI Dashboard & Takeaways (`ZOMATO-DASHBOARD.pbix`):** Present the 3 dashboard pages and verified KPIs (8,712 evaluated restaurants, 13.31M votes, 58.94% online order, 12.04% table booking, 3.69 overall average rating) and end with a crisp business takeaway.
>
> Keep technical terms accurate, avoid generic filler, and emphasize how each tool (Python -> SQL -> Power BI) solved a specific stage of the pipeline.

---

## Part 2: Full Video Script & Visual Overlay Guide

### Cold Open / Hook (0:00 – 0:30)
* **Narration Direction:** Energetic, curiosity-driven hook. Contrast the messy raw data with the final executive dashboard.
* **Script:**
  > "Fifty-one thousand restaurant listings. Over seventeen thousand garbled text errors. And more than thirteen million customer votes across Bengaluru.
  > When you download a 547-megabyte raw dataset from Kaggle, it isn't ready for a dashboard—it's broken, noisy, and unstructured.
  > In this project, I built an end-to-end analytics pipeline using **Python, SQL, and Power BI** to turn raw Zomato listings into an interactive decision-making dashboard."
* **Video Editor Overlay (Post-NotebookLM):**
  * Keep NotebookLM's animated intro/hook visuals, or flash [PREVIEWS/INTRO.jpg](INTRO.jpg) → raw `zomato.csv` snippet → quick 1-second glimpse of [PREVIEWS/1.jpg](1.jpg).

---

### Act 1: Python Data Cleaning — Fixing the Foundation (0:30 – 1:20)
* **Narration Direction:** Emphasize *why* cleaning mattered before any analysis could happen.
* **Script:**
  > "Everything started in Python with `ZOMATO-DATASET-CLEAN.ipynb`. The raw dataset had 51,155 rows and 17 columns—but ratings were strings, costs had commas, menu items and reviews were trapped inside messy brackets and escape characters, and phone numbers had broken line feeds.
  > Even worse, an encoding audit uncovered **17,519 garbled character instances**—names like *Café* and *Crème* were scrambled with broken symbols.
  > Using Pandas and regular expressions, I standardized all 17 columns, converted ratings, votes, and cost-for-two into clean numeric types, imputed missing text with clear placeholders instead of dropping rows, removed exact duplicates, repaired the encoding issues, and exported both a clean CSV and a SQLite database."
* **Video Editor Overlay (Post-NotebookLM):**
  * Cut in a **5–10 sec screen-recording clip** scrolling through `PYTHON/ZOMATO-DATASET-CLEAN.ipynb` (specifically the `17,519` garbled character check and `name_replacements` fix).

---

### Act 2: Python EDA & Geospatial Enrichment (1:20 – 2:05)
* **Narration Direction:** Show how Python moved from cleaning to discovery and map readiness.
* **Script:**
  > "With clean data in place, `ZOMATO-DATA-ANALYSIS.ipynb` focused on exploratory analysis and enrichment.
  > I segmented restaurants into Budget, Mid-Range, Premium, and Luxury tiers, compared ratings against online ordering availability, and hunted for **Hidden Gems**—places rated 4.5 or higher with fewer than 100 votes.
  > Because the raw dataset lacked coordinates for mapping, I used **Nominatim geocoding** to fetch Latitude and Longitude for each Bengaluru neighborhood—unlocking true geospatial visualization alongside Zomato-branded Matplotlib and Seaborn charts."
* **Video Editor Overlay (Post-NotebookLM):**
  * Overlay the Zomato-branded Matplotlib/Seaborn charts from `ZOMATO-DATA-ANALYSIS.ipynb` and the geocoding cell.

---

### Act 3: SQL Deep Dive — Business Logic & Window Functions (2:05 – 2:55)
* **Narration Direction:** Highlight SQL as the analytical engine for business questions.
* **Script:**
  > "Next, I loaded the cleaned dataset into SQL (`ZOMATO-ANALYSIS.sql`) to answer deeper business questions.
  > I analyzed top chain penetration across neighborhoods, spotted underserved high-rated areas with strong engagement, and compared single-specialty outlets against multi-cuisine restaurants.
  > To separate signal from noise, I built a **four-quadrant rating-versus-votes matrix**—classifying Market Leaders, Hidden Gems, Mixed Sentiment, and Underperformers—and measured vote concentration between the top 20% and bottom 80%.
  > Using window functions like `DENSE_RANK` and `NTILE`, I ranked the top three restaurants per location and segmented pricing quartiles per city—then packaged key metrics into reusable BI views: `vw_location_analytics` and `vw_chain_performance`."
* **Video Editor Overlay (Post-NotebookLM):**
  * Cut in a **5–10 sec screen-recording clip** of `SQL/ZOMATO-ANALYSIS.sql` (highlight the 4-quadrant matrix, window functions, or `CREATE VIEW`) or slides from `Presentation-SQL.pptx`.

---

### Act 4: Power BI Dashboard & Key Insights (2:55 – 3:45)
* **Narration Direction:** Bring the story home with clear executive KPIs and visuals.
* **Script:**
  > "Finally, all of this fed into a three-page interactive Power BI dashboard (`ZOMATO-DASHBOARD.pbix`).
  > On the **Overview** page, decision-makers immediately see the scale: **8,712 evaluated restaurants**, **13.31 million total votes**, **58.94%** supporting online ordering, and **12.04%** offering table booking, with dynamic city filters.
  > The **Operational Analysis** page breaks down how Cost for Two and table reservations correlate with ratings across restaurant formats like Fine Dining, Casual Dining, Cafés, and Pubs.
  > And the **Customer & Rating Insights** page maps vote density across Bengaluru neighborhoods, ranks the top cuisines, and benchmarks restaurant types against the **3.69 overall average rating**."
* **Video Editor Overlay (Post-NotebookLM):**
  * **Must-have edit:** Replace NotebookLM's generic slides here with your real Power BI visuals:
    * [PREVIEWS/1.jpg](1.jpg) (Overview)
    * [PREVIEWS/2.jpg](2.jpg) (Operational Analysis)
    * [PREVIEWS/3.jpg](3.jpg) (Customer & Rating Insights)
    * Or a live `.mkv` clip clicking through slicers in `ZOMATO-DASHBOARD.pbix`!

---

### Outro (3:45 – 4:00)
* **Script:**
  > "From 51,155 raw, messy rows to an interactive geospatial BI dashboard—this is how Python, SQL, and Power BI work together to turn noisy marketplace data into clear business strategy. Thanks for watching, and check out the GitHub repository linked below for the full notebooks, SQL scripts, and Power BI report."
* **Video Editor Overlay (Post-NotebookLM):**
  * End on [PREVIEWS/SUMMARY.jpg](SUMMARY.jpg) + GitHub repo link / QR or text overlay.
