# :snowflake: bak2parquet

This project provides a robust, containerized environment to restore Microsoft SQL Server backups (.bak) and extract tables into Apache Parquet format.

## 🚀 Quick Start

Place your backup: Put your `.bak` file in the `data/` directory.

Build and Run: Execute the full pipeline with a single command:
```sh
make all
```

Check Results: Your Parquet files will appear in the `results/` folder on your host machine.

## 🛠 Features

+ Robust Serialization: Exports to Parquet (via pyarrow) to natively handle JSON blobs, UUIDs, and binary rowversion data without separator collision.
+ Automated Type Casting, dumper.py automatically handles:
    + uuid.UUID → string (Snowflake compatible)
    + bytes → hex string (prevents Parquet corruption)
+ Real-time Sync: Uses Docker Bind Mounts so code changes on your host reflect instantly inside the container.

📂 Project Structure

```txt
.
├── data/               # Source .bak files (Mount point)
├── results/            # Generated .parquet files (Output)
├── dumper.py           # Python extraction logic (Pathlib-based)
├── populate.sh         # Shell script to start SQL and restore DB
├── Dockerfile          # SQL Server 2022 + Python 3.10 environment
├── Makefile            # Pipeline orchestration
└── requirements.txt    # Python dependencies (Pandas, SQLAlchemy, PyArrow)
```

## 🧪 Technical Details

### Why Parquet?

> Unlike CSV or TSV, Parquet is a columnar binary format. It is Tier S for robustness because it eliminates "Separator Hell" (especially critical for your JSON columns containing commas and tabs). It is natively supported by Snowflake via the COPY INTO command.

### Environment

+ Base Image: mcr.microsoft.com/mssql/server:2022-latest
+ Python: 3.10+
+ Driver: ODBC Driver 18 for SQL Server (configured for TrustServerCertificate)

## ⚠️ Known Warnings

+ Secrets: The SA\_PASSWORD is currently baked into the Dockerfile for development convenience. For production, transition to an .env file or Docker Secrets.
+ Root User: The container runs as root to simplify file permission management across the volume mount.
