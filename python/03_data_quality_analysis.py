
import pandas as pd
import numpy as np
import os

# Project directory
BASE_DIR = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

# Load cleaned dataset
file_path = os.path.join(
    BASE_DIR,
    "dataset",
    "cleaned_data.csv"
)

df = pd.read_csv(file_path)

print("=" * 60)
print("HEALTH INSURANCE DATA QUALITY ANALYSIS")
print("=" * 60)

# 1. Dataset Information
print("\n1. DATASET INFORMATION")
print("Total Rows:", df.shape[0])
print("Total Columns:", df.shape[1])

# 2. Missing Values
print("\n2. MISSING VALUE ANALYSIS")

missing = df.isnull().sum()

missing_report = pd.DataFrame({
    "Column_Name": df.columns,
    "Missing_Count": missing.values,
    "Missing_Percentage": (
        missing.values / len(df) * 100
    ).round(2)
})

print(missing_report.to_string(index=False))

# 3. Duplicate Records
print("\n3. DUPLICATE ANALYSIS")

print("Total Duplicate Rows:", df.duplicated().sum())

# 4. Data Types
print("\n4. DATA TYPES")
print(df.dtypes)

# 5. Unique Values
print("\n5. UNIQUE VALUES")

for column in df.columns:
    print(
        column,
        ":",
        df[column].nunique()
    )

# 6. Statistical Summary
print("\n6. STATISTICAL SUMMARY")
print(df.describe(include="all").T)

# 7. Missing Value Report
report_path = os.path.join(
    BASE_DIR,
    "reports",
    "data_quality_report.xlsx"
)

missing_report.to_excel(
    report_path,
    index=False
)

print("\nQuality report saved successfully!")
print(report_path)
