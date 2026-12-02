
import json
from io import BytesIO
from pathlib import Path
from zipfile import ZipFile
import subprocess
import sys

import requests

# 1. Cricket dataset URL
url = "https://cricsheet.org/downloads/t20s_male_json.zip"

# 2. Folder to save the files
folder = Path(__file__).resolve().parent / "data" / "t20i" / "raw"
folder.mkdir(parents=True, exist_ok=True)

# 3. Download data
print("Downloading cricket data...")

response = requests.get(url, timeout=60)
response.raise_for_status()


# 4. Extract JSON files
with ZipFile(BytesIO(response.content)) as archive:

    match_files = [
        name for name in archive.namelist()
        if name.endswith(".json")
    ]

    if not match_files:
        raise ValueError("No JSON match files found.")

    new_matches = 0
    updated_matches = 0
    unchanged_matches = 0

    for name in match_files:

        filename = Path(name).name
        file_path = folder / filename
        new_data = archive.read(name)

        if not file_path.exists():
            file_path.write_bytes(new_data)
            new_matches += 1

        elif file_path.read_bytes() != new_data:
            file_path.write_bytes(new_data)
            updated_matches += 1

        else:
            unchanged_matches += 1

    print("New matches:", new_matches)
    print("Updated matches:", updated_matches)
    print("Unchanged matches:", unchanged_matches)


# Run database synchronisation after fetching cricket data
print("Starting database synchronisation...")

subprocess.run(
    [
        sys.executable,
        str(Path(__file__).resolve().parent / "load_deliveries.py")
    ],
    check=True
)

print("Cricket data pipeline completed successfully!")


