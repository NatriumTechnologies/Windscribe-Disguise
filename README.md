# VPN Calculator Disguise

Disguise **Windscribe VPN** as a working classic iOS Calculator on Linux. It opens as a normal calculator, melts smoothly into the real Windscribe app at the exact same window position when you click the gear icon, shows a disguised VPN status tray icon with your current IP on hover, and replaces connection alerts with calculator notifications.

<p align="center">
  <img src="assets/showcase.gif" alt="VPN Calculator Disguise Showcase" width="100%">
</p>

> **[Watch the full 1080p60 showcase video with audio (`assets/showcase.mp4`)](https://github.com/NatriumTechnologies/vpn-calculator-disguise/blob/main/assets/showcase.mp4)**

---

## Features

- **Working Classic iOS Calculator:** Flat square dark grey layout (`350 x 596`, matching extended Windscribe dimensions) with keyboard support, history view, comma formatting, and `240ms` flash-and-fade button animations.
- **Liquid Melt Reveal:** Click the **Settings gear cog** in the top-right corner or press `Ctrl+Shift+W` to melt Calculator top-to-bottom and reveal the real Windscribe window in the exact same spot.
- **Zero-Flash Placement:** On KDE Plasma Wayland, uses a synchronous KWin `windowAdded` hook and D-Bus callback (`org.calc.VpnLauncher`) so Windscribe snaps directly behind Calculator before its first frame draws. On X11, falls back automatically to `xdotool`.
- **Disguised System Tray Icon:** Shows a Calculator icon in your tray with a subtle green checkmark when connected (gray dot when off) and a hover tooltip reading `Using calculator from: <VPN IP>`.
- **Stealth Notifications:** Runs a lightweight `systemd` user service that sends `Calculator: Memory stored (M+)` on connect and `Memory cleared (MC)` on disconnect, and automatically mutes native `Windscribe2` popups on KDE Plasma 6.
- **5-Minute Auto-Reset:** Minimizing or hiding the window for 5+ minutes automatically resets back to the standard Calculator view.

---

## One-Line Install (Debian / Ubuntu / Kali)

```bash
curl -fsSL https://raw.githubusercontent.com/NatriumTechnologies/vpn-calculator-disguise/main/install.sh | bash
```

The installer automatically:
1. Detects your display server (**Wayland** or **X11**) and desktop environment (**KDE Plasma**, **GNOME**, **XFCE**, etc.).
2. Installs any missing APT dependencies (`python3-pyqt6`, `libnotify-bin`, `xdotool` on X11, `qdbus-qt6` on KDE).
3. Installs `calc-vpn-launcher` and `windscribe-calc-notify` into `~/.local/bin/`.
4. Overrides your user `windscribe.desktop` launcher so searching **Calculator** opens the disguise under a single taskbar icon.
5. Enables the disguised notification service (`windscribe-calc-notify.service`) and mutes native `Windscribe2` popups on KDE Plasma 6.

### Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/NatriumTechnologies/vpn-calculator-disguise/main/uninstall.sh | bash
```

---

## Desktop & Display Server Compatibility

| Environment | Window Drag | Zero-Flash Position Sync | Liquid Melt | Tray Icon & IP Tooltip | Disguised Notifications |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **KDE Plasma 6 (Wayland)** | Native (`startSystemMove`) | KWin 6 Script + D-Bus | Full | Full | Auto-muted native popups |
| **KDE Plasma 5 / 6 (X11)** | Native + X11 fallback | KWin / `xdotool` | Full | Full | Full* |
| **XFCE / Mint / Ubuntu (X11)** | Native + X11 fallback | `xdotool` | Full | Full | Full* |
| **GNOME (Wayland)** | Native (`startSystemMove`) | Compositor-managed | Full | Requires AppIndicator ext. | Full* |

*\*On non-KDE desktops, open **Windscribe -> Preferences -> General** and turn **Show Notifications** off so only the disguised Calculator notifications appear.*

---

## Requirements

- [Windscribe for Linux](https://windscribe.com/download) (`/opt/windscribe/Windscribe` and `windscribe-cli`)
- Debian, Ubuntu, Kali Linux, or any APT-based distro (`python3`, `python3-pyqt6`, `libnotify-bin`)

## License

[MIT](LICENSE)
