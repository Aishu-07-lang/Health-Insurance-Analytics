
import pandas as pd
import openpyxl
import os

BASE_DIR = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

file_path = os.path.join(
    BASE_DIR, "dataset", "raw_data.xlsx"
)

output_path = os.path.join(
    BASE_DIR, "dataset", "cleaned_data.csv"
)

print("Reading Excel file...")

wb = openpyxl.load_workbook(
    file_path,
    read_only=True,
    data_only=True
)

ws = wb["enhanced_health_insurance_claim"]
ws.reset_dimensions()

rows = list(ws.iter_rows(values_only=True))

wb.close()

# First row contains column headers
headers = list(rows[0])

# Find columns having actual data below header
valid_columns = []

for col_index, header in enumerate(headers):

    has_data = any(
        row[col_index] is not None
        and str(row[col_index]).strip() != ""
        for row in rows[1:]
        if col_index < len(row)
    )

    if has_data:
        valid_columns.append(col_index)

# Keep only valid columns
cleaned_headers = [
    headers[i] for i in valid_columns
]

cleaned_data = []

for row in rows[1:]:

    cleaned_row = [
        row[i] if i < len(row) else None
        for i in valid_columns
    ]

    cleaned_data.append(cleaned_row)

# Create DataFrame
df = pd.DataFrame(
    cleaned_data,
    columns=cleaned_headers
)

# Remove completely blank rows
df = df.dropna(how="all")

# Save CSV
df.to_csv(output_path, index=False)

print("\nDATA CLEANING COMPLETED")

print("Original columns:", len(headers))
print("Actual columns:", len(valid_columns))

print("Total rows:", len(df))
print("Total columns:", len(df.columns))

print("\nACTUAL COLUMN NAMES:")
print(df.columns.tolist())

print("\nFIRST 5 RECORDS:")
print(df.head())

print("\nSaved:", output_path)
