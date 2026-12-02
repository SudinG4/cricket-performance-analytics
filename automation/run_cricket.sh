#!/bin/zsh
# Run the existing Cricsheet pipeline without changing its ETL code.
# Keep a dated CSV history and retry transient download failures.

set -u
cd "$HOME/cricket-analysis" || exit 1

started=$(date '+%Y-%m-%d %H:%M:%S%z')
printf '[%s] Pipeline started\n' "$started"

out_file=$(/usr/bin/mktemp)
err_file=$(/usr/bin/mktemp)
trap '/bin/rm -f "$out_file" "$err_file"' EXIT

attempt=0
status=FAILED
reason=UNKNOWN

while (( attempt < 3 )); do
    (( attempt++ ))
    : > "$out_file"
    : > "$err_file"
    printf '[%s] Attempt %s of 3\n' "$(date '+%Y-%m-%d %H:%M:%S%z')" "$attempt"

    ./.venv/bin/python ./fetch_cricket.py > "$out_file" 2> "$err_file"
    exit_code=$?

    /bin/cat "$out_file"
    if [[ -s "$err_file" ]]; then
        printf '[%s] Attempt %s stderr:\n' "$(date '+%Y-%m-%d %H:%M:%S%z')" "$attempt" >&2
        /bin/cat "$err_file" >&2
    fi

    if (( exit_code == 0 )) && /usr/bin/grep -q 'Cricket data pipeline completed successfully!' "$out_file"; then
        status=SUCCESS
        reason=NONE
        break
    fi

    if /usr/bin/grep -Eqi 'NameResolutionError|ConnectionError|ConnectTimeout|ReadTimeout|Temporary failure in name resolution' "$err_file"; then
        reason=NETWORK_ERROR
    else
        reason="EXIT_${exit_code}_OR_MISSING_SUCCESS_MESSAGE"
    fi

    # Retry only when a network error occurred before database synchronisation.
    if [[ "$reason" == NETWORK_ERROR ]] && (( attempt < 3 )) && \
       ! /usr/bin/grep -q 'Starting database synchronisation...' "$out_file"; then
        delay=$(( attempt * 20 ))
        printf '[%s] Network error; retrying in %s seconds\n' "$(date '+%Y-%m-%d %H:%M:%S%z')" "$delay"
        /bin/sleep "$delay"
    else
        break
    fi
done

new=$(/usr/bin/awk -F ': ' '/^New matches: [0-9]+$/ {n=$2} END {print n}' "$out_file")
updated=$(/usr/bin/awk -F ': ' '/^Updated matches: [0-9]+$/ {n=$2} END {print n}' "$out_file")
unchanged=$(/usr/bin/awk -F ': ' '/^Unchanged matches: [0-9]+$/ {n=$2} END {print n}' "$out_file")
finished=$(date '+%Y-%m-%d %H:%M:%S%z')

history='pipeline-history.csv'
if [[ ! -f "$history" ]]; then
    printf 'started,finished,status,attempts,new,updated,unchanged,reason\n' > "$history"
fi
printf '%s,%s,%s,%s,%s,%s,%s,%s\n' \
    "$started" "$finished" "$status" "$attempt" \
    "$new" "$updated" "$unchanged" "$reason" >> "$history"

printf '[%s] Finished: %s | new=%s updated=%s unchanged=%s | attempts=%s\n' \
    "$finished" "$status" "$new" "$updated" "$unchanged" "$attempt"

if [[ "$status" == SUCCESS ]]; then
    exit 0
else
    exit 1
fi
