#!/bin/bash
# Try the window against a pretend phone: no Bluetooth, no real calls, and your
# own contacts and settings are left alone.
#
#   tests/demo.sh [idle|none|ringing|call|two]
cd "$(dirname "$0")/.." || exit 1
temporary=$(mktemp -d)
trap 'rm -rf "$temporary"' EXIT
mkdir -p "$temporary/config/switchhook"
printf 'Alex Example = 0491 570 006\nSam Sample = 0491 570 156\nDentist = 0491 570 157\n' \
    > "$temporary/config/switchhook/contacts.txt"
# A private message bus and runtime folder keep this apart from a running Switchhook.
XDG_CONFIG_HOME="$temporary/config" XDG_RUNTIME_DIR="$temporary" \
    dbus-run-session -- bash -c '
        python3 tests/fake_phone.py "$0" & fake=$!
        sleep 1
        python3 ./switchhook
        kill $fake' "${1:-idle}"
