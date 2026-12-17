#!/usr/bin/env bash
# Clean uninstaller for Windscribe-Disguise
set -euo pipefail

BIN_DIR="${HOME}/.local/bin"
APP_DIR="${HOME}/.local/share/applications"
SYSTEMD_DIR="${HOME}/.config/systemd/user"

echo "[Windscribe-Disguise] Stopping services..."
systemctl --user disable --now windscribe-calc-notify.service 2>/dev/null || true
systemctl --user stop app-calc-vpn.service 2>/dev/null || true
pkill -f "${BIN_DIR}/calc-vpn-launcher" 2>/dev/null || true

echo "[Windscribe-Disguise] Removing installed files..."
rm -f "${BIN_DIR}/calc-vpn-launcher" \
      "${BIN_DIR}/windscribe-calc-notify" \
      "${APP_DIR}/windscribe.desktop" \
      "${SYSTEMD_DIR}/windscribe-calc-notify.service"

systemctl --user daemon-reload 2>/dev/null || true
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APP_DIR" 2>/dev/null || true

echo "[Windscribe-Disguise] Uninstalled cleanly. Your default Windscribe launcher has been restored."
