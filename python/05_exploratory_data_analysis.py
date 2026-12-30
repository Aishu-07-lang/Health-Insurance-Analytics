
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import seaborn as sns
import os

# Project paths
BASE_DIR = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

input_path = os.path.join(
    BASE_DIR, "dataset", "final_cleaned_data.csv"
)

report_path = os.path.join(
    BASE_DIR, "reports"
)

os.makedirs(report_path, exist_ok=True)

# Load dataset
df = pd.read_csv(input_path)

df["ClaimDate"] = pd.to_datetime(df["ClaimDate"])

sns.set_theme(style="whitegrid")

print("=" * 50)
print("HEALTH INSURANCE CLAIMS - EDA")
print("=" * 50)

# 1. Overall KPIs
print("\n1. OVERALL BUSINESS KPIs")

print("Total Claims:", df["ClaimID"].nunique())
print("Total Claim Amount:", round(df["ClaimAmount"].sum(), 2))
print("Average Claim Amount:", round(df["ClaimAmount"].mean(), 2))
print("Maximum Claim Amount:", df["ClaimAmount"].max())
print("Minimum Claim Amount:", df["ClaimAmount"].min())

# 2. Claim Status Analysis
print("\n2. CLAIM STATUS ANALYSIS")

status_analysis = df.groupby("ClaimStatus").agg(
    Total_Claims=("ClaimID", "count"),
    Total_Amount=("ClaimAmount", "sum"),
    Average_Amount=("ClaimAmount", "mean")
).round(2)

print(status_analysis)

# 3. Provider Specialty Analysis
print("\n3. PROVIDER SPECIALTY ANALYSIS")

specialty_analysis = df.groupby("ProviderSpecialty").agg(
    Total_Claims=("ClaimID", "count"),
    Total_Amount=("ClaimAmount", "sum")
).sort_values(
    "Total_Amount", ascending=False
).round(2)

print(specialty_analysis)

# 4. Monthly Claim Trends
print("\n4. MONTHLY CLAIM TRENDS")

monthly_analysis = df.groupby(
    df["ClaimDate"].dt.to_period("M")
).agg(
    Total_Claims=("ClaimID", "count"),
    Total_Amount=("ClaimAmount", "sum")
)

print(monthly_analysis)

# 5. Claim Type Analysis
print("\n5. CLAIM TYPE ANALYSIS")

print(df["ClaimType"].value_counts())

# 6. Submission Method Analysis
print("\n6. SUBMISSION METHOD ANALYSIS")

print(df["ClaimSubmissionMethod"].value_counts())

# 7. Age Group Analysis
print("\n7. AGE GROUP ANALYSIS")

age_analysis = df.groupby(
    "AgeGroup", observed=False
).agg(
    Total_Claims=("ClaimID", "count"),
    Average_Claim=("ClaimAmount", "mean")
).round(2)

print(age_analysis)

# 8. Gender Analysis
print("\n8. GENDER ANALYSIS")

print(df.groupby("PatientGender").agg(
    Total_Claims=("ClaimID", "count"),
    Average_Claim=("ClaimAmount", "mean")
).round(2))

# -----------------------------------
# VISUALIZATION 1: CLAIM STATUS
# -----------------------------------

plt.figure(figsize=(8, 5))

sns.countplot(
    data=df,
    x="ClaimStatus",
    order=df["ClaimStatus"].value_counts().index
)

plt.title("Claim Status Distribution")
plt.xlabel("Claim Status")
plt.ylabel("Number of Claims")
plt.tight_layout()

plt.savefig(
    os.path.join(report_path, "01_claim_status.png")
)
plt.show()

# -----------------------------------
# VISUALIZATION 2: CLAIM AMOUNT
# -----------------------------------

plt.figure(figsize=(8, 5))

sns.histplot(
    data=df,
    x="ClaimAmount",
    bins=30,
    kde=True
)

plt.title("Claim Amount Distribution")
plt.xlabel("Claim Amount")
plt.ylabel("Frequency")
plt.tight_layout()

plt.savefig(
    os.path.join(report_path, "02_claim_amount.png")
)
plt.show()

# -----------------------------------
# VISUALIZATION 3: PROVIDER SPECIALTY
# -----------------------------------

plt.figure(figsize=(10, 5))

sns.barplot(
    data=specialty_analysis.reset_index(),
    x="ProviderSpecialty",
    y="Total_Claims"
)

plt.title("Claims by Provider Specialty")
plt.xticks(rotation=30)
plt.tight_layout()

plt.savefig(
    os.path.join(report_path, "03_provider_specialty.png")
)
plt.show()

# -----------------------------------
# VISUALIZATION 4: MONTHLY TREND
# -----------------------------------

plt.figure(figsize=(12, 5))

monthly_analysis["Total_Claims"].plot(
    kind="line",
    marker="o"
)

plt.title("Monthly Claim Trends")
plt.xlabel("Month")
plt.ylabel("Total Claims")
plt.tight_layout()

plt.savefig(
    os.path.join(report_path, "04_monthly_trend.png")
)
plt.show()

# -----------------------------------
# VISUALIZATION 5: AGE GROUP
# -----------------------------------

plt.figure(figsize=(8, 5))

sns.countplot(
    data=df,
    x="AgeGroup",
    order=[
        "0-17", "18-30", "31-45", "46-60", "60+"
    ]
)

plt.title("Claims by Patient Age Group")
plt.xlabel("Age Group")
plt.ylabel("Total Claims")
plt.tight_layout()

plt.savefig(
    os.path.join(report_path, "05_age_group.png")
)
plt.show()

print("\nEDA ANALYSIS COMPLETED SUCCESSFULLY!")
print("Charts saved in reports folder.")
