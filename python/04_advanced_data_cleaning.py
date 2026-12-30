
import pandas as pd
import numpy as np
import os

# ----------------------------------
# 1. PROJECT PATH
# ----------------------------------

BASE_DIR = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

input_path = os.path.join(
    BASE_DIR, "dataset", "cleaned_data.csv"
)

output_path = os.path.join(
    BASE_DIR, "dataset", "final_cleaned_data.csv"
)

# ----------------------------------
# 2. LOAD DATA
# ----------------------------------

df = pd.read_csv(input_path)

print("Original Dataset Shape:", df.shape)

# ----------------------------------
# 3. REMOVE EMPTY COLUMNS
# ----------------------------------

df = df.dropna(axis=1, how="all")

# ----------------------------------
# 4. REMOVE DUPLICATE RECORDS
# ----------------------------------

print("\nDuplicate rows:", df.duplicated().sum())

# Remove exact duplicate rows
df = df.drop_duplicates().copy()

# Check duplicate Claim IDs separately
if "ClaimID" in df.columns:
    print(
        "Duplicate Claim IDs:",
        df["ClaimID"].duplicated().sum()
    )

# ----------------------------------
# 5. CLEAN COLUMN NAMES
# ----------------------------------

df.columns = df.columns.str.strip()

# ----------------------------------
# 6. CONVERT DATA TYPES
# ----------------------------------

if "ClaimAmount" in df.columns:
    df["ClaimAmount"] = pd.to_numeric(
        df["ClaimAmount"], errors="coerce"
    )

if "PatientIncome" in df.columns:
    df["PatientIncome"] = pd.to_numeric(
        df["PatientIncome"], errors="coerce"
    )

if "PatientAge" in df.columns:
    df["PatientAge"] = pd.to_numeric(
        df["PatientAge"], errors="coerce"
    )

if "ClaimDate" in df.columns:
    df["ClaimDate"] = pd.to_datetime(
        df["ClaimDate"], errors="coerce"
    )

# ----------------------------------
# 7. CLEAN TEXT COLUMNS
# ----------------------------------

text_columns = df.select_dtypes(
    include=["object"]
).columns

for col in text_columns:
    df[col] = df[col].apply(
        lambda x: x.strip() if isinstance(x, str) else x
    )

# ----------------------------------
# 8. FEATURE ENGINEERING
# ----------------------------------

# Extract year
df["ClaimYear"] = df["ClaimDate"].dt.year

# Extract month number
df["ClaimMonth"] = df["ClaimDate"].dt.month

# Extract month name
df["ClaimMonthName"] = df["ClaimDate"].dt.month_name()

# Extract quarter
df["ClaimQuarter"] = (
    "Q" + df["ClaimDate"].dt.quarter.astype("Int64").astype("string")
)

# ----------------------------------
# 9. CREATE AGE GROUP
# ----------------------------------

df["AgeGroup"] = pd.cut(
    df["PatientAge"],
    bins=[-1, 17, 30, 45, 60, float("inf")],
    labels=[
        "0-17",
        "18-30",
        "31-45",
        "46-60",
        "60+"
    ]
)

# ----------------------------------
# 10. CLAIM AMOUNT CATEGORY
# ----------------------------------

df["ClaimAmountBand"] = pd.cut(
    df["ClaimAmount"],
    bins=[-np.inf, 1000, 5000, 10000, np.inf],
    labels=[
        "Low",
        "Medium",
        "High",
        "Very High"
    ]
)

# ----------------------------------
# 11. DATA VALIDATION FLAGS
# ----------------------------------

df["InvalidAgeFlag"] = (
    (df["PatientAge"] < 0) |
    (df["PatientAge"] > 120)
)

df["InvalidClaimAmountFlag"] = (
    df["ClaimAmount"] < 0
)

df["InvalidIncomeFlag"] = (
    df["PatientIncome"] < 0
)

# ----------------------------------
# 12. FINAL DATA SUMMARY
# ----------------------------------

print("\nFINAL DATASET SHAPE")
print(df.shape)

print("\nFINAL COLUMN NAMES")
print(df.columns.tolist())

print("\nMISSING VALUES")
print(df.isnull().sum())

print("\nDATA TYPES")
print(df.dtypes)

print("\nINVALID AGE RECORDS")
print(df["InvalidAgeFlag"].sum())

print("\nINVALID CLAIM AMOUNT RECORDS")
print(df["InvalidClaimAmountFlag"].sum())

print("\nCLAIM AMOUNT CATEGORY")
print(df["ClaimAmountBand"].value_counts())

# ----------------------------------
# 13. SAVE FINAL DATASET
# ----------------------------------

df.to_csv(output_path, index=False)

print("\nFINAL CLEANED DATA SAVED SUCCESSFULLY!")
print(output_path)
