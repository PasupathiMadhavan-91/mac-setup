#!/bin/bash
# Safely clears user caches & logs. Close apps (esp. browsers) first.
# Usage: ./clean-cache.sh          → preview only (nothing deleted)
#        ./clean-cache.sh --run    → actually clean
export PATH="/opt/homebrew/bin:$PATH"
RUN=false; [ "$1" = "--run" ] && RUN=true

TARGETS=(
  "$HOME/Library/Caches"          # app caches (rebuilt automatically)
  "$HOME/Library/Logs"            # app logs
  "$HOME/.npm/_cacache"           # npm download cache
  "$HOME/Library/Caches/pip"      # pip download cache
)

echo "== Space used now =="
for t in "${TARGETS[@]}"; do [ -d "$t" ] && du -sh "$t" 2>/dev/null; done
command -v brew >/dev/null && echo "$(du -sh "$(brew --cache)" 2>/dev/null | cut -f1)	Homebrew downloads"

if ! $RUN; then
  echo; echo "Preview only. Run with --run to clean (quit apps first)."; exit 0
fi

before=$(df -k / | awk 'NR==2{print $4}')
for t in "${TARGETS[@]}"; do
  [ -d "$t" ] && find "$t" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null
done
command -v brew >/dev/null && brew cleanup --prune=all -s >/dev/null 2>&1
after=$(df -k / | awk 'NR==2{print $4}')
echo; echo "✅ Freed about $(( (after - before) / 1024 )) MB"
