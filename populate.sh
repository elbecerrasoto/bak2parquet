#!/usr/bin/env sh
set -e

# --- Configuration ---

FULL_BAK_SRC="$1"

if [ "$#" -ne 1 ]; then
    echo "Error: Exactly 1 argument required (the .bak file path)."
    echo "Usage: $0 <path_to_file>"
    exit 1
fi


if [ ! -f "$FULL_BAK_SRC" ]; then
    echo "Error: File '$FULL_BAK_SRC' does not exist or is not a regular file."
    exit 1
fi

echo "Success: Found $FILE_PATH. Proceeding..."


DB_NAME="myDB"
DESTINATION="/var/opt/mssql/data"
FULL_BAK_LINK="$DESTINATION/full.bak"

DATA_FILE="$DESTINATION/${DB_NAME}.mdf"
LOG_FILE="$DESTINATION/${DB_NAME}.ldf"

DATA_NAME="myTable"
LOG_NAME="myTable_log"

# --- Idempotent Symlink ---
# This ensures the SQL engine can find the file regardless of the filename
mkdir -p "$DESTINATION"
ln -sf "$(realpath "$FULL_BAK_SRC")" "$FULL_BAK_LINK"

# --- Start SQL Server ---
echo "Starting SQL Server in background..."
/opt/mssql/bin/sqlservr >/tmp/sql.log 2>&1 &

MAX_RETRIES=60
RETRY_INTERVAL=5

echo "Waiting for SQL Server to be ready..."
for i in $(seq 1 $MAX_RETRIES); do
    if /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -C -h -1 -Q "SET NOCOUNT ON; SELECT name FROM sys.databases WHERE name='master';" >/dev/null 2>&1; then
        echo "SQL Server is up and responding."
        break
    else
        if [ "$i" -eq "$MAX_RETRIES" ]; then
            echo "ERROR: SQL Server did not start within expected time."
            exit 1
        fi
        sleep $RETRY_INTERVAL
    fi
done

# --- Robust Metadata Extraction ---
echo "Extracting logical names from $FULL_BAK_SRC..."

filelist=$(/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -C -W -h -1 -Q "RESTORE FILELISTONLY FROM DISK = '$FULL_BAK_LINK'")

# --- Restore Operation ---

echo "Restoring FULL backup with RECOVERY..."
/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -C -Q "
RESTORE DATABASE [$DB_NAME] FROM DISK = '$FULL_BAK_LINK'
WITH MOVE '$DATA_NAME' TO '$DATA_FILE',
MOVE '$LOG_NAME' TO '$LOG_FILE',
RECOVERY, REPLACE;
"

echo "Process Complete. Database $DB_NAME is now online and ready for extraction."
