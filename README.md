# Emberveil

A lock-screen wallpaper for **KDE Plasma 6** with an amber clock, portrait and daily quote over a volcanic landscape. The layout stacks vertically on narrow displays.

![Emberveil on the idle lock screen](preview.png)

**What appears on Win + L?** Emberveil draws the idle screen. Moving your mouse or typing brings up KDE’s standard unlock prompt. The custom password bar and power buttons run only in the interactive preview.

## Quick start

Tested on Arch Linux with Plasma 6.8.4. You’ll need Python 3, PySide6 and KDE’s KConfig and KPackage tools. The compatibility checks use Arch’s greeter and desktop shell paths.

```bash
git clone https://github.com/Kanishkchahar/emberveil.git
cd emberveil
./install.sh check
./install.sh preview
```

To apply the idle wallpaper, run `./install.sh install` as your desktop user. No sudo is needed. Run `./install.sh uninstall` to restore the previous settings.

## Interactive preview

Run `./install.sh preview` to open a separate desktop window. Click the clock to toggle 12/24 hours, the quote to cycle it, or the portrait to focus the field. Type sample text to see the SDDM mask shapes, amber outline, reveal and clear controls, and animated arrow. The eye reveals the sample for five seconds. Ctrl+Backspace clears the field. Esc cancels a pending power confirmation, clears the input or closes the window when the field is empty. Mouse movement leaves the form in place.

Enter and the arrow simulate submission and clear the field. The sleep, reboot and shutdown buttons only demonstrate the interface. They never perform system actions. The keyboard layout label appears when Plasma supplies a layout name.

![Interactive preview](interactive-preview.png)

Use sample text only. This window uses Plasma’s password field and button from a temporary copy of its QML. Submission clears the sample and shows feedback locally. The preview has no authentication backend and cannot lock or unlock a session. The interactive layout is never installed by any command here.

## Commands

| Command | Effect |
| --- | --- |
| `./install.sh preview` | Open the interactive preview with sample input. Press Esc to close. The session stays unlocked. |
| `./install.sh check` | Check Plasma 6, the clock setting and the Qt Quick scene in software rendering. |
| `./install.sh install` | Back up current settings, copy the plugin and select it for the next lock. |
| `./install.sh status` | Show the package, backup and current settings. |
| `./install.sh update` | Reapply the local project while retaining the original backup. |
| `./install.sh uninstall` | Restore the two managed keys, preserving unrelated changes, then remove the installed plugin. |
| `./test.sh` | Run installation, update, removal and rendering checks in a temporary home. |

## How it works

Emberveil keeps the original Caelestia plugin ID and backup directory so existing installations can update and uninstall safely. The package is copied to `~/.local/share/plasma/wallpapers/io.github.kanishkchahar.caelestia.lock`. You can move the source directory after installation. The only changed keys in `~/.config/kscreenlockerrc` are `[Greeter] WallpaperPlugin` and `[Greeter][LnF][General] alwaysShowClock`. Disabling Plasma's clock avoids displaying two clocks. Backups are in `~/.local/state/caelestia-lockscreen/` under the standard XDG paths. The original image settings stay in place.

KDE upgrades normally leave the user package alone. If an upgrade resets the wallpaper, run `./install.sh update`. If Plasma changes its wallpaper API, uninstall and check compatibility before reapplying. You can also select Image and restore the clock in System Settings → Screen Locking → Appearance. No desktop shell files, authentication settings, shortcuts, or SDDM files are modified.

## Personalize

Edit `package/contents/ui/Scene.qml` to set `twelveHour`, `reducedMotion`, `showQuote` or the account label. The default label uses your home directory name. The date selects one quote per local calendar day from `Quotes.js`. The artwork and font live in `package/contents/ui/assets/`. Run `python3 render.py preview` to preview the idle wallpaper, then `./install.sh update` to apply your edits.

## Credits

Emberveil adapts artwork and components from [Caelestia SDDM](https://github.com/Kanishkchahar/caelestia-sddm). See the [project license](LICENSE) and the [Google Sans Flex license](package/contents/ui/assets/google-sans-flex/LICENSE).
