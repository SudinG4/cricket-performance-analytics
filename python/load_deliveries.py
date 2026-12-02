
import subprocess
import json
import hashlib
from pathlib import Path
from getpass import getpass
import pymysql
import os

# 1. Select ONE match for testing
folder = Path(__file__).resolve().parent / "data/t20i/raw"
match_files = sorted(folder.glob("*.json"))

# 2. Connect to MariaDB
# Retrieve the database password from macOS Keychain
db_password = subprocess.run(
    [
        "security",
        "find-generic-password",
        "-a", "cricket_pipeline",
        "-s", "cricket_analysis_db",
        "-w"
    ],
    capture_output=True,
    text=True,
    check=True
).stdout.rstrip("\n")

if db_password is None:
    db_password = getpass("Database password: ")
connection = pymysql.connect(
    host="127.0.0.1",
    port=3306,
    user="cricket_pipeline",
    password=db_password,
    database="cricket_analysis",
    autocommit=False
)

try:
    with connection.cursor() as cursor:

        for match_file in match_files:

            match_id = match_file.stem
            raw_data = match_file.read_bytes()

            # 3. Calculate the file fingerprint
            file_hash = hashlib.sha256(raw_data).hexdigest()

            # 4. Check the previous fingerprint
            cursor.execute(
                "SELECT file_hash FROM match_sync WHERE match_id = %s",
                (match_id,)
            )

            previous = cursor.fetchone()

            if previous and previous[0] == file_hash:
                print("Unchanged match:", match_id)
                continue

            # 5. Read the JSON
            match = json.loads(raw_data)
            info = match["info"]

            try:
                # 6. Insert or update the match
                cursor.execute(
                    """
                    INSERT INTO matches
                    (match_id, match_date, team1, team2, venue)
                    VALUES (%s, %s, %s, %s, %s)
                    ON DUPLICATE KEY UPDATE
                        match_date = VALUES(match_date),
                        team1 = VALUES(team1),
                        team2 = VALUES(team2),
                        venue = VALUES(venue)
                    """,
                    (
                        match_id,
                        info["dates"][0],
                        info["teams"][0],
                        info["teams"][1],
                        info.get("venue")
                    )
                )

                # 7. Remove old delivery and innings
                # records for this match
                cursor.execute(
                    "DELETE FROM deliveries WHERE match_id = %s",
                    (match_id,)
                )

                cursor.execute(
                    "DELETE FROM innings WHERE match_id = %s",
                    (match_id,)
                )

                rows = []

                # 8. Process innings, overs and balls
                for innings_no, innings in enumerate(
                    match["innings"], start=1
                ):
                    cursor.execute(
                        """
                        INSERT INTO innings
                        (match_id, innings_number, batting_team)
                        VALUES (%s, %s, %s)
                        """,
                        (match_id, innings_no, innings["team"])
                    )

                    for over in innings.get("overs", []):
                        for delivery_no, ball in enumerate(
                            over["deliveries"], start=1
                        ):
                            rows.append((
                                match_id,
                                innings_no,
                                over["over"],
                                delivery_no,
                                ball["batter"],
                                ball["bowler"],
                                ball["runs"]["batter"],
                                ball["runs"]["extras"],
                                ball["runs"]["total"]
                            ))

                # 9. Insert the new delivery records
                if rows:
                    cursor.executemany(
                        """
                        INSERT INTO deliveries
                        (match_id, innings_number,
                         over_number, delivery_number,
                         batter, bowler, batter_runs,
                         extras, total_runs)
                        VALUES (%s, %s, %s, %s, %s,
                                %s, %s, %s, %s)
                        """,
                        rows
                    )

                # 10. Save the successful fingerprint
                cursor.execute(
                    """
                    INSERT INTO match_sync
                    (match_id, file_hash)
                    VALUES (%s, %s)
                    ON DUPLICATE KEY UPDATE
                        file_hash = VALUES(file_hash)
                    """,
                    (match_id, file_hash)
                )

                connection.commit()
                print("Match synchronised:", match_id)
                print("Deliveries:", len(rows))

            except Exception:
                connection.rollback()
                raise

finally:
    connection.close()
