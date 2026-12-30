
import pandas as pd
import os

from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

# --------------------------------
# 1. PROJECT PATH
# --------------------------------

BASE_DIR = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

csv_path = os.path.join(
    BASE_DIR,
    "dataset",
    "final_cleaned_data.csv"
)

# --------------------------------
# 2. SQL SERVER CONFIGURATION
# --------------------------------

SERVER = r"localhost\SQLEXPRESS"
DATABASE = "HealthInsuranceDB"
DRIVER = "ODBC Driver 18 for SQL Server"

connection_string = (
    f"DRIVER={{{DRIVER}}};"
    f"SERVER={SERVER};"
    f"DATABASE={DATABASE};"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)

# --------------------------------
# 3. CREATE SQLALCHEMY ENGINE
# --------------------------------

connection_url = URL.create(
    "mssql+pyodbc",
    query={
        "odbc_connect": connection_string
    }
)

engine = create_engine(
    connection_url,
    fast_executemany=True
)

try:

    # --------------------------------
    # 4. LOAD CSV DATA
    # --------------------------------

    print("Reading cleaned CSV dataset...")

    df = pd.read_csv(csv_path)

    # Convert date column
    if "ClaimDate" in df.columns:
        df["ClaimDate"] = pd.to_datetime(
            df["ClaimDate"],
            errors="coerce"
        )

    print("Dataset Shape:", df.shape)
    print("Total Records:", len(df))

    # --------------------------------
    # 5. IMPORT DATA INTO SQL SERVER
    # --------------------------------

    print("\nImporting data into SQL Server...")

    df.to_sql(
        name="Claims",
        con=engine,
        schema="dbo",
        if_exists="fail",
        index=False,
        chunksize=1000
    )

    print("DATA IMPORT SUCCESSFUL!")

    # --------------------------------
    # 6. VERIFY SQL RECORDS
    # --------------------------------

    with engine.connect() as conn:

        result = conn.execute(
            text("SELECT COUNT(*) FROM dbo.Claims")
        )

        total_records = result.scalar()

        print("\nSQL SERVER VERIFICATION")
        print("Total Records:", total_records)

        sample = conn.execute(
            text("SELECT TOP 5 * FROM dbo.Claims")
        )

        print("\nFIRST 5 SQL RECORDS")

        for row in sample:
            print(row)

    print("\nPROJECT DATA LOADED SUCCESSFULLY!")

except Exception as e:

    print("\nERROR OCCURRED:")
    print(e)

finally:
    engine.dispose()
