#!/bin/bash
# Copies the Mac Update / Mac Cleanup launchers to the Desktop and applies their icons.
cd "$(dirname "$0")"
cp desktop/*.command ~/Desktop/ && chmod +x ~/Desktop/Mac\ *.command
osascript -l JavaScript icons/apply-icons.js
