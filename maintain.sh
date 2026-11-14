#!/bin/bash
# Weekly maintenance: updates, cleanup, and a quick health report.
cd "$(dirname "$0")"
echo "== Homebrew update & cleanup =="
if command -v brew >/dev/null 2>&1; then
  brew update && brew upgrade && brew cleanup --prune=30 && brew doctor
  brew bundle dump --file=Brewfile.current --force   # snapshot of what's actually installed
fi

echo; echo "== macOS updates available =="
softwareupdate --list 2>&1 | tail -n +3

echo; echo "== Disk =="
df -h / | tail -1

echo; echo "== Biggest folders in home =="
du -sh ~/* ~/Library/Caches 2>/dev/null | sort -rh | head -10

echo; echo "== Memory pressure =="
memory_pressure | tail -1
echo "✅ Done. Tip: restart once a week."
