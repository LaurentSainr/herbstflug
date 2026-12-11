#!/usr/bin/env bash
# Installs the sun-sync cron job (every 5 min).
set -euo pipefail
line='*/5 * * * * python3 "$HOME/.config/herbstluftwm/themes/sync.py" >/dev/null 2>&1'
( crontab -l 2>/dev/null | grep -v 'themes/sync.py'; echo "$line" ) | crontab -
echo "installed: $line"
