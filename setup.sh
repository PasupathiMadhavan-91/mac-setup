#!/bin/bash
# Run after a fresh Mac reset (or anytime) to install everything in the Brewfile.
set -e
cd "$(dirname "$0")"

if ! xcode-select -p >/dev/null 2>&1; then
  echo "Installing Command Line Tools — click Install in the dialog, then re-run this script."
  xcode-select --install; exit 0
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "Installing Homebrew (will ask for your password)..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

brew bundle --file=Brewfile
echo "✅ Setup complete."
