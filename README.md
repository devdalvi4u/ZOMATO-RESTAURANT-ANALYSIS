# Zomato Restaurant Analysis

This is the analysis carried out across all three tools, Python, SQL, and Power BI—on the Zomato dataset. The dataset was initially taken from Kaggle and is a raw dataset with a large file size of around 547 MB. The following workflow was carried out in the analysis:

1. **Python Analysis:** This included dataset cleaning, reorganizing columns, and correcting non-standard characters.
2. **SQL Analysis:** After the dataset was cleaned via Python, analysis was done using SQL to understand the data and identify problems and patterns.
3. **Power BI:** A dashboard was prepared using the cleaned and analyzed data, showcasing the overall performance of the restaurants in the Bengaluru region.


## Python Analysis

In this workflow, the dataset was initially fed into Python and analyzed using **Pandas**, **Seaborn**, **Matplotlib**, and **NumPy**.

### Initial Data Cleaning

- **Column Renaming:** Renamed `approx_cost(for two people)` to `cost_for_two`, `listed_in(type)` to `meal_type`, and `listed_in(city)` to `city` for cleaner column names.
- **Numeric Conversion & Parsing:** Extracted numeric ratings into `rate` as floats, converted `votes` to integers (filling missing values with `0`), and stripped commas/non-digits from `cost_for_two` before converting it to a numeric type.
- **Missing Text Placeholders:** Replaced missing values instead of dropping rows—filling `phone` with `'No Phone'`, `dish_liked` with `'None Listed'`, and both `cuisines` and `rest_type` with `'Unknown'`.
- **Duplicate Removal:** Removed strictly identical duplicate rows using `drop_duplicates()`.
- **Column Reordering:** Rearranged `df_clean` into 17 columns grouped by identity and location, pricing and service options, ratings and reviews, and contact/reference fields.

- **Phone Formatting:** Replaced `\r\n` separators in `Phone` with commas so multi-number entries sit cleanly on a single line.
- **Display Column Renaming:** Renamed all columns into readable, presentation-friendly labels (`Name`, `City`, `Location`, `Address`, `Cost For Two`, `Cuisines`, `Menu Item`, `Meal Type`, `Online Order`, `Book Table`, `Rating`, `Total Number of Votes`, `Rest Type`, `Famoues Dishhes`, `Reviews`, `Phone`, and `Website`).
- **Reviews Text Cleanup:** Stripped rating prefixes (`Rated...`, `RATED\n`), brackets, quotes, and newline/carriage-return sequences (`\n`, `\r`, `\r\n`) from `Reviews`, and trimmed extra whitespace.
- **Menu Item Normalization:** Removed brackets, quotes, and line-break escapes from stringified `Menu Item` lists, collapsed extra spacing, and replaced empty entries with `'None Listed'`.


- **Missing Rating Inspection:** Filtered and inspected rows with missing `Rating` values alongside key columns (`Name`, `City`, `Rating`, `Total Number of Votes`, and `Reviews`).
- **Garbled Character Audit:** Scanned all text columns for encoding artifacts (`Ã`, `Â`) and compiled a summary table of affected rows and columns.
- **Encoding & Name Repair:** Fixed mangled accented characters and restaurant names (such as `Café`, `Piñata`, `Crème`, `Entrée`, and `Cocoa 'n' Crème`), removed stray replacement/control characters, and normalized extra whitespace.
- **Export to CSV & Database:** Exported the cleaned dataset to a clean CSV file and loaded it into a database for downstream SQL analysis.


### Exploratory Checks

- **Pricing & Locations:** Checked top locations by average cost for two and grouped restaurants into `Budget`, `Mid-Range`, `Premium`, and `Luxury` tiers across cities.
- **Ratings, Cuisines & Chains:** Compared average ratings by online ordering availability, counted top cuisines, identified high-rated low-vote "hidden gems" (`Rating >= 4.5` and `Total Number of Votes < 100`), and listed chains with the most outlets.


### Geospatial Enrichment

- **Neighborhood Geocoding:** Extracted unique `Location` values and queried `Nominatim` (`<Location>, Bangalore, Karnataka, India`) using a cache and short request delays to fetch `Latitude` and `Longitude`.
- **Coordinate Mapping & Ordering:** Mapped coordinates back to all restaurant records, cleared any duplicate coordinate columns, and inserted `Latitude` and `Longitude` directly after `Address` (before `Cost For Two`).


### Exploratory Visualizations (Matplotlib & Seaborn)

- **Distribution & Trend Plots:** Used `Matplotlib` and `Seaborn` to visualize rating distributions, cost-for-two spreads across price tiers, and top locations/cuisines during initial exploratory analysis.



## SQL Analysis

### Data Loading & Dataset Overview
- **CSV Import:** Loaded `Zomato_Cleaned_Report.csv` into `zomato_restaurants` using `LOAD DATA LOCAL INFILE` with comma delimiters, quote enclosures, `\r\n` line endings, header skipping, and `NULLIF(..., '')` conversion for empty `Rating` and `Cost For Two` values.
- **Baseline Metrics:** Queried `zomato_restaurants` to check total records, distinct restaurant names, distinct cities, distinct cuisine combinations, and the overall average rating.


### Market, Pricing & Engagement Analysis

- **Chains & Market Penetration:** Identified top restaurant chains by outlet count (`> 6` outlets), geographic spread across distinct locations (`>= 5` outlets), average ratings, and average cost for two.
- **Locations & Market Opportunities:** Ranked locations by average rating, highlighted high-cost dining hubs (`>= 50` restaurants), and spotted underserved areas with strong ratings (`>= 4.0`), moderate restaurant counts (`10–100`), and high average votes per outlet.
- **Cuisines & Menu Diversity:** Tracked top exact cuisine combinations, keyword popularity (such as Biryani, Cafe/Coffee, Pizza/Italian, Chinese/Asian, South Indian, and Desserts/Bakery), and performance across single-cuisine vs. multi-cuisine outlets.
- **Online Ordering, Table Booking & Service Matrix:** Evaluated how `Online Order` and `Book Table` combinations relate to ratings, costs, votes, and digital adoption across establishment types (`>= 100` outlets).
- **Ratings, Votes & Price Outliers:** Built a four-quadrant rating-vs.-votes matrix (Market Leaders, Hidden Gems, Mixed Sentiment, Underperformers), flagged extreme price-vs.-rating disconnects, and measured cumulative vote concentration across top-voted restaurants.

### Window Functions & BI Views

- **Rankings, Price Gaps & Quartiles:** Used window functions (`DENSE_RANK`, `NTILE`, and partitioned `AVG`/`SUM`) to rank top 3 restaurants per location, measure cost and vote deviations from local averages, and segment restaurants into four pricing tiers per city.
- **Reusable BI Views:** Created `vw_location_analytics` (location-level counts, averages, and total votes) and `vw_chain_performance` (benchmarks for chains with `>= 3` outlets) to support dashboard reporting.


## Power BI Report

This powerbi report shows the analysis of restaurants of the Bengaluru City.


<p align="center">
  <img src="PREVIEWS/1.jpg" alt="Zomato Analysis Dashboard Preview" width="100%">
</p>

### 🏠 Home Page / Overview Dashboard
The main overview page provides a high-level executive summary of the Zomato restaurant ecosystem, featuring core metrics and geographic filters.

* **Key Performance Indicators (KPIs):** 
  * **Total Restaurants:** 8,712 evaluated locations.
  * **Total Votes:** 13.31M customer ratings and feedback entries.
  * **Online Order %:** 58.94% of restaurants support online ordering.
  * **Book Table %:** 12.04% of locations offer table reservation capabilities.
* **Interactive Filters:** City-based filtering options (including Banashankari, Bannerghatta Road, Basavanagudi, Bellandur, Brigade Road, and Brookefield).
* **Visual Breakdown:** Includes comparative charts on table booking percentages and the overall distribution curve of restaurant ratings.


<p align="center">
  <img src="PREVIEWS/2.jpg" alt="Operational Analysis" width="100%">
</p>

### ⚙️ Operational Analysis Dashboard
This section breaks down business logistics, pricing trends, online availability, and restaurant category performance.

* **Cost For Two vs Rating:** Line graph analyzing how pricing tiers correlate with average restaurant ratings.
* **Online Order Availability:** Donut chart showing that 54.07% (5K) of establishments offer online ordering, while 45.93% (4K) do not.
* **Table Booking vs Average Rating:** Bar chart comparing average ratings against table reservation availability (Yes vs No).
* **Rating And Cost Analysis By Restaurant Type:** Detailed dual-axis breakdown evaluating average cost and average ratings across various restaurant formats (such as Fine Dining, Bar, Casual Dining, Pub, and Café combinations).

### ⭐ Customer And Rating Insights Dashboard
This view highlights customer dining preferences, geographic engagement, and satisfaction scores across restaurant categories.

* **Top 10 Cuisines:** Horizontal bar chart ranking the most prominent cuisine combinations by volume (including Vietnamese/Salad, Vietnamese, and Turkish varieties).
* **Vote Distribution Across Cities:** Interactive geographic map visualizing customer vote density across Bengaluru neighborhoods and surrounding areas.
* **Restaurant Type vs. Average Rating:** Detailed tabular breakdown comparing average customer ratings across specific establishment categories (e.g., Bakery, Cafe, Casual Dining, Bar, and Pub), showing an overall average rating of **3.69**.


<p align="center">
  <img src="PREVIEWS/3.jpg" alt="Operational Analysis" width="100%">
</p>