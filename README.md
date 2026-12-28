# Emberveil

A lock-screen wallpaper for **KDE Plasma 6** with an amber clock, portrait and daily quote over a volcanic landscape. The layout stacks vertically on narrow displays.

![Emberveil on the idle lock screen](preview.png)

**Win + L has two installation options.** The wallpaper keeps KDE’s normal unlock prompt. The optional interactive layout keeps the clock, portrait and custom password bar on screen when you move the mouse. KDE handles unlocking and supplies the available session actions.

## Quick start

Tested on Arch Linux with Plasma 6.8.4. You’ll need Python 3, PySide6 and KDE’s KConfig and KPackage tools. The interactive controls use the Material Symbols Rounded font. The compatibility checks use Arch’s greeter and desktop shell paths.

```bash
git clone https://github.com/Kanishkchahar/emberveil.git
cd emberveil
./install.sh check
./install.sh preview
```

To apply the idle wallpaper, run `./install.sh install` as your desktop user. No sudo is needed. Run `./install.sh uninstall` to restore the previous settings.

## Interactive Win + L layout

Run `./install.sh live` as your desktop user. This local option targets the reviewed Plasma 6.8.4 QML files on Arch. The installer checks them and runs the greeter offscreen with an isolated D-Bus session before activation. No password is needed during setup. The next Win + L uses the interactive layout.

The bottom row contains **Switch User**, **Sleep**, **Reboot** and **Power off**. Unavailable actions appear dimmed. Switch User opens KDE’s session chooser. Sleep uses KDE’s suspend action. To reboot or power off, click the button twice within three seconds, then unlock with your password to open KDE’s confirmation dialog. Esc, a failed unlock or a timeout cancels the request.

The keyboard icon at the lower left toggles KDE’s virtual keyboard. On laptops the lower right shows the battery level and a lightning bolt when plugged in. On narrow screens the four session buttons move above these controls.

**Update risk.** Plasma bundles its lock screen with the desktop. This command copies the complete installed shell to `~/.local/share/plasma/shells/org.kde.plasma.desktop` and customizes only its lock-screen directory. This takes precedence over the system package for your account, including the desktop and panel files. Only the lock-screen appearance is customized. The installer leaves the system files, KDE authentication backend and SDDM unchanged.

- Before a Plasma upgrade, use `./install.sh restore` to remove the override. Run `./install.sh live` after the upgrade. Changed KDE lock-screen code requires review before reapplying.
- If Plasma has already updated, run `./install.sh status` and `./install.sh update`. If the compatibility check fails, run `./install.sh restore` before logging in again.
- `./install.sh restore` moves the local shell into `~/.local/share/emberveil/previous/`. It preserves your wallpaper settings and exposes the current system layout. `./install.sh uninstall` also removes the managed wallpaper and restores previous settings.
- If you need recovery from a text console, use Ctrl+Alt+F3, sign in and run `~/Setup/emberveil/install.sh restore` (adjust the path to your checkout). The change takes effect on the next greeter start. It does not unlock a running session.

## Interactive preview

Run `./install.sh preview` to open a separate desktop window. Click the clock to toggle 12/24 hours, the quote to cycle it, or the portrait to focus the field. Type sample text to see the SDDM mask shapes, amber outline, reveal and clear controls, and animated arrow. The eye reveals the sample for five seconds. Ctrl+Backspace clears the field. Esc cancels a pending power confirmation, clears the input or closes the window when the field is empty. Mouse movement leaves the form in place.

Enter and the arrow simulate submission and clear the field. All four buttons in the bottom row simulate actions in the preview. The keyboard layout label appears when Plasma supplies a layout name.

![Interactive preview](interactive-preview.png)

Use sample text only. This window uses Plasma’s password field and button from a temporary copy of its QML. Submission clears the sample and shows feedback locally. The preview has no authentication backend and cannot lock or unlock a session. The live installer uses KDE’s own unlock logic and excludes the simulated controls.

## Commands

| Command | Effect |
| --- | --- |
| `./install.sh preview` | Open the interactive preview with sample input. Press Esc to close. The session stays unlocked. |
| `./install.sh check` | Check Plasma 6, the clock setting and the Qt Quick scene in software rendering. |
| `./install.sh live` | Test and install the interactive layout for this account. |
| `./install.sh restore` | Return to KDE’s standard unlock layout. |
| `./install.sh install` | Back up current settings, copy the plugin and select it for the next lock. |
| `./install.sh status` | Show the package, backup and current settings. |
| `./install.sh update` | Refresh the active interactive layout, or the wallpaper if no override is active. |
| `./install.sh uninstall` | Restore the two managed keys, preserving unrelated changes, then remove the installed plugin. |
| `./test.sh` | Run installation, update, removal and rendering checks in a temporary home. |
| `./test-live.sh` | Check the interactive layout, test power buttons with a mock session and verify recovery in a temporary home. |

## Wallpaper installation

Emberveil keeps the original Caelestia plugin ID and backup directory so existing installations can update and uninstall safely. The package is copied to `~/.local/share/plasma/wallpapers/io.github.kanishkchahar.caelestia.lock`. You can move the source directory after installation. The only changed keys in `~/.config/kscreenlockerrc` are `[Greeter] WallpaperPlugin` and `[Greeter][LnF][General] alwaysShowClock`. Disabling Plasma's clock avoids displaying two clocks. Backups are in `~/.local/state/caelestia-lockscreen/` under the standard XDG paths. The original image settings stay in place.

KDE upgrades normally leave the user package alone. If an upgrade resets the wallpaper, run `./install.sh update`. If Plasma changes its wallpaper API, uninstall and check compatibility before reapplying. You can also select Image and restore the clock in System Settings → Screen Locking → Appearance. The wallpaper installer does not modify the desktop shell, authentication settings, shortcuts, or SDDM files.

## Personalize

Edit `package/contents/ui/Scene.qml` to set `twelveHour`, `reducedMotion`, `showQuote` or the account label. The default label uses your home directory name. The date selects one quote per local calendar day from `Quotes.js`. The artwork and font live in `package/contents/ui/assets/`. Run `python3 render.py preview` to preview the idle wallpaper, then `./install.sh update` to apply your edits.

## Credits

Emberveil adapts artwork and components from [Caelestia SDDM](https://github.com/Kanishkchahar/caelestia-sddm). See the [project license](LICENSE) and the [Google Sans Flex license](package/contents/ui/assets/google-sans-flex/LICENSE).
