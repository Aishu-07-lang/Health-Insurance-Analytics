
import pyodbc

SERVER = r"localhost\SQLEXPRESS"
DATABASE = "HealthInsuranceDB"

connection_string = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    f"SERVER={SERVER};"
    f"DATABASE={DATABASE};"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)

try:
    conn = pyodbc.connect(connection_string)

    cursor = conn.cursor()

    cursor.execute("SELECT @@SERVERNAME, DB_NAME()")

    result = cursor.fetchone()

    print("CONNECTION SUCCESSFUL!")
    print("Server Name:", result[0])
    print("Database Name:", result[1])

    cursor.close()
    conn.close()

except Exception as e:
    print("CONNECTION ERROR:", e)
