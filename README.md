# calc-vpn

A sleek, fully functional **classic iOS-style Calculator** that disguises **Windscribe VPN** on Linux — complete with a smooth liquid-glass melt transition into the real Windscribe app at the exact same window position, a disguised VPN-status tray icon, and disguised connection notifications.

![calc-vpn Showcase](assets/showcase.gif)

> **[Watch the full 1080p60 showcase video with audio (`assets/showcase.mp4`)](https://github.com/NatriumTechnologies/calc-vpn/blob/main/assets/showcase.mp4)**

---

## Features

- **Real Working Calculator:** Classic old-iOS flat-square dark grey calculator (`350 × 596`, exact extended Windscribe dimensions) with keyboard support, history view, thousand-separator formatting, and `240ms` flash-and-fade click animations.
- **Liquid-Glass Melt Reveal:** Click the **Settings gear cog (`⚙`)** or press `Ctrl+Shift+W` to trigger a 60fps morphing liquid-glass melt that dissolves Calculator top-to-bottom to uncover the real **Windscribe** window pixel-aligned in place.
- **Zero-Flash Placement:** On KDE Plasma Wayland, uses a synchronous KWin `windowAdded` hook + D-Bus callback (`org.calc.VpnLauncher`) so Windscribe snaps directly behind Calculator before its first frame draws; on X11, automatically falls back to `xdotool` window placement.
- **Disguised System Tray Icon:** Displays an iOS-style Calculator tray icon with a subtle green checkmark when VPN is connected (gray dot when off) and hover tooltip `Using calculator from: <VPN IP>`.
- **Disguised Notifications:** Background `systemd` user service sends `Calculator — Memory stored (M+)` on connect and `Memory cleared (MC)` on disconnect (and automatically mutes native `Windscribe2` popups on KDE Plasma 6).
- **5-Minute Auto-Reset:** Minimizing or hiding for 5+ minutes automatically resets the view back to the standard Calculator.

---

## One-Line Install (Debian / Ubuntu / Kali)

```bash
curl -fsSL https://raw.githubusercontent.com/NatriumTechnologies/calc-vpn/main/install.sh | bash
```

This automatically:
1. Detects your display server (**Wayland** vs **X11**) and desktop environment (**KDE Plasma**, **GNOME**, **XFCE**, etc.).
2. Installs any missing APT dependencies (`python3-pyqt6`, `libnotify-bin`, `xdotool` on X11, `qdbus-qt6` on KDE).
3. Installs `calc-vpn-launcher` & `windscribe-calc-notify` into `~/.local/bin/`.
4. Overrides your user `windscribe.desktop` launcher so searching **Calculator** opens the disguise under a single taskbar icon.
5. Enables the disguised notification service (`windscribe-calc-notify.service`) and mutes native `Windscribe2` popups on KDE Plasma 6.

### Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/NatriumTechnologies/calc-vpn/main/uninstall.sh | bash
```

---

## Desktop & Display Server Compatibility

| Environment | Window Drag | Zero-Flash Position Sync | Liquid Melt | Tray Icon & IP Tooltip | Disguised Notifications |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **KDE Plasma 6 (Wayland)** | Native (`startSystemMove`) | KWin 6 Script + D-Bus | Full | Full | Auto-muted native popups |
| **KDE Plasma 5 / 6 (X11)** | Native + X11 fallback | KWin / `xdotool` | Full | Full | Full |
| **XFCE / Mint / Ubuntu (X11)** | Native + X11 fallback | `xdotool` | Full | Full | Full* |
| **GNOME (Wayland)** | Native (`startSystemMove`) | Compositor-managed | Full | Requires AppIndicator ext. | Full* |

*\*On non-KDE desktops, open **Windscribe → Preferences → General** and toggle **Show Notifications** OFF so only the disguised Calculator notifications appear.*

---

## Requirements

- [Windscribe for Linux](https://windscribe.com/download) (`/opt/windscribe/Windscribe` & `windscribe-cli`)
- Debian, Ubuntu, Kali Linux, or any APT-based distro (`python3`, `python3-pyqt6`, `libnotify-bin`)

## License

[MIT](LICENSE)
