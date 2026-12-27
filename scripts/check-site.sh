#!/usr/bin/env bash
# WEB-T-1 — mytombrown.com is live and the Squishy Math page teaches the game (and, from 2.0, the Learning Center).
#
#   bash scripts/check-site.sh           # live: https://mytombrown.com/ answers 200,
#                                        #       /squishy-math/ carries 'How to play'
#   bash scripts/check-site.sh --local   # the files on disk carry the same text
#                                        #       (runs in the Pages workflow before deploy)
set -uo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
fails=0
red() { echo "FAIL: $*" >&2; fails=$((fails + 1)); }
if [[ "${1:-}" == "--local" ]]; then
  for p in index.html squishy-math/index.html squishy-words/index.html team-assist/index.html srt-stream-tester/index.html family-dinner-plans/index.html family-meal-planner/index.html satellite-surface-remote/index.html satellite-surface-remote/help/index.html satellite-surface-remote/android-beta/index.html sitemap.xml robots.txt one-more/index.html squishy-clock-town/index.html squishy-snack-stand/index.html family-chores/index.html recap/index.html file-sweep/index.html convert-to-png/index.html; do
    [[ -s "$root/$p" ]] || red "missing $p"
  done
  grep -q 'How to play' "$root/squishy-math/index.html" || red "squishy-math/index.html has no 'How to play'"
  grep -q 'The Learning Center' "$root/squishy-math/index.html" || red "squishy-math/index.html has no 'The Learning Center' (2.0)"
  grep -q 'How to play' "$root/squishy-words/index.html" || red "squishy-words/index.html has no 'How to play'"
  [[ "$(cat "$root/CNAME")" == "mytombrown.com" ]] || red "CNAME is not mytombrown.com"
else
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 https://mytombrown.com/)
  [[ "$code" == "200" ]] || red "https://mytombrown.com/ answered $code (DNS or Pages not live yet)"
  # Read the page once: piping curl into grep -q fails under pipefail when grep stops early.
  page=$(curl -s --max-time 20 https://mytombrown.com/squishy-math/)
  if grep -q 'How to play' <<<"$page"; then
    echo "ok: /squishy-math/ carries 'How to play'"
  else
    red "https://mytombrown.com/squishy-math/ has no 'How to play'"
  fi
  if grep -q 'The Learning Center' <<<"$page"; then
    echo "ok: /squishy-math/ carries 'The Learning Center' (2.0)"
  else
    red "https://mytombrown.com/squishy-math/ has no 'The Learning Center' (2.0)"
  fi
fi
if (( fails == 0 )); then echo "PASS WEB-T-1 ($(date -u +%Y-%m-%dT%H:%M:%SZ))"; exit 0; fi
exit 1
