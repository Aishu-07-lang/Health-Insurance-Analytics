import pandas as pd
import matplotlib.pyplot as plt
from pathlib import Path

# Load dataset
df = pd.read_csv(
    r"D:\Health_Insurance_Analytics\dataset\final_cleaned_data.csv"
)

# Create charts folder
output_folder = Path("charts")
output_folder.mkdir(exist_ok=True)

# Claim Status Chart
status_counts = df["ClaimStatus"].value_counts()

plt.figure(figsize=(8, 5))
status_counts.plot(kind="bar")
plt.title("Claim Status Distribution")
plt.xlabel("Claim Status")
plt.ylabel("Number of Claims")
plt.tight_layout()

plt.savefig(output_folder / "claim_status_chart.png")
plt.close()

# Provider Specialty Chart
specialty_counts = df["ProviderSpecialty"].value_counts()

plt.figure(figsize=(8, 5))
specialty_counts.plot(kind="bar")
plt.title("Provider Specialty Analysis")
plt.xlabel("Provider Specialty")
plt.ylabel("Number of Claims")
plt.tight_layout()

plt.savefig(output_folder / "provider_specialty_chart.png")
plt.close()

print("Charts Generated Successfully!")