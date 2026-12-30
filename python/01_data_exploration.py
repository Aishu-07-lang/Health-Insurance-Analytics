
import pandas as pd
import os
import time

BASE_DIR = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

file_path = os.path.join(
    BASE_DIR,
    "dataset",
    "raw_data.xlsx"
)

print("Checking Excel File...")

start = time.time()

# Read only first 10 rows
df = pd.read_excel(
    file_path,
    sheet_name="enhanced_health_insurance_claim",
    engine="openpyxl",
    nrows=10
)

print("\nFIRST 10 ROWS")
print(df.to_string())

print("\nTOTAL COLUMNS:", len(df.columns))

print("\nCOLUMN NAMES:")
print(df.columns.tolist())

print("\nExecution Time:", round(time.time()-start, 2), "seconds")
