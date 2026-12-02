
import json
from pathlib import Path
from getpass import getpass
import pymysql

# 1. Find all cricket match files
folder = Path("data/t20i/raw")
match_files = list(folder.glob("*.json"))

# 2. Connect Python to MariaDB
connection = pymysql.connect(
    host="127.0.0.1",
    port=3306,
    user="root",
    password=getpass("Database password: "),
    database="cricket_analysis"
)

new_innings = 0

try:
    with connection.cursor() as cursor:

        # 3. Go through every match
        for match_file in match_files:

            with open(match_file, encoding="utf-8") as file:
                match = json.load(file)

            match_id = match_file.stem

            # 4. Go through every innings
            for number, innings in enumerate(
                match["innings"], start=1
            ):
                batting_team = innings["team"]

                # 5. Insert innings into SQL
                cursor.execute(
                    """
                    INSERT IGNORE INTO innings
                    (match_id, innings_number, batting_team)
                    VALUES (%s, %s, %s)
                    """,
                    (match_id, number, batting_team)
                )

                new_innings += cursor.rowcount

    connection.commit()
    print("New innings inserted:", new_innings)

finally:
    connection.close()
