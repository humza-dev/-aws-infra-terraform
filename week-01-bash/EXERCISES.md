# Week 1 — Bash Fluency

Goal: Write any 30-line script from scratch without Google.

---

## Core Concepts

### Safety header (always)
```bash
#!/usr/bin/env bash
set -euo pipefail
trap 'echo "error on line $LINENO" >&2' ERR
```
- `-e` exit on error
- `-u` error on unset variable
- `-o pipefail` fail pipeline if any stage fails

### Special vars
| Var | Meaning |
|---|---|
| `$0` | Script name |
| `$1, $2...` | Positional args |
| `$#` | Number of args |
| `$@` | All args as separate items |
| `$?` | Exit code of last command |

### Default value operators
```bash
"${var:-default}"    # use default if unset/empty
"${var-default}"     # use default if unset (allow empty)
"${var:=default}"    # same as :- but also assigns
"${var:?error}"      # exit with error if unset
```

### Quoting
- Single quotes `'...'` — literal, no expansion
- Double quotes `"..."` — expands variables
- `$(cmd)` — command substitution (never use backticks)

### Test operators
**Numeric:** `-eq -ne -lt -le -gt -ge`
**String:** `=` `!=` `-z` (empty) `-n` (not empty)
**File:** `-f` (file) `-d` (dir) `-e` (exists) `-r -w -x` `-s` (non-empty)
**Combine:** `[ A ] && [ B ]`, `[ A ] || [ B ]`, `! [ A ]`

### `[ ]` vs `[[ ]]`
- `[ ]` — POSIX, portable to /bin/sh
- `[[ ]]` — bash keyword, regex `=~`, safer string handling, `&&` inside

### Redirection
```bash
cmd > file        # stdout → file
cmd >> file       # stdout → file (append)
cmd 2> err.txt    # stderr → file
cmd > out 2>&1    # stdout AND stderr
cmd 2>/dev/null   # silence errors
echo "err" >&2    # write to stderr
```
**No space between `2` and `>`.**

---

## Exercises

### 1. `hello.sh` — Arg validation
```bash
#!/usr/bin/env bash
set -euo pipefail

name="${1:?Usage: $0 <name>}"
echo "Hello, $name!"
echo "Today: $(date +%Y-%m-%d)"
```

### 2. `check-url.sh` — HTTP status
```bash
#!/usr/bin/env bash
set -euo pipefail

url="${1:?Usage: $0 <url>}"
status=$(curl -s -o /dev/null -w "%{http_code}" "$url")

if [ "$status" -eq 200 ]; then
    echo "UP: $url ($status)"
    exit 0
else
    echo "DOWN: $url ($status)" >&2
    exit 1
fi
```

### 3. `disk-check.sh` — Alert >80%
```bash
#!/usr/bin/env bash
set -euo pipefail

THRESHOLD=80
exit_code=0

df -hP | tail -n +2 | grep -v -E 'tmpfs|devtmpfs' | while read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
    mount=$(echo "$line" | awk '{print $6}')
    if [ "$usage" -gt "$THRESHOLD" ]; then
        echo "WARNING: $mount is ${usage}% full"
        exit_code=1
    fi
done

exit $exit_code
```

### 4. `file-check.sh` — Loop over `$@`
- Iterate over all args
- Print `EXISTS:` or `MISSING:` per file
- Summary at end + exit code

### 5. `age-check.sh` — if/elif/else
- Take age, print Child/Teen/Adult/Senior

### 6. `log-parser.sh` — 5xx by endpoint
```bash
awk '$9 ~ /^5[0-9][0-9]$/ {count[$7]++} END {for (u in count) print count[u], u}' access.log | sort -rn
```

### 7. `container-restart.sh`
```bash
#!/usr/bin/env bash
set -euo pipefail

CONTAINER="${1:?Usage: $0 <container_name>}"

if ! docker ps --format '{{.Names}}' | grep -q "^${CONTAINER}$"; then
    echo "Container $CONTAINER not running, starting..."
    docker start "$CONTAINER"
else
    echo "Container $CONTAINER is running"
fi
```

### 8. `backup-s3.sh`
```bash
#!/usr/bin/env bash
set -euo pipefail

SOURCE="${1:?source dir required}"
BUCKET="${2:?bucket required}"
DATE=$(date +%Y-%m-%d)
FILE="backup-${DATE}.tar.gz"

tar -czf "/tmp/$FILE" "$SOURCE"
aws s3 cp "/tmp/$FILE" "s3://${BUCKET}/${FILE}"
rm "/tmp/$FILE"
echo "Backup: s3://${BUCKET}/${FILE}"
```

---

## Drill Q&A

**Q:** What does `set -euo pipefail` do?
A: `-e` exit on error, `-u` error on unset var, `pipefail` catch pipe failures.

**Q:** Why `${1:-}` instead of `$1`?
A: With `set -u`, unset `$1` crashes the script. `:-` gives empty default.

**Q:** What does `>&2` do?
A: Redirect stdout to stderr (file descriptor 2). Errors should never go to stdout.

**Q:** `[ ]` vs `[[ ]]`?
A: `[ ]` POSIX, portable. `[[ ]]` bash keyword — regex, safer strings, combined conditions.

**Q:** Numeric vs string compare?
A: Numbers use `-gt -lt -eq`. Strings use `=` `!=`. Never mix.
