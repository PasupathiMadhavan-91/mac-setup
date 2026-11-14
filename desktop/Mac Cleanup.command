#!/bin/bash
# Double-click to run: quit open apps one by one, preview cache/log usage,
# then clean after you confirm.
DIR="$HOME/Developer/mac-setup"
KEEP="Terminal|Finder"   # apps that are never closed (this window needs Terminal)
clear
echo "🧹 Mac Cleanup"
echo

# ---- Step 1: close open apps one by one ----
# one line per app: "bundle-id|App Name"
apps=$(osascript -e 'tell application "System Events"
  set out to ""
  repeat with p in (every application process whose background only is false)
    set out to out & (bundle identifier of p) & "|" & (name of p) & linefeed
  end repeat
  return out
end tell' 2>/dev/null | grep -v '^$' | grep -Ev "\|($KEEP)$")

if [ -n "$apps" ]; then
  echo "== Open apps =="
  echo "$apps" | cut -d'|' -f2 | sed 's/^/  • /'
  echo
  echo "Closing them lets their caches be cleared fully."
  echo "Each app quits normally, so it will ask you to save unsaved work."
  read -p "Type y to close these apps (anything else skips this step): " ans
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    echo
    while IFS='|' read -r id app; do
      [ -z "$id" ] && continue
      printf "  Closing %-30s" "$app..."
      osascript -e "tell application id \"$id\" to quit" >/dev/null 2>&1
      # wait up to 15 seconds for it to close
      running=true
      for i in $(seq 1 15); do
        [ "$(osascript -e "application id \"$id\" is running" 2>/dev/null)" = "true" ] || { running=false; break; }
        sleep 1
      done
      if $running; then echo "⚠️  still open (maybe waiting for you to save)"; else echo "✅"; fi
    done <<< "$apps"
  else
    echo "Skipped closing apps."
  fi
  echo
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
echo; read -p "Press Enter to close."
