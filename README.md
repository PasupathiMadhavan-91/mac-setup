# mac-setup

Small scripts that keep this Mac updated, clean, and easy to rebuild after a reset.

## Quick start

| I want to… | Do this |
|---|---|
| Update apps and see a health report | Double-click **Mac Update** on the Desktop |
| Free up space from caches and logs | Double-click **Mac Cleanup** on the Desktop |
| Set up a fresh Mac | `./setup.sh`, then `./install-desktop.sh` |

## Folder layout

```
mac-setup/
├── desktop/
│   ├── Mac Update.command    double-click launcher → maintain.sh
│   └── Mac Cleanup.command   double-click launcher → pick apps to close, then clean-cache.sh, then empty Trash
├── icons/
│   ├── update.png            blue 🔄 icon for Mac Update
│   ├── cleanup.png           green 🧹 icon for Mac Cleanup
│   └── apply-icons.js        puts the icons on the Desktop launchers
├── Brewfile                  the apps and tools you WANT installed (edit this)
├── Brewfile.current          snapshot of what IS installed (written by maintain.sh)
├── setup.sh                  installs everything on a fresh Mac
├── maintain.sh               updates + health report
├── clean-cache.sh            clears caches and logs
└── install-desktop.sh        puts the launchers on the Desktop
```

---

## What each file does

### 🔄 Mac Update (`desktop/Mac Update.command`)
A double-click launcher for `maintain.sh`.
- Opens a Terminal window and waits for you to press **Enter**. Close the window to cancel.
- Runs `maintain.sh` (see below).
- Waits for **Enter** again before closing, so you can read the results.

**Changes your Mac:** yes. It upgrades Homebrew apps.
**Deletes anything:** only old Homebrew versions that are more than 30 days old.

### 🧹 Mac Cleanup (`desktop/Mac Cleanup.command`)
A double-click launcher that frees up disk space in five steps. **Each step asks you first.**
1. **Close apps:** shows a **numbered list** of every open app except Terminal and Finder, which always stay open. You choose:
   - **numbers** separated by spaces (e.g. `1 3 4`) to close only those apps
   - **`a`** to close **all** of them
   - **Enter** to skip this step

   Each chosen app is closed **one at a time**:
   - **Normal quit first.** This is the same as pressing ⌘Q, so the app can ask you to save. The script waits up to 15 seconds.
   - **Force quit if needed.** If the app is still open, the script asks *"Force quit …? (y/N)"*. If you say `y`, it sends a polite stop signal, waits 3 seconds, then forces the app to close. ⚠️ Unsaved work in that app is lost.

   Apps hold on to their cache files while they are running, so closing them first lets more space be freed.
2. **Preview:** shows how much space the caches and logs are using. Nothing is deleted yet.
3. **Clean:** if you type `y`, it runs `clean-cache.sh --run` and shows how much space was freed.
4. **Empty Trash:** shows how many items are in the Trash and asks `y/N`. Only `y` empties it; anything else leaves it alone. Skipped if the Trash is already empty.
5. **Quit Terminal:** Terminal can't be closed in step 1 because the cleanup runs inside it, so at the very end it asks `y/N` whether to quit Terminal too.

**Changes your Mac:** it closes only the apps you pick, and deletes cache and log files only after you type `y`, and empties the Trash only after a separate `y`.
⚠️ If you pick VS Code, Chrome or another app with open work, save first.

### `maintain.sh`: updates and health report
1. **Homebrew:** `brew update` → `brew upgrade` (upgrades every installed app and tool) → `brew cleanup --prune=30` (removes old versions) → `brew doctor` (checks for problems). Then it saves a list of everything installed to `Brewfile.current`.
2. **macOS updates:** lists the system updates that are available. It **does not install** them. Install them from System Settings → General → Software Update.
3. **Disk:** shows how much free space is left on the main drive.
4. **Biggest folders:** the 10 largest folders in your home folder.
5. **Memory pressure:** whether the Mac has enough RAM free.

### `clean-cache.sh`: clears caches and logs
- `./clean-cache.sh`: **preview only.** Shows the sizes and deletes nothing.
- `./clean-cache.sh --run`: deletes the contents of:
  - `~/Library/Caches`: app caches (apps rebuild these automatically)
  - `~/Library/Logs`: app log files
  - `~/.npm/_cacache`: npm download cache
  - `~/Library/Caches/pip`: pip download cache
  - Homebrew's download cache (`brew cleanup --prune=all`)
- It only deletes temporary files. It never touches documents, photos, settings or app data.
- After a cleanup, apps may open a little slower the first time while they rebuild their caches. That is normal.

### `setup.sh`: set up a fresh Mac
Run this after a Mac reset, or any time you want to install what's missing.
1. Installs Apple's **Command Line Tools** if they're missing. Click Install in the window that pops up, then run the script again.
2. Installs **Homebrew** if it's missing. It will ask for your Mac password.
3. Installs everything listed in `Brewfile`.

### `Brewfile`: your app list
A plain list of the apps and tools you want on this Mac. Add or remove lines here, then run `./setup.sh`. It currently includes git, node, python, mas, VS Code, Rectangle, Stats, AppCleaner and Google Chrome.

### `Brewfile.current`: what's installed right now
`maintain.sh` writes this file automatically. Compare it with `Brewfile` to spot apps you installed but never added to your list.

### `install-desktop.sh`: puts the launchers back on the Desktop
Copies **Mac Update** and **Mac Cleanup** to the Desktop and applies their icons with `icons/apply-icons.js`. Run it once after `setup.sh` on a new Mac. Git doesn't store Finder icons, which is why the icons are saved as PNG files and applied by this script.

---

## Restoring on a new Mac

```bash
xcode-select --install                 # gives you git
git clone https://github.com/PasupathiMadhavan-91/mac-setup.git ~/Developer/mac-setup
cd ~/Developer/mac-setup
./setup.sh                             # installs Homebrew + apps
./install-desktop.sh                   # puts Mac Update / Mac Cleanup on the Desktop
```

## Suggested routine
- **Weekly:** Mac Update, then restart the Mac.
- **Monthly, or when disk space is low:** Mac Cleanup.
