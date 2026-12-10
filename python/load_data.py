import sqlite3
import pandas as pd
from pathlib import Path

data_folder = Path(r"C:\Users\VIJAY\.cache\kagglehub\datasets\olistbr\brazilian-ecommerce\versions\2")
conn = sqlite3.connect("olist.db")

for csv_file in data_folder.glob("*.csv"):
    table_name = csv_file.stem
    df = pd.read_csv(csv_file)
    df.to_sql(table_name, conn, if_exists="replace", index=False)
    print(f"{table_name}: {len(df)} rows")

conn.close()