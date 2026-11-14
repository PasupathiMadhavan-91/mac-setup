#!/bin/bash
# Double-click to run: Homebrew + macOS update check + health report.
DIR="$HOME/Developer/mac-setup"
clear
echo "🔄 Mac Update"
read -p "Press Enter to start (or close this window to cancel)..."
echo
"$DIR/maintain.sh"
echo; read -p "All done. Press Enter to close."
