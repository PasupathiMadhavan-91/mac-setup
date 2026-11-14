#!/bin/bash
# Double-click to run: pick open apps to close (normal quit first, force quit
# if needed), preview cache/log usage, clean after you confirm, then
# optionally empty the Trash.
DIR="$HOME/Developer/mac-setup"
KEEP="Terminal|Finder"   # apps that are never closed (this window needs Terminal)
WAIT=15                  # seconds to wait for a normal quit before offering force quit
clear
echo "🧹 Mac Cleanup"
echo

is_running() { [ "$(osascript -e "application id \"$1\" is running" 2>/dev/null)" = "true" ]; }

app_pid() {   # process ID of the app; System Events first, lsappinfo as backup
  local pid
  pid=$(osascript -e "tell application \"System Events\" to get unix id of first application process whose bundle identifier is \"$1\"" 2>/dev/null)
  [ -z "$pid" ] && pid=$(lsappinfo info -only pid -app "$1" 2>/dev/null | grep -Eo '[0-9]+' | head -1)
  echo "$pid"
}

close_app() {   # $1 = bundle id, $2 = name
  local id="$1" name="$2"
  printf "  Closing %s ... " "$name"
  osascript -e "tell application id \"$id\" to quit" >/dev/null 2>&1
  for i in $(seq 1 $WAIT); do
    is_running "$id" || { echo "✅ closed"; return; }
    sleep 1
  done
  echo "⚠️  did not close in ${WAIT}s (it may be showing a Save dialog)."
  read -p "     Force quit $name? Unsaved work in it will be lost. (y/N): " fq </dev/tty
  if [ "$fq" = "y" ] || [ "$fq" = "Y" ]; then
    pid=$(app_pid "$id")
    if [ -n "$pid" ]; then
      kill -TERM "$pid" 2>/dev/null; sleep 3
      is_running "$id" && kill -KILL "$pid" 2>/dev/null; sleep 1
    fi
    if is_running "$id"; then echo "     ❌ could not force quit $name"; else echo "     ✅ force quit"; fi
  else
    echo "     Left open."
  fi
}

# ---- Step 1: choose apps to close ----
IDS=(); NAMES=()
while IFS='|' read -r id name; do
  [ -z "$id" ] && continue
  echo "$name" | grep -Eqx "$KEEP" && continue
  IDS+=("$id"); NAMES+=("$name")
done < <(osascript -e 'tell application "System Events"
  set out to ""
  repeat with p in (every application process whose background only is false)
    set out to out & (bundle identifier of p) & "|" & (displayed name of p) & linefeed
  end repeat
  return out
end tell' 2>/dev/null)

if [ ${#IDS[@]} -gt 0 ]; then
  echo "== Open apps =="
  for i in "${!NAMES[@]}"; do printf "  %2d) %s\n" $((i+1)) "${NAMES[$i]}"; done
  echo
  echo "(Terminal stays open while the cleanup runs; you can quit it at the end.)"
  echo "Closing apps lets their caches be cleared fully."
  echo "Each app is first asked to quit normally (it can ask you to save)."
  echo "If it doesn't close, you'll be asked before it is force quit."
  echo
  echo "  • Type numbers separated by spaces to close those apps (e.g. 1 3 4)"
  echo "  • Type a to close ALL apps"
  echo "  • Press Enter to skip"
  read -p "Your choice: " choice
  echo

  PICK=()
  if [ "$choice" = "a" ] || [ "$choice" = "A" ]; then
    for i in "${!IDS[@]}"; do PICK+=("$i"); done
  else
    for n in $choice; do
      if [[ "$n" =~ ^[0-9]+$ ]] && [ "$n" -ge 1 ] && [ "$n" -le ${#IDS[@]} ]; then
        PICK+=($((n-1)))
      else
        echo "  (ignoring '$n': not a number on the list)"
      fi
    done
  fi

  if [ ${#PICK[@]} -eq 0 ]; then
    echo "Skipped closing apps."
  else
    for i in "${PICK[@]}"; do close_app "${IDS[$i]}" "${NAMES[$i]}"; done
  fi
  echo
else
  echo "No open apps to close."; echo
fi

# ---- Step 2: preview ----
"$DIR/clean-cache.sh"
echo

# ---- Step 3: clean ----
read -p "Type y and press Enter to clean now (anything else cancels): " ans
if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
  echo; "$DIR/clean-cache.sh" --run
else
  echo "Cancelled. Nothing was deleted."
fi
echo

# ---- Step 4: empty the Trash ----
count=$(osascript -e 'tell application "Finder" to count items of trash' 2>/dev/null)
if [ -z "$count" ] || [ "$count" -eq 0 ] 2>/dev/null; then
  echo "🗑  Trash is already empty."
else
  echo "🗑  Trash has $count item(s). Emptying it deletes them permanently."
  read -p "Empty the Trash now? (y/N): " tr
  if [ "$tr" = "y" ] || [ "$tr" = "Y" ]; then
    if osascript -e 'tell application "Finder" to empty trash' >/dev/null 2>&1; then
      echo "✅ Trash emptied."
    else
      echo "❌ Could not empty the Trash (a file may be in use)."
    fi
  else
    echo "Trash left as is."
  fi
fi
echo
# ---- Last: Terminal (kept open until now because this cleanup runs inside it) ----
read -p "All done. Quit Terminal too? (y/N): " qt
if [ "$qt" = "y" ] || [ "$qt" = "Y" ]; then
  # quit after this script has exited, so Terminal doesn't warn about a running process
  nohup bash -c 'sleep 1; osascript -e "tell application \"Terminal\" to quit"' >/dev/null 2>&1 &
  disown
fi
exit 0
