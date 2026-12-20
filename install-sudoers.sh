#!/bin/zsh
# OPTIONAL: lets NoSleep toggle without asking for your password each time.
# Allows ONLY `pmset -a disablesleep 0|1` to run via sudo without a password, for the current user.
set -e
USER_NAME=$(whoami)
TMP=$(mktemp)
cat > "$TMP" <<EOF
$USER_NAME ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 0, /usr/bin/pmset -a disablesleep 1
EOF
chmod 644 "$TMP"
visudo -cf "$TMP"

CMD="/usr/bin/install -m 0440 -o root -g wheel '$TMP' /etc/sudoers.d/nosleep"
# Uses the macOS admin password dialog, so it works with or without a terminal.
osascript -e "do shell script \"$CMD\" with administrator privileges"

rm -f "$TMP"
echo "Installed /etc/sudoers.d/nosleep (remove it with: sudo rm /etc/sudoers.d/nosleep)"
