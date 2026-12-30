import pandas as pd

# Load cleaned dataset
df = pd.read_csv(
    r"D:\Health_Insurance_Analytics\dataset\final_cleaned_data.csv"
)

# Data Quality Report
quality_report = pd.DataFrame({
    "Column": df.columns,
    "Missing_Values": df.isnull().sum().values,
    "Unique_Values": df.nunique().values,
    "Data_Type": df.dtypes.astype(str).values
})

# Duplicate records
duplicate_count = df.duplicated().sum()

# Save report
quality_report.to_csv(
    "data_quality_report.csv",
    index=False
)

print("DATA QUALITY ANALYSIS")
print("---------------------")
print("Total Records:", len(df))
print("Total Columns:", len(df.columns))
print("Duplicate Records:", duplicate_count)
print("Total Missing Values:", df.isnull().sum().sum())

print("\nData Quality Report Generated Successfully!")