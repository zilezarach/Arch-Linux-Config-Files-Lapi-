#!/usr/bin/env bash

# Current Theme
CONFIG_DIR="$HOME/.config/rofi"
THEME="powermenu"

# Commands
UPTIME="$(uptime -p | sed 's/up //')"
HOSTNAME="$(hostname)"

# Icons
ICON_SHUTDOWN='🔌'
ICON_REBOOT='🔄'
ICON_LOCK='🔒'
ICON_SUSPEND='💤'
ICON_LOGOUT='🚪'
ICON_YES='✔'
ICON_NO='✖'

# Rofi Base Command
rofi_cmd() {
  rofi -dmenu \
    -p "Uptime: $UPTIME" \
    -mesg "Uptime: $UPTIME" \
    -theme "$CONFIG_DIR/$THEME.rasi"
}

# Confirmation Box
confirm_cmd() {
  rofi -dmenu \
    -p 'Confirmation' \
    -mesg 'Are you sure?' \
    -theme "$CONFIG_DIR/$THEME.rasi" \
    -theme-str '
      window {location: center; anchor: center; fullscreen: false; width: 350px;}
      mainbox {children: [ "message", "listview" ];}
      listview {columns: 2; lines: 1;}
      element-text {horizontal-align: 0.5;}
      textbox {horizontal-align: 0.5;}
    '
}

# Ask for confirmation
confirm_exit() {
  printf "%s\n%s" "$ICON_YES" "$ICON_NO" | confirm_cmd
}

# Menu options
run_rofi() {
  printf "%s\n%s\n%s\n%s\n%s" \
    "$ICON_LOCK" "$ICON_SUSPEND" "$ICON_LOGOUT" "$ICON_REBOOT" "$ICON_SHUTDOWN" |
    rofi_cmd
}

# Execute selected action
run_cmd() {
  CHOICE="$(confirm_exit)"
  if [[ "$CHOICE" == "$ICON_YES" ]]; then
    case $1 in
    --shutdown) systemctl poweroff ;;
    --reboot) systemctl reboot ;;
    --suspend)
      command -v mpc >/dev/null && mpc -q pause
      command -v amixer >/dev/null && amixer set Master mute
      systemctl suspend
      ;;
    --logout)
      # Hyprland
      if command -v hyprctl >/dev/null; then
        hyprctl dispatch exit
      # Sway / Wayfire etc
      elif command -v loginctl >/dev/null; then
        loginctl terminate-user "$USER"
      else
        kill -9 -1
      fi
      ;;
    esac
  fi
}

# Run menu
CHOICE="$(run_rofi)"

case "$CHOICE" in
"$ICON_SHUTDOWN") run_cmd --shutdown ;;
"$ICON_REBOOT") run_cmd --reboot ;;
"$ICON_LOCK") command -v hyprlock &>/dev/null && hyprlock ;;
"$ICON_SUSPEND") run_cmd --suspend ;;
"$ICON_LOGOUT") run_cmd --logout ;;
esac
