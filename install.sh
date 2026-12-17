#!/usr/bin/env bash
# One-line Debian / Ubuntu / Kali installer for Windscribe-Disguise
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/NatriumTechnologies/Windscribe-Disguise/main"
BIN_DIR="${HOME}/.local/bin"
APP_DIR="${HOME}/.local/share/applications"
SYSTEMD_DIR="${HOME}/.config/systemd/user"

info()  { printf "\033[1;36m[Windscribe-Disguise]\033[0m %s\n" "$*"; }
warn()  { printf "\033[1;33m[Windscribe-Disguise]\033[0m %s\n" "$*"; }
error() { printf "\033[1;31m[Windscribe-Disguise]\033[0m %s\n" "$*" >&2; }

SESSION_TYPE="${XDG_SESSION_TYPE:-x11}"
DESKTOP="${XDG_CURRENT_DESKTOP:-unknown}"
info "Detected session: ${SESSION_TYPE} | desktop: ${DESKTOP}"

# 1. Install missing Debian/Ubuntu/Kali dependencies
if command -v apt-get >/dev/null 2>&1; then
    PKGS=()
    command -v python3 >/dev/null 2>&1 || PKGS+=(python3)
    python3 -c "import PyQt6.QtWidgets, PyQt6.QtDBus" 2>/dev/null || PKGS+=(python3-pyqt6)
    command -v notify-send >/dev/null 2>&1 || PKGS+=(libnotify-bin)
    if [[ "$SESSION_TYPE" == "x11" ]]; then
        command -v xdotool >/dev/null 2>&1 || PKGS+=(xdotool)
    fi
    if [[ "${DESKTOP,,}" == *kde* ]]; then
        if ! command -v qdbus6 >/dev/null 2>&1 && ! command -v qdbus >/dev/null 2>&1; then
            PKGS+=(qdbus-qt6)
        fi
    fi

    if (( ${#PKGS[@]} > 0 )); then
        info "Installing dependencies via apt: ${PKGS[*]}"
        if [[ $EUID -eq 0 ]]; then
            apt-get update -qq && apt-get install -y "${PKGS[@]}"
        elif command -v sudo >/dev/null 2>&1; then
            sudo apt-get update -qq && sudo apt-get install -y "${PKGS[@]}"
        elif command -v pkexec >/dev/null 2>&1; then
            pkexec sh -c "apt-get update -qq && apt-get install -y ${PKGS[*]}"
        else
            error "Missing packages (${PKGS[*]}) and neither sudo nor pkexec is available."
            exit 1
        fi
    else
        info "All dependencies are already installed."
    fi
else
    warn "apt-get not found; make sure python3, PyQt6, libnotify-bin, and xdotool (on X11) are installed."
fi

# 2. Download or copy scripts into ~/.local/bin
mkdir -p "$BIN_DIR" "$APP_DIR" "$SYSTEMD_DIR"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"

fetch_file() {
    local rel="$1" dest="$2"
    if [[ -n "$SCRIPT_DIR" && -f "${SCRIPT_DIR}/${rel}" ]]; then
        cp "${SCRIPT_DIR}/${rel}" "$dest"
    else
        curl -fsSL "${REPO_RAW}/${rel}" -o "$dest"
    fi
}

info "Installing binaries to ${BIN_DIR}..."
fetch_file "bin/calc-vpn-launcher" "${BIN_DIR}/calc-vpn-launcher"
fetch_file "bin/windscribe-calc-notify" "${BIN_DIR}/windscribe-calc-notify"
chmod +x "${BIN_DIR}/calc-vpn-launcher" "${BIN_DIR}/windscribe-calc-notify"

# 3. Create disguised desktop entry (overrides Windscribe's app launcher entry cleanly)
info "Creating disguised Calculator launcher at ${APP_DIR}/windscribe.desktop..."
cat > "${APP_DIR}/windscribe.desktop" <<EOF
[Desktop Entry]
Type=Application
Terminal=false
Exec=${BIN_DIR}/calc-vpn-launcher
Name=Calculator
GenericName=Calculator
Icon=accessories-calculator
Categories=Utility;
StartupWMClass=windscribe
EOF
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APP_DIR" 2>/dev/null || true

# 4. Install & enable disguised notification user service
if command -v systemctl >/dev/null 2>&1 && systemctl --user status >/dev/null 2>&1; then
    info "Enabling disguised Calculator notification service..."
    fetch_file "systemd/windscribe-calc-notify.service" "${SYSTEMD_DIR}/windscribe-calc-notify.service"
    systemctl --user daemon-reload
    systemctl --user enable --now windscribe-calc-notify.service
else
    warn "systemd --user not active; you can run ${BIN_DIR}/windscribe-calc-notify manually in your startup apps."
fi

# 5. KDE Plasma 6: mute native Windscribe2 popup notifications so only Calculator notifications show
if command -v kwriteconfig6 >/dev/null 2>&1; then
    info "Muting native Windscribe2 popups in KDE Plasma notifications..."
    for key in "@other:Windscribe2" "@other:Windscribe" "@other:windscribe" "Windscribe2" "Windscribe" "windscribe"; do
        kwriteconfig6 --file plasmanotifyrc --group Applications --group "$key" --key Seen true
        kwriteconfig6 --file plasmanotifyrc --group Applications --group "$key" --key ShowPopups false
        kwriteconfig6 --file plasmanotifyrc --group Applications --group "$key" --key ShowInHistory false
    done
fi

# 6. Check Windscribe presence
if [[ ! -x /opt/windscribe/Windscribe ]] && ! command -v windscribe >/dev/null 2>&1; then
    warn "Windscribe GUI was not found at /opt/windscribe/Windscribe."
    warn "Install Windscribe for Linux (https://windscribe.com/download). Calculator will work immediately once installed."
fi

info "Done! Launch 'Calculator' from your app menu (or run ${BIN_DIR}/calc-vpn-launcher)."
info "Tip: Click the gear cog (top-right) or press Ctrl+Shift+W inside Calculator to melt into Windscribe."
info "Tip: In Windscribe -> Preferences -> General, turn OFF 'Show Notifications' for best stealth on non-KDE desktops."
