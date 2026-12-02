
import json
from pathlib import Path
from getpass import getpass
import pymysql

# 1. Find all match files
folder = Path("data/t20i/raw")
match_files = list(folder.glob("*.json"))

print("Match files found:", len(match_files))

# 2. Connect to our database
connection = pymysql.connect(
    host="127.0.0.1",
    port=3306,
    user="root",
    password=getpass("Database password: "),
    database="cricket_analysis"
)

new_matches = 0

# 3. Process each cricket match
try:
    with connection.cursor() as cursor:

        for match_file in match_files:

            # Read the JSON
            with open(match_file, encoding="utf-8") as file:
                match = json.load(file)

            # Extract match information
            info = match["info"]

            match_id = match_file.stem
            date = info["dates"][0]
            team1 = info["teams"][0]
            team2 = info["teams"][1]
            venue = info.get("venue")

            # Insert into SQL
            cursor.execute(
                """
                INSERT IGNORE INTO matches
                (match_id, match_date, team1, team2, venue)
                VALUES (%s, %s, %s, %s, %s)
                """,
                (match_id, date, team1, team2, venue)
            )

            new_matches += cursor.rowcount

    connection.commit()

finally:
    connection.close()

print("New matches inserted:", new_matches)
