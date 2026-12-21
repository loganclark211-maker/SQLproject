from pathlib import Path
import sqlite3
import csv

project_folder = Path(__file__).resolve().parent
database_path = project_folder / "ecommerce.db"
output_folder = project_folder / "outputs"
output_folder.mkdir(exist_ok=True)

output_file = output_folder / "dashboard_orders.csv"

# Open the existing database without creating a new one accidentally
with sqlite3.connect(database_path.as_uri() + "?mode=rw", uri=True) as connection:
    cursor = connection.execute("SELECT * FROM dashboard_orders")

    with output_file.open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)

        # Write column names
        writer.writerow([column[0] for column in cursor.description])

        # Write every order and count the exported rows
        row_count = 0
        for row in cursor:
            writer.writerow(row)
            row_count += 1

print(f"Exported {row_count:,} orders to:")
print(output_file)