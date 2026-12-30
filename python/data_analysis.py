import pandas as pd
from pathlib import Path

# Load cleaned dataset
file_path = Path(
    r"D:\Health_Insurance_Analytics\dataset\final_cleaned_data.csv"
)

df = pd.read_csv(file_path)

# Create output folder
output_folder = Path("analysis_outputs")
output_folder.mkdir(exist_ok=True)

# 1. Claim Status Analysis
status = df.groupby("ClaimStatus").agg(
    TotalClaims=("ClaimID", "count"),
    TotalAmount=("ClaimAmount", "sum")
)
status.to_csv(output_folder / "claim_status_analysis.csv")

# 2. Provider Specialty Analysis
specialty = df.groupby("ProviderSpecialty").agg(
    TotalClaims=("ClaimID", "count"),
    TotalAmount=("ClaimAmount", "sum")
)
specialty.to_csv(output_folder / "provider_specialty_analysis.csv")

# 3. Claim Type Analysis
claim_type = df.groupby("ClaimType").agg(
    TotalClaims=("ClaimID", "count"),
    TotalAmount=("ClaimAmount", "sum")
)
claim_type.to_csv(output_folder / "claim_type_analysis.csv")

# 4. Gender Analysis
gender = df.groupby("PatientGender").agg(
    TotalClaims=("ClaimID", "count")
)
gender.to_csv(output_folder / "gender_analysis.csv")

print("Data Analysis Completed Successfully!")
print("Total Claims:", len(df))
print("Total Claim Amount:", df["ClaimAmount"].sum())
print("Average Claim Amount:", df["ClaimAmount"].mean())
print("Analysis files saved in:", output_folder)