# Zomato Restaurant Analysis — NotebookLM Source Bundle

This document contains the full Python data cleaning, Python exploratory & geospatial analysis, and SQL analysis for the Zomato Bengaluru Restaurant Analysis project.

---

# Part 1: Python Data Cleaning (ZOMATO-DATASET-CLEAN.ipynb)
Source: `PYTHON/ZOMATO-DATASET-CLEAN.ipynb`

### Code Cell 1
```python
import pandas as pd 
import numpy as np 
import matplotlib as mlt 
import seaborn as sns
```

### Code Cell 2
```python
ZOMATO_DATASET = r'../DATASET/zomato.csv'

df = pd.read_csv(ZOMATO_DATASET, engine='python',on_bad_lines='skip',encoding='utf-8')
```

### Code Cell 3
```python
df.head()
```

### Code Cell 4
```python
print ( "Dataset Shape:", df.shape)
print ("Datset Info Summary:\n", df.info())
print("Missing Values Count:\n" , df.isnull().sum())
```

**Output:**
```text
Dataset Shape: (51155, 17)
<class 'pandas.DataFrame'>
RangeIndex: 51155 entries, 0 to 51154
Data columns (total 17 columns):
 #   Column                       Non-Null Count  Dtype
---  ------                       --------------  -----
 0   url                          51155 non-null  str  
 1   address                      51155 non-null  str  
 2   name                         51155 non-null  str  
 3   online_order                 51155 non-null  str  
 4   book_table                   51155 non-null  str  
 5   rate                         43380 non-null  str  
 6   votes                        51155 non-null  int64
 7   phone                        49952 non-null  str  
 8   location                     51134 non-null  str  
 9   rest_type                    50931 non-null  str  
 10  dish_liked                   23081 non-null  str  
 11  cuisines                     51110 non-null  str  
 12  approx_cost(for two people)  50811 non-null  str  
 13  reviews_list                 51155 non-null  str  
 14  menu_item                    51155 non-null  str  
 15  listed_in(type)              51155 non-null  str  
 16  listed_in(city)              51155 non-null  str  
dtypes: int64(1), str(16)
memory usage: 6.6 MB
Datset Info Summary:
 None
Missing Values Count:
 url                                0
address                            0
name                               0
online_order                       0
book_table                         0
rate                            7775
votes                              0
phone                           1203
location                          21
rest_type                        224
dish_liked                     28074
cuisines                          45
approx_cost(for two people)      344
reviews_list                       0
menu_item                          0
listed_in(type)                    0
listed_in(city)                    0
dtype: int64
```

### Code Cell 5
```python
df.head(300)
```

### Code Cell 6
```python
df_clean = df.rename(columns={'approx_cost(for two people)':'cost_for_two','listed_in(type)':'meal_type','listed_in(city)':'city'})

df_clean['rate'] = df_clean['rate'].astype(str).str.extract(r'([0-9]+\.?[0-9]*)')[0].astype(float)

df_clean['votes'] = pd.to_numeric(df_clean['votes'], errors='coerce').fillna(0).astype(int)

df_clean['cost_for_two'] = (
    df_clean['cost_for_two']
    .astype(str)
    .str.replace(',', '')
    .str.extract(r'([0-9]+)')[0]
)
df_clean['cost_for_two'] = pd.to_numeric(df_clean['cost_for_two'], errors='coerce')

# 5. Clean text columns: Replace missing values with standard placeholders instead of dropping
df_clean['phone'] = df_clean['phone'].fillna('No Phone')
df_clean['dish_liked'] = df_clean['dish_liked'].fillna('None Listed')
df_clean['cuisines'] = df_clean['cuisines'].fillna('Unknown')
df_clean['rest_type'] = df_clean['rest_type'].fillna('Unknown')

# 6. Deduplicate strictly identical records
df_clean = df_clean.drop_duplicates()
```

### Code Cell 7
```python
df_clean.head()
```

### Code Cell 8
```python
new_column_order = ['name','city','location','address','cost_for_two','cuisines','menu_item','meal_type','online_order','book_table','rate','votes','rest_type','dish_liked','reviews_list','phone','url']

df_clean = df_clean[new_column_order]
```

### Code Cell 9
```python
df_clean.head()
```

### Code Cell 10
```python
df_clean['phone']  = ( df_clean['phone'].astype(str).str.replace(r'\r\n', ', ',regex=True) )
```

### Code Cell 11
```python
df_clean.head()
```

### Code Cell 12
```python
df_clean = (
    df_clean.rename(
          columns =  {
                'name':'Name',
                'city':'City',
                'location':'Location',
                'address':'Address',
                'cost_for_two': 'Cost For Two',
                'cuisines': 'Cuisines',
                'menu_item':'Menu Item',
                'meal_type':'Meal Type',
                'online_order':'Online Order',
                'book_table':'Book Table',
                'rate': 'Rating',
                'votes': 'Total Number of Votes',
                'rest_type':'Rest Type',
                'dish_liked':'Famoues Dishhes',
                'reviews_list': 'Reviews',
                'phone':'Phone',
                'url':'Website'
            }
    )
)
```

### Code Cell 13
```python
df_clean.head(300)
```

### Code Cell 14
```python
df_clean['Reviews'] = (
        df_clean['Reviews'].astype(str)
        .str.replace(r"'Rated \d\. \d'",'',regex = True)
        .str.replace(r"'RATED\\n",'',regex=True)
        .str.replace(r'"RATED\\n','',regex=True)

        .str.replace(r"[\[\]\(\)\'\"]",'',regex=True)
        .str.replace(r'\\n|\\r|\n|\r',' ',regex=True)
        .str.replace(r's\+',' ',regex=True)
        .str.strip()


)
```

### Code Cell 15
```python
# 1. Clean brackets, quotes, and newlines from stringified lists
df_clean['Menu Item'] = (
    df_clean['Menu Item']
    .astype(str)
    # Remove brackets and quotes
    .str.replace(r"[\[\]\'\"]", '', regex=True)
    # Handle any hidden line breaks
    .str.replace(r'\\n|\\r|\n|\r', ' ', regex=True)
    # Clean extra whitespace
    .str.replace(r'\s+', ' ', regex=True)
    .str.strip()
)

# 2. Convert remaining empty strings (originally '[]') to 'None Listed'
df_clean['Menu Item'] = df_clean['Menu Item'].replace('', 'None Listed')
```

### Code Cell 16
```python
df_clean.head(300)
```

### Code Cell 17
```python
print("Missing Values Count:\n" , df_clean.isnull().sum())
```

**Output:**
```text
Missing Values Count:
 Name                         0
City                         0
Location                    21
Address                      0
Cost For Two               344
Cuisines                     0
Menu Item                    0
Meal Type                    0
Online Order                 0
Book Table                   0
Rating                   10050
Total Number of Votes        0
Rest Type                    0
Famoues Dishhes              0
Reviews                      0
Phone                        0
Website                      0
dtype: int64
```

### Code Cell 18
```python
# Filter and display rows where Rating is missing
missing_ratings_df = df_clean[df_clean['Rating'].isna()]

# Inspect the first 10 rows with key columns
missing_ratings_df[['Name', 'City', 'Rating', 'Total Number of Votes', 'Reviews']].head(10)
```

**Output:**
```text
Name          City  Rating  \
72                      Spicy Tandoor  Banashankari     NaN   
75              Om Sri Vinayaka Chats  Banashankari     NaN   
84                          Chill Out  Banashankari     NaN   
90                     Me And My Cake  Banashankari     NaN   
91                            Sunsadm  Banashankari     NaN   
92             Annapooraneshwari Mess  Banashankari     NaN   
107                     Coffee Shopee  Banashankari     NaN   
110               Hari Super Sandwich  Banashankari     NaN   
113  Dharwad Line Bazaar Mishra Pedha  Banashankari     NaN   
114                         Cake Bite  Banashankari     NaN   

     Total Number of Votes                                            Reviews  
72                       0  Rated 4.0,   cost for chicken rolls is very hi...  
75                       0                                                     
84                       0  Rated 4.0,   Good Location. Small restaurant. ...  
90                       0  Rated 1.0,   Do not order anything. This resta...  
91                       0                                                     
92                       0                                                     
107                      0                                                     
110                      0  Rated 1.0,   I have been here many times when ...  
113                      0                                                     
114                      0  Rated 1.0,   worst service & only money minded...
```

### Code Cell 19
```python
df_clean = df_clean.rename(columns={'Famoues Dishhes': 'Famous Dishes'})
```

### Code Cell 20
```python
pd.set_option('display.max_colwidth', None)

# Collect all occurrences across every string column
garbled_records = []

string_cols = df_clean.select_dtypes(include=['object', 'string']).columns

for col in string_cols:
    # Find rows containing 'Ã' or 'Â'
    matches = df_clean[df_clean[col].astype(str).str.contains(r'[ÃÂ]', na=False)]
    
    for idx, row in matches.iterrows():
        garbled_records.append({
            'Row Index': idx,
            'Restaurant Name': row['Name'],
            'Column Name': col,
            'Mangled Text Value': row[col]
        })

# Convert to a DataFrame for clean viewing
garbled_df = pd.DataFrame(garbled_records)

print(f"Total instances found across all columns: {len(garbled_df)}\n")
garbled_df.head(666)
```

**Output:**
```text
Total instances found across all columns: 17519
```

### Code Cell 21
```python
import re

def fix_mangled_names(text):
    if not isinstance(text, str):
        return text
    
    # 1. Replace any long chain of Ã, Â, and boxes ending with ©/e with 'é' (e.g. CafÃ...© -> Café)
    text = re.sub(r'[ÃÂ\s\ufffd\x00-\x1f\x7f-\x9f]+[©e]', 'é', text)
    
    # 2. Fix specific words like Piñata and Crème
    text = re.sub(r'Pi[ÃÂ\s\ufffd\x00-\x1f\x7f-\x9f]+ata', 'Piñata', text, flags=re.IGNORECASE)
    text = re.sub(r'Cr[ÃÂ\s\ufffd\x00-\x1f\x7f-\x9f]+me', 'Crème', text, flags=re.IGNORECASE)
    text = re.sub(r'Entr[ÃÂ\s\ufffd\x00-\x1f\x7f-\x9f]+e', 'Entrée', text, flags=re.IGNORECASE)
    
    # 3. Clean up any remaining isolated artifact symbols
    text = re.sub(r'[ÃÂ\ufffd]', '', text)
    
    # Collapse extra spaces
    return re.sub(r'\s+', ' ', text).strip()

# Apply the fix across string columns
string_cols = df_clean.select_dtypes(include=['object', 'string']).columns
for col in string_cols:
    df_clean[col] = df_clean[col].apply(fix_mangled_names)
```

### Code Cell 22
```python
# Direct fix for specific scrambled restaurant names
name_replacements = {
    'Cocoa': 'Cocoa \'n\' Crème',
    'Pi': 'Piñata',
    'Entr': 'Entrée'
}

# 1. Targeted string replacement for remaining broken words
df_clean['Name'] = df_clean['Name'].apply(
    lambda x: 'Cocoa \'n\' Crème' if 'Cocoa' in str(x) and 'me' in str(x) else x
)
df_clean['Name'] = df_clean['Name'].apply(
    lambda x: 'Piñata' if 'Pi' in str(x) and 'ata' in str(x) else x
)

# 2. General cleanup: strip any remaining non-standard replacement boxes () or symbols
df_clean['Name'] = df_clean['Name'].str.replace(r'[\ufffd\uFFFD\u00A8\u00B1]', '', regex=True).str.strip()
```

### Code Cell 23
```python
df_clean.loc[[10, 193, 1778, 4331], ['Name', 'Address', 'City']]
```

**Output:**
```text
Name  \
10    Café Down The Alley   
193   Café Down The Alley   
1778      Cocoa 'n' Crème   
4331               Piñata   

                                                                                                    Address  \
10    12,29 Near PES University Back Gate, D'Souza Nagar, Hosakerehalli, 3rd Stage, Banashankari, Bangalore   
193   12,29 Near PES University Back Gate, D'Souza Nagar, Hosakerehalli, 3rd Stage, Banashankari, Bangalore   
1778                                              203, Nanjundeshwara Layout, 5h Phase, JP Nagar, Bangalore   
4331                                      21, 6th Main,Embassy Pristine Iblur Village, Bellandur, Bangalore   

                   City  
10         Banashankari  
193        Banashankari  
1778  Bannerghatta Road  
4331          Bellandur
```

### Code Cell 24
```python
df_clean.to_csv('./DATASET/Zomato_Cleaned_Report.csv', index=False, encoding='utf-8')
```

### Code Cell 25
```python
df_clean.columns
```

**Output:**
```text
Index(['Name', 'City', 'Location', 'Address', 'Cost For Two', 'Cuisines',
       'Menu Item', 'Meal Type', 'Online Order', 'Book Table', 'Rating',
       'Total Number of Votes', 'Rest Type', 'Famous Dishes', 'Reviews',
       'Phone', 'Website'],
      dtype='str')
```

### Code Cell 26
```python
import os
import sqlite3

# 1. Ensure the directory exists
db_dir = './DATABASE'
os.makedirs(db_dir, exist_ok=True)

# 2. Connect and save dataframe
conn = sqlite3.connect(os.path.join(db_dir, 'ZOMATO_DATABASE.db'))

df_clean.to_sql('ZOMATO_RESTAURANTS', conn, if_exists='replace', index=False)

# 3. Always close the connection when done
conn.close()
```


---

# Part 2: Python Exploratory & Geospatial Analysis (ZOMATO-DATA-ANALYSIS.ipynb)
Source: `PYTHON/ZOMATO-DATA-ANALYSIS.ipynb`

### Code Cell 1
```python
import pandas as pd 
import numpy as np 
import matplotlib as mlt 
import seaborn as sns
import sqlite3
import matplotlib.pyplot as plt
from geopy.geocoders import Nominatim
from geopy.exc import GeocoderTimedOut
import time
```

### Code Cell 2
```python
conn = sqlite3.connect('../DATABASE/ZOMATO_DATABASE.db')

query = "SELECT * FROM ZOMATO_RESTAURANTS"

df = pd.read_sql_query(query, conn)

conn.close()
```

### Code Cell 3
```python
df
```

### Code Cell 4
```python
df.head()
```

### Code Cell 5
```python
df.info()
```

**Output:**
```text
<class 'pandas.DataFrame'>
RangeIndex: 51155 entries, 0 to 51154
Data columns (total 19 columns):
 #   Column                 Non-Null Count  Dtype  
---  ------                 --------------  -----  
 0   Name                   51155 non-null  str    
 1   City                   51155 non-null  str    
 2   Location               51134 non-null  str    
 3   Address                51155 non-null  str    
 4   Latitude               50927 non-null  float64
 5   Longitude              50927 non-null  float64
 6   Cost For Two           50811 non-null  float64
 7   Cuisines               51155 non-null  str    
 8   Menu Item              51155 non-null  str    
 9   Meal Type              51155 non-null  str    
 10  Online Order           51155 non-null  str    
 11  Book Table             51155 non-null  str    
 12  Rating                 41105 non-null  float64
 13  Total Number of Votes  51155 non-null  int64  
 14  Rest Type              51155 non-null  str    
 15  Famous Dishes          51155 non-null  str    
 16  Reviews                51155 non-null  str    
 17  Phone                  51155 non-null  str    
 18  Website                51155 non-null  str    
dtypes: float64(4), int64(1), str(14)
memory usage: 7.4 MB
```

### Code Cell 6
```python
df.head(16)
```

### Code Cell 7
```python
# Top 10 locations with highest average cost for two
df.groupby("Location")["Cost For Two"].mean().sort_values(ascending=False).head(10)
```

**Output:**
```text
Location
Sankey Road         2505.555556
Race Course Road    1309.352518
Lavelle Road        1305.216535
MG Road             1145.157526
Infantry Road       1062.251656
Residency Road       961.561562
Langford Town        883.333333
Cunningham Road      851.260504
St. Marks Road       839.296188
Church Street        821.442125
Name: Cost For Two, dtype: float64
```

### Code Cell 8
```python
# Average rating by Online Order availability
df.groupby("Online Order")["Rating"].mean()
```

**Output:**
```text
Online Order
No     3.650701
Yes    3.716965
Name: Rating, dtype: float64
```

### Code Cell 9
```python
# Top 10 most common cuisines
df["Cuisines"].str.split(", ").explode().value_counts().head(10)
```

**Output:**
```text
Cuisines
North Indian    20799
Chinese         15399
South Indian     8629
Fast Food        8075
Biryani          6462
Desserts         5587
Continental      5525
Cafe             5158
Beverages        4686
Italian          3278
Name: count, dtype: int64
```

### Code Cell 10
```python
# Finding Hidden Gems
hidden_gems = df[(df["Rating"] >= 4.5) & (df["Total Number of Votes"] < 100)]
display(hidden_gems)
```

### Code Cell 11
```python
# Price Bracket Categorization
df['Price Category'] = pd.cut(
    df['Cost For Two'], 
    bins=[0, 300, 800, 1500, float('inf')], 
    labels=['Budget', 'Mid-Range', 'Premium', 'Luxury']
)
df.groupby(['City', 'Price Category']).size().unstack(fill_value=0)
```

**Output:**
```text
Price Category         Budget  Mid-Range  Premium  Luxury
City                                                     
BTM                      1261       1611      345      28
Banashankari              439        387       37       0
Bannerghatta Road         636        864      103       9
Basavanagudi              577        581      102       4
Bellandur                 390        656      130      36
Brigade Road              510        716      337     189
Brookefield               513        831      132      34
Church Street             530        727      348     202
Electronic City           455        627      122      21
Frazer Town               448        547      132      48
HSR                       612        947      146      12
Indiranagar               599        822      291     124
JP Nagar                  837       1066      160       9
Jayanagar                 951       1184      208       9
Kalyan Nagar              449        747       98       5
Kammanahalli              476        743       89       5
Koramangala 4th Block     986       1383      313      46
Koramangala 5th Block    1064       1329      337      35
Koramangala 6th Block     956       1272      284      38
Koramangala 7th Block    1098       1388      356      35
Lavelle Road              532        692      282     179
MG Road                   524        709      298     187
Malleshwaram              413        499      131      42
Marathahalli              582        895      117      22
New BEL Road              317        354       55       4
Old Airport Road          465        649      179      71
Rajajinagar               482        446      103      22
Residency Road            505        630      260     163
Sarjapur Road             406        669      124      32
Whitefield                520        832      164      81
```

### Code Cell 12
```python
# Top chains by number of outlets
df['Name'].value_counts().head(10)
```

**Output:**
```text
Name
Cafe Coffee Day      96
Onesta               84
Just Bake            73
Empire Restaurant    71
Five Star Chicken    70
Kanti Sweets         68
Petoo                66
Polar Bear           65
Baskin Robbins       64
Pizza Hut            61
Name: count, dtype: int64
```

Adding Latitude Longitude Columns

### Code Cell 14
```python
unique_neighborhoods = df['Location'].dropna().unique()
print(f"Total rows: {len(df)} | Unique neighborhoods to geocode: {len(unique_neighborhoods)}")

geolocator = Nominatim(user_agent="zomato_neighborhood_geocoder")
coord_cache = {}

print("Fetching coordinates for unique Bangalore neighborhoods...")
for i, loc in enumerate(unique_neighborhoods):
    try:
        query = str(loc) + ", Bangalore, Karnataka, India"
        location = geolocator.geocode(query, timeout=5)
        if location:
            coord_cache[loc] = (location.latitude, location.longitude)
        else:
            coord_cache[loc] = (None, None)
    except GeocoderTimedOut:
        time.sleep(1)
        coord_cache[loc] = (None, None)
    
    time.sleep(0.3) # Polite delay

# 3. Map the neighborhood coordinates back to every restaurant row
df['Latitude'] = df['Location'].map(lambda x: coord_cache.get(x, (None, None))[0])
df['Longitude'] = df['Location'].map(lambda x: coord_cache.get(x, (None, None))[1])

# 4. Clean up any existing lat/lon columns if they were already there
for col in ['Latitude', 'Longitude']:
    if col in df.columns[:-2]:
        df = df.drop(columns=[col])

# 5. Insert right after 'Address' and before 'Cost For Two'
address_idx = df.columns.get_loc('Address')
lat_col = df.pop('Latitude')
lon_col = df.pop('Longitude')
df.insert(address_idx + 1, 'Latitude', lat_col)
df.insert(address_idx + 2, 'Longitude', lon_col)
```

**Output:**
```text
Total rows: 51155 | Unique neighborhoods to geocode: 93
Fetching coordinates for unique Bangalore neighborhoods...
```

### Code Cell 15
```python
conn = sqlite3.connect('./DATABASE/ZOMATO_DATABASE.db')
df.to_sql('ZOMATO_RESTAURANTS', conn, if_exists='replace', index=False)
conn.close()

print("Done! Neighborhood-level coordinates generated and saved instantly.")
```

**Output:**
```text
Done! Neighborhood-level coordinates generated and saved instantly.
```

### Code Cell 16
```python
# Define Zomato Brand Colors
ZOMATO_RED = "#CB202D"
TEXT_WHITE = "#FFFFFF"

# Set up dark canvas style
plt.style.use("dark_background")
fig, ax = plt.subplots(figsize=(10, 5))

# Fill background with signature Zomato Red
fig.patch.set_facecolor(ZOMATO_RED)
ax.set_facecolor(ZOMATO_RED)

# Plot histogram with crisp white bars & smooth white KDE line
sns.histplot(
    df["Rating"].dropna(),
    kde=True,
    bins=20,
    color=TEXT_WHITE,
    edgecolor=ZOMATO_RED,
    linewidth=1.2,
    alpha=0.9,
    ax=ax,
)

# Style the KDE line to stand out in solid white
if ax.lines:
    ax.lines[0].set_color(TEXT_WHITE)
    ax.lines[0].set_linewidth(3)

# Custom White Titles and Labels
plt.title(
    "Distribution of Restaurant Ratings",
    fontsize=16,
    fontweight="bold",
    color=TEXT_WHITE,
    pad=18,
)
plt.xlabel("Rating (Out of 5)", fontsize=12, fontweight="bold", color=TEXT_WHITE)
plt.ylabel(
    "Number of Restaurants", fontsize=12, fontweight="bold", color=TEXT_WHITE
)

# Tick label styling
ax.tick_params(colors=TEXT_WHITE, labelsize=11)

# Subtle white gridlines along Y-axis
ax.grid(axis="y", color=TEXT_WHITE, linestyle=":", alpha=0.35)
ax.set_axisbelow(True)

# Remove harsh box borders
for spine in ["top", "right", "left", "bottom"]:
    ax.spines[spine].set_visible(False)

plt.tight_layout()
plt.show()
```

### Code Cell 17
```python
# Define Zomato Brand Colors
ZOMATO_RED = "#CB202D"
TEXT_WHITE = "#FFFFFF"

# 1. Split comma-separated cuisines and count frequencies
top_cuisines = (
    df["Cuisines"].dropna().str.split(", ").explode().value_counts().head(10)
)

# 2. Set dark red background canvas
plt.style.use("dark_background")
fig, ax = plt.subplots(figsize=(10, 6))

# Fill background with signature Zomato Red
fig.patch.set_facecolor(ZOMATO_RED)
ax.set_facecolor(ZOMATO_RED)

# 3. Plot crisp white horizontal bars
sns.barplot(
    x=top_cuisines.values,
    y=top_cuisines.index,
    color=TEXT_WHITE,
    edgecolor="none",
    alpha=0.95,
    ax=ax,
)

# Add exact counts in bold white next to each bar
max_val = max(top_cuisines.values)
for index, value in enumerate(top_cuisines.values):
    ax.text(
        value + (max_val * 0.015),
        index,
        f"{value:,}",
        va="center",
        fontweight="bold",
        color=TEXT_WHITE,
        fontsize=10,
    )

# 4. Custom White Titles and Labels
plt.title(
    "Top 10 Most Common Cuisines",
    fontsize=16,
    fontweight="bold",
    color=TEXT_WHITE,
    pad=18,
)
plt.xlabel(
    "Number of Restaurants", fontsize=12, fontweight="bold", color=TEXT_WHITE
)
plt.ylabel("Cuisine", fontsize=12, fontweight="bold", color=TEXT_WHITE)

# Tick label styling
ax.tick_params(colors=TEXT_WHITE, labelsize=11)

# Subtle subtle white gridlines along the X-axis
ax.grid(axis="x", color=TEXT_WHITE, linestyle=":", alpha=0.35)
ax.set_axisbelow(True)

# Remove harsh box borders
for spine in ["top", "right", "left", "bottom"]:
    ax.spines[spine].set_visible(False)

plt.tight_layout()
plt.show()
```

### Code Cell 18
```python
# Define Zomato Brand Colors
ZOMATO_RED = "#CB202D"
TEXT_WHITE = "#FFFFFF"

# 1. Clean subset removing missing values
df_plot = df.dropna(subset=["Rating", "Cost For Two"]).copy()

# Filter extreme cost outliers (above 99th percentile) for better readability
cost_limit = df_plot["Cost For Two"].quantile(0.99)
df_filtered = df_plot[df_plot["Cost For Two"] <= cost_limit]

# 2. Set up dark canvas style
plt.style.use("dark_background")
fig, ax = plt.subplots(figsize=(10, 6))

# Fill background with signature Zomato Red
fig.patch.set_facecolor(ZOMATO_RED)
ax.set_facecolor(ZOMATO_RED)

# 3. Plot Scatter Plot with white points & a high-contrast line
sns.regplot(
    data=df_filtered,
    x="Cost For Two",
    y="Rating",
    scatter_kws={"alpha": 0.25, "color": TEXT_WHITE, "s": 25},
    line_kws={"color": TEXT_WHITE, "linewidth": 3},
    ax=ax,
)

# 4. Custom White Titles and Labels
plt.title(
    "Cost For Two vs. Restaurant Rating",
    fontsize=16,
    fontweight="bold",
    color=TEXT_WHITE,
    pad=18,
)
plt.xlabel(
    "Cost for Two (₹)", fontsize=12, fontweight="bold", color=TEXT_WHITE
)
plt.ylabel("Rating (Out of 5)", fontsize=12, fontweight="bold", color=TEXT_WHITE)

# Tick label styling
ax.tick_params(colors=TEXT_WHITE, labelsize=11)

# Subtle white gridlines
ax.grid(color=TEXT_WHITE, linestyle=":", alpha=0.35)
ax.set_axisbelow(True)

# Remove harsh box borders
for spine in ["top", "right", "left", "bottom"]:
    ax.spines[spine].set_visible(False)

plt.tight_layout()
plt.show()
```

### Code Cell 19
```python
# Define Zomato Brand Colors
ZOMATO_RED = "#CB202D"
TEXT_WHITE = "#FFFFFF"

# 1. Clean subset removing missing values
df_plot = df.dropna(subset=["Rating", "Online Order"]).copy()

# 2. Set up dark canvas style
plt.style.use("dark_background")
fig, ax = plt.subplots(figsize=(8, 5))

# Fill background with signature Zomato Red
fig.patch.set_facecolor(ZOMATO_RED)
ax.set_facecolor(ZOMATO_RED)

# 3. Boxplot with white boxes and Zomato Red outlines
sns.boxplot(
    data=df_plot,
    x="Online Order",
    y="Rating",
    color=TEXT_WHITE,
    boxprops=dict(edgecolor=ZOMATO_RED, facecolor=TEXT_WHITE, alpha=0.95),
    whiskerprops=dict(color=TEXT_WHITE, linewidth=1.5),
    capprops=dict(color=TEXT_WHITE, linewidth=1.5),
    medianprops=dict(color=ZOMATO_RED, linewidth=2.5),  # Red median line inside white box
    flierprops=dict(
        marker="o", markerfacecolor=TEXT_WHITE, markeredgecolor="none", alpha=0.3
    ),
    width=0.35,
    ax=ax,
)

# 4. Overlay exact mean values in bold white above the boxes
mean_ratings = df_plot.groupby("Online Order")["Rating"].mean()
for i, status in enumerate(mean_ratings.index):
    ax.text(
        i,
        mean_ratings[status] + 0.15,
        f"Mean: {mean_ratings[status]:.2f}",
        ha="center",
        size=11,
        color=TEXT_WHITE,
        weight="bold",
    )

# 5. Custom White Titles and Labels
plt.title(
    "Impact of Online Ordering on Restaurant Ratings",
    fontsize=16,
    fontweight="bold",
    color=TEXT_WHITE,
    pad=18,
)
plt.xlabel(
    "Online Order Available", fontsize=12, fontweight="bold", color=TEXT_WHITE
)
plt.ylabel("Rating (Out of 5)", fontsize=12, fontweight="bold", color=TEXT_WHITE)

# Tick label styling
ax.tick_params(colors=TEXT_WHITE, labelsize=11)

# Subtle white gridlines along Y-axis
ax.grid(axis="y", color=TEXT_WHITE, linestyle=":", alpha=0.35)
ax.set_axisbelow(True)

# Remove harsh box borders
for spine in ["top", "right", "left", "bottom"]:
    ax.spines[spine].set_visible(False)

plt.tight_layout()
plt.show()
```

### Code Cell 20
```python
# Clean dataset by removing rows with missing Rating or Book Table values
df_plot = df.dropna(subset=["Rating", "Book Table"]).copy()

# Create a figure with 2 side-by-side subplots
fig, axes = plt.subplots(1, 2, figsize=(14, 5))

# 1. Boxplot: Table Booking vs. Rating
sns.boxplot(
    data=df_plot,
    x="Book Table",
    y="Rating",
    palette="Set1",
    hue="Book Table",
    legend=False,
    ax=axes[0],
    width=0.4,
)
axes[0].set_title(
    "Impact of Table Booking on Ratings", fontsize=13, fontweight="bold"
)
axes[0].set_xlabel("Table Booking Available", fontsize=11)
axes[0].set_ylabel("Rating (Out of 5)", fontsize=11)

# Annotate mean rating on Subplot 1
mean_ratings = df_plot.groupby("Book Table")["Rating"].mean()
for i, status in enumerate(mean_ratings.index):
    axes[0].text(
        i,
        mean_ratings[status] + 0.1,
        f"Mean: {mean_ratings[status]:.2f}",
        ha="center",
        fontweight="bold",
    )

# 2. Barplot: Table Booking vs. Total Votes
sns.barplot(
    data=df_plot,
    x="Book Table",
    y="Total Number of Votes",
    palette="Set1",
    hue="Book Table",
    legend=False,
    ax=axes[1],
    estimator="mean",
    errorbar=None,
)
axes[1].set_title(
    "Average Votes: Table Booking vs. Non-Booking",
    fontsize=13,
    fontweight="bold",
)
axes[1].set_xlabel("Table Booking Available", fontsize=11)
axes[1].set_ylabel("Average Total Votes", fontsize=11)

# Annotate mean vote values on Subplot 2
mean_votes = df_plot.groupby("Book Table")["Total Number of Votes"].mean()
for i, status in enumerate(mean_votes.index):
    axes[1].text(
        i,
        mean_votes[status] + 20,
        f"{mean_votes[status]:,.0f} votes",
        ha="center",
        fontweight="bold",
    )

plt.tight_layout()
plt.show()
```


---

# Part 3: SQL Analysis (ZOMATO-ANALYSIS.sql)

Source: `SQL/ZOMATO-ANALYSIS.sql`

```sql
-- Active: 1745319110120@@127.0.0.1@63936@zomato_data

CREATE DATABASE ZOMATO_DATA

CREATE TABLE zomato_restaurants (
    `Name` VARCHAR(600),
    `City` VARCHAR(600),
    `Location` VARCHAR(600),
    `Address` VARCHAR(1000),
    `Cost For Two` DOUBLE,
    `Cuisines` VARCHAR(600),
    `Menu Item` TEXT,
    `Meal Type` VARCHAR(600),
    `Online Order` VARCHAR(100),
    `Book Table` VARCHAR(100),
    `Rating` DOUBLE,
    `Total Number of Votes` INT,
    `Rest Type` VARCHAR(600),
    `Famous Dishes` TEXT,
    `Reviews` MEDIUMTEXT,
    `Phone` VARCHAR(600),
    `Website` VARCHAR(600)
);

LOAD DATA LOCAL INFILE 'D:/JISOO_FLOWER_903-PROGRAMMING_REALM/DATA-ANALYSIS/MAJOR-PROJECTS/ZOMATO-RESTAURANT-ANALYSIS/DATASET/Zomato_Cleaned_Report.csv'
INTO TABLE zomato_restaurants
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(
    `Name`, `City`, `Location`, `Address`, @cost, `Cuisines`, 
    `Menu Item`, `Meal Type`, `Online Order`, `Book Table`, 
    @rating, `Total Number of Votes`, `Rest Type`, `Famous Dishes`, 
    `Reviews`, `Phone`, `Website`
)
SET 
    `Rating` = NULLIF(@rating, ''),
    `Cost For Two` = NULLIF(@cost, '');

    SELECT * FROM zomato_restaurants;



    --- OVERVIEW

    SELECT 
    COUNT(*) AS total_records,
    COUNT(DISTINCT `Name`) AS total_restaurants,
    COUNT(DISTINCT `City`) AS total_cities,
    COUNT(DISTINCT `Cuisines`) AS total_cuisines,
    ROUND(AVG(`Rating`), 2) AS avg_overall_rating
FROM zomato_restaurants;

    --- TOP RESTAURANT BY PRESENCE AND AVERAGE RATING

    SELECT 
        `Name`,
        COUNT(*) AS `Total Outlets`,
        ROUND(AVG(`Rating`),3) as `Average Rating`,
        ROUND(AVG(`Cost for Two`),3) as `Average Cost`
    FROM ZOMATO_RESTAURANTS
    GROUP BY `Name`
    HAVING `Total outlets`>6
    ORDER BY `Total Outlets` DESC
    LIMIT 10;

--- ONLINE ORDER IMPACTING ON RATING AND VOTES

SELECT 
    `Online Order`,
    COUNT(*) AS `Restaurant Count`,
    ROUND(AVG(`Rating`),2) as `Average Rating`,
    ROUND(SUM(`Total Number of Votes`),3) as `Total Votes`
FROM zomato_restaurants
GROUP BY `Online Order`;

--- LOCATION HOTSPOTS AND PRICING DYNAMICS

SELECT 
        `Location`,
        COUNT(*) AS `Total Outlets`,
        ROUND(AVG(`Rating`),2) as `Average Rating`,
        ROUND(AVG(`Cost for Two`),3) as `Average Cost`
    FROM ZOMATO_RESTAURANTS
    GROUP BY `Location`
    ORDER BY `Average Rating` DESC
    LIMIT 10;


--- MOST COMMON CUISINES 

SELECT 
    `Cuisines`,
    COUNT(*) AS `Market Share`
FROM zomato_restaurants
WHERE `Cuisines` is NOT NULL
GROUP BY `Cuisines`
ORDER BY `Market Share` DESC
LIMIT 10;

--- MARKET OPPORTUNITY 

SELECT 
    `Location` AS `Location`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    ROUND(AVG(`Total Number of Votes`), 0) AS `Average Votes Per Restaurant`
FROM zomato_restaurants
WHERE `Rating` IS NOT NULL
GROUP BY `Location`
HAVING `Total Restaurants` BETWEEN 10 AND 100 
   AND `Average Rating` >= 4.0
ORDER BY `Average Votes Per Restaurant` DESC
LIMIT 10;

--- Premium Pricing Analysis: Top Luxury Dining Hubs 

SELECT 
    `Location` AS `Location`,
    ROUND(AVG(`Cost For Two`), 3) AS `Average Cost For Two`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    SUM(CASE WHEN `Book Table` = 'Yes' THEN 1 ELSE 0 END) AS `Restaurants With Table Booking`,
    COUNT(*) AS `Total Restaurants`
FROM zomato_restaurants
WHERE `Cost For Two` IS NOT NULL
GROUP BY `Location`
HAVING `Total Restaurants` >= 50
ORDER BY `Average Cost For Two` DESC
LIMIT 10;

--- Customer Engagement : Most Reviewed Restaurant Outlet

SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Rest Type` AS `Establishment Type`,
    `Rating` AS `Customer Rating`,
    `Total Number of Votes` AS `Total Votes`,
    `Cost For Two` AS `Cost For Two`
FROM zomato_restaurants
ORDER BY `Total Number of Votes` DESC
LIMIT 15;


--- Digital Capability Breakdown by Restaurant Type 

SELECT 
    `Rest Type` AS `Establishment Type`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Cost For Two`), 3) AS `Average Cost For Two`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    ROUND(SUM(CASE WHEN `Online Order` = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS `Online Order Percentage`,
    ROUND(SUM(CASE WHEN `Book Table` = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS `Table Booking Percentage`
FROM zomato_restaurants
GROUP BY `Rest Type`
HAVING `Total Outlets` >= 100
ORDER BY `Total Outlets` DESC
LIMIT 10;

--- Top 3 Rated Restaurants in Every Location 

WITH RankedRestaurants AS (
    SELECT 
        `Name` AS `Restaurant Name`,
        `Location` AS `Location`,
        `Rating` AS `Rating`,
        `Total Number of Votes` AS `Total Votes`,
        `Cost For Two` AS `Cost For Two`,
        DENSE_RANK() OVER (
            PARTITION BY `Location` 
            ORDER BY `Rating` DESC, `Total Number of Votes` DESC
        ) AS `Rank In Location`
    FROM zomato_restaurants
    WHERE `Rating` IS NOT NULL
)
SELECT 
    `Location`,
    `Rank In Location`,
    `Restaurant Name`,
    `Rating`,
    `Total Votes`,
    `Cost For Two`
FROM RankedRestaurants
WHERE `Rank In Location` <= 3
ORDER BY `Location` ASC, `Rank In Location` ASC;

--- Deviations From Location Averages

SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Cost For Two` AS `Restaurant Cost`,
    ROUND(AVG(`Cost For Two`) OVER (PARTITION BY `Location`), 3) AS `Location Average Cost`,
    ROUND(`Cost For Two` - AVG(`Cost For Two`) OVER (PARTITION BY `Location`), 3) AS `Price Difference From Location Avg`,
    `Rating` AS `Rating`
FROM zomato_restaurants
WHERE `Cost For Two` IS NOT NULL
ORDER BY `Price Difference From Location Avg` DESC
LIMIT 16;

--- Price Segmentation: Tier Assignment Within Each City

WITH CategorizedPricing AS (
    SELECT 
        `Name` AS `Restaurant Name`,
        `City` AS `City`,
        `Cost For Two` AS `Cost For Two`,
        `Rating` AS `Rating`,
        NTILE(4) OVER (
            PARTITION BY `City` 
            ORDER BY `Cost For Two` ASC
        ) AS `Price Quartile`
    FROM zomato_restaurants
    WHERE `Cost For Two` IS NOT NULL
)
SELECT 
    `City` AS `City`,
    CASE `Price Quartile`
        WHEN 1 THEN '1. Budget Tier'
        WHEN 2 THEN '2. Economy Tier'
        WHEN 3 THEN '3. Mid-Range Tier'
        WHEN 4 THEN '4. Premium Tier'
    END AS `Pricing Segment`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Cost For Two`), 3) AS `Segment Average Cost`,
    ROUND(AVG(`Rating`), 3) AS `Segment Average Rating`
FROM CategorizedPricing
GROUP BY `City`, `Price Quartile`
ORDER BY `City` ASC, `Price Quartile` ASC;

--- Engagement Impact: Vote Volume vs. Location Averages

WITH EngagementMetrics AS (
    SELECT 
        `Name` AS `Restaurant Name`,
        `Location` AS `Location`,
        `Total Number of Votes` AS `Votes`,
        `Rating` AS `Rating`,
        ROUND(AVG(`Total Number of Votes`) OVER (PARTITION BY `Location`), 0) AS `Location Average Votes`,
        ROUND(AVG(`Rating`) OVER (PARTITION BY `Location`), 3) AS `Location Average Rating`
    FROM zomato_restaurants
    WHERE `Rating` IS NOT NULL AND `Total Number of Votes` > 0
)
SELECT 
    `Restaurant Name`,
    `Location`,
    `Votes`,
    `Location Average Votes`,
    `Rating`,
    `Location Average Rating`,
    ROUND(`Votes` - `Location Average Votes`, 0) AS `Vote Surplus Over Location`
FROM EngagementMetrics
WHERE `Votes` > (`Location Average Votes` * 3)
ORDER BY `Vote Surplus Over Location` DESC
LIMIT 16;

--- Market Penetration: Chain Expansion Across Neighborhoods

SELECT 
    `Name` AS `Chain Name`,
    COUNT(DISTINCT `Location`) AS `Unique Locations Covered`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Rating`), 3) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 3) AS `Average Cost For Two`
FROM zomato_restaurants
GROUP BY `Name`
HAVING `Total Outlets` >= 5
ORDER BY `Unique Locations Covered` DESC, `Total Outlets` DESC
LIMIT 15;

--- Rating & Engagement Matrix: High vs. Low Volume Performance

WITH GlobalAverages AS (
    SELECT 
        AVG(`Rating`) AS `Global Avg Rating`,
        AVG(`Total Number of Votes`) AS `Global Avg Votes`
    FROM zomato_restaurants
    WHERE `Rating` IS NOT NULL
)
SELECT 
    CASE 
        WHEN r.`Rating` >= g.`Global Avg Rating` AND r.`Total Number of Votes` >= g.`Global Avg Votes` 
            THEN '1. Market Leaders (High Rating, High Votes)'
        WHEN r.`Rating` >= g.`Global Avg Rating` AND r.`Total Number of Votes` < g.`Global Avg Votes` 
            THEN '2. Hidden Gems (High Rating, Low Votes)'
        WHEN r.`Rating` < g.`Global Avg Rating` AND r.`Total Number of Votes` >= g.`Global Avg Votes` 
            THEN '3. Mixed Sentiment (Low Rating, High Votes)'
        ELSE '4. Underperformers (Low Rating, Low Votes)'
    END AS `Performance Quadrant`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(r.`Cost For Two`), 2) AS `Average Cost For Two`
FROM zomato_restaurants r
CROSS JOIN GlobalAverages g
WHERE r.`Rating` IS NOT NULL
GROUP BY `Performance Quadrant`
ORDER BY `Performance Quadrant` ASC;

--- Popularity of Specific Cuisine Keywords

SELECT 
    `Cuisine Category`,
    COUNT(*) AS `Total Outlets Offering`,
    ROUND(AVG(`Rating`), 2) AS `Average Category Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost For Two`
FROM (
    SELECT `Rating`, `Cost For Two`, 'Biryani' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Biryani%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Cafe / Coffee' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Cafe%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Pizza / Italian' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Pizza%' OR `Cuisines` LIKE '%Italian%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Chinese / Asian' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Chinese%' OR `Cuisines` LIKE '%Asian%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'South Indian' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%South Indian%'
    UNION ALL
    SELECT `Rating`, `Cost For Two`, 'Desserts / Bakery' AS `Cuisine Category` FROM zomato_restaurants WHERE `Cuisines` LIKE '%Desserts%' OR `Cuisines` LIKE '%Bakery%'
) AS `CuisineBreakdown`
GROUP BY `Cuisine Category`
ORDER BY `Total Outlets Offering` DESC;


-- Extreme Pricing vs. Rating Disconnect

SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Rest Type` AS `Establishment Type`,
    `Cost For Two` AS `Cost For Two`,
    `Rating` AS `Rating`,
    `Total Number of Votes` AS `Total Votes`
FROM zomato_restaurants
WHERE `Cost For Two` > 2500 AND `Rating` < 3.5  -- High cost, poor rating
   OR `Cost For Two` < 300 AND `Rating` >= 4.3   -- Low cost, outstanding rating
ORDER BY `Cost For Two` DESC
LIMIT 15;

-- Multi-Dimensional Service Matrix (Pivot Analysis)

SELECT 
    `Online Order` AS `Online Order Status`,
    `Book Table` AS `Table Booking Status`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost For Two`,
    ROUND(AVG(`Total Number of Votes`), 0) AS `Average Votes`
FROM zomato_restaurants
WHERE `Rating` IS NOT NULL
GROUP BY `Online Order`, `Book Table`
ORDER BY `Average Rating` DESC;

-- Multi-Cuisine Synergy vs. Single-Specialty Outlets

    WITH MenuComplexity AS (
    SELECT 
        `Name`,
        `Location`,
        `Rating`,
        `Total Number of Votes`,
        `Cost For Two`,
        -- Count commas in Cuisines string + 1 to determine cuisine count
        (LENGTH(`Cuisines`) - LENGTH(REPLACE(`Cuisines`, ',', '')) + 1) AS `Cuisine Count`
    FROM zomato_restaurants
    WHERE `Cuisines` IS NOT NULL AND `Rating` IS NOT NULL
)
SELECT 
    CASE 
        WHEN `Cuisine Count` = 1 THEN '1. Single Cuisine Specialist'
        WHEN `Cuisine Count` BETWEEN 2 AND 3 THEN '2. Standard Multi-Cuisine (2-3)'
        WHEN `Cuisine Count` BETWEEN 4 AND 5 THEN '3. Broad Menu (4-5)'
        ELSE '4. Extensive Fusion (6+)'
    END AS `Menu Diversity Tier`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Total Number of Votes`), 0) AS `Average Votes`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost`
FROM MenuComplexity
GROUP BY `Menu Diversity Tier`
ORDER BY `Menu Diversity Tier` ASC;

-- Vote Concentration (Top 20% vs. Bottom 80%)

WITH RankedVotes AS (
    SELECT 
        `Name`,
        `Location`,
        `Total Number of Votes` AS `Votes`,
        SUM(`Total Number of Votes`) OVER (ORDER BY `Total Number of Votes` DESC) AS `Running Total Votes`,
        SUM(`Total Number of Votes`) OVER () AS `Grand Total Votes`
    FROM zomato_restaurants
    WHERE `Total Number of Votes` IS NOT NULL AND `Total Number of Votes` > 0
)
SELECT 
    `Name` AS `Restaurant Name`,
    `Location` AS `Location`,
    `Votes` AS `Restaurant Votes`,
    ROUND((`Running Total Votes` * 100.0 / `Grand Total Votes`), 2) AS `Cumulative Vote Share Percentage`
FROM RankedVotes
ORDER BY `Votes` DESC
LIMIT 20;

-- Consolidated SQL Views for BI Dashboarding

-- View 1: Location Summary Metrics
CREATE VIEW vw_location_analytics AS
SELECT 
    `Location`,
    COUNT(*) AS `Total Restaurants`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost For Two`,
    SUM(`Total Number of Votes`) AS `Total Location Votes`
FROM zomato_restaurants
GROUP BY `Location`;

-- View 2: High Value Chain Benchmarks
CREATE VIEW vw_chain_performance AS
SELECT 
    `Name` AS `Chain Name`,
    COUNT(*) AS `Total Outlets`,
    ROUND(AVG(`Rating`), 2) AS `Average Rating`,
    ROUND(AVG(`Cost For Two`), 2) AS `Average Cost`
FROM zomato_restaurants
GROUP BY `Name`
HAVING `Total Outlets` >= 3;
```
