import pandas as pd
import numpy as np

# Load raw dataset
df = pd.read_excel(
    r"D:\Health_Insurance_Analytics\dataset\raw_data.xlsx"
)

# Remove completely empty rows and columns
df.dropna(how="all", inplace=True)
df.dropna(axis=1, how="all", inplace=True)

# Remove duplicate records
df.drop_duplicates(inplace=True)

# Clean column names
df.columns = df.columns.str.strip()

# Save cleaned dataset
df.to_csv(
    r"D:\Health_Insurance_Analytics\dataset\cleaned_data.csv",
    index=False
)

print("Data Cleaning Completed Successfully!")
print("Total Rows:", len(df))
print("Total Columns:", len(df.columns))