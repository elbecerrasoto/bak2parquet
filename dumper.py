#!/usr/bin/env python3

import uuid
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine, inspect

# --- Configuration ---
CONN_STR = "mssql+pyodbc://sa:1234@localhost/myDB?driver=ODBC+Driver+18+for+SQL+Server&TrustServerCertificate=yes"
TARGET_DIR = Path("results")


def main():
    TARGET_DIR.mkdir(parents=True, exist_ok=True)
    assert (
        TARGET_DIR.exists()
    ), f"Target directory does NOT exists {TARGET_DIR.resolve()}"

    engine = create_engine(CONN_STR)
    inspector = inspect(engine)
    all_tables = inspector.get_table_names()

    for table in all_tables:
        file_path = TARGET_DIR / f"{table}.parquet"

        print(f"Processing {table}...", end=" ", flush=True)

        try:
            df = pd.read_sql_table(table, engine)

            for col in df.select_dtypes(include=["object"]):
                df[col] = df[col].apply(
                    lambda x: (
                        str(x)
                        if isinstance(x, uuid.UUID)
                        else (x.hex() if isinstance(x, bytes) else x)
                    )
                )

            # 3. Export to Parquet
            df.to_parquet(file_path, index=False, compression="snappy")
            print(f"Saved to {file_path} ({len(df)} rows).")

        except Exception as e:
            print(f"\nFAILED to dump {table}: {e}")


if __name__ == "__main__":
    main()
