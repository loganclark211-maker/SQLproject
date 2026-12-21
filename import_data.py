import pandas as pd
import sqlite3
from pathlib import Path

def main():
    project_folder = Path(__file__).resolve().parent
    database_path = project_folder / 'ecommerce.db'
    files = sorted((project_folder / 'data').glob('*.csv'))
    if not files:
        raise FileNotFoundError(f"No CSV files found in {project_folder / 'data'}")

    connect = sqlite3.connect(database_path)
    try:
        for file in files:
            df = pd.read_csv(file)
            table_name = file.stem
            df.to_sql(table_name, connect, if_exists='replace', index=False)
            print(f"Imported {table_name}: {len(df)} records")
    finally:
        connect.close()

    print(f"Database created successfully: {database_path}")


if __name__ == '__main__':
    main()
